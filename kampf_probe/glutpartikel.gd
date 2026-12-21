class_name Glutpartikel
extends RefCounted
## Ortsfeste Blitze, ballistische Funken und verwehende Asche.
## Ein gemeinsames Budget, unabhängig von Gegnerzahl und Kampfzufall.

const GRENZE: int = 192

class Teil:
	var ort: Vector3
	var tempo: Vector3
	var farbe: Color
	var breite: float
	var dauer: float
	var alter: float = 0.0
	var schwerkraft: float
	var blitz: bool
	var fahne: Vector3

var zufall := RandomNumberGenerator.new()
var teile: Array[Teil] = []


func _init() -> void:
	zufall.seed = 82731


func spruehen(ort: Vector3, richtung: Vector3, farbe: Color, zahl: int, tempo: float,
		streuung: float = 0.8, schwerkraft: float = 11.0, breite: float = 0.032) -> void:
	for i: int in mini(zahl, GRENZE - teile.size()):
		var achse := Vector3(zufall.randfn(), zufall.randfn(), zufall.randfn()).normalized()
		var teil := Teil.new()
		teil.ort = ort
		teil.tempo = (richtung + achse * streuung) * tempo * zufall.randf_range(0.35, 1.0)
		teil.farbe = Color(farbe, farbe.a * zufall.randf_range(0.45, 1.0))
		teil.breite = breite * zufall.randf_range(0.55, 1.35)
		teil.dauer = zufall.randf_range(0.19, 0.48)
		teil.schwerkraft = schwerkraft
		teile.append(teil)


func aufblitzen(ort: Vector3, farbe: Color, radius: float, dauer: float = 0.14) -> void:
	if teile.size() >= GRENZE:
		teile.pop_front()
	var teil := Teil.new()
	teil.blitz = true
	teil.ort = ort
	teil.farbe = farbe
	teil.breite = radius
	teil.dauer = dauer
	teile.append(teil)


func ausbrennen(ende: Vector3, richtung: Vector3, farbe: Color) -> void:
	if teile.size() >= GRENZE:
		teile.pop_front()
	var teil := Teil.new()
	teil.ort = ende
	teil.fahne = richtung
	teil.dauer = 0.16
	teil.farbe = farbe
	teile.append(teil)


func zeichne(spur: Glutspur, delta: float) -> void:
	for i: int in range(teile.size()-1, -1, -1):
		var p: Teil = teile[i]
		var t: float = p.alter / p.dauer
		if t >= 1.0 or p.ort.y < 0.0:
			teile.remove_at(i)
			continue
		p.alter += delta
		if not p.fahne.is_zero_approx():
			# Die Spitze verzehrt den frei schwebenden Rest. Funken fliegen
			# unabhängig davon an Flächen zurück oder brennen im Flug aus.
			var ende: Vector3 = p.ort - p.fahne*0.06 + Vector3.UP*0.09*t
			var von: Vector3 = ende - p.fahne*(1.0-0.77*t)*Feuerlanze.LAENGE
			spur.strich(von, ende, 0.4*(1.0-t), Color(p.farbe, 0.94*(1.0-t)*(1.0-t)),
					Glutspur.Profil.LANZE, p.alter)
		elif p.blitz:
			var farbe := Color(p.farbe, p.farbe.a * (1.0-t) * (1.0-t))
			spur.schein(p.ort, p.breite * (0.72+0.28*t), farbe)
			spur.schein(p.ort, p.breite * 0.15, farbe, 7.0)
		else:
			# Kurze Spur schon im Kontaktbild, dann Luftwiderstand und Schwerkraft.
			var laenge: Vector3 = p.tempo * (0.055 - t * 0.032)
			spur.strich(p.ort - laenge * 0.2, p.ort + laenge * 0.8, p.breite * (1.0-t*0.55),
					Color(p.farbe, p.farbe.a * (1.0-t*t)))
			p.ort += p.tempo * delta
			p.tempo *= exp(-delta * 2.4)
			p.tempo.y -= p.schwerkraft * delta
