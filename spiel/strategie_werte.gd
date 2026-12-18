class_name StrategieWerte
extends RefCounted
## Darstellung der festen Front. Verbindungen und Wegtage kommen aus SimWerte.
const GROESSE: Vector2 = Vector2(1080, 520)
const LAGEN: Dictionary[String, Vector2] = {
	SimWerte.DORF: Vector2(80, 205), SimWerte.STADT: Vector2(80, 337), SimWerte.GESTUET: Vector2(80, 469),
	SimWerte.KIRCHENDORF: Vector2(257, 469), SimWerte.KLOSTER: Vector2(435, 469),
	SimWerte.MAGIERSCHULE: Vector2(857, 469), SimWerte.GREIFENHORST: Vector2(1007, 469),
	"Portal1": Vector2(360, 16), "Portal2": Vector2(660, 16), "Portal3": Vector2(960, 16),
	"Aufmarsch1": Vector2(360, 82), "Aufmarsch2": Vector2(660, 82), "Aufmarsch3": Vector2(960, 82),
	"A1L1": Vector2(360, 185), "A2L1": Vector2(660, 185), "A3L1": Vector2(960, 185),
	"A1L2": Vector2(360, 332), "A2L2": Vector2(660, 332), "A3L2": Vector2(960, 332),
	SimWerte.BASIS: Vector2(660, 467),
}
const EIGEN: Color = Color("7edccd")
const KIRCHE: Color = Color("ffce76")
const DAEMONEN: Color = Color("ff816c")

## Leere Pfade stehen für Grundformen. Die Heere sind nach Leitrolle benannt:
## etwa Brecher, Hexer oder Belagerungsdämonen. Herkunft der Bilder: assets/QUELLEN.md.
const BILDER: String = "res://assets/marken/"
var marken: Dictionary[String, String] = {
	"soldaten": BILDER + "soldaten.png", "bogenschuetzen": BILDER + "bogenschuetzen.png", "reiter": BILDER + "reiter.png",
	"fussvolk": BILDER + "brecher.png", "fernkampf": BILDER + "hexer.png", "schnelle": BILDER + "imp.png",
	SimWerte.KATAPULTE: BILDER + "katapulte.png", "belagerung": BILDER + "belagerungsdaemon.png",
	SimWerte.MAGIER: BILDER + "magier.png", SimWerte.PRIESTER: BILDER + "priester.png",
	"unterstuetzung": BILDER + "beschwoerer.png", "flieger": BILDER + "flugdaemon.png",
	SimWerte.GREIFENREITER: BILDER + "greifenreiter.png", "kirche": "",
	"mauer": BILDER + "mauer.png", "stellung": BILDER + "stellung.png", "turm": BILDER + "turm.png",
	"offizier": BILDER + "offizier.png", "legende": BILDER + "legende.png",
	SimWerte.DORF: BILDER + "dorf.png", SimWerte.STADT: BILDER + "stadt.png", SimWerte.GESTUET: BILDER + "gestuet.png",
	SimWerte.KLOSTER: BILDER + "kloster.png", SimWerte.MAGIERSCHULE: BILDER + "magierschule.png",
	SimWerte.GREIFENHORST: BILDER + "greifenhorst.png",
}
