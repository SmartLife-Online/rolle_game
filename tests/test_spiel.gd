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

## Eigener Spielstand je Lauf, der des Spielers bleibt unberührt.
var _pfad: String = "user://test_spiel_%d.spielstand" % OS.get_process_id()


func _lauf() -> void:
	_entferne_spielstand()
	await _teste_kopfmodus_pfad()
	await _teste_start()
	await _teste_neustart_in_der_basis()
	await _teste_neustart_nach_tod_auf_dem_ergebnis()
	await _teste_neustart_im_einsatz()
	await _teste_neustart_nach_endkampf()
	await _teste_unlesbarer_spielstand()
	await _teste_neustart_aus_nebendatei()
	await _teste_speicherfehler_beim_einsatzstart()
	await _teste_ersetzen_scheitert_beim_einsatzstart()
	await _teste_speicherfehler_beim_einsatzausgang()
	await _teste_tod_fuehrt_in_die_regeneration()
	await _teste_welt_bis_zum_ende()
	await _teste_ende_im_einsatz_und_neue_welt()
	await _teste_ende_in_der_basis()
	await _teste_bericht_mit_einer_ursache()
	await _teste_fehlstart()
	_entferne_spielstand()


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
	werte.ritual_wellen_abstand = 0.6
	werte.verteidigung_dauer = 1.0
	werte.verteidigung_wellen_abstand = 0.6
	return werte


## Werte, mit denen die Höllentiefe nicht beginnt.
func _werte_ohne_raeume() -> KampfWerte:
	var werte: KampfWerte = _kampf_werte()
	werte.hoelle_spalten = 0
	return werte


func _neue_welt() -> Welt:
	return Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)


## Ohne Welt lädt das Spiel einen Testspielstand oder beginnt eine neue Welt.
func _neues_spiel(welt: Welt, werte: Callable) -> Spiel:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var spiel: Spiel = (load("res://spiel/spiel.tscn") as PackedScene).instantiate()
	spiel.welt = welt
	spiel.neue_kampf_werte = werte
	spiel.spielstand_pfad = _pfad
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


## Führt den laufenden Einsatz zum festen Ausgang. Bei „erfolg“ räumt der Held in
## der Hölle einen Raum und hält dann den Kreis, bei „tod“ fällt er sofort.
func _spiele(spiel: Spiel, art: String) -> void:
	var einsatz: Einsatz = spiel.einsatz
	if art == "tod":
		einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
	else:
		var hoelle := einsatz as HoellenEinsatz
		if hoelle != null:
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
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.new())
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
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.new())
	pruefe(geladen.welt != null and geladen.welt.seed_wert == welt.seed_wert and geladen.welt.tag == 0,
			"Die neue Welt steht sofort im Spielstand")


## Happy Path: Nach Beenden und Neustart zeigt die Basis die laufende Welt am selben Tag mit denselben Zahlen.
func _teste_neustart_in_der_basis() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	await _spiele(spiel, "erfolg")
	await _klick("weiter")
	_druecke(spiel, "Aufteilen")
	_druecke(spiel, "Befestigen1")
	_druecke(spiel, "TagBeenden")
	_druecke(spiel, "TagBeenden")
	var texte: PackedStringArray = _texte(spiel)
	var tag: int = welt.tag
	spiel = await _neues_spiel(null, _kampf_werte)
	var geladen: Welt = spiel.welt
	pruefe(geladen != welt and geladen.seed_wert == welt.seed_wert and geladen.tag == tag and tag == 3
			and geladen.statistik == welt.statistik and geladen.rng.state == welt.rng.state,
			"Nach dem Neustart läuft dieselbe Welt am selben Tag weiter, samt dem Stand ihres Zufalls")
	pruefe(_texte(spiel) == texte and _text(spiel, "Kopf").contains("Tag 4 ") and spiel.schirm.visible
			and not _sichtbar(spiel, "Ende") and _text(spiel, "Meldung").is_empty(),
			"Die Basis zeigt nach dem Neustart dieselben Zahlen wie vor dem Beenden")
	_druecke(spiel, "TagBeenden")
	welt.beende_tag()
	pruefe(geladen.tag == welt.tag and _abdruck(geladen) == _abdruck(welt),
			"Die geladene Welt läuft bei gleicher Handlung weiter wie die ohne Unterbrechung")


