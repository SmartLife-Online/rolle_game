class_name SimWerte
extends RefCounted
## Startwerte des Zahlenmodells. Alle Regeln lesen ihre Zahlen von hier.
##
## Einheiten: Zeit in Spieltagen, Kräfte in Stärkepunkten (die Truppen eines
## Abschnitts beginnen mit 100), der Zustand einer Linie läuft von 100 bis 0.
## Index von Feldern mit vier Werten: 0 = Verteidigungseinsatz, 1 bis 3 = Höllentiefe.

# --- Front --------------------------------------------------------------

const BASIS: String = "Basis"
## Bis zu sechs Wegtage zwischen Linien, dazu je einer zu beiden Siedlungen.
const MAX_WEGTAGE: int = 8
const LINIEN: Array = [["A1L1", "A1L2"], ["A2L1", "A2L2"], ["A3L1", "A3L2"]]
const DORF: String = "Dorf"
const STADT: String = "Stadt"
const GESTUET: String = "Gestüt"
const KIRCHENDORF: String = "Kirchendorf"
const KLOSTER: String = "Kloster"
const MAGIERSCHULE: String = "Magierschule"
const GREIFENHORST: String = "Greifenhorst"
const SIEDLUNGEN: Dictionary[String, String] = {
	DORF: "A1L1", STADT: "A1L2", GESTUET: "A1L2",
	KIRCHENDORF: "A2L1", KLOSTER: "A2L2", MAGIERSCHULE: "A3L1", GREIFENHORST: "A3L2",
}
const KIRCHENSIEDLUNGEN: Array[String] = [KIRCHENDORF, KLOSTER, MAGIERSCHULE, GREIFENHORST]
const ERTRAG: Dictionary[String, float] = {
	DORF: 4.0, STADT: 8.0, GESTUET: 0.0, KIRCHENDORF: 4.0, KLOSTER: 0.0, MAGIERSCHULE: 0.0, GREIFENHORST: 0.0,
}
## Ortslagen in Wegtagen. Der Flug folgt der Luftlinie, auch bei gesperrten Wegen.
const LAGEN: Dictionary[String, Vector2] = {
	"Portal1": Vector2(0, -3), "Portal2": Vector2(2, -3), "Portal3": Vector2(4, -3),
	"Aufmarsch1": Vector2(0, -1), "Aufmarsch2": Vector2(2, -1), "Aufmarsch3": Vector2(4, -1),
	"A1L1": Vector2(0, 0), "A2L1": Vector2(2, 0), "A3L1": Vector2(4, 0),
	"A1L2": Vector2(0.5, 0.8), "A2L2": Vector2(2, 1), "A3L2": Vector2(3.5, 0.8),
	DORF: Vector2(-0.6, 0.8), KIRCHENDORF: Vector2(1.4, 0.8), MAGIERSCHULE: Vector2(4.6, 0.8),
	STADT: Vector2(0, 1.6), GESTUET: Vector2(0.7, 1.7), KLOSTER: Vector2(2, 2),
	GREIFENHORST: Vector2(3.8, 1.7), BASIS: Vector2(2, 2.1),
}
## Jeder Weg gilt in beiden Richtungen.
const WEGE: Array = [
	[DORF, SIEDLUNGEN[DORF], 1], [STADT, SIEDLUNGEN[STADT], 1], [GESTUET, SIEDLUNGEN[GESTUET], 1],
	[KIRCHENDORF, SIEDLUNGEN[KIRCHENDORF], 1], [KLOSTER, SIEDLUNGEN[KLOSTER], 1],
	[MAGIERSCHULE, SIEDLUNGEN[MAGIERSCHULE], 1], [GREIFENHORST, SIEDLUNGEN[GREIFENHORST], 1],
	["Portal1", "Aufmarsch1", 2], ["Portal2", "Aufmarsch2", 2], ["Portal3", "Aufmarsch3", 2],
	["Aufmarsch1", "A1L1", 1], ["Aufmarsch2", "A2L1", 1], ["Aufmarsch3", "A3L1", 1],
	["A1L1", "A2L1", 2], ["A2L1", "A3L1", 2],
	["A1L1", "A1L2", 1], ["A2L1", "A2L2", 1], ["A3L1", "A3L2", 1],
	["A1L2", "A2L2", 2], ["A2L2", "A3L2", 2],
	[BASIS, "A1L2", 2], [BASIS, "A2L2", 2], [BASIS, "A3L2", 2],
]
const START_TRUPPS: int = 9
const TEMPO: float = 1.0
## Rollen im Dreieck: Jede schlägt die nächste, die letzte die erste. Fußvolk
## schlägt Schnelle, Schnelle schlagen Fernkampf, Fernkampf schlägt Fußvolk.
## Bei den Dämonen sind das Brecher, Imps und Hexer.
const KERNROLLEN: Array[String] = ["fussvolk", "schnelle", "fernkampf"]
## Feste Positionen im Lagebild, auch für noch inaktive Rollen.
const ROLLEN: Array[String] = ["fussvolk", "schnelle", "fernkampf", "belagerung", "unterstuetzung", "flieger"]
const KERNARTEN: Array[String] = ["soldaten", "bogenschuetzen", "reiter"]
const MAGIER: String = "magier"
const PRIESTER: String = "priester"
const GREIFENREITER: String = "greifenreiter"
const SPEZIALORTE: Dictionary[String, String] = {MAGIER: MAGIERSCHULE, PRIESTER: KLOSTER, GREIFENREITER: GREIFENHORST}
const KATAPULTE: String = "katapulte"
## Eigene Arten mit ihrer Rolle, in der Reihenfolge der Produktion reihum.
const ARTEN: Dictionary[String, String] = {"soldaten": "fussvolk", "bogenschuetzen": "fernkampf",
		"reiter": "schnelle", KATAPULTE: "belagerung", MAGIER: "fernkampf", PRIESTER: "unterstuetzung", GREIFENREITER: "flieger"}
## Flüchtlinge und Befreite sind Soldaten.
const SOLDATEN: String = "soldaten"
const REITER: String = "reiter"
## Die zweite Rolle bekommt mindestens und höchstens diesen Teil dessen, was
## die Leitrolle übrig lässt. Den Rest teilen die übrigen Rollen (Fuerst.mische).
const REST_MIN: float = 1.0 / 3.0
const REST_MAX: float = 2.0 / 3.0
## Die Leitrolle braucht mehr als diesen Anteil, damit sie bei jeder Verteilung
## des Rests die größte Rolle bleibt.
const LEITROLLE_MIN: float = REST_MAX / (1.0 + REST_MAX)
## Auf so viele Stärkepunkte genau sehen die Menschen ein Heer im Aufmarschraum.
const SICHT_RUNDUNG: float = 10.0
## Absolute Toleranz in Erz beim Bezahlen eines Produktionsstarts.
const ERZ_TOLERANZ: float = 1e-9
## Kleinere Unterschiede der Linienpunkte durch Konter nennt der Kampfbericht nicht.
const KONTER_BERICHT_MINIMUM: float = 0.05
## Ereignisse des Kampfberichts (Welt.bericht).
## "offizier" nennt als Wert die Nummer des Offiziers, der beim Fall wieder in Ketten kommt.
const BERICHT_ARTEN: Array[String] = ["sturm", "durchbruch", "fall", "mauer", "konter", "siedlung", "verschleppt",
		"offizier", "gesinnung", "gewinn", "beschuss", "schaden", "stellung",
		"heilung", "magierverlust", "beschwoerung", "unterbunden", "turm", "flugschaden", "vorwarnung", "legendenschutz", "legendenfall"]
