extends Control
## Die Bedienung in den unteren Ecken: links Bewegung und Angriff, rechts
## Abwehr und Einsatz. Jede Zeile behält ihren Platz. Was gerade nicht gilt,
## blendet aus.

const ZEILE: float = 29.0
const UNTEN: float = 14.0
const BREITE: float = 320.0
const SCHRIFT: int = 15
const GRUND := Color(0.02, 0.014, 0.018, 0.66)
## So weit läuft der Grund nach innen und nach oben aus.
const AUSLAUF := Vector2(56.0, 12.0)

var _rechts: bool
## Taste und Wirkung, von unten nach oben, und je Zeile ihr Feld.
var _zeilen: Array[PackedStringArray]
var _felder: Array[Control] = []
var _grund: float = 1.0


func _init(rechts: bool, zeilen: Array[PackedStringArray]) -> void:
	_rechts = rechts
	_zeilen = zeilen
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if rechts else Control.PRESET_BOTTOM_LEFT)
	for i: int in zeilen.size():
		var feld := Control.new()
		feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
		feld.position = Vector2(-BREITE if rechts else 0.0, -(i + 1) * ZEILE - UNTEN)
		feld.size = Vector2(BREITE, ZEILE)
		feld.modulate.a = 0.0
		feld.draw.connect(_zeichne_zeile.bind(feld, zeilen[i]))
		add_child(feld)
		_felder.append(feld)


## `gilt` nennt die Tasten, die gerade etwas bewirken, `blende` die Dauer eines
## Wechsels in Sekunden, `grund` die Deckung des Schattens hinter den Zeilen.
func aktualisiere(echt: float, gilt: PackedStringArray, blende: float, grund: float) -> void:
	if grund != _grund:
		_grund = grund
		queue_redraw()
	for i: int in _zeilen.size():
		var ziel: float = 1.0 if _zeilen[i][0] in gilt else 0.0
		if _felder[i].modulate.a != ziel:
			_felder[i].modulate.a = move_toward(_felder[i].modulate.a, ziel, echt / blende)
			queue_redraw()


func _zeichne_zeile(feld: Control, zeile: PackedStringArray) -> void:
	var schrift: Font = get_theme_font("font", "Label")
	var taste: float = maxf(26.0, _breite(zeile[0], SCHRIFT) + 14.0)
	# Links steht die Taste außen, rechts ebenso.
	var x_taste: float = BREITE - 24.0 - taste if _rechts else 24.0
	var ort := Vector2(x_taste - 9.0 - _breite(zeile[1], SCHRIFT + 1) if _rechts else x_taste + taste + 9.0, 17.0)
	feld.draw_style_box(get_theme_stylebox("normal", "HudTaste"), Rect2(x_taste, 0.0, taste, 24.0))
	feld.draw_string(schrift, Vector2(x_taste + (taste - _breite(zeile[0], SCHRIFT)) * 0.5, 16.0), zeile[0],
			HORIZONTAL_ALIGNMENT_LEFT, -1, SCHRIFT, Color(1.0, 0.93, 0.79))
	feld.draw_string_outline(schrift, ort, zeile[1], HORIZONTAL_ALIGNMENT_LEFT, -1, SCHRIFT + 1, 5, Color(0.02, 0.012, 0.012, 0.9))
	feld.draw_string(schrift, ort, zeile[1], HORIZONTAL_ALIGNMENT_LEFT, -1, SCHRIFT + 1, Color(0.87, 0.81, 0.72))


## Der Grund ist ein Schatten in der Ecke: Er reicht bis zum Bildrand und läuft
## neben und über den Zeilen aus.
func _draw() -> void:
	var voll: float = 0.0
	for zeile: PackedStringArray in _zeilen:
		voll = maxf(voll, 9.0 + maxf(26.0, _breite(zeile[0], SCHRIFT) + 14.0) + _breite(zeile[1], SCHRIFT + 1))
	for i: int in _felder.size():
		var unten: float = 0.0 if i == 0 else -i * ZEILE - UNTEN - 2.0
		var oben: float = -(i + 1) * ZEILE - UNTEN - 2.0
		var da: float = _felder[i].modulate.a * _grund
		var darueber: float = _felder[i + 1].modulate.a * _grund if i + 1 < _felder.size() else 0.0
		_flaeche(unten, oben, voll, da, da)
		_flaeche(oben, oben - AUSLAUF.y, voll, maxf(0.0, da - darueber), 0.0)


func _flaeche(unten: float, oben: float, voll: float, deckung_unten: float, deckung_oben: float) -> void:
	if deckung_unten <= 0.0:
		return
	var seite: float = -1.0 if _rechts else 1.0
	var a := Color(GRUND, GRUND.a * deckung_unten)
	var b := Color(GRUND, GRUND.a * deckung_oben)
	var aus := Color(GRUND, 0.0)
	var ende: float = voll + AUSLAUF.x
	draw_polygon([Vector2(0.0, unten), Vector2(seite * voll, unten), Vector2(seite * voll, oben), Vector2(0.0, oben)], [a, a, b, b])
	draw_polygon([Vector2(seite * voll, unten), Vector2(seite * ende, unten), Vector2(seite * ende, oben), Vector2(seite * voll, oben)], [a, aus, aus, b])


func _breite(text: String, groesse: int) -> float:
	return get_theme_font("font", "Label").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
