extends Control
## Die Karte der Höllentiefe oben rechts. Welche Räume sie zeigt und was der
## Held von ihnen weiß, bestimmt HoellenEinsatz. Hier entstehen Aussehen und
## Bewegung: Beim Raumwechsel gleiten die Reihen, die Fassung um den Raum des
## Helden leuchtet auf.

const Platte = preload("res://spiel/hud/platte.gd")

enum Zustand { UNBEKANNT, ERREICHBAR, KAMPF, GERAEUMT }

const KARTENTASTE: String = "M · Karte     "
## Gefahr und Erz, Gefangene, Geister, Platz und Seltenheit belegen bis zu fünf Zeilen.
const FELD := Vector2(124.0, 76.0)
const ABSTAND: int = 9
const SCHRITT := Vector2(FELD.x + ABSTAND, FELD.y + ABSTAND)
const RAND: float = 17.0
const GLEITEN: float = 0.4
const LEUCHTEN: float = 0.62
const FARBEN: Array[Color] = [Color(0.62, 0.58, 0.56), Color(1.0, 0.86, 0.62), Color(1.0, 0.94, 0.84), Color(0.93, 0.89, 0.83)]

var felder: Array[Label] = []
var gitter := GridContainer.new()
var _ziel := Label.new()

var _spalten: int
var _reihen: int
var _ausschnitt := Control.new()
var _band := Control.new()
var _grund: Array[ColorRect] = []
## Die Reihe, die beim Wechsel aus dem Ausschnitt gleitet.
var _abgang: Array[ColorRect] = []
var _wege := Control.new()
var _marke := Control.new()
var _ecke := Vector2i(-1, -1)
var _held := Vector2i(-1, -1)
var _plaetze: Array[Vector2i] = []
var _bekannt: Dictionary[Vector2i, int] = {}
## Räume, deren Zustand sich gerade geändert hat, mit dem Rest des Leuchtens.
var _frisch: Dictionary[Vector2i, float] = {}
var _nachbarn: Dictionary[Vector2i, Array] = {}
var _lauf: float = 1.0
var _band_von := Vector2.ZERO
var _uhr: float = 0.0


func _init(spalten: int, reihen: int) -> void:
	_spalten = spalten
	_reihen = reihen
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var innen := Vector2(spalten, reihen) * SCHRITT - Vector2.ONE * ABSTAND
	size = innen + Vector2.ONE * RAND * 2.0
	size.y += 31.0
	size.x = maxf(size.x, 260.0)
	var platte := Platte.new(0.12, 0.88)
	platte.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(platte)
	_ziel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ziel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ziel.add_theme_font_size_override("font_size", 16)
	_ziel.position = Vector2(0, innen.y + RAND + 12.0)
	_ziel.size.x = size.x
	add_child(_ziel)
	_ausschnitt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ausschnitt.clip_contents = true
	_ausschnitt.position = Vector2((size.x - innen.x) * 0.5, RAND) - Vector2.ONE * 7.0
	_ausschnitt.size = innen + Vector2.ONE * 14.0
	add_child(_ausschnitt)
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band.position = Vector2.ONE * 7.0
	_ausschnitt.add_child(_band)
	_wege.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wege.draw.connect(_zeichne_wege)
	_band.add_child(_wege)
	# Godot zeichnet nur, solange die Fläche im Bild liegt. Sie reicht deshalb
	# weiter, als das Band beim Wechsel über den Bildrand gleitet.
	_wege.position = -innen
	_wege.size = innen * 3.0
	gitter.columns = spalten
	gitter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gitter.add_theme_constant_override("h_separation", ABSTAND)
	gitter.add_theme_constant_override("v_separation", ABSTAND)
	_band.add_child(gitter)
	for i in spalten * reihen:
		var feld: Label = _neues_schild()
		var grund: ColorRect = _neuer_grund()
		grund.set_anchors_preset(Control.PRESET_FULL_RECT)
		feld.add_child(grund)
		gitter.add_child(feld)
		felder.append(feld)
		_grund.append(grund)
		_plaetze.append(Vector2i(-1, -1))
	for i in maxi(spalten, reihen):
		var grund: ColorRect = _neuer_grund()
		grund.size = FELD
		grund.show_behind_parent = false
		grund.visible = false
		grund.add_child(_neues_schild())
		_band.add_child(grund)
		_abgang.append(grund)
	_marke.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marke.draw.connect(_zeichne_marke)
	_band.add_child(_marke)


