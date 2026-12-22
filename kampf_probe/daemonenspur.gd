class_name Daemonenspur
extends Node3D
## Abgelöste Effekte gehören zum Raum. Pro Stoff ein MultiMesh mit fester
## Anfangsgeschwindigkeit je Instanz. Nur die Uhr folgt der Kampfzeit.

enum Stoff { FUNKE, DUNST, SEELE, KERN, SOG, ASCHE, FLAMME, STEIN }
enum Form { JAGD, BASALT, GLUT, BRUCH, BRAND, SPALT, RITUAL, NARBE, ASCHE }

const FEUER := Color("ff812a")
const SCHWEFEL := Color("ffd16b")
const GEIST := Color("66e9e3")
const STAUB := Color("b195828c")
const RAUCH := Color("271c29c7")
const KOHLE := Color("281927")
const MAX_SPUREN: int = 56
const MAX_LICHTER: int = 5

## Nur freie Partikelpuffer und unveränderliche Materialien eines Einsatzes.
## Die Grenzen beschränken den Vorrat, niemals die sichtbare Teilchenzahl.
class Vorrat:
	var frei: Dictionary[Vector2i, Array] = {}
	var anzahl: int = 0
	var stoffe: Dictionary[Array, ShaderMaterial] = {}

	func hole(form: Mesh, menge: int) -> MultiMesh:
		var schluessel := Vector2i(1 if form is ArrayMesh else 0, menge)
		if frei.has(schluessel) and not frei[schluessel].is_empty():
			anzahl -= 1
			return frei[schluessel].pop_back()
		var netz := MultiMesh.new()
		netz.transform_format = MultiMesh.TRANSFORM_3D
		netz.use_custom_data = true
		netz.mesh = form
		netz.instance_count = menge
		netz.custom_aabb = AABB(Vector3(-5, -4, -5), Vector3(10, 11, 10))
		return netz

	func zurueck(netz: MultiMesh) -> void:
		if anzahl >= 128:
			return
		var schluessel := Vector2i(1 if netz.mesh is ArrayMesh else 0, netz.instance_count)
		if not frei.has(schluessel):
			frei[schluessel] = []
		frei[schluessel].append(netz)
		anzahl += 1


var _kampf: KampfProbe
var _alter: float = 0.0
var _dauer: float
var _rng := RandomNumberGenerator.new()
var _teilchen: Array[MultiMeshInstance3D] = []
var _licht: OmniLight3D
var _energie: float
var _grund: MeshInstance3D
var _front: MeshInstance3D
var _wenige: bool
static var _brocken: ArrayMesh
static var _blatt: QuadMesh
static var _band: QuadMesh
static var _mantel: CylinderMesh


static func flaeche(form: Form, groesse: Vector2, ort: Vector3) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	var netz := PlaneMesh.new()
	netz.size = groesse
	teil.mesh = netz
	teil.position = ort
	teil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ader := ShaderMaterial.new()
	ader.shader = preload("res://kampf_probe/daemonstruktur.gdshader")
	ader.set_shader_parameter(&"form", form)
	ader.render_priority = 1 if form <= Form.GLUT else 0
	teil.material_override = ader
	return teil


static func neu(kampf: KampfProbe, ort: Vector3, dauer: float) -> Daemonenspur:
	var spur := Daemonenspur.new()
	spur._kampf = kampf
	spur._dauer = dauer
	spur.position = ort
	spur._rng.seed = hash([ort, dauer])
	var aktiv := kampf.get_tree().get_nodes_in_group(&"daemonenspur")
	spur._wenige = aktiv.size() >= 10
	if aktiv.size() >= MAX_SPUREN:
		var alt := aktiv[0] as Daemonenspur
		alt.remove_from_group(&"daemonenspur")
		alt._kampf.entferne_raum_teil(alt)
	kampf._raum_teil(spur)
	spur.add_to_group(&"daemonenspur")
	return spur


func _physics_process(delta: float) -> void:
	_alter += delta
	if _alter >= _dauer:
		_kampf.entferne_raum_teil(self)
		return
	for netz: MultiMeshInstance3D in _teilchen:
		netz.set_instance_shader_parameter(&"alter", _alter)
	if _grund != null:
		_grund.set_instance_shader_parameter(&"fortschritt", _alter / _dauer)
	if _front != null:
		if _alter < 0.61 * _dauer:
			_front.set_instance_shader_parameter(&"fortschritt", _alter / _dauer)
		else:
			_front.queue_free()
			_front = null
	if _licht != null:
		var t := _alter / minf(_dauer, 0.39)
		_licht.light_energy = _energie * pow(1.0 - minf(t, 1.0), 2)
		if t >= 1.0:
			_licht.queue_free()
			_licht = null


