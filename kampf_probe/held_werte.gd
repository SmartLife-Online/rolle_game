class_name HeldWerte
extends RefCounted
## Bildet die Kampfwerte des Helden aus seinem Stand, den Attributen und den
## Talenten: Stärke hebt den Schaden der Schläge, Zähigkeit das Leben, Macht die
## Glut und den Schaden der Zauber. Was der Rang eines Zweigs ändert, steht
## unten in wende_an(). Der letzte Rang eines Zweigs schaltet eine Fähigkeit
## über ihren Kampfwert frei, etwa rundumschlag_frei. Wie viel ein Punkt und ein
## Talent bringen, steht in kampf_werte.gd im Abschnitt „Heldenausbau“.
##
## Der Stand kommt als Daten. Die Funktion kennt weder die Welt noch den Helden
## der Weltsimulation. Die Kampf-Probe ruft sie vor Held.new() auf
## (KampfProbe._bilde_heldenwerte()), der Heldenbogen für seine Anzeige.

## Die Attribute mit Wirkung im Kampf, Schlüssel wie im Stand des Helden.
const ATTRIBUTE: Array[String] = ["staerke", "zaehigkeit", "macht"]


## Ändert die übergebenen Werte nach den Attributen, Schlüssel → Punkte, und
## nach den Talenten, Zweig → Zahl der gewählten Talente. Ein Attribut oder ein
## Zweig ohne Eintrag hat 0. Ohne Punkte und Talente bleiben alle Werte gleich.
## Liefert eine leere Meldung, wenn der Stand gilt. Sonst nennt sie den Grund,
## und die Werte bleiben unverändert.
static func wende_an(werte: KampfWerte, attribute: Dictionary[String, int], talente: Dictionary[String, int]) -> String:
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
	var staerke: int = attribute.get("staerke", 0)
	var zaehigkeit: int = attribute.get("zaehigkeit", 0)
	var macht: int = attribute.get("macht", 0)
	var klinge: int = talente.get("klinge", 0)
	var bollwerk: int = talente.get("bollwerk", 0)
	var hoellenmacht: int = talente.get("hoellenmacht", 0)

	var schlaege: float = 1.0 + werte.staerke_schaden_je_punkt * staerke
	for nr: int in werte.schlag_schaden.size():
		werte.schlag_schaden[nr] *= schlaege
	werte.schwer_schaden_min *= schlaege
	werte.schwer_schaden_max *= schlaege
	werte.rundumschlag_schaden *= schlaege

	werte.held_leben += werte.zaehigkeit_leben_je_punkt * zaehigkeit

	werte.glut_max += werte.macht_glut_je_punkt * macht
	var zauber: float = 1.0 + werte.macht_zauber_schaden_je_punkt * macht
	werte.stoss_schaden *= zauber
	werte.feuerlanze_schaden *= zauber

	# Talente: je Zweig ein Rang je gewähltem Talent, in der Reihenfolge von
	# KampfWerte.talente.
	if klinge >= 1:
		for nr: int in werte.schlag_nachlauf.size():
			werte.schlag_nachlauf[nr] *= 1.0 - werte.klinge_nachlauf_kuerzer
	if klinge >= 2:
		for nr: int in werte.schlag_reichweite.size():
			werte.schlag_reichweite[nr] += werte.klinge_reichweite
		werte.schwer_reichweite_min += werte.klinge_reichweite
		werte.schwer_reichweite_max += werte.klinge_reichweite
	if klinge >= 3:
		werte.schlag_schaden[-1] *= 1.0 + werte.klinge_abschluss_schaden
	if klinge >= 4:
		werte.schwer_ladezeit *= 1.0 - werte.klinge_ladezeit_kuerzer
	if klinge >= 5:
		werte.rundumschlag_frei = true

	if bollwerk >= 1:
		werte.held_leben += werte.bollwerk_leben
	if bollwerk >= 2:
		werte.heilung_nach_welle += werte.bollwerk_heilung
		werte.hoelle_heilung_nach_raum += werte.bollwerk_heilung
		werte.verteidigung_heilung_je_welle += werte.bollwerk_heilung
	if bollwerk >= 3:
		werte.ausweichen_unverwundbar += werte.bollwerk_ausweichen_unverwundbar
	if bollwerk >= 4:
		werte.held_hieb_schaden_faktor *= 1.0 - werte.bollwerk_hieb_schaden_weniger
	if bollwerk >= 5:
		werte.glutbastion_frei = true

	if hoellenmacht >= 1:
		werte.glut_max += werte.hoellenmacht_glut
	if hoellenmacht >= 2:
		werte.glut_je_treffer += werte.hoellenmacht_glut_je_treffer
	if hoellenmacht >= 3:
		werte.stoss_radius += werte.hoellenmacht_stoss_radius
	if hoellenmacht >= 4:
		werte.stoss_schaden *= 1.0 + werte.hoellenmacht_stoss_schaden
	if hoellenmacht >= 5:
		werte.feuerlanze_frei = true
	return ""
