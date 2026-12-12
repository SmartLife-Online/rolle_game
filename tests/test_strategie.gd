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
	await _teste_rueckmarsch()
	await _teste_volle_anteile()
	await _teste_fehler()
	await _teste_heldenbogen()
	await _teste_kampfwerte_im_heldenbogen()
	await _teste_talente_im_heldenbogen()
	await _teste_rundumschlag_im_heldenbogen()
	await _teste_feuerlanze_im_heldenbogen()
	await _teste_ausruestung_im_heldenbogen()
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
	var bild: Array = [welt.tag, welt.ende, welt.rng.state, welt.erz,
			welt.reserve_einheiten, welt.versorgung, welt.rueckhalt, welt.statistik.duplicate(), welt.held.energie,
			welt.held.kraft, welt.held.attribute.duplicate(), welt.held.talente.duplicate(), welt.held.regeneration, welt.held.tode,
			welt.held.rucksack.duplicate(true), welt.held.plaetze.duplicate(true)]
	for abschnitt in welt.front.abschnitte:
		bild.append_array([abschnitt.linie, abschnitt.zustand, abschnitt.truppen_eigen, abschnitt.truppen_kirche,
				abschnitt.befestigung, abschnitt.durchbruch_tage])
	return bild


## Drei Abschnitte mit je zwei Linien, Prognose, Erz, Energie und Versorgung, alles aus der Welt.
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
	pruefe(_text(schirm, "Kopf") == "Basis · Tag 1 · Seed 3" and _text(schirm, "Erz") == "Erz der Basis: 0,0"
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: 10,0 · Heldenstufe: 0"
			and _text(schirm, "Reserve").contains(": 0 ")
			and _text(schirm, "Rueckhalt").contains(" 50,0 "), "Tag, Seed, Erz der Basis, Energie des Helden, Reserve und Rückhalt stehen im Bild")
	pruefe(_text(schirm, "ErzHinweis").contains("Befestigung") and _text(schirm, "EnergieHinweis").contains("Stufen") and _text(schirm, "EnergieHinweis").contains("beim Verteidigen")
			and schirm.find_child("Aufteilen", true, false) == null and schirm.find_child("AnteilFront", true, false) == null
			and schirm.find_child("Beute", true, false) == null,
			"Je Währung steht, wofür sie gilt, einen Schritt zum Aufteilen der Beute gibt es nicht")
	pruefe(_text(schirm, "Versorgung") == "Versorgung: 0,0 von 40,0 für den Produktionsstart (Einheit fertig nach 3 Tagen)",
			"Die Versorgung nennt die Schwelle für den Produktionsstart und die Dauer")
	pruefe(_einsaetze(schirm) == PackedStringArray(["Energie und Erz gewinnen (Hölle, Tiefe 1)"])
			and _text(schirm, "HeldStatus").contains("bereit"), "Ohne Durchbruch steht nur der Einsatz in der Hölle zur Wahl")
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


## Happy Path: Einsatz wählen, Energie und Erz kommen getrennt an, befestigen, aufsteigen, Einheit zuweisen, Tag beenden.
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
	var energie_held: float = welt.held.energie
	welt.fuehre_aus(gewaehlt[0], Welt.Ausgang.new("erfolg", 4.0, 6.0))
	schirm.aktualisiere()
	pruefe(is_equal_approx(welt.erz, 6.0) and is_equal_approx(welt.held.energie, energie_held + 4.0)
			and _text(schirm, "Erz") == "Erz der Basis: 6,0"
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: %s · Heldenstufe: 0" % _zahl(energie_held + 4.0)
			and _text(schirm, "Kopf").contains("Tag 2") and _text(schirm, "Meldung").is_empty(),
			"Nach dem Einsatz zeigt der Bildschirm das Erz der Basis, die Energie des Helden und den neuen Tag, ohne Schritt dazwischen")

	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	var prognose: String = _text(schirm, "Prognose0")
	_stelle(schirm, "AnteilBefestigung", 50.0)
	pruefe(_text(schirm, "AnteilBefestigungText") == "50 % je „Befestigen“: 3,0 Erz für 12 Befestigung",
			"Der Regler zeigt, wie viel Erz ein Druck auf „Befestigen“ verbaut")
	energie_held = welt.held.energie
	_druecke(schirm, "Befestigen0")
	pruefe(is_equal_approx(abschnitt.befestigung, 3.0 * werte.befestigung_je_erz) and is_equal_approx(welt.erz, 3.0)
			and welt.held.energie == energie_held,
			"„Befestigen“ verbaut den eingestellten Anteil des Erzes im Abschnitt, die Energie des Helden bleibt")
	pruefe(_text(schirm, "Kraefte0").ends_with("Befestigung 12") and _text(schirm, "Erz").ends_with(" 3,0")
			and _prognose_stimmt(schirm, 0) and _text(schirm, "Prognose0") != prognose,
			"Danach zeigt der Bildschirm Befestigung, restliches Erz und eine längere Prognose")

	var kosten: float = welt.held.aufstiegskosten()
	var rueckhalt: String = _text(schirm, "Rueckhalt")
	_druecke(schirm, "Ansicht")
	_druecke(schirm, "Aufsteigen")
	_druecke(schirm, "Ansicht")
	pruefe(welt.held.kraft == 1 and is_equal_approx(welt.held.energie, energie_held - kosten) and is_equal_approx(welt.erz, 3.0),
			"„Aufsteigen“ im Heldenbogen kostet eigene Energie in der Welt, das Erz der Basis bleibt")
	pruefe(_text(schirm, "EnergieHeld") == "Eigene Energie des Helden: %s · Heldenstufe: 1" % Heldenbogen.energie_text(welt.held.energie)
			and _text(schirm, "Rueckhalt") != rueckhalt and schirm.find_child("Verbessern", true, false) == null,
			"Zurück in der Basis stehen die Stufe, die Restenergie und der Rückhalt im Bild, „Held verbessern“ gibt es nicht mehr")

	# Fertige Einheiten warten in der Reserve. Bis dahin fällt in dieser Welt keine Linie.
	for i in 30:
		if welt.reserve_einheiten > 0:
			break
		_druecke(schirm, "TagBeenden")
	var truppen: float = welt.front.abschnitte[1].truppen_eigen
	pruefe(welt.reserve_einheiten == 1 and _text(schirm, "Reserve").contains(": 1 ") and welt.linien_gefallen() == 0,
			"„Tag beenden“ lässt Tage vergehen, bis eine Einheit in der Reserve steht (Tag %d)" % welt.tag)
	var ankunft: int = welt.tag + 3
	var prognose_vorher: String = _text(schirm, "Prognose1")
	_druecke(schirm, "Zuweisen1")
	pruefe(welt.reserve_einheiten == 0 and _text(schirm, "Reserve").contains(": 0 ")
			and _text(schirm, "Prognose1") == prognose_vorher and welt.tag == ankunft - 3,
			"„Einheit zuweisen“ leert die Reserve, die Prognose und der Tag bleiben gleich")
	werte.verschleiss_truppen = 0.0
	for i in 3:
		pruefe(_text(schirm, "Unterwegs1").contains("1 Trupp unterwegs zu Linie 1 · Ankunft Tag %d" % ankunft)
				and _text(schirm, "Unterwegs2").is_empty() and _prognose_stimmt(schirm, 1)
				and welt.front.abschnitte[1].truppen_eigen == truppen,
				"Abschnitt 2 zeigt den Marsch mit festem Ankunftstag, ohne vorzeitige Verstärkung")
		_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Unterwegs1").is_empty() and _prognose_stimmt(schirm, 1)
			and _text(schirm, "Kraefte1").begins_with("Eigene Truppen %d " % roundi(truppen + werte.einheit_staerke)),
			"Nach drei Tagen erscheinen die angekommenen Truppen in der Verteidigung von Abschnitt 2")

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