var abschnitte: int = LINIEN.size()
var linien_je_abschnitt: int = LINIEN[0].size()
var nachbarn: Dictionary[String, Dictionary] = {}
var reisezeit: bool = true
var bot_verlegt: bool = true
## So viele Tage hält eine Linie, wenn Druck und Verteidigung gleich stark sind.
var haltetage_bei_gleichstand: float = 14.0
## Wie stark das Kräfteverhältnis den täglichen Verlust verschärft.
var verlust_exponent: float = 1.5
## Truppen je Abschnitt zu Beginn. Den ersten Abschnitt hält der Spieler,
## die übrigen die Kirche.
var start_truppen: float = 100.0
## Anteil des Linienverlusts, der zugleich als Truppenverlust (in Prozent) abgeht.
var verschleiss_truppen: float = 0.15
## Aus: alte Befestigung je Abschnitt mit täglichem Verfall (Referenz T56).
var befestigungen: bool = true
const MAUER_TAGE: int = 2
const MAUER_PUNKTE: Array[float] = [0.0, 20.0, 35.0, 50.0]
const MAUER_PLAETZE: Array[int] = [0, 2, 4, 6]
const MAUER_FAKTOR: float = 1.5
const REPARATUR_JE_ERZ: float = 5.0
const MAUER_ARTEN: Array[String] = ["bogenschuetzen", MAGIER, SOLDATEN, PRIESTER]
## Index der bisherigen Stufe, 0 für Neubau.
var mauer_kosten: Array[int] = [10, 15, 20]
## Zustandspunkte je Druckpunkt der Brecher.
var brecher_schaden: float = 0.1
var flieger: bool = true
var legenden: bool = true
const LEGENDE: String = "Alvar"
const LEGENDEN_TEMPO: float = 2.0
const SCHUTZTAGE: int = 2
var legenden_staerke: float = 8.0
var legenden_chance: Array[float] = [0.0, 0.01, 0.02, 0.03]
var greifenreiter_erz: float = 5.0
const GREIFENREITER_TEMPO: float = 3.0
const TURM_ARTEN: Array[String] = [GREIFENREITER, "bogenschuetzen", MAGIER]
const TURM_FAKTOR: float = 1.5
## Zusätzlicher Anteil am normalen Tagesverschleiß bei reinem Flugdämonendruck.
var flugverschleiss: float = 1.0
var magie: bool = true
var magier_erz: float = 5.0
var priester_erz: float = 5.0
const MAGIER_TEMPO: float = 2.0
const MAGIER_VERLUST: float = 0.5
const PRIESTER_FAKTOR: float = 0.5
const HEILUNG: float = 1.0
const BESCHWOERUNG: float = 0.2
var belagerung: bool = true
var belagerungsdaemon_schaden: float = 0.2
var werkstatt_erz: float = 10.0
var katapult_erz: float = 5.0
const KATAPULT_TEMPO: float = 0.5
## Abzug je gewichteten Stärkepunkt auf der Stellung.
var beschuss: float = 0.25
const STELLUNG_PLAETZE: Array[int] = [0, 1, 2, 3]
const STELLUNG_ARTEN: Array[String] = [KATAPULTE]
var befestigung_verfall_je_tag: float = 0.02
## Truppenverlust, wenn eine Linie fällt. Die Befestigung der Linie geht ganz verloren.
var rueckzug_verlust: float = 0.25
## Eine Linie bricht: Chance je Tag und Abschnitt, mal Druck durch Verteidigung.
## Jeder Sturm bricht die Linie sofort. Nur bei einem Durchbruch gibt es einen
## Verteidigungseinsatz (Spielkonzept, Abschnitt 4).
var durchbruch_chance: float = 0.07
var durchbruch_dauer: int = 5
## Zusätzlicher Verlust je Tag, solange der Durchbruch offen ist.
var durchbruch_verlust: float = 8.0
const FELD: String = "feld"
const RESERVE: String = "reserve"
var haltung: bool = true
var reserve_je_punkt: float = 2.0
var reserve_untergrenze: float = 0.5

# --- Arten, Konter und Sicht (Plan 4d) -------------------------------------

## Aus: Jede Rolle zählt gegen jede einfach. Die Mischung der Dämonen bleibt.
var konter: bool = true
## Die Paarungen im Dreieck bleiben auch bei Versuchen mit anderen Faktoren gleich.
const KONTER_STARK: float = 2.0
const KONTER_SCHWACH: float = 0.5
var konter_stark: float = KONTER_STARK
var konter_schwach: float = KONTER_SCHWACH
## Wegtage je Tag.
var reiter_tempo: float = 2.0
## Erz, das ein Trupp Reiter beim Produktionsstart zusätzlich zur Versorgung kostet.
var reiter_erz: float = 5.0
## Aus: Die Menschen sehen Heer, Mischung und Portale vor jeder Linie genau.
var sicht: bool = true
## Anteil der Leitrolle am Druck eines Abschnitts: der Mittelwert und wie weit
## er bei jedem Schub nach oben oder unten davon abweichen kann.
var leitrolle_anteil: float = 0.6
var leitrolle_streuung: float = 0.1
## Wie oft der Fürst bei einem Schub seiner Neigung folgt, je Persönlichkeit:
## aggressiv, listig, geduldig. Sonst wählt er die Leitrolle gleichverteilt.
var fuerst_neigung: Array[float] = [0.5, 0.5, 0.5]

# --- Dämonen und Fürst --------------------------------------------------

var grunddruck: float = 78.0
## Die Dämonen werden in Schüben stärker, mit Atempausen dazwischen.
var schub_intervall: int = 8
var schub_wachstum: float = 0.12
var aufmarsch_je_tag: float = 10.0
var aufmarsch_max: float = 150.0
var sturm_minimum: float = 20.0
## Ein Aufmarsch dieser Größe gilt dem Fürsten als stark genug zum Sturm.
var sturm_ziel: float = 60.0
var sturm_dauer: int = 3
## Zusätzlicher Druck je Sturmtag als Anteil des Aufmarschs.
var sturm_wirkung: float = 0.5
var portal_druck: float = 28.0
var portal_kosten: float = 10.0
var fuerst_budget_start: float = 8.0
var fuerst_budget_je_tag: float = 1.0
var max_portale: int = 3
## Der Fürst kennt die Aufstellung der Menschen nur mit dieser Verzögerung.
var fuerst_verzoegerung: int = 2

# --- Bremsende Regeln (Spielkonzept, Abschnitt 5) ------------------------

## Eine kürzere Front hält besser: Verteidigung je zurückgezogener Linie.
var bremse_kurze_front: bool = true
var kurze_front_bonus: float = 0.15
## Flüchtlinge aus gefallenen Gebieten werden zu Rekruten.
var bremse_fluechtlinge: bool = true
var fluechtlinge_rekruten: float = 15.0
## Ein Fürst, der deutlich führt, muss Kräfte gegen seine Rivalen abziehen.
var bremse_rivalen: bool = true
## Er führt deutlich, wenn mehr Linien gefallen sind als erwartet plus dieser Vorsprung.
var rivalen_vorsprung: float = 1.0
var rivalen_tage_je_linie: float = 14.0
var rivalen_abzug: float = 0.25

# --- Befreite Gefallene (Spielkonzept, Abschnitte 4 und 10) ---------------

## Aus: kein Einsatz befreit jemanden. Ohne das Gefangenenmodell gibt es dann auch keinen Vorrat.
var befreite_aktiv: bool = true
## Nur ohne das Gefangenenmodell: Mit jeder gefallenen Linie wächst der Vorrat
## Gefangener in der Hölle um so viele Stärkepunkte.
var gefangene_je_linie: float = 20.0
## Anteil des Vorrats, den ein erfolgreicher Einsatz in der Hölle befreit, je Tiefe.
var befreiung_anteil: Array[float] = [0.0, 0.2, 0.35, 0.5]

