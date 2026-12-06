class_name Option
extends RefCounted
## Eine gültige Wahl für einen Entscheider. Die Welt erzeugt die Optionen,
## der Entscheider bewertet sie und wählt, die Welt führt die Wahl aus.

var art: String
## Frontabschnitt, um den es geht, sonst -1.
var ziel: int = -1
## Höllentiefe 1 bis 3, sonst 0.
var tiefe: int = 0
## Bewertung durch den Entscheider, höher ist besser.
var wert: float = 0.0
## Begründung der Bewertung, für Kampfberichte und Lauschen.
var grund: String = ""


func _init(option_art: String, option_ziel: int = -1, option_tiefe: int = 0) -> void:
	art = option_art
	ziel = option_ziel
	tiefe = option_tiefe


func _to_string() -> String:
	return "%s(%d, %d)" % [art, ziel, tiefe]
