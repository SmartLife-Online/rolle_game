class_name Fundmodelle
extends RefCounted
## Die Gestalt der Funde. Jeder Platz hat eine eigene Silhouette, jede
## Seltenheit eine eigene Bauform: schlicht, gefasst, gekrönt.

## Farbe je Rang. Sie ergänzt Form und Rangsteine, sie ersetzt sie nicht.
const RANGFARBEN: Array[Color] = [Color(0.78, 0.8, 0.86), Color(0.3, 1.0, 0.42), Color(1.0, 0.72, 0.22)]
const RAENGE: Dictionary[String, int] = {"gewoehnlich": 0, "selten": 1, "aussergewoehnlich": 2}

const EISEN := Color(0.4, 0.42, 0.47)
const STAHL := Color(0.55, 0.61, 0.7)
const PLATIN := Color(0.8, 0.84, 0.95)
const GOLD := Color(1.0, 0.7, 0.26)
const LEDER := Color(0.3, 0.17, 0.1)
const DUNKEL := Color(0.035, 0.03, 0.04)

static var _netze: Dictionary[String, ArrayMesh] = {}


static func gegenstand(platz: String, rang: int) -> ArrayMesh:
	var name: String = platz + str(rang)
	if not _netze.has(name):
		var n := Fundnetz.new()
		match platz:
			"waffe": _waffe(n, rang)
			"ruestung": _ruestung(n, rang)
			"helm": _helm(n, rang)
			"amulett": _amulett(n, rang)
			_:
				push_error("Kein Fundmodell für den Platz %s" % platz)
		_netze[name] = n.fertig()
	return _netze[name]


static func material(farbe: Color, rand: Color, randbreite: float = 0.018) -> ShaderMaterial:
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://spiel/funde/fundstoff.gdshader")
	stoff.set_shader_parameter(&"schein", farbe)
	var saum := ShaderMaterial.new()
	saum.shader = preload("res://spiel/funde/fundrand.gdshader")
	saum.set_shader_parameter(&"farbe", rand)
	saum.set_shader_parameter(&"breite", randbreite)
	stoff.next_pass = saum
	return stoff


static func _ort(x: float, y: float, z: float = 0.0, dreh: Vector3 = Vector3.ZERO, gross: Vector3 = Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_euler(dreh) * Basis.from_scale(gross), Vector3(x, y, z))


static func _profil(werte: Array[float]) -> PackedVector2Array:
	var punkte := PackedVector2Array()
	for i: int in range(0, werte.size(), 2):
		punkte.append(Vector2(werte[i], werte[i + 1]))
	return punkte


## Rechte Hälfte des Umrisses von oben nach unten, links gespiegelt ergänzt.
static func _spiegelumriss(werte: Array[float]) -> PackedVector2Array:
	var rechts := _profil(werte)
	var alle := PackedVector2Array()
	for i: int in range(rechts.size() - 1, -1, -1):
		alle.append(rechts[i])
	for p: Vector2 in rechts:
		if p.x > 0.001:
			alle.append(Vector2(-p.x, p.y))
	return alle


