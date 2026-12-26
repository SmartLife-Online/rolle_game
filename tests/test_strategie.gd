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
	await _teste_fehlende_bilder()
	await _teste_markenprobe()
	await _teste_produktion()
	await _teste_produktionswahl()
	await _teste_siedlungen()
	await _teste_kirchendorf()
	await _teste_gesinnung_nach_laden()
	await _teste_rettung_beim_folgesturm()
	await _teste_herkunft_nach_endkampf()
	await _teste_kampfbericht()
	await _teste_aktionen()
	await _teste_rueckmarsch()
	await _teste_mauer()
	await _teste_werkstatt()
	await _teste_stellung()
	await _teste_katapultabbruch()
	await _teste_magieproduktion()
	await _teste_heilung_der_wartenden()
	await _teste_klosterverlust()
	await _teste_magier_rueckzug()
	await _teste_beschwoerung()
	await _teste_turm()
	await _teste_greifenreiter()
	await _teste_gemeinsamen_zug()
	await _teste_flugmarken()
	await _teste_aufklaerung()
	await _teste_ort()
	await _teste_offiziere()
	await _teste_legende()
	await _teste_geister_am_thron()
	await _teste_durchbruch_am_ort()
	await _teste_fehler()
	await _teste_heldenbogen()
	await _teste_kampfwerte_im_heldenbogen()
	await _teste_talente_im_heldenbogen()
	await _teste_rundumschlag_im_heldenbogen()
	await _teste_feuerlanze_im_heldenbogen()
	await _teste_ausruestung_im_heldenbogen()
	await _teste_einsatz_und_regeneration()
	await _teste_offener_tag_nach_verteidigung()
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
	return Welt.new(SimWerte.fuer_spiel(), 3, "mittel", Welt.OHNE_BOT, 0)


## Für Abläufe über mehrere Tage, in denen keine Linie von selbst fallen soll.
func _langsame_front(welt: Welt) -> void:
	welt.werte.kern_haltetage = 14.0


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


