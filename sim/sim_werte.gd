class_name SimWerte
extends RefCounted
## Startwerte des Zahlenmodells. Alle Regeln lesen ihre Zahlen von hier.
##
## Einheiten: Zeit in Spieltagen, Kräfte in Stärkepunkten (die Truppen eines
## Abschnitts beginnen mit 100), der Zustand einer Linie läuft von 100 bis 0.
## Index von Feldern mit vier Werten: 0 = Verteidigungseinsatz, 1 bis 3 = Höllentiefe.

# --- Front --------------------------------------------------------------

var abschnitte: int = 3
var linien_je_abschnitt: int = 2
## So viele Tage hält eine Linie, wenn Druck und Verteidigung gleich stark sind.
var haltetage_bei_gleichstand: float = 14.0
## Wie stark das Kräfteverhältnis den täglichen Verlust verschärft.
var verlust_exponent: float = 1.5
## Truppen je Abschnitt zu Beginn. Den ersten Abschnitt hält der Spieler,
## die übrigen die Kirche.
var start_truppen: float = 100.0
## Anteil des Linienverlusts, der zugleich als Truppenverlust (in Prozent) abgeht.
var verschleiss_truppen: float = 0.15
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

# --- Dämonen und Fürst --------------------------------------------------

var grunddruck: float = 85.0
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
var portal_druck: float = 25.0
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

## Aus: kein Vorrat Gefangener, kein Einsatz befreit jemanden.
var befreite_aktiv: bool = true
## Mit jeder gefallenen Linie wächst der Vorrat Gefangener in der Hölle um so viele Stärkepunkte.
var gefangene_je_linie: float = 20.0
## Anteil des Vorrats, den ein erfolgreicher Einsatz in der Hölle befreit, je Tiefe.
var befreiung_anteil: Array[float] = [0.0, 0.2, 0.35, 0.5]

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

## Aus: gleich viel Nachschub als Energie, aber unabhängig vom gehaltenen Gebiet.
var versorgung_aktiv: bool = true
var versorgung_je_abschnitt: float = 4.0
## Anteil des Gebiets, der hinter der jeweiligen Linie noch Versorgung liefert.
var gebiet_anteil: Array[float] = [1.0, 0.6]
var versorgung_bei_misstrauen: float = 0.7
var einheit_kosten: float = 40.0
var einheit_staerke: float = 12.0
var produktion_tage: int = 3

# --- Energie ------------------------------------------------------------

## Die Beute wächst mit der Tiefe schneller als die Dauer, damit sich Risiko lohnt:
## Je besser der Spieler, desto öfter geht er in Tiefe 3.
var beute: Array[float] = [0.0, 8.0, 32.0, 70.0]
var beute_streuung: float = 0.25
## Anteil der vollen Beute je Einsatzart. Wer stört oder ein Portal schließt, sammelt nebenbei.
var beute_anteil: Dictionary[String, float] = {"energie": 1.0, "nachschub": 0.5, "portal": 0.3, "fuerst": 0.0}
## Anteil der Beute, mit dem der Held nach einem Misserfolg zurückkehrt.
var misserfolg_beute: float = 0.4
var befestigung_je_energie: float = 4.0
var uebergang_kosten: Array[float] = [0.0, 0.0, 3.0, 8.0]

# --- Held ---------------------------------------------------------------

const HELD_ATTRIBUTPUNKTE_JE_STUFE: int = 2
const HELD_TALENTPUNKTE_JE_STUFE: int = 1
## Begrenzt bei konstantem Preis die Zahl der Käufe je Energieeinheit im Bot-Lauf.
const KRAFT_MIN_KOSTEN: float = 0.01
## Absolute Toleranz in Energieeinheiten beim Bezahlen eines Aufstiegs.
const KRAFT_ENERGIE_TOLERANZ: float = 1e-9

## Zweige der Talente mit der Zahl ihrer Talente. Der Held wählt sie in der
## Reihenfolge des Zweigs, jedes für einen Talentpunkt. Namen, Beschreibung
## und Wirkung im Kampf stehen in kampf_probe/kampf_werte.gd und held_werte.gd.
var held_talente_je_zweig: Dictionary[String, int] = {"klinge": 5, "bollwerk": 4, "hoellenmacht": 4}
## Eigene Energie für die erste Stufe und Mehrkosten je weiterer Stufe.
var kraft_kosten: float = 2.3
var kraft_kostenanstieg: float = 0.4
var held_verteidigung: float = 40.0
var kraft_verteidigung: float = 0.02
var verteidigung_reparatur: float = 25.0
## Je Heldenstufe: Erfolg absolut höher, Tod relativ seltener.
var kraft_erfolg: float = 0.0075
var kraft_tod: float = 1.0 - pow(0.92, 0.25)
var tod_energie_verlust: float = 0.2
## Wer stirbt, trägt einen zufälligen Teil der Beute (im Mittel die Hälfte) und verliert davon diesen Anteil.
var tod_beute_verlust: float = 0.5
var tod_regeneration: Array[int] = [1, 1, 2, 3]
var portal_tage: int = 2
var portal_tiefe: int = 2
var fuerst_tage: int = 3
var nachschub_wirkung: Array[float] = [0.0, 0.35, 0.55, 0.75]
var artefakt_chance: float = 0.35
var taten_fuer_sieg: int = 11
## Endkampf um den Thron, wenn die letzte Linie eines Abschnitts fällt.
var endkampf_geschwaecht: float = 0.6
var endkampf_abnahme: float = 0.15
var endkampf_wiederherstellung: float = 40.0