# Kurzschwert, geflügelte Klinge, Prunkschwert mit Kronenparier.
static func _waffe(n: Fundnetz, rang: int) -> void:
	n.lage = _ort(0, -0.36)
	match rang:
		0:
			n.stoff(EISEN, 1.0, 0.42)
			n.klinge(PackedVector3Array([Vector3(0, 0.085, 0.03), Vector3(0.72, 0.075, 0.026), Vector3(0.95, 0.0, 0.004)]))
			n.stoff(EISEN.darkened(0.35), 0.9, 0.5)
			n.lage = _ort(0, -0.38)
			n.platte(PackedVector2Array([Vector2(-0.24, -0.04), Vector2(0.24, -0.04), Vector2(0.24, 0.045), Vector2(-0.24, 0.045)]), 0.1, 0.02)
			n.stoff(LEDER, 0.0, 0.85)
			n.lage = _ort(0, -0.66)
			n.drehkoerper(_profil([0.034, 0.0, 0.04, 0.12, 0.034, 0.26]), 10)
			n.stoff(EISEN.darkened(0.2), 0.9, 0.5)
			n.drehkoerper(_profil([0.0, -0.09, 0.06, -0.06, 0.06, -0.01, 0.02, 0.01]), 8)
		1:
			n.stoff(STAHL, 1.0, 0.2)
			n.klinge(PackedVector3Array([Vector3(0, 0.07, 0.034), Vector3(0.2, 0.058, 0.032), Vector3(0.66, 0.115, 0.03),
					Vector3(0.86, 0.09, 0.024), Vector3(1.16, 0.0, 0.003)]))
			n.stoff(RANGFARBEN[1], 0.2, 0.3, 0.75)
			n.klinge(PackedVector3Array([Vector3(0.1, 0.012, 0.045), Vector3(0.66, 0.03, 0.042), Vector3(0.9, 0.0, 0.03)]))
			n.stoff(Color(0.78, 0.76, 0.68), 1.0, 0.24)
			for s: float in [-1.0, 1.0]:
				n.lage = _ort(0, -0.38, 0, Vector3.ZERO, Vector3(s, 1, 1))
				n.platte(PackedVector2Array([Vector2(0.0, -0.055), Vector2(0.17, -0.03), Vector2(0.32, 0.11), Vector2(0.37, 0.26),
						Vector2(0.25, 0.16), Vector2(0.12, 0.07), Vector2(0.0, 0.07)]), 0.09, 0.022, Vector2(0.14, 0.02))
			n.lage = _ort(0, -0.37)
			n.stoff(RANGFARBEN[1], 0.1, 0.15, 0.55)
			n.edelstein(Vector3(0, 0, 0.05), Vector2(0.062, 0.075), 0.045)
			n.edelstein(Vector3(0, 0, -0.05), Vector2(0.062, 0.075), 0.045)
			n.stoff(Color(0.12, 0.2, 0.16), 0.1, 0.7)
			n.lage = _ort(0, -0.72)
			n.drehkoerper(_profil([0.032, 0.0, 0.042, 0.1, 0.03, 0.18, 0.04, 0.3]), 10)
			n.stoff(Color(0.78, 0.76, 0.68), 1.0, 0.24)
			n.lage = _ort(0, -0.79)
			n.rohr(_kreis(0.07, 14), 0.024, 0.024, 7, true)
		2:
			n.lage = _ort(0, -0.42)
			n.stoff(PLATIN, 1.0, 0.16)
			n.klinge(PackedVector3Array([Vector3(0, 0.1, 0.045), Vector3(0.2, 0.14, 0.045), Vector3(0.36, 0.098, 0.043), Vector3(0.5, 0.152, 0.042), Vector3(0.68, 0.112, 0.04),
					Vector3(0.82, 0.172, 0.038), Vector3(0.98, 0.1, 0.034), Vector3(1.1, 0.13, 0.03), Vector3(1.2, 0.075, 0.022), Vector3(1.42, 0.0, 0.003)]))
			n.stoff(GOLD, 1.0, 0.2)
			n.klinge(PackedVector3Array([Vector3(0.05, 0.03, 0.062), Vector3(0.6, 0.026, 0.055), Vector3(1.0, 0.014, 0.044), Vector3(1.16, 0.0, 0.028)]))
			n.stoff(GOLD, 1.0, 0.18)
			for s: float in [-1.0, 1.0]:
				n.lage = _ort(0, -0.44, 0, Vector3.ZERO, Vector3(s, 1, 1))
				n.platte(PackedVector2Array([Vector2(0.0, -0.1), Vector2(0.2, -0.1), Vector2(0.4, 0.02), Vector2(0.52, 0.34),
						Vector2(0.37, 0.18), Vector2(0.32, 0.4), Vector2(0.23, 0.15), Vector2(0.17, 0.27), Vector2(0.09, 0.09), Vector2(0.0, 0.09)]),
						0.12, 0.026, Vector2(0.2, 0.0))
				n.dorn(Vector3(0.2, -0.08, 0), Vector3(0.33, -0.24, 0), 0.04)
			n.lage = _ort(0, -0.44)
			n.stoff(Color(1.0, 0.6, 0.12), 0.1, 0.1, 0.8)
			n.edelstein(Vector3(0, 0, 0.075), Vector2(0.095, 0.12), 0.06)
			n.edelstein(Vector3(0, 0, -0.075), Vector2(0.095, 0.12), 0.06)
			n.stoff(Color(0.2, 0.07, 0.09), 0.1, 0.6)
			n.lage = _ort(0, -0.86)
			n.drehkoerper(_profil([0.036, 0.0, 0.05, 0.08, 0.036, 0.16, 0.05, 0.24, 0.036, 0.34]), 10)
			n.stoff(GOLD, 1.0, 0.18)
			n.lage = _ort(0, -0.9)
			n.drehkoerper(_profil([0.0, -0.16, 0.055, -0.07, 0.085, 0.0, 0.05, 0.05]), 6)


