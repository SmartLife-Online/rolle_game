class_name Welt
extends RefCounted
## Eine Spielwelt als Simulation: Front, Fürst, Kirche, Held, Versorgung,
## Rückhalt und Gerettete. Ohne Grafik und Szenenbaum, damit dieselben Regeln
## später im Spiel laufen. Die Zeit vergeht nur durch Handlungen und Tode.
##
## Eine Welt führt entweder der Bot mit spiele() oder, ohne Bot, das Spiel von außen:
##   optionen_held()               was der Held heute tun kann, leer während der Regeneration
##   fuehre_aus(option, ausgang)   führt einen Einsatz mit seinem gespielten Ausgang aus
##   beende_tag()                  „Tag beenden“: warten oder einen Tag regenerieren
##   befestige(), weise_zu(), ziehe(), steige_auf(), verteile_attribut(), waehle_talent(), lege_an()   kosten keine Zeit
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


## Ausgang eines gespielten Einsatzes, wie ihn das Spiel meldet.
class Ausgang:
	## "erfolg", "misserfolg" oder "tod".
	var art: String
	## Beute, die der Held bei der Rückkehr oder beim Tod trägt: Energie für ihn
	## selbst und Erz für die Basis. Ein Verteidigungseinsatz bringt nur Energie,
	## höchstens SimWerte.verteidigung_energie.
	var energie: float
	var erz: float
	## Gegenstände, die der Held trägt (sim/gegenstand.gd). Ein Verteidigungseinsatz bringt keine.
	var funde: Array[Dictionary] = []
	## Was von der Beute am Thron angekommen ist. Die Welt trägt es ein, sobald sie den Ausgang verbucht.
	var energie_angekommen: float = 0.0
	var erz_angekommen: float = 0.0

	func _init(ausgang_art: String, getragene_energie: float = 0.0, getragenes_erz: float = 0.0,
			getragene_funde: Array[Dictionary] = []) -> void:
		art = ausgang_art
		energie = getragene_energie
		erz = getragenes_erz
		funde = getragene_funde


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
## Der Bot, der diese Welt führt. null in einer Welt, die das Spiel von außen führt.
var spieler: Bot
## Erz der Basis, die Währung der Front: bezahlt Befestigung. Die Währung des
## Helden ist seine eigene Energie (SimHeld.energie).
var erz: float = 0.0
## In der Basis verfügbare Trupps. Der Bot weist neue Trupps sofort zu.
var reserve_einheiten: int:
	set(_wert):
		push_error("reserve_einheiten wird aus front.trupps berechnet und kann nicht gesetzt werden.")
	get:
		return trupps_in(SimWerte.BASIS).size()
var versorgung: float = 0.0
var rueckhalt: float
var gerettete: float = 0.0
var verlorene: float = 0.0
## Gefallene Soldaten in Ketten in der Hölle, in Stärkepunkten. Wächst mit jeder gefallenen Linie.
var gefangene: float = 0.0
## Stärke aller Befreiten, einschließlich der noch reisenden.
var befreite: float = 0.0
## Leer, solange die Welt läuft, sonst "thron", "sieg" oder "zeitlimit".
var ende: String = ""
## Größte Ursache des Endes, bei einer Niederlage aus den Verlusten des gebrochenen Abschnitts.
var ursache: String = ""
## Die größten Ursachen der Niederlage für den Abschlussbericht, die größte zuerst.
## Höchstens URSACHEN_IM_BERICHT, nur solche mit Mehrverlust. Leer ohne Niederlage.
var ursachen: Array[String] = []
var statistik: Dictionary[String, int] = {}
## Gefallene Linien am Ende jedes Tages, für den Stand zur Halbzeit.
var verlauf_linien := PackedInt32Array()

var _produktion: Array[int] = []
var _lagebilder: Array[PackedFloat32Array] = []
var _linien_gefallen: int = 0
var _einsatz_abgebrochen: bool = false


