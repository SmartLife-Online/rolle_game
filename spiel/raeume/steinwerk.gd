class_name Steinwerk
extends RefCounted
## Formen und Stoffe der Höllenräume. Die Formen entstehen einmal je
## Programmlauf im Code: Quader mit gebrochenen Kanten, Felsen, Drehkörper,
## Kettenglieder und Eisenstäbe. Räume setzen daraus Mauern, Säulen und Tore
## zusammen (Raumplan). Die Texturen nennt KampfWerte.hoelle_stoffe.
##
## Eckfarben: R Abdunklung, G Kantenabrieb, B eigener Farbton, A Glut.

const STEIN: Shader = preload("res://spiel/raeume/vulkanstein.gdshader")
const EISEN: Shader = preload("res://spiel/raeume/schwarzeisen.gdshader")

## Form → Netz, für alle Räume gemeinsam.
static var _formen: Dictionary[StringName, ArrayMesh] = {}
## Ecken der Formen im Arbeitsspeicher, für fuege().
static var _felder: Dictionary[StringName, Array] = {}
static var _stoffe: Dictionary[StringName, ShaderMaterial] = {}
static var _texturen: Dictionary[String, Texture2D] = {}


## Lädt die Texturen. Falsch, wenn eine fehlt: Dann bleibt es bei den
## Grundformen, und jeder fehlende Pfad ist gemeldet.
static func lade(pfade: Dictionary[String, String]) -> bool:
	var vollstaendig: bool = not pfade.is_empty()
	for name: String in pfade:
		if _texturen.has(pfade[name]):
			continue
		var bild := load(pfade[name]) as Texture2D if ResourceLoader.exists(pfade[name]) else null
		if bild == null:
			push_error("Stoff '%s' der Höllenräume nicht ladbar: %s. Es bleiben die Grundformen." % [name, pfade[name]])
			vollstaendig = false
			continue
		_texturen[pfade[name]] = bild
	return vollstaendig


static func textur(pfade: Dictionary[String, String], name: String) -> Texture2D:
	return _texturen.get(pfade.get(name, ""))


## Ein Stoff je Name. Mauer und Säule trennen sich, weil nur die Säule vor dem
## Helden durchscheint.
static func stoff(name: StringName, pfade: Dictionary[String, String]) -> ShaderMaterial:
	if _stoffe.has(name):
		return _stoffe[name]
	var neuer := ShaderMaterial.new()
	var eisen: bool = String(name).begins_with("eisen")
	neuer.shader = EISEN if eisen else STEIN
	for teil: String in ["farbe", "relief", "arm"]:
		neuer.set_shader_parameter(teil, textur(pfade, ("eisen_" if eisen else "fels_") + teil))
	_stoffe[name] = neuer
	return neuer


static func form(name: StringName) -> ArrayMesh:
	if _formen.is_empty():
		_haue_formen()
	return _formen[name]


static func formen() -> Array[StringName]:
	if _formen.is_empty():
		_haue_formen()
	return _formen.keys()