func _teste_rueckmarsch() -> void:
	var welt: Welt = _neue_welt()
	var trupp: Trupp = welt.front.trupps[0]
	welt.ziehe([trupp], "A3L1")
	welt.front.abschnitte[1].zustand = 0.1
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Unterwegs0").contains("1 Trupp unterwegs zu Linie 1 · Ankunft Tag 2")
			and _text(schirm, "Unterwegs2").is_empty() and not trupp.steht_in("A1L1"),
			"Beim Umkehren wechselt die Ankunftsanzeige zum Startabschnitt")
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Unterwegs0").is_empty() and trupp.steht_in("A1L1"),
			"Nach der Rückkehr entfällt die Ankunftsanzeige")


func _teste_volle_anteile() -> void:
	var welt: Welt = _neue_welt()
	var vorrat: float = 169.48674738744654
	welt.erz = vorrat
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var energie_held: float = welt.held.energie
	_stelle(schirm, "AnteilBefestigung", 100.0)
	_druecke(schirm, "Befestigen0")
	pruefe(welt.erz == 0.0 and welt.held.energie == energie_held
			and welt.front.abschnitte[0].befestigung == vorrat * welt.werte.befestigung_je_erz
			and _text(schirm, "Meldung").is_empty(), "100 % verbauen das ganze Erz ohne Meldung")


## Was nicht gilt, zeigt eine Meldung und ändert die Welt nicht.
func _teste_fehler() -> void:
	var welt: Welt = _neue_welt()
	welt.held.energie = 0.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Zuweisen0")) and _text(schirm, "Meldung").contains("Reserve"),
			"Zuweisen ohne Einheit in der Reserve bleibt ohne Wirkung und zeigt eine Meldung")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Befestigen1")) and _abgelehnt(schirm, schirm.befestige.bind(1, 99.0)),
			"Befestigen ohne Erz oder mit mehr als vorhanden zeigt eine Meldung")
	welt.held.energie = 50.0
	schirm.aktualisiere()
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Befestigen1")) and _text(schirm, "Meldung").contains("Erz"),
			"Die Energie des Helden bezahlt keine Befestigung")
	welt.held.energie = 0.0
	welt.erz = 50.0
	schirm.aktualisiere()
	_druecke(schirm, "Ansicht")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Aufsteigen")) and _text(schirm, "Meldung").begins_with("Ein Aufstieg kostet "),
			"Das Erz der Basis bezahlt keine Stufe des Helden")
	_druecke(schirm, "Ansicht")
	welt.erz = 0.0
	schirm.aktualisiere()
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, ENERGIE)), "Ein Einsatz ohne angebundenes Spiel zeigt eine Meldung")
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Meldung").is_empty() and schirm.welt.tag == 1, "Eine Handlung, die gilt, räumt die Meldung ab")


