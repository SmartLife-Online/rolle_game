class_name Klingenschweif
extends RefCounted
## Nimmt die Klinge erst nach der Animation ab. Jedes Paar Weltpunkte
## läuft für sich aus, auch wenn bereits der nächste Hieb beginnt.

class Schnitt:
	var anfang: Vector3
	var ende: Vector3
	var farbe: Color
	var dauer: float
	var alter: float = 0.0
	var neu: bool
	var umlauf: bool
	var zentrum: Vector3


var _schnitte: Array[Schnitt] = []
var _aktion: String
var _schwert: MeshInstance3D
var _ansatz: Vector3
var _spitze: Vector3


func _init(schwert: MeshInstance3D) -> void:
	_schwert = schwert
	var grenzen: AABB = schwert.get_aabb()
	if schwert.mesh is BoxMesh:
		_ansatz = Vector3.BACK * grenzen.end.z
		_spitze = Vector3.BACK * grenzen.position.z
	else:
		# Letzte Wacht ist in Metern modelliert, +X vom Griff über die Parierstange.
		_ansatz = Vector3.RIGHT * 0.24
		_spitze = Vector3.RIGHT * grenzen.end.x


func trennen() -> void:
	_schnitte.clear()
	_aktion = ""


func zeichne(h: Held, spur: Glutspur, delta: float) -> void:
	var rolle: String = h.rolle()
	var kontakt: float = -1.0
	var gewicht: float = 0.0
	var farbe := Color(1.0, 0.44, 0.16)
	match h.zustand:
		Held.Zustand.SCHLAG:
			kontakt = h.werte.schlag_ausholen[h._schlag_nr]
			if h._schlag_nr == h.werte.schlag_schaden.size()-1:
				gewicht = 0.8
				farbe = Color(1.0, 0.18, 0.025)
		Held.Zustand.KONTER:
			kontakt = h.werte.konter_ausholen
			farbe = Color(1.0, 0.62, 0.035)
		Held.Zustand.SCHWER:
			kontakt = h.werte.schwer_ausholen
			gewicht = 0.34 + 0.66*h._ladung
			farbe = Color(1.0, 0.11+0.15*h._ladung, 0.012)
		Held.Zustand.FAEHIGKEIT:
			if rolle == "rundumschlag":
				kontakt = h.werte.rundumschlag_ausholen
				gewicht = 0.62
				farbe = Color(1.0, 0.31, 0.035)

	var t: float = h._zeit - kontakt
	var aktiv: bool = kontakt >= 0.0 and t >= -0.053 and t <= 0.041
	var basis: Vector3 = _schwert.global_transform * _ansatz
	var spitze: Vector3 = _schwert.global_transform * _spitze
	if h.zustand == Held.Zustand.LADEN or (h.zustand == Held.Zustand.SCHWER and t < 0.0):
		_laden(h, spur, basis, spitze)
	if aktiv:
		var s := Schnitt.new()
		var stich: bool = h.zustand == Held.Zustand.KONTER
		s.anfang = basis.lerp(spitze, 0.63 if stich else 0.34 - 0.32*gewicht)
		s.ende = spitze
		s.umlauf = rolle in ["schlag_1", "schlag_2", "rundumschlag"]
		s.zentrum = h.global_position
		s.neu = rolle != _aktion or _schnitte.is_empty()
		var druck: float = smoothstep(-0.056, 0.0, t)*(1.0-smoothstep(0.013, 0.047, t))
		s.farbe = Color(farbe, druck*(0.62+gewicht*0.36))
		if s.umlauf and s.neu:
			s.farbe.a = 0.0
		s.dauer = 0.098 + 0.071*gewicht
		_schnitte.append(s)
		_aktion = rolle
		spur.strich(basis, spitze, 0.095 + gewicht*0.063, Color(farbe, druck*0.87))
		spur.schein(spitze, 0.29 if stich else 0.18, Color(farbe, druck*0.75))
	else:
		_aktion = ""
	# Ist ein Hieb zu Ende, schließt sich der Schweif auch von vorn.
	var zuletzt: Schnitt
	for s: Schnitt in _schnitte:
		if zuletzt != null and not s.neu:
			_verbinde(spur, zuletzt, s)
		zuletzt = s
	for s: Schnitt in _schnitte:
		s.alter += delta
	while not _schnitte.is_empty() and _schnitte[0].alter >= _schnitte[0].dauer:
		_schnitte.pop_front()