## Alle Formen aus eigenen, festen Zufallsfolgen.
static func _haue_formen() -> void:
	# Mauersteine: 0,9 m und 0,55 m lang, je drei Ausführungen.
	for i: int in 3:
		_formen[StringName("quader%d" % i)] = _quader(Vector3(0.9, 0.42, 0.5), 0.045, 0.018, 11 + i)
		_formen[StringName("binder%d" % i)] = _quader(Vector3(0.55, 0.42, 0.5), 0.045, 0.02, 31 + i)
		_formen[StringName("deckstein%d" % i)] = _quader(Vector3(1.0, 0.3, 1.0), 0.07, 0.028, 51 + i)
		_formen[StringName("block%d" % i)] = _quader(Vector3(1.0, 1.0, 1.0), 0.07, 0.03, 71 + i)
		_formen[StringName("werkstein%d" % i)] = _quader(Vector3(1.0, 1.0, 1.0), 0.016, 0.006, 111 + i)
		_formen[StringName("platte%d" % i)] = _quader(Vector3(1.0, 0.24, 1.0), 0.035, 0.024, 91 + i)
		_formen[StringName("schutt%d" % i)] = _fels(1, 0.36, Vector3(1.0, 0.72, 0.9), 131 + i)
		_formen[StringName("zacke%d" % i)] = _zacke(151 + i)
	_formen[&"fels0"] = _fels(2, 0.42, Vector3(1.0, 0.8, 1.0), 171)
	_formen[&"fels1"] = _fels(2, 0.5, Vector3(1.0, 1.15, 0.9), 172)
	# Säulenteile, alle auf 1 m Grundmaß.
	_formen[&"trommel"] = _prisma([Vector2(0.44, 0.0), Vector2(0.5, 0.05), Vector2(0.5, 0.95), Vector2(0.44, 1.0)], 10, 0.02, 201)
	_formen[&"achtkant"] = _prisma([Vector2(0.5, 0.0), Vector2(0.54, 0.05), Vector2(0.5, 0.93), Vector2(0.45, 1.0)], 8, 0.012, 202)
	_formen[&"obelisk"] = _prisma([Vector2(0.6, 0.0), Vector2(0.66, 0.05), Vector2(0.43, 0.86), Vector2(0.05, 1.0)], 4, 0.02, 203)
	_formen[&"rohr"] = _prisma([Vector2(0.5, 0.0), Vector2(0.45, 1.0)], 8, 0.02, 205)
	_formen[&"stumpf"] = _bruch(204)
	# Eisen.
	_formen[&"glied"] = _glied(0.5, 0.155, 0.055, 10, 6)
	_formen[&"schiene"] = _quader(Vector3(1.0, 0.12, 0.12), 0.022, 0.006, 221, true)
	_formen[&"blech"] = _quader(Vector3(1.0, 1.0, 0.06), 0.02, 0.008, 222, true)
	_formen[&"reif"] = _prisma([Vector2(0.5, 0.0), Vector2(0.53, 0.02), Vector2(0.53, 0.1), Vector2(0.5, 0.12), Vector2(0.44, 0.12), Vector2(0.44, 0.0)], 12, 0.0, 223, true, Vector2.ZERO, false)
	# Kurze Ringe zur Spitze hin: Sie ist blank geschliffen.
	_formen[&"stachel"] = _prisma([Vector2(0.125, 0.0), Vector2(0.10, 0.5), Vector2(0.09, 0.57), Vector2(0.08, 0.64), Vector2(0.066, 0.71), Vector2(0.050, 0.78), Vector2(0.034, 0.85), Vector2(0.017, 0.92), Vector2(0.0, 0.99)], 5, 0.0, 225, true)
	_formen[&"dorn"] = _prisma([Vector2(0.09, 0.0), Vector2(0.11, 0.06), Vector2(0.06, 0.1), Vector2(0.052, 0.55), Vector2(0.075, 0.62), Vector2(0.0, 1.0)], 5, 0.004, 224, true)
	# Runen: schräg auf dem Obelisken und senkrecht vor der Stele.
	_formen[&"obeliskrune"] = _runen([0.0, PI * 0.5, PI, PI * 1.5], Vector2(0.475, 0.62), Vector2(0.335, 2.05), 0.15)
	_formen[&"wandrune"] = _runen([0.0], Vector2(0.17, 0.45), Vector2(0.09, 2.0), 0.17)
	_formen[&"schaedel"] = _schaedel()
	_formen[&"niete"] = _prisma([Vector2(0.05, 0.0), Vector2(0.045, 0.025), Vector2(0.0, 0.045)], 6, 0.0, 225, true)