# --- Gefangene und Budget des Fürsten (Plan 4d) ---------------------------

## Aus: die Regeln aus T59. Gefangene und Befreite zählen dann in Stärkepunkten,
## jede gefallene Linie bringt gefangene_je_linie, Befreite kommen als Trupp
## an die Front, und das Budget des Fürsten wächst fest.
var gefangene_aktiv: bool = true
## Menschen, die zu Beginn aus dem bisherigen Krieg in der Hölle liegen.
var gefangene_start: float = 5000.0
## So viele Menschen entsprechen beim Verschleppen einem Stärkepunkt Truppen.
var menschen_je_staerke: float = 10.0
## Anteil der noch nicht Evakuierten, den die Dämonen an jedem Tag mit
## Durchbruchsschaden verschleppen.
var durchbruch_verschleppt: float = 0.05
## Anteil des Rückzugsverlusts eigener und kirchlicher Truppen, der in Ketten gerät.
var rueckzug_gefangen: float = 0.5
## Das Budget wächst je Tag um fuerst_budgettakt() mal
## (fester Anteil + variabler Anteil × Gefangene / gefangene_start).
var fuerst_budget_fest: float = 0.6
var fuerst_budget_variabel: float = 0.5
## Versorgung, die ein befreiter Mensch bei der Rückkehr des Helden bringt.
var versorgung_je_befreitem: float = 0.02

# --- Geister (Plan 4d) ------------------------------------------------------

## Aus: Kein Einsatz findet einen Offizier, und der Zufall der Welt gibt dafür keine Zahl her.
var geister: bool = true
## Chance eines erfolgreichen Bot-Einsatzes in der Hölle auf einen Offizier in Ketten, je Tiefe.
var offizier_chance: Array[float] = [0.0, 0.1, 0.17, 0.3]
## Um diesen Anteil zählen alle eigenen Trupps am Ort eines Offiziers stärker, auch in der Reserve.
var offizier_bonus: float = 0.2
## Wegtage je Tag.
var offizier_tempo: float = 2.0

# --- Kirche -------------------------------------------------------------

var kirche_reserve_start: float = 40.0
var kirche_nachschub_je_tag: float = 1.0
var kirche_schritt: float = 10.0
var kirche_intervall: int = 2
## So viele Tage vorher kündigt die Kirche einen Abzug an.
var kirche_abzug_vorlauf: int = 2

# --- Rückhalt und Gerettete ---------------------------------------------

var rueckhalt_start: float = 50.0
var rueckhalt_linie_faellt: float = 6.0
var kraft_rueckhalt: float = 0.375
## Unter dieser Schwelle greift die Kirche zu indirekten Mitteln.
var rueckhalt_schwelle: float = 30.0
var gerettete_je_rueckhalt: float = 400.0
var bitte_kosten: float = 15.0
var bitte_staerke: float = 20.0
## Menschen vor jeder Linie eines Abschnitts, die noch in Sicherheit müssen.
var bevoelkerung_je_zone: Array[float] = [4000.0, 3000.0]
var evakuierung_je_tag: float = 0.08
var evakuierung_mit_held: float = 2.0

# --- Versorgung ---------------------------------------------------------

var siedlungen: bool = true
var gesinnung: bool = true
const GESINNUNG_EIGEN: float = 100.0
const GEWINNSCHWELLE: float = 50.0
var gesinnung_kirche: float = 35.0
## Punkte bei vollem Schutz, je zusätzlich gerettetem Menschen und je neuem Durchbruch.
var gesinnung_schutz: float = 6.0
var gesinnung_rettung: float = 0.05
var gesinnung_durchbruch: float = 5.0
var rueckhalt_gewinn: float = 5.0
const BOT_GEWINN_VORSPRUNG: float = 1.0
## Aus: gleich viel Nachschub als Erz, aber unabhängig vom gehaltenen Gebiet.
var versorgung_aktiv: bool = true
var versorgung_je_abschnitt: float = 4.0
## Anteil des Gebiets, der hinter der jeweiligen Linie noch Versorgung liefert.
var gebiet_anteil: Array[float] = [1.0, 0.6]
var versorgung_bei_misstrauen: float = 0.7
var einheit_kosten: float = 40.0
var einheit_staerke: float = 12.0
var produktion_tage: int = 3

# --- Energie und Erz (Spielkonzept, Abschnitt 10) --------------------------
# Zwei getrennte Währungen: Energie gehört dem Helden und bezahlt Stufen und
# Übergänge, Erz gehört der Basis und bezahlt Befestigung. Beute ist beides,
# solange der Held es im Einsatz trägt.

## Beute eines Einsatzes in der Hölle je Tiefe, Energie und Erz zusammen. Sie
## wächst mit der Tiefe schneller als die Dauer, damit sich Risiko lohnt:
## Je besser der Spieler, desto öfter geht er in Tiefe 3.
var beute: Array[float] = [0.0, 8.0, 32.0, 70.0]
var beute_streuung: float = 0.25
## Anteil der vollen Beute je Einsatzart. Wer stört oder ein Portal schließt, sammelt nebenbei.
var beute_anteil: Dictionary[String, float] = {"energie": 1.0, "nachschub": 0.5, "portal": 0.3, "fuerst": 0.0}
## Anteil der Beute, mit dem der Held nach einem Misserfolg zurückkehrt.
var misserfolg_beute: float = 0.4
## Energie, die ein ganz gehaltener Verteidigungseinsatz dem Helden bringt,
## bewusst weniger als die Energie aus einem Einsatz in der Hölle. Erz und
## Gegenstände bringt nur die Hölle. Im Spiel wächst sie mit der gehaltenen
## Zeit. Im Bot-Lauf mindern Misserfolg und Tod sie wie die Beute der Hölle.
var verteidigung_energie: float = 2.0
var befestigung_je_erz: float = 4.0
var uebergang_kosten: Array[float] = [0.0, 0.0, 3.0, 8.0]

# --- Held ---------------------------------------------------------------

const HELD_ATTRIBUTPUNKTE_JE_STUFE: int = 2
## Gilt ohne die Regeln des Kerns. Mit ihnen zählen held_talentpunkt_erste_stufe und held_talentpunkt_abstand.
const HELD_TALENTPUNKTE_JE_STUFE: int = 1
## Begrenzt bei konstantem Preis die Zahl der Käufe je Energieeinheit im Bot-Lauf.
const KRAFT_MIN_KOSTEN: float = 0.01
## Absolute Toleranz in Energieeinheiten beim Bezahlen eines Aufstiegs.
const KRAFT_ENERGIE_TOLERANZ: float = 1e-9

