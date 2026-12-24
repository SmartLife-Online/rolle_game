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
		plaetze[platz] = Gegenstand.gewoehnlich(platz, 1) if werte.kern and werte.ausruestung_aktiv else {}


## Summe der Werte aller angelegten Gegenstände in Bonuspunkten.
func ausruestungswert() -> int:
	var punkte: int = 0
	for platz: String in plaetze:
		punkte += Gegenstand.wert(plaetze[platz])
	return punkte


## Kraft für die Würfel des Zahlenmodells:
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


func _frontkraft() -> float:
	if not _werte.kern:
		return wirksame_kraft()
	return maxf(0.0, augenhoehe() - 1.0) * _werte.front_stufen_je_stockwerk


func endkampf_chance(endkaempfe_bisher: int) -> float:
	var chance: float = _profil.endkampf + _werte.kraft_erfolg * _frontkraft()
	if _werte.kern:
		chance = minf(chance, SimWerte.ENDKAMPF_MAX)
	chance -= _werte.endkampf_abnahme * endkaempfe_bisher
	if regeneration > 0:
		chance *= _werte.endkampf_geschwaecht
	return clampf(chance, 0.02, SimWerte.ENDKAMPF_MAX)


## Faktoren ohne Einheit und ohne Talente. Die Vorschau darf einen Punkt mehr einsetzen.
func faktoren(punkte: Dictionary[String, int]) -> Dictionary[String, float]:
	var ergebnis: Dictionary[String, float] = grundfaktoren(_werte, kraft, punkte)
	if _werte.ausruestung_aktiv:
		for platz: String in plaetze:
			ergebnis[SimWerte.GEGENSTAND_ATTRIBUT[platz]] += Gegenstand.grundwert(_werte, plaetze[platz])
	return ergebnis


static func grundfaktoren(werte: SimWerte, stufen: int, punkte: Dictionary[String, int]) -> Dictionary[String, float]:
	var basis: float = pow(1.0 + werte.held_stufenzuwachs, stufen)
	var ergebnis: Dictionary[String, float] = {}
	for art: String in ["staerke", "zaehigkeit", "macht"]:
		ergebnis[art] = basis * (1.0 + werte.held_punktanteil * punkte.get(art, 0))
	return ergebnis


func _staerke() -> float:
	var werte: Dictionary[String, float] = faktoren(wirksame_attribute())
	return sqrt(werte["zaehigkeit"] * maxf(werte["staerke"], werte["macht"]))


func augenhoehe() -> float:
	var frisch := SimHeld.new(_werte, _profil)
	return 1.0 + log(_staerke() / frisch._staerke()) / log(_werte.stockwerk_faktor)


## Der Zufallsfaktor 1 steht für einen mittleren Raum, auch am Abstieg.
func gefahr(stockwerk: int, zufallsfaktor: float = 1.0) -> String:
	if stockwerk < 1 or stockwerk > _werte.stockwerke or not is_finite(zufallsfaktor) or zufallsfaktor <= 0.0:
		push_error("Ungültiges Stockwerk %d oder Raumfaktor %s." % [stockwerk, zufallsfaktor])
		return ""
	var relativ: float = zufallsfaktor * pow(_werte.stockwerk_faktor, stockwerk - augenhoehe())
	if relativ < _werte.gefahr_mittel:
		return "gering"
	if relativ <= _werte.gefahr_hoch:
		return "mittel"
	if relativ <= _werte.gefahr_sehr_hoch:
		return "hoch"
	return "sehr hoch"


func aufstiegskosten() -> float:
	if _werte.kern:
		return _werte.held_erste_kosten * pow(1.0 + _werte.held_kostenzuwachs, kraft)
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


## Alle Talentpunkte, die die Heldenstufe bisher gebracht hat, auch die ausgegebenen.
func talentpunkte() -> int:
	if not _werte.kern:
		return kraft * SimWerte.HELD_TALENTPUNKTE_JE_STUFE
	if not _talentwerte_gelten() or kraft < _werte.held_talentpunkt_erste_stufe:
		return 0
	@warning_ignore("integer_division")
	return 1 + (kraft - _werte.held_talentpunkt_erste_stufe) / _werte.held_talentpunkt_abstand


## Ungültige Werte meldet SimWerte.pruefe_stockwerke(), die Welt beginnt dann nicht.
## Ihr Held hat keinen Talentpunkt, statt durch 0 zu teilen.
func _talentwerte_gelten() -> bool:
	return _werte.held_talentpunkt_erste_stufe >= 1 and _werte.held_talentpunkt_abstand >= 1


## Die Heldenstufe, die im Kern den nächsten Talentpunkt bringt. 0, wenn alle Talente
## gewählt sind oder die Werte nicht gelten.
func naechste_talentstufe() -> int:
	if not _talentwerte_gelten():
		return 0
	for zweig: String in talente:
		if talente[zweig] < _werte.held_talente_je_zweig[zweig]:
			return _werte.held_talentpunkt_erste_stufe + talentpunkte() * _werte.held_talentpunkt_abstand
	return 0


func freie_talentpunkte() -> int:
	var frei: int = talentpunkte()
	for zweig: String in talente:
		frei -= talente[zweig]
	return frei


func verteidigungsstaerke() -> float:
	return _werte.held_verteidigung * (1.0 + _werte.kraft_verteidigung * _frontkraft())
