extends "res://tests/test_basis.gd"
## Test des Strategie-Teils der Basis ohne Fenster: Anzeige, Aktionen und Meldungen.
## Gedrückt werden die Knöpfe des Bildschirms, gelesen seine Texte.
##
## Aufruf: godot --headless --path . --script res://tests/test_strategie.gd

const ENERGIE: String = "energie-1"


func _lauf() -> void:
	await _teste_anzeige()
	await _teste_prognose_horizont()
	await _teste_arten_und_sicht()
	await _teste_karte()
	await _teste_marken()
	await _teste_markenprobe()
	await _teste_produktion()
	await _teste_produktionswahl()
	await _teste_siedlungen()
	await _teste_kirchendorf()
	await _teste_kampfbericht()
	await _teste_aktionen()
	await _teste_rueckmarsch()
	await _teste_mauer()
	await _teste_ort()
	await _teste_offiziere()
	await _teste_durchbruch_am_ort()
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


## Ohne Welt legt der Bildschirm selbst eine an. Ohne Werte zeigt er Grundformen,
## damit die Meldungen im Bild nicht von lokalen Bilddateien abhängen.
func _neuer_schirm(welt: Welt, werte: StrategieWerte = null) -> StrategieTeil:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var schirm: StrategieTeil = (load("res://spiel/strategie.tscn") as PackedScene).instantiate()
	schirm.welt = welt
	schirm.werte = werte if werte != null else _ohne_bilder()
	root.add_child(schirm)
	current_scene = schirm
	await process_frame
	return schirm


func _neue_welt() -> Welt:
	return Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)


func _ohne_bilder() -> StrategieWerte:
	var werte := StrategieWerte.new()
	for art in werte.marken:
		werte.marken[art] = ""
	return werte


func _text(schirm: StrategieTeil, knoten: String) -> String:
	return (schirm.find_child(knoten, true, false) as Label).text


func _druecke(schirm: StrategieTeil, knoten: String) -> void:
	(schirm.find_child(knoten, true, false) as BaseButton).pressed.emit()


func _knopf(schirm: StrategieTeil, knoten: String) -> Button:
	return schirm.find_child(knoten, true, false) as Button


## Wählt einen Eintrag einer Liste, wie es der Spieler tut.
func _waehle(schirm: StrategieTeil, knoten: String, eintrag: String) -> void:
	var liste := schirm.find_child(knoten, true, false) as OptionButton
	for i in liste.item_count:
		if liste.get_item_text(i) == eintrag:
			liste.select(i)
			liste.item_selected.emit(i)
			return
	push_error("Die Liste %s hat keinen Eintrag %s." % [knoten, eintrag])


func _gewaehlt(schirm: StrategieTeil, knoten: String) -> String:
	var liste := schirm.find_child(knoten, true, false) as OptionButton
	return liste.get_item_text(liste.selected)


func _lage(schirm: StrategieTeil, nummer: int) -> String:
	var ort: Button = _knopf(schirm, "Ort_Aufmarsch%d" % (nummer + 1))
	var art := ort.find_child("Wert_*", true, false) as Label
	return art.text + " · " + _text(schirm, "Lage%d" % nummer)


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
				welt.front.mauern[abschnitt.ort].bautage, abschnitt.durchbruch_tage])
	return bild


## Drei Abschnitte mit je zwei Linien, Prognose, Erz, Energie und Versorgung, alles aus der Welt.
func _teste_anzeige() -> void:
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var linien: bool = welt.front.abschnitte.size() == 3
	var prognosen: bool = true
	for nummer in welt.front.abschnitte.size():
		linien = linien and _text(schirm, "Linie_A%dL1" % (nummer + 1)) == "Linie 1 · 100,0 / 100" \
				and _text(schirm, "Linie_A%dL2" % (nummer + 1)) == "Linie 2 · dahinter"
		prognosen = prognosen and _prognose_stimmt(schirm, nummer) and not _text(schirm, "Prognose%d" % nummer).contains(" bis ")
	pruefe(linien, "Der Bildschirm zeigt drei Abschnitte mit je zwei Linien")
	pruefe(prognosen, "Ohne Heer vor dem Abschnitt nennt die Prognose die Tage der Front als eine Zahl")
	pruefe(_knopf(schirm, "Ort_A1L1").find_child("Marke_kirche", true, false) == null
			and _text(schirm, "Wert_kirche") == "Kirche 100" and _knopf(schirm, "Trupp_A2L1_*") == null,
			"Eigene Truppen, Truppen der Kirche stehen je Abschnitt")
	pruefe(_text(schirm, "Kopf") == "Basis · Tag 1 · Seed 3" and _text(schirm, "Erz") == "Erz der Basis: 0,0"
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: 10,0 · Heldenstufe: 0"
			and _text(schirm, "Reserve").contains(": 0 ")
			and _text(schirm, "Rueckhalt").contains(" 50,0 "), "Tag, Seed, Erz der Basis, Energie des Helden, Reserve und Rückhalt stehen im Bild")
	pruefe(_text(schirm, "ErzHinweis").contains("Mauern") and _text(schirm, "EnergieHinweis").contains("Stufen") and _text(schirm, "EnergieHinweis").contains("beim Verteidigen")
			and schirm.find_child("Aufteilen", true, false) == null and schirm.find_child("AnteilFront", true, false) == null
			and schirm.find_child("Beute", true, false) == null,
			"Je Währung steht, wofür sie gilt, einen Schritt zum Aufteilen der Beute gibt es nicht")
	pruefe(_text(schirm, "Versorgung") == "Versorgung: 0,0 von 40,0 für den Produktionsstart (Einheit fertig nach 3 Tagen)"
			+ "\nReiter kosten beim Start zusätzlich 5,0 Erz.\nJe Tag: Dorf 4,0 · Stadt 8,0 · Gestüt 0,0",
			"Die Versorgung nennt die Schwelle für den Produktionsstart, die Dauer und den Erzpreis der Reiter")
	pruefe(_text(schirm, "Kampfbericht") == "Keine neuen Ereignisse seit dem letzten Tag.", "Zu Beginn ist der Kampfbericht leer")
	pruefe(_einsaetze(schirm) == PackedStringArray(["Energie und Erz gewinnen (Hölle, Tiefe 1)"])
			and _text(schirm, "HeldStatus").contains("bereit"), "Ohne Durchbruch steht nur der Einsatz in der Hölle zur Wahl")
	# Ein sichtbares Heer macht aus der Prognose eine Spanne.
	var bedroht: Front.Abschnitt = welt.front.abschnitte[1]
	welt.setze_mischung(1, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.2, "belagerung": 0.0})
	bedroht.aufmarsch = 80.0
	welt.front.abschnitte[2].zustand = 40.0
	welt.front.abschnitte[2].linie = 1
	schirm.aktualisiere()
	pruefe(_prognose_stimmt(schirm, 1) and _text(schirm, "Prognose1").contains(" bis ")
			and _lage(schirm, 1) == "Vor allem Brecher · Heer etwa 80", "Ein Heer vor dem Abschnitt macht die Prognose zur Spanne")
	pruefe(_text(schirm, "Linie_A3L1") == "Linie 1 · gefallen" and _text(schirm, "Linie_A3L2") == "Linie 2 · 40,0 / 100"
			and _knopf(schirm, "Ort_A3L1").find_child("Lage2", true, false) != null and _prognose_stimmt(schirm, 2),
			"Eine gefallene Linie steht im Bild, die Prognose gilt der Linie dahinter")
	bedroht.aufmarsch = 0.0
	bedroht.sturm_tage = 2
	bedroht.sturm_druck = 79.6
	schirm.aktualisiere()
	pruefe(_lage(schirm, 1) == "Vor allem Brecher · Heer etwa 0 · Sturm 2 T. · Druck 80",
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
	abschnitt.truppen_kirche = 200.0
	var faktor: float = welt.fuerst.druckfaktor(welt)
	var grunddruck: float = welt.grunddruck()
	var tagesverlust: float = welt.front.verlust(welt.front.druck(abschnitt, grunddruck, faktor),
			welt.front.verteidigung(abschnitt))
	# Die Linie fällt genau am Horizont, bei konstantem Verlust mitten am 60. Tag.
	abschnitt.zustand = tagesverlust * (float(Front.PROGNOSE_HORIZONT) - 0.5)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_text(schirm, "Prognose0") == "Prognose: Linie 1 hält 60 Tage oder länger",
			"Fällt die Linie am 60. Tag, meldet die Prognose „60 Tage oder länger“")

	# Bei gleichem Zustand soll nur der Sturm den Fall vor den Horizont ziehen.
	abschnitt.aufmarsch = welt.werte.sturm_minimum + 60.0
	schirm.aktualisiere()
	var kurz: int = roundi(welt.front.tage_bis_fall_bei_sturm(abschnitt, grunddruck, faktor))
	pruefe(kurz > 1 and kurz < Front.PROGNOSE_HORIZONT
			and welt.front.tage_bis_fall(abschnitt, grunddruck, faktor) == float(Front.PROGNOSE_HORIZONT)
			and _text(schirm, "Prognose0") == "Prognose: Linie 1 fällt frühestens in %d Tagen" % kurz,
			"Erreicht nur die Prognose ohne Sturm den Horizont, zeigt der Bildschirm den frühesten Fall")


