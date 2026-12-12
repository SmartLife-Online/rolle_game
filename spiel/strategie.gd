class_name StrategieTeil
extends PanelContainer
## Der Strategie-Teil der Basis: die Frontabschnitte mit ihren Linien und der
## Prognose, dazu das Erz der Basis, die Versorgung, die Energie des Helden und
## die Wahl des Tages. Erz und Energie sind getrennte Währungen (Konzept 10). Ein Knopf oben
## wechselt zum Heldenbogen (heldenbogen.gd) und zurück. Dort steigt der Held auf,
## verteilt Punkte, wählt Talente und legt Gegenstände an.
##
## Alle Zahlen und Handlungen kommen aus der Welt (sim/welt.gd), der Bildschirm
## kennt keine Regel. Was nicht gilt, lehnt die Welt ab, und ihre Meldung steht
## unten im Bild. Das Aussehen kommt allein aus thema.tres, die Szene bindet es ein.
##
## Wer den Bildschirm einbettet, setzt `welt` vor add_child(), verbindet
## `einsatz_gewaehlt` und startet den Einsatz. Einsätze wie HoellenEinsatz melden
## ihren Ausgang selbst der Welt und lösen danach `beendet` aus. Bei diesem
## Signal ruft der Einbettende nur `aktualisiere()` auf. Meldet ein Einsatz
## seinen Ausgang nicht selbst, übernimmt das der Einbettende vor `aktualisiere()`.
## Ohne gesetzte Welt beginnt eine neue. Im Spiel bettet spiel.gd den Bildschirm ein.

## Der Spieler hat einen Einsatz aus Welt.optionen_held() gewählt. Die Welt ist noch unverändert.
signal einsatz_gewaehlt(option: Option)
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

var welt: Welt

var _kopf: Label
var _ansicht: Button
var _basis: VBoxContainer
var _heldenbogen: Heldenbogen
var _linien: Array[Label] = []
var _kraefte: Array[Label] = []
var _unterwegs: Array[Label] = []
var _lage: Array[Label] = []
var _prognosen: Array[Label] = []
var _erz: Label
var _anteil_befestigung: HSlider
var _anteil_befestigung_text: Label
var _energie_held: Label
var _versorgung: Label
var _reserve: Label
var _rueckhalt: Label
var _held_status: Label
var _einsaetze: VBoxContainer
var _meldung: Label
var _handlungsmeldung: String = ""
var _speicherfehler: String = ""


func _ready() -> void:
	if welt == null:
		var seed_wert: int = randi()
		print("Strategie-Teil gestartet, Welt mit Seed %d" % seed_wert)
		welt = Welt.new(SimWerte.new(), seed_wert, PROFIL, Welt.OHNE_BOT, 0)
	_baue()
	aktualisiere()


## Zeigt den Stand der Welt. Nach jeder Handlung von außen aufrufen, etwa nach einem gespielten Einsatz.
func aktualisiere() -> void:
	var laeuft: bool = welt.ende.is_empty()
	_zeige_kopf()
	for abschnitt in welt.front.abschnitte:
		var nummer: int = abschnitt.nummer
		_linien[nummer].text = _linien_text(abschnitt)
		_kraefte[nummer].text = "Eigene Truppen %d · Kirche %d · Befestigung %d" % [
				roundi(abschnitt.truppen_eigen), roundi(abschnitt.truppen_kirche), roundi(abschnitt.befestigung)]
		_unterwegs[nummer].text = _marsch_text(abschnitt)
		_unterwegs[nummer].visible = not _unterwegs[nummer].text.is_empty()
		_lage[nummer].text = _lage_text(abschnitt)
		_prognosen[nummer].text = "Prognose: %s" % prognose(abschnitt)
	_erz.text = "Erz der Basis: %s" % _zahl(welt.erz)
	_energie_held.text = "Eigene Energie des Helden: %s · Heldenstufe: %d" % [Heldenbogen.energie_text(welt.held.energie), welt.held.kraft]
	_versorgung.text = "Versorgung: %s von %s für den Produktionsstart (Einheit fertig nach %s)" % [
			_zahl(welt.versorgung), _zahl(welt.werte.einheit_kosten), _in_tagen(welt.werte.produktion_tage)]
	_reserve.text = "Fertige Einheiten in der Reserve: %d (je Stärke %d)" % [welt.reserve_einheiten, roundi(welt.werte.einheit_staerke)]
	_rueckhalt.text = "Rückhalt der Kirche: %s (unter %d liefert das Gebiet weniger)" % [
			_zahl(welt.rueckhalt), roundi(welt.werte.rueckhalt_schwelle)]
	if not laeuft:
		_held_status.text = "Die Welt ist beendet: %s." % ENDE_TEXTE.get(welt.ende, welt.ende)
	elif welt.held.regeneration > 0:
		_held_status.text = "Der Held regeneriert noch %s." % _tage(welt.held.regeneration)
	else:
		_held_status.text = "Der Held ist bereit: einen Einsatz wählen oder den Tag beenden."
	for knopf in _einsaetze.get_children():
		_einsaetze.remove_child(knopf)
		knopf.queue_free()
	for option in welt.optionen_held():
		# Warten ist „Tag beenden“.
		if option.art != "warten":
			_knopf(_einsaetze, "%s%d" % [option.art, option.ziel], _einsatz_text(option), waehle_einsatz.bind(option))
	_zeige_anteile()
	_heldenbogen.aktualisiere()
	aktualisiert.emit()