static func _kreis(radius: float, zahl: int, x: float = 1.0, y: float = 1.0) -> PackedVector3Array:
	var punkte := PackedVector3Array()
	for i: int in zahl:
		var w: float = TAU * i / zahl
		punkte.append(Vector3(cos(w) * radius * x, sin(w) * radius * y, 0))
	return punkte


# Brustplatte, Plattenrüstung mit Schultern, Prachtrüstung mit Dornen und Kragen.
static func _ruestung(n: Fundnetz, rang: int) -> void:
	var haupt: Color = [EISEN, Color(0.42, 0.47, 0.56), Color(0.5, 0.54, 0.66)][rang]
	var zier: Color = [LEDER, Color(0.78, 0.76, 0.68), GOLD][rang]
	var rau: float = [0.45, 0.28, 0.2][rang]
	n.stoff(haupt, 1.0, rau)
	n.drehkoerper(_profil([0.3, -0.5, 0.265, -0.34, 0.275, -0.31, 0.27, -0.2, 0.285, -0.17, 0.35, 0.08, 0.385, 0.24, 0.35, 0.36, 0.24, 0.42]), 24, 1.0, 0.66)
	# Brustgrat und Brustplatten
	for s: float in [-1.0, 1.0]:
		n.lage = _ort(0, 0.0, 0.0, Vector3.ZERO, Vector3(s, 1, 1))
		n.lage = n.lage * _ort(0.15, 0.16, 0.215, Vector3(-0.12, 0.42, 0))
		n.platte(PackedVector2Array([Vector2(-0.13, -0.2), Vector2(0.06, -0.21), Vector2(0.155, -0.04), Vector2(0.15, 0.13), Vector2(0.02, 0.17), Vector2(-0.13, 0.12)]), 0.08, 0.05)
	n.lage = Transform3D.IDENTITY
	n.stoff(DUNKEL, 0.0, 1.0)
	n.drehkoerper(_profil([0.0, 0.4, 0.2, 0.425, 0.21, 0.42]), 16, 1.0, 0.66)
	for s: float in [-1.0, 1.0]:
		n.lage = _ort(s * 0.35, 0.2, 0, Vector3(0, 0, -s * PI * 0.5))
		n.drehkoerper(_profil([0.0, 0.03, 0.13, 0.03, 0.14, -0.05]), 14)
	n.lage = Transform3D.IDENTITY
	n.stoff(zier, 0.0 if rang == 0 else 1.0, 0.8 if rang == 0 else 0.2)
	n.drehkoerper(_profil([0.27, -0.33, 0.3, -0.32, 0.3, -0.24, 0.275, -0.23]), 24, 1.0, 0.68)
	if rang == 0:
		for s: float in [-1.0, 1.0]:
			n.lage = Transform3D.IDENTITY
			# Schlichte Schulterkappe, der Riemen liegt an.
			n.stoff(EISEN.darkened(0.12), 1.0, 0.42)
			n.lage = _ort(s * 0.43, 0.27, 0, Vector3(0, 0, -s * 0.62))
			n.drehkoerper(_profil([0.0, 0.13, 0.1, 0.115, 0.175, 0.03, 0.19, -0.06, 0.175, -0.065]), 12, 1.0, 0.95)
			n.stoff(DUNKEL, 0.0, 1.0)
			n.drehkoerper(_profil([0.16, -0.05, 0.178, -0.085, 0.15, -0.1]), 12, 1.0, 0.95)
			n.lage = Transform3D.IDENTITY
			n.stoff(LEDER, 0.0, 0.8)
			n.rohr(PackedVector3Array([Vector3(s * 0.2, 0.12, 0.262), Vector3(s * 0.235, 0.27, 0.225), Vector3(s * 0.25, 0.37, 0.12)]), 0.034, 0.034, 6)
		# Halsausschnitt
		n.stoff(DUNKEL, 0.0, 1.0)
		n.lage = _ort(0, 0.39, 0.19, Vector3(-0.35, 0, 0))
		n.platte(PackedVector2Array([Vector2(-0.16, 0.05), Vector2(-0.12, -0.05), Vector2(0, -0.1), Vector2(0.12, -0.05), Vector2(0.16, 0.05)]), 0.05, 0.01, Vector2(0, -0.01))
		n.stoff(EISEN.darkened(0.2), 1.0, 0.4)
		n.lage = _ort(0, -0.28, 0.2)
		n.platte(PackedVector2Array([Vector2(-0.06, -0.06), Vector2(0.06, -0.06), Vector2(0.06, 0.06), Vector2(-0.06, 0.06)]), 0.05, 0.02)
		return
	# Schulterschalen, je Rang mehr und höher
	for s: float in [-1.0, 1.0]:
		for i: int in 3:
			n.stoff(haupt.darkened([0.0, 0.18, 0.34][i]) if i % 2 == 0 or rang == 1 else zier, 1.0, 0.36)
			n.lage = _ort(s * (0.42 + 0.055 * i), 0.36 - 0.15 * i, 0, Vector3(0, 0, -s * (0.45 + 0.33 * i)))
			var r: float = (0.225 if rang == 1 else 0.25) - 0.022 * i
			# Kantig geschmiedet: Scheitel, Flanke und Rand sind eigene Flächen.
			n.drehkoerper(_profil([0.0, r * 0.6, r * 0.6, r * 0.5, r * 0.94, r * 0.12, r, -0.03, r * 0.93, -0.035]), 9)
			n.stoff(DUNKEL, 0.0, 1.0)
			n.drehkoerper(_profil([r * 0.8, -0.02, r * 0.97, -0.05, r * 0.9, -0.1]), 12)
			n.stoff(zier, 1.0, 0.2)
			n.drehkoerper(_profil([r * 0.96, -0.045, r * 1.05, -0.03, r * 1.02, 0.0, r * 0.95, 0.0]), 16)
	# Schürze aus Platten
	n.stoff(haupt, 1.0, rau)
	for i: int in 5:
		var w: float = (i - 2) * 0.52
		n.lage = _ort(sin(w) * 0.31, -0.55, cos(w) * 0.21, Vector3(0.16, w, 0))
		var laenge: float = 0.2 if rang == 1 else (0.34 - 0.06 * absf(i - 2))
		n.platte(PackedVector2Array([Vector2(-0.08, 0.08), Vector2(-0.085, -laenge * 0.6), Vector2(0, -laenge), Vector2(0.085, -laenge * 0.6), Vector2(0.08, 0.08)]), 0.05, 0.022, Vector2(0, -0.04))
	n.lage = Transform3D.IDENTITY
	n.stoff(zier, 1.0, 0.2)
	if rang == 1:
		n.rohr(PackedVector3Array([Vector3(0, 0.3, 0.27), Vector3(0, 0.1, 0.29), Vector3(0, -0.2, 0.21)]), 0.02, 0.014, 6)
	# Der Stein sitzt in einer dunklen Fassung mit Metallring.
	var stein: Vector2 = Vector2(0.062, 0.084) * (1.0 if rang == 1 else 1.3)
	n.lage = _ort(0, 0.13, 0.315)
	n.stoff(DUNKEL, 0.0, 1.0)
	n.rohr(_kreis(1.0, 12, stein.x + 0.014, stein.y + 0.014), 0.02, 0.02, 5, true)
	n.stoff(zier, 1.0, 0.2)
	n.rohr(_kreis(1.0, 12, stein.x + 0.036, stein.y + 0.036), 0.017, 0.017, 5, true)
	n.stoff(Color(0.16, 0.9, 0.3) if rang == 1 else Color(1.0, 0.5, 0.1), 0.1, 0.12, 0.62)
	n.edelstein(Vector3(0, 0, 0.012), stein, 0.045)
	n.lage = Transform3D.IDENTITY
	if rang == 1:
		return
	# Kragen, Dornen und Strahlen der Prachtrüstung
	n.stoff(GOLD, 1.0, 0.16)
	n.drehkoerper(_profil([0.2, 0.38, 0.27, 0.44, 0.3, 0.58, 0.275, 0.58, 0.23, 0.45]), 18, 1.0, 0.72)
	for s: float in [-1.0, 1.0]:
		for i: int in 3:
			n.dorn(Vector3(s * (0.4 + 0.11 * i), 0.5 - 0.05 * i, 0), Vector3(s * (0.52 + 0.23 * i), 0.92 - 0.16 * i, -0.03), 0.055)
	for i: int in 8:
		var w: float = TAU * (i + 0.5) / 8.0
		n.dorn(Vector3(sin(w) * 0.12, 0.13 + cos(w) * 0.15, 0.32), Vector3(sin(w) * 0.21, 0.13 + cos(w) * 0.25, 0.32), 0.022, 4)


