class_name StrategieWerte
extends RefCounted
## Darstellung der festen Front. Verbindungen und Wegtage kommen aus SimWerte.
const GROESSE: Vector2 = Vector2(1080, 520)
const LAGEN: Dictionary[String, Vector2] = {
	SimWerte.DORF: Vector2(80, 205), SimWerte.STADT: Vector2(80, 337), SimWerte.GESTUET: Vector2(80, 469),
	SimWerte.KIRCHENDORF: Vector2(257, 469), SimWerte.KLOSTER: Vector2(435, 469),
	SimWerte.MAGIERSCHULE: Vector2(857, 469), SimWerte.GREIFENHORST: Vector2(1007, 469),
	"Aufmarsch1": Vector2(360, 52), "Aufmarsch2": Vector2(660, 52), "Aufmarsch3": Vector2(960, 52),
	"A1L1": Vector2(360, 185), "A2L1": Vector2(660, 185), "A3L1": Vector2(960, 185),
	"A1L2": Vector2(360, 332), "A2L2": Vector2(660, 332), "A3L2": Vector2(960, 332),
	SimWerte.BASIS: Vector2(660, 467),
}
const EIGEN: Color = Color("7edccd")
const KIRCHE: Color = Color("ffce76")
const DAEMONEN: Color = Color("ff816c")

## Leere Pfade stehen für Grundformen. Die Heere sind nach Leitrolle benannt:
## Brecher, Hexer und Imps. Herkunft der Bilder: assets/QUELLEN.md.
const BILDER: String = "res://assets/marken/"
var marken: Dictionary[String, String] = {
	"soldaten": BILDER + "soldaten.png", "bogenschuetzen": BILDER + "bogenschuetzen.png", "reiter": BILDER + "reiter.png",
	"fussvolk": BILDER + "brecher.png", "fernkampf": BILDER + "hexer.png", "schnelle": BILDER + "imp.png",
	SimWerte.KATAPULTE: "", "belagerung": "",
	"kirche": "", "mauer": BILDER + "mauer.png", "offizier": BILDER + "offizier.png",
	SimWerte.DORF: BILDER + "dorf.png", SimWerte.STADT: BILDER + "stadt.png", SimWerte.GESTUET: BILDER + "gestuet.png",
}
