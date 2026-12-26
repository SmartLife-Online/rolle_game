class_name StrategieTeil
extends PanelContainer
## Der Strategie-Teil der Basis zeigt die Frontkarte, die Prognosen und die
## Wahl des Tages. Die gewählte Linie oder Siedlung füllt die Ortstafel (ortstafel.gd)
## unter der Karte. Erz und Energie sind getrennte Währungen. Ein Knopf oben
## wechselt zum Heldenbogen (heldenbogen.gd) und zurück. Dort steigt der Held auf,
## verteilt Punkte, wählt Talente und legt Gegenstände an.
##
## Alle Zahlen und Handlungen kommen aus der Welt (sim/welt.gd), der Bildschirm
## kennt keine Regel. Was nicht gilt, lehnt die Welt ab, und ihre Meldung steht
## unten im Bild. Die Szene bindet das gemeinsame Theme ein.
##
## Wer den Bildschirm einbettet, setzt `welt` vor add_child(), verbindet
## `einsatz_gewaehlt` und startet den Einsatz. Einsätze wie HoellenEinsatz melden
## ihren Ausgang selbst der Welt und lösen danach `beendet` aus. Bei diesem
## Signal ruft der Einbettende nur `aktualisiere()` auf. Meldet ein Einsatz
## seinen Ausgang nicht selbst, übernimmt das der Einbettende vor `aktualisiere()`.
## Ohne gesetzte Welt beginnt eine neue. Im Spiel bettet spiel.gd den Bildschirm ein.

## Der Spieler hat einen Einsatz aus Welt.optionen_held() gewählt. Die Welt ist noch unverändert.
signal einsatz_gewaehlt(option: Option, durch_pforte: bool)
## Das Bild zeigt einen neuen Stand der Welt, etwa nach einer Handlung oder einem beendeten Tag.
signal aktualisiert

## Profil einer Welt, die der Bildschirm selbst anlegt. Die Welt würfelt damit
## nur noch den Endkampf um den Thron aus.
const PROFIL: String = "mittel"
const ENDE_TEXTE: Dictionary[String, String] = {
	"thron": "der Thron ist gefallen",
	"zeitlimit": "das Zeitlimit ist erreicht",
	"sieg": "der Fürst ist besiegt",
}
## Namen der eigenen Arten (SimWerte.ARTEN) und der Dämonen je Rolle (SimWerte.ROLLEN).
const ARTEN_NAMEN: Dictionary[String, String] = {"soldaten": "Soldaten", "bogenschuetzen": "Bogenschützen",
		"reiter": "Reiter", SimWerte.KATAPULTE: "Katapulte",
		SimWerte.MAGIER: "Magier", SimWerte.PRIESTER: "Priester", SimWerte.GREIFENREITER: "Greifenreiter"}
const DAEMONEN_NAMEN: Dictionary[String, String] = {"fussvolk": "Höllengolems", "schnelle": "Imps",
		"fernkampf": "Hexer", "belagerung": "Belagerungsdämonen", "unterstuetzung": "Beschwörer", "flieger": "Flugdämonen"}
const BAUTEN: Dictionary[String, String] = {"mauer": "Mauer", "stellung": "Geschützstellung", "turm": "Turm"}
## Leerer Sammelpunkt bedeutet für Greifenreiter den Horst, sonst die aktive eigene Linie.
const REIHUM: String = "Reihum"
const AKTIVE_LINIE: String = "Aktive eigene Linie"

var welt: Welt
var werte := StrategieWerte.new()

var _kopf: Label
var hoellenkarte := preload("res://spiel/hud/hoellenkarte.gd").new()
var _ansicht: Button
var _basis: HBoxContainer
var _heldenbogen: Heldenbogen
var _karte: Frontkarte
var _tafel: Ortstafel
var _wahl: OptionButton
var _auswahl: Array[Trupp] = []
## Der Offizier, der verlegt werden soll, statt der Trupps der Auswahl. Sonst null.
var _offizier: Offizier
## Ebenso die Legende.
var _legende: Front.Legende
var _ziel: String = ""
var _vorschau: Label
var _ziehen: Button
var _abbruch: Button
var _maersche: VBoxContainer
var _geister: VBoxContainer
var _prognosen: Array[Label] = []
var _erz: Label
var _energie_held: Label
var _versorgung: Label
var _werkstatt: Button
var _angebote: Dictionary[String, Label] = {}
var _produktion: Label
var _produktion_art: OptionButton
var _herkunft: OptionButton
var _herkuenfte: Array[String] = [""]
var _sammelpunkt: OptionButton
var _sammelpunkte: Array[String] = [""]
var _reserve: Label
var _wartend: VBoxContainer
var _aufklaerung: Label
var _bericht: Label
var _rueckhalt: Label
var _held_status: Label
var _einsaetze: VBoxContainer
var _meldung: Label
var _meldungen: ScrollContainer
var _handlungsmeldung: String = ""
var _speicherfehler: String = ""


func _ready() -> void:
	if welt == null:
		var seed_wert: int = randi()
		print("Strategie-Teil gestartet, Welt mit Seed %d" % seed_wert)
		welt = Welt.new(SimWerte.fuer_spiel(), seed_wert, PROFIL, Welt.OHNE_BOT, 0)
	_baue()
	aktualisiere()


## Zeigt den Stand der Welt. Nach jeder Handlung von außen aufrufen, etwa nach einem gespielten Einsatz.
func aktualisiere() -> void:
	var laeuft: bool = welt.ende.is_empty()
	_zeige_kopf()
	_tafel.aktualisiere()
	_karte.gewaehlter_ort = _tafel.ort
	_karte.aktualisiere()
	_abbrechen()
	_zeige_maersche()
	_zeige_geister()
	for abschnitt in welt.front.abschnitte:
		_prognosen[abschnitt.nummer].text = "Prognose: %s" % prognose(abschnitt)
	_zeige_aufklaerung()
	_bericht.text = bericht_text()
	_erz.text = "Erz der Basis: %s" % _zahl(welt.erz)
	_energie_held.text = "Eigene Energie des Helden: %s · Heldenstufe: %d" % [Heldenbogen.energie_text(welt.held.energie), welt.held.kraft]
	_versorgung.text = "Versorgung: %s von %s für den Produktionsstart (Einheit fertig nach %s)" % [
			_zahl(welt.versorgung), _zahl(welt.werte.einheit_kosten), _in_tagen(welt.werte.produktion_tage)]
	var reiter: Welt.Angebot = welt.angebot(SimWerte.REITER, welt.produktion_sammelpunkt)
	if not reiter.herkunft.is_empty() and reiter.erz > 0.0:
		_versorgung.text += "\nReiter kosten beim Start zusätzlich %s Erz." % _zahl(reiter.erz)
	if welt.werte.siedlungen and welt.werte.versorgung_aktiv:
		var ertraege: PackedStringArray = []
		for ort in welt.front.siedlungen:
			if not welt.front.jemals_eigen(ort) or (ort in SimWerte.KIRCHENSIEDLUNGEN and ort != SimWerte.KIRCHENDORF):
				continue
			var beitrag: String = _ertrag_zahl(welt, ort) if welt.front.gehalten(ort) else "verloren"
			ertraege.append("%s %s" % [ort, beitrag])
		_versorgung.text += "\nJe Tag: " + " · ".join(ertraege)
	_produktion.text = _produktion_text()
	_produktion.visible = not _produktion.text.is_empty()
	_zeige_produktionswahl()
	var reserve: String = _arten_text(welt.reserve_trupps())
	_reserve.text = "Fertige Einheiten in der Reserve: %d (reguläre Stärke %d)%s" % [welt.reserve_einheiten,
			roundi(welt.werte.einheit_staerke), "" if reserve.is_empty() else " · " + reserve]
	_zeige_wartende()
	_rueckhalt.text = "Rückhalt der Kirche: %s (unter %d liefert das Gebiet weniger)" % [
			_zahl(welt.rueckhalt), roundi(welt.werte.rueckhalt_schwelle)]
	if not laeuft:
		_held_status.text = "Die Welt ist beendet: %s." % ENDE_TEXTE.get(welt.ende, welt.ende)
	elif welt.tag_offen:
		_held_status.text = "Der Einsatz dieses Tages ist vorbei, der Held steht am Thron."
		if welt.verteidigt_ausgang == "tod":
			_held_status.text += " Nach dem Tageswechsel regeneriert er %s." % _tage(welt.werte.tod_regeneration[0])
	elif welt.held.regeneration > 0:
		_held_status.text = "Der Held regeneriert noch %s." % _tage(welt.held.regeneration)
	else:
		_held_status.text = "Der Held ist bereit."
	for knopf in _einsaetze.get_children():
		_einsaetze.remove_child(knopf)
		knopf.queue_free()
	for option in welt.optionen_held():
		# Warten ist „Tag beenden“.
		if option.art != "warten":
			_einsatzknopf(option, false)
			if option.art == "energie" and welt.hoelle.pforte != Vector3i.ZERO:
				_einsatzknopf(option, true)
	_heldenbogen.aktualisiere()
	aktualisiert.emit()


