extends "res://tests/test_basis.gd"
## Test der Hauptszene: eine Welt vom ersten Tag bis zum Ende mit festen
## Ausgängen der Einsätze, Tod und Regeneration, Weltende und neue Welt, dazu
## der Spielstand über einen Neustart. Der Test drückt die Knöpfe des
## Strategie-Teils und führt die Einsätze selbst zu ihrem Ausgang, das Spielen
## ersetzt er nicht. Beenden und Neustart des Spiels stellt er nach, indem er die
## Hauptszene entfernt und neu ohne Welt startet.
##
## Aufruf: godot --headless --path . --fixed-fps 60 --script res://tests/test_spiel.gd

const ENERGIE: String = "energie-1"
## Die festen Ausgänge der Einsätze im Happy Path, der Reihe nach und von vorn.
const AUSGAENGE: Array[String] = ["erfolg", "erfolg", "tod"]
const TAG_OFFEN: String = "Der Einsatz dieses Tages ist vorbei, der Held steht am Thron."

## Eigener Spielstand je Lauf, der des Spielers bleibt unberührt.
var _pfad: String = "user://test_spiel_%d.spielstand" % OS.get_process_id()
var _messordner: String = "test_spielzeiten_%d" % OS.get_process_id()


func _lauf() -> void:
	_entferne_spielstand()
	if DisplayServer.get_name() == "headless":
		await _teste_kopfmodus_pfad()
	await _teste_start()
	await _teste_neustart_in_der_basis()
	await _teste_neustart_auf_dem_weg()
	await _teste_heldenbogen_im_spielstand()
	await _teste_neustart_nach_tod_auf_dem_ergebnis()
	await _teste_neustart_im_einsatz()
	await _teste_pforte()
	await _teste_karte_und_messwerte()
	await _teste_abstieg()
	await _teste_zeitsicherung_im_einsatz()
	await _teste_messpausen()
	await _teste_tageszeiten()
	await _teste_kampfbericht_nach_neustart()
	await _teste_csv_schreibfehler()
	await _teste_csv_nachholen()
	await _teste_neustart_vor_endkampf()
	await _teste_csv_nach_endkampf()
	await _teste_verteidigung_am_letzten_tag()
	await _teste_beendete_welt_ohne_messdaten()
	await _teste_unlesbarer_spielstand()
	await _teste_neustart_aus_nebendatei()
	await _teste_speicherfehler_beim_einsatzstart()
	await _teste_ersetzen_scheitert_beim_einsatzstart()
	await _teste_speicherfehler_beim_einsatzausgang()
	await _teste_tod_in_der_hoelle_und_am_durchbruch()
	await _teste_welt_bis_zum_ende()
	await _teste_ende_nach_dem_einsatz_und_neue_welt()
	await _teste_ende_in_der_basis()
	await _teste_bericht_mit_einer_ursache()
	await _teste_fehlstart()
	await _teste_attribute_im_einsatz()
	await _teste_talente_im_spiel()
	await _teste_funde_im_spiel()
	await _teste_offizier_im_spiel()
	await _teste_ausruestung_im_spiel()
	_entferne_spielstand()
	var ordner: String = "user://".path_join(_messordner)
	for datei: String in DirAccess.get_files_at(ordner):
		if datei.ends_with(".spielzeiten.csv"):
			DirAccess.remove_absolute(ordner.path_join(datei))
	DirAccess.remove_absolute(ordner)


func _entferne_spielstand() -> void:
	for datei: String in [_pfad, _pfad + ".neu"]:
		if FileAccess.file_exists(datei):
			DirAccess.remove_absolute(datei)


## Werte mit kurzen Wartezeiten und kurzem Halten. Alles andere gilt wie im Spiel.
func _kampf_werte() -> KampfWerte:
	var werte := KampfWerte.new()
	werte.erste_welle_nach = 0.2
	werte.erscheinen_ankuendigung = 0.1
	werte.erscheinen_abstand = 0.05
	werte.ritual_grunddauer = 0.5
	werte.ritual_dauer_je_beute = 0.1
	werte.ritual_dauer_je_fund = 0.1
	werte.ritual_wellen_abstand = 0.6
	werte.verteidigung_dauer = 1.0
	werte.verteidigung_wellen_abstand = 0.6
	return werte


## Wie _kampf_werte(), aber in jedem Raum der Hölle liegt ein Erzfund.
func _kampf_werte_mit_erz() -> KampfWerte:
	var werte: KampfWerte = _kampf_werte()
	werte.hoelle_erz_chance = 1.0
	return werte


func _neue_welt() -> Welt:
	return Welt.new(SimWerte.fuer_spiel(), 3, "mittel", Welt.OHNE_BOT, 0)


## Ohne Welt lädt das Spiel einen Testspielstand oder beginnt eine neue Welt.
func _neues_spiel(welt: Welt, werte: Callable) -> Spiel:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var spiel: Spiel = (load("res://spiel/spiel.tscn") as PackedScene).instantiate()
	spiel.welt = welt
	spiel.neue_kampf_werte = werte
	# Ohne Bilder: Die Meldungen im Bild hängen nicht von lokalen Dateien ab.
	spiel.strategie_werte = StrategieWerte.new()
	for art in spiel.strategie_werte.marken:
		spiel.strategie_werte.marken[art] = ""
	spiel.spielstand_pfad = _pfad
	spiel.messordner_name = _messordner
	spiel.lade_spielstand_beim_start = true
	root.add_child(spiel)
	current_scene = spiel
	await process_frame
	return spiel


func _text(spiel: Spiel, knoten: String) -> String:
	return (spiel.find_child(knoten, true, false) as Label).text


func _druecke(spiel: Spiel, knoten: String) -> void:
	(spiel.find_child(knoten, true, false) as Button).pressed.emit()


func _sichtbar(spiel: Spiel, knoten: String) -> bool:
	return (spiel.find_child(knoten, true, false) as Control).visible


## Alle Texte des Strategie-Teils, ohne die Meldung, in der Reihenfolge im Baum.
func _texte(spiel: Spiel) -> PackedStringArray:
	var texte: PackedStringArray = []
	for knoten: Node in spiel.schirm.find_children("*", "Label", true, false):
		if knoten.name != "Meldung":
			texte.append((knoten as Label).text)
	return texte


## Die Knöpfe der Einsätze, die der Strategie-Teil anbietet.
func _einsaetze(spiel: Spiel) -> Array[Node]:
	return spiel.schirm.find_child("Einsaetze", true, false).get_children()


func _klick(aktion: String) -> void:
	Input.action_press(aktion)
	await physics_frame
	await physics_frame
	Input.action_release(aktion)
	await physics_frame


## Besiegt jeden Gegner, sobald er erschienen ist, bis die Bedingung gilt.
func _besiege_bis(einsatz: Einsatz, bedingung: Callable, sekunden: float) -> bool:
	return await warte_bis(func() -> bool:
		for einer: Gegner in einsatz.gegner.duplicate():
			einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
		return bedingung.call(), sekunden)


func _durch_tor(h: HoellenEinsatz, seite: int) -> void:
	var ort: Vector2 = h._raum().vor_wand(seite, -1.0)
	h.held.position = Vector3(ort.x, 0.0, ort.y)
	await warte(0.1)


func _kartentaste(taste: Key) -> void:
	for gedrueckt: bool in [true, false]:
		var ereignis := InputEventKey.new()
		ereignis.keycode = taste
		ereignis.physical_keycode = taste
		ereignis.pressed = gedrueckt
		root.push_input(ereignis)


func _teste_karte_und_messwerte() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, func() -> KampfWerte:
		var werte: KampfWerte = _kampf_werte_mit_erz()
		werte.hoelle_gefangene_chance = 1.0
		werte.hoelle_aufmerksamkeit_alle = 0.1
		return werte)
	_druecke(spiel, "KarteHoelle")
	pruefe(spiel.schirm.hoellenkarte.visible and spiel.schirm.hoellenkarte._karte.start == Hoelle.eingang(welt.werte)
			and spiel.schirm.hoellenkarte._karte.abstieg == Hoelle.abstieg(welt.werte, welt.seed_wert, 1),
			"Am Thron zeigt die Karte Eingang und Abstieg")
	_kartentaste(KEY_M)
	_druecke(spiel, ENERGIE)
	var h := spiel.einsatz as HoellenEinsatz
	for i in 3:
		await _durch_tor(h, KampfProbe.Seite.HINTEN)
		await _besiege_bis(h, func() -> bool: return h.phase == HoellenEinsatz.Phase.FREI, 2.0)
	h.held.position = Vector3.ZERO
	h._beginne_ritual()
	await warte(0.1)
	var zeit: int = spiel._zeiten.stand()["einsatz_us"]
	var stand: float = h.gehalten
	var fokus: int = h.aufmerksamkeit()
	var uhr: float = h._spielzeit
	h.hud.karte.modulate.a = 0.0
	_kartentaste(KEY_M)
	var vorher: Vector2 = h.hoellenkarte._versatz
	_kartentaste(KEY_RIGHT)
	await warte(0.2)
	OS.delay_msec(12)
	pruefe(paused and h.hoellenkarte.visible and h.hoellenkarte._fokus == h.platz and h.hud.karte.modulate.a == 1.0
			and h.hoellenkarte._versatz != vorher and h._spielzeit == uhr and h.gehalten == stand and h.aufmerksamkeit() == fokus
			and spiel._zeiten.stand()["einsatz_us"] - zeit >= 10000, "Kartenpause hält Ritual und Aufmerksamkeit an, die Einsatzdauer läuft weiter")
	_kartentaste(KEY_ESCAPE)
	pruefe(not paused and not h.hoellenkarte.visible, "Esc schließt die Karte ohne weitere Pause")
	await _besiege_bis(h, func() -> bool: return h.ausgang != null, 10.0)
	var zeilen: Array[PackedStringArray] = _csv_zeilen(welt, spiel._zeiten.kennung)
	pruefe(not h.hud.karte._ziel.text.contains("M · Karte") and zeilen.size() == 4 and zeilen[1].size() == 34 and zeilen[1][6] == "erfolg" and zeilen[1][13] == "1"
			and zeilen[1][15] == "1" and zeilen[1][16] == "0" and zeilen[1][17] == "3"
			and zeilen[1][18].to_float() == h.ausgang.energie_angekommen and zeilen[1][19].to_float() == h.ausgang.erz_angekommen
			and zeilen[1][20].to_int() == h.ausgang.befreite_angekommen and h.befreite > 0
			and zeilen[1][21].to_float() > 0 and zeilen[1][22].to_float() == 1.0 and zeilen[1][23].to_float() > 0
			and zeilen[1][28].is_empty() and zeilen[1][31].is_empty() and zeilen[1][32].is_empty() and zeilen[1][33].is_empty(),
			"Noch auf dem Ergebnisbildschirm stehen drei Räume, getrennte Beute, Ritual und Augenhöhe in der CSV")
	var ort: Vector2i = h.platz
	await _klick("weiter")
	_kartentaste(KEY_M)
	var karte: Raumkarte = spiel.schirm.hoellenkarte._karte
	pruefe(karte.ist_pforte(ort) and karte.raum(ort).geraeumt and karte.sichtbare_funde(ort, true).is_empty()
			and karte.sichtbare_funde(ort + Vector2i.RIGHT, true).size() > 0
			and karte.sichtbare_funde(ort + 2 * Vector2i.RIGHT, true).is_empty(),
			"Am Thron sind die Pforte und nur gesehene, noch verfügbare Funde markiert")
	_kartentaste(KEY_M)
	pruefe(Spiel.abschlussbericht(welt).contains("Stockwerk 1, Reihe 4"), "Der tiefste Punkt zählt Reihen wie die Pforte ab 1")
	var daten: Dictionary = spiel._zeiten.stand().duplicate(true)
	for fall: Array in [["abstiege", 1], ["energie", NAN], ["geraeumt", -1], ["waechter_siege", 2], ["funde_zurueck", 0], ["todesursache", "imp,erz"]]:
		var falsch: Dictionary = daten.duplicate(true)
		falsch["einsaetze"][0][5][fall[0]] = fall[1]
		pruefe(not Spielzeiten.new().uebernimm(falsch, welt), "Ungültiges Messfeld %s = %s wird abgelehnt" % fall)
	var tod: Dictionary = daten.duplicate(true)
	tod["einsaetze"][0][3] = "tod"
	(tod["einsaetze"][0][5] as Dictionary).merge({"todesursache": "imp", "aufmerksamkeit_tod": 100000, "tod_im_ritual": 1})
	pruefe(Spielzeiten.new().uebernimm(tod.duplicate(true), welt), "Ein Tod mit Ursache wird geladen")
	(tod["einsaetze"][0][5] as Dictionary).erase("todesursache")
	pruefe(not Spielzeiten.new().uebernimm(tod, welt), "Ein Tod ohne Ursache wird abgelehnt")
	(daten["einsaetze"][0] as Array).pop_back()
	Spielstand.speichere(welt, _pfad, null, daten)
	var original: PackedByteArray = FileAccess.get_file_as_bytes(_pfad)
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(spiel.schirm == null and _text(spiel, "EndeText").contains("Spielzeiten")
			and FileAccess.get_file_as_bytes(_pfad) == original, "Eine zu kurze Messzeile lehnt das Spiel mit Meldung und ohne Überschreiben ab")