## Gleiche Sicht ergibt dieselbe Anzeige.
func _teste_arten_und_sicht() -> void:
	var welt: Welt = _neue_welt()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	welt.setze_mischung(0, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.2, "belagerung": 0.0})
	abschnitt.aufmarsch = 76.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var namen: bool = true
	for art in SimWerte.KERNARTEN:
		var marke: Button = _knopf(schirm, "Trupp_A1L1_" + art)
		namen = namen and StrategieTeil.ARTEN_NAMEN.has(art) and marke.text == "33" and marke.icon != null
	for rolle in welt.front.rollen:
		namen = namen and StrategieTeil.DAEMONEN_NAMEN.has(rolle)
	pruefe(namen and _knopf(schirm, "Trupp_A2L1_*") == null,
			"Je Abschnitt stehen die eigenen Arten mit ihrer Stärke im Bild, jede Art und Rolle hat einen Namen")
	pruefe(_lage(schirm, 0) == "Vor allem Brecher · Heer etwa 80" and _text(schirm, "Legende").contains("Portale bleiben verborgen"),
			"Die Sicht nennt die Leitrolle und das gerundete Heer")
	# Ohne Reiter ist die eigene Truppe nicht mehr ausgewogen, die Mischung zählt für die Prognose.
	for trupp in welt.trupps_in("A1L1"):
		if trupp.art == "reiter":
			welt.front.trupps.erase(trupp)
	schirm.aktualisiere()
	var lage: String = _lage(schirm, 0)
	var prognose: String = _text(schirm, "Prognose0")
	var genau: float = welt.front.tage_bis_fall(abschnitt, welt.grunddruck(), 1.0, true)
	abschnitt.aufmarsch = 84.0
	abschnitt.portale = 2
	welt.setze_mischung(0, {"fussvolk": 0.9, "schnelle": 0.05, "fernkampf": 0.05, "belagerung": 0.0})
	schirm.aktualisiere()
	pruefe(_knopf(schirm, "Trupp_A1L1_reiter") == null and _lage(schirm, 0) == lage
			and _text(schirm, "Prognose0") == prognose and _prognose_stimmt(schirm, 0) and not lage.contains("Portale")
			and welt.front.tage_bis_fall(abschnitt, welt.grunddruck(), 1.0, true) < genau,
			"Gleiche Sicht ergibt dieselbe Prognose und Anzeige, auch mit zwei Portalen und anderer genauer Mischung")
	welt.setze_mischung(0, {"fussvolk": 0.2, "schnelle": 0.2, "fernkampf": 0.6, "belagerung": 0.0})
	schirm.aktualisiere()
	pruefe(_lage(schirm, 0) == "Vor allem Hexer · Heer etwa 80" and _prognose_stimmt(schirm, 0),
			"Eine andere Leitrolle steht im Bild")
	# Auch vor den Linien der Kirche: Leitrolle und auf zehn gerundete Größe, nie die genaue Mischung.
	welt.front.abschnitte[2].aufmarsch = 57.0
	welt.setze_mischung(2, {"fussvolk": 0.55, "schnelle": 0.25, "fernkampf": 0.2, "belagerung": 0.0})
	schirm.aktualisiere()
	var kirche: String = _lage(schirm, 2)
	welt.front.abschnitte[2].zustand -= 10.0
	schirm.aktualisiere()
	var texte: PackedStringArray = []
	for knoten in _knopf(schirm, "Ort_Aufmarsch3").find_children("*", "Label", true, false):
		texte.append((knoten as Label).text)
	pruefe(kirche == "Vor allem Brecher · Heer etwa 60" and _lage(schirm, 2) == kirche and _prognose_stimmt(schirm, 2)
			and not " ".join(texte).contains("%") and not " ".join(texte).contains("57"),
			"Vor einer Linie der Kirche zeigt die Karte bei Heer 57 „etwa 60“ und die Leitrolle, auch nach neuer Prognose")


func _teste_karte() -> void:
	var welt: Welt = _neue_welt()
	var direkt: Welt = _neue_welt()
	for w: Welt in [welt, direkt]:
		w.front.trupps.resize(3)
		w.front.mauern["A1L1"].stufe = 1
		w.front.mauern["A1L1"].zustand = 100.0
		w.front.besetze("A1L1")
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ort_A2L1")
	var vorschau: String = _text(schirm, "Vorschau")
	pruefe(vorschau.begins_with("A1L1 → A2L1") and vorschau.contains("Tempo 1 · 2 Tage · Ankunft Tag 2")
			and vorschau.contains("Tempo 2 · 1 Tag · Ankunft Tag 1")
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null),
			"Vorschau für alle drei Trupps mit beiden Tempi, ohne die Welt zu ändern")
	_druecke(schirm, "Ziehen")
	pruefe(direkt.ziehe(direkt.trupps_in("A1L1"), "A2L1").is_empty()
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null)
			and schirm.find_children("Marsch*", "Button", true, false).size() == 3
			and schirm.find_children("Unterwegs_A1L1_A2L1_*", "TextureButton", true, false).size() == 3
			and _knopf(schirm, "Marsch0").text.ends_with("Ankunft Tag 2")
			and _knopf(schirm, "Marsch2").text.ends_with("Ankunft Tag 1"),
			"Alle drei ziehen wie beim Weltbefehl, einschließlich freier Mauerplätze und Ankunftstagen")
	_druecke(schirm, "Unterwegs_A1L1_A2L1_soldaten")
	pruefe(_text(schirm, "Meldung") == "Dieser Trupp ist bereits unterwegs."
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null),
			"Ein erneuter Befehl an den Reisenden zeigt die Weltmeldung und lässt den Marsch unverändert")
	_druecke(schirm, "TagBeenden")
	pruefe(_knopf(schirm, "Marsch2") == null and _knopf(schirm, "Trupp_A2L1_reiter") != null
			and _knopf(schirm, "Marsch0").text.contains("1/2 · noch 1 Tag"), "Reiter sind schon da, Soldaten auf halbem Weg")

	welt = _neue_welt()
	welt._linien_fallen([welt.front.abschnitte[1]])
	schirm = await _neuer_schirm(welt)
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Trupp_A1L1_reiter")
	_druecke(schirm, "Ort_A2L1")
	pruefe(_text(schirm, "Meldung") == "Das Ziel A2L1 ist unbekannt oder gesperrt."
			and Spielstand._daten(welt, null) == vorher, "Eine gefallene Linie wird ohne Nebenwirkung abgelehnt")
	_druecke(schirm, "Trupp_A1L1_reiter")
	_druecke(schirm, "Ort_A3L1")
	pruefe(_text(schirm, "Vorschau") == "A1L1 → A1L2 → A2L2 → A3L2 → A3L1\nTempo 2 · 3 Tage · Ankunft Tag 3",
			"Der einzelne Reiter sieht den Umweg um die gefallene Linie")
	_druecke(schirm, "Ort_A1L1")
	pruefe(_gewaehlt(schirm, "Auswahl") == "Alle 9 am Ort" and _text(schirm, "Vorschau") == "Start A1L1 · Ziel auf der Karte wählen"
			and _text(schirm, "Meldung").is_empty() and not _knopf(schirm, "Ziehen").visible
			and Spielstand._daten(welt, null) == vorher, "Der Name des Startorts wählt alle, statt Ziel zu werden")
	_druecke(schirm, "Trupp_A1L1_reiter")
	pruefe(_gewaehlt(schirm, "Auswahl").contains("Reiter") and _text(schirm, "Meldung").is_empty()
			and not _knopf(schirm, "Ziehen").visible and Spielstand._daten(welt, null) == vorher,
			"Eine Marke am Startort wählt ihren Trupp, ohne Meldung und ohne Wirkung auf die Welt")
	_druecke(schirm, "Abbrechen")
	pruefe(Spielstand._daten(welt, null) == vorher and not _knopf(schirm, "Ziehen").visible,
			"Abbrechen verwirft die Auswahl")
	_druecke(schirm, "Trupp_A1L1_reiter")
	_druecke(schirm, "Ort_A3L1")
	_druecke(schirm, "Ziehen")
	pruefe(welt.trupps_in("A1L1").size() == 8 and welt.front.trupps[2].weg == ["A1L2", "A2L2", "A3L2", "A3L1"]
			and _knopf(schirm, "Marsch2").text.ends_with("Ankunft Tag 3"), "Nur der gewählte Reiter folgt der Vorschau")


func _teste_marken() -> void:
	var welt: Welt = _neue_welt()
	var werte: StrategieWerte = _ohne_bilder()
	var schirm: StrategieTeil = await _neuer_schirm(welt, werte)
	for i in 300:
		await process_frame
	var vollstaendig: bool = true
	for art in werte.marken:
		var bild: Texture2D = schirm._karte.bilder[art]
		vollstaendig = vollstaendig and bild != null and bild.get_size().x > 0
	pruefe(vollstaendig and _text(schirm, "Meldung").is_empty() and _knopf(schirm, "Ort_Basis") != null
			and _knopf(schirm, "Ort_Portal*") == null, "Nach 300 Bildern sind alle Grundformen verfügbar, Portale bleiben verborgen")
	for ort in SimWerte.SIEDLUNGEN:
		var knopf: Button = _knopf(schirm, "Ort_" + ort)
		var marke := schirm._karte.find_child("Marke_" + ort, true, false) as TextureRect
		var benannt: bool = _text(schirm, "Wert_" + ort) == ort
		var mit_marke: bool = ort not in SimWerte.KIRCHENSIEDLUNGEN or ort == SimWerte.KIRCHENDORF
		pruefe(knopf != null and benannt and (not mit_marke or (marke != null and marke.texture != null and knopf.is_ancestor_of(marke)))
				and knopf.position.y > _knopf(schirm, "Ort_" + SimWerte.SIEDLUNGEN[ort]).position.y
				and schirm._karte.get_global_rect().encloses(knopf.get_global_rect()),
				"%s steht hinter der zugehörigen Linie" % ort)
	pruefe(_text(schirm, "Ertrag_Dorf") == "4 Versorgung/Tag" and _text(schirm, "Ertrag_Stadt") == "8 Versorgung/Tag"
			and _text(schirm, "Ertrag_Gestüt") == "Reiter", "Die Karte nennt Tageserträge und Reiter")
	_druecke(schirm, "Trupp_A1L1_soldaten")
	_druecke(schirm, "Ort_Dorf")
	_druecke(schirm, "Ziehen")
	pruefe(schirm.find_child("Unterwegs_A1L1_Dorf_soldaten", true, false) != null, "Der Weg ins Dorf zeigt den Marsch")
	_druecke(schirm, "TagBeenden")
	pruefe(_knopf(schirm, "Trupp_Dorf_soldaten") != null, "Im Dorf sind angekommene Trupps wählbar")
	welt.rueckhalt = 0.0
	schirm.aktualisiere()
	pruefe(_text(schirm, "Ertrag_Dorf") == "2,8 Versorgung/Tag" and _text(schirm, "Ertrag_Stadt") == "5,6 Versorgung/Tag",
			"Die Karte zeigt die Kürzung bei Misstrauen")
	var pfad: String = "res://assets/marken/fehlt_t63.png"
	werte.marken["reiter"] = pfad
	werte.marken["Stadt"] = "res://assets/marken/fehlt_t66.png"
	schirm = await _neuer_schirm(welt, werte)
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Meldung").contains(pfad) and _knopf(schirm, "Trupp_A1L1_reiter").icon != null
			and _text(schirm, "Meldung").contains(werte.marken["Stadt"])
			and (schirm.find_child("Marke_Stadt", true, false) as TextureRect).texture != null,
			"Ein fehlendes Bild wird mit Pfad gemeldet, die Marke bleibt benutzbar")
	var ohne := SimWerte.new()
	ohne.siedlungen = false
	schirm = await _neuer_schirm(Welt.new(ohne, 3, "mittel", Welt.OHNE_BOT, 0))
	pruefe(_knopf(schirm, "Ort_Dorf") == null and not _knopf(schirm, "Herkunft").is_visible_in_tree(),
			"Bei abgeschalteten Siedlungen entfallen die Marken und die Wahl der Herkunft")