## Die Prognose der aktiven Linie als Spanne aus sichtbaren Kräften: die kürzere Zahl gilt,
## wenn das Heer vor dem Abschnitt heute stürmt, die längere, wenn nichts Neues geschieht.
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


func befestige(nummer: int, menge: float) -> void:
	_handle(welt.befestige(nummer, menge))


func weise_zu(nummer: int) -> void:
	_handle(welt.weise_zu(nummer))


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
func waehle_einsatz(option: Option) -> void:
	if einsatz_gewaehlt.get_connections().is_empty():
		melde("An diesen Bildschirm ist kein Einsatz angebunden, „%s“ lässt sich hier nicht spielen." % _einsatz_text(option))
		return
	melde("")
	einsatz_gewaehlt.emit(option)


## Zeigt die Meldung der Welt, leer nach einer Handlung, die galt, und danach den neuen Stand.
func _handle(meldung: String) -> void:
	melde(meldung)
	aktualisiere()


## Zeigt eine Meldung unten im Bild. Auch für den Einbettenden, etwa wenn ein Einsatz nicht beginnt.
func melde(meldung: String) -> void:
	_handlungsmeldung = meldung
	_zeige_meldungen()


## Ein erfolgreicher Schreibversuch entfernt nur die Meldung über den Spielstand.
func melde_speicherfehler(fehler: String) -> void:
	_speicherfehler = fehler
	_zeige_meldungen()


func _zeige_meldungen() -> void:
	_meldung.text = "\n".join(PackedStringArray([_handlungsmeldung, _speicherfehler])).strip_edges()


func _zeige_kopf() -> void:
	var ansicht: String = "Heldenbogen" if _heldenbogen.visible else "Basis"
	_kopf.text = ("%s · Tag %d · Seed %d" % [ansicht, welt.tag + 1, welt.seed_wert]) if welt.ende.is_empty() \
			else "%s · Ende nach %s · Seed %d" % [ansicht, _in_tagen(welt.tag), welt.seed_wert]


func _erz_je_befestigung() -> float:
	return welt.erz * (_anteil_befestigung.value / 100.0)


func _zeige_anteile() -> void:
	var menge: float = _erz_je_befestigung()
	_anteil_befestigung_text.text = "%d %% je „Befestigen“: %s Erz für %d Befestigung" % [
			roundi(_anteil_befestigung.value), _zahl(menge), roundi(menge * welt.werte.befestigung_je_erz)]


func _linien_text(abschnitt: Front.Abschnitt) -> String:
	var zeilen: PackedStringArray = []
	for linie in welt.werte.linien_je_abschnitt:
		var stand: String = "steht dahinter"
		if abschnitt.gefallen or linie < abschnitt.linie:
			stand = "gefallen"
		elif linie == abschnitt.linie:
			stand = "Zustand %s von 100" % _zahl(abschnitt.zustand)
		zeilen.append("Linie %d: %s" % [linie + 1, stand])
	return "\n".join(zeilen)


## Die Schlacht am Ankunftstag zählt schon. welt.tag zählt abgeschlossene Tage.
func _marsch_text(abschnitt: Front.Abschnitt) -> String:
	var gruppen: Dictionary[String, int] = {}
	var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
	for trupp in welt.front.trupps:
		if not trupp.unterwegs() or not trupp.zielort() in linien:
			continue
		var ziel: String = "Linie %d · Ankunft Tag %d" % [
				linien.find(trupp.zielort()) + 1, welt.tag + trupp.resttage(welt.werte)]
		gruppen[ziel] = gruppen.get(ziel, 0) + 1
	var zeilen: PackedStringArray = []
	for ziel: String in gruppen:
		var zahl: int = gruppen[ziel]
		zeilen.append("%d %s unterwegs zu %s" % [zahl, "Trupp" if zahl == 1 else "Trupps", ziel])
	return "\n".join(zeilen)