## Regression: Das Spiel endet nach einem Tod auf dem Ergebnisbildschirm, ohne Rückkehr in die
## Basis. Nach dem Neustart zeigt die Basis den verbuchten Tod, den neuen Tag und die Regeneration.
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
	pruefe(geladen != welt and geladen.held.tode == 1 and geladen.tag == welt.tag and geladen.tag == 1
			and geladen.held.regeneration == welt.held.regeneration and geladen.held.regeneration > 0
			and _abdruck(geladen) == _abdruck(welt),
			"Nach dem Neustart gilt der Weltstand nach dem Tod: Todeszahl, Spieltag und Regeneration")
	pruefe(spiel.einsatz == null and spiel.schirm.visible and _text(spiel, "Kopf").contains("Tag 2 ")
			and _text(spiel, "HeldStatus").contains("regeneriert noch %d Tag" % welt.held.regeneration)
			and _einsaetze(spiel).is_empty() and _text(spiel, "Meldung").is_empty(),
			"Die Basis zeigt den neuen Spieltag und die laufende Regeneration")


## Endet das Spiel mitten in einem Einsatz, zählt er beim Neustart als Tod (Konzept 7).
func _teste_neustart_im_einsatz() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var option: Option = spiel.einsatz.option
	pruefe(spiel.einsatz != null and spiel.einsatz.ausgang == null and welt.tag == 0, "Der Einsatz läuft, als das Spiel endet")
	spiel = await _neues_spiel(null, _kampf_werte)
	var geladen: Welt = spiel.welt
	var vergleich: Welt = _neue_welt()
	pruefe(vergleich.fuehre_aus(option, Welt.Ausgang.new("tod")).is_empty() and geladen != null
			and geladen.held.tode == 1 and geladen.held.regeneration > 0 and _abdruck(geladen) == _abdruck(vergleich),
			"Der Einsatz, in dem das Spiel endete, zählt nach dem Neustart als Tod ohne Beute")
	pruefe(spiel.einsatz == null and spiel.schirm.visible and _text(spiel, "Meldung") == "Das Spiel endete im Einsatz, er zählt als Tod."
			and _text(spiel, "HeldStatus").contains("regeneriert"), "Die Basis nennt den Grund für den Tod")
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(spiel.welt.held.tode == 1 and _abdruck(spiel.welt) == _abdruck(vergleich) and _text(spiel, "Meldung").is_empty(),
			"Ein weiterer Neustart verbucht den Tod nicht noch einmal")


func _teste_neustart_nach_endkampf() -> void:
	# Seed 2 hält den Thron, Seed 3 verliert ihn.
	for seed_wert: int in [2, 3]:
		var welt := Welt.new(SimWerte.new(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
		welt.front.abschnitte[0].linie = welt.werte.linien_je_abschnitt - 1
		welt.front.abschnitte[0].zustand = 0.1
		var fehler: String = Spielstand.speichere(welt, _pfad, Option.new("energie", -1, 1))
		var spiel: Spiel = await _neues_spiel(null, _kampf_werte)
		var gehalten: bool = seed_wert == 2
		var text: String = _text(spiel, "Meldung" if gehalten else "EndeText")
		var erwartet: String = "zum Thron zurückgerufen" if gehalten else "Die Welt ist dabei zu Ende gegangen"
		pruefe(fehler.is_empty() and spiel.welt != null and spiel.welt.held.tode == 0
				and _sichtbar(spiel, "Ende") != gehalten and text.contains(erwartet) and not text.contains("als Tod"),
				"Nach einem Abbruch am Thron nennt das Spiel den Ausgang (%s)" % erwartet)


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
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.new())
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
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.new())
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
			and welt.beute_unaufgeteilt > 0.0 and meldung.contains(ProjectSettings.globalize_path(neu))
			and meldung.contains("Eingabetaste: zurück zur Basis und erneut sichern")
			and FileAccess.get_file_as_bytes(_pfad) == gesichert,
			"Der Ergebnisbildschirm zeigt den Schreibfehler mit Pfad und erklärt, wie erneut gesichert wird")
	DirAccess.remove_absolute(neu)
	await _klick("weiter")
	var geladen: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.new())
	pruefe(spiel.einsatz == null and spiel.schirm.visible and not _sichtbar(spiel, "Weiter")
			and _text(spiel, "Meldung").is_empty() and geladen.welt != null and geladen.abgebrochen == null
			and _abdruck(geladen.welt) == _abdruck(welt),
			"Die Rückkehr in die Basis sichert den Erfolg und entfernt die Speicherfehlermeldung")


