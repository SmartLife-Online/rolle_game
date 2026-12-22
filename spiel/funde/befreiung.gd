class_name Befreiung
extends Node3D
## Löst eine Figur in Ketten sichtbar aus ihrer Fessel, sobald der Raum geräumt
## ist. Sie beginnt in genau der Haltung der Ruheanimation. Danach geht die
## Figur als Licht auf den Helden über (Beutezug.geleit()). Pfeiler und
## gerissene Ketten bleiben im Raum. Der Spielstand ist davon unabhängig.

const GOLD := Color(1.0, 0.62, 0.22)
const EIS := Color(0.3, 0.78, 1.0)
## Licht der Menschen, heller und weißer als Glut
const WARM := Color(1.0, 0.88, 0.68)
## Anteil des Abschieds, in dem der Mensch zu Licht wird, bevor es verklingt
const UMSCHLAG: float = 0.42
const GLUT := Color(1.0, 0.36, 0.1)
## Ketten je Figur: Ring am Pfeiler, Ende am Handgelenk.
const KETTEN: Dictionary[String, Array] = {
	"gefangene": [[Vector3(-1.105, 1.546, -0.542), Vector3(-0.53, 1.28, -0.09)], [Vector3(1.105, 1.616, -0.542), Vector3(0.53, 1.32, -0.09)]],
	"offizier": [[Vector3(-1.105, 1.546, -0.542), Vector3(-0.49, 1.08, -0.1)], [Vector3(1.105, 1.616, -0.542), Vector3(0.58, 1.2, -0.03)]],
	"legende": [[Vector3(-0.568, 1.593, -0.514), Vector3(-0.46, 1.13, -0.08)], [Vector3(0.648, 1.719, -0.514), Vector3(0.55, 1.28, -0.04)]],
}
## Griff des Flügelschwerts im Fels, im Raum der Figur. Die Spitze zeigt nach unten.
const GRIFF := Vector3(0.83, 1.24, 0.42)
## Beginn und Ende des Übergangs in Licht.
const LOESEN: Dictionary[String, Vector2] = {"gefangene": Vector2(2.45, 3.2), "offizier": Vector2(2.1, 3.0), "legende": Vector2(3.0, 3.85)}
## Flächen der abgetrennten Schellen der Gefangenen, rechte und linke Hand
const SCHELLE: Array[String] = ["Schelle rechts", "Schelle links"]
## Wann die Schellen der Geister zerspringen.
const SCHELLEN: Dictionary[String, float] = {"offizier": 0.36, "legende": 0.98}

## Aufrechter Stand, Richtungen wie in fundkoerper.gd.
const STAND: Dictionary[int, Vector3] = {0: Vector3(0, 1, 0), 11: Vector3(0, 1, 0), 12: Vector3(0, 1, -0.02), 13: Vector3(0, 0.98, 0.18), 38: Vector3(0, 0.99, 0.12), 39: Vector3(0, 1, 0.02),
		1: Vector3(0.09, -1, 0.02), 2: Vector3(0.03, -1, -0.06), 3: Vector3(0.2, -0.38, 0.9), 6: Vector3(-0.09, -1, 0.02), 7: Vector3(-0.03, -1, -0.06), 8: Vector3(-0.2, -0.38, 0.9),
		15: Vector3(0.24, -0.97, 0.05), 16: Vector3(0.06, -0.96, 0.28), 17: Vector3(0, -0.98, 0.2), 42: Vector3(-0.24, -0.97, 0.05), 43: Vector3(-0.06, -0.96, 0.28), 44: Vector3(0, -0.98, 0.2)}

static var _loesend: Dictionary[Shader, Shader] = {}
static var _teilungen: Dictionary[ArrayMesh, Teilung] = {}
static var _befreite: Dictionary[ArrayMesh, ArrayMesh] = {}


## Das Fesselnetz einer Figur, zerlegt. Seite 0 ist ihre Rechte.
class Teilung:
	var rest := ArrayMesh.new()
	var schwert := ArrayMesh.new()
	var straenge: Array[Strang] = [Strang.new(), Strang.new()]


## Die Glieder einer Kette vom Pfeiler zur Hand.
class Strang:
	var netze: Array[ArrayMesh] = []
	var mitten := PackedVector3Array()


var art: String
var _einsatz: HoellenEinsatz
var _original: Node3D
var _figur: Node3D
var _koerper: Fundkoerper
var _leiber: Array[MeshInstance3D] = []
## Der Mensch als Licht, für den Abschied.
var _lichtleiber: Array[MeshInstance3D] = []
var _stoffe: Array[ShaderMaterial] = []
## Die Schellen eines Geistes. Sie gehen beim Bruch, vor ihm.
var _schellen: Array[ShaderMaterial] = []
## Die Schellen der Gefangenen, rechte und linke Hand
var _handschellen: Array[Array] = [[], []]
var _lichtstoffe: Array[ShaderMaterial] = []
var _schwertstoffe: Array[ShaderMaterial] = []
var _ketten: Array[Fundkette] = []
var _glut: StandardMaterial3D
## Liegt von Anfang an schwarz auf den Ketten, damit der Bruch nicht stockt.
var _eis: StandardMaterial3D
var _glutstaerke: float = 0.0
var _schwert: MeshInstance3D
var _licht := Fundlicht.new()
var _lampe := OmniLight3D.new()
var _geleit: Beutezug.Fund
var _laeuft: bool = false
var _t: float = 0.0
var _tempo: float = 1.0
var _phase: float = 0.0
var _saat := PackedFloat32Array()
var _los: bool = false


## `szene` ist die Vorlage der Figur, null bei einer Grundform.
func _init(einsatz: HoellenEinsatz, original: Node3D, szene: PackedScene, wer: String) -> void:
	_einsatz = einsatz
	_original = original
	art = wer
	name = "Befreiung"
	visible = false
	position = original.position
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 9173
	for i: int in 64:
		_saat.append(zufall.randf())
	_figur = szene.instantiate() as Node3D if szene != null else original.duplicate() as Node3D
	_figur.transform = Transform3D(original.basis, Vector3.ZERO)
	for spieler: Node in _figur.find_children("*", "AnimationPlayer", true, false):
		spieler.free()
	add_child(_figur)
	add_child(_licht)
	_lampe.omni_range = 5.5
	_lampe.omni_attenuation = 1.5
	_lampe.light_specular = 0.0
	_lampe.light_color = WARM if art == "gefangene" else _farbe()
	_lampe.light_energy = 0.0
	add_child(_lampe)
	var fesseln := _figur.find_child("Fesseln", true, false) as MeshInstance3D
	if fesseln != null and fesseln.mesh is ArrayMesh:
		_teile_fesseln(fesseln)
	for leib: Node in _figur.find_children("*", "MeshInstance3D", true, false):
		if leib != fesseln and leib != _schwert and not leib.get_parent() is Fundkette:
			_leiber.append(leib)
			_ersetze_stoffe(leib as MeshInstance3D)
	if _schwert != null:
		_ersetze_stoffe(_schwert)


func _farbe() -> Color:
	return GOLD if art == "gefangene" else EIS