## Die Prognose der aktiven Linie als Spanne aus dem, was die Menschen sehen (Front.sicht):
## Die kürzere Zahl gilt, wenn das Heer vor dem Abschnitt heute stürmt, die längere, wenn
## nichts Neues geschieht.
func prognose(abschnitt: Front.Abschnitt) -> String:
	if abschnitt.gefallen:
		return "Alle Linien gefallen"
	var linie: String = "Linie %d" % (abschnitt.linie + 1)
	var grunddruck: float = welt.grunddruck()
	var faktor: float = welt.fuerst.druckfaktor(welt)
	var kurz: int = roundi(welt.front.tage_bis_fall_bei_sturm(abschnitt, grunddruck, faktor))
	var lang: int = roundi(welt.front.tage_bis_fall(abschnitt, grunddruck, faktor))
	if kurz >= Front.PROGNOSE_HORIZONT:
		return "%s hält %d Tage oder länger" % [linie, Front.PROGNOSE_HORIZONT]
	if lang >= Front.PROGNOSE_HORIZONT:
		return "%s fällt frühestens in %s" % [linie, _in_tagen(kurz)]
	if kurz == lang:
		return "%s fällt in %s" % [linie, _in_tagen(lang)]
	return "%s fällt in %d bis %s" % [linie, kurz, _in_tagen(lang)]


## Die Befehle der Ortstafel. Die Welt prüft Ort, Erz, Platz und Art.
func baue_mauer(ort: String) -> void:
	_handle(welt.baue_mauer(ort))


func baue_stellung(ort: String) -> void:
	_handle(welt.baue_stellung(ort))


func baue_turm(ort: String) -> void:
	_handle(welt.baue_turm(ort))


func kaufe_werkstatt() -> void:
	_handle(welt.kaufe_werkstatt())


func setze_reparatur(ort: String, aktiv: bool) -> void:
	_handle(welt.setze_reparatur(ort, aktiv))


func setze_haltung(ort: String, haltung: String) -> void:
	_handle(welt.setze_haltung(ort, haltung))


func tausche_platz(ort: String, platz: int, trupp: Trupp, stellung: bool = false, turm: bool = false) -> void:
	_handle(welt.tausche_platz(ort, platz, trupp, stellung, turm))


## Ohne feste Herkunft wählt die Welt vor jedem Start den kürzesten Weg.
func waehle_produktion(art: String, sammelpunkt: String, herkunft: String = "") -> void:
	_handle(welt.waehle_produktion(art, sammelpunkt, herkunft))


## Karte und Ortstafel lesen den aktuellen Besitz auch an Tagen ohne Meldung.
static func besitz_text(stand: Welt, ort: String) -> String:
	var besitz: String = "Held" if stand.front.gehalten(ort) else "Kirche"
	if not stand.werte.gesinnung:
		return besitz
	var wert: float = stand.front.siedlungen[ort].gesinnung
	var anzeige: String = String.num(wert, 1).trim_suffix(".0")
	if wert < SimWerte.GEWINNSCHWELLE and anzeige.to_float() >= SimWerte.GEWINNSCHWELLE:
		anzeige = "<" + anzeige
	return "%s · Gesinnung %s" % [besitz, anzeige.replace(".", ",")]


static func _ertrag_zahl(stand: Welt, ort: String) -> String:
	return String.num(stand.ertrag(ort), 2).replace(".", ",")


static func ertrag_text(stand: Welt, ort: String) -> String:
	return _ertrag_zahl(stand, ort).trim_suffix(",0") + " Versorgung/Tag"


static func lieferbare_arten(stand: Welt, ort: String) -> String:
	var namen: PackedStringArray = []
	for art in stand.front.arten:
		if stand.liefert(ort, art):
			namen.append(ARTEN_NAMEN[art])
	return ", ".join(namen)


## Der Hinweis gilt für die aktuelle Aufstellung an der aktiven Linie.
static func gegenmittel_text(bild: Front.Sicht) -> String:
	var art: String = ARTEN_NAMEN[bild.gegenmittel]
	return "%s im Feld aktiv" % art if bild.unterbunden else "%s ins Feld stellen" % art


## Aktuelle Sicht und datierte Meldungen des Kampfberichts bleiben getrennt.
func _zeige_aufklaerung() -> void:
	var zeilen: PackedStringArray = []
	for abschnitt in welt.front.abschnitte:
		var bild: Front.Sicht = welt.front.sicht(abschnitt)
		if bild.portale_sichtbar:
			var text: String = "%s · Offene Portale: %d" % [abschnitt.portalort, bild.portale]
			if not bild.schub_rolle.is_empty():
				text += "\n" + _schub_text(bild.schub_tag, bild.schub_rolle, bild.schub_grunddruck)
			zeilen.append(text)
		if bild.heer_genau:
			var anteile: PackedStringArray = []
			for rolle in bild.anteile:
				anteile.append("%s %s %%" % [DAEMONEN_NAMEN[rolle], staerke_text(bild.anteile[rolle] * 100.0)])
			zeilen.append("%s · Heer %s\n%s" % [abschnitt.aufmarschraum, staerke_text(bild.heer), " · ".join(anteile)])
	_aufklaerung.visible = not zeilen.is_empty()
	_aufklaerung.text = "Aufklärung\n" + "\n".join(zeilen)


func _schub_text(tag: int, rolle: String, druck: float) -> String:
	return "Schub an Tag %d · %s · Grunddruck %s" % [tag, DAEMONEN_NAMEN[rolle], staerke_text(druck)]