func _teste_pforte() -> void:
	var spiel: Spiel = await _neues_spiel(_neue_welt(), _kampf_werte)
	_druecke(spiel, ENERGIE)
	var h := spiel.einsatz as HoellenEinsatz
	for seite: int in [KampfProbe.Seite.RECHTS, KampfProbe.Seite.HINTEN, KampfProbe.Seite.HINTEN,
			KampfProbe.Seite.HINTEN, KampfProbe.Seite.HINTEN]:
		await _durch_tor(h, seite)
		await _besiege_bis(h, func() -> bool: return h.phase == HoellenEinsatz.Phase.FREI, 3.0)
	await _spiele(spiel, "erfolg")
	var ort := Vector3i(7, 4, 1)
	pruefe(spiel.welt.hoelle.pforte == ort and spiel.welt.tag_offen, "Das Ritual in Reihe 5 setzt die Pforte")
	spiel = await _neues_spiel(null, _kampf_werte)
	_druecke(spiel, "TagBeenden")
	var eingang := spiel.schirm.find_child(ENERGIE, true, false) as Button
	var pforte := spiel.schirm.find_child("Pforte", true, false) as Button
	pruefe(eingang != null and eingang.text == "Hölle, Stockwerk 1, Eingang"
			and pforte != null and pforte.text == "Hölle, Stockwerk 1, Pforte in Reihe 5",
			"Nach dem Laden stehen am nächsten Tag beide Einstiege zur Wahl")
	if pforte == null:
		return
	pforte.pressed.emit()
	h = spiel.einsatz as HoellenEinsatz
	pruefe(h != null and h._ort() == ort and h.phase == HoellenEinsatz.Phase.FREI and h.gegner.is_empty()
			and h.geraeumt == 0 and h.beute() == 0.0, "Die Pforte führt in den freien Ritualraum ohne neue Beute")
	await _durch_tor(h, KampfProbe.Seite.HINTEN)
	await _spiele(spiel, "tod")
	await _klick("weiter")
	_druecke(spiel, "TagBeenden")
	pruefe(spiel.welt.held.tode == 1 and spiel.welt.hoelle.pforte == ort and _sichtbar(spiel, "Pforte"),
			"Der Tod im nächsten Raum lässt die Pforte stehen")
	_druecke(spiel, ENERGIE)
	h = spiel.einsatz as HoellenEinsatz
	pruefe(h.platz == h.karte.start, "Auch mit Pforte ist der Eingang wählbar")
	h.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	await _besiege_bis(h, func() -> bool: return h.ausgang != null, 5.0)
	pruefe(h.ausgang != null and h.ausgang.art == "erfolg" and spiel.welt.hoelle.pforte == ort,
			"Das Ritual im Eingang lässt die Pforte stehen")


func _teste_abstieg() -> void:
	var welt: Welt = _neue_welt()
	welt.hoelle.pforte = Vector3i(6, 4, 1)
	welt.hoelle.tiefste_reihe = 4
	welt.hoelle.raeume[welt.hoelle.pforte] = Hoelle.Zustand.GERAEUMT
	var vorher: Dictionary = welt.hoelle.raeume.duplicate()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var energie: float = welt.held.energie
	_druecke(spiel, "Pforte")
	await warte(0.05)
	var h := spiel.einsatz as HoellenEinsatz
	var weg: int = h.karte.abstieg.y - h.platz.y + absi(h.karte.abstieg.x - h.platz.x)
	for i in weg:
		var richtung: int = KampfProbe.Seite.HINTEN
		if h.platz.y == h.karte.abstieg.y:
			richtung = KampfProbe.Seite.LINKS if h.platz.x > h.karte.abstieg.x else KampfProbe.Seite.RECHTS
		await _durch_tor(h, richtung)
		await _besiege_bis(h, func() -> bool: return h.phase == HoellenEinsatz.Phase.FREI, 3.0)
	var abbruch: Spielstand.Geladen = Spielstand.lade(_pfad, welt.werte)
	pruefe(h.geraeumt == weg and h.energie > 0.0 and h.funde.size() >= 1 and welt.hoelle.waechter_bis == 0
			and abbruch.welt != null and abbruch.welt.hoelle.waechter_bis == 0 and abbruch.welt.hoelle.pforte == welt.hoelle.pforte,
			"Ohne Abstieg geht beim Abbruch nur der Sieg verloren, die Pforte bleibt")
	await _durch_tor(h, KampfProbe.Seite.HINTEN)
	abbruch = Spielstand.lade(_pfad, welt.werte)
	pruefe(abbruch.welt != null and abbruch.einstieg == 1 and abbruch.abgebrochen != null and abbruch.abgebrochen.tiefe == 1
			and abbruch.welt.hoelle.stockwerk == 2 and abbruch.welt.hoelle.waechter_bis == 1
			and abbruch.welt.hoelle.pforte == Vector3i.ZERO and h.platz == h.karte.start
			and abbruch.welt.hoelle.raeume == vorher and abbruch.welt.hoelle.gruppen.is_empty(),
			"Direkt beim Abstieg sind Stockwerk, Sieg und laufender Einsatz ohne Pforte gespeichert")
	# Derselbe Stand führt einmal zum Tod im Ritual und einmal zum Abbruch.
	var stand: PackedByteArray = FileAccess.get_file_as_bytes(_pfad)
	h.werte.hoelle_aufmerksamkeit_alle = 0.1
	h.werte.hoelle_verstaerkung_abstand = 0.1
	await warte(0.2)
	var fokus: int = h.aufmerksamkeit()
	h._beginne_ritual()
	await warte(0.25)
	var hexer: Gegner = h.gegner_erzeugen(Gegner.Art.HEXER, Vector3.RIGHT, true)
	h.held.nimm_schaden(10000.0, hexer.position, 0.0, true, "zauber_einschlag", hexer)
	var csv: Array[PackedStringArray] = _csv_zeilen(welt, spiel._zeiten.kennung)
	pruefe(csv.size() == 4 and csv[1].size() == 34 and not csv[1].slice(15).has("")
			and csv[1][15] == "1" and csv[1][16] == "1" and csv[1][17].to_int() == weg
			and csv[1][25].to_int() == fokus and csv[1][26].to_int() > 0 and csv[1][27].to_int() >= 1
			and csv[1][28].to_int() > 0 and csv[1][29] == "1" and csv[1][30] == "1" and csv[1][31] == "hexer"
			and csv[1][32].to_int() == h.aufmerksamkeit() and csv[1][33] == "1",
			"Abstieg und Tod im Ritual füllen alle neuen Messspalten")
	var datei := FileAccess.open(_pfad, FileAccess.WRITE)
	datei.store_buffer(stand)
	datei.close()
	spiel = await _neues_spiel(null, _kampf_werte)
	csv = _csv_zeilen(spiel.welt, spiel._zeiten.kennung)
	pruefe(csv.size() == 4 and csv[1][13] == "1" and csv[1][15] == "1" and csv[1][22].to_float() == 1.0
			and csv[1][31] == "abbruch" and csv[1].slice(15).count("") == 16,
			"Nach Abbruch bleiben unbekannte Werte leer und der Einstieg bleibt Stockwerk 1")
	for i in 2:
		var neu: Welt = spiel.welt
		pruefe(neu != null and neu.hoelle.stockwerk == 2 and neu.tag_offen and neu.held.tode == 1
				and neu.held.energie == energie and neu.erz == 0.0 and neu.held.rucksack.is_empty()
				and neu.statistik["energie"] == 1, "Neustart %d nach Abstieg: genau ein Tod ohne Beute, Tag offen" % (i + 1))
		spiel = await _neues_spiel(null, _kampf_werte)
	_druecke(spiel, "TagBeenden")
	pruefe(spiel.schirm.find_child("Pforte", true, false) == null, "Nach Neustart und Abstieg fehlt der Pfortenknopf")
	_druecke(spiel, ENERGIE)
	h = spiel.einsatz as HoellenEinsatz
	pruefe(h.karte.stockwerk == 2 and h.platz == h.karte.start, "Neuer Einsatz am Eingang von Stockwerk 2")


## Führt den laufenden Einsatz zum festen Ausgang. Bei „erfolg“ räumt der Held in
## der Hölle einen Raum und hält dann den Kreis, bei „tod“ fällt er sofort.
func _spiele(spiel: Spiel, art: String) -> void:
	var einsatz: Einsatz = spiel.einsatz
	if art == "tod":
		var imp: Gegner = einsatz.gegner_erzeugen(Gegner.Art.IMP, einsatz.held.position + Vector3.RIGHT, true)
		einsatz.held.nimm_nahkampftreffer(imp, 1000.0, 0.0)
	else:
		var hoelle := einsatz as HoellenEinsatz
		if hoelle != null:
			if hoelle.platz == hoelle.karte.start:
				await _durch_tor(hoelle, KampfProbe.Seite.HINTEN)
			await _besiege_bis(einsatz, func() -> bool: return hoelle.phase != HoellenEinsatz.Phase.KAMPF, 10.0)
			await _klick("rueckkehr")
		einsatz.held.position = Vector3.ZERO
	await _besiege_bis(einsatz, func() -> bool: return einsatz.ausgang != null, 20.0)


func _teste_kopfmodus_pfad() -> void:
	var spiel: Spiel = (load("res://spiel/spiel.tscn") as PackedScene).instantiate()
	pruefe(DisplayServer.get_name() == "headless" and spiel.spielstand_pfad == "user://kopfmodus.spielstand",
			"Die Hauptszene verwendet im Kopfmodus standardmäßig ihren eigenen Spielstand")
	spiel.spielstand_pfad = _pfad
	var fehler: String = Spielstand.speichere(_neue_welt(), _pfad)
	var veraltet: PackedByteArray = FileAccess.get_file_as_bytes(_pfad)
	veraltet.encode_u32(Spielstand.KENNUNG.length(), Spielstand.VERSION + 1)
	var datei := FileAccess.open(_pfad, FileAccess.WRITE)
	var geschrieben: bool = datei.store_buffer(veraltet)
	datei.close()
	root.add_child(spiel)
	await process_frame
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.fuer_spiel())
	pruefe(fehler.is_empty() and geschrieben and spiel.welt != null and spiel.welt.tag == 0
			and spiel.schirm != null and spiel.schirm.visible and not _sichtbar(spiel, "Ende")
			and geladen.welt != null and _abdruck(geladen.welt) == _abdruck(spiel.welt),
			"Im Kopfmodus startet die Hauptszene trotz einer unbekannten Spielstandversion frisch und sichert die neue Welt")
	spiel.queue_free()
	await process_frame
	_entferne_spielstand()


