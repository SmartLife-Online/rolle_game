class_name HeldWerte
extends RefCounted
## Bildet die Kampfwerte des Helden aus seinem Stand, den Attributen und den
## Talenten: Stärke hebt den Schaden der Schläge, Zähigkeit das Leben, Macht die
## Glut und den Schaden der Zauber. Was der Rang eines Zweigs ändert, steht
## unten in wende_an(). Der zweite Rang eines Zweigs schaltet eine Fähigkeit
## über ihren Kampfwert frei, etwa rundumschlag_frei. Für die Kampf-Probe
## gelten die Punkte allein, im Spiel dazu Stufe und Ausrüstung des Helden.

## Die Attribute mit Wirkung im Kampf, Schlüssel wie im Stand des Helden.
const ATTRIBUTE: Array[String] = ["staerke", "zaehigkeit", "macht"]


## Attribute enthalten bereits die Boni, in der Vorschau auch den nächsten Punkt.
## Bei Fehlern bleiben die Werte unverändert.
static func wende_an(werte: KampfWerte, attribute: Dictionary[String, int], talente: Dictionary[String, int],
		held: SimHeld = null) -> String:
	for name_wert: String in ["bollwerk_leben", "bollwerk_heilung", "heilung_nach_welle",
			"hoelle_heilung_nach_raum", "verteidigung_heilung_je_welle"]:
		var anteil: float = werte.get(name_wert)
		if not is_finite(anteil) or anteil < 0.0 or anteil > 1.0:
			return "KampfWerte.%s muss zwischen 0 und 1 liegen, nicht %s." % [name_wert, anteil]
	for name_attribut: String in attribute:
		if not name_attribut in ATTRIBUTE:
			return "Das Attribut %s hat keine Wirkung im Kampf (HeldWerte.ATTRIBUTE)." % name_attribut
		if attribute[name_attribut] < 0:
			return "Das Attribut %s hat %d Punkte, weniger als 0." % [name_attribut, attribute[name_attribut]]
	for zweig: String in talente:
		if not werte.talente.has(zweig):
			return "Der Zweig %s hat keine Talente im Kampf (KampfWerte.talente)." % zweig
		if talente[zweig] < 0 or talente[zweig] > werte.talente[zweig].size():
			return "Der Zweig %s hat %d gewählte Talente, möglich sind 0 bis %d." % [
					zweig, talente[zweig], werte.talente[zweig].size()]
	var faktoren: Dictionary[String, float] = SimHeld.grundfaktoren(SimWerte.fuer_spiel(), 0, attribute) \
			if held == null else held.faktoren(attribute)
	for faktor: float in faktoren.values():
		if not is_finite(faktor) or faktor <= 0.0:
			return "Ungültiger Faktor für den Helden: %s." % faktor
	var macht: int = attribute.get("macht", 0)
	var klinge: int = talente.get("klinge", 0)
	var bollwerk: int = talente.get("bollwerk", 0)
	var hoellenmacht: int = talente.get("hoellenmacht", 0)

	var schlaege: float = faktoren["staerke"]
	for nr: int in werte.schlag_schaden.size():
		werte.schlag_schaden[nr] *= schlaege
	werte.schwer_schaden_min *= schlaege
	werte.schwer_schaden_max *= schlaege
	werte.rundumschlag_schaden *= schlaege

	werte.held_leben *= faktoren["zaehigkeit"]

	werte.glut_max += werte.macht_glut_je_punkt * macht
	var zauber: float = faktoren["macht"]
	werte.stoss_schaden *= zauber
	werte.feuerlanze_schaden *= zauber

	# Talente: je Zweig ein Rang je gewähltem Talent, in der Reihenfolge von
	# KampfWerte.talente.
	if klinge >= 1:
		for nr: int in werte.schlag_nachlauf.size():
			werte.schlag_nachlauf[nr] *= 1.0 - werte.klinge_nachlauf_kuerzer
	if klinge >= 2:
		werte.rundumschlag_frei = true
	if klinge >= 3:
		for nr: int in werte.schlag_reichweite.size():
			werte.schlag_reichweite[nr] += werte.klinge_reichweite
		werte.schwer_reichweite_min += werte.klinge_reichweite
		werte.schwer_reichweite_max += werte.klinge_reichweite
	if klinge >= 4:
		werte.schlag_schaden[-1] *= 1.0 + werte.klinge_abschluss_schaden
	if klinge >= 5:
		werte.schwer_ladezeit *= 1.0 - werte.klinge_ladezeit_kuerzer

	if bollwerk >= 1:
		werte.held_leben *= 1.0 + werte.bollwerk_leben
	if bollwerk >= 2:
		werte.glutbastion_frei = true
	if bollwerk >= 3:
		werte.heilung_nach_welle += werte.bollwerk_heilung
		werte.hoelle_heilung_nach_raum += werte.bollwerk_heilung
		werte.verteidigung_heilung_je_welle += werte.bollwerk_heilung
	if bollwerk >= 4:
		werte.ausweichen_unverwundbar += werte.bollwerk_ausweichen_unverwundbar
	if bollwerk >= 5:
		werte.held_hieb_schaden_faktor *= 1.0 - werte.bollwerk_hieb_schaden_weniger

	if hoellenmacht >= 1:
		werte.glut_max += werte.hoellenmacht_glut
	if hoellenmacht >= 2:
		werte.feuerlanze_frei = true
	if hoellenmacht >= 3:
		werte.glut_je_treffer += werte.hoellenmacht_glut_je_treffer
	if hoellenmacht >= 4:
		werte.stoss_radius += werte.hoellenmacht_stoss_radius
	if hoellenmacht >= 5:
		werte.stoss_schaden *= 1.0 + werte.hoellenmacht_stoss_schaden
	return ""
