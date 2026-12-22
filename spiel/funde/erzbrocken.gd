class_name Erzbrocken
extends RefCounted
## Ein Erzbrocken aus kantigem Fels. Er ist aus Teilstücken zusammengesetzt,
## die an Metalladern aneinanderstoßen, und zerbricht genau dort.

const FELS := Color(0.075, 0.068, 0.082)
const SILBER := Color(0.42, 0.47, 0.58)
const GOLD := Color(0.95, 0.55, 0.14)
## Unterseite des Brockens unter seiner Mitte
const SOHLE: float = 0.3


class Stueck:
	var netz: ArrayMesh
	## Lage des Stücks im ganzen Brocken
	var mitte: Vector3
	## Metallspitzen im ganzen Brocken, auf ihnen sitzt der Glanz
	var spitzen := PackedVector3Array()


static var _brocken: Dictionary[int, Array] = {}
static var _ganz: Dictionary[int, ArrayMesh] = {}
static var _schollen: ArrayMesh


## Die Teilstücke eines Brockens.
static func stuecke(zahl: int) -> Array[Stueck]:
	if not _brocken.has(zahl):
		_brocken[zahl] = _spalte(zahl, null)
	var liste: Array[Stueck] = []
	liste.assign(_brocken[zahl])
	return liste


## Derselbe Brocken in einem Netz.
static func ganz(zahl: int) -> ArrayMesh:
	if not _ganz.has(zahl):
		var n := Fundnetz.new()
		_spalte(zahl, n)
		_ganz[zahl] = n.fertig()
	return _ganz[zahl]


static func stoff() -> ShaderMaterial:
	var fels := Fundmodelle.material(Color(0.2, 0.21, 0.27), Color(0.03, 0.028, 0.038), 0.007)
	fels.set_shader_parameter(&"hoechstens", 0.85)
	return fels


static func _spalte(zahl: int, sammel: Fundnetz) -> Array[Stueck]:
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 811 + zahl
	var aussen: Array[Plane] = [Plane(Vector3.DOWN, SOHLE)]
	for i: int in 15:
		var w: float = TAU * i * 0.382 + zufall.randf_range(-0.25, 0.25)
		var hoch: float = lerpf(0.96, -0.5, i / 14.0)
		var r: float = sqrt(1.0 - hoch * hoch)
		aussen.append(Plane(Vector3(sin(w) * r, hoch, cos(w) * r).normalized(), zufall.randf_range(0.29, 0.47)))
	# Die Kerne liegen ungleich im Fels, nicht im Kreis.
	var kerne := PackedVector3Array()
	var dreh: float = zufall.randf() * TAU
	for i: int in zahl:
		var w: float = dreh + TAU * i / zahl + zufall.randf_range(-0.35, 0.35)
		var weit: float = zufall.randf_range(0.14, 0.27)
		kerne.append(Vector3(sin(w) * weit, zufall.randf_range(-0.1, 0.16), cos(w) * weit))
	var liste: Array[Stueck] = []
	for i: int in zahl:
		var innen: Array[Plane] = []
		for j: int in zahl:
			if j != i:
				var senk: Vector3 = (kerne[j] - kerne[i]).normalized()
				innen.append(Plane(senk, senk.dot((kerne[i] + kerne[j]) * 0.5)))
		var stueck := Stueck.new()
		stueck.mitte = kerne[i]
		var n: Fundnetz = sammel if sammel != null else Fundnetz.new()
		n.weich = 0.999
		n.lage = Transform3D.IDENTITY if sammel != null else Transform3D(Basis.IDENTITY, -kerne[i])
		_baue(n, aussen, innen, zufall, stueck)
		if sammel == null:
			stueck.netz = n.fertig()
		liste.append(stueck)
	return liste


