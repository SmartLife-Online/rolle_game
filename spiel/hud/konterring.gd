extends MeshInstance3D
## Die Frist des Konters zu Füßen des Helden, wo beim Parieren der Blick liegt.
## Sie zeigt dasselbe wie die Schildtafel über der Fähigkeitenleiste.

## Der Ring selbst misst davon 62 Prozent.
const BREITE: float = 3.0
const HOEHE: float = 0.05

var _stoff := ShaderMaterial.new()
var _anteil: float = 0.0
var _blitz: float = 0.0
var _deckung: float = 0.0


func _init() -> void:
	var flaeche := PlaneMesh.new()
	flaeche.size = Vector2(BREITE, BREITE)
	mesh = flaeche
	_stoff.shader = preload("res://spiel/hud/konterring.gdshader")
	material_override = _stoff
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false


## `anteil` ist der Rest der Frist von 1 bis 0. 0 blendet den Ring aus.
func aktualisiere(echt: float, ort: Vector3, anteil: float) -> void:
	if anteil > _anteil + 0.05:
		_blitz = 1.0
	_anteil = anteil
	_blitz = maxf(0.0, _blitz - echt / 0.3)
	_deckung = 1.0 if anteil > 0.0 else maxf(0.0, _deckung - echt / 0.1)
	visible = _deckung > 0.0
	if not visible:
		return
	global_position = Vector3(ort.x, HOEHE, ort.z)
	if anteil > 0.0:
		_stoff.set_shader_parameter("anteil", anteil)
	_stoff.set_shader_parameter("blitz", _blitz)
	_stoff.set_shader_parameter("deckung", _deckung)
