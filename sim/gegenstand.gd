class_name Gegenstand
extends RefCounted
## Gegenstände der Ausrüstung (Konzept 6): Erzeugung, Prüfung und Wert, ohne
## eigenen Zustand. Ein Gegenstand ist ein Dictionary aus reinen Daten, denn der
## Spielstand enthält keine Objekte:
##
##   {"platz": "waffe", "seltenheit": "selten", "guete": 2,
##    "boni": [{"attribut": "staerke", "betrag": 3}, {"attribut": "macht", "betrag": 1}]}
##
## Plätze, Seltenheiten, erlaubte Attribute und die Spannen der Boni je Güte
## stehen in sim_werte.gd. Ein Betrag zählt ganze Bonuspunkte.

const FELDER: Array[String] = ["platz", "seltenheit", "guete", "boni"]
const FELDER_BONUS: Array[String] = ["attribut", "betrag"]


## Feste Ausrüstung ohne Wurf. Zwei Punkte je Attribut zum Start, später mindestens die Untergrenze der Güte.
static func gewoehnlich(platz: String, stockwerk: int) -> Dictionary:
	if not SimWerte.GEGENSTAND_ATTRIBUT.has(platz) or stockwerk < 1 or stockwerk > SimWerte.GEGENSTAND_SPANNEN.size():
		push_error("Kein gewöhnlicher Gegenstand für Platz %s in Stockwerk %d." % [platz, stockwerk])
		return {}
	var art: String = SimWerte.GEGENSTAND_ATTRIBUT[platz]
	var spanne: Vector2i = SimWerte.GEGENSTAND_SPANNEN[stockwerk - 1]
	var bonus: int = maxi(SimWerte.STARTBONUS[platz], spanne.x)
	return {"platz": platz, "guete": stockwerk, "seltenheit": "gewoehnlich",
			"boni": [{"attribut": art, "betrag": bonus}]}


## Anteil am unverbesserten Grundwert. Nur die Güte muss gespeichert werden.
static func grundwert(werte: SimWerte, gegenstand: Dictionary) -> float:
	if gegenstand.is_empty():
		return 0.0
	var leben: bool = SimWerte.GEGENSTAND_ATTRIBUT[gegenstand["platz"]] == "zaehigkeit"
	return (werte.gegenstand_leben if leben else werte.gegenstand_schaden) * werte.massstab(gegenstand["guete"])


## Im Kern ist die Güte das Stockwerk. Sonst zählen Tiefe und Reihe, Reihe 0
## ist die vorderste. Tiefer und weiter hinten liegen bessere, bis zur höchsten
## Güte der Tabelle. Liefert 0, wenn Tiefe, Reihe oder die Werte dazu nicht gelten.
static func guete(werte: SimWerte, tiefe: int, reihe: int) -> int:
	if werte.kern:
		return tiefe if reihe >= 0 and tiefe >= 1 and tiefe <= mini(werte.stockwerke, SimWerte.GEGENSTAND_SPANNEN.size()) else 0
	if tiefe < 1 or tiefe > SimWerte.GEGENSTAND_TIEFEN or reihe < 0 \
			or werte.gegenstand_guete_je_tiefe < 0 or werte.gegenstand_reihen_je_guete < 1:
		return 0
	var hoechste: int = SimWerte.GEGENSTAND_SPANNEN.size()
	# Jeder Summand ist auf die höchste Güte begrenzt, so läuft auch ein großer Wert nicht über.
	@warning_ignore("integer_division")
	var aus_reihe: int = mini(hoechste, reihe / werte.gegenstand_reihen_je_guete)
	return mini(hoechste, 1 + (tiefe - 1) * mini(hoechste, werte.gegenstand_guete_je_tiefe) + aus_reihe)