func _neues_schild() -> Label:
	var feld := Label.new()
	feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	feld.custom_minimum_size = FELD
	feld.add_theme_font_size_override("font_size", 14)
	feld.add_theme_constant_override("line_spacing", 0)
	feld.add_theme_constant_override("outline_size", 6)
	feld.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feld.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return feld


func _neuer_grund() -> ColorRect:
	var grund := ColorRect.new()
	grund.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grund.show_behind_parent = true
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://spiel/hud/kartenfeld.gdshader")
	stoff.set_shader_parameter("groesse", FELD)
	grund.material = stoff
	return grund


## Ein Feld: der Raum, sein Text und Zustand und, wenn der Held ihn betreten
## hat, die Räume hinter seinen Ausgängen.
func setze(nr: int, platz: Vector2i, text: String, zustand: Zustand, nachbarn: Array[Vector2i]) -> void:
	felder[nr].text = text
	felder[nr].add_theme_font_size_override("font_size", 11 if text.count("\n") >= 4 else 14)
	felder[nr].add_theme_color_override("font_color", FARBEN[zustand])
	if _bekannt.get(platz, zustand) != zustand:
		_frisch[platz] = 1.0
	_plaetze[nr] = platz
	_faerbe(_grund[nr], platz, zustand)
	_bekannt[platz] = zustand
	_nachbarn[platz] = nachbarn


func beende_einsatz() -> void:
	_ziel.text = _ziel.text.trim_prefix(KARTENTASTE)


## Der linke obere Platz bestimmt den Ausschnitt, auch beim seitlichen Wechsel.
func setze_held(held: Vector2i, stockwerk: int, abstieg: Vector2i) -> void:
	_ziel.text = KARTENTASTE + "Stockwerk %d" % stockwerk
	if abstieg.x >= 0:
		var weg: Vector2i = abstieg - held
		_ziel.text += " · Abstieg"
		if weg.y > 0:
			_ziel.text += " %d N" % weg.y
		if weg.x != 0:
			_ziel.text += " %d %s" % [absi(weg.x), "O" if weg.x > 0 else "W"]
	for i in felder.size():
		var platz: Vector2i = _plaetze[i]
		var rahmen := StyleBoxFlat.new()
		rahmen.bg_color = Color.TRANSPARENT
		if platz == held:
			rahmen.set_border_width_all(3)
			rahmen.border_color = Color(1.0, 0.84, 0.48)
			rahmen.set_corner_radius_all(8)
			rahmen.corner_detail = 1
			rahmen.set_expand_margin_all(2.0)
		felder[i].add_theme_stylebox_override("normal", rahmen)
	if _held != held:
		var ecke: Vector2i = _plaetze[0]
		var schritt: Vector2i = Vector2i.ZERO if _ecke.x < 0 else ecke - _ecke
		_lauf = 1.0 if _ecke.x < 0 else 0.0
		_ecke = ecke
		_band_von = Vector2(schritt.x, -schritt.y) * SCHRITT
		_marke.position = _ort(held)
		_zeige_abgang(schritt)
		_held = held
	_wege.queue_redraw()
	_bewege()


func neues_stockwerk() -> void:
	_ecke = Vector2i(-1, -1)
	_held = _ecke
	_bekannt.clear()
	_nachbarn.clear()
	_frisch.clear()


func aktualisiere(echt: float) -> void:
	_uhr += echt
	for platz: Vector2i in _frisch.keys():
		_frisch[platz] -= echt / LEUCHTEN
		if _frisch[platz] <= 0.0:
			_frisch.erase(platz)
	for i in _grund.size():
		var stoff := _grund[i].material as ShaderMaterial
		stoff.set_shader_parameter("uhr", _uhr)
		stoff.set_shader_parameter("frisch", _leuchten(_plaetze[i]))
	if _lauf < 1.0:
		_lauf = minf(1.0, _lauf + echt / GLEITEN)
		_bewege()