## Zweige der Talente mit der Zahl ihrer Talente. Der Held wählt sie in der
## Reihenfolge des Zweigs, jedes für einen Talentpunkt. Namen, Beschreibung
## und Wirkung im Kampf stehen in kampf_probe/kampf_werte.gd und held_werte.gd.
var held_talente_je_zweig: Dictionary[String, int] = {"klinge": 5, "bollwerk": 5, "hoellenmacht": 5}
## Eigene Energie für die erste Stufe und Mehrkosten je weiterer Stufe.
var kraft_kosten: float = 2.3
var kraft_kostenanstieg: float = 0.4
var held_verteidigung: float = 40.0
var kraft_verteidigung: float = 0.02
var verteidigung_reparatur: float = 25.0
## Je Heldenstufe: Erfolg absolut höher, Tod relativ seltener.
var kraft_erfolg: float = 0.0075
var kraft_tod: float = 0.012
var tod_energie_verlust: float = 0.2
## Wer stirbt, trägt einen zufälligen Teil der Beute (im Mittel die Hälfte) und verliert davon diesen Anteil.
var tod_beute_verlust: float = 0.5
var tod_regeneration: Array[int] = [1, 1, 2, 3]
var portal_tage: int = 2
var portal_tiefe: int = 2
var fuerst_tage: int = 3
var nachschub_wirkung: Array[float] = [0.0, 0.35, 0.55, 0.75]
var artefakt_chance: float = 0.35
var taten_fuer_sieg: int = 9
## Endkampf um den Thron, wenn die letzte Linie eines Abschnitts fällt.
var endkampf_geschwaecht: float = 0.6
const ENDKAMPF_MAX: float = 0.95
var endkampf_abnahme: float = 0.15
var endkampf_wiederherstellung: float = 40.0

# --- Ausrüstung (Spielkonzept, Abschnitt 6) -------------------------------
# Aufbau, Erzeugung und Prüfung eines Gegenstands stehen in sim/gegenstand.gd.

## Die Höllentiefen 1 bis 3, in denen Gegenstände liegen.
const GEGENSTAND_TIEFEN: int = 3
## Plätze der Ausrüstung mit den Attributen, auf die ein Gegenstand dort Boni trägt.
const GEGENSTAND_PLAETZE: Dictionary[String, Array] = {
	"waffe": ["staerke", "macht"],
	"ruestung": ["zaehigkeit", "staerke"],
	"helm": ["zaehigkeit", "macht"],
	"amulett": ["staerke", "zaehigkeit", "macht"],
}
## Seltenheiten mit der Zahl ihrer Boni. Zwei Boni dürfen dasselbe Attribut treffen.
const GEGENSTAND_SELTENHEITEN: Dictionary[String, int] = {"gewoehnlich": 1, "selten": 2, "aussergewoehnlich": 3}
## Grundwert und fester Bonus der gewöhnlichen Startgegenstände wirken auf dasselbe Attribut.
const GEGENSTAND_ATTRIBUT: Dictionary[String, String] = {
	"waffe": "staerke", "ruestung": "zaehigkeit", "helm": "zaehigkeit", "amulett": "macht",
}
const STARTBONUS: Dictionary[String, int] = {"waffe": 2, "ruestung": 1, "helm": 1, "amulett": 2}
var gegenstand_schaden: float = 1.0 / 3.0
var gegenstand_leben: float = 1.0 / 6.0
## Kleinste und größte Punktzahl eines Bonus je Güte, Güte 1 zuerst.
const GEGENSTAND_SPANNEN: Array[Vector2i] = [
	Vector2i(1, 2), Vector2i(1, 3), Vector2i(2, 3), Vector2i(2, 4),
	Vector2i(3, 4), Vector2i(3, 5), Vector2i(4, 5), Vector2i(4, 6),
	Vector2i(5, 6), Vector2i(5, 7), Vector2i(6, 7), Vector2i(6, 8),
	Vector2i(7, 8), Vector2i(7, 9), Vector2i(8, 9), Vector2i(8, 10),
	Vector2i(9, 10), Vector2i(9, 11), Vector2i(10, 11), Vector2i(10, 12), Vector2i(11, 12),
]

## Aus: Kein Gegenstand entsteht, und angelegte Ausrüstung wirkt nicht auf die Kraft.
var ausruestung_aktiv: bool = true
## Güte: Tiefe 1 beginnt in Reihe 0 bei Güte 1. Jede weitere Tiefe liegt so viele
## Güten höher, und nach je so vielen Reihen folgt die nächste, bis zur höchsten der Tabelle.
var gegenstand_guete_je_tiefe: int = 2
var gegenstand_reihen_je_guete: int = 2
## Chance eines Gegenstands auf diese Seltenheit, der Rest ist gewöhnlich.
var gegenstand_chance_selten: float = 0.3
var gegenstand_chance_aussergewoehnlich: float = 0.1
## Zahlenmodell: Chance des Bots auf einen Gegenstand je erfolgreichem Einsatz in
## der Hölle und die Reihe, aus der er dort stammt, je Tiefe.
var gegenstand_chance: Array[float] = [0.0, 0.3, 0.45, 0.6]
var gegenstand_reihe: Array[int] = [0, 2, 2, 2]
## Zahlenmodell: So viel Kraft, also Heldenstufen, bringt ein Bonuspunkt angelegter
## Ausrüstung. Ein Bonuspunkt zählt wie ein Attributpunkt, eine Stufe bringt
## HELD_ATTRIBUTPUNKTE_JE_STUFE davon.
var ausruestung_kraft_je_punkt: float = 1.0 / HELD_ATTRIBUTPUNKTE_JE_STUFE

# --- Account-Stufe ------------------------------------------------------
# Platzhalter für die Freischaltungen: Startvorrat, Kraft, günstigere Übergänge.

var max_stufe: int = 8
## Je Account-Stufe beginnt der Held mit so viel Energie mehr und die Basis mit so viel Erz.
var stufe_energie: float = 12.0
var kraft_je_account_stufe: float = 2.0
var stufe_uebergang_rabatt: float = 0.08

var start_energie_held: float = 10.0
var max_tage: int = 200

# --- Kern des Spiels ----------------------------------------------------

## Schalter der neuen Regeln (Plan 4c, Kern). Das Spiel läuft immer mit ihnen,
## seine Werte liefert fuer_spiel(). Das Zahlenmodell rechnet ohne sie, denn der
## Bot kennt sie nicht. In sim/lauf.gd gilt der Schalter nur für "untaetig".
var kern: bool = false

var hoelle_spalten: int = 12
var hoelle_reihen: int = 8
var stockwerke: int = 21
var stockwerke_je_tiefe: int = 7
var stockwerk_faktor: float = 1.5
## Maßstab des Helden im Kern. Stufen wirken aufeinander, Punkte addieren sich.
var held_stufenzuwachs: float = 0.045
var held_punktanteil: float = 0.02
var held_erste_kosten: float = 4.6
var held_kostenzuwachs: float = 0.05
## Den ersten Talentpunkt bringt diese Heldenstufe, jeden weiteren die Stufe im festen Abstand danach.
var held_talentpunkt_erste_stufe: int = 2
var held_talentpunkt_abstand: int = 3
## Grenzen relativ zur mittleren Raumstärke auf Augenhöhe.
var gefahr_mittel: float = 0.8
var gefahr_hoch: float = 1.2
var gefahr_sehr_hoch: float = 1.6
## Erz und Gefangene wachsen linear, je Stockwerk um diesen Anteil des Startwerts.
var stockwerk_front_zuwachs: float = 0.1
## So viele bisherige Heldenstufen zählt ein Stockwerk Augenhöhe an der Front und am Thron.
var front_stufen_je_stockwerk: float = 5.0
## Die Front des Kerns entscheidet schneller (T110). Diese Werte ersetzen mit Schalter
## haltetage_bei_gleichstand, durchbruch_chance und fuerst_budget_je_tag. Die Takte sind
## dichter, damit die kürzere Welt ähnlich viele Durchbrüche und Portale bringt.
var kern_haltetage: float = 6.5
var kern_durchbruch_chance: float = 0.14
var kern_fuerst_budget_je_tag: float = 1.4
const KERN_ERSATZ: Dictionary[String, String] = {
	"haltetage_bei_gleichstand": "kern_haltetage",
	"durchbruch_chance": "kern_durchbruch_chance",
	"fuerst_budget_je_tag": "kern_fuerst_budget_je_tag",
}

