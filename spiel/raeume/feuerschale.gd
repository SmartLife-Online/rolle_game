class_name Feuerschale
extends Node3D
## Eine Feuerschale: geschmiedetes Becken auf drei gespreizten Beinen, Kohlen, Flamme,
## Funken und das Licht dazu. Licht und Flamme flackern je Schale nach eigenem
## Takt. Sie hat wie die alte Schale keine Kollision.

const RAND: float = 0.96
## Die Außenseite der Vorderwand liegt auf dieser Ebene. Das Feuer wirft keine
## Schatten und schiene sonst durch die Mauer.
const EBENE_AUSSEN: int = 2

static var _becken: ArrayMesh
static var _gestell: ArrayMesh
static var _kohlen: ArrayMesh
static var _funkennetz: MultiMesh

var licht: OmniLight3D

var _flamme: MeshInstance3D
var _takt := FastNoiseLite.new()
var _uhr: float = 0.0
var _grund: float
var _ort: Vector3


func _init(saat: int, eisen: ShaderMaterial, tiefe: Tiefenlicht, staerke: float = 1.0) -> void:
	if _becken == null:
		_schmiede()
	_takt.seed = saat
	_takt.frequency = 1.0
	_uhr = (saat % 1000) * 0.37
	_grund = 3.1 * staerke
	var dreh: float = ((saat % 100) * 0.01 - 0.5) * 0.3
	for netz: ArrayMesh in [_becken, _gestell]:
		var teil := MeshInstance3D.new()
		teil.mesh = netz
		teil.material_override = eisen
		# Zwei Beine stehen immer zur Kamera hin.
		teil.rotation.y = dreh
		add_child(teil)
	var glut := MeshInstance3D.new()
	glut.mesh = _kohlen
	var bett := ShaderMaterial.new()
	bett.shader = preload("res://spiel/raeume/glutbett.gdshader")
	bett.set_shader_parameter(&"glut", tiefe.flamme)
	bett.set_shader_parameter(&"kruste", 1.0)
	glut.material_override = bett
	glut.rotation.y = saat % 7
	glut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glut)
	var flamme := MeshInstance3D.new()
	var kasten := BoxMesh.new()
	flamme.mesh = kasten
	flamme.scale = Vector3(1.10, 1.85, 1.10)
	flamme.position.y = RAND - 0.08 + 0.925
	flamme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var brand := ShaderMaterial.new()
	brand.shader = preload("res://spiel/raeume/hoellenflamme.gdshader")
	brand.set_shader_parameter(&"mitte", tiefe.flamme)
	flamme.material_override = brand
	flamme.set_instance_shader_parameter(&"saat", (saat % 997) * 0.013)
	add_child(flamme)
	_flamme = flamme
	if _funkennetz == null:
		_funkennetz = _schlage_funken()
	var funken := MultiMeshInstance3D.new()
	funken.multimesh = _funkennetz
	var flug := ShaderMaterial.new()
	flug.shader = preload("res://spiel/raeume/ascheflug.gdshader")
	flug.set_shader_parameter(&"art", 0)
	flug.set_shader_parameter(&"versatz", (saat % 883) * 0.17)
	funken.material_override = flug
	funken.custom_aabb = AABB(Vector3(-1.0, 0.0, -1.0), Vector3(2.0, 4.0, 2.0))
	funken.position.y = RAND + 0.1
	funken.rotation.y = saat % 7
	funken.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(funken)
	licht = OmniLight3D.new()
	licht.light_color = tiefe.feuer
	licht.omni_range = 9.5
	licht.light_cull_mask = 0xFFFFF & ~EBENE_AUSSEN
	licht.omni_attenuation = 1.25
	licht.light_size = 0.12
	licht.light_specular = 0.45
	_ort = Vector3(0.0, 1.9, 0.0)
	licht.position = _ort
	add_child(licht)