## Je Ereignis seit dem letzten Basisbesuch eine Zeile, in der Reihenfolge der Welt.
func bericht_text() -> String:
	if welt.bericht.is_empty():
		return "Keine neuen Ereignisse seit dem letzten Tag."
	var zeilen: PackedStringArray = []
	for ereignis in welt.bericht:
		var text: String
		match ereignis["art"]:
			"sturm":
				text = "Sturm mit Druck %s" % _zahl(ereignis["wert"])
			"durchbruch":
				text = "Durchbruch"
			"fall":
				text = "Linie gefallen"
			"siedlung":
				text = "Siedlung hinter %s verloren" % SimWerte.SIEDLUNGEN[ereignis["ort"]]
			"gewinn":
				text = "Siedlung gewonnen für %s Rückhalt" % _abzug(ereignis["wert"])
			"gesinnung":
				text = _gesinnungsbilanz(ereignis)
			"heilung":
				text = "Priester stellen %s Stärke wieder her" % staerke_text(ereignis["wert"])
			"magierverlust":
				text = "Magier verlieren beim Rückzug %s Stärke" % staerke_text(ereignis["wert"])
			"beschwoerung":
				text = "Beschwörer rufen Imps herbei"
				# Nur die Sicht am Ereignistag entscheidet über die Stärke im Bericht.
				if ereignis["genau"]:
					text += " · Stärke %s" % staerke_text(ereignis["wert"])
			"unterbunden":
				text = "Reiter im Feld haben die Beschwörung unterbunden"
			"flugschaden":
				text = "Flugdämonen kosten zusätzlich %s Stärke" % staerke_text(ereignis["wert"])
			"vorwarnung":
				text = "Vorwarnung · " + _schub_text(ereignis["wechsel"], ereignis["rolle"], ereignis["wert"])
			"beschuss":
				text = "Beschuss senkt den Aufmarsch um %s" % _abzug(ereignis["wert"])
			"schaden":
				var ursachen: PackedStringArray = []
				for rolle: String in ereignis["ursachen"]:
					ursachen.append(DAEMONEN_NAMEN[rolle])
				text = "%s verliert vor Reparatur %s Zustandspunkte durch %s" % [
						BAUTEN[ereignis["bau"]], _abzug(ereignis["wert"]), " und ".join(ursachen)]
			"mauer", "stellung", "turm":
				text = "%s der Stufe %d zerstört" % [BAUTEN[ereignis["art"]], roundi(ereignis["wert"])]
			"verschleppt":
				text = "%s verschleppt" % menschen_text(ereignis["wert"])
			"offizier":
				text = "Offizier %d wieder in Ketten" % roundi(ereignis["wert"])
			"legendenfall":
				text = "Legende %s wieder in Ketten" % ereignis["name"]
			"legendenschutz":
				text = "Legende %s hält den Durchbruch auf · %s Linienpunkte eingespart" % [ereignis["name"], _abzug(ereignis["wert"])]
			"konter":
				var teile: PackedStringArray = []
				if not (ereignis["vorteil"] as PackedStringArray).is_empty():
					teile.append("im Vorteil: " + _arten_namen(ereignis["vorteil"]))
				if not (ereignis["nachteil"] as PackedStringArray).is_empty():
					teile.append("im Nachteil: " + _arten_namen(ereignis["nachteil"]))
				var wert: float = ereignis["wert"]
				teile.append("%s Linienpunkte %s" % [_zahl(absf(wert)), "eingespart" if wert > 0.0 else "zusätzlich verloren"])
				text = "Konter, " + " · ".join(teile)
			_:
				push_error("Unbekanntes Ereignis im Kampfbericht: %s" % ereignis)
				text = str(ereignis)
		zeilen.append("Tag %d · %s: %s" % [ereignis["tag"], ereignis["ort"], text])
	return "\n".join(zeilen) if not zeilen.is_empty() else "Keine neuen Ereignisse seit dem letzten Tag."


## Auch nach einem späteren Linienfall gelten die Orte und die begrenzte Bilanz des Ereignistags.
func _gesinnungsbilanz(ereignis: Dictionary) -> String:
	var orte: PackedStringArray = ereignis["siedlungen"]
	var gruende: PackedStringArray = ["Schutz +" + _zahl(ereignis["schutz"])]
	gruende.append("%s zusätzlich gerettet (+%s)" % [menschen_text(ereignis["zusaetzlich"]), _zahl(ereignis["rettung"])])
	var anzahl: int = ereignis["durchbrueche"]
	if anzahl > 0:
		gruende.append("%s (-%s)" % ["1 neuer Durchbruch" if anzahl == 1 else "%d neue Durchbrüche" % anzahl,
				_zahl(ereignis["abzug"])])
	var delta: float = ereignis["wert"]
	return "Gesinnung · %s · %s · Tagesbilanz %s%s" % [
			"keine Siedlung verblieben" if orte.is_empty() else ", ".join(orte),
			" · ".join(gruende), "+" if delta > 0.0 else "", _zahl(delta)]


## Eine Zahl Menschen, gerundet, etwa „1 Mensch“ oder „50 Menschen“.
static func menschen_text(menschen: float) -> String:
	var zahl: int = roundi(menschen)
	return "1 Mensch" if zahl == 1 else "%d Menschen" % zahl


## Auch kleine Änderungen durch Heilung und Verschleiß bleiben sichtbar.
static func staerke_text(wert: float) -> String:
	if wert > 0.0 and wert < 0.005:
		return "<0,01"
	return ("%.2f" % wert).trim_suffix("0").replace(".", ",")


static func heerstaerke(bild: Front.Sicht) -> String:
	return staerke_text(bild.heer) if bild.heer_genau else "etwa %d" % roundi(bild.heer)


func _arten_namen(arten: PackedStringArray) -> String:
	var namen: PackedStringArray = []
	for art in arten:
		namen.append(_art_name(art))
	return ", ".join(namen)


func steige_auf() -> void:
	_handle(welt.steige_auf())


func verteile_attribut(name_attribut: String) -> void:
	_handle(welt.verteile_attribut(name_attribut))


func waehle_talent(zweig: String) -> void:
	_handle(welt.waehle_talent(zweig))


## Legt den Gegenstand an dieser Stelle des Rucksacks an.
func lege_an(index: int) -> void:
	_handle(welt.lege_an(index))


## Zeigt den Heldenbogen statt der Basis oder umgekehrt. Die Welt bleibt unverändert.
func zeige_heldenbogen(offen: bool) -> void:
	_basis.visible = not offen
	_heldenbogen.visible = offen
	_ansicht.text = "Zur Basis" if offen else "Heldenbogen"
	melde("")
	_zeige_kopf()


func beende_tag() -> void:
	_handle(welt.beende_tag())


## Meldet die Wahl nach außen. Gespielt wird der Einsatz dort, die Welt bleibt bis dahin unverändert.
func waehle_einsatz(option: Option, durch_pforte: bool = false) -> void:
	if durch_pforte and (option.art != "energie" or welt.hoelle.pforte == Vector3i.ZERO):
		melde("Für diesen Einsatz steht keine Pforte zur Verfügung.")
		return
	if einsatz_gewaehlt.get_connections().is_empty():
		melde("An diesen Bildschirm ist kein Einsatz angebunden, „%s“ lässt sich hier nicht spielen." % _einsatz_text(option, durch_pforte))
		return
	melde("")
	einsatz_gewaehlt.emit(option, durch_pforte)


