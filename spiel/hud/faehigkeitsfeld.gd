extends Control
## Ein Feld der Fähigkeitenleiste: Symbol, Taste, Kosten, Abklingzeit, Name.

const BREITE: float = 112.0
const KANTE: float = 86.0
const IMPULS: float = 0.42
## So lange leuchten die Riegel nach einem vergeblichen Druck.
const RIEGEL: float = 0.7

## Steht unter dem Symbol, in HoellenEinsatz._faehigkeit_texte.
var schild := Label.new()
var kosten: float

var _bild := ColorRect.new()
var _stoff := ShaderMaterial.new()
var _taste := Label.new()
var _preis := Label.new()
var _rest := Label.new()
## Die Glut vor den Kosten. Reicht der Vorrat nicht, bleibt nur ihr Umriss.
var _tropfen := Control.new()
var _mangel: bool = false
var _wartet: float = 0.0
var _war_bereit: bool = true
var _ausgeloest: float = 0.0
var _bereit: float = 0.0
var _abgelehnt: float = 0.0
var _riegel: float = 0.0


func _init(zeichen: int, taste: String, name_text: String, preis: float) -> void:
	kosten = preis
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(BREITE, 116.0)
	_stoff.shader = preload("res://spiel/hud/faehigkeit.gdshader")
	_stoff.set_shader_parameter("zeichen", zeichen)
	_stoff.set_shader_parameter("kante", KANTE)
	_bild.material = _stoff
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bild.position = Vector2((BREITE - KANTE) * 0.5, 0.0)
	_bild.size = Vector2(KANTE, KANTE)
	_bild.pivot_offset = _bild.size * 0.5
	add_child(_bild)

	_rest.add_theme_font_size_override("font_size", 26)
	_rest.add_theme_color_override("font_color", Color(1.0, 0.95, 0.84))
	_rest.add_theme_constant_override("outline_size", 8)
	_rest.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rest.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rest.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.add_child(_rest)

	_taste.theme_type_variation = "HudTaste"
	_taste.text = taste
	_taste.position = Vector2(5.0, 59.0)
	_taste.custom_minimum_size.x = 24.0
	_taste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_taste)

	_preis.text = "%d" % roundi(preis)
	_preis.theme_type_variation = "HudPreis"
	_preis.position = Vector2(67.0, 59.0)
	add_child(_preis)
	_tropfen.position = Vector2(77.0, 70.5)
	_tropfen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tropfen.draw.connect(_zeichne_tropfen)
	add_child(_tropfen)

	schild.text = name_text
	schild.add_theme_font_size_override("font_size", 15)
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	schild.position = Vector2(-4.0, KANTE + 3.0)
	schild.size = Vector2(BREITE + 8.0, 22.0)
	add_child(schild)


func _zeichne_tropfen() -> void:
	var gross: float = 1.18 if _mangel else 1.0
	var form := PackedVector2Array([Vector2(0.0, -6.5) * gross, Vector2(4.2, 0.0) * gross, Vector2(0.0, 6.5) * gross, Vector2(-4.2, 0.0) * gross])
	var ton := Color(1.0, 0.42, 0.33) if _mangel else Color(1.0, 0.55, 0.14)
	if not _mangel:
		_tropfen.draw_colored_polygon(form, ton)
	# Die Kontur glättet die Kanten der Fläche.
	_tropfen.draw_polyline(form + PackedVector2Array([form[0], form[1]]), ton, 1.9 if _mangel else 1.4, true)


## Der Druck auf die Taste blieb ohne Wirkung, weil die Glut fehlt.
func lehne_ab() -> void:
	_abgelehnt = 1.0
	_riegel = 1.0


func aktualisiere(echt: float, wartet: float, dauer: float, glut: float, wirkt: bool = false) -> void:
	var mangel: bool = glut < kosten
	if mangel != _mangel:
		_mangel = mangel
		_tropfen.queue_redraw()
	if wartet > _wartet + 0.05:
		_ausgeloest = 1.0
	_wartet = wartet
	var ist_bereit: bool = wartet <= 0.0 and not mangel
	if not ist_bereit:
		_bereit = 0.0
	elif not _war_bereit:
		_bereit = 1.0
	_war_bereit = ist_bereit
	_ausgeloest = maxf(0.0, _ausgeloest - echt / IMPULS)
	_bereit = maxf(0.0, _bereit - echt / IMPULS)
	_abgelehnt = maxf(0.0, _abgelehnt - echt / IMPULS)
	_riegel = maxf(0.0, _riegel - echt / RIEGEL) if mangel else 0.0
	_stoff.set_shader_parameter("wartet", clampf(wartet / dauer, 0.0, 1.0) if dauer > 0.0 else 0.0)
	_stoff.set_shader_parameter("mangel", 1.0 if mangel else 0.0)
	_stoff.set_shader_parameter("riegel", smoothstep(0.0, 0.5, _riegel))
	_stoff.set_shader_parameter("ausgeloest", _ausgeloest * _ausgeloest)
	_stoff.set_shader_parameter("bereit", _bereit)
	_stoff.set_shader_parameter("wirkt", 1.0 if wirkt else 0.0)
	_bild.scale = Vector2.ONE * (1.0 + 0.09 * _ausgeloest * _ausgeloest + 0.05 * sin(_bereit * PI))
	_bild.position.x = (BREITE - KANTE) * 0.5 + sin(_abgelehnt * 22.0) * 5.0 * _abgelehnt
	_rest.text = "" if wartet <= 0.0 else ("%.1f" % (ceilf(wartet * 10.0) / 10.0)).replace(".", ",")
	_stoff.set_shader_parameter("zahl", 0.0 if wartet <= 0.0 else (18.0 if _rest.text.length() < 4 else 24.0))
	_preis.add_theme_color_override("font_color", Color(1.0, 0.42, 0.33) if mangel else Color(1.0, 0.8, 0.46))
	schild.add_theme_color_override("font_color", Color(0.98, 0.9, 0.77) if ist_bereit else Color(0.72, 0.66, 0.59))