func _process(delta: float) -> void:
	_uhr += delta
	# Langsames Atmen, darüber das schnelle Züngeln. Beides hebt die Flamme und
	# im selben Takt das Licht. Auf der Kampffläche bleibt der Wechsel weich.
	var atem: float = _takt.get_noise_1d(_uhr * 1.4) * 2.0
	var zunge: float = _takt.get_noise_1d(_uhr * 5.5 + 100.0) * 2.0
	var hoehe: float = clampf(0.86 + 0.26 * atem + 0.09 * zunge, 0.46, 1.12)
	_flamme.set_instance_shader_parameter(&"hoehe", hoehe)
	licht.light_energy = _grund * lerpf(0.45, 1.45, inverse_lerp(0.46, 1.12, hoehe))
	licht.position = _ort + Vector3(_takt.get_noise_1d(_uhr * 3.0 + 200.0) * 0.13, 0.55 * (hoehe - 0.8), _takt.get_noise_1d(_uhr * 3.0 + 300.0) * 0.13)


static func _schmiede() -> void:
	var schale: Array[Vector2] = [Vector2(0.12, 0.52), Vector2(0.30, 0.58), Vector2(0.43, 0.72), Vector2(0.50, 0.90), Vector2(0.56, 0.93), Vector2(0.56, 0.99), Vector2(0.47, 0.99), Vector2(0.42, 0.88)]
	_becken = Steinwerk._prisma(schale, 12, 0.006, 41, true)
	var teile: Array[StringName] = []
	var lagen: Array[Transform3D] = []
	for i: int in 3:
		var w: float = TAU * i / 3.0 + PI / 6.0
		var arm := Vector3(cos(w), 0.0, sin(w))
		# Das Bein greift über den Rand, zieht unter das Becken und spreizt sich zum
		# Fuß. Die Platte endet 0,7 m vor der Mitte, davor steht der Mauersockel.
		_stab(teile, lagen, arm * 0.60 + Vector3.UP * 0.92, arm * 0.40 + Vector3.UP * 0.58, 1.5)
		_stab(teile, lagen, arm * 0.40 + Vector3.UP * 0.62, arm * 0.57 + Vector3.UP * 0.05, 1.45)
		teile.append(&"block0")
		lagen.append(Transform3D(Basis(Vector3.UP, -w) * Basis.from_scale(Vector3(0.22, 0.09, 0.20)), arm * 0.57 + Vector3(0.0, 0.045, 0.0)))
		teile.append(&"dorn")
		lagen.append(Transform3D(Basis(Vector3.UP, -w) * Basis(Vector3.BACK, -0.35) * Basis.from_scale(Vector3(1.5, 0.40, 1.5)), arm * 0.61 + Vector3(0.0, 0.90, 0.0)))
	teile.append(&"reif")
	lagen.append(Transform3D(Basis.from_scale(Vector3(1.02, 0.75, 1.02)), Vector3(0.0, 0.24, 0.0)))
	_gestell = Steinwerk.fuege(teile, lagen)
	teile = []
	lagen = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i: int in 21:
		var w: float = i * 2.39996
		var r: float = 0.085 * sqrt(float(i))
		teile.append(StringName("schutt%d" % (i % 3)))
		lagen.append(Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.17, 0.26)), Vector3(cos(w) * r * 1.12, 0.93 + 0.06 * (1.0 - r * 2.4), sin(w) * r * 1.12)))
	_kohlen = Steinwerk.fuege(teile, lagen)


## Ein Eisenstab zwischen zwei Punkten.
static func _stab(teile: Array[StringName], lagen: Array[Transform3D], von: Vector3, nach: Vector3, dick: float) -> void:
	var x: Vector3 = von.direction_to(nach)
	var z: Vector3 = x.cross(Vector3(von.x, 0.0, von.z).normalized()).normalized()
	teile.append(&"schiene")
	lagen.append(Transform3D(Basis(x, z.cross(x), z) * Basis.from_scale(Vector3(von.distance_to(nach), dick, dick)), (von + nach) * 0.5))


static func _schlage_funken() -> MultiMesh:
	var netz := MultiMesh.new()
	netz.transform_format = MultiMesh.TRANSFORM_3D
	netz.use_custom_data = true
	netz.mesh = QuadMesh.new()
	netz.instance_count = 14
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i: int in netz.instance_count:
		netz.set_instance_transform(i, Transform3D.IDENTITY)
		netz.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	return netz