func _init(sim_werte: SimWerte, welt_seed: int, profil_name: String, strategie: String, account_stufe: int) -> void:
	assert(sim_werte.profile.has(profil_name), "Unbekanntes Profil: %s" % profil_name)
	werte = sim_werte
	seed_wert = welt_seed
	rng.seed = welt_seed
	stufe = account_stufe
	profil = werte.profile[profil_name]
	front = Front.new(werte)
	held = SimHeld.new(werte, profil)
	var fuersten: Array = Fuerst.PERSOENLICHKEITEN.keys()
	var kirchen: Array = Kirche.PERSOENLICHKEITEN.keys()
	fuerst = Fuerst.new(rng, werte, fuersten[rng.randi_range(0, fuersten.size() - 1)])
	kirche = Kirche.new(rng, werte, kirchen[rng.randi_range(0, kirchen.size() - 1)])
	if strategie != OHNE_BOT:
		spieler = Bot.new(rng, werte, strategie)
	rueckhalt = werte.rueckhalt_start
	held.energie = werte.start_energie_held + stufe * werte.stufe_energie
	held.kraft = floori(stufe * werte.kraft_je_account_stufe)
	erz = stufe * werte.stufe_energie
	for schluessel: String in EINSATZARTEN + ["linien_gefallen", "portale_geoeffnet", "portale_geschlossen",
			"endkaempfe", "bitten", "abzuege", "aufstiege", "tage_regeneration", "tage_warten",
			"tiefe_1", "tiefe_2", "tiefe_3", "durchbrueche_geschlossen", "gegenstaende"]:
		statistik[schluessel] = 0
	_lagebild_merken()


## Der Bot spielt die Welt bis zum Ende.
func spiele() -> void:
	if spieler == null:
		push_error("Eine Welt ohne Bot spielt nicht von selbst, das Spiel führt sie von außen.")
		return
	while ende.is_empty():
		if held.regeneration > 0:
			_regenerationstag()
			continue
		spieler.verwalte(self)
		# Der Bot wählt aus den Optionen von heute, eine zweite Prüfung kostet nur Laufzeit.
		_einsatz(spieler.waehle(self, optionen_held()), null)


## Was der Held heute tun kann. Leer, wenn die Welt beendet ist oder der Held regeneriert.
func optionen_held() -> Array[Option]:
	var liste: Array[Option] = []
	if not ende.is_empty() or held.regeneration > 0:
		return liste
	liste.append(Option.new("warten"))
	var tiefen: int = 3 if spieler != null else OHNE_BOT_TIEFE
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


func _einsatz(option: Option, gespielt: Ausgang) -> void:
	statistik[option.art] += 1
	match option.art:
		"warten":
			statistik["tage_warten"] += 1
			tag_vergeht()
		"verteidigen":
			_verteidigen(front.abschnitte[option.ziel], gespielt)
		_:
			_hoellen_einsatz(option, gespielt)


## „Tag beenden“ ohne Einsatz: Der Held wartet. Regeneriert er, vergeht ein Tag der Regeneration.
func beende_tag() -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if held.regeneration > 0:
		_regenerationstag()
		return ""
	return fuehre_aus(Option.new("warten"))


## Ein Spieltag: Marsch, Entscheidungen von Fürst und Kirche, Schlacht, Versorgung und Evakuierung.
func tag_vergeht() -> void:
	front.marschiere()
	fuerst.handle(self)
	kirche.tag(self)
	var gefallene: Array[Front.Abschnitt] = front.schlacht(grunddruck(), werte.grunddruck, fuerst.druckfaktor(self), rng)
	if not gefallene.is_empty():
		_linien_fallen(gefallene)
	if ende.is_empty():
		_versorgen_und_evakuieren()
	_lagebild_merken()
	verlauf_linien.append(_linien_gefallen)
	tag += 1
	if ende.is_empty() and tag >= werte.max_tage:
		ende = "zeitlimit"