## Der Kartenstand aus T69 zeigt jede der elf Marken in Kartengröße, mit den Pfaden
## aus den Werten. Eingetragene Bilder laden fehlerfrei, ein fehlendes steht mit Pfad im Bild.
func _teste_markenprobe() -> void:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var probe: Node = (load("res://spiel/marken_probe.tscn") as PackedScene).instantiate()
	root.add_child(probe)
	current_scene = probe
	await process_frame
	var schirm := probe.get_child(0) as StrategieTeil
	var karte: Frontkarte = schirm._karte
	var knoten: Dictionary[String, String] = {
		"soldaten": "Trupp_A1L1_soldaten", "bogenschuetzen": "Trupp_A1L1_bogenschuetzen", "reiter": "Trupp_A1L1_reiter",
		"fussvolk": "Marke_fussvolk", "schnelle": "Marke_schnelle", "fernkampf": "Marke_fernkampf",
		"mauer": "Marke_mauer", "offizier": "Offizier_1",
		SimWerte.DORF: "Marke_Dorf", SimWerte.STADT: "Marke_Stadt", SimWerte.GESTUET: "Marke_Gestüt",
	}
	var fehlend: PackedStringArray = []
	for art in knoten:
		var marke: Node = karte.find_child(knoten[art], true, false)
		var bild: Texture2D
		var breite: float = 0.0
		if marke is Button:
			bild = (marke as Button).icon
			breite = (marke as Button).get_theme_constant("icon_max_width")
		elif marke is TextureRect:
			bild = (marke as TextureRect).texture
			breite = (marke as TextureRect).custom_minimum_size.x
		pruefe(bild != null and bild == karte.bilder[art] and breite == 22.0
				and karte.get_global_rect().encloses((marke as Control).get_global_rect()),
				"Der Kartenstand zeigt die Marke %s in Kartengröße" % art)
		var pfad: String = schirm.werte.marken[art]
		if pfad.is_empty():
			continue
		if ResourceLoader.exists(pfad, "Texture2D"):
			pruefe(bild != null and bild.resource_path == pfad and not _text(schirm, "Meldung").contains(pfad),
					"Das Bild der Marke %s lädt fehlerfrei" % art)
		else:
			fehlend.append(pfad)
			pruefe(_text(schirm, "Meldung").contains(pfad), "Das fehlende Bild der Marke %s steht mit Pfad im Bild" % art)
	if not fehlend.is_empty():
		print("  --      %d Bilder der Marken fehlen (%s), ihr Laden ist nur mit Assets prüfbar" % [
				fehlend.size(), ", ".join(fehlend)])


## Die Wahl, die nächste Art der Produktion, ihr Preis, laufende Produktionen und der Abmarsch ohne Zuweisung.
func _teste_produktion() -> void:
	var welt: Welt = _neue_welt()
	welt.versorgung = welt.werte.einheit_kosten
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_text(schirm, "Produktion") == "Wahl: reihum → aktive eigene Linie A1L1\nNächste Produktion: Soldaten"
			and _gewaehlt(schirm, "ProduktionArt") == StrategieTeil.REIHUM and _gewaehlt(schirm, "Sammelpunkt") == StrategieTeil.AKTIVE_LINIE,
			"Bis zur ersten Wahl produziert die Basis reihum für die aktive eigene Linie")
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Produktion").ends_with("Nächste Produktion: Bogenschützen\nIn Arbeit: Soldaten (Dorf → A1L1) in 2 Tagen"),
			"Die laufende Produktion nennt Art, Herkunft, Sammelpunkt und Resttage")
	_druecke(schirm, "TagBeenden")
	_druecke(schirm, "TagBeenden")
	pruefe(welt.reserve_einheiten == 0 and _knopf(schirm, "Marsch*").text.contains("1 × Soldaten · Dorf → A1L1")
			and schirm.find_child("Zuweisen*", true, false) == null,
			"Der fertige Trupp zieht ohne Zuweisung zur aktiven eigenen Linie, einen Knopf zum Zuweisen gibt es nicht mehr")
	welt.erz = welt.werte.reiter_erz
	schirm.aktualisiere()
	_waehle(schirm, "ProduktionArt", "Reiter")
	pruefe(welt.produktion_art == "reiter" and _text(schirm, "Meldung").is_empty()
			and _text(schirm, "Produktion").contains("Wahl: Reiter → aktive eigene Linie A1L1\nNächste Produktion: Reiter, kostet 5,0 Erz"),
			"Reiter lassen sich mit genug Erz wählen, der Preis steht im Bild")
	welt.erz = 0.0
	schirm.aktualisiere()
	pruefe(_text(schirm, "Produktion").contains("Die Produktion pausiert: Ein Trupp der gewählten Art kostet"),
			"Fehlt das Erz später, nennt die Ansicht den Grund der Pause")
	var liste := schirm.find_child("Herkunft", true, false) as OptionButton
	var frei: bool = not liste.disabled and not liste.is_item_disabled(schirm._herkuenfte.find("Gestüt"))
	_waehle(schirm, "Herkunft", "Gestüt")
	pruefe(frei and welt.produktion_herkunft == "Gestüt" and _text(schirm, "Produktion").contains("pausiert"),
			"Bei Erzmangel bleibt das Gestüt wählbar und die Reiterproduktion pausiert")
	_waehle(schirm, "Herkunft", "Automatisch")
	pruefe(welt.produktion_herkunft.is_empty() and welt.naechste_art().is_empty(), "Auch zurück zur Automatik ohne Erz")
	welt.waehle_produktion("soldaten")
	welt.versorgung = welt.werte.einheit_kosten
	_druecke(schirm, "TagBeenden")
	welt._linien_fallen([welt.front.abschnitte[0]])
	schirm.aktualisiere()
	pruefe(_text(schirm, "Versorgung").contains("Dorf verloren · Stadt 8,0")
			and _text(schirm, "Produktion").contains("abgebrochen, weil Dorf verloren")
			and _text(schirm, "Produktion").contains("aktive eigene Linie A1L2"),
			"Die Ansicht nennt den Ertrag nach dem Fall, den Grund des Abbruchs und die neue aktive Linie")


