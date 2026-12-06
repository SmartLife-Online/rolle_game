class_name SimHeld
extends RefCounted
## Der Held in der Weltsimulation: Kraft, eigene Energie, Taten, Tod und Regeneration.
## Einsätze werden nicht gespielt, sondern mit den Quoten seines Spielerprofils ausgewürfelt.

## Zahl der gekauften Verbesserungen.
var kraft: int = 0
## Eigene Energie: bezahlt Verbesserungen und Übergänge in tiefere Ebenen.
var energie: float = 0.0
## Verbleibende Tage der Regeneration nach einem Tod.
var regeneration: int = 0
var im_einsatz: bool = false
## Abschnitt, den der Held heute verteidigt, sonst -1.
var verteidigt: int = -1
var tode: int = 0
## Taten für den Sieg: geschlossene Portale, Artefakte, die erste erreichte dritte Tiefe.
var taten: int = 0
var artefakte: int = 0
var tiefe_drei_erreicht: bool = false

var _werte: SimWerte
var _profil: SimWerte.Profil


func _init(werte: SimWerte, profil: SimWerte.Profil) -> void:
	_werte = werte
	_profil = profil


## Index 0 ist der Verteidigungseinsatz, 1 bis 3 die Höllentiefe.
func todeschance(index: int) -> float:
	return clampf(_profil.tod[index] * pow(1.0 - _werte.kraft_tod, kraft), 0.01, 0.95)


## Erfolgschance, wenn der Held den Einsatz überlebt.
func erfolgschance(index: int) -> float:
	return clampf(_profil.erfolg[index] + _werte.kraft_erfolg * kraft, 0.0, 0.98)


func fuerst_chance() -> float:
	return clampf(_profil.fuerst + _werte.kraft_erfolg * kraft, 0.0, 0.95)


func endkampf_chance(endkaempfe_bisher: int) -> float:
	var chance: float = _profil.endkampf + _werte.kraft_erfolg * kraft - _werte.endkampf_abnahme * endkaempfe_bisher
	if regeneration > 0:
		chance *= _werte.endkampf_geschwaecht
	return clampf(chance, 0.02, 0.95)


func verbesserung_kosten() -> float:
	return _werte.verbesserung_kosten * (1.0 + _werte.verbesserung_steigerung * kraft)


func verteidigungsstaerke() -> float:
	return _werte.held_verteidigung * (1.0 + _werte.kraft_verteidigung * kraft)
