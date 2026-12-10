class_name SimHeld
extends RefCounted
## Der Held in der Weltsimulation: Kraft, Ausrüstung, eigene Energie, Taten, Tod und Regeneration.
## Einsätze werden nicht gespielt, sondern mit den Quoten seines Spielerprofils ausgewürfelt.

## Auch das gesamte Punktebudget muss in einen int passen.
@warning_ignore("integer_division")
const MAX_KRAFT: int = 0x7fffffffffffffff / SimWerte.HELD_ATTRIBUTPUNKTE_JE_STUFE

## Heldenstufe einschließlich der Startstufen des Accounts.
var kraft: int = 0
var attribute: Dictionary[String, int] = {"staerke": 0, "zaehigkeit": 0, "macht": 0}
## Zahl der gewählten Talente je Zweig aus SimWerte.held_talente_je_zweig. Welche
## das sind, folgt aus der Reihenfolge im Zweig.
var talente: Dictionary[String, int] = {}
## Gefundene Gegenstände, ohne Grenze. Ihren Aufbau beschreibt sim/gegenstand.gd.
var rucksack: Array[Dictionary] = []
## Angelegte Ausrüstung je Platz aus SimWerte.GEGENSTAND_PLAETZE. Ein leeres
## Dictionary steht für einen freien Platz.
var plaetze: Dictionary[String, Dictionary] = {}
## Eigene Energie bezahlt Aufstiege und Übergänge in tiefere Ebenen.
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
	for zweig: String in werte.held_talente_je_zweig:
		talente[zweig] = 0
	for platz: String in SimWerte.GEGENSTAND_PLAETZE:
		plaetze[platz] = {}


## Summe der Werte aller angelegten Gegenstände in Bonuspunkten.
func ausruestungswert() -> int:
	var punkte: int = 0
	for platz: String in plaetze:
		punkte += Gegenstand.wert(plaetze[platz])
	return punkte


## Kraft für die Würfel des Zahlenmodells, den Endkampf und die Verteidigung:
## die Heldenstufe und, solange die Regel gilt, die angelegte Ausrüstung. Stufe,
## freie Punkte und Aufstiegskosten hängen nur an `kraft`.
func wirksame_kraft() -> float:
	if not _werte.ausruestung_aktiv:
		return kraft
	return kraft + ausruestungswert() * _werte.ausruestung_kraft_je_punkt


## Attribute für den gespielten Kampf: die verteilten Punkte und, solange die
## Regel gilt, die Boni der angelegten Gegenstände. `attribute` bleibt unverändert.
## Ist ein verteilter Wert negativ, kommen keine Boni hinzu, damit HeldWerte den
## Stand ablehnt, statt dass ein Bonus den Fehler verdeckt.
func wirksame_attribute() -> Dictionary[String, int]:
	var wirksam: Dictionary[String, int] = attribute.duplicate()
	if not _werte.ausruestung_aktiv or wirksam.values().any(func(wert: int) -> bool: return wert < 0):
		return wirksam
	for platz: String in plaetze:
		for bonus: Dictionary in plaetze[platz].get("boni", []):
			var name_attribut: String = bonus["attribut"]
			var betrag: int = bonus["betrag"]
			wirksam[name_attribut] = wirksam.get(name_attribut, 0) + betrag
	return wirksam


## Index 0 ist der Verteidigungseinsatz, 1 bis 3 die Höllentiefe.
func todeschance(index: int) -> float:
	return clampf(_profil.tod[index] * pow(1.0 - _werte.kraft_tod, wirksame_kraft()), 0.01, 0.95)


## Erfolgschance, wenn der Held den Einsatz überlebt.
func erfolgschance(index: int) -> float:
	return clampf(_profil.erfolg[index] + _werte.kraft_erfolg * wirksame_kraft(), 0.0, 0.98)


func fuerst_chance() -> float:
	return clampf(_profil.fuerst + _werte.kraft_erfolg * wirksame_kraft(), 0.0, 0.95)


func endkampf_chance(endkaempfe_bisher: int) -> float:
	var chance: float = _profil.endkampf + _werte.kraft_erfolg * wirksame_kraft() - _werte.endkampf_abnahme * endkaempfe_bisher
	if regeneration > 0:
		chance *= _werte.endkampf_geschwaecht
	return clampf(chance, 0.02, 0.95)


func aufstiegskosten() -> float:
	return _werte.kraft_kosten + _werte.kraft_kostenanstieg * kraft


func hat_aufstiegsenergie(kosten: float, reserve: float = 0.0) -> bool:
	return energie > reserve and energie - kosten >= reserve - SimWerte.KRAFT_ENERGIE_TOLERANZ


func freie_attributpunkte() -> int:
	var frei: int = kraft * SimWerte.HELD_ATTRIBUTPUNKTE_JE_STUFE
	for name_attribut: String in attribute:
		frei -= attribute[name_attribut]
		if frei < 0:
			break
	return frei


func freie_talentpunkte() -> int:
	var frei: int = kraft * SimWerte.HELD_TALENTPUNKTE_JE_STUFE
	for zweig: String in talente:
		frei -= talente[zweig]
	return frei


func verteidigungsstaerke() -> float:
	return _werte.held_verteidigung * (1.0 + _werte.kraft_verteidigung * wirksame_kraft())
