class_name Welt
extends RefCounted
## Eine Spielwelt als Simulation: Front, Fürst, Kirche, Held, Versorgung,
## Rückhalt und Gerettete. Ohne Grafik und Szenenbaum, damit dieselben Regeln
## später im Spiel laufen. Die Zeit vergeht nur durch Handlungen und Tode.
##
## Eine Welt führt entweder der Bot mit spiele() oder, ohne Bot, das Spiel von außen:
##   optionen_held()               was der Held heute tun kann, leer während der Regeneration
##   fuehre_aus(option, ausgang)   führt einen Einsatz mit seinem gespielten Ausgang aus
##                                 (ohne die Regeln des Kerns samt Tageswechsel)
##   beende_tag()                  „Tag beenden“: der Tageswechsel, ohne Einsatz ein Wartetag
##                                 oder ein Tag der Regeneration
##   baue_mauer(), setze_reparatur(), tausche_platz(), weise_zu(), ziehe(), sende_offizier(), waehle_produktion(), steige_auf(), verteile_attribut(), waehle_talent(), lege_an()   kosten keine Zeit
## Jede dieser Handlungen liefert einen leeren Text, wenn sie gilt. Sonst liefert
## sie die Fehlermeldung und ändert die Welt nicht.

const EINSATZARTEN: Array[String] = ["verteidigen", "energie", "nachschub", "portal", "fuerst", "warten"]
const AUSGAENGE: Array[String] = ["erfolg", "misserfolg", "tod"]
## Strategie für eine Welt ohne Bot. Das Spiel führt sie von außen.
const OHNE_BOT: String = ""
## Ohne Bot gibt es nur die Einsätze aus Schritt 3 des Umsetzungsplans, die Hölle bis zu dieser Tiefe.
const OHNE_BOT_EINSAETZE: Array[String] = ["verteidigen", "energie", "warten"]
const OHNE_BOT_TIEFE: int = 1
## So viele Ursachen nennt der Abschlussbericht höchstens (Konzept 5).
const URSACHEN_IM_BERICHT: int = 3
## Ein Lagebild nennt je Abschnitt Verteidigung und Zustand, ab dieser Stelle
## folgt die Stärke der eigenen Trupps je Rolle (SimWerte.ROLLEN).
const LAGEBILD_ROLLEN: int = 2
const LAGEBILD_WERTE: int = LAGEBILD_ROLLEN + 6


## Ausgang eines gespielten Einsatzes, wie ihn das Spiel meldet.
class Ausgang:
	## Erst beim Abschluss werden die Raumänderungen und Befreiungen verbindlich.
	var hoelle: Hoelle
	var gruppen: Dictionary[Vector3i, int] = {}
	var offiziersraeume: Array[Vector3i] = []
	var legendenraum: Vector3i
	var offiziere_angekommen: Array[int] = []
	## "erfolg", "misserfolg" oder "tod".
	var art: String
	## Beute, die der Held bei der Rückkehr oder beim Tod trägt: Energie für ihn
	## selbst und Erz für die Basis. Ein Verteidigungseinsatz bringt nur Energie,
	## höchstens Welt.verteidigungsenergie().
	var energie: float
	var erz: float
	## Gegenstände, die der Held trägt (sim/gegenstand.gd). Ein Verteidigungseinsatz bringt keine.
	var funde: Array[Dictionary] = []
	## Befreite Menschen, die der Held aus der Hölle mitbringt. Höchstens die
	## Gefangenen zu Einsatzbeginn, ein Verteidigungseinsatz bringt keine.
	var befreite: int = 0
	var offiziere: int = 0
	## Kennung der befreiten Legende, die der Held mitbringt, leer ohne. Die Welt
	## nimmt nur eine verfügbare an (verfuegbare_legende()). Ein Verteidigungseinsatz bringt keine.
	var legende: String = ""
	## Was von der Beute am Thron angekommen ist. Die Welt trägt es ein, sobald sie den Ausgang verbucht.
	var energie_angekommen: float = 0.0
	var erz_angekommen: float = 0.0
	var befreite_angekommen: int = 0
	## Nummer des Offiziers, der am Thron angekommen ist, sonst 0.
	var offizier_angekommen: int = 0
	## Name der Legende, die am Thron angekommen ist, sonst leer.
	var legende_angekommen: String = ""

	func _init(ausgang_art: String, getragene_energie: float = 0.0, getragenes_erz: float = 0.0,
			getragene_funde: Array[Dictionary] = [], getragene_befreite: int = 0, getragene_offiziere: int = 0,
			getragene_legende: String = "") -> void:
		art = ausgang_art
		energie = getragene_energie
		erz = getragenes_erz
		funde = getragene_funde
		befreite = getragene_befreite
		offiziere = getragene_offiziere
		legende = getragene_legende


var werte: SimWerte
var rng := RandomNumberGenerator.new()
var seed_wert: int
var stufe: int
var profil: SimWerte.Profil
var tag: int = 0
var front: Front
var fuerst: Fuerst
var kirche: Kirche
var held: SimHeld
var hoelle: Hoelle
## Der Bot, der diese Welt führt. null in einer Welt, die das Spiel von außen führt.
var spieler: Bot
## Erz der Basis, die Währung der Front: bezahlt Befestigung. Die Währung des
## Helden ist seine eigene Energie (SimHeld.energie).
var erz: float = 0.0
## Erzbilanz der Welt ohne Startvorrat.
var erz_ertrag: float = 0.0
var erz_bau: float = 0.0
var erz_reparatur: float = 0.0
var erz_reiter: float = 0.0
var werkstatt: bool = false
var erz_werkstatt: float = 0.0
var erz_katapulte: float = 0.0
var katapulte_fertig: int = 0
var erz_magier: float = 0.0
var erz_priester: float = 0.0
var magier_fertig: int = 0
var priester_fertig: int = 0
var greifenreiter_fertig: int = 0
var erz_greifenreiter: float = 0.0
var vorwarnungen: int = 0
var vorlauf_tage: int = 0
## In Basis und Siedlungen verfügbare Trupps. Der Bot weist neue Trupps sofort zu.
var reserve_einheiten: int:
	set(_wert):
		push_error("reserve_einheiten wird aus front.trupps berechnet und kann nicht gesetzt werden.")
	get:
		return reserve_trupps().size()
var versorgung: float = 0.0
## Die nächste Wahl der Produktion, gesetzt mit waehle_produktion(). Sie gilt ab
## dem nächsten Produktionsstart und wiederholt sich. Ohne Art entstehen alle
## Arten reihum. Ohne Sammelpunkt weist der Bot den fertigen Trupp zu, ohne Bot
## zieht er zur aktiven eigenen Linie.
var produktion_art: String = ""
var produktion_sammelpunkt: String = ""
var produktion_herkunft: String = ""
var abbrueche: Array[String] = []
## Tatsächliche Kosten je Erstgewinn und Versorgung aus dem Kirchendorf über die Welt.
var gewinnkosten: Dictionary[String, float] = {}
var versorgung_kirchendorf: float = 0.0
var rueckhalt: float
## Nur ein neuer Höchststand kostet Rückhalt, auch beim Ausrüstungstausch.
var abgerechnete_augenhoehe: float = 1.0
var gerettete: float = 0.0
var verlorene: float = 0.0
## Menschen in Ketten in der Hölle. Sie speisen das Budget des Fürsten (budgetzuwachs()).
## Ohne das Gefangenenmodell (T59) gefallene Soldaten in Stärkepunkten.
var gefangene: float = 0.0
## Alle seit Beginn der Welt Verschleppten in Menschen, ohne den Anfangsvorrat.
## Anders als der Bestand sinkt die Zahl durch Befreiungen nicht.
var verschleppte: float = 0.0
## Die am letzten Spieltag Verschleppten.
var verschleppte_heute: float = 0.0
## Alle befreiten Menschen. Ohne das Gefangenenmodell (T59) die Stärke aller
## Befreiten, einschließlich der noch reisenden.
var befreite: float = 0.0
## Leer, solange die Welt läuft, sonst "thron", "sieg" oder "zeitlimit". Mit
## ungültigen Werten beginnt die Welt nicht: "werte", der Grund steht in `ursache`.
var ende: String = ""
## Größte Ursache des Endes, bei einer Niederlage aus den Verlusten des gebrochenen Abschnitts.
var ursache: String = ""
## Die größten Ursachen der Niederlage für den Abschlussbericht, die größte zuerst.
## Höchstens URSACHEN_IM_BERICHT, nur solche mit Mehrverlust. Leer ohne Niederlage.
var ursachen: Array[String] = []
var statistik: Dictionary[String, int] = {}
## Gefallene Linien am Ende jedes Tages, für den Stand zur Halbzeit.
var verlauf_linien := PackedInt32Array()
## Kampfbericht: die Ereignisse seit dem letzten Besuch der Basis, also seit der
## letzten Handlung, die Zeit kostet. Je Ereignis "tag" (wie im Bild gezählt, ab 1),
## "art" aus SimWerte.BERICHT_ARTEN, "ort", "wert", "vorteil" und "nachteil"
## (Front.melde()). Die nächste solche Handlung ersetzt ihn.
var bericht: Array[Dictionary] = []
## Mit den Regeln des Kerns: Der Einsatz des Tages ist vorbei, der Held steht am
## Thron, und erst beende_tag() lässt die Front rechnen.
var tag_offen: bool = false
## Die Verteidigung des offenen Tags, mit der die Front beim Tageswechsel
## rechnet: Abschnitt, Ausgang und Stärke. Ohne Verteidigung -1, leer und 0.
var verteidigt_ziel: int = -1
var verteidigt_ausgang: String = ""
var verteidigt_staerke: float = 0.0

## Laufende Produktionen: je Art, Sammelpunkt und Resttage, wie sie beim Start galten.
var _produktion: Array[Dictionary] = []
## Stelle der Art in SimWerte.ARTEN, mit der die Produktion reihum weitergeht.
var _produktion_folge: int = 0
var _lagebilder: Array[PackedFloat32Array] = []
var _linien_gefallen: int = 0
var _einsatz_abgebrochen: bool = false
## Die heute Verschleppten je Linie, für den Kampfbericht am Ende des Tags.
var _verschleppt_je_ort: Dictionary[String, float] = {}


func _init(sim_werte: SimWerte, welt_seed: int, profil_name: String, strategie: String, account_stufe: int,
		frontvariante: String = Bot.WIE_HEUTE) -> void:
	assert(sim_werte.profile.has(profil_name), "Unbekanntes Profil: %s" % profil_name)
	werte = sim_werte
	seed_wert = welt_seed
	if werte.kern:
		hoelle = Hoelle.new()
	rng.seed = welt_seed
	stufe = account_stufe
	profil = werte.profile[profil_name]
	front = Front.new(werte)
	front.schubvorschau = _schubvorschau
	for ort in front.gewinntag:
		gewinnkosten[ort] = 0.0
	held = SimHeld.new(werte, profil)
	var fuersten: Array = Fuerst.PERSOENLICHKEITEN.keys()
	var kirchen: Array = Kirche.PERSOENLICHKEITEN.keys()
	fuerst = Fuerst.new(rng, werte, fuersten[rng.randi_range(0, fuersten.size() - 1)])
	kirche = Kirche.new(rng, werte, kirchen[rng.randi_range(0, kirchen.size() - 1)])
	if strategie != OHNE_BOT:
		spieler = Bot.new(rng, werte, strategie, frontvariante)
	rueckhalt = werte.rueckhalt_start
	held.energie = 0.0 if werte.kern else werte.start_energie_held + stufe * werte.stufe_energie
	held.kraft = floori(stufe * werte.kraft_je_account_stufe)
	erz = stufe * werte.stufe_energie
	# "portal_tage" zählt an jedem Spieltag die offenen Portale, "offiziere" jeden Fund eines Offiziers.
	for schluessel: String in EINSATZARTEN + ["linien_gefallen", "portale_geoeffnet", "portale_geschlossen",
			"endkaempfe", "bitten", "abzuege", "aufstiege", "tage_regeneration", "tage_warten",
			"tiefe_1", "tiefe_2", "tiefe_3", "durchbrueche_geschlossen", "gegenstaende", "portal_tage", "offiziere"]:
		statistik[schluessel] = 0
	var fehler: String = werte.pruefe_gefangene()
	if fehler.is_empty():
		fehler = werte.pruefe_gesinnung()
	if fehler.is_empty() and werte.kern:
		fehler = werte.pruefe_stockwerke()
		if fehler.is_empty():
			fehler = werte.pruefe_kernfront()
	if not fehler.is_empty():
		push_error("Die Welt beginnt nicht: %s" % fehler)
		ende = "werte"
		ursache = fehler
	elif werte.gefangene_aktiv:
		gefangene = werte.gefangene_start
	if werte.kern and fehler.is_empty() and werte.legenden:
		hoelle.legendenraum = Hoelle.alvar(werte, seed_wert)
	if werte.kern and fehler.is_empty() and held.kraft > 0:
		_rechne_augenhoehe_ab()
	_lagebild_merken()
	fuerst.mische(self)
	# Die Verteidigung im ersten Lagebild gilt gegen die erste Mischung.
	_lagebilder.clear()
	_lagebild_merken()