## Zeigt die Meldung der Welt, leer nach einer Handlung, die galt, und danach den neuen Stand.
func _handle(meldung: String) -> void:
	melde(meldung)
	aktualisiere()


## Zeigt eine Meldung oben im Bild. Auch für den Einbettenden, etwa wenn ein Einsatz nicht beginnt.
func melde(meldung: String) -> void:
	_handlungsmeldung = meldung
	_zeige_meldungen()


## Ein erfolgreicher Schreibversuch entfernt nur die Meldung über Spielstand und CSV.
func melde_speicherfehler(fehler: String) -> void:
	_speicherfehler = fehler
	_zeige_meldungen()


func _zeige_meldungen() -> void:
	var meldungen: PackedStringArray = _karte.fehler.duplicate()
	meldungen.append_array([_handlungsmeldung, _speicherfehler])
	_meldung.text = "\n".join(meldungen).strip_edges()
	_meldungen.visible = not _meldung.text.is_empty()


func _zeige_kopf() -> void:
	var ansicht: String = "Heldenbogen" if _heldenbogen.visible else "Basis"
	_kopf.text = ("%s · Tag %d · Seed %d" % [ansicht, welt.tag + 1, welt.seed_wert]) if welt.ende.is_empty() \
			else "%s · Ende nach %s · Seed %d" % [ansicht, _in_tagen(welt.tag), welt.seed_wert]


## Die Welt prüft den Befehl auch bei gesperrten Zielen und reisenden Trupps.
func ziehe(trupps: Array[Trupp], ziel: String) -> void:
	_handle(welt.ziehe(trupps, ziel))


## Die Welt prüft auch hier: Ketten, Marsch, besetzte und reservierte Ziele.
func sende_offizier(offizier: Offizier, ziel: String) -> void:
	_handle(welt.sende_offizier(offizier, ziel))


## Die Welt prüft auch hier: Ketten, Marsch und Ziel.
func sende_legende(ziel: String) -> void:
	_handle(welt.sende_legende(ziel))


## Wählt die Legende zum Verlegen statt der Trupps. Ein Klick auf einen Ort wählt dann das Ziel.
func _waehle_legende(legende: Front.Legende) -> void:
	melde("")
	if legende.unterwegs() or legende.ort.is_empty():
		sende_legende(legende.zielort())
		return
	_abbrechen()
	_legende = legende
	if welt.front.mauern.has(legende.ort):
		_tafel.zeige(legende.ort)
		_karte.markiere(legende.ort)
	_zeige_vorschau()


## Wählt einen Offizier zum Verlegen statt der Trupps. Ein Klick auf einen Ort wählt dann das Ziel.
func _waehle_offizier(offizier: Offizier) -> void:
	melde("")
	if offizier.unterwegs():
		sende_offizier(offizier, offizier.zielort())
		return
	_abbrechen()
	_offizier = offizier
	if welt.front.mauern.has(offizier.ort):
		_tafel.zeige(offizier.ort)
		_karte.markiere(offizier.ort)
	_zeige_vorschau()


func _ziehe_auswahl() -> void:
	if _offizier != null:
		sende_offizier(_offizier, _ziel)
	elif _legende != null:
		sende_legende(_ziel)
	else:
		ziehe(_gewaehlt(), _ziel)


## Auch ohne Trupp und nach Verlust öffnet eine Siedlung ihre Ortstafel.
func _waehle_ort(ort: String, trupp: Trupp) -> void:
	melde("")
	var tafel: bool = welt.front.siedlungen.has(ort) or (welt.front.mauern.has(ort) and welt.front.gehalten(ort)) \
			or (ort == SimWerte.BASIS and not welt.trupps_in(ort).is_empty())
	if tafel:
		_tafel.zeige(ort)
		_karte.markiere(ort)
	if _offizier != null or _legende != null:
		_ziel = ort
		_zeige_vorschau()
		return
	if trupp != null and trupp.unterwegs():
		ziehe([trupp], ort)
		return
	# Der Startort ist kein Ziel: Sein Name wählt alle, eine Marke ihren Trupp.
	if not _auswahl.is_empty() and ort == _auswahl[0].ort:
		_wahl.select(_auswahl.find(trupp) + 1)
		_ziel = ""
		_zeige_vorschau()
		return
	if not _auswahl.is_empty():
		_ziel = ort
		_zeige_vorschau()
		return
	_auswahl = welt.trupps_in(ort)
	if _auswahl.is_empty():
		_karte.vorschau([])
		if not tafel:
			melde("Hier steht kein eigener Trupp. Wähle zuerst einen eigenen Trupp oder seinen Ort.")
		return
	_wahl.add_item("Alle %d am Ort" % _auswahl.size())
	for einer in _auswahl:
		var platz: Front.Befestigung = welt.front.platz_von(einer)
		var zusatz: String = ""
		if platz is Front.Mauer:
			zusatz = " · Mauer"
		elif platz is Front.Turm:
			zusatz = " · Turm"
		elif platz != null and platz == welt.front.stellungen[ort]:
			zusatz = " · Geschützstellung"
		_wahl.add_item("%d · %s · Stärke %s%s" % [_wahl.item_count, _art_name(einer.art), staerke_text(einer.staerke), zusatz])
	_wahl.select(_auswahl.find(trupp) + 1)
	_zeige_vorschau()


func _gewaehlt() -> Array[Trupp]:
	if _wahl.selected > 0:
		return [_auswahl[_wahl.selected - 1]]
	return _auswahl


func _abbrechen() -> void:
	_auswahl.clear()
	_wahl.clear()
	_offizier = null
	_legende = null
	_ziel = ""
	_zeige_vorschau()


func _zeige_vorschau() -> void:
	_wahl.visible = not _auswahl.is_empty()
	_abbruch.visible = _wahl.visible or _offizier != null or _legende != null
	_ziehen.visible = not _ziel.is_empty()
	if _offizier != null:
		_zeige_geistervorschau("Offizier %d" % _offizier.nummer, _offizier, sende_offizier.bind(_offizier, _ziel))
		return
	if _legende != null:
		_zeige_geistervorschau(_legende.name, _legende, sende_legende.bind(_ziel))
		return
	if _auswahl.is_empty():
		_vorschau.text = "Wähle eine Marke für einen Trupp, Offizier oder eine Legende oder den Ort für alle Trupps. Klicke dann auf das Ziel."
		_karte.vorschau([])
		return
	var trupps: Array[Trupp] = _gewaehlt()
	var start: String = trupps[0].ort
	if _ziel.is_empty():
		_vorschau.text = "Start %s · Ziel auf der Karte wählen" % start
		if trupps.all(func(t: Trupp) -> bool: return t.art == SimWerte.GREIFENREITER):
			_vorschau.text += "\nZur Aufklärung Aufmarsch oder Portalort wählen."
		_karte.vorschau([start])
		return
	var marsch: Array[String] = []
	var flug: Array[String] = []
	var zeilen: PackedStringArray = []
	var flugtext: String = ""
	for trupp in trupps:
		var route: Array[String] = welt.front.route_fuer(trupp, _ziel)
		if route.is_empty() or trupp.unterwegs() or not trupp.gueltige_werte():
			ziehe(trupps, _ziel)
			return
		var tage: int = trupp.reisetage(welt.werte, route)
		route.push_front(start)
		var tempo: String = String.num(trupp.tempo).trim_suffix(".0").replace(".", ",")
		var ankunft: String = "Tempo %s · %s" % [tempo, "sofort" if tage == 0 else
				"%s · Ankunft Tag %d" % [_tage(tage), welt.tag + tage]]
		if trupp.art == SimWerte.GREIFENREITER:
			flug = route
			flugtext = "Flug · %s · %s Wegtage\n%s" % [" → ".join(flug), staerke_text(trupp.flugstrecke(_ziel)), ankunft]
		else:
			if marsch.is_empty():
				marsch = route
				zeilen.append(" → ".join(marsch))
			if ankunft not in zeilen:
				zeilen.append(ankunft)
	if not flug.is_empty():
		zeilen.append(flugtext)
	_karte.vorschau(marsch, flug)
	_vorschau.text = "\n".join(zeilen)