## Trennt Ketten und Schwert vom starren Netz. Pfeiler und Fels bleiben stehen.
func _teile_fesseln(fesseln: MeshInstance3D) -> void:
	var ganz := fesseln.mesh as ArrayMesh
	var eisen: Material
	var stoffe: Array[Material] = []
	for f: int in ganz.get_surface_count():
		var stoff: Material = fesseln.get_active_material(f)
		if stoff.resource_name == "Eisen":
			eisen = stoff
		elif stoff.resource_name == "Glut" and stoff is StandardMaterial3D:
			_glut = stoff.duplicate() as StandardMaterial3D
			_glutstaerke = _glut.emission_energy_multiplier
			stoff = _glut
		stoffe.append(stoff)
	if not _teilungen.has(ganz):
		_teilungen[ganz] = _teile_netz(ganz, stoffe, 4 if art == "legende" else 1000)
	var teile: Teilung = _teilungen[ganz]
	fesseln.mesh = teile.rest
	for f: int in teile.rest.get_surface_count():
		fesseln.set_surface_override_material(f, stoffe[f])
	if teile.schwert.get_surface_count() > 0:
		_schwert = MeshInstance3D.new()
		_schwert.mesh = teile.schwert
		for f: int in teile.schwert.get_surface_count():
			_schwert.set_surface_override_material(f, stoffe[teile.rest.get_surface_count() + f])
		fesseln.get_parent().add_child(_schwert)
	for i: int in 2:
		if teile.straenge[i].netze.size() > 0:
			var kette := Fundkette.new(KETTEN[art][i][0], teile.straenge[i].netze, teile.straenge[i].mitten, eisen)
			_ketten.append(kette)
			_figur.add_child(kette)
	if art == "offizier":
		_eis = StandardMaterial3D.new()
		_eis.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_eis.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_eis.albedo_color = Color.BLACK
		for kette: Fundkette in _ketten:
			kette.ueberziehe(_eis)


# Jedes Kettenglied ist ein eigener zusammenhängender Körper mit 96 Ecken.
static func _teile_netz(ganz: ArrayMesh, stoffe: Array[Material], ab_schwert: int) -> Teilung:
	var teile := Teilung.new()
	for f: int in ganz.get_surface_count():
		var daten: Array = ganz.surface_get_arrays(f)
		if f >= ab_schwert:
			teile.schwert.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, daten)
			continue
		if stoffe[f].resource_name == "Eisen":
			_loese_glieder(daten, teile)
		teile.rest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, daten)
	return teile


static func _loese_glieder(daten: Array, teile: Teilung) -> void:
	var orte: PackedVector3Array = daten[Mesh.ARRAY_VERTEX]
	var alt: PackedInt32Array = daten[Mesh.ARRAY_INDEX]
	var wurzeln := PackedInt32Array()
	var erste: Dictionary[Vector3i, int] = {}
	for i: int in orte.size():
		var schluessel := Vector3i((orte[i] * 20000.0).round())
		if not erste.has(schluessel):
			erste[schluessel] = i
		wurzeln.append(erste[schluessel])
	for i: int in range(0, alt.size(), 3):
		var w: int = _wurzel(wurzeln, alt[i])
		wurzeln[_wurzel(wurzeln, alt[i + 1])] = w
		wurzeln[_wurzel(wurzeln, alt[i + 2])] = w
	var zahl: Dictionary[int, int] = {}
	var kasten: Dictionary[int, AABB] = {}
	for i: int in orte.size():
		var w: int = _wurzel(wurzeln, i)
		zahl[w] = zahl.get(w, 0) + 1
		kasten[w] = kasten[w].expand(orte[i]) if kasten.has(w) else AABB(orte[i], Vector3.ZERO)
	var dreiecke: Dictionary[int, PackedInt32Array] = {}
	var uebrig := PackedInt32Array()
	for i: int in range(0, alt.size(), 3):
		var w: int = _wurzel(wurzeln, alt[i])
		var drei := PackedInt32Array([alt[i], alt[i + 1], alt[i + 2]])
		if zahl[w] == 96:
			if not dreiecke.has(w):
				dreiecke[w] = PackedInt32Array()
			dreiecke[w].append_array(drei)
		else:
			uebrig.append_array(drei)
	for seite: int in 2:
		var eigene: Array[int] = []
		for w: int in dreiecke:
			if (kasten[w].get_center().x < 0.0) == (seite == 0):
				eigene.append(w)
		# Vom Pfeiler hinten zur Hand vorn
		eigene.sort_custom(func(a: int, b: int) -> bool: return kasten[a].get_center().z < kasten[b].get_center().z)
		for w: int in eigene:
			var glied: Array = daten.duplicate()
			glied[Mesh.ARRAY_INDEX] = dreiecke[w]
			var netz := ArrayMesh.new()
			netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _nur_benutzte(glied))
			teile.straenge[seite].netze.append(netz)
			teile.straenge[seite].mitten.append(kasten[w].get_center())
	daten[Mesh.ARRAY_INDEX] = uebrig


static func _wurzel(wurzeln: PackedInt32Array, i: int) -> int:
	while wurzeln[i] != i:
		i = wurzeln[i]
	return i


# Nur die Ecken, die das Glied braucht.
static func _nur_benutzte(daten: Array) -> Array:
	var alt: PackedInt32Array = daten[Mesh.ARRAY_INDEX]
	var neu: Dictionary[int, int] = {}
	var index := PackedInt32Array()
	for i: int in alt:
		if not neu.has(i):
			neu[i] = neu.size()
		index.append(neu[i])
	var ecken := PackedInt32Array(neu.keys())
	var fertig: Array = []
	fertig.resize(Mesh.ARRAY_MAX)
	var orte: PackedVector3Array = daten[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = daten[Mesh.ARRAY_NORMAL]
	var neue_orte := PackedVector3Array()
	var neue_normalen := PackedVector3Array()
	for i: int in ecken:
		neue_orte.append(orte[i])
		neue_normalen.append(normalen[i])
	fertig[Mesh.ARRAY_VERTEX] = neue_orte
	fertig[Mesh.ARRAY_NORMAL] = neue_normalen
	if daten[Mesh.ARRAY_COLOR] != null:
		var farben: PackedColorArray = daten[Mesh.ARRAY_COLOR]
		var neue_farben := PackedColorArray()
		for i: int in ecken:
			neue_farben.append(farben[i])
		fertig[Mesh.ARRAY_COLOR] = neue_farben
	if daten[Mesh.ARRAY_TANGENT] != null:
		var tangenten: PackedFloat32Array = daten[Mesh.ARRAY_TANGENT]
		var neue_tangenten := PackedFloat32Array()
		for i: int in ecken:
			neue_tangenten.append_array(tangenten.slice(i * 4, i * 4 + 4))
		fertig[Mesh.ARRAY_TANGENT] = neue_tangenten
	if daten[Mesh.ARRAY_TEX_UV] != null:
		var lagen: PackedVector2Array = daten[Mesh.ARRAY_TEX_UV]
		var neue_lagen := PackedVector2Array()
		for i: int in ecken:
			neue_lagen.append(lagen[i])
		fertig[Mesh.ARRAY_TEX_UV] = neue_lagen
	fertig[Mesh.ARRAY_INDEX] = index
	return fertig


## Derselbe Körper, nur liegen die Schellen an beiden Händen auf eigenen
## Flächen. In der Vorlage gehören ihre Teile zu Leder, Kupfer und Eisen.
static func _trenne_schellen(ganz: ArrayMesh) -> ArrayMesh:
	var neu := ArrayMesh.new()
	for f: int in ganz.get_surface_count():
		var stoff: Material = ganz.surface_get_material(f)
		var daten: Array = ganz.surface_get_arrays(f)
		var orte: PackedVector3Array = daten[Mesh.ARRAY_VERTEX]
		var teile: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
		if stoff.resource_name in ["Leder", "Kupfer", "Eisen"]:
			var ecken: PackedInt32Array = daten[Mesh.ARRAY_INDEX]
			for i: int in range(0, ecken.size(), 3):
				var ort: Vector3 = orte[ecken[i]]
				var ziel: int = 0
				if absf(ort.x) > 0.42 and ort.y > 1.05:
					ziel = 1 if ort.x < 0.0 else 2
				teile[ziel].append_array(ecken.slice(i, i + 3))
		else:
			teile[0] = daten[Mesh.ARRAY_INDEX]
		var gewichte: PackedFloat32Array = daten[Mesh.ARRAY_WEIGHTS]
		var merkmale: int = Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if gewichte.size() == orte.size() * 8 else 0
		for nr: int in 3:
			if teile[nr].is_empty():
				continue
			daten[Mesh.ARRAY_INDEX] = teile[nr]
			neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, daten, [], {}, merkmale)
			var eigener: Material = stoff
			if nr > 0:
				eigener = stoff.duplicate() as Material
				eigener.resource_name = SCHELLE[nr - 1]
			neu.surface_set_material(neu.get_surface_count() - 1, eigener)
	return neu