func _schein(farbe: Color, energie: float, weite: float, versatz: Vector3 = Vector3.ZERO) -> void:
	if get_tree().get_node_count_in_group(&"daemonenlicht") >= MAX_LICHTER:
		return
	_licht = OmniLight3D.new()
	_energie = energie
	_licht.light_color = farbe
	_licht.omni_range = weite
	_licht.light_energy = energie
	_licht.position = versatz
	add_child(_licht)
	_licht.add_to_group(&"daemonenlicht")


func _exit_tree() -> void:
	# Erst nach dem letzten Bild zurückgeben. Die Seelenbänder benutzen
	# eine eigene Geometrie und bleiben von diesem Vorrat getrennt.
	if not is_queued_for_deletion():
		return
	for teil: MultiMeshInstance3D in _teilchen:
		if teil.multimesh.mesh != _band:
			_kampf.spurvorrat.zurueck(teil.multimesh)


## Asymmetrischer, an den Seiten aufgesplitterter Stein mit flachen Facetten.
static func _stein() -> ArrayMesh:
	if _brocken != null:
		return _brocken
	var gurt: Array[Vector3] = [Vector3(-0.57, 0.17, 0.19), Vector3(-0.11, 0.04, 0.59),
			Vector3(0.52, -0.15, 0.23), Vector3(0.36, 0.06, -0.42), Vector3(-0.31, -0.08, -0.29)]
	var bau := SurfaceTool.new()
	bau.begin(Mesh.PRIMITIVE_TRIANGLES)
	bau.set_smooth_group(-1)
	for i: int in gurt.size():
		var a := gurt[i]
		var b := gurt[(i + 1) % gurt.size()]
		for punkt: Vector3 in [a, Vector3(0.12, 0.53, 0.07), b, b, Vector3(-0.19, -0.49, 0.08), a]:
			bau.add_vertex(punkt)
	bau.generate_normals()
	_brocken = bau.commit()
	return _brocken


func _stoff(stoff: Stoff, farbe: Color, breite: float, fall: float, strom: bool) -> ShaderMaterial:
	var bodenfeuer := stoff == Stoff.FLAMME and _front != null
	var schluessel := [stoff, farbe, breite, fall, _dauer, bodenfeuer, strom]
	var stoffe := _kampf.spurvorrat.stoffe
	if stoffe.has(schluessel):
		return stoffe[schluessel]
	var mat := ShaderMaterial.new()
	if stoff == Stoff.STEIN:
		mat.shader = preload("res://kampf_probe/basaltsplitter.gdshader")
		mat.set_shader_parameter(&"groesse", breite)
	else:
		mat.shader = preload("res://kampf_probe/daemonenstaub.gdshader")
		mat.set_shader_parameter(&"stoff", stoff)
		mat.set_shader_parameter(&"farbe", farbe)
		mat.set_shader_parameter(&"breite", breite)
		mat.set_shader_parameter(&"fall", fall)
		if bodenfeuer:
			mat.set_shader_parameter(&"bodenfeuer", true)
		mat.render_priority = -1 if stoff == Stoff.DUNST else 1
		# Die Zeichenreihenfolge bleibt auch bei Bewegung der Kamera stabil.
		if strom:
			mat.render_priority = 2
	mat.set_shader_parameter(&"dauer", _dauer)
	if stoffe.size() < 96:
		stoffe[schluessel] = mat
	return mat


