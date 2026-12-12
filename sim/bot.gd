class_name Bot
extends Entscheider
## Spielt den Spieler. Er wählt die Einsätze des Helden nach Profil und
## Strategie und erledigt den Strategie-Teil nach festen Regeln, die für alle
## Strategien gleich sind. So vergleicht ein Lauf nur die Wahl der Einsätze.
##
## Bewertet wird in Linienpunkten: wie viel Zustand der Front ein Einsatz
## voraussichtlich bewahrt, umgerechnet auf einen Tag.

## Die drei Strategien des Umsetzungsplans. "untaetig" schickt den Helden nie
## los und zeigt, wie lange die Front ohne ihn hält.
const STRATEGIEN: Array[String] = ["verteidigen", "hoelle", "gemischt"]
const ERLAUBT: Dictionary = {
	"verteidigen": ["verteidigen", "warten"],
	"hoelle": ["energie", "nachschub", "portal", "fuerst", "warten"],
	"gemischt": ["verteidigen", "energie", "nachschub", "portal", "fuerst", "warten"],
	"untaetig": ["warten"],
}

var strategie: String
## Anteil der Beute aus der Hölle, den der Bot als Erz sammelt (SimWerte.bot_anteil_front).
var anteil_front: float
var _werte: SimWerte

var _prognose: Array[float] = []
var _wichtigkeit: Array[float] = []
var _knappste_letzte_linie: float = INF
var _grunddruck: float = 0.0
var _faktor: float = 1.0


func _init(welt_rng: RandomNumberGenerator, werte: SimWerte, bot_strategie: String) -> void:
	assert(ERLAUBT.has(bot_strategie), "Unbekannte Strategie: %s" % bot_strategie)
	rng = welt_rng
	_werte = werte
	strategie = bot_strategie
	schaerfe = werte.bot_schaerfe
	anteil_front = werte.bot_anteil_front


func erlaubt(art: String) -> bool:
	return art in ERLAUBT[strategie]


func waehle(welt: Welt, optionen: Array[Option]) -> Option:
	_lage_erfassen(welt)
	return super.waehle(welt, optionen)


func bewerte(welt: Welt, option: Option) -> float:
	var held: SimHeld = welt.held
	var werte: SimWerte = welt.werte
	if option.art == "warten":
		return 0.0
	if option.art == "verteidigen":
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
		var staerke: float = welt.front.verteidigung(abschnitt)
		var druck: float = welt.front.druck(abschnitt, _grunddruck, _faktor)
		var entlastung: float = welt.front.verlust(druck, staerke) - welt.front.verlust(druck, staerke + held.verteidigungsstaerke())
		# Ein geschlossener Durchbruch erspart dessen restlichen Zusatzverlust.
		var geschlossen: float = werte.verteidigung_reparatur + werte.durchbruch_verlust * maxi(0, abschnitt.durchbruch_tage - 1)
		# Dazu die erwartete Energie des Helden aus dem Einsatz.
		var gewinn: float = (entlastung + _erfolg(held, 0) * geschlossen) * _wichtigkeit[option.ziel] \
				+ werte.verteidigung_energie * _beuteanteil(held, 0) * _energiewert()
		return _je_tag(welt, gewinn, 1, 0)
	# Einsätze in der Hölle: Wirkung und Befreite bei Erfolg, dazu die erwartete Beute, abzüglich Übergang.
	var tiefe: int = option.tiefe
	var dauer: int = tiefe
	var wirkung: float = 0.0
	var erfolg: float = _erfolg(held, tiefe)
	match option.art:
		"nachschub":
			var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
			wirkung = abschnitt.aufmarsch * werte.nachschub_wirkung[tiefe] * werte.sturm_wirkung \
					* werte.sturm_dauer * _verlust_je_druck(welt, abschnitt) * _wichtigkeit[option.ziel]
		"portal":
			var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
			dauer = werte.portal_tage
			wirkung = werte.portal_druck * _verlust_je_druck(welt, abschnitt) * werte.bot_portal_resttage \
					* _wichtigkeit[option.ziel] + werte.bot_tatwert
		"fuerst":
			dauer = werte.fuerst_tage
			wirkung = werte.bot_siegwert
			erfolg = (1.0 - held.todeschance(tiefe)) * held.fuerst_chance()
	var beute: float = werte.beute[tiefe] * werte.beute_anteil[option.art] * _beuteanteil(held, tiefe)
	var kosten: float = 0.0 if option.art == "portal" else welt.uebergangskosten(tiefe)
	# Befreite Gefallene verstärken die Front, ohne Gefangene ist der Summand null.
	var befreit: float = erfolg * welt.gefangene * werte.befreiung_anteil[tiefe] * werte.bot_staerkewert
	var gewinn: float = erfolg * wirkung + (beute - kosten) * _energiewert() + befreit
	# Wer geht, während eine letzte Linie zu fallen droht, riskiert die Welt.
	if _knappste_letzte_linie <= dauer:
		gewinn *= 0.1
	elif _knappste_letzte_linie <= dauer + 2:
		gewinn *= 0.5
	return _je_tag(welt, gewinn, dauer, tiefe)