# --- Bot ----------------------------------------------------------------
# Wie der Bot den Spieler spielt. Er bewertet Einsätze in Linienpunkten je
# Spieltag: wie viel Zustand der Front ein Einsatz voraussichtlich bewahrt,
# geteilt durch die erwarteten Tage samt Regeneration nach einem Tod.

## Anteil der Beute aus der Hölle, den der Bot als Erz für die Front sammelt.
## Der Rest ist Energie für den Helden. Im Spiel bringt jeder Raum Energie,
## manche zusätzlich Erz. Das mittlere Verhältnis ergibt sich aus hoelle_energie_je_staerke,
## hoelle_erz_chance und hoelle_erz_je_staerke in kampf_probe/kampf_werte.gd.
var bot_anteil_front: float = 0.6
## Wert eines Punkts Befestigung in Linienpunkten über seine Lebensdauer.
## Eine Einheit Beute ist so viel wert, mal befestigung_je_erz.
var bot_staerkewert: float = 0.2
## Wert einer Tat auf dem Weg zum Sieg und eines Sieges.
var bot_tatwert: float = 6.0
var bot_siegwert: float = 400.0
## So lange drückt ein offenes Portal nach Schätzung des Bots noch.
var bot_portal_resttage: float = 14.0
## Ab so wenigen Tagen bis zum Fall einer letzten Linie bittet der Bot die Kirche um Hilfe.
var bot_bitte_ab_tagen: float = 3.0
## Wie sicher der Bot die beste Option wählt (siehe Entscheider).
var bot_schaerfe: float = 10.0

# --- Spielerprofile -----------------------------------------------------


class Profil:
	var name: String
	## Erfolgschance eines Einsatzes, wenn der Held ihn überlebt.
	var erfolg: Array[float]
	var tod: Array[float]
	var endkampf: float
	var fuerst: float

	func _init(profil_name: String, profil_erfolg: Array[float], profil_tod: Array[float],
			profil_endkampf: float, profil_fuerst: float) -> void:
		name = profil_name
		erfolg = profil_erfolg
		tod = profil_tod
		endkampf = profil_endkampf
		fuerst = profil_fuerst


var profile: Dictionary[String, Profil] = {
	"schwach": Profil.new("schwach", [0.75, 0.80, 0.65, 0.45], [0.12, 0.28, 0.45, 0.65], 0.30, 0.10),
	"mittel": Profil.new("mittel", [0.85, 0.88, 0.78, 0.62], [0.08, 0.20, 0.35, 0.50], 0.45, 0.20),
	"stark": Profil.new("stark", [0.93, 0.95, 0.88, 0.78], [0.05, 0.12, 0.24, 0.38], 0.60, 0.35),
}


## Die Werte des Spiels: die Startwerte mit den Regeln des Kerns.
static func fuer_spiel() -> SimWerte:
	var werte := SimWerte.new()
	werte.kern = true
	return werte


func haltetage() -> float:
	return kern_haltetage if kern else haltetage_bei_gleichstand


func chance_durchbruch() -> float:
	return kern_durchbruch_chance if kern else durchbruch_chance


func fuerst_budgettakt() -> float:
	return kern_fuerst_budget_je_tag if kern else fuerst_budget_je_tag


## Leer, wenn die Werte der Front mit den Regeln des Kerns gelten.
func pruefe_kernfront(aenderungen: Dictionary[String, Variant] = {}) -> String:
	var tage: float = aenderungen.get("kern_haltetage", kern_haltetage)
	if not is_finite(tage) or tage <= 0.0 or not is_finite(100.0 / tage):
		return "kern_haltetage muss positiv sein, nicht %s." % tage
	for name_wert: String in ["kern_durchbruch_chance", "kern_fuerst_budget_je_tag"]:
		var wert: float = aenderungen.get(name_wert, get(name_wert))
		if not is_finite(wert) or wert < 0.0:
			return "%s braucht einen Wert ab 0, nicht %s." % [name_wert, wert]
	return ""


func bildtiefe(stockwerk: int) -> int:
	@warning_ignore("integer_division")
	return 1 + (stockwerk - 1) / stockwerke_je_tiefe


func massstab(stockwerk: int) -> float:
	return pow(stockwerk_faktor, stockwerk - 1)


func front_massstab(stockwerk: int) -> float:
	return 1.0 + (stockwerk - 1) * stockwerk_front_zuwachs


func pruefe_stockwerke(aenderungen: Dictionary[String, Variant] = {}) -> String:
	for name_wert: String in ["hoelle_spalten", "hoelle_reihen", "stockwerke", "stockwerke_je_tiefe"]:
		var zahl: int = aenderungen.get(name_wert, get(name_wert))
		var minimum: int = 2 if name_wert == "hoelle_reihen" else 1
		if zahl < minimum or zahl > 2147483647:
			return "%s muss zwischen %d und 2147483647 liegen, nicht %d." % [name_wert, minimum, zahl]
	var anzahl: int = aenderungen.get("stockwerke", stockwerke)
	var spalten: int = aenderungen.get("hoelle_spalten", hoelle_spalten)
	var reihen: int = aenderungen.get("hoelle_reihen", hoelle_reihen)
	# Selbst am äußersten Abstieg muss neben dem Weg Platz für die Geister bleiben.
	if (geister or legenden) and spalten < 2 + int(anzahl > 1):
		return "Zu wenige hoelle_spalten für Seitenräume: %d." % spalten
	@warning_ignore("integer_division")
	var seitlich: int = (spalten - 1) / 2
	if geister and ((spalten - 1) * reihen < anzahl or seitlich * reihen < anzahl - 1):
		return "Zu wenig Seitenräume für %d Offiziere bei hoelle_spalten=%d, hoelle_reihen=%d." % [anzahl, spalten, reihen]
	var je_tiefe: int = aenderungen.get("stockwerke_je_tiefe", stockwerke_je_tiefe)
	if anzahl > GEGENSTAND_SPANNEN.size():
		return "Für %d Stockwerke reichen %d Gegenstandsgüten nicht." % [anzahl, GEGENSTAND_SPANNEN.size()]
	if anzahl > GEGENSTAND_TIEFEN * je_tiefe:
		return "%d Stockwerke zu je %d pro Tiefe überschreiten die %d Tiefen." % [anzahl, je_tiefe, GEGENSTAND_TIEFEN]
	for platz: String in GEGENSTAND_PLAETZE:
		var bonus: int = STARTBONUS[platz]
		if bonus < GEGENSTAND_SPANNEN[0].x or bonus > GEGENSTAND_SPANNEN[0].y:
			return "Ungültiger Startbonus für %s: %d." % [platz, bonus]
	var faktor: float = aenderungen.get("stockwerk_faktor", stockwerk_faktor)
	var ende: float = pow(faktor, anzahl - 1)
	if not is_finite(faktor) or faktor <= 1.0 or not is_finite(ende) or ende <= 0.0:
		return "Ungültiger stockwerk_faktor %s für %d Stockwerke." % [faktor, anzahl]
	var energie: float = aenderungen.get("verteidigung_energie", verteidigung_energie)
	if energie < 0.0 or not is_finite(energie * ende):
		return "Ungültige verteidigung_energie %s bei Maßstab %s." % [energie, ende]
	var stufen: float = aenderungen.get("front_stufen_je_stockwerk", front_stufen_je_stockwerk)
	if stufen <= 0.0 or not is_finite(stufen * anzahl):
		return "Ungültige front_stufen_je_stockwerk %s." % stufen
	var abzug: float = aenderungen.get("kraft_rueckhalt", kraft_rueckhalt)
	if abzug < 0.0 or not is_finite(abzug * stufen * anzahl):
		return "Ungültiger kraft_rueckhalt %s bei %s Stufen je Stockwerk." % [abzug, stufen]
	for name_wert: String in ["held_stufenzuwachs", "held_punktanteil", "held_kostenzuwachs",
			"gegenstand_schaden", "gegenstand_leben"]:
		var anteil: float = aenderungen.get(name_wert, get(name_wert))
		if not is_finite(anteil) or 1.0 + anteil <= 1.0 or anteil > 1.0:
			return "Ungültiger Anteil %s = %s (über 0 bis 1)." % [name_wert, anteil]
	var kosten: float = aenderungen.get("held_erste_kosten", held_erste_kosten)
	if not is_finite(kosten) or kosten < KRAFT_MIN_KOSTEN:
		return "Ungültige held_erste_kosten %s." % kosten
	for name_wert: String in ["held_talentpunkt_erste_stufe", "held_talentpunkt_abstand"]:
		var stufe: int = aenderungen.get(name_wert, get(name_wert))
		if stufe < 1 or stufe > 2147483647:
			return "%s muss zwischen 1 und 2147483647 liegen, nicht %d." % [name_wert, stufe]
	var vorige: float = 0.0
	for name_wert: String in ["gefahr_mittel", "gefahr_hoch", "gefahr_sehr_hoch"]:
		var grenze: float = aenderungen.get(name_wert, get(name_wert))
		if not is_finite(grenze) or grenze <= vorige:
			return "%s muss größer als %s sein, nicht %s." % [name_wert, vorige, grenze]
		vorige = grenze
	var zuwachs: float = aenderungen.get("stockwerk_front_zuwachs", stockwerk_front_zuwachs)
	if not is_finite(zuwachs) or zuwachs <= 0.0 or not is_finite(zuwachs * anzahl):
		return "Ungültiger stockwerk_front_zuwachs %s." % zuwachs
	for feld: String in ["legenden_staerke", "offizier_bonus"]:
		var wert: float = aenderungen.get(feld, get(feld))
		if wert < 0 or (feld == "legenden_staerke" and wert == 0) or not is_finite(wert * (1.0 + zuwachs * (anzahl - 1))):
			return "Ungültiger Wert für %s: %s." % [feld, wert]
	return ""