## Die Hauptszene des Projekts ist das Spiel. Ohne Spielstand beginnt es in der Basis einer neuen Welt.
func _teste_start() -> void:
	pruefe(ProjectSettings.get_setting("application/run/main_scene") == "res://spiel/spiel.tscn",
			"Die Hauptszene des Projekts ist das Spiel")
	var spiel: Spiel = await _neues_spiel(null, _kampf_werte)
	var welt: Welt = spiel.welt
	pruefe(welt != null and welt.spieler == null and welt.tag == 0 and welt.ende.is_empty()
			and _text(spiel, "Kopf") == "Basis · Tag 1 · Seed %d" % welt.seed_wert,
			"Ohne übergebene Welt beginnt eine neue Welt ohne Bot, ihr Seed steht im Bild")
	pruefe(spiel.schirm.welt == welt and spiel.schirm.visible and spiel.einsatz == null and _einsaetze(spiel).size() == 1
			and not _sichtbar(spiel, "Ende") and not _sichtbar(spiel, "Weiter"),
			"Das Spiel beginnt im Strategie-Teil und bietet einen Einsatz an")
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.fuer_spiel())
	pruefe(geladen.welt != null and geladen.welt.seed_wert == welt.seed_wert and geladen.welt.tag == 0,
			"Die neue Welt steht sofort im Spielstand")
	var beginn: int = geladen.spielzeiten["basis_us"]
	await warte(0.1)
	spiel.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var basis_us: int = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten["basis_us"]
	pruefe((DisplayServer.get_name() == "headless" or root.has_focus()) and basis_us > beginn,
			"Nach dem Start wächst die Basiszeit von %d auf %d µs" % [beginn, basis_us])


## Happy Path: Nach Beenden und Neustart zeigt die Basis die laufende Welt am selben Tag mit denselben Zahlen.
func _teste_neustart_in_der_basis() -> void:
	var welt: Welt = _neue_welt()
	welt.erz = 10.0
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte_mit_erz)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	await _spiele(spiel, "erfolg")
	await _klick("weiter")
	var erz: float = welt.erz
	_druecke(spiel, "Ort_A2L1")
	_druecke(spiel, "MauerBauen")
	# Nach dem Neustart zeigt die Tafel wieder die aktive eigene Linie.
	_druecke(spiel, "Ort_A1L1")
	_druecke(spiel, "TagBeenden")
	_druecke(spiel, "TagBeenden")
	var texte: PackedStringArray = _texte(spiel)
	var tag: int = welt.tag
	spiel = await _neues_spiel(null, _kampf_werte)
	var geladen: Welt = spiel.welt
	pruefe(geladen != welt and geladen.seed_wert == welt.seed_wert and geladen.tag == tag and tag == 2
			and geladen.statistik == welt.statistik and geladen.rng.state == welt.rng.state,
			"Nach dem Neustart läuft dieselbe Welt am selben Tag weiter, samt dem Stand ihres Zufalls")
	pruefe(erz > 10.0 and is_equal_approx(welt.erz, erz - 10.0) and geladen.erz == welt.erz
			and geladen.front.mauern["A2L1"].stufe == 1 and geladen.front.mauern["A2L1"].zustand == 100.0,
			"Das Erz aus dem Einsatz, die Mauer und der Rest in der Basis stehen im Spielstand")
	pruefe(_texte(spiel) == texte and _text(spiel, "Kopf").contains("Tag 3 ") and spiel.schirm.visible
			and not _sichtbar(spiel, "Ende") and _text(spiel, "Meldung").is_empty(),
			"Die Basis zeigt nach dem Neustart dieselben Zahlen wie vor dem Beenden")
	_druecke(spiel, "TagBeenden")
	welt.beende_tag()
	pruefe(geladen.tag == welt.tag and _abdruck(geladen) == _abdruck(welt),
			"Die geladene Welt läuft bei gleicher Handlung weiter wie die ohne Unterbrechung")


func _teste_neustart_auf_dem_weg() -> void:
	var spiel: Spiel = await _neues_spiel(_neue_welt(), _kampf_werte)
	_druecke(spiel, "Trupp_A1L1_soldaten")
	_druecke(spiel, "Ort_Basis")
	_druecke(spiel, "Ziehen")
	spiel = await _neues_spiel(null, _kampf_werte)
	var marsch := spiel.find_child("Marsch0", true, false) as Button
	pruefe(spiel.welt.tag == 0 and spiel.welt.front.trupps[0].weg == ["A1L2", "Basis"]
			and marsch != null and marsch.text.contains("→ Basis") and marsch.text.ends_with("Ankunft Tag 3"),
			"Ein Zug zur Basis ist sofort gespeichert und nach dem Laden samt Ankunftstag sichtbar")


## Aufstieg und verteilte Punkte stehen direkt nach der Handlung im Spielstand, ohne
## Fensterschluss, und erscheinen nach einem Neustart wieder im Heldenbogen.
func _teste_heldenbogen_im_spielstand() -> void:
	var welt: Welt = _neue_welt()
	welt.held.energie = welt.held.aufstiegskosten() + 1.0
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var bogen := spiel.schirm.find_child("Heldenbogen", true, false) as Heldenbogen
	_druecke(spiel, "Ansicht")
	_druecke(spiel, "Aufsteigen")
	var held: SimHeld = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt.held
	pruefe(bogen.visible and welt.held.kraft == 1 and held.kraft == 1 and held.energie == welt.held.energie
			and held.freie_attributpunkte() == 2, "Der Aufstieg steht sofort im Spielstand, der Heldenbogen ist dabei offen")
	_druecke(spiel, "Verteilen_staerke")
	held = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt.held
	pruefe(held.attribute == {"staerke": 1, "zaehigkeit": 0, "macht": 0}, "Der erste verteilte Punkt steht sofort im Spielstand")
	_druecke(spiel, "Verteilen_zaehigkeit")
	held = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt.held
	pruefe(bogen.visible and held.attribute == {"staerke": 1, "zaehigkeit": 1, "macht": 0} and held.freie_attributpunkte() == 0,
			"Der zweite verteilte Punkt steht sofort im Spielstand")

	var vorher: Array = _abdruck(welt)
	_druecke(spiel, "Aufsteigen")
	pruefe(_text(spiel, "Meldung").begins_with("Ein Aufstieg kostet ") and _abdruck(welt) == vorher
			and _abdruck(Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt) == vorher,
			"Ein abgelehnter Aufstieg steht mit Grund im Bild, Welt und Spielstand bleiben beim alten Stand")
	_druecke(spiel, "Verteilen_macht")
	pruefe(_text(spiel, "Meldung") == "Der Held hat keinen freien Attributpunkt." and _abdruck(welt) == vorher
			and _abdruck(Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt) == vorher,
			"Ein abgelehnter Punkt steht mit Grund im Bild, Welt und Spielstand bleiben beim alten Stand")

	var texte: PackedStringArray = _texte(spiel)
	spiel = await _neues_spiel(null, _kampf_werte)
	_druecke(spiel, "Ansicht")
	pruefe(spiel.welt != welt and _abdruck(spiel.welt) == vorher and _texte(spiel) == texte
			and _text(spiel, "HeldStufe") == "Heldenstufe: 1" and _text(spiel, "HeldEnergie") == "Eigene Energie: 1,0"
			and _text(spiel, "Attribut_staerke") == "Stärke: 1 +2 Ausrüstung" and _text(spiel, "Attribut_zaehigkeit") == "Zähigkeit: 1 +2 Ausrüstung"
			and _text(spiel, "Attribut_macht") == "Macht: 0 +2 Ausrüstung" and _text(spiel, "FreiePunkte") == "Freie Attributpunkte: 0",
			"Nach dem Neustart zeigt der Heldenbogen dieselbe Stufe, Energie und dieselben Attribute")


## Regression: Das Spiel endet nach einem Tod auf dem Ergebnisbildschirm, ohne Rückkehr in die
## Basis. Nach dem Neustart zeigt die Basis den verbuchten Tod und den offenen Tag.
func _teste_neustart_nach_tod_auf_dem_ergebnis() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	await _spiele(spiel, "tod")
	pruefe(spiel.einsatz != null and spiel.einsatz.ausgang != null and _sichtbar(spiel, "Weiter") and welt.held.tode == 1,
			"Der Tod steht auf dem Ergebnisbildschirm, das Spiel endet dort")
	spiel = await _neues_spiel(null, _kampf_werte)
	var geladen: Welt = spiel.welt
	pruefe(geladen != welt and geladen.held.tode == 1 and geladen.tag == welt.tag and geladen.tag == 0
			and geladen.tag_offen and geladen.held.regeneration == 0
			and _abdruck(geladen) == _abdruck(welt),
			"Nach dem Neustart gilt der Weltstand nach dem Tod: Todeszahl und offener Tag")
	pruefe(spiel.einsatz == null and spiel.schirm.visible and _text(spiel, "Kopf").contains("Tag 1 ")
			and _text(spiel, "HeldStatus") == TAG_OFFEN
			and _einsaetze(spiel).is_empty() and _text(spiel, "Meldung").is_empty(),
			"Die Basis zeigt den offenen Tag und keinen Einsatz")


## Endet das Spiel mitten in einem Einsatz, zählt er beim Neustart als Tod (Konzept 7).
func _teste_neustart_im_einsatz() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var option: Option = spiel.einsatz.option
	spiel.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var zeiten: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	pruefe(spiel.einsatz != null and spiel.einsatz.ausgang == null and welt.tag == 0, "Der Einsatz läuft, als das Spiel endet")
	spiel = await _neues_spiel(null, _kampf_werte)
	var geladen: Welt = spiel.welt
	var vergleich: Welt = _neue_welt()
	pruefe(vergleich.fuehre_aus(option, Welt.Ausgang.new("tod")).is_empty() and geladen != null
			and geladen.held.tode == 1 and geladen.tag_offen and _abdruck(geladen) == _abdruck(vergleich),
			"Der Einsatz, in dem das Spiel endete, zählt nach dem Neustart als Tod ohne Beute")
	pruefe(spiel.einsatz == null and spiel.schirm.visible and _text(spiel, "Meldung") == "Das Spiel endete im Einsatz, er zählt als Tod."
			and _text(spiel, "HeldStatus") == TAG_OFFEN and _einsaetze(spiel).is_empty(),
			"Die Basis nennt den Grund für den Tod, einen zweiten Einsatz gibt es an diesem Tag nicht")
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(spiel.welt.held.tode == 1 and _abdruck(spiel.welt) == _abdruck(vergleich) and _text(spiel, "Meldung").is_empty(),
			"Ein weiterer Neustart verbucht den Tod nicht noch einmal")
	var fortgesetzt: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	pruefe(zeiten["einsatz_us"] > 0 and fortgesetzt["kennung"] == zeiten["kennung"]
			and fortgesetzt["einsaetze"] == [[option.art, option.tiefe, zeiten["einsatz_us"], "tod", 1,
					{"augenhoehe": welt.held.augenhoehe(), "stockwerk": 1, "todesursache": "abbruch"}]],
			"Der abgebrochene Einsatz behält seine aktive Dauer und steht nach zwei Neustarts genau einmal im Messstand")


func _teste_messpausen() -> void:
	var spiel: Spiel = await _neues_spiel(_neue_welt(), _kampf_werte)
	paused = true
	spiel.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var vorher: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	OS.delay_msec(15)
	spiel.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	paused = false
	OS.delay_msec(15)
	spiel.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var nachher: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	pruefe(nachher["basis_us"] == vorher["basis_us"], "Baumpause und Fokusverlust zählen auch bei Überlappung keine Zeit")
	spiel.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	OS.delay_msec(15)
	spiel.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	nachher = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	pruefe(nachher["basis_us"] - vorher["basis_us"] >= 10000, "Nach der Rückkehr zählt wieder echte Zeit in der Basis")
	spiel.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	var angehalten: int = spiel._zeiten.stand()["basis_us"]
	OS.delay_msec(15)
	pruefe(spiel._zeiten.stand()["basis_us"] == angehalten, "Ohne Fensterfokus ruht die Basiszeit")
	spiel.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
	OS.delay_msec(15)
	pruefe(spiel._zeiten.stand()["basis_us"] - angehalten >= 10000, "Mit Fensterfokus läuft die Basiszeit weiter")


func _teste_zeitsicherung_im_einsatz() -> void:
	var spiel: Spiel = await _neues_spiel(_neue_welt(), _kampf_werte)
	_druecke(spiel, ENERGIE)
	# Die Übernahme scheitert nach dem erfolgreichen Start eines echten Einsatzes.
	var entfernt: Error = DirAccess.remove_absolute(_pfad)
	var blockiert: Error = DirAccess.make_dir_absolute(_pfad)
	spiel.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var freigegeben: Error = DirAccess.remove_absolute(_pfad)
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(entfernt == OK and blockiert == OK and freigegeben == OK and spiel.welt.held.tode == 1
			and spiel.welt.tag_offen,
			"Eine gescheiterte Zeitsicherung beim Schließen macht den laufenden Einsatz beim Laden der Nebendatei nicht rückgängig")


