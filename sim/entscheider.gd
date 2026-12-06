class_name Entscheider
extends RefCounted
## Gemeinsame Schnittstelle aller Entscheider: Sie bekommen die Welt und die
## gültigen Optionen und liefern eine davon. So lassen sich die Regeln später
## gegen JEV oder ein LLM tauschen, ohne die Welt zu ändern.
##
## Die Regeln hier bewerten jede Option und wählen gewichtet zufällig mit dem
## Seed der Welt ("Utility AI"). Die Schärfe steuert, wie sicher die beste
## Option gewinnt: Die schlechteste bekommt das Gewicht e^-schaerfe.

var schaerfe: float = 4.0
var rng: RandomNumberGenerator


func waehle(welt: Welt, optionen: Array[Option]) -> Option:
	assert(not optionen.is_empty(), "Ein Entscheider braucht mindestens eine Option.")
	var beste: float = -INF
	var schlechteste: float = INF
	for option in optionen:
		option.wert = bewerte(welt, option)
		beste = maxf(beste, option.wert)
		schlechteste = minf(schlechteste, option.wert)
	var spanne: float = maxf(beste - schlechteste, 0.0001)
	var gewichte: Array[float] = []
	var summe: float = 0.0
	for option in optionen:
		var gewicht: float = exp(schaerfe * (option.wert - beste) / spanne)
		gewichte.append(gewicht)
		summe += gewicht
	var wurf: float = rng.randf() * summe
	for i in optionen.size():
		wurf -= gewichte[i]
		if wurf <= 0.0:
			return optionen[i]
	return optionen[-1]


## Bewertung einer Option, höher ist besser. Jeder Entscheider überschreibt sie.
func bewerte(_welt: Welt, _option: Option) -> float:
	push_error("bewerte() ist nicht überschrieben")
	return 0.0
