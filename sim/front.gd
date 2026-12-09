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
	var truppen_eigen: float = 0.0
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

	func _init(abschnitt_nummer: int) -> void:
		nummer = abschnitt_nummer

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
## Alle Durchbrüche der Welt, auch die durch Stürme.
var durchbrueche: int = 0
var _werte: SimWerte


func _init(werte: SimWerte) -> void:
	_werte = werte
	for i in werte.abschnitte:
		var abschnitt := Abschnitt.new(i)
		if i == 0:
			abschnitt.truppen_eigen = werte.start_truppen
		else:
			abschnitt.truppen_kirche = werte.start_truppen
		abschnitt.bevoelkerung = werte.bevoelkerung_je_zone[0]
		abschnitte.append(abschnitt)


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
		abschnitt.truppen_eigen *= 1.0 - verschleiss
		abschnitt.truppen_kirche *= 1.0 - verschleiss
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