# --- Account-Stufe ------------------------------------------------------
# Platzhalter für die Freischaltungen: Startenergie, Kraft, günstigere Übergänge.

var max_stufe: int = 8
var stufe_energie: float = 12.0
var kraft_je_account_stufe: float = 2.0
var stufe_uebergang_rabatt: float = 0.08

var start_energie_held: float = 10.0
var max_tage: int = 200

# --- Bot ----------------------------------------------------------------
# Wie der Bot den Spieler spielt. Er bewertet Einsätze in Linienpunkten je
# Spieltag: wie viel Zustand der Front ein Einsatz voraussichtlich bewahrt,
# geteilt durch die erwarteten Tage samt Regeneration nach einem Tod.

## Anteil der Beute für die Front, der Rest bleibt beim Helden.
var bot_anteil_front: float = 0.6
## Wert eines Punkts Befestigung in Linienpunkten über seine Lebensdauer.
## Eine Energieeinheit ist so viel wert, mal befestigung_je_energie.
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


## Setzt einen Wert aus dem Text "name=wert", Listen als "name=0/8/32/70".
## Liefert eine Fehlermeldung oder "". Nur Zahlen, Zahlenlisten und
## Wahrheitswerte, damit ein Tippfehler nicht still etwas anderes ändert.
func setze(zuweisung: String) -> String:
	var teile: PackedStringArray = zuweisung.split("=")
	if teile.size() != 2:
		return "Erwartet name=wert, nicht %s" % zuweisung
	var name_wert: String = teile[0].strip_edges()
	var text: String = teile[1].strip_edges()
	if not name_wert in self:
		return "Unbekannter Wert: %s" % name_wert
	match typeof(get(name_wert)):
		TYPE_FLOAT:
			if not text.is_valid_float():
				return "%s braucht eine Zahl, nicht %s" % [name_wert, text]
			var zahl: float = text.to_float()
			if name_wert == "kraft_kosten" and (not is_finite(zahl) or zahl < KRAFT_MIN_KOSTEN):
				return "kraft_kosten muss endlich sein und mindestens %s betragen." % KRAFT_MIN_KOSTEN
			if name_wert == "kraft_kostenanstieg" and (not is_finite(zahl) or zahl < 0.0):
				return "kraft_kostenanstieg braucht einen endlichen Zuwachs ab 0."
			set(name_wert, zahl)
		TYPE_INT:
			if not text.is_valid_int():
				return "%s braucht eine ganze Zahl, nicht %s" % [name_wert, text]
			set(name_wert, text.to_int())
		TYPE_BOOL:
			if not text in ["true", "false"]:
				return "%s braucht true oder false, nicht %s" % [name_wert, text]
			set(name_wert, text == "true")
		TYPE_ARRAY:
			var liste: Array = get(name_wert)
			var teile_liste: PackedStringArray = text.split("/")
			if teile_liste.size() != liste.size():
				return "%s braucht %d Werte, getrennt durch /, nicht %s" % [name_wert, liste.size(), text]
			var ganzzahlig: bool = liste.get_typed_builtin() == TYPE_INT
			for i in teile_liste.size():
				var eintrag: String = teile_liste[i]
				if not (eintrag.is_valid_int() if ganzzahlig else eintrag.is_valid_float()):
					return "%s braucht %s, nicht %s" % [name_wert, "ganze Zahlen" if ganzzahlig else "Zahlen", text]
			for i in teile_liste.size():
				liste[i] = teile_liste[i].to_int() if ganzzahlig else teile_liste[i].to_float()
		_:
			return "%s lässt sich nicht beim Aufruf setzen, nur in sim_werte.gd" % name_wert
	return ""


## Schaltet eine bremsende Regel, die Versorgung oder die Befreiten ab. Liefert false bei unbekanntem Namen.
func schalte_ab(name_regel: String) -> bool:
	match name_regel:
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
		_:
			return false
	return true