## Fehlerfall: Der Tod im Einsatz führt in den Strategie-Teil mit laufender Regeneration.
func _teste_tod_fuehrt_in_die_regeneration() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsatz := spiel.einsatz as HoellenEinsatz
	pruefe(einsatz != null and einsatz.welt == welt and einsatz.option.art == "energie" and einsatz.fehler.is_empty()
			and einsatz.phase == HoellenEinsatz.Phase.KAMPF and not spiel.schirm.visible and welt.tag == 0,
			"Ein gewählter Einsatz beginnt in der Welt des Spiels, der Strategie-Teil ist dabei nicht im Bild")
	await _klick("weiter")
	pruefe(spiel.einsatz == einsatz and einsatz.ausgang == null and not spiel.schirm.visible and not _sichtbar(spiel, "Weiter"),
			"Solange der Einsatz läuft, führt die Eingabetaste nicht in die Basis")
	await _spiele(spiel, "tod")
	pruefe(spiel.einsatz == einsatz and einsatz.ausgang != null and einsatz.ausgang.art == "tod" and welt.held.tode == 1
			and welt.held.regeneration == welt.werte.tod_regeneration[1] and not spiel.schirm.visible and _sichtbar(spiel, "Weiter"),
			"Nach dem Tod bleibt das Ergebnis des Einsatzes im Bild, mit dem Hinweis auf die Eingabetaste")
	await _klick("weiter")
	pruefe(spiel.einsatz == null and not is_instance_valid(einsatz) and spiel.schirm.visible and not _sichtbar(spiel, "Weiter")
			and Engine.time_scale == 1.0, "Die Eingabetaste führt zurück in den Strategie-Teil, der Einsatz ist weg")
	pruefe(_text(spiel, "HeldStatus").contains("regeneriert noch 1 Tag") and _einsaetze(spiel).is_empty()
			and _text(spiel, "Kopf").contains("Tag 2 ") and not _sichtbar(spiel, "Ende"),
			"Der Strategie-Teil zeigt den neuen Tag und die Regeneration und bietet keinen Einsatz an")
	var zustand: float = welt.front.abschnitte[0].zustand
	_druecke(spiel, "TagBeenden")
	pruefe(welt.tag == 2 and welt.held.regeneration == 0 and welt.statistik["tage_regeneration"] == 1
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
	for runde in 500:
		if not welt.ende.is_empty():
			break
		# Die Handlungen des Strategie-Teils, die keine Zeit kosten.
		if welt.beute_unaufgeteilt > 0.0:
			_druecke(spiel, "Aufteilen")
		if welt.energie_front > 0.0:
			_druecke(spiel, "Befestigen0")
		if welt.reserve_einheiten > 0:
			_druecke(spiel, "Zuweisen0")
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
		if einsatz is VerteidigungsEinsatz:
			verteidigt += 1
		await _spiele(spiel, art)
		ausgaenge = ausgaenge and einsatz.ausgang != null and einsatz.ausgang.art == art and einsatz.fehler.is_empty()
		await _klick("weiter")
		wechsel = wechsel and spiel.einsatz == null and spiel.schirm.visible
	pruefe(not welt.ende.is_empty() and welt.tag > 1 and gespielt > 1, "Die Welt läuft vom ersten Tag bis zum Ende (%s nach %d Tagen, Seed %d)" % [
			welt.ende, welt.tag, welt.seed_wert])
	pruefe(wechsel and ausgaenge, "Jeder gewählte Einsatz beginnt, meldet seinen festen Ausgang ohne Fehler und führt zurück in die Basis")
	pruefe(welt.statistik["energie"] + welt.statistik["verteidigen"] == gespielt and welt.statistik["verteidigen"] == verteidigt
			and verteidigt > 0 and verteidigt < gespielt,
			"Die Welt zählt jeden gespielten Einsatz: %d in der Hölle, %d zur Verteidigung" % [gespielt - verteidigt, verteidigt])
	pruefe(welt.held.tode > 0 and regeneriert > 0 and welt.statistik["tage_regeneration"] == regeneriert,
			"Nach jedem Tod laufen die Tage der Regeneration im Strategie-Teil ab (%d Tode, %d Tage)" % [welt.held.tode, regeneriert])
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


## Endet die Welt am Tag eines Einsatzes, zeigt die Basis danach das Ende. Von dort beginnt eine neue Welt.
func _teste_ende_im_einsatz_und_neue_welt() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.max_tage = 1
	var spiel: Spiel = await _neues_spiel(welt, _kampf_werte)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	await _spiele(spiel, "erfolg")
	pruefe(welt.ende == "zeitlimit" and spiel.einsatz != null and spiel.einsatz.ausgang != null and not _sichtbar(spiel, "Ende"),
			"Endet die Welt am Tag des Einsatzes, zeigt zuerst der Einsatz sein Ergebnis")
	await _klick("weiter")
	pruefe(spiel.einsatz == null and spiel.schirm.visible and _sichtbar(spiel, "Ende")
			and _text(spiel, "EndeText") == "Grund: das Zeitlimit ist erreicht.\nSpieltage: 1\nTode des Helden: 0\nGerettete: %d\nSeed der Welt: 3"
					% roundi(welt.gerettete),
			"Zurück in der Basis steht das Ende der Welt im Bild")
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
	var gesichert: Spielstand.Geladen = Spielstand.lade(_pfad, SimWerte.new())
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
	var regler := spiel.schirm.find_child("AnteilFront", true, false) as HSlider
	var anteil: float = regler.value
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
				and _text(spiel, "Meldung") == meldung and regler.value == anteil,
				"%s bedient beim Weltende weder Knöpfe noch Regler der Basis" % OS.get_keycode_string(taste))
	_druecke(spiel, "TagBeenden")
	pruefe(_text(spiel, "Meldung") == "Die Welt ist beendet." and welt.tag == 1, "Die beendete Welt nimmt keinen weiteren Tag an")
	var bericht: String = _text(spiel, "EndeText")
	spiel = await _neues_spiel(null, _kampf_werte)
	pruefe(spiel.welt.ende == "zeitlimit" and _sichtbar(spiel, "Ende") and _text(spiel, "EndeText") == bericht,
			"Nach einem Neustart steht die beendete Welt mit ihrem Abschlussbericht im Bild")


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