func _teste_csv_schreibfehler() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.max_tage = 1
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	# Die bestehende Spielstanddatei verhindert den gleichnamigen Ausgabeordner.
	spiel.messordner_name = _pfad.get_file()
	_druecke(spiel, "TagBeenden")
	var meldung: String = _text(spiel, "EndeText")
	pruefe(welt.ende == "zeitlimit" and meldung.contains(ProjectSettings.globalize_path(_pfad) + "/welt_")
			and meldung.contains(".spielzeiten.csv"), "Bei einem CSV-Schreibfehler zeigt der Abschlussbericht den Dateipfad")
	_druecke(spiel, "NeueWelt")
	pruefe(spiel.schirm.visible and spiel.welt != welt and spiel.welt.tag == 0,
			"Nach einem CSV-Schreibfehler lässt sich die nächste Welt spielen")


## Scheitert die CSV am Ende eines Einsatzes, holt sie die Rückkehr in die Basis
## oder ein Neustart nach. Ein bleibender Fehler steht in der Basis.
func _teste_csv_nachholen() -> void:
	for neustart: bool in [false, true]:
		var spiel: Spiel = await _neues_spiel(_neue_welt(), _kampf_werte)
		_druecke(spiel, ENERGIE)
		await warte(0.05)
		spiel.messordner_name = _pfad.get_file()
		await _spiele(spiel, "tod")
		var kennung: int = spiel._zeiten.kennung
		pruefe(_text(spiel, "Weiter").contains(".spielzeiten.csv") and _csv_zeilen(spiel.welt, kennung).is_empty(),
				"Der Ergebnisbildschirm nennt den gescheiterten CSV-Export")
		if neustart:
			spiel = await _neues_spiel(null, _kampf_werte)
		else:
			await _klick("weiter")
			pruefe(_text(spiel, "Meldung").contains(".spielzeiten.csv"), "Ein bleibender CSV-Fehler steht in der Basis")
			spiel.messordner_name = _messordner
			_druecke(spiel, "TagBeenden")
		var zeilen: Array[PackedStringArray] = _csv_zeilen(spiel.welt, kennung)
		pruefe(zeilen.size() >= 4 and zeilen[1][6] == "tod" and spiel.welt.ende.is_empty()
				and not _text(spiel, "Meldung").contains(".spielzeiten.csv"),
				"Die CSV der laufenden Welt wird nachgeholt (%s)" % ("Neustart" if neustart else "Basis"))


## Die erste Linie fällt an Tag 1. Am nächsten Tag hält Seed 3 den Thron, Seed 2 verliert ihn.
func _welt_vor_endkampf(seed_wert: int) -> Welt:
	var welt := Welt.new(SimWerte.fuer_spiel(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
	welt.front.abschnitte[0].zustand = 0.1
	welt.beende_tag()
	welt.front.abschnitte[0].zustand = 0.1
	return welt


## Ein Abbruch am Abend vor dem Endkampf zählt als Tod. Der Endkampf kommt erst mit „Tag beenden“.
func _teste_neustart_vor_endkampf() -> void:
	for gehalten: bool in [false, true]:
		var fehler: String = Spielstand.speichere(_welt_vor_endkampf(3 if gehalten else 2), _pfad, Option.new("energie", -1, 1))
		var spiel: Spiel = await _neues_spiel(null, _kampf_werte)
		var welt: Welt = spiel.welt
		pruefe(fehler.is_empty() and welt != null and welt.held.tode == 1 and welt.tag == 1 and welt.tag_offen
				and welt.statistik["endkaempfe"] == 0 and not _sichtbar(spiel, "Ende")
				and _text(spiel, "Meldung") == "Das Spiel endete im Einsatz, er zählt als Tod.",
				"Ein Abbruch vor dem Endkampf zählt als Tod, der Tag bleibt offen")
		welt.profil.endkampf = 1.0 if gehalten else 0.0
		_druecke(spiel, "TagBeenden")
		pruefe(welt.tag == 2 and welt.statistik["endkaempfe"] == 1 and welt.ende.is_empty() == gehalten
				and _sichtbar(spiel, "Ende") != gehalten,
				"„Tag beenden“ bringt danach den Endkampf (%s)" % ("gehalten" if gehalten else "verloren"))


func _teste_csv_nach_endkampf() -> void:
	for gehalten: bool in [false, true]:
		var welt: Welt = _welt_vor_endkampf(3 if gehalten else 2)
		var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
		_druecke(spiel, ENERGIE)
		await _spiele(spiel, "erfolg")
		pruefe(welt.statistik["endkaempfe"] == 0 and welt.ende.is_empty() and spiel.einsatz.ausgang.art == "erfolg",
				"Der Hölleneinsatz endet vor dem Endkampf bei Seed %d" % welt.seed_wert)
		await _klick("weiter")
		welt.profil.endkampf = 1.0 if gehalten else 0.0
		_druecke(spiel, "TagBeenden")
		pruefe(welt.statistik["endkaempfe"] == 1 and welt.ende.is_empty() == gehalten,
				"Der Endkampf kommt mit „Tag beenden“ bei Seed %d" % welt.seed_wert)
		if gehalten:
			welt.werte.max_tage = welt.tag + 1
			_druecke(spiel, "TagBeenden")
		var messstand: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
		var pfad: String = "user://%s/welt_%d_%d.spielzeiten.csv" % [_messordner, welt.seed_wert, messstand["kennung"]]
		var datei := FileAccess.open(pfad, FileAccess.READ)
		var zeile: PackedStringArray = []
		if datei != null:
			datei.get_csv_line()
			zeile = datei.get_csv_line()
		pruefe(zeile.size() == 34 and zeile[0] == "einsatz" and zeile[3] == "energie" and zeile[6] == "erfolg",
				"Die CSV nennt den Ausgang des Hölleneinsatzes vor dem Endkampf: erfolg")


func _teste_verteidigung_am_letzten_tag() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.max_tage = 1
	welt.front.abschnitte[0].durchbruch_tage = welt.werte.durchbruch_dauer
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	(_einsaetze(spiel)[0] as Button).pressed.emit()
	await _spiele(spiel, "erfolg")
	var tiefe: String = str(spiel.einsatz.option.tiefe)
	pruefe(spiel.einsatz is VerteidigungsEinsatz and spiel.einsatz.ausgang.art == "erfolg"
			and welt.ende.is_empty(), "Die erfolgreiche Verteidigung am letzten Spieltag endet vor der Welt")
	await _klick("weiter")
	_druecke(spiel, "TagBeenden")
	pruefe(welt.ende == "zeitlimit" and _sichtbar(spiel, "Ende"), "Die Welt endet mit „Tag beenden“")
	_pruefe_csv(welt, [PackedStringArray(["verteidigen", tiefe, "erfolg"])], 1, 1)


func _teste_beendete_welt_ohne_messdaten() -> void:
	var welt: Welt = _neue_welt()
	welt.ende = "zeitlimit"
	var ordner: String = "user://".path_join(_messordner)
	var dateien: PackedStringArray = DirAccess.get_files_at(ordner)
	for daten: Dictionary in [{}, {"kennung": -1}]:
		pruefe(Spielstand.speichere(welt, _pfad, null, daten).is_empty(), "Beendete Welt als Teststand gesichert")
		for start in 2:
			var spiel: Spiel = await _neues_spiel(null, _kampf_werte)
			pruefe(DirAccess.get_files_at(ordner) == dateien and _sichtbar(spiel, "Ende")
					and _text(spiel, "EndeText") == Spiel.abschlussbericht(welt),
					"Start %d einer beendeten Welt ohne gültige Messdaten zeigt nur den Abschlussbericht" % (start + 1))
		_druecke(current_scene as Spiel, "NeueWelt")
		pruefe(Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten != null, "Die nächste Welt zeichnet wieder Zeiten auf")


## Fehlerfall: Ein unlesbarer Spielstand steht mit Pfad im Bild und bleibt erhalten,
## bis der Spieler eine neue Welt beginnt.
func _teste_unlesbarer_spielstand() -> void:
	var neu: String = _pfad + ".neu"
	var gesichert: String = Spielstand.speichere(_neue_welt(), _pfad)
	var verschoben: Error = DirAccess.rename_absolute(_pfad, neu)
	var nebendatei: PackedByteArray = FileAccess.get_file_as_bytes(neu)
	var kaputt: PackedByteArray = "kein Spielstand".to_utf8_buffer()
	var datei := FileAccess.open(_pfad, FileAccess.WRITE)
	datei.store_buffer(kaputt)
	datei.close()
	var spiel: Spiel = await _neues_spiel(null, _kampf_werte)
	await warte(0.1)
	pruefe(spiel.welt == null and spiel.schirm == null and _sichtbar(spiel, "Ende")
			and _text(spiel, "EndeTitel") == "Spielstand nicht geladen"
			and _text(spiel, "EndeText").contains(ProjectSettings.globalize_path(_pfad)),
			"Ein unlesbarer Spielstand steht mit seinem Pfad im Bild, eine Welt beginnt nicht von selbst")
	pruefe(gesichert.is_empty() and verschoben == OK and FileAccess.get_file_as_bytes(_pfad) == kaputt
			and FileAccess.get_file_as_bytes(neu) == nebendatei,
			"Bei einem unlesbaren Hauptstand bleiben beide Dateien erhalten, auch wenn die Nebendatei lesbar ist")
	_druecke(spiel, "NeueWelt")
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.fuer_spiel())
	pruefe(spiel.welt != null and not _sichtbar(spiel, "Ende") and spiel.schirm.visible and geladen.welt != null
			and geladen.welt.seed_wert == spiel.welt.seed_wert, "Erst „Neue Welt“ ersetzt den unlesbaren Spielstand")


func _teste_neustart_aus_nebendatei() -> void:
	var welt: Welt = _neue_welt()
	welt.beende_tag()
	var neu: String = _pfad + ".neu"
	var fehler: String = Spielstand.speichere(welt, _pfad)
	var verschoben: Error = DirAccess.rename_absolute(_pfad, neu)
	var spiel: Spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(fehler.is_empty() and verschoben == OK and spiel.welt != null and _abdruck(spiel.welt) == _abdruck(welt)
			and spiel.schirm.visible and _text(spiel, "Meldung").is_empty()
			and FileAccess.file_exists(_pfad) and not FileAccess.file_exists(neu),
			"Fehlt der Hauptstand, setzt das Spiel die Welt aus der Nebendatei fort und stellt den Hauptstand wieder her")
	_entferne_spielstand()
	var kaputt: PackedByteArray = "unvollständiger Spielstand".to_utf8_buffer()
	var datei := FileAccess.open(neu, FileAccess.WRITE)
	datei.store_buffer(kaputt)
	datei.close()
	spiel = await _neues_spiel(null, _kampf_werte)
	var meldung: String = _text(spiel, "EndeText")
	pruefe(spiel.welt == null and spiel.schirm == null and _sichtbar(spiel, "Ende")
			and meldung.contains(ProjectSettings.globalize_path(_pfad) + " fehlt")
			and meldung.contains(ProjectSettings.globalize_path(neu))
			and not FileAccess.file_exists(_pfad) and FileAccess.get_file_as_bytes(neu) == kaputt,
			"Eine unlesbare Nebendatei bleibt erhalten, die Fehlermeldung nennt beide Pfade")
	_druecke(spiel, "NeueWelt")
	pruefe(spiel.welt != null and spiel.schirm.visible and FileAccess.file_exists(_pfad) and not FileAccess.file_exists(neu),
			"Erst „Neue Welt“ ersetzt die unlesbare Nebendatei")


func _teste_speicherfehler_beim_einsatzstart() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var vorher: Array = _abdruck(welt)
	var gespeichert: PackedByteArray = FileAccess.get_file_as_bytes(_pfad)
	spiel.spielstand_pfad = _pfad + ".fehlt/welt.spielstand"
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsaetze: int = 0
	for kind: Node in spiel.get_children():
		if kind is Einsatz:
			einsaetze += 1
	pruefe(spiel.einsatz == null and einsaetze == 0 and spiel.schirm.visible and not _sichtbar(spiel, "Weiter")
			and _text(spiel, "Meldung").contains(ProjectSettings.globalize_path(spiel.spielstand_pfad + ".neu")),
			"Ein Schreibfehler verhindert den Einsatzstart, die Basis meldet den Pfad")
	pruefe(_abdruck(welt) == vorher and FileAccess.get_file_as_bytes(_pfad) == gespeichert
			and _einsaetze(spiel).size() == 1, "Welt und Spielstand bleiben beim abgewiesenen Einsatz unverändert")


func _teste_ersetzen_scheitert_beim_einsatzstart() -> void:
	var welt: Welt = _neue_welt()
	welt.beende_tag()
	var vorher: Array = _abdruck(welt)
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	# Simuliert den fehlenden Hauptstand und blockiert die Übernahme der neuen Nebendatei.
	var entfernt: Error = DirAccess.remove_absolute(_pfad)
	var blockiert: Error = DirAccess.make_dir_absolute(_pfad)
	_druecke(spiel, ENERGIE)
	var pfad: String = ProjectSettings.globalize_path(_pfad)
	var ersetzen: String = "Spielstand " + pfad + " lässt sich nicht durch " + pfad + ".neu"
	var meldung: String = _text(spiel, "Meldung")
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.fuer_spiel())
	pruefe(entfernt == OK and blockiert == OK and spiel.einsatz == null and spiel.schirm.visible
			and meldung.count(ersetzen) == 2 and meldung.contains("Der Stand vor dem Einsatz")
			and not FileAccess.file_exists(_pfad) and FileAccess.file_exists(_pfad + ".neu")
			and geladen.welt != null and geladen.abgebrochen == null and _abdruck(geladen.welt) == vorher,
			"Nach zwei gescheiterten Übernahmen meldet die Basis beide Fehler, die Nebendatei enthält nur den Stand vor dem Einsatz")
	var freigegeben: Error = DirAccess.remove_absolute(_pfad)
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(freigegeben == OK and spiel.welt != null and _abdruck(spiel.welt) == vorher
			and spiel.schirm.visible and spiel.einsatz == null and _text(spiel, "Meldung").is_empty(),
			"Beim Neustart nach dem abgewiesenen Einsatz bleiben Spieltag, Todeszahl und Regeneration unverändert")