## Der Heldenbogen: aufsteigen und Punkte verteilen über die Welt. Was nicht gilt, lehnt sie ab.
func _teste_heldenbogen() -> void:
	var welt: Welt = _neue_welt()
	var kosten: float = welt.held.aufstiegskosten()
	# Energie für genau eine Stufe.
	welt.held.energie = kosten + 1.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var basis := schirm.find_child("Basis", true, false) as Control
	var bogen := schirm.find_child("Heldenbogen", true, false) as Heldenbogen
	var ansicht := schirm.find_child("Ansicht", true, false) as Button
	pruefe(basis.visible and not bogen.visible and ansicht.text == "Heldenbogen" and bogen is ScrollContainer,
			"Der Strategie-Teil beginnt in der Basis, der Heldenbogen ist ein eigener Bereich zum Scrollen")
	schirm.melde("Alte Meldung")
	var vorher: Array = _abdruck(welt)
	_druecke(schirm, "Ansicht")
	pruefe(bogen.visible and not basis.visible and ansicht.text == "Zur Basis" and _text(schirm, "Kopf") == "Heldenbogen · Tag 1 · Seed 3"
			and _text(schirm, "Meldung").is_empty() and _abdruck(welt) == vorher,
			"Der Knopf oben wechselt zum Heldenbogen, die Welt bleibt dabei unverändert")
	pruefe(_text(schirm, "HeldStufe") == "Heldenstufe: 0" and _text(schirm, "HeldEnergie") == "Eigene Energie: %s" % _zahl(kosten + 1.0)
			and _text(schirm, "HeldKosten") == "Nächste Stufe: %s Energie" % _zahl(kosten)
			and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 0" and _attribute(schirm) == "Stärke: 0, Zähigkeit: 0, Macht: 0",
			"Der Heldenbogen zeigt Stufe, eigene Energie, Kosten der nächsten Stufe, freie Punkte und drei Attribute")
	pruefe(_text(schirm, "HeldRueckhalt").contains("um 0,375, höchstens bis 0."), "Der Hinweis nennt den genauen Rückhaltverlust und seine Untergrenze")
	var namen: bool = true
	for schluessel: String in welt.held.attribute:
		namen = namen and Heldenbogen.ATTRIBUT_NAMEN.has(schluessel)
	pruefe(namen and Heldenbogen.ATTRIBUT_NAMEN.size() == welt.held.attribute.size(), "Jedes Attribut des Helden hat einen Namen im Bild")

	_druecke(schirm, "Aufsteigen")
	pruefe(welt.held.kraft == 1 and is_equal_approx(welt.held.energie, 1.0) and _text(schirm, "HeldStufe") == "Heldenstufe: 1"
			and _text(schirm, "HeldEnergie") == "Eigene Energie: 1,0"
			and _text(schirm, "HeldKosten") == "Nächste Stufe: %s Energie" % _zahl(welt.held.aufstiegskosten())
			and welt.held.aufstiegskosten() > kosten and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 2"
			and _text(schirm, "HeldRueckhalt").ends_with(" %s." % _zahl(welt.rueckhalt)) and _text(schirm, "Meldung").is_empty(),
			"Nach dem Aufstieg zeigt der Heldenbogen die neue Stufe, die Restenergie, die Kosten der nächsten Stufe und die freien Punkte")
	_druecke(schirm, "Verteilen_staerke")
	pruefe(welt.held.attribute["staerke"] == 1 and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 1"
			and _attribute(schirm) == "Stärke: 1, Zähigkeit: 0, Macht: 0", "Ein verteilter Punkt erscheint sofort")
	_druecke(schirm, "Verteilen_macht")
	pruefe(welt.held.attribute == {"staerke": 1, "zaehigkeit": 0, "macht": 1} and welt.held.freie_attributpunkte() == 0
			and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 0" and _attribute(schirm) == "Stärke: 1, Zähigkeit: 0, Macht: 1"
			and _text(schirm, "Meldung").is_empty(), "Nach zwei Punkten zeigt die Ansicht die Attribute der Welt, ohne Meldung")

	welt.held.energie = welt.held.aufstiegskosten() - 0.025
	schirm.aktualisiere()
	var verfuegbar: String = _zahl(welt.held.aufstiegskosten() - 0.1)
	pruefe(_text(schirm, "HeldEnergie") == "Eigene Energie: %s" % verfuegbar
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: %s · Heldenstufe: 1" % verfuegbar
			and _text(schirm, "HeldKosten") == "Nächste Stufe: %s Energie" % _zahl(welt.held.aufstiegskosten()),
			"Knapp unter den Aufstiegskosten zeigen Basis und Heldenbogen das niedrigere Zehntel")
	var spielwerte := SimWerte.new()
	pruefe(_auf_zehnteln(spielwerte.kraft_kosten) and _auf_zehnteln(spielwerte.kraft_kostenanstieg),
			"Die Aufstiegskosten liegen auf Zehnteln. Sonst passen Heldenbogen.energie_text() und die Kostenzeile "
			+ "im Heldenbogen nicht mehr zur Regel der Welt und müssen angepasst werden")
	var texte: PackedStringArray = _texte(bogen)
	var aufsteigen := bogen.find_child("Aufsteigen", true, false) as Button
	pruefe(aufsteigen.is_visible_in_tree() and not aufsteigen.disabled, "Aufsteigen bleibt bei fehlender Energie bedienbar")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Aufsteigen")) and _text(schirm, "Meldung").begins_with("Ein Aufstieg kostet ")
			and _texte(bogen) == texte, "Aufsteigen ohne genug eigene Energie ändert nichts, der Grund steht im Bild")
	var verteilen := bogen.find_child("Verteilen_zaehigkeit", true, false) as Button
	pruefe(verteilen.is_visible_in_tree() and not verteilen.disabled, "Punkt auf Zähigkeit bleibt ohne freien Punkt bedienbar")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Verteilen_zaehigkeit"))
			and _text(schirm, "Meldung") == "Der Held hat keinen freien Attributpunkt." and _texte(bogen) == texte,
			"Verteilen ohne freien Punkt ändert nichts, der Grund steht im Bild")
	pruefe(_abgelehnt(schirm, schirm.verteile_attribut.bind("glueck")) and _text(schirm, "Meldung").contains("glueck")
			and _texte(bogen) == texte, "Ein unbekanntes Attribut lehnt die Welt mit Meldung ab")
	_druecke(schirm, "Ansicht")
	pruefe(basis.visible and not bogen.visible and ansicht.text == "Heldenbogen" and _text(schirm, "Kopf") == "Basis · Tag 1 · Seed 3"
			and _text(schirm, "Meldung").is_empty(), "Derselbe Knopf führt zurück in die Basis")


