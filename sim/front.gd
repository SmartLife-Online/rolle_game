class_name Front
extends RefCounted
## Die Frontabschnitte und ihre tägliche Schlacht.
##
## Je Abschnitt und Tag verliert die aktive Linie
##     100 / haltetage_bei_gleichstand × (Druck / Verteidigung) ^ verlust_exponent
## Zustandspunkte. Fällt der Zustand auf 0, fällt die Linie.


class Abschnitt:
	var nummer: int
	## Index der aktiven Linie, 0 ist die äußerste.
	var linie: int = 0
	## Zustand der aktiven Linie, 100 bis 0.
	var zustand: float = 100.0
	var ort: String:
		get:
			return SimWerte.LINIEN[nummer][linie]
	var truppen_eigen: float:
		set(_wert):
			push_error("truppen_eigen wird aus front.trupps berechnet und kann nicht gesetzt werden.")
		get:
			var summe: float = 0.0
			var aktiv: String = ort
			for trupp in _trupps:
				if trupp.ort == aktiv and not trupp.unterwegs():
					summe += trupp.staerke
			return summe
	var _trupps: Array[Trupp]
	## Nach dem ersten Fall der letzten Linie gibt es dort keine weiteren Gefangenen.
	var wiederhergestellt: bool = false
	var truppen_kirche: float = 0.0
	var befestigung: float = 0.0
	## Dämonenheer, das sich vor dem Abschnitt sammelt. Sichtbar für die Prognose.
	var aufmarsch: float = 0.0
	var sturm_tage: int = 0
	var sturm_druck: float = 0.0
	var portale: int = 0
	## Menschen vor der aktiven Linie, die noch in Sicherheit gebracht werden müssen.
	var bevoelkerung: float = 0.0
	## Alle Linien und der Endkampf um den Thron verloren.
	var gefallen: bool = false
	## Verteidigung durch den Helden, nur am Tag seines Einsatzes.
	var held_heute: float = 0.0
	## Resttage eines offenen Durchbruchs, sonst 0.
	var durchbruch_tage: int = 0
	## Tage bis zum angekündigten Abzug der Kirche, sonst -1.
	var abzug_in: int = -1
	## Mehrverlust an Linienzustand je Ursache, über die ganze Welt gezählt.
	var ursachen: Dictionary[String, float] = {"schuebe": 0.0, "stuerme": 0.0, "portale": 0.0, "durchbrueche": 0.0, "truppenmangel": 0.0}

	func _init(abschnitt_nummer: int, trupps: Array[Trupp]) -> void:
		nummer = abschnitt_nummer
		_trupps = trupps

	## Alle Ursachen, die größte zuerst. Bei gleichem Gewicht gilt die Reihenfolge in `ursachen`.
	func ursachen_nach_gewicht() -> Array[String]:
		var namen: Array[String] = []
		namen.assign(ursachen.keys())
		var reihenfolge: Array[String] = namen.duplicate()
		namen.sort_custom(func(a: String, b: String) -> bool:
			if ursachen[a] != ursachen[b]:
				return ursachen[a] > ursachen[b]
			return reihenfolge.find(a) < reihenfolge.find(b))
		return namen


## So viele Tage rechnet tage_bis_fall() höchstens voraus. Der Wert umfasst auch einen Fall am letzten Tag.
const PROGNOSE_HORIZONT: int = 60

var abschnitte: Array[Abschnitt] = []
var trupps: Array[Trupp] = []
## Alle Durchbrüche der Welt, auch die durch Stürme.
var durchbrueche: int = 0
var _werte: SimWerte


func _init(werte: SimWerte) -> void:
	_werte = werte
	for i in werte.abschnitte:
		var abschnitt := Abschnitt.new(i, trupps)
		if i == 0:
			for j in SimWerte.START_TRUPPS:
				trupps.append(Trupp.new(abschnitt.ort, werte.start_truppen / SimWerte.START_TRUPPS))
		else:
			abschnitt.truppen_kirche = werte.start_truppen
		abschnitt.bevoelkerung = werte.bevoelkerung_je_zone[0]
		abschnitte.append(abschnitt)


func gehalten(ort: String) -> bool:
	if ort == SimWerte.BASIS:
		return true
	for abschnitt in abschnitte:
		var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
		if not abschnitt.gefallen and linien.find(ort) >= abschnitt.linie:
			return true
	return false