## Im Kern steht in tiefe das Stockwerk. Sonst bestimmen Tiefe und Reihe
## die Güte, Platz, Seltenheit und Boni werden gewürfelt. Gelten Tiefe, Reihe
## oder die Werte nicht, meldet die Funktion den Fehler und liefert ein leeres
## Dictionary, ohne zu würfeln.
static func erzeuge(werte: SimWerte, rng: RandomNumberGenerator, tiefe: int, reihe: int) -> Dictionary:
	var stufe: int = guete(werte, tiefe, reihe)
	if stufe == 0:
		if werte.kern:
			push_error("Kein Gegenstand für Stockwerk %d und Reihe %d." % [tiefe, reihe])
			return {}
		push_error("Kein Gegenstand für Tiefe %d und Reihe %d: Tiefe 1 bis %d, Reihe ab 0, gegenstand_guete_je_tiefe ab 0 (%d), gegenstand_reihen_je_guete ab 1 (%d)."
				% [tiefe, reihe, SimWerte.GEGENSTAND_TIEFEN, werte.gegenstand_guete_je_tiefe, werte.gegenstand_reihen_je_guete])
		return {}
	var plaetze: Array = SimWerte.GEGENSTAND_PLAETZE.keys()
	var platz: String = plaetze[rng.randi_range(0, plaetze.size() - 1)]
	var wurf: float = rng.randf()
	var seltenheit: String = "gewoehnlich"
	if wurf < werte.gegenstand_chance_aussergewoehnlich:
		seltenheit = "aussergewoehnlich"
	elif wurf < werte.gegenstand_chance_aussergewoehnlich + werte.gegenstand_chance_selten:
		seltenheit = "selten"
	var attribute: Array = SimWerte.GEGENSTAND_PLAETZE[platz]
	var spanne: Vector2i = SimWerte.GEGENSTAND_SPANNEN[stufe - 1]
	var boni: Array = []
	for i in SimWerte.GEGENSTAND_SELTENHEITEN[seltenheit]:
		var attribut: String = attribute[rng.randi_range(0, attribute.size() - 1)]
		boni.append({"attribut": attribut, "betrag": rng.randi_range(spanne.x, spanne.y)})
	return {"platz": platz, "seltenheit": seltenheit, "guete": stufe, "boni": boni}


## Leer, wenn der Gegenstand gilt. Sonst der Grund: unbekannter Platz, unbekannte
## Seltenheit oder Güte, eine Zahl an Boni, die nicht zur Seltenheit passt, ein
## Attribut, das der Platz nicht trägt, oder ein Betrag außerhalb der Spanne
## seiner Güte. Die Spanne schließt Beträge bis 0 und zu große Summen aus.
static func pruefe(gegenstand: Dictionary) -> String:
	if gegenstand.size() != FELDER.size() or not gegenstand.has_all(FELDER):
		return "Ein Gegenstand hat genau die Felder %s, nicht %s." % [", ".join(FELDER), gegenstand.keys()]
	var platz: Variant = gegenstand["platz"]
	if typeof(platz) != TYPE_STRING or not SimWerte.GEGENSTAND_PLAETZE.has(platz):
		return "Unbekannter Platz eines Gegenstands: %s." % [platz]
	var seltenheit: Variant = gegenstand["seltenheit"]
	if typeof(seltenheit) != TYPE_STRING or not SimWerte.GEGENSTAND_SELTENHEITEN.has(seltenheit):
		return "Unbekannte Seltenheit eines Gegenstands: %s." % [seltenheit]
	var stufe: Variant = gegenstand["guete"]
	if typeof(stufe) != TYPE_INT or stufe < 1 or stufe > SimWerte.GEGENSTAND_SPANNEN.size():
		return "Die Güte eines Gegenstands geht von 1 bis %d, nicht %s." % [SimWerte.GEGENSTAND_SPANNEN.size(), stufe]
	var boni: Variant = gegenstand["boni"]
	var anzahl: int = SimWerte.GEGENSTAND_SELTENHEITEN[seltenheit]
	if typeof(boni) != TYPE_ARRAY or (boni as Array).size() != anzahl:
		return "Ein Gegenstand der Seltenheit %s hat %d Boni, nicht %s." % [seltenheit, anzahl, boni]
	var attribute: Array = SimWerte.GEGENSTAND_PLAETZE[platz]
	var spanne: Vector2i = SimWerte.GEGENSTAND_SPANNEN[stufe - 1]
	for bonus: Variant in boni as Array:
		if typeof(bonus) != TYPE_DICTIONARY or (bonus as Dictionary).size() != FELDER_BONUS.size() \
				or not (bonus as Dictionary).has_all(FELDER_BONUS):
			return "Ein Bonus hat genau die Felder %s, nicht %s." % [", ".join(FELDER_BONUS), bonus]
		var attribut: Variant = (bonus as Dictionary)["attribut"]
		if typeof(attribut) != TYPE_STRING or not attribut in attribute:
			return "Der Platz %s trägt keinen Bonus auf %s, nur auf %s." % [platz, attribut, ", ".join(attribute)]
		var betrag: Variant = (bonus as Dictionary)["betrag"]
		if typeof(betrag) != TYPE_INT or betrag < spanne.x or betrag > spanne.y:
			return "Ein Bonus der Güte %d hat %d bis %d ganze Punkte, nicht %s." % [stufe, spanne.x, spanne.y, betrag]
	return ""


## Wert eines geprüften Gegenstands: die Summe seiner Bonuspunkte. Ein leeres
## Dictionary, also ein freier Platz, hat den Wert 0.
static func wert(gegenstand: Dictionary) -> int:
	var summe: int = 0
	if gegenstand.is_empty():
		return summe
	for bonus: Dictionary in gegenstand["boni"]:
		summe += bonus["betrag"]
	return summe
