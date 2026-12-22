extends RefCounted
## Kleine gezeichnete Zeichen der Anzeige. Funde kommen aus Fundzeichen, damit
## sie in Welt und Anzeige gleich aussehen.

const DUNKEL := Color(0.02, 0.012, 0.014)
const FUNDE: Array[String] = ["energie", "erz", "waffe", "ruestung", "helm", "amulett", "gefangene", "offizier", "legende"]
## Umrisse von -1 bis 1, y nach unten.
const FORMEN: Dictionary[String, Array] = {
	"reihe": [[-0.95, -0.85, -0.3, -0.85, -0.3, -0.3, 0.3, -0.3, 0.3, 0.25, 0.95, 0.25, 0.95, 0.85, -0.3, 0.85, -0.3, 0.25, -0.95, 0.25]],
	"geraeumt": [[-0.95, 0.05, -0.6, -0.32, -0.25, 0.08, 0.6, -0.85, 0.95, -0.5, -0.2, 0.8]],
	"funde": [[-0.36, -0.9, 0.36, -0.9, 0.2, -0.5, -0.2, -0.5], [-0.28, -0.42, 0.28, -0.42, 0.82, 0.3, 0.6, 0.9, -0.6, 0.9, -0.82, 0.3]],
	"zeit": [[-0.72, -0.95, 0.72, -0.95, 0.72, -0.72, -0.72, -0.72], [-0.52, -0.66, 0.52, -0.66, 0.08, -0.02, 0.52, 0.66, -0.52, 0.66, -0.08, -0.02], [-0.72, 0.72, 0.72, 0.72, 0.72, 0.95, -0.72, 0.95]],
	"aufmerksamkeit": [[-1.0, 0.0, -0.55, -0.42, 0.0, -0.6, 0.55, -0.42, 1.0, 0.0, 0.55, 0.42, 0.0, 0.6, -0.55, 0.42]],
	"gegner": [[-0.6, -0.42, -0.95, -1.0, -0.42, -0.74, 0.42, -0.74, 0.95, -1.0, 0.6, -0.42, 0.62, 0.16, 0.34, 0.42, 0.3, 0.9, -0.3, 0.9, -0.34, 0.42, -0.62, 0.16]],
	"verstaerkung": [[-0.85, -0.45, -0.67, -0.09, -0.48, 0.09, -0.32, 0.12, -0.14, 0.05, 0.11, -0.15, 0.31, -0.83, 1.17, -0.09, 0.42, 0.22, 0.03, 0.44, -0.34, 0.49, -0.67, 0.34, -0.89, 0.04, -1.05, -0.39]],
	"regeneration": [[-0.3, -0.92, 0.3, -0.92, 0.3, -0.3, 0.92, -0.3, 0.92, 0.3, 0.3, 0.3, 0.3, 0.92, -0.3, 0.92, -0.3, 0.3, -0.92, 0.3, -0.92, -0.3, -0.3, -0.3]],
	"fehler": [[0.0, -0.95, 1.0, 0.82, -1.0, 0.82]],
	"kreis": [[0.0, -0.95, 0.67, -0.67, 0.95, 0.0, 0.67, 0.67, 0.0, 0.95, -0.67, 0.67, -0.95, 0.0, -0.67, -0.67]],
	"front": [[-0.75, 0.9, -0.75, -0.9, -0.52, -0.9, -0.52, 0.9], [-0.46, -0.85, 0.9, -0.55, 0.4, -0.2, 0.9, 0.15, -0.46, 0.2]],
	"schild": [[0.0, -0.95, 0.8, -0.7, 0.74, 0.12, 0.0, 0.98, -0.74, 0.12, -0.8, -0.7]],
	"schwert": [[0.62, -0.95, 0.95, -0.95, 0.95, -0.62, -0.1, 0.42, -0.42, 0.1], [-0.72, 0.0, 0.0, 0.72, -0.2, 0.9, -0.44, 0.66, -0.76, 0.96, -0.96, 0.76, -0.66, 0.44, -0.9, 0.2]],
}


## `blick` -1 spiegelt das Zeichen.
static func zeichne(flaeche: CanvasItem, art: String, mitte: Vector2, groesse: float, farbe: Color, rang: int = 0, blick: float = 1.0) -> void:
	if art in FUNDE:
		Fundzeichen.zeichne(flaeche, art, mitte, groesse, rang, farbe.a)
		return
	var halb: float = groesse * 0.5
	var dunkel := Color(DUNKEL, farbe.a)
	var rand: float = maxf(1.5, groesse * 0.09)
	for lauf: int in 2:
		for werte: Array in FORMEN[art]:
			var punkte := PackedVector2Array()
			for i: int in range(0, werte.size(), 2):
				punkte.append(mitte + Vector2(float(werte[i]) * blick, float(werte[i + 1])) * halb)
			if lauf == 0:
				punkte.append(punkte[0])
				flaeche.draw_polyline(punkte, dunkel, rand * 2.0, true)
			else:
				flaeche.draw_colored_polygon(punkte, farbe)
	match art:
		"aufmerksamkeit":
			flaeche.draw_circle(mitte, 0.36 * halb, dunkel, true, -1.0, true)
			flaeche.draw_circle(mitte, 0.13 * halb, farbe, true, -1.0, true)
		"gegner":
			for seite: float in [-1.0, 1.0]:
				flaeche.draw_colored_polygon(PackedVector2Array([mitte + Vector2(0.12 * seite, 0.12) * halb,
						mitte + Vector2(0.48 * seite, -0.2) * halb, mitte + Vector2(0.4 * seite, 0.14) * halb]), dunkel)
		"fehler":
			flaeche.draw_line(mitte + Vector2(0.0, -0.4) * halb, mitte + Vector2(0.0, 0.28) * halb, dunkel, 0.24 * halb)
			flaeche.draw_circle(mitte + Vector2(0.0, 0.54) * halb, 0.13 * halb, dunkel, true, -1.0, true)
		"kreis":
			flaeche.draw_circle(mitte, 0.56 * halb, dunkel, true, -1.0, true)
			flaeche.draw_circle(mitte, 0.24 * halb, farbe, true, -1.0, true)
		"verstaerkung":
			for band: Vector4 in [Vector4(-0.52, 0.07, -0.72, 0.29), Vector4(0.02, -0.07, 0.3, 0.31)]:
				flaeche.draw_line(mitte + Vector2(band.x * blick, band.y) * halb, mitte + Vector2(band.z * blick, band.w) * halb, dunkel, 0.13 * halb)
		"funde":
			flaeche.draw_line(mitte + Vector2(-0.3, -0.46) * halb, mitte + Vector2(0.3, -0.46) * halb, dunkel, 0.16 * halb)
		"schild":
			flaeche.draw_line(mitte + Vector2(0.0, -0.6) * halb, mitte + Vector2(0.0, 0.6) * halb, dunkel, 0.13 * halb)
			flaeche.draw_line(mitte + Vector2(-0.52, -0.16) * halb, mitte + Vector2(0.52, -0.16) * halb, dunkel, 0.13 * halb)