## Happy Path und Fehlerfälle der Wahl von Art und Sammelpunkt über die Listen der Ansicht.
func _teste_produktionswahl() -> void:
	var welt: Welt = _neue_welt()
	var werte: SimWerte = welt.werte
	welt.versorgung = werte.einheit_kosten
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_waehle(schirm, "ProduktionArt", "Bogenschützen")
	_waehle(schirm, "Sammelpunkt", "A2L1")
	pruefe(welt.produktion_art == "bogenschuetzen" and welt.produktion_sammelpunkt == "A2L1"
			and _text(schirm, "Produktion").begins_with("Wahl: Bogenschützen → A2L1\nNächste Produktion: Bogenschützen"),
			"Art und Sammelpunkt gelten in der Welt und stehen im Bild")
	_druecke(schirm, "TagBeenden")
	var auftrag: Dictionary = welt.laufende_produktion()[0]
	_waehle(schirm, "ProduktionArt", "Soldaten")
	_waehle(schirm, "Sammelpunkt", StrategieTeil.AKTIVE_LINIE)
	pruefe(auftrag["art"] == "bogenschuetzen" and auftrag["sammelpunkt"] == "A2L1" and welt.laufende_produktion()[0] == auftrag
			and welt.produktion_art == "soldaten" and welt.produktion_sammelpunkt.is_empty(),
			"Ein Wechsel während des Baus ändert erst die nächste Produktion")
	_druecke(schirm, "TagBeenden")
	_druecke(schirm, "TagBeenden")
	var schuetzen: Trupp = welt.front.trupps[-1]
	var route: Array[String] = welt.front.weg(auftrag["herkunft"], "A2L1")
	var reise: int = Reisender.reisezeit(werte, auftrag["herkunft"], route, schuetzen.tempo)
	pruefe(welt.tag == werte.produktion_tage and schuetzen.art == "bogenschuetzen" and schuetzen.ort == auftrag["herkunft"]
			and schuetzen.zielort() == "A2L1" and schuetzen.resttage(werte) == reise and reise > 0,
			"Drei Produktionstage nach der Abbuchung zieht der Trupp von selbst los (%d Tage Reise)" % reise)
	var start: int = welt.tag
	var naechste: Array[Dictionary] = []
	while schuetzen.unterwegs() and welt.tag < start + 10:
		_druecke(schirm, "TagBeenden")
		naechste.append_array(welt.laufende_produktion())
	pruefe(schuetzen.steht_in("A2L1") and welt.tag == start + reise and _knopf(schirm, "Trupp_A2L1_bogenschuetzen") != null,
			"Die Bogenschützen erreichen den Sammelpunkt nach der Reisezeit der Welt")
	pruefe(not naechste.is_empty() and naechste[0]["art"] == "soldaten" and naechste[0]["sammelpunkt"] == "",
			"Die nächste Produktion folgt der neuen Wahl")

	# Fehlerfall: Reiter ohne Erz. Die Meldung der Welt steht im Bild, die letzte Wahl bleibt.
	welt.erz = 0.0
	schirm.aktualisiere()
	var vorher: Array = _abdruck(welt)
	_waehle(schirm, "ProduktionArt", "Reiter")
	pruefe(_text(schirm, "Meldung") == "Ein Trupp dieser Art kostet 5.0 Erz, die Basis hat nur 0.0." and _abdruck(welt) == vorher
			and welt.produktion_art == "soldaten" and _gewaehlt(schirm, "ProduktionArt") == "Soldaten",
			"Reiter ohne Erz werden mit der Meldung der Welt abgelehnt, die Liste zeigt die letzte Wahl")
	welt._linien_fallen([welt.front.abschnitte[2]])
	schirm.aktualisiere()
	_waehle(schirm, "Sammelpunkt", "A3L1 · verloren")
	pruefe(_text(schirm, "Meldung") == "Der Sammelpunkt A3L1 ist unbekannt oder gesperrt." and welt.produktion_sammelpunkt.is_empty()
			and _gewaehlt(schirm, "Sammelpunkt") == StrategieTeil.AKTIVE_LINIE,
			"Ein verlorener Sammelpunkt wird mit der Meldung der Welt abgelehnt")

	# Fällt der Sammelpunkt während des Baus, wartet der Trupp und lässt sich verlegen.
	welt = _neue_welt()
	welt.versorgung = werte.einheit_kosten
	schirm = await _neuer_schirm(welt)
	_waehle(schirm, "Sammelpunkt", "A3L1")
	_druecke(schirm, "TagBeenden")
	welt._linien_fallen([welt.front.abschnitte[2]])
	_druecke(schirm, "TagBeenden")
	_druecke(schirm, "TagBeenden")
	var wartend: Trupp = welt.front.trupps[-1]
	pruefe(welt.reserve_einheiten == 1 and wartend.steht_in("Dorf") and _knopf(schirm, "Wartend_Dorf_soldaten") != null
			and _text(schirm, "Produktion").contains("Der Sammelpunkt A3L1 ist verloren"),
			"Bei verlorenem Sammelpunkt wartet der fertige Trupp an seinem Herkunftsort und steht zum Verlegen im Bild")
	_druecke(schirm, "Wartend_Dorf_soldaten")
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ziehen")
	pruefe(wartend.zielort() == "A1L1" and welt.reserve_einheiten == 0 and _text(schirm, "Meldung").is_empty(),
			"Ein wartender Trupp lässt sich über die Karte verlegen")

	# Reiter gewählt, Erz verbaut, Sammelpunkt gefallen: Über die Listen lassen sich
	# erst die Art und dann der Sammelpunkt ändern, Reiter ohne Erz bleiben abgelehnt.
	welt = _neue_welt()
	welt.erz = werte.reiter_erz
	schirm = await _neuer_schirm(welt)
	_waehle(schirm, "ProduktionArt", "Reiter")
	_waehle(schirm, "Sammelpunkt", "A2L1")
	welt.erz = 0.0
	welt._linien_fallen([welt.front.abschnitte[1]])
	schirm.aktualisiere()
	var klemme: bool = welt.produktion_art == "reiter" and welt.produktion_sammelpunkt == "A2L1" \
			and _text(schirm, "Produktion").contains("Der Sammelpunkt A2L1 ist verloren")
	_waehle(schirm, "ProduktionArt", "Soldaten")
	pruefe(klemme and welt.produktion_art == "soldaten" and welt.produktion_sammelpunkt == "A2L1" and _text(schirm, "Meldung").is_empty(),
			"Bei verlorenem Sammelpunkt und zu teuren Reitern lässt sich die Art wechseln")
	_waehle(schirm, "Sammelpunkt", "A1L1")
	pruefe(welt.produktion_art == "soldaten" and welt.produktion_sammelpunkt == "A1L1" and _text(schirm, "Meldung").is_empty()
			and not _text(schirm, "Produktion").contains("verloren"),
			"Danach lässt sich ein gehaltener Sammelpunkt wählen")
	_waehle(schirm, "ProduktionArt", "Reiter")
	pruefe(_text(schirm, "Meldung") == "Ein Trupp dieser Art kostet 5.0 Erz, die Basis hat nur 0.0."
			and welt.produktion_art == "soldaten" and _gewaehlt(schirm, "ProduktionArt") == "Soldaten",
			"Reiter ohne Erz bleiben als neue Wahl abgelehnt")


func _teste_siedlungen() -> void:
	var welt: Welt = _neue_welt()
	welt.erz = 20.0
	welt.versorgung = welt.werte.einheit_kosten
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var liste := schirm.find_child("Herkunft", true, false) as OptionButton
	pruefe(liste.disabled and liste.text == "Automatisch · Dorf", "Reihum zeigt die nächste automatische Herkunft")
	_waehle(schirm, "ProduktionArt", "Bogenschützen")
	_waehle(schirm, "Sammelpunkt", "A1L2")
	pruefe(not liste.disabled and liste.text == "Automatisch · Stadt" and welt.produktion_herkunft.is_empty(),
			"Für Bogenschützen an Linie 2 ist die Stadt vorgewählt")
	_druecke(schirm, "TagBeenden")
	pruefe(welt.laufende_produktion()[0]["herkunft"] == "Stadt", "Ohne weitere Wahl beginnt der Auftrag in der Stadt")
	_waehle(schirm, "Herkunft", "Dorf")
	pruefe(welt.produktion_herkunft == "Dorf" and welt.laufende_produktion()[0]["herkunft"] == "Stadt",
			"Eine feste Herkunft gilt ab dem nächsten Start")
	_waehle(schirm, "ProduktionArt", "Reiter")
	pruefe(liste.text == "Automatisch · Gestüt" and welt.produktion_herkunft.is_empty(),
			"Beim Wechsel zu Reitern ersetzt die Vorauswahl das ungeeignete Dorf")
	for i in range(1, liste.item_count):
		var ort: String = liste.get_item_text(i)
		pruefe(liste.is_item_disabled(i) == (ort != "Gestüt"), "Herkunft %s für Reiter korrekt gesperrt oder frei" % ort)
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	var meldung: String = welt.waehle_produktion("reiter", "A1L2", "Stadt")
	_waehle(schirm, "Herkunft", "Stadt")
	pruefe(not meldung.is_empty() and _text(schirm, "Meldung") == meldung and liste.text == "Automatisch · Gestüt"
			and Spielstand._daten(welt, null) == vorher, "Eine erzwungene falsche Herkunft zeigt die Weltmeldung und ändert nichts")
	_waehle(schirm, "ProduktionArt", "Soldaten")
	_waehle(schirm, "Herkunft", "Dorf")
	welt.versorgung = welt.werte.einheit_kosten
	_druecke(schirm, "TagBeenden")
	var eigene: Front.Abschnitt = welt.front.abschnitte[0]
	eigene.zustand = 0.1
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Ertrag_Dorf") == "verloren" and liste.text == "Dorf · verloren"
			and liste.is_item_disabled(liste.selected) and _text(schirm, "Kampfbericht").contains("Tag 3 · Dorf:")
			and _text(schirm, "Produktion").contains("abgebrochen, weil Dorf verloren")
			and _text(schirm, "Produktion").contains("pausiert. Dorf ist verloren"),
			"Der Linienfall markiert das Dorf, meldet den Verlust und erklärt Abbruch und Pause")
	_waehle(schirm, "Sammelpunkt", "Basis")
	var sammelpunkt_frei: bool = _text(schirm, "Meldung").is_empty() and welt.produktion_sammelpunkt == "Basis"
	_waehle(schirm, "ProduktionArt", "Bogenschützen")
	pruefe(sammelpunkt_frei and _text(schirm, "Meldung").is_empty() and welt.produktion_art == "bogenschuetzen"
			and welt.produktion_herkunft == "Dorf" and _text(schirm, "Produktion").contains("pausiert. Dorf ist verloren"),
			"Die verlorene feste Herkunft blockiert weder Sammelpunkt noch Art und bleibt als Pause stehen")
	_waehle(schirm, "Herkunft", "Automatisch")
	pruefe(liste.text == "Automatisch · Stadt" and welt.produktion_herkunft.is_empty(), "Die automatische Wahl erreicht die Stadt")
	_waehle(schirm, "ProduktionArt", "Reiter")
	_waehle(schirm, "Herkunft", "Gestüt")
	welt.versorgung = welt.werte.einheit_kosten
	_druecke(schirm, "TagBeenden")
	welt.werte.profile["mittel"].endkampf = 1.0
	eigene.zustand = 0.1
	_druecke(schirm, "TagBeenden")
	var bericht: String = _text(schirm, "Kampfbericht")
	pruefe(eigene.wiederhergestellt and welt.front.gehalten("A1L2") and _text(schirm, "Ertrag_Stadt") == "verloren"
			and _text(schirm, "Ertrag_Gestüt") == "verloren" and bericht.contains("Tag 5 · Stadt:")
			and bericht.contains("Tag 5 · Gestüt:") and not bericht.contains("Dorf"),
			"Der gewonnene Endkampf stellt nur Linie 2 wieder her und meldet beide neuen Verluste")
	pruefe(welt.laufende_produktion().is_empty() and welt.naechste_art().is_empty() and liste.disabled
			and _text(schirm, "Produktion").contains("Ohne Gestüt gibt es keine Reiter mehr."),
			"Die Produktion endet trotz fester Wahl und erklärt das Ausbleiben der Reiter")
	eigene.zustand = 0.1
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Kampfbericht").contains("A1L2: Linie gefallen")
			and not _text(schirm, "Kampfbericht").contains("Siedlung"), "Ein erneuter Fall verliert keine Siedlung doppelt")

	welt = _neue_welt()
	schirm = await _neuer_schirm(welt)
	schirm.waehle_produktion("soldaten", "A1L1", "Dorf")
	welt.front.abschnitte[0].zustand = 0.1
	_druecke(schirm, "TagBeenden")
	_waehle(schirm, "Herkunft", "Automatisch zur aktiven Linie")
	pruefe(welt.produktion_herkunft.is_empty() and welt.produktion_sammelpunkt.is_empty()
			and _gewaehlt(schirm, "Herkunft") == "Automatisch · Stadt" and _text(schirm, "Meldung").is_empty(),
			"Nach gleichzeitigem Verlust von Herkunft und Sammelpunkt lässt sich die Produktion wieder aufnehmen")


