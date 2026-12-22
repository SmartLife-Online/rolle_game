extends MultiMeshInstance3D
## Kleine Splitter aus der Brust des Brechers bleiben nach dem Zerfall
## kurz in der Luft. Der letzte Stoß wirft die schweren Stücke flach hinaus.

const ANZAHL: int = 54
static var _glut: StandardMaterial3D
var _zeit: float = 0.0


## Alle Splitter teilen sich das Material. Ihre Farben liegen im MultiMesh.
static func glutmaterial() -> StandardMaterial3D:
	if _glut == null:
		_glut = StandardMaterial3D.new()
		_glut.vertex_color_use_as_albedo = true
		_glut.emission_enabled = true
		_glut.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		_glut.emission = Color.WHITE
		_glut.emission_energy_multiplier = 3.2
	return _glut


func _ready() -> void:
	material_override = glutmaterial()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = Daemonenspur._stein()
	multimesh.instance_count = ANZAHL
	multimesh.visible_instance_count = 0


func _physics_process(delta: float) -> void:
	_zeit += delta
	if _zeit < 0.115:
		return
	if _zeit > 0.716:
		queue_free()
		return
	multimesh.visible_instance_count = ANZAHL
	for i: int in ANZAHL:
		var winkel := i * 2.39996
		var schub := fposmod(i * 0.61803, 1.0)
		var breit := i % 4 == 0
		var t := _zeit - (0.117 + 0.101 * fposmod(i * 0.373, 1.0))
		var flug := maxf(t, 0.0)
		var v := Vector3(cos(winkel), 0.0, sin(winkel)) * (0.8 + 1.69 * schub)
		v.y = (0.2 if breit else 1.44) + 1.58 * sin(i * 3.8)
		var p := v * (0.18 + flug)
		p.y = 0.65 + 0.31 * sin(i * 1.89) + (v.y - (10.7 if breit else 7.7) * flug) * flug
		var kraft := smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.12 + 0.12 * schub, 0.39 + 0.1 * schub, t))
		var kante := (0.088 if breit else 0.029) * (0.69 + 0.54 * schub) * kraft
		p.y = maxf(kante * 0.58, p.y)
		var b := Basis.from_euler(Vector3(i * 2.45 + 9.1 * flug, winkel, 0.79 + 5.2 * flug))
		var masse := Vector3(1.0, 0.94, 1.4) if breit else Vector3(0.72, 0.78, 2.25)
		multimesh.set_instance_transform(i, Transform3D(b.scaled_local(masse * kante), p))
		var glut := Color(1.0, 0.32 + 0.41 * schub, 0.07) if not breit else Color(0.55, 0.14, 0.031)
		multimesh.set_instance_color(i, glut.lerp(Color(0.09, 0.032, 0.021), smoothstep(0.04, 0.36, t)))
