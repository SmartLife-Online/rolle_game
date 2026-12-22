class_name Fundnetz
extends RefCounted
## Baut die Netze der Fundstücke aus wenigen Grundkörpern. Jede Fläche trägt
## Farbe, Metall, Rauheit und Leuchten selbst, ein Fund braucht so nur ein
## Netz und ein Material (fundstoff.gdshader). Flache Winkel werden weich,
## Kanten bleiben hart.

const WEICH: float = 0.76

var lage := Transform3D.IDENTITY
## Bis zu diesem Kosinus zwischen zwei Flächen bleibt die Kante weich.
var weich: float = WEICH
var _orte := PackedVector3Array()
var _farben := PackedColorArray()
var _stoffe := PackedVector2Array()
var _farbe := Color.WHITE
var _stoff := Vector2(1.0, 0.3)


## Der Stoff aller folgenden Flächen. Leuchten von 0 bis 1.
func stoff(farbe: Color, metall: float, rau: float, leuchten: float = 0.0) -> Fundnetz:
	_farbe = Color(farbe.r, farbe.g, farbe.b, leuchten)
	_stoff = Vector2(metall, rau)
	return self


func dreieck(a: Vector3, b: Vector3, c: Vector3) -> void:
	if lage.basis.determinant() < 0.0:
		var tausch: Vector3 = b
		b = c
		c = tausch
	for p: Vector3 in [a, b, c]:
		_orte.append(lage * p)
		_farben.append(_farbe)
		_stoffe.append(_stoff)