## Der sichtbare Hinweis zum Gegenmittel im Aufmarschfeld des Abschnitts (1 bis 3), leer ohne.
## Führen Beschwörer, steht er in einer eigenen Zeile, sonst in ihrer zusätzlichen Marke.
func _gegenmittel_auf_karte(schirm: StrategieTeil, abschnitt: int) -> String:
	var feld: Button = _knopf(schirm, "Ort_Aufmarsch%d" % abschnitt)
	var hinweis := feld.find_child("Gegenmittel%d" % (abschnitt - 1), true, false) as Label
	if hinweis == null:
		hinweis = feld.find_child("Wert_unterstuetzung", true, false) as Label
		if hinweis != null and not hinweis.text.begins_with("Beschwörer · "):
			hinweis = null
	return hinweis.text if hinweis != null and hinweis.is_visible_in_tree() else ""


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
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: 0,0 · Heldenstufe: 0"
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
	pruefe(_einsaetze(schirm) == PackedStringArray(["Hölle, Stockwerk 1, Eingang"])
			and _text(schirm, "HeldStatus").contains("bereit"), "Ohne Durchbruch steht nur der Einsatz in der Hölle zur Wahl")
	# Ein sichtbares Heer macht aus der Prognose eine Spanne.
	var bedroht: Front.Abschnitt = welt.front.abschnitte[1]
	welt.setze_mischung(1, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.2, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	bedroht.aufmarsch = 80.0
	welt.front.abschnitte[2].zustand = 40.0
	welt.front.abschnitte[2].linie = 1
	schirm.aktualisiere()
	pruefe(_prognose_stimmt(schirm, 1) and _text(schirm, "Prognose1").contains(" bis ")
			and _lage(schirm, 1) == "Vor allem Höllengolems · Heer etwa 80", "Ein Heer vor dem Abschnitt macht die Prognose zur Spanne")
	pruefe(_text(schirm, "Linie_A3L1") == "Linie 1 · gefallen" and _text(schirm, "Linie_A3L2") == "Linie 2 · 40,0 / 100"
			and _knopf(schirm, "Ort_A3L1").find_child("Lage2", true, false) != null and _prognose_stimmt(schirm, 2),
			"Eine gefallene Linie steht im Bild, die Prognose gilt der Linie dahinter")
	bedroht.aufmarsch = 0.0
	bedroht.sturm_tage = 2
	bedroht.sturm_druck = 79.6
	schirm.aktualisiere()
	pruefe(_lage(schirm, 1) == "Vor allem Höllengolems · Heer etwa 0 · Sturm 2 T. · Druck 80",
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
	# Gleiche sichtbare und tatsächliche Mischung, ohne Beschwörung.
	welt.setze_mischung(0, {"fussvolk": 0.6, "schnelle": 0.08, "fernkampf": 0.08,
			"belagerung": 0.08, "unterstuetzung": 0.08, "flieger": 0.08})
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
	welt.setze_mischung(0, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.2, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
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
	pruefe(_lage(schirm, 0) == "Vor allem Höllengolems · Heer etwa 80" and _text(schirm, "Legende").contains("Portale bleiben verborgen"),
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
	welt.setze_mischung(0, {"fussvolk": 0.9, "schnelle": 0.05, "fernkampf": 0.05, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	schirm.aktualisiere()
	pruefe(_knopf(schirm, "Trupp_A1L1_reiter") == null and _lage(schirm, 0) == lage
			and _text(schirm, "Prognose0") == prognose and _prognose_stimmt(schirm, 0) and not lage.contains("Portale")
			and welt.front.tage_bis_fall(abschnitt, welt.grunddruck(), 1.0, true) < genau,
			"Gleiche Sicht ergibt dieselbe Prognose und Anzeige, auch mit zwei Portalen und anderer genauer Mischung")
	welt.setze_mischung(0, {"fussvolk": 0.2, "schnelle": 0.2, "fernkampf": 0.6, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	schirm.aktualisiere()
	pruefe(_lage(schirm, 0) == "Vor allem Hexer · Heer etwa 80" and _prognose_stimmt(schirm, 0),
			"Eine andere Leitrolle steht im Bild")
	# Auch vor den Linien der Kirche: Leitrolle und auf zehn gerundete Größe, nie die genaue Mischung.
	welt.front.abschnitte[2].aufmarsch = 57.0
	welt.setze_mischung(2, {"fussvolk": 0.55, "schnelle": 0.25, "fernkampf": 0.2, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	schirm.aktualisiere()
	var kirche: String = _lage(schirm, 2)
	welt.front.abschnitte[2].zustand -= 10.0
	schirm.aktualisiere()
	var texte: PackedStringArray = []
	for knoten in _knopf(schirm, "Ort_Aufmarsch3").find_children("*", "Label", true, false):
		texte.append((knoten as Label).text)
	pruefe(kirche == "Vor allem Höllengolems · Heer etwa 60" and _lage(schirm, 2) == kirche and _prognose_stimmt(schirm, 2)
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
		var bild: String = SimWerte.DORF if ort == SimWerte.KIRCHENDORF else ort
		pruefe(knopf != null and benannt and marke != null and marke.texture != null
				and marke.texture == schirm._karte.bilder[bild] and knopf.is_ancestor_of(marke)
				and knopf.position.y > _knopf(schirm, "Ort_" + SimWerte.SIEDLUNGEN[ort]).position.y
				and schirm._karte.get_global_rect().encloses(knopf.get_global_rect()),
				"%s steht hinter der zugehörigen Linie" % ort)
		pruefe(_ort_passt(knopf), "Marke und Beschriftung passen in das sichtbare Feld von " + ort)
		_druecke(schirm, "Ort_" + ort)
		var stand: String = "Kirche · Gesinnung 35" if ort in SimWerte.KIRCHENSIEDLUNGEN else "Held · Gesinnung 100"
		pruefe(_text(schirm, "OrtTitel") == "%s hinter %s" % [ort, SimWerte.SIEDLUNGEN[ort]]
				and _text(schirm, "Besitz_" + ort) == stand and _text(schirm, "OrtSiedlung").begins_with(stand)
				and _text(schirm, "OrtSiedlung").contains("Gewinnschwelle 50")
				and not _knopf(schirm, "MauerBauen").is_visible_in_tree() and _text(schirm, "Meldung").is_empty(),
				"%s öffnet die eigene Ortstafel mit Besitz, Gesinnung und Gewinnschwelle" % ort)
	var arten: Dictionary[String, String] = {"Kloster": "Priester", "Magierschule": "Magier", "Greifenhorst": "Greifenreiter"}
	for ort in arten:
		_druecke(schirm, "Ort_" + ort)
		pruefe(_text(schirm, "OrtSiedlung").contains("Nach Gewinn lieferbar: " + arten[ort])
				and _text(schirm, "OrtSiedlung").contains("0 Versorgung/Tag"), "Angebot nach Gewinn von " + ort)
	pruefe(_text(schirm, "Ertrag_Dorf") == "4 Versorgung/Tag" and _text(schirm, "Ertrag_Stadt") == "8 Versorgung/Tag"
			and _text(schirm, "Ertrag_Gestüt") == "Reiter", "Die Karte nennt Tageserträge und Reiter")
	welt.front.abschnitte[2].gesinnung = 49.99
	schirm.aktualisiere()
	await process_frame
	await process_frame
	pruefe(_ort_passt(_knopf(schirm, "Ort_Magierschule")) and _text(schirm, "Besitz_Magierschule") == "Kirche · Gesinnung <50",
			"Die Anzeige rundet eine fast erreichte Gewinnschwelle nicht zum Gewinn auf")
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
	for art in welt.front.arten:
		if art != SimWerte.GREIFENREITER:
			welt.front.stelle_auf("Dorf", 100.0, art)
	schirm.aktualisiere()
	await process_frame
	await process_frame
	pruefe(_ort_passt(_knopf(schirm, "Ort_Dorf")) and _knopf(schirm, "Trupp_Dorf_reiter").tooltip_text.contains("Stärke"),
			"Auch mit allen Bodenarten und dreistelliger Stärke bleiben die Dorfmarken im Feld")
	var pfad: String = "res://assets/marken/fehlt_t63.png"
	werte.marken["reiter"] = pfad
	werte.marken["Stadt"] = "res://assets/marken/fehlt_t66.png"
	for ort in arten:
		werte.marken[ort] = "res://assets/marken/fehlt_t95_%s.png" % ort
	schirm = await _neuer_schirm(welt, werte)
	for ort in arten:
		_druecke(schirm, "Ort_" + ort)
		var marke := schirm._karte.find_child("Marke_" + ort, true, false) as TextureRect
		pruefe(_text(schirm, "Meldung").contains(werte.marken[ort]) and marke.texture != null
				and _text(schirm, "OrtTitel").begins_with(ort), "Fehlendes Bild mit Pfad und bedienbarer Grundform für " + ort)
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Meldung").contains(pfad) and _knopf(schirm, "Trupp_A1L1_reiter").icon != null
			and _text(schirm, "Meldung").contains(werte.marken["Stadt"])
			and (schirm.find_child("Marke_Stadt", true, false) as TextureRect).texture != null,
			"Ein fehlendes Bild wird mit Pfad gemeldet, die Marke bleibt benutzbar")
	welt = _welt_mit_mauer()
	welt.setze_mischung(0, {"fussvolk": 0.3, "schnelle": 0.0, "fernkampf": 0.0,
			"belagerung": 0.7, "unterstuetzung": 0.0, "flieger": 0.0})
	welt.front.stellungen["A1L1"].stufe = 1
	welt.front.stellungen["A1L1"].zustand = 90.0
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.KATAPULTE)
	werte = _ohne_bilder()
	for fehlt: bool in [false, true]:
		var marken: Array[String] = [SimWerte.KATAPULTE, "stellung", "belagerung"]
		if fehlt:
			for art in marken:
				werte.marken[art] = "res://assets/marken/fehlt_t96_%s.png" % art
		schirm = await _neuer_schirm(welt, werte)
		await process_frame
		await process_frame
		var linie: Button = _knopf(schirm, "Ort_A1L1")
		var heer: Button = _knopf(schirm, "Ort_Aufmarsch1")
		var stellung := linie.find_child("Marke_stellung", true, false) as TextureRect
		var daemon := heer.find_child("Marke_belagerung", true, false) as TextureRect
		var katapult: Button = _knopf(schirm, "Trupp_A1L1_katapulte")
		var meldung: String = _text(schirm, "Meldung")
		for art in marken:
			pruefe(meldung.contains(werte.marken[art]) if fehlt else meldung.is_empty(),
					"Grundform %s mit passender Meldung bei fehlendem Pfad" % art)
		pruefe(stellung != null and stellung.texture == schirm._karte.bilder["stellung"]
				and daemon != null and daemon.texture == schirm._karte.bilder["belagerung"]
				and katapult.icon == schirm._karte.bilder[SimWerte.KATAPULTE]
				and _knopf(schirm, "StellungPlatz0").icon == katapult.icon
				and _text(schirm, "OrtHeer").contains("Belagerungsdämonen")
				and (heer.find_child("Wert_belagerung", true, false) as Label).text.contains("Belagerungsdämonen"),
				"Karte und Ortstafel zeigen Stellung, Katapult und führende Belagerungsdämonen")
		for feld: Button in [linie, heer]:
			pruefe(_ort_passt(feld), "Beschriftung und Marken passen in %s" % feld.name)
		_druecke(schirm, "Trupp_A1L1_katapulte")
		pruefe(_gewaehlt(schirm, "Auswahl").contains("Geschützstellung"), "Das Katapult auf der Stellung bleibt wählbar")
	welt = _welt_mit_mauer()
	welt.front.trupps.clear()
	welt.front.mauern["A1L1"].besatzung.clear()
	welt.front.stelle_auf("A1L1", 10.25, SimWerte.MAGIER)
	welt.front.stelle_auf("A1L1", 11.5, SimWerte.PRIESTER)
	welt.setze_mischung(0, {"fussvolk": 0.3, "schnelle": 0.0, "fernkampf": 0.0,
			"belagerung": 0.0, "unterstuetzung": 0.7, "flieger": 0.0})
	welt.front.oeffne_durchbruch(welt.front.abschnitte[0], true)
	werte = _ohne_bilder()
	for fehlt: bool in [false, true]:
		var marken: Array[String] = [SimWerte.MAGIER, SimWerte.PRIESTER, "unterstuetzung"]
		if fehlt:
			for art in marken:
				werte.marken[art] = "res://assets/marken/fehlt_t97_%s.png" % art
		schirm = await _neuer_schirm(welt, werte)
		await process_frame
		await process_frame
		var heer: Button = _knopf(schirm, "Ort_Aufmarsch1")
		var daemon := heer.find_child("Marke_unterstuetzung", true, false) as TextureRect
		pruefe(daemon != null and daemon.texture == schirm._karte.bilder["unterstuetzung"]
				and _lage(schirm, 0).begins_with("Vor allem Beschwörer") and _ort_passt(heer)
				and _ort_passt(_knopf(schirm, "Ort_A1L1")), "Beschwörer und Gegenmittel passen auch bei Durchbruch ins Feld")
		pruefe(_gegenmittel_auf_karte(schirm, 1) == "Reiter ins Feld stellen",
				"Ohne Reiter im Feld nennt die Karte bei führenden Beschwörern das Gegenmittel")
		for art in marken:
			var bild: Texture2D = schirm._karte.bilder[art]
			var meldung: String = _text(schirm, "Meldung")
			pruefe(bild != null and (meldung.contains(werte.marken[art]) if fehlt else meldung.is_empty()),
					"Grundform und Meldung zum Bildpfad von " + art)
			if art == "unterstuetzung":
				continue
			var knoten: String = "Trupp_A1L1_" + art
			var platz: Button = _knopf(schirm, "Platz%d" % marken.find(art))
			_druecke(schirm, knoten)
			pruefe(_knopf(schirm, knoten).icon == bild and platz.icon == bild
					and platz.text == ("10,25" if art == SimWerte.MAGIER else "11,5")
					and _gewaehlt(schirm, "Auswahl").contains(StrategieTeil.ARTEN_NAMEN[art]),
					"Karte und Mauer zeigen die wählbare Marke und die Stärke von " + art)
	welt = _welt_mit_mauer()
	welt.setze_mischung(0, {"fussvolk": 0.3, "schnelle": 0.0, "fernkampf": 0.0,
			"belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.7})
	welt.front.tuerme["A1L1"].stufe = 1
	welt.front.tuerme["A1L1"].zustand = 100.0
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.GREIFENREITER)
	werte = _ohne_bilder()
	for fehlt: bool in [false, true]:
		var marken: Array[String] = [SimWerte.GREIFENREITER, "turm", "flieger"]
		if fehlt:
			for art in marken:
				werte.marken[art] = "res://assets/marken/fehlt_t98_%s.png" % art
		schirm = await _neuer_schirm(welt, werte)
		await process_frame
		for art in marken:
			var meldung: String = _text(schirm, "Meldung")
			pruefe(schirm._karte.bilder[art] != null and (meldung.contains(werte.marken[art]) if fehlt else meldung.is_empty()),
					"Grundform und Meldung zum Bildpfad von " + art)
		var linie: Button = _knopf(schirm, "Ort_A1L1")
		var heer: Button = _knopf(schirm, "Ort_Aufmarsch1")
		var turm := linie.find_child("Marke_turm", true, false) as TextureRect
		var daemon := heer.find_child("Marke_flieger", true, false) as TextureRect
		var greif: Button = _knopf(schirm, "Trupp_A1L1_greifenreiter")
		pruefe(turm.texture == schirm._karte.bilder["turm"] and _knopf(schirm, "TurmBauen").icon == turm.texture
				and daemon.texture == schirm._karte.bilder["flieger"] and _lage(schirm, 0).begins_with("Vor allem Flugdämonen")
				and greif.icon == schirm._karte.bilder[SimWerte.GREIFENREITER] and _knopf(schirm, "TurmPlatz0").icon == greif.icon
				and _ort_passt(heer) and _ort_passt(linie), "Turm, Greifenreiter und Flugdämonen auf Karte und Tafel")
		_druecke(schirm, "Trupp_A1L1_greifenreiter")
		pruefe(_gewaehlt(schirm, "Auswahl").ends_with(" · Turm"), "Der Greifenreiter auf dem Turm bleibt wählbar")
	welt = _welt_mit_mauer()
	welt.front.legende.ankommen("A1L1")
	welt.front.legendenfunde = 1
	welt.front.befreie_offizier().ankommen("A1L1")
	werte = _ohne_bilder()
	for fehlt: bool in [false, true]:
		if fehlt:
			werte.marken["legende"] = "res://assets/marken/fehlt_t99_legende.png"
		schirm = await _neuer_schirm(welt, werte)
		await process_frame
		await process_frame
		var bild: Texture2D = schirm._karte.bilder["legende"]
		var meldung: String = _text(schirm, "Meldung")
		var marke: Button = _knopf(schirm, "Legende_Alvar")
		pruefe(bild != null and (meldung.contains(werte.marken["legende"]) if fehlt else meldung.is_empty()),
				"Grundform und Meldung zum Bildpfad der Legende")
		pruefe(marke != null and marke.icon == bild and marke.text == SimWerte.LEGENDE and _knopf(schirm, "Ort_A1L1").is_ancestor_of(marke)
				and _knopf(schirm, "Offizier_1") != null and _ort_passt(_knopf(schirm, "Ort_A1L1"))
				and _knopf(schirm, "Geist_Alvar").icon == bild,
				"Karte und Geisteransicht zeigen die Legende mit Name und Marke neben Mauer und Offizier")
		_druecke(schirm, "Legende_Alvar")
		pruefe(_text(schirm, "Vorschau").begins_with("Alvar · Start A1L1"), "Die Marke der Legende bleibt wählbar")
	for bau: Front.Befestigung in [welt.front.stellungen["A1L1"], welt.front.tuerme["A1L1"]]:
		bau.stufe = 1
		bau.zustand = 100.0
	schirm = await _neuer_schirm(welt, werte)
	await process_frame
	await process_frame
	pruefe(_knopf(schirm, "Legende_Alvar") != null and _knopf(schirm, "Legende_Alvar").text == SimWerte.LEGENDE
			and _ort_passt(_knopf(schirm, "Ort_A1L1")), "Auch mit allen Befestigungen und Offizier passt die Legende mit Namen ins Feld")
	var ohne := SimWerte.fuer_spiel()
	ohne.siedlungen = false
	schirm = await _neuer_schirm(Welt.new(ohne, 3, "mittel", Welt.OHNE_BOT, 0))
	pruefe(_knopf(schirm, "Ort_Dorf") == null and not _knopf(schirm, "Herkunft").is_visible_in_tree(),
			"Bei abgeschalteten Siedlungen entfallen die Marken und die Wahl der Herkunft")


## Im Kopfmodus kann der sichtbare Bereich höher als die eingestellte Spielgröße sein.
func _ort_passt(knopf: Button) -> bool:
	var spielgroesse := Rect2(Vector2.ZERO, Vector2(root.content_scale_size))
	var feld: Rect2 = knopf.get_global_rect()
	if not knopf.is_visible_in_tree() or not spielgroesse.encloses(feld):
		return false
	for kind: Control in knopf.find_children("*", "Control", true, false):
		if not feld.encloses(kind.get_global_rect()):
			return false
	return true


## Fehlen alle eingetragenen Bilder, wie im Klon ohne Assets, bleibt die Karte in Spielgröße bedienbar.
## Die Meldung behält die Höhe der Kopfzeile, alle Pfade bleiben über die Bildlaufleiste erreichbar.
func _teste_fehlende_bilder() -> void:
	var werte := StrategieWerte.new()
	for art in werte.marken:
		if not werte.marken[art].is_empty():
			werte.marken[art] = "res://assets/marken/fehlt_%s.png" % art
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt, werte)
	await process_frame
	await process_frame
	var spielgroesse := Rect2(Vector2.ZERO, Vector2(root.content_scale_size))
	var pfade: int = 0
	for art in werte.marken:
		if not werte.marken[art].is_empty() and _text(schirm, "Meldung").contains(werte.marken[art]):
			pfade += 1
	var bereich := schirm.find_child("Meldungen", true, false) as ScrollContainer
	var leiste: VScrollBar = bereich.get_v_scroll_bar()
	pruefe(pfade == 24 and spielgroesse.encloses(bereich.get_global_rect()) and leiste.visible
			and leiste.max_value >= (schirm.find_child("Meldung", true, false) as Control).size.y,
			"Alle 24 fehlenden Pfade stehen in der Meldung und bleiben über die Bildlaufleiste erreichbar")
	var ausserhalb: PackedStringArray = []
	for knopf: Button in schirm.find_children("Ort_*", "Button", true, false):
		if not _ort_passt(knopf) or knopf.disabled:
			ausserhalb.append(knopf.name)
	pruefe(ausserhalb.is_empty(), "Ohne Bilder liegen alle Orte bedienbar im Spielbereich: %s" % ", ".join(ausserhalb))
	for ort: String in [SimWerte.DORF, SimWerte.KIRCHENDORF]:
		_druecke(schirm, "Ort_" + ort)
		pruefe(_text(schirm, "OrtTitel") == "%s hinter %s" % [ort, SimWerte.SIEDLUNGEN[ort]],
				"Ohne Bilder bleibt %s getrennt wählbar" % ort)
	# Der Kopfmodus kann höher als die Spielgröße sein und schiebt untere Knöpfe nach unten.
	# Passt die Mindestgröße des Bildschirms, liegt in Spielgröße alles im Bild.
	await process_frame
	await process_frame
	var tag_beenden: Button = _knopf(schirm, "TagBeenden")
	var tag: int = welt.tag
	var bedienbar: bool = (tag_beenden.is_visible_in_tree() and not tag_beenden.disabled
			and schirm.get_combined_minimum_size().y <= spielgroesse.size.y
			and schirm.get_global_rect().encloses(tag_beenden.get_global_rect()))
	_druecke(schirm, "TagBeenden")
	pruefe(bedienbar and welt.tag == tag + 1, "Ohne Bilder passt der Bildschirm in die Spielgröße, „Tag beenden“ beendet den Tag")


## Beide Lagen der Probe verwenden die echten Pfade, auch im Klon ohne Assets.
func _teste_markenprobe() -> void:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var probe: Node = (load("res://spiel/marken_probe.tscn") as PackedScene).instantiate()
	root.add_child(probe)
	current_scene = probe
	var leitrollen: Array[String] = []
	var fehlend: PackedStringArray = []
	var gezeigt: Array[String] = []
	for lage in 2:
		await process_frame
		await process_frame
		var schirm := probe.get_child(0) as StrategieTeil
		var knoten: Dictionary[String, String] = {
			"soldaten": "Trupp_A1L1_soldaten", "bogenschuetzen": "Trupp_A1L1_bogenschuetzen", "reiter": "Trupp_A1L1_reiter",
			SimWerte.KATAPULTE: "Trupp_A2L1_katapulte", SimWerte.PRIESTER: "Trupp_A2L1_priester",
			SimWerte.GREIFENREITER: "Trupp_A3L1_greifenreiter", SimWerte.MAGIER: "Trupp_A3L1_magier",
			"mauer": "Marke_mauer", "stellung": "Marke_stellung", "turm": "Marke_turm",
			"offizier": "Offizier_1", "legende": "Legende_Alvar",
		}
		for ort in SimWerte.SIEDLUNGEN:
			if ort != SimWerte.KIRCHENDORF:
				knoten[ort] = "Marke_" + ort
		for abschnitt in schirm.welt.front.abschnitte:
			var rolle: String = schirm.welt.front.sicht(abschnitt).leitrolle
			leitrollen.append(rolle)
			knoten[rolle] = "Marke_" + rolle
			var heer: Button = _knopf(schirm, "Ort_" + abschnitt.aufmarschraum)
			pruefe(_ort_passt(heer) and heer.find_child(knoten[rolle], true, false) != null
					and _lage(schirm, abschnitt.nummer).begins_with("Vor allem " + StrategieTeil.DAEMONEN_NAMEN[rolle]),
					"Lage %d zeigt %s als Leitrolle in %s" % [lage + 1, rolle, abschnitt.aufmarschraum])
		_pruefe_kartenmarken(schirm, knoten, fehlend)
		for art in knoten:
			if art not in gezeigt:
				gezeigt.append(art)
		for ort: String in ["A1L1", "A2L1", "A3L1", SimWerte.BASIS]:
			pruefe(_ort_passt(_knopf(schirm, "Ort_" + ort)), "Alle Marken passen ins Feld " + ort)
		for ort: String in [SimWerte.DORF, SimWerte.KIRCHENDORF]:
			var dorf: Button = _knopf(schirm, "Ort_" + ort)
			var marke := dorf.find_child("Marke_" + ort, true, false) as TextureRect
			_druecke(schirm, dorf.name)
			pruefe(_ort_passt(dorf) and not dorf.disabled and marke.texture == schirm._karte.bilder[SimWerte.DORF]
					and _text(schirm, "OrtTitel") == "%s hinter %s" % [ort, SimWerte.SIEDLUNGEN[ort]],
					"%s hat die Dorfmarke und bleibt getrennt wählbar" % ort)
		_druecke(schirm, "LageWechseln")
	leitrollen.sort()
	var erwartet: Array[String] = SimWerte.ROLLEN.duplicate()
	erwartet.sort()
	pruefe(leitrollen == erwartet, "Jede der sechs Dämonenarten führt genau einmal")
	# Nur die Trupps der Kirche haben keine eigene Marke.
	var marken: Array[String] = []
	for art in StrategieWerte.new().marken:
		if art != "kirche":
			marken.append(art)
	marken.sort()
	gezeigt.sort()
	pruefe(marken.size() == 24 and gezeigt == marken, "Beide Lagen zeigen zusammen alle 24 Markentypen")
	await process_frame
	pruefe(_lage(probe.get_child(0) as StrategieTeil, 0).begins_with("Vor allem Höllengolems"), "Zurück zu Lage 1")
	if not fehlend.is_empty():
		print("  --      %d Bilder der Marken fehlen (%s), ihr Laden ist nur mit Assets prüfbar" % [
				fehlend.size(), ", ".join(fehlend)])


func _pruefe_kartenmarken(schirm: StrategieTeil, knoten: Dictionary[String, String], fehlend: PackedStringArray) -> void:
	var karte: Frontkarte = schirm._karte
	for art in knoten:
		var marke := karte.find_child(knoten[art], true, false) as Control
		var bild: Texture2D
		var breite: float = 0.0
		if marke is Button:
			bild = (marke as Button).icon
			breite = (marke as Button).get_theme_constant("icon_max_width")
		elif marke is TextureRect:
			bild = (marke as TextureRect).texture
			breite = (marke as TextureRect).custom_minimum_size.x
		# Der Gegenhinweis unter den Beschwörern löst die kompakte Darstellung im Vorfeld aus.
		var sollbreite: float = 16.0 if art == "unterstuetzung" else 22.0
		pruefe(bild != null and bild == karte.bilder[art] and breite == sollbreite
				and marke.is_visible_in_tree() and karte.get_global_rect().encloses(marke.get_global_rect())
				and Rect2(Vector2.ZERO, Vector2(root.content_scale_size)).encloses(marke.get_global_rect()),
				"Der Kartenstand zeigt die Marke %s in Kartengröße" % art)
		var pfad: String = schirm.werte.marken[art]
		if pfad.is_empty():
			continue
		if FileAccess.file_exists(pfad) or ResourceLoader.exists(pfad, "Texture2D"):
			pruefe(bild != null and bild.resource_path == pfad and not _text(schirm, "Meldung").contains(pfad),
					"Das Bild der Marke %s lädt fehlerfrei" % art)
		else:
			if pfad not in fehlend:
				fehlend.append(pfad)
			pruefe(bild != null and bild.resource_path.is_empty() and _text(schirm, "Meldung").contains(pfad),
					"Bei fehlendem Bild für %s erscheinen Grundform und Pfad" % art)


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
	_langsame_front(welt)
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
	_langsame_front(welt)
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
	welt.werte.kern_durchbruch_chance = 0.0
	welt.front.abschnitte[1].gesinnung = 49.0
	welt.front.stelle_auf("A2L1", 100.0, SimWerte.SOLDATEN)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_waehle(schirm, "ProduktionArt", "Soldaten")
	var liste := schirm.find_child("Herkunft", true, false) as OptionButton
	var index: int = schirm._herkuenfte.find("Kirchendorf")
	pruefe(index > 0 and liste.is_item_disabled(index) and _text(schirm, "Besitz_Kirchendorf") == "Kirche · Gesinnung 49"
			and _text(schirm, "Ertrag_Kirchendorf") == "0 Versorgung/Tag" and not liste.is_item_disabled(schirm._herkuenfte.find("Dorf")),
			"Das Kirchendorf ist vor dem Gewinn keine wählbare Herkunft")
	_waehle(schirm, "Herkunft", "Kirchendorf · Kirche")
	pruefe(welt.produktion_herkunft.is_empty() and _text(schirm, "Meldung") == "Kirchendorf gehört der Kirche.",
			"Eine erzwungene Wahl vor dem Gewinn zeigt den Sperrgrund und behält die Automatik")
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
			var mitte: Vector2 = karte._wegmitte(ort, linie)
			pruefe(mitte.y - 14 > karte._orte["A1L2"].get_rect().end.y and mitte.y + 14 < karte._orte[ort].position.y,
					"Die Wegzahl liegt zwischen Linie 2 und " + ort)
		# Je Richtung höchstens eine Marke je Art, auf Platz 1 bis zur Zahl der Arten.
		var marken: Array[Rect2] = []
		var frei_von_orten: bool = true
		for von: String in [ort, linie]:
			var nach: String = ort if von == linie else linie
			for platz in range(1, SimWerte.ARTEN.size() + 1):
				karte._marschmarke(von, nach, Trupp.new(von, 10.0), platz)
				var marke: Rect2 = (karte.get_child(-1) as TextureButton).get_rect()
				frei_von_orten = frei_von_orten and Rect2(Vector2.ZERO, StrategieWerte.GROESSE).encloses(marke)
				for anderer: Button in karte._orte.values():
					frei_von_orten = frei_von_orten and not marke.intersects(anderer.get_rect())
				for vorige in marken:
					frei_von_orten = frei_von_orten and not marke.intersects(vorige)
				marken.append(marke)
		pruefe(frei_von_orten, "Marschmarken beider Richtungen zwischen %s und %s überdecken weder Orte noch einander" % [linie, ort])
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
	pruefe(eigenes.contains("Dorf") and _text(schirm, "Vorschau").contains("Kirchendorf")
			and _text(schirm, "OrtTitel") == "Kirchendorf hinter A2L1",
			"Die Karte unterscheidet beide Marschziele")
	welt.front.abschnitte[1].zustand = 0.01
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Kampfbericht").contains("Tag 4 · Kirchendorf: Siedlung hinter A2L1 verloren")
			and _text(schirm, "Produktion").contains("abgebrochen, weil Kirchendorf verloren")
			and _text(schirm, "OrtSiedlung").contains("Endgültig verloren")
			and welt.abbrueche == ["Kirchendorf"] and welt.front.trupps[-1].ort == "Dorf" and liste.is_item_disabled(index),
			"Das eigene Dorf liefert weiter, Verlust und Abbruch nennen nur das Kirchendorf")


## Gleiche Verteidigung an jedem ruhigen Tag, ohne weitere Meldungen.
func _welt_mit_kirchendorf() -> Welt:
	var werte := SimWerte.fuer_spiel()
	werte.konter = false
	werte.aufmarsch_je_tag = 0.0
	werte.kirche_schritt = 0.0
	werte.verschleiss_truppen = 0.0
	werte.kern_durchbruch_chance = 0.0
	var welt := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	for abschnitt in welt.front.abschnitte:
		abschnitt.bevoelkerung = 0.0
	welt.front.abschnitte[1].gesinnung = 49.0
	welt.front.stelle_auf("A2L1", 20.0, SimWerte.SOLDATEN)
	return welt


func _lade_siedlungen(welt: Welt) -> Welt:
	var pfad: String = "user://test_siedlungen_%d.spielstand" % OS.get_process_id()
	var fehler: String = Spielstand.speichere(welt, pfad)
	var stand: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	for datei: String in [pfad, pfad + ".neu"]:
		if FileAccess.file_exists(datei):
			DirAccess.remove_absolute(datei)
	pruefe(fehler.is_empty() and stand.fehler.is_empty() and stand.welt != null,
			"Siedlungen gespeichert und geladen " + fehler + stand.fehler)
	return stand.welt


func _teste_gesinnung_nach_laden() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	welt.rueckhalt = 7.0
	welt.beende_tag()
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var bericht: String = _text(schirm, "Kampfbericht")
	pruefe(bericht.count("Siedlung gewonnen") == 2 and bericht.contains("Tag 1 · Kirchendorf: Siedlung gewonnen für 5,0 Rückhalt")
			and bericht.contains("Tag 1 · Kloster: Siedlung gewonnen für 2,0 Rückhalt"),
			"Jeder Gewinn nennt nach Laden einmal den tatsächlich gezahlten Rückhalt")
	_waehle(schirm, "ProduktionArt", "Soldaten")
	_waehle(schirm, "Herkunft", "Kirchendorf")
	welt.versorgung = welt.werte.einheit_kosten
	welt.trupps_in("A2L1")[0].staerke = 200.0
	welt.werte.kern_durchbruch_chance = 100.0
	_druecke(schirm, "TagBeenden")
	welt.werte.kern_durchbruch_chance = 0.0
	welt.trupps_in("A2L1")[0].staerke = 20.0
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	_druecke(schirm, "Ort_Kirchendorf")
	pruefe(_text(schirm, "Besitz_Kirchendorf") == "Held · Gesinnung 49"
			and _text(schirm, "Besitz_Kloster") == "Held · Gesinnung 49"
			and _text(schirm, "Ertrag_Kirchendorf") == "1,37 Versorgung/Tag"
			and _text(schirm, "Versorgung").contains("Kirchendorf 1,37")
			and _text(schirm, "OrtSiedlung").contains("Lieferbar: Soldaten, Bogenschützen")
			and _gewaehlt(schirm, "Herkunft") == "Kirchendorf" and _text(schirm, "Produktion").contains("Soldaten (Kirchendorf")
			and _text(schirm, "Kampfbericht").contains("Kirchendorf, Kloster · Schutz +4,0 · 0 Menschen zusätzlich gerettet (+0,0) · 1 neuer Durchbruch (-5,0) · Tagesbilanz -1,0"),
			"Bei 49 bleiben Besitz und Auftrag nach Laden, der Ertrag enthält die Kürzung der Kirche")
	_druecke(schirm, "TagBeenden")
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	_druecke(schirm, "Ort_Kirchendorf")
	pruefe(welt.bericht.is_empty() and _text(schirm, "Kampfbericht").begins_with("Keine neuen Ereignisse")
			and _text(schirm, "Besitz_Kirchendorf") == "Held · Gesinnung 50"
			and _text(schirm, "OrtSiedlung").begins_with("Held · Gesinnung 50 · 1,4 Versorgung/Tag")
			and _text(schirm, "Ertrag_Kirchendorf") == "1,4 Versorgung/Tag" and _gewaehlt(schirm, "Herkunft") == "Kirchendorf",
			"Der ruhige Tag und Laden zeigen den aktuellen Ertrag ohne zweiten Gewinn")
	welt.erz = 100.0
	_waehle(schirm, "ProduktionArt", "Priester")
	_waehle(schirm, "Herkunft", "Kloster")
	pruefe(welt.produktion_herkunft == "Kloster" and welt.naechstes_angebot().art == SimWerte.PRIESTER,
			"Das gewonnene Kloster ist für Priester wählbar")
	welt = _welt_mit_kirchendorf()
	welt.rueckhalt = 0.02
	welt.beende_tag()
	schirm = await _neuer_schirm(welt)
	bericht = _text(schirm, "Kampfbericht")
	pruefe(bericht.contains("Kirchendorf: Siedlung gewonnen für unter 0,1 Rückhalt")
			and bericht.contains("Kloster: Siedlung gewonnen für 0,0 Rückhalt"),
			"Der Bericht unterscheidet den letzten Rest Rückhalt vom kostenlosen Gewinn")


func _teste_rettung_beim_folgesturm() -> void:
	var welt: Welt = _neue_welt()
	var linie: Front.Abschnitt = welt.front.abschnitte[1]
	linie.gesinnung = 0.5
	linie.bevoelkerung = 1000.0 / (1.0 - welt.werte.durchbruch_verschleppt)
	linie.aufmarsch = welt.werte.aufmarsch_max
	welt.front.oeffne_durchbruch(linie, true)
	var fehler: String = welt.fuehre_aus(Option.new("verteidigen", 1), Welt.Ausgang.new("erfolg"))
	fehler += welt.beende_tag()
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var bericht: String = _text(schirm, "Kampfbericht")
	pruefe(fehler.is_empty() and bericht.contains("Tag 1 · A2L1: Sturm") and bericht.contains(
			"Tag 1 · A2L1: Gesinnung · Kirchendorf, Kloster · Schutz +0,0 · 80 Menschen zusätzlich gerettet (+4,0) · 1 neuer Durchbruch (-5,0) · Tagesbilanz -0,5"),
			"Verteidigung und Folgesturm zeigen nach Laden beide Ursachen und die begrenzte Bilanz")


func _teste_herkunft_nach_endkampf() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	welt.werte.profile["mittel"].endkampf = 1.0
	welt.front.abschnitte[0].zustand = 0.01
	welt.beende_tag()
	welt.erz = 10.0
	welt.versorgung = welt.werte.einheit_kosten
	welt.waehle_produktion("reiter", "A1L2", "Gestüt")
	welt.beende_tag()
	welt.front.abschnitte[0].zustand = 0.01
	welt.beende_tag()
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ort_Gestüt")
	pruefe(welt.front.abschnitte[0].wiederhergestellt and _text(schirm, "OrtSiedlung").contains("Endgültig verloren")
			and _gewaehlt(schirm, "Herkunft") == "Gestüt · verloren" and _gewaehlt(schirm, "ProduktionArt") == "Reiter"
			and _text(schirm, "Produktion").contains("Produktion abgebrochen, weil Gestüt verloren ist.")
			and _text(schirm, "Produktion").contains("pausiert. Gestüt ist verloren.")
			and _text(schirm, "Kampfbericht").contains("Gestüt: Siedlung hinter A1L2 verloren"),
			"Nach Endkampf und Laden sind Abbruch und Pause des Reiterauftrags sichtbar")
	_waehle(schirm, "ProduktionArt", "Soldaten")
	var liste := schirm.find_child("Herkunft", true, false) as OptionButton
	var frei: bool = not liste.disabled and not liste.is_item_disabled(schirm._herkuenfte.find("Kirchendorf"))
	_waehle(schirm, "Herkunft", "Kirchendorf")
	pruefe(frei and welt.produktion_herkunft == "Kirchendorf" and _text(schirm, "Produktion").contains("Nächste Produktion: Soldaten"),
			"Nach dem Endkampf kann das gehaltene Kirchendorf weiter produzieren")


## Der Kampfbericht nennt Konter mit der Differenz der Welt und leert sich an einem ruhigen Tag.
func _teste_kampfbericht() -> void:
	var kern := SimWerte.fuer_spiel()
	kern.schalte_ab("belagerung")
	kern.schalte_ab("magie")
	kern.schalte_ab("flieger")
	var welt := Welt.new(kern, 3, "mittel", Welt.OHNE_BOT, 0)
	welt.werte.kern_durchbruch_chance = 0.0
	for trupp in welt.trupps_in("A1L1"):
		if trupp.art == SimWerte.REITER:
			welt.front.trupps.erase(trupp)
	welt.setze_mischung(0, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.2})
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(not _knopf(schirm, "WerkstattKaufen").is_visible_in_tree()
			and not (schirm.find_child("KatapultAngebot", true, false) as Label).is_visible_in_tree(),
			"Ohne Belagerung entfallen Werkstatt und Katapultangebot")
	pruefe(not _label(schirm, "MagierAngebot").is_visible_in_tree() and not _label(schirm, "PriesterAngebot").is_visible_in_tree(),
			"Ohne Magie entfallen die Angebote für Magier und Priester")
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
	pruefe(welt.bericht[0].get("bau") == "mauer" and _text(schirm, "Kampfbericht")
			== "Tag 4 · A2L1: Mauer verliert vor Reparatur %s Zustandspunkte durch Höllengolems\n" % _zahl(welt.bericht[0]["wert"])
			+ "Tag 4 · A2L1: Linie gefallen\nTag 4 · A2L1: Mauer der Stufe 2 zerstört\n"
			+ "Tag 4 · Kirchendorf: Siedlung hinter A2L1 verloren\n%s" % verschleppt
			and verschleppt.begins_with("Tag 4 · A3L1: ") and verschleppt.contains("\nTag 4 · A2L1: ") and verschleppt.ends_with("Menschen verschleppt"),
			"Ein Fall nennt die verlorene Mauer, ein schon offener Durchbruch erscheint nicht erneut, am Ende stehen die Verschleppten je Linie")

	# Am selben Tag 50 Menschen verschleppt und 20 befreit: Der Bericht nennt alle
	# Verschleppten, die Karte zeigt den neuen Bestand.
	welt = _neue_welt()
	welt.werte.kern_durchbruch_chance = 0.0
	var linie: Front.Abschnitt = welt.front.abschnitte[2]
	linie.bevoelkerung = 1000.0
	welt.front.oeffne_durchbruch(linie)
	schirm = await _neuer_schirm(welt)
	var vorher: float = welt.gefangene
	var anzeige_vorher: String = _text(schirm, "Gefangene")
	var keine: Array[Dictionary] = []
	var ausgang := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 20)
	ausgang.hoelle = welt.hoelle.kopie()
	var raum := Vector3i(7, 0, 1)
	ausgang.hoelle.raeume[raum] = Hoelle.Zustand.GERAEUMT
	ausgang.hoelle.gruppen[raum] = 20
	ausgang.gruppen[raum] = 20
	var fehler: String = welt.fuehre_aus(Option.new("energie", -1, 1), ausgang)
	fehler += welt.beende_tag()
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
	_langsame_front(welt)
	var werte: SimWerte = welt.werte
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var gewaehlt: Array[Option] = []
	schirm.einsatz_gewaehlt.connect(func(option: Option, durch_pforte: bool) -> void:
		if not durch_pforte:
			gewaehlt.append(option))
	var vorher: Array = _abdruck(welt)
	_druecke(schirm, ENERGIE)
	pruefe(gewaehlt.size() == 1 and gewaehlt[0].art == "energie" and gewaehlt[0].tiefe == 1 and _abdruck(welt) == vorher,
			"Ein gewählter Einsatz geht als Option nach außen, die Welt bleibt bis zum Ausgang unverändert")
	# Den Einsatz spielt später das Spiel. Hier meldet der Test den Ausgang.
	var energie_held: float = welt.held.energie
	welt.fuehre_aus(gewaehlt[0], Welt.Ausgang.new("erfolg", 5.0, 13.0))
	schirm.aktualisiere()
	pruefe(is_equal_approx(welt.erz, 13.0) and is_equal_approx(welt.held.energie, energie_held + 5.0)
			and _text(schirm, "Erz") == "Erz der Basis: 13,0"
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: %s · Heldenstufe: 0" % _zahl(energie_held + 5.0)
			and _text(schirm, "Kopf").contains("Tag 1 ") and _text(schirm, "Meldung").is_empty()
			and _einsaetze(schirm).is_empty()
			and _text(schirm, "HeldStatus") == "Der Einsatz dieses Tages ist vorbei, der Held steht am Thron.",
			"Nach dem Einsatz zeigt der Bildschirm im selben Tag das Erz der Basis und die Energie des Helden, ohne weiteren Einsatz")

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


func _teste_werkstatt() -> void:
	var welt: Welt = _neue_welt()
	_langsame_front(welt)
	welt.erz = welt.werte.werkstatt_erz - 2.5
	welt.versorgung = welt.werte.einheit_kosten
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var kauf: Button = _knopf(schirm, "WerkstattKaufen")
	var arten := _knopf(schirm, "ProduktionArt") as OptionButton
	var index: int = SimWerte.ARTEN.keys().find(SimWerte.KATAPULTE) + 1
	var angebot: Welt.Angebot = welt.angebot(SimWerte.KATAPULTE)
	pruefe(kauf.disabled and kauf.text.contains("10,0 Erz") and kauf.text.contains("Es fehlen 2,5 Erz")
			and arten.is_item_disabled(index) and not angebot.sperrgrund.is_empty()
			and _text(schirm, "KatapultAngebot").contains(angebot.sperrgrund)
			and _text(schirm, "KatapultAngebot").contains("40,0 Versorgung · 5,0 Erz · 3 Tage"),
			"Ohne Werkstatt sind Katapulte gesperrt, die Ansicht nennt Kosten, Fehlbetrag, Dauer und Sperrgrund")
	for fall: Array in [[10.0 / 3.0, "6,7"], [welt.werte.werkstatt_erz - 0.02, "0,1"]]:
		welt.erz = fall[0]
		schirm.aktualisiere()
		pruefe(kauf.disabled and kauf.text.ends_with("Es fehlen %s Erz" % fall[1]),
				"Der Fehlbetrag steht aufgerundet mit einer Nachkommastelle: " + kauf.text)
	welt.erz = welt.werte.werkstatt_erz
	schirm.aktualisiere()
	pruefe(not kauf.disabled, "Genau genug Erz gibt den Kauf frei")
	_druecke(schirm, "WerkstattKaufen")
	pruefe(welt.werkstatt and kauf.disabled and welt.erz == 0.0 and arten.is_item_disabled(index)
			and _text(schirm, "KatapultAngebot").contains(welt.angebot(SimWerte.KATAPULTE).sperrgrund),
			"Nach dem Kauf fehlt noch der Erzaufpreis")
	welt.erz = 100.0
	schirm.aktualisiere()
	_druecke(schirm, "WerkstattKaufen")
	pruefe(welt.erz == 100.0 and _text(schirm, "Meldung") == "Die Basis hat schon eine Werkstatt."
			and not arten.is_item_disabled(index), "Kein zweiter Kauf, Katapulte sind wählbar")
	_waehle(schirm, "ProduktionArt", "Katapulte")
	_waehle(schirm, "Herkunft", "Basis")
	_druecke(schirm, "StellungBauen")
	_druecke(schirm, "TagBeenden")
	pruefe(welt.produktion_herkunft == SimWerte.BASIS and _text(schirm, "Produktion").contains("Katapulte (Basis → A1L1)")
			and welt.erz_katapulte == angebot.erz, "In der Werkstatt entsteht ein Katapult für die aktive Linie")
	_waehle(schirm, "ProduktionArt", "Soldaten")
	for tag in 8:
		_druecke(schirm, "TagBeenden")
	var stellung: Front.Befestigung = welt.front.stellungen["A1L1"]
	pruefe(stellung.besatzung.size() == 1 and stellung.besatzung[0].art == SimWerte.KATAPULTE
			and _text(schirm, "OrtStellung").contains("Plätze 1/1"), "Das produzierte Katapult bezieht nach dem Marsch die Stellung")
	var a: Front.Abschnitt = welt.front.abschnitte[0]
	a.aufmarsch = 150.0
	var mauer: Front.Mauer = welt.front.mauern[a.ort]
	mauer.stufe = 1
	mauer.zustand = 0.02
	welt.front.besetze(a.ort)
	welt.setze_mischung(0, {"fussvolk": 0.3, "schnelle": 0.0, "fernkampf": 0.0,
			"belagerung": 0.7, "unterstuetzung": 0.0, "flieger": 0.0})
	_druecke(schirm, "TagBeenden")
	var bericht: String = _text(schirm, "Kampfbericht")
	var abzug: float = 0.0
	var schaden: float = 0.0
	for ereignis in welt.bericht:
		if ereignis["ort"] == "A1L1" and ereignis["art"] == "beschuss":
			abzug = ereignis["wert"]
		if ereignis["ort"] == "A1L1" and ereignis.get("bau") == "stellung":
			schaden = ereignis["wert"]
	var beschuss: int = bericht.find("Tag 10 · A1L1: Beschuss senkt den Aufmarsch um " + _zahl(abzug))
	pruefe(abzug > 0.0 and beschuss >= 0 and bericht.find("Tag 10 · A1L1: Sturm mit Druck") > beschuss,
			"Der tatsächliche Beschuss steht vor dem Sturm")
	pruefe(schaden > 0.0 and bericht.contains("Geschützstellung verliert vor Reparatur %s Zustandspunkte durch Höllengolems und Belagerungsdämonen" % _zahl(schaden))
			and bericht.contains("Mauer verliert vor Reparatur unter 0,1 Zustandspunkte durch Höllengolems und Belagerungsdämonen")
			and bericht.contains("Mauer der Stufe 1 zerstört"), "Jedes Gebäude nennt seinen Verlust und beide Ursachen")
	welt.setze_mischung(0, {"fussvolk": 0.0, "schnelle": 1.0, "fernkampf": 0.0,
			"belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	welt = _lade_siedlungen(welt)
	if welt != null:
		schirm = await _neuer_schirm(welt)
		pruefe(_text(schirm, "Kampfbericht") == bericht and _knopf(schirm, "WerkstattKaufen").disabled,
				"Nach Laden bleiben Bericht und Werkstatt erhalten")


func _teste_stellung() -> void:
	var welt: Welt = _welt_mit_mauer()
	welt.front.abschnitte[0].aufmarsch = 0.0
	welt.setze_mischung(0, {"fussvolk": 0.0, "schnelle": 1.0, "fernkampf": 0.0,
			"belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_text(schirm, "OrtStellung").contains("Bau Stufe 1: 10 Erz, 2 Tage"), "Baukosten und Dauer vor dem Bau")
	_druecke(schirm, "StellungBauen")
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "StellungBauen")
	pruefe(_text(schirm, "Meldung") == "Geschützstellung wird bereits gebaut."
			and _text(schirm, "OrtStellung").contains("fertig in 2 Tagen") and Spielstand._daten(welt, null) == vorher,
			"Abgelehnter Bau lässt Erz, Bau und Besatzung unverändert")
	_druecke(schirm, "TagBeenden")
	_druecke(schirm, "TagBeenden")
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.KATAPULTE)
	welt.front.stelle_auf("A1L1", 9.0, SimWerte.KATAPULTE)
	welt.front.mauern["A1L1"].zustand = 95.0
	welt.front.stellungen["A1L1"].zustand = 85.0
	welt.erz = 1.0
	_druecke(schirm, "TagBeenden")
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	var mauer: Front.Mauer = welt.front.mauern["A1L1"]
	var stellung: Front.Befestigung = welt.front.stellungen["A1L1"]
	pruefe(welt.erz == 0.0 and mauer.zustand == 100.0 and stellung.zustand == 85.0
			and _text(schirm, "OrtMauer").contains("Zustand 100,0") and _text(schirm, "OrtStellung").contains("Zustand 85,0")
			and _knopf(schirm, "Reparatur").button_pressed, "Ein Erz repariert zuerst die Mauer, die Stellung bleibt nach Laden beschädigt")
	vorher = Spielstand._daten(welt, null).duplicate(true)
	for art: String in [SimWerte.REITER, SimWerte.SOLDATEN]:
		_druecke(schirm, "Platz0")
		_druecke(schirm, "StellungPlatz0")
		_druecke(schirm, _ohne_platz_knopf(welt, art))
		pruefe(_text(schirm, "Meldung") == "Auf die Geschützstellung dürfen nur anwesende Katapulte."
				and Spielstand._daten(welt, null) == vorher, "Unveränderte Plätze und Meldung bei " + art)
	var tausch: Trupp
	for trupp in _ohne_platz(welt):
		if trupp.art == SimWerte.KATAPULTE:
			tausch = trupp
	_druecke(schirm, "StellungPlatz0")
	_druecke(schirm, _ohne_platz_knopf(welt, SimWerte.KATAPULTE))
	_druecke(schirm, "Platz0")
	_druecke(schirm, _ohne_platz_knopf(welt, SimWerte.SOLDATEN))
	_druecke(schirm, "Reparatur")
	_druecke(schirm, "HaltungReserve")
	pruefe(stellung.besatzung == [tausch] and mauer.besatzung[0].art == SimWerte.SOLDATEN
			and not mauer.reparatur and mauer.haltung == SimWerte.RESERVE, "Beide Plätze, Reparatur und Haltung sind nach Laden bedienbar")
	welt.erz = 50.0
	_druecke(schirm, "StellungBauen")
	_druecke(schirm, "MauerBauen")
	_druecke(schirm, "TagBeenden")
	_druecke(schirm, "TagBeenden")
	pruefe(stellung.stufe == 2 and mauer.stufe == 2 and stellung.zustand == 85.0
			and _text(schirm, "OrtStellung").contains("Plätze 2/2"), "Beide Ausbauten laufen bei abgeschalteter Reparatur am selben Ort")
	await _teste_volle_tafel_im_bild()
	await _teste_beschwoerer_tafel_im_bild()


## Im Kopfmodus ist das Fenster höher als die Spielgröße. Hier gilt das Fenster des Spiels.
func _teste_volle_tafel_im_bild() -> void:
	var fenster: Vector2i = root.size
	root.size = Vector2i(root.content_scale_size)
	var welt: Welt = _welt_mit_mauer()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	welt.setze_mischung(0, {"fussvolk": 0.1, "schnelle": 0.0, "fernkampf": 0.0,
			"belagerung": 0.7, "unterstuetzung": 0.1, "flieger": 0.1})
	welt.setze_haltung("A1L1", SimWerte.RESERVE)
	welt.front.oeffne_durchbruch(abschnitt, true)
	abschnitt.sturm_tage = 3
	abschnitt.sturm_druck = 120.0
	welt.front.befreie_offizier().ankommen("A1L1")
	welt.front.stellungen["A1L1"].stufe = 1
	welt.front.stellungen["A1L1"].zustand = 90.0
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.KATAPULTE)
	welt.front.tuerme["A1L1"].stufe = 2
	welt.front.tuerme["A1L1"].zustand = 100.0
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.GREIFENREITER)
	welt.front.stelle_auf(abschnitt.aufmarschraum, 12.0, SimWerte.GREIFENREITER)
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.MAGIER)
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.PRIESTER)
	abschnitt.truppen_kirche = 100.0
	welt.front.besetze("A1L1")
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "StellungBauen")
	_druecke(schirm, "StellungBauen")
	await process_frame
	await process_frame
	var bild := Rect2(Vector2.ZERO, Vector2(root.content_scale_size))
	pruefe(_text(schirm, "Meldung") == "Geschützstellung wird bereits gebaut."
			and _text(schirm, "OrtHeer").contains("Sturm") and _text(schirm, "OrtHeer").contains("Durchbruch")
			and _text(schirm, "OrtOffizier").begins_with("Offizier 1 führt")
			and _ort_passt(_knopf(schirm, "Ort_A1L1")) and _ort_passt(_knopf(schirm, "Ort_Aufmarsch1"))
			and bild.encloses(schirm.get_global_rect()),
			"Mit Sturm, Durchbruch, Offizier und drei Gebäuden passt der Schirm in die Spielgröße")
	for knoten: String in ["Kopf", "Meldung", "Ansicht", "OrtHeer", "OrtOffizier", "OrtMauer", "OrtStellung",
			"MauerBauen", "StellungBauen", "OrtTurm", "TurmBauen", "Reparatur", "HaltungReserve", "Legende", "TagBeenden"]:
		var feld := schirm.find_child(knoten, true, false) as Control
		pruefe(feld.is_visible_in_tree() and bild.encloses(feld.get_global_rect()), "%s steht vollständig im Bild" % knoten)
	root.size = fenster


## Der Hinweis auf Beschwörung und Gegenmittel verlängert die Zeile zum Heer. Auch dann
## passt die volle Ortstafel mit allen Angaben ins Fenster des Spiels.
func _teste_beschwoerer_tafel_im_bild() -> void:
	var fenster: Vector2i = root.size
	root.size = Vector2i(root.content_scale_size)
	var welt: Welt = _welt_mit_mauer()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	welt.setze_mischung(0, {"fussvolk": 0.3, "schnelle": 0.0, "fernkampf": 0.0,
			"belagerung": 0.0, "unterstuetzung": 0.7, "flieger": 0.0})
	# Die Reiter stehen in Reserve, also droht die Beschwörung.
	welt.setze_haltung("A1L1", SimWerte.RESERVE)
	welt.front.oeffne_durchbruch(abschnitt, true)
	abschnitt.sturm_tage = 3
	abschnitt.sturm_druck = 120.0
	welt.front.befreie_offizier().ankommen("A1L1")
	for bau: Front.Befestigung in [welt.front.stellungen["A1L1"], welt.front.tuerme["A1L1"]]:
		bau.stufe = 1
		bau.zustand = 90.0
	for art: String in [SimWerte.KATAPULTE, SimWerte.MAGIER, SimWerte.PRIESTER]:
		welt.front.stelle_auf("A1L1", 12.0, art)
	welt.front.besetze("A1L1")
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	await process_frame
	await process_frame
	var bild := Rect2(Vector2.ZERO, Vector2(root.content_scale_size))
	var heer: String = _text(schirm, "OrtHeer")
	pruefe(heer.contains("Beschwörung droht · Reiter ins Feld stellen") and heer.contains("Sturm") and heer.contains("Durchbruch")
			and _text(schirm, "OrtOffizier").begins_with("Offizier 1 führt") and bild.encloses(schirm.get_global_rect()),
			"Mit Beschwörern, Sturm, Durchbruch, Offizier und drei Gebäuden passt der Schirm in die Spielgröße")
	for knoten: String in ["OrtHeer", "OrtOffizier", "OrtMauer", "OrtStellung", "OrtTurm", "HaltungReserve", "Legende", "TagBeenden"]:
		var feld := schirm.find_child(knoten, true, false) as Control
		pruefe(feld.is_visible_in_tree() and bild.encloses(feld.get_global_rect()),
				"%s steht auch mit Beschwörern vollständig im Bild" % knoten)
	root.size = fenster


func _teste_katapultabbruch() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.profile["mittel"].endkampf = 1.0
	welt.erz = 50.0
	welt.versorgung = welt.werte.einheit_kosten
	welt.kaufe_werkstatt()
	welt.waehle_produktion(SimWerte.KATAPULTE)
	welt.beende_tag()
	var a: Front.Abschnitt = welt.front.abschnitte[0]
	welt._linien_fallen([a])
	welt.beende_tag()
	welt._linien_fallen([a])
	welt = _lade_siedlungen(welt)
	if welt != null:
		var schirm: StrategieTeil = await _neuer_schirm(welt)
		pruefe(_knopf(schirm, "WerkstattKaufen").disabled and not welt.werkstatt
				and _text(schirm, "Produktion").contains("Katapultauftrag abgebrochen, weil mit der Stadt die Werkstatt verloren ist."),
				"Nach Stadtverlust und Laden erklärt die Produktion den abgebrochenen Katapultauftrag")


func _teste_magieproduktion() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	welt.front.abschnitte[2].gesinnung = 50.0
	welt.erz = 20.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var arten := _knopf(schirm, "ProduktionArt") as OptionButton
	var herkunft := _knopf(schirm, "Herkunft") as OptionButton
	for art: String in [SimWerte.MAGIER, SimWerte.PRIESTER]:
		var name_art: String = StrategieTeil.ARTEN_NAMEN[art]
		var index: int = SimWerte.ARTEN.keys().find(art) + 1
		var grund: String = welt.angebot(art).sperrgrund
		pruefe(arten.is_item_disabled(index) and grund.contains(SimWerte.SPEZIALORTE[art])
				and _label(schirm, name_art + "Angebot").is_visible_in_tree()
				and _text(schirm, name_art + "Angebot").contains(grund)
				and _abgelehnt(schirm, _waehle.bind(schirm, "ProduktionArt", name_art))
				and _text(schirm, "Meldung") == grund and _gewaehlt(schirm, "ProduktionArt") == StrategieTeil.REIHUM,
				"Vor dem Gewinn bleibt %s gesperrt, auch eine erzwungene Wahl meldet den Grund" % name_art)
	welt.erz = 0.0
	_druecke(schirm, "TagBeenden")
	for art: String in [SimWerte.MAGIER, SimWerte.PRIESTER]:
		var angebot: Welt.Angebot = welt.angebot(art)
		pruefe(angebot.erz_fehlt and arten.is_item_disabled(SimWerte.ARTEN.keys().find(art) + 1)
				and _text(schirm, StrategieTeil.ARTEN_NAMEN[art] + "Angebot").contains(angebot.sperrgrund),
				"Nach dem Gewinn fehlt noch der Erzaufpreis für " + art)
	welt.erz = welt.werte.priester_erz
	schirm.aktualisiere()
	var orte: Dictionary[String, Array] = {"Soldaten": ["Dorf", "Stadt", "Kirchendorf"],
			"Bogenschützen": ["Dorf", "Stadt", "Kirchendorf"], "Reiter": ["Gestüt"],
			"Magier": ["Magierschule"], "Priester": ["Kloster"]}
	for art in orte:
		_waehle(schirm, "ProduktionArt", art)
		var frei: Array[String] = []
		for i in range(1, herkunft.item_count):
			if not herkunft.is_item_disabled(i):
				frei.append(herkunft.get_item_text(i))
		pruefe(not arten.is_item_disabled(arten.selected) and _gewaehlt(schirm, "ProduktionArt") == art
				and frei == orte[art], "Nur die passenden Herkünfte für %s sind wählbar" % art)
	_waehle(schirm, "Herkunft", "Kloster")
	_waehle(schirm, "Sammelpunkt", "A2L1")
	var trupp: Trupp = welt.front.stelle_auf("A2L1", 10.75, SimWerte.SOLDATEN)
	welt.versorgung = welt.werte.einheit_kosten
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Produktion").contains("Priester (Kloster → A2L1)") and welt.erz == 0.0
			and welt.erz_priester == welt.werte.priester_erz, "Der Priesterauftrag startet im Kloster zum gewählten Sammelpunkt")
	for tag in welt.werte.produktion_tage - 1:
		_druecke(schirm, "TagBeenden")
	var priester: Trupp = welt.front.trupps[-1]
	pruefe(priester.art == SimWerte.PRIESTER and priester.zielort() == "A2L1" and priester.unterwegs()
			and schirm.find_child("Unterwegs_Kloster_A2L2_priester", true, false) != null, "Die Priestermarke zieht vom Kloster los")
	_druecke(schirm, "Ort_A2L1")
	for tag in priester.resttage(welt.werte):
		_druecke(schirm, "TagBeenden")
	pruefe(priester.steht_in("A2L1") and trupp.staerke == 11.75 and _knopf(schirm, "OhnePlatz1").text == "11,75"
			and _text(schirm, "Kampfbericht").contains("Tag 6 · A2L1: Priester stellen 1,0 Stärke wieder her"),
			"Ab Ankunft stimmen tatsächliche Heilung und Einzelstärke am Ort")
	welt.tag_vergeht()
	welt = _lade_siedlungen(welt)
	if welt != null:
		schirm = await _neuer_schirm(welt)
		_druecke(schirm, "Ort_A2L1")
		var bericht: String = _text(schirm, "Kampfbericht")
		pruefe(bericht.contains("Tag 6 · A2L1: Priester stellen 1,0 Stärke wieder her")
				and bericht.contains("Tag 7 · A2L1: Priester stellen 0,25 Stärke wieder her")
				and welt.front.geheilt == 1.25 and _knopf(schirm, "OhnePlatz1").text == "12,0",
				"Nach Laden zeigt jeder Tag seine Heilung bis zur vollen Stärke")


func _teste_heilung_der_wartenden() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	welt.front.stelle_auf("Dorf", 11.6, SimWerte.SOLDATEN)
	welt.front.stelle_auf("Basis", 7.5, SimWerte.MAGIER)
	for ort: String in ["Dorf", "Basis"]:
		welt.front.stelle_auf(ort, 12.0, SimWerte.PRIESTER)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ort_Basis")
	_druecke(schirm, "TagBeenden")
	pruefe(_label(schirm, "OrtStaerken").is_visible_in_tree() and _text(schirm, "OrtStaerken").contains("Magier 8,5")
			and _text(schirm, "Kampfbericht").contains("Tag 1 · Basis: Priester stellen 1,0 Stärke wieder her"),
			"Wartende Magier zeigen die neue Stärke an der Basis")
	_druecke(schirm, "Ort_Dorf")
	pruefe(_label(schirm, "OrtStaerken").is_visible_in_tree() and _text(schirm, "OrtStaerken").contains("Soldaten 12,0")
			and _text(schirm, "Kampfbericht").contains("Tag 1 · Dorf: Priester stellen 0,4 Stärke wieder her"),
			"Die Ortstafel des Dorfs zeigt die Heilung am selben Tag getrennt von der Basis")


func _teste_klosterverlust() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	welt.werte.profile["mittel"].endkampf = 1.0
	welt.beende_tag()
	welt.erz = welt.werte.priester_erz
	welt.versorgung = welt.werte.einheit_kosten
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_waehle(schirm, "ProduktionArt", "Priester")
	_waehle(schirm, "Herkunft", "Kloster")
	_druecke(schirm, "TagBeenden")
	for i in 2:
		welt.front.abschnitte[1].zustand = 0.01
		_druecke(schirm, "TagBeenden")
	welt = _lade_siedlungen(welt)
	if welt != null:
		schirm = await _neuer_schirm(welt)
		pruefe(welt.abbrueche == ["Kloster"] and welt.priester_fertig == 0 and welt.erz == 0.0
				and _text(schirm, "Produktion").contains("Wahl: Priester")
				and _text(schirm, "Produktion").contains("Produktion abgebrochen, weil Kloster verloren ist.")
				and _text(schirm, "Kampfbericht").contains("Tag 4 · Kloster: Siedlung hinter A2L2 verloren"),
				"Nach Laden erklärt der Klosterverlust den Abbruch des Priesterauftrags ohne Erstattung")


func _teste_magier_rueckzug() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	welt.werte.profile["mittel"].endkampf = 1.0
	var linie: Front.Abschnitt = welt.front.abschnitte[2]
	linie.gesinnung = 50.0
	welt.beende_tag()
	welt.erz = welt.werte.magier_erz
	welt.versorgung = welt.werte.einheit_kosten
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_waehle(schirm, "ProduktionArt", "Magier")
	_waehle(schirm, "Sammelpunkt", "A3L1")
	_druecke(schirm, "Ort_A3L1")
	for tag in welt.werte.produktion_tage + 1:
		_druecke(schirm, "TagBeenden")
	pruefe(welt.magier_fertig == 1 and _knopf(schirm, "Trupp_A3L1_magier") != null
			and _knopf(schirm, "OhnePlatz0").text == "12,0", "Die gewonnene Schule liefert Magier an die Linie")
	linie.zustand = 0.01
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Kampfbericht").contains("Tag 6 · A3L1: Magier verlieren beim Rückzug 6,0 Stärke")
			and _text(schirm, "OrtTitel").begins_with("A3L2") and _knopf(schirm, "OhnePlatz0").text == "6,0",
			"Der Bericht nennt den halben Verlust am alten Ort, die Tafel die verbliebene Stärke am neuen")
	linie.zustand = 0.01
	_druecke(schirm, "TagBeenden")
	pruefe(linie.wiederhergestellt and not _text(schirm, "Kampfbericht").contains("Rückzug")
			and _knopf(schirm, "OhnePlatz0").text == "6,0", "Ein gewonnener Endkampf meldet keinen Rückzugsverlust")


func _teste_beschwoerung() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	for i in 3:
		var anteil: float = 0.2 if i == 2 else 0.8
		welt.setze_mischung(i, {"fussvolk": 1.0 - anteil, "schnelle": 0.0, "fernkampf": 0.0,
				"belagerung": 0.0, "unterstuetzung": anteil, "flieger": 0.0})
	var mauer: Front.Mauer = welt.front.mauern["A1L1"]
	mauer.stufe = 1
	mauer.zustand = 100.0
	welt.front.besetze("A1L1")
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ort_A3L1")
	pruefe(not _text(schirm, "OrtHeer").contains("Beschwör")
			and _knopf(schirm, "Ort_Aufmarsch3").find_child("Marke_unterstuetzung", true, false) == null,
			"Verborgene Beschwörer verraten sich weder durch Marke noch Gegenmittel")
	_druecke(schirm, "TagBeenden")
	var grob: String = _text(schirm, "Kampfbericht")
	pruefe(grob.contains("Tag 1 · A1L1: Reiter im Feld haben die Beschwörung unterbunden")
			and "Tag 1 · A2L1: Beschwörer rufen Imps herbei" in grob.split("\n") and grob.count("Beschwör") == 2,
			"Grob erscheinen nur sichtbare Rufe und ihre Unterbindung, ohne Stärke")
	_druecke(schirm, "Ort_A1L1")
	pruefe(_text(schirm, "OrtHeer").contains("Beschwörung unterbunden") and _text(schirm, "OrtHeer").contains("Reiter im Feld"),
			"An der aktiven Linie zeigt die Sicht das wirksame Gegenmittel")
	pruefe(_gegenmittel_auf_karte(schirm, 1) == "Reiter im Feld aktiv", "Auch die Karte nennt das wirksame Gegenmittel")
	_druecke(schirm, "HaltungReserve")
	welt.front.stelle_auf("Aufmarsch3", 12.0, SimWerte.GREIFENREITER)
	welt.front.oeffne_durchbruch(welt.front.abschnitte[2])
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	pruefe(_text(schirm, "OrtHeer").contains("Beschwörung droht") and _text(schirm, "OrtHeer").contains("Reiter ins Feld stellen")
			and _text(schirm, "Kampfbericht") == grob, "Reiter in Reserve ändern die aktuelle Gefahr, die frühere Unterbindung bleibt")
	pruefe(_gegenmittel_auf_karte(schirm, 1) == "Reiter ins Feld stellen", "Nach Laden nennt die Karte das fehlende Gegenmittel")
	_druecke(schirm, "Ort_A3L1")
	await process_frame
	await process_frame
	var heer: Button = _knopf(schirm, "Ort_Aufmarsch3")
	pruefe(heer.find_child("Marke_unterstuetzung", true, false) != null and _text(schirm, "OrtHeer").contains("Reiter ins Feld stellen")
			and _gegenmittel_auf_karte(schirm, 3) == "Beschwörer · Reiter ins Feld stellen",
			"Aufklärung zeigt auch nicht führende Beschwörer und das Gegenmittel")
	pruefe(_ort_passt(heer), "Auch die zusätzliche Marke passt bei offenem Durchbruch ins Feld")
	var kundschafter: Trupp = welt.front.trupps[-1]
	pruefe(welt.ziehe([kundschafter], "Aufmarsch2").is_empty(), "Der Aufklärer wechselt den Abschnitt")
	welt.tag_vergeht()
	schirm.aktualisiere()
	var bericht: String = _text(schirm, "Kampfbericht")
	var staerke: float = 0.0
	for ereignis in welt.bericht:
		if ereignis["tag"] == 2 and ereignis["ort"] == "A2L1" and ereignis["art"] == "beschwoerung":
			staerke = ereignis["wert"]
	pruefe(staerke > 0.0 and bericht.begins_with(grob + "\n") and bericht.contains(
			"Tag 2 · A2L1: Beschwörer rufen Imps herbei · Stärke " + StrategieTeil.staerke_text(staerke))
			and "Tag 2 · A1L1: Beschwörer rufen Imps herbei" in bericht.split("\n"),
			"Nur der genau beobachtete Ruf am zweiten Tag nennt die tatsächliche Stärke")
	pruefe(welt.ziehe([kundschafter], "Basis").is_empty(), "Der Aufklärer zieht ab")
	welt = _lade_siedlungen(welt)
	if welt != null:
		schirm = await _neuer_schirm(welt)
		pruefe(not welt.front.sicht(welt.front.abschnitte[1]).heer_genau and _text(schirm, "Kampfbericht") == bericht,
				"Abzug und Laden lassen den Bericht beider Tage unverändert")


func _teste_turm() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	var ort: String = "A1L1"
	welt.front.trupps.clear()
	welt.front.stelle_auf(ort, 10.0, "bogenschuetzen")
	welt.front.stelle_auf(ort, 11.0, SimWerte.MAGIER)
	welt.front.stelle_auf(ort, 12.0, SimWerte.SOLDATEN)
	welt.front.mauern[ort].stufe = 1
	welt.front.mauern[ort].zustand = 100.0
	welt.front.besetze(ort)
	welt.erz = 0.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "TurmBauen")
	pruefe(_text(schirm, "OrtTurm").contains("Bau Stufe 1: 10 Erz, 2 Tage")
			and _text(schirm, "Meldung") == welt.baue_turm(ort) and _text(schirm, "Meldung").contains("10 Erz")
			and Spielstand._daten(welt, null) == vorher, "Ohne Erz zeigt die Tafel Kosten, Dauer und Ablehnung der Welt")
	welt.erz = 50.0
	_druecke(schirm, "TurmBauen")
	vorher = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "TurmBauen")
	pruefe(_text(schirm, "Meldung") == "Turm wird bereits gebaut." and _text(schirm, "OrtTurm").contains("fertig in 2 Tagen")
			and welt.erz == 40.0 and Spielstand._daten(welt, null) == vorher, "Doppelter Turmbau kostet kein weiteres Erz")
	for tag in SimWerte.MAUER_TAGE:
		_druecke(schirm, "TagBeenden")
	pruefe(_knopf(schirm, "TurmPlatz0").text == "Frei" and _text(schirm, "OrtTurm").contains("Zustand 100,0 · Plätze 0/1")
			and _text(schirm, "OrtTurm").contains("Bau Stufe 2: 15 Erz, 2 Tage"), "Freier Turmplatz und Kosten des Ausbaus")
	vorher = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "TurmPlatz0")
	_druecke(schirm, _ohne_platz_knopf(welt, SimWerte.SOLDATEN))
	pruefe(_text(schirm, "Meldung") == "Auf den Turm dürfen nur anwesende Fernkämpfer und Greifenreiter."
			and Spielstand._daten(welt, null) == vorher, "Soldaten auf dem Turm ändern weder Bau noch Plätze noch Erz")
	_druecke(schirm, "TurmPlatz0")
	_druecke(schirm, "Platz0")
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	pruefe(_knopf(schirm, "TurmPlatz0").tooltip_text.contains("Bogenschützen")
			and _knopf(schirm, "Platz0").tooltip_text.contains("Magier") and _knopf(schirm, "Platz1").tooltip_text.contains("Soldaten")
			and _text(schirm, "OrtTurm").contains("Plätze 1/1"), "Wechsel zum freien Turmplatz und nachbesetzte Mauer nach Laden")
	vorher = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Platz1")
	_druecke(schirm, "TurmPlatz0")
	pruefe(_text(schirm, "Meldung") == "Der andere Trupp darf den bisherigen Platz nicht beziehen."
			and Spielstand._daten(welt, null) == vorher, "Unzulässiger Gegentausch lässt beide Belegungen unverändert")
	_druecke(schirm, "Platz0")
	_druecke(schirm, "TurmPlatz0")
	_druecke(schirm, "TurmBauen")
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	var turm: Front.Turm = welt.front.tuerme[ort]
	pruefe(turm.besatzung == [welt.front.trupps[1]] and welt.front.mauern[ort].besatzung == [welt.front.trupps[0], welt.front.trupps[2]]
			and _knopf(schirm, "TurmPlatz0").tooltip_text.contains("Magier") and _knopf(schirm, "Platz0").tooltip_text.contains("Bogenschützen")
			and turm.bautage == 2, "Nach Tausch und Laden gehört jeder Trupp genau einem Platz, der Ausbau läuft")
	for tag in SimWerte.MAUER_TAGE:
		_druecke(schirm, "TagBeenden")
	pruefe(turm.stufe == 2 and _text(schirm, "OrtTurm").contains("Turm Stufe 2") and _knopf(schirm, "TurmPlatz1").text == "Frei",
			"Der Ausbau erhält die Besatzung und bringt einen weiteren Platz")
	welt.front.stelle_auf(ort, 12.0, SimWerte.GREIFENREITER)
	var abloesung: Trupp = welt.front.stelle_auf(ort, 9.0, SimWerte.GREIFENREITER)
	schirm.aktualisiere()
	_druecke(schirm, "TurmPlatz1")
	_druecke(schirm, _ohne_platz_knopf(welt, SimWerte.GREIFENREITER))
	pruefe(turm.besatzung[1] == abloesung and _knopf(schirm, "TurmPlatz1").text == "9,0"
			and _text(schirm, "Meldung").is_empty(), "Ein Greifenreiter ohne Platz löst die Besatzung auf dem Turm ab")
	welt.werte.verschleiss_truppen = 0.15
	turm.zustand = 1.0
	welt.setze_mischung(0, {"fussvolk": 0.3, "schnelle": 0.0, "fernkampf": 0.0,
			"belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.7})
	_druecke(schirm, "TagBeenden")
	var bericht: String = _text(schirm, "Kampfbericht")
	pruefe(bericht.contains("Turm der Stufe 2 zerstört") and _knopf(schirm, "TurmPlatz0") == null
			and welt.front.flugschaden > 0.0 and bericht.contains("Flugdämonen kosten zusätzlich %s Stärke" % StrategieTeil.staerke_text(welt.front.flugschaden)),
			"Der Bericht nennt den zerstörten Turm und den sichtbaren Zusatzverlust durch Flugdämonen")
	welt = _lade_siedlungen(welt)
	if welt != null:
		schirm = await _neuer_schirm(welt)
		pruefe(_text(schirm, "Kampfbericht") == bericht, "Turmverlust und Flugschaden bleiben im geladenen Bericht")


func _teste_greifenreiter() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	var art: String = SimWerte.GREIFENREITER
	var index: int = SimWerte.ARTEN.keys().find(art) + 1
	welt.front.abschnitte[2].gesinnung = 50.0
	welt.erz = welt.werte.erzkosten(art)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var liste := _knopf(schirm, "ProduktionArt") as OptionButton
	var grund: String = welt.angebot(art).sperrgrund
	pruefe(liste.is_item_disabled(index) and grund.contains("Greifenhorst") and _text(schirm, "GreifenreiterAngebot").contains(grund)
			and _abgelehnt(schirm, _waehle.bind(schirm, "ProduktionArt", "Greifenreiter")) and _text(schirm, "Meldung") == grund,
			"Ohne gewonnenen Horst sind Greifenreiter mit dem Grund der Welt gesperrt")
	_druecke(schirm, "TagBeenden")
	_waehle(schirm, "ProduktionArt", "Greifenreiter")
	_waehle(schirm, "Herkunft", "Greifenhorst")
	pruefe(not liste.is_item_disabled(index) and _gewaehlt(schirm, "Sammelpunkt") == SimWerte.GREIFENHORST
			and _text(schirm, "GreifenreiterAngebot").contains("40,0 Versorgung · 5,0 Erz · 3 Tage"),
			"Der gewonnene Horst bietet Greifenreiter mit Kosten, Dauer und Warteort an")
	welt.versorgung = welt.werte.einheit_kosten
	_druecke(schirm, "TagBeenden")
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	pruefe(_text(schirm, "Produktion").contains("Greifenreiter (Greifenhorst → Greifenhorst)") and welt.erz == 0.0
			and _text(schirm, "GreifenreiterAngebot").contains(welt.angebot(art).sperrgrund),
			"Auftrag und fehlender Erzaufpreis der Wiederholung nach Laden")
	for tag in welt.werte.produktion_tage - 1:
		_druecke(schirm, "TagBeenden")
	pruefe(welt.greifenreiter_fertig == 1 and _knopf(schirm, "Trupp_Greifenhorst_greifenreiter") != null,
			"Ohne festen Sammelpunkt wartet der fertige Greifenreiter am Horst")


func _teste_gemeinsamen_zug() -> void:
	var welt: Welt = _neue_welt()
	welt._linien_fallen([welt.front.abschnitte[1]])
	welt.front.trupps.resize(1)
	var soldat: Trupp = welt.front.trupps[0]
	var greif: Trupp = welt.front.stelle_auf("A1L1", 12.0, SimWerte.GREIFENREITER)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ort_Portal2")
	pruefe(_text(schirm, "Meldung") == "Das Ziel Portal2 ist unbekannt oder gesperrt." and Spielstand._daten(welt, null) == vorher,
			"Ein gemeinsamer Zug zum Portal bleibt für alle gesperrt")
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ort_A3L1")
	var weg: Array[String] = welt.front.route_fuer(soldat, "A3L1")
	var flug: Array[String] = welt.front.route_fuer(greif, "A3L1")
	var vorschau: String = _text(schirm, "Vorschau")
	pruefe(weg.size() > 1 and schirm._karte._vorschau == ["A1L1"] + weg and schirm._karte._flug == ["A1L1"] + flug
			and vorschau.contains("A1L1 → " + " → ".join(weg)) and vorschau.contains("Flug · A1L1 → A3L1 · 4,0 Wegtage")
			and vorschau.contains("Ankunft Tag %d" % soldat.reisetage(welt.werte, weg))
			and vorschau.contains("Ankunft Tag %d" % greif.reisetage(welt.werte, flug)) and Spielstand._daten(welt, null) == vorher,
			"Die Karte zeigt gleichzeitig den Umweg am Boden und die Luftlinie mit beiden Ankunftstagen")
	_druecke(schirm, "Ziehen")
	pruefe(greif.weg == flug and soldat.weg == weg and _knopf(schirm, "Marsch0").text.ends_with("Ankunft Tag 6")
			and _knopf(schirm, "Marsch1").text.ends_with("Ankunft Tag 2") and _knopf(schirm, "Marsch1").text.contains("4,0 Wegtage"),
			"Beim gemeinsamen Zug behalten beide Trupps ihren Weg und Ankunftstag")
	_druecke(schirm, "TagBeenden")
	_druecke(schirm, "TagBeenden")
	pruefe(greif.steht_in("A3L1") and soldat.unterwegs() and _knopf(schirm, "Trupp_A3L1_greifenreiter") != null,
			"Der Greifenreiter ist vor dem Soldaten da")


## Flugstrecke über den Feldern, eigene Marken für Flug und Boden, Rückflug zum Portal.
func _teste_flugmarken() -> void:
	var welt: Welt = _neue_welt()
	welt.front.trupps.clear()
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.GREIFENREITER)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ort_Portal1")
	var karte: Frontkarte = schirm._karte
	var strecken := karte.find_child("Flugstrecken", false, false) as Node2D
	var oben: bool = strecken != null
	for feld: Button in karte.find_children("Ort_*", "Button", false, false):
		oben = oben and strecken.get_index() > feld.get_index()
	pruefe(oben and karte._flug == ["A1L1", "Portal1"], "Die Flugstrecke liegt über den Ortsfeldern und lässt Klicks durch")
	welt = _neue_welt()
	welt.front.trupps.clear()
	var greif: Trupp = welt.front.stelle_auf("A1L1", 12.0, SimWerte.GREIFENREITER)
	var soldat: Trupp = welt.front.stelle_auf("A1L1", 12.0, SimWerte.SOLDATEN)
	pruefe(welt.ziehe([greif, soldat], "A1L2").is_empty(), "Gemeinsamer Zug zum Nachbarort")
	schirm = await _neuer_schirm(welt)
	karte = schirm._karte
	pruefe(karte.find_children("*", "Polygon2D", false, false).size() == 1
			and karte.find_child("Unterwegs_A1L1_A1L2_soldaten", false, false) != null
			and karte.find_child("Unterwegs_A1L1_A1L2_greifenreiter", false, false) != null,
			"Flug und Bodenmarsch auf demselben Teilstück: Die Bodenmarke behält ihren Pfeil")
	welt = _neue_welt()
	greif = welt.front.stelle_auf("Portal1", 12.0, SimWerte.GREIFENREITER)
	pruefe(welt.ziehe([greif], "A3L1").is_empty() and greif.resttage(welt.werte) == 2, "Zweitägiger Flug vom Portalort zur Linie")
	welt.front.abschnitte[2].zustand = 0.1
	welt.beende_tag()
	pruefe(greif.flugziel_verloren == "A3L1" and greif.zielort() == "Portal1", "Nach dem Fall des Ziels fliegt er zum Portalort zurück")
	for geladen: bool in [false, true]:
		if geladen:
			welt = _lade_siedlungen(welt)
			if welt == null:
				return
		schirm = await _neuer_schirm(welt)
		var marke := schirm._karte.find_child("Rueckweg_Portal1_greifenreiter", false, false) as TextureButton
		var flieger: Trupp = welt.front.trupps.filter(func(t: Trupp) -> bool: return t.art == SimWerte.GREIFENREITER)[0]
		var rest: int = flieger.resttage(welt.werte)
		pruefe(marke != null and Rect2(Vector2.ZERO, schirm._karte.size).encloses(marke.get_rect())
				and _knopf(schirm, "Ort_Portal1").get_global_rect().encloses(marke.get_global_rect())
				and marke.tooltip_text == "Greifenreiter · Rückweg → Portal1 · noch %s · Ankunft Tag %d" % [
				"1 Tag" if rest == 1 else "%d Tage" % rest, welt.tag + rest],
				"Der Rückflug zum Portalort steht im Portalfeld auf der Karte" + (" nach Laden" if geladen else ""))


func _teste_aufklaerung() -> void:
	var welt: Welt = _welt_mit_kirchendorf()
	for tag in 3:
		welt.beende_tag()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	abschnitt.portale = 0
	abschnitt.aufmarsch = 13.25
	welt.setze_mischung(0, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.05, "belagerung": 0.04,
			"unterstuetzung": 0.01, "flieger": 0.1})
	var greif: Trupp = welt.front.stelle_auf(SimWerte.BASIS, 12.0, SimWerte.GREIFENREITER)
	var index: int = welt.front.trupps.find(greif)
	welt.front.stelle_auf(SimWerte.BASIS, 12.0, SimWerte.GREIFENREITER)
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.GREIFENREITER)
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	for a in welt.front.abschnitte:
		pruefe(_knopf(schirm, "Ort_" + a.aufmarschraum) != null and _text(schirm, "Sicht_" + a.portalort) == "Portalort %d" % (a.nummer + 1),
				"Beide Ziele ohne Portalzahl in Abschnitt %d" % (a.nummer + 1))
	_druecke(schirm, "Ort_Basis")
	_druecke(schirm, "Ort_Portal1")
	var tage: int = greif.reisetage(welt.werte, welt.front.route_fuer(greif, abschnitt.portalort))
	var strecke: String = StrategieTeil.staerke_text(greif.flugstrecke(abschnitt.portalort)) + " Wegtage"
	var ankunft: String = "Ankunft Tag %d" % (welt.tag + tage)
	var vorschau: String = _text(schirm, "Vorschau")
	pruefe(tage == 2 and vorschau.contains("Flug · Basis → Portal1 · " + strecke) and vorschau.ends_with(ankunft)
			and not _label(schirm, "Aufklaerung").visible and _text(schirm, "Sicht_Portal1") == "Portalort 1",
			"Auch null Portale erlauben das Ziel und verraten vor dem Flug keine Zahl")
	abschnitt.portale = 2
	schirm.aktualisiere()
	_druecke(schirm, "Ort_Basis")
	_druecke(schirm, "Ort_Portal1")
	pruefe(_text(schirm, "Vorschau") == vorschau and _text(schirm, "Sicht_Portal1") == "Portalort 1",
			"Gleiche Zielwahl und Vorschau bei zwei offenen Portalen")
	_druecke(schirm, "Ziehen")
	_druecke(schirm, "Trupp_A1L1_greifenreiter")
	_druecke(schirm, "Ort_Aufmarsch1")
	_druecke(schirm, "Ziehen")
	pruefe(_lage(schirm, 0).contains("etwa 10") and schirm._karte.find_child("Marke_flieger", true, false) == null
			and not _label(schirm, "Aufklaerung").visible, "Vor Ankunft bleiben die Mischung und nicht führende Flugdämonen verborgen")
	_druecke(schirm, "TagBeenden")
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	abschnitt = welt.front.abschnitte[0]
	var marsch: Button = _knopf(schirm, "Marsch%d" % index)
	var marke := schirm._karte.find_child("Unterwegs_Basis_Portal1_greifenreiter", true, false) as TextureButton
	pruefe(marsch.text.contains("Basis → Portal1 · " + strecke) and marsch.text.ends_with("noch 1 Tag · " + ankunft)
			and marke.texture_normal == marsch.icon and marke.tooltip_text.contains(ankunft)
			and _text(schirm, "Sicht_Portal1") == "Portalort 1" and not _text(schirm, "Aufklaerung").contains("Portal"),
			"Geladener Flug mit Luftlinie, Ziel und Restzeit ohne vorzeitige Portalsicht")
	var sicht: Front.Sicht = welt.front.sicht(abschnitt)
	var genau: String = _text(schirm, "Aufklaerung")
	pruefe(sicht.heer_genau and genau.contains("Heer 13,25") and _text(schirm, "OrtHeer").contains("13,25")
			and _lage(schirm, 0).contains("Heer 13,25") and _knopf(schirm, "Ort_Aufmarsch1").find_child("Marke_flieger", true, false) != null,
			"Der erste Aufklärer sieht bereits das genaue Heer und die Flugdämonen")
	for rolle in sicht.anteile:
		pruefe(genau.contains(StrategieTeil.DAEMONEN_NAMEN[rolle] + " " + StrategieTeil.staerke_text(sicht.anteile[rolle] * 100.0) + " %"),
				"Anteil im Heer nach der Sicht für " + rolle)
	_druecke(schirm, "TagBeenden")
	sicht = welt.front.sicht(abschnitt)
	pruefe(sicht.portale_sichtbar and sicht.schub_rolle.is_empty() and _text(schirm, "Aufklaerung").contains("Offene Portale: %d" % sicht.portale)
			and not _text(schirm, "Aufklaerung").contains("Schub") and welt.trupps_in("Portal1").size() == 2,
			"Am Ankunftstag steht nur die sichtbare Portalzahl im Bild")
	_druecke(schirm, "TagBeenden")
	sicht = welt.front.sicht(abschnitt)
	var schub: String = "Schub an Tag %d · %s · Grunddruck %s" % [sicht.schub_tag, StrategieTeil.DAEMONEN_NAMEN[sicht.schub_rolle],
			StrategieTeil.staerke_text(sicht.schub_grunddruck)]
	var bericht: String = _text(schirm, "Kampfbericht")
	pruefe(_text(schirm, "Aufklaerung").contains(schub) and bericht.contains("Tag 6 · Portal1: Vorwarnung · " + schub),
			"Sobald verfügbar stehen Tag, Leitrolle und Grunddruck in der Sicht und im Bericht")
	_druecke(schirm, "Trupp_Portal1_greifenreiter")
	_druecke(schirm, "Ort_Basis")
	_druecke(schirm, "Ziehen")
	welt = _lade_siedlungen(welt)
	if welt == null:
		return
	schirm = await _neuer_schirm(welt)
	await process_frame
	abschnitt = welt.front.abschnitte[0]
	pruefe(welt.trupps_in("Portal1").size() == 1 and _text(schirm, "Aufklaerung").contains(schub)
			and _ort_passt(_knopf(schirm, "Ort_Portal1")), "Ein verbliebener Aufklärer hält die Warnung auch nach Laden sichtbar")
	_druecke(schirm, "Ort_Portal1")
	_druecke(schirm, "Ort_Basis")
	_druecke(schirm, "Ziehen")
	pruefe(not welt.front.sicht(abschnitt).portale_sichtbar and _text(schirm, "Sicht_Portal1") == "Portalort 1"
			and _text(schirm, "Aufklaerung") == genau and _text(schirm, "Kampfbericht") == bericht,
			"Der letzte Abzug nimmt sofort nur die Portalsicht, das genaue Heer und der frühere Bericht bleiben")
	abschnitt.zustand = 0.01
	_druecke(schirm, "TagBeenden")
	pruefe(abschnitt.aufmarschraum == "A1L1" and not _label(schirm, "Aufklaerung").visible
			and _text(schirm, "Lage0").contains("etwa"), "Der vorgerückte Aufmarsch ist wieder nur grob zu sehen")
	_druecke(schirm, "Trupp_Aufmarsch1_greifenreiter")
	_druecke(schirm, "Ort_A1L1")
	_druecke(schirm, "Ziehen")
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Aufklaerung").contains("A1L1 · Heer") and _knopf(schirm, "Trupp_A1L1_greifenreiter") != null,
			"Der Aufklärer lässt sich vom alten zum neuen Aufmarsch ziehen")


