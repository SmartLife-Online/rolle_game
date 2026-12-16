extends Node
## Ein Kartenstand, der alle elf Bildmarken des Kerns von Teil 4d zugleich zeigt,
## zum Beurteilen in Spielgröße: drei eigene Arten, drei Dämonen, Mauer, drei
## Siedlungen und Offizier.
##
## Start: godot --path . res://spiel/marken_probe.tscn

const SEED: int = 3


func _ready() -> void:
	var welt := Welt.new(SimWerte.new(), SEED, StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)
	# Vor jedem Abschnitt führt eine andere Rolle der Dämonen.
	var rollen: Array[String] = welt.front.rollen
	var rest: float = 0.4 / (rollen.size() - 1)
	for nummer in welt.front.abschnitte.size():
		var anteile: Dictionary[String, float] = {}
		for i in rollen.size():
			anteile[rollen[i]] = 0.6 if i == nummer % rollen.size() else rest
		var fehler: String = welt.setze_mischung(nummer, anteile)
		if not fehler.is_empty():
			push_error("Kartenstand der Bildmarken: %s" % fehler)
	# Die fertige Mauer steht ohne Bauzeit an der eigenen Linie mit den drei Arten.
	var ort: String = welt.front.abschnitte[0].ort
	var mauer: Front.Mauer = welt.front.mauern[ort]
	mauer.stufe = 1
	mauer.zustand = 100.0
	welt.front.besetze(ort)
	# Der Offizier wartet am Thron.
	welt.front.befreie_offizier()
	var schirm: StrategieTeil = (load("res://spiel/strategie.tscn") as PackedScene).instantiate()
	schirm.welt = welt
	add_child(schirm)
