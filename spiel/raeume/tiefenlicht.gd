class_name Tiefenlicht
extends Resource
## Licht, Nebel und Farbe einer Höllentiefe. Jede Tiefe hat eine eigene Datei
## tiefe_<Nummer>.tres mit eigener Umgebung (Spielkonzept, Abschnitt 9).
## Die Formen der Räume sind in allen Tiefen gleich.

const PFAD: String = "res://spiel/raeume/tiefe_%d.tres"

@export var umgebung: Environment
## Fahles Licht von oben.
@export var himmel_farbe := Color(0.6, 0.68, 0.78)
@export var himmel_staerke: float = 0.6
## Stein, Bodenplatten und Asche.
@export var stein := Color(0.33, 0.33, 0.36)
@export var boden := Color(0.30, 0.31, 0.335)
@export var asche := Color(0.42, 0.41, 0.42)
## Dunst im Abgrund und das Licht offener Ausgänge.
@export var dunst := Color(0.10, 0.17, 0.185)
@export var schwelle := Color(0.45, 0.80, 0.82)
## Runen im Stein. Sie heben sich vom Licht offener Ausgänge ab.
@export var rune := Color(0.46, 0.42, 1.0)
## Glut in Rissen und wie viel davon im Abgrund liegt.
@export var glut := Color(1.0, 0.16, 0.02)
@export var glutmenge: float = 0.5
## Feuer in den Schalen.
@export var feuer := Color(1.0, 0.47, 0.17)
@export var flamme := Color(1.0, 0.30, 0.045)


## Das Licht einer Tiefe. Ohne eigene Datei gilt die tiefste vorhandene.
static func der_tiefe(tiefe: int) -> Tiefenlicht:
	for nummer: int in range(maxi(1, tiefe), 0, -1):
		if ResourceLoader.exists(PFAD % nummer):
			return load(PFAD % nummer) as Tiefenlicht
	push_error("Kein Licht für die Höllentiefe %d: %s fehlt." % [tiefe, PFAD % 1])
	return null
