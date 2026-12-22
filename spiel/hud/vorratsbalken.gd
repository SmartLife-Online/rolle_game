extends ProgressBar
## Ein Vorrat in seiner Fassung (balken.gdshader): Leben, Glut oder der Stand
## des Rituals. `value` ist wie bei jedem Balken der Anteil in Prozent und
## steht sofort im Bild. Verlust und Gewinn laufen in echter Zeit nach.

enum Art { LEBEN, GLUT, RITUAL }

## Erst nach dieser Zeit zieht der Verlust nach.
const VERLUST_STEHT: float = 0.35
const VERLUST_TEMPO: float = 0.7
const GEWINN_DAUER: float = 0.75
## So lange blitzt ein verlorenes Stück Leben hell auf.
const BLITZ_DAUER: float = 0.16

## Kleinere Zunahmen, etwa die stete Glut, leuchten nicht auf.
var gewinn_ab: float = 0.02

var _art: Art
var _stoff := ShaderMaterial.new()
var _anteil: float = 1.0
var _spur: float = 1.0
var _spur_steht: float = 0.0
var _gewinn: float = 0.0
var _blitz: float = 0.0
var _uhr: float = 0.0
var _gefahr: float = 0.0


func _init(art: Art, spitze: int, groesse: Vector2) -> void:
	_art = art
	show_percentage = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("fill", StyleBoxEmpty.new())
	add_theme_stylebox_override("background", StyleBoxEmpty.new())
	size = groesse
	value = 100.0
	_stoff.shader = preload("res://spiel/hud/balken.gdshader")
	_stoff.set_shader_parameter("art", art)
	_stoff.set_shader_parameter("spitze", spitze)
	_stoff.set_shader_parameter("groesse", groesse)
	material = _stoff


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)


func setze(name_wert: String, wert: Variant) -> void:
	_stoff.set_shader_parameter(name_wert, wert)


## Die Gefahr im Takt des Herzschlags, für Balken und Bildrand gleich.
func puls() -> float:
	return _gefahr * (0.7 + 0.3 * sin(_uhr * 5.2))


## `gefahr` von 0 bis 1 lässt die Fassung ruhig pulsieren.
func aktualisiere(echt: float, gefahr: float = 0.0) -> void:
	_uhr += echt
	var neu: float = value / 100.0
	if neu < _anteil - 0.001:
		_spur_steht = VERLUST_STEHT
		_blitz = 1.0
		_gewinn = 0.0
	elif neu > _anteil + gewinn_ab:
		_stoff.set_shader_parameter("gewinn_ab", _anteil)
		_gewinn = 1.0
	_anteil = neu
	_spur_steht -= echt
	if _spur_steht <= 0.0:
		_spur = maxf(neu, _spur - VERLUST_TEMPO * echt)
	# Ohne Leben ist der Balken sofort leer.
	_spur = maxf(_spur, neu) if neu > 0.0 or _art != Art.LEBEN else 0.0
	_gewinn = maxf(0.0, _gewinn - echt / GEWINN_DAUER)
	_blitz = maxf(0.0, _blitz - echt / BLITZ_DAUER)
	_gefahr = move_toward(_gefahr, gefahr, echt * 3.0)
	_stoff.set_shader_parameter("anteil", neu)
	_stoff.set_shader_parameter("spur", _spur)
	_stoff.set_shader_parameter("gewinn", _gewinn * _gewinn)
	_stoff.set_shader_parameter("blitz", _blitz)
	_stoff.set_shader_parameter("gefahr", puls())
	_stoff.set_shader_parameter("uhr", _uhr)