func _teste_speicherfehler_beim_einsatzausgang() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var besitz: float = welt.held.energie + welt.erz
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var gesichert: PackedByteArray = FileAccess.get_file_as_bytes(_pfad)
	# Ein Verzeichnis blockiert nur die Nebendatei, der laufende Einsatz bleibt auf der Platte.
	var neu: String = _pfad + ".neu"
	var blockiert: Error = DirAccess.make_dir_absolute(neu)
	await _spiele(spiel, "erfolg")
	var meldung: String = _text(spiel, "Weiter")
	pruefe(blockiert == OK and spiel.einsatz != null and spiel.einsatz.ausgang != null and _sichtbar(spiel, "Weiter")
			and not spiel.schirm.visible and welt.statistik["energie"] == 1 and welt.held.tode == 0
			and welt.held.energie + welt.erz > besitz and meldung.contains(ProjectSettings.globalize_path(neu))
			and meldung.contains("Eingabetaste: zurück zur Basis und erneut sichern")
			and FileAccess.get_file_as_bytes(_pfad) == gesichert,
			"Der Ergebnisbildschirm zeigt den Schreibfehler mit Pfad und erklärt, wie erneut gesichert wird")
	DirAccess.remove_absolute(neu)
	await _klick("weiter")
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.fuer_spiel())
	pruefe(spiel.einsatz == null and spiel.schirm.visible and not _sichtbar(spiel, "Weiter")
			and _text(spiel, "Meldung").is_empty() and geladen.welt != null and geladen.abgebrochen == null
			and _abdruck(geladen.welt) == _abdruck(welt),
			"Die Rückkehr in die Basis sichert den Erfolg und entfernt die Speicherfehlermeldung")


## Fehlerfall: Nach einem Tod in der Hölle bleibt der Tag offen und der nächste Einsatz kommt am
## nächsten Tag. Ein Tod am Durchbruch kostet danach einen Tag Regeneration.
func _teste_tod_in_der_hoelle_und_am_durchbruch() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsatz := spiel.einsatz as HoellenEinsatz
	pruefe(einsatz != null and einsatz.welt == welt and einsatz.option.art == "energie" and einsatz.fehler.is_empty()
			and einsatz.phase == HoellenEinsatz.Phase.FREI and not spiel.schirm.visible and welt.tag == 0,
			"Ein gewählter Einsatz beginnt in der Welt des Spiels, der Strategie-Teil ist dabei nicht im Bild")
	await _klick("weiter")
	pruefe(spiel.einsatz == einsatz and einsatz.ausgang == null and not spiel.schirm.visible and not _sichtbar(spiel, "Weiter"),
			"Solange der Einsatz läuft, führt die Eingabetaste nicht in die Basis")
	await _spiele(spiel, "tod")
	pruefe(spiel.einsatz == einsatz and einsatz.ausgang != null and einsatz.ausgang.art == "tod" and welt.held.tode == 1
			and welt.held.regeneration == 0 and welt.tag_offen and not spiel.schirm.visible and _sichtbar(spiel, "Weiter"),
			"Nach dem Tod bleibt das Ergebnis des Einsatzes im Bild, mit dem Hinweis auf die Eingabetaste")
	await _klick("weiter")
	pruefe(spiel.einsatz == null and not is_instance_valid(einsatz) and spiel.schirm.visible and not _sichtbar(spiel, "Weiter")
			and Engine.time_scale == 1.0, "Die Eingabetaste führt zurück in den Strategie-Teil, der Einsatz ist weg")
	pruefe(_text(spiel, "HeldStatus") == TAG_OFFEN and _einsaetze(spiel).is_empty()
			and _text(spiel, "Kopf").contains("Tag 1 ") and not _sichtbar(spiel, "Ende"),
			"Der Strategie-Teil zeigt denselben Tag ohne Regeneration und bietet keinen Einsatz an")
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	_druecke(spiel, "TagBeenden")
	pruefe(welt.tag == 1 and welt.statistik["tage_regeneration"] == 0 and _einsaetze(spiel).size() >= 2
			and _text(spiel, "HeldStatus").contains("bereit"), "Schon am nächsten Tag stehen wieder Einsätze zur Wahl")
	(_einsaetze(spiel)[0] as Button).pressed.emit()
	await warte(0.05)
	var verteidigung: bool = spiel.einsatz is VerteidigungsEinsatz
	await _spiele(spiel, "tod")
	var csv: Array[PackedStringArray] = _csv_zeilen(welt, spiel._zeiten.kennung)
	pruefe(csv.size() >= 3 and csv[1][3] == "energie" and csv[1][13] == "1" and csv[1][31] == "imp"
			and csv[2][3] == "verteidigen" and csv[2][13] == "2" and csv[2][31] == "imp"
			and csv[2][15].is_empty() and csv[2][21].is_empty() and csv[2][32].is_empty(),
			"Hölle und Verteidigung behalten Spieltag und Todesursache, die Verteidigung hat keine Höllenwerte")
	await _klick("weiter")
	pruefe(verteidigung and welt.held.tode == 2 and welt.tag == 1
			and _text(spiel, "HeldStatus") == TAG_OFFEN + " Nach dem Tageswechsel regeneriert er 1 Tag.",
			"Nach dem Tod am Durchbruch kündigt die Basis die Regeneration an")
	_druecke(spiel, "TagBeenden")
	pruefe(welt.tag == 2 and _text(spiel, "HeldStatus").contains("regeneriert noch 1 Tag") and _einsaetze(spiel).is_empty(),
			"Nach dem Tageswechsel regeneriert der Held, Einsätze gibt es keine")
	var zustand: float = welt.front.abschnitte[0].zustand
	_druecke(spiel, "TagBeenden")
	pruefe(welt.tag == 3 and welt.held.regeneration == 0 and welt.statistik["tage_regeneration"] == 1
			and welt.front.abschnitte[0].zustand < zustand,
			"„Tag beenden“ lässt den Tag der Regeneration ablaufen, die Front kämpft dabei weiter")
	pruefe(_text(spiel, "HeldStatus").contains("bereit") and _einsaetze(spiel).size() >= 1,
			"Nach der Regeneration stehen wieder Einsätze zur Wahl")


## Happy Path: eine Welt mit festen Ausgängen der Einsätze vom ersten Tag bis zum Ende.
func _teste_welt_bis_zum_ende() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var gespielt: int = 0
	var verteidigt: int = 0
	var regeneriert: int = 0
	var wechsel: bool = true
	var ausgaenge: bool = true
	var erwartet: Array[PackedStringArray] = []
	var erfolge: int = 0
	var belohnt: int = 0
	var lohn: bool = true
	for runde in 500:
		if not welt.ende.is_empty():
			break
		# Die Handlungen des Strategie-Teils, die keine Zeit kosten.
		var mauer: Front.Mauer = welt.front.mauern[welt.front.abschnitte[0].ort]
		if mauer.bautage == 0 and mauer.stufe < welt.werte.mauer_kosten.size() and welt.erz >= welt.werte.mauer_kosten[mauer.stufe]:
			_druecke(spiel, "MauerBauen")
		if welt.held.regeneration > 0:
			regeneriert += 1
			_druecke(spiel, "TagBeenden")
			continue
		# Der erste angebotene Einsatz: die Verteidigung, wenn ein Durchbruch offen ist.
		(_einsaetze(spiel)[0] as Button).pressed.emit()
		await warte(0.05)
		var einsatz: Einsatz = spiel.einsatz
		if einsatz == null:
			wechsel = false
			break
		wechsel = wechsel and not spiel.schirm.visible
		var art: String = AUSGAENGE[gespielt % AUSGAENGE.size()]
		gespielt += 1
		var energie_vorher: float = welt.held.energie
		await _spiele(spiel, art)
		if einsatz is VerteidigungsEinsatz:
			verteidigt += 1
			if art == "erfolg":
				erfolge += 1
				belohnt += 1
				lohn = lohn and is_equal_approx(welt.held.energie, energie_vorher + welt.werte.verteidigung_energie)
		erwartet.append(PackedStringArray([einsatz.option.art, str(einsatz.option.tiefe), art]))
		ausgaenge = ausgaenge and einsatz.ausgang != null and einsatz.ausgang.art == art and einsatz.fehler.is_empty()
		await _klick("weiter")
		wechsel = wechsel and spiel.einsatz == null and spiel.schirm.visible and welt.tag_offen and _einsaetze(spiel).is_empty()
		if gespielt == 1:
			spiel = await _neues_spiel(null, _kampf_werte)
			welt = spiel.welt
		_druecke(spiel, "TagBeenden")
	pruefe(not welt.ende.is_empty() and welt.tag > 1 and gespielt > 1, "Die Welt läuft vom ersten Tag bis zum Ende (%s nach %d Tagen, Seed %d)" % [
			welt.ende, welt.tag, welt.seed_wert])
	pruefe(wechsel and ausgaenge, "Jeder gewählte Einsatz beginnt, meldet seinen festen Ausgang ohne Fehler und führt zurück in die Basis")
	pruefe(welt.statistik["energie"] + welt.statistik["verteidigen"] == gespielt and welt.statistik["verteidigen"] == verteidigt
			and verteidigt > 0 and verteidigt < gespielt,
			"Die Welt zählt jeden gespielten Einsatz: %d in der Hölle, %d zur Verteidigung" % [gespielt - verteidigt, verteidigt])
	pruefe(lohn and belohnt > 0, "Jede gehaltene Verteidigung bringt dem Helden die Energie aus den Werten der Welt (%d Einsätze)" % belohnt)
	pruefe(welt.held.tode > 0 and regeneriert > 0 and welt.statistik["tage_regeneration"] == regeneriert,
			"Nach Toden am Durchbruch laufen die Tage der Regeneration im Strategie-Teil ab (%d Tode, %d Tage)" % [welt.held.tode, regeneriert])
	_pruefe_csv(welt, erwartet, verteidigt, erfolge)
	pruefe(spiel.einsatz == null and spiel.schirm.visible and _sichtbar(spiel, "Ende") and _einsaetze(spiel).is_empty()
			and _text(spiel, "EndeText").contains(StrategieTeil.ENDE_TEXTE[welt.ende])
			and _text(spiel, "EndeText").contains("Spieltage: %d" % welt.tag) and _text(spiel, "Kopf").contains("Ende nach"),
			"Das Ende der Welt steht mit Grund und Spieltagen im Bild, Einsätze gibt es keine mehr")
	var bericht: String = _text(spiel, "EndeText")
	var saetze: PackedStringArray = []
	for i in welt.ursachen.size():
		saetze.append("%d. %s" % [i + 1, Spiel.URSACHEN_TEXTE[welt.ursachen[i]]])
	pruefe(welt.ende == "thron" and welt.ursachen.size() == 3 and bericht.contains("\n".join(saetze))
			and bericht.contains("ist gefallen. Die größten Ursachen:\n1. ")
			and bericht.contains("Tode des Helden: %d" % welt.held.tode) and bericht.contains("Gerettete: %d" % roundi(welt.gerettete)),
			"Der Abschlussbericht nennt Tode, Gerettete und die drei größten Ursachen nach Gewicht: %s" % [welt.ursachen])