## Die Quellen sind Knochen in Weltkoordinaten. Ein Stoß entlang einer
## Flächennormalen bleibt auf der Seite, aus der der Strahl gekommen ist.
func _wurf(stoff: Stoff, zahl: int, farbe: Color, breite: float, drall: float, auf: float,
		fall: float, radius: float = 0.0, richtung: Vector3 = Vector3.ZERO,
		quellen: Array[Vector3] = []) -> void:
	if _blatt == null:
		_blatt = QuadMesh.new()
	var menge := maxi(1, ceili(zahl * 0.42)) if _wenige else zahl
	var netze := _kampf.spurvorrat.hole(_stein() if stoff == Stoff.STEIN else _blatt, menge)
	var mat := _stoff(stoff, farbe, breite, fall, stoff == Stoff.SEELE and not quellen.is_empty())
	for i: int in netze.instance_count:
		var winkel := TAU * (i + _rng.randf()) / netze.instance_count
		var achse := Vector3(cos(winkel), 0.0, sin(winkel))
		var von := Vector3.ZERO if quellen.is_empty() else quellen[i % quellen.size()] - global_position
		var v := achse * drall * _rng.randf_range(0.32, 1.0)
		v.y = auf * _rng.randf_range(0.32, 1.0)
		if not richtung.is_zero_approx():
			v = v.slide(richtung) + richtung * drall * _rng.randf_range(0.21, 0.93)
			achse = achse.slide(richtung)
		von += achse * radius * _rng.randf_range(0.53, 1.0)
		netze.set_instance_transform(i, Transform3D(Basis.IDENTITY, von))
		netze.set_instance_custom_data(i, Color(v.x, v.y, v.z, _rng.randf()))
	_teilchen_anlegen(netze, mat)


func _teilchen_anlegen(netze: MultiMesh, mat: ShaderMaterial) -> void:
	var teile := MultiMeshInstance3D.new()
	teile.multimesh = netze
	teile.material_override = mat
	teile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(teile)
	_teilchen.append(teile)


func treffer(art: Gegner.Art, kraft: float, richtung: Vector3) -> void:
	var n := roundi(5 + 9 * kraft)
	match art:
		Gegner.Art.IMP:
			_wurf(Stoff.FUNKE, n, FEUER, 0.046, 2.8 * kraft, 2.6, 8.0, 0.04, richtung)
		Gegner.Art.BRECHER:
			_wurf(Stoff.STEIN, n / 2, KOHLE, 0.093 + 0.08 * kraft, 2.43, 1.7, 0.0, 0.1, richtung)
			_wurf(Stoff.DUNST, 6, STAUB, 0.73, 1.12, 1.23, 1.3, 0.13)
			_wurf(Stoff.FUNKE, 9, SCHWEFEL, 0.054, 2.16, 2.24, 6.0)
			_schein(FEUER, 1.43 * kraft, 1.45)
		Gegner.Art.HEXER:
			_wurf(Stoff.SEELE, 5, GEIST, 0.27, 1.33, 2.61, 0.1, 0.03)
			_wurf(Stoff.ASCHE, n, KOHLE, 0.065, 2.0, 2.0, 2.0)
		Gegner.Art.GLUTWAECHTER:
			_wurf(Stoff.FLAMME, 5, FEUER, 0.44, 1.49, 1.9, 0.3)
			_wurf(Stoff.FUNKE, n, SCHWEFEL, 0.053, 3.0, 2.75, 6.0, 0.13, richtung)


## Eine gemeinsame Zylinderwand folgt der Bruchfront. In jedem Sektor
## unterscheiden sich Höhe und Ausklang von Staub oder Flammen.
func _druckfront(glut: bool, radius: float) -> void:
	if _mantel == null:
		_mantel = CylinderMesh.new()
		_mantel.top_radius = 1.0
		_mantel.bottom_radius = 1.0
		_mantel.height = 1.0
		_mantel.cap_top = false
		_mantel.cap_bottom = false
		_mantel.radial_segments = 96
		_mantel.rings = 5
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://kampf_probe/druckwelle.gdshader")
	stoff.set_shader_parameter(&"radius", radius)
	stoff.set_shader_parameter(&"feuer", glut)
	stoff.render_priority = 1
	_front = MeshInstance3D.new()
	_front.mesh = _mantel
	_front.material_override = stoff
	_front.custom_aabb = AABB(Vector3(-radius, 0, -radius), Vector3(radius * 2.0, 2.0, radius * 2.0))
	_front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_front)


## Das Band behält seinen Ausgangspunkt auch nach Entfernen des Skeletts.
func _seelenstrom(quellen: Array[Vector3]) -> void:
	if _band == null:
		_band = QuadMesh.new()
		_band.subdivide_depth = 22
	var netze := MultiMesh.new()
	netze.transform_format = MultiMesh.TRANSFORM_3D
	netze.use_custom_data = true
	netze.mesh = _band
	netze.instance_count = mini(3, quellen.size()) if _wenige else quellen.size()
	netze.custom_aabb = AABB(Vector3(-3, -2, -3), Vector3(6, 7, 6))
	for i: int in netze.instance_count:
		var von := quellen[i] - global_position
		netze.set_instance_transform(i, Transform3D(Basis.IDENTITY, von))
		var winkel := fposmod(float(i) * 0.618034 + _rng.randf() * 0.08, 1.0)
		netze.set_instance_custom_data(i, Color(-von.x, -von.y, -von.z, winkel))
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://kampf_probe/seelenstrom.gdshader")
	stoff.set_shader_parameter(&"dauer", _dauer)
	stoff.render_priority = 2
	_teilchen_anlegen(netze, stoff)