func _leuchten(platz: Vector2i) -> float:
	var rest: float = _frisch.get(platz, 0.0)
	return rest * rest


func _bewege() -> void:
	var t: float = smoothstep(0.0, 1.0, _lauf)
	_band.position = Vector2.ONE * 7.0 + _band_von * (1.0 - t)
	_marke.queue_redraw()
	if _lauf >= 1.0:
		for grund: ColorRect in _abgang:
			grund.visible = false


func _faerbe(grund: ColorRect, platz: Vector2i, zustand: int) -> void:
	var stoff := grund.material as ShaderMaterial
	stoff.set_shader_parameter("zustand", zustand)
	stoff.set_shader_parameter("platz", Vector2(platz))
	stoff.set_shader_parameter("frisch", _leuchten(platz))


func _zeige_abgang(schritt: Vector2i) -> void:
	for i in _abgang.size():
		var platz: Vector2i = _ecke
		if schritt.x != 0:
			platz += Vector2i(-1 if schritt.x > 0 else _spalten, -i)
		else:
			platz += Vector2i(i, -_reihen if schritt.y > 0 else 1)
		var grund: ColorRect = _abgang[i]
		grund.visible = schritt != Vector2i.ZERO and _bekannt.has(platz)
		grund.position = _ort(platz) - FELD * 0.5
		var zustand: int = _bekannt.get(platz, Zustand.UNBEKANNT)
		_faerbe(grund, platz, zustand)
		var schild := grund.get_child(0) as Label
		# Die auslaufende Reihe enthält keine Nachbarn des neuen Heldenraums.
		schild.text = "geräumt" if zustand == Zustand.GERAEUMT else "?"
		schild.add_theme_color_override("font_color", FARBEN[zustand])


## Mitte eines Raums auf dem Band.
func _ort(platz: Vector2i) -> Vector2:
	return Vector2(platz.x - _ecke.x, _ecke.y - platz.y) * SCHRITT + FELD * 0.5


## Durchgänge aus den Räumen, die der Held kennt.
func _zeichne_wege() -> void:
	_wege.draw_set_transform(-_wege.position)
	for platz: Vector2i in _nachbarn:
		if absi(platz.y - _ecke.y) > _reihen + 1 or absi(platz.x - _ecke.x) > _spalten + 1:
			continue
		for nachbar: Vector2i in _nachbarn[platz]:
			var a: Vector2 = _ort(platz)
			var b: Vector2 = _ort(nachbar)
			_wege.draw_line(a, b, Color(0.02, 0.012, 0.012), 15.0)
			_wege.draw_line(a, b, Color(0.72, 0.47, 0.22), 9.0)
			_wege.draw_line(a, b, Color(0.98, 0.74, 0.4), 3.0)


## Goldene Ecken an der Fassung des Heldenraums. Die Mitte jeder Kante bleibt
## frei für die Durchgänge. Beim Wechsel leuchtet die Fassung kurz auf.
func _zeichne_marke() -> void:
	var halb: Vector2 = FELD * 0.5 + Vector2.ONE * 3.0
	for ecke: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]:
		var spitze: Vector2 = ecke * halb
		_marke.draw_colored_polygon(PackedVector2Array([spitze + ecke * 2.0, spitze + ecke * Vector2(-17.0, 2.0), spitze + ecke * Vector2(2.0, -17.0)]), Color(0.05, 0.03, 0.02))
		_marke.draw_colored_polygon(PackedVector2Array([spitze, spitze - ecke * Vector2(12.0, 0.0), spitze - ecke * Vector2(0.0, 12.0)]), Color(1.0, 0.88, 0.58))
	if _lauf < 1.0:
		_marke.draw_rect(Rect2(-halb, halb * 2.0), Color(1.0, 0.92, 0.7, 0.9 * (1.0 - _lauf)), false, 5.0)
