extends "res://spiel/hud/hinweistafel.gd"
## Der Weg vom Ergebnis zurück zur Basis, mit Fehlern beim Sichern. Er liegt
## über dem Einsatz in der Anzeige des Spiels und läuft deshalb von selbst.


func _init() -> void:
	super()
	theme = preload("res://spiel/hud/hud_thema.tres")
	unten = 10.0
	setze_art(Art.WEITER)


func _process(delta: float) -> void:
	aktualisiere(delta, 0.0, 0.0, true)