## Gleiches Aussehen wie zuvor, dazu Lichtsaum und Auflösen.
func _ersetze_stoffe(leib: MeshInstance3D) -> void:
	if leib.mesh == null:
		return
	if art == "gefangene" and leib.mesh is ArrayMesh:
		var ganz := leib.mesh as ArrayMesh
		if not _befreite.has(ganz):
			_befreite[ganz] = _trenne_schellen(ganz)
		leib.mesh = _befreite[ganz]
	for f: int in leib.mesh.get_surface_count():
		var alt: Material = leib.get_active_material(f)
		var neu := ShaderMaterial.new()
		if alt is ShaderMaterial:
			neu = alt.duplicate() as ShaderMaterial
			neu.shader = _mit_loesen((alt as ShaderMaterial).shader)
		else:
			var s := alt as StandardMaterial3D
			neu.shader = preload("res://spiel/funde/loesung.gdshader")
			neu.set_shader_parameter(&"verwehen", art != "gefangene")
			if s != null:
				neu.set_shader_parameter(&"bild", s.albedo_texture)
				neu.set_shader_parameter(&"ton", s.albedo_color)
				neu.set_shader_parameter(&"relief", s.normal_texture if s.normal_enabled else null)
				neu.set_shader_parameter(&"tiefe", s.normal_scale)
				neu.set_shader_parameter(&"metall", s.metallic)
				neu.set_shader_parameter(&"rau", s.roughness)
				neu.set_shader_parameter(&"eckfarbe", s.vertex_color_use_as_albedo)
				if s.emission_enabled:
					neu.set_shader_parameter(&"leuchten", s.emission)
					neu.set_shader_parameter(&"leuchtkraft", s.emission_energy_multiplier)
		neu.set_shader_parameter(&"lichtfarbe", WARM if art == "gefangene" else _farbe())
		if alt.resource_name in SCHELLE:
			_handschellen[SCHELLE.find(alt.resource_name)].append(neu)
			leib.set_surface_override_material(f, neu)
			continue
		leib.set_surface_override_material(f, neu)
		if leib == _schwert:
			_schwertstoffe.append(neu)
		elif alt is StandardMaterial3D and art != "gefangene":
			_schellen.append(neu)
		else:
			_stoffe.append(neu)
	leib.material_override = null
	if art == "gefangene":
		var licht := leib.duplicate() as MeshInstance3D
		leib.add_sibling(licht)
		for f: int in licht.mesh.get_surface_count():
			var hell := (leib.get_surface_override_material(f) as ShaderMaterial).duplicate() as ShaderMaterial
			if licht.mesh.surface_get_material(f).resource_name in SCHELLE:
				# Als Licht trägt er keine Schellen mehr.
				hell.set_shader_parameter(&"abgesprungen", 1.0)
				licht.set_surface_override_material(f, hell)
				continue
			hell.shader = preload("res://spiel/funde/lichtleib.gdshader")
			# Erst nur die Tiefe, damit im Licht keine inneren Flächen durchscheinen,
			# und beides nach den Lichtern dahinter.
			var huelle := ShaderMaterial.new()
			huelle.shader = preload("res://spiel/funde/lichttiefe.gdshader")
			huelle.render_priority = 1
			hell.render_priority = 2
			huelle.next_pass = hell
			licht.set_surface_override_material(f, huelle)
			_lichtstoffe.append(hell)
		licht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		licht.visible = false
		_lichtleiber.append(licht)


## Der Abschied des Menschen, `s` von 0 bis 1: Er wird ganz zu Licht, dann
## verklingt das Licht. Der Körper bleibt dabei vollständig.
func _verklaere(s: float) -> void:
	var als_licht: bool = s > UMSCHLAG
	_setze(&"loesen", smoothstep(0.0, UMSCHLAG, s))
	for stoff: ShaderMaterial in _lichtstoffe:
		stoff.set_shader_parameter(&"rest", 1.0 - smoothstep(UMSCHLAG, 1.0, s))
	for leib: MeshInstance3D in _leiber:
		leib.visible = not als_licht and s < 1.0
	for leib: MeshInstance3D in _lichtleiber:
		leib.visible = als_licht and s < 1.0


## Ergänzt den Geistershader einer Figur um das Auflösen. Sonst bleibt er, wie
## er abgenommen ist.
static func _mit_loesen(alt: Shader) -> Shader:
	if _loesend.has(alt):
		return _loesend[alt]
	var text: String = alt.code
	var stelle: int = text.find("void fragment()")
	var ende: int = text.rfind("}")
	if stelle < 0 or not text.contains("varying vec3 p;") or not text.contains("float edge"):
		push_error("Der Geistershader lässt sich nicht um das Auflösen ergänzen, die Figur bleibt bis zum Ende fest.")
		_loesend[alt] = alt
		return alt
	var neu := Shader.new()
	neu.code = text.substr(0, stelle) + "#include \"res://spiel/funde/loesen.gdshaderinc\"\nuniform float loesen = 0.0;\nuniform float hell = 0.0;\nuniform vec3 lichtfarbe : source_color = vec3(0.3, 0.78, 1.0);\n" \
			+ text.substr(stelle, ende - stelle) + """
 float loes_saum = 0.0;
 if (loesen > 0.0) {
  float loes_hoehe = loes_rest(p, loesen);
  if (loes_hoehe < 0.0) discard;
  loes_saum = 0.4 * smoothstep(0.0, 0.1, loesen) * (1.0 - smoothstep(0.0, 0.1, loes_hoehe));
 }
 EMISSION += lichtfarbe * (loes_saum * 3.0 + hell * (0.12 + 1.5 * edge));
}
"""
	_loesend[alt] = neu
	return neu