## Der Bot spielt die Welt bis zum Ende.
func spiele() -> void:
	if spieler == null:
		push_error("Eine Welt ohne Bot spielt nicht von selbst, das Spiel führt sie von außen.")
		return
	if werte.kern and spieler.strategie != "untaetig":
		push_error("Der Bot kennt die Regeln des Kerns nicht, nur untaetig spielt damit.")
		return
	while ende.is_empty():
		if held.regeneration > 0:
			_regenerationstag()
			continue
		spieler.verwalte(self)
		# Der Bot wählt aus den Optionen von heute, eine zweite Prüfung kostet nur Laufzeit.
		_einsatz(spieler.waehle(self, optionen_held()), null)


## Was der Held heute tun kann. Leer, wenn die Welt beendet ist, der Held
## regeneriert oder der Einsatz des Tages schon vorbei ist.
func optionen_held() -> Array[Option]:
	var liste: Array[Option] = []
	if not ende.is_empty() or held.regeneration > 0 or tag_offen:
		return liste
	liste.append(Option.new("warten"))
	var tiefen: int = 3 if spieler != null and not werte.kern else OHNE_BOT_TIEFE
	for abschnitt in front.abschnitte:
		if abschnitt.gefallen:
			continue
		if _erlaubt("verteidigen") and abschnitt.durchbruch_tage > 0:
			liste.append(Option.new("verteidigen", abschnitt.nummer))
		if _erlaubt("portal") and abschnitt.portale > 0:
			liste.append(Option.new("portal", abschnitt.nummer, werte.portal_tiefe))
		if _erlaubt("nachschub") and abschnitt.aufmarsch >= werte.sturm_minimum:
			for tiefe in range(1, tiefen + 1):
				if held.energie >= uebergangskosten(tiefe):
					liste.append(Option.new("nachschub", abschnitt.nummer, tiefe))
	if _erlaubt("energie"):
		for tiefe in range(1, tiefen + 1):
			if held.energie >= uebergangskosten(tiefe):
				liste.append(Option.new("energie", -1, tiefe))
	if _erlaubt("fuerst") and held.taten >= werte.taten_fuer_sieg and held.energie >= uebergangskosten(3):
		liste.append(Option.new("fuerst", -1, 3))
	return liste


## Führt eine Option aus optionen_held() aus. Einen Einsatz, den das Spiel gespielt hat,
## begleitet sein Ausgang. Ohne Ausgang würfelt die Welt ihn aus, das gilt nur im Bot-Lauf.
func fuehre_aus(option: Option, gespielt: Ausgang = null) -> String:
	var fehler: String = _pruefe_einsatz(option, gespielt)
	if fehler.is_empty():
		_einsatz(option, gespielt)
	return fehler


## Nur der Abstieg gilt sofort. Der Einsatz läuft im neuen Stockwerk weiter.
func steige_ab(option: Option, stand: Hoelle) -> String:
	if stand == null or option == null or option.art != "energie":
		return "Der Abstieg braucht einen Hölleneinsatz mit Fortschritt."
	if not werte.kern or stand.stockwerk != hoelle.stockwerk or stand.tiefstes_stockwerk != hoelle.tiefstes_stockwerk:
		return "Falsches Stockwerk beim Abstieg: %d." % stand.stockwerk
	# Der laufende Einsatz behält seine Raumänderungen bis zum Abschluss.
	var zwischenstand := Ausgang.new("erfolg")
	zwischenstand.hoelle = hoelle.kopie()
	zwischenstand.hoelle.waechter_bis = stand.waechter_bis
	zwischenstand.hoelle.tiefste_reihe = stand.tiefste_reihe
	var fehler: String = _pruefe_einsatz(option, zwischenstand)
	if not fehler.is_empty():
		return fehler
	if stand.waechter_bis != stand.stockwerk or stand.stockwerk >= werte.stockwerke:
		return "Kein offener Abstieg in Stockwerk %d." % stand.stockwerk
	hoelle = zwischenstand.hoelle
	hoelle.pforte = Vector3i.ZERO
	hoelle.wartende = 0.0
	hoelle.stockwerk += 1
	hoelle.tiefstes_stockwerk = hoelle.stockwerk
	hoelle.tiefste_reihe = 0
	return ""


## Der gemeinsame Abschluss jedes Einsatzes, ob Erfolg, Tod oder Abbruch. Mit den
## Regeln des Kerns bleibt der Tag danach offen, und Kampfbericht und Front
## warten auf beende_tag().
func _einsatz(option: Option, gespielt: Ausgang) -> void:
	var bleibt_offen: bool = werte.kern and option.art != "warten"
	if not bleibt_offen:
		bericht.clear()
	statistik[option.art] += 1
	match option.art:
		"warten":
			statistik["tage_warten"] += 1
			tag_vergeht()
		"verteidigen":
			_verteidigen(front.abschnitte[option.ziel], gespielt)
		_:
			_hoellen_einsatz(option, gespielt)
	tag_offen = bleibt_offen and ende.is_empty()
	if spieler != null and ende.is_empty():
		spieler.haltung_setzen(self)


## „Tag beenden“: Nach dem Einsatz des Tages rechnet nur noch die Front. Ohne
## Einsatz wartet der Held. Regeneriert er, vergeht ein Tag der Regeneration.
func beende_tag() -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if tag_offen:
		_schliesse_offenen_tag()
		return ""
	if held.regeneration > 0:
		_regenerationstag()
		return ""
	return fuehre_aus(Option.new("warten"))


## Der Tageswechsel nach einem Einsatz, weder Wartetag noch Tag der Regeneration.
## Eine Verteidigung wirkt erst jetzt. Nach einem Tod am Durchbruch beginnt die
## Regeneration danach, im Kampf am Thron ist der Held also noch nicht geschwächt.
func _schliesse_offenen_tag() -> void:
	var ziel: int = verteidigt_ziel
	var ausgang: String = verteidigt_ausgang
	var staerke: float = verteidigt_staerke
	tag_offen = false
	verteidigt_ziel = -1
	verteidigt_ausgang = ""
	verteidigt_staerke = 0.0
	bericht.clear()
	if ziel < 0:
		tag_vergeht()
		return
	_verteidigungstag(front.abschnitte[ziel], ausgang, staerke)
	if not ende.is_empty():
		return
	if ausgang == "tod":
		held.regeneration = werte.tod_regeneration[0]
	elif ausgang == "erfolg":
		_schliesse_verteidigten_durchbruch(front.abschnitte[ziel])


## Ein Spieltag: Marsch, Entscheidungen von Fürst und Kirche, Schlacht, Versorgung und Evakuierung.
func tag_vergeht(erfolgreich_verteidigt: Front.Abschnitt = null) -> void:
	if spieler != null and spieler.frontvariante == Bot.FAUL:
		spieler.bauauftrag(self)
	if spieler != null:
		spieler.haltung_setzen(self)
	front.ereignisse.clear()
	front.marschiere()
	front.beschiesse_aufmarsch()
	fuerst.handle(self)
	kirche.tag(self)
	verschleppte_heute = 0.0
	_verschleppt_je_ort.clear()
	# Wo jetzt ein Durchbruch offen ist, rechnet die Schlacht heute seinen Schaden
	# ab. Verschleppt wird nur, wo dieser Schaden über 0 liegt.
	var schaden_vorher: Dictionary[Front.Abschnitt, float] = {}
	for abschnitt in front.abschnitte:
		if not abschnitt.gefallen and abschnitt.durchbruch_tage > 0:
			schaden_vorher[abschnitt] = abschnitt.ursachen["durchbrueche"]
	var gefallene: Array[Front.Abschnitt] = front.schlacht(grunddruck(), werte.grunddruck, fuerst.druckfaktor(self), rng)
	if werte.gefangene_aktiv:
		for abschnitt: Front.Abschnitt in schaden_vorher:
			if abschnitt.ursachen["durchbrueche"] <= schaden_vorher[abschnitt]:
				continue
			var menschen: float = abschnitt.bevoelkerung * werte.durchbruch_verschleppt
			abschnitt.bevoelkerung -= menschen
			verlorene += menschen
			_verschleppe(menschen, abschnitt.ort)
	if not gefallene.is_empty():
		_linien_fallen(gefallene, tag + 1)
	if ende.is_empty():
		_versorgen_und_evakuieren(null if erfolgreich_verteidigt in gefallene else erfolgreich_verteidigt)
		if werte.befestigungen:
			_mauern_am_abend()
	elif werte.siedlungen and werte.gesinnung:
		# Der letzte Kampftag hat keine Evakuierung oder Produktion mehr.
		for abschnitt in front.abschnitte:
			_gesinnung(abschnitt, 0.0)
	_lagebild_merken()
	verlauf_linien.append(_linien_gefallen)
	statistik["portal_tage"] += portale_offen()
	# Je Linie alle heute Verschleppten, auch wenn am selben Tag Befreite heimkehren.
	# Unter einem halben Menschen nennt der Bericht keinen.
	for ort: String in _verschleppt_je_ort:
		if _verschleppt_je_ort[ort] >= 0.5:
			front.melde("verschleppt", ort, _verschleppt_je_ort[ort])
	for ereignis in front.ereignisse:
		ereignis["tag"] = tag + 1
		bericht.append(ereignis)
	front.ereignisse.clear()
	var schub_bisher: int = schub()
	tag += 1
	if ende.is_empty() and tag >= werte.max_tage:
		ende = "zeitlimit"
	if ende.is_empty() and schub() != schub_bisher:
		fuerst.mische(self)
	if ende.is_empty() and werte.flieger:
		_warnungen_erfassen()
	if not ende.is_empty():
		for abschnitt in front.abschnitte:
			front.messende(abschnitt)


## Wahr, wenn der Kampfbericht einen neuen Sturm oder Durchbruch nennt.
func bericht_mit_sturm_oder_durchbruch() -> bool:
	for ereignis in bericht:
		if ereignis["art"] in ["sturm", "durchbruch"]:
			return true
	return false


## Nummer des laufenden Schubs. Mit jedem wächst der Grunddruck, und der Fürst mischt seine Heere neu.
func schub() -> int:
	return floori(float(tag) / werte.schub_intervall)


func grunddruck() -> float:
	return _grunddruck(schub())


func _grunddruck(nummer: int) -> float:
	return werte.grunddruck * (1.0 + werte.schub_wachstum * nummer)


func _schubvorschau(abschnitt: Front.Abschnitt, bild: Front.Sicht) -> void:
	var nummer: int = schub() + 1
	var wechsel: int = nummer * werte.schub_intervall
	var vorlauf: int = wechsel - tag
	if wechsel >= werte.max_tage or vorlauf > werte.fuerst_verzoegerung or not ende.is_empty() or abschnitt.gefallen:
		return
	bild.schub_tag = wechsel
	bild.schub_rolle = Front.leitrolle(fuerst.mischung(self, abschnitt.nummer, nummer, vorlauf))
	bild.schub_grunddruck = _grunddruck(nummer)