static func _baue(n: Fundnetz, aussen: Array[Plane], innen: Array[Plane], zufall: RandomNumberGenerator, stueck: Stueck) -> void:
	var alle: Array[Plane] = aussen + innen
	var lage: Transform3D = n.lage
	var drusen: int = 0
	for nr: int in alle.size():
		var e: Plane = alle[nr]
		var quer: Vector3 = e.normal.cross(Vector3.UP if absf(e.normal.y) < 0.9 else Vector3.RIGHT).normalized() * 2.0
		var laengs: Vector3 = e.normal.cross(quer)
		var fuss: Vector3 = e.normal * e.d
		var flaeche := PackedVector3Array([fuss - quer - laengs, fuss + quer - laengs, fuss + quer + laengs, fuss - quer + laengs])
		for m: int in alle.size():
			if m != nr and not flaeche.is_empty():
				flaeche = Geometry3D.clip_polygon(flaeche, alle[m])
		if flaeche.size() < 3:
			continue
		var mitte := Vector3.ZERO
		for p: Vector3 in flaeche:
			mitte += p / flaeche.size()
		if nr >= aussen.size():
			_bruch(n, flaeche, mitte, e.normal, zufall)
			continue
		_fels(n, flaeche, mitte, e.normal, innen, zufall)
		# Drusen wachsen, wo eine Ader nach oben austritt.
		if e.normal.y < 0.1 or drusen >= 2:
			continue
		for p: Vector3 in flaeche:
			if _an(p, innen) and drusen < 2 and zufall.randf() < 0.7:
				var ort: Vector3 = p.lerp(mitte, 0.3)
				_druse(n, ort, (e.normal + ort.normalized() * 0.7).normalized(), zufall.randf() < 0.42, zufall, stueck)
				n.lage = lage
				drusen += 1


static func _an(p: Vector3, ebenen: Array[Plane]) -> bool:
	for e: Plane in ebenen:
		if absf(e.distance_to(p)) < 0.002:
			return true
	return false


static func _dreieck(n: Fundnetz, a: Vector3, b: Vector3, c: Vector3, senk: Vector3) -> void:
	if (c - a).cross(b - a).dot(senk) < 0.0:
		n.dreieck(a, c, b)
	else:
		n.dreieck(a, b, c)


## Eine Außenfläche: gebrochener Fels, an den Nahtkanten liegt eine Ader frei.
static func _fels(n: Fundnetz, flaeche: PackedVector3Array, mitte: Vector3, senk: Vector3, innen: Array[Plane], zufall: RandomNumberGenerator) -> void:
	var saum := PackedVector3Array()
	for p: Vector3 in flaeche:
		saum.append(p.move_toward(mitte, zufall.randf_range(0.03, 0.095)) if _an(p, innen) else p)
	var gipfel: Vector3 = mitte + senk * zufall.randf_range(-0.012, 0.03)
	var ton: float = zufall.randf_range(0.5, 1.7)
	for i: int in flaeche.size():
		var j: int = (i + 1) % flaeche.size()
		if _an((flaeche[i] + flaeche[j]) * 0.5, innen):
			var gold: bool = zufall.randf() < 0.45
			n.stoff((GOLD if gold else SILBER) * zufall.randf_range(0.7, 1.0), 1.0, 0.24)
			_dreieck(n, flaeche[i], flaeche[j], saum[j], senk)
			_dreieck(n, flaeche[i], saum[j], saum[i], senk)
		# Hier und da liegt ein Nest frei.
		if zufall.randf() < 0.2:
			n.stoff((GOLD if zufall.randf() < 0.5 else SILBER) * zufall.randf_range(0.6, 0.95), 1.0, 0.26)
		else:
			n.stoff(FELS * ton * zufall.randf_range(0.75, 1.3), 0.1, 0.7)
		_dreieck(n, saum[i], saum[j], gipfel, senk)


## Eine Bruchfläche im Inneren: zerklüfteter Fels, durch den eine Metallader läuft.
static func _bruch(n: Fundnetz, flaeche: PackedVector3Array, mitte: Vector3, senk: Vector3, zufall: RandomNumberGenerator) -> void:
	var quer: Vector3 = (flaeche[1] - flaeche[0]).normalized()
	var laengs: Vector3 = senk.cross(quer)
	var rand := PackedVector2Array()
	for p: Vector3 in flaeche:
		rand.append(Vector2((p - mitte).dot(quer), (p - mitte).dot(laengs)))
	var punkte := rand.duplicate()
	var tiefen := PackedFloat32Array()
	tiefen.resize(rand.size())
	for x: int in range(-4, 5):
		for y: int in range(-4, 5):
			var p := Vector2(x + 0.5 * (y & 1) + zufall.randf_range(-0.32, 0.32), y * 0.87 + zufall.randf_range(-0.32, 0.32)) * 0.115
			var frei: bool = Geometry2D.is_point_in_polygon(p, rand)
			for k: int in rand.size():
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, rand[k], rand[(k + 1) % rand.size()])) < 0.035:
					frei = false
			if frei:
				punkte.append(p)
				tiefen.append(zufall.randf_range(-0.055, 0.005))
	var richtung := Vector2.from_angle(zufall.randf() * TAU)
	var gold: bool = zufall.randf() < 0.5
	var dreiecke: PackedInt32Array = Geometry2D.triangulate_delaunay(punkte)
	for i: int in range(0, dreiecke.size(), 3):
		var ecken := PackedVector3Array()
		var ort := Vector2.ZERO
		for k: int in 3:
			var p: Vector2 = punkte[dreiecke[i + k]]
			ort += p / 3.0
			ecken.append(mitte + quer * p.x + laengs * p.y + senk * tiefen[dreiecke[i + k]])
		var ader: float = absf(ort.cross(richtung) + 0.045 * sin(ort.dot(richtung) * 16.0))
		if ader < 0.062:
			n.stoff((GOLD if gold else SILBER) * zufall.randf_range(0.55, 1.05), 1.0, 0.22)
		elif ader < 0.15 and zufall.randf() < 0.25:
			n.stoff((SILBER if gold else GOLD) * zufall.randf_range(0.45, 0.8), 1.0, 0.28)
		else:
			n.stoff(FELS * zufall.randf_range(0.55, 1.5), 0.1, 0.7)
		_dreieck(n, ecken[0], ecken[1], ecken[2], senk)