## Der Raum ist geräumt: Die Figur übernimmt die Haltung des Originals.
func beginne() -> void:
	_laeuft = true
	visible = true
	var alt := _skelett(_original)
	var neu := _skelett(_figur)
	if Fundkoerper.passt(alt) and Fundkoerper.passt(neu):
		for k: int in neu.get_bone_count():
			neu.set_bone_pose(k, alt.get_bone_pose(k))
		_koerper = Fundkoerper.new(neu)
		_plane_haltungen()
	for leib: Node in _original.find_children("*", "MeshInstance3D", true, false):
		var zeit: Variant = (leib as MeshInstance3D).get_instance_shader_parameter(&"zeit")
		if zeit is float:
			_phase = zeit
	_geleit = _einsatz.beutezug.geleit(art, position + Vector3(0, 1.3, 0.4), _farbe())
	_stelle_phase()


## Der Held kehrt in den Raum zurück: Die Figur ist fort, Pfeiler und gerissene
## Ketten sind noch da. Die Ketten des Offiziers sind zersprungen.
func zeige_fesseln() -> void:
	visible = true
	for leib: MeshInstance3D in _leiber + _lichtleiber:
		leib.visible = false
	if _schwert != null:
		_schwert.visible = false
	_pfeilerglut(0.0)
	for kette: Fundkette in _ketten:
		if art == "offizier":
			kette.visible = false
		else:
			kette.haenge(kette.punkte.size() - 2 if art == "gefangene" else 4)


## Für die Thronhalle: dieselbe Figur ohne Ketten, aufrecht und zuerst unsichtbar.
func stelle_frei() -> void:
	for kette: Fundkette in _ketten:
		kette.visible = false
	var fesseln := _figur.find_child("Fesseln", true, false) as MeshInstance3D
	if fesseln != null:
		fesseln.visible = false
	var skelett := _skelett(_figur)
	if Fundkoerper.passt(skelett):
		_koerper = Fundkoerper.new(skelett)
		_koerper.schluessel(-1.0, 0.5, STAND.duplicate())
		if art == "gefangene":
			_koerper.schluessel(-1.0, 0.5, {42: Vector3(-0.38, -0.86, 0.34), 43: Vector3(0.72, 0.26, 0.64), 44: Vector3(0.9, 0.1, 0.3), 39: Vector3(0, 0.98, 0.2)})
		elif art == "offizier":
			_koerper.schluessel(-1.0, 0.5, {42: Vector3(-0.5, -0.74, 0.44), 43: Vector3(0.7, 0.42, 0.58), 44: Vector3(0.95, 0.1, 0.1), 39: Vector3(0, 0.95, 0.3)})
		else:
			_koerper.schluessel(-1.0, 0.5, {42: Vector3(-0.5, -0.62, 0.6), 43: Vector3(0.62, 0.62, 0.48), 44: Vector3(0.5, 0.8, 0.3)})
	_loese_schellen(1.0)
	for stoff: ShaderMaterial in _handschellen[0] + _handschellen[1]:
		stoff.set_shader_parameter(&"abgesprungen", 1.0)
	erscheine(0.0, 0.0)


## Tritt aus dem Licht: `da` von 0 bis 1.
func erscheine(da: float, zeit: float) -> void:
	visible = da > 0.0
	if not visible:
		return
	_t = zeit
	if art == "gefangene":
		_verklaere(1.0 - da)
	else:
		_setze(&"loesen", 1.0 - da)
		_loese_schwert(1.0 - da)
	_setze(&"hell", 0.4 * (1.0 - da) + 0.05)
	_stelle_phase()
	if _koerper == null:
		return
	_koerper.stelle(zeit)
	if _schwert != null:
		_halte_schwert(_koerper.hand(true), Vector3(-0.08, 1.0, 0.1).normalized())


func _halte_schwert(ort: Vector3, spitze: Vector3) -> void:
	var seite: Vector3 = Vector3.RIGHT.slide(spitze).normalized()
	_schwert.basis = Basis(seite, -spitze, seite.cross(-spitze))
	_schwert.position = ort - _schwert.basis * GRIFF


## Das Ritual beginnt: Die Befreiung läuft schneller zu Ende.
func eile() -> void:
	_tempo = 1.7


func _skelett(figur: Node3D) -> Skeleton3D:
	var alle: Array[Node] = figur.find_children("*", "Skeleton3D", true, false)
	return alle[0] as Skeleton3D if not alle.is_empty() else null


func _stelle_phase() -> void:
	for leib: MeshInstance3D in _leiber:
		leib.set_instance_shader_parameter(&"zeit", fposmod(_phase + _t / 4.0, 1.0))
	if _schwert != null:
		_schwert.set_instance_shader_parameter(&"zeit", fposmod(_phase + _t / 4.0, 1.0))