## Sammelt Dreiecke mit flachen Normalen.
class Netzbau:
	var punkte := PackedVector3Array()
	var normalen := PackedVector3Array()
	var farben := PackedColorArray()

	## Ein Dreieck, dessen Vorderseite zu `aussen` zeigt.
	func dreieck(a: Vector3, b: Vector3, c: Vector3, aussen: Vector3, farbe: Color) -> void:
		var n: Vector3 = (b - a).cross(c - a)
		if n.length_squared() < 1e-12:
			return
		n = n.normalized()
		# Godot zeichnet die Seite, von der aus die Ecken im Uhrzeigersinn liegen.
		if n.dot(aussen) > 0.0:
			punkte.append_array([a, c, b])
		else:
			n = -n
			punkte.append_array([a, b, c])
		for i: int in 3:
			normalen.append(n)
			farben.append(farbe)

	func viereck(a: Vector3, b: Vector3, c: Vector3, d: Vector3, aussen: Vector3, farbe: Color) -> void:
		dreieck(a, b, c, aussen, farbe)
		dreieck(a, c, d, aussen, farbe)

	func fertig() -> ArrayMesh:
		var felder: Array = []
		felder.resize(Mesh.ARRAY_MAX)
		felder[Mesh.ARRAY_VERTEX] = punkte
		felder[Mesh.ARRAY_NORMAL] = normalen
		felder[Mesh.ARRAY_COLOR] = farben
		var netz := ArrayMesh.new()
		netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
		return netz


## Quader mit gebrochenen Kanten. Einzelne Ecken sind abgeschlagen, bei Eisen nicht.
static func _quader(groesse: Vector3, fase: float, unruhe: float, saat: int, glatt: bool = false) -> ArrayMesh:
	var bau := Netzbau.new()
	_quader_in(bau, Transform3D.IDENTITY, groesse, fase, unruhe, saat, glatt)
	return bau.fertig()


static func _quader_in(bau: Netzbau, lage: Transform3D, groesse: Vector3, fase: float, unruhe: float, saat: int, glatt: bool = false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var h: Vector3 = groesse * 0.5
	# Je Ecke drei Punkte, einer auf jeder angrenzenden Fläche.
	var ecken: Dictionary[Vector3i, Array] = {}
	for x: int in [-1, 1]:
		for y: int in [-1, 1]:
			for z: int in [-1, 1]:
				var s := Vector3(x, y, z)
				var f: float = fase
				if not glatt and rng.randf() < 0.3:
					f *= rng.randf_range(1.7, 3.4)
				f = minf(f, minf(h.x, minf(h.y, h.z)) * 0.8)
				var v := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * unruhe
				ecken[Vector3i(x, y, z)] = [
						s * Vector3(h.x, h.y - f, h.z - f) + v,
						s * Vector3(h.x - f, h.y, h.z - f) + v,
						s * Vector3(h.x - f, h.y - f, h.z) + v]
	for achse: int in 3:
		var b: int = (achse + 1) % 3
		var c: int = (achse + 2) % 3
		for seite: int in [-1, 1]:
			var ring: Array[Vector3] = []
			for paar: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]:
				var k := Vector3i.ZERO
				k[achse] = seite
				k[b] = paar.x
				k[c] = paar.y
				ring.append(ecken[k][achse])
			var aussen := Vector3.ZERO
			aussen[achse] = seite
			var ton: float = rng.randf()
			bau.viereck(lage * ring[0], lage * ring[1], lage * ring[2], lage * ring[3], lage.basis * aussen, Color(1.0, 0.0, ton, 0.0))
		# Kanten entlang dieser Achse.
		for u: int in [-1, 1]:
			for w: int in [-1, 1]:
				var k0 := Vector3i.ZERO
				k0[achse] = -1
				k0[b] = u
				k0[c] = w
				var k1: Vector3i = k0
				k1[achse] = 1
				var kante := Vector3.ZERO
				kante[b] = u
				kante[c] = w
				bau.viereck(lage * (ecken[k0][b] as Vector3), lage * (ecken[k0][c] as Vector3), lage * (ecken[k1][c] as Vector3), lage * (ecken[k1][b] as Vector3),
						lage.basis * kante, Color(1.0, 1.0, rng.randf(), 0.0))
	for k: Vector3i in ecken:
		bau.dreieck(lage * (ecken[k][0] as Vector3), lage * (ecken[k][1] as Vector3), lage * (ecken[k][2] as Vector3), lage.basis * Vector3(k), Color(1.0, 1.0, rng.randf(), 0.0))


