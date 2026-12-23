class_name Offizier
extends Reisender
## Ein in der Hölle gefallener Anführer der Hellbound (Plan 4d, Geister). Der
## Held befreit ihn aus Ketten. Er wartet am Thron ohne Wirkung und führt den
## Frontort, an dem er steht: Alle eigenen Trupps dort zählen stärker. Er
## braucht keinen Platz und kämpft nicht selbst. Fällt seine Linie, liegt er
## wieder in Ketten, bis ihn ein Fund zurückbringt.

## Identität: laufende Nummer in der Reihenfolge der ersten Befreiung, ab 1.
var nummer: int
var herkunft: int = 0
var fundstockwerk: int = 1
var bonus: float = 0.0
## In Ketten hat er keinen Ort und keinen Weg.
var in_ketten: bool = false


func _init(offizier_nummer: int, offizier_tempo: float) -> void:
	nummer = offizier_nummer
	tempo = offizier_tempo
	ort = SimWerte.BASIS


func fuehrt(ziel: String) -> bool:
	return not in_ketten and steht_in(ziel)


func kette() -> void:
	ankommen("")
	in_ketten = true


func befreie() -> void:
	ankommen(SimWerte.BASIS)
	in_ketten = false