## Der Heldenbogen zeigt je Attribut, was der nächste Punkt bewirkt, und die
## Kampfwerte, die HeldWerte aus den Attributen der Welt bildet.
func _teste_kampfwerte_im_heldenbogen() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 1
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ansicht")
	var ohne_punkte: String = _text(schirm, "Kampfwerte")
	pruefe(ohne_punkte == _kampfwerte(grund) and ohne_punkte.begins_with("Leben: ") and ohne_punkte.contains("\nGlut: ")
			and ohne_punkte.contains(" Schaden"), "Ohne Punkte zeigt der Heldenbogen die Grundwerte für Leben, Schaden und Glut")
	var staerke: String = _text(schirm, "Naechster_staerke")
	pruefe(_text(schirm, "Naechster_zaehigkeit") == "Nächster Punkt: Leben %s" % _wert(grund.held_leben + grund.zaehigkeit_leben_je_punkt)
			and _text(schirm, "Naechster_macht") == "Nächster Punkt: Glut %s, Dämonischer Stoß %s Schaden" % [
			_wert(grund.glut_max + grund.macht_glut_je_punkt), _wert(grund.stoss_schaden * (1.0 + grund.macht_zauber_schaden_je_punkt))]
			and staerke.begins_with("Nächster Punkt: Schlagfolge ") and staerke.contains(", Schwerer Schlag %s bis " % _wert(
			grund.schwer_schaden_min * (1.0 + grund.staerke_schaden_je_punkt))) and not staerke.contains("Leben")
			and not staerke.contains("Glut"), "Je Attribut steht, was der nächste Punkt bewirkt (%s)" % staerke)

	_druecke(schirm, "Verteilen_staerke")
	_druecke(schirm, "Verteilen_macht")
	var erwartet := KampfWerte.new()
	var abgelehnt: String = HeldWerte.wende_an(erwartet, welt.held.attribute, welt.held.talente)
	pruefe(abgelehnt.is_empty() and welt.held.attribute == {"staerke": 1, "zaehigkeit": 0, "macht": 1}
			and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet) and _text(schirm, "Kampfwerte") != ohne_punkte
			and _text(schirm, "Naechster_staerke") != staerke,
			"Nach verteilten Punkten zeigt der Heldenbogen die Kampfwerte, die HeldWerte daraus bildet")

	welt.held.attribute["glueck"] = 1
	schirm.aktualisiere()
	pruefe(_text(schirm, "Kampfwerte").contains("glueck") and _text(schirm, "Kampfwerte") == HeldWerte.wende_an(KampfWerte.new(), welt.held.attribute, welt.held.talente)
			and _text(schirm, "Naechster_macht").contains("glueck"),
			"Kennt HeldWerte ein Attribut nicht, steht die Meldung statt der Kampfwerte im Bild")

	# Mit einem Punkt mehr wäre der Stand gültig. Die Vorschau zeigt trotzdem den Grund.
	welt.held.attribute.erase("glueck")
	welt.held.attribute["macht"] = -1
	schirm.aktualisiere()
	var grund_negativ: String = _text(schirm, "Kampfwerte")
	pruefe(grund_negativ.contains("macht") and grund_negativ == HeldWerte.wende_an(KampfWerte.new(), welt.held.attribute, welt.held.talente)
			and _text(schirm, "Naechster_staerke") == grund_negativ and _text(schirm, "Naechster_zaehigkeit") == grund_negativ
			and _text(schirm, "Naechster_macht") == grund_negativ,
			"Bei negativen Punkten nennt auch die Vorschau jedes Attributs den Grund")


## Der Heldenbogen zeigt die drei Zweige mit gewählten, wählbaren und gesperrten
## Talenten und ihrer Beschreibung. Gewählt wird über die Welt. Was nicht gilt,
## lehnt sie ab.
func _teste_talente_im_heldenbogen() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var bogen := schirm.find_child("Heldenbogen", true, false) as Heldenbogen
	_druecke(schirm, "Ansicht")
	var namen: bool = Heldenbogen.ZWEIG_NAMEN.size() == welt.held.talente.size()
	var beschrieben: bool = true
	for zweig: String in welt.held.talente:
		namen = namen and Heldenbogen.ZWEIG_NAMEN.has(zweig)
		for nr: int in welt.werte.held_talente_je_zweig[zweig]:
			var talent := grund.talente[zweig][nr] as KampfWerte.Talent
			beschrieben = beschrieben and _text(schirm, "Talent_%s_%d" % [zweig, nr + 1]) == "Gesperrt: %s" % talent.name \
					and _text(schirm, "Beschreibung_%s_%d" % [zweig, nr + 1]) == talent.beschreibung
	pruefe(namen and welt.held.talente.size() == 3, "Jeder der drei Zweige hat einen Namen im Bild")
	pruefe(beschrieben and _text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 0",
			"Ohne Talentpunkt zeigt der Heldenbogen jedes Talent gesperrt, mit Name und Beschreibung")
	var texte: PackedStringArray = _texte(bogen)
	var waehlen := bogen.find_child("Waehlen_bollwerk", true, false) as Button
	pruefe(waehlen.is_visible_in_tree() and not waehlen.disabled, "„Nächstes Talent wählen“ bleibt ohne freien Punkt bedienbar")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Waehlen_bollwerk"))
			and _text(schirm, "Meldung") == "Der Held hat keinen freien Talentpunkt." and _texte(bogen) == texte,
			"Wählen ohne freien Talentpunkt ändert nichts, der Grund steht im Bild")

	welt.held.kraft = 2
	schirm.aktualisiere()
	pruefe(_text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 2" and _staende(schirm, "klinge") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "bollwerk") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "hoellenmacht") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt",
			"Mit freien Talentpunkten ist das erste Talent jedes Zweigs wählbar")
	_druecke(schirm, "Waehlen_bollwerk")
	pruefe(welt.held.talente["bollwerk"] == 1 and _text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 1"
			and _staende(schirm, "bollwerk") == "Gewählt, Wählbar, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "klinge") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt" and _text(schirm, "Meldung").is_empty(),
			"Ein gewähltes Talent erscheint sofort, das nächste des Zweigs wird wählbar")
	_druecke(schirm, "Waehlen_bollwerk")
	var erwartet := KampfWerte.new()
	var gilt: String = HeldWerte.wende_an(erwartet, welt.held.attribute, welt.held.talente)
	pruefe(welt.held.talente == {"klinge": 0, "bollwerk": 2, "hoellenmacht": 0} and _text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 0"
			and _staende(schirm, "bollwerk") == "Gewählt, Gewählt, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "klinge") == "Gesperrt, Gesperrt, Gesperrt, Gesperrt, Gesperrt",
			"Nach zwei Talenten sind die Punkte verbraucht, alle übrigen Talente sind gesperrt")
	pruefe(gilt.is_empty() and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Kampfwerte").begins_with("Leben: %s\n" % _wert(grund.held_leben + grund.bollwerk_leben)),
			"Die Kampfwerte im Heldenbogen rechnen die Talente ein (%s)" % _text(schirm, "Kampfwerte").get_slice("\n", 0))

	welt.held.kraft = 12
	var voll: int = welt.werte.held_talente_je_zweig["bollwerk"]
	for nr: int in voll - 2:
		_druecke(schirm, "Waehlen_bollwerk")
	pruefe(welt.held.talente["bollwerk"] == voll and _staende(schirm, "bollwerk") == "Gewählt, Gewählt, Gewählt, Gewählt, Gewählt"
			and _abgelehnt(schirm, _druecke.bind(schirm, "Waehlen_bollwerk"))
			and _text(schirm, "Meldung") == "Im Zweig bollwerk sind alle %d Talente gewählt." % voll,
			"In einem vollen Zweig ändert Wählen nichts, der Grund steht im Bild")
	pruefe(_abgelehnt(schirm, schirm.waehle_talent.bind("glueck")) and _text(schirm, "Meldung").contains("glueck"),
			"Einen unbekannten Zweig lehnt die Welt mit Meldung ab")

	welt.held.talente["klinge"] = grund.talente["klinge"].size() + 1
	schirm.aktualisiere()
	pruefe(_text(schirm, "Kampfwerte").contains("Zweig klinge")
			and _text(schirm, "Kampfwerte") == HeldWerte.wende_an(KampfWerte.new(), welt.held.attribute, welt.held.talente),
			"Gilt der Stand der Talente im Kampf nicht, steht die Meldung statt der Kampfwerte im Bild")


