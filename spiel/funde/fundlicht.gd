class_name Fundlicht
extends MeshInstance3D
## Lichter, Bänder, Staub und Zeichen der Funde und des Rituals, je Bild neu
## in einer Oberfläche. Orte stehen im Weltraum. Liegt unter den Warnflächen
## der Gegner, die mit höherer Priorität zeichnen.

enum Art { SCHEIN, STERN, BAND, RAUTE, RING, STAUB, KRANZ, KERN, RISSE, WELLE, GESTALT, SPLITTER }

var _netz := ArrayMesh.new()
var _orte := PackedVector3Array()
var _uv := PackedVector2Array()
var _werte := PackedVector2Array()
var _farben := PackedColorArray()
var _indizes := PackedInt32Array()
var _blick := Basis.IDENTITY


func _init() -> void:
	mesh = _netz
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://spiel/funde/fundlicht.gdshader")
	material_override = stoff


## Blendet alles gemeinsam aus, 1 ist voll da.
func blende(rest: float) -> void:
	(material_override as ShaderMaterial).set_shader_parameter(&"rest", rest)


func beginne(blick: Basis) -> void:
	_blick = blick
	_orte.clear()
	_uv.clear()
	_werte.clear()
	_farben.clear()
	_indizes.clear()


func zeichne() -> void:
	_netz.clear_surfaces()
	if _orte.is_empty():
		return
	var daten: Array = []
	daten.resize(Mesh.ARRAY_MAX)
	daten[Mesh.ARRAY_VERTEX] = _orte
	daten[Mesh.ARRAY_COLOR] = _farben
	daten[Mesh.ARRAY_TEX_UV] = _uv
	daten[Mesh.ARRAY_TEX_UV2] = _werte
	daten[Mesh.ARRAY_INDEX] = _indizes
	_netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, daten)


## Zur Kamera gedreht.
func bild(art: Art, ort: Vector3, radius: float, farbe: Color, wert: float = 0.0, streckung: float = 1.0) -> void:
	_viereck(art, ort, _blick.x * radius, _blick.y * radius * streckung, farbe, wert)


## Flach auf dem Boden.
func boden(art: Art, ort: Vector3, radius: float, farbe: Color, wert: float = 0.0) -> void:
	_viereck(art, ort, Vector3.RIGHT * radius, Vector3.FORWARD * radius, farbe, wert)


func strich(art: Art, von: Vector3, bis: Vector3, breite: float, farbe: Color, wert: float = 0.0) -> void:
	var quer: Vector3 = (bis - von).cross(_blick.z)
	if quer.length_squared() < 1e-10:
		return
	_viereck(art, (von + bis) * 0.5, (bis - von) * 0.5, quer.normalized() * breite, farbe, wert)


## Ein Band durch die Punkte, vom Schweif zum Kopf.
func band(punkte: PackedVector3Array, breite: float, farbe: Color, zeit: float, spitz: float = 0.25) -> void:
	var anfang: int = _orte.size()
	var zahl: int = punkte.size()
	for i: int in zahl:
		var u: float = float(i) / (zahl - 1)
		var achse: Vector3 = punkte[mini(i + 1, zahl - 1)] - punkte[maxi(i - 1, 0)]
		# Beide Enden laufen aus.
		var kuppe: float = sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (u - 0.72) / 0.28), 2.0)))
		var quer: Vector3 = achse.cross(_blick.z).normalized() * breite * lerpf(spitz, 1.0, u) * maxf(0.05, kuppe)
		_orte.append(punkte[i] - quer)
		_orte.append(punkte[i] + quer)
		_uv.append(Vector2(u, 0.0))
		_uv.append(Vector2(u, 1.0))
		for j: int in 2:
			_werte.append(Vector2(Art.BAND, zeit))
			_farben.append(farbe)
		if i > 0:
			_dreiecke(anfang + i * 2 - 2)


func _viereck(art: Art, ort: Vector3, x: Vector3, y: Vector3, farbe: Color, wert: float) -> void:
	var i: int = _orte.size()
	# Einzeln angehängt ist das rund dreimal so schnell wie über kurzlebige Felder.
	_orte.append(ort - x - y)
	_orte.append(ort - x + y)
	_orte.append(ort + x - y)
	_orte.append(ort + x + y)
	_uv.append(Vector2(0, 0))
	_uv.append(Vector2(0, 1))
	_uv.append(Vector2(1, 0))
	_uv.append(Vector2(1, 1))
	var w := Vector2(art, wert)
	for j: int in 4:
		_werte.append(w)
		_farben.append(farbe)
	_dreiecke(i)


## Zwei Dreiecke über vier Ecken ab i.
func _dreiecke(i: int) -> void:
	_indizes.append(i)
	_indizes.append(i + 1)
	_indizes.append(i + 2)
	_indizes.append(i + 2)
	_indizes.append(i + 1)
	_indizes.append(i + 3)