## Kantiger Brocken aus einem verformten Zwanzigflächner, Radius 0,5.
static func _fels(stufen: int, unruhe: float, streckung: Vector3, saat: int) -> ArrayMesh:
	var rauschen := FastNoiseLite.new()
	rauschen.seed = saat
	rauschen.frequency = 0.9
	rauschen.fractal_octaves = 2
	var g: float = (1.0 + sqrt(5.0)) * 0.5
	var ecken: Array[Vector3] = [Vector3(-1, g, 0), Vector3(1, g, 0), Vector3(-1, -g, 0), Vector3(1, -g, 0), Vector3(0, -1, g), Vector3(0, 1, g),
			Vector3(0, -1, -g), Vector3(0, 1, -g), Vector3(g, 0, -1), Vector3(g, 0, 1), Vector3(-g, 0, -1), Vector3(-g, 0, 1)]
	var flaechen: Array[Vector3i] = [Vector3i(0, 11, 5), Vector3i(0, 5, 1), Vector3i(0, 1, 7), Vector3i(0, 7, 10), Vector3i(0, 10, 11), Vector3i(1, 5, 9),
			Vector3i(5, 11, 4), Vector3i(11, 10, 2), Vector3i(10, 7, 6), Vector3i(7, 1, 8), Vector3i(3, 9, 4), Vector3i(3, 4, 2), Vector3i(3, 2, 6),
			Vector3i(3, 6, 8), Vector3i(3, 8, 9), Vector3i(4, 9, 5), Vector3i(2, 4, 11), Vector3i(6, 2, 10), Vector3i(8, 6, 7), Vector3i(9, 8, 1)]
	var dreiecke: Array[PackedVector3Array] = []
	for f: Vector3i in flaechen:
		dreiecke.append(PackedVector3Array([ecken[f.x].normalized(), ecken[f.y].normalized(), ecken[f.z].normalized()]))
	for stufe: int in stufen:
		var feiner: Array[PackedVector3Array] = []
		for d: PackedVector3Array in dreiecke:
			var ab: Vector3 = (d[0] + d[1]).normalized()
			var bc: Vector3 = (d[1] + d[2]).normalized()
			var ca: Vector3 = (d[2] + d[0]).normalized()
			feiner.append_array([PackedVector3Array([d[0], ab, ca]), PackedVector3Array([ab, d[1], bc]), PackedVector3Array([ca, bc, d[2]]), PackedVector3Array([ab, bc, ca])])
		dreiecke = feiner
	var bau := Netzbau.new()
	for d: PackedVector3Array in dreiecke:
		var ort: Array[Vector3] = []
		for v: Vector3 in d:
			ort.append(v * 0.5 * (1.0 + unruhe * rauschen.get_noise_3dv(v * 1.6)) * streckung)
		var mitte: Vector3 = (ort[0] + ort[1] + ort[2]) / 3.0
		var frei: float = clampf(rauschen.get_noise_3dv(d[0] * 1.6) * 1.4 + 0.1, 0.0, 0.8)
		bau.dreieck(ort[0], ort[1], ort[2], mitte, Color(1.0, frei, absf(rauschen.get_noise_3dv(mitte * 9.0)), 0.0))
	return bau.fertig()


