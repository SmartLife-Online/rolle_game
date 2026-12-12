class_name Trupp
extends RefCounted
## Beim Hinmarsch ist ort der Start, beim Rückmarsch der Ort, zu dem der
## Trupp umkehrt. Der Weg enthält die danach noch zu besuchenden Orte.

var ort: String
var staerke: float
var tempo: float = SimWerte.TEMPO
var weg: Array[String] = []
var marsch_tage: int = 0
## Wegtage vom Umkehrpunkt zurück bis ort. Ist ort gefallen, führt weg
## von dort zur Rückzugslinie. Die Uhr läuft ab dem Umkehren neu.
var rueckweg: float = 0.0


func _init(start: String, anzahl: float) -> void:
	ort = start
	staerke = anzahl


func steht_in(ziel: String) -> bool:
	return ort == ziel and not unterwegs()


func unterwegs() -> bool:
	return not weg.is_empty() or rueckweg > 0.0


func zielort() -> String:
	return ort if weg.is_empty() else weg[-1]


func gueltige_werte() -> bool:
	# Auch die längste schleifenfreie Route muss als Anzahl Tage in einen
	# 64-Bit-Integer passen. Auf der festen Karte ist jede Kante höchstens 2 lang.
	return is_finite(staerke) and staerke > 0.0 and is_finite(tempo) and tempo > 0.0 \
			and SimWerte.WEGE.size() * 2.0 / tempo < float(0x7fffffffffffffff)


func ankommen(ziel: String) -> void:
	ort = ziel
	weg.clear()
	marsch_tage = 0
	rueckweg = 0.0


func resttage(werte: SimWerte) -> int:
	return reisezeit(werte, ort, weg, tempo, rueckweg) - marsch_tage


static func reisezeit(werte: SimWerte, von: String, route: Array[String], geschwindigkeit: float,
		zusatz: float = 0.0) -> int:
	if not werte.reisezeit:
		return 0
	var laenge: int = 0
	for nach in route:
		laenge += werte.nachbarn[von][nach]
		von = nach
	return ceili((laenge + zusatz) / geschwindigkeit)
