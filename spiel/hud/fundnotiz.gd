extends Label
## Der letzte Fund nach einem sofortigen Raumwechsel, unter dem Einsatzstand.
## Umbrochen wird nur zwischen zwei Funden. Wie bei der Statustafel zeichnet
## die Tafel ihre Zeilen selbst, das Label trägt nur den Text.

const Platte = preload("res://spiel/hud/platte.gd")

const SCHRIFT: int = 17
const ZEILENHOEHE: float = 25.0
const RAND := Vector2(28.0, 15.0)
const TRENNER: String = " · "
## Die große Meldung klingt erst aus.
const BEGINN: float = 0.1
const EINBLENDEN: float = 0.14

var _platte := Platte.new(0.12, 0.88, 0.0)
var _zeilen: Array[String] = []
var _alter: float = 0.0
var _platz: float = INF


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible_characters = 0
	add_theme_font_size_override("font_size", 1)
	_platte.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_platte)
	visible = false


## Nach dem Setzen des Textes.
func beginne() -> void:
	_alter = 0.0
	_platz = INF
	modulate.a = 0.0
	show()


func _umbrich(breite: float) -> void:
	_zeilen.clear()
	for teil: String in text.split(TRENNER):
		if not _zeilen.is_empty() and _breite(_zeilen[-1] + TRENNER + teil) <= breite - RAND.x * 2.0:
			_zeilen[-1] += TRENNER + teil
		else:
			_zeilen.append(teil)
	var laengste: float = 0.0
	for zeile: String in _zeilen:
		laengste = maxf(laengste, _breite(zeile))
	size = Vector2(laengste + RAND.x * 2.0, RAND.y * 2.0 + _zeilen.size() * ZEILENHOEHE - 6.0)
	queue_redraw()


## `breite` ist der Platz bis zur Meldung daneben. Wird er kleiner, bricht die
## Notiz neu um. Breiter wird sie nicht wieder. Die Deckkraft aus der Restzeit
## hat der Einsatz schon gesetzt.
func aktualisiere(echt: float, breite: float) -> void:
	if not visible:
		return
	if breite < _platz:
		_platz = breite
		_umbrich(breite)
	_alter += echt
	modulate.a *= smoothstep(BEGINN, BEGINN + EINBLENDEN, _alter)


func _breite(zeile: String) -> float:
	return get_theme_font("font").get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, SCHRIFT).x


func _draw() -> void:
	var schrift: Font = get_theme_font("font")
	for i: int in _zeilen.size():
		var ort := Vector2(RAND.x, RAND.y + 15.0 + i * ZEILENHOEHE)
		draw_string_outline(schrift, ort, _zeilen[i], HORIZONTAL_ALIGNMENT_LEFT, -1, SCHRIFT, 4, Color(0.02, 0.012, 0.012, 0.92))
		draw_string(schrift, ort, _zeilen[i], HORIZONTAL_ALIGNMENT_LEFT, -1, SCHRIFT, Color(1.0, 0.88, 0.62))
