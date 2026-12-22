class_name Daemonenhaut
extends RefCounted
## Die Emission der vorhandenen Texturen trägt die Reaktion. Nur das
## getroffene Exemplar bekommt eigene Materialien, die Vorlage bleibt intakt.

var armimpuls: float
var _netz: MeshInstance3D
var _art: Gegner.Art
var _glut: Dictionary[StandardMaterial3D, float] = {}
## Die Materialien müssen bis nach dem Abbau des Netzes gültig bleiben.
var _asche: Array[ShaderMaterial] = []
var _stirbt: bool
var _rest: float
var _dauer: float
var _kraft: float


func _init(gegner: Gegner) -> void:
	_art = gegner.art
	if gegner.figur == null:
		return
	var namen: Array[String] = ["Aschehaut", "Basaltpanzer", "Glutkrone", "Glutpanzer"]
	_netz = gegner.figur.skelett.get_node_or_null(NodePath(namen[_art])) as MeshInstance3D
	if _netz == null:
		return
	if _art == Gegner.Art.IMP:
		_netz.set_instance_shader_parameter(&"trefferglut", 0.0)
		return
	for i: int in _netz.mesh.get_surface_count():
		var mat := _netz.get_active_material(i) as StandardMaterial3D
		if mat == null or mat.emission_texture == null or gegner._armglut.has(mat):
			continue
		var kopie := mat.duplicate() as StandardMaterial3D
		_netz.set_surface_override_material(i, kopie)
		_glut[kopie] = kopie.emission_energy_multiplier


func aufleuchten(kraft: float, dauer: float) -> void:
	_kraft = kraft
	_dauer = dauer
	_rest = dauer
	fortsetzen(0.0)


func fortsetzen(delta: float) -> void:
	if _rest <= 0.0 or _netz == null or _stirbt:
		return
	_rest = maxf(0.0, _rest - delta)
	var impuls := _kraft * smoothstep(0.0, 1.0, _rest / _dauer)
	if _art == Gegner.Art.IMP:
		_netz.set_instance_shader_parameter(&"trefferglut", impuls)
		return
	if _art == Gegner.Art.BRECHER:
		armimpuls = impuls
	for stoff: StandardMaterial3D in _glut:
		if _art == Gegner.Art.HEXER:
			stoff.emission_energy_multiplier = _glut[stoff] * (1.0 - 0.93 * impuls)
		else:
			var anstieg := 13.0 if _art == Gegner.Art.BRECHER else 5.2
			stoff.emission_energy_multiplier = _glut[stoff] * (1.0 + anstieg * impuls)


func zerfallen(zeit: float) -> void:
	if _netz == null or _art not in [Gegner.Art.IMP, Gegner.Art.HEXER]:
		return
	if not _stirbt:
		_stirbt = true
		if _art == Gegner.Art.IMP:
			_netz.set_instance_shader_parameter(&"trefferglut", 0.0)
		else:
			for i: int in _netz.mesh.get_surface_count():
				_hexerhaut(i)
	var beginn := 0.31 if _art == Gegner.Art.IMP else 0.38
	_netz.set_instance_shader_parameter(&"zerfall", 1.08 * smoothstep(beginn, 0.91, zeit))


func _hexerhaut(i: int) -> void:
	var mat := _netz.get_active_material(i) as StandardMaterial3D
	var asche := ShaderMaterial.new()
	asche.shader = preload("res://kampf_probe/aschenhaut.gdshader")
	asche.set_shader_parameter(&"haut", mat.albedo_texture)
	asche.set_shader_parameter(&"relief", mat.normal_texture)
	asche.set_shader_parameter(&"stoff", mat.roughness_texture)
	asche.set_shader_parameter(&"risse", mat.emission_texture)
	asche.set_shader_parameter(&"grund", mat.albedo_color)
	asche.set_shader_parameter(&"staerke", mat.emission_energy_multiplier)
	asche.set_shader_parameter(&"farben", mat.vertex_color_use_as_albedo)
	asche.set_shader_parameter(&"gewand", mat.resource_name == "Glutkrone")
	_asche.append(asche)
	_netz.set_surface_override_material(i, asche)