## Kürzester begehbarer Weg ohne Startort (Dijkstra). Leer, wenn kein Zug möglich ist.
func weg(start: String, ziel: String) -> Array[String]:
	var route: Array[String] = []
	if start == ziel or not gehalten(start) or not gehalten(ziel):
		return route
	var offen: Array[String] = [start]
	var kosten: Dictionary[String, int] = {start: 0}
	var davor: Dictionary[String, String] = {}
	while not offen.is_empty():
		var ort: String = offen[0]
		for kandidat in offen:
			if kosten[kandidat] < kosten[ort]:
				ort = kandidat
		if ort == ziel:
			while ort != start:
				route.push_front(ort)
				ort = davor[ort]
			break
		offen.erase(ort)
		for nach: String in _werte.nachbarn[ort]:
			var tage: int = kosten[ort] + _werte.nachbarn[ort][nach]
			if (kosten.has(nach) and kosten[nach] <= tage) or not gehalten(nach):
				continue
			if not kosten.has(nach):
				offen.append(nach)
			kosten[nach] = tage
			davor[nach] = ort
	return route


func marschiere() -> void:
	for trupp in trupps:
		if trupp.unterwegs():
			trupp.marsch_tage += 1
			if trupp.resttage(_werte) <= 0:
				trupp.ankommen(trupp.zielort())


## Erst nach allen Rückzügen des Tages. Auf dem Hinweg entscheidet die
## erste Sperre vor dem Trupp, unabhängig von der Reihenfolge der Fälle.
func sperre(gefallene: Array[String]) -> void:
	for trupp in trupps:
		if not trupp.unterwegs():
			continue
		if trupp.rueckweg == 0.0:
			_kuerze_marsch(trupp, gefallene)
		# Auch während des Rückmarschs kann der Startort fallen.
		while trupp.rueckweg > 0.0 and not gehalten(trupp.zielort()):
			var nach: String = rueckzugslinie(trupp.zielort())
			if nach.is_empty():
				push_error("Keine Rückzugslinie für %s." % trupp.zielort())
				break
			trupp.weg.append(nach)


func _kuerze_marsch(trupp: Trupp, gefallene: Array[String]) -> void:
	var geschafft: float = trupp.marsch_tage * trupp.tempo
	var strecke: int = 0
	var von: String = trupp.ort
	var halt: int = 0
	var bis_halt: int = 0
	for i in trupp.weg.size():
		var ort: String = trupp.weg[i]
		strecke += _werte.nachbarn[von][ort]
		if ort in gefallene and strecke > geschafft:
			trupp.weg.resize(halt)
			if geschafft == bis_halt:
				trupp.ankommen(trupp.zielort())
			elif geschafft > bis_halt:
				trupp.ort = trupp.zielort()
				trupp.weg.clear()
				trupp.rueckweg = geschafft - bis_halt
				trupp.marsch_tage = 0
			return
		if gehalten(ort):
			halt = i + 1
			bis_halt = strecke
		von = ort


static func rueckzugslinie(ort: String) -> String:
	for linien: Array in SimWerte.LINIEN:
		var index: int = linien.find(ort)
		if index >= 0:
			return linien[index + 1] if index + 1 < linien.size() else SimWerte.BASIS
	return ""


func rueckzug(alt: String, neu: String) -> void:
	var bleibt: float = maxf(0.0, 1.0 - _werte.rueckzug_verlust)
	_verluste(alt, bleibt)
	for trupp in trupps:
		if trupp.steht_in(alt):
			trupp.ort = neu
	if _werte.bremse_fluechtlinge:
		trupps.append(Trupp.new(neu, _werte.fluechtlinge_rekruten))


func _verluste(ort: String, bleibt: float) -> void:
	for i in range(trupps.size() - 1, -1, -1):
		var trupp: Trupp = trupps[i]
		if trupp.steht_in(ort):
			trupp.staerke *= bleibt
			if trupp.staerke <= 0.0:
				trupps.remove_at(i)


func oeffne_durchbruch(abschnitt: Abschnitt) -> void:
	abschnitt.durchbruch_tage = _werte.durchbruch_dauer
	durchbrueche += 1


func letzte_linie(abschnitt: Abschnitt) -> bool:
	return abschnitt.linie >= _werte.linien_je_abschnitt - 1


func verteidigung(abschnitt: Abschnitt) -> float:
	var staerke: float = abschnitt.truppen_eigen + abschnitt.truppen_kirche + abschnitt.befestigung + abschnitt.held_heute
	return maxf(staerke * _kurze_front(abschnitt), 1.0)


func druck(abschnitt: Abschnitt, grunddruck: float, faktor: float) -> float:
	var sturm: float = abschnitt.sturm_druck if abschnitt.sturm_tage > 0 else 0.0
	return (grunddruck + abschnitt.portale * _werte.portal_druck + sturm) * faktor


func verlust(druck_wert: float, verteidigung_wert: float) -> float:
	return 100.0 / _werte.haltetage_bei_gleichstand * pow(maxf(druck_wert, 0.0) / verteidigung_wert, _werte.verlust_exponent)