func _init() -> void:
	for weg: Array in WEGE:
		var von: String = weg[0]
		var bis: String = weg[1]
		nachbarn.get_or_add(von, {})[bis] = weg[2]
		nachbarn.get_or_add(bis, {})[von] = weg[2]


func tempo(art: String) -> float:
	if art == KATAPULTE:
		return KATAPULT_TEMPO
	if art == GREIFENREITER:
		return GREIFENREITER_TEMPO
	if art == MAGIER:
		return MAGIER_TEMPO
	return reiter_tempo if art == REITER else TEMPO


## Erz, das der Produktionsstart dieser Art zusätzlich zur Versorgung kostet.
func erzkosten(art: String) -> float:
	if art == KATAPULTE:
		return katapult_erz
	if art == MAGIER:
		return magier_erz
	if art == PRIESTER:
		return priester_erz
	if art == GREIFENREITER:
		return greifenreiter_erz
	return reiter_erz if art == REITER else 0.0


func aktive_rollen(aenderungen: Dictionary[String, Variant] = {}) -> Array[String]:
	var rollen: Array[String] = KERNROLLEN.duplicate()
	if aenderungen.get("belagerung", belagerung):
		rollen.append("belagerung")
	if aenderungen.get("magie", magie):
		rollen.append("unterstuetzung")
	if aenderungen.get("flieger", flieger):
		rollen.append("flieger")
	return rollen


## Zeile greift Spalte an, Reihenfolge wie ROLLEN. Die härteren Konter
## gelten nur im Dreieck. Nur die Menschen kontern die eigene Belagerungs-
## und Fliegerrolle. Die Grundstärke der Unterstützung gehört nicht hierher.
static func ausgangsfaktoren(daemonen: bool, stark: float = KONTER_STARK, schwach: float = KONTER_SCHWACH) -> Array:
	return [
		[1.0, stark, schwach, 1.0, 1.0, 0.3],
		[schwach, 1.0, stark, 1.5, 1.5, 0.3],
		[stark, schwach, 1.0, 1.0, 1.0, 1.5],
		[1.5, 0.67, 1.0, 0.67 if daemonen else 1.5, 1.0, 0.45],
		[1.0, 0.67, 1.0, 1.0, 1.0, 1.0],
		[1.0, 1.0, 0.67, 1.5, 1.0, 0.4 if daemonen else 1.5],
	]


## Nur die aktiven Zeilen und Spalten abwechselnd auf Mittelwert 1
## skalieren. Positive Ausgangswerte erhalten dabei ihr Vorzeichen.
func normiere(rollen: Array[String], daemonen: bool) -> Array[PackedFloat64Array]:
	var matrix: Array[PackedFloat64Array] = _normiere(rollen, ausgangsfaktoren(daemonen, konter_stark, konter_schwach))
	if matrix.is_empty():
		push_error("Die Konterfaktoren für %s lassen sich nicht normieren." % [rollen])
	return matrix


static func _normiere(rollen: Array[String], basis: Array) -> Array[PackedFloat64Array]:
	var matrix: Array[PackedFloat64Array] = []
	var n: int = rollen.size()
	for rolle in rollen:
		var zeile := PackedFloat64Array()
		for ziel in rollen:
			zeile.append(basis[ROLLEN.find(rolle)][ROLLEN.find(ziel)])
		matrix.append(zeile)
	for schritt in 64:
		var spalten := PackedFloat64Array()
		spalten.resize(n)
		var fehler: float = 0.0
		for zeile in matrix:
			var summe: float = 0.0
			for faktor in zeile:
				summe += faktor
			fehler = maxf(fehler, absf(summe - n))
			for j in n:
				zeile[j] *= n / summe
				spalten[j] += zeile[j]
		for j in n:
			fehler = maxf(fehler, absf(spalten[j] - n))
			for zeile in matrix:
				zeile[j] *= n / spalten[j]
		if fehler < 1e-12:
			return matrix
	return []


## Auch die längste schleifenfreie Route muss als Anzahl Tage in einen
## 64-Bit-Integer passen. Auf der festen Karte ist jede Kante höchstens 2 lang.
static func gueltiges_tempo(wert: float) -> bool:
	return is_finite(wert) and wert > 0.0 and WEGE.size() * 2.0 / wert < float(0x7fffffffffffffff)