func _pruefe_csv(welt: Welt, erwartet: Array[PackedStringArray], verteidigt: int, erfolge: int) -> void:
	var stand_daten: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	var pfad: String = "user://%s/welt_%d_%d.spielzeiten.csv" % [_messordner, welt.seed_wert, stand_daten["kennung"]]
	var datei := FileAccess.open(pfad, FileAccess.READ)
	pruefe(datei != null and not ProjectSettings.globalize_path(pfad).begins_with(ProjectSettings.globalize_path("res://")),
			"Die Welt-CSV liegt außerhalb des Projekts")
	if datei == null:
		return
	var kopf: PackedStringArray = datei.get_csv_line()
	pruefe(",".join(kopf) == "zeile,seed,ab_spieltag,art,tiefe,dauer_s,ausgang,einsaetze,verteidigungen,verteidigungen_erfolgreich,verteidigung_erfolgsquote,strategie_s,aktiv_s,spieltag,tagesart,stockwerk,abstiege,geraeumt,energie,erz,befreite,ritual_s,augenhoehe,raeumzeit_s,verstaerkungen_raum,aufmerksamkeit_ritual,verstaerkungen_ritual,gegner_max,funde_zurueck,waechter_kaempfe,waechter_siege,todesursache,aufmerksamkeit_tod,tod_im_ritual",
			"Die CSV benennt alle Einsatz-, Tages- und Weltspalten mit Zeiteinheit")
	var richtig: bool = true
	var dauer: float = 0.0
	for soll: PackedStringArray in erwartet:
		var zeile: PackedStringArray = datei.get_csv_line()
		if zeile.size() != kopf.size():
			richtig = false
			break
		richtig = richtig and zeile[0] == "einsatz" and zeile[1] == str(welt.seed_wert) and zeile[2] == "1" \
				and zeile[13].to_int() >= 1 and zeile[14].is_empty() and zeile.slice(7, 13).count("") == 6 \
				and [zeile[3], zeile[4], zeile[6]] == Array(soll) and zeile[5].to_float() > 0.0
		dauer += zeile[5].to_float()
	pruefe(richtig, "Je gespieltem Einsatz stimmen Art, Tiefe, Dauer und Ausgang in der CSV, auch über einen Neustart")
	var tage: Array[PackedStringArray] = _tageszeilen(datei, kopf.size())
	var summe: PackedStringArray = datei.get_csv_line()
	var tageszeit: float = 0.0
	var folge: bool = not tage.is_empty()
	for i in tage.size():
		tageszeit += tage[i][11].to_float()
		folge = folge and (i == 0 or tage[i][13].to_int() > tage[i - 1][13].to_int())
	pruefe(folge and summe.size() == kopf.size() and absf(tageszeit - summe[11].to_float()) < 0.00001,
			"Je besuchtem Strategietag steht eine Zeile, zusammen ergeben sie die Strategiezeit der Welt (%d Tage)" % tage.size())
	pruefe(summe.size() == kopf.size() and summe[0] == "welt" and summe[7].to_int() == erwartet.size()
			and summe[8].to_int() == verteidigt and summe[9].to_int() == erfolge
			and absf(summe[10].to_float() - float(erfolge) / verteidigt) < 0.000001
			and summe[11].to_float() > 0.0 and absf(summe[12].to_float() - summe[11].to_float() - dauer) < 0.000001
			and datei.get_position() == datei.get_length(),
			"Die Weltzeile enthält die Einsatzzahlen, die Erfolgsquote und die Summe aus Strategie- und Einsatzzeit")


## Liest die Tageszeilen bis vor die Weltzeile. Eine fehlerhafte Zeile ergibt eine leere Liste.
func _tageszeilen(datei: FileAccess, spalten: int) -> Array[PackedStringArray]:
	var tage: Array[PackedStringArray] = []
	while datei.get_position() < datei.get_length():
		var anfang: int = datei.get_position()
		var zeile: PackedStringArray = datei.get_csv_line()
		if zeile[0] != "tag":
			datei.seek(anfang)
			break
		var leer: bool = zeile.slice(15).count("") == 19
		for spalte: int in [3, 4, 5, 6, 7, 8, 9, 10, 12]:
			leer = leer and zeile[spalte].is_empty()
		if zeile.size() != spalten or not leer or zeile[14] not in [Spielzeiten.GEWOEHNLICH, Spielzeiten.STURM_ODER_DURCHBRUCH]:
			return []
		tage.append(zeile)
	return tage


## Die CSV der Welt, gelesen nach ihrem Ende. Leer, wenn sie fehlt.
func _csv_zeilen(welt: Welt, kennung: int) -> Array[PackedStringArray]:
	var zeilen: Array[PackedStringArray] = []
	var datei := FileAccess.open("user://%s/welt_%d_%d.spielzeiten.csv" % [_messordner, welt.seed_wert, kennung], FileAccess.READ)
	if datei == null:
		return zeilen
	while datei.get_position() < datei.get_length():
		zeilen.append(datei.get_csv_line())
	return zeilen


## Zeitmessung: Mehrere Befehle, eine Pause und ein Neustart am selben Strategietag
## ergeben eine einzige Tageszeile ohne die Pausenzeit.
func _teste_tageszeiten() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, "MauerBauen")
	spiel.schirm.waehle_produktion("bogenschuetzen", "A2L1")
	await warte(0.05)
	spiel.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	var vor_pause: Array = (spiel._zeiten.stand()["tage"] as Array).duplicate(true)
	OS.delay_msec(60)
	var nach_pause: Array = spiel._zeiten.stand()["tage"]
	pruefe(vor_pause.size() == 1 and vor_pause[0][0] == 1 and vor_pause[0][2] > 0 and nach_pause == vor_pause,
			"Während der Pause wächst die Zeit des Strategietags nicht")
	spiel.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
	spiel.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	spiel = await _neues_spiel(null, _kampf_werte)
	_druecke(spiel, "MauerBauen")
	await warte(0.02)
	spiel.welt.werte.max_tage = 2
	_druecke(spiel, "TagBeenden")
	await warte(0.02)
	_druecke(spiel, "TagBeenden")
	var kennung: int = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten["kennung"]
	var zeilen: Array[PackedStringArray] = _csv_zeilen(spiel.welt, kennung)
	var tage: Array[PackedStringArray] = []
	for zeile in zeilen:
		if zeile.size() == 34 and zeile[0] == "tag":
			tage.append(zeile)
	pruefe(spiel.welt.ende == "zeitlimit" and tage.size() == 2 and tage[0][13] == "1" and tage[1][13] == "2"
			and tage[0][14] == Spielzeiten.GEWOEHNLICH and tage[0][11].to_float() > vor_pause[0][2] / 1e6,
			"Die CSV hat für den ersten Strategietag genau eine Zeile über Befehle, Pause und Neustart")