func viereck(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	dreieck(a, b, c)
	dreieck(a, c, d)


## Verbindet aufeinanderfolgende Ringe gleicher Punktzahl.
func huelle(ringe: Array[PackedVector3Array], geschlossen: bool = true) -> void:
	for i: int in ringe.size() - 1:
		var unten: PackedVector3Array = ringe[i]
		var oben: PackedVector3Array = ringe[i + 1]
		for j: int in unten.size() if geschlossen else unten.size() - 1:
			var k: int = (j + 1) % unten.size()
			viereck(unten[j], oben[j], oben[k], unten[k])


## Dreht das Profil aus Radius und Höhe um die y-Achse.
func drehkoerper(profil: PackedVector2Array, seiten: int = 20, breite: float = 1.0, tiefe: float = 1.0) -> void:
	var ringe: Array[PackedVector3Array] = []
	for p: Vector2 in profil:
		var ring := PackedVector3Array()
		for j: int in seiten:
			var w: float = TAU * j / seiten
			ring.append(Vector3(sin(w) * p.x * breite, p.y, cos(w) * p.x * tiefe))
		ringe.append(ring)
	huelle(ringe)


## Eine Platte in der xy-Ebene mit gefasten Kanten. Der Umriss läuft gegen den
## Uhrzeigersinn um `mitte`, von der aus jeder Punkt sichtbar sein muss.
func platte(umriss: PackedVector2Array, dicke: float, fase: float, mitte: Vector2 = Vector2.ZERO) -> void:
	var ringe: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for p: Vector2 in umriss:
		var innen: Vector2 = p.move_toward(mitte, minf(fase, p.distance_to(mitte) * 0.8))
		ringe[0].append(Vector3(innen.x, innen.y, -dicke * 0.5))
		ringe[1].append(Vector3(p.x, p.y, -dicke * 0.16))
		ringe[2].append(Vector3(p.x, p.y, dicke * 0.16))
		ringe[3].append(Vector3(innen.x, innen.y, dicke * 0.5))
	huelle(ringe)
	var vorn := Vector3(mitte.x, mitte.y, dicke * 0.62)
	var hinten := Vector3(mitte.x, mitte.y, -dicke * 0.62)
	for i: int in umriss.size():
		var j: int = (i + 1) % umriss.size()
		dreieck(vorn, ringe[3][j], ringe[3][i])
		dreieck(hinten, ringe[0][i], ringe[0][j])


## Eine zweischneidige Klinge nach oben. Je Punkt Höhe, halbe Breite, halbe Dicke.
func klinge(schnitte: PackedVector3Array) -> void:
	var ringe: Array[PackedVector3Array] = []
	for s: Vector3 in schnitte:
		ringe.append(PackedVector3Array([Vector3(s.y, s.x, 0), Vector3(s.y * 0.28, s.x, -s.z), Vector3(-s.y * 0.28, s.x, -s.z),
				Vector3(-s.y, s.x, 0), Vector3(-s.y * 0.28, s.x, s.z), Vector3(s.y * 0.28, s.x, s.z)]))
	huelle(ringe)


## Ein Rohr entlang der Punkte. `anfang` und `ende` sind die Radien.
func rohr(punkte: PackedVector3Array, anfang: float, ende: float, seiten: int = 8, geschlossen: bool = false) -> void:
	var ringe: Array[PackedVector3Array] = []
	var quer := Vector3.ZERO
	for i: int in punkte.size():
		var davor: Vector3 = punkte[posmod(i - 1, punkte.size()) if geschlossen else maxi(i - 1, 0)]
		var danach: Vector3 = punkte[(i + 1) % punkte.size() if geschlossen else mini(i + 1, punkte.size() - 1)]
		var achse: Vector3 = (danach - davor).normalized()
		if quer.is_zero_approx():
			quer = achse.cross(Vector3.UP if absf(achse.y) < 0.9 else Vector3.RIGHT)
		quer = quer.slide(achse).normalized()
		var hoch: Vector3 = achse.cross(quer)
		var r: float = lerpf(anfang, ende, float(i) / maxi(1, punkte.size() - 1))
		var ring := PackedVector3Array()
		for j: int in seiten:
			var w: float = TAU * j / seiten
			ring.append(punkte[i] + (quer * cos(w) + hoch * sin(w)) * r)
		ringe.append(ring)
	if geschlossen:
		ringe.append(ringe[0])
	huelle(ringe)


## Ein geschliffener Stein: Tafel vorn, Spitze hinten.
func edelstein(ort: Vector3, radius: Vector2, dicke: float, ecken: int = 8) -> void:
	var ringe: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for j: int in ecken:
		var w: float = TAU * (j + 0.5) / ecken
		var r := Vector3(sin(w) * radius.x, cos(w) * radius.y, 0)
		ringe[0].append(ort + r * 0.55 + Vector3(0, 0, dicke))
		ringe[1].append(ort + r + Vector3(0, 0, dicke * 0.25))
		ringe[2].append(ort + r * 0.2 - Vector3(0, 0, dicke))
	huelle(ringe)
	for j: int in ecken:
		dreieck(ort + Vector3(0, 0, dicke), ringe[0][j], ringe[0][(j + 1) % ecken])


## Ein Dorn mit `seiten` Flächen von `fuss` bis `spitze`.
func dorn(fuss: Vector3, spitze: Vector3, radius: float, seiten: int = 5, stumpf: float = 0.0) -> void:
	rohr(PackedVector3Array([fuss, fuss.lerp(spitze, 0.55), spitze]), radius, stumpf, seiten)


func fertig() -> ArrayMesh:
	var flaechen: int = floori(_orte.size() / 3.0)
	var senkrechte := PackedVector3Array()
	var ecken: Dictionary[Vector3i, PackedInt32Array] = {}
	for f: int in flaechen:
		var n: Vector3 = (_orte[f * 3 + 2] - _orte[f * 3]).cross(_orte[f * 3 + 1] - _orte[f * 3])
		senkrechte.append(n)
		for i: int in 3:
			var schluessel := Vector3i((_orte[f * 3 + i] * 2000.0).round())
			if not ecken.has(schluessel):
				ecken[schluessel] = PackedInt32Array()
			ecken[schluessel].append(f)
	var normalen := PackedVector3Array()
	var rand := PackedFloat32Array()
	for i: int in _orte.size():
		var eigen: Vector3 = senkrechte[floori(i / 3.0)].normalized()
		var glatt := Vector3.ZERO
		var alle := Vector3.ZERO
		for f: int in ecken[Vector3i((_orte[i] * 2000.0).round())]:
			alle += senkrechte[f].normalized()
			# Steine behalten jede Schlifffläche.
			if senkrechte[f].normalized().dot(eigen) > (0.999 if _farben[i].a > 0.0 else weich):
				glatt += senkrechte[f]
		normalen.append(glatt.normalized() if glatt.length_squared() > 1e-12 else Vector3.UP)
		alle = alle.normalized()
		# Leuchtende Steine stehen in ihrer Fassung und tragen keinen Umriss.
		if _farben[i].a > 0.0:
			alle = Vector3.ZERO
		rand.append_array(PackedFloat32Array([alle.x, alle.y, alle.z]))
	var daten: Array = []
	daten.resize(Mesh.ARRAY_MAX)
	daten[Mesh.ARRAY_VERTEX] = _orte
	daten[Mesh.ARRAY_NORMAL] = normalen
	daten[Mesh.ARRAY_COLOR] = _farben
	daten[Mesh.ARRAY_TEX_UV] = _stoffe
	daten[Mesh.ARRAY_CUSTOM0] = rand
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, daten, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return netz
