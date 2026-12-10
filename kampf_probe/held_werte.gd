class_name HeldWerte
extends RefCounted
## Bildet die Kampfwerte des Helden aus seinem Stand, hier den Attributen:
## Stärke hebt den Schaden der Schläge, Zähigkeit das Leben, Macht die Glut und
## den Schaden der Zauber. Wie viel ein Punkt bringt, steht in kampf_werte.gd
## im Abschnitt „Heldenausbau“.
##
## Der Stand kommt als Daten. Die Funktion kennt weder die Welt noch den Helden
## der Weltsimulation. Die Kampf-Probe ruft sie vor Held.new() auf
## (KampfProbe._bilde_heldenwerte()), der Heldenbogen für seine Anzeige.

## Die Attribute mit Wirkung im Kampf, Schlüssel wie im Stand des Helden.
const ATTRIBUTE: Array[String] = ["staerke", "zaehigkeit", "macht"]


## Ändert die übergebenen Werte nach den Attributen, Schlüssel → Punkte. Ein
## Attribut ohne Eintrag hat 0 Punkte, ohne Punkte bleiben alle Werte gleich.
## Liefert eine leere Meldung, wenn der Stand gilt. Sonst nennt sie den Grund,
## und die Werte bleiben unverändert.
static func wende_an(werte: KampfWerte, attribute: Dictionary[String, int]) -> String:
	for name_attribut: String in attribute:
		if not name_attribut in ATTRIBUTE:
			return "Das Attribut %s hat keine Wirkung im Kampf (HeldWerte.ATTRIBUTE)." % name_attribut
		if attribute[name_attribut] < 0:
			return "Das Attribut %s hat %d Punkte, weniger als 0." % [name_attribut, attribute[name_attribut]]
	var staerke: int = attribute.get("staerke", 0)
	var zaehigkeit: int = attribute.get("zaehigkeit", 0)
	var macht: int = attribute.get("macht", 0)

	var schlaege: float = 1.0 + werte.staerke_schaden_je_punkt * staerke
	for nr: int in werte.schlag_schaden.size():
		werte.schlag_schaden[nr] *= schlaege
	werte.schwer_schaden_min *= schlaege
	werte.schwer_schaden_max *= schlaege

	werte.held_leben += werte.zaehigkeit_leben_je_punkt * zaehigkeit

	werte.glut_max += werte.macht_glut_je_punkt * macht
	werte.stoss_schaden *= 1.0 + werte.macht_zauber_schaden_je_punkt * macht
	return ""