func _teste_mauer() -> void:
	var welt: Welt = _neue_welt()
	welt.erz = 5.0
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(schirm.find_child("AnteilBefestigung", true, false) == null
			and schirm.find_child("MauerBauen0", true, false) == null
			and _text(schirm, "OrtMauer").contains("Bau Stufe 1: 10 Erz, 2 Tage")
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
	welt.setze_mischung(0, {"fussvolk": 0.2, "schnelle": 0.2, "fernkampf": 0.6, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	welt.front.abschnitte[0].aufmarsch = 80.0
	welt.erz = 30.0
	return welt


## Die Trupps an A1L1 ohne Platz, in der Reihenfolge der Tafel.
func _ohne_platz(welt: Welt) -> Array[Trupp]:
	var ohne: Array[Trupp] = []
	for trupp in welt.trupps_in("A1L1"):
		if welt.front.platz_von(trupp) == null:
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
			and text.contains("Mauer Stufe 1 · Zustand 100,0") and text.contains("Verteidigung 20,0 · Plätze 2/2")
			and text.contains("Bau Stufe 2: 15 Erz, 2 Tage")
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
	pruefe(_text(schirm, "Meldung") == "Auf die Mauer dürfen nur anwesende Soldaten, Bogenschützen, Magier und Priester."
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
			and text.contains("Keine Mauer, keine Plätze") and text.contains("Bau Stufe 1: 10 Erz")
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
			and text.contains("Feldwirkung") and text.contains("Bau Stufe 1: 10 Erz") and _knopf(schirm, "Platz0") == null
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


## Eine gespielte Befreiung bringt die Legende an den Thron. Karte, Geisteransicht
## und Ortstafel zeigen sie, der Spieler verlegt sie wie einen Offizier. Fällt ihre
## Linie, nennen Bericht und Geisteransicht sie auch nach Laden in Ketten.
func _teste_legende() -> void:
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	pruefe(_text(schirm, "GeisterLeer").begins_with("Noch kein Geist befreit") and _knopf(schirm, "Legende_Alvar") == null,
			"Vor dem ersten Fund nennt die Geisteransicht keinen Geist")
	var keine: Array[Dictionary] = []
	var ausgang := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 1, SimWerte.LEGENDE)
	ausgang.hoelle = welt.hoelle.kopie()
	ausgang.hoelle.tiefste_reihe = 7
	ausgang.legendenraum = welt.hoelle.legendenraum
	ausgang.offiziersraeume.append(Hoelle.ursprung(welt.werte, welt.seed_wert, 1))
	ausgang.hoelle.raeume[ausgang.legendenraum] = Hoelle.Zustand.GERAEUMT
	ausgang.hoelle.raeume[ausgang.offiziersraeume[0]] = Hoelle.Zustand.GERAEUMT
	pruefe(welt.fuehre_aus(Option.new("energie", -1, 1), ausgang).is_empty(),
			"Der gespielte Einsatz bringt Offizier und Legende")
	schirm.aktualisiere()
	var marke: Button = _knopf(schirm, "Legende_Alvar")
	pruefe(marke != null and _knopf(schirm, "Ort_Basis").is_ancestor_of(marke) and marke.text == "Alvar"
			and marke.tooltip_text.contains("wartet am Thron") and _knopf(schirm, "Geist_Alvar").text == "Alvar · Kamerad · wartet am Thron"
			and _knopf(schirm, "Geist_Offizier1").text == "Offizier 1 · wartet am Thron" and schirm.find_child("GeisterLeer", true, false) == null,
			"Am Thron zeigen Karte und Geisteransicht Alvar und den Offizier")
	# Happy Path: Alvar zieht mit Tempo 2 an die aktive Linie.
	var route: Array[String] = welt.front.weg(SimWerte.BASIS, "A1L1")
	var tage: int = Reisender.reisezeit(welt.werte, SimWerte.BASIS, route, 2.0)
	var ankunft: int = welt.tag + tage
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Legende_Alvar")
	_druecke(schirm, "Ort_A1L1")
	var vorschau: String = _text(schirm, "Vorschau")
	pruefe(vorschau.begins_with("Alvar · Basis → ") and vorschau.ends_with("Tempo 2 · %s · Ankunft Tag %d" % [
			"1 Tag" if tage == 1 else "%d Tage" % tage, ankunft]) and Spielstand._daten(welt, null) == vorher,
			"Die Vorschau zeigt Weg und Ankunft der Legende, ohne die Welt zu ändern: %s" % vorschau.replace("\n", " / "))
	_druecke(schirm, "Ziehen")
	var legende: Front.Legende = welt.front.legende
	pruefe(_text(schirm, "Meldung").is_empty() and legende.zielort() == "A1L1" and legende.unterwegs()
			and _knopf(schirm, "Legendenmarsch").text.ends_with("Ankunft Tag %d" % ankunft)
			and schirm.find_children("Unterwegs_*_legende", "TextureButton", true, false).size() == 1
			and _knopf(schirm, "Geist_Alvar").text == "Alvar · Kamerad · unterwegs nach A1L1, Ankunft Tag %d" % ankunft
			and _text(schirm, "OrtLegende").begins_with("Alvar zieht hierher, Ankunft Tag %d" % ankunft),
			"Alvar zieht los, Marsch, Marke am Weg, Geisteransicht und Ortstafel nennen ihn")
	vorher = Spielstand._daten(welt, null).duplicate(true)
	_druecke(schirm, "Legendenmarsch")
	pruefe(_text(schirm, "Meldung") == "Alvar ist bereits unterwegs oder am Ziel." and Spielstand._daten(welt, null) == vorher,
			"Ein Befehl an die reisende Legende zeigt die Meldung der Welt")
	for i in tage:
		_druecke(schirm, "TagBeenden")
	marke = _knopf(schirm, "Legende_Alvar")
	pruefe(legende.steht_in("A1L1") and marke != null and _knopf(schirm, "Ort_A1L1").is_ancestor_of(marke)
			and _knopf(schirm, "Geist_Alvar").text == "Alvar · Kamerad · in A1L1" and _knopf(schirm, "Legendenmarsch") == null
			and _text(schirm, "OrtLegende").contains("kämpft hier mit 8 Stärke")
			and _text(schirm, "OrtLegende").contains("ersten 2 Schadenstagen Zusatzverlust und Verschleppung")
			and _ort_passt(_knopf(schirm, "Ort_A1L1")),
			"An der Linie zeigen Karte und Ortstafel Alvar mit Fähigkeit und Wirkung")
	pruefe(_text(schirm, "WirkungFeld").ends_with("Zusatzverlust 0,0 für 2 Tage (Alvar), danach %s je Durchbruchstag" % _zusatz(welt)),
			"Vor dem Durchbruch nennt die Tafel den Zusatzverlust mit Alvars Schutz: %s" % _text(schirm, "WirkungFeld").replace("\n", " / "))
	# Seine Fähigkeit im Bericht und an der Linie.
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	welt.front.oeffne_durchbruch(abschnitt, true)
	_druecke(schirm, "TagBeenden")
	pruefe(_text(schirm, "Kampfbericht").contains("A1L1: Kamerad Alvar hält den Durchbruch auf")
			and _text(schirm, "OrtLegende").ends_with("Er hält den offenen Durchbruch noch 1 Tag auf."),
			"Bericht und Ortstafel nennen den Schutz: %s" % _text(schirm, "Kampfbericht").replace("\n", " / "))
	pruefe(legende.schutztage == 1
			and _text(schirm, "WirkungFeld").ends_with("Zusatzverlust 0,0 für 1 Tag (Alvar), danach %s je Durchbruchstag" % _zusatz(welt)),
			"Am offenen Durchbruch gilt der Schutz für die verbleibenden Tage: %s" % _text(schirm, "WirkungFeld").replace("\n", " / "))
	_druecke(schirm, "TagBeenden")
	pruefe(legende.schutztage == 0 and legende.steht_in("A1L1") and abschnitt.durchbruch_tage > 0
			and _text(schirm, "WirkungFeld").ends_with("\nZusatzverlust %s je Durchbruchstag" % _zusatz(welt)),
			"Nach den Schutztagen nennt die Tafel wieder den regulären Zusatzverlust: %s" % _text(schirm, "WirkungFeld").replace("\n", " / "))
	# Fällt ihre Linie, liegt sie in Ketten, auch nach Laden.
	abschnitt.zustand = 0.01
	_druecke(schirm, "TagBeenden")
	var geist: Button = _knopf(schirm, "Geist_Alvar")
	pruefe(legende.ort.is_empty() and _knopf(schirm, "Legende_Alvar") == null and geist.text == "Alvar · Kamerad · in Ketten"
			and geist.disabled and _text(schirm, "Kampfbericht").contains("A1L1: Kamerad Alvar wieder in Ketten"),
			"Nach dem Fall seiner Linie nennen Bericht und Geisteransicht Alvar in Ketten")
	var geladen: Welt = _lade_geister(welt)
	if geladen == null:
		return
	schirm = await _neuer_schirm(geladen)
	pruefe(_knopf(schirm, "Geist_Alvar").text == "Alvar · Kamerad · in Ketten"
			and _text(schirm, "Kampfbericht").contains("A1L1: Kamerad Alvar wieder in Ketten") and _knopf(schirm, "Legende_Alvar") == null,
			"Auch nach Laden nennen Bericht und Geisteransicht Alvar in Ketten")


## Zusatzverlust je Durchbruchstag an der ersten Linie ohne den Schutz der Legende, wie ihn die Tafel nennt.
func _zusatz(welt: Welt) -> String:
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	return _zahl(welt.front.zusatzverlust(abschnitt, welt.front.sicht(abschnitt).anteile, abschnitt.durchbruch_tage == 0))


## Am Thron bleiben Alvar und wartende Offiziere im Ortsfeld, einzeln und mit
## gemeinsamer Marke. Eine Siedlung als Ziel lehnt die Welt ab, ohne dass die
## Vorschau eine Ankunft nennt.
func _teste_geister_am_thron() -> void:
	for anzahl: int in [1, 3, 5]:
		var welt: Welt = _neue_welt()
		for i in anzahl:
			welt.front.befreie_offizier()
		welt.front.legende.ankommen(SimWerte.BASIS)
		welt.front.legendenfunde = 1
		var schirm: StrategieTeil = await _neuer_schirm(welt)
		await process_frame
		var einzeln: int = schirm.find_children("Offizier_*", "Button", true, false).size()
		var alle: Button = _knopf(schirm, "Offiziere_Basis")
		var marke: Button = _knopf(schirm, "Legende_Alvar")
		pruefe(marke != null and marke.text == "Alvar" and marke.icon != null and _ort_passt(_knopf(schirm, "Ort_Basis"))
				and ((einzeln == anzahl and alle == null) if anzahl <= Frontkarte.THRON_MARKEN
				else (einzeln == 0 and alle != null and alle.text == "×%d" % anzahl))
				and schirm.find_children("Geist_Offizier*", "Button", true, false).size() == anzahl,
				"Alvar und %d wartende Offiziere bleiben im Feld des Throns, wählbar unter Geister" % anzahl)
	var welt: Welt = _neue_welt()
	welt.front.befreie_offizier()
	welt.front.legende.ankommen(SimWerte.BASIS)
	welt.front.legendenfunde = 1
	var siedlung: String = ""
	for ort: String in welt.front.siedlungen:
		if welt.front.gehalten(ort) and not welt.front.weg(SimWerte.BASIS, ort).is_empty():
			siedlung = ort
			break
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	var vorher: Dictionary = Spielstand._daten(welt, null).duplicate(true)
	var abgelehnt: bool = not siedlung.is_empty()
	for marke: String in ["Legende_Alvar", "Offizier_1"]:
		_druecke(schirm, marke)
		_druecke(schirm, "Ort_" + siedlung)
		abgelehnt = abgelehnt and _text(schirm, "Meldung") == "Das Ziel %s ist weder eine gehaltene Linie noch die Basis." % siedlung \
				and not _text(schirm, "Vorschau").contains("Ankunft") and Spielstand._daten(welt, null) == vorher
	pruefe(abgelehnt, "Eine gehaltene Siedlung als Ziel eines Geists zeigt die Meldung der Welt statt einer Ankunft (%s)" % siedlung)


func _lade_geister(welt: Welt) -> Welt:
	var pfad: String = "user://test_geister_%d.spielstand" % OS.get_process_id()
	var fehler: String = Spielstand.speichere(welt, pfad)
	var stand: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	for datei: String in [pfad, pfad + ".neu"]:
		if FileAccess.file_exists(datei):
			DirAccess.remove_absolute(datei)
	pruefe(fehler.is_empty() and stand.fehler.is_empty() and stand.welt != null, "Geister gespeichert und geladen " + fehler + stand.fehler)
	return stand.welt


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
	pruefe(_text(schirm, "Augenhoehe") == "Augenhöhe: 1,0" and _text(schirm, "HeldStufe") == "Heldenstufe: 0" and _text(schirm, "HeldEnergie") == "Eigene Energie: %s" % _zahl(kosten + 1.0)
			and _text(schirm, "HeldKosten") == "Nächste Stufe: 4,60 Energie (verfügbar)"
			and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 0" and _attribute(schirm) == "Stärke: 0 +2 Ausrüstung, Zähigkeit: 0 +2 Ausrüstung, Macht: 0 +2 Ausrüstung",
			"Der Heldenbogen zeigt Stufe, eigene Energie, Kosten der nächsten Stufe, freie Punkte und drei Attribute")
	pruefe(_text(schirm, "HeldRueckhalt").contains("über Augenhöhe 1,0") and _text(schirm, "HeldRueckhalt").contains("1,875 Rückhalt, auch anteilig")
			and _text(schirm, "HeldRueckhalt").contains("mindestens 0"), "Der Hinweis nennt Höchststand, anteilige Kosten und Untergrenze")
	var namen: bool = true
	for schluessel: String in welt.held.attribute:
		namen = namen and Heldenbogen.ATTRIBUT_NAMEN.has(schluessel)
	pruefe(namen and Heldenbogen.ATTRIBUT_NAMEN.size() == welt.held.attribute.size(), "Jedes Attribut des Helden hat einen Namen im Bild")

	_druecke(schirm, "Aufsteigen")
	pruefe(welt.held.kraft == 1 and is_equal_approx(welt.held.energie, 1.0) and _text(schirm, "HeldStufe") == "Heldenstufe: 1"
			and _text(schirm, "HeldEnergie") == "Eigene Energie: 1,0"
			and _text(schirm, "HeldKosten") == "Nächste Stufe: 4,83 Energie"
			and welt.held.aufstiegskosten() > kosten and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 2"
			and _text(schirm, "HeldRueckhalt").contains("Aktuell %s," % _zahl(welt.rueckhalt))
			and _text(schirm, "HeldRueckhalt").contains("über Augenhöhe %s " % _zahl(welt.held.augenhoehe())) and _text(schirm, "Meldung").is_empty(),
			"Nach dem Aufstieg zeigt der Heldenbogen die neue Stufe, die Restenergie, die Kosten der nächsten Stufe und die freien Punkte")
	_druecke(schirm, "Verteilen_staerke")
	pruefe(welt.held.attribute["staerke"] == 1 and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 1"
			and _attribute(schirm) == "Stärke: 1 +2 Ausrüstung, Zähigkeit: 0 +2 Ausrüstung, Macht: 0 +2 Ausrüstung", "Ein verteilter Punkt erscheint sofort")
	_druecke(schirm, "Verteilen_macht")
	pruefe(welt.held.attribute == {"staerke": 1, "zaehigkeit": 0, "macht": 1} and welt.held.freie_attributpunkte() == 0
			and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 0" and _attribute(schirm) == "Stärke: 1 +2 Ausrüstung, Zähigkeit: 0 +2 Ausrüstung, Macht: 1 +2 Ausrüstung"
			and _text(schirm, "Meldung").is_empty(), "Nach zwei Punkten zeigt die Ansicht die Attribute der Welt, ohne Meldung")

	welt.held.energie = welt.held.aufstiegskosten() - 0.025
	schirm.aktualisiere()
	var verfuegbar: String = "4,8"
	pruefe(_text(schirm, "HeldEnergie") == "Eigene Energie: %s" % verfuegbar
			and _text(schirm, "EnergieHeld") == "Eigene Energie des Helden: %s · Heldenstufe: 1" % verfuegbar
			and _text(schirm, "HeldKosten") == "Nächste Stufe: 4,83 Energie",
			"Knapp unter den Aufstiegskosten zeigen Basis und Heldenbogen das niedrigere Zehntel")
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
	var start := KampfWerte.new()
	HeldWerte.wende_an(start, welt.held.wirksame_attribute(), welt.held.talente, welt.held)
	var faktor: float = 1.045 * 1.06 + 1.0 / 3.0
	pruefe(ohne_punkte == _kampfwerte(start) and ohne_punkte.begins_with("Leben: ") and ohne_punkte.contains("\nGlut: ")
			and ohne_punkte.contains(" Schaden"), "Ohne verteilte Punkte zeigt der Heldenbogen Stufe und Ausrüstung für Leben, Schaden und Glut")
	var staerke: String = _text(schirm, "Naechster_staerke")
	pruefe(_text(schirm, "Naechster_zaehigkeit") == "Nächster Punkt: Leben %s" % _wert(grund.held_leben * faktor)
			and _text(schirm, "Naechster_macht") == "Nächster Punkt: Glut %s, Dämonischer Stoß %s Schaden" % [
			_wert(start.glut_max + grund.macht_glut_je_punkt), _wert(grund.stoss_schaden * faktor)]
			and staerke.begins_with("Nächster Punkt: Schlagfolge ") and staerke.contains(", Schwerer Schlag %s bis " % _wert(
			grund.schwer_schaden_min * faktor)) and not staerke.contains("Leben")
			and not staerke.contains("Glut"), "Je Attribut steht, was der nächste Punkt bewirkt (%s)" % staerke)

	_druecke(schirm, "Verteilen_staerke")
	_druecke(schirm, "Verteilen_macht")
	var erwartet := KampfWerte.new()
	var abgelehnt: String = HeldWerte.wende_an(erwartet, welt.held.wirksame_attribute(), welt.held.talente, welt.held)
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
	pruefe(beschrieben and _text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 0, den nächsten bringt Heldenstufe 2",
			"Ohne Talentpunkt zeigt der Heldenbogen jedes Talent gesperrt, mit Name und Beschreibung, und die Stufe des ersten Punkts")
	var texte: PackedStringArray = _texte(bogen)
	var waehlen := bogen.find_child("Waehlen_bollwerk", true, false) as Button
	pruefe(waehlen.is_visible_in_tree() and not waehlen.disabled, "„Nächstes Talent wählen“ bleibt ohne freien Punkt bedienbar")
	pruefe(_abgelehnt(schirm, _druecke.bind(schirm, "Waehlen_bollwerk"))
			and _text(schirm, "Meldung") == "Der Held hat keinen freien Talentpunkt." and _texte(bogen) == texte,
			"Wählen ohne freien Talentpunkt ändert nichts, der Grund steht im Bild")

	welt.held.kraft = 5
	schirm.aktualisiere()
	pruefe(_text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 2, den nächsten bringt Heldenstufe 8" and _staende(schirm, "klinge") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "bollwerk") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "hoellenmacht") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt",
			"Mit freien Talentpunkten ist das erste Talent jedes Zweigs wählbar")
	_druecke(schirm, "Waehlen_bollwerk")
	pruefe(welt.held.talente["bollwerk"] == 1 and _text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 1, den nächsten bringt Heldenstufe 8"
			and _staende(schirm, "bollwerk") == "Gewählt, Wählbar, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "klinge") == "Wählbar, Gesperrt, Gesperrt, Gesperrt, Gesperrt" and _text(schirm, "Meldung").is_empty(),
			"Ein gewähltes Talent erscheint sofort, das nächste des Zweigs wird wählbar")
	_druecke(schirm, "Waehlen_bollwerk")
	var erwartet := KampfWerte.new()
	var gilt: String = HeldWerte.wende_an(erwartet, welt.held.wirksame_attribute(), welt.held.talente, welt.held)
	pruefe(welt.held.talente == {"klinge": 0, "bollwerk": 2, "hoellenmacht": 0} and _text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 0, den nächsten bringt Heldenstufe 8"
			and _staende(schirm, "bollwerk") == "Gewählt, Gewählt, Gesperrt, Gesperrt, Gesperrt"
			and _staende(schirm, "klinge") == "Gesperrt, Gesperrt, Gesperrt, Gesperrt, Gesperrt",
			"Nach zwei Talenten sind die Punkte verbraucht, alle übrigen Talente sind gesperrt")
	pruefe(gilt.is_empty() and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Kampfwerte").begins_with("Leben: %s\n" % _wert(grund.held_leben * (pow(1.045, 5) * 1.04 + 1.0 / 3.0) * 1.25)),
			"Die Kampfwerte im Heldenbogen rechnen die Talente ein (%s)" % _text(schirm, "Kampfwerte").get_slice("\n", 0))

	welt.held.kraft = 17
	var voll: int = welt.werte.held_talente_je_zweig["bollwerk"]
	for nr: int in voll - 2:
		_druecke(schirm, "Waehlen_bollwerk")
	pruefe(welt.held.talente["bollwerk"] == voll and _staende(schirm, "bollwerk") == "Gewählt, Gewählt, Gewählt, Gewählt, Gewählt"
			and _abgelehnt(schirm, _druecke.bind(schirm, "Waehlen_bollwerk"))
			and _text(schirm, "Meldung") == "Im Zweig bollwerk sind alle %d Talente gewählt." % voll,
			"In einem vollen Zweig ändert Wählen nichts, der Grund steht im Bild")
	pruefe(_abgelehnt(schirm, schirm.waehle_talent.bind("glueck")) and _text(schirm, "Meldung").contains("glueck"),
			"Einen unbekannten Zweig lehnt die Welt mit Meldung ab")

	welt.held.kraft = 44
	for zweig: String in ["klinge", "hoellenmacht"]:
		for nr: int in voll:
			_druecke(schirm, "Waehlen_%s" % zweig)
	pruefe(welt.held.talente == {"klinge": 5, "bollwerk": 5, "hoellenmacht": 5} and _text(schirm, "FreieTalentpunkte") == "Freie Talentpunkte: 0",
			"Sind alle 15 Talente gewählt, nennt der Heldenbogen keine Stufe für einen weiteren Talentpunkt")

	welt.held.talente["klinge"] = grund.talente["klinge"].size() + 1
	schirm.aktualisiere()
	pruefe(_text(schirm, "Kampfwerte").contains("Zweig klinge")
			and _text(schirm, "Kampfwerte") == HeldWerte.wende_an(KampfWerte.new(), welt.held.attribute, welt.held.talente),
			"Gilt der Stand der Talente im Kampf nicht, steht die Meldung statt der Kampfwerte im Bild")


## Erst das zweite Talent der Klinge bringt den Rundumschlag in die Kampfwerte.
## Dann nennt „Nächster Punkt“ bei Stärke auch seinen Schaden.
func _teste_rundumschlag_im_heldenbogen() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 5
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ansicht")
	_druecke(schirm, "Waehlen_klinge")
	var erwartet := KampfWerte.new()
	var gilt: String = HeldWerte.wende_an(erwartet, welt.held.wirksame_attribute(), welt.held.talente, welt.held)
	pruefe(gilt.is_empty() and welt.held.talente["klinge"] == 1 and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and not _text(schirm, "Kampfwerte").contains("Rundumschlag") and not _text(schirm, "Naechster_staerke").contains("Rundumschlag"),
			"Mit einem Talent der Klinge nennt der Heldenbogen den Rundumschlag nicht unter den Kampfwerten")

	_druecke(schirm, "Waehlen_klinge")
	erwartet = KampfWerte.new()
	gilt = HeldWerte.wende_an(erwartet, welt.held.wirksame_attribute(), welt.held.talente, welt.held)
	var mehr: float = grund.rundumschlag_schaden * (pow(1.045, 5) * 1.06 + 1.0 / 3.0)
	pruefe(gilt.is_empty() and welt.held.talente["klinge"] == 2 and erwartet.rundumschlag_frei
			and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Kampfwerte").ends_with("\nRundumschlag: %s Schaden" % _wert(erwartet.rundumschlag_schaden)),
			"Mit dem zweiten Talent der Klinge zeigt der Heldenbogen den Schaden des Rundumschlags (%s)" % _text(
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


## Erst das zweite Talent der Höllenmacht bringt die Feuerlanze in die
## Kampfwerte. Dann nennt „Nächster Punkt“ bei Macht auch ihren Schaden.
func _teste_feuerlanze_im_heldenbogen() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 5
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	_druecke(schirm, "Ansicht")
	_druecke(schirm, "Waehlen_hoellenmacht")
	var erwartet := KampfWerte.new()
	var gilt: String = HeldWerte.wende_an(erwartet, welt.held.wirksame_attribute(), welt.held.talente, welt.held)
	pruefe(gilt.is_empty() and welt.held.talente["hoellenmacht"] == 1 and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _staende(schirm, "hoellenmacht") == "Gewählt, Wählbar, Gesperrt, Gesperrt, Gesperrt"
			and not _text(schirm, "Kampfwerte").contains("Feuerlanze") and not _text(schirm, "Naechster_macht").contains("Feuerlanze"),
			"Mit einem Talent der Höllenmacht nennt der Heldenbogen die Feuerlanze nicht unter den Kampfwerten")

	_druecke(schirm, "Waehlen_hoellenmacht")
	erwartet = KampfWerte.new()
	gilt = HeldWerte.wende_an(erwartet, welt.held.wirksame_attribute(), welt.held.talente, welt.held)
	var mehr: float = grund.feuerlanze_schaden * (pow(1.045, 5) * 1.06 + 1.0 / 3.0)
	pruefe(gilt.is_empty() and welt.held.talente["hoellenmacht"] == 2 and erwartet.feuerlanze_frei
			and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Kampfwerte").ends_with("\nFeuerlanze: %s Schaden" % _wert(erwartet.feuerlanze_schaden)),
			"Mit dem zweiten Talent der Höllenmacht zeigt der Heldenbogen den Schaden der Feuerlanze (%s)" % _text(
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

	# Der Grundwert hängt allein an der Güte, auch gegen eine höhere Seltenheit.
	welt.held.plaetze["waffe"] = {"platz": "waffe", "guete": 1, "seltenheit": "selten",
			"boni": [{"attribut": "staerke", "betrag": 2}, {"attribut": "macht", "betrag": 1}]}
	welt.held.rucksack.append(Gegenstand.gewoehnlich("waffe", 2))
	schirm.aktualisiere()
	pruefe(_text(schirm, "AngelegtBoni_waffe").contains("+33,3 % Schlagschaden")
			and _text(schirm, "Boni_0").contains("+50,0 % Schlagschaden")
			and _text(schirm, "Unterschied_0").contains("Grundwert +16,7 Prozentpunkte"),
			"Die gewöhnliche Waffe aus Stockwerk 2 hat mehr Grundwert als die seltene aus Stockwerk 1")
	welt.held.rucksack.clear()
	for platz: String in welt.held.plaetze:
		welt.held.plaetze[platz] = {}
	schirm.aktualisiere()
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
	var gilt: String = HeldWerte.wende_an(nur_punkte, welt.held.attribute, welt.held.talente, welt.held)
	pruefe(_text(schirm, "RucksackStand") == "Im Rucksack: 3 Gegenstände" and _fach(schirm, "ruestung") == PackedStringArray([
			"Gegenstand_0", "Boni_0", "Unterschied_0", "Anlegen_0", "Gegenstand_2", "Boni_2", "Unterschied_2", "Anlegen_2"])
			and _fach(schirm, "helm") == PackedStringArray(["Gegenstand_1", "Boni_1", "Unterschied_1", "Anlegen_1"])
			and _fach(schirm, "waffe").is_empty() and _fach(schirm, "amulett").is_empty(),
			"Der Rucksack steht je Platz im Bild, jeder Gegenstand mit einem Knopf zum Anlegen")
	pruefe(_text(schirm, "Gegenstand_0") == "Seltene Rüstung der Güte 2" and _label(schirm, "Gegenstand_0").theme_type_variation == &"Selten"
			and _text(schirm, "Boni_0").ends_with("Stärke +1, Zähigkeit +3")
			and _text(schirm, "Gegenstand_1") == "Außergewöhnlicher Helm der Güte 3"
			and _label(schirm, "Gegenstand_1").theme_type_variation == &"Aussergewoehnlich" and _text(schirm, "Boni_1").ends_with("Zähigkeit +2, Macht +5")
			and _text(schirm, "Gegenstand_2") == "Gewöhnliche Rüstung der Güte 1"
			and _label(schirm, "Gegenstand_2").theme_type_variation == &"Gewoehnlich" and _text(schirm, "Boni_2").ends_with("Zähigkeit +2"),
			"Je Gegenstand stehen der Name, die Seltenheit als Farbe und die Boni je Attribut da")
	pruefe(gilt.is_empty() and _text(schirm, "Unterschied_0") == "Der Platz ist frei." and _text(schirm, "Kampfwerte") == _kampfwerte(nur_punkte)
			and _attribute(schirm) == "Stärke: 1, Zähigkeit: 0, Macht: 0",
			"Ein Gegenstand im Rucksack ändert die Kampfwerte nicht, sein Platz steht als frei da")

	# Happy Path: anlegen.
	_druecke(schirm, "Anlegen_0")
	var erwartet := KampfWerte.new()
	var stand: Dictionary[String, int] = {"staerke": 2, "zaehigkeit": 3, "macht": 0}
	gilt = HeldWerte.wende_an(erwartet, stand, welt.held.talente, welt.held)
	pruefe(welt.held.plaetze["ruestung"] == ruestung and welt.held.rucksack == [helm, schwache] and _text(schirm, "Meldung").is_empty()
			and _text(schirm, "Angelegt_ruestung") == "Angelegt: Seltene Rüstung der Güte 2"
			and _label(schirm, "Angelegt_ruestung").theme_type_variation == &"Selten"
			and _text(schirm, "AngelegtBoni_ruestung").ends_with("Stärke +1, Zähigkeit +3") and _text(schirm, "RucksackStand") == "Im Rucksack: 2 Gegenstände",
			"„Anlegen“ legt den Gegenstand über die Welt auf seinen Platz, der Heldenbogen zeigt ihn dort")
	pruefe(gilt.is_empty() and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet) and _text(schirm, "Kampfwerte") != _kampfwerte(nur_punkte)
			and _text(schirm, "Kampfwerte").begins_with("Leben: %s\n" % _wert(grund.held_leben * (1.045 * 1.06 + 0.25)))
			and _text(schirm, "Naechster_zaehigkeit") == "Nächster Punkt: Leben %s" % _wert(grund.held_leben * (1.045 * 1.08 + 0.25)),
			"Der angelegte Gegenstand ändert die Kampfwerte nach seinen Boni und der Wirkung je Punkt (%s)" % _text(
			schirm, "Kampfwerte").get_slice("\n", 0))
	pruefe(welt.held.attribute == {"staerke": 1, "zaehigkeit": 0, "macht": 0} and _text(schirm, "FreiePunkte") == "Freie Attributpunkte: 1"
			and _attribute(schirm) == "Stärke: 1 +1 Ausrüstung, Zähigkeit: 0 +3 Ausrüstung, Macht: 0",
			"Die verteilten Punkte bleiben, die Boni der Ausrüstung stehen daneben")
	pruefe(_text(schirm, "Unterschied_1") == "Zum angelegten: Grundwert -8,3 Prozentpunkte, Stärke -1, Zähigkeit -1" and _text(schirm, "Unterschied_0") == "Der Platz ist frei.",
			"Im Rucksack steht der Unterschied zum angelegten Gegenstand desselben Platzes")

	# Tausch: Die Boni des alten Gegenstands gelten nicht mehr.
	_druecke(schirm, "Anlegen_1")
	erwartet = KampfWerte.new()
	stand = {"staerke": 1, "zaehigkeit": 2, "macht": 0}
	gilt = HeldWerte.wende_an(erwartet, stand, welt.held.talente, welt.held)
	welt.held.rucksack.append(schwache.duplicate(true))
	schirm.aktualisiere()
	pruefe(gilt.is_empty() and welt.held.plaetze["ruestung"] == schwache and welt.held.rucksack == [helm, ruestung, schwache]
			and _text(schirm, "Kampfwerte") == _kampfwerte(erwartet)
			and _text(schirm, "Angelegt_ruestung") == "Angelegt: Gewöhnliche Rüstung der Güte 1"
			and _attribute(schirm) == "Stärke: 1, Zähigkeit: 0 +2 Ausrüstung, Macht: 0",
			"Ein Tausch nimmt die Boni des alten Gegenstands zurück, er liegt wieder im Rucksack")
	pruefe(_text(schirm, "Unterschied_1") == "Zum angelegten: Grundwert +8,3 Prozentpunkte, Stärke +1, Zähigkeit +1"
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


## Ein Durchbruch bietet die Verteidigung an. Nach einem Tod in der Hölle geht es am nächsten
## Tag weiter, ein Tod am Durchbruch sperrt die Einsätze bis zum Ende der Regeneration.
func _teste_einsatz_und_regeneration() -> void:
	var welt: Welt = _neue_welt()
	var schirm: StrategieTeil = await _neuer_schirm(welt)
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm) == PackedStringArray(["Abschnitt 2 verteidigen (Durchbruch, Gefahr mittel, bis 2,0 Energie)", "Hölle, Stockwerk 1, Eingang"])
			and _text(schirm, "Durchbruch1") == "Durchbruch offen noch 5 Tage",
			"Ein offener Durchbruch steht im Bild und bietet den Verteidigungseinsatz an")
	welt.hoelle.stockwerk = 2
	welt.hoelle.tiefstes_stockwerk = 2
	welt.hoelle.waechter_bis = 1
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm)[0].contains("Gefahr hoch, bis 3,0 Energie"),
			"Ein Stockwerk unter Augenhöhe ist die Gefahr hoch und der volle Lohn steigt auf 3 Energie")
	var energie_held: float = welt.held.energie
	var bleibt: float = 1.0 - welt.werte.tod_beute_verlust
	welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("tod", 10.0, 6.0))
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm).is_empty()
			and _text(schirm, "HeldStatus") == "Der Einsatz dieses Tages ist vorbei, der Held steht am Thron.",
			"Nach einem Tod in der Hölle zeigt der Bildschirm den offenen Tag ohne Regeneration und ohne Einsatz")
	pruefe(bleibt < 1.0 and _text(schirm, "Erz") == "Erz der Basis: %s" % _zahl(6.0 * bleibt)
			and _text(schirm, "EnergieHeld").begins_with("Eigene Energie des Helden: %s " % _zahl(energie_held + 10.0 * bleibt)),
			"Von der getragenen Beute zeigt der Bildschirm je Währung den Teil, der ankam")
	var tag: int = welt.tag
	_druecke(schirm, "TagBeenden")
	pruefe(welt.tag == tag + 1 and welt.statistik["tage_regeneration"] == 0
			and _einsaetze(schirm).size() == 2 and _text(schirm, "HeldStatus").contains("bereit"),
			"Nach dem Tod in der Hölle stehen schon am nächsten Tag wieder Einsätze zur Wahl")
	welt.fuehre_aus(Option.new("verteidigen", 1), Welt.Ausgang.new("tod"))
	schirm.aktualisiere()
	pruefe(_einsaetze(schirm).is_empty() and _text(schirm, "HeldStatus")
			== "Der Einsatz dieses Tages ist vorbei, der Held steht am Thron. Nach dem Tageswechsel regeneriert er 1 Tag.",
			"Nach einem Tod am Durchbruch kündigt der Bildschirm die Regeneration an")
	_druecke(schirm, "TagBeenden")
	pruefe(welt.tag == tag + 2 and _einsaetze(schirm).is_empty() and _text(schirm, "HeldStatus").contains("regeneriert noch 1 Tag"),
			"Nach dem Tageswechsel regeneriert der Held, Einsätze gibt es keine")
	_druecke(schirm, "TagBeenden")
	pruefe(welt.tag == tag + 3 and welt.held.regeneration == 0 and welt.statistik["tage_regeneration"] == 1
			and not _einsaetze(schirm).is_empty() and _text(schirm, "HeldStatus").contains("bereit"),
			"„Tag beenden“ lässt den Tag der Regeneration ablaufen, danach stehen wieder Einsätze zur Wahl")