## Weg und Ankunft des gewählten Offiziers oder der Legende. Ohne Weg und bei einem
## Ziel, das weder Linie noch Basis ist, etwa einer Siedlung, meldet die Welt
## den Grund: `senden` führt dann den Befehl aus, damit die Meldung erscheint.
func _zeige_geistervorschau(name_geist: String, geist: Reisender, senden: Callable) -> void:
	var start: String = geist.ort
	if _ziel.is_empty():
		_vorschau.text = "%s · Start %s · Ziel auf der Karte wählen" % [name_geist, start]
		_karte.vorschau([start])
		return
	var route: Array[String] = welt.front.weg(start, _ziel)
	if route.is_empty() or not (_ziel == SimWerte.BASIS or welt.front.mauern.has(_ziel)):
		senden.call()
		return
	var tage: int = Reisender.reisezeit(welt.werte, start, route, geist.tempo)
	route.push_front(start)
	_karte.vorschau(route)
	_vorschau.text = "%s · %s\nTempo %s · %s" % [name_geist, " → ".join(route),
			String.num(geist.tempo).trim_suffix(".0").replace(".", ","),
			"sofort" if tage == 0 else "%s · Ankunft Tag %d" % [_tage(tage), welt.tag + tage]]


## Die Schlacht am Ankunftstag zählt schon. welt.tag zählt abgeschlossene Tage.
func _zeige_maersche() -> void:
	for kind in _maersche.get_children():
		_maersche.remove_child(kind)
		kind.queue_free()
	var gruppen: Dictionary[String, Array] = {}
	for trupp in welt.front.trupps:
		if not trupp.unterwegs():
			continue
		var rest: int = trupp.resttage(welt.werte)
		var weg: String = "Rückweg" if trupp.rueckweg > 0 else trupp.ort
		var ziel: String = trupp.zielort()
		var strecke: String = " · %s Wegtage" % staerke_text(trupp.flugstrecke(ziel)) if trupp.art == SimWerte.GREIFENREITER else ""
		var text: String = "%s · %s → %s%s\n%d/%d · noch %s · Ankunft Tag %d" % [
				_art_name(trupp.art), weg, ziel, strecke, trupp.marsch_tage,
				trupp.marsch_tage + rest, _tage(rest), welt.tag + rest]
		var gruppe: Array = gruppen.get_or_add(text, [])
		gruppe.append(trupp)
	_maersche.visible = not gruppen.is_empty()
	for offizier in welt.front.offiziere:
		if not offizier.unterwegs():
			continue
		_maersche.visible = true
		var rest: int = offizier.resttage(welt.werte)
		var knopf: Button = _knopf(_maersche, "Offiziersmarsch%d" % offizier.nummer,
				"Offizier %d · %s → %s\n%d/%d · noch %s · Ankunft Tag %d" % [offizier.nummer,
				"Rückweg" if offizier.rueckweg > 0 else offizier.ort, offizier.zielort(), offizier.marsch_tage,
				offizier.marsch_tage + rest, _tage(rest), welt.tag + rest], _waehle_offizier.bind(offizier))
		knopf.icon = _karte.bilder["offizier"]
		knopf.add_theme_constant_override("icon_max_width", 22)
		knopf.add_theme_font_size_override("font_size", 16)
	var legende: Front.Legende = welt.front.legende
	if welt.werte.legenden and legende.unterwegs():
		_maersche.visible = true
		var rest: int = legende.resttage(welt.werte)
		var knopf: Button = _knopf(_maersche, "Legendenmarsch", "%s · %s → %s\n%d/%d · noch %s · Ankunft Tag %d" % [
				legende.name, "Rückweg" if legende.rueckweg > 0 else legende.ort, legende.zielort(), legende.marsch_tage,
				legende.marsch_tage + rest, _tage(rest), welt.tag + rest], _waehle_legende.bind(legende))
		knopf.icon = _karte.bilder["legende"]
		knopf.add_theme_constant_override("icon_max_width", 22)
		knopf.add_theme_font_size_override("font_size", 16)
	for text in gruppen:
		var gruppe: Array = gruppen[text]
		var trupp: Trupp = gruppe[0]
		var knopf: Button = _knopf(_maersche, "Marsch%d" % welt.front.trupps.find(trupp),
				"%d × %s" % [gruppe.size(), text], _waehle_ort.bind(trupp.zielort(), trupp))
		knopf.icon = _karte.bilder[trupp.art]
		knopf.add_theme_constant_override("icon_max_width", 22)
		knopf.add_theme_font_size_override("font_size", 16)
		knopf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Alle Geister, die der Held kennt: die Offiziere in der Reihenfolge ihrer ersten
## Befreiung und die Legende nach ihrem ersten Fund. Je Geist Ort, Reiseziel oder
## Ketten. Ein Klick wählt einen freien Geist zum Verlegen.
func _zeige_geister() -> void:
	for kind in _geister.get_children():
		if kind.name != "Titel":
			_geister.remove_child(kind)
			kind.queue_free()
	(_geister.get_parent() as Control).visible = welt.werte.geister or welt.werte.legenden
	var eintraege: int = 0
	for offizier in welt.front.offiziere:
		var knopf: Button = _knopf(_geister, "Geist_Offizier%d" % offizier.nummer,
				"Offizier %d · %s" % [offizier.nummer, _verbleib(offizier, offizier.in_ketten)], _waehle_offizier.bind(offizier))
		knopf.icon = _karte.bilder["offizier"]
		knopf.disabled = offizier.in_ketten
		eintraege += 1
	var legende: Front.Legende = welt.front.legende
	if welt.werte.legenden and welt.front.legendenfunde > 0:
		var knopf: Button = _knopf(_geister, "Geist_" + legende.name, "%s · Legende · %s" % [
				legende.name, _verbleib(legende, legende.ort.is_empty())], _waehle_legende.bind(legende))
		knopf.icon = _karte.bilder["legende"]
		knopf.disabled = legende.ort.is_empty()
		eintraege += 1
	for knopf: Button in _geister.find_children("Geist_*", "Button", false, false):
		knopf.add_theme_constant_override("icon_max_width", 22)
		knopf.add_theme_font_size_override("font_size", 16)
		knopf.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if eintraege == 0:
		_text(_geister, "GeisterLeer", &"Hinweis").text = "Noch kein Geist befreit. Offiziere und Legenden liegen selten in Ketten in der Hölle."