## Felsnadel, 1 m hoch, der Fuß misst 0,5 m im Radius.
static func _zacke(saat: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var profil: Array[Vector2] = [Vector2(0.5, 0.0), Vector2(0.4, 0.2), Vector2(0.31, 0.42), Vector2(0.2, 0.66), Vector2(0.11, 0.86), Vector2(0.0, 1.0)]
	return _prisma(profil, 7, 0.085, saat, false, Vector2(rng.randf_range(-0.16, 0.16), rng.randf_range(-0.16, 0.16)))


## Gestapelte Ringe mit flachen Seiten. `neigung` verschiebt die Spitze, ein
## `deckel` schließt das obere Ende.
static func _prisma(profil: Array[Vector2], seiten: int, unruhe: float, saat: int, eisen: bool = false, neigung: Vector2 = Vector2.ZERO, deckel: bool = true) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var ringe: Array[PackedVector3Array] = []
	for eintrag: Vector2 in profil:
		var ring := PackedVector3Array()
		for i: int in seiten:
			var w: float = TAU * (i + 0.5) / seiten
			var r: float = eintrag.x * (1.0 + (rng.randf_range(-1.0, 1.0) * unruhe / maxf(eintrag.x, 0.05) if eintrag.x > 0.0 else 0.0))
			ring.append(Vector3(cos(w) * r + neigung.x * eintrag.y * eintrag.y, eintrag.y, sin(w) * r + neigung.y * eintrag.y * eintrag.y))
		ringe.append(ring)
	var bau := Netzbau.new()
	for j: int in ringe.size() - 1:
		# Kurze, schräge Ringe sind Kanten und zeigen Abrieb.
		var kante: float = 1.0 if absf(profil[j + 1].y - profil[j].y) < 0.08 else 0.0
		for i: int in seiten:
			var k: int = (i + 1) % seiten
			var a: Vector3 = ringe[j][i]
			var c: Vector3 = ringe[j + 1][k]
			# Außen liegt rechts vom Profil: Abwärts laufende Ringe zeigen nach innen.
			var aussen: Vector3 = Vector3(a.x + c.x, 0.0, a.z + c.z).normalized() * (profil[j + 1].y - profil[j].y)
			aussen.y = profil[j].x - profil[j + 1].x
			bau.viereck(a, ringe[j][k], c, ringe[j + 1][i], aussen, Color(1.0, kante, rng.randf(), 0.0))
	if deckel and profil[-1].x > 0.0:
		for i: int in seiten:
			bau.dreieck(Vector3(neigung.x, profil[-1].y, neigung.y), ringe[-1][i], ringe[-1][(i + 1) % seiten], Vector3.UP, Color(1.0, 0.0 if eisen else 0.15, 0.5, 0.0))
	return bau.fertig()


## Schmale Tafeln je Himmelsrichtung. `unten` und `oben` nennen Abstand zur
## Mitte und Höhe. Die Eckfarbe trägt die Lage auf der Tafel (R quer, G hoch).
static func _runen(winkel: Array[float], unten: Vector2, oben: Vector2, halbbreite: float) -> ArrayMesh:
	var bau := Netzbau.new()
	for w: float in winkel:
		var m := Basis(Vector3.UP, w)
		var ecken: Array[Vector3] = [m * Vector3(-halbbreite, unten.y, unten.x), m * Vector3(halbbreite, unten.y, unten.x),
				m * Vector3(halbbreite, oben.y, oben.x), m * Vector3(-halbbreite, oben.y, oben.x)]
		var lage: Array[Color] = [Color(0, 0, 0), Color(1, 0, 0), Color(1, 1, 0), Color(0, 1, 0)]
		for d: Vector3i in [Vector3i(0, 2, 1), Vector3i(0, 3, 2)]:
			for i: int in 3:
				bau.punkte.append(ecken[d[i]])
				bau.normalen.append(m * Vector3.BACK)
				bau.farben.append(lage[d[i]])
	return bau.fertig()


## Mehrere Formen zu einem Netz, etwa das Torgitter.
static func fuege(teile: Array[StringName], lagen: Array[Transform3D]) -> ArrayMesh:
	var bau := Netzbau.new()
	for i: int in teile.size():
		if not _felder.has(teile[i]):
			_felder[teile[i]] = form(teile[i]).surface_get_arrays(0)
		var felder: Array = _felder[teile[i]]
		var ort: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
		var lot: PackedVector3Array = felder[Mesh.ARRAY_NORMAL]
		bau.punkte.append_array(lagen[i] * ort)
		var drehung := Transform3D(lagen[i].basis.inverse().transposed(), Vector3.ZERO)
		for n: Vector3 in lot:
			bau.normalen.append((drehung * n).normalized())
		bau.farben.append_array(felder[Mesh.ARRAY_COLOR] as PackedColorArray)
	return bau.fertig()


## Ein Schädel, 1 m hoch, blickt nach +z. Augen und Nase sind schwarz.
static func _schaedel() -> ArrayMesh:
	var felder: Array = []
	felder.resize(Mesh.ARRAY_MAX)
	var ort := PackedVector3Array()
	var lot := PackedVector3Array()
	var farben := PackedColorArray()
	var hohl := Color(0.02, 0.0, 0.0, 0.0)
	var teile: Array = [
		[_fels(1, 0.10, Vector3(0.80, 0.74, 0.96), 161), Vector3(0.0, 0.62, 0.0), Vector3.ONE, Color.WHITE],
		[_quader(Vector3.ONE, 0.12, 0.03, 162), Vector3(0.0, 0.24, 0.20), Vector3(0.44, 0.36, 0.42), Color.WHITE],
		[_fels(0, 0.0, Vector3.ONE, 163), Vector3(-0.18, 0.54, 0.38), Vector3(0.25, 0.25, 0.2), hohl],
		[_fels(0, 0.0, Vector3.ONE, 163), Vector3(0.18, 0.54, 0.38), Vector3(0.25, 0.25, 0.2), hohl],
		[_fels(0, 0.0, Vector3.ONE, 163), Vector3(0.0, 0.37, 0.40), Vector3(0.11, 0.17, 0.12), hohl]]
	for teil: Array in teile:
		var netz: Array = (teil[0] as ArrayMesh).surface_get_arrays(0)
		var lage := Transform3D(Basis.from_scale(teil[2] as Vector3), teil[1] as Vector3)
		var normal: Basis = lage.basis.inverse().transposed()
		ort.append_array(lage * (netz[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		for n: Vector3 in netz[Mesh.ARRAY_NORMAL] as PackedVector3Array:
			lot.append((normal * n).normalized())
		for f: Color in netz[Mesh.ARRAY_COLOR] as PackedColorArray:
			farben.append(f * (teil[3] as Color))
	felder[Mesh.ARRAY_VERTEX] = ort
	felder[Mesh.ARRAY_NORMAL] = lot
	felder[Mesh.ARRAY_COLOR] = farben
	var fertig := ArrayMesh.new()
	fertig.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
	return fertig


## Oberes Ende einer abgebrochenen Säule, 1 m breit. Die Bruchfläche fällt in
## Stufen zu einer Seite ab: Schollen aus Kern und Rand stehen verschieden hoch.
static func _bruch(saat: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var bau := Netzbau.new()
	var seiten: int = 10
	# Ecken je Ring: Mitte, Kern, Rand. Der Kern ist kantig verzogen.
	var kern := PackedVector2Array()
	var rand := PackedVector2Array()
	for i: int in seiten:
		var w: float = TAU * (i + 0.5) / seiten
		rand.append(Vector2(cos(w), sin(w)) * 0.5)
		kern.append(Vector2(cos(w + rng.randf_range(-0.22, 0.22)), sin(w + rng.randf_range(-0.22, 0.22))) * rng.randf_range(0.17, 0.34))
	# Zwei bis drei benachbarte Felder bilden je eine Scholle.
	var aussen := PackedFloat32Array()
	var innen := PackedFloat32Array()
	var hoehe: float = 0.0
	var tiefe: float = 0.0
	for i: int in seiten:
		if i % 5 in [0, 2, 3]:
			hoehe = 0.40 + 0.34 * sin(TAU * i / seiten + 0.5) + rng.randf_range(-0.10, 0.10)
			tiefe = maxf(0.05, hoehe + rng.randf_range(-0.26, 0.04))
		aussen.append(hoehe)
		innen.append(tiefe)
	for i: int in seiten:
		var k: int = (i + 1) % seiten
		var v: int = (i + seiten - 1) % seiten
		var h: float = aussen[i]
		var t: float = innen[i]
		var kipp: float = rng.randf_range(-0.05, 0.05)
		var a := Vector3(rand[i].x, h, rand[i].y)
		var b := Vector3(rand[k].x, h + kipp, rand[k].y)
		var c := Vector3(kern[k].x, h + 0.05, kern[k].y)
		var d := Vector3(kern[i].x, h + 0.03, kern[i].y)
		var hell := Color(1.0, 0.75, rng.randf(), 0.0)
		var seite := Color(0.9, 0.15, rng.randf(), 0.0)
		var hinaus := Vector3(rand[i].x + rand[k].x, 0.0, rand[i].y + rand[k].y)
		bau.viereck(Vector3(a.x, 0.0, a.z), Vector3(b.x, 0.0, b.z), b, a, hinaus, seite)
		bau.viereck(a, b, c, d, Vector3.UP, hell)
		bau.dreieck(Vector3(0.0, t, 0.0), Vector3(d.x, t, d.z), Vector3(c.x, t, c.z), Vector3.UP, hell)
		# Stufe vom Rand hinab in den Kern.
		bau.viereck(Vector3(d.x, t, d.z), Vector3(c.x, t, c.z), c, d, -hinaus, seite)
		# Stufen zu den Nachbarfeldern, beidseitig sichtbar je nach Höhe.
		var quer := Vector3(-rand[i].y, 0.0, rand[i].x)
		if not is_equal_approx(aussen[v], h):
			var unten: float = minf(aussen[v], h) - 0.06
			bau.viereck(Vector3(a.x, unten, a.z), Vector3(d.x, unten, d.z), Vector3(d.x, maxf(aussen[v], h) + 0.03, d.z), Vector3(a.x, maxf(aussen[v], h), a.z), -quer if h > aussen[v] else quer, seite)
		if not is_equal_approx(innen[v], t):
			bau.viereck(Vector3(0.0, minf(innen[v], t), 0.0), Vector3(d.x, minf(innen[v], t), d.z), Vector3(d.x, maxf(innen[v], t), d.z), Vector3(0.0, maxf(innen[v], t), 0.0), -quer if t > innen[v] else quer, seite)
	return bau.fertig()


## Kettenglied entlang x: ein gestreckter Ring, flach in der Ebene x/z.
static func _glied(laenge: float, halbbreite: float, dicke: float, teile: int, ecken: int) -> ArrayMesh:
	var gerade: float = laenge * 0.5 - halbbreite
	var bahn: Array[Vector3] = []
	var nach_aussen: Array[Vector3] = []
	for i: int in teile:
		var w: float = TAU * (i + 0.5) / teile
		var r := Vector3(cos(w), 0.0, sin(w))
		nach_aussen.append(r)
		bahn.append(r * halbbreite + Vector3(signf(r.x) * gerade, 0.0, 0.0))
	var bau := Netzbau.new()
	for i: int in teile:
		var k: int = (i + 1) % teile
		for j: int in ecken:
			var p: Array[Vector3] = []
			var mitte := Vector3.ZERO
			for paar: Vector2i in [Vector2i(i, j), Vector2i(k, j), Vector2i(k, j + 1), Vector2i(i, j + 1)]:
				var w: float = TAU * paar.y / ecken
				var arm: Vector3 = nach_aussen[paar.x] * cos(w) * dicke + Vector3.UP * sin(w) * dicke
				p.append(bahn[paar.x] + arm)
				mitte += arm
			bau.viereck(p[0], p[1], p[2], p[3], mitte, Color(1.0, 0.35, float(j) / ecken, 0.0))
	return bau.fertig()
