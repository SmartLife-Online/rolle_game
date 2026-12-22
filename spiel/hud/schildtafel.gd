extends Label
## Der Stand des Schilds über der Fähigkeitenleiste: Paradefenster, Deckung
## und das ablaufende Fenster für den Konter.

const Platte = preload("res://spiel/hud/platte.gd")
const Zeichen = preload("res://spiel/hud/hudzeichen.gd")

enum Stand { AUS, BEREIT, DECKUNG, KONTER }

const TEXTE: Array[String] = ["", "Schild bereit zur Parade", "Deckung", "Parade!   Linksklick zum Kontern"]
const FARBEN: Array[Color] = [Color.WHITE, Color(0.72, 0.92, 1.0), Color(0.72, 0.76, 0.8), Color(1.0, 0.84, 0.42)]
const HOEHE: float = 54.0
## Darunter liegt beim Konter der Balken der Frist.
const FRIST: float = 12.0
const VORLAUF: float = 60.0
const NACHLAUF: float = 28.0

var _platte := Platte.new(0.0, 0.88, 0.0)
var _stand := Stand.AUS
## Der zuletzt gezeigte Stand. Er bestimmt das Bild auch beim Ausblenden.
var _bild := Stand.AUS
var _frist: float = 0.0
var _frisch: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_size_override("font_size", 19)
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_platte.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_platte)
	visible = false


## `frist` ist der Rest des Konterfensters von 1 bis 0.
func aktualisiere(echt: float, stand: Stand, frist: float) -> void:
	if stand != Stand.AUS and stand != _stand:
		_bild = stand
		text = TEXTE[stand]
		add_theme_color_override("font_color", FARBEN[stand])
		_platte.setze("glut", 1.0 if stand == Stand.KONTER else 0.0)
		_platte.setze("akzent", Color(1.0, 0.62, 0.16))
		var rand := StyleBoxEmpty.new()
		rand.content_margin_left = VORLAUF
		rand.content_margin_right = NACHLAUF
		rand.content_margin_bottom = 2.0 + (FRIST if stand == Stand.KONTER else 0.0)
		add_theme_stylebox_override("normal", rand)
		_frisch = 1.0
	_stand = stand
	if stand != Stand.AUS:
		_frist = frist
	_frisch = maxf(0.0, _frisch - echt * 6.0)
	# Eine genutzte oder verfallene Aufforderung verschwindet sofort, die Deckung klingt aus.
	var aus: float = 16.0 if _bild == Stand.KONTER else 6.0
	modulate.a = move_toward(modulate.a if visible else 0.0, 0.0 if stand == Stand.AUS else 1.0, echt * (aus if stand == Stand.AUS else 16.0))
	visible = modulate.a > 0.0
	pivot_offset = size * 0.5
	scale = Vector2.ONE * (1.0 + (0.08 * _frisch if _bild == Stand.KONTER else 0.0))
	queue_redraw()


## Die Fläche passt zum Inhalt des Stands.
func masse() -> Vector2:
	var breite: float = get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	return Vector2(ceilf(breite) + VORLAUF + NACHLAUF, HOEHE + (FRIST if _bild == Stand.KONTER else 0.0))


func _draw() -> void:
	var farbe: Color = get_theme_color("font_color")
	var ort := Vector2(37.0, HOEHE * 0.5)
	Zeichen.zeichne(self, "schwert" if _bild == Stand.KONTER else "schild", ort, 22.0 if _bild == Stand.KONTER else 17.0, farbe)
	if _bild == Stand.BEREIT:
		# Der offene Ring steht nur, solange die Parade möglich ist.
		draw_arc(ort, 13.0, 0.0, TAU, 32, farbe, 2.0, true)
	if _bild == Stand.KONTER:
		var ganz := Rect2(27.0, HOEHE - 7.0, size.x - 54.0, 5.0)
		draw_rect(ganz.grow(1.5), Color(0.02, 0.012, 0.012))
		draw_rect(Rect2(ganz.position, Vector2(ganz.size.x * _frist, ganz.size.y)), farbe)
