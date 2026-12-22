extends Node
## Zwei feste Kartenlagen zeigen alle 24 Bildmarken in Spielgröße.
## Beim Wechsel beginnt die jeweilige Lage wieder am ersten Tag.
##
## Start: godot --path . res://spiel/marken_probe.tscn

const SEED: int = 3
var _schirm: StrategieTeil


func _ready() -> void:
	_zeige(false)


func _zeige(ausbau: bool) -> void:
	var welt := Welt.new(SimWerte.fuer_spiel(), SEED, StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)
	var front: Front = welt.front
	var beginn: int = front.abschnitte.size() if ausbau else 0
	for abschnitt in front.abschnitte:
		abschnitt.aufmarsch = welt.werte.sturm_minimum
		var leitrolle: String = SimWerte.ROLLEN[beginn + abschnitt.nummer]
		var anteile: Dictionary[String, float] = {}
		for rolle in front.rollen:
			anteile[rolle] = 1.0 if rolle == leitrolle else 0.0
		var fehler: String = welt.setze_mischung(abschnitt.nummer, anteile)
		if not fehler.is_empty():
			push_error("Kartenstand der Bildmarken: %s" % fehler)
			return
	# Die drei Startarten stehen an der Mauer. Die übrigen verteilen sich auf die Kirchenfront.
	for bau: Front.Befestigung in [front.mauern["A1L1"], front.stellungen["A2L1"], front.tuerme["A3L1"]]:
		bau.stufe = 1
		bau.zustand = 100.0
	front.besetze("A1L1")
	for art: String in [SimWerte.KATAPULTE, SimWerte.PRIESTER]:
		front.stelle_auf("A2L1", welt.werte.einheit_staerke, art)
	for art: String in [SimWerte.GREIFENREITER, SimWerte.MAGIER]:
		front.stelle_auf("A3L1", welt.werte.einheit_staerke, art)
	front.befreie_offizier()
	front.legende.ankommen("A1L1")
	front.legendenfunde = 1

	if _schirm != null:
		remove_child(_schirm)
		_schirm.queue_free()
	_schirm = (load("res://spiel/strategie.tscn") as PackedScene).instantiate()
	_schirm.welt = welt
	add_child(_schirm)
	var wechsel := Button.new()
	wechsel.name = "LageWechseln"
	wechsel.text = "Lage 2 → Lage 1" if ausbau else "Lage 1 → Lage 2"
	wechsel.pressed.connect(_zeige.bind(not ausbau), CONNECT_DEFERRED)
	_schirm.find_child("Kopfzeile", true, false).add_child(wechsel)