## Nur der Tageswechsel oder ein sofortiger Flug kann neue Sicht schaffen.
## Sichtabfragen selbst ändern weder Bericht noch Statistik.
func _warnungen_erfassen() -> void:
	var nummer: int = schub() + 1
	var vorlauf: int = nummer * werte.schub_intervall - tag
	if vorlauf > werte.fuerst_verzoegerung:
		return
	for abschnitt in front.abschnitte:
		if abschnitt.gewarnter_schub == nummer or not front.aufgeklaert(abschnitt.portalort):
			continue
		var bild: Front.Sicht = front.sicht(abschnitt)
		if bild.schub_rolle.is_empty():
			continue
		abschnitt.gewarnter_schub = nummer
		vorwarnungen += 1
		vorlauf_tage += vorlauf
		bericht.append({"art": "vorwarnung", "ort": abschnitt.portalort, "tag": tag, "wert": bild.schub_grunddruck,
				"rolle": bild.schub_rolle, "wechsel": bild.schub_tag, "vorteil": PackedStringArray(), "nachteil": PackedStringArray()})


## So viel wächst das Budget des Fürsten am nächsten Tag: zum festen Anteil und
## mit den Gefangenen, gemessen am Anfangsvorrat (Plan 4d, Budget des Fürsten).
func budgetzuwachs() -> float:
	if not werte.gefangene_aktiv:
		return werte.fuerst_budgettakt()
	return werte.fuerst_budgettakt() * (werte.fuerst_budget_fest + werte.fuerst_budget_variabel * gefangene / werte.gefangene_start)


## Rundungsreste aus früheren Verschleppungen bleiben auch nach Befreiungen
## erhalten. Deshalb zählt für die Toleranz der gesamte bisherige Bestand.
func _vorratstoleranz() -> float:
	return maxf(gefangene, werte.gefangene_start + verschleppte) * 1e-12


## Gruppen bleiben reserviert, auch wenn der Held ihren Raum nicht räumt.
func freier_vorrat() -> float:
	var frei: float = gefangene
	if werte.kern:
		frei -= hoelle.wartende
		for anzahl: int in hoelle.gruppen.values():
			frei -= anzahl
		if frei < 0.0 and frei >= -_vorratstoleranz():
			return 0.0
	return frei


## Ganze Menschen für neue Gruppen.
func befreibare() -> int:
	if not (werte.gefangene_aktiv and werte.befreite_aktiv):
		return 0
	var frei: float = freier_vorrat()
	if werte.kern:
		var grenze: int = ceili(frei)
		if grenze - frei <= _vorratstoleranz():
			return mini(grenze, floori(gefangene))
	return floori(frei)


## Stärke der Trupps, die aus der Versorgung dieser Zahl befreiter Menschen entstehen können.
func staerke_aus_befreiten(menschen: float) -> float:
	return menschen * werte.versorgung_je_befreitem * werte.einheit_staerke / werte.einheit_kosten


## Energie für den Weg in diese Tiefe. Mit den Regeln des Kerns kostet er keine.
func uebergangskosten(tiefe: int) -> float:
	if werte.kern:
		return 0.0
	return werte.uebergang_kosten[tiefe] * maxf(0.0, 1.0 - stufe * werte.stufe_uebergang_rabatt)


func portale_offen() -> int:
	var anzahl: int = 0
	for abschnitt in front.abschnitte:
		anzahl += abschnitt.portale
	return anzahl


func linien_gefallen() -> int:
	return _linien_gefallen


## Verteidigung, Zustand und Stärke der eigenen Rollen je Abschnitt, wie sie vor `tage` Tagen waren.
func lagebild_vor(tage: int) -> PackedFloat32Array:
	return _lagebilder[maxi(0, _lagebilder.size() - 1 - tage)]


## Legt die Mischung der Dämonen vor einem Abschnitt fest, Anteil je Rolle. Sie
## gilt für den ganzen Druck dort, bis der Fürst mit dem nächsten Schub neu mischt.
func setze_mischung(nummer: int, anteile: Dictionary) -> String:
	if nummer < 0 or nummer >= front.abschnitte.size():
		return "Es gibt keinen Abschnitt %d." % nummer
	var fehler: String = front.pruefe_mischung(anteile)
	if not fehler.is_empty():
		return fehler
	var mischung: Dictionary[String, float] = front.abschnitte[nummer].mischung
	for rolle in front.rollen:
		mischung[rolle] = anteile[rolle]
	return ""


func reserve_trupps() -> Array[Trupp]:
	var reserve: Array[Trupp] = []
	for trupp in front.trupps:
		if not trupp.unterwegs() and (trupp.ort == SimWerte.BASIS or SimWerte.SIEDLUNGEN.has(trupp.ort)):
			reserve.append(trupp)
	return reserve


func hat_produktion() -> bool:
	return not werte.siedlungen or front.gehalten(SimWerte.STADT) or front.gehalten(SimWerte.KIRCHENDORF) \
			or (werte.flieger and front.gehalten(SimWerte.GREIFENHORST)) \
			or (werte.magie and (front.gehalten(SimWerte.KLOSTER) or front.gehalten(SimWerte.MAGIERSCHULE)))


## Welche Art eine Herkunft grundsätzlich liefert, auch für eine inzwischen pausierte Wahl.
func liefert(ort: String, art: String) -> bool:
	if art not in front.arten:
		return false
	if art in SimWerte.SPEZIALORTE:
		return ort == SimWerte.SPEZIALORTE[art] and front.siedlungen.has(ort)
	if art == SimWerte.KATAPULTE:
		return ort == SimWerte.BASIS
	if not werte.siedlungen:
		return ort == SimWerte.BASIS
	if art == SimWerte.REITER:
		return ort == SimWerte.GESTUET
	return front.siedlungen.has(ort) and ort in [SimWerte.DORF, SimWerte.STADT, SimWerte.KIRCHENDORF]


func kaufe_werkstatt() -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not werte.belagerung:
		return "Belagerung ist abgeschaltet."
	if werkstatt:
		return "Die Basis hat schon eine Werkstatt."
	if werte.siedlungen and not front.gehalten(SimWerte.STADT):
		return "Mit der eigenen Stadt ist die Werkstatt verloren."
	if not is_finite(erz) or erz < werte.werkstatt_erz - SimWerte.ERZ_TOLERANZ:
		return "Die Werkstatt kostet %s Erz, die Basis hat nur %s." % [werte.werkstatt_erz, erz]
	werkstatt = true
	erz_werkstatt = werte.werkstatt_erz
	erz = maxf(0.0, erz - erz_werkstatt)
	return ""


class Angebot:
	var art: String
	var herkunft: String = ""
	var versorgung: float
	var erz: float
	var erz_fehlt: bool = false
	var sperrgrund: String = ""


func _pruefe_sammelpunkt(ort: String) -> String:
	if not ort.is_empty() and ort != produktion_sammelpunkt and not front.gehalten(ort):
		return "Der Sammelpunkt %s ist unbekannt oder gesperrt." % ort
	return ""


## Ein Auftrag kann schon vor dem Ansparen der Versorgung gewählt werden.
## Erst beim Start wird beides abgebucht. Ein verlorener Sammelpunkt bleibt
## für bestehende Aufträge gültig, die fertigen Trupps warten dann am Ort.
func angebot(art: String, sammelpunkt: String = "", herkunft: String = "") -> Angebot:
	var wahl := Angebot.new()
	wahl.art = art
	wahl.versorgung = werte.einheit_kosten
	wahl.erz = werte.erzkosten(art)
	wahl.sperrgrund = _pruefe_sammelpunkt(sammelpunkt)
	if not wahl.sperrgrund.is_empty():
		return wahl
	if not SimWerte.ARTEN.has(art):
		wahl.sperrgrund = "Unbekannte Art: %s." % art
	elif art not in front.arten:
		wahl.sperrgrund = "Die Art %s ist abgeschaltet." % art
	elif art in SimWerte.SPEZIALORTE and (not is_finite(wahl.erz) or wahl.erz <= SimWerte.ERZ_TOLERANZ):
		wahl.sperrgrund = "Ungültiger Erzaufpreis für %s." % art
	elif art == SimWerte.GREIFENREITER and SimWerte.SIEDLUNGEN.has(sammelpunkt) and sammelpunkt != SimWerte.GREIFENHORST:
		wahl.sperrgrund = "Greifenreiter warten nur am Horst oder in der Basis."
	elif art == SimWerte.KATAPULTE and not werkstatt:
		wahl.sperrgrund = "Mit der eigenen Stadt ist die Werkstatt verloren." if werte.siedlungen and not front.gehalten(SimWerte.STADT) \
				else "Katapulte brauchen eine Werkstatt in der Basis."
	elif not is_finite(erz):
		wahl.sperrgrund = "Ungültiger Erzvorrat der Basis."
	elif not herkunft.is_empty() and not liefert(herkunft, art):
		wahl.sperrgrund = "%s liefert die gewählte Art nicht." % herkunft
	elif not herkunft.is_empty() and not front.gehalten(herkunft):
		wahl.sperrgrund = "%s gehört der Kirche." % herkunft if front.verblieben(herkunft) else "%s ist verloren." % herkunft
	else:
		wahl.herkunft = herkunft if not herkunft.is_empty() else _automatische_herkunft(art, sammelpunkt)
		if wahl.herkunft.is_empty():
			wahl.sperrgrund = "Ohne Gestüt gibt es keine Reiter mehr." if art == SimWerte.REITER \
					else "Keine geeignete Siedlung erreicht den Sammelpunkt."
			if art == SimWerte.GREIFENREITER:
				wahl.sperrgrund = "Greifenreiter brauchen einen gewonnenen Greifenhorst."
			elif art in SimWerte.SPEZIALORTE:
				wahl.sperrgrund = "Magier brauchen eine gewonnene Magierschule." if art == SimWerte.MAGIER \
						else "Priester brauchen ein gewonnenes Kloster."
		elif erz < wahl.erz - SimWerte.ERZ_TOLERANZ:
			wahl.erz_fehlt = true
			wahl.sperrgrund = "Ein Trupp dieser Art kostet %s Erz, die Basis hat nur %s." % [wahl.erz, erz]
	return wahl


func herkunft_fuer(art: String) -> String:
	return angebot(art, produktion_sammelpunkt, produktion_herkunft).herkunft


func _automatische_herkunft(art: String, sammelpunkt: String) -> String:
	if art in SimWerte.SPEZIALORTE:
		var ort: String = SimWerte.SPEZIALORTE[art]
		return ort if front.gehalten(ort) else ""
	if art == SimWerte.KATAPULTE or not werte.siedlungen:
		return SimWerte.BASIS
	if art == SimWerte.REITER:
		return SimWerte.GESTUET if front.gehalten(SimWerte.GESTUET) else ""
	var ziel: String = sammelpunkt
	if not front.gehalten(ziel):
		ziel = front.abschnitte[0].ort
	var beste: String = ""
	var minimum: int = 0
	for ort in front.siedlungen:
		if not liefert(ort, art) or not front.gehalten(ort):
			continue
		var weg: Array[String] = front.weg(ort, ziel)
		if weg.is_empty() and ort != ziel:
			continue
		var tage: int = 0
		var von: String = ort
		for nach in weg:
			tage += werte.nachbarn[von][nach]
			von = nach
		if beste.is_empty() or tage < minimum:
			beste = ort
			minimum = tage
	return beste


## Wählt Art und Sammelpunkt für die nächsten Produktionsstarts. Eine leere Art
## heißt alle Arten reihum. Ohne Sammelpunkt weist der Bot den fertigen Trupp
## zu, ohne Bot zieht er zur aktiven eigenen Linie.
## Laufende Produktionen behalten, was bei ihrem Start galt.
## Geprüft wird nur, was sich ändert: Ein schon gewählter, inzwischen verlorener
## Sammelpunkt, eine schon gewählte, verlorene Herkunft oder eine schon gewählte,
## zu teure Art blockiert die Änderung der anderen nicht. Eine verlorene Herkunft
## bleibt als pausierte Wahl stehen, bis der Spieler eine andere wählt.
func waehle_produktion(art: String, sammelpunkt: String = "", herkunft: String = "") -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	var fehler: String = _pruefe_sammelpunkt(sammelpunkt)
	if not fehler.is_empty():
		return fehler
	var pausiert: bool = not herkunft.is_empty() and herkunft == produktion_herkunft \
			and not front.gehalten(herkunft) and liefert(herkunft, art)
	if art.is_empty():
		if not herkunft.is_empty():
			return "Eine feste Herkunft braucht eine Art."
	elif art == SimWerte.GREIFENREITER and SimWerte.SIEDLUNGEN.has(sammelpunkt) and sammelpunkt != SimWerte.GREIFENHORST:
		return angebot(art, sammelpunkt, herkunft).sperrgrund
	elif art != produktion_art or herkunft != produktion_herkunft:
		var wahl: Angebot = angebot(art, sammelpunkt, herkunft)
		if not wahl.sperrgrund.is_empty() and not pausiert and not (art == produktion_art and wahl.erz_fehlt):
			return wahl.sperrgrund
	if not hat_produktion() and not pausiert and (spieler == null or not art.is_empty()):
		return "Keine Produktion möglich. Stadt und Gestüt sind verloren."
	produktion_herkunft = herkunft
	produktion_art = art
	produktion_sammelpunkt = sammelpunkt
	return ""