func grunddruck() -> float:
	return werte.grunddruck * (1.0 + werte.schub_wachstum * floori(float(tag) / werte.schub_intervall))


func uebergangskosten(tiefe: int) -> float:
	return werte.uebergang_kosten[tiefe] * maxf(0.0, 1.0 - stufe * werte.stufe_uebergang_rabatt)


func portale_offen() -> int:
	var anzahl: int = 0
	for abschnitt in front.abschnitte:
		anzahl += abschnitt.portale
	return anzahl


func linien_gefallen() -> int:
	return _linien_gefallen


## Verteidigung und Zustand je Abschnitt, wie sie vor `tage` Tagen waren.
func lagebild_vor(tage: int) -> PackedFloat32Array:
	return _lagebilder[maxi(0, _lagebilder.size() - 1 - tage)]


## Verbaut Erz der Basis als Befestigung eines Abschnitts.
func befestige(nummer: int, menge: float) -> String:
	var fehler: String = _pruefe_abschnitt(nummer)
	if not fehler.is_empty():
		return fehler
	if not _ist_menge(menge) or menge <= 0.0:
		return "Befestigen braucht eine Menge Erz über 0, nicht %s." % menge
	if menge > erz:
		return "Befestigen mit %s Erz geht nicht, die Basis hat nur %s." % [menge, erz]
	front.abschnitte[nummer].befestigung += menge * werte.befestigung_je_erz
	erz -= menge
	return ""


## Weist eine fertige Einheit aus der Reserve einem Abschnitt zu.
func weise_zu(nummer: int) -> String:
	var fehler: String = _pruefe_abschnitt(nummer)
	if not fehler.is_empty():
		return fehler
	var reserve: Array[Trupp] = trupps_in(SimWerte.BASIS)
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
	if not front.gehalten(ziel):
		return "Das Ziel %s ist unbekannt oder gesperrt." % ziel
	var geprueft: Array[Trupp] = []
	for trupp in trupps:
		if trupp == null or not trupp in front.trupps:
			return "Dieser Trupp gehört nicht zur Welt."
		if trupp.unterwegs():
			return "Dieser Trupp ist bereits unterwegs."
		if trupp in geprueft or trupp.ort != trupps[0].ort:
			return "Ein Zug braucht verschiedene Trupps am selben Ort."
		if not trupp.gueltige_werte():
			return "Stärke oder Tempo des Trupps ist ungültig."
		geprueft.append(trupp)
	var route: Array[String] = front.weg(trupps[0].ort, ziel)
	if route.is_empty():
		return "Kein Weg von %s nach %s." % [trupps[0].ort, ziel]
	for trupp in trupps:
		if werte.reisezeit:
			trupp.weg = route.duplicate()
		else:
			trupp.ankommen(ziel)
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
	return ""


func _erlaubt(art: String) -> bool:
	return spieler.erlaubt(art) if spieler != null else art in OHNE_BOT_EINSAETZE


## Leer, wenn die Option heute gilt und ihr Ausgang zu ihr passt.
func _pruefe_einsatz(option: Option, gespielt: Ausgang) -> String:
	if option == null:
		return "Es fehlt die Option."
	if not ende.is_empty():
		return "Die Welt ist beendet."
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
	if not (_ist_menge(gespielt.energie) and _ist_menge(gespielt.erz)):
		return "Die Beute eines Ausgangs sind Mengen ab 0, nicht %s Energie und %s Erz." % [gespielt.energie, gespielt.erz]
	if option.art == "verteidigen" and gespielt.erz > 0.0:
		return "Ein Verteidigungseinsatz bringt kein Erz."
	if option.art == "verteidigen" and gespielt.energie > werte.verteidigung_energie:
		return "Ein Verteidigungseinsatz bringt höchstens %s Energie, nicht %s." % [werte.verteidigung_energie, gespielt.energie]
	if option.art == "verteidigen" and not gespielt.funde.is_empty():
		return "Ein Verteidigungseinsatz bringt keine Funde."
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
	held.regeneration -= 1
	statistik["tage_regeneration"] += 1
	tag_vergeht()