## Der Strategie-Teil: das Erz der Basis verbauen, den Helden aufsteigen lassen,
## bessere Gegenstände anlegen, bei drohendem Fall einer letzten Linie die Kirche um Hilfe bitten.
func verwalte(welt: Welt) -> void:
	for trupp in welt.trupps_in(SimWerte.BASIS):
		var abschnitt: Front.Abschnitt = zuweisung(welt)
		if abschnitt != null:
			_gilt(welt.ziehe([trupp], abschnitt.ort))
	_lage_erfassen(welt)
	var werte: SimWerte = welt.werte
	if werte.bot_verlegt:
		_verlege(welt)
	if welt.erz > 0.0:
		var ziel: Front.Abschnitt = zuweisung(welt)
		if ziel != null:
			_gilt(welt.befestige(ziel.nummer, welt.erz))
	# Wer in die Hölle geht, behält Energie für den teuersten Übergang zurück.
	var reserve: float = 0.0 if strategie == "verteidigen" else welt.uebergangskosten(3)
	while true:
		var kosten: float = welt.held.aufstiegskosten()
		if is_finite(kosten) and kosten > 0.0 and not welt.held.hat_aufstiegsenergie(kosten, reserve):
			break
		if not _gilt(welt.steige_auf(reserve)):
			break
	# Von hinten, denn ein Gegenstand für einen freien Platz verlässt den Rucksack.
	# Ein getauschter bleibt an seiner Stelle und hat den kleineren Wert.
	for index in range(welt.held.rucksack.size() - 1, -1, -1):
		var gegenstand: Dictionary = welt.held.rucksack[index]
		if Gegenstand.wert(gegenstand) > Gegenstand.wert(welt.held.plaetze[gegenstand["platz"]]):
			_gilt(welt.lege_an(index))
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen or not welt.front.letzte_linie(abschnitt):
			continue
		if _prognose[abschnitt.nummer] <= werte.bot_bitte_ab_tagen and welt.kirche.bitte(welt, abschnitt):
			break


## Anders als bei neuen Trupps zählen hier die tatsächlichen Tage bis zum Fall.
func _verlege(welt: Welt) -> void:
	var kurz: int = _prognose.find(_prognose.min())
	var laengste: float = _prognose.max()
	var ziel: String = welt.front.abschnitte[kurz].ort
	for quelle in welt.front.abschnitte:
		if quelle.nummer == kurz or quelle.gefallen or _prognose[quelle.nummer] != laengste:
			continue
		var trupps: Array[Trupp] = welt.trupps_in(quelle.ort)
		if trupps.is_empty():
			continue
		var route: Array[String] = welt.front.weg(quelle.ort, ziel)
		if route.is_empty():
			continue
		for trupp in trupps:
			if Trupp.reisezeit(_werte, quelle.ort, route, trupp.tempo) < _prognose[kurz]:
				_gilt(welt.ziehe([trupp], ziel))
				return


