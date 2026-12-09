extends "res://tests/test_basis.gd"
## Test der Hauptszene: eine Welt vom ersten Tag bis zum Ende mit festen
## Ausgängen der Einsätze, Tod und Regeneration, Weltende und neue Welt. Der Test
## drückt die Knöpfe des Strategie-Teils und führt die Einsätze selbst zu ihrem
## Ausgang, das Spielen ersetzt er nicht.
##
## Aufruf: godot --headless --path . --fixed-fps 60 --script res://tests/test_spiel.gd

const ENERGIE: String = "energie-1"
## Die festen Ausgänge der Einsätze im Happy Path, der Reihe nach und von vorn.
const AUSGAENGE: Array[String] = ["erfolg", "erfolg", "tod"]


func _lauf() -> void:
	await _teste_start()
	await _teste_tod_fuehrt_in_die_regeneration()
	await _teste_welt_bis_zum_ende()
	await _teste_ende_im_einsatz_und_neue_welt()
	await _teste_ende_in_der_basis()
	await _teste_bericht_mit_einer_ursache()
	await _teste_fehlstart()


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


## Ohne Welt beginnt das Spiel selbst eine.
func _neues_spiel(welt: Welt, werte: Callable) -> Spiel:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var spiel: Spiel = (load("res://spiel/spiel.tscn") as PackedScene).instantiate()
	spiel.welt = welt
	spiel.neue_kampf_werte = werte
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


## Die Hauptszene des Projekts ist das Spiel. Es beginnt in der Basis einer neuen Welt.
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
