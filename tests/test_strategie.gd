extends "res://tests/test_basis.gd"
## Test des Strategie-Teils der Basis ohne Fenster: Anzeige, Aktionen und Meldungen.
## Gedrückt werden die Knöpfe des Bildschirms, gelesen seine Texte.
##
## Aufruf: godot --headless --path . --script res://tests/test_strategie.gd

const ENERGIE: String = "energie-1"


func _lauf() -> void:
	await _teste_anzeige()
	await _teste_prognose_horizont()
	await _teste_aktionen()
	await _teste_volle_anteile()
	await _teste_fehler()
	await _teste_einsatz_und_regeneration()
	await _teste_ende()
	await _teste_eigene_welt()


## Ohne Welt legt der Bildschirm selbst eine an.
func _neuer_schirm(welt: Welt) -> StrategieTeil:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var schirm: StrategieTeil = (load("res://spiel/strategie.tscn") as PackedScene).instantiate()
	schirm.welt = welt
	root.add_child(schirm)
	current_scene = schirm
	await process_frame
	return schirm


func _neue_welt() -> Welt:
	return Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)


func _text(schirm: StrategieTeil, knoten: String) -> String:
	return (schirm.find_child(knoten, true, false) as Label).text


func _druecke(schirm: StrategieTeil, knoten: String) -> void:
	(schirm.find_child(knoten, true, false) as Button).pressed.emit()


func _stelle(schirm: StrategieTeil, knoten: String, prozent: float) -> void:
	(schirm.find_child(knoten, true, false) as HSlider).value = prozent


## Die Beschriftungen der angebotenen Einsätze.
func _einsaetze(schirm: StrategieTeil) -> PackedStringArray:
	var texte: PackedStringArray = []
	for knopf in schirm.find_child("Einsaetze", true, false).get_children():
		texte.append((knopf as Button).text)
	return texte


## Wahr, wenn die Prognose im Bild die aktive Linie und ihre Tage bis zum Fall nennt.
func _prognose_stimmt(schirm: StrategieTeil, nummer: int) -> bool:
	var welt: Welt = schirm.welt
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[nummer]
	var faktor: float = welt.fuerst.druckfaktor(welt)
	var kurz: int = roundi(welt.front.tage_bis_fall_bei_sturm(abschnitt, welt.grunddruck(), faktor))
	var lang: int = roundi(welt.front.tage_bis_fall(abschnitt, welt.grunddruck(), faktor))
	var erwartet: String = "Prognose: Linie %d fällt in " % (abschnitt.linie + 1)
	erwartet += "%d Tagen" % lang if kurz == lang else "%d bis %d Tagen" % [kurz, lang]
	return lang > 1 and lang < Front.PROGNOSE_HORIZONT and _text(schirm, "Prognose%d" % nummer) == erwartet


## Wahr, wenn die Aktion eine Meldung zeigt und die Welt nicht ändert.
func _abgelehnt(schirm: StrategieTeil, aktion: Callable) -> bool:
	var vorher: Array = _abdruck(schirm.welt)
	aktion.call()
	return not _text(schirm, "Meldung").is_empty() and _abdruck(schirm.welt) == vorher


## Alles, was eine Handlung des Bildschirms an der Welt ändern kann, samt dem Stand des Zufalls.
func _abdruck(welt: Welt) -> Array:
	var bild: Array = [welt.tag, welt.ende, welt.rng.state, welt.energie_front, welt.beute_unaufgeteilt,
			welt.reserve_einheiten, welt.versorgung, welt.rueckhalt, welt.statistik.duplicate(), welt.held.energie,
			welt.held.kraft, welt.held.regeneration, welt.held.tode]
	for abschnitt in welt.front.abschnitte:
		bild.append_array([abschnitt.linie, abschnitt.zustand, abschnitt.truppen_eigen, abschnitt.truppen_kirche,
				abschnitt.befestigung, abschnitt.durchbruch_tage])
	return bild