## Erst das fünfte Talent der Klinge bringt den Rundumschlag in die Kampfwerte.
## Dann nennt „Nächster Punkt“ bei Stärke auch seinen Schaden.
func _teste_rundumschlag_im_heldenbogen() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 5
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ansicht")
	for nr: int in 4:
		_druecke(schirm, "Waehlen_klinge")
	var erwartet := KampfWerte.new()
	var gilt: String = HeldWerte.wende_an(erwartet, welt.held.attribute, welt.held.talente)
	pruefe(gilt.is_empty() and welt.held.talente["klinge"] == 4 and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and not _text(schirm, "Kampfwerte").contains("Rundumschlag") and not _text(schirm, "Naechster_staerke").contains("Rundumschlag"),
			"Mit vier Talenten der Klinge nennt der Heldenbogen den Rundumschlag nicht unter den Kampfwerten")

	_druecke(schirm, "Waehlen_klinge")
	erwartet = KampfWerte.new()
	gilt = HeldWerte.wende_an(erwartet, welt.held.attribute, welt.held.talente)
	var mehr: float = grund.rundumschlag_schaden * (1.0 + grund.staerke_schaden_je_punkt)
	pruefe(gilt.is_empty() and welt.held.talente["klinge"] == 5 and erwartet.rundumschlag_frei
			and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Kampfwerte").ends_with("\nRundumschlag: %s Schaden" % _wert(grund.rundumschlag_schaden)),
			"Mit dem fünften Talent der Klinge zeigt der Heldenbogen den Schaden des Rundumschlags (%s)" % _text(
			schirm, "Kampfwerte").get_slice("\n", 5))
	pruefe(_text(schirm, "Naechster_staerke").begins_with("Nächster Punkt: Schlagfolge ")
			and _text(schirm, "Naechster_staerke").ends_with(", Rundumschlag %s Schaden" % _wert(mehr)) and mehr > grund.rundumschlag_schaden
			and not _text(schirm, "Naechster_zaehigkeit").contains("Rundumschlag")
			and not _text(schirm, "Naechster_macht").contains("Rundumschlag"),
			"Nur bei Stärke nennt „Nächster Punkt“ den neuen Schaden des Rundumschlags (%s)" % _text(schirm, "Naechster_staerke"))

	_druecke(schirm, "Verteilen_staerke")
	pruefe(welt.held.attribute["staerke"] == 1
			and _text(schirm, "Kampfwerte").ends_with("\nRundumschlag: %s Schaden" % _wert(mehr)),
			"Ein Punkt in Stärke hebt den gezeigten Schaden des Rundumschlags")


## Erst das fünfte Talent der Höllenmacht bringt die Feuerlanze in die
## Kampfwerte. Dann nennt „Nächster Punkt“ bei Macht auch ihren Schaden.
func _teste_feuerlanze_im_heldenbogen() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 5
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ansicht")
	for nr: int in 4:
		_druecke(schirm, "Waehlen_hoellenmacht")
	var erwartet := KampfWerte.new()
	var gilt: String = HeldWerte.wende_an(erwartet, welt.held.attribute, welt.held.talente)
	pruefe(gilt.is_empty() and welt.held.talente["hoellenmacht"] == 4 and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _staende(schirm, "hoellenmacht") == "Gewählt, Gewählt, Gewählt, Gewählt, Wählbar"
			and not _text(schirm, "Kampfwerte").contains("Feuerlanze") and not _text(schirm, "Naechster_macht").contains("Feuerlanze"),
			"Mit vier Talenten der Höllenmacht nennt der Heldenbogen die Feuerlanze nicht unter den Kampfwerten")

	_druecke(schirm, "Waehlen_hoellenmacht")
	erwartet = KampfWerte.new()
	gilt = HeldWerte.wende_an(erwartet, welt.held.attribute, welt.held.talente)
	var mehr: float = grund.feuerlanze_schaden * (1.0 + grund.macht_zauber_schaden_je_punkt)
	pruefe(gilt.is_empty() and welt.held.talente["hoellenmacht"] == 5 and erwartet.feuerlanze_frei
			and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Kampfwerte").ends_with("\nFeuerlanze: %s Schaden" % _wert(grund.feuerlanze_schaden)),
			"Mit dem fünften Talent der Höllenmacht zeigt der Heldenbogen den Schaden der Feuerlanze (%s)" % _text(
			schirm, "Kampfwerte").get_slice("\n", 5))
	pruefe(_text(schirm, "Naechster_macht").begins_with("Nächster Punkt: Glut ")
			and _text(schirm, "Naechster_macht").ends_with(", Feuerlanze %s Schaden" % _wert(mehr)) and mehr > grund.feuerlanze_schaden
			and not _text(schirm, "Naechster_zaehigkeit").contains("Feuerlanze")
			and not _text(schirm, "Naechster_staerke").contains("Feuerlanze"),
			"Nur bei Macht nennt „Nächster Punkt“ den neuen Schaden der Feuerlanze (%s)" % _text(schirm, "Naechster_macht"))

	_druecke(schirm, "Verteilen_macht")
	pruefe(welt.held.attribute["macht"] == 1
			and _text(schirm, "Kampfwerte").ends_with("\nFeuerlanze: %s Schaden" % _wert(mehr)),
			"Ein Punkt in Macht hebt den gezeigten Schaden der Feuerlanze")