func zerfallen(art: Gegner.Art, quellen: Array[Vector3]) -> void:
	match art:
		Gegner.Art.IMP:
			_grund = flaeche(Form.ASCHE, Vector2(2.35, 2.35), Vector3.UP * (0.033 - global_position.y))
			add_child(_grund)
			_wurf(Stoff.DUNST, 8, RAUCH, 0.73, 0.58, 1.27, 0.43, 0.07, Vector3.ZERO, quellen)
			_wurf(Stoff.ASCHE, 22, KOHLE, 0.057, 1.26, 1.94, 2.04, 0.03, Vector3.ZERO, quellen)
			_wurf(Stoff.FUNKE, 27, FEUER, 0.043, 1.61, 2.64, 3.7, 0.07, Vector3.ZERO, quellen)
		Gegner.Art.BRECHER:
			_wurf(Stoff.STEIN, 21, KOHLE, 0.36, 2.37, 1.19, 0.0, 0.14, Vector3.ZERO, quellen)
			_wurf(Stoff.DUNST, 13, STAUB, 1.17, 1.04, 0.72, 0.52, 0.36)
			_wurf(Stoff.FLAMME, 7, FEUER, 0.59, 0.58, 2.14, 0.71)
		Gegner.Art.HEXER:
			_seelenstrom(quellen)
			_wurf(Stoff.SEELE, 7, GEIST, 0.25, 0.55, 2.53, 0.08, 0.14, Vector3.ZERO, quellen)
			_wurf(Stoff.ASCHE, 47, KOHLE, 0.077, 1.15, 1.07, 3.8, 0.14, Vector3.ZERO, quellen)
			_wurf(Stoff.DUNST, 7, Color("35213dc2"), 0.89, 0.63, 0.9, 0.39, 0.16, Vector3.ZERO, quellen)
		Gegner.Art.GLUTWAECHTER:
			_wurf(Stoff.FUNKE, 36, SCHWEFEL, 0.047, 1.75, 2.08, 5.3, 0.09, Vector3.ZERO, quellen)
			_wurf(Stoff.ASCHE, 14, KOHLE, 0.076, 1.19, 1.05, 4.1, 0.18, Vector3.ZERO, quellen)
	_schein(GEIST if art == Gegner.Art.HEXER else FEUER, 1.56, 2.68)


func vorbeben(glut: bool, radius: float) -> void:
	if glut:
		_wurf(Stoff.FUNKE, 12, FEUER, 0.041, 0.21, 1.52, 0.77, radius)
	else:
		_wurf(Stoff.DUNST, 8, STAUB, 0.87, 0.29, 0.9, 0.64, radius)


func einschlag(glut: bool, radius: float, faeuste: Array[Vector3], richtung: Basis) -> void:
	add_to_group(&"bodenwelle")
	_grund = flaeche(Form.BRAND if glut else Form.BRUCH, Vector2.ONE * radius * 2.0, Vector3.UP * 0.041)
	add_child(_grund)
	_grund.global_basis = richtung
	_druckfront(glut, radius)
	_wurf(Stoff.FUNKE, 39 if glut else 17, SCHWEFEL, 0.054, 5.7, 5.15, 12.5, 0.1, Vector3.ZERO, faeuste)
	if glut:
		_wurf(Stoff.FLAMME, 15, FEUER, 0.68, 3.27, 2.3, 1.66, 0.53)
		_wurf(Stoff.DUNST, 9, RAUCH, 1.14, 2.24, 1.5, 1.6, 0.42)
	else:
		_wurf(Stoff.STEIN, 21, KOHLE, 0.24, 3.8, 4.3, 0.0, 0.29)
		_wurf(Stoff.STEIN, 12, KOHLE, 0.37, 2.12, 2.65, 0.0, 0.62, Vector3.ZERO, faeuste)
		_wurf(Stoff.DUNST, 24, STAUB, 1.24, 3.7, 1.22, 1.42, 0.58)
	_schein(FEUER if glut else SCHWEFEL, 4.1 if glut else 2.0, 4.65, Vector3.UP * 0.55)