func _plane_haltungen() -> void:
	var zum_helden: Vector3 = (_einsatz.held.position - position) * _figur.basis
	var blick: float = clampf(atan2(zum_helden.x, zum_helden.z), -0.9, 0.9)
	match art:
		"gefangene":
			# Die Arme fallen, der Körper sackt nach.
			_koerper.schluessel(0.3, 0.62, {0: Vector3(0, 0.95, 0.3), 11: Vector3(0, 0.88, 0.46), 12: Vector3(0, 0.82, 0.57), 13: Vector3(0, 0.7, 0.71), 38: Vector3(0, 0.5, 0.86), 39: Vector3(-0.05, 0.42, 0.9),
					15: Vector3(0.24, -0.94, 0.24), 16: Vector3(-0.1, -0.72, 0.69), 17: Vector3(-0.15, -0.5, 0.85), 42: Vector3(-0.24, -0.94, 0.24), 43: Vector3(0.1, -0.72, 0.69), 44: Vector3(0.15, -0.5, 0.85)}, 2)
			# Er blickt auf und stellt das rechte Bein auf.
			_koerper.schluessel(0.98, 0.55, {0: Vector3(0, 0.98, 0.18), 11: Vector3(0, 0.96, 0.27), 12: Vector3(0, 0.96, 0.27), 13: Vector3(0, 0.88, 0.47), 38: Vector3(0, 0.9, 0.43), 39: Vector3(0, 0.98, 0.18),
					6: Vector3(-0.16, 0.03, 0.98), 7: Vector3(-0.02, -1, 0.06), 8: Vector3(-0.08, -0.45, 0.9), 1: Vector3(0.12, -0.99, 0.06), 2: Vector3(0.03, 0.04, -1),
					42: Vector3(-0.22, -0.72, 0.66), 43: Vector3(0.08, -0.3, 0.95), 44: Vector3(0.05, -0.5, 0.86), 15: Vector3(0.3, -0.95, 0.02), 16: Vector3(0.1, -0.9, 0.42)}, 2, blick * 0.6)
			# Er drückt sich hoch.
			_koerper.schluessel(1.42, 0.62, {0: Vector3(0, 1, 0.06), 11: Vector3(0, 0.99, 0.13), 12: Vector3(0, 1, 0.05), 13: Vector3(0, 0.96, 0.27), 38: Vector3(0, 0.96, 0.28), 39: Vector3(0, 1, 0.06),
					1: Vector3(0.1, -0.99, 0.04), 2: Vector3(0.03, -0.99, -0.12), 3: Vector3(0.18, -0.42, 0.89), 6: Vector3(-0.1, -0.98, 0.16), 7: Vector3(-0.03, -0.99, -0.12), 8: Vector3(-0.18, -0.42, 0.89),
					15: Vector3(0.25, -0.96, 0.1), 16: Vector3(0.06, -0.93, 0.36), 17: Vector3(0, -0.95, 0.3), 42: Vector3(-0.38, -0.86, 0.34), 43: Vector3(0.72, 0.26, 0.64), 44: Vector3(0.9, 0.1, 0.3)}, 8, blick)
			# Der rechte Fuß tritt vor, der linke drückt über die Zehen ab und kommt nach.
			_koerper.schritt(true, 0.98, 0.42, 0.0, 0.1)
			_koerper.schritt(false, 1.42, 0.86, 0.4, 0.05)
			# Aufatmen: Brust und Arme öffnen sich.
			_koerper.schluessel(2.1, 0.55, {11: Vector3(0, 1, -0.02), 12: Vector3(0, 0.99, -0.12), 13: Vector3(0, 0.98, 0.16), 38: Vector3(0, 0.98, 0.12), 39: Vector3(0, 0.98, -0.2),
					15: Vector3(0.66, -0.74, 0.12), 16: Vector3(0.52, -0.62, 0.58), 17: Vector3(0.5, -0.3, 0.8), 42: Vector3(-0.66, -0.74, 0.12), 43: Vector3(-0.52, -0.62, 0.58), 44: Vector3(-0.5, -0.3, 0.8)}, 8, blick)
		"offizier":
			# Die Bindung bricht, der Geist reißt die Arme auf und steigt.
			_koerper.schluessel(0.36, 0.42, {0: Vector3(0, 0.99, 0.1), 11: Vector3(0, 0.99, -0.12), 12: Vector3(0, 0.96, -0.28), 13: Vector3(0, 0.97, -0.24), 38: Vector3(0, 0.92, -0.38), 39: Vector3(0, 0.88, -0.48),
					15: Vector3(0.92, 0.12, -0.36), 16: Vector3(0.8, 0.52, -0.28), 17: Vector3(0.7, 0.66, 0), 42: Vector3(-0.92, 0.12, -0.36), 43: Vector3(-0.8, 0.52, -0.28), 44: Vector3(-0.7, 0.66, 0),
					1: Vector3(0.1, -0.97, 0.2), 2: Vector3(0.05, -0.93, -0.36), 3: Vector3(0.1, -0.85, 0.5), 6: Vector3(-0.08, -0.99, -0.02), 7: Vector3(-0.03, -0.96, -0.28), 8: Vector3(-0.1, -0.85, 0.5)}, -1, 0.0, 0.45)
			# Er senkt sich in den Stand.
			_koerper.schluessel(0.98, 0.5, {0: Vector3(0, 1, 0), 11: Vector3(0, 1, -0.03), 12: Vector3(0, 1, -0.04), 13: Vector3(0, 0.98, 0.18), 38: Vector3(0, 0.99, 0.1), 39: Vector3(0, 1, 0),
					15: Vector3(0.24, -0.97, 0.04), 16: Vector3(0.08, -0.97, 0.22), 17: Vector3(0, -0.98, 0.2), 42: Vector3(-0.24, -0.97, 0.04), 43: Vector3(-0.08, -0.97, 0.22), 44: Vector3(0, -0.98, 0.2),
					1: Vector3(0.07, -1, 0.02), 2: Vector3(0.02, -1, -0.05), 3: Vector3(0.22, -0.35, 0.91), 6: Vector3(-0.07, -1, 0.02), 7: Vector3(-0.02, -1, -0.05), 8: Vector3(-0.22, -0.35, 0.91)}, -1, blick, 0.1)
			# Gruß: die Faust aufs Herz, das Haupt geneigt.
			_koerper.schluessel(1.38, 0.38, {42: Vector3(-0.5, -0.74, 0.44), 43: Vector3(0.7, 0.42, 0.58), 44: Vector3(0.95, 0.1, 0.1)}, -1, blick, 0.1)
			_koerper.schluessel(1.62, 0.36, {13: Vector3(0, 0.94, 0.34), 38: Vector3(0, 0.88, 0.47), 39: Vector3(0, 0.84, 0.54)}, -1, blick, 0.1)
		"legende":
			# Sein Blick geht zum Schwert, das im Fels erwacht.
			_koerper.schluessel(0.05, 0.36, {38: Vector3(0, 0.96, 0.28), 39: Vector3(0, 0.98, 0.2)}, 8, 0.75)
			# Die Fesseln sind durchschlagen, die Rechte greift nach oben.
			_koerper.schluessel(1.0, 0.42, {0: Vector3(0, 1, 0.02), 11: Vector3(0, 1, 0), 12: Vector3(0, 1, -0.08), 13: Vector3(0, 0.99, 0.12), 38: Vector3(0, 0.99, 0.02), 39: Vector3(0, 0.98, -0.18),
					15: Vector3(0.42, -0.9, 0.05), 16: Vector3(0.22, -0.92, 0.32), 17: Vector3(0.1, -0.96, 0.26), 42: Vector3(-0.42, 0.86, 0.28), 43: Vector3(-0.12, 0.97, 0.2), 44: Vector3(0, 0.98, 0.2),
					1: Vector3(0.14, -0.99, 0.03), 2: Vector3(0.06, -0.99, -0.08), 3: Vector3(0.25, -0.35, 0.9), 6: Vector3(-0.14, -0.98, 0.1), 7: Vector3(-0.06, -0.99, -0.1), 8: Vector3(-0.25, -0.35, 0.9)}, 8, 0.0)
			# Die Schwingen öffnen sich.
			_koerper.schluessel(1.5, 0.42, {11: Vector3(0, 0.99, -0.1), 12: Vector3(0, 0.97, -0.24), 13: Vector3(0, 0.99, -0.08), 38: Vector3(0, 0.95, -0.3), 39: Vector3(0, 0.93, -0.36),
					15: Vector3(0.82, -0.52, -0.22), 16: Vector3(0.78, -0.5, 0.36), 17: Vector3(0.75, -0.2, 0.6), 42: Vector3(-0.3, 0.93, 0.2), 43: Vector3(-0.05, 0.99, 0.08)}, 8, 0.0, 0.12)
			# Schwertgruß vor dem Gesicht, dem Kameraden zugewandt.
			_koerper.schluessel(2.24, 0.42, {0: Vector3(0, 1, 0), 11: Vector3(0, 1, 0), 12: Vector3(0, 1, 0), 13: Vector3(0, 0.98, 0.2), 38: Vector3(0, 0.96, 0.26), 39: Vector3(0, 0.98, 0.18),
					15: Vector3(0.24, -0.97, 0.05), 16: Vector3(0.06, -0.96, 0.28), 42: Vector3(-0.5, -0.62, 0.6), 43: Vector3(0.62, 0.62, 0.48), 44: Vector3(0.5, 0.8, 0.3)}, 8, blick)


func _process(delta: float) -> void:
	if not _laeuft:
		return
	delta *= _tempo
	_t += delta
	_licht.beginne(_einsatz.kamera_ausrichtung())
	if _koerper != null and not _los:
		_koerper.stelle(_t)
	_stelle_phase()
	match art:
		"gefangene": _gefangene()
		"offizier": _offizier()
		"legende": _legende()
	for kette: Fundkette in _ketten:
		kette.schritt(delta)
		if kette.frei and kette.visible:
			kette.zeichne()
	_loese_auf()
	_licht.zeichne()