## Tage, bis die aktive Linie fällt, wenn alles bleibt, wie es die Menschen
## sehen: ohne künftige Schübe, Stürme und Durchbrüche. Laufende zählen nur für ihre Resttage.
func tage_bis_fall(abschnitt: Abschnitt, grunddruck: float, faktor: float) -> float:
	return _tage_bis_fall(abschnitt, grunddruck, faktor, abschnitt.sturm_tage, abschnitt.sturm_druck, abschnitt.durchbruch_tage)


## Wie tage_bis_fall(), falls das Heer, das sich sichtbar vor dem Abschnitt sammelt, heute
## stürmt und die Linie bricht (Fuerst.handle). Beide Zahlen zusammen sind die Spanne der
## Prognose. Ohne ein Heer, das stürmen kann, sind sie gleich.
func tage_bis_fall_bei_sturm(abschnitt: Abschnitt, grunddruck: float, faktor: float) -> float:
	if abschnitt.sturm_tage > 0 or abschnitt.aufmarsch < _werte.sturm_minimum:
		return tage_bis_fall(abschnitt, grunddruck, faktor)
	return _tage_bis_fall(abschnitt, grunddruck, faktor, _werte.sturm_dauer,
			abschnitt.aufmarsch * _werte.sturm_wirkung, _werte.durchbruch_dauer)


func _tage_bis_fall(abschnitt: Abschnitt, grunddruck: float, faktor: float,
		sturm_tage: int, sturm_druck: float, durchbruch_tage: int) -> float:
	var zustand: float = abschnitt.zustand
	var staerke: float = verteidigung(abschnitt)
	var ohne_sturm: float = (grunddruck + abschnitt.portale * _werte.portal_druck) * faktor
	var tage: int = 0
	while zustand > 0.0 and tage < PROGNOSE_HORIZONT:
		var sturm: float = sturm_druck * faktor if tage < sturm_tage else 0.0
		zustand -= verlust(ohne_sturm + sturm, staerke)
		if tage < durchbruch_tage:
			zustand -= _werte.durchbruch_verlust
		tage += 1
	return float(tage)


## Berechnet die Schlacht eines Tages. Liefert die Abschnitte, deren aktive Linie heute fällt.
func schlacht(grunddruck: float, grunddruck_anfang: float, faktor: float, rng: RandomNumberGenerator) -> Array[Abschnitt]:
	var gefallene: Array[Abschnitt] = []
	for abschnitt in abschnitte:
		if abschnitt.gefallen:
			continue
		var staerke: float = verteidigung(abschnitt)
		var sturm: float = abschnitt.sturm_druck if abschnitt.sturm_tage > 0 else 0.0
		var portale: float = abschnitt.portale * _werte.portal_druck
		var gesamt: float = druck(abschnitt, grunddruck, faktor)
		var heute: float = verlust(gesamt, staerke)
		abschnitt.zustand -= heute
		if abschnitt.durchbruch_tage > 0:
			abschnitt.zustand -= _werte.durchbruch_verlust
			abschnitt.ursachen["durchbrueche"] += _werte.durchbruch_verlust
			abschnitt.durchbruch_tage -= 1
		elif rng.randf() < _werte.durchbruch_chance * gesamt / staerke:
			oeffne_durchbruch(abschnitt)
		# Ursachen: Mehrverlust gegenüber demselben Tag ohne die jeweilige Ursache.
		var soll: float = _werte.start_truppen * _kurze_front(abschnitt)
		abschnitt.ursachen["stuerme"] += heute - verlust(gesamt - sturm * faktor, staerke)
		abschnitt.ursachen["portale"] += heute - verlust(gesamt - portale * faktor, staerke)
		abschnitt.ursachen["schuebe"] += heute - verlust(gesamt - (grunddruck - grunddruck_anfang) * faktor, staerke)
		abschnitt.ursachen["truppenmangel"] += heute - verlust(gesamt, maxf(staerke, soll))
		var verschleiss: float = heute / 100.0 * _werte.verschleiss_truppen
		var bleibt: float = maxf(0.0, 1.0 - verschleiss)
		_verluste(abschnitt.ort, bleibt)
		abschnitt.truppen_kirche *= bleibt
		abschnitt.befestigung *= 1.0 - _werte.befestigung_verfall_je_tag
		if abschnitt.sturm_tage > 0:
			abschnitt.sturm_tage -= 1
		if abschnitt.zustand <= 0.0:
			gefallene.append(abschnitt)
	return gefallene


## Bremsende Regel: Hinter jeder aufgegebenen Linie ist die Front kürzer und hält besser.
func _kurze_front(abschnitt: Abschnitt) -> float:
	if not _werte.bremse_kurze_front:
		return 1.0
	return 1.0 + _werte.kurze_front_bonus * abschnitt.linie