## Ort, Reiseziel mit Ankunft oder „in Ketten“ eines Geists.
func _verbleib(geist: Reisender, in_ketten: bool) -> String:
	if in_ketten:
		return "in Ketten"
	if geist.unterwegs():
		return "unterwegs nach %s, Ankunft Tag %d" % [geist.zielort(), welt.tag + geist.resttage(welt.werte)]
	return "wartet am Thron" if geist.ort == SimWerte.BASIS else "in " + geist.ort


## Zahl der Trupps je Art in der Reihenfolge von SimWerte.ARTEN.
func _arten_text(trupps: Array[Trupp]) -> String:
	var teile: PackedStringArray = []
	for art: String in SimWerte.ARTEN:
		var zahl: int = 0
		for trupp in trupps:
			if trupp.art == art:
				zahl += 1
		if zahl > 0:
			teile.append("%s %d" % [_art_name(art), zahl])
	return " · ".join(teile)


## Die Wahl für die nächsten Starts, die nächste Art der Produktion mit ihrem
## Preis in Erz, der Grund, aus dem sie pausiert, ein verlorener Sammelpunkt und
## die laufenden Produktionen. Leer ohne Versorgung.
func _produktion_text() -> String:
	if not welt.werte.versorgung_aktiv:
		return ""
	var angebot: Welt.Angebot = welt.naechstes_angebot()
	var ziel: String = welt.produktion_sammelpunkt
	if ziel.is_empty():
		ziel = SimWerte.GREIFENHORST if angebot.art == SimWerte.GREIFENREITER else "aktive eigene Linie %s" % welt.front.abschnitte[0].ort
	var zeilen: PackedStringArray = ["Wahl: %s → %s" % [
			"reihum" if welt.produktion_art.is_empty() else _art_name(welt.produktion_art), ziel]]
	if angebot.sperrgrund.is_empty():
		zeilen.append("Nächste Produktion: %s%s" % [_art_name(angebot.art),
				"" if angebot.erz <= 0.0 else ", kostet %s Erz" % _zahl(angebot.erz)])
	var meldung: String = welt.produktion_meldung()
	if not meldung.is_empty():
		zeilen.append(meldung)
	var laufend: PackedStringArray = []
	for auftrag in welt.laufende_produktion():
		var sammelpunkt: String = auftrag["sammelpunkt"]
		if sammelpunkt.is_empty():
			sammelpunkt = SimWerte.GREIFENHORST if auftrag["art"] == SimWerte.GREIFENREITER else welt.front.abschnitte[0].ort
		laufend.append("%s (%s → %s) in %s" % [_art_name(auftrag["art"]), auftrag["herkunft"], sammelpunkt,
				_in_tagen(auftrag["tage"])])
	if not laufend.is_empty():
		zeilen.append("In Arbeit: %s" % ", ".join(laufend))
	return "\n".join(zeilen)


func _zeige_werkstatt() -> void:
	var kosten: float = welt.werte.werkstatt_erz
	var verloren: bool = welt.werte.siedlungen and not welt.front.gehalten(SimWerte.STADT)
	_werkstatt.visible = welt.werte.belagerung
	_werkstatt.disabled = true
	if welt.werkstatt:
		_werkstatt.text = "Werkstatt in der Basis gebaut"
	elif verloren:
		_werkstatt.text = "Werkstatt mit der Stadt verloren"
	else:
		_werkstatt.text = "Werkstatt kaufen · %s Erz" % _zahl(kosten)
		if not is_finite(welt.erz):
			_werkstatt.text += " · Ungültiger Erzvorrat"
		elif welt.erz < kosten - SimWerte.ERZ_TOLERANZ:
			# Aufgerundet, damit auch ein kleiner Rest nicht als 0,0 erscheint.
			_werkstatt.text += " · Es fehlen %s Erz" % _zahl(ceilf((kosten - welt.erz) * 10.0) / 10.0)
		else:
			_werkstatt.disabled = not welt.ende.is_empty()


func _zeige_angebot(angebot: Welt.Angebot) -> void:
	var anzeige: Label = _angebote[angebot.art]
	anzeige.visible = angebot.art in welt.front.arten
	anzeige.text = "%s · %s Versorgung · %s Erz · %s" % [_art_name(angebot.art),
			_zahl(angebot.versorgung), _zahl(angebot.erz), _tage(welt.werte.produktion_tage)]
	if not angebot.sperrgrund.is_empty():
		anzeige.text += "\n" + angebot.sperrgrund


## Zeigt die Wahl, die in der Welt gilt, auch nach einer Ablehnung.
func _zeige_produktionswahl() -> void:
	_zeige_werkstatt()
	_produktion_art.select(SimWerte.ARTEN.keys().find(welt.produktion_art) + 1)
	var aktiv: bool = welt.ende.is_empty() and welt.werte.versorgung_aktiv
	var laeuft: bool = aktiv and welt.hat_produktion()
	for art: String in SimWerte.ARTEN:
		var wahl: Welt.Angebot = welt.angebot(art, welt.produktion_sammelpunkt)
		var index: int = SimWerte.ARTEN.keys().find(art) + 1
		var gesperrt: bool = wahl.herkunft.is_empty()
		if _angebote.has(art):
			_zeige_angebot(wahl)
			gesperrt = not wahl.sperrgrund.is_empty()
		_produktion_art.set_item_disabled(index, gesperrt)
		_produktion_art.set_item_tooltip(index, wahl.sperrgrund)
	_herkunft.disabled = not laeuft or welt.produktion_art.is_empty()
	var automatisch: String = "Automatisch"
	if laeuft and _beide_orte_verloren():
		automatisch = "Automatisch zur aktiven Linie"
	elif laeuft and welt.produktion_herkunft.is_empty():
		var ort: String = welt.naechstes_angebot().herkunft
		if not ort.is_empty():
			automatisch += " · " + ort
	_herkunft.set_item_text(0, automatisch)
	for i in range(1, _herkuenfte.size()):
		var ort: String = _herkuenfte[i]
		var wahl: Welt.Angebot = welt.angebot(welt.produktion_art, welt.produktion_sammelpunkt, ort)
		var zusatz: String = "" if welt.front.gehalten(ort) else (" · Kirche" if welt.front.verblieben(ort) else " · verloren")
		_herkunft.set_item_text(i, ort + zusatz)
		_herkunft.set_item_disabled(i, not wahl.sperrgrund.is_empty() and not wahl.erz_fehlt)
		_herkunft.set_item_tooltip(i, wahl.sperrgrund if not welt.produktion_art.is_empty() else "")
	_herkunft.select(_herkuenfte.find(welt.produktion_herkunft))
	for i in _sammelpunkte.size():
		var ort: String = _sammelpunkte[i]
		var text: String = ort
		if ort.is_empty():
			text = SimWerte.GREIFENHORST if welt.naechstes_angebot().art == SimWerte.GREIFENREITER else AKTIVE_LINIE
		if not ort.is_empty() and not welt.front.gehalten(ort):
			text += " · verloren"
		_sammelpunkt.set_item_text(i, text)
	var gewaehlt: int = _sammelpunkte.find(welt.produktion_sammelpunkt)
	if gewaehlt < 0:
		_sammelpunkt.add_item(welt.produktion_sammelpunkt)
		_sammelpunkte.append(welt.produktion_sammelpunkt)
		gewaehlt = _sammelpunkte.size() - 1
	_sammelpunkt.select(gewaehlt)
	_produktion_art.disabled = not laeuft
	_sammelpunkt.disabled = not (laeuft or (aktiv and not welt.produktion_herkunft.is_empty()))