## Ort im Weltraum zu einem Ort im Raum der Figur.
func _w(ort: Vector3) -> Vector3:
	return position + _figur.basis * ort


## Das Flügelschwert zerfließt von der Spitze zum Griff.
func _loese_schwert(s: float) -> void:
	for stoff: ShaderMaterial in _schwertstoffe:
		stoff.set_shader_parameter(&"loesen", clampf(s, 0.0, 1.0))


func _setze(name_des_werts: StringName, wert: float) -> void:
	for stoff: ShaderMaterial in _stoffe:
		stoff.set_shader_parameter(name_des_werts, wert)


func _handort(rechts: bool) -> Vector3:
	if _koerper != null and not _koerper.orte.is_empty():
		return _koerper.hand(rechts)
	return Vector3(-0.5 if rechts else 0.5, 1.2, 0.0)


# Die Figur wird von den Füßen her zu Licht und zieht zum Helden.
func _loese_auf() -> void:
	var spanne: Vector2 = LOESEN[art]
	var s: float = clampf((_t - spanne.x) / (spanne.y - spanne.x), 0.0, 1.0)
	if not _schellen.is_empty():
		_loese_schellen((_t - SCHELLEN[art]) / 0.4)
	if _t < spanne.x - 0.5 or _los:
		return
	var hell: float = smoothstep(spanne.x - 0.5, spanne.x + 0.1, _t)
	_setze(&"hell", hell * (0.26 if art == "gefangene" else 0.3))
	if art == "gefangene":
		_verklaere(s)
	else:
		# Erst zügig, der letzte Rest klingt langsam aus.
		var weg: float = 1.0 - pow(1.0 - s, 1.45)
		_setze(&"loesen", weg)
		# Das Schwert folgt ihm als letztes und zerfließt ins Geleit.
		_loese_schwert((s - 0.3) / 0.68)
		# Der Geist hebt sich, während er verweht.
		for leib: MeshInstance3D in _leiber:
			leib.position.y = 0.55 * s * s
		# Schwaden ziehen von ihm ab.
		for i: int in 8:
			var u: float = clampf(s * 1.5 - 0.5 * _saat[i + 11], 0.0, 1.0)
			var w: float = TAU * i / 8.0
			var fuss := Vector3(cos(w) * 0.24, 0.3 + 1.2 * _saat[i + 30], sin(w) * 0.2)
			var punkte := PackedVector3Array()
			for j: int in 8:
				var v: float = u - 0.4 * (1.0 - j / 7.0)
				punkte.append(_w(fuss + Vector3(sin(v * 5.0 + i) * 0.16, 1.3 * v, cos(v * 4.0 + i) * 0.1)))
			_licht.band(punkte, 0.13, Color(_farbe(), 0.8 * sin(PI * u)), _t * 1.2 + i, 0.3)
	# Die Lichtstriche klingen mit dem Körper aus.
	var strahl: float = smoothstep(0.0, 0.15, s) * (1.0 - smoothstep(0.5, 0.93, s)) * (0.7 if art == "gefangene" else 1.2)
	for i: int in 22:
		var u: float = fposmod(_t * 1.5 + _saat[i], 1.0)
		var w: float = TAU * _saat[i + 22]
		var r: float = 0.34 * (1.0 - 0.6 * u)
		var hoehe: float = 0.25 + 1.3 * _saat[(i * 7) % 64] + (0.5 * s if art != "gefangene" else 0.0)
		var p := Vector3(cos(w) * r, hoehe + (u - 0.15) * 0.9, sin(w) * r * 0.6)
		_licht.strich(Fundlicht.Art.SCHEIN, _w(p), _w(p + Vector3(0, 0.3, 0)), 0.045, Color(Color(1.0, 0.66, 0.26) if art == "gefangene" else _farbe(), strahl * sin(PI * u)))
	if s > 0.45 and _geleit.zeigen > 100.0:
		_geleit.von = _w(Vector3(0, 1.55, 0.1))
		_geleit.ort = _geleit.von
		_geleit.zeigen = maxf(_geleit.alter, 0.0)
	if s >= 1.0:
		_los = true
		for leib: MeshInstance3D in _leiber + _lichtleiber:
			leib.visible = false
		if _schwert != null:
			_schwert.visible = false


## Die Schellen vereisen und zerspringen, `s` von 0 bis 1.
func _loese_schellen(s: float) -> void:
	for stoff: ShaderMaterial in _schellen:
		stoff.set_shader_parameter(&"loesen", clampf(s, 0.0, 1.0))
		stoff.set_shader_parameter(&"hell", 3.0 * smoothstep(-0.6, 0.0, s))


func _pfeilerglut(staerke: float) -> void:
	if _glut != null:
		_glut.emission_energy_multiplier = _glutstaerke * staerke
		_glut.albedo_color = Color(0.09, 0.06, 0.055).lerp(Color(0.8543, 0.2294, 0.061), clampf(staerke, 0.0, 1.0))


func _funken(ort: Vector3, seit: float, farbe: Color, zahl: int, weite: float, saat: int) -> void:
	if seit < 0.0 or seit > 0.6:
		return
	for i: int in zahl:
		var a: float = TAU * _saat[(i * 3 + saat) % 64]
		var h: float = _saat[(i * 5 + saat + 7) % 64]
		var v := Vector3(cos(a) * (0.4 + h), 1.2 + 1.6 * h, sin(a) * (0.4 + h) + 0.4) * weite
		var p: Vector3 = ort + v * seit + Vector3(0, -5.5, 0) * seit * seit
		if p.y > 0.02:
			_licht.strich(Fundlicht.Art.SCHEIN, _w(p - (v + Vector3(0, -11.0, 0) * seit) * 0.05), _w(p), 0.055, Color(farbe, 1.6 * (1.0 - seit / 0.6)))
	_licht.bild(Fundlicht.Art.STERN, _w(ort), 0.5 * weite, Color(farbe, 1.1 * maxf(0.0, 1.0 - seit / 0.16)))


# Gefangene: Die Glut der Pfeiler lodert auf und erlischt, eine Schelle nach
# der anderen springt auf. Die Ketten fallen schwer, der Mensch richtet sich auf.
func _gefangene() -> void:
	var risse: Array[float] = [0.24, 0.4]
	_pfeilerglut(lerpf(1.0, 2.4, smoothstep(0.0, 0.22, _t)) if _t < 0.4 else maxf(0.0, 2.4 * (1.0 - (_t - 0.4) / 0.7)))
	for i: int in 2:
		var ende: Vector3 = KETTEN["gefangene"][i][1]
		if i < _ketten.size() and _t > risse[i] and not _ketten[i].frei:
			# Das letzte Glied springt nach außen weg, sonst bliebe es an seinem Bein liegen.
			_ketten[i].reisse(_ketten[i].punkte.size() - 2, Vector3(signf(ende.x) * 2.3, 1.7, 0.9))
		_funken(ende, _t - risse[i], GLUT.lerp(GOLD, 0.5), 11, 1.0, i * 17)
		# Die Schelle springt mit ihrer Kette ab.
		for stoff: ShaderMaterial in _handschellen[i]:
			stoff.set_shader_parameter(&"abgesprungen", clampf((_t - risse[i]) / 0.14, 0.0, 1.0))
	var schutz: float = smoothstep(1.2, 2.2, _t) * (1.0 - smoothstep(2.9, 3.4, _t))
	_licht.boden(Fundlicht.Art.SCHEIN, _w(Vector3(0, 0.04, 0.1)), 1.6, Color(GOLD, 0.6 * schutz), 1.0)
	# Die Gruppe: weitere Lichter erheben sich um den Einen, der sichtbar war.
	if _t > 1.7:
		for i: int in 9:
			var u: float = clampf((_t - 1.7 - 0.07 * i) / 0.9, 0.0, 1.0)
			var w: float = TAU * i / 9.0 + 0.4
			var p := Vector3(cos(w) * 0.95, 0.1 + 1.15 * u + 0.05 * sin(_t * 4.0 + i), sin(w) * 0.55 + 0.25)
			var da: float = smoothstep(0.0, 0.4, u) * (1.0 - smoothstep(3.0, 3.25, _t))
			_licht.strich(Fundlicht.Art.SCHEIN, _w(p - Vector3(0, 0.34, 0)), _w(p + Vector3(0, 0.16, 0)), 0.13, Color(GOLD, 0.8 * da))
			_licht.bild(Fundlicht.Art.SCHEIN, _w(p + Vector3(0, 0.2, 0)), 0.13, Color(1.0, 0.68, 0.28, 1.0 * da))
	_lampe.position = _figur.basis * Vector3(0, 1.4, 0.9)
	_lampe.light_energy = 0.55 * schutz


