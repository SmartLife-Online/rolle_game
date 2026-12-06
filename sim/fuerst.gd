class_name Fuerst
extends Entscheider
## Der Dämonenfürst. Er sammelt Heere vor einem Abschnitt, lässt sie stürmen
## und öffnet Portale mit einem Budget, das langsam nachwächst. Die Aufstellung
## der Menschen kennt er nur mit Verzögerung.

## Persönlichkeitsgewichte. Jede Welt bekommt zufällig eine davon.
const PERSOENLICHKEITEN: Dictionary = {
	"aggressiv": {"sturm": 1.6, "portal": 0.8, "schwaeche": 1.0, "treue": 0.4, "ruhe": 0.1},
	"listig": {"sturm": 1.0, "portal": 1.5, "schwaeche": 1.6, "treue": 0.3, "ruhe": 0.2},
	"geduldig": {"sturm": 0.7, "portal": 0.9, "schwaeche": 0.9, "treue": 1.2, "ruhe": 0.3},
}

var persoenlichkeit: String
var budget: float
var letztes_ziel: int = -1
var _gewicht: Dictionary


func _init(welt_rng: RandomNumberGenerator, werte: SimWerte, name_persoenlichkeit: String) -> void:
	rng = welt_rng
	schaerfe = 3.0
	persoenlichkeit = name_persoenlichkeit
	_gewicht = PERSOENLICHKEITEN[name_persoenlichkeit]
	budget = werte.fuerst_budget_start


## Ein Tag des Fürsten: Budget wächst nach, dann eine Entscheidung.
func handle(welt: Welt) -> void:
	var werte: SimWerte = welt.werte
	budget += werte.fuerst_budget_je_tag
	var wahl: Option = waehle(welt, optionen(welt))
	if wahl.ziel < 0:
		return
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[wahl.ziel]
	match wahl.art:
		"sammeln":
			# Mit jedem Schub sammeln sich die Heere schneller.
			var zuwachs: float = werte.aufmarsch_je_tag * welt.grunddruck() / werte.grunddruck
			abschnitt.aufmarsch = minf(werte.aufmarsch_max, abschnitt.aufmarsch + zuwachs)
			letztes_ziel = wahl.ziel
		"sturm":
			abschnitt.sturm_tage = werte.sturm_dauer
			abschnitt.sturm_druck = abschnitt.aufmarsch * werte.sturm_wirkung
			abschnitt.aufmarsch = 0.0
			welt.front.oeffne_durchbruch(abschnitt)
		"portal":
			abschnitt.portale += 1
			budget -= werte.portal_kosten
			welt.statistik["portale_geoeffnet"] += 1


func optionen(welt: Welt) -> Array[Option]:
	var werte: SimWerte = welt.werte
	var liste: Array[Option] = [Option.new("ruhe")]
	var portal_moeglich: bool = budget >= werte.portal_kosten and welt.portale_offen() < werte.max_portale
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			continue
		liste.append(Option.new("sammeln", abschnitt.nummer))
		if abschnitt.aufmarsch >= werte.sturm_minimum and abschnitt.sturm_tage == 0:
			liste.append(Option.new("sturm", abschnitt.nummer))
		if portal_moeglich:
			liste.append(Option.new("portal", abschnitt.nummer))
	return liste


func bewerte(welt: Welt, option: Option) -> float:
	match option.art:
		"ruhe":
			return _gewicht["ruhe"]
		"sammeln":
			var treue: float = _gewicht["treue"] if option.ziel == letztes_ziel else 0.0
			return _gewicht["schwaeche"] * schwaeche(welt, option.ziel) + treue
		"sturm":
			var aufmarsch: float = welt.front.abschnitte[option.ziel].aufmarsch
			return _gewicht["sturm"] * aufmarsch / welt.werte.sturm_ziel + 0.5 * _gewicht["schwaeche"] * schwaeche(welt, option.ziel)
		"portal":
			return _gewicht["portal"] * (0.6 + 0.5 * schwaeche(welt, option.ziel))
	push_error("Unbekannte Option des Fürsten: %s" % option)
	return 0.0


## Wie schwach der Fürst einen Abschnitt einschätzt, nach seinem verzögerten
## Lagebild. Etwa 0,8 bei einer frischen, gut besetzten Linie bis über 2.
func schwaeche(welt: Welt, nummer: int) -> float:
	var bild: PackedFloat32Array = welt.lagebild_vor(welt.werte.fuerst_verzoegerung)
	var staerke: float = bild[nummer * 2]
	var zustand: float = bild[nummer * 2 + 1]
	return welt.grunddruck() / maxf(staerke, 1.0) * (1.5 - zustand / 200.0)


## Bremsende Regel: Führt der Fürst deutlich, zieht er Kräfte gegen seine Rivalen ab.
func druckfaktor(welt: Welt) -> float:
	var werte: SimWerte = welt.werte
	if not werte.bremse_rivalen:
		return 1.0
	var erwartet: float = welt.tag / werte.rivalen_tage_je_linie
	if welt.linien_gefallen() >= erwartet + werte.rivalen_vorsprung:
		return 1.0 - werte.rivalen_abzug
	return 1.0