## Gediegenes Metall: wenige kantige Säulen aus einem gemeinsamen Fuß.
static func _druse(n: Fundnetz, ort: Vector3, achse: Vector3, gold: bool, zufall: RandomNumberGenerator, stueck: Stueck) -> void:
	var lage: Transform3D = n.lage
	var dreh := Basis(Quaternion(Vector3.UP, achse)) * Basis(Vector3.UP, zufall.randf() * TAU)
	for j: int in 4:
		var gross: bool = j == 0
		var w: float = TAU * j / 3.0
		var schraeg := Vector3.ZERO if gross else Vector3(cos(w), 0, -sin(w)) * zufall.randf_range(0.4, 0.75)
		var hoch: float = zufall.randf_range(0.24, 0.32) if gross else zufall.randf_range(0.11, 0.2)
		var dick: float = 0.055 if gross else 0.036
		n.stoff((GOLD if gold else SILBER) * zufall.randf_range(0.75, 1.0), 1.0, 0.18)
		n.lage = lage * Transform3D(dreh * Basis.from_euler(schraeg), ort - achse * 0.05)
		n.drehkoerper(PackedVector2Array([Vector2(dick * 0.8, 0.0), Vector2(dick, hoch * 0.7), Vector2(0.0, hoch)]), 5, 1.0, 0.75)
		if gross:
			stueck.spitzen.append(ort + achse * hoch * 0.8)


## Aufgeworfene Bodenplatten rings um den Ausbruch.
static func schollen() -> ArrayMesh:
	if _schollen != null:
		return _schollen
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 97
	var n := Fundnetz.new()
	n.weich = 0.999
	var w: float = 0.0
	while w < TAU - 0.3:
		var breit: float = minf(zufall.randf_range(0.45, 0.95), TAU - w)
		var von: float = zufall.randf_range(0.36, 0.46)
		var bis: float = von + zufall.randf_range(0.16, 0.42)
		var hoch: float = zufall.randf_range(0.05, 0.17)
		var oben := PackedVector3Array()
		for p: Vector3 in [Vector3(w + 0.05, von, hoch), Vector3(w + breit - 0.06, von * zufall.randf_range(0.9, 1.1), hoch * zufall.randf_range(0.5, 1.1)),
				Vector3(w + breit * 0.9, bis, 0.0), Vector3(w + breit * 0.4, bis * 1.12, -0.01), Vector3(w + breit * 0.12, bis * 0.94, 0.0)]:
			oben.append(Vector3(sin(p.x) * p.y, p.z, cos(p.x) * p.y))
		var mitte := Vector3.ZERO
		for p: Vector3 in oben:
			mitte += p / oben.size()
		var ton: float = zufall.randf_range(0.75, 1.25)
		for i: int in oben.size():
			var a: Vector3 = oben[i]
			var b: Vector3 = oben[(i + 1) % oben.size()]
			n.stoff(Color(0.05, 0.056, 0.076) * ton, 0.0, 0.9)
			_dreieck(n, a, b, mitte + Vector3(0, 0.012, 0), Vector3.UP)
			n.stoff(Color(0.02, 0.02, 0.028) * ton, 0.0, 0.9)
			var weg: Vector3 = ((a + b) * 0.5 - mitte)
			_dreieck(n, a, b, b - Vector3(0, 0.14, 0), weg)
			_dreieck(n, a, b - Vector3(0, 0.14, 0), a - Vector3(0, 0.14, 0), weg)
		w += breit
	_schollen = n.fertig()
	return _schollen