## Die sichtbaren Kräfte der Dämonen vor dem Abschnitt.
func _lage_text(abschnitt: Front.Abschnitt) -> String:
	var teile: PackedStringArray = ["Heer davor %d" % roundi(abschnitt.aufmarsch)]
	if abschnitt.sturm_tage > 0:
		teile.append("Sturm noch %s, Druck %d" % [_tage(abschnitt.sturm_tage), roundi(abschnitt.sturm_druck)])
	if abschnitt.durchbruch_tage > 0:
		teile.append("Durchbruch offen noch %s" % _tage(abschnitt.durchbruch_tage))
	if abschnitt.portale > 0:
		teile.append("Portale %d" % abschnitt.portale)
	return " · ".join(teile)


func _einsatz_text(option: Option) -> String:
	match option.art:
		"verteidigen":
			return "Abschnitt %d verteidigen (Durchbruch, bis %s Energie)" % [option.ziel + 1, _zahl(welt.werte.verteidigung_energie)]
		"energie":
			return "Energie und Erz gewinnen (Hölle, Tiefe %d)" % option.tiefe
	return str(option)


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
	alles.add_child(kopfzeile)
	_kopf = _text(kopfzeile, "Kopf", &"Ueberschrift")
	_kopf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ansicht = _knopf(kopfzeile, "Ansicht", "", func() -> void: zeige_heldenbogen(not _heldenbogen.visible))
	_ansicht.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_basis = VBoxContainer.new()
	_basis.name = "Basis"
	_basis.size_flags_vertical = Control.SIZE_EXPAND_FILL
	alles.add_child(_basis)
	var front := HBoxContainer.new()
	_basis.add_child(front)
	for abschnitt in welt.front.abschnitte:
		var nummer: int = abschnitt.nummer
		var feld: VBoxContainer = _feld(front, "Abschnitt %d" % (nummer + 1))
		_linien.append(_text(feld, "Linien%d" % nummer))
		_kraefte.append(_text(feld, "Kraefte%d" % nummer))
		_unterwegs.append(_text(feld, "Unterwegs%d" % nummer, &"Hinweis"))
		_lage.append(_text(feld, "Lage%d" % nummer))
		_prognosen.append(_text(feld, "Prognose%d" % nummer))
		var knoepfe := HBoxContainer.new()
		feld.add_child(knoepfe)
		_knopf(knoepfe, "Befestigen%d" % nummer, "Befestigen",
				func() -> void: befestige(nummer, _erz_je_befestigung()))
		_knopf(knoepfe, "Zuweisen%d" % nummer, "Einheit zuweisen", weise_zu.bind(nummer))
	_text(_basis, "Legende", &"Hinweis").text = "Die Prognose der aktiven Linie beruht auf sichtbaren Kräften. " \
			+ "Die kürzere Zahl rechnet einen sofortigen Sturm des sichtbaren Heers samt seinem Durchbruch ein. " \
			+ "Künftige Schübe, neue Portale und neue Durchbrüche ohne Sturm bleiben außen vor."
	var unten := HBoxContainer.new()
	unten.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_basis.add_child(unten)

	var basis: VBoxContainer = _feld(unten, "Erz der Basis")
	_erz = _text(basis, "Erz")
	_anteil_befestigung = _regler(basis, "AnteilBefestigung", 100.0)
	_anteil_befestigung_text = _text(basis, "AnteilBefestigungText", &"Hinweis")
	_text(basis, "ErzHinweis", &"Hinweis").text = "Erz bringt der Held aus Räumen der Hölle mit. Es bezahlt die Befestigung der Abschnitte."

	var versorgung: VBoxContainer = _feld(unten, "Versorgung")
	_versorgung = _text(versorgung, "Versorgung")
	_reserve = _text(versorgung, "Reserve")
	_rueckhalt = _text(versorgung, "Rueckhalt")

	var held: VBoxContainer = _feld(unten, "Held")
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

	_meldung = _text(alles, "Meldung", &"Meldung")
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


## Ein Regler von 0 bis 100 Prozent.
func _regler(elter: Node, knoten_name: String, start: float) -> HSlider:
	var regler := HSlider.new()
	regler.name = knoten_name
	regler.step = 5.0
	regler.value = start
	regler.value_changed.connect(func(_wert: float) -> void: _zeige_anteile())
	elter.add_child(regler)
	return regler