func _verbinde(spur: Glutspur, a: Schnitt, b: Schnitt) -> void:
	var alt: float = clampf(a.alter/a.dauer, 0.0, 1.0)
	var neu: float = clampf(b.alter/b.dauer, 0.0, 1.0)
	var v: Vector3 = a.ende - a.anfang
	var w: Vector3 = b.ende - b.anfang
	var teile: int = clampi(ceili(v.angle_to(w)*5.0), 1, 16)
	if a.umlauf:
		teile = 18
	var p: Vector3 = a.anfang
	var q: Vector3 = a.ende
	var c := Color(a.farbe, a.farbe.a * (1.0-alt)*(1.0-alt))
	var d := Color(b.farbe, b.farbe.a * (1.0-neu)*(1.0-neu))
	# Zwischen den Stützstellen die Achse schwenken. Die Klinge schrumpft
	# dadurch auch bei großen Winkeln in einem einzelnen Takt nicht zusammen.
	for i: int in teile:
		var x: float = float(i)/teile
		var y: float = float(i+1)/teile
		var r: Vector3 = a.anfang.lerp(b.anfang, y)
		var s: Vector3 = r + v.slerp(w, y)
		if a.umlauf:
			# Bei den seitlichen Schwüngen dreht auch der Arm um den Rumpf.
			# Die Spitze läuft auf einem Bogen statt auf der Sehne durch die Figur.
			var innen: Vector3 = _bogen(a.anfang-a.zentrum, b.anfang-b.zentrum, y)
			var aussen: Vector3 = _bogen(a.ende-a.zentrum, b.ende-b.zentrum, y)
			var mitte: Vector3 = a.zentrum.lerp(b.zentrum, y)
			s = mitte + aussen
			r = s.lerp(mitte+innen, 0.81-0.44*lerpf(alt, neu, y))
			if i == 0:
				p = q.lerp(p, 0.81-0.44*alt)
		spur.band(p, q, r, s, c.lerp(d, x), c.lerp(d, y), Glutspur.Profil.KLINGE,
				0.0, lerpf(alt, neu, x), lerpf(alt, neu, y))
		p = r
		q = s


func _bogen(von: Vector3, bis: Vector3, t: float) -> Vector3:
	var a: Vector3 = von.slide(Vector3.UP)
	var b: Vector3 = bis.slide(Vector3.UP)
	return a.slerp(b, t) + Vector3.UP*lerpf(von.y, bis.y, t)


func _laden(h: Held, spur: Glutspur, basis: Vector3, spitze: Vector3) -> void:
	var ladung: float = h._ladung
	if h.zustand == Held.Zustand.SCHWER:
		# Beim Loslassen verengt sich das gesammelte Licht auf die Schneide.
		var rest: float = 1.0-smoothstep(0.0, h.werte.schwer_ausholen, h._zeit)
		spur.strich(basis, spitze, 0.08+0.07*ladung, Color(1.0, 0.35, 0.06, rest*ladung*0.68))
		return
	var wucht: bool = ladung >= h.werte.schwer_volle_wucht_ab
	var voll: bool = ladung >= 1.0
	var farbe := Color(1.0, 0.12, 0.01)
	if wucht:
		farbe = Color(1.0, 0.42, 0.04) if not voll else Color(1.0, 0.77, 0.31)
	var staerke: float = 0.2 + 0.63*ladung
	var phase: float = h._zeit
	var puls: float = sin(phase*23.0)*0.07
	var mitte: Vector3 = basis.lerp(spitze, 0.32+0.58*ladung)
	spur.strich(basis, spitze, 0.15+0.16*ladung, Color(farbe, staerke+puls))
	spur.schein(mitte, 0.19+0.49*ladung+puls, Color(farbe, staerke*0.76))
	if voll:
		spur.schein(spitze, 0.085, Color(1.0, 0.66, 0.22, 0.9), 6.0)
	# Gelöste Glut zieht in versetzten Spiralen zum Stahl.
	var achse: Vector3 = (spitze-basis).normalized()
	var lot: Vector3 = achse.cross(spur.ansicht.z).normalized()
	for i: int in 18:
		var t: float = fposmod(phase*1.94+0.618*i, 1.0)
		var ziel: Vector3 = basis.lerp(spitze, 0.25+0.74*fposmod(i*0.372, 1.0))
		var ort: Vector3 = ziel + lot.rotated(achse, i*2.4+t*3.0) * (1.0-t*t)*0.87
		spur.strich(ort, ort.lerp(ziel, 0.34), 0.031, Color(farbe, sin(t*PI)*staerke))