func _neuer_trupp(staerke: float) -> void:
	var trupp := Trupp.new(SimWerte.BASIS, staerke)
	front.trupps.append(trupp)
	if spieler != null:
		var ziel: Front.Abschnitt = spieler.zuweisung(self)
		if ziel != null:
			var fehler: String = ziehe([trupp], ziel.ort)
			if not fehler.is_empty():
				push_error(fehler)


func _verteidigen(abschnitt: Front.Abschnitt, gespielt: Ausgang) -> void:
	var ausgang: String = gespielt.art if gespielt != null else _wuerfle_ausgang(0)
	abschnitt.held_heute = held.verteidigungsstaerke() * (0.5 if ausgang == "tod" else 1.0)
	held.verteidigt = abschnitt.nummer
	tag_vergeht()
	abschnitt.held_heute = 0.0
	held.verteidigt = -1
	if not ende.is_empty():
		return
	# Was der Held gewonnen hat, meldet das Spiel. Der Bot-Lauf rechnet es aus.
	var energie: float = gespielt.energie if gespielt != null else _verteidigungsenergie(ausgang)
	if ausgang == "tod":
		_held_stirbt(0, gespielt, energie, 0.0)
		return
	_liefere_ab(energie, 0.0, gespielt)
	if ausgang == "erfolg" and not abschnitt.gefallen:
		abschnitt.zustand = minf(100.0, abschnitt.zustand + werte.verteidigung_reparatur)
		if abschnitt.durchbruch_tage > 0:
			statistik["durchbrueche_geschlossen"] += 1
		abschnitt.durchbruch_tage = 0


## Energie des Helden aus einem Verteidigungseinsatz im Bot-Lauf: voll bei
## Erfolg, gemindert nach einem Misserfolg, beim Tod ein zufälliger Teil, wie
## bei der Beute der Hölle. Ohne Energie aus der Verteidigung gibt der Zufall
## der Welt dafür keine Zahl her.
func _verteidigungsenergie(ausgang: String) -> float:
	if werte.verteidigung_energie <= 0.0:
		return 0.0
	if ausgang == "tod":
		return werte.verteidigung_energie * rng.randf()
	return werte.verteidigung_energie * (1.0 if ausgang == "erfolg" else werte.misserfolg_beute)


func _hoellen_einsatz(option: Option, gespielt: Ausgang) -> void:
	var tiefe: int = option.tiefe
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
	if ausgang == "tod":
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
	if ausgang == "misserfolg":
		return
	_befreie_gefangene(tiefe)
	# Die Funde eines gespielten Einsatzes sind schon im Rucksack. Der Bot-Lauf würfelt sie aus.
	if gespielt == null:
		_finde_gegenstand(tiefe)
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
## Zahl her. Heldenstufe, Attribute, Talente, angelegte Ausrüstung und Rucksack
## bleiben erhalten.
func _held_stirbt(index: int, gespielt: Ausgang, energie: float, getragenes_erz: float, funde: Array[Dictionary] = []) -> void:
	held.tode += 1
	held.regeneration = werte.tod_regeneration[index]
	held.energie *= 1.0 - werte.tod_energie_verlust
	var bleibt: float = 1.0 - werte.tod_beute_verlust
	_liefere_ab(energie * bleibt, getragenes_erz * bleibt, gespielt)
	var verlust: int = mini(funde.size(), ceili(funde.size() * werte.tod_beute_verlust))
	for i in verlust:
		funde.remove_at(rng.randi_range(0, funde.size() - 1))
	_funde_abliefern(funde)