## Setzt kommagetrennte Zuweisungen "name=wert", Listen als "name=0/8/32/70".
## Erst wenn alle Werte zusammen gültig sind, übernimmt die Simulation sie.
func setze(zuweisungen: String) -> String:
	var aenderungen: Dictionary[String, Variant] = {}
	for zuweisung: String in zuweisungen.split(","):
		var fehler: String = _lies_zuweisung(zuweisung, aenderungen)
		if not fehler.is_empty():
			return fehler
	var fehler: String = _pruefe_ausruestungswerte(aenderungen)
	if not fehler.is_empty():
		return fehler
	fehler = _pruefe_mischungswerte(aenderungen)
	if not fehler.is_empty():
		return fehler
	if aenderungen.get("reserve_je_punkt", reserve_je_punkt) <= 0.0:
		return "reserve_je_punkt muss positiv sein."
	var grenze: float = aenderungen.get("reserve_untergrenze", reserve_untergrenze)
	if grenze < 0.0 or grenze > aenderungen.get("durchbruch_verlust", durchbruch_verlust):
		return "reserve_untergrenze muss zwischen 0 und durchbruch_verlust liegen."
	fehler = _pruefe_gefangenenwerte(aenderungen)
	if not fehler.is_empty():
		return fehler
	fehler = _pruefe_geisterwerte(aenderungen)
	if not fehler.is_empty():
		return fehler
	fehler = pruefe_gesinnung(aenderungen)
	if not fehler.is_empty():
		return fehler
	fehler = pruefe_kernfront(aenderungen)
	if not fehler.is_empty():
		return fehler
	if aenderungen.get("kern", kern):
		fehler = pruefe_stockwerke(aenderungen)
		if not fehler.is_empty():
			return fehler
		for ersetzt: String in KERN_ERSATZ:
			if aenderungen.has(ersetzt):
				return "%s wirkt mit den Regeln des Kerns nicht, dort gilt %s." % [ersetzt, KERN_ERSATZ[ersetzt]]
	if aenderungen.get("durchbruch_dauer", durchbruch_dauer) < 1:
		return "durchbruch_dauer braucht mindestens einen Tag."
	if aenderungen.get("abschnitte", abschnitte) != LINIEN.size() \
			or aenderungen.get("linien_je_abschnitt", linien_je_abschnitt) != LINIEN[0].size():
		return "Die feste Karte hat drei Abschnitte mit je zwei Linien."
	for name_wert: String in aenderungen:
		set(name_wert, aenderungen[name_wert])
	return ""


func _lies_zuweisung(zuweisung: String, aenderungen: Dictionary[String, Variant]) -> String:
	var teile: PackedStringArray = zuweisung.split("=")
	if teile.size() != 2:
		return "Erwartet name=wert, nicht %s" % zuweisung
	var name_wert: String = teile[0].strip_edges()
	var text: String = teile[1].strip_edges()
	if (get_script() as Script).get_script_constant_map().has(name_wert):
		return "%s ist eine Konstante und lässt sich nur in sim_werte.gd ändern" % name_wert
	if not name_wert in self:
		return "Unbekannter Wert: %s" % name_wert
	match typeof(get(name_wert)):
		TYPE_FLOAT:
			if not text.is_valid_float():
				return "%s braucht eine Zahl, nicht %s" % [name_wert, text]
			var zahl: float = text.to_float()
			if not is_finite(zahl):
				return "%s braucht eine endliche Zahl, nicht %s" % [name_wert, text]
			if name_wert == "kraft_kosten" and zahl < KRAFT_MIN_KOSTEN:
				return "kraft_kosten muss mindestens %s betragen." % KRAFT_MIN_KOSTEN
			if name_wert == "kraft_kostenanstieg" and zahl < 0.0:
				return "kraft_kostenanstieg braucht einen Zuwachs ab 0."
			if name_wert == "verteidigung_energie" and zahl < 0.0:
				return "verteidigung_energie braucht eine Menge ab 0."
			if name_wert in ["einheit_staerke", "start_truppen", "fluechtlinge_rekruten"] and zahl <= 0.0:
				return "%s braucht eine positive Stärke." % name_wert
			if name_wert == "bot_anteil_front" and (zahl < 0.0 or zahl > 1.0):
				return "bot_anteil_front braucht einen Anteil von 0 bis 1, nicht %s." % text
			if name_wert in ["konter_stark", "konter_schwach"] and zahl <= 0.0:
				return "%s braucht einen Faktor über 0, nicht %s." % [name_wert, text]
			if name_wert == "reiter_tempo" and not gueltiges_tempo(zahl):
				return "reiter_tempo braucht ein Tempo über 0, nicht %s." % text
			if name_wert in ["reiter_erz", "brecher_schaden", "belagerungsdaemon_schaden", "beschuss", "flugverschleiss"] and zahl < 0.0:
				return "%s braucht eine Menge ab 0, nicht %s." % [name_wert, text]
			if name_wert in ["werkstatt_erz", "katapult_erz", "magier_erz", "priester_erz", "greifenreiter_erz"] and zahl <= ERZ_TOLERANZ:
				return "%s braucht einen positiven Erzpreis." % name_wert
			aenderungen[name_wert] = zahl
		TYPE_INT:
			if not text.is_valid_int():
				return "%s braucht eine ganze Zahl, nicht %s" % [name_wert, text]
			if not _passt_in_int(text):
				return "%s braucht eine ganze Zahl im 64-Bit-Bereich, nicht %s" % [name_wert, text]
			if name_wert == "schub_intervall" and text.to_int() <= 0:
				return "schub_intervall muss positiv sein."
			if name_wert == "fuerst_verzoegerung" and text.to_int() < 0:
				return "fuerst_verzoegerung darf nicht negativ sein."
			aenderungen[name_wert] = text.to_int()
		TYPE_BOOL:
			if not text in ["true", "false"]:
				return "%s braucht true oder false, nicht %s" % [name_wert, text]
			aenderungen[name_wert] = text == "true"
		TYPE_ARRAY:
			var liste: Array = get(name_wert)
			var teile_liste: PackedStringArray = text.split("/")
			if teile_liste.size() != liste.size():
				return "%s braucht %d Werte, getrennt durch /, nicht %s" % [name_wert, liste.size(), text]
			var ganzzahlig: bool = liste.get_typed_builtin() == TYPE_INT
			var neu: Array = liste.duplicate()
			for i in teile_liste.size():
				var eintrag: String = teile_liste[i]
				if not (eintrag.is_valid_int() if ganzzahlig else eintrag.is_valid_float()):
					return "%s braucht %s, nicht %s" % [name_wert, "ganze Zahlen" if ganzzahlig else "Zahlen", text]
				if ganzzahlig and not _passt_in_int(eintrag):
					return "%s braucht ganze Zahlen im 64-Bit-Bereich, nicht %s" % [name_wert, eintrag]
				if not ganzzahlig and not is_finite(eintrag.to_float()):
					return "%s braucht endliche Zahlen, nicht %s" % [name_wert, eintrag]
				neu[i] = eintrag.to_int() if ganzzahlig else eintrag.to_float()
				if name_wert == "mauer_kosten" and neu[i] <= 0:
					return "mauer_kosten braucht drei positive Erzpreise, nicht %s." % text
			aenderungen[name_wert] = neu
		_:
			return "%s lässt sich nicht beim Aufruf setzen, nur in sim_werte.gd" % name_wert
	return ""


## Ob eine gültige ganze Zahl als Text dem Betrag nach höchstens der größte int
## ist. Sonst meldet to_int() einen Fehler der Engine und kappt den Wert.
static func _passt_in_int(text: String) -> bool:
	var grenze: String = "9223372036854775807"
	var ziffern: String = text.trim_prefix("-").trim_prefix("+").lstrip("0")
	return ziffern.length() < grenze.length() or (ziffern.length() == grenze.length() and ziffern <= grenze)


