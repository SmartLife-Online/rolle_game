class_name Welt
extends RefCounted
## Eine Spielwelt als Simulation: Front, Fürst, Kirche, Held, Versorgung,
## Rückhalt und Gerettete. Ohne Grafik und Szenenbaum, damit dieselben Regeln
## später im Spiel laufen. Die Zeit vergeht nur durch Handlungen und Tode.

const EINSATZARTEN: Array[String] = ["verteidigen", "energie", "nachschub", "portal", "fuerst", "warten"]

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
var spieler: Bot
var energie_front: float = 0.0
var versorgung: float = 0.0
var rueckhalt: float
var gerettete: float = 0.0
var verlorene: float = 0.0
## Gefallene Soldaten in Ketten in der Hölle, in Stärkepunkten. Wächst mit jeder gefallenen Linie.
var gefangene: float = 0.0
## Stärke aller Befreiten, die an der Front angekommen sind.
var befreite: float = 0.0
## Leer, solange die Welt läuft, sonst "thron", "sieg" oder "zeitlimit".
var ende: String = ""
## Größte Ursache des Endes, bei einer Niederlage aus den Verlusten des gebrochenen Abschnitts.
var ursache: String = ""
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
	spieler = Bot.new(rng, werte, strategie)
	rueckhalt = werte.rueckhalt_start
	held.energie = werte.start_energie_held + stufe * werte.stufe_energie
	held.kraft = floori(stufe * werte.stufe_kraft)
	energie_front = stufe * werte.stufe_energie
	for schluessel: String in EINSATZARTEN + ["linien_gefallen", "portale_geoeffnet", "portale_geschlossen",
			"endkaempfe", "bitten", "abzuege", "verbesserungen", "tage_regeneration", "tage_warten",
			"tiefe_1", "tiefe_2", "tiefe_3", "durchbrueche_geschlossen"]:
		statistik[schluessel] = 0
	_lagebild_merken()


## Spielt die Welt bis zum Ende.
func spiele() -> void:
	while ende.is_empty():
		if held.regeneration > 0:
			held.regeneration -= 1
			statistik["tage_regeneration"] += 1
			tag_vergeht()
			continue
		spieler.verwalte(self)
		fuehre_aus(spieler.waehle(self, optionen_held()))


func optionen_held() -> Array[Option]:
	var liste: Array[Option] = [Option.new("warten")]
	for abschnitt in front.abschnitte:
		if abschnitt.gefallen:
			continue
		if spieler.erlaubt("verteidigen") and abschnitt.durchbruch_tage > 0:
			liste.append(Option.new("verteidigen", abschnitt.nummer))
		if spieler.erlaubt("portal") and abschnitt.portale > 0:
			liste.append(Option.new("portal", abschnitt.nummer, werte.portal_tiefe))
		if spieler.erlaubt("nachschub") and abschnitt.aufmarsch >= werte.sturm_minimum:
			for tiefe in range(1, 4):
				if held.energie >= uebergangskosten(tiefe):
					liste.append(Option.new("nachschub", abschnitt.nummer, tiefe))
	if spieler.erlaubt("energie"):
		for tiefe in range(1, 4):
			if held.energie >= uebergangskosten(tiefe):
				liste.append(Option.new("energie", -1, tiefe))
	if spieler.erlaubt("fuerst") and held.taten >= werte.taten_fuer_sieg and held.energie >= uebergangskosten(3):
		liste.append(Option.new("fuerst", -1, 3))
	return liste


func fuehre_aus(option: Option) -> void:
	statistik[option.art] += 1
	match option.art:
		"warten":
			statistik["tage_warten"] += 1
			tag_vergeht()
		"verteidigen":
			_verteidigen(front.abschnitte[option.ziel])
		"energie", "nachschub", "portal", "fuerst":
			_hoellen_einsatz(option)
		_:
			push_error("Unbekannte Einsatzart: %s" % option)


## Ein Spieltag: Fürst und Kirche entscheiden, die Front kämpft, dann Versorgung und Evakuierung.
func tag_vergeht() -> void:
	fuerst.handle(self)
	kirche.tag(self)
	var gefallene: Array[Front.Abschnitt] = front.schlacht(grunddruck(), werte.grunddruck, fuerst.druckfaktor(self), rng)
	for abschnitt in gefallene:
		_linie_faellt(abschnitt)
		if not ende.is_empty():
			break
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


func verbessere_held() -> void:
	held.energie -= held.verbesserung_kosten()
	held.kraft += 1
	rueckhalt = maxf(0.0, rueckhalt - werte.rueckhalt_je_verbesserung)
	statistik["verbesserungen"] += 1


func _verteidigen(abschnitt: Front.Abschnitt) -> void:
	var ausgang: String = _wuerfle_ausgang(0)
	abschnitt.held_heute = held.verteidigungsstaerke() * (0.5 if ausgang == "tod" else 1.0)
	held.verteidigt = abschnitt.nummer
	tag_vergeht()
	abschnitt.held_heute = 0.0
	held.verteidigt = -1
	if not ende.is_empty():
		return
	if ausgang == "tod":
		_held_stirbt(0, 0.0)
	elif ausgang == "erfolg" and not abschnitt.gefallen:
		abschnitt.zustand = minf(100.0, abschnitt.zustand + werte.verteidigung_reparatur)
		if abschnitt.durchbruch_tage > 0:
			statistik["durchbrueche_geschlossen"] += 1
		abschnitt.durchbruch_tage = 0