# Nasalhelm, Visierhelm mit Kamm, Hornkrone über einer Gesichtsmaske.
static func _helm(n: Fundnetz, rang: int) -> void:
	match rang:
		0:
			n.stoff(DUNKEL, 0.0, 1.0)
			n.lage = _ort(0, -0.16)
			n.drehkoerper(_profil([0.0, -0.2, 0.24, -0.2, 0.27, 0.12, 0.0, 0.14]), 16, 1.0, 1.08)
			n.stoff(EISEN, 1.0, 0.42)
			n.drehkoerper(_profil([0.315, 0.08, 0.32, 0.18, 0.27, 0.36, 0.16, 0.53, 0.04, 0.63, 0.0, 0.68]), 8, 1.0, 1.1)
			n.stoff(EISEN.darkened(0.3), 1.0, 0.5)
			n.drehkoerper(_profil([0.31, 0.03, 0.35, 0.05, 0.35, 0.15, 0.315, 0.17]), 20, 1.0, 1.1)
			n.lage = _ort(0, -0.16, 0.355)
			n.platte(PackedVector2Array([Vector2(-0.045, 0.14), Vector2(-0.06, -0.2), Vector2(0.06, -0.2), Vector2(0.045, 0.14)]), 0.06, 0.02)
			n.stoff(LEDER, 0.0, 0.85)
			for s: float in [-1.0, 1.0]:
				n.lage = _ort(s * 0.27, -0.28, 0.12, Vector3(0, s * 1.05, 0))
				n.platte(PackedVector2Array([Vector2(-0.12, 0.16), Vector2(-0.1, -0.17), Vector2(0.03, -0.24), Vector2(0.12, 0.16)]), 0.05, 0.02)
		1:
			n.stoff(STAHL.darkened(0.45), 1.0, 0.36)
			n.lage = _ort(0, -0.1)
			n.drehkoerper(_profil([0.21, -0.36, 0.27, -0.3, 0.31, -0.1, 0.325, 0.12, 0.29, 0.32, 0.19, 0.46, 0.0, 0.52]), 22, 1.0, 1.12)
			n.stoff(DUNKEL, 0.0, 1.0)
			n.lage = _ort(0, 0.0, 0.33)
			n.platte(PackedVector2Array([Vector2(-0.21, 0.09), Vector2(-0.2, 0.0), Vector2(-0.05, -0.02), Vector2(-0.04, -0.32), Vector2(0.04, -0.32), Vector2(0.05, -0.02), Vector2(0.2, 0.0), Vector2(0.21, 0.09)]), 0.14, 0.006, Vector2(0, 0.03))
			n.stoff(Color(0.78, 0.76, 0.68), 1.0, 0.22)
			for s: float in [-1.0, 1.0]:
				n.lage = _ort(s * 0.15, -0.2, 0.29, Vector3(0, s * 0.5, 0))
				n.platte(PackedVector2Array([Vector2(-0.1, 0.17), Vector2(-0.09, -0.16), Vector2(0.0, -0.27), Vector2(0.12, -0.1), Vector2(0.13, 0.17)]), 0.09, 0.03)
				n.lage = _ort(s * 0.325, 0.03, 0.0, Vector3(0, 0, -s * PI * 0.5))
				n.drehkoerper(_profil([0.0, 0.06, 0.07, 0.045, 0.1, 0.0]), 10)
				n.lage = _ort(0, 0, 0, Vector3.ZERO, Vector3(s, 1, 1))
				n.platte(PackedVector2Array([Vector2(0.33, 0.0), Vector2(0.52, 0.22), Vector2(0.56, 0.46), Vector2(0.42, 0.3), Vector2(0.33, 0.16)]), 0.05, 0.02, Vector2(0.42, 0.22))
			n.stoff(Color(0.1, 0.42, 0.2), 0.0, 0.7, 0.1)
			n.lage = _ort(0, 0.36, -0.05, Vector3(0, PI * 0.5, 0))
			n.platte(PackedVector2Array([Vector2(-0.36, -0.2), Vector2(-0.2, 0.02), Vector2(0.05, 0.06), Vector2(0.34, -0.1), Vector2(0.44, -0.02), Vector2(0.38, 0.17), Vector2(0.1, 0.33), Vector2(-0.24, 0.25), Vector2(-0.44, 0.02)]), 0.1, 0.04, Vector2(0, 0.17))
			_stein_in_fassung(n, Vector3(0, 0.2, 0.37), Vector2(0.055, 0.075), Color(0.78, 0.76, 0.68), RANGFARBEN[1])
		2:
			n.stoff(PLATIN.darkened(0.4), 1.0, 0.24)
			n.lage = _ort(0, -0.16)
			n.drehkoerper(_profil([0.18, -0.4, 0.28, -0.32, 0.325, -0.1, 0.34, 0.12, 0.3, 0.32, 0.19, 0.45, 0.0, 0.5]), 22, 1.0, 1.12)
			# Goldmaske wie ein Gesicht: zwei geschlossene Wangen, am Nasenrücken
			# gebrochen, Brauen über dunklen Augen, darunter Atemschlitze.
			for s: float in [-1.0, 1.0]:
				var wange: Transform3D = _ort(0, -0.2, 0.43, Vector3.ZERO, Vector3(s, 1, 1)) * _ort(0, 0, 0, Vector3(0, 0.42, 0))
				n.lage = wange
				n.stoff(GOLD.darkened(0.12), 1.0, 0.2)
				# Wange mit Jochbein und schmalem Kiefer
				n.platte(PackedVector2Array([Vector2(-0.01, 0.24), Vector2(-0.01, -0.4), Vector2(0.1, -0.44), Vector2(0.2, -0.3), Vector2(0.225, -0.14), Vector2(0.315, -0.04), Vector2(0.33, 0.24)]), 0.09, 0.03, Vector2(0.14, -0.06))
				# Auge und Atemschlitze liegen dunkel auf dem Gold.
				n.stoff(DUNKEL, 0.0, 1.0)
				n.lage = wange * _ort(0, 0, 0.055)
				n.platte(PackedVector2Array([Vector2(0.045, 0.02), Vector2(0.12, -0.045), Vector2(0.265, 0.02), Vector2(0.285, 0.13), Vector2(0.05, 0.085)]), 0.03, 0.003, Vector2(0.15, 0.045))
				for i: int in 2:
					n.platte(PackedVector2Array([Vector2(0.07 + 0.075 * i, -0.13 + 0.015 * i), Vector2(0.06 + 0.06 * i, -0.33 + 0.07 * i), Vector2(0.092 + 0.06 * i, -0.33 + 0.07 * i), Vector2(0.108 + 0.075 * i, -0.13 + 0.015 * i)]), 0.03, 0.003, Vector2(0.083 + 0.0675 * i, -0.23 + 0.04 * i))
				n.stoff(Color(1.0, 0.72, 0.22), 0.0, 0.4, 0.6)
				n.lage = wange * _ort(0, 0, 0.066)
				n.platte(PackedVector2Array([Vector2(0.095, 0.005), Vector2(0.21, 0.035), Vector2(0.225, 0.072), Vector2(0.095, 0.045)]), 0.03, 0.002, Vector2(0.155, 0.04))
				# Braue, sie steht vor
				n.stoff(GOLD, 1.0, 0.17)
				n.lage = wange * _ort(0, 0, 0.05)
				n.platte(PackedVector2Array([Vector2(-0.01, 0.08), Vector2(0.14, 0.105), Vector2(0.33, 0.17), Vector2(0.32, 0.26), Vector2(-0.01, 0.2)]), 0.1, 0.03, Vector2(0.15, 0.16))
			# Nasenrücken
			n.lage = Transform3D.IDENTITY
			n.stoff(GOLD, 1.0, 0.17)
			n.rohr(PackedVector3Array([Vector3(0, 0.0, 0.48), Vector3(0, -0.14, 0.52), Vector3(0, -0.27, 0.545), Vector3(0, -0.31, 0.48)]), 0.026, 0.044, 5)
			n.stoff(GOLD, 1.0, 0.17)
			n.lage = _ort(0, 0.06)
			n.drehkoerper(_profil([0.34, 0.0, 0.38, 0.02, 0.38, 0.11, 0.35, 0.13]), 22, 1.0, 1.1)
			for i: int in 9:
				var w: float = TAU * i / 9.0
				var fuss := Vector3(sin(w) * 0.35, 0.1, cos(w) * 0.385)
				n.dorn(fuss, fuss * Vector3(1.24, 0, 1.24) + Vector3(0, 0.5 if i % 3 == 0 else 0.33, 0), 0.058, 4)
			n.stoff(Color(0.96, 0.9, 0.78), 0.3, 0.3)
			for s: float in [-1.0, 1.0]:
				n.lage = _ort(0, -0.02, 0, Vector3.ZERO, Vector3(s, 1, 1))
				n.rohr(PackedVector3Array([Vector3(0.28, 0.0, 0.02), Vector3(0.46, -0.03, 0.04), Vector3(0.63, 0.08, 0.04), Vector3(0.72, 0.28, 0.0), Vector3(0.7, 0.52, -0.02), Vector3(0.6, 0.7, 0.0)]), 0.1, 0.004, 9)
			_stein_in_fassung(n, Vector3(0, 0.17, 0.45), Vector2(0.062, 0.084), GOLD, Color(1.0, 0.5, 0.1))