func _pruefe_ausruestungswerte(aenderungen: Dictionary[String, Variant]) -> String:
	if aenderungen.get("gegenstand_reihen_je_guete", gegenstand_reihen_je_guete) < 1:
		return "gegenstand_reihen_je_guete muss mindestens 1 betragen."
	if aenderungen.get("gegenstand_guete_je_tiefe", gegenstand_guete_je_tiefe) < 0:
		return "gegenstand_guete_je_tiefe muss mindestens 0 betragen."
	for reihe: int in aenderungen.get("gegenstand_reihe", gegenstand_reihe):
		if reihe < 0:
			return "gegenstand_reihe braucht Reihen ab 0."
	for chance: float in aenderungen.get("gegenstand_chance", gegenstand_chance):
		if chance < 0.0 or chance > 1.0:
			return "gegenstand_chance braucht je Tiefe eine Chance von 0 bis 1."
	var selten: float = aenderungen.get("gegenstand_chance_selten", gegenstand_chance_selten)
	var aussergewoehnlich: float = aenderungen.get("gegenstand_chance_aussergewoehnlich", gegenstand_chance_aussergewoehnlich)
	if selten < 0.0 or aussergewoehnlich < 0.0:
		return "gegenstand_chance_selten und gegenstand_chance_aussergewoehnlich müssen mindestens 0 betragen."
	if selten + aussergewoehnlich > 1.0:
		return "gegenstand_chance_selten und gegenstand_chance_aussergewoehnlich dürfen zusammen höchstens 1 ergeben."
	var kraft_je_punkt: float = aenderungen.get("ausruestung_kraft_je_punkt", ausruestung_kraft_je_punkt)
	if kraft_je_punkt < 0.0:
		return "ausruestung_kraft_je_punkt muss mindestens 0 betragen."
	var max_boni: int = GEGENSTAND_SELTENHEITEN["aussergewoehnlich"] * GEGENSTAND_PLAETZE.size()
	var max_punkte: int = max_boni * GEGENSTAND_SPANNEN[-1].y
	if not is_finite(max_punkte * kraft_je_punkt):
		return "ausruestung_kraft_je_punkt ergibt bei %d Bonuspunkten keine endliche Kraft." % max_punkte
	return ""


func _pruefe_mischungswerte(aenderungen: Dictionary[String, Variant]) -> String:
	if aenderungen.has("konter_stark") or aenderungen.has("konter_schwach") or aenderungen.has("belagerung") or aenderungen.has("magie") or aenderungen.has("flieger"):
		var stark: float = aenderungen.get("konter_stark", konter_stark)
		var schwach: float = aenderungen.get("konter_schwach", konter_schwach)
		if not is_finite(stark + schwach):
			return "Die Summe der Konterfaktoren ist zu groß."
		var rollen: Array[String] = aktive_rollen(aenderungen)
		if rollen.size() > KERNROLLEN.size():
			for daemonen: bool in [true, false]:
				if _normiere(rollen, ausgangsfaktoren(daemonen, stark, schwach)).is_empty():
					return "Die Konterfaktoren lassen sich nicht normieren."
	var anteil: float = aenderungen.get("leitrolle_anteil", leitrolle_anteil)
	var streuung: float = aenderungen.get("leitrolle_streuung", leitrolle_streuung)
	if streuung < 0.0:
		return "leitrolle_streuung muss mindestens 0 betragen."
	if anteil - streuung <= LEITROLLE_MIN or anteil + streuung > 1.0:
		return "Die Leitrolle braucht stets mehr als %s und höchstens 1 als Anteil, leitrolle_anteil und leitrolle_streuung ergeben %s bis %s." % [
				LEITROLLE_MIN, anteil - streuung, anteil + streuung]
	for neigung: float in aenderungen.get("fuerst_neigung", fuerst_neigung):
		if neigung < 0.0 or neigung > 1.0:
			return "fuerst_neigung braucht je Persönlichkeit einen Anteil von 0 bis 1."
	return ""


## Leer, wenn die Werte für Gefangene und Budget des Fürsten gelten. Die Welt prüft sie beim Start.
func pruefe_gefangene() -> String:
	return _pruefe_gefangenenwerte({})


func _pruefe_gefangenenwerte(aenderungen: Dictionary[String, Variant]) -> String:
	for name_wert: String in ["gefangene_start", "menschen_je_staerke"]:
		var wert: float = aenderungen.get(name_wert, get(name_wert))
		if not is_finite(wert) or wert <= 0.0:
			return "%s muss positiv sein, nicht %s." % [name_wert, wert]
	for name_wert: String in ["durchbruch_verschleppt", "rueckzug_gefangen"]:
		var wert: float = aenderungen.get(name_wert, get(name_wert))
		if not is_finite(wert) or wert < 0.0 or wert > 1.0:
			return "%s braucht einen Anteil von 0 bis 1, nicht %s." % [name_wert, wert]
	for name_wert: String in ["fuerst_budget_fest", "fuerst_budget_variabel", "versorgung_je_befreitem"]:
		var wert: float = aenderungen.get(name_wert, get(name_wert))
		if not is_finite(wert) or wert < 0.0:
			return "%s braucht einen Wert ab 0, nicht %s." % [name_wert, wert]
	# Ein Anteil über 1 machte den Vorrat und damit den Budgetzuwachs negativ.
	for anteil: float in aenderungen.get("befreiung_anteil", befreiung_anteil):
		if not is_finite(anteil) or anteil < 0.0 or anteil > 1.0:
			return "befreiung_anteil braucht je Tiefe einen Anteil von 0 bis 1, nicht %s." % anteil
	return ""


func pruefe_gesinnung(aenderungen: Dictionary[String, Variant] = {}) -> String:
	for name_wert: String in ["gesinnung_kirche", "gesinnung_schutz", "gesinnung_rettung", "gesinnung_durchbruch", "rueckhalt_gewinn"]:
		var wert: float = aenderungen.get(name_wert, get(name_wert))
		if not is_finite(wert) or wert < 0.0 or wert > 100.0:
			return "%s braucht einen Wert von 0 bis 100." % name_wert
		if name_wert == "gesinnung_kirche" and wert >= GEWINNSCHWELLE:
			return "gesinnung_kirche muss unter der Gewinnschwelle liegen."
	return ""


func _pruefe_geisterwerte(aenderungen: Dictionary[String, Variant]) -> String:
	var staerke: float = aenderungen.get("legenden_staerke", legenden_staerke)
	if not is_finite(staerke) or staerke <= 0.0:
		return "legenden_staerke muss positiv und endlich sein."
	for chance: float in aenderungen.get("legenden_chance", legenden_chance):
		if not is_finite(chance) or chance < 0.0 or chance > 1.0:
			return "legenden_chance braucht je Tiefe eine Chance von 0 bis 1."
	for chance: float in aenderungen.get("offizier_chance", offizier_chance):
		if chance < 0.0 or chance > 1.0:
			return "offizier_chance braucht je Tiefe eine Chance von 0 bis 1."
	var bonus: float = aenderungen.get("offizier_bonus", offizier_bonus)
	if bonus < 0.0:
		return "offizier_bonus braucht einen Anteil ab 0, nicht %s." % bonus
	var geschwindigkeit: float = aenderungen.get("offizier_tempo", offizier_tempo)
	if not gueltiges_tempo(geschwindigkeit):
		return "offizier_tempo braucht ein Tempo über 0, nicht %s." % geschwindigkeit
	return ""


## Schaltet eine Regel für den Vergleich ab.
## Liefert false bei unbekanntem Namen.
func schalte_ab(name_regel: String) -> bool:
	match name_regel:
		"legenden":
			legenden = false
		"flieger":
			flieger = false
		"magie":
			magie = false
		"belagerung":
			belagerung = false
		"gesinnung":
			gesinnung = false
		"geister":
			geister = false
		"siedlungen":
			siedlungen = false
		"haltung":
			haltung = false
		"befestigungen":
			befestigungen = false
		"konter":
			konter = false
		"sicht":
			sicht = false
		"reisezeit":
			reisezeit = false
		"kurze_front":
			bremse_kurze_front = false
		"fluechtlinge":
			bremse_fluechtlinge = false
		"rivalen":
			bremse_rivalen = false
		"versorgung":
			versorgung_aktiv = false
		"befreite":
			befreite_aktiv = false
		"gefangene":
			gefangene_aktiv = false
		"ausruestung":
			ausruestung_aktiv = false
		_:
			return false
	return true