## Sturm, Durchbruch und Fall eines Tages bleiben über einen Neustart im Kampfbericht.
## Der Tag danach zählt in der CSV als Tag mit neuem Sturm oder Durchbruch, ein ruhiger als gewöhnlich.
func _teste_kampfbericht_nach_neustart() -> void:
	var seed_wert: int = -1
	for kandidat in range(1, 200):
		var probe := Welt.new(SimWerte.fuer_spiel(), kandidat, "mittel", Welt.OHNE_BOT, 0)
		probe.front.abschnitte[0].aufmarsch = probe.werte.aufmarsch_max
		probe.front.abschnitte[0].zustand = 0.5
		probe.beende_tag()
		var arten: Array[String] = []
		for ereignis in probe.bericht:
			if ereignis["ort"] == "A1L1":
				arten.append(ereignis["art"])
		if arten.has("sturm") and arten.has("durchbruch") and arten.has("fall"):
			seed_wert = kandidat
			break
	var welt := Welt.new(SimWerte.fuer_spiel(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
	welt.front.abschnitte[0].aufmarsch = welt.werte.aufmarsch_max
	welt.front.abschnitte[0].zustand = 0.5
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	spiel.schirm.waehle_produktion("bogenschuetzen", "A1L2", "Dorf")
	_druecke(spiel, "TagBeenden")
	var bericht: String = _text(spiel, "Kampfbericht")
	pruefe(seed_wert > 0 and bericht.contains("Tag 1 · A1L1: Sturm mit Druck ") and bericht.contains("Tag 1 · A1L1: Durchbruch")
			and bericht.contains("Tag 1 · A1L1: Linie gefallen"), "Sturm, Durchbruch und Fall stehen im Kampfbericht (Seed %d)" % seed_wert)
	spiel = await _neues_spiel(null, _kampf_werte)
	var geladen: Welt = spiel.welt
	pruefe(bericht.contains("Tag 1 · Dorf: Siedlung hinter A1L1 verloren")
			and _text(spiel, "Kampfbericht") == bericht and geladen.bericht == welt.bericht
			and _text(spiel, "Ertrag_Dorf") == "verloren" and geladen.produktion_herkunft == "Dorf"
			and _text(spiel, "Produktion").contains("Die Produktion pausiert. Dorf ist verloren."),
			"Nach dem Neustart bleiben Dorfverlust, Kampfbericht und pausierte Herkunft sichtbar")
	geladen.werte.kern_durchbruch_chance = 0.0
	geladen.werte.max_tage = 3
	for abschnitt in geladen.front.abschnitte:
		for rolle in geladen.front.rollen:
			abschnitt.mischung[rolle] = 1.0 / geladen.front.rollen.size()
		abschnitt.aufmarsch = 0.0
		abschnitt.durchbruch_tage = 0
	_druecke(spiel, "TagBeenden")
	pruefe(geladen.bericht.is_empty() and _text(spiel, "Kampfbericht") == "Keine neuen Ereignisse seit dem letzten Tag.",
			"Ein ruhiger Folgetag leert den Bericht")
	_druecke(spiel, "TagBeenden")
	var kennung: int = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten["kennung"]
	var arten: PackedStringArray = []
	for zeile in _csv_zeilen(geladen, kennung):
		if zeile.size() == 34 and zeile[0] == "tag":
			arten.append("%s:%s" % [zeile[13], zeile[14]])
	pruefe(geladen.ende == "zeitlimit" and arten == PackedStringArray(["1:gewoehnlich", "2:sturm_oder_durchbruch", "3:gewoehnlich"]),
			"Die CSV trennt gewöhnliche Tage vom Tag, an dem der Spieler auf den Sturm reagieren kann: %s" % [arten])


## Endet die Welt nach dem Einsatz des Tages mit „Tag beenden“, zeigt die Basis das Ende. Von dort beginnt eine neue Welt.
func _teste_ende_nach_dem_einsatz_und_neue_welt() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.max_tage = 1
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	await _spiele(spiel, "erfolg")
	pruefe(welt.ende.is_empty() and spiel.einsatz != null and spiel.einsatz.ausgang != null and not _sichtbar(spiel, "Ende"),
			"Am letzten Tag zeigt der Einsatz sein Ergebnis, die Welt läuft noch")
	await _klick("weiter")
	pruefe(spiel.schirm.visible and not _sichtbar(spiel, "Ende"), "Zurück in der Basis ist der letzte Tag noch offen")
	_druecke(spiel, "TagBeenden")
	pruefe(welt.ende == "zeitlimit" and spiel.einsatz == null and spiel.schirm.visible and _sichtbar(spiel, "Ende")
			and _text(spiel, "EndeText") == "Grund: das Zeitlimit ist erreicht.\nSpieltage: 1\nTiefster Punkt: Stockwerk 1, Reihe 2\nTode des Helden: 0\nGerettete: %d\nSeed der Welt: 3"
					% roundi(welt.gerettete),
			"„Tag beenden“ bringt das Ende der Welt ins Bild")
	await _klick("weiter")
	pruefe(spiel.welt == welt and root.gui_get_focus_owner() == null,
			"Ein weiterer Druck auf die Eingabetaste beginnt keine neue Welt")
	var alter_schirm: StrategieTeil = spiel.schirm
	_druecke(spiel, "NeueWelt")
	var sofort: bool = spiel.welt != welt and not _sichtbar(spiel, "Ende")
	await process_frame
	var neue: Welt = spiel.welt
	pruefe(sofort and neue != welt and neue.spieler == null and neue.tag == 0 and neue.ende.is_empty() and welt.ende == "zeitlimit"
			and not is_instance_valid(alter_schirm) and spiel.schirm.welt == neue,
			"„Neue Welt“ beginnt eine neue Welt ohne Bot, die beendete bleibt beendet")
	pruefe(not _sichtbar(spiel, "Ende") and _text(spiel, "Kopf") == "Basis · Tag 1 · Seed %d" % neue.seed_wert
			and _einsaetze(spiel).size() == 1, "Die Basis zeigt die neue Welt ab Tag 1, das Ende ist aus dem Bild")
	var gesichert: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.fuer_spiel())
	pruefe(gesichert.welt != null and gesichert.welt.seed_wert == neue.seed_wert and gesichert.welt.ende.is_empty(),
			"„Neue Welt“ ersetzt den Spielstand der beendeten Welt")
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	pruefe(spiel.einsatz != null and spiel.einsatz.welt == neue and spiel.einsatz.fehler.is_empty() and not spiel.schirm.visible,
			"In der neuen Welt beginnen wieder Einsätze")


## Auch „Tag beenden“ kann die Welt beenden.
func _teste_ende_in_der_basis() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.max_tage = 1
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var tag_beenden := spiel.schirm.find_child("TagBeenden", true, false) as Button
	tag_beenden.grab_focus()
	pruefe(tag_beenden.has_focus(), "Vor dem Weltende hat „Tag beenden“ den Tastaturfokus")
	_druecke(spiel, "TagBeenden")
	pruefe(welt.ende == "zeitlimit" and _sichtbar(spiel, "Ende") and _text(spiel, "EndeText").contains("das Zeitlimit ist erreicht")
			and _einsaetze(spiel).is_empty(), "Endet die Welt mit „Tag beenden“, steht das Ende sofort im Bild")
	pruefe(root.gui_get_focus_owner() == null, "Beim Weltende verliert die Basis den Tastaturfokus")
	var meldung: String = _text(spiel, "Meldung")
	for taste: Key in [KEY_ENTER, KEY_SPACE, KEY_TAB, KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		var ereignis := InputEventKey.new()
		ereignis.keycode = taste
		ereignis.pressed = true
		root.push_input(ereignis)
		ereignis.pressed = false
		root.push_input(ereignis)
		var fokus: Control = root.gui_get_focus_owner()
		pruefe((fokus == null or not spiel.schirm.is_ancestor_of(fokus)) and spiel.welt == welt
				and _text(spiel, "Meldung") == meldung,
				"%s bedient beim Weltende keine Knöpfe der Basis" % OS.get_keycode_string(taste))
	_druecke(spiel, "TagBeenden")
	pruefe(_text(spiel, "Meldung") == "Die Welt ist beendet." and welt.tag == 1, "Die beendete Welt nimmt keinen weiteren Tag an")
	var bericht: String = _text(spiel, "EndeText")
	var messstand: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	var csv: String = "user://%s/welt_%d_%d.spielzeiten.csv" % [_messordner, welt.seed_wert, messstand["kennung"]]
	var datei := FileAccess.open(csv, FileAccess.READ)
	pruefe(datei != null, "Auch ohne Einsätze gibt es eine Welt-CSV")
	if datei != null:
		datei.get_csv_line()
		var tag: PackedStringArray = datei.get_csv_line()
		var summe: PackedStringArray = datei.get_csv_line()
		pruefe(tag.size() == 34 and tag[0] == "tag" and tag[13] == "1" and tag[11] == summe[11]
				and summe.size() == 34 and summe[0] == "welt" and summe[7] == "0" and summe[8] == "0"
				and summe[10].is_empty() and summe[11] == summe[12],
				"Ohne Einsätze bleibt die Verteidigungsquote offen, die Strategiezeit des einen Tags ist die gesamte aktive Spielzeit")
		datei.close()
	var original: PackedByteArray = FileAccess.get_file_as_bytes(csv)
	var nebendatei: String = csv + ".neu"
	pruefe(DirAccess.make_dir_absolute(nebendatei) == OK, "Der Test blockiert den Schreibpfad der CSV")
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(spiel.welt.ende == "zeitlimit" and _sichtbar(spiel, "Ende") and _text(spiel, "EndeText") == bericht,
			"Beim Neustart genügt die vollständige CSV auch bei blockiertem Schreibpfad")
	pruefe(DirAccess.remove_absolute(nebendatei) == OK, "Der Schreibpfad ist wieder frei")
	datei = FileAccess.open(csv, FileAccess.WRITE)
	datei.store_string("unvollständig")
	datei.close()
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(FileAccess.get_file_as_bytes(csv) == original and _text(spiel, "EndeText") == bericht,
			"Eine abweichende CSV wird beim Neustart vollständig wiederhergestellt")


## Eine Niederlage mit nur einer Ursache nennt genau diese, ohne Platzhalter.
## Für jede Ursache, die ein Abschnitt zählt, gibt es einen Satz.
func _teste_bericht_mit_einer_ursache() -> void:
	var welt: Welt = _neue_welt()
	welt.ende = "thron"
	welt.ursache = "portale"
	welt.ursachen.assign(["portale"])
	welt.front.abschnitte[1].gefallen = true
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var bericht: String = _text(spiel, "EndeText")
	pruefe(_sichtbar(spiel, "Ende")
			and bericht.contains("Abschnitt 2 ist gefallen. Die größte Ursache:\n1. %s\n\n" % Spiel.URSACHEN_TEXTE["portale"])
			and not bericht.contains("2. ") and bericht.ends_with("Seed der Welt: 3"),
			"Mit einer Ursache nennt der Bericht genau eine")
	var ohne_text: Array[String] = []
	for name_ursache: String in welt.front.abschnitte[0].ursachen:
		if not Spiel.URSACHEN_TEXTE.has(name_ursache):
			ohne_text.append(name_ursache)
	pruefe(ohne_text.is_empty() and Spiel.URSACHEN_TEXTE.size() == welt.front.abschnitte[0].ursachen.size(),
			"Jede Ursache hat einen Satz im Bericht, ohne Satz: %s" % [ohne_text])
	var mit_konter: Welt = _neue_welt()
	mit_konter.ende = "thron"
	mit_konter.ursache = "portale"
	mit_konter.ursachen.assign(["portale", "konter", "stuerme"])
	mit_konter.front.abschnitte[0].gefallen = true
	pruefe(Spiel.abschlussbericht(mit_konter).contains("Abschnitt 1 ist gefallen. Die größten Ursachen:\n1. %s\n2. %s\n3. %s\n" % [
			Spiel.URSACHEN_TEXTE["portale"], Spiel.URSACHEN_TEXTE["konter"], Spiel.URSACHEN_TEXTE["stuerme"]])
			and Spiel.URSACHEN_TEXTE["konter"].begins_with("Konter:"),
			"Gehört der Konter zu den drei größten Ursachen, nennt ihn der Abschlussbericht")


## Ein Einsatz, der nicht beginnt, lässt die Basis im Bild und nennt den Grund.
func _teste_fehlstart() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.hoelle_spalten = 0
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsaetze: int = 0
	for kind: Node in spiel.get_children():
		if kind is Einsatz:
			einsaetze += 1
	pruefe(spiel.einsatz == null and einsaetze == 0 and spiel.schirm.visible and not _sichtbar(spiel, "Weiter")
			and _text(spiel, "Meldung").begins_with("Der Einsatz beginnt nicht: ") and _text(spiel, "Meldung").contains("hoelle_spalten"),
			"Beginnt ein Einsatz nicht, bleibt die Basis im Bild und nennt den Grund")
	pruefe(welt.tag == 0 and welt.statistik["energie"] == 0 and _einsaetze(spiel).size() == 1,
			"Die Welt bleibt dabei unverändert, der Einsatz steht weiter zur Wahl")


## Der Heldenbogen zeigt die Kampfwerte, mit denen der Einsatz danach spielt. Ein
## Attribut ohne Wirkung im Kampf lässt den Einsatz nicht beginnen.
func _teste_attribute_im_einsatz() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 3
	welt.held.attribute = {"staerke": 1, "zaehigkeit": 2, "macht": 3}
	welt.abgerechnete_augenhoehe = welt.held.augenhoehe()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	var gezeigt: String = _text(spiel, "Kampfwerte")
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsatz: Einsatz = spiel.einsatz
	var werte: KampfWerte = einsatz.werte if einsatz != null else grund
	var schlaege: PackedStringArray = []
	for schaden: float in werte.schlag_schaden:
		schlaege.append(_kampfwert(schaden))
	pruefe(einsatz != null and einsatz.fehler.is_empty() and gezeigt == "\n".join(PackedStringArray([
			"Leben: %s" % _kampfwert(einsatz.held.leben), "Schlagfolge: %s Schaden" % " · ".join(schlaege),
			"Schwerer Schlag: %s bis %s Schaden" % [_kampfwert(werte.schwer_schaden_min), _kampfwert(werte.schwer_schaden_max)],
			"Glut: %s" % _kampfwert(einsatz.held.glut), "Dämonischer Stoß: %s Schaden" % _kampfwert(werte.stoss_schaden)])),
			"Der Heldenbogen zeigt die Kampfwerte, mit denen der Einsatz spielt")
	pruefe(einsatz != null and einsatz.held.leben > grund.held_leben and einsatz.held.glut > grund.glut_max
			and werte.schlag_schaden[0] > grund.schlag_schaden[0] and werte.stoss_schaden > grund.stoss_schaden,
			"Im Spiel ist der Held mit Punkten stärker als ohne (Leben %.0f, Glut %.0f)" % [einsatz.held.leben, einsatz.held.glut])

	welt = _neue_welt()
	welt.held.attribute["glueck"] = 1
	spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	pruefe(spiel.einsatz == null and spiel.schirm.visible and _text(spiel, "Meldung").begins_with("Der Einsatz beginnt nicht: ")
			and _text(spiel, "Meldung").contains("glueck") and welt.tag == 0 and welt.statistik["energie"] == 0,
			"Mit einem Attribut ohne Wirkung beginnt der Einsatz nicht, die Basis nennt das Attribut")


## Happy Path der Talente: Ein gewähltes Talent kostet einen Talentpunkt und steht
## direkt nach der Wahl im Spielstand. Nach einem Neustart zeigt der Heldenbogen
## es wieder, und es gilt im Einsatz. Eine abgelehnte Wahl ändert nichts.
func _teste_talente_im_spiel() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 5
	welt.abgerechnete_augenhoehe = welt.held.augenhoehe()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, "Ansicht")
	_druecke(spiel, "Waehlen_bollwerk")
	var held: SimHeld = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt.held
	pruefe(welt.held.talente["bollwerk"] == 1 and held.talente == {"klinge": 0, "bollwerk": 1, "hoellenmacht": 0}
			and held.freie_talentpunkte() == 1, "Das erste gewählte Talent kostet einen Talentpunkt und steht sofort im Spielstand")
	_druecke(spiel, "Waehlen_bollwerk")
	held = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt.held
	pruefe(held.talente == {"klinge": 0, "bollwerk": 2, "hoellenmacht": 0} and held.freie_talentpunkte() == 0
			and _text(spiel, "Meldung").is_empty(), "Das zweite gewählte Talent steht sofort im Spielstand")

	var vorher: Array = _abdruck(welt)
	_druecke(spiel, "Waehlen_klinge")
	pruefe(_text(spiel, "Meldung") == "Der Held hat keinen freien Talentpunkt." and _abdruck(welt) == vorher
			and _abdruck(Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt) == vorher,
			"Eine abgelehnte Wahl steht mit Grund im Bild, Welt und Spielstand bleiben beim alten Stand")

	var texte: PackedStringArray = _texte(spiel)
	spiel = await _neues_spiel(null, _kampf_werte)
	_druecke(spiel, "Ansicht")
	pruefe(spiel.welt != welt and _abdruck(spiel.welt) == vorher and _texte(spiel) == texte
			and _text(spiel, "Talent_bollwerk_1").begins_with("Gewählt: ") and _text(spiel, "Talent_bollwerk_2").begins_with("Gewählt: ")
			and _text(spiel, "Talent_bollwerk_3").begins_with("Gesperrt: ") and _text(spiel, "FreieTalentpunkte") == "Freie Talentpunkte: 0, den nächsten bringt Heldenstufe 8"
			and _text(spiel, "Kampfwerte").begins_with("Leben: %s\n" % _kampfwert(grund.held_leben * (pow(1.045, 5) * 1.04 + 1.0 / 3.0) * 1.25)),
			"Nach dem Neustart zeigt der Heldenbogen dieselben Talente und Kampfwerte")
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsatz: Einsatz = spiel.einsatz
	var werte: KampfWerte = einsatz.werte if einsatz != null else grund
	pruefe(einsatz != null and einsatz.fehler.is_empty() and is_equal_approx(einsatz.held.leben, grund.held_leben * (pow(1.045, 5) * 1.04 + 1.0 / 3.0) * 1.25)
			and werte.glutbastion_frei and werte.hoelle_heilung_nach_raum == grund.hoelle_heilung_nach_raum
			and werte.ausweichen_unverwundbar == grund.ausweichen_unverwundbar and werte.held_hieb_schaden_faktor == 1.0,
			"Nach dem Neustart gelten im Einsatz die ersten zwei Talente des Bollwerks, die weiteren nicht (Leben %.0f)" % (
			einsatz.held.leben if einsatz != null else 0.0))


## Funde im Spiel: Nach einer Rückkehr mit zwei Funden liegen beide im Rucksack
## und im Spielstand. Einen ungültigen Fund lehnt die Welt ab, und die Spielzeiten
## führen den Einsatz als „abgelehnt“, auch nach einem Neustart.
func _teste_funde_im_spiel() -> void:
	var mit_funden: Callable = func() -> KampfWerte:
		var werte: KampfWerte = _kampf_werte()
		werte.hoelle_gegenstand_chance = 1.0
		return werte
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, mit_funden)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var hoelle := spiel.einsatz as HoellenEinsatz
	await _durch_tor(hoelle, KampfProbe.Seite.HINTEN)
	await _besiege_bis(hoelle, func() -> bool: return hoelle.phase != HoellenEinsatz.Phase.KAMPF, 10.0)
	await _durch_tor(hoelle, KampfProbe.Seite.HINTEN)
	await _besiege_bis(hoelle, func() -> bool: return hoelle.phase == HoellenEinsatz.Phase.FREI and hoelle.geraeumt == 2, 10.0)
	hoelle.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	await _besiege_bis(hoelle, func() -> bool: return hoelle.ausgang != null, 20.0)
	var funde: Array[Dictionary] = hoelle.funde
	var gesichert: Welt = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt
	pruefe(hoelle.ausgang != null and hoelle.ausgang.art == "erfolg" and funde.size() == 2 and welt.held.rucksack == funde
			and gesichert != null and gesichert.held.rucksack == funde,
			"Nach einer Rückkehr mit zwei Funden liegen beide im Rucksack der Welt und im Spielstand")

	welt = _neue_welt()
	spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var vorher: Array = _abdruck(welt)
	hoelle = spiel.einsatz as HoellenEinsatz
	hoelle.funde.append({"platz": "schild", "seltenheit": "selten", "guete": 1, "boni": []})
	await _spiele(spiel, "tod")
	var zeiten: Dictionary = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).spielzeiten
	pruefe(hoelle.fehler.begins_with("Fund 1 des Ausgangs ist ungültig.") and hoelle._meldung.text == "Ausgang abgelehnt"
			and _abdruck(welt) == vorher and welt.held.rucksack.is_empty() and _sichtbar(spiel, "Weiter"),
			"Einen ungültigen Fund lehnt die Welt mit einer Meldung ab und bleibt unverändert")
	var eintrag: Array = [["energie", 1, zeiten["einsaetze"][0][2], "abgelehnt", 1, hoelle.messwerte()]]
	pruefe(zeiten["einsaetze"] == eintrag, "Die Spielzeiten führen den abgelehnten Einsatz als „abgelehnt“")
	spiel = await _neues_spiel(null, _kampf_werte)
	var neu: Dictionary = spiel._zeiten.stand()
	pruefe(spiel.welt != null and spiel.welt.held.tode == 0 and spiel.welt.tag == 0 and neu["kennung"] == zeiten["kennung"]
			and neu["einsaetze"] == eintrag and _text(spiel, "Meldung").is_empty(),
			"Nach einem Neustart übernimmt das Spiel die Spielzeiten mit dem abgelehnten Einsatz")