## Drei Abschnitte mit je zwei Linien, Prognose, Energie und Versorgung, alles aus der Welt.
func _teste_anzeige() -> void:
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var linien: bool = welt.front.abschnitte.size() == 3
	var prognosen: bool = true
	for nummer in welt.front.abschnitte.size():
		linien = linien and _text(schirm, "Linien%d" % nummer) == "Linie 1: Zustand 100,0 von 100\nLinie 2: steht dahinter"
		prognosen = prognosen and _prognose_stimmt(schirm, nummer) and not _text(schirm, "Prognose%d" % nummer).contains(" bis ")
	pruefe(linien, "Der Bildschirm zeigt drei Abschnitte mit je zwei Linien")
	pruefe(prognosen, "Ohne Heer vor dem Abschnitt nennt die Prognose die Tage der Front als eine Zahl")
	pruefe(_text(schirm, "Kraefte0") == "Eigene Truppen 100 · Kirche 0 · Befestigung 0"
			and _text(schirm, "Kraefte1") == "Eigene Truppen 0 · Kirche 100 · Befestigung 0",
			"Eigene Truppen, Truppen der Kirche und Befestigung stehen je Abschnitt")
	pruefe(_text(schirm, "Kopf") == "Basis · Tag 1 · Seed 3" and _text(schirm, "Beute").ends_with(" 0,0")
			and _text(schirm, "EnergieFront").ends_with(" 0,0") and _text(schirm, "EnergieHeld").contains(" 10,0 ")
			and _text(schirm, "Reserve").contains(": 0 ")
			and _text(schirm, "Rueckhalt").contains(" 50,0 "), "Tag, Seed, Energie, Reserve und Rückhalt stehen im Bild")
	pruefe(_text(schirm, "Versorgung") == "Versorgung: 0,0 von 40,0 für den Produktionsstart (Einheit fertig nach 3 Tagen)",
			"Die Versorgung nennt die Schwelle für den Produktionsstart und die Dauer")
	pruefe(_einsaetze(schirm) == PackedStringArray(["Energie gewinnen (Hölle, Tiefe 1)"])
			and _text(schirm, "HeldStatus").contains("bereit"), "Ohne Durchbruch steht nur „Energie gewinnen“ zur Wahl")
	# Ein sichtbares Heer macht aus der Prognose eine Spanne.
	var bedroht: Front.Abschnitt = welt.front.abschnitte[1]
	bedroht.aufmarsch = 80.0
	welt.front.abschnitte[2].zustand = 40.0
	welt.front.abschnitte[2].linie = 1
	schirm.aktualisiere()
	pruefe(_prognose_stimmt(schirm, 1) and _text(schirm, "Prognose1").contains(" bis ")
			and _text(schirm, "Lage1") == "Heer davor 80", "Ein Heer vor dem Abschnitt macht die Prognose zur Spanne")
	pruefe(_text(schirm, "Linien2") == "Linie 1: gefallen\nLinie 2: Zustand 40,0 von 100" and _prognose_stimmt(schirm, 2),
			"Eine gefallene Linie steht im Bild, die Prognose gilt der Linie dahinter")
	bedroht.aufmarsch = 0.0
	bedroht.sturm_tage = 2
	bedroht.sturm_druck = 79.6
	schirm.aktualisiere()
	pruefe(_text(schirm, "Lage1") == "Heer davor 0 · Sturm noch 2 Tage, Druck 80",
			"Ein laufender Sturm zeigt Restdauer und gerundeten Druck")
	var eigene_themen: int = 0
	for knoten in schirm.find_children("*", "Control", true, false):
		if (knoten as Control).theme != null:
			eigene_themen += 1
	pruefe(schirm.theme != null and schirm.theme.resource_path == "res://spiel/thema.tres" and eigene_themen == 0
			and schirm.theme.get_type_variation_base(&"Meldung") == &"Label", "Der ganze Bildschirm nutzt das eine Theme")