func _hoellen_einsatz(option: Option) -> void:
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
	var ausgang: String = _wuerfle_ausgang(tiefe) if option.art != "fuerst" else _wuerfle_fuerstenkampf()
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
	var beute: float = werte.beute[tiefe] * werte.beute_anteil[option.art] \
			* rng.randf_range(1.0 - werte.beute_streuung, 1.0 + werte.beute_streuung)
	if ausgang == "tod":
		_held_stirbt(tiefe, beute * rng.randf())
		return
	if ausgang == "misserfolg":
		_beute_abliefern(beute * werte.misserfolg_beute)
		return
	_beute_abliefern(beute)
	_befreie_gefangene(tiefe)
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
## getragenen Beute geht verloren. Eingebaute Verbesserungen bleiben.
func _held_stirbt(index: int, getragene_beute: float) -> void:
	held.tode += 1
	held.regeneration = werte.tod_regeneration[index]
	held.energie *= 1.0 - werte.tod_energie_verlust
	_beute_abliefern(getragene_beute * (1.0 - werte.tod_beute_verlust))


## In der Basis wird die Beute aufgeteilt: ein Teil an die Front, der Rest an den Helden.
func _beute_abliefern(menge: float) -> void:
	energie_front += menge * spieler.anteil_front
	held.energie += menge * (1.0 - spieler.anteil_front)


## Ein erfolgreicher Einsatz befreit einen Anteil der Gefangenen. Sie verstärken
## sofort den Abschnitt, der Verstärkung am dringendsten braucht.
func _befreie_gefangene(tiefe: int) -> void:
	var staerke: float = gefangene * werte.befreiung_anteil[tiefe]
	if staerke <= 0.0:
		return
	var ziel: Front.Abschnitt = spieler.zuweisung(self)
	if ziel == null:
		return
	gefangene -= staerke
	befreite += staerke
	ziel.truppen_eigen += staerke


func _linie_faellt(abschnitt: Front.Abschnitt) -> void:
	_linien_gefallen += 1
	statistik["linien_gefallen"] += 1
	if werte.befreite_aktiv:
		gefangene += werte.gefangene_je_linie
	verlorene += abschnitt.bevoelkerung
	abschnitt.bevoelkerung = 0.0
	rueckhalt = maxf(0.0, rueckhalt - werte.rueckhalt_linie_faellt)
	if front.letzte_linie(abschnitt):
		_endkampf(abschnitt)
		return
	abschnitt.linie += 1
	abschnitt.zustand = 100.0
	abschnitt.truppen_eigen *= 1.0 - werte.rueckzug_verlust
	abschnitt.truppen_kirche *= 1.0 - werte.rueckzug_verlust
	abschnitt.befestigung = 0.0
	abschnitt.durchbruch_tage = 0
	abschnitt.bevoelkerung = werte.bevoelkerung_je_zone[abschnitt.linie]
	if werte.bremse_fluechtlinge:
		abschnitt.truppen_eigen += werte.fluechtlinge_rekruten


## Die Front erreicht die Basis: Der Held kämpft um den Thron, auch geschwächt.
func _endkampf(abschnitt: Front.Abschnitt) -> void:
	var chance: float = held.endkampf_chance(statistik["endkaempfe"])
	statistik["endkaempfe"] += 1
	if held.im_einsatz:
		_einsatz_abgebrochen = true
	held.regeneration = 0
	if rng.randf() < chance:
		abschnitt.zustand = werte.endkampf_wiederherstellung
		abschnitt.aufmarsch = 0.0
		abschnitt.sturm_tage = 0
		abschnitt.durchbruch_tage = 0
		return
	abschnitt.gefallen = true
	ende = "thron"
	var groesste: float = -INF
	for name_ursache: String in abschnitt.ursachen:
		if abschnitt.ursachen[name_ursache] > groesste:
			groesste = abschnitt.ursachen[name_ursache]
			ursache = name_ursache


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
		# gehaltenen Gebiet, als Energie für die Front.
		var voll: float = werte.versorgung_je_abschnitt * werte.abschnitte
		energie_front += voll * misstrauen * werte.einheit_staerke / werte.einheit_kosten / werte.befestigung_je_energie
	for i in range(_produktion.size() - 1, -1, -1):
		_produktion[i] -= 1
		if _produktion[i] <= 0:
			_produktion.remove_at(i)
			var ziel: Front.Abschnitt = spieler.zuweisung(self)
			if ziel != null:
				ziel.truppen_eigen += werte.einheit_staerke


func _lagebild_merken() -> void:
	var bild := PackedFloat32Array()
	for abschnitt in front.abschnitte:
		bild.append(front.verteidigung(abschnitt))
		bild.append(abschnitt.zustand)
	_lagebilder.append(bild)
	if _lagebilder.size() > 10:
		_lagebilder.pop_front()