## Der Heldenbogen zeigt die vier Plätze und den Rucksack: je Gegenstand Name,
## Farbe der Seltenheit und Boni, im Rucksack dazu den Unterschied zum angelegten.
## Angelegt wird über die Welt. Ein angelegter Gegenstand ändert die Kampfwerte,
## ein Tausch nimmt die Boni des alten zurück. Was nicht gilt, lehnt die Welt ab.
func _teste_ausruestung_im_heldenbogen() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var bogen := schirm.find_child("Heldenbogen", true, false) as Heldenbogen
	_druecke(schirm, "Ansicht")
	var tabellen: bool = Heldenbogen.PLATZ_ENDUNGEN.size() == SimWerte.GEGENSTAND_PLAETZE.size() \
			and Heldenbogen.SELTENHEIT_VARIANTEN.size() == SimWerte.GEGENSTAND_SELTENHEITEN.size()
	for platz: String in SimWerte.GEGENSTAND_PLAETZE:
		tabellen = tabellen and Heldenbogen.PLATZ_ENDUNGEN.has(platz) and HoellenEinsatz.PLATZ_TEXTE.has(platz)
		for attribut: String in SimWerte.GEGENSTAND_PLAETZE[platz]:
			tabellen = tabellen and Heldenbogen.ATTRIBUT_NAMEN.has(attribut)
	var farben: Array[Color] = []
	for seltenheit: String in SimWerte.GEGENSTAND_SELTENHEITEN:
		var variante: StringName = Heldenbogen.SELTENHEIT_VARIANTEN.get(seltenheit, &"")
		var farbe: Color = schirm.theme.get_color(&"font_color", variante)
		tabellen = tabellen and schirm.theme.has_color(&"font_color", variante) and not farbe in farben \
				and schirm.theme.get_type_variation_base(variante) == &"Label"
		farben.append(farbe)
	pruefe(tabellen, "Jeder Platz hat Name und Endung, jedes Attribut der Boni einen Namen und jede Seltenheit eine eigene Farbe im Theme")
	pruefe(Heldenbogen.gegenstand_name({"platz": "waffe", "seltenheit": "gewoehnlich", "guete": 1, "boni": []}) == "Gewöhnliche Waffe der Güte 1"
			and Heldenbogen.gegenstand_name({"platz": "amulett", "seltenheit": "selten", "guete": 5, "boni": []}) == "Seltenes Amulett der Güte 5",
			"Der Name eines Gegenstands entsteht aus Seltenheit, Platz und Güte")

	var frei: bool = _text(schirm, "RucksackStand") == "Im Rucksack: 0 Gegenstände" and welt.held.plaetze.size() == 4
	for platz: String in welt.held.plaetze:
		frei = frei and _text(schirm, "Angelegt_%s" % platz) == "Angelegt: nichts" and _fach(schirm, platz).is_empty()
	pruefe(frei and _text(schirm, "Kampfwerte") == _kampfwerte(grund) and not _label(schirm, "RucksackFehler").visible,
			"Ohne Gegenstände zeigt der Heldenbogen vier freie Plätze, einen leeren Rucksack und die Grundwerte")
	# Fehlerfall: leerer Rucksack.
	var texte: PackedStringArray = _texte(bogen)
	pruefe(_abgelehnt(schirm, schirm.lege_an.bind(0))
			and _text(schirm, "Meldung") == "Im Rucksack liegt kein Gegenstand an Stelle 0, er enthält 0." and _texte(bogen) == texte,
			"Anlegen aus einem leeren Rucksack zeigt die Meldung der Welt, Plätze und Kampfwerte bleiben")

	var ruestung: Dictionary = {"platz": "ruestung", "seltenheit": "selten", "guete": 2,
			"boni": [{"attribut": "zaehigkeit", "betrag": 3}, {"attribut": "staerke", "betrag": 1}]}
	var helm: Dictionary = {"platz": "helm", "seltenheit": "aussergewoehnlich", "guete": 3,
			"boni": [{"attribut": "macht", "betrag": 2}, {"attribut": "macht", "betrag": 3}, {"attribut": "zaehigkeit", "betrag": 2}]}
	var schwache: Dictionary = {"platz": "ruestung", "seltenheit": "gewoehnlich", "guete": 1, "boni": [{"attribut": "zaehigkeit", "betrag": 2}]}
	welt.held.kraft = 1
	welt.held.attribute["staerke"] = 1
	for gegenstand: Dictionary in [ruestung, helm, schwache]:
		welt.held.rucksack.append(gegenstand.duplicate(true))
	schirm.aktualisiere()
	var nur_punkte := KampfWerte.new()
	var gilt: String = HeldWerte.wende_an(nur_punkte, welt.held.attribute, welt.held.talente)
	pruefe(_text(schirm, "RucksackStand") == "Im Rucksack: 3 Gegenstände" and _fach(schirm, "ruestung") == PackedStringArray([
			"Gegenstand_0", "Boni_0", "Unterschied_0", "Anlegen_0", "Gegenstand_2", "Boni_2", "Unterschied_2", "Anlegen_2"])
			and _fach(schirm, "helm") == PackedStringArray(["Gegenstand_1", "Boni_1", "Unterschied_1", "Anlegen_1"])
			and _fach(schirm, "waffe").is_empty() and _fach(schirm, "amulett").is_empty(),
			"Der Rucksack steht je Platz im Bild, jeder Gegenstand mit einem Knopf zum Anlegen")
	pruefe(_text(schirm, "Gegenstand_0") == "Seltene Rüstung der Güte 2" and _label(schirm, "Gegenstand_0").theme_type_variation == &"Selten"
			and _text(schirm, "Boni_0") == "Stärke +1, Zähigkeit +3"
			and _text(schirm, "Gegenstand_1") == "Außergewöhnlicher Helm der Güte 3"
			and _label(schirm, "Gegenstand_1").theme_type_variation == &"Aussergewoehnlich" and _text(schirm, "Boni_1") == "Zähigkeit +2, Macht +5"
			and _text(schirm, "Gegenstand_2") == "Gewöhnliche Rüstung der Güte 1"
			and _label(schirm, "Gegenstand_2").theme_type_variation == &"Gewoehnlich" and _text(schirm, "Boni_2") == "Zähigkeit +2",
			"Je Gegenstand stehen der Name, die Seltenheit als Farbe und die Boni je Attribut da")
	pruefe(gilt.is_empty() and _text(schirm, "Unterschied_0") == "Der Platz ist frei." and _text(schirm, "Kampfwerte") == _kampfwerte(nur_punkte)
			and _attribute(schirm) == "Stärke: 1, Zähigkeit: 0, Macht: 0",
			"Ein Gegenstand im Rucksack ändert die Kampfwerte nicht, sein Platz steht als frei da")

	# Happy Path: anlegen.
	_druecke(schirm, "Anlegen_0")
	var erwartet := KampfWerte.new()
	var stand: Dictionary[String, int] = {"staerke": 2, "zaehigkeit": 3, "macht": 0}
	gilt = HeldWerte.wende_an(erwartet, stand, welt.held.talente)
	pruefe(welt.held.plaetze["ruestung"] == ruestung and welt.held.rucksack == [helm, schwache] and _text(schirm, "Meldung").is_empty()
			and _text(schirm, "Angelegt_ruestung") == "Angelegt: Seltene Rüstung der Güte 2"
			and _label(schirm, "Angelegt_ruestung").theme_type_variation == &"Selten"
			and _text(schirm, "AngelegtBoni_ruestung") == "Stärke +1, Zähigkeit +3" and _text(schirm, "RucksackStand") == "Im Rucksack: 2 Gegenstände",
			"„Anlegen“ legt den Gegenstand über die Welt auf seinen Platz, der Heldenbogen zeigt ihn dort")
	pruefe(gilt.is_empty() and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet) and _text(schirm, "Kampfwerte") != _kampfwerte(nur_punkte)
			and _text(schirm, "Kampfwerte").begins_with("Leben: %s\n" % _wert(grund.held_leben + 3.0 * grund.zaehigkeit_leben_je_punkt))
			and _text(schirm, "Naechster_zaehigkeit") == "Nächster Punkt: Leben %s" % _wert(grund.held_leben + 4.0 * grund.zaehigkeit_leben_je_punkt),
			"Der angelegte Gegenstand ändert die Kampfwerte nach seinen Boni und der Wirkung je Punkt (%s)" % _text(
			schirm, "Kampfwerte").get_slice("\n", 0))
	pruefe(welt.held.attribute == {"staerke": 1, "zaehigkeit": 0, "macht": 0} and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 1"
			and _attribute(schirm) == "Stärke: 1 +1 Ausrüstung, Zähigkeit: 0 +3 Ausrüstung, Macht: 0",
			"Die verteilten Punkte bleiben, die Boni der Ausrüstung stehen daneben")
	pruefe(_text(schirm, "Unterschied_1") == "Zum angelegten: Stärke -1, Zähigkeit -1" and _text(schirm, "Unterschied_0") == "Der Platz ist frei.",
			"Im Rucksack steht der Unterschied zum angelegten Gegenstand desselben Platzes")

	# Tausch: Die Boni des alten Gegenstands gelten nicht mehr.
	_druecke(schirm, "Anlegen_1")
	erwartet = KampfWerte.new()
	stand = {"staerke": 1, "zaehigkeit": 2, "macht": 0}
	gilt = HeldWerte.wende_an(erwartet, stand, welt.held.talente)
	welt.held.rucksack.append(schwache.duplicate(true))
	schirm.aktualisiere()
	pruefe(gilt.is_empty() and welt.held.plaetze["ruestung"] == schwache and welt.held.rucksack == [helm, ruestung, schwache]
			and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Angelegt_ruestung") == "Angelegt: Gewöhnliche Rüstung der Güte 1"
			and _attribute(schirm) == "Stärke: 1, Zähigkeit: 0 +2 Ausrüstung, Macht: 0",
			"Ein Tausch nimmt die Boni des alten Gegenstands zurück, er liegt wieder im Rucksack")
	pruefe(_text(schirm, "Unterschied_1") == "Zum angelegten: Stärke +1, Zähigkeit +1"
			and _text(schirm, "Unterschied_2") == "Zum angelegten: kein Unterschied",
			"Der Unterschied gilt dem neuen angelegten Gegenstand, ein gleicher zeigt keinen")

	# Fehlerfälle: Index außerhalb des Rucksacks und ein Gegenstand, der nicht gilt.
	texte = _texte(bogen)
	pruefe(_abgelehnt(schirm, schirm.lege_an.bind(7))
			and _text(schirm, "Meldung") == "Im Rucksack liegt kein Gegenstand an Stelle 7, er enthält 3."
			and _abgelehnt(schirm, schirm.lege_an.bind(-1)) and _texte(bogen) == texte,
			"Anlegen mit einem ungültigen Index zeigt die Meldung der Welt, Plätze und Kampfwerte bleiben")
	welt.held.rucksack.append({"platz": "schild", "seltenheit": "selten", "guete": 1, "boni": []})
	schirm.aktualisiere()
	pruefe(_label(schirm, "RucksackFehler").visible and _text(schirm, "RucksackFehler").begins_with("Der Gegenstand an Stelle 3 des Rucksacks ist ungültig.")
			and _text(schirm, "RucksackFehler").contains("schild") and schirm.find_child("Anlegen_3", true, false) == null
			and _abgelehnt(schirm, schirm.lege_an.bind(3)) and _text(schirm, "Meldung").contains("lässt sich nicht anlegen"),
			"Ein ungültiger Gegenstand im Rucksack steht mit Stelle und Grund im Bild und lässt sich nicht anlegen")
	# Ein Bonus verdeckt keine negativen Punkte: -1 Zähigkeit mit angelegtem Bonus +2 bleibt abgelehnt.
	welt.held.attribute["zaehigkeit"] = -1
	schirm.aktualisiere()
	var grund_negativ: String = HeldWerte.wende_an(KampfWerte.new(), welt.held.attribute, welt.held.talente)
	pruefe(welt.held.plaetze["ruestung"] == schwache and grund_negativ.contains("zaehigkeit")
			and _text(schirm, "Kampfwerte") == grund_negativ and _text(schirm, "Naechster_zaehigkeit") == grund_negativ,
			"Negative verteilte Punkte nennt der Heldenbogen als Grund, auch wenn ein Bonus sie ausgleichen würde")