## Ein Stein in dunkler Fassung mit Metallring.
static func _stein_in_fassung(n: Fundnetz, ort: Vector3, stein: Vector2, zier: Color, farbe: Color) -> void:
	n.lage = Transform3D(Basis.IDENTITY, ort)
	n.stoff(DUNKEL, 0.0, 1.0)
	n.rohr(_kreis(1.0, 12, stein.x + 0.014, stein.y + 0.014), 0.022, 0.022, 5, true)
	n.stoff(zier, 1.0, 0.2)
	n.rohr(_kreis(1.0, 12, stein.x + 0.036, stein.y + 0.036), 0.018, 0.018, 5, true)
	n.stoff(farbe, 0.1, 0.12, 0.62)
	n.edelstein(Vector3(0, 0, 0.012), stein, 0.045)
	n.lage = Transform3D.IDENTITY


# Lederband mit Scheibe, Kette mit Mondsichel und Tropfenstein, Kette mit Sonnenstein.
static func _amulett(n: Fundnetz, rang: int) -> void:
	var zahl: int = [26, 22, 22][rang]
	var bogen := PackedVector3Array()
	for i: int in zahl + 1:
		var w: float = lerpf(-0.9, 0.9, float(i) / zahl) * PI
		bogen.append(Vector3(sin(w) * 0.36, 0.2 + cos(w) * 0.42 * (1.0 if cos(w) > 0 else 1.1), 0.05 * cos(w)))
	if rang == 0:
		# Zwei verdrillte Riemen, unten verknotet
		n.stoff(LEDER, 0.0, 0.9)
		for s: float in [0.0, PI]:
			var riemen := PackedVector3Array()
			for i: int in bogen.size():
				riemen.append(bogen[i] + Vector3(cos(i * 1.5 + s), 0, sin(i * 1.5 + s)) * 0.016)
			n.rohr(riemen, 0.018, 0.018, 5)
		n.lage = _ort(0, -0.21, 0.03, Vector3(0, 0, PI * 0.5))
		n.drehkoerper(_profil([0.0, -0.075, 0.05, -0.05, 0.062, 0.0, 0.05, 0.05, 0.0, 0.075]), 8)
	else:
		n.stoff(Color(0.78, 0.78, 0.8) if rang == 1 else GOLD, 1.0, 0.22)
		_kette(n, bogen, 0.042 if rang == 1 else 0.052)
	n.lage = Transform3D.IDENTITY
	match rang:
		0:
			n.stoff(Color(0.9, 0.6, 0.36), 1.0, 0.26)
			n.lage = _ort(0, -0.4, 0.02, Vector3(PI * 0.5, 0, 0))
			n.drehkoerper(_profil([0.0, 0.03, 0.13, 0.035, 0.15, 0.06, 0.2, 0.055, 0.215, 0.0, 0.2, -0.04, 0.0, -0.04]), 18)
			n.stoff(DUNKEL, 0.2, 0.8)
			n.lage = _ort(0, -0.4, 0.07)
			n.platte(PackedVector2Array([Vector2(0, -0.1), Vector2(0.045, 0), Vector2(0, 0.1), Vector2(-0.045, 0)]), 0.03, 0.01)
		1:
			var silber := Color(0.8, 0.8, 0.82)
			# Die Sichel liegt offen um den Stein, die Spitzen zeigen zur Kette.
			n.stoff(silber, 1.0, 0.2)
			n.lage = _ort(0, -0.42)
			for s: float in [-1.0, 1.0]:
				var sichel := PackedVector3Array()
				for i: int in 9:
					var w: float = lerpf(-0.5, 0.24, i / 8.0) * PI
					sichel.append(Vector3(s * cos(w) * 0.27, sin(w) * 0.29 + 0.015, 0))
				n.rohr(sichel, 0.066, 0.006, 6)
			# Öse und Steg vom Kettenende zum Stein
			n.rohr(PackedVector3Array([Vector3(-0.13, 0.19, 0.02), Vector3(0, 0.235, 0.03), Vector3(0.13, 0.19, 0.02)]), 0.026, 0.026, 6)
			n.dorn(Vector3(0, 0.25, 0.03), Vector3(0, 0.1, 0.03), 0.045, 6, 0.02)
			for s: float in [-0.5, 0.0, 0.5]:
				n.dorn(Vector3(sin(s) * 0.27, -cos(s) * 0.29, 0), Vector3(sin(s) * 0.4, -cos(s) * 0.43, 0), 0.026, 5)
			# Ein runder Tropfen, glatt statt kantig wie die Rangsteine
			var tropfen: Array[PackedVector3Array] = []
			for k: int in 5:
				var h: float = k / 4.0 * PI * 0.5
				var ring := PackedVector3Array()
				for j: int in 16:
					var w: float = TAU * j / 16.0
					ring.append(Vector3(sin(w) * 0.108 * (1.0 - 0.45 * maxf(0.0, cos(w))), cos(w) * (0.17 if cos(w) > 0.0 else 0.12) - 0.03, 0.02) * Vector3(cos(h), cos(h), 1) + Vector3(0, -0.03 * (1.0 - cos(h)), 0.1 * sin(h)))
				tropfen.append(ring)
			n.stoff(silber, 1.0, 0.2)
			var fassung := PackedVector3Array()
			for p: Vector3 in tropfen[0]:
				fassung.append(p * Vector3(1.16, 1.12, 1))
			n.rohr(fassung, 0.02, 0.02, 5, true)
			n.stoff(DUNKEL, 0.0, 1.0)
			n.lage = _ort(0, -0.45)
			n.edelstein(Vector3(0, 0, -0.02), Vector2(0.115, 0.14), 0.02, 12)
			n.lage = _ort(0, -0.42)
			n.stoff(RANGFARBEN[1].darkened(0.12), 0.1, 0.12, 0.6)
			tropfen.reverse()
			n.huelle(tropfen)
		2:
			n.lage = _ort(0, -0.42)
			n.stoff(GOLD, 1.0, 0.16)
			for i: int in 12:
				var w: float = TAU * i / 12.0
				var lang: float = 0.42 if i % 3 == 0 else (0.31 if i % 3 == 1 else 0.31)
				n.dorn(Vector3(sin(w) * 0.12, cos(w) * 0.12, 0), Vector3(sin(w) * lang, cos(w) * lang, 0), 0.055, 4)
			n.lage = _ort(0, -0.42, 0.0, Vector3(PI * 0.5, 0, 0))
			n.drehkoerper(_profil([0.0, 0.06, 0.15, 0.07, 0.19, 0.09, 0.21, 0.03, 0.2, -0.05, 0.0, -0.05]), 20)
			n.lage = _ort(0, -0.42)
			n.stoff(Color(1.0, 0.6, 0.12), 0.1, 0.1, 0.8)
			n.edelstein(Vector3(0, 0, 0.1), Vector2(0.14, 0.14), 0.09, 10)
			for s: float in [-1.0, 1.0]:
				n.stoff(GOLD, 1.0, 0.16)
				n.lage = _ort(s * 0.35, -0.02, 0.04)
				n.platte(PackedVector2Array([Vector2(0, -0.12), Vector2(0.09, 0), Vector2(0, 0.12), Vector2(-0.09, 0)]), 0.07, 0.03)
				n.stoff(Color(1.0, 0.86, 0.5), 0.1, 0.1, 0.9)
				n.edelstein(Vector3(0, 0, 0.04), Vector2(0.045, 0.06), 0.04, 6)


## Ovale Glieder, abwechselnd um die Kette gedreht.
static func _kette(n: Fundnetz, bogen: PackedVector3Array, gross: float) -> void:
	for i: int in bogen.size() - 1:
		var achse: Vector3 = (bogen[i + 1] - bogen[i])
		var quer: Vector3 = achse.normalized().cross(Vector3.BACK).normalized()
		var vor: Vector3 = quer.cross(achse.normalized())
		if i % 2 == 1:
			var tausch: Vector3 = quer
			quer = vor
			vor = -tausch
		n.lage = Transform3D(Basis(quer, achse.normalized(), vor), (bogen[i] + bogen[i + 1]) * 0.5)
		n.rohr(_kreis(1.0, 10, gross * 0.62, achse.length() * 0.62), gross * 0.3, gross * 0.3, 5, true)
	n.lage = Transform3D.IDENTITY