## Sind beide Orte gefallen, würde jede einzelne Änderung am jeweils anderen scheitern.
func _beide_orte_verloren() -> bool:
	return not welt.produktion_herkunft.is_empty() and not welt.front.gehalten(welt.produktion_herkunft) \
			and not welt.produktion_sammelpunkt.is_empty() and not welt.front.gehalten(welt.produktion_sammelpunkt)


func _produktion_gewaehlt(_index: int) -> void:
	var arten: Array = SimWerte.ARTEN.keys()
	var art: String = "" if _produktion_art.selected <= 0 else arten[_produktion_art.selected - 1]
	var herkunft: String = _herkuenfte[_herkunft.selected]
	if herkunft.is_empty() and _beide_orte_verloren():
		waehle_produktion(art, "")
		return
	if art != welt.produktion_art and not welt.liefert(herkunft, art):
		herkunft = ""
	waehle_produktion(art, _sammelpunkte[_sammelpunkt.selected], herkunft)


## Fertige Trupps, die in Basis oder Siedlung warten, je Ort und Art. Ein Klick wählt sie zum Verlegen.
func _zeige_wartende() -> void:
	for kind in _wartend.get_children():
		_wartend.remove_child(kind)
		kind.queue_free()
	var gruppen: Dictionary[String, Array] = {}
	for trupp in welt.reserve_trupps():
		var gruppe: Array = gruppen.get_or_add("%s_%s" % [trupp.ort, trupp.art], [])
		gruppe.append(trupp)
	for schluessel in gruppen:
		var gruppe: Array = gruppen[schluessel]
		var trupp: Trupp = gruppe[0]
		var knopf: Button = _knopf(_wartend, "Wartend_" + schluessel, "Wartet in %s: %d × %s · verlegen" % [
				trupp.ort, gruppe.size(), _art_name(trupp.art)], _waehle_ort.bind(trupp.ort, trupp))
		knopf.icon = _karte.bilder[trupp.art]
		knopf.add_theme_constant_override("icon_max_width", 22)
		knopf.add_theme_font_size_override("font_size", 16)
		knopf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _art_name(art: String) -> String:
	if not ARTEN_NAMEN.has(art):
		push_error("Für die Art %s fehlt ein Name in StrategieTeil.ARTEN_NAMEN." % art)
	return ARTEN_NAMEN.get(art, art)


func _einsatzknopf(option: Option, durch_pforte: bool) -> void:
	var knoten: String = "Pforte" if durch_pforte else "%s%d" % [option.art, option.ziel]
	var einsatz: Button = _knopf(_einsaetze, knoten, _einsatz_text(option, durch_pforte),
			waehle_einsatz.bind(option, durch_pforte))
	einsatz.add_theme_font_size_override("font_size", 18)
	einsatz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _einsatz_text(option: Option, durch_pforte: bool) -> String:
	match option.art:
		"verteidigen":
			return "Abschnitt %d verteidigen (Durchbruch, Gefahr %s, bis %s Energie)" % [
					option.ziel + 1, welt.held.gefahr(welt.hoelle.tiefstes_stockwerk), _zahl(welt.verteidigungsenergie())]
		"energie":
			var einstieg: String = "Pforte in Reihe %d" % (welt.hoelle.pforte.y + 1) if durch_pforte else "Eingang"
			return "Hölle, Stockwerk %d, %s" % [welt.hoelle.stockwerk, einstieg]
	return str(option)


## Auch der letzte Rest eines Heers oder Gebäudes kann kleiner als die Anzeigegenauigkeit sein.
func _abzug(wert: float) -> String:
	return "unter 0,1" if wert > 0.0 and wert < 0.05 else _zahl(wert)