func _label(schirm: StrategieTeil, knoten: String) -> Label:
	return schirm.find_child(knoten, true, false) as Label


## Die Namen der Knoten im Fach eines Platzes: die Gegenstände des Rucksacks für diesen Platz.
func _fach(schirm: StrategieTeil, platz: String) -> PackedStringArray:
	var namen: PackedStringArray = []
	for knoten: Node in schirm.find_child("Fach_%s" % platz, true, false).get_children():
		namen.append(knoten.name)
	return namen


## Der Stand je Talent eines Zweigs im Heldenbogen, in der Reihenfolge im Bild.
func _staende(schirm: StrategieTeil, zweig: String) -> String:
	var staende: PackedStringArray = []
	for nr: int in schirm.welt.werte.held_talente_je_zweig[zweig]:
		staende.append(_text(schirm, "Talent_%s_%d" % [zweig, nr + 1]).get_slice(":", 0))
	return ", ".join(staende)


## Die Kampfwerte, wie der Heldenbogen sie schreibt. Rundumschlag und
## Feuerlanze stehen nur darin, wenn sie freigeschaltet sind.
func _kampfwerte(werte: KampfWerte) -> String:
	var schlaege: PackedStringArray = []
	for schaden: float in werte.schlag_schaden:
		schlaege.append(_wert(schaden))
	var text: String = "Leben: %s\nSchlagfolge: %s Schaden\nSchwerer Schlag: %s bis %s Schaden\nGlut: %s\nDämonischer Stoß: %s Schaden" % [
			_wert(werte.held_leben), " · ".join(schlaege), _wert(werte.schwer_schaden_min), _wert(werte.schwer_schaden_max),
			_wert(werte.glut_max), _wert(werte.stoss_schaden)]
	if werte.rundumschlag_frei:
		text += "\nRundumschlag: %s Schaden" % _wert(werte.rundumschlag_schaden)
	if werte.feuerlanze_frei:
		text += "\nFeuerlanze: %s Schaden" % _wert(werte.feuerlanze_schaden)
	return text