## Ein Einsatz, der nicht beginnt, lässt die Basis im Bild und nennt den Grund.
func _teste_fehlstart() -> void:
	var welt: Welt = _neue_welt()
	var spiel: Spiel = await _neues_spiel(welt, _werte_ohne_raeume)
	_druecke(spiel, ENERGIE)
	await warte(0.05)
	var einsaetze: int = 0
	for kind: Node in spiel.get_children():
		if kind is Einsatz:
			einsaetze += 1
	pruefe(spiel.einsatz == null and einsaetze == 0 and spiel.schirm.visible and not _sichtbar(spiel, "Weiter")
			and _text(spiel, "Meldung").begins_with("Der Einsatz beginnt nicht: ") and _text(spiel, "Meldung").contains("Raumkarte ist leer"),
			"Beginnt ein Einsatz nicht, bleibt die Basis im Bild und nennt den Grund")
	pruefe(welt.tag == 0 and welt.statistik["energie"] == 0 and _einsaetze(spiel).size() == 1,
			"Die Welt bleibt dabei unverändert, der Einsatz steht weiter zur Wahl")


## Was eine Handlung an der Welt ändern kann, samt dem Stand des Zufalls.
func _abdruck(welt: Welt) -> Array:
	var bild: Array = [welt.tag, welt.ende, welt.rng.state, welt.energie_front, welt.beute_unaufgeteilt,
			welt.reserve_einheiten, welt.versorgung, welt.rueckhalt, welt.gerettete, welt.statistik.duplicate(),
			welt.held.energie, welt.held.kraft, welt.held.regeneration, welt.held.tode, welt.fuerst.budget, welt.kirche.reserve]
	for abschnitt in welt.front.abschnitte:
		bild.append_array([abschnitt.linie, abschnitt.zustand, abschnitt.truppen_eigen, abschnitt.befestigung,
				abschnitt.aufmarsch, abschnitt.durchbruch_tage])
	return bild