## Nur dort Kontrast schaffen, wo die nächste Warnung auf dem
## Nachglühen liegt. In der Spielkamera bleibt der Körper davor.
static func trenne_sprungbahn(bahn: MeshInstance3D, radius: float) -> bool:
	var rand := (bahn.mesh as PlaneMesh).size * 0.5
	var kontrast := 0.0
	for wellenknoten: Node in bahn.get_tree().get_nodes_in_group(&"bodenwelle"):
		var welle := wellenknoten as Daemonenspur
		var ort := bahn.to_local(welle.global_position)
		var abstand := (Vector2(ort.x, ort.z).abs() - rand).max(Vector2.ZERO).length()
		if abstand < radius:
			kontrast = maxf(kontrast, 1.0 - smoothstep(0.52, 0.92, welle._alter / welle._dauer))
	bahn.set_instance_shader_parameter(&"kontrast", kontrast)
	(bahn.material_override as ShaderMaterial).render_priority = 2 if kontrast > 0.0 else 1
	return kontrast > 0.0


func zaubertreffer() -> void:
	add_to_group(KampfProbe.GRUPPE_EINSCHLAG)
	_wurf(Stoff.KERN, 1, FEUER, 1.83, 0, 0, 0)
	_wurf(Stoff.FUNKE, 27, SCHWEFEL, 0.05, 5.29, 4.9, 15.0)
	_wurf(Stoff.FLAMME, 9, FEUER, 0.42, 2.21, 2.4, 4.2)
	_schein(FEUER, 3.17, 3.35)


func abprall(normale: Vector3, wand: bool) -> void:
	add_to_group(KampfProbe.GRUPPE_ABPRALL)
	# Auf dem runden Schaft trägt das Streiflicht den Kontakt.
	if wand:
		_grund = flaeche(Form.NARBE, Vector2.ONE * 1.56, Vector3.ZERO)
		_grund.quaternion = Quaternion(Vector3.UP, normale)
		add_child(_grund)
	_wurf(Stoff.FUNKE, 23, SCHWEFEL, 0.052, 4.9, 5.82, 16.0, 0.1, normale)
	_wurf(Stoff.STEIN, 9, KOHLE, 0.106, 2.9, 2.95, 0, 0.14, normale)
	_wurf(Stoff.DUNST, 7, STAUB, 0.9, 1.16, 1.02, 0.9, 0.12, normale)
	_schein(FEUER, 2.74, 2.83, normale * 0.22)


func abbrechen(ladung: float) -> void:
	add_to_group(KampfProbe.GRUPPE_VERPUFFEN)
	var radius := 0.53 + 0.49 * ladung
	_wurf(Stoff.SOG, 17, FEUER, 0.062, radius, radius * 0.71, 0.0)
	_wurf(Stoff.DUNST, 6, RAUCH, radius, 0.7, 0.77, 0.76)
	_wurf(Stoff.FUNKE, 10, FEUER, 0.034, 1.52, 0.4, 6.5)
	_schein(FEUER, 0.83, 1.52)


func eintritt(ritual: bool, naht: MeshInstance3D = null) -> void:
	var farbe := Color("bd8bff") if ritual else FEUER
	_wurf(Stoff.FUNKE, 17, farbe, 0.039, 0.68, 3.66, 3.24, 0.54)
	_wurf(Stoff.DUNST, 6, Color("492b55a1") if ritual else RAUCH, 0.85, 0.65, 1.31, 0.87, 0.35)
	if naht != null:
		# Die Naht fällt hinter dem anlaufenden Gegner am Eintrittsort zu.
		var form := Form.RITUAL if ritual else Form.SPALT
		_grund = flaeche(form, (naht.mesh as PlaneMesh).size, Vector3.ZERO)
		(_grund.material_override as ShaderMaterial).set_shader_parameter(&"schliessen", true)
		add_child(_grund)
		_grund.global_transform = naht.global_transform
		_wurf(Stoff.SEELE if ritual else Stoff.FLAMME, 7, farbe, 0.48, 0.56, 2.85, 1.25, 0.32)
		_schein(farbe, 1.42, 2.85, Vector3.UP * 0.52)