## Der Abschnitt, der Verstärkung am dringendsten braucht. Letzte Linien zählen doppelt.
func zuweisung(welt: Welt) -> Front.Abschnitt:
	var grunddruck: float = welt.grunddruck()
	var faktor: float = welt.fuerst.druckfaktor(welt)
	var beste: Front.Abschnitt = null
	var beste_tage: float = INF
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			continue
		var tage: float = welt.front.tage_bis_fall(abschnitt, grunddruck, faktor)
		if welt.front.letzte_linie(abschnitt):
			tage *= 0.5
		if tage < beste_tage:
			beste_tage = tage
			beste = abschnitt
	return beste


## Der Bot wählt nur, was gilt. Eine Meldung der Welt zeigt deshalb einen Programmfehler.
func _gilt(meldung: String) -> bool:
	if not meldung.is_empty():
		push_error("Die Welt lehnt eine Handlung des Bots ab: %s" % meldung)
	return meldung.is_empty()


func _lage_erfassen(welt: Welt) -> void:
	_grunddruck = welt.grunddruck()
	_faktor = welt.fuerst.druckfaktor(welt)
	_prognose.clear()
	_wichtigkeit.clear()
	_knappste_letzte_linie = INF
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			_prognose.append(INF)
			_wichtigkeit.append(0.0)
			continue
		var tage: float = welt.front.tage_bis_fall(abschnitt, _grunddruck, _faktor)
		var letzte: bool = welt.front.letzte_linie(abschnitt)
		_prognose.append(tage)
		_wichtigkeit.append((3.0 if letzte else 1.0) * clampf(8.0 / maxf(tage, 1.0), 0.3, 4.0))
		if letzte:
			_knappste_letzte_linie = minf(_knappste_letzte_linie, tage)


## Wert einer Einheit Beute in Linienpunkten, Energie wie Erz.
func _energiewert() -> float:
	return _werte.bot_staerkewert * _werte.befestigung_je_erz


## Chance, den Einsatz zu überleben und sein Ziel zu erreichen.
func _erfolg(held: SimHeld, index: int) -> float:
	return (1.0 - held.todeschance(index)) * held.erfolgschance(index)


## Erwarteter Anteil der Beute, der in der Basis ankommt, wie ihn Welt._hoellen_einsatz
## und Welt._verteidigungsenergie verteilen.
func _beuteanteil(held: SimHeld, index: int) -> float:
	var tod: float = held.todeschance(index)
	var erfolg: float = held.erfolgschance(index)
	var ueberlebt: float = erfolg + (1.0 - erfolg) * _werte.misserfolg_beute
	return (1.0 - tod) * ueberlebt + tod * 0.5 * (1.0 - _werte.tod_beute_verlust)


## Gewinn je erwartetem Spieltag. Ein Tod kostet Energie, verkürzt den Einsatz
## auf einen zufälligen Tag und hängt die Regeneration an.
func _je_tag(welt: Welt, gewinn: float, dauer: int, index: int) -> float:
	var tod: float = welt.held.todeschance(index)
	var energieverlust: float = welt.held.energie * _werte.tod_energie_verlust * _energiewert()
	var tage: float = (1.0 - tod) * dauer + tod * ((dauer + 1) / 2.0 + _werte.tod_regeneration[index])
	return (gewinn - tod * energieverlust) / tage


func _verlust_je_druck(welt: Welt, abschnitt: Front.Abschnitt) -> float:
	var staerke: float = welt.front.verteidigung(abschnitt)
	var druck: float = welt.front.druck(abschnitt, _grunddruck, _faktor)
	return welt.front.verlust(druck + 1.0, staerke) - welt.front.verlust(druck, staerke)