## Die Art, mit der die nächste Produktion beginnt: die gewählte oder reihum die
## nächste, die das Erz der Basis bezahlt. Leer, solange die gewählte zu teuer ist.
func naechste_art() -> String:
	var wahl: Angebot = naechstes_angebot()
	return wahl.art if wahl.sperrgrund.is_empty() else ""


func naechstes_angebot() -> Angebot:
	if not produktion_art.is_empty():
		return angebot(produktion_art, produktion_sammelpunkt, produktion_herkunft)
	var arten: Array[String] = front.arten
	var wahl: Angebot
	for i in arten.size():
		var art: String = arten[(_produktion_folge + i) % arten.size()]
		wahl = angebot(art, produktion_sammelpunkt)
		if wahl.sperrgrund.is_empty():
			break
	return wahl


## Abgebrochene Aufträge und Gründe für eine Pause oder wartende Trupps.
func produktion_meldung() -> String:
	var meldungen: PackedStringArray = []
	for ort in abbrueche:
		if ort == SimWerte.BASIS:
			meldungen.append("Katapultauftrag abgebrochen, weil mit der Stadt die Werkstatt verloren ist.")
		else:
			meldungen.append("Produktion abgebrochen, weil %s verloren ist." % ort)
	if not werte.versorgung_aktiv or not ende.is_empty():
		return " ".join(meldungen)
	if not hat_produktion():
		meldungen.append("Keine Produktion möglich. Stadt und Gestüt sind verloren. Ohne Gestüt gibt es keine Reiter mehr.")
		if not produktion_herkunft.is_empty():
			meldungen.append(naechstes_angebot().sperrgrund)
		return " ".join(meldungen)
	var wahl: Angebot = naechstes_angebot()
	if wahl.erz_fehlt:
		meldungen.append("Die Produktion pausiert: Ein Trupp der gewählten Art kostet %s Erz, die Basis hat nur %s." % [wahl.erz, erz])
	elif not wahl.sperrgrund.is_empty():
		meldungen.append("Die Produktion pausiert. " + wahl.sperrgrund)
	if not produktion_sammelpunkt.is_empty() and not front.gehalten(produktion_sammelpunkt):
		meldungen.append("Der Sammelpunkt %s ist verloren: Neue Trupps warten am Herkunftsort, bis ein neuer gewählt ist." % produktion_sammelpunkt)
	return " ".join(meldungen)


## Laufende Produktionen, die älteste zuerst: je "art", "herkunft", "sammelpunkt" und "tage" bis zum fertigen Trupp.
func laufende_produktion() -> Array[Dictionary]:
	return _produktion.duplicate(true)