## Nach einer Verteidigung zeigt der offene Tag denselben Kampfbericht und dieselben Prognosen
## wie vor dem Einsatz. Erst „Tag beenden“ ändert sie.
func _teste_offener_tag_nach_verteidigung() -> void:
	for art: String in ["erfolg", "tod"]:
		var welt: Welt = _neue_welt()
		welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
		var schirm: StrategieTeil = await _neuer_schirm(welt)
		_druecke(schirm, "TagBeenden")
		var bild: Callable = func() -> PackedStringArray:
			return PackedStringArray([_text(schirm, "Kampfbericht"), _text(schirm, "Prognose0"), _text(schirm, "Prognose1"),
					_text(schirm, "Prognose2"), _text(schirm, "Durchbruch1"), _text(schirm, "Kopf")])
		var vorher: PackedStringArray = bild.call()
		var fehler: String = welt.fuehre_aus(Option.new("verteidigen", 1), Welt.Ausgang.new(art, 1.0))
		schirm.aktualisiere()
		pruefe(fehler.is_empty() and vorher[0].contains("Tag 1 · ") and bild.call() == vorher,
				"Nach der Verteidigung (%s) bleiben Kampfbericht, Prognosen und Durchbruch im Bild unverändert" % art)
		_druecke(schirm, "TagBeenden")
		pruefe(_text(schirm, "Kampfbericht") != vorher[0] and _text(schirm, "Kopf") != vorher[5]
				and (welt.front.abschnitte[1].durchbruch_tage == 0 if art == "erfolg"
						else _text(schirm, "Durchbruch1") == "Durchbruch offen noch 3 Tage"),
				"Danach zeigt „Tag beenden“ den neuen Bericht und den Durchbruch nach dem Ausgang (%s)" % art)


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
	for knoten: String in ["TagBeenden", "MauerBauen", "TurmBauen", "Reparatur", "HaltungReserve", "Aufsteigen", "Verteilen_macht",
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
