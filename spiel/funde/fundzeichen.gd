class_name Fundzeichen
extends RefCounted
## Gezeichnete Zeichen der Funde für die Anzeige, in derselben Form wie die
## Modelle in der Spielwelt. Rangsteine darunter nennen die Seltenheit.
## Arten: energie, erz, waffe, ruestung, helm, amulett, gefangene, offizier,
## legende. `groesse` ist die Kantenlänge ohne Rangsteine.

const FASSUNG := Color(0.03, 0.02, 0.03)
const FARBEN: Dictionary[String, Color] = {
	"energie": Color(0.74, 0.42, 1.0), "erz": Color(0.84, 0.88, 1.0), "gefangene": Color(1.0, 0.85, 0.6),
	"offizier": Color(0.45, 0.85, 1.0), "legende": Color(0.62, 0.93, 1.0),
}
## Umrisse im Einheitsfeld von -1 bis 1, y nach unten. Jede Fläche ist einzeln
## und einfach, damit sie sich ohne Lücken füllen lässt.
const FORMEN: Dictionary[String, Array] = {
	"energie": [[0.0, -1.0, 0.32, -0.42, 0.62, -0.62, 0.72, 0.1, 0.5, 0.66, 0.0, 0.95, -0.5, 0.66, -0.72, 0.1, -0.5, -0.3, -0.25, -0.1]],
	"erz": [[-0.92, 0.42, -0.62, -0.2, 0.55, -0.12, 0.95, 0.4, 0.55, 0.85, -0.6, 0.85], [-0.55, -0.18, -0.42, -0.78, -0.14, -0.92, 0.02, -0.16], [0.1, -0.14, 0.24, -0.58, 0.52, -0.6, 0.55, -0.1]],
	"waffe": [[0.0, -1.0, 0.16, -0.78, 0.13, 0.36, -0.13, 0.36, -0.16, -0.78], [-0.52, 0.36, 0.52, 0.36, 0.44, 0.54, -0.44, 0.54], [-0.09, 0.54, 0.09, 0.54, 0.09, 0.84, -0.09, 0.84], [0.0, 0.76, 0.17, 0.88, 0.0, 1.0, -0.17, 0.88]],
	"ruestung": [[-0.52, -0.7, -0.22, -0.8, 0.0, -0.58, 0.22, -0.8, 0.52, -0.7, 0.5, 0.0, 0.42, 0.9, -0.42, 0.9, -0.5, 0.0], [-0.58, -0.76, -0.56, -0.12, -0.96, -0.02, -0.92, -0.52], [0.58, -0.76, 0.92, -0.52, 0.96, -0.02, 0.56, -0.12]],
	"helm": [[0.0, -0.98, 0.45, -0.72, 0.68, -0.08, -0.68, -0.08, -0.45, -0.72], [-0.76, -0.02, 0.76, -0.02, 0.76, 0.18, -0.76, 0.18], [-0.68, 0.24, -0.26, 0.24, -0.3, 0.92, -0.6, 0.7], [0.68, 0.24, 0.6, 0.7, 0.3, 0.92, 0.26, 0.24], [-0.1, 0.18, 0.1, 0.18, 0.07, 0.72, -0.07, 0.72]],
	"gefangene": [[-0.16, -0.3, 0.16, -0.3, 0.32, 0.24, 0.24, 0.95, -0.24, 0.95, -0.32, 0.24], [-0.18, -0.26, -0.3, 0.02, -0.74, -0.56, -0.56, -0.7], [0.18, -0.26, 0.56, -0.7, 0.74, -0.56, 0.3, 0.02]],
	"offizier": [[-0.3, -0.36, 0.3, -0.36, 0.52, 0.5, 0.3, 0.9, 0.12, 0.6, 0.0, 0.95, -0.12, 0.6, -0.3, 0.9, -0.52, 0.5], [-0.34, -0.4, -0.38, -0.04, -0.72, 0.02, -0.62, -0.34], [0.34, -0.4, 0.62, -0.34, 0.72, 0.02, 0.38, -0.04]],
	"legende": [[0.0, 1.0, -0.13, 0.76, -0.11, -0.3, 0.11, -0.3, 0.13, 0.76], [-0.14, -0.34, -0.96, -0.88, -0.86, -0.48, -0.6, -0.42, -0.62, -0.16, -0.14, -0.08], [0.14, -0.34, 0.14, -0.08, 0.62, -0.16, 0.6, -0.42, 0.86, -0.48, 0.96, -0.88], [-0.09, -0.38, -0.09, -0.86, 0.0, -1.0, 0.09, -0.86, 0.09, -0.38]],
}


static func farbe(art: String, rang: int = 0) -> Color:
	return FARBEN.get(art, Fundmodelle.RANGFARBEN[rang])


static func zeichne(flaeche: CanvasItem, art: String, mitte: Vector2, groesse: float, rang: int = 0, deckung: float = 1.0) -> void:
	var halb: float = groesse * 0.5
	var ton := Color(farbe(art, rang), deckung)
	var dunkel := Color(FASSUNG, deckung)
	var rand: float = maxf(1.5, groesse * 0.09)
	if art == "amulett":
		var kette := PackedVector2Array()
		for i: int in 17:
			var w: float = lerpf(-0.86, 0.86, i / 16.0) * PI
			kette.append(mitte + Vector2(sin(w) * 0.56, -0.42 - cos(w) * 0.54) * halb)
		flaeche.draw_polyline(kette, dunkel, rand * 2.6, true)
		flaeche.draw_polyline(kette, ton, rand * 1.2, true)
	elif art == "gefangene" or art == "offizier":
		flaeche.draw_circle(mitte + Vector2(0, -0.66) * halb, 0.27 * halb + rand, dunkel, true, -1.0, true)
	var flaechen: Array = FORMEN.get(art, [[0.0, -0.16, 0.44, 0.38, 0.0, 0.96, -0.44, 0.38]])
	for lauf: int in 2:
		for werte: Array in flaechen:
			var punkte := PackedVector2Array()
			for i: int in range(0, werte.size(), 2):
				punkte.append(mitte + Vector2(float(werte[i]), float(werte[i + 1])) * halb)
			if lauf == 0:
				punkte.append(punkte[0])
				flaeche.draw_polyline(punkte, dunkel, rand * 2.0, true)
			else:
				flaeche.draw_colored_polygon(punkte, ton)
	match art:
		"gefangene", "offizier":
			flaeche.draw_circle(mitte + Vector2(0, -0.66) * halb, 0.27 * halb, ton, true, -1.0, true)
		"energie":
			flaeche.draw_circle(mitte + Vector2(0, 0.28) * halb, 0.26 * halb, dunkel, true, -1.0, true)
		"amulett":
			flaeche.draw_circle(mitte + Vector2(0, 0.38) * halb, 0.13 * halb, dunkel, true, -1.0, true)
	if FARBEN.has(art):
		return
	for i: int in rang + 1:
		var ort: Vector2 = mitte + Vector2((i - rang * 0.5) * groesse * 0.34, halb + groesse * 0.2)
		var r: float = groesse * 0.15
		flaeche.draw_colored_polygon(PackedVector2Array([ort + Vector2(0, -r * 1.35), ort + Vector2(r * 1.35, 0), ort + Vector2(0, r * 1.35), ort + Vector2(-r * 1.35, 0)]), dunkel)
		flaeche.draw_colored_polygon(PackedVector2Array([ort + Vector2(0, -r * 0.8), ort + Vector2(r * 0.8, 0), ort + Vector2(0, r * 0.8), ort + Vector2(-r * 0.8, 0)]), ton)