## Happy Path: Rechts neben dem Eingang liegt ein Offizier in Ketten. Der Held befreit ihn
## und kehrt zurück. Danach steht er am Thron auf der Karte und im Spielstand.
func _teste_offizier_im_spiel() -> void:
	var welt := Welt.new(SimWerte.fuer_spiel(), 261, "mittel", Welt.OHNE_BOT, 0)
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var hoelle := spiel.einsatz as HoellenEinsatz
	await _durch_tor(hoelle, KampfProbe.Seite.RECHTS)
	var gezeigt: bool = hoelle != null and hoelle.karte.raum(hoelle.platz).offizier
	await _spiele(spiel, "erfolg")
	var gesichert: Welt = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt
	pruefe(gezeigt and hoelle.ausgang != null and hoelle.ausgang.art == "erfolg" and hoelle.ausgang.offizier_angekommen == 1
			and welt.wartende_offiziere().size() == 1 and gesichert != null and gesichert.wartende_offiziere().size() == 1
			and hoelle._hinweis.text.contains("Offizier 1 ist befreit"),
			"Nach der Rückkehr mit dem Offizier steht er in der Welt und im Spielstand am Thron")
	await _klick("weiter")
	var marke := spiel.schirm.find_child("Offizier_1", true, false) as Button
	var basis := spiel.schirm.find_child("Ort_Basis", true, false) as Button
	pruefe(spiel.schirm.visible and marke != null and basis != null and basis.is_ancestor_of(marke),
			"Zurück in der Basis steht seine Marke am Thron auf der Karte")


## Ausrüstung im Spiel: Ein angelegter Gegenstand steht direkt nach dem Anlegen im
## Spielstand, ohne Namen. Anlegen mit ungültigem Index zeigt die Meldung der
## Welt und ändert nichts. Nach einem Neustart zeigt der Heldenbogen ihn wieder,
## und der Held beginnt den Einsatz mit dem Leben, das der Heldenbogen nennt.
func _teste_ausruestung_im_spiel() -> void:
	var grund := KampfWerte.new()
	var ruestung: Dictionary = {"platz": "ruestung", "seltenheit": "gewoehnlich", "guete": 2, "boni": [{"attribut": "zaehigkeit", "betrag": 3}]}
	var welt: Welt = _neue_welt()
	welt.held.rucksack.append(ruestung.duplicate(true))
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, "Ansicht")
	var ohne: String = _text(spiel, "Kampfwerte")
	_druecke(spiel, "Anlegen_0")
	var held: SimHeld = Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt.held
	pruefe(welt.held.plaetze["ruestung"] == ruestung and welt.held.rucksack == [Gegenstand.gewoehnlich("ruestung", 1)] and held.plaetze == welt.held.plaetze
			and held.rucksack == welt.held.rucksack and _text(spiel, "Meldung").is_empty(),
			"Der angelegte Gegenstand steht direkt nach dem Anlegen im Spielstand")
	var datei: String = FileAccess.get_file_as_bytes(_pfad).hex_encode()
	pruefe(_text(spiel, "Angelegt_ruestung") == "Angelegt: Gewöhnliche Rüstung der Güte 2" and held.plaetze["ruestung"] == ruestung
			and datei.contains("ruestung".to_utf8_buffer().hex_encode()) and not datei.contains("Rüstung".to_utf8_buffer().hex_encode())
			and not datei.contains("Güte".to_utf8_buffer().hex_encode()),
			"Der Name des Gegenstands steht im Bild, im Spielstand steht keiner")
	var gezeigt: String = _text(spiel, "Kampfwerte")
	var leben: float = grund.held_leben * (1.08 + 0.25 + 1.0 / 6.0)
	pruefe(gezeigt != ohne and gezeigt.begins_with("Leben: %s\n" % _kampfwert(leben)) and ohne.begins_with("Leben: %s\n" % _kampfwert(grund.held_leben * (1.04 + 1.0 / 3.0)))
			and gezeigt.get_slice("\n", 1) == ohne.get_slice("\n", 1),
			"Der Heldenbogen zeigt das Leben mit dem Bonus der Rüstung, der Schaden bleibt (%s)" % gezeigt.get_slice("\n", 0))

	var vorher: Array = _abdruck(welt)
	spiel.schirm.lege_an(1)
	pruefe(_text(spiel, "Meldung") == "Im Rucksack liegt kein Gegenstand an Stelle 1, er enthält 1." and _abdruck(welt) == vorher
			and _abdruck(Spielstand.lade(_pfad, SimWerte.fuer_spiel()).welt) == vorher and _text(spiel, "Kampfwerte") == gezeigt,
			"Anlegen mit ungültigem Index zeigt die Meldung der Welt, Plätze, Kampfwerte und Spielstand bleiben")

	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(spiel.welt != welt and _abdruck(spiel.welt) == vorher and _text(spiel, "Angelegt_ruestung") == "Angelegt: Gewöhnliche Rüstung der Güte 2"
			and _text(spiel, "Kampfwerte") == gezeigt, "Nach dem Neustart zeigt der Heldenbogen denselben Gegenstand und dieselben Kampfwerte")
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsatz: Einsatz = spiel.einsatz
	pruefe(einsatz != null and einsatz.fehler.is_empty() and is_equal_approx(einsatz.held.leben, leben)
			and gezeigt.begins_with("Leben: %s\n" % _kampfwert(einsatz.held.leben)),
			"Im Einsatz beginnt der Held mit dem Leben, das der Heldenbogen zeigt (%.0f)" % (einsatz.held.leben if einsatz != null else 0.0))


## Ein Kampfwert, wie der Heldenbogen ihn schreibt.
func _kampfwert(wert: float) -> String:
	return str(roundi(wert)) if is_equal_approx(wert, roundf(wert)) else ("%.1f" % wert).replace(".", ",")


## Was eine Handlung an der Welt ändern kann, samt dem Stand des Zufalls.
func _abdruck(welt: Welt) -> Array:
	var bild: Array = [welt.tag, welt.tag_offen, welt.verteidigt_ziel, welt.verteidigt_ausgang, welt.verteidigt_staerke,
			welt.ende, welt.rng.state, welt.erz,
			welt.reserve_einheiten, welt.versorgung, welt.rueckhalt, welt.gerettete, welt.statistik.duplicate(),
			welt.held.energie, welt.held.kraft, welt.held.attribute.duplicate(), welt.held.talente.duplicate(), welt.held.regeneration,
			welt.held.tode, welt.held.rucksack.duplicate(true), welt.held.plaetze.duplicate(true),
			welt.fuerst.budget, welt.kirche.reserve]
	for abschnitt in welt.front.abschnitte:
		bild.append_array([abschnitt.linie, abschnitt.zustand, abschnitt.truppen_eigen, welt.front.mauern[abschnitt.ort].bautage,
				abschnitt.aufmarsch, abschnitt.durchbruch_tage])
	return bild