# Offizier: Kaltes Licht läuft die Ketten entlang, sie gefrieren und zerspringen.
# Der Geist steigt auf, fasst sich und grüßt.
func _offizier() -> void:
	var bruch: float = 0.36
	_pfeilerglut(maxf(0.0, 1.0 - _t / 0.4))
	for i: int in 2:
		var k: Array = KETTEN["offizier"][i]
		var von: Vector3 = k[1]
		var bis: Vector3 = k[0]
		if _t < bruch + 0.1:
			var lauf: float = clampf(_t / bruch, 0.0, 1.0)
			var punkte := PackedVector3Array()
			for j: int in 9:
				var u: float = lauf * j / 8.0
				punkte.append(_w(von.lerp(bis, u) - Vector3(0, 0.16 * u * (1.0 - u), 0)))
			_licht.band(punkte, 0.16, Color(EIS, 1.3), _t * 2.0 + i, 0.8)
			_licht.bild(Fundlicht.Art.STERN, punkte[8], 0.34, Color(EIS, 0.9))
		if i < _ketten.size() and _t > bruch and not _ketten[i].frei:
			_ketten[i].fall = -1.2
			_eis.albedo_color = EIS * 0.75
			for j: int in _ketten[i].punkte.size() - 1:
				_ketten[i].reisse(j, Vector3((_saat[j + i * 9] - 0.5) * 2.6, 1.1 + _saat[j + 30] * 1.7, _saat[j + 40] * 2.4 - 0.4), false)
		if i < _ketten.size() and _ketten[i].frei:
			_splitter(_ketten[i], _t - bruch)
		_funken(von.lerp(bis, 0.4), _t - bruch, EIS, 9, 1.0, i * 13)
	var welle: float = clampf((_t - bruch) / 0.6, 0.0, 1.0)
	if welle > 0.0 and welle < 1.0:
		_licht.boden(Fundlicht.Art.RING, _w(Vector3(0, 0.05, 0.1)), lerpf(0.4, 2.3, sqrt(welle)), Color(EIS, 1.1 * (1.0 - welle)), 0.09)
		_licht.bild(Fundlicht.Art.KRANZ, _w(Vector3(0, 1.3, -0.3)), lerpf(0.8, 2.0, welle), Color(EIS, 1.0 * (1.0 - welle)), _t)
	# Geisterfeuer steigt um ihn auf, solange er frei schwebt.
	var frei: float = smoothstep(bruch, bruch + 0.3, _t) * (1.0 - smoothstep(0.95, 1.35, _t))
	var boden: float = smoothstep(bruch, bruch + 0.3, _t) * (1.0 - smoothstep(2.4, 2.8, _t))
	for i: int in 5:
		var punkte := PackedVector3Array()
		for j: int in 9:
			var u: float = j / 8.0
			var w: float = TAU * i / 5.0 + _t * 2.6 + u * 3.2
			var r: float = 0.62 - 0.3 * u
			punkte.append(_w(Vector3(cos(w) * r, 0.05 + 1.9 * u, sin(w) * r)))
		_licht.band(punkte, 0.1, Color(EIS, 0.75 * frei), _t * 1.4 + i, 0.4)
	_licht.boden(Fundlicht.Art.SCHEIN, _w(Vector3(0, 0.04, 0.1)), 1.6, Color(EIS, 0.55 * boden), 1.0)
	_setze(&"hell", maxf(0.0, 0.9 * (1.0 - absf(_t - bruch - 0.12) / 0.4)))
	_lampe.position = _figur.basis * Vector3(0, 1.4, 0.9)
	_lampe.light_energy = 1.3 * boden + 2.5 * maxf(0.0, 1.0 - absf(_t - bruch) / 0.25)


func _splitter(kette: Fundkette, seit: float) -> void:
	if seit > 1.35:
		kette.visible = false
		return
	for i: int in kette.punkte.size():
		# Jedes Glied schmilzt zu seiner Zeit.
		var beginn: float = 0.25 + 0.5 * _saat[(i * 11 + 3) % 64]
		var rest: float = 1.0 - smoothstep(beginn, beginn + 0.5, seit)
		kette.groesse[i] = rest
		_licht.bild(Fundlicht.Art.RAUTE, _w(kette.punkte[i]), 0.095 * rest, Color(EIS.lightened(0.3), rest))