func _teste_prognose_horizont() -> void:
	var welt: Welt = _neue_welt()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	abschnitt.befestigung = 200.0
	var faktor: float = welt.fuerst.druckfaktor(welt)
	var grunddruck: float = welt.grunddruck()
	var tagesverlust: float = welt.front.verlust(welt.front.druck(abschnitt, grunddruck, faktor),
			welt.front.verteidigung(abschnitt))
	# Die Linie fällt genau am Horizont, bei konstantem Verlust mitten am 60. Tag.
	abschnitt.zustand = tagesverlust * (float(Front.PROGNOSE_HORIZONT) - 0.5)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_text(schirm, "Prognose0") == "Prognose: Linie 1 hält 60 Tage oder länger",
			"Fällt die Linie am 60. Tag, meldet die Prognose „60 Tage oder länger“")

	abschnitt.zustand = 100.0
	abschnitt.aufmarsch = welt.werte.sturm_minimum + 60.0
	schirm.aktualisiere()
	var kurz: int = roundi(welt.front.tage_bis_fall_bei_sturm(abschnitt, grunddruck, faktor))
	pruefe(kurz > 1 and kurz < Front.PROGNOSE_HORIZONT
			and welt.front.tage_bis_fall(abschnitt, grunddruck, faktor) == float(Front.PROGNOSE_HORIZONT)
			and _text(schirm, "Prognose0") == "Prognose: Linie 1 fällt frühestens in %d Tagen" % kurz,
			"Erreicht nur die Prognose ohne Sturm den Horizont, zeigt der Bildschirm den frühesten Fall")