func _teste_kirchendorf() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.durchbruch_chance = 0.0
	welt.front.abschnitte[1].gesinnung = 49.0
	welt.front.stelle_auf("A2L1", 100.0, SimWerte.SOLDATEN)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_waehle(schirm, "ProduktionArt", "Soldaten")
	var liste := schirm.find_child("Herkunft", true, false) as OptionButton
	var index: int = schirm._herkuenfte.find("Kirchendorf")
	pruefe(index > 0 and liste.is_item_disabled(index) and _text(schirm, "Ertrag_Kirchendorf") == "Kirche",
			"Das Kirchendorf ist vor dem Gewinn keine wählbare Herkunft")
	_druecke(schirm, "TagBeenden")
	await process_frame
	var getrennt: bool = true
	var karte: Frontkarte = schirm._karte
	var legende: Rect2 = (karte.get_node("Konterlegende") as Control).get_global_rect()
	var frei: bool = not legende.intersects((karte.get_node("Gefangene") as Control).get_global_rect())
	for knopf: Button in karte._orte.values():
		frei = frei and not legende.intersects(knopf.get_global_rect())
	pruefe(frei and legende.has_area(), "Die Konterlegende lässt alle Orte und die Gefangenenanzeige frei")
	for ort in SimWerte.SIEDLUNGEN:
		var linie: String = SimWerte.SIEDLUNGEN[ort]
		pruefe(karte._orte[ort].tooltip_text.contains("hinter " + linie), "Die Karte nennt die Linie von " + ort)
		if ort in [SimWerte.KIRCHENDORF, SimWerte.MAGIERSCHULE]:
			var oben: float = karte._orte["A1L2"].get_rect().end.y
			var unten: float = karte._orte[ort].position.y
			var mitte: Vector2 = karte._wegmitte(ort, linie)
			var sichtbar: bool = mitte.y - 14 > oben and mitte.y + 14 < unten
			for von: String in [ort, linie]:
				var nach: String = ort if von == linie else linie
				karte._marschmarke(von, nach, Trupp.new(von, 10.0), 1)
				var marke := karte.get_child(-1) as TextureButton
				sichtbar = sichtbar and marke.position.y > oben and marke.get_rect().end.y < unten
			pruefe(sichtbar, "Wegzahl und Marschmarken liegen zwischen Linie 2 und " + ort)
		var feld: Rect2 = _knopf(schirm, "Ort_" + ort).get_global_rect()
		for anderer in schirm._karte._orte:
			if ort != anderer:
				getrennt = getrennt and not feld.intersects(schirm._karte._orte[anderer].get_global_rect())
	pruefe(getrennt and not liste.is_item_disabled(index) and _text(schirm, "Kampfbericht").contains("Tag 1 · Kirchendorf"),
			"Die Siedlungen überdecken keinen anderen Ort. Der Gewinn schaltet das Kirchendorf frei")
	_waehle(schirm, "Herkunft", "Dorf")
	welt.versorgung = welt.werte.einheit_kosten
	_druecke(schirm, "TagBeenden")
	_waehle(schirm, "Herkunft", "Kirchendorf")
	welt.versorgung = welt.werte.einheit_kosten
	_druecke(schirm, "TagBeenden")
	var laufend: Array[Dictionary] = welt.laufende_produktion()
	pruefe(laufend.size() == 2 and laufend[0]["herkunft"] == "Dorf" and laufend[1]["herkunft"] == "Kirchendorf",
			"Die Produktionswahl startet in jedem Dorf einen eigenen Auftrag")
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ort_Dorf")
	var eigenes: String = _text(schirm, "Vorschau")
	_druecke(schirm, "Ort_Kirchendorf")
	pruefe(eigenes.contains("Dorf") and _text(schirm, "Vorschau").contains("Kirchendorf"),
			"Die Karte unterscheidet beide Marschziele")
	welt.front.abschnitte[1].zustand = 0.01
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Kampfbericht").contains("Tag 4 · Kirchendorf: Siedlung hinter A2L1 verloren")
			and _text(schirm, "Produktion").contains("abgebrochen, weil Kirchendorf verloren")
			and welt.abbrueche == ["Kirchendorf"] and welt.front.trupps[-1].ort == "Dorf" and liste.is_item_disabled(index),
			"Das eigene Dorf liefert weiter, Verlust und Abbruch nennen nur das Kirchendorf")


## Der Kampfbericht nennt Konter mit der Differenz der Welt und leert sich an einem ruhigen Tag.
func _teste_kampfbericht() -> void:
	var kern := SimWerte.new()
	kern.schalte_ab("belagerung")
	var welt := Welt.new(kern, 3, "mittel", Welt.OHNE_BOT, 0)
	welt.werte.durchbruch_chance = 0.0
	for trupp in welt.trupps_in("A1L1"):
		if trupp.art == SimWerte.REITER:
			welt.front.trupps.erase(trupp)
	welt.setze_mischung(0, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.2})
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "TagBeenden")
	var vorteil: float = welt.bericht[0]["wert"] if not welt.bericht.is_empty() else 0.0
	pruefe(welt.bericht.size() == 1 and vorteil > 0.0 and _text(schirm, "Kampfbericht")
			== "Tag 1 · A1L1: Konter, im Vorteil: Bogenschützen · im Nachteil: Soldaten · %s Linienpunkte eingespart" % _zahl(vorteil),
			"Der Bericht nennt den Vorteil mit der Differenz der Welt")
	welt.setze_mischung(0, {"fussvolk": 0.2, "schnelle": 0.2, "fernkampf": 0.6})
	_druecke(schirm, "TagBeenden")
	var nachteil: float = welt.bericht[0]["wert"] if not welt.bericht.is_empty() else 0.0
	pruefe(welt.bericht.size() == 1 and nachteil < 0.0 and _text(schirm, "Kampfbericht")
			== "Tag 2 · A1L1: Konter, im Nachteil: Soldaten, Bogenschützen · %s Linienpunkte zusätzlich verloren" % _zahl(-nachteil),
			"Bei gleicher Aufstellung und anderer Mischung nennt der Bericht den Nachteil mit der Differenz der Welt")
	welt.setze_mischung(0, {"fussvolk": 1.0 / 3.0, "schnelle": 1.0 / 3.0, "fernkampf": 1.0 / 3.0})
	_druecke(schirm, "TagBeenden")
	pruefe(welt.bericht.is_empty() and _text(schirm, "Kampfbericht") == "Keine neuen Ereignisse seit dem letzten Tag.",
			"Ein ruhiger Tag leert den Bericht")
	welt.front.abschnitte[1].zustand = 0.1
	welt.front.mauern["A2L1"].stufe = 2
	welt.front.mauern["A2L1"].zustand = 50.0
	welt.front.oeffne_durchbruch(welt.front.abschnitte[2])
	_druecke(schirm, "TagBeenden")
	var verschleppt: String = _verschleppt_text(welt)
	pruefe(_text(schirm, "Kampfbericht") == "Tag 4 · A2L1: Linie gefallen\nTag 4 · A2L1: Mauer der Stufe 2 zerstört\n"
			+ "Tag 4 · Kirchendorf: Siedlung hinter A2L1 verloren\n%s" % verschleppt
			and verschleppt.begins_with("Tag 4 · A3L1: ") and verschleppt.contains("\nTag 4 · A2L1: ") and verschleppt.ends_with("Menschen verschleppt"),
			"Ein Fall nennt die verlorene Mauer, ein schon offener Durchbruch erscheint nicht erneut, am Ende stehen die Verschleppten je Linie")

	# Am selben Tag 50 Menschen verschleppt und 20 befreit: Der Bericht nennt alle
	# Verschleppten, die Karte zeigt den neuen Bestand.
	welt = _neue_welt()
	welt.werte.durchbruch_chance = 0.0
	var linie: Front.Abschnitt = welt.front.abschnitte[2]
	linie.bevoelkerung = 1000.0
	welt.front.oeffne_durchbruch(linie)
	schirm = await _neuer_schirm(welt)
	var vorher: float = welt.gefangene
	var anzeige_vorher: String = _text(schirm, "Gefangene")
	var keine: Array[Dictionary] = []
	var ausgang := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 20)
	var fehler: String = welt.fuehre_aus(Option.new("energie", -1, 1), ausgang)
	schirm.aktualisiere()
	pruefe(fehler.is_empty() and is_equal_approx(welt.verschleppte_heute, 50.0) and ausgang.befreite_angekommen == 20
			and _text(schirm, "Kampfbericht").contains("Tag 1 · A3L1: 50 Menschen verschleppt"),
			"Werden am Tag einer Rückkehr mit 20 Befreiten 50 Menschen verschleppt, nennt der Bericht alle 50")
	pruefe(anzeige_vorher == "Gefangene der Dämonen\n%d Menschen" % roundi(vorher) and is_equal_approx(welt.gefangene, vorher + 30.0)
			and _text(schirm, "Gefangene") == "Gefangene der Dämonen\n%d Menschen" % roundi(vorher + 30.0),
			"Die Karte zeigt danach 30 Gefangene mehr (%s)" % _text(schirm, "Gefangene").replace("\n", " "))
	await process_frame
	var tafel := schirm.find_child("Gefangene", true, false) as Label
	var frei: bool = tafel != null
	if tafel != null:
		for kind in tafel.get_parent().get_children():
			var anderes := kind as Control
			if anderes != null and anderes != tafel and anderes.visible:
				frei = frei and not anderes.get_global_rect().intersects(tafel.get_global_rect())
	pruefe(frei, "Die Anzeige der Gefangenen überdeckt keinen Ort und keine Beschriftung der Karte")
	welt = _neue_welt()
	welt.werte.schalte_ab("gefangene")
	schirm = await _neuer_schirm(welt)
	pruefe(schirm.find_child("Gefangene", true, false) == null, "Ohne das Gefangenenmodell zeigt die Karte keine Gefangenen")