## Beute, die am Thron ankommt: Die Energie geht an den Helden, das Erz an die
## Basis. Ein gespielter Ausgang bekommt eingetragen, was angekommen ist.
func _liefere_ab(energie: float, getragenes_erz: float, gespielt: Ausgang) -> void:
	erz += getragenes_erz
	held.energie += energie
	if gespielt != null:
		gespielt.energie_angekommen = energie
		gespielt.erz_angekommen = getragenes_erz


## Ein erfolgreicher Einsatz befreit einen Anteil der Gefangenen. Sie ziehen
## von der Basis zum dringendsten Abschnitt. Ohne Bot wird
## niemand befreit, das kommt erst in Schritt 4 des Umsetzungsplans ins Spiel.
func _befreie_gefangene(tiefe: int) -> void:
	if spieler == null:
		return
	var staerke: float = gefangene * werte.befreiung_anteil[tiefe]
	if staerke <= 0.0:
		return
	gefangene -= staerke
	befreite += staerke
	_neuer_trupp(staerke)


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


func _linien_fallen(gefallene: Array[Front.Abschnitt]) -> void:
	var orte: Array[String] = []
	for abschnitt in gefallene:
		orte.append(abschnitt.ort)
		_verbuche_fall(abschnitt)
		if not ende.is_empty():
			break
	front.sperre(orte)


func _verbuche_fall(abschnitt: Front.Abschnitt) -> void:
	_linien_gefallen += 1
	statistik["linien_gefallen"] += 1
	# Nur die gemeinsame Referenz vor T54 behält die frühere Abrechnung
	# am Thron (Befestigung bleibt, jeder Fall erzeugt Gefangene).
	var referenz: bool = spieler != null and not werte.reisezeit and not werte.bot_verlegt
	if werte.befreite_aktiv and (not abschnitt.wiederhergestellt or referenz):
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
	front.rueckzug(alt, abschnitt.ort)
	abschnitt.truppen_kirche *= maxf(0.0, 1.0 - werte.rueckzug_verlust)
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


func _versorgen_und_evakuieren() -> void:
	var einnahme: float = 0.0
	var gerettet_heute: float = 0.0
	for abschnitt in front.abschnitte:
		if abschnitt.gefallen:
			continue
		einnahme += werte.versorgung_je_abschnitt * werte.gebiet_anteil[abschnitt.linie]
		var rate: float = werte.evakuierung_je_tag * (werte.evakuierung_mit_held if held.verteidigt == abschnitt.nummer else 1.0)
		var menschen: float = abschnitt.bevoelkerung * minf(1.0, rate)
		abschnitt.bevoelkerung -= menschen
		gerettet_heute += menschen
	gerettete += gerettet_heute
	rueckhalt = clampf(rueckhalt + gerettet_heute / werte.gerettete_je_rueckhalt, 0.0, 100.0)
	var misstrauen: float = werte.versorgung_bei_misstrauen if rueckhalt < werte.rueckhalt_schwelle else 1.0
	if werte.versorgung_aktiv:
		versorgung += einnahme * misstrauen
		while versorgung >= werte.einheit_kosten:
			versorgung -= werte.einheit_kosten
			_produktion.append(werte.produktion_tage)
	else:
		# Gleich viel Nachschub wie mit voller Versorgung, aber unabhängig vom
		# gehaltenen Gebiet, als Erz der Basis.
		var voll: float = werte.versorgung_je_abschnitt * werte.abschnitte
		erz += voll * misstrauen * werte.einheit_staerke / werte.einheit_kosten / werte.befestigung_je_erz
	for i in range(_produktion.size() - 1, -1, -1):
		_produktion[i] -= 1
		if _produktion[i] <= 0:
			_produktion.remove_at(i)
			_neuer_trupp(werte.einheit_staerke)


func _lagebild_merken() -> void:
	var bild := PackedFloat32Array()
	for abschnitt in front.abschnitte:
		bild.append(front.verteidigung(abschnitt))
		bild.append(abschnitt.zustand)
	_lagebilder.append(bild)
	if _lagebilder.size() > 10:
		_lagebilder.pop_front()
