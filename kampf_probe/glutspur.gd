class_name Glutspur
extends MeshInstance3D
## Alle bewegten Bänder und Teilchen eines Helden in einer Oberfläche.
## UV.x folgt der Länge, UV.y der Breite. Die Punkte stehen im Weltraum.

enum Profil { FUNKE, SCHEIN, WELLE, KLINGE, LANZE, KREIS }

var _netz := ArrayMesh.new()
var _orte := PackedVector3Array()
var _uv := PackedVector2Array()
var _profil := PackedVector2Array()
var _farben := PackedColorArray()
var _indizes := PackedInt32Array()
var ansicht: Basis


func _init() -> void:
	mesh = _netz
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://kampf_probe/glutspur.gdshader")
	material_override = material


func zeichnen() -> void:
	_netz.clear_surfaces()
	if _orte.is_empty():
		return
	var daten: Array = []
	daten.resize(Mesh.ARRAY_MAX)
	daten[Mesh.ARRAY_VERTEX] = _orte
	daten[Mesh.ARRAY_COLOR] = _farben
	daten[Mesh.ARRAY_TEX_UV] = _uv
	daten[Mesh.ARRAY_TEX_UV2] = _profil
	daten[Mesh.ARRAY_INDEX] = _indizes
	_netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, daten)
	_orte.clear()
	_uv.clear()
	_profil.clear()
	_farben.clear()
	_indizes.clear()


func band(a: Vector3, b: Vector3, c: Vector3, d: Vector3, anfang: Color, ende: Color,
		art: Profil, zeit: float, u: float = 0.0, v: float = 1.0) -> void:
	var i: int = _orte.size()
	_orte.append_array(PackedVector3Array([a, b, c, d]))
	_uv.append_array(PackedVector2Array([Vector2(u, 0), Vector2(u, 1), Vector2(v, 0), Vector2(v, 1)]))
	var p := Vector2(art, zeit)
	_profil.append_array(PackedVector2Array([p, p, p, p]))
	_farben.append_array(PackedColorArray([anfang, anfang, ende, ende]))
	_indizes.append_array(PackedInt32Array([i, i+1, i+2, i+2, i+1, i+3]))


func schein(ort: Vector3, radius: float, farbe: Color, streckung: float = 1.0) -> void:
	var x: Vector3 = ansicht.x * radius * streckung
	var y: Vector3 = ansicht.y * radius
	band(ort-x-y, ort-x+y, ort+x-y, ort+x+y, farbe, farbe, Profil.SCHEIN, 0.0)


func strich(von: Vector3, bis: Vector3, breite: float, farbe: Color, art: Profil = Profil.FUNKE,
		zeit: float = 0.0) -> void:
	var quer: Vector3 = (bis - von).cross(ansicht.z).normalized() * breite
	band(von-quer, von+quer, bis-quer, bis+quer, farbe, farbe, art, zeit)