## Die Zeilen des Berichts zu den Verschleppten, je Linie in der Folge der Welt.
func _verschleppt_text(welt: Welt) -> String:
	var zeilen: PackedStringArray = []
	for ereignis in welt.bericht:
		if ereignis["art"] == "verschleppt":
			zeilen.append("Tag %d · %s: %s verschleppt" % [ereignis["tag"], ereignis["ort"], StrategieTeil.menschen_text(ereignis["wert"])])
	return "\n".join(zeilen)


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
	welt.fuehre_aus(gewaehlt[0], Welt.Ausgang.new("erfolg", 4.0, 13.0))
	schirm.aktualisiere()
	pruefe(is_equal_approx(welt.erz, 13.0) and is_equal_approx(welt.held.energie, energie_held + 4.0)
			and _text(schirm, "Erz") == "Erz der Basis: 13,0"
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: %s · Heldenstufe: 0" % _zahl(energie_held + 4.0)
			and _text(schirm, "Kopf").contains("Tag 2") and _text(schirm, "Meldung").is_empty(),
			"Nach dem Einsatz zeigt der Bildschirm das Erz der Basis, die Energie des Helden und den neuen Tag, ohne Schritt dazwischen")

	energie_held = welt.held.energie
	_druecke(schirm, "MauerBauen")
	pruefe(welt.front.mauern["A1L1"].bautage == 2 and welt.erz == 3.0 and welt.held.energie == energie_held
			and _text(schirm, "OrtMauer").contains("fertig in 2 Tagen") and _text(schirm, "Erz").ends_with(" 3,0"),
			"„Mauer bauen“ startet den Bau mit Erz und zeigt die Restzeit")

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

	# Mit Sammelpunkt A2L1 zieht die erste fertige Einheit von selbst los. Bis dahin fällt in dieser Welt keine Linie.
	_waehle(schirm, "Sammelpunkt", "A2L1")
	for i in 30:
		if _knopf(schirm, "Marsch*") != null:
			break
		_druecke(schirm, "TagBeenden")
	var truppen: float = welt.front.abschnitte[1].truppen_eigen
	var neu: Trupp = welt.front.trupps[-1]
	pruefe(welt.reserve_einheiten == 0 and neu.zielort() == "A2L1" and _text(schirm, "Reserve").contains(": 0 ")
			and welt.linien_gefallen() == 0,
			"„Tag beenden“ lässt Tage vergehen, bis eine fertige Einheit von selbst zum Sammelpunkt zieht (Tag %d)" % welt.tag)
	var ankunft: int = welt.tag + 3
	werte.verschleiss_truppen = 0.0
	for i in 3:
		var marsch: String = _knopf(schirm, "Marsch*").text
		pruefe(marsch.contains("1 × Soldaten") and marsch.contains("→ A2L1") and marsch.contains("Ankunft Tag %d" % ankunft)
				and marsch.contains("%d/3" % i) and _prognose_stimmt(schirm, 1)
				and welt.front.abschnitte[1].truppen_eigen == truppen,
				"Abschnitt 2 zeigt den Marsch mit festem Ankunftstag, ohne vorzeitige Verstärkung")
		_druecke(schirm, "TagBeenden")
	pruefe(neu.steht_in("A2L1") and _prognose_stimmt(schirm, 1)
			and _knopf(schirm, "Trupp_A2L1_soldaten").text == str(roundi(truppen + werte.einheit_staerke)),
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
	pruefe(_knopf(schirm, "Marsch0").text == "1 × Soldaten · Rückweg → A1L1\n0/1 · noch 1 Tag · Ankunft Tag 2"
			and not trupp.steht_in("A1L1"),
			"Beim Umkehren wechselt die Ankunftsanzeige zum Startabschnitt")
	var marke := schirm._karte.find_child("Rueckweg_A1L1_soldaten", true, false) as TextureButton
	pruefe(marke != null and marke.texture_normal != null
			and marke.tooltip_text == "Soldaten · Rückweg → A1L1 · noch 1 Tag · Ankunft Tag 2"
			and _knopf(schirm, "Ort_A1L1").get_global_rect().encloses(marke.get_global_rect()),
			"Auf der Karte steht der Umkehrende am Halt, mit Restzeit und Ankunft")
	marke.pressed.emit()
	pruefe(_text(schirm, "Meldung") == "Dieser Trupp ist bereits unterwegs.", "Seine Marke zeigt die Meldung der Welt")
	_druecke(schirm, "TagBeenden")
	pruefe(_knopf(schirm, "Marsch*") == null and trupp.steht_in("A1L1")
			and schirm._karte.find_child("Rueckweg_*", true, false) == null,
			"Nach der Rückkehr entfallen Ankunftsanzeige und Marke am Halt")


func _teste_mauer() -> void:
	var welt: Welt = _neue_welt()
	welt.erz = 5.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(schirm.find_child("AnteilBefestigung", true, false) == null
			and schirm.find_child("MauerBauen0", true, false) == null
			and _text(schirm, "OrtMauer").contains("10 Erz · Bauzeit 2 Tage")
			and _abgelehnt(schirm, _druecke.bind(schirm, "MauerBauen"))
			and _text(schirm, "Meldung").contains("10 Erz") and welt.erz == 5.0,
			"Der Bau zeigt Preis und Dauer, bei fünf Erz bleibt der Vorrat erhalten")
	welt.erz = 30.0
	_druecke(schirm, "MauerBauen")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "MauerBauen")), "Laufender Bau mit Meldung")
	for i in 2:
		_druecke(schirm, "TagBeenden")
	var text: String = _text(schirm, "OrtMauer")
	var bogen: bool = true
	for platz in 2:
		bogen = bogen and _knopf(schirm, "Platz%d" % platz).tooltip_text.contains("Bogenschützen")
	pruefe(text.contains("Stufe 1 · Zustand 100,0") and text.contains("Plätze 2/2") and bogen
			and _knopf(schirm, "Platz2") == null and _knopf(schirm, "MauerBauen").text == "Mauer ausbauen"
			and text.contains("15 Erz") and _prognose_stimmt(schirm, 0), "Mauer, Besatzung und Ausbau nach zwei Tagen")
	_druecke(schirm, "Ort_A2L1")
	welt.front.abschnitte[1].zustand = 0.1
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "OrtTitel") == "A2L2 · Abschnitt 2 · Linie 2 · aktive Linie", "Fällt die gezeigte Linie, folgt die Tafel zur nächsten")
	_druecke(schirm, "MauerBauen")
	pruefe(welt.front.mauern["A2L2"].bautage == 2, "Nach Linienfall baut der Knopf an der neuen aktiven Linie")


## Eine Welt mit stehender Mauer an A1L1: zwei Bogenschützen auf den Plätzen,
## davor ein Trupp Soldaten und zwei Reiter, im Aufmarsch ein Heer mit Hexern.
func _welt_mit_mauer() -> Welt:
	var welt: Welt = _neue_welt()
	var bleiben: Dictionary[String, int] = {"soldaten": 1, "bogenschuetzen": 2, "reiter": 2}
	for trupp in welt.trupps_in("A1L1"):
		if bleiben[trupp.art] == 0:
			welt.front.trupps.erase(trupp)
		else:
			bleiben[trupp.art] -= 1
	var mauer: Front.Mauer = welt.front.mauern["A1L1"]
	mauer.stufe = 1
	mauer.zustand = 100.0
	welt.front.besetze("A1L1")
	welt.setze_mischung(0, {"fussvolk": 0.2, "schnelle": 0.2, "fernkampf": 0.6, "belagerung": 0.0})
	welt.front.abschnitte[0].aufmarsch = 80.0
	welt.erz = 30.0
	return welt


## Die Trupps an A1L1 ohne Mauerplatz, in der Reihenfolge der Tafel.
func _ohne_platz(welt: Welt) -> Array[Trupp]:
	var ohne: Array[Trupp] = []
	for trupp in welt.trupps_in("A1L1"):
		if trupp not in welt.front.mauern["A1L1"].besatzung:
			ohne.append(trupp)
	return ohne


## Der Knopf der Tafel für den ersten Trupp dieser Art ohne Platz.
func _ohne_platz_knopf(welt: Welt, art: String) -> String:
	var ohne: Array[Trupp] = _ohne_platz(welt)
	for i in ohne.size():
		if ohne[i].art == art:
			return "OhnePlatz%d" % i
	push_error("Kein Trupp der Art %s ohne Platz." % art)
	return ""


## Was die Tafel für die geltende Haltung zeigen muss: die Prognose und der Zusatzverlust der Welt.
func _wirkung(schirm: StrategieTeil) -> String:
	var welt: Welt = schirm.welt
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	return "%s\nZusatzverlust %s je Durchbruchstag" % [schirm.prognose(abschnitt), _zahl(welt.front.zusatzverlust(
			abschnitt, welt.front.sicht(abschnitt).anteile, abschnitt.durchbruch_tage == 0))]


## Tage bis zum Fall der eigenen Linie ohne neuen Sturm, wie sie die Menschen sehen.
func _haltedauer(welt: Welt) -> float:
	return welt.front.tage_bis_fall(welt.front.abschnitte[0], welt.grunddruck(), welt.fuerst.druckfaktor(welt))


