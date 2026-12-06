class_name Kirche
extends Entscheider
## Die Kirche hält die übrigen Abschnitte und verteilt ihre Reserve. Vorsichtig
## zieht sie aus aussichtslosen Abschnitten ab, politisch macht sie ihre Hilfe
## vom Rückhalt des Helden abhängig. Abzüge kündigt sie vorher an.

const PERSOENLICHKEITEN: Dictionary = {
	"vorsichtig": {"schutz": 1.0, "aussichtslos": 1.5, "politik": 0.3, "halten": 0.6},
	"politisch": {"schutz": 0.8, "aussichtslos": 0.5, "politik": 1.2, "halten": 0.6},
}

var persoenlichkeit: String
var reserve: float
var _gewicht: Dictionary


func _init(welt_rng: RandomNumberGenerator, werte: SimWerte, name_persoenlichkeit: String) -> void:
	rng = welt_rng
	schaerfe = 3.0
	persoenlichkeit = name_persoenlichkeit
	_gewicht = PERSOENLICHKEITEN[name_persoenlichkeit]
	reserve = werte.kirche_reserve_start


## Ein Tag der Kirche: Nachschub, fällige Abzüge und alle paar Tage eine Entscheidung.
func tag(welt: Welt) -> void:
	var werte: SimWerte = welt.werte
	reserve += werte.kirche_nachschub_je_tag * (0.5 if welt.rueckhalt < werte.rueckhalt_schwelle else 1.0)
	for abschnitt in welt.front.abschnitte:
		if abschnitt.abzug_in > 0:
			abschnitt.abzug_in -= 1
		elif abschnitt.abzug_in == 0:
			var menge: float = minf(werte.kirche_schritt, abschnitt.truppen_kirche)
			abschnitt.truppen_kirche -= menge
			reserve += menge
			abschnitt.abzug_in = -1
			welt.statistik["abzuege"] += 1
	if welt.tag % werte.kirche_intervall != 0:
		return
	var wahl: Option = waehle(welt, optionen(welt))
	if wahl.ziel < 0:
		return
	var ziel: Front.Abschnitt = welt.front.abschnitte[wahl.ziel]
	match wahl.art:
		"verstaerken":
			ziel.truppen_kirche += werte.kirche_schritt
			reserve -= werte.kirche_schritt
		"abziehen":
			ziel.abzug_in = werte.kirche_abzug_vorlauf


## Eine Bitte des Helden um Verstärkung. Kostet Rückhalt und hebt einen angekündigten Abzug auf.
func bitte(welt: Welt, abschnitt: Front.Abschnitt) -> bool:
	var werte: SimWerte = welt.werte
	if reserve <= 0.0 or welt.rueckhalt < werte.bitte_kosten:
		return false
	var menge: float = minf(reserve, werte.bitte_staerke)
	abschnitt.truppen_kirche += menge
	abschnitt.abzug_in = -1
	reserve -= menge
	welt.rueckhalt -= werte.bitte_kosten
	welt.statistik["bitten"] += 1
	return true


func optionen(welt: Welt) -> Array[Option]:
	var werte: SimWerte = welt.werte
	var liste: Array[Option] = [Option.new("halten")]
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			continue
		if reserve >= werte.kirche_schritt:
			liste.append(Option.new("verstaerken", abschnitt.nummer))
		if abschnitt.truppen_kirche >= werte.kirche_schritt and abschnitt.abzug_in < 0:
			liste.append(Option.new("abziehen", abschnitt.nummer))
	return liste


func bewerte(welt: Welt, option: Option) -> float:
	# Rückhalt 50 ist neutral, 100 sehr gewogen, 0 sehr misstrauisch.
	var politik: float = (welt.rueckhalt - 50.0) / 50.0
	match option.art:
		"halten":
			return _gewicht["halten"]
		"verstaerken":
			return _gewicht["schutz"] * gefahr(welt, welt.front.abschnitte[option.ziel]) + _gewicht["politik"] * politik
		"abziehen":
			var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
			var aussichtslos: float = 1.0 if _aussichtslos(welt, abschnitt) else 0.0
			return _gewicht["aussichtslos"] * aussichtslos - _gewicht["politik"] * politik
	push_error("Unbekannte Option der Kirche: %s" % option)
	return 0.0


## Etwa 1 bei einer frischen Linie im Gleichgewicht, bis 6 kurz vor dem Fall.
func gefahr(welt: Welt, abschnitt: Front.Abschnitt) -> float:
	var verhaeltnis: float = welt.front.druck(abschnitt, welt.grunddruck(), 1.0) / welt.front.verteidigung(abschnitt)
	return clampf(verhaeltnis, 0.0, 3.0) * (1.0 + (100.0 - abschnitt.zustand) / 100.0)


func _aussichtslos(welt: Welt, abschnitt: Front.Abschnitt) -> bool:
	return welt.front.letzte_linie(abschnitt) and abschnitt.zustand < 30.0 and gefahr(welt, abschnitt) > 2.5
