class_name Glutwelle
extends RefCounted
## Die gelöste Front reicht im Prüftakt bis zur wirksamen Reichweite.
## Sie wandert danach nur optisch weiter. Keine eigene Zielsuche.

var ort: Vector3
var richtung: Vector3
var radius: float
var winkel: float
var art: String
var farbe: Color
var kraft: float
var dauer: float
var alter: float = 0.0


func _init(held: Held, reichweite: float, grad: float) -> void:
	ort = held.global_position
	richtung = held.blick
	radius = reichweite
	winkel = deg_to_rad(grad)
	art = held.rolle()
	match art:
		"stoss":
			farbe = Color(0.53, 0.085, 1.0)
			kraft = 0.97
			dauer = 0.39
		"rundumschlag":
			farbe = Color(1.0, 0.23, 0.013)
			kraft = 0.78
			dauer = 0.33
		"schwer":
			farbe = Color(1.0, 0.092, 0.009)
			kraft = 0.36 + 0.64*held._ladung
			dauer = 0.16 + 0.17*held._ladung
		"konter":
			farbe = Color(1.0, 0.55, 0.025)
			kraft = 0.52
			dauer = 0.145
		"schlag_3":
			farbe = Color(1.0, 0.16, 0.022)
			kraft = 0.68
			dauer = 0.21
		_:
			farbe = Color(1.0, 0.43, 0.14)
			kraft = 0.21
			dauer = 0.13


func zeichne(spur: Glutspur) -> void:
	var t: float = alter / dauer
	var abnahme: float = (1.0-t)*(1.0-t)
	if art == "konter":
		var spitze: Vector3 = ort + richtung * (radius+0.21*t) + Vector3.UP*0.86
		spur.strich(spitze-richtung*1.76, spitze, 0.093, Color(farbe, 0.86*abnahme))
		spur.schein(spitze, 0.24, Color(farbe, 0.63*abnahme))
		return

	var kreis: bool = art == "rundumschlag"
	var stoss: bool = art == "stoss"
	var ganz: bool = kreis or stoss
	var seiten: int = 72 if ganz else 36
	var sinn: float = -1.0 if art == "schlag_2" else 1.0
	var breite: float = 0.12 + kraft*0.42
	var hub: float = 0.22 if stoss else 0.35
	for lage: int in (2 if kraft > 0.4 else 1):
		var innen: Vector3
		var aussen: Vector3
		var ton: Color
		for i: int in seiten+1:
			var u: float = float(i)/seiten
			var a: float = (u-0.5)*winkel
			var phase: float = a*sinn - t*3.1 + lage*2.7
			var wellig: float = sin(phase*3.0)*0.07+sin(phase*7.0+1.6)*0.035
			var r: float = radius + kraft*((1.0-abnahme)*0.42+wellig) - lage*(0.39+0.1*t)
			var radial: Vector3 = richtung.rotated(Vector3.UP, a)
			var y: float = hub + 0.1*sin(phase*2.0) + kraft*0.12
			if kreis:
				y += 0.22 * cos(phase + 2.0*t) + 0.17*lage
			elif stoss:
				y += (0.25+0.27*sin(a*5.0-t*8.0))*t + lage*0.28
			else:
				y += (1.0-u if sinn>0.0 else u)*0.54
			var mitte: Vector3 = ort + radial*r + Vector3.UP*y
			var quer: Vector3 = (radial+Vector3.UP*(0.28+0.2*sin(phase)))*breite
			var saum: float = 1.0 if ganz else smoothstep(0.0, 0.22, minf(u,1.0-u))
			var fluss: float = 0.68+0.32*cos(phase*2.0-2.7*t)
			if lage == 1:
				fluss *= 0.47 * (0.5+0.5*sin(phase*3.0))
			var farbton := Color(farbe, saum*abnahme*fluss*(0.37+0.58*kraft))
			if i>0:
				spur.band(innen, aussen, mitte-quer, mitte+quer, ton, farbton,
						Glutspur.Profil.KREIS if ganz else Glutspur.Profil.WELLE, alter+lage, float(i-1)/seiten, u)
			innen = mitte-quer
			aussen = mitte+quer
			ton = farbton