## Die Ortstafel: Jeder Befehl wirkt wie derselbe Befehl an die Welt, die Anzeige ändert sie nicht.
func _teste_ort() -> void:
	var welt: Welt = _welt_mit_mauer()
	var direkt: Welt = _welt_mit_mauer()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var text: String = _text(schirm, "OrtMauer")
	pruefe(_text(schirm, "OrtTitel") == "A1L1 · Abschnitt 1 · Linie 1 · aktive Linie"
			and text.contains("Mauer Stufe 1 · Zustand 100,0 von 100") and text.contains("Verteidigung 20,0 · Plätze 2/2")
			and text.contains("Stufe 2 kostet 15 Erz · Bauzeit 2 Tage")
			and _text(schirm, "OrtHeer") == "Heer davor: etwa 80, vor allem Hexer" and _text(schirm, "OrtOhnePlatz") == "Im Feld:"
			and _knopf(schirm, "Platz1") != null and _knopf(schirm, "OhnePlatz2") != null and _knopf(schirm, "OhnePlatz3") == null
			and (schirm.find_child("Reparatur", true, false) as BaseButton).button_pressed
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null),
			"Die Tafel zeigt zu Beginn die aktive eigene Linie mit Mauer, Plätzen, Trupps ohne Platz und Heer, ohne die Welt zu ändern")

	# Happy Path: Der Wechsel auf Reserve zeigt die neue Haltedauer und die Minderung am Durchbruch.
	var feld: String = _text(schirm, "WirkungFeld")
	var reserve: String = _text(schirm, "WirkungReserve")
	var im_feld: float = _haltedauer(welt)
	pruefe(feld == _wirkung(schirm) and feld.ends_with("Zusatzverlust %s je Durchbruchstag" % _zahl(welt.werte.durchbruch_verlust))
			and reserve != feld and _knopf(schirm, "HaltungFeld").button_pressed and not _knopf(schirm, "HaltungReserve").button_pressed,
			"Im Feld nennt die Tafel die Haltedauer und den vollen Zusatzverlust, daneben die Wirkung der Reserve")
	_druecke(schirm, "HaltungReserve")
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	var zusatz: float = welt.front.zusatzverlust(abschnitt, welt.front.sicht(abschnitt).anteile, true)
	pruefe(direkt.setze_haltung("A1L1", SimWerte.RESERVE).is_empty()
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null) and _text(schirm, "Meldung").is_empty(),
			"Die Haltung der Tafel ändert die Welt wie der Befehl an die Welt")
	pruefe(_text(schirm, "WirkungReserve") == reserve and reserve == _wirkung(schirm) and _text(schirm, "WirkungFeld") == feld
			and zusatz < welt.werte.durchbruch_verlust and _haltedauer(welt) < im_feld and _prognose_stimmt(schirm, 0)
			and _knopf(schirm, "HaltungReserve").button_pressed and _text(schirm, "OrtOhnePlatz") == "In Reserve:",
			"Nach dem Wechsel stehen die kürzere Haltedauer und der geminderte Zusatzverlust im Bild, wie vorher angekündigt")

	_druecke(schirm, "Reparatur")
	pruefe(direkt.setze_reparatur("A1L1", false).is_empty() and not welt.front.mauern["A1L1"].reparatur
			and not (schirm.find_child("Reparatur", true, false) as BaseButton).button_pressed
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null),
			"Der Schalter stellt die Reparatur ab wie der Befehl an die Welt")
	_druecke(schirm, "Reparatur")
	pruefe(direkt.setze_reparatur("A1L1", true).is_empty() and welt.front.mauern["A1L1"].reparatur
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null), "Ein zweiter Druck stellt sie wieder an")

	# Fehlerfall: Ein Reiter darf nicht auf die Mauer.
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Platz0")
	pruefe(_text(schirm, "OrtOhnePlatz") == "Tausch mit:" and _knopf(schirm, "Platz0").button_pressed
			and not _knopf(schirm, "OhnePlatz0").disabled, "Ein gewählter Platz gibt die Trupps ohne Platz zum Tausch frei")
	_druecke(schirm, _ohne_platz_knopf(welt, "reiter"))
	pruefe(_text(schirm, "Meldung") == "Auf die Mauer dürfen nur anwesende Soldaten und Bogenschützen."
			and Spielstand._daten(welt, null) == vorher, "Ein Reiter auf einem Mauerplatz zeigt die Meldung der Welt, die Welt bleibt")
	var soldat: Trupp = _ohne_platz(welt)[0]
	_druecke(schirm, "Platz0")
	_druecke(schirm, _ohne_platz_knopf(welt, "soldaten"))
	pruefe(soldat.art == "soldaten" and welt.front.mauern["A1L1"].besatzung[0] == soldat
			and direkt.tausche_platz("A1L1", 0, _ohne_platz(direkt)[0]).is_empty()
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null)
			and _knopf(schirm, "Platz0").tooltip_text.contains("Soldaten") and _text(schirm, "Meldung").is_empty(),
			"Der Tausch setzt den Soldaten auf den Platz wie der Befehl an die Welt")

	# Linie 2 im Voraus: ohne Mauer keine Plätze, der Bau der Stufe 1.
	_druecke(schirm, "Ort_A1L2")
	text = _text(schirm, "OrtMauer")
	pruefe(_text(schirm, "OrtTitel") == "A1L2 · Abschnitt 1 · Linie 2 · dahinter" and _text(schirm, "Meldung").is_empty()
			and text.contains("Keine Mauer, keine Plätze") and text.contains("Stufe 1 kostet 10 Erz")
			and _knopf(schirm, "Platz0") == null and _knopf(schirm, "MauerBauen").text == "Mauer bauen"
			and _text(schirm, "OrtHeer").begins_with("Kein Heer davor") and _text(schirm, "WirkungFeld").is_empty()
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null),
			"Ein Klick auf die leere Linie 2 füllt die Tafel ohne Meldung und ohne die Welt zu ändern")
	_druecke(schirm, "MauerBauen")
	pruefe(direkt.baue_mauer("A1L2").is_empty() and welt.front.mauern["A1L2"].bautage == SimWerte.MAUER_TAGE and welt.erz == 20.0
			and Spielstand._daten(welt, null) == Spielstand._daten(direkt, null)
			and _text(schirm, "OrtMauer").contains("Stufe 1 fertig in 2 Tagen"),
			"Der Bau an Linie 2 kostet 10 Erz und läuft wie beim Befehl an die Welt")
	welt.erz = 5.0
	vorher = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "MauerBauen")
	pruefe(_text(schirm, "Meldung").contains("15 Erz") and Spielstand._daten(welt, null) == vorher,
			"Ein Ausbau ohne genug Erz zeigt die Meldung der Welt, die Welt bleibt")

	# Regression: Ohne stehende Mauer gilt die Feldwirkung, auch bei Haltung Reserve.
	welt.front.mauern["A1L1"].zerstoere()
	schirm.aktualisiere()
	text = _text(schirm, "OrtMauer")
	pruefe(welt.front.mauern["A1L1"].haltung == SimWerte.RESERVE and text.contains("Keine Mauer, keine Plätze")
			and text.contains("Feldwirkung") and text.contains("Stufe 1 kostet 10 Erz") and _knopf(schirm, "Platz0") == null
			and _knopf(schirm, "OhnePlatz4") != null and _text(schirm, "OrtOhnePlatz") == "Im Feld:"
			and _text(schirm, "WirkungReserve") == _text(schirm, "WirkungFeld") and _text(schirm, "WirkungFeld") == _wirkung(schirm)
			and _text(schirm, "WirkungFeld").contains("Zusatzverlust %s " % _zahl(welt.werte.durchbruch_verlust)),
			"Nach der Zerstörung der Mauer zeigt die Tafel Feldwirkung, keine Plätze und den Bau der Stufe 1")