## Happy Path: Einsatz wählen, Beute aufteilen, befestigen, verbessern, Einheit zuweisen, Tag beenden.
func _teste_aktionen() -> void:
	var welt: Welt = _neue_welt()
	var werte: SimWerte = welt.werte
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var gewaehlt: Array[Option] = []
	schirm.einsatz_gewaehlt.connect(func(option: Option) -> void: gewaehlt.append(option))
	var vorher: Array = _abdruck(welt)
	_druecke(schirm, ENERGIE)
	pruefe(gewaehlt.size() == 1 and gewaehlt[0].art == "energie" and gewaehlt[0].tiefe == 1 and _abdruck(welt) == vorher,
			"Ein gewählter Einsatz geht als Option nach außen, die Welt bleibt bis zum Ausgang unverändert")
	# Den Einsatz spielt später das Spiel. Hier meldet der Test den Ausgang.
	welt.fuehre_aus(gewaehlt[0], Welt.Ausgang.new("erfolg", 10.0))
	schirm.aktualisiere()
	pruefe(_text(schirm, "Beute").ends_with(" 10,0") and _text(schirm, "Kopf").contains("Tag 2"),
			"Nach dem Einsatz zeigt der Bildschirm die Beute und den neuen Tag")

	var energie_held: float = welt.held.energie
	_stelle(schirm, "AnteilFront", 60.0)
	pruefe(_text(schirm, "AnteilFrontText").contains("60 %") and _text(schirm, "AnteilFrontText").contains(" 6,0")
			and _text(schirm, "AnteilFrontText").ends_with(" 4,0"), "Der Regler zeigt, wie die Beute aufgeteilt wird")
	_druecke(schirm, "Aufteilen")
	pruefe(is_equal_approx(welt.energie_front, 6.0) and is_equal_approx(welt.held.energie, energie_held + 4.0)
			and welt.beute_unaufgeteilt == 0.0, "„Beute aufteilen“ teilt die Beute in der Welt auf Front und Held auf")
	pruefe(_text(schirm, "Beute").ends_with(" 0,0") and _text(schirm, "EnergieFront").ends_with(" 6,0")
			and _text(schirm, "EnergieHeld").contains(" %s " % ("%.1f" % welt.held.energie).replace(".", ","))
			and _text(schirm, "Meldung").is_empty(), "Danach zeigt der Bildschirm die aufgeteilte Energie, ohne Meldung")

	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	var prognose: String = _text(schirm, "Prognose0")
	_stelle(schirm, "AnteilBefestigung", 50.0)
	_druecke(schirm, "Befestigen0")
	pruefe(is_equal_approx(abschnitt.befestigung, 3.0 * werte.befestigung_je_energie) and is_equal_approx(welt.energie_front, 3.0),
			"„Befestigen“ verbaut den eingestellten Anteil der Energie im Abschnitt")
	pruefe(_text(schirm, "Kraefte0").ends_with("Befestigung 12") and _text(schirm, "EnergieFront").ends_with(" 3,0")
			and _prognose_stimmt(schirm, 0) and _text(schirm, "Prognose0") != prognose,
			"Danach zeigt der Bildschirm Befestigung, Restenergie und eine längere Prognose")

	var kosten: float = welt.held.aufstiegskosten()
	var rueckhalt: String = _text(schirm, "Rueckhalt")
	energie_held = welt.held.energie
	_druecke(schirm, "Verbessern")
	pruefe(welt.held.kraft == 1 and is_equal_approx(welt.held.energie, energie_held - kosten),
			"„Held verbessern“ kostet eigene Energie in der Welt")
	var verbessern: Button = schirm.find_child("Verbessern", true, false)
	var preis: String = ("%.1f" % welt.held.aufstiegskosten()).replace(".", ",")
	pruefe(_text(schirm, "EnergieHeld").ends_with("Heldenstufe: 1") and verbessern.text == "Held verbessern (%s Energie)" % preis
			and _text(schirm, "Rueckhalt") != rueckhalt, "Danach zeigt der Bildschirm die Stufe, den nächsten Preis und den Rückhalt")

	# Fertige Einheiten warten in der Reserve. Bis dahin fällt in dieser Welt keine Linie.
	for i in 30:
		if welt.reserve_einheiten > 0:
			break
		_druecke(schirm, "TagBeenden")
	var truppen: float = welt.front.abschnitte[2].truppen_eigen
	pruefe(welt.reserve_einheiten == 1 and _text(schirm, "Reserve").contains(": 1 ") and welt.linien_gefallen() == 0,
			"„Tag beenden“ lässt Tage vergehen, bis eine Einheit in der Reserve steht (Tag %d)" % welt.tag)
	_druecke(schirm, "Zuweisen2")
	pruefe(welt.reserve_einheiten == 0 and welt.front.abschnitte[2].truppen_eigen == truppen + werte.einheit_staerke,
			"„Einheit zuweisen“ verstärkt den Abschnitt aus der Reserve")
	pruefe(_text(schirm, "Reserve").contains(": 0 ") and _prognose_stimmt(schirm, 2)
			and _text(schirm, "Kraefte2").begins_with("Eigene Truppen %d " % roundi(truppen + werte.einheit_staerke)),
			"Danach zeigt der Bildschirm die leere Reserve und die verstärkten Truppen")

	var prognosen: Array[String] = []
	for nummer in 3:
		prognosen.append(_text(schirm, "Prognose%d" % nummer))
	var tag: int = welt.tag
	_druecke(schirm, "TagBeenden")
	var geaendert: bool = false
	var stimmen: bool = true
	for nummer in 3:
		geaendert = geaendert or _text(schirm, "Prognose%d" % nummer) != prognosen[nummer]
		stimmen = stimmen and _prognose_stimmt(schirm, nummer)
	pruefe(welt.tag == tag + 1 and welt.statistik["tage_warten"] > 0 and _text(schirm, "Kopf").contains("Tag %d " % (welt.tag + 1)),
			"„Tag beenden“ lässt in der Welt einen Tag vergehen, der Bildschirm zeigt ihn")
	pruefe(geaendert and stimmen, "Nach dem Tag ändert sich die Prognose und stimmt mit der Front überein")


func _teste_volle_anteile() -> void:
	var welt: Welt = _neue_welt()
	var vorrat: float = 169.48674738744654
	welt.beute_unaufgeteilt = vorrat
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var energie_held: float = welt.held.energie
	_stelle(schirm, "AnteilFront", 100.0)
	_druecke(schirm, "Aufteilen")
	pruefe(welt.beute_unaufgeteilt == 0.0 and welt.energie_front == vorrat
			and welt.held.energie == energie_held and _text(schirm, "Meldung").is_empty(),
			"100 % übertragen die ganze Beute ohne Meldung an die Front")

	welt.energie_front = vorrat
	_stelle(schirm, "AnteilBefestigung", 100.0)
	_druecke(schirm, "Befestigen0")
	pruefe(welt.energie_front == 0.0
			and welt.front.abschnitte[0].befestigung == vorrat * welt.werte.befestigung_je_energie
			and _text(schirm, "Meldung").is_empty(), "100 % verbauen die ganze Frontenergie ohne Meldung")