func _zahl(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


func _tage(anzahl: int) -> String:
	return "1 Tag" if anzahl == 1 else "%d Tage" % anzahl


func _in_tagen(anzahl: int) -> String:
	return "1 Tag" if anzahl == 1 else "%d Tagen" % anzahl


# --- Aufbau ---------------------------------------------------------------


func _baue() -> void:
	var alles := VBoxContainer.new()
	add_child(alles)
	var kopfzeile := HBoxContainer.new()
	kopfzeile.name = "Kopfzeile"
	alles.add_child(kopfzeile)
	_kopf = _text(kopfzeile, "Kopf", &"Ueberschrift")
	_kopf.autowrap_mode = TextServer.AUTOWRAP_OFF
	# Die Meldung steht neben dem Kopf, so bleibt sie in Basis und Heldenbogen im Bild.
	# Sie bleibt so hoch wie die Kopfzeile, weitere Zeilen zeigt das Mausrad.
	_meldungen = ScrollContainer.new()
	_meldungen.name = "Meldungen"
	_meldungen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_meldungen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopfzeile.add_child(_meldungen)
	_meldung = _text(_meldungen, "Meldung", &"Meldung")
	_meldung.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_meldung.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(hoellenkarte)
	_knopf(kopfzeile, "KarteHoelle", "Höllenkarte (M)", hoellenkarte.oeffne)
	_ansicht = _knopf(kopfzeile, "Ansicht", "", func() -> void: zeige_heldenbogen(not _heldenbogen.visible))
	_ansicht.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_basis = HBoxContainer.new()
	_basis.name = "Basis"
	_basis.size_flags_vertical = Control.SIZE_EXPAND_FILL
	alles.add_child(_basis)
	var front := VBoxContainer.new()
	front.add_theme_constant_override("separation", 5)
	_basis.add_child(front)
	_karte = Frontkarte.new()
	_karte.name = "Frontkarte"
	_karte.einrichten(welt, werte)
	front.add_child(_karte)
	_karte.gewaehlt.connect(_waehle_ort)
	_karte.offizier_gewaehlt.connect(_waehle_offizier)
	_karte.legende_gewaehlt.connect(_waehle_legende)
	var linien := HBoxContainer.new()
	linien.add_theme_constant_override("separation", 0)
	front.add_child(linien)
	var siedlungen := Control.new()
	siedlungen.custom_minimum_size.x = 210
	linien.add_child(siedlungen)
	# Je Spalte der Karte die Prognose ihres Abschnitts.
	for abschnitt in welt.front.abschnitte:
		var prognose_text: Label = _text(linien, "Prognose%d" % abschnitt.nummer)
		prognose_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prognose_text.add_theme_font_size_override("font_size", 16)
		_prognosen.append(prognose_text)
	_tafel = Ortstafel.new()
	_tafel.name = "Ortstafel"
	_tafel.welt = welt
	_tafel.bilder = _karte.bilder
	_tafel.prognose = prognose
	_tafel.bau_gewaehlt.connect(baue_mauer)
	_tafel.stellung_gewaehlt.connect(baue_stellung)
	_tafel.turm_gewaehlt.connect(baue_turm)
	_tafel.reparatur_gewaehlt.connect(setze_reparatur)
	_tafel.haltung_gewaehlt.connect(setze_haltung)
	_tafel.tausch_gewaehlt.connect(tausche_platz)
	front.add_child(_tafel)
	var legende: Label = _text(front, "Legende", &"Hinweis")
	legende.text = "Wege = Wegtage · Gestrichelt = Flug · Marken = Stärke · Portale bleiben verborgen bis zur Aufklärung. Die kurze Prognose gilt bei sofortigem Sturm."
	# Eine Zeile, damit der Schirm mit voller Ortstafel in 1600 × 900 passt.
	legende.add_theme_font_size_override("font_size", 13)

	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basis.add_child(rechts)
	var zug: VBoxContainer = _feld(rechts, "Trupps und Geister verlegen")
	_wahl = OptionButton.new()
	_wahl.name = "Auswahl"
	_wahl.fit_to_longest_item = false
	_wahl.item_selected.connect(func(_index: int) -> void: _zeige_vorschau())
	zug.add_child(_wahl)
	_vorschau = _text(zug, "Vorschau")
	var aktionen := HBoxContainer.new()
	zug.add_child(aktionen)
	_ziehen = _knopf(aktionen, "Ziehen", "Ziehen", _ziehe_auswahl)
	_abbruch = _knopf(aktionen, "Abbrechen", "Abbrechen", _abbrechen)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rechts.add_child(scroll)
	var vorrat := VBoxContainer.new()
	vorrat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vorrat)
	_aufklaerung = _text(vorrat, "Aufklaerung")
	_aufklaerung.add_theme_font_size_override("font_size", 16)
	_aufklaerung.modulate = StrategieWerte.EIGEN
	_text(vorrat, "BerichtTitel", &"Titel").text = "Kampfbericht"
	_bericht = _text(vorrat, "Kampfbericht")
	_maersche = VBoxContainer.new()
	vorrat.add_child(_maersche)
	_geister = _feld(vorrat, "Geister")
	_geister.name = "Geister"
	_erz = _text(vorrat, "Erz")
	_text(vorrat, "ErzHinweis", &"Hinweis").text = "Erz bezahlt Mauern, Türme, Geschützstellungen, Werkstatt und Truppaufpreise. Die Reparatur kostet 1 Erz je 5 fehlende Zustandspunkte."
	_versorgung = _text(vorrat, "Versorgung", &"Hinweis")
	_werkstatt = _knopf(vorrat, "WerkstattKaufen", "", kaufe_werkstatt)
	_werkstatt.add_theme_font_size_override("font_size", 16)
	_werkstatt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_angebote[SimWerte.KATAPULTE] = _text(vorrat, "KatapultAngebot", &"Hinweis")
	_angebote[SimWerte.MAGIER] = _text(vorrat, "MagierAngebot", &"Hinweis")
	_angebote[SimWerte.PRIESTER] = _text(vorrat, "PriesterAngebot", &"Hinweis")
	_angebote[SimWerte.GREIFENREITER] = _text(vorrat, "GreifenreiterAngebot", &"Hinweis")
	var wahl := HBoxContainer.new()
	vorrat.add_child(wahl)
	_produktion_art = OptionButton.new()
	_produktion_art.name = "ProduktionArt"
	_produktion_art.add_item(REIHUM)
	for art: String in SimWerte.ARTEN:
		_produktion_art.add_item(_art_name(art))
	_produktion_art.item_selected.connect(_produktion_gewaehlt)
	wahl.add_child(_produktion_art)
	_sammelpunkt = OptionButton.new()
	_sammelpunkt.name = "Sammelpunkt"
	_sammelpunkt.fit_to_longest_item = false
	_sammelpunkt.add_item(AKTIVE_LINIE)
	for orte: Array in SimWerte.LINIEN:
		for ort: String in orte:
			_sammelpunkte.append(ort)
			_sammelpunkt.add_item(ort)
	_sammelpunkte.append(SimWerte.BASIS)
	_sammelpunkt.add_item(SimWerte.BASIS)
	_sammelpunkt.item_selected.connect(_produktion_gewaehlt)
	wahl.add_child(_sammelpunkt)
	var siedlungswahl := HBoxContainer.new()
	siedlungswahl.visible = welt.werte.siedlungen
	vorrat.add_child(siedlungswahl)
	var titel: Label = _text(siedlungswahl, "HerkunftTitel", &"Hinweis")
	titel.text = "Herkunft"
	titel.autowrap_mode = TextServer.AUTOWRAP_OFF
	titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_herkunft = OptionButton.new()
	_herkunft.name = "Herkunft"
	_herkunft.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_herkunft.fit_to_longest_item = false
	_herkunft.tooltip_text = "Siedlung oder Basis. Bei Reihum wählt die Welt vor jedem Start."
	_herkunft.add_item("Automatisch")
	if welt.werte.belagerung:
		_herkuenfte.append(SimWerte.BASIS)
		_herkunft.add_item(SimWerte.BASIS)
	for ort in welt.front.siedlungen:
		if lieferbare_arten(welt, ort).is_empty():
			continue
		_herkuenfte.append(ort)
		_herkunft.add_item(ort)
	_herkunft.item_selected.connect(_produktion_gewaehlt)
	siedlungswahl.add_child(_herkunft)
	_produktion = _text(vorrat, "Produktion")
	_reserve = _text(vorrat, "Reserve")
	_wartend = VBoxContainer.new()
	_wartend.name = "Wartend"
	vorrat.add_child(_wartend)
	_rueckhalt = _text(vorrat, "Rueckhalt", &"Hinweis")

	var held: VBoxContainer = _feld(rechts, "Held")
	_held_status = _text(held, "HeldStatus")
	_energie_held = _text(held, "EnergieHeld")
	_text(held, "EnergieHinweis", &"Hinweis").text = "Energie gewinnt der Held in Räumen der Hölle und, weniger, beim Verteidigen. Sie bezahlt seine Stufen im Heldenbogen."
	_einsaetze = VBoxContainer.new()
	_einsaetze.name = "Einsaetze"
	held.add_child(_einsaetze)
	_knopf(held, "TagBeenden", "Tag beenden", beende_tag)

	_heldenbogen = Heldenbogen.new()
	_heldenbogen.name = "Heldenbogen"
	_heldenbogen.welt = welt
	_heldenbogen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_heldenbogen.aufstieg_gewaehlt.connect(steige_auf)
	_heldenbogen.attribut_gewaehlt.connect(verteile_attribut)
	_heldenbogen.talent_gewaehlt.connect(waehle_talent)
	_heldenbogen.anlegen_gewaehlt.connect(lege_an)
	alles.add_child(_heldenbogen)
	zeige_heldenbogen(false)


## Ein umrandetes Feld mit Titel. Liefert den Behälter für seinen Inhalt.
func _feld(elter: Node, titel: String) -> VBoxContainer:
	var feld := PanelContainer.new()
	feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elter.add_child(feld)
	var inhalt := VBoxContainer.new()
	feld.add_child(inhalt)
	_text(inhalt, "Titel", &"Titel").text = titel
	return inhalt


func _text(elter: Node, knoten_name: String, variante: StringName = &"") -> Label:
	var text := Label.new()
	text.name = knoten_name
	text.theme_type_variation = variante
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elter.add_child(text)
	return text


func _knopf(elter: Node, knoten_name: String, beschriftung: String, aktion: Callable) -> Button:
	var knopf := Button.new()
	knopf.name = knoten_name
	knopf.text = beschriftung
	knopf.pressed.connect(aktion)
	elter.add_child(knopf)
	return knopf