# Alvar: Sein Flügelschwert erwacht im Fels, reißt sich los, durchschlägt beide
# Ketten und kehrt in seine Hand zurück. Dann öffnen sich die Schwingen.
func _legende() -> void:
	_pfeilerglut(maxf(0.0, 1.0 - _t / 0.9))
	var spur: Array[Vector3] = [GRIFF, GRIFF + Vector3(0, 0.95, 0.25), Vector3(0.95, 2.05, -0.1), Vector3(0.25, 2.15, -0.25), Vector3(-0.95, 1.75, 0.0), Vector3(-0.75, 1.75, 0.75)]
	var zeiten: Array[float] = [0.34, 0.6, 0.76, 0.88, 1.02, 1.2]
	var spitzen: Array[Vector3] = [Vector3(0, -1, 0), Vector3(0.1, -0.95, 0.3), Vector3(-0.5, -0.8, -0.35), Vector3(-0.95, 0.1, -0.3), Vector3(0.2, -0.9, -0.35), Vector3(0.1, 0.9, 0.4)]
	var ort: Vector3 = GRIFF
	var spitze := Vector3(0, -1, 0)
	if _t < zeiten[0]:
		# Es bebt, bevor es sich löst.
		ort += Vector3(sin(_t * 90.0) * 0.012, 0.09 * smoothstep(0.1, 0.34, _t), 0) * smoothstep(0.0, 0.3, _t)
	else:
		for i: int in zeiten.size() - 1:
			if _t >= zeiten[i]:
				var u: float = clampf((_t - zeiten[i]) / (zeiten[i + 1] - zeiten[i]), 0.0, 1.0)
				if i == 0:
					u = u * u
				ort = spur[i].cubic_interpolate(spur[i + 1], spur[maxi(i - 1, 0)], spur[mini(i + 2, spur.size() - 1)], u)
				spitze = spitzen[i].slerp(spitzen[i + 1].normalized(), u).normalized() if spitzen[i].normalized().dot(spitzen[i + 1].normalized()) > -0.99 else spitzen[i + 1]
	if _t > 1.2:
		var greifen: float = smoothstep(1.2, 1.4, _t)
		var in_hand: Vector3 = _handort(true)
		var oben := Vector3(0.05, 1, 0.12) if _t < 2.24 else Vector3(0.05, 1, 0.12).slerp(Vector3(-0.08, 1.0, 0.1).normalized(), smoothstep(2.24, 2.6, _t))
		ort = ort.lerp(in_hand, greifen)
		spitze = spitze.slerp(oben.normalized(), greifen).normalized()
	if _schwert != null and _schwert.visible:
		_halte_schwert(ort, spitze)
	var klinge: Vector3 = _w(ort + spitze * 0.75)
	var glanz: float = smoothstep(0.0, 0.3, _t) * (1.0 - smoothstep(3.0, 3.4, _t))
	_licht.strich(Fundlicht.Art.SCHEIN, _w(ort), _w(ort + spitze * 1.55), 0.26, Color(EIS, (0.75 + 0.45 * smoothstep(2.2, 2.55, _t)) * glanz))
	_licht.bild(Fundlicht.Art.STERN, _w(ort + spitze * 1.2), 0.36, Color(0.45, 0.85, 1.0, 0.9 * glanz * (0.6 + 0.4 * sin(_t * 13.0))))
	# Der Fels gibt es frei.
	if _t < 1.1:
		var auf: float = smoothstep(0.05, 0.34, _t) * (1.0 - smoothstep(0.6, 1.1, _t))
		_licht.boden(Fundlicht.Art.KRANZ, _w(Vector3(0.78, 0.05, 0.42)), 1.1, Color(EIS, 1.2 * auf), _t * 2.0)
		var seit: float = _t - 0.36
		if seit > 0.0:
			for i: int in 7:
				var w: float = TAU * i / 7.0
				_licht.bild(Fundlicht.Art.STAUB, _w(Vector3(0.78 + cos(w) * seit * 1.1, 0.12 + seit * 0.5, 0.42 + sin(w) * seit * 1.1)), 0.25 + 0.35 * seit, Color(0.2, 0.17, 0.19, 0.7 * (1.0 - seit / 0.75)), i)
		_funken(Vector3(0.78, 0.15, 0.42), seit, EIS.lightened(0.3), 10, 1.1, 5)
	# Schweif des fliegenden Schwertes
	if _t > 0.36 and _t < 1.45:
		# Vor dem Griff läuft er schmal aus, Hand und Gesicht bleiben frei.
		var auslauf: float = smoothstep(0.98, 1.36, _t)
		if _t < 1.1:
			_geleit.schweif.append(klinge)
		if _geleit.schweif.size() > 14 or _t >= 1.1 and _geleit.schweif.size() > 4:
			_geleit.schweif.remove_at(0)
		if _geleit.schweif.size() > 3:
			_licht.band(_geleit.schweif, lerpf(0.34, 0.07, minf(1.0, auslauf * 1.6)), Color(EIS, 1.2 * (1.0 - auslauf)), _t * 2.0, 0.05)
	elif _t >= 1.45 and _t < LOESEN[art].x:
		_geleit.schweif.clear()
	var schlaege: Array[float] = [0.98, 0.8]
	for i: int in 2:
		var k: Array = KETTEN["legende"][i]
		var mitte: Vector3 = (k[0] as Vector3).lerp(k[1], 0.5)
		if i < _ketten.size() and _t > schlaege[i] and not _ketten[i].frei:
			# Die Reste springen nach außen, keiner bleibt unter seinen Füßen liegen.
			_ketten[i].reisse(4, Vector3(signf((k[1] as Vector3).x) * 2.4, 1.8, 0.7))
		_funken(mitte, _t - schlaege[i], EIS.lightened(0.35), 13, 1.25, i * 19)
		var hieb: float = _t - schlaege[i]
		if hieb > 0.0 and hieb < 0.22:
			_licht.strich(Fundlicht.Art.STERN, _w(mitte + Vector3(0.75, 0.55, 0.1)), _w(mitte - Vector3(0.75, 0.55, -0.1)), 0.42, Color(0.45, 0.85, 1.0, 1.1 * (1.0 - hieb / 0.22)))
	# Schwingen aus Licht, wie an seinem Schwert
	var schwinge: float = Fundkoerper._sanft((_t - 1.5) / 0.55)
	var weg: float = smoothstep(2.95, 3.5, _t)
	if schwinge > 0.0 and weg < 1.0:
		var ansatz := Vector3(0, 1.45, -0.16)
		if _koerper != null:
			ansatz = _koerper.orte[13] + Vector3(0, 0.05, -0.14)
		var schlag: float = 0.12 * sin((_t - 2.0) * 3.4) * smoothstep(1.9, 2.2, _t)
		# Zum Gruß senken sich die Schwingen, auf der Seite der erhobenen Klinge
		# tiefer. Beide sitzen dabei fest an der Schulter.
		var gruss: float = smoothstep(2.2, 2.55, _t)
		for seite: float in [-1.0, 1.0]:
			for i: int in 8:
				var u: float = i / 7.0
				var w: float = lerpf(lerpf(-1.35, -1.2, u), lerpf(1.12 - (0.86 if seite > 0.0 else 0.5) * gruss, -0.75 - (0.42 if seite > 0.0 else 0.24) * gruss, u), schwinge) + schlag * (1.0 - u * 0.5)
				var lang: float = lerpf(0.4, lerpf(1.85, 0.95, u), schwinge)
				var punkte := PackedVector3Array()
				for j: int in 8:
					var s: float = lerpf(0.08 * gruss, 1.0, j / 7.0)
					var biegung: float = w - 0.55 * s * s * (0.4 + u)
					punkte.append(_w(ansatz + Vector3(seite * (0.12 + cos(biegung) * lang * s), sin(biegung) * lang * s, -0.12 - 0.3 * s)))
				punkte.reverse()
				_licht.band(punkte, lerpf(0.15, 0.1, u), Color(EIS.lerp(Color(0.12, 0.4, 1.0), u * 0.7), (1.0 - weg) * schwinge * lerpf(0.72, 0.5, u) * (1.0 - 0.5 * gruss)), _t * 0.8 + i * 0.6, 0.06)
		var puls: float = clampf((_t - 1.55) / 0.7, 0.0, 1.0)
		if puls < 1.0:
			_licht.boden(Fundlicht.Art.RING, _w(Vector3(0, 0.05, 0.1)), lerpf(0.5, 3.0, sqrt(puls)), Color(EIS, 1.3 * (1.0 - puls)), 0.08)
	_licht.boden(Fundlicht.Art.SCHEIN, _w(Vector3(0, 0.04, 0.2)), 2.1, Color(EIS, 0.65 * schwinge * (1.0 - weg)), 1.0)
	_setze(&"hell", 0.35 * schwinge)
	_lampe.position = _figur.basis * Vector3(0, 1.7, 1.0)
	_lampe.light_energy = (0.8 * glanz + 2.2 * schwinge) * (1.0 - weg)