## Was nicht gilt, zeigt eine Meldung und ändert die Welt nicht.
func _teste_fehler() -> void:
	var welt: Welt = _neue_welt()
	welt.held.energie = 0.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Zuweisen0")) and _text(schirm, "Meldung").contains("Reserve"),
			"Zuweisen ohne Einheit in der Reserve bleibt ohne Wirkung und zeigt eine Meldung")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Aufteilen")) and _abgelehnt(schirm, schirm.teile_auf.bind(5.0, 0.0)),
			"Beute aufteilen ohne Beute oder mit mehr als vorhanden zeigt eine Meldung")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Befestigen1")) and _abgelehnt(schirm, schirm.befestige.bind(1, 99.0)),
			"Befestigen ohne Energie oder mit mehr als vorhanden zeigt eine Meldung")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Verbessern")), "Verbessern ohne genug eigene Energie zeigt eine Meldung")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, ENERGIE)), "Ein Einsatz ohne angebundenes Spiel zeigt eine Meldung")
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Meldung").is_empty() and schirm.welt.tag == 1, "Eine Handlung, die gilt, räumt die Meldung ab")


## Ein Durchbruch bietet die Verteidigung an, ein Tod sperrt die Einsätze bis zum Ende der Regeneration.
func _teste_einsatz_und_regeneration() -> void:
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm) == PackedStringArray(["Abschnitt 2 verteidigen (Durchbruch)", "Energie gewinnen (Hölle, Tiefe 1)"])
			and _text(schirm, "Lage1").contains("Durchbruch offen noch 5 Tage"),
			"Ein offener Durchbruch steht im Bild und bietet den Verteidigungseinsatz an")
	welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("tod", 10.0))
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm).is_empty() and _text(schirm, "HeldStatus").contains("regeneriert noch 1 Tag")
			and _text(schirm, "Beute").ends_with(" 5,0"), "Nach einem Tod zeigt der Bildschirm die Regeneration und keinen Einsatz")
	var tag: int = welt.tag
	_druecke(schirm, "TagBeenden")
	pruefe(welt.tag == tag + 1 and welt.held.regeneration == 0 and welt.statistik["tage_regeneration"] == 1
			and not _einsaetze(schirm).is_empty() and _text(schirm, "HeldStatus").contains("bereit"),
			"„Tag beenden“ lässt den Tag der Regeneration ablaufen, danach stehen wieder Einsätze zur Wahl")


## Nach dem Ende der Welt gilt keine Handlung mehr.
func _teste_ende() -> void:
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	welt.energie_front = 5.0
	welt.beute_unaufgeteilt = 5.0
	welt.reserve_einheiten = 1
	welt.front.abschnitte[0].gefallen = true
	welt.ende = "thron"
	schirm.aktualisiere()
	pruefe(_text(schirm, "Prognose0") == "Prognose: Alle Linien gefallen",
			"Ein gefallener Abschnitt zeigt den Fall aller Linien")
	pruefe(_text(schirm, "HeldStatus") == "Die Welt ist beendet: der Thron ist gefallen." and _einsaetze(schirm).is_empty()
			and _text(schirm, "Kopf").contains("Ende nach"), "Das Ende der Welt steht im Bild")
	var gesperrt: bool = true
	for knoten: String in ["TagBeenden", "Aufteilen", "Befestigen0", "Zuweisen0", "Verbessern"]:
		gesperrt = gesperrt and _abgelehnt(schirm, _druecke.bind(schirm, knoten)) and _text(schirm, "Meldung") == "Die Welt ist beendet."
	pruefe(gesperrt, "Nach dem Ende der Welt zeigt jede Handlung eine Meldung")


func _teste_eigene_welt() -> void:
	var schirm: StrategieTeil = await _neuer_schirm(null)
	pruefe(schirm.welt != null and schirm.welt.spieler == null and schirm.welt.tag == 0
			and _text(schirm, "Kopf") == "Basis · Tag 1 · Seed %d" % schirm.welt.seed_wert,
			"Ohne übergebene Welt beginnt eine neue Welt ohne Bot, ihr Seed steht im Bild")