## Ein Kampfwert im Bild: eine ganze Zahl ohne Nachkommastelle, sonst mit einer.
func _wert(wert: float) -> String:
	return str(roundi(wert)) if is_equal_approx(wert, roundf(wert)) else _zahl(wert)


func _zahl(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


func _auf_zehnteln(wert: float) -> bool:
	return absf(wert * 10.0 - roundf(wert * 10.0)) <= SimWerte.KRAFT_ENERGIE_TOLERANZ * 10.0


## Die Zeilen der Attribute im Heldenbogen, in der Reihenfolge im Bild.
func _attribute(schirm: StrategieTeil) -> String:
	var zeilen: PackedStringArray = []
	for schluessel: String in schirm.welt.held.attribute:
		zeilen.append(_text(schirm, "Attribut_%s" % schluessel))
	return ", ".join(zeilen)


## Alle Texte eines Bereichs in der Reihenfolge im Baum.
func _texte(bereich: Node) -> PackedStringArray:
	var texte: PackedStringArray = []
	for knoten: Node in bereich.find_children("*", "Label", true, false):
		texte.append((knoten as Label).text)
	return texte


## Ein Durchbruch bietet die Verteidigung an, ein Tod sperrt die Einsätze bis zum Ende der Regeneration.
func _teste_einsatz_und_regeneration() -> void:
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm) == PackedStringArray(["Abschnitt 2 verteidigen (Durchbruch, bis 2,0 Energie)", "Energie und Erz gewinnen (Hölle, Tiefe 1)"])
			and _text(schirm, "Lage1").contains("Durchbruch offen noch 5 Tage"),
			"Ein offener Durchbruch steht im Bild und bietet den Verteidigungseinsatz an")
	var energie_held: float = welt.held.energie * (1.0 - welt.werte.tod_energie_verlust)
	var bleibt: float = 1.0 - welt.werte.tod_beute_verlust
	welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("tod", 10.0, 6.0))
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm).is_empty() and _text(schirm, "HeldStatus").contains("regeneriert noch 1 Tag"),
			"Nach einem Tod zeigt der Bildschirm die Regeneration und keinen Einsatz")
	pruefe(bleibt < 1.0 and _text(schirm, "Erz") == "Erz der Basis: %s" % _zahl(6.0 * bleibt)
			and _text(schirm, "EnergieHeld").begins_with("Eigene Energie des Helden: %s " % _zahl(energie_held + 10.0 * bleibt)),
			"Von der getragenen Beute zeigt der Bildschirm je Währung den Teil, der ankam")
	var tag: int = welt.tag
	_druecke(schirm, "TagBeenden")
	pruefe(welt.tag == tag + 1 and welt.held.regeneration == 0 and welt.statistik["tage_regeneration"] == 1
			and not _einsaetze(schirm).is_empty() and _text(schirm, "HeldStatus").contains("bereit"),
			"„Tag beenden“ lässt den Tag der Regeneration ablaufen, danach stehen wieder Einsätze zur Wahl")


## Nach dem Ende der Welt gilt keine Handlung mehr.
func _teste_ende() -> void:
	var welt: Welt = _neue_welt()
	welt.held.rucksack.append({"platz": "helm", "seltenheit": "gewoehnlich", "guete": 1, "boni": [{"attribut": "macht", "betrag": 1}]})
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	welt.erz = 5.0
	welt.front.trupps.append(Trupp.new(SimWerte.BASIS, welt.werte.einheit_staerke))
	welt.front.abschnitte[0].gefallen = true
	welt.ende = "thron"
	schirm.aktualisiere()
	pruefe(_text(schirm, "Prognose0") == "Prognose: Alle Linien gefallen",
			"Ein gefallener Abschnitt zeigt den Fall aller Linien")
	pruefe(_text(schirm, "HeldStatus") == "Die Welt ist beendet: der Thron ist gefallen." and _einsaetze(schirm).is_empty()
			and _text(schirm, "Kopf").contains("Ende nach"), "Das Ende der Welt steht im Bild")
	var gesperrt: bool = true
	for knoten: String in ["TagBeenden", "Befestigen0", "Zuweisen0", "Aufsteigen", "Verteilen_macht", "Waehlen_klinge", "Anlegen_0"]:
		gesperrt = gesperrt and _abgelehnt(schirm, _druecke.bind(schirm, knoten)) and _text(schirm, "Meldung") == "Die Welt ist beendet."
	pruefe(gesperrt, "Nach dem Ende der Welt zeigt jede Handlung eine Meldung")


func _teste_eigene_welt() -> void:
	var schirm: StrategieTeil = await _neuer_schirm(null)
	pruefe(schirm.welt != null and schirm.welt.spieler == null and schirm.welt.tag == 0
			and _text(schirm, "Kopf") == "Basis · Tag 1 · Seed %d" % schirm.welt.seed_wert,
			"Ohne übergebene Welt beginnt eine neue Welt ohne Bot, ihr Seed steht im Bild")