func _pruefe_bauort(ort: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not werte.befestigungen:
		return "Befestigungen sind abgeschaltet."
	if not front.mauern.has(ort) or not front.gehalten(ort):
		return "%s ist keine gehaltene Linie." % ort
	return ""


func baue_mauer(ort: String) -> String:
	return _baue(ort, "Mauer")


func baue_stellung(ort: String) -> String:
	return _baue(ort, "Geschützstellung")


func baue_turm(ort: String) -> String:
	return _baue(ort, "Turm")


func _baue(ort: String, name_bau: String) -> String:
	var fehler: String = _pruefe_bauort(ort)
	if not fehler.is_empty():
		return fehler
	var bau: Front.Befestigung = front.mauern[ort]
	if name_bau == "Geschützstellung":
		if not werte.belagerung:
			return "Belagerung ist abgeschaltet."
		bau = front.stellungen[ort]
	elif name_bau == "Turm":
		if not werte.flieger:
			return "Flieger sind abgeschaltet."
		bau = front.tuerme[ort]
	if bau.bautage > 0:
		return "%s wird bereits gebaut." % name_bau
	if bau.stufe == werte.mauer_kosten.size():
		return "%s hat schon die höchste Stufe." % name_bau
	var kosten: int = werte.mauer_kosten[bau.stufe]
	if not is_finite(erz):
		return "Ungültiger Erzvorrat der Basis."
	if erz < kosten - SimWerte.ERZ_TOLERANZ:
		return "%s kostet %d Erz, die Basis hat nur %s." % [name_bau, kosten, erz]
	erz = maxf(0.0, erz - kosten)
	erz_bau += kosten
	bau.bautage = SimWerte.MAUER_TAGE
	return ""


func setze_haltung(ort: String, haltung: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not werte.haltung:
		return "Die Haltung ist abgeschaltet."
	if haltung not in [SimWerte.FELD, SimWerte.RESERVE]:
		return "Unbekannte Haltung: %s." % haltung
	if not front.mauern.has(ort) or not front.gehalten(ort):
		return "%s ist keine gehaltene Linie." % ort
	var mauer: Front.Mauer = front.mauern[ort]
	mauer.haltung = haltung
	if haltung == SimWerte.FELD:
		mauer.berechtigt.clear()
	return ""


func setze_reparatur(ort: String, aktiv: bool) -> String:
	var fehler: String = _pruefe_bauort(ort)
	if not fehler.is_empty():
		return fehler
	front.mauern[ort].reparatur = aktiv
	return ""


func tausche_platz(ort: String, platz: int, trupp: Trupp, stellung: bool = false, turm: bool = false) -> String:
	var fehler: String = _pruefe_bauort(ort)
	if not fehler.is_empty():
		return fehler
	if stellung and turm:
		return "Nur ein Zielgebäude wählen."
	if stellung and not werte.belagerung:
		return "Belagerung ist abgeschaltet."
	if turm and not werte.flieger:
		return "Flieger sind abgeschaltet."
	var bau: Front.Befestigung = front.stellungen[ort] if stellung else front.mauern[ort]
	if turm:
		bau = front.tuerme[ort]
	if trupp == null or trupp not in front.trupps or not trupp.steht_in(ort) or trupp.art not in bau.arten():
		if turm:
			return "Auf den Turm dürfen nur anwesende Fernkämpfer und Greifenreiter."
		return "Auf die Geschützstellung dürfen nur anwesende Katapulte." if stellung \
				else "Auf die Mauer dürfen nur anwesende Soldaten, Bogenschützen, Magier und Priester."
	if platz < 0 or platz >= bau.plaetze() or platz > bau.besatzung.size():
		return "Kein Platz mit Nummer %d." % platz
	var bisher: Front.Befestigung = front.platz_von(trupp)
	if bisher == bau:
		return "Dieser Trupp besetzt schon einen Platz."
	var frei: bool = platz == bau.besatzung.size()
	if bisher != null and not frei and bau.besatzung[platz].art not in bisher.arten():
		return "Der andere Trupp darf den bisherigen Platz nicht beziehen."
	if bisher != null:
		if frei:
			bisher.besatzung.erase(trupp)
		else:
			bisher.besatzung[bisher.besatzung.find(trupp)] = bau.besatzung[platz]
	front.mauern[ort].berechtigt.erase(trupp)
	if frei:
		bau.besatzung.append(trupp)
	else:
		bau.besatzung[platz] = trupp
	front.besetze(ort)
	return ""


## Erst zahlt die Produktion ihre Aufpreise. Danach reparieren wir
## in Kartenreihenfolge und schließen den Bautag mit der bisherigen Stufe ab.
func _mauern_am_abend() -> void:
	for ort in front.mauern:
		var mauer: Front.Mauer = front.mauern[ort]
		var fertig: bool = false
		for bau: Front.Befestigung in [mauer, front.stellungen[ort], front.tuerme[ort]]:
			if bau.stufe > 0 and mauer.reparatur:
				var fehlend: float = 100.0 - bau.zustand
				var kosten: float = minf(floorf(erz + SimWerte.ERZ_TOLERANZ), floorf(fehlend / SimWerte.REPARATUR_JE_ERZ))
				erz = maxf(0.0, erz - kosten)
				erz_reparatur += kosten
				bau.zustand += kosten * SimWerte.REPARATUR_JE_ERZ
			if bau.bautage > 0:
				bau.bautag()
				if bau.bautage == 0:
					fertig = true
		if fertig:
			front.besetze(ort)


## Nur für die Referenz mit --ohne befestigungen.
func befestige(nummer: int, menge: float) -> String:
	if werte.befestigungen:
		return "An dieser Linie kann nur eine Mauer gebaut werden."
	var fehler: String = _pruefe_abschnitt(nummer)
	if not fehler.is_empty():
		return fehler
	if not _ist_menge(menge) or menge <= 0.0:
		return "Befestigen braucht eine Menge Erz über 0, nicht %s." % menge
	if menge > erz:
		return "Befestigen mit %s Erz geht nicht, die Basis hat nur %s." % [menge, erz]
	front.abschnitte[nummer].befestigung += menge * werte.befestigung_je_erz
	erz -= menge
	erz_bau += menge
	return ""


## Weist eine fertige Einheit aus der Reserve einem Abschnitt zu.
func weise_zu(nummer: int) -> String:
	var fehler: String = _pruefe_abschnitt(nummer)
	if not fehler.is_empty():
		return fehler
	var reserve: Array[Trupp] = reserve_trupps()
	if reserve.is_empty():
		return "In der Reserve wartet keine Einheit."
	return ziehe([reserve[0]], front.abschnitte[nummer].ort)


func trupps_in(ort: String) -> Array[Trupp]:
	var anwesend: Array[Trupp] = []
	for trupp in front.trupps:
		if trupp.steht_in(ort):
			anwesend.append(trupp)
	return anwesend


## Ein Trupp oder alle eines Orts über trupps_in(). Erst nach der letzten
## Prüfung aufbrechen, damit ein ungültiger Befehl niemanden bewegt.
func ziehe(trupps: Array[Trupp], ziel: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if trupps.is_empty():
		return "Es fehlt ein Trupp."
	if not front.gehalten(ziel) and not (werte.flieger and front.aufklaerungsort(ziel)):
		return "Das Ziel %s ist unbekannt oder gesperrt." % ziel
	var geprueft: Dictionary[Trupp, Array] = {}
	for trupp in trupps:
		if trupp == null or not trupp in front.trupps:
			return "Dieser Trupp gehört nicht zur Welt."
		if trupp.unterwegs():
			return "Dieser Trupp ist bereits unterwegs."
		if trupp in geprueft or trupp.ort != trupps[0].ort:
			return "Ein Zug braucht verschiedene Trupps am selben Ort."
		if not trupp.gueltige_werte() or trupp.art not in front.arten \
				or (trupp.art == SimWerte.GREIFENREITER and trupp.tempo != werte.tempo(trupp.art)):
			return "Art, Stärke oder Tempo des Trupps ist ungültig."
		var route: Array[String] = front.route_fuer(trupp, ziel)
		if route.is_empty():
			if not front.gehalten(ziel):
				return "Das Ziel %s ist unbekannt oder gesperrt." % ziel
			return "Kein Weg von %s nach %s." % [trupp.ort, ziel]
		geprueft[trupp] = route
	var start: String = trupps[0].ort
	for trupp in trupps:
		if front.mauern.has(start):
			front.mauern[start].berechtigt.erase(trupp)
			front.mauern[start].besatzung.erase(trupp)
			front.stellungen[start].besatzung.erase(trupp)
			front.tuerme[start].besatzung.erase(trupp)
		if trupp.reisetage(werte, geprueft[trupp]) > 0:
			trupp.weg = geprueft[trupp]
			if trupp.art == SimWerte.GREIFENREITER:
				trupp.vom_vorfeld = front.aufklaerungsort(start, true)
		else:
			trupp.ankommen(ziel)
	if front.mauern.has(start):
		front.besetze(start)
	if not werte.reisezeit and front.mauern.has(ziel):
		front.besetze(ziel)
	if not werte.reisezeit and werte.flieger and front.aufklaerungsort(ziel):
		_warnungen_erfassen()
	return ""


func sende_legende(ziel: String) -> String:
	var legende: Front.Legende = front.legende
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not werte.legenden or legende.ort.is_empty():
		return "Kein Kamerad verfügbar."
	if legende.unterwegs() or legende.ort == ziel:
		return "%s ist bereits unterwegs oder am Ziel." % legende.name
	if ziel != SimWerte.BASIS and not (front.mauern.has(ziel) and front.gehalten(ziel)):
		return "Das Ziel %s ist weder eine gehaltene Linie noch die Basis." % ziel
	var route: Array[String] = front.weg(legende.ort, ziel)
	if route.is_empty():
		return "Kein Weg von %s nach %s." % [legende.ort, ziel]
	legende.schutztage = 0
	if werte.reisezeit:
		legende.weg = route
	else:
		legende.ankommen(ziel)
	return ""


## Die Legende, die ein Fund heute befreien kann, sonst leer. Es gibt eine
## einzige Figur: Verfügbar ist sie mit Legenden in der Welt, solange sie in
## Ketten liegt, ob unentdeckt oder erneut gefangen (Plan 4d, Geister).
func verfuegbare_legende() -> String:
	if not werte.legenden or not front.legende.ort.is_empty():
		return ""
	return front.legende.name


## Offiziere, die am Thron auf ihre Zuweisung warten.
func wartende_offiziere() -> Array[Offizier]:
	var wartend: Array[Offizier] = []
	for offizier in front.offiziere:
		if offizier.fuehrt(SimWerte.BASIS):
			wartend.append(offizier)
	return wartend


## Schickt einen Offizier an eine gehaltene Linie oder zurück zum Thron. Das Ziel
## ist ab dem Abmarsch für ihn reserviert. Je Frontort führt höchstens einer.
func sende_offizier(offizier: Offizier, ziel: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if offizier == null or not offizier in front.offiziere:
		return "Dieser Offizier gehört nicht zur Welt."
	if offizier.in_ketten:
		return "Offizier %d liegt in Ketten." % offizier.nummer
	if offizier.unterwegs():
		return "Offizier %d ist bereits unterwegs." % offizier.nummer
	if ziel != SimWerte.BASIS and not (front.mauern.has(ziel) and front.gehalten(ziel)):
		return "Das Ziel %s ist weder eine gehaltene Linie noch die Basis." % ziel
	if offizier.ort == ziel:
		return "Offizier %d steht bereits in %s." % [offizier.nummer, ziel]
	var anderer: Offizier = front.belegt_von(ziel, offizier)
	if anderer != null:
		if anderer.fuehrt(ziel):
			return "%s führt bereits Offizier %d." % [ziel, anderer.nummer]
		return "%s ist bereits für Offizier %d reserviert." % [ziel, anderer.nummer]
	var route: Array[String] = front.weg(offizier.ort, ziel)
	if route.is_empty():
		return "Kein Weg von %s nach %s." % [offizier.ort, ziel]
	if werte.reisezeit:
		offizier.weg = route
	else:
		offizier.ankommen(ziel)
	return ""


func steige_auf(reserve: float = 0.0) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not _ist_menge(reserve):
		return "Die Energiereserve muss endlich und mindestens 0 sein (angegeben: %s)." % reserve
	var kosten: float = held.aufstiegskosten()
	if not is_finite(kosten) or kosten <= 0.0:
		return "Aufstiegskosten müssen endlich und größer als 0 sein (berechnet: %s)." % kosten
	if not held.hat_aufstiegsenergie(kosten, reserve):
		return "Ein Aufstieg kostet %s eigene Energie, verfügbar sind %s." % [kosten, maxf(0.0, held.energie - reserve)]
	if not is_finite(held.energie) or held.energie - kosten == held.energie:
		return "Die Aufstiegskosten %s lassen sich von %s Energie nicht abbuchen." % [kosten, held.energie]
	if held.kraft >= SimHeld.MAX_KRAFT:
		return "Die Attributpunkte einer weiteren Heldenstufe sind zu groß."
	held.energie = maxf(reserve, held.energie - kosten)
	held.kraft += 1
	if werte.kern:
		_rechne_augenhoehe_ab()
	else:
		rueckhalt = maxf(0.0, rueckhalt - werte.kraft_rueckhalt)
	statistik["aufstiege"] += 1
	return ""


func verteile_attribut(name_attribut: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not held.attribute.has(name_attribut):
		return "Unbekanntes Attribut: %s." % name_attribut
	if held.freie_attributpunkte() <= 0:
		return "Der Held hat keinen freien Attributpunkt."
	held.attribute[name_attribut] += 1
	if werte.kern:
		_rechne_augenhoehe_ab()
	return ""


## Nimmt für einen freien Talentpunkt das nächste Talent des Zweigs.
func waehle_talent(zweig: String) -> String:
	var fehler: String = pruefe_talent(zweig)
	if fehler.is_empty():
		held.talente[zweig] += 1
	return fehler


## Leer, wenn der Held jetzt das nächste Talent des Zweigs wählen kann. Sonst der Grund.
func pruefe_talent(zweig: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not held.talente.has(zweig):
		return "Unbekannter Zweig: %s." % zweig
	if held.talente[zweig] >= werte.held_talente_je_zweig[zweig]:
		return "Im Zweig %s sind alle %d Talente gewählt." % [zweig, werte.held_talente_je_zweig[zweig]]
	if held.freie_talentpunkte() <= 0:
		return "Der Held hat keinen freien Talentpunkt."
	return ""


## Legt den Gegenstand an dieser Stelle des Rucksacks auf seinen Platz. Liegt dort
## schon einer, tauschen beide: Der bisherige kommt an dieselbe Stelle des Rucksacks.
func lege_an(index: int) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if index < 0 or index >= held.rucksack.size():
		return "Im Rucksack liegt kein Gegenstand an Stelle %d, er enthält %d." % [index, held.rucksack.size()]
	var gegenstand: Dictionary = held.rucksack[index]
	var fehler: String = Gegenstand.pruefe(gegenstand)
	if not fehler.is_empty():
		return "Der Gegenstand an Stelle %d des Rucksacks lässt sich nicht anlegen. %s" % [index, fehler]
	var platz: String = gegenstand["platz"]
	var bisher: Dictionary = held.plaetze[platz]
	held.plaetze[platz] = gegenstand
	if bisher.is_empty():
		held.rucksack.remove_at(index)
	else:
		held.rucksack[index] = bisher
	if werte.kern:
		_rechne_augenhoehe_ab()
	return ""


func _rechne_augenhoehe_ab() -> void:
	var hoehe: float = held.augenhoehe()
	if hoehe > abgerechnete_augenhoehe:
		var stufen: float = (hoehe - abgerechnete_augenhoehe) * werte.front_stufen_je_stockwerk
		rueckhalt = maxf(0.0, rueckhalt - stufen * werte.kraft_rueckhalt)
		abgerechnete_augenhoehe = hoehe


func _erlaubt(art: String) -> bool:
	return spieler.erlaubt(art) if spieler != null else art in OHNE_BOT_EINSAETZE


## Vor jeder Buchung die Herkunft prüfen. Ein Abbruch hat weder Räume noch Befreite.
func _pruefe_befreiungen(a: Ausgang) -> String:
	var stand: Hoelle = a.hoelle
	if a.offiziere != a.offiziersraeume.size() or a.legende.is_empty() != (a.legendenraum == Vector3i.ZERO):
		return "Offizier oder Kamerad ohne passenden Fundraum."
	if stand == null:
		return "" if a.gruppen.is_empty() and a.befreite == 0 and a.offiziere == 0 and a.legende.is_empty() \
				else "Befreite ohne Raumzustand."
	if stand.offiziersorte != hoelle.offiziersorte or stand.legendenraum != hoelle.legendenraum or stand.wartende != hoelle.wartende:
		return "Der Einsatz verändert die wartenden Gefangenen oder Geister."
	for ort: Vector3i in hoelle.raeume:
		if stand.raeume.get(ort, -1) != Hoelle.Zustand.GERAEUMT and stand.raeume.get(ort, -1) < hoelle.raeume[ort]:
			return "Der Raum %s verliert seinen Zustand." % ort
	for ort: Vector3i in stand.raeume:
		if stand.raeume[ort] == Hoelle.Zustand.NEU_BEWACHT and hoelle.raeume.get(ort, -1) != Hoelle.Zustand.NEU_BEWACHT:
			return "Der Einsatz meldet vor der Todesabrechnung eine neue Wache in Raum %s." % ort
	var torfehler: String = stand.pruefe_tore(werte, seed_wert)
	if not torfehler.is_empty():
		return torfehler
	for ort: Vector3i in hoelle.gruppen:
		if stand.gruppen.get(ort, 0) != hoelle.gruppen[ort]:
			return "Veränderte Gruppe in Raum %s." % ort
	var frei: int = befreibare()
	var getragen: int = 0
	for ort: Vector3i in stand.gruppen:
		var zahl: int = stand.gruppen[ort]
		if not hoelle.gruppen.has(ort):
			if zahl <= 0 or zahl > frei or hoelle.raeume.get(ort, -1) >= Hoelle.Zustand.BETRETEN:
				return "Ungültige neue Gruppe in Raum %s: %d bei %d freien Gefangenen." % [ort, zahl, frei]
			frei -= zahl
		if stand.raeume.get(ort, -1) == Hoelle.Zustand.GERAEUMT:
			if a.gruppen.get(ort, 0) != zahl:
				return "Fehlende oder falsche Gruppe aus Raum %s." % ort
			getragen += zahl
		elif stand.raeume.get(ort, -1) not in [Hoelle.Zustand.BETRETEN, Hoelle.Zustand.NEU_BEWACHT]:
			return "Gruppe ohne betretenen Raum %s." % ort
	for ort: Vector3i in a.gruppen:
		if stand.raeume.get(ort, -1) != Hoelle.Zustand.GERAEUMT or not stand.gruppen.has(ort):
			return "Keine Gruppe aus Raum %s." % ort
	if getragen != a.befreite:
		return "Die Gruppen ergeben %d statt %d Befreite." % [getragen, a.befreite]
	var erwartet: Array[Vector3i] = []
	for nummer in range(1, stand.stockwerk + 1):
		for ort: Vector3i in hoelle.offiziere_in(werte, seed_wert, nummer):
			if stand.raeume.get(ort, -1) == Hoelle.Zustand.GERAEUMT:
				erwartet.append(ort)
	for ort: Vector3i in a.offiziersraeume:
		if ort not in erwartet:
			return "Kein Offizier aus Raum %s." % ort
		erwartet.erase(ort)
	if not erwartet.is_empty():
		return "Offizier fehlt in Raum %s." % erwartet[0]
	var alvar: Vector3i = hoelle.legendenraum
	if a.legendenraum != (alvar if werte.legenden and stand.raeume.get(alvar, -1) == Hoelle.Zustand.GERAEUMT else Vector3i.ZERO):
		return "Falscher Fundraum für %s." % SimWerte.LEGENDE
	return ""


## Leer, wenn die Option heute gilt und ihr Ausgang zu ihr passt.
func _pruefe_einsatz(option: Option, gespielt: Ausgang) -> String:
	if option == null:
		return "Es fehlt die Option."
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if tag_offen:
		return "Der Einsatz dieses Tages ist vorbei, der nächste ist erst nach dem Tageswechsel möglich."
	if held.regeneration > 0:
		return "Der Held regeneriert noch %d Tage." % held.regeneration
	var angeboten: bool = false
	for gueltig in optionen_held():
		angeboten = angeboten or (gueltig.art == option.art and gueltig.ziel == option.ziel and gueltig.tiefe == option.tiefe)
	if not angeboten:
		return "Die Option %s ist heute nicht angeboten." % option
	if option.art == "warten":
		return "" if gespielt == null else "Warten hat keinen Ausgang."
	if gespielt == null:
		return "" if spieler != null else "Ohne Bot braucht der Einsatz %s einen gespielten Ausgang." % option
	if not gespielt.art in AUSGAENGE:
		return "Unbekannter Ausgang: %s" % gespielt.art
	if gespielt.hoelle != null:
		if not werte.kern or option.art != "energie":
			return "Höllenfortschritt außerhalb eines Hölleneinsatzes."
		var stand: Hoelle = gespielt.hoelle
		var grund: String = stand.pruefe(werte)
		if not grund.is_empty():
			return grund
		if stand.stockwerk != hoelle.stockwerk or stand.tiefste_reihe < hoelle.tiefste_reihe or stand.waechter_bis < hoelle.waechter_bis:
			return "Der Fortschritt passt nicht zu Stockwerk %d." % hoelle.stockwerk
		if stand.pforte != hoelle.pforte and (gespielt.art != "erfolg" or stand.pforte == Vector3i.ZERO):
			return "Unzulässige Änderung der Pforte von %s auf %s bei %s." % [hoelle.pforte, stand.pforte, gespielt.art]
	if not (_ist_menge(gespielt.energie) and _ist_menge(gespielt.erz)):
		return "Die Beute eines Ausgangs sind Mengen ab 0, nicht %s Energie und %s Erz." % [gespielt.energie, gespielt.erz]
	if option.art == "verteidigen" and gespielt.erz > 0.0:
		return "Ein Verteidigungseinsatz bringt kein Erz."
	if option.art == "verteidigen" and gespielt.energie > verteidigungsenergie():
		return "Ein Verteidigungseinsatz bringt höchstens %s Energie, nicht %s." % [verteidigungsenergie(), gespielt.energie]
	if option.art == "verteidigen" and not gespielt.funde.is_empty():
		return "Ein Verteidigungseinsatz bringt keine Funde."
	if gespielt.befreite < 0:
		return "Befreite eines Ausgangs sind eine Zahl Menschen ab 0, nicht %d." % gespielt.befreite
	if gespielt.befreite > 0 and option.art == "verteidigen":
		return "Ein Verteidigungseinsatz befreit keine Gefangenen."
	if not werte.kern and gespielt.befreite > befreibare():
		return "Der Einsatz meldet %d Befreite, befreien lassen sich heute höchstens %d." % [gespielt.befreite, befreibare()]
	if gespielt.offiziere < 0:
		return "Ungültige Zahl befreiter Offiziere: %d." % gespielt.offiziere
	if not werte.kern and gespielt.offiziere > 1:
		return "Ein Einsatz bringt höchstens einen Offizier, gemeldet sind %d." % gespielt.offiziere
	if gespielt.offiziere > 0 and option.art == "verteidigen":
		return "Ein Verteidigungseinsatz befreit keinen Offizier."
	if gespielt.offiziere > 0 and not werte.geister:
		return "Ohne Geister (SimWerte.geister) gibt es keine Offiziere."
	if not gespielt.legende.is_empty():
		if option.art == "verteidigen":
			return "Ein Verteidigungseinsatz befreit keinen Kameraden."
		if not werte.legenden:
			return "Ohne Kameraden (SimWerte.legenden) lässt sich %s nicht befreien." % gespielt.legende
		if gespielt.legende != SimWerte.LEGENDE:
			return "Unbekannter Kamerad: %s." % gespielt.legende
		if verfuegbare_legende() != gespielt.legende:
			return "%s liegt nicht in Ketten und lässt sich nicht befreien." % gespielt.legende
	if werte.kern:
		var mangel: String = _pruefe_befreiungen(gespielt)
		if not mangel.is_empty():
			return mangel
	elif not gespielt.gruppen.is_empty() or not gespielt.offiziersraeume.is_empty() or gespielt.legendenraum != Vector3i.ZERO:
		return "Fundräume ohne Stockwerke."
	for i in gespielt.funde.size():
		var mangel: String = Gegenstand.pruefe(gespielt.funde[i])
		if not mangel.is_empty():
			return "Fund %d des Ausgangs ist ungültig. %s" % [i + 1, mangel]
	return ""


## Leer, wenn die Welt läuft und der Abschnitt Befestigung und Einheiten annehmen kann.
func _pruefe_abschnitt(nummer: int) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if nummer < 0 or nummer >= front.abschnitte.size():
		return "Es gibt keinen Abschnitt %d." % nummer
	if front.abschnitte[nummer].gefallen:
		return "Abschnitt %d ist gefallen." % nummer
	return ""


func _ist_menge(wert: float) -> bool:
	return is_finite(wert) and wert >= 0.0


func _regenerationstag() -> void:
	bericht.clear()
	held.regeneration -= 1
	statistik["tage_regeneration"] += 1
	tag_vergeht()
	# Wie nach einem Einsatz: Ist ein Durchbruch heute abgelaufen, gilt vor der nächsten Entscheidung wieder Feld.
	if spieler != null and ende.is_empty():
		spieler.haltung_setzen(self)


## Ein neuer Trupp steht am Herkunftsort. Mit Sammelpunkt zieht er von selbst
## dorthin. Ist der Sammelpunkt inzwischen gefallen, wartet er dort.
## Ohne Sammelpunkt weist der Bot ihn dem dringendsten Abschnitt zu.
func _neuer_trupp(staerke: float, art: String = SimWerte.SOLDATEN, sammelpunkt: String = "",
		herkunft: String = SimWerte.BASIS) -> void:
	var trupp: Trupp = front.stelle_auf(herkunft, staerke, art)
	var ziel: String = sammelpunkt
	if sammelpunkt.is_empty():
		var abschnitt: Front.Abschnitt = spieler.zuweisung(self) if spieler != null else null
		if abschnitt == null:
			return
		ziel = abschnitt.ort
	elif sammelpunkt == herkunft or not front.gehalten(sammelpunkt) or (art == SimWerte.GREIFENREITER and not front.flugort(sammelpunkt)):
		return
	var fehler: String = ziehe([trupp], ziel)
	if not fehler.is_empty():
		push_error(fehler)


func _verteidigen(abschnitt: Front.Abschnitt, gespielt: Ausgang) -> void:
	var ausgang: String = gespielt.art if gespielt != null else _wuerfle_ausgang(0)
	var staerke: float = held.verteidigungsstaerke() * (0.5 if ausgang == "tod" else 1.0)
	if werte.kern:
		verteidigt_ziel = abschnitt.nummer
		verteidigt_ausgang = ausgang
		verteidigt_staerke = staerke
	else:
		_verteidigungstag(abschnitt, ausgang, staerke)
	if not ende.is_empty():
		return
	# Was der Held gewonnen hat, meldet das Spiel. Der Bot-Lauf rechnet es aus.
	var energie: float = gespielt.energie if gespielt != null else _verteidigungsenergie(ausgang)
	if ausgang == "tod":
		_held_stirbt(0, gespielt, energie, 0.0)
		return
	_liefere_ab(energie, 0.0, gespielt)
	if ausgang == "erfolg" and not werte.kern:
		_schliesse_verteidigten_durchbruch(abschnitt)


## Der Tag, an dem die Front mit der Verteidigung des Helden rechnet.
func _verteidigungstag(abschnitt: Front.Abschnitt, ausgang: String, staerke: float) -> void:
	abschnitt.held_heute = staerke
	held.verteidigt = abschnitt.nummer
	tag_vergeht(abschnitt if ausgang == "erfolg" else null)
	abschnitt.held_heute = 0.0
	held.verteidigt = -1


## Nach einer gehaltenen Verteidigung: Reparatur der Linie und Schließen des Durchbruchs.
func _schliesse_verteidigten_durchbruch(abschnitt: Front.Abschnitt) -> void:
	if abschnitt.gefallen:
		return
	abschnitt.zustand = minf(100.0, abschnitt.zustand + werte.verteidigung_reparatur)
	if abschnitt.durchbruch_tage > 0:
		statistik["durchbrueche_geschlossen"] += 1
	front.schliesse_durchbruch(abschnitt)


## Energie für einen ganz gehaltenen Durchbruch.
func verteidigungsenergie() -> float:
	if werte.kern:
		return werte.verteidigung_energie * werte.massstab(hoelle.tiefstes_stockwerk)
	return werte.verteidigung_energie


## Energie des Helden aus einem Verteidigungseinsatz im Bot-Lauf: voll bei
## Erfolg, gemindert nach einem Misserfolg, beim Tod ein zufälliger Teil, wie
## bei der Beute der Hölle. Ohne Energie aus der Verteidigung gibt der Zufall
## der Welt dafür keine Zahl her.
func _verteidigungsenergie(ausgang: String) -> float:
	var voll: float = verteidigungsenergie()
	if voll <= 0.0:
		return 0.0
	if ausgang == "tod":
		return voll * rng.randf()
	return voll * (1.0 if ausgang == "erfolg" else werte.misserfolg_beute)


func _hoellen_einsatz(option: Option, gespielt: Ausgang) -> void:
	if gespielt != null and gespielt.hoelle != null:
		hoelle = gespielt.hoelle.kopie()
	var tiefe: int = werte.bildtiefe(hoelle.stockwerk) if werte.kern else option.tiefe
	var dauer: int = tiefe
	if option.art == "portal":
		dauer = werte.portal_tage
	elif option.art == "fuerst":
		dauer = werte.fuerst_tage
	# Durch ein Portal geht der Held ohne den Thron, alle anderen Wege kosten einen Übergang.
	if option.art != "portal":
		held.energie -= uebergangskosten(tiefe)
	statistik["tiefe_%d" % tiefe] += 1
	var ausgang: String
	if gespielt != null:
		ausgang = gespielt.art
	else:
		ausgang = _wuerfle_ausgang(tiefe) if option.art != "fuerst" else _wuerfle_fuerstenkampf()
	if werte.kern:
		# Der eine Tag des Einsatzes vergeht erst mit beende_tag().
		dauer = 0
	elif ausgang == "tod":
		dauer = rng.randi_range(1, dauer)
	held.im_einsatz = true
	_einsatz_abgebrochen = false
	for i in dauer:
		tag_vergeht()
		if not ende.is_empty() or _einsatz_abgebrochen:
			break
	held.im_einsatz = false
	# Ein Endkampf am Thron ruft den Helden zurück, die Beute bleibt in der Hölle.
	if not ende.is_empty() or _einsatz_abgebrochen:
		return
	# Was der Held trägt, meldet das Spiel. Der Bot-Lauf würfelt es aus und
	# sammelt davon seinen festen Anteil als Erz.
	var energie: float
	var getragenes_erz: float
	var funde: Array[Dictionary] = []
	if gespielt != null:
		energie = gespielt.energie
		getragenes_erz = gespielt.erz
		funde = gespielt.funde.duplicate(true)
	else:
		var beute: float = werte.beute[tiefe] * werte.beute_anteil[option.art] \
				* rng.randf_range(1.0 - werte.beute_streuung, 1.0 + werte.beute_streuung)
		if ausgang == "tod":
			beute *= rng.randf()
		elif ausgang == "misserfolg":
			beute *= werte.misserfolg_beute
		getragenes_erz = beute * spieler.anteil_front
		energie = beute * (1.0 - spieler.anteil_front)
	if ausgang == "tod":
		_held_stirbt(tiefe, gespielt, energie, getragenes_erz, funde)
		return
	_liefere_ab(energie, getragenes_erz, gespielt)
	_funde_abliefern(funde)
	if gespielt != null and werte.kern:
		_befreiungen_abliefern(gespielt, false)
	elif gespielt != null:
		_befreite_abliefern(gespielt.befreite, gespielt)
		_offizier_abliefern(gespielt)
		_legende_abliefern(gespielt)
	if ausgang == "misserfolg":
		return
	# Funde und Befreite eines gespielten Einsatzes sind schon verbucht. Der Bot-Lauf würfelt sie aus.
	if gespielt == null:
		_befreie_gefangene(tiefe)
		_finde_gegenstand(tiefe)
		_finde_offizier(tiefe)
		_finde_legende(tiefe)
	if tiefe == 3 and not held.tiefe_drei_erreicht:
		held.tiefe_drei_erreicht = true
		held.taten += 1
	match option.art:
		"energie":
			if tiefe == 3 and rng.randf() < werte.artefakt_chance:
				held.artefakte += 1
				held.taten += 1
		"nachschub":
			var abschnitt: Front.Abschnitt = front.abschnitte[option.ziel]
			abschnitt.aufmarsch *= 1.0 - werte.nachschub_wirkung[tiefe]
		"portal":
			var abschnitt: Front.Abschnitt = front.abschnitte[option.ziel]
			if abschnitt.portale > 0:
				abschnitt.portale -= 1
				held.taten += 1
				statistik["portale_geschlossen"] += 1
		"fuerst":
			ende = "sieg"
			for abschnitt in front.abschnitte:
				front.messende(abschnitt)
			ursache = "fuerst_besiegt"


func _wuerfle_ausgang(index: int) -> String:
	if rng.randf() < held.todeschance(index):
		return "tod"
	return "erfolg" if rng.randf() < held.erfolgschance(index) else "misserfolg"


func _wuerfle_fuerstenkampf() -> String:
	if rng.randf() < held.todeschance(3):
		return "tod"
	return "erfolg" if rng.randf() < held.fuerst_chance() else "misserfolg"


## Tod: Regeneration je nach Tiefe, ein Teil der eigenen Energie und der
## getragenen Beute geht verloren, Energie wie Erz. Das Erz, das die Basis schon
## hat, bleibt. Von den Funden fehlen danach ihre Zahl mal tod_beute_verlust,
## aufgerundet. Welche, würfelt der Zufall der Welt, ohne Funde gibt er keine
## Zahl her. Von den Befreiten fallen ebenso viele zurück in Ketten, ohne Wurf.
## Heldenstufe, Attribute, Talente, angelegte Ausrüstung und Rucksack bleiben
## erhalten. Mit den Regeln des Kerns gilt das nur am Durchbruch, und die
## Regeneration beginnt erst mit dem Tageswechsel (_schliesse_offenen_tag()).
func _held_stirbt(index: int, gespielt: Ausgang, energie: float, getragenes_erz: float, funde: Array[Dictionary] = []) -> void:
	held.tode += 1
	if werte.kern and index > 0:
		_verliere_getragenes(gespielt, energie, getragenes_erz, funde)
		return
	if not werte.kern:
		held.regeneration = werte.tod_regeneration[index]
	held.energie *= 1.0 - werte.tod_energie_verlust
	var bleibt: float = 1.0 - werte.tod_beute_verlust
	_liefere_ab(energie * bleibt, getragenes_erz * bleibt, gespielt)
	var verlust: int = mini(funde.size(), ceili(funde.size() * werte.tod_beute_verlust))
	for i in verlust:
		funde.remove_at(rng.randi_range(0, funde.size() - 1))
	_funde_abliefern(funde)
	if gespielt != null:
		var befreite_getragen: int = gespielt.befreite
		_befreite_abliefern(befreite_getragen - mini(befreite_getragen, ceili(befreite_getragen * werte.tod_beute_verlust)), gespielt)


## Tod in der Hölle mit den Regeln des Kerns: Er kostet nur Getragenes, im Mittel
## den Anteil tod_beute_verlust. Energie und Erz sind teilbar, alles Zählbare
## verliert der Held nach _todesverlust(). Was verloren geht, bleibt in der Hölle.
func _verliere_getragenes(gespielt: Ausgang, energie: float, getragenes_erz: float, funde: Array[Dictionary]) -> void:
	var bleibt: float = 1.0 - werte.tod_beute_verlust
	_liefere_ab(energie * bleibt, getragenes_erz * bleibt, gespielt)
	for i in _todesverlust(funde.size()):
		funde.remove_at(rng.randi_range(0, funde.size() - 1))
	_funde_abliefern(funde)
	if gespielt == null:
		return
	_befreiungen_abliefern(gespielt, true)


func _befreiungen_abliefern(a: Ausgang, tod: bool) -> void:
	var heim: int = 0
	for ort: Vector3i in a.gruppen:
		var rest: int = _todesverlust(a.gruppen[ort]) if tod else 0
		heim += a.gruppen[ort] - rest
		if rest > 0:
			hoelle.gruppen[ort] = rest
			hoelle.raeume[ort] = Hoelle.Zustand.NEU_BEWACHT
		else:
			hoelle.gruppen.erase(ort)
	_befreite_abliefern(heim, a)
	var verloren: int = _todesverlust(a.offiziere) if tod else 0
	for i in a.offiziere:
		var ort: Vector3i = a.offiziersraeume[i]
		var rest: int = a.offiziere - i
		if verloren == rest or (verloren > 0 and rng.randi_range(1, rest) <= verloren):
			verloren -= 1
			hoelle.raeume[ort] = Hoelle.Zustand.NEU_BEWACHT
			continue
		var herkunft: int = hoelle.offiziere_in(werte, seed_wert, ort.z)[ort]
		var offizier: Offizier = front.befreie_offizier(herkunft, ort.z)
		hoelle.offiziersorte[herkunft] = Vector3i.ZERO
		a.offiziere_angekommen.append(offizier.nummer)
		statistik["offiziere"] += 1
	if not a.offiziere_angekommen.is_empty():
		a.offizier_angekommen = a.offiziere_angekommen[0]
	if not a.legende.is_empty():
		if tod and _todesverlust(1) > 0:
			hoelle.raeume[a.legendenraum] = Hoelle.Zustand.NEU_BEWACHT
		else:
			hoelle.legendenraum = Vector3i.ZERO
			front.legende.fundstockwerk = a.legendenraum.z
			front.legende.staerke = werte.legenden_staerke * werte.front_massstab(a.legendenraum.z)
			_legende_abliefern(a)


## Wie viele von `anzahl` getragenen Stücken einer Art ein Tod kostet: der
## abgerundete Anteil, einen Rest entscheidet der Zufall der Welt. Ohne Rest gibt
## er keine Zahl her.
func _todesverlust(anzahl: int) -> int:
	var genau: float = anzahl * werte.tod_beute_verlust
	var verlust: int = floori(genau)
	var rest: float = genau - verlust
	return verlust + (1 if rest > 0.0 and rng.randf() < rest else 0)


## Beute, die am Thron ankommt: Die Energie geht an den Helden, das Erz an die
## Basis. Ein gespielter Ausgang bekommt eingetragen, was angekommen ist.
func _liefere_ab(energie: float, getragenes_erz: float, gespielt: Ausgang) -> void:
	erz += getragenes_erz
	erz_ertrag += getragenes_erz
	held.energie += energie
	if gespielt != null:
		gespielt.energie_angekommen = energie
		gespielt.erz_angekommen = getragenes_erz


## Ein erfolgreicher Einsatz des Bots befreit einen Anteil der Gefangenen nach
## seiner Tiefe. Gespielte Einsätze melden stattdessen ihre Befreiten
## (_befreite_abliefern()). Ohne Bot wird hier niemand befreit.
func _befreie_gefangene(tiefe: int) -> void:
	if spieler == null or not werte.befreite_aktiv:
		return
	_befreie(gefangene * werte.befreiung_anteil[tiefe])


## Die Befreiten eines gespielten Einsatzes, die am Thron ankommen. Die Welt hat
## ihre Zahl vor dem Einsatz gegen die Gefangenen geprüft.
func _befreite_abliefern(menschen: int, gespielt: Ausgang) -> void:
	gespielt.befreite_angekommen = menschen
	_befreie(float(menschen))


## Der Offizier eines gespielten Einsatzes kommt am Thron an, wie ein Fund des
## Bot-Laufs (_finde_offizier). Geht er mit einem Tod verloren, liegt er weiter in Ketten.
func _offizier_abliefern(gespielt: Ausgang) -> void:
	if gespielt.offiziere == 0:
		return
	gespielt.offizier_angekommen = front.befreie_offizier().nummer
	statistik["offiziere"] += 1


## Die gemeldete Legende kommt am Thron an, wie ein Fund des Bot-Laufs
## (_finde_legende). Geprüft hat sie die Welt vor dem Einsatz, die Identität
## gilt auch nach einem Linienfall während der Einsatztage. Geht sie mit einem
## Tod verloren oder bricht der Einsatz ab, bleibt sie in Ketten.
func _legende_abliefern(gespielt: Ausgang) -> void:
	if gespielt.legende.is_empty():
		return
	front.legende.ankommen(SimWerte.BASIS)
	front.legendenfunde += 1
	gespielt.legende_angekommen = front.legende.name


## Befreite kommen als gewonnene Menschen in die Versorgung, ohne Versorgung
## wie der übrige Nachschub als Erz. Ohne das Gefangenenmodell (T59) ziehen sie
## als Trupp von der Basis zum dringendsten Abschnitt.
func _befreie(menge: float) -> void:
	if menge <= 0.0:
		return
	gefangene -= menge
	if werte.kern and gefangene < 0.0 and gefangene >= -_vorratstoleranz():
		gefangene = 0.0
	befreite += menge
	if not werte.gefangene_aktiv:
		_neuer_trupp(menge)
	elif werte.versorgung_aktiv:
		versorgung += menge * werte.versorgung_je_befreitem
	else:
		var ersatz: float = staerke_aus_befreiten(menge) / werte.befestigung_je_erz
		erz += ersatz
		erz_ertrag += ersatz


## Menschen geraten an der Linie `ort` in Ketten. Der Kampfbericht nennt sie am
## Ende des Tags je Ort (tag_vergeht()).
func _verschleppe(menschen: float, ort: String) -> void:
	gefangene += menschen
	verschleppte += menschen
	if werte.kern:
		hoelle.wartende += menschen
	verschleppte_heute += menschen
	_verschleppt_je_ort[ort] = _verschleppt_je_ort.get(ort, 0.0) + menschen


## Gemeldete Funde, die am Thron ankommen, kommen in den Rucksack.
func _funde_abliefern(funde: Array[Dictionary]) -> void:
	held.rucksack.append_array(funde)
	statistik["gegenstaende"] += funde.size()


## Zahlenmodell: Ein erfolgreicher Einsatz in der Hölle bringt mit der Chance
## seiner Tiefe einen Gegenstand in den Rucksack. Ohne die Regel entsteht keiner,
## und der Zufall der Welt gibt dafür keine Zahl her.
func _finde_gegenstand(tiefe: int) -> void:
	if not werte.ausruestung_aktiv or rng.randf() >= werte.gegenstand_chance[tiefe]:
		return
	var gegenstand: Dictionary = Gegenstand.erzeuge(werte, rng, tiefe, werte.gegenstand_reihe[tiefe])
	# Ungültige Werte hat erzeuge() gemeldet, in den Rucksack kommt nur ein gültiger Gegenstand.
	if gegenstand.is_empty():
		return
	held.rucksack.append(gegenstand)
	statistik["gegenstaende"] += 1


## Zahlenmodell: Ein erfolgreicher Einsatz des Bots in der Hölle findet mit der
## Chance seiner Tiefe einen Offizier in Ketten. Ohne die Regel gibt der Zufall
## der Welt dafür keine Zahl her. Gespielte Einsätze melden ab T68 ihren Fund.
func _finde_offizier(tiefe: int) -> void:
	if not werte.geister or rng.randf() >= werte.offizier_chance[tiefe]:
		return
	front.befreie_offizier()
	statistik["offiziere"] += 1


func _finde_legende(tiefe: int) -> void:
	if verfuegbare_legende().is_empty() or werte.legenden_chance[tiefe] == 0.0:
		return
	var wurf := RandomNumberGenerator.new()
	var einsatz: int = statistik["tiefe_1"] + statistik["tiefe_2"] + statistik["tiefe_3"]
	wurf.seed = hash([seed_wert, einsatz, "legende"])
	if wurf.randf() < werte.legenden_chance[tiefe]:
		front.legende.ankommen(SimWerte.BASIS)
		front.legendenfunde += 1


func _linien_fallen(gefallene: Array[Front.Abschnitt], falltag: int = tag) -> void:
	var orte: Array[String] = []
	# Auch bei mehreren Fällen und einem vorzeitigen Ende am Thron gehen alle Mauern
	# verloren, und der Offizier jeder Linie kommt wieder in Ketten.
	for abschnitt in gefallene:
		front.melde("fall", abschnitt.ort)
		if front.mauern[abschnitt.ort].stufe > 0:
			front.melde("mauer", abschnitt.ort, front.mauern[abschnitt.ort].stufe)
		if front.stellungen[abschnitt.ort].stufe > 0:
			front.melde("stellung", abschnitt.ort, front.stellungen[abschnitt.ort].stufe)
		front.stellungen[abschnitt.ort].zerstoere()
		if front.tuerme[abschnitt.ort].stufe > 0:
			front.melde("turm", abschnitt.ort, front.tuerme[abschnitt.ort].stufe)
		front.tuerme[abschnitt.ort].zerstoere()
		front.messende(abschnitt)
		front.mauern[abschnitt.ort].haltung = SimWerte.FELD
		front.mauern[abschnitt.ort].zerstoere()
		if front.legende.steht_in(abschnitt.ort):
			front.legende.schutztage = 0
			front.legende.ankommen("")
			if werte.kern:
				hoelle.fessle(werte, seed_wert, rng)
			front.melde("legendenfall", abschnitt.ort)
			front.ereignisse[-1]["name"] = front.legende.name
		var gefesselt: Offizier = front.kette_offizier(abschnitt.ort)
		if gefesselt != null:
			if werte.kern:
				hoelle.fessle(werte, seed_wert, rng, gefesselt.herkunft)
			front.melde("offizier", abschnitt.ort, gefesselt.nummer)
	for abschnitt in gefallene:
		orte.append(abschnitt.ort)
		if werte.siedlungen:
			for ort in front.siedlungen:
				if SimWerte.SIEDLUNGEN[ort] != abschnitt.ort or not front.verblieben(ort):
					continue
				front.verlusttag[ort] = falltag
				front.melde("siedlung", ort)
				orte.append(ort)
				# Wartende teilen den Rückzug der Linie, auch am Thron.
				for trupp in front.trupps:
					if trupp.ort == ort and trupp.marsch_tage == 0 and trupp.rueckweg == 0.0 \
							and (trupp.art != SimWerte.GREIFENREITER or not trupp.unterwegs()):
						trupp.ankommen(abschnitt.ort)
				_abbrechen(ort)
				if ort == SimWerte.STADT and werkstatt:
					werkstatt = false
					_abbrechen(SimWerte.BASIS)
		if ende.is_empty():
			_verbuche_fall(abschnitt)
		if not ende.is_empty() and not (werte.siedlungen and werte.gesinnung):
			break
	front.sperre(orte)


func _abbrechen(ort: String) -> void:
	for i in range(_produktion.size() - 1, -1, -1):
		if _produktion[i]["herkunft"] == ort:
			_produktion.remove_at(i)
			if ort not in abbrueche:
				abbrueche.append(ort)


func _verbuche_fall(abschnitt: Front.Abschnitt) -> void:
	_linien_gefallen += 1
	statistik["linien_gefallen"] += 1
	# Nur die gemeinsame Referenz vor T54 behält die frühere Abrechnung
	# am Thron (Befestigung bleibt, jeder Fall erzeugt Gefangene).
	var referenz: bool = spieler != null and not werte.reisezeit and not werte.bot_verlegt
	if werte.gefangene_aktiv:
		# Wer bis zum Fall nicht evakuiert ist, gerät in Ketten.
		_verschleppe(abschnitt.bevoelkerung, abschnitt.ort)
	elif werte.befreite_aktiv and (not abschnitt.wiederhergestellt or referenz):
		gefangene += werte.gefangene_je_linie
	verlorene += abschnitt.bevoelkerung
	abschnitt.bevoelkerung = 0.0
	rueckhalt = maxf(0.0, rueckhalt - werte.rueckhalt_linie_faellt)
	var alt: String = abschnitt.ort
	if front.letzte_linie(abschnitt):
		if not referenz:
			abschnitt.befestigung = 0.0
		_endkampf(abschnitt)
		return
	abschnitt.linie += 1
	abschnitt.zustand = 100.0
	var verlust: float = front.rueckzug(alt, abschnitt.ort) + abschnitt.truppen_kirche
	abschnitt.truppen_kirche *= maxf(0.0, 1.0 - werte.rueckzug_verlust)
	verlust -= abschnitt.truppen_kirche
	if werte.gefangene_aktiv:
		_verschleppe(verlust * werte.rueckzug_gefangen * werte.menschen_je_staerke, alt)
	abschnitt.befestigung = 0.0
	abschnitt.durchbruch_tage = 0
	abschnitt.bevoelkerung = werte.bevoelkerung_je_zone[abschnitt.linie]


## Die Front erreicht die Basis: Der Held kämpft um den Thron, auch geschwächt.
func _endkampf(abschnitt: Front.Abschnitt) -> void:
	var chance: float = held.endkampf_chance(statistik["endkaempfe"])
	statistik["endkaempfe"] += 1
	if held.im_einsatz:
		_einsatz_abgebrochen = true
	held.regeneration = 0
	if rng.randf() < chance:
		abschnitt.wiederhergestellt = true
		abschnitt.zustand = werte.endkampf_wiederherstellung
		abschnitt.aufmarsch = 0.0
		abschnitt.sturm_tage = 0
		abschnitt.durchbruch_tage = 0
		return
	abschnitt.gefallen = true
	ende = "thron"
	var sortiert: Array[String] = abschnitt.ursachen_nach_gewicht()
	ursache = sortiert[0]
	for name_ursache: String in sortiert.slice(0, URSACHEN_IM_BERICHT):
		if abschnitt.ursachen[name_ursache] > 0.0:
			ursachen.append(name_ursache)


func ertrag(ort: String) -> float:
	if not SimWerte.ERTRAG.has(ort):
		push_error("Unbekannte Siedlung %s." % ort)
		return 0.0
	if not werte.versorgung_aktiv or not front.gehalten(ort):
		return 0.0
	var anteil: float = front.siedlungen[ort].gesinnung / 100.0 if werte.gesinnung else 1.0
	return SimWerte.ERTRAG[ort] * anteil * _kirchenfaktor()


func _kirchenfaktor() -> float:
	return werte.versorgung_bei_misstrauen if rueckhalt < werte.rueckhalt_schwelle else 1.0


## Erst nach dem Linienfall steht fest, welche Orte noch geschützt sind.
## Die Durchbruchsmeldung nennt auch nach einem Rückzug die ursprüngliche Linie.
func _gesinnung(abschnitt: Front.Abschnitt, zusaetzlich: float) -> void:
	var durchbrueche: int = 0
	var linie: String = abschnitt.ort
	for ereignis in front.ereignisse:
		if ereignis["art"] == "durchbruch" and ereignis["ort"] in SimWerte.LINIEN[abschnitt.nummer]:
			durchbrueche += 1
			linie = ereignis["ort"]
	var vorher: float = abschnitt.gesinnung
	var schutz: float = abschnitt.schutz * werte.gesinnung_schutz
	var rettung: float = zusaetzlich * werte.gesinnung_rettung
	var abzug: float = durchbrueche * werte.gesinnung_durchbruch
	abschnitt.gesinnung = clampf(vorher + schutz + rettung - abzug, 0.0, 100.0)
	var melden: bool = durchbrueche > 0 or zusaetzlich > 0.0
	if not melden and abschnitt.gesinnung < SimWerte.GEWINNSCHWELLE:
		return
	var orte: PackedStringArray = []
	for ort in front.siedlungen:
		if front.siedlungen[ort] == abschnitt and front.verblieben(ort):
			orte.append(ort)
	if melden:
		front.melde("gesinnung", linie, abschnitt.gesinnung - vorher)
		front.ereignisse[-1].merge({"siedlungen": orte, "schutz": schutz, "rettung": rettung,
				"zusaetzlich": zusaetzlich, "durchbrueche": durchbrueche, "abzug": abzug})
	if abschnitt.nummer == 0 or abschnitt.gesinnung < SimWerte.GEWINNSCHWELLE:
		return
	for ort in orte:
		if front.gewinntag[ort] == 0:
			front.gewinntag[ort] = tag + 1
			gewinnkosten[ort] = minf(rueckhalt, werte.rueckhalt_gewinn)
			rueckhalt -= gewinnkosten[ort]
			front.melde("gewinn", ort, gewinnkosten[ort])


func _versorgen_und_evakuieren(erfolg: Front.Abschnitt) -> void:
	var einnahme: float = 0.0
	var gerettet_heute: float = 0.0
	var zusaetzlich: float = 0.0
	for abschnitt in front.abschnitte:
		if abschnitt.gefallen:
			continue
		if not werte.siedlungen:
			einnahme += werte.versorgung_je_abschnitt * werte.gebiet_anteil[abschnitt.linie]
		var rate: float = werte.evakuierung_je_tag * (werte.evakuierung_mit_held if held.verteidigt == abschnitt.nummer else 1.0)
		var menschen: float = abschnitt.bevoelkerung * minf(1.0, rate)
		if abschnitt == erfolg:
			zusaetzlich = maxf(0.0, menschen - abschnitt.bevoelkerung * minf(1.0, werte.evakuierung_je_tag))
		abschnitt.bevoelkerung -= menschen
		gerettet_heute += menschen
	gerettete += gerettet_heute
	rueckhalt = clampf(rueckhalt + gerettet_heute / werte.gerettete_je_rueckhalt, 0.0, 100.0)
	if werte.siedlungen and werte.gesinnung:
		for abschnitt in front.abschnitte:
			_gesinnung(abschnitt, zusaetzlich if abschnitt == erfolg else 0.0)
	if werte.versorgung_aktiv:
		if werte.siedlungen:
			for ort in front.siedlungen:
				var menge: float = ertrag(ort)
				versorgung += menge
				if ort == SimWerte.KIRCHENDORF:
					versorgung_kirchendorf += menge
		else:
			versorgung += einnahme * _kirchenfaktor()
		# Versorgung und Erz gehen einmal beim Start ab. Ist die gewählte Art
		# zu teuer, bleibt die Versorgung liegen (produktion_meldung()).
		while versorgung >= werte.einheit_kosten:
			# Auch während eines mehrtägigen Einsatzes kann die Linie fallen
			# oder der vorige Start das letzte Erz verbrauchen.
			if spieler != null:
				spieler.pruefe_auftrag(self)
			var wahl: Angebot = naechstes_angebot()
			if not wahl.sperrgrund.is_empty():
				break
			versorgung -= wahl.versorgung
			erz = maxf(0.0, erz - wahl.erz)
			if wahl.art == SimWerte.REITER:
				erz_reiter += wahl.erz
			elif wahl.art == SimWerte.KATAPULTE:
				erz_katapulte += wahl.erz
			elif wahl.art == SimWerte.MAGIER:
				erz_magier += wahl.erz
			elif wahl.art == SimWerte.PRIESTER:
				erz_priester += wahl.erz
			elif wahl.art == SimWerte.GREIFENREITER:
				erz_greifenreiter += wahl.erz
			if produktion_art.is_empty():
				_produktion_folge = (front.arten.find(wahl.art) + 1) % front.arten.size()
			_produktion.append({"art": wahl.art, "herkunft": wahl.herkunft, "sammelpunkt": produktion_sammelpunkt, "tage": werte.produktion_tage})
	else:
		# Gleich viel Nachschub wie mit voller Versorgung, aber unabhängig vom
		# gehaltenen Gebiet, als Erz der Basis.
		var voll: float = werte.versorgung_je_abschnitt * werte.abschnitte
		var ersatz: float = voll * _kirchenfaktor() * werte.einheit_staerke / werte.einheit_kosten / werte.befestigung_je_erz
		erz += ersatz
		erz_ertrag += ersatz
	for i in range(_produktion.size() - 1, -1, -1):
		var auftrag: Dictionary = _produktion[i]
		auftrag["tage"] -= 1
		if auftrag["tage"] <= 0:
			_produktion.remove_at(i)
			if auftrag["art"] == SimWerte.KATAPULTE:
				katapulte_fertig += 1
			elif auftrag["art"] == SimWerte.MAGIER:
				magier_fertig += 1
			elif auftrag["art"] == SimWerte.PRIESTER:
				priester_fertig += 1
			elif auftrag["art"] == SimWerte.GREIFENREITER:
				greifenreiter_fertig += 1
			var sammelpunkt: String = auftrag["sammelpunkt"]
			# Ohne Bot und ohne Sammelpunkt zieht der Trupp zur aktiven eigenen Linie.
			if auftrag["art"] == SimWerte.GREIFENREITER and sammelpunkt.is_empty():
				sammelpunkt = SimWerte.GREIFENHORST
			elif sammelpunkt.is_empty() and spieler == null:
				sammelpunkt = front.abschnitte[0].ort
			_neuer_trupp(werte.einheit_staerke, auftrag["art"], sammelpunkt, auftrag["herkunft"])


func _lagebild_merken() -> void:
	var bild := PackedFloat32Array()
	for abschnitt in front.abschnitte:
		bild.append(front.verteidigung(abschnitt))
		bild.append(abschnitt.zustand)
		for staerke in front.staerke_je_rolle(abschnitt):
			bild.append(staerke)
	_lagebilder.append(bild)
	if _lagebilder.size() > maxi(10, werte.fuerst_verzoegerung + 1):
		_lagebilder.pop_front()