## Offiziere auf der Karte: Marken am Thron, Zug mit Tempo 2, die Meldungen der
## Welt bei besetztem und reserviertem Ziel, die Wirkung in der Ortstafel und
## der Fall der Linie. Jeder Befehl wirkt wie derselbe Befehl an die Welt.
func _teste_offiziere() -> void:
	var welt: Welt = _neue_welt()
	var erster: Offizier = welt.front.befreie_offizier()
	var zweiter: Offizier = welt.front.befreie_offizier()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var marke: Button = _knopf(schirm, "Offizier_1")
	pruefe(marke != null and _knopf(schirm, "Offizier_2") != null and _knopf(schirm, "Ort_Basis").is_ancestor_of(marke)
			and _knopf(schirm, "Ort_Basis").is_ancestor_of(_knopf(schirm, "Offizier_2"))
			and marke.icon != null and marke.text == "1" and marke.tooltip_text.contains("wartet am Thron"),
			"Zwei befreite Offiziere warten am Thron, jeder mit eigener Marke und Nummer")
	# Happy Path: Offizier 1 zieht mit Tempo 2 an die aktive Linie.
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	var route: Array[String] = welt.front.weg(SimWerte.BASIS, "A1L1")
	var tage: int = Reisender.reisezeit(welt.werte, SimWerte.BASIS, route, 2.0)
	var ankunft: int = welt.tag + tage
	_druecke(schirm, "Offizier_1")
	_druecke(schirm, "Ort_A1L1")
	var vorschau: String = _text(schirm, "Vorschau")
	pruefe(vorschau.begins_with("Offizier 1 · Basis → ") and vorschau.contains("A1L1")
			and vorschau.ends_with("Tempo 2 · %s · Ankunft Tag %d" % ["1 Tag" if tage == 1 else "%d Tage" % tage, ankunft])
			and tage < Reisender.reisezeit(welt.werte, SimWerte.BASIS, route, 1.0)
			and _knopf(schirm, "Ziehen").visible and Spielstand._daten(welt, null) == vorher,
			"Die Vorschau zeigt Weg und Ankunft mit Tempo 2, ohne die Welt zu ändern: %s" % vorschau.replace("\n", " / "))
	_druecke(schirm, "Ziehen")
	pruefe(_text(schirm, "Meldung").is_empty() and erster.zielort() == "A1L1" and erster.unterwegs()
			and _knopf(schirm, "Offiziersmarsch1").text.ends_with("Ankunft Tag %d" % ankunft)
			and schirm.find_children("Unterwegs_*_offizier1", "TextureButton", true, false).size() == 1
			and _knopf(schirm, "Offizier_1") == null and _text(schirm, "OrtOffizier").begins_with("Offizier 1 zieht hierher, Ankunft Tag %d" % ankunft),
			"Der Offizier zieht los, Marsch, Marke am Weg und Ortstafel nennen ihn")
	var unterwegs: Array[Node] = schirm.find_children("Unterwegs_*_offizier1", "TextureButton", true, false)
	var nummer: Label = unterwegs[0].get_node_or_null("Nummer") as Label if unterwegs.size() == 1 else null
	pruefe(nummer != null and nummer.text == "1" and nummer.is_visible_in_tree() and nummer.mouse_filter == Control.MOUSE_FILTER_IGNORE,
			"Die Marke am Weg zeigt die Nummer des Offiziers sichtbar, der Klick geht an die Marke")
	# Fehlerfälle: Reisender, reserviertes Ziel und kein Weg zeigen die Meldung der Welt.
	vorher = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Offiziersmarsch1")
	pruefe(_text(schirm, "Meldung") == "Offizier 1 ist bereits unterwegs." and Spielstand._daten(welt, null) == vorher,
			"Ein Befehl an den reisenden Offizier zeigt die Meldung der Welt")
	_druecke(schirm, "Offizier_2")
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ziehen")
	pruefe(_text(schirm, "Meldung") == "A1L1 ist bereits für Offizier 1 reserviert." and Spielstand._daten(welt, null) == vorher,
			"Der Zug zu einem reservierten Ziel zeigt die Meldung der Welt")
	_druecke(schirm, "Offizier_2")
	_druecke(schirm, "Ort_Basis")
	pruefe(_text(schirm, "Meldung") == "Offizier 2 steht bereits in Basis." and Spielstand._daten(welt, null) == vorher,
			"Ohne Weg zum Ziel zeigt die Vorschau die Meldung der Welt")
	for i in tage:
		_druecke(schirm, "TagBeenden")
	marke = _knopf(schirm, "Offizier_1")
	pruefe(erster.fuehrt("A1L1") and marke != null and _knopf(schirm, "Ort_A1L1").is_ancestor_of(marke)
			and marke.tooltip_text.contains("führt A1L1") and _knopf(schirm, "Offiziersmarsch1") == null,
			"Am Tag %d steht Offizier 1 an der Linie und führt sie" % ankunft)
	# Die Ortstafel zeigt die stärkeren Trupps und die Prognose mit ihm.
	var staerke: float = 0.0
	for trupp in welt.trupps_in("A1L1"):
		staerke += trupp.staerke
	var mit: float = _haltedauer(welt)
	erster.in_ketten = true
	var ohne: float = _haltedauer(welt)
	erster.in_ketten = false
	var tooltip: String = (schirm.find_child("Trupps", true, false).find_child("OhnePlatz0", true, false) as Button).tooltip_text
	pruefe(staerke > 0.0 and _text(schirm, "OrtOffizier") == ("Offizier 1 führt die Linie: Alle eigenen Trupps hier zählen 20 %% stärker, "
			+ "Stärke %s → %s. Die Prognose rechnet mit ihm.") % [_zahl(staerke), _zahl(staerke * 1.2)]
			and tooltip.contains("mit Offizier") and mit > ohne and _text(schirm, "WirkungFeld") == _wirkung(schirm)
			and _prognose_stimmt(schirm, 0),
			"Die Ortstafel nennt Offizier und stärkere Trupps, die Prognose rechnet mit ihm (%.1f statt %.1f Tage)" % [mit, ohne])
	vorher = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Offizier_2")
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ziehen")
	pruefe(_text(schirm, "Meldung") == "A1L1 führt bereits Offizier 1." and Spielstand._daten(welt, null) == vorher
			and zweiter.fuehrt(SimWerte.BASIS) and _knopf(schirm, "Offizier_2") != null,
			"Der Zug zu einem besetzten Ziel zeigt die Meldung der Welt, der zweite wartet weiter am Thron")
	# Fällt die Linie, verschwindet die Marke, und der Bericht nennt den Offizier.
	welt.front.abschnitte[0].zustand = 0.01
	_druecke(schirm, "TagBeenden")
	pruefe(erster.in_ketten and _knopf(schirm, "Offizier_1") == null
			and _text(schirm, "Kampfbericht").contains("A1L1: Offizier 1 wieder in Ketten"),
			"Nach dem Fall der Linie fehlt die Marke, der Bericht nennt den Offizier: %s" % _text(schirm, "Kampfbericht").replace("\n", " / "))
	pruefe(welt.front.befreie_offizier() == erster, "Der nächste Fund bringt denselben Offizier zurück")
	schirm.aktualisiere()
	pruefe(_knopf(schirm, "Offizier_1") != null and _knopf(schirm, "Ort_Basis").is_ancestor_of(_knopf(schirm, "Offizier_1")),
			"Zurückgekehrt steht seine Marke wieder am Thron")


## Am offenen Durchbruch sind die berechtigten Trupps markiert. Ein später Wechsel mindert ihn nicht.
func _teste_durchbruch_am_ort() -> void:
	var welt: Welt = _welt_mit_mauer()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	welt.front.oeffne_durchbruch(abschnitt, true)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var voll: String = "Zusatzverlust %s je Durchbruchstag" % _zahl(welt.werte.durchbruch_verlust)
	pruefe(_text(schirm, "WirkungFeld").ends_with(voll) and _text(schirm, "WirkungReserve").ends_with(voll)
			and _text(schirm, "OrtHeer").contains("Durchbruch 5 Tage, keine Reserve kämpft mit"),
			"Bei offenem Durchbruch kündigt die Tafel für die späte Reserve den vollen Zusatzverlust an")
	_druecke(schirm, "HaltungReserve")
	pruefe(welt.front.mauern["A1L1"].haltung == SimWerte.RESERVE and welt.front.mauern["A1L1"].berechtigt.is_empty()
			and welt.front.zusatzverlust(abschnitt, abschnitt.mischung) == welt.werte.durchbruch_verlust
			and _text(schirm, "WirkungReserve") == _wirkung(schirm) and _text(schirm, "WirkungReserve").ends_with(voll)
			and _text(schirm, "OrtHeer").contains("keine Reserve kämpft mit"),
			"Der späte Wechsel in die Reserve mindert den laufenden Durchbruch nicht")

	welt = _welt_mit_mauer()
	abschnitt = welt.front.abschnitte[0]
	welt.setze_haltung("A1L1", SimWerte.RESERVE)
	welt.front.oeffne_durchbruch(abschnitt, true)
	welt.front.stelle_auf("A1L1", 12.0, "reiter")
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	schirm = await _neuer_schirm(welt)
	var markiert: int = 0
	for knopf in schirm.find_children("OhnePlatz*", "Button", true, false):
		if (knopf as Button).tooltip_text.contains("kämpft am offenen Durchbruch"):
			markiert += 1
	var zusatz: float = welt.front.zusatzverlust(abschnitt, welt.front.sicht(abschnitt).anteile)
	pruefe(markiert == 3 and welt.front.mauern["A1L1"].berechtigt.size() == 3 and _ohne_platz(welt).size() == 4
			and _text(schirm, "OrtHeer").contains("3 der Reserve kämpfen (gold)"),
			"Die drei berechtigten Trupps sind markiert, der später gekommene Reiter nicht")
	pruefe(zusatz < welt.werte.durchbruch_verlust and _text(schirm, "WirkungReserve") == _wirkung(schirm)
			and _text(schirm, "WirkungReserve").ends_with("Zusatzverlust %s je Durchbruchstag" % _zahl(zusatz))
			and _text(schirm, "WirkungFeld").ends_with(voll) and Spielstand._daten(welt, null) == vorher,
			"Die Reserve mindert den offenen Durchbruch, das Feld verlöre die Minderung, und die Anzeige ändert die Welt nicht")


## Was nicht gilt, zeigt eine Meldung und ändert die Welt nicht.
func _teste_fehler() -> void:
	var welt: Welt = _neue_welt()
	welt.held.energie = 0.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_abgelehnt(schirm, _waehle.bind(schirm, "ProduktionArt", "Reiter")) and _text(schirm, "Meldung").contains("Erz"),
			"Reiter ohne Erz bleiben ohne Wirkung und zeigen eine Meldung")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "MauerBauen")) and _abgelehnt(schirm, schirm.baue_mauer.bind(SimWerte.BASIS)),
			"Mauerbau ohne Erz oder an einem Ort ohne Linie zeigt eine Meldung")
	welt.held.energie = 50.0
	schirm.aktualisiere()
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "MauerBauen")) and _text(schirm, "Meldung").contains("Erz"),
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
			and _text(schirm, "Durchbruch1") == "Durchbruch offen noch 5 Tage",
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
	for knoten: String in ["TagBeenden", "MauerBauen", "Reparatur", "HaltungReserve", "Aufsteigen", "Verteilen_macht",
			"Waehlen_klinge", "Anlegen_0"]:
		gesperrt = gesperrt and _abgelehnt(schirm, _druecke.bind(schirm, knoten)) and _text(schirm, "Meldung") == "Die Welt ist beendet."
	gesperrt = gesperrt and _abgelehnt(schirm, schirm.waehle_produktion.bind("soldaten", "")) and _text(schirm, "Meldung") == "Die Welt ist beendet."
	pruefe(gesperrt and (schirm.find_child("ProduktionArt", true, false) as OptionButton).disabled,
			"Nach dem Ende der Welt zeigt jede Handlung eine Meldung, die Wahl der Produktion ist gesperrt")


func _teste_eigene_welt() -> void:
	var schirm: StrategieTeil = await _neuer_schirm(null)
	pruefe(schirm.welt != null and schirm.welt.spieler == null and schirm.welt.tag == 0
			and _text(schirm, "Kopf") == "Basis · Tag 1 · Seed %d" % schirm.welt.seed_wert,
			"Ohne übergebene Welt beginnt eine neue Welt ohne Bot, ihr Seed steht im Bild")
