extends "res://tests/test_basis.gd"
## Tests des Zahlenmodells: Nachstellbarkeit, Ende jeder Welt, die Regeln mit
## eindeutigem Ausgang und der Aufruf von sim/lauf.gd samt Fehlerfällen.
##
## Aufruf: godot --headless --path . --script res://tests/test_sim.gd

const Lauf := preload("res://sim/lauf.gd")


func _lauf() -> void:
	_teste_gleicher_seed_gleiche_welt()
	_teste_jede_welt_endet()
	_teste_ohne_held_faellt_die_front()
	_teste_verteidigung_schliesst_durchbruch()
	_teste_tod_in_der_hoelle()
	_teste_befreite()
	_teste_karte()
	_teste_marsch()
	_teste_gleichzeitige_faelle()
	_teste_rueckmarsch_laden()
	_teste_berechnete_werte()
	_teste_rueckzug()
	_teste_verlegen()
	_teste_marsch_laden()
	_teste_von_aussen_bis_zum_ende()
	_teste_von_aussen_wie_bot()
	_teste_aktionen_von_aussen()
	_teste_energie_aus_verteidigung()
	_teste_heldenstufen()
	_teste_talente()
	_teste_gegenstaende()
	_teste_ausruestung()
	_teste_funde_von_aussen()
	_teste_gegenstaende_im_bot_lauf()
	_teste_fehler_von_aussen()
	_teste_prognose_spanne()
	_teste_ursachen()
	_teste_feste_ursachen()
	_teste_setze()
	_teste_spielstand_von_aussen()
	_teste_spielstand_bot()
	_teste_spielstand_vollstaendig()
	_teste_spielstand_abbruch_im_einsatz()
	_teste_spielstand_abbruch_am_thron()
	_teste_spielstand_nebendatei()
	_teste_spielstand_fehler()
	_teste_aufruf()


func _teste_karte() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	var start: Array[Trupp] = welt.trupps_in("A1L1")
	var gleich: bool = start.size() == 9
	for trupp in start:
		gleich = gleich and trupp.tempo == 1.0 and trupp.staerke == 100.0 / 9
	pruefe(gleich and is_equal_approx(welt.front.abschnitte[0].truppen_eigen, 100.0),
			"Neun gleich starke Trupps an der ersten eigenen Linie")
	var direkt: Array[String] = welt.front.weg("A1L1", "A3L1")
	welt._linien_fallen([welt.front.abschnitte[1]])
	var umweg: Array[String] = welt.front.weg("A1L1", "A3L1")
	pruefe(Trupp.reisezeit(werte, "A1L1", direkt, 1.0) == 4 and Trupp.reisezeit(werte, "A1L1", umweg, 1.0) == 6
			and not "A2L1" in umweg, "Ohne mittlere Vorderlinie dauert der Weg sechs statt vier Tage")
	for ziel: String in ["A2L1", "Aufmarsch1", "Portal1", "Unbekannt", "A1L1"]:
		pruefe(_abgelehnt(welt, welt.ziehe.bind(start, ziel)), "Ungültiges Ziel %s lässt alle Trupps stehen" % ziel)
	var fremd: Array[Trupp] = [start[1], Front.new(werte).trupps[0]]
	var doppelt: Array[Trupp] = [start[1], start[1]]
	var getrennt: Array[Trupp] = [start[1], welt.front.trupps[-1]]
	pruefe(_abgelehnt(welt, welt.ziehe.bind(fremd, "A3L1")) and _abgelehnt(welt, welt.ziehe.bind(doppelt, "A3L1")),
			"Ein fremder oder doppelter Trupp macht den ganzen Zug ungültig")
	start[0].tempo = 0.0
	pruefe(_abgelehnt(welt, welt.ziehe.bind(start, "A3L1")) and _abgelehnt(welt, welt.ziehe.bind(getrennt, "A3L1")),
			"Ungültiges Tempo und verschiedene Startorte werden ohne Änderung abgelehnt")
	start[0].tempo = 1.0
	pruefe(not werte.setze("abschnitte=4").is_empty() and not werte.setze("linien_je_abschnitt=3").is_empty()
			and not werte.setze("einheit_staerke=-1").is_empty(), "Die feste Karte und positive Stärke gelten auch für --setze")
	werte.nachbarn["A1L1"].clear()
	pruefe(_abgelehnt(welt, welt.ziehe.bind(start, "A3L1")), "Auch ein gehaltenes Ziel muss erreichbar sein")
	var ohne := SimWerte.new()
	pruefe("reisezeit" in Lauf.ABSCHALTBAR and ohne.schalte_ab("reisezeit") and ohne.bot_verlegt
			and ohne.setze("bot_verlegt=false").is_empty() and not ohne.bot_verlegt, "Reisezeit und Bot-Verlegung getrennt abschaltbar")
	var sofort := Welt.new(ohne, 1, "mittel", Welt.OHNE_BOT, 0)
	pruefe(sofort.ziehe(sofort.trupps_in("A1L1"), "A3L1").is_empty() and sofort.trupps_in("A3L1").size() == 9
			and sofort.tag == 0, "Ohne Reisezeit wechseln alle neun sofort den Ort")


func _teste_marsch() -> void:
	var werte := SimWerte.new()
	werte.verschleiss_truppen = 0.0
	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	var normal := Trupp.new(SimWerte.BASIS, werte.einheit_staerke)
	var schnell := Trupp.new(SimWerte.BASIS, werte.einheit_staerke)
	schnell.tempo = 2.0
	welt.front.trupps.append_array([normal, schnell])
	var ziel: Front.Abschnitt = welt.front.abschnitte[1]
	pruefe(welt.ziehe(welt.trupps_in(SimWerte.BASIS), ziel.ort).is_empty() and welt.tag == 0
			and normal.resttage(werte) == 3 and schnell.resttage(werte) == 2, "Nur die gesamte Reisezeit wird aufgerundet")
	var gemischt: Array[Trupp] = [welt.front.trupps[0], normal]
	pruefe(_abgelehnt(welt, welt.ziehe.bind(gemischt, "A3L1")), "Kein Teilzug bei einem bereits reisenden Trupp")
	welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("erfolg"))
	pruefe(normal.marsch_tage == 1 and ziel.truppen_eigen == 0.0, "Auch während des Einsatzes vergeht ein Marschtag")
	welt.beende_tag()
	pruefe(schnell.steht_in(ziel.ort) and ziel.truppen_eigen == 12.0, "Am zweiten Tag zählt nur der schnelle Trupp")
	welt.beende_tag()
	pruefe(normal.steht_in(ziel.ort) and ziel.truppen_eigen == 24.0, "Am dritten Tag zählen beide Trupps")
	var halt := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	halt._neuer_trupp(12.0)
	halt.weise_zu(1)
	var reisend: Trupp = halt.front.trupps[-1]
	halt.front.abschnitte[1].zustand = 0.1
	halt.beende_tag()
	pruefe(reisend.weg == ["A2L2"] and reisend.resttage(werte) == 1 and halt.trupps_in("A2L2").size() == 1,
			"Nach einem Tag fällt das Ziel, nur Flüchtlinge stehen sofort an Linie 2")
	halt.beende_tag()
	pruefe(reisend.steht_in("A2L2") and halt.trupps_in("A2L2").size() == 2, "Am zweiten Tag hält der Trupp an Linie 2")
	var quer: Trupp = welt.front.trupps[0]
	welt.ziehe([quer], "A3L1")
	welt.beende_tag()
	welt._linien_fallen([ziel])
	pruefe(not quer.steht_in("A1L1") and quer.resttage(werte) == 1,
			"Ein gesperrter Durchgang kostet einen Tag für den Weg zurück")
	welt.beende_tag()
	pruefe(quer.steht_in("A1L1"), "Nach dem Rückmarsch steht der Trupp wieder am Start")
	var gekuerzt := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	var weiter: Trupp = gekuerzt.front.trupps[0]
	gekuerzt.ziehe([weiter], "A3L1")
	gekuerzt.beende_tag()
	gekuerzt._linien_fallen([gekuerzt.front.abschnitte[2]])
	pruefe(weiter.weg == ["A2L1"] and weiter.resttage(werte) == 1, "Ein gekürzter Weg behält den Fortschritt zum Halt")


func _teste_gleichzeitige_faelle() -> void:
	for start: int in [2, 0]:
		var welt := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
		var von: Front.Abschnitt = welt.front.abschnitte[start]
		var trupp := Trupp.new(von.ort, 12.0)
		var auswahl: Array[Trupp] = [trupp]
		welt.front.trupps.append(trupp)
		var ziel: String = welt.front.abschnitte[2 - start].ort
		pruefe(welt.ziehe([trupp], ziel).is_empty(), "Quermarsch von %s nach %s" % [von.ort, ziel])
		von.zustand = 0.1
		welt.front.abschnitte[1].zustand = 0.1
		welt.beende_tag()
		pruefe(trupp.staerke == 12.0 and trupp.resttage(welt.werte) == 2 and not trupp.steht_in(von.ort)
				and trupp.zielort() == von.ort and _abgelehnt(welt, welt.ziehe.bind(auswahl, SimWerte.BASIS)),
				"Start und Durchgang fallen zusammen, 12 Stärke bleiben zwei Tage unterwegs (Abschnitt %d)" % (start + 1))
		welt.beende_tag()
		pruefe(not trupp.steht_in(von.ort) and trupp.resttage(welt.werte) == 1 and trupp.staerke == 12.0,
				"Der Weg vom gefallenen Start zur hinteren Linie kostet einen weiteren Tag")
		welt.beende_tag()
		pruefe(trupp.steht_in(von.ort) and trupp.staerke > 9.0 and trupp.staerke < 12.0,
				"Erst am Ankunftstag kämpft der Trupp an %s" % von.ort)


func _teste_rueckmarsch_laden() -> void:
	var pfad: String = _spielstand_pfad("rueckmarsch")
	for umgekehrt: bool in [false, true]:
		var welt := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
		var trupp := Trupp.new("A3L1", 12.0)
		trupp.tempo = 0.75
		welt.front.trupps.append(trupp)
		welt.ziehe([trupp], "A1L1")
		welt.beende_tag()
		var faelle: Array[Front.Abschnitt] = [welt.front.abschnitte[1], welt.front.abschnitte[2]]
		if umgekehrt:
			faelle.reverse()
		welt._linien_fallen(faelle)
		pruefe(trupp.zielort() == "A3L2" and trupp.staerke == 12.0 and trupp.rueckweg == 0.75
				and trupp.resttage(welt.werte) == 3, "Beide Reihenfolgen ergeben 1,75 Wegtage bei Tempo 0,75")
		welt.beende_tag()
		var geladen: Welt = _gesichert_und_geladen(welt, pfad)
		var gleich: bool = geladen != null and _abdruck(welt) == _abdruck(geladen)
		for i in 2:
			if not gleich:
				break
			welt.beende_tag()
			geladen.beende_tag()
			gleich = _abdruck(welt) == _abdruck(geladen)
		pruefe(gleich and trupp.steht_in("A3L2"), "Geladener Rückmarsch endet am selben Tag mit gleicher Stärke")
		var echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
		var daten: Dictionary = bytes_to_var(echt.slice(Spielstand.KENNUNG.length() + 8))
		var eintrag: Dictionary = daten["front"]["trupps"][welt.front.trupps.find(trupp)]
		if umgekehrt:
			eintrag["rueckweg"] = 0.5
		else:
			(eintrag["weg"] as Array).clear()
		var datei := FileAccess.open(pfad, FileAccess.WRITE)
		datei.store_buffer(_mit_spielstand_daten(echt, daten))
		datei.close()
		var falsch: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
		if umgekehrt:
			pruefe(falsch.welt == null and "Strecke des Rückmarschs" in falsch.fehler,
					"Der gespeicherte Rückweg muss zu Tempo und Marschtagen passen")
		else:
			pruefe(falsch.welt == null and "A3L1" in falsch.fehler, "Ein Rückmarsch darf nicht am gefallenen Start enden")
	var quer := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
	var reisend: Trupp = quer.front.trupps[0]
	quer.ziehe([reisend], "A3L1")
	quer.beende_tag()
	quer.beende_tag()
	quer.front.abschnitte[2].zustand = 0.1
	quer.beende_tag()
	var stand: Welt = _gesichert_und_geladen(quer, pfad)
	pruefe(stand != null and _abdruck(stand) == _abdruck(quer) and reisend.zielort() == "A2L1"
			and reisend.resttage(quer.werte) == 1 and not reisend.steht_in("A2L1"),
			"Nach drei Wegtagen liegt der letzte gehaltene Durchgang einen Tag zurück")
	_entferne(pfad)


class Schreibfehler extends Logger:
	var texte: PackedStringArray = []

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_ERROR:
			texte.append(code + " " + rationale)


func _teste_berechnete_werte() -> void:
	var welt := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
	var vorher: Array = _abdruck(welt)
	var fehler := Schreibfehler.new()
	OS.add_logger(fehler)
	welt.front.abschnitte[0].truppen_eigen += 10.0
	welt.reserve_einheiten = 1
	OS.remove_logger(fehler)
	pruefe(_abdruck(welt) == vorher and fehler.texte.size() == 2
			and "truppen_eigen" in fehler.texte[0] and "reserve_einheiten" in fehler.texte[1],
			"Schreibversuche auf berechnete Truppenstärke und Reserve melden beide Fehler und ändern nichts")


func _teste_rueckzug() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	var ort: Front.Abschnitt = welt.front.abschnitte[1]
	var angekommen: Trupp = welt.front.trupps[0]
	var dahinter: Trupp = welt.front.trupps[1]
	dahinter.ort = "A2L2"
	welt.ziehe([angekommen], ort.ort)
	welt.beende_tag()
	var vorher: float = angekommen.staerke
	ort.zustand = 0.1
	welt.beende_tag()
	pruefe(angekommen.steht_in("A2L2") and angekommen.staerke < vorher * 0.75
			and angekommen.staerke > vorher * 0.7 and dahinter.staerke == vorher,
			"Am Falltag angekommen trägt der Trupp Verschleiß und Rückzug, die hintere Linie bleibt verschont")
	var klein := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	klein.front.trupps.clear()
	var rest := Trupp.new("A1L1", 2.0)
	klein.front.trupps.append(rest)
	var abschnitt: Front.Abschnitt = klein.front.abschnitte[0]
	abschnitt.truppen_kirche = 2.0
	klein.front.schlacht(85.0, 85.0, 1.0, klein.rng)
	klein._linien_fallen([abschnitt])
	pruefe(rest.staerke == 0.0 and not rest in klein.front.trupps and abschnitt.truppen_kirche == 0.0
			and abschnitt.truppen_eigen == 15.0, "Druck 85 gegen 4 reibt beide Seiten auf, nur die Flüchtlinge bleiben")
	var thron := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	abschnitt = thron.front.abschnitte[0]
	thron._linien_fallen([abschnitt])
	abschnitt.befestigung = 30.0
	abschnitt.zustand = 0.1
	werte.verschleiss_truppen = 0.0
	vorher = abschnitt.truppen_eigen
	thron.beende_tag()
	thron._neuer_trupp(12.0)
	pruefe(thron.ende.is_empty() and abschnitt.wiederhergestellt and abschnitt.befestigung == 0.0
			and abschnitt.truppen_eigen == vorher and thron.weise_zu(0).is_empty() and not thron.front.gehalten("A1L1"),
			"Gewonnener Endkampf stellt nur Linie 2 als Ziel wieder her, ohne Rückzugsverlust")
	var verloren: float = thron.verlorene
	var gefangen: float = thron.gefangene
	thron._linien_fallen([abschnitt])
	pruefe(thron.verlorene == verloren and thron.gefangene == gefangen, "Kein zweiter Verlust bereits verlorener Menschen")


func _teste_verlegen() -> void:
	for tage: int in [2, 3]:
		var welt := Welt.new(SimWerte.new(), 1, "mittel", "gemischt", 0)
		welt.front.abschnitte[0].befestigung = 50.0
		var ziel: Front.Abschnitt = welt.front.abschnitte[1]
		ziel.zustand = (tage - 0.5) * welt.front.verlust(85.0, 100.0)
		welt.spieler.verwalte(welt)
		pruefe(welt.trupps_in("A1L1").size() == (8 if tage == 3 else 9)
				and (tage == 2 or welt.front.trupps[0].weg == ["A2L1"]),
				"Bot verlegt genau einen Trupp nur vor dem erwarteten Fall in %d Tagen" % tage)
	var gleich := Welt.new(SimWerte.new(), 1, "mittel", "gemischt", 0)
	gleich.front.abschnitte[1].befestigung = 500.0
	gleich.front.abschnitte[2].befestigung = 500.0
	gleich.front.trupps.append(Trupp.new("A3L1", 12.0))
	gleich.front.trupps.append(Trupp.new("A3L1", 12.0))
	gleich.spieler.verwalte(gleich)
	pruefe(gleich.spieler._prognose[1] == 60 and gleich.spieler._prognose[2] == 60
			and gleich.trupps_in("A3L1").size() == 1 and gleich.front.trupps[-2].weg == ["A2L1", "A1L1"],
			"Bei gleicher längster Prognose verlegt der Bot aus der zweiten Quelle genau einen Trupp")
	var bot := Welt.new(SimWerte.new(), 2, "mittel", "gemischt", 0)
	bot.werte.bot_verlegt = false
	var linie: Front.Abschnitt = bot.front.abschnitte[0]
	bot._linien_fallen([linie])
	var zurueck := Trupp.new(SimWerte.BASIS, 12.0)
	bot.front.trupps.append(zurueck)
	bot.weise_zu(0)
	linie.zustand = 0.1
	bot.beende_tag()
	pruefe(bot.ende.is_empty() and linie.wiederhergestellt and bot.reserve_einheiten == 0,
			"Nach einem gewonnenen Endkampf ist der Trupp noch auf dem Weg zurück zur Basis")
	bot.beende_tag()
	var knapp: Front.Abschnitt = bot.spieler.zuweisung(bot)
	pruefe(zurueck.steht_in(SimWerte.BASIS), "Der Rückkehrer ist wieder verfügbar")
	bot.spieler.verwalte(bot)
	pruefe(not zurueck.weg.is_empty() and zurueck.weg[-1] == knapp.ort and bot.reserve_einheiten == 0,
			"Der Bot weist den Rückkehrer wie einen neuen Trupp zu, auch ohne Verlegungen")


func _teste_marsch_laden() -> void:
	var pfad: String = _spielstand_pfad("marsch")
	var welt := Welt.new(SimWerte.new(), 4, "mittel", Welt.OHNE_BOT, 0)
	welt._neuer_trupp(12.0)
	welt.weise_zu(1)
	welt.beende_tag()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	var gleich: bool = geladen != null and _abdruck(welt) == _abdruck(geladen)
	if gleich:
		var trupp: Trupp = geladen.front.trupps[-1]
		gleich = trupp.weg == ["A2L2", "A2L1"] and geladen.tag + trupp.resttage(geladen.werte) == 3
		for i in 2:
			welt.beende_tag()
			geladen.beende_tag()
			gleich = gleich and _abdruck(welt) == _abdruck(geladen)
		gleich = gleich and trupp.steht_in("A2L1")
	pruefe(gleich, "Laden nach einem Marschtag erhält Weg, Stärke, Ankunftstag und die weitere Welt")
	var echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	var daten: Dictionary = bytes_to_var(echt.slice(Spielstand.KENNUNG.length() + 8))
	for fall: Array in [["ort", "Nirgendwo"], ["staerke", -1.0], ["tempo", 0.0], ["tempo", INF],
			["rueckweg", -1.0], ["rueckweg", 0.5], ["rueckweg", NAN],
			["marsch_tage", -1], ["marsch_tage", 3], ["weg", ["Nirgendwo"]], ["weg", ["A2L1"]],
			["weg", ["A2L2", "A2L1", "Aufmarsch2"]], ["weg", ["A1L2", "A2L2", "A2L1"]]]:
		var kopie: Dictionary = daten.duplicate(true)
		var trupp: Dictionary = kopie["front"]["trupps"][-1]
		if fall[0] == "weg":
			(trupp["weg"] as Array).assign(fall[1])
		else:
			trupp[fall[0]] = fall[1]
		var datei := FileAccess.open(pfad, FileAccess.WRITE)
		datei.store_buffer(_mit_spielstand_daten(echt, kopie))
		datei.close()
		var stand: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
		pruefe(stand.welt == null and stand.fehler.contains("Trupp")
				and (fall[0] != "ort" or stand.fehler.contains("Nirgendwo")), "Ungültiger Marsch wird gemeldet: %s" % [fall])
	_entferne(pfad)


## Der Bot gewinnt beim Verteidigen Energie für den Helden: voll bei Erfolg, gemindert nach
## Misserfolg und Tod, weniger als in der Hölle. Er rechnet sie in seine Wahl ein.
func _teste_energie_aus_verteidigung() -> void:
	var werte := SimWerte.new()
	var lohn: float = werte.verteidigung_energie
	var bei_erfolg: float = werte.beute[1] * werte.beute_anteil["energie"] * (1.0 - werte.bot_anteil_front)
	for profil: String in werte.profile:
		var welt := Welt.new(werte, 1, profil, "gemischt", 0)
		var mittel: float = bei_erfolg * welt.spieler._beuteanteil(welt.held, 1)
		pruefe(lohn > 0.0 and lohn < mittel,
				"Verteidigung unter mittlerer Heldenenergie in Tiefe 1 (%s): %.2f gegenüber %.2f" % [profil, lohn, mittel])
	var passt: bool = true
	var ausgaenge: Dictionary[String, int] = {"erfolg": 0, "misserfolg": 0, "tod": 0}
	for seed_wert in range(1, 61):
		var bot := Welt.new(werte, seed_wert, "mittel", "gemischt", 0)
		bot.front.oeffne_durchbruch(bot.front.abschnitte[1])
		var vorher: float = bot.held.energie
		bot.fuehre_aus(Option.new("verteidigen", 1))
		if not bot.ende.is_empty():
			continue
		var gewinn: float = bot.held.energie - vorher
		if bot.held.tode > 0:
			ausgaenge["tod"] += 1
			gewinn = bot.held.energie - vorher * (1.0 - werte.tod_energie_verlust)
			passt = passt and gewinn >= -0.001 and gewinn <= lohn * (1.0 - werte.tod_beute_verlust) + 0.001
		elif is_equal_approx(gewinn, lohn):
			ausgaenge["erfolg"] += 1
			passt = passt and bot.front.abschnitte[1].durchbruch_tage == 0
		else:
			ausgaenge["misserfolg"] += 1
			passt = passt and is_equal_approx(gewinn, lohn * werte.misserfolg_beute) and bot.front.abschnitte[1].durchbruch_tage > 0
		passt = passt and bot.erz == 0.0 and bot.held.rucksack.is_empty()
	pruefe(passt and ausgaenge["erfolg"] > 0 and ausgaenge["misserfolg"] > 0 and ausgaenge["tod"] > 0,
			"Im Bot-Lauf bringt die Verteidigung die volle Energie bei Erfolg, weniger nach Misserfolg und Tod, nie Erz oder Funde (%s)" % [ausgaenge])
	# Ohne Energie aus der Verteidigung bleibt der Held dabei, wie er war.
	var ohne_werte := SimWerte.new()
	ohne_werte.verteidigung_energie = 0.0
	var unveraendert: bool = true
	for seed_wert in range(1, 21):
		var ohne := Welt.new(ohne_werte, seed_wert, "mittel", "gemischt", 0)
		ohne.front.oeffne_durchbruch(ohne.front.abschnitte[1])
		var vorher: float = ohne.held.energie
		ohne.fuehre_aus(Option.new("verteidigen", 1))
		unveraendert = unveraendert and (ohne.held.tode > 0 or ohne.held.energie == vorher)
	pruefe(unveraendert, "Mit verteidigung_energie = 0 gewinnt der Held beim Verteidigen keine Energie")
	# Die Energie hebt den Wert, den der Bot dem Verteidigen gibt.
	var mit := Welt.new(werte, 3, "mittel", "gemischt", 0)
	var ohne := Welt.new(ohne_werte, 3, "mittel", "gemischt", 0)
	var wertungen: Array[float] = []
	for welt: Welt in [mit, ohne]:
		welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
		welt.spieler._lage_erfassen(welt)
		wertungen.append(welt.spieler.bewerte(welt, Option.new("verteidigen", 1)))
	pruefe(wertungen[0] > wertungen[1], "Der Bot bewertet das Verteidigen mit Energie höher als ohne (%.2f zu %.2f)" % wertungen)


## Ein Profil mit fast festen Ausgängen. SimHeld lässt Tod und Erfolg nie ganz
## sicher werden, deshalb prüfen die Regeltests viele Seeds statt eines.
func _test_profil(werte: SimWerte, tod: float, erfolg: float) -> void:
	werte.profile["test"] = SimWerte.Profil.new("test", [erfolg, erfolg, erfolg, erfolg], [tod, tod, tod, tod], 0.5, 0.2)


func _teste_gleicher_seed_gleiche_welt() -> void:
	var werte := SimWerte.new()
	var erste := Welt.new(werte, 42, "mittel", "gemischt", 0)
	var zweite := Welt.new(werte, 42, "mittel", "gemischt", 0)
	erste.spiele()
	zweite.spiele()
	pruefe(_abdruck(erste) == _abdruck(zweite), "Gleicher Seed spielt die gleiche Welt")
	var andere := Welt.new(werte, 43, "mittel", "gemischt", 0)
	andere.spiele()
	pruefe(andere.statistik != erste.statistik, "Anderer Seed spielt eine andere Welt")


func _teste_jede_welt_endet() -> void:
	var werte := SimWerte.new()
	var alle_enden: bool = true
	var tage_stimmen: bool = true
	for strategie: String in Bot.ERLAUBT:
		for seed_wert in range(1, 21):
			var welt := Welt.new(werte, seed_wert, "stark", strategie, werte.max_stufe)
			welt.spiele()
			alle_enden = alle_enden and welt.ende in ["thron", "sieg", "zeitlimit"]
			# Regeneration und Warten sind Teil der Spieltage, der Rest sind Einsätze.
			tage_stimmen = tage_stimmen and welt.verlauf_linien.size() == welt.tag \
					and welt.statistik["tage_regeneration"] + welt.statistik["tage_warten"] <= welt.tag
	pruefe(alle_enden, "Jede Welt endet mit Thron, Sieg oder Zeitlimit")
	pruefe(tage_stimmen, "Spieltage, Tagesverlauf und Regeneration passen zusammen")


func _teste_ohne_held_faellt_die_front() -> void:
	var welt := Welt.new(SimWerte.new(), 5, "mittel", "untaetig", 0)
	welt.spiele()
	pruefe(welt.ende == "thron" and welt.statistik["warten"] == welt.tag - welt.statistik["tage_regeneration"],
			"Ohne Einsätze fällt die Front, der Held wartet nur")


func _teste_verteidigung_schliesst_durchbruch() -> void:
	var werte := SimWerte.new()
	_test_profil(werte, 0.0, 1.0)
	var geschlossen: int = 0
	var ein_tag: bool = true
	for seed_wert in range(1, 31):
		var welt := Welt.new(werte, seed_wert, "test", "gemischt", 0)
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
		welt.front.oeffne_durchbruch(abschnitt)
		welt.fuehre_aus(Option.new("verteidigen", 1))
		ein_tag = ein_tag and welt.tag == 1
		if abschnitt.durchbruch_tage == 0 and welt.statistik["durchbrueche_geschlossen"] == 1:
			geschlossen += 1
	pruefe(geschlossen >= 25, "Ein erfolgreicher Verteidigungseinsatz schließt den Durchbruch (%d von 30)" % geschlossen)
	pruefe(ein_tag, "Ein Verteidigungseinsatz dauert einen Tag")


func _teste_tod_in_der_hoelle() -> void:
	var werte := SimWerte.new()
	_test_profil(werte, 1.0, 1.0)
	var tode: int = 0
	var regeln_gelten: bool = true
	for seed_wert in range(1, 31):
		var welt := Welt.new(werte, seed_wert, "test", "hoelle", 0)
		var energie_vorher: float = welt.held.energie - welt.uebergangskosten(2)
		welt.fuehre_aus(Option.new("energie", -1, 2))
		if welt.held.tode == 0:
			continue
		tode += 1
		# Vom Tod geht ein Anteil der Energie ab, getragene Beute kommt höchstens zur Hälfte zurück.
		var hoechstens: float = energie_vorher * (1.0 - werte.tod_energie_verlust) + werte.beute[2] \
				* (1.0 + werte.beute_streuung) * (1.0 - werte.tod_beute_verlust) * (1.0 - werte.bot_anteil_front)
		regeln_gelten = regeln_gelten and welt.held.regeneration == werte.tod_regeneration[2] \
				and welt.tag >= 1 and welt.tag <= 2 and welt.held.energie <= hoechstens + 0.001
	pruefe(tode >= 25, "Ein Profil mit sicherem Tod stirbt fast immer (%d von 30)" % tode)
	pruefe(regeln_gelten, "Ein Tod in Tiefe 2 kürzt den Einsatz, hängt die Regeneration an und kostet Energie")


## Fällt eine Linie, liegen Gefangene in der Hölle. Ein erfolgreicher Einsatz bringt einen
## Anteil davon an den Abschnitt, den der Spieler zuweist. Misserfolg, Tod und eine
## abgeschaltete Regel befreien niemanden.
func _teste_befreite() -> void:
	var erfolge: int = 0
	var mit_fall: int = 0
	var kommt_an: bool = true
	var richtiger_abschnitt: bool = true
	var aus_leer: bool = true
	for seed_wert in range(1, 31):
		var aus: Welt = _welt_mit_gefallener_linie(seed_wert, 1.0, 0.0, false)
		var truppen_aus: Array[float] = _truppen_je_abschnitt(aus)
		aus.fuehre_aus(Option.new("energie", -1, 1))
		aus_leer = aus_leer and aus.linien_gefallen() > 0 and aus.gefangene == 0.0 and aus.befreite == 0.0 \
				and _truppen_je_abschnitt(aus) == truppen_aus
		var welt: Welt = _welt_mit_gefallener_linie(seed_wert, 1.0, 0.0, true)
		var vorrat: float = welt.gefangene
		kommt_an = kommt_an and vorrat > 0.0 \
				and is_equal_approx(vorrat, welt.werte.gefangene_je_linie * welt.linien_gefallen())
		# Bei jedem zweiten Seed fällt während des Einsatzes eine weitere Linie. Ihre
		# Gefangenen kommen vor der Befreiung in den Vorrat.
		if seed_wert % 2 == 0:
			welt.front.abschnitte[2].zustand = 0.0
		var linien_vorher: int = welt.linien_gefallen()
		var truppen: Array[float] = _truppen_je_abschnitt(welt)
		welt.fuehre_aus(Option.new("energie", -1, 1))
		if welt.befreite <= 0.0:
			continue
		erfolge += 1
		if welt.linien_gefallen() > linien_vorher:
			mit_fall += 1
		var vorrat_ohne_befreiung: float = welt.werte.gefangene_je_linie * welt.linien_gefallen()
		kommt_an = kommt_an \
				and is_equal_approx(welt.befreite, vorrat_ohne_befreiung * welt.werte.befreiung_anteil[1]) \
				and is_equal_approx(welt.gefangene, vorrat_ohne_befreiung - welt.befreite)
		var befreite: Trupp = welt.front.trupps[-1]
		richtiger_abschnitt = richtiger_abschnitt and befreite.ort == SimWerte.BASIS \
				and befreite.staerke == welt.befreite and befreite.weg[-1] == welt.spieler.zuweisung(welt).ort \
				and _truppen_je_abschnitt(welt) == truppen
		for i in befreite.resttage(welt.werte):
			welt.front.marschiere()
		richtiger_abschnitt = richtiger_abschnitt and _nur_zugewiesener_waechst(welt, truppen)
	var ohne := SimWerte.new()
	pruefe(ohne.schalte_ab("befreite") and not ohne.befreite_aktiv, "Die Befreiten lassen sich abschalten")
	pruefe(erfolge >= 25, "Ein erfolgreicher Einsatz in der Hölle befreit Gefangene (%d von 30)" % erfolge)
	pruefe(mit_fall >= 10, "Bei %d Erfolgen fällt während des Einsatzes eine Linie" % mit_fall)
	pruefe(kommt_an, "Befreit wird ein Anteil des Vorrats nach dem Einsatz, der Vorrat sinkt um dieselbe Stärke")
	pruefe(richtiger_abschnitt, "Nur der zugewiesene Abschnitt wächst, um die befreite Stärke")
	pruefe(aus_leer, "Die abgeschaltete Regel erzeugt weder Gefangene noch Befreite")
	# Misserfolg und Tod stehen vorab fest: Erfolg 0 lässt keinen Erfolg zu, beim
	# Todesprofil zählen nur die Einsätze, in denen der Held gestorben ist.
	var misserfolg_leer: bool = true
	for seed_wert in range(1, 31):
		var welt: Welt = _welt_mit_gefallener_linie(seed_wert, 0.0, 0.0, true)
		misserfolg_leer = misserfolg_leer and _befreit_niemanden(welt)
	var tode: int = 0
	var tod_leer: bool = true
	for seed_wert in range(1, 31):
		var welt: Welt = _welt_mit_gefallener_linie(seed_wert, 1.0, 1.0, true)
		var leer: bool = _befreit_niemanden(welt)
		if welt.held.tode > 0:
			tode += 1
			tod_leer = tod_leer and leer
	pruefe(misserfolg_leer, "Ein Misserfolg befreit niemanden, Vorrat und Truppen bleiben")
	pruefe(tode >= 25 and tod_leer, "Ein Tod befreit niemanden, Vorrat und Truppen bleiben (%d Tode von 30)" % tode)


## Eine Welt, in der am ersten Tag eine Linie fällt. Alles, was die eigenen Truppen
## sonst ändert, ist abgestellt: Verschleiß, Rückzug, Flüchtlinge und Versorgung.
func _welt_mit_gefallener_linie(seed_wert: int, erfolg: float, tod: float, mit_befreiten: bool) -> Welt:
	var werte := SimWerte.new()
	_test_profil(werte, tod, erfolg)
	werte.verschleiss_truppen = 0.0
	werte.rueckzug_verlust = 0.0
	werte.bremse_fluechtlinge = false
	werte.versorgung_aktiv = false
	if not mit_befreiten:
		werte.schalte_ab("befreite")
	var welt := Welt.new(werte, seed_wert, "test", "hoelle", 0)
	welt.front.abschnitte[1].zustand = 0.0
	welt.tag_vergeht()
	return welt


## Führt einen Einsatz in Tiefe 1 aus. Wahr, wenn danach niemand befreit ist, der Vorrat
## alle gefallenen Linien enthält und die Truppen unverändert sind.
func _befreit_niemanden(welt: Welt) -> bool:
	var truppen: Array[float] = _truppen_je_abschnitt(welt)
	welt.fuehre_aus(Option.new("energie", -1, 1))
	return welt.befreite == 0.0 and _truppen_je_abschnitt(welt) == truppen \
			and is_equal_approx(welt.gefangene, welt.werte.gefangene_je_linie * welt.linien_gefallen())


## Wahr, wenn genau der Zielabschnitt um die befreite Stärke gewachsen ist.
func _nur_zugewiesener_waechst(welt: Welt, vorher: Array[float]) -> bool:
	var gewachsen: Front.Abschnitt = null
	for abschnitt in welt.front.abschnitte:
		var alt: float = vorher[abschnitt.nummer]
		if is_equal_approx(abschnitt.truppen_eigen, alt + welt.befreite) and gewachsen == null:
			gewachsen = abschnitt
		elif abschnitt.truppen_eigen != alt:
			return false
	if gewachsen == null:
		return false
	return welt.front.trupps[-1].steht_in(gewachsen.ort)


func _truppen_je_abschnitt(welt: Welt) -> Array[float]:
	var truppen: Array[float] = []
	for abschnitt in welt.front.abschnitte:
		truppen.append(abschnitt.truppen_eigen)
	return truppen


## Welten ohne Bot laufen von außen geführt bis zu ihrem Ende, mit festen Ausgängen der Einsätze.
func _teste_von_aussen_bis_zum_ende() -> void:
	var regeln: bool = true
	var enden: bool = true
	var tage_stimmen: bool = true
	var nur_schritt_3: bool = true
	var niemand_befreit: bool = true
	var tode: int = 0
	var tage_regeneration: int = 0
	var geschlossen: int = 0
	var aufstiege: int = 0
	var gefangene: float = 0.0
	for seed_wert in range(1, 6):
		var welt := Welt.new(SimWerte.new(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
		regeln = _fuehre_von_aussen(welt) and regeln
		var statistik: Dictionary[String, int] = welt.statistik
		enden = enden and welt.ende in ["thron", "zeitlimit"]
		# Jeder Einsatz von Schritt 3 dauert einen Tag, dazu kommen Warten und Regeneration.
		tage_stimmen = tage_stimmen and welt.verlauf_linien.size() == welt.tag and statistik["verteidigen"] \
				+ statistik["energie"] + statistik["tage_warten"] + statistik["tage_regeneration"] == welt.tag
		nur_schritt_3 = nur_schritt_3 and statistik["energie"] > 0 and statistik["verteidigen"] > 0 \
				and statistik["nachschub"] + statistik["portal"] + statistik["fuerst"] == 0 \
				and statistik["tiefe_2"] + statistik["tiefe_3"] == 0
		niemand_befreit = niemand_befreit and welt.befreite == 0.0 and statistik["bitten"] == 0
		tode += welt.held.tode
		tage_regeneration += statistik["tage_regeneration"]
		geschlossen += statistik["durchbrueche_geschlossen"]
		aufstiege += statistik["aufstiege"]
		gefangene += welt.gefangene
	pruefe(enden, "Von außen geführte Welten enden mit Thron oder Zeitlimit")
	pruefe(regeln, "Von außen: Jede Handlung gilt und kostet einen Tag, ein Tod hängt die Regeneration an")
	pruefe(tage_stimmen, "Von außen: Einsätze, Warten und Regeneration ergeben die Spieltage")
	pruefe(nur_schritt_3, "Von außen gibt es nur „Energie gewinnen“ in Tiefe 1, Verteidigen und Warten")
	pruefe(tode > 0 and tage_regeneration > 0 and geschlossen > 0 and aufstiege > 0,
			"Von außen: %d Tode, %d Tage Regeneration, %d geschlossene Durchbrüche, %d Aufstiege"
			% [tode, tage_regeneration, geschlossen, aufstiege])
	pruefe(niemand_befreit and gefangene > 0.0, "Ohne Bot gibt es trotz Gefangener keine Befreiten und keine Bitten")
	var erste := Welt.new(SimWerte.new(), 11, "mittel", Welt.OHNE_BOT, 0)
	var zweite := Welt.new(SimWerte.new(), 11, "mittel", Welt.OHNE_BOT, 0)
	_fuehre_von_aussen(erste)
	_fuehre_von_aussen(zweite)
	pruefe(_abdruck(erste) == _abdruck(zweite), "Von außen: Gleicher Seed und gleiche Ausgänge spielen die gleiche Welt")


## Führt eine Welt ohne Bot bis zum Ende oder bis zum Tag `bis_tag`. Der Held verteidigt jeden
## Durchbruch und gewinnt dabei Energie, geht sonst in die Hölle und wartet jeden fünften Tag. Jeder dritte Einsatz der Welt
## endet mit dem Tod. Wahr, wenn jede Handlung galt, genau einen Tag kostete und Tod und
## Regeneration den Regeln folgten.
func _fuehre_von_aussen(welt: Welt, bis_tag: int = -1) -> bool:
	var regeln: bool = true
	# Nach einem Verstoß endet die Schleife, sonst stünde der Tag und der Test liefe ewig.
	while regeln and welt.ende.is_empty() and welt.tag != bis_tag:
		regeln = _verwalte_von_aussen(welt)
		var tag: int = welt.tag
		var tode: int = welt.held.tode
		var endkaempfe: int = welt.statistik["endkaempfe"]
		var optionen: Array[Option] = welt.optionen_held()
		var wahl: Option = null
		for option in optionen:
			if option.art == "verteidigen" or (option.art == "energie" and wahl == null):
				wahl = option
		if optionen.is_empty():
			var rest: int = welt.held.regeneration
			regeln = regeln and rest > 0 and welt.beende_tag().is_empty() \
					and (welt.held.regeneration == rest - 1 or welt.statistik["endkaempfe"] > endkaempfe)
		elif wahl == null or tag % 5 == 4:
			regeln = regeln and welt.beende_tag().is_empty() and welt.held.tode == tode
		else:
			# Die Zahl kommt aus der Welt, damit eine geladene Welt dieselben Ausgänge bekommt.
			var einsaetze: int = welt.statistik["energie"] + welt.statistik["verteidigen"] + 1
			var art: String = "tod" if einsaetze % 3 == 0 else "erfolg"
			var ausgang := Welt.Ausgang.new(art, 5.0, 5.0) if wahl.art == "energie" \
					else Welt.Ausgang.new(art, welt.werte.verteidigung_energie)
			regeln = regeln and welt.fuehre_aus(wahl, ausgang).is_empty()
			# Ein Endkampf am Thron bricht den Einsatz in der Hölle ab und weckt den Helden.
			if welt.ende.is_empty() and welt.statistik["endkaempfe"] == endkaempfe:
				var regeneration: int = welt.werte.tod_regeneration[wahl.tiefe] if art == "tod" else 0
				regeln = regeln and welt.held.tode == tode + (1 if art == "tod" else 0) \
						and welt.held.regeneration == regeneration
		regeln = regeln and welt.tag == tag + 1
	return regeln


## Der Strategie-Teil eines Tages: Einheiten zuweisen, mit dem Erz der Basis befestigen und den
## Helden aufsteigen lassen. Alles geht an den Abschnitt mit dem schlechtesten Zustand.
func _verwalte_von_aussen(welt: Welt) -> bool:
	var ok: bool = true
	var ziel: Front.Abschnitt = welt.front.abschnitte[0]
	for abschnitt in welt.front.abschnitte:
		if abschnitt.zustand < ziel.zustand:
			ziel = abschnitt
	while ok and welt.reserve_einheiten > 0:
		ok = welt.weise_zu(ziel.nummer).is_empty()
	if welt.erz > 0.0:
		ok = ok and welt.befestige(ziel.nummer, welt.erz).is_empty() and welt.erz == 0.0
	if welt.held.energie >= welt.held.aufstiegskosten():
		ok = ok and welt.steige_auf().is_empty()
	return ok


## Eine von außen geführte Welt, die nur befestigt und wartet, verläuft wie der Bot-Lauf
## „untaetig“ mit demselben Seed. Abgestellt ist, was der Bot zu anderer Zeit oder allein
## tut: Zuweisen und Verlegen, Aufsteigen und Bitten an die Kirche.
func _teste_von_aussen_wie_bot() -> void:
	var gleich: bool = true
	var befestigt: bool = true
	for seed_wert in range(1, 6):
		var werte := SimWerte.new()
		werte.schalte_ab("versorgung")
		werte.bot_verlegt = false
		werte.bitte_kosten = 101.0
		var bot := Welt.new(werte, seed_wert, "mittel", "untaetig", 0)
		var aussen := Welt.new(werte, seed_wert, "mittel", Welt.OHNE_BOT, 0)
		bot.held.energie = 0.0
		aussen.held.energie = 0.0
		bot.spiele()
		while befestigt and aussen.ende.is_empty():
			if aussen.erz > 0.0:
				var ziel: Front.Abschnitt = bot.spieler.zuweisung(aussen)
				befestigt = befestigt and aussen.befestige(ziel.nummer, aussen.erz).is_empty()
			# Der Bot würfelt seine Wahl mit dem Seed der Welt, auch wenn er nur warten darf.
			aussen.rng.randf()
			befestigt = befestigt and aussen.beende_tag().is_empty()
		gleich = gleich and bot.ende == "thron" and _abdruck(bot) == _abdruck(aussen)
	pruefe(befestigt and gleich, "Von außen: Tage, Durchbrüche und Befestigen verlaufen wie im Bot-Lauf mit demselben Seed")


## Abgelieferte Beute, Befestigen, Zuweisen, Aufsteigen und gespielte Ausgänge wirken auf die Welt.
func _teste_aktionen_von_aussen() -> void:
	var werte := SimWerte.new()
	var energie := Option.new("energie", -1, 1)
	var welt := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
	var arten: Array[String] = []
	for option in welt.optionen_held():
		arten.append(str(option))
	pruefe(arten == ["warten(-1, 0)", "energie(-1, 1)"], "Ohne Bot und ohne Durchbruch: nur Warten und Energie in Tiefe 1")
	var energie_held: float = welt.held.energie - welt.uebergangskosten(1)
	var gemeldet_erfolg := Welt.Ausgang.new("erfolg", 4.0, 6.0)
	pruefe(welt.fuehre_aus(energie, gemeldet_erfolg).is_empty() and welt.tag == 1
			and welt.erz == 6.0 and welt.held.energie == energie_held + 4.0
			and gemeldet_erfolg.energie_angekommen == 4.0 and gemeldet_erfolg.erz_angekommen == 6.0,
			"Ein Erfolg liefert die gemeldete Beute ab: die Energie an den Helden, das Erz an die Basis")
	# Der Bot würfelt die Beute aus und sammelt davon seinen festen Anteil als Erz.
	var anteile: bool = true
	var rueckkehrer: int = 0
	for seed_wert in range(1, 11):
		var bot := Welt.new(werte, seed_wert, "mittel", "gemischt", 0)
		var energie_bot: float = bot.held.energie - bot.uebergangskosten(1)
		bot.fuehre_aus(energie)
		if bot.held.tode > 0:
			continue
		rueckkehrer += 1
		var beute: float = bot.erz + bot.held.energie - energie_bot
		anteile = anteile and beute >= werte.beute[1] * werte.misserfolg_beute * (1.0 - werte.beute_streuung) - 0.001 \
				and beute <= werte.beute[1] * (1.0 + werte.beute_streuung) + 0.001 \
				and is_equal_approx(bot.erz, beute * werte.bot_anteil_front)
	pruefe(anteile and rueckkehrer >= 5,
			"Im Bot-Lauf kommt von der gewürfelten Beute der Anteil bot_anteil_front als Erz an, der Rest als Energie (%d von 10)" % rueckkehrer)
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
	pruefe(welt.befestige(1, 4.0).is_empty() and is_equal_approx(abschnitt.befestigung, 4.0 * werte.befestigung_je_erz)
			and is_equal_approx(welt.erz, 2.0) and welt.held.energie == energie_held + 4.0,
			"Befestigen verbaut Erz der Basis im Abschnitt, die Energie des Helden bleibt")
	welt.held.energie = welt.held.aufstiegskosten() + 1.0
	var rueckhalt: float = welt.rueckhalt
	pruefe(welt.steige_auf().is_empty() and welt.held.kraft == 1 and is_equal_approx(welt.held.energie, 1.0)
			and is_equal_approx(welt.rueckhalt, rueckhalt - werte.kraft_rueckhalt)
			and welt.statistik["aufstiege"] == 1 and is_equal_approx(welt.erz, 2.0),
			"Aufsteigen kostet Energie des Helden und Rückhalt, das Erz der Basis bleibt")
	# Fertige Einheiten warten in der Reserve. Bis dahin fällt in dieser Welt keine Linie.
	var truppen: Array[float] = _truppen_je_abschnitt(welt)
	var wartet: bool = true
	for i in 30:
		if welt.reserve_einheiten > 0:
			break
		welt.beende_tag()
		for nummer in truppen.size():
			wartet = wartet and welt.front.abschnitte[nummer].truppen_eigen <= truppen[nummer]
	truppen = _truppen_je_abschnitt(welt)
	pruefe(welt.reserve_einheiten == 1 and welt.linien_gefallen() == 0 and wartet,
			"Eine fertige Einheit wartet in der Reserve (Tag %d)" % welt.tag)
	pruefe(welt.weise_zu(2).is_empty() and welt.reserve_einheiten == 0
			and _truppen_je_abschnitt(welt) == truppen and welt.front.trupps[-1].weg[-1] == "A3L1"
			and welt.front.trupps[-1].staerke == werte.einheit_staerke,
			"Zuweisen schickt die fertige Einheit los, bis zur Ankunft bleibt die Stärke gleich")
	# Verteidigen: Nur ein Erfolg schließt den Durchbruch. Die gemeldete Energie geht an den
	# Helden, nach einem Tod nur der Teil, der bleibt. Erz bringt die Verteidigung nicht.
	for art: String in Welt.AUSGAENGE:
		var probe := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
		var durchbruch: Front.Abschnitt = probe.front.abschnitte[1]
		probe.front.oeffne_durchbruch(durchbruch)
		var vorher: float = probe.held.energie
		var verteidigt := Welt.Ausgang.new(art, 1.5)
		var gemeldet: String = probe.fuehre_aus(Option.new("verteidigen", 1), verteidigt)
		var zu: bool = durchbruch.durchbruch_tage == 0 and probe.statistik["durchbrueche_geschlossen"] == 1
		var offen: bool = durchbruch.durchbruch_tage == werte.durchbruch_dauer - 1 and probe.statistik["durchbrueche_geschlossen"] == 0
		pruefe(gemeldet.is_empty() and probe.tag == 1 and (zu if art == "erfolg" else offen)
				and probe.held.tode == (1 if art == "tod" else 0)
				and probe.held.regeneration == (werte.tod_regeneration[0] if art == "tod" else 0),
				"Gespielter Verteidigungseinsatz mit Ausgang „%s“" % art)
		var erwartet: float = vorher + 1.5
		if art == "tod":
			erwartet = vorher * (1.0 - werte.tod_energie_verlust) + 1.5 * (1.0 - werte.tod_beute_verlust)
		pruefe(is_equal_approx(probe.held.energie, erwartet) and probe.erz == 0.0
				and verteidigt.energie_angekommen == (1.5 * (1.0 - werte.tod_beute_verlust) if art == "tod" else 1.5)
				and verteidigt.erz_angekommen == 0.0,
				"Verteidigungseinsatz mit Ausgang „%s“: Die gemeldete Energie geht an den Helden, kein Erz an die Basis" % art)
	# Tod in der Hölle: Energie und getragene Beute gehen anteilig verloren, dann Regeneration.
	# Das Erz, das die Basis schon hat, bleibt.
	var tote := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
	tote.erz = 7.0
	var bleibt: float = 1.0 - werte.tod_beute_verlust
	energie_held = (tote.held.energie - tote.uebergangskosten(1)) * (1.0 - werte.tod_energie_verlust) + 4.0 * bleibt
	var gemeldet_tod := Welt.Ausgang.new("tod", 4.0, 6.0)
	pruefe(tote.fuehre_aus(energie, gemeldet_tod).is_empty() and tote.held.tode == 1
			and is_equal_approx(tote.erz, 7.0 + 6.0 * bleibt) and is_equal_approx(tote.held.energie, energie_held)
			and is_equal_approx(gemeldet_tod.energie_angekommen, 4.0 * bleibt) and is_equal_approx(gemeldet_tod.erz_angekommen, 6.0 * bleibt)
			and tote.held.regeneration == werte.tod_regeneration[1] and tote.optionen_held().is_empty(),
			"Ein gemeldeter Tod kostet Energie des Helden und von der getragenen Beute beider Währungen, der Held regeneriert")
	pruefe(tote.beende_tag().is_empty() and tote.held.regeneration == 0 and tote.statistik["tage_regeneration"] == 1
			and tote.tag == 2 and not tote.optionen_held().is_empty(), "„Tag beenden“ lässt einen Tag der Regeneration ablaufen")


func _teste_heldenstufen() -> void:
	var werte := SimWerte.new()
	var passend := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	passend.held.energie = 24.5
	for i in 7:
		pruefe(passend.steige_auf().is_empty(), "24,5 Energie reichen für Aufstieg %d von sieben" % (i + 1))
	pruefe(passend.held.kraft == 7 and passend.held.energie >= 0.0 and is_zero_approx(passend.held.energie)
			and _abgelehnt(passend, passend.steige_auf), "Nach sieben Aufstiegen ist die Energie aufgebraucht")
	var verteidiger := Welt.new(werte, 1, "mittel", "verteidigen", 0)
	verteidiger.held.energie = 24.5
	verteidiger.spieler.verwalte(verteidiger)
	pruefe(verteidiger.held.kraft == 7 and verteidiger.held.energie == passend.held.energie,
			"Der Bot ohne Übergangsreserve kann dieselben sieben Stufen bezahlen")
	var gemischt := Welt.new(werte, 1, "mittel", "gemischt", 0)
	var reserve: float = gemischt.uebergangskosten(3)
	gemischt.held.energie = reserve + werte.kraft_kosten - 0.000001
	gemischt.spieler.verwalte(gemischt)
	pruefe(gemischt.held.kraft == 0, "Der gemischte Bot kauft nur, wenn der nächste Übergang bezahlbar bleibt")
	gemischt.held.kraft = 6
	gemischt.held.energie = 12.7
	pruefe(gemischt.held.hat_aufstiegsenergie(4.7, 8.0), "12,7 Energie decken 4,7 Kosten und 8 Reserve")
	gemischt.spieler.verwalte(gemischt)
	pruefe(gemischt.held.kraft == 7 and gemischt.held.energie == reserve,
			"Nach dem Aufstieg kann der Bot den Übergang für 8 Energie noch bezahlen")
	for ungueltige_reserve: float in [-1.0, NAN, INF]:
		pruefe(_abgelehnt(gemischt, gemischt.steige_auf.bind(ungueltige_reserve)),
				"Ein Aufstieg mit ungültiger Energiereserve %s wird abgelehnt" % ungueltige_reserve)

	var teuer := Welt.new(SimWerte.new(), 1, "mittel", Welt.OHNE_BOT, 0)
	teuer.werte.kraft_kosten = 1_000_000.0
	teuer.held.energie = 999_995.0
	pruefe(_abgelehnt(teuer, teuer.steige_auf), "Auch bei einer Million Kosten fehlen fünf Energie für den Aufstieg")

	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	var erste: float = werte.kraft_kosten
	var zweite: float = erste + werte.kraft_kostenanstieg
	welt.held.energie = erste + zweite + 1.0
	pruefe(welt.steige_auf().is_empty() and welt.held.aufstiegskosten() == zweite
			and welt.steige_auf().is_empty() and welt.held.kraft == 2 and is_equal_approx(welt.held.energie, 1.0)
			and is_equal_approx(welt.rueckhalt, werte.rueckhalt_start - 2 * werte.kraft_rueckhalt)
			and welt.held.freie_attributpunkte() == 4 and welt.held.freie_talentpunkte() == 2,
			"Zwei Aufstiege bezahlen steigende Kosten und Rückhalt und bringen vier Attribut- und zwei Talentpunkte")
	pruefe(_abgelehnt(welt, welt.verteile_attribut.bind("energie")), "Ein unbekanntes Attribut wird auch mit freien Punkten abgelehnt")
	for name_attribut: String in ["staerke", "zaehigkeit", "macht", "staerke"]:
		pruefe(welt.verteile_attribut(name_attribut).is_empty(), "Ein Punkt geht an %s" % name_attribut)
	pruefe(welt.held.attribute == {"staerke": 2, "zaehigkeit": 1, "macht": 1}
			and welt.held.freie_attributpunkte() == 0 and _abgelehnt(welt, welt.verteile_attribut.bind("macht")),
			"Vier Punkte sind verteilt, ein fünfter wird abgelehnt")
	var pfad: String = _spielstand_pfad("attribute")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and _abdruck(geladen) == _abdruck(welt)
			and geladen.held.freie_attributpunkte() == 0 and geladen.held.freie_talentpunkte() == 2,
			"Stufe, Energie, Rückhalt, Attribute und freie Punkte stimmen nach dem Laden")
	_entferne(pfad)

	var bot := Welt.new(werte, 1, "stark", "gemischt", 4)
	var startstufen: int = bot.held.kraft
	pruefe(startstufen > 0 and bot.held.freie_attributpunkte() == 2 * startstufen
			and bot.held.freie_talentpunkte() == startstufen, "Auch Account-Startstufen bringen freie Punkte")
	bot.spieler.verwalte(bot)
	pruefe(bot.held.kraft > startstufen and bot.held.freie_attributpunkte() == 2 * bot.held.kraft
			and bot.held.freie_talentpunkte() == bot.held.kraft, "Der Bot steigt auf und lässt alle Punkte frei")
	bot.ende = "zeitlimit"
	pruefe(_abgelehnt(bot, bot.verteile_attribut.bind("staerke")), "Nach dem Weltende bleiben freie Punkte unvergeben")

	for ungueltig: float in [0.0, -1.0, INF, -INF, NAN]:
		werte.kraft_kosten = ungueltig
		werte.kraft_kostenanstieg = 0.0
		pruefe(_abgelehnt(welt, welt.steige_auf), "Aufstieg mit ungültigen Kosten %s wird abgelehnt" % ungueltig)


## Talente: Der Held nimmt je Zweig das nächste Talent für einen Talentpunkt.
## Was nicht gilt, liefert eine Meldung und lässt die Welt, wie sie ist.
func _teste_talente() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	var zweige: Array = werte.held_talente_je_zweig.keys()
	pruefe(welt.held.talente == {"klinge": 0, "bollwerk": 0, "hoellenmacht": 0} and welt.held.talente.keys() == zweige,
			"Der Held beginnt ohne Talente in den drei Zweigen aus sim_werte.gd")
	pruefe(_abgelehnt(welt, welt.waehle_talent.bind("klinge")) and welt.waehle_talent("klinge") == "Der Held hat keinen freien Talentpunkt.",
			"Ein Talent ohne freien Talentpunkt wird mit Meldung abgelehnt")
	welt.held.kraft = 2
	pruefe(welt.held.freie_talentpunkte() == 2 and welt.pruefe_talent("klinge").is_empty() and welt.waehle_talent("klinge").is_empty()
			and welt.held.freie_talentpunkte() == 1 and welt.waehle_talent("klinge").is_empty()
			and welt.held.talente == {"klinge": 2, "bollwerk": 0, "hoellenmacht": 0} and welt.held.freie_talentpunkte() == 0,
			"Zwei Talentpunkte kaufen die ersten zwei Talente eines Zweigs, jedes kostet einen Punkt")
	pruefe(_abgelehnt(welt, welt.waehle_talent.bind("bollwerk")) and not welt.pruefe_talent("bollwerk").is_empty(),
			"Sind die Talentpunkte verbraucht, wird auch ein anderer Zweig abgelehnt")
	var pfad: String = _spielstand_pfad("talente")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.held.talente == welt.held.talente and geladen.held.talente.is_same_typed(welt.held.talente)
			and _abdruck(geladen) == _abdruck(welt) and geladen.held.freie_talentpunkte() == 0,
			"Gewählte Talente und freie Talentpunkte stimmen nach dem Laden")
	_entferne(pfad)

	welt.held.kraft = 12
	pruefe(_abgelehnt(welt, welt.waehle_talent.bind("glueck")) and welt.waehle_talent("glueck") == "Unbekannter Zweig: glueck.",
			"Ein unbekannter Zweig wird auch mit freien Punkten abgelehnt")
	var voll: int = werte.held_talente_je_zweig["klinge"]
	while welt.held.talente["klinge"] < voll and welt.waehle_talent("klinge").is_empty():
		pass
	pruefe(welt.held.talente["klinge"] == voll and welt.held.freie_talentpunkte() == 12 - voll
			and _abgelehnt(welt, welt.waehle_talent.bind("klinge"))
			and welt.waehle_talent("klinge") == "Im Zweig klinge sind alle %d Talente gewählt." % voll,
			"In einem vollen Zweig wird die Wahl trotz freier Punkte abgelehnt")
	pruefe(welt.waehle_talent("hoellenmacht").is_empty() and welt.held.talente == {"klinge": voll, "bollwerk": 0, "hoellenmacht": 1},
			"Ein zweiter Zweig beginnt bei seinem ersten Talent")
	var gewaehlt: Dictionary = welt.held.talente.duplicate()
	pruefe(welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("tod")).is_empty() and welt.held.tode == 1
			and welt.held.talente == gewaehlt, "Ein Tod lässt die Talente unberührt")
	welt.ende = "zeitlimit"
	pruefe(_abgelehnt(welt, welt.waehle_talent.bind("bollwerk")) and welt.waehle_talent("bollwerk") == "Die Welt ist beendet.",
			"Nach dem Weltende bleiben freie Talentpunkte unvergeben")


## Ein gültiger Gegenstand der Güte 2 mit je einem Bonus je Betrag auf dasselbe Attribut.
func _gegenstand(platz: String, attribut: String, betraege: Array[int]) -> Dictionary:
	var boni: Array = []
	for betrag: int in betraege:
		boni.append({"attribut": attribut, "betrag": betrag})
	return {"platz": platz, "seltenheit": SimWerte.GEGENSTAND_SELTENHEITEN.find_key(betraege.size()), "guete": 2, "boni": boni}


## Erzeugung mit Seed, Güte aus Tiefe und Reihe und die Prüfung ungültiger Gegenstände.
func _teste_gegenstaende() -> void:
	var werte := SimWerte.new()
	var listen: Array[Array] = []
	var gueltig: bool = true
	for seed_wert: int in [7, 7, 8]:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_wert
		var liste: Array[Dictionary] = []
		for i in 60:
			var tiefe: int = 1 + i % SimWerte.GEGENSTAND_TIEFEN
			var gegenstand: Dictionary = Gegenstand.erzeuge(werte, rng, tiefe, i % 7)
			gueltig = gueltig and Gegenstand.pruefe(gegenstand).is_empty() and gegenstand["guete"] == Gegenstand.guete(werte, tiefe, i % 7) \
					and (gegenstand["boni"] as Array).size() == SimWerte.GEGENSTAND_SELTENHEITEN[gegenstand["seltenheit"]] \
					and Gegenstand.wert(gegenstand) >= (gegenstand["boni"] as Array).size()
			liste.append(gegenstand)
		listen.append(liste)
	pruefe(listen[0] == listen[1] and listen[0] != listen[2], "Derselbe Seed erzeugt dieselben Gegenstände, ein anderer andere")
	pruefe(gueltig, "Jeder erzeugte Gegenstand besteht die Prüfung, mit der Güte seiner Tiefe und Reihe und den Boni seiner Seltenheit")
	var hoechste: int = SimWerte.GEGENSTAND_SPANNEN.size()
	pruefe(Gegenstand.guete(werte, 1, 0) == 1 and Gegenstand.guete(werte, 1, werte.gegenstand_reihen_je_guete) == 2
			and Gegenstand.guete(werte, 2, 0) == 1 + werte.gegenstand_guete_je_tiefe
			and Gegenstand.guete(werte, 3, 0) > Gegenstand.guete(werte, 2, 0)
			and Gegenstand.guete(werte, 3, 1_000_000_000_000) == hoechste and Gegenstand.guete(werte, 1, 1_000_000_000_000) == hoechste,
			"Tiefer und weiter hinten liegt die höhere Güte, bis zur höchsten der Tabelle")
	var spannen: bool = true
	for i in hoechste:
		var spanne: Vector2i = SimWerte.GEGENSTAND_SPANNEN[i]
		spannen = spannen and spanne.x >= 1 and spanne.y >= spanne.x and (i == 0 or (spanne.x >= SimWerte.GEGENSTAND_SPANNEN[i - 1].x
				and spanne.y >= SimWerte.GEGENSTAND_SPANNEN[i - 1].y))
	var attribute_bekannt: bool = SimWerte.GEGENSTAND_PLAETZE.keys() == ["waffe", "ruestung", "helm", "amulett"]
	for platz: String in SimWerte.GEGENSTAND_PLAETZE:
		for attribut: String in SimWerte.GEGENSTAND_PLAETZE[platz]:
			attribute_bekannt = attribute_bekannt and SimHeld.new(werte, werte.profile["mittel"]).attribute.has(attribut)
	pruefe(spannen and attribute_bekannt, "Die Tabellen in sim_werte.gd: vier Plätze mit Attributen des Helden, Spannen ab 1, die mit der Güte nicht fallen")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	werte.gegenstand_chance_aussergewoehnlich = 1.0
	var drei: Dictionary = Gegenstand.erzeuge(werte, rng, 1, 0)
	werte.gegenstand_chance_aussergewoehnlich = 0.0
	werte.gegenstand_chance_selten = 1.0
	var zwei: Dictionary = Gegenstand.erzeuge(werte, rng, 1, 0)
	werte.gegenstand_chance_selten = 0.0
	var einer: Dictionary = Gegenstand.erzeuge(werte, rng, 1, 0)
	pruefe(drei["seltenheit"] == "aussergewoehnlich" and (drei["boni"] as Array).size() == 3
			and zwei["seltenheit"] == "selten" and (zwei["boni"] as Array).size() == 2
			and einer["seltenheit"] == "gewoehnlich" and (einer["boni"] as Array).size() == 1,
			"Die gewürfelte Seltenheit bestimmt die Zahl der Boni: einer, zwei oder drei")
	pruefe(Gegenstand.wert(_gegenstand("waffe", "staerke", [3, 2])) == 5 and Gegenstand.wert({}) == 0,
			"Der Wert eines Gegenstands ist die Summe seiner Bonuspunkte, ein freier Platz hat 0")
	# Fehlerfall: Die Meldung „Kein Gegenstand für Tiefe 0“ in der Ausgabe gehört zu dieser Prüfung (AGENTS.md).
	var zufall: int = rng.state
	var ungueltige_werte := SimWerte.new()
	ungueltige_werte.gegenstand_reihen_je_guete = 0
	pruefe(Gegenstand.erzeuge(werte, rng, 0, 0).is_empty() and rng.state == zufall
			and Gegenstand.guete(werte, SimWerte.GEGENSTAND_TIEFEN + 1, 0) == 0 and Gegenstand.guete(werte, 1, -1) == 0
			and Gegenstand.guete(ungueltige_werte, 1, 0) == 0,
			"Für eine Tiefe, Reihe oder Werte außerhalb der Regel entsteht kein Gegenstand, und der Zufall bleibt stehen")

	var muster: Dictionary = _gegenstand("ruestung", "zaehigkeit", [2, 3])
	var faelle: Dictionary[String, Dictionary] = {}
	for fall: String in ["unbekannter Platz", "unbekannte Seltenheit", "Güte 0", "Güte über der Tabelle", "Güte als Text",
			"ein Bonus zu wenig", "ein Bonus zu viel", "Attribut, das der Platz nicht trägt", "Betrag 0", "negativer Betrag",
			"Betrag über der Spanne", "Betrag als Kommazahl", "Betrag NAN", "Bonus ohne Betrag", "Bonus als Text",
			"fehlendes Feld", "zusätzliches Feld", "Boni als Text"]:
		faelle[fall] = muster.duplicate(true)
	faelle["unbekannter Platz"]["platz"] = "schild"
	faelle["unbekannte Seltenheit"]["seltenheit"] = "legendaer"
	faelle["Güte 0"]["guete"] = 0
	faelle["Güte über der Tabelle"]["guete"] = hoechste + 1
	faelle["Güte als Text"]["guete"] = "2"
	(faelle["ein Bonus zu wenig"]["boni"] as Array).pop_back()
	(faelle["ein Bonus zu viel"]["boni"] as Array).append({"attribut": "zaehigkeit", "betrag": 1})
	faelle["Attribut, das der Platz nicht trägt"]["boni"][0]["attribut"] = "macht"
	faelle["Betrag 0"]["boni"][0]["betrag"] = 0
	faelle["negativer Betrag"]["boni"][1]["betrag"] = -2
	faelle["Betrag über der Spanne"]["boni"][0]["betrag"] = SimWerte.GEGENSTAND_SPANNEN[1].y + 1
	faelle["Betrag als Kommazahl"]["boni"][0]["betrag"] = 2.0
	faelle["Betrag NAN"]["boni"][0]["betrag"] = NAN
	(faelle["Bonus ohne Betrag"]["boni"][0] as Dictionary).erase("betrag")
	faelle["Bonus als Text"]["boni"][0] = "zaehigkeit"
	faelle["fehlendes Feld"].erase("guete")
	faelle["zusätzliches Feld"]["name"] = "Rüstung"
	faelle["Boni als Text"]["boni"] = "zaehigkeit"
	pruefe(Gegenstand.pruefe(muster).is_empty() and Gegenstand.pruefe({}) != "", "Die Prüfung nimmt einen gültigen Gegenstand an und lehnt einen leeren ab")
	for fall: String in faelle:
		pruefe(not Gegenstand.pruefe(faelle[fall]).is_empty(), "Ungültiger Gegenstand wird mit Meldung abgelehnt: %s (%s)"
				% [fall, Gegenstand.pruefe(faelle[fall])])


## Rucksack und Plätze: Anlegen tauscht, wirkt als wirksame Kraft und steht im Spielstand.
## Was nicht gilt, liefert eine Meldung und ändert nichts.
func _teste_ausruestung() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	var held: SimHeld = welt.held
	var frei: Dictionary[String, Dictionary] = {"waffe": {}, "ruestung": {}, "helm": {}, "amulett": {}}
	pruefe(held.rucksack.is_empty() and held.plaetze == frei and held.ausruestungswert() == 0 and held.wirksame_kraft() == 0.0,
			"Der Held beginnt mit leerem Rucksack und vier freien Plätzen")
	# Fehlerfall: leerer Rucksack.
	pruefe(_abgelehnt(welt, welt.lege_an.bind(0)) and welt.lege_an(0) == "Im Rucksack liegt kein Gegenstand an Stelle 0, er enthält 0."
			and held.plaetze == frei, "Anlegen aus einem leeren Rucksack liefert eine Meldung, und die Plätze bleiben")
	held.kraft = 4
	var schwache: Dictionary = _gegenstand("waffe", "staerke", [1])
	var starke: Dictionary = _gegenstand("waffe", "macht", [3, 2])
	var helm: Dictionary = _gegenstand("helm", "zaehigkeit", [2])
	for gegenstand: Dictionary in [schwache, starke, helm]:
		held.rucksack.append(gegenstand.duplicate(true))
	var ohne: Array[float] = [held.todeschance(2), held.erfolgschance(2), held.fuerst_chance(), held.endkampf_chance(0),
			held.verteidigungsstaerke()]
	var kosten: float = held.aufstiegskosten()
	var punkte: Array[int] = [held.freie_attributpunkte(), held.freie_talentpunkte()]
	pruefe(welt.lege_an(0).is_empty() and held.plaetze["waffe"] == schwache and held.rucksack == [starke, helm],
			"Ein Gegenstand für einen freien Platz verlässt den Rucksack")
	# Happy Path: Auf dem Platz liegt eine Waffe, die bessere kommt aus dem Rucksack.
	pruefe(welt.lege_an(0).is_empty() and held.plaetze["waffe"] == starke and held.rucksack == [schwache, helm]
			and held.plaetze["helm"].is_empty(), "Anlegen tauscht: Die bisherige Waffe liegt an derselben Stelle im Rucksack")
	pruefe(_abgelehnt(welt, welt.lege_an.bind(-1)) and _abgelehnt(welt, welt.lege_an.bind(2))
			and welt.lege_an(2) == "Im Rucksack liegt kein Gegenstand an Stelle 2, er enthält 2.",
			"Anlegen mit einem Index außerhalb des Rucksacks liefert eine Meldung und ändert nichts")
	var pfad: String = _spielstand_pfad("ausruestung")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.held.rucksack == [schwache, helm] and geladen.held.plaetze["waffe"] == starke
			and geladen.held.plaetze == held.plaetze and geladen.held.rucksack.is_same_typed(held.rucksack)
			and geladen.held.plaetze.is_same_typed(held.plaetze) and _abdruck(geladen) == _abdruck(welt)
			and geladen.lege_an(1).is_empty() and geladen.held.plaetze["helm"] == helm and geladen.held.rucksack == [schwache],
			"Rucksack und Plätze stehen nach Sichern und Laden unverändert da, und Anlegen geht weiter")
	_entferne(pfad)
	# Wirksame Kraft: Stufe plus Wert der angelegten Ausrüstung mal ausruestung_kraft_je_punkt.
	var kraft: float = 4.0 + 5 * werte.ausruestung_kraft_je_punkt
	pruefe(held.ausruestungswert() == 5 and held.wirksame_kraft() == kraft and kraft > 4.0
			and is_equal_approx(held.todeschance(2), werte.profile["mittel"].tod[2] * pow(1.0 - werte.kraft_tod, kraft))
			and is_equal_approx(held.erfolgschance(2), werte.profile["mittel"].erfolg[2] + werte.kraft_erfolg * kraft)
			and is_equal_approx(held.fuerst_chance(), werte.profile["mittel"].fuerst + werte.kraft_erfolg * kraft)
			and is_equal_approx(held.endkampf_chance(0), werte.profile["mittel"].endkampf + werte.kraft_erfolg * kraft)
			and is_equal_approx(held.verteidigungsstaerke(), werte.held_verteidigung * (1.0 + werte.kraft_verteidigung * kraft))
			and held.todeschance(2) < ohne[0] and held.erfolgschance(2) > ohne[1] and held.verteidigungsstaerke() > ohne[4],
			"Angelegte Ausrüstung wirkt als wirksame Kraft auf Tod, Erfolg, Fürstenkampf, Endkampf und Verteidigung")
	pruefe(held.kraft == 4 and held.aufstiegskosten() == kosten
			and punkte == [held.freie_attributpunkte(), held.freie_talentpunkte()]
			and held.attribute == {"staerke": 0, "zaehigkeit": 0, "macht": 0},
			"Angelegte Ausrüstung ändert weder Stufe noch freie Punkte, verteilte Attribute oder die Kosten des Aufstiegs")
	# Wirksame Attribute für den gespielten Kampf: verteilte Punkte plus Boni der angelegten Gegenstände.
	held.attribute["zaehigkeit"] = 1
	var wirksam: Dictionary[String, int] = held.wirksame_attribute()
	wirksam["staerke"] = 9
	pruefe(held.wirksame_attribute() == {"staerke": 0, "zaehigkeit": 1, "macht": 5}
			and held.attribute == {"staerke": 0, "zaehigkeit": 1, "macht": 0} and held.freie_attributpunkte() == 7,
			"Die wirksamen Attribute sind die verteilten Punkte plus die Boni der angelegten Gegenstände, die verteilten Punkte bleiben")
	# Regression: Mit abgeschalteter Regel ist die wirksame Kraft die Stufe, auch mit angelegter Ausrüstung.
	werte.schalte_ab("ausruestung")
	pruefe(not werte.ausruestung_aktiv and held.ausruestungswert() == 5 and held.wirksame_kraft() == 4.0
			and ohne == [held.todeschance(2), held.erfolgschance(2), held.fuerst_chance(), held.endkampf_chance(0),
			held.verteidigungsstaerke()] and held.wirksame_attribute() == held.attribute,
			"Mit abgeschalteter Regel ist die wirksame Kraft gleich `kraft`, und die wirksamen Attribute sind die verteilten Punkte")
	werte.ausruestung_aktiv = true
	held.attribute["zaehigkeit"] = 0
	var angelegt: Dictionary = held.plaetze.duplicate(true)
	var getragen: Array = held.rucksack.duplicate(true)
	pruefe(welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("tod")).is_empty() and held.tode == 1
			and held.plaetze == angelegt and held.rucksack == getragen, "Ein Tod lässt angelegte Ausrüstung und Rucksack unberührt")
	held.rucksack.append({"platz": "waffe", "seltenheit": "selten", "guete": 2, "boni": [{"attribut": "staerke", "betrag": 2}]})
	pruefe(_abgelehnt(welt, welt.lege_an.bind(2)) and welt.lege_an(2).contains("hat 2 Boni"),
			"Ein ungültiger Gegenstand im Rucksack lässt sich nicht anlegen, mit Meldung")
	welt.ende = "zeitlimit"
	pruefe(_abgelehnt(welt, welt.lege_an.bind(0)) and welt.lege_an(0) == "Die Welt ist beendet.", "Nach dem Weltende gilt kein Anlegen mehr")


## Funde eines gespielten Einsatzes: Bei der Rückkehr kommen alle in den Rucksack,
## beim Tod fehlen ihre Zahl mal tod_beute_verlust, aufgerundet. Ein Abbruch lässt
## sie in der Hölle. Funde eines Verteidigungseinsatzes oder ungültige lehnt die Welt ab.
func _teste_funde_von_aussen() -> void:
	var energie := Option.new("energie", -1, 1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var funde: Array[Dictionary] = []
	for reihe in 3:
		funde.append(Gegenstand.erzeuge(SimWerte.new(), rng, 1, reihe))
	# Happy Path: zwei Funde.
	var welt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var zwei: Array[Dictionary] = [funde[0], funde[1]]
	pruefe(welt.fuehre_aus(energie, Welt.Ausgang.new("erfolg", 0.0, 2.0, zwei)).is_empty() and welt.held.rucksack == zwei
			and not is_same(welt.held.rucksack[0], zwei[0]) and welt.statistik["gegenstaende"] == 2
			and is_equal_approx(welt.erz, 2.0), "Nach einer Rückkehr mit zwei Funden liegen beide im Rucksack")
	var pfad: String = _spielstand_pfad("funde")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.held.rucksack == zwei, "Beide Funde stehen auch im Spielstand")
	_entferne(pfad)
	# Fehlerfall: Tod mit drei Funden, zweimal mit demselben Seed.
	var nach_tod: Array = []
	var tod_gilt: bool = true
	var im_rucksack: Dictionary = _gegenstand("helm", "zaehigkeit", [2])
	var angelegt: Dictionary = _gegenstand("waffe", "staerke", [1])
	for durchgang in 2:
		var gestorben := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
		gestorben.held.rucksack.append(im_rucksack.duplicate(true))
		gestorben.held.plaetze["waffe"] = angelegt.duplicate(true)
		var fehler: String = gestorben.fuehre_aus(energie, Welt.Ausgang.new("tod", 0.0, 0.0, funde))
		var rucksack: Array[Dictionary] = gestorben.held.rucksack
		tod_gilt = tod_gilt and fehler.is_empty() and gestorben.held.tode == 1 and rucksack.size() == 2 \
				and rucksack[0] == im_rucksack and rucksack[1] in funde and gestorben.held.plaetze["waffe"] == angelegt \
				and gestorben.statistik["gegenstaende"] == 1
		nach_tod.append([rucksack.duplicate(true), gestorben.rng.state])
	pruefe(tod_gilt and funde.size() == 3, "Nach einem Tod mit drei Funden fehlen genau zwei, angelegte Ausrüstung und Rucksack bleiben")
	pruefe(nach_tod[0] == nach_tod[1], "Derselbe Seed ergibt denselben Verlust")
	# Abbruch durch das Zeitlimit und durch einen Endkampf: Die Funde bleiben in der Hölle.
	var abbruch_gilt: bool = true
	for grund: String in ["zeitlimit", "rueckruf"]:
		var abgebrochen := Welt.new(SimWerte.new(), 4, "mittel", Welt.OHNE_BOT, 0)
		if grund == "zeitlimit":
			abgebrochen.werte.max_tage = 1
		else:
			var abschnitt: Front.Abschnitt = abgebrochen.front.abschnitte[0]
			abgebrochen._linien_fallen([abschnitt])
			abschnitt.zustand = 0.01
			abgebrochen.profil.endkampf = 1.0
		var energie_vorher: float = abgebrochen.held.energie - abgebrochen.uebergangskosten(1)
		var fehler: String = abgebrochen.fuehre_aus(energie, Welt.Ausgang.new("erfolg", 1.0, 1.0, zwei))
		abbruch_gilt = abbruch_gilt and fehler.is_empty() and abgebrochen.held.rucksack.is_empty() \
				and abgebrochen.erz == 0.0 and abgebrochen.held.energie == energie_vorher \
				and abgebrochen.statistik["gegenstaende"] == 0 \
				and (abgebrochen.ende == "zeitlimit" if grund == "zeitlimit" else abgebrochen.statistik["endkaempfe"] == 1)
	pruefe(abbruch_gilt, "Bricht ein Endkampf oder das Weltende den Einsatz ab, bleiben die Funde wie die Beute in der Hölle")
	# Abgelehnt: Funde eines Verteidigungseinsatzes und ein ungültiger Fund.
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	var verteidigen := Option.new("verteidigen", 1)
	var einer: Array[Dictionary] = [funde[2]]
	var mit_funden := Welt.Ausgang.new("erfolg", 0.0, 0.0, einer)
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(verteidigen, mit_funden))
			and welt.fuehre_aus(verteidigen, mit_funden) == "Ein Verteidigungseinsatz bringt keine Funde.",
			"Meldet ein Verteidigungseinsatz Funde, lehnt die Welt den Ausgang mit einer Meldung ab")
	var falsch: Dictionary = funde[2].duplicate(true)
	falsch["platz"] = "schild"
	var kaputt: Array[Dictionary] = [funde[2], falsch]
	var ungueltig := Welt.Ausgang.new("erfolg", 1.0, 0.0, kaputt)
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(energie, ungueltig))
			and welt.fuehre_aus(energie, ungueltig).begins_with("Fund 2 des Ausgangs ist ungültig. Unbekannter Platz"),
			"Ist ein gemeldeter Fund ungültig, lehnt die Welt den Ausgang mit einer Meldung ab")


## Zahlenmodell: Der Bot findet Gegenstände nur bei einem gewürfelten Erfolg in der
## Hölle und legt den mit höherem Wert an. Abgeschaltet entsteht keiner.
func _teste_gegenstaende_im_bot_lauf() -> void:
	var gefunden: int = 0
	var gleich: bool = true
	var stimmig: bool = true
	var angelegt: int = 0
	for seed_wert in range(1, 21):
		var welt := Welt.new(SimWerte.new(), seed_wert, "mittel", "gemischt", 0)
		var zweite := Welt.new(SimWerte.new(), seed_wert, "mittel", "gemischt", 0)
		welt.spiele()
		zweite.spiele()
		gleich = gleich and welt.held.rucksack == zweite.held.rucksack and welt.held.plaetze == zweite.held.plaetze
		gefunden += welt.statistik["gegenstaende"]
		var vorhanden: int = welt.held.rucksack.size()
		for gegenstand: Dictionary in welt.held.rucksack:
			stimmig = stimmig and Gegenstand.pruefe(gegenstand).is_empty()
		for platz: String in welt.held.plaetze:
			var auf_platz: Dictionary = welt.held.plaetze[platz]
			if auf_platz.is_empty():
				continue
			vorhanden += 1
			angelegt += 1
			stimmig = stimmig and Gegenstand.pruefe(auf_platz).is_empty() and auf_platz["platz"] == platz
		stimmig = stimmig and vorhanden == welt.statistik["gegenstaende"] \
				and (welt.held.ausruestungswert() > 0) == (welt.held.wirksame_kraft() > welt.held.kraft)
	pruefe(gefunden > 20 and angelegt > 10 and stimmig,
			"Der Bot findet Gegenstände und legt sie an: %d gefunden, %d am Ende angelegt, alle gültig und auf ihrem Platz" % [gefunden, angelegt])
	pruefe(gleich, "Derselbe Seed bringt dem Bot dieselben Gegenstände auf denselben Plätzen")

	# Der Bot legt je Platz den Gegenstand mit dem höchsten Wert an, gleich in welcher Reihenfolge sie liegen.
	var bot := Welt.new(SimWerte.new(), 1, "mittel", "verteidigen", 0)
	var schwache: Dictionary = _gegenstand("waffe", "staerke", [1])
	var mittlere: Dictionary = _gegenstand("waffe", "staerke", [3])
	var starke: Dictionary = _gegenstand("waffe", "macht", [3, 2])
	var helm: Dictionary = _gegenstand("helm", "zaehigkeit", [2])
	for gegenstand: Dictionary in [mittlere, helm, starke, schwache]:
		bot.held.rucksack.append(gegenstand.duplicate(true))
	bot.spieler.verwalte(bot)
	pruefe(bot.held.plaetze["waffe"] == starke and bot.held.plaetze["helm"] == helm and bot.held.ausruestungswert() == 7
			and bot.held.rucksack.size() == 2 and mittlere in bot.held.rucksack and schwache in bot.held.rucksack,
			"Der Bot legt je Platz den Gegenstand mit dem höchsten Wert an, die übrigen bleiben im Rucksack")
	var plaetze: Dictionary = bot.held.plaetze.duplicate(true)
	bot.held.rucksack.append(_gegenstand("waffe", "staerke", [3, 2]))
	bot.spieler.verwalte(bot)
	pruefe(bot.held.plaetze == plaetze and bot.held.rucksack.size() == 3, "Bei gleichem Wert behält der Bot den angelegten Gegenstand")

	# Nur ein gewürfelter Erfolg bringt einen Gegenstand, aus der festen Reihe seiner Tiefe.
	var mit: int = 0
	var passend: bool = true
	var nie: bool = true
	for seed_wert in range(1, 31):
		for fall: String in ["erfolg", "misserfolg", "gespielt", "abgeschaltet"]:
			var werte := SimWerte.new()
			_test_profil(werte, 0.0, 0.0 if fall == "misserfolg" else 1.0)
			werte.gegenstand_chance = [1.0, 1.0, 1.0, 1.0]
			if fall == "abgeschaltet":
				werte.schalte_ab("ausruestung")
			var welt := Welt.new(werte, seed_wert, "test", "hoelle", 0)
			var option := Option.new("energie", -1, 2)
			var vorher: int = welt.rng.state
			welt.fuehre_aus(option, Welt.Ausgang.new("erfolg", 5.0) if fall == "gespielt" else null)
			if fall == "erfolg":
				if welt.held.rucksack.size() == 1 and welt.statistik["gegenstaende"] == 1:
					mit += 1
					passend = passend and welt.held.rucksack[0]["guete"] == Gegenstand.guete(werte, 2, werte.gegenstand_reihe[2]) \
							and Gegenstand.pruefe(welt.held.rucksack[0]).is_empty()
			else:
				nie = nie and welt.held.rucksack.is_empty() and welt.statistik["gegenstaende"] == 0 and welt.rng.state != vorher
	pruefe(mit >= 25 and passend, "Ein gewürfelter Erfolg in der Hölle bringt dem Bot bei Chance 1 einen Gegenstand (%d von 30)" % mit)
	pruefe(nie, "Ein Misserfolg, ein gespielter Ausgang und die abgeschaltete Regel bringen keinen Gegenstand")

	# Regression: Mit abgeschalteter Regel entsteht in ganzen Welten kein Gegenstand, die wirksame Kraft ist `kraft`.
	var leer: bool = true
	var einsaetze: int = 0
	for seed_wert in range(1, 11):
		var werte := SimWerte.new()
		werte.schalte_ab("ausruestung")
		var welt := Welt.new(werte, seed_wert, "mittel", "gemischt", 0)
		welt.spiele()
		einsaetze += welt.statistik["energie"]
		leer = leer and welt.held.rucksack.is_empty() and welt.held.ausruestungswert() == 0 and welt.statistik["gegenstaende"] == 0 \
				and welt.held.wirksame_kraft() == welt.held.kraft
	pruefe(leer and einsaetze > 20, "Mit abgeschalteter Regel entsteht im Bot-Lauf kein Gegenstand, und die wirksame Kraft ist gleich `kraft`")
	pruefe("ausruestung" in Lauf.ABSCHALTBAR and not SimWerte.new().schalte_ab("gegenstaende"),
			"Die Regel ist in sim/lauf.gd unter dem Namen „ausruestung“ abschaltbar")


## Was gerade nicht gilt, liefert eine Meldung und lässt die Welt, wie sie ist.
func _teste_fehler_von_aussen() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
	var erfolg := Welt.Ausgang.new("erfolg")
	var energie := Option.new("energie", -1, 1)
	welt.erz = 5.0
	welt.front.abschnitte[2].gefallen = true
	welt.front.oeffne_durchbruch(welt.front.abschnitte[2])
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(Option.new("verteidigen", 1), erfolg)),
			"„verteidigen“ ohne offenen Durchbruch wird abgelehnt")
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(Option.new("verteidigen", 2), erfolg)),
			"„verteidigen“ in einem gefallenen Abschnitt wird abgelehnt")
	pruefe(_abgelehnt(welt, welt.weise_zu.bind(0)), "Zuweisen ohne Einheit in der Reserve wird abgelehnt")
	var nicht_angeboten: bool = true
	for option: Option in [Option.new("energie", -1, 2), Option.new("nachschub", 0, 1), Option.new("portal", 0, 3),
			Option.new("fuerst", -1, 3), Option.new("verteidigen", 7), Option.new("tanzen")]:
		nicht_angeboten = nicht_angeboten and _abgelehnt(welt, welt.fuehre_aus.bind(option, erfolg))
	pruefe(nicht_angeboten, "Einsätze außerhalb von Schritt 3 und unbekannte Optionen werden abgelehnt")
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(null, erfolg)) and _abgelehnt(welt, welt.fuehre_aus.bind(null, null)),
			"Eine fehlende Option wird abgelehnt")
	var ungueltig: bool = true
	for ausgang: Welt.Ausgang in [null, Welt.Ausgang.new("sieg"), Welt.Ausgang.new("erfolg", -1.0),
			Welt.Ausgang.new("erfolg", NAN), Welt.Ausgang.new("tod", INF), Welt.Ausgang.new("erfolg", 1.0, -1.0),
			Welt.Ausgang.new("erfolg", 1.0, NAN), Welt.Ausgang.new("tod", 0.0, INF)]:
		ungueltig = ungueltig and _abgelehnt(welt, welt.fuehre_aus.bind(energie, ausgang))
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	ungueltig = ungueltig and _abgelehnt(welt, welt.fuehre_aus.bind(Option.new("warten"), erfolg))
	pruefe(ungueltig, "Ein fehlender oder ungültiger Ausgang wird abgelehnt, auch mit ungültigem Erz")
	var verteidigen := Option.new("verteidigen", 1)
	var zu_viel := Welt.Ausgang.new("erfolg", werte.verteidigung_energie + 0.1)
	var mit_erz := Welt.Ausgang.new("erfolg", 1.0, 0.5)
	var fund: Array[Dictionary] = [{"platz": "helm", "seltenheit": "gewoehnlich", "guete": 1, "boni": [{"attribut": "macht", "betrag": 1}]}]
	var mit_fund := Welt.Ausgang.new("erfolg", 1.0, 0.0, fund)
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(verteidigen, zu_viel)) and welt.fuehre_aus(verteidigen, zu_viel).contains("höchstens")
			and _abgelehnt(welt, welt.fuehre_aus.bind(verteidigen, mit_erz)) and welt.fuehre_aus(verteidigen, mit_erz).contains("kein Erz")
			and _abgelehnt(welt, welt.fuehre_aus.bind(verteidigen, mit_fund)) and welt.fuehre_aus(verteidigen, mit_fund).contains("keine Funde"),
			"Ein Verteidigungseinsatz mit mehr Energie als in den Werten, mit Erz oder mit Funden wird mit Meldung abgelehnt")
	var leer := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
	leer.held.energie = 50.0
	pruefe(_abgelehnt(leer, leer.befestige.bind(0, 0.0000005)) and _abgelehnt(leer, leer.befestige.bind(0, 1.0)),
			"Ohne Erz gilt kein Befestigen, auch wenn der Held Energie hat: Die Währungen sind getrennt")
	pruefe(_abgelehnt(welt, welt.befestige.bind(0, 5.5)) and _abgelehnt(welt, welt.befestige.bind(0, 5.0000005))
			and _abgelehnt(welt, welt.befestige.bind(0, 0.0)) and _abgelehnt(welt, welt.befestige.bind(0, NAN)),
			"Befestigen mit mehr Erz als vorhanden oder ohne Erz wird abgelehnt")
	welt.front.trupps.append(Trupp.new(SimWerte.BASIS, welt.werte.einheit_staerke))
	pruefe(_abgelehnt(welt, welt.befestige.bind(2, 1.0)) and _abgelehnt(welt, welt.weise_zu.bind(2)),
			"Ein gefallener Abschnitt nimmt weder Befestigung noch Einheiten")
	pruefe(_abgelehnt(welt, welt.befestige.bind(3, 1.0)) and _abgelehnt(welt, welt.weise_zu.bind(-1)),
			"Ein Abschnitt, den es nicht gibt, wird abgelehnt")
	welt.held.energie = welt.held.aufstiegskosten() - 0.5
	pruefe(_abgelehnt(welt, welt.steige_auf) and welt.erz == 5.0,
			"Aufsteigen ohne genug Energie wird abgelehnt, auch wenn die Basis Erz hat: Die Währungen sind getrennt")
	welt.held.regeneration = 2
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(energie, erfolg)) and _abgelehnt(welt, welt.fuehre_aus.bind(Option.new("warten"), null)),
			"Während der Regeneration gilt kein Einsatz und kein Warten")
	welt.held.regeneration = 0
	welt.held.energie = 100.0
	welt.ende = "zeitlimit"
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(energie, erfolg)) and _abgelehnt(welt, welt.beende_tag)
			and _abgelehnt(welt, welt.befestige.bind(0, 1.0))
			and _abgelehnt(welt, welt.weise_zu.bind(0)) and _abgelehnt(welt, welt.steige_auf),
			"Nach dem Ende der Welt gilt keine Handlung mehr")


## Wahr, wenn die Aktion eine Meldung liefert und die Welt nicht ändert.
func _abgelehnt(welt: Welt, aktion: Callable) -> bool:
	var vorher: Array = _abdruck(welt)
	var meldung: String = aktion.call()
	return not meldung.is_empty() and _abdruck(welt) == vorher


## Alles, was eine Handlung an der Welt ändern kann, samt dem Stand des Zufalls.
func _abdruck(welt: Welt) -> Array:
	var bild: Array = [welt.tag, welt.ende, welt.ursache, welt.ursachen.duplicate(), welt.rng.state, welt.erz,
			welt.reserve_einheiten, welt.versorgung, welt.rueckhalt, welt.gerettete, welt.verlorene, welt.gefangene,
			welt.befreite, welt.statistik.duplicate(), welt.verlauf_linien.duplicate(), welt.held.energie, welt.held.kraft,
			welt.held.attribute.duplicate(), welt.held.talente.duplicate(), welt.held.rucksack.duplicate(true),
			welt.held.plaetze.duplicate(true), welt.held.regeneration, welt.held.tode, welt.held.taten,
			welt.kirche.reserve, welt.fuerst.budget, welt.front.durchbrueche]
	for trupp in welt.front.trupps:
		bild.append([trupp.ort, trupp.staerke, trupp.tempo, trupp.weg.duplicate(), trupp.marsch_tage, trupp.rueckweg])
	for abschnitt in welt.front.abschnitte:
		bild.append_array([abschnitt.linie, abschnitt.zustand, abschnitt.truppen_eigen, abschnitt.truppen_kirche,
				abschnitt.befestigung, abschnitt.aufmarsch, abschnitt.sturm_tage, abschnitt.portale, abschnitt.bevoelkerung,
				abschnitt.gefallen, abschnitt.durchbruch_tage, abschnitt.abzug_in, abschnitt.wiederhergestellt])
	return bild


## Nach einer Niederlage nennt die Welt bis zu drei Ursachen des gefallenen Abschnitts,
## die größte zuerst und nur solche mit Mehrverlust. Die größte bleibt `ursache` für die CSV.
func _teste_ursachen() -> void:
	var werte := SimWerte.new()
	var stimmen: bool = true
	var niederlagen: int = 0
	var mit_dreien: int = 0
	for seed_wert in range(1, 41):
		var welt := Welt.new(werte, seed_wert, "mittel", "gemischt", 0)
		welt.spiele()
		if welt.ende != "thron":
			stimmen = stimmen and welt.ursachen.is_empty()
			continue
		niederlagen += 1
		var gefallen: Front.Abschnitt = null
		for abschnitt in welt.front.abschnitte:
			if abschnitt.gefallen:
				gefallen = abschnitt
		var gewichte: Array[float] = []
		for name_ursache: String in welt.ursachen:
			gewichte.append(gefallen.ursachen[name_ursache])
		var sortiert: Array[float] = gewichte.duplicate()
		sortiert.sort()
		sortiert.reverse()
		var positiv: int = 0
		for name_ursache: String in gefallen.ursachen:
			positiv += 1 if gefallen.ursachen[name_ursache] > 0.0 else 0
		stimmen = stimmen and gewichte == sortiert and welt.ursachen.size() == mini(positiv, Welt.URSACHEN_IM_BERICHT) \
				and welt.ursachen[0] == welt.ursache and gewichte[-1] > 0.0
		mit_dreien += 1 if welt.ursachen.size() == 3 else 0
	pruefe(niederlagen > 0 and mit_dreien > 0 and stimmen,
			"Nach einer Niederlage nennt die Welt bis zu drei Ursachen nach Gewicht, die größte zuerst (%d Niederlagen, %d mit drei)"
			% [niederlagen, mit_dreien])
	var bot := Welt.new(werte, 42, "mittel", "gemischt", 0)
	bot.spiele()
	pruefe(bot.ende == "thron" and bot.ursachen.size() == 3, "Seed 42 endet am Thron mit drei Ursachen: %s" % [bot.ursachen])


## Aus festen Gewichten des gefallenen Abschnitts nennt die Welt die drei größten nach Gewicht.
## Hat er nur eine Ursache mit Mehrverlust, nennt sie nur diese. Ohne jede bleibt die Liste
## leer, `ursache` nennt wie bisher die erste.
func _teste_feste_ursachen() -> void:
	var faelle: Array[Array] = [
		[{"schuebe": 1.0, "stuerme": 4.0, "portale": 5.0, "durchbrueche": 2.0, "truppenmangel": 3.0},
				["portale", "stuerme", "truppenmangel"], "portale", "fünf Ursachen"],
		[{"portale": 5.0}, ["portale"], "portale", "einer Ursache"],
		[{}, [], "schuebe", "keiner Ursache"],
	]
	for fall in faelle:
		var gewichte: Dictionary = fall[0]
		var erwartet: Array[String] = []
		erwartet.assign(fall[1])
		var groesste: String = fall[2]
		var werte := SimWerte.new()
		werte.profile["chancenlos"] = SimWerte.Profil.new("chancenlos", [0.5, 0.5, 0.5, 0.5], [0.1, 0.1, 0.1, 0.1], 0.0, 0.0)
		var welt := Welt.new(werte, 5, "chancenlos", Welt.OHNE_BOT, 0)
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
		for name_ursache: String in abschnitt.ursachen:
			abschnitt.ursachen[name_ursache] = gewichte.get(name_ursache, 0.0)
		# Der Endkampf um den Thron hat hier die kleinste Chance. Gewinnt der Held ihn doch, folgt der nächste.
		for versuch in 50:
			if welt.ende.is_empty():
				welt._endkampf(abschnitt)
		pruefe(welt.ende == "thron" and welt.ursachen == erwartet and welt.ursache == groesste,
				"Mit %s nennt die Welt %s: %s" % [fall[3], erwartet, welt.ursachen])


## Die Spanne der Prognose: Stürmt das sichtbare Heer, fällt die Linie so früh, wie es
## tage_bis_fall() nach einem echten Sturm rechnet.
func _teste_prognose_spanne() -> void:
	var werte := SimWerte.new()
	var front := Front.new(werte)
	var abschnitt: Front.Abschnitt = front.abschnitte[0]
	var ohne_heer: float = front.tage_bis_fall(abschnitt, werte.grunddruck, 1.0)
	abschnitt.aufmarsch = werte.sturm_minimum - 1.0
	pruefe(ohne_heer < Front.PROGNOSE_HORIZONT and front.tage_bis_fall_bei_sturm(abschnitt, werte.grunddruck, 1.0) == ohne_heer,
			"Prognose: Ein Heer unter dem Sturm-Minimum ergibt keine Spanne")
	abschnitt.aufmarsch = 80.0
	var bei_sturm: float = front.tage_bis_fall_bei_sturm(abschnitt, werte.grunddruck, 1.0)
	pruefe(bei_sturm >= 1.0 and bei_sturm < ohne_heer and front.tage_bis_fall(abschnitt, werte.grunddruck, 1.0) == ohne_heer,
			"Prognose: Ein sichtbares Heer verkürzt nur die untere Grenze (%d bis %d Tage)" % [bei_sturm, ohne_heer])
	# Der Sturm, wie ihn Fuerst.handle auslöst.
	abschnitt.sturm_tage = werte.sturm_dauer
	abschnitt.sturm_druck = abschnitt.aufmarsch * werte.sturm_wirkung
	abschnitt.aufmarsch = 0.0
	front.oeffne_durchbruch(abschnitt)
	pruefe(front.tage_bis_fall(abschnitt, werte.grunddruck, 1.0) == bei_sturm
			and front.tage_bis_fall_bei_sturm(abschnitt, werte.grunddruck, 1.0) == bei_sturm,
			"Prognose: Die untere Grenze ist die Prognose nach dem Sturm des Heers, im Sturm gibt es keine Spanne")


func _teste_setze() -> void:
	var werte := SimWerte.new()
	pruefe(werte.setze("grunddruck=90").is_empty() and werte.grunddruck == 90.0, "--setze ändert eine Zahl")
	pruefe(werte.setze("sturm_dauer=4").is_empty() and werte.sturm_dauer == 4, "--setze ändert eine ganze Zahl")
	pruefe(werte.setze("bremse_rivalen=false").is_empty() and not werte.bremse_rivalen, "--setze ändert einen Wahrheitswert")
	pruefe(werte.setze("beute=0/10/30/60").is_empty() and werte.beute == [0.0, 10.0, 30.0, 60.0], "--setze ändert eine Liste")
	var vorher: Array[float] = werte.beute.duplicate()
	pruefe(not werte.setze("beute=0/10/30").is_empty() and werte.beute == vorher, "Eine Liste mit falscher Länge wird abgelehnt")
	pruefe(not werte.setze("beute=0/x/30/60").is_empty() and werte.beute == vorher, "Eine Liste mit Text wird abgelehnt")
	var lohn: float = werte.verteidigung_energie
	pruefe(werte.setze("verteidigung_energie=-1").contains("Menge ab 0") and werte.verteidigung_energie == lohn
			and werte.setze("verteidigung_energie=0").is_empty() and werte.verteidigung_energie == 0.0,
			"--setze lehnt eine negative Energie der Verteidigung ab und nimmt 0 an")
	var anteil: float = werte.bot_anteil_front
	for ungueltig: String in ["-0.1", "1.5"]:
		pruefe(werte.setze("bot_anteil_front=" + ungueltig).contains("0 bis 1") and werte.bot_anteil_front == anteil,
				"--setze lehnt den Bot-Anteil %s ab und erhält den bisherigen Anteil" % ungueltig)
	for grenze: int in [0, 1]:
		pruefe(werte.setze("bot_anteil_front=%d" % grenze).is_empty() and werte.bot_anteil_front == grenze,
				"--setze akzeptiert den Bot-Anteil %d" % grenze)
	pruefe(not werte.setze("grundruck=90").is_empty(), "Ein unbekannter Name wird abgelehnt")
	pruefe(not werte.setze("sturm_dauer=2.5").is_empty() and werte.sturm_dauer == 4, "Eine Kommazahl für eine ganze Zahl wird abgelehnt")
	pruefe(not werte.setze("profile=1").is_empty(), "Werte ohne Zahl lassen sich nicht setzen")
	pruefe(werte.setze("kraft_kosten=0.01").is_empty() and werte.kraft_kosten == 0.01,
			"Der Mindestpreis von 0,01 Energie ist zulässig")
	pruefe(werte.setze("kraft_kosten=0.0099").contains("0.01") and werte.kraft_kosten == 0.01,
			"Ein zu kleiner Preis meldet die Untergrenze und lässt die Kosten unverändert")
	pruefe(not werte.setze("beute=2/10/30/-1e400").is_empty() and werte.beute == vorher,
			"Ein nicht endlicher Listeneintrag lässt die ganze Liste unverändert")
	var reihen: int = werte.gegenstand_reihen_je_guete
	var reihe: Array[int] = werte.gegenstand_reihe.duplicate()
	pruefe(werte.setze("gegenstand_reihen_je_guete=99999999999999999999").contains("64-Bit-Bereich")
			and werte.setze("gegenstand_reihe=0/2/2/99999999999999999999").contains("64-Bit-Bereich")
			and werte.setze("sturm_dauer=-99999999999999999999").contains("64-Bit-Bereich")
			and werte.gegenstand_reihen_je_guete == reihen and werte.gegenstand_reihe == reihe and werte.sturm_dauer == 4,
			"Eine ganze Zahl außerhalb des 64-Bit-Bereichs wird abgelehnt, auch in einer Liste, und der Wert bleibt")
	var grenzen := SimWerte.new()
	pruefe(grenzen.setze("gegenstand_reihen_je_guete=+0009223372036854775807,sturm_dauer=-9223372036854775807").is_empty()
			and grenzen.gegenstand_reihen_je_guete == 9223372036854775807 and grenzen.sturm_dauer == -9223372036854775807,
			"Der größte int ist zulässig, auch mit Vorzeichen und führenden Nullen")
	for name_wert: String in ["GEGENSTAND_TIEFEN", "KRAFT_MIN_KOSTEN", "GEGENSTAND_SPANNEN"]:
		pruefe(werte.setze(name_wert + "=1").contains("ist eine Konstante"), "Konstante erkannt: " + name_wert)
	for falsch: String in ["gegenstand_reihen_je_guete=0", "gegenstand_guete_je_tiefe=-1", "gegenstand_reihe=0/1/2/-1",
			"gegenstand_chance=0/0.5/1/-0.1", "gegenstand_chance=1.1/0/0/0", "gegenstand_chance_selten=-0.1",
			"gegenstand_chance_selten=1.1", "gegenstand_chance_aussergewoehnlich=-0.1",
			"gegenstand_chance_aussergewoehnlich=1.1", "ausruestung_kraft_je_punkt=-3", "ausruestung_kraft_je_punkt=1e308"]:
		pruefe(not werte.setze(falsch).is_empty(), "Ungültiger Ausrüstungswert wird abgelehnt: " + falsch)
	pruefe(not werte.setze("grunddruck=1,gegenstand_chance_selten=0.95").is_empty()
			and werte.grunddruck == 90.0 and werte.gegenstand_chance_selten == 0.3,
			"Eine zu hohe Chancensumme lässt alle Werte unverändert")
	pruefe(werte.setze("gegenstand_chance_selten=1,gegenstand_chance_aussergewoehnlich=0").is_empty()
			and werte.gegenstand_chance_selten == 1.0 and werte.gegenstand_chance_aussergewoehnlich == 0.0,
			"Die endgültige Chancensumme 1 ist erlaubt, auch wenn die erste Zuweisung allein sie überschreitet")
	pruefe(werte.setze("gegenstand_reihen_je_guete=1,gegenstand_guete_je_tiefe=0,gegenstand_reihe=0/0/0/0,"
			+ "gegenstand_chance=0/1/0/1,ausruestung_kraft_je_punkt=0").is_empty(),
			"Die Grenzen für Reihen, Güte, Fundchance und Kraft je Punkt sind zulässig")


func _teste_aufruf() -> void:
	var csv: String = OS.get_user_data_dir().path_join("test_sim.csv")
	var ausgabe: Array = []
	var code: int = OS.execute(OS.get_executable_path(), _aufruf(["--welten", "3", "--profile", "mittel",
			"--stufen", "0", "--setze", "gegenstand_chance_selten=0.95",
			"--setze", "gegenstand_chance_aussergewoehnlich=0.05", "--csv", csv]), ausgabe, true)
	var text: String = "".join(ausgabe)
	pruefe(code == 0 and "Zielwerte" in text and "Heldenstufe" in text and "Bonuspunkte" in text,
			"sim/lauf.gd druckt die mittlere Heldenstufe und die angelegte Ausrüstung und prüft die Zielwerte")
	# Bei drei Welten liegen viel zu wenige zur Halbzeit zurück: Die Aufholquote
	# erscheint mit "-", aufgeholten und zurückliegenden Welten und der Mindestzahl,
	# ohne Prozentzahl und ohne ✓ oder ✗. Gesucht wird nur nach ASCII-Text, weil
	# OS.execute die Ausgabe unter Windows nicht als UTF-8 liest.
	var zeilen_aufholen: Array[String] = []
	for zeile: String in text.split("\n"):
		if "holt auf" in zeile or "holen auf" in zeile:
			zeilen_aufholen.append(zeile.strip_edges(false, true))
	var aufholen: String = zeilen_aufholen[0] if zeilen_aufholen.size() == 1 else ""
	var anzahl: RegExMatch = RegEx.create_from_string("(\\d+) von (\\d+) holen auf").search(aufholen)
	pruefe(aufholen.begins_with("  -  ") and "ab %d " % Lauf.AUFHOLQUOTE_AB_ZURUECK in aufholen and not "%" in aufholen
			and anzahl != null and anzahl.get_string(2).to_int() < Lauf.AUFHOLQUOTE_AB_ZURUECK,
			"Zu wenige zurückliegende Welten: Aufholquote mit - statt bewertet")
	var datei := FileAccess.open(csv, FileAccess.READ)
	var zeilen: PackedStringArray = datei.get_as_text().strip_edges().split("\n") if datei else PackedStringArray()
	pruefe(zeilen.size() == 1 + 3 * 3 and zeilen[0].begins_with("seed,profil,strategie")
			and zeilen[0].strip_edges().ends_with(",befreite,gegenstaende,ausruestung"),
			"Die CSV hat eine Kopfzeile und je Welt eine Zeile, die Spalten der Ausrüstung stehen am Ende")
	for falsch: Array in [["--welten", "0"], ["--profile", "mittelmaessig"], ["--setze", "grundruck=90"],
			["--setze", "kraft_kosten=0"], ["--setze", "kraft_kostenanstieg=-1"],
			["--setze", "gegenstand_reihen_je_guete=0"], ["--setze", "gegenstand_chance_selten=0.95"],
			["--setze", "gegenstand_chance_selten=0.6", "--setze", "gegenstand_chance_aussergewoehnlich=0.5"],
			["--setze", "ausruestung_kraft_je_punkt=1e400"], ["--setze", "GEGENSTAND_TIEFEN=5"],
			["--setze", "GEGENSTAND_SPANNEN=1/2/3/4/5/6/7/8"], ["--setze", "gegenstand_reihen_je_guete=99999999999999999999"],
			["--setze", "kraft_kosten=0.000000000001,kraft_kostenanstieg=0,start_energie_held=0,max_tage=1"], ["--unbekannt"]]:
		# Bei einer Regression nur eine Welt spielen und die CSV des Tests verwenden.
		var argumente: Array = ["--welten", "1", "--profile", "mittel", "--strategien", "gemischt", "--stufen", "0", "--csv", csv]
		argumente.append_array(falsch)
		code = OS.execute(OS.get_executable_path(), _aufruf(argumente), [], true)
		pruefe(code == 2, "Ungültiger Aufruf endet mit Code 2: %s" % " ".join(falsch))


func _aufruf(argumente: Array) -> PackedStringArray:
	var liste := PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"),
			"--script", "res://sim/lauf.gd", "--"])
	liste.append_array(PackedStringArray(argumente))
	return liste


## Eigener Pfad je Lauf, user:// hängt am Projektnamen und ist für alle Läufe derselbe.
func _spielstand_pfad(name_datei: String) -> String:
	return "user://test_sim_%d_%s.spielstand" % [OS.get_process_id(), name_datei]


func _entferne(pfad: String) -> void:
	for datei: String in [pfad, pfad + ".neu"]:
		if FileAccess.file_exists(datei):
			DirAccess.remove_absolute(datei)


## Sichert die Welt und lädt sie zurück. null, wenn eins davon scheitert.
func _gesichert_und_geladen(welt: Welt, pfad: String) -> Welt:
	var fehler: String = Spielstand.speichere(welt, pfad)
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
	if not fehler.is_empty() or not geladen.fehler.is_empty():
		printerr("  ", fehler, geladen.fehler)
		return null
	return geladen.welt


## Happy Path: Eine Welt ohne Bot wird nach einigen Tagen gesichert, geladen und mit festen
## Ausgängen zu Ende gespielt. Sie endet wie dieselbe Welt ohne Unterbrechung.
func _teste_spielstand_von_aussen() -> void:
	var pfad: String = _spielstand_pfad("aussen")
	var gleich: bool = true
	var unterbrochen: int = 0
	for seed_wert in range(1, 6):
		var durchgehend := Welt.new(SimWerte.new(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
		_fuehre_von_aussen(durchgehend)
		var welt := Welt.new(SimWerte.new(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
		# Mehrfach sichern und laden, auch mitten in einer Regeneration.
		for bis_tag: int in [3, 8, 13, 21]:
			_fuehre_von_aussen(welt, bis_tag)
			if not welt.ende.is_empty():
				break
			var vorher: Array = _abdruck(welt)
			var geladen: Welt = _gesichert_und_geladen(welt, pfad)
			gleich = gleich and geladen != null and _abdruck(geladen) == vorher and geladen != welt
			if geladen == null:
				break
			welt = geladen
			unterbrochen += 1
		_fuehre_von_aussen(welt)
		gleich = gleich and _abdruck(welt) == _abdruck(durchgehend) and welt.ursachen == durchgehend.ursachen \
				and welt.held.tode > 0 and welt.statistik["tage_regeneration"] > 0
	_entferne(pfad)
	pruefe(gleich and unterbrochen >= 10, "Spielstand: Eine geladene Welt ohne Bot endet mit denselben Tagen, Toden und "
			+ "derselben Statistik wie ohne Unterbrechung (%d Unterbrechungen)" % unterbrochen)


## Auch eine Welt mit Bot und allen Einsatzarten, Portalen und Befreiten läuft nach dem Laden gleich weiter.
func _teste_spielstand_bot() -> void:
	var pfad: String = _spielstand_pfad("bot")
	var gleich: bool = true
	var portale: int = 0
	var befreite: float = 0.0
	for seed_wert in range(1, 6):
		var durchgehend := Welt.new(SimWerte.new(), seed_wert, "stark", "gemischt", 2)
		durchgehend.spiele()
		var welt := Welt.new(SimWerte.new(), seed_wert, "stark", "gemischt", 2)
		var schritte: int = 0
		while gleich and welt.ende.is_empty():
			if schritte % 7 == 3:
				var geladen: Welt = _gesichert_und_geladen(welt, pfad)
				gleich = gleich and geladen != null and geladen.spieler != null and geladen.spieler.strategie == "gemischt"
				if not gleich:
					break
				welt = geladen
			schritte += 1
			# Ein Schritt wie in Welt.spiele(), über die öffentlichen Handlungen.
			if welt.held.regeneration > 0:
				gleich = gleich and welt.beende_tag().is_empty()
				continue
			welt.spieler.verwalte(welt)
			gleich = gleich and welt.fuehre_aus(welt.spieler.waehle(welt, welt.optionen_held())).is_empty()
		gleich = gleich and _abdruck(welt) == _abdruck(durchgehend) and welt.held.artefakte == durchgehend.held.artefakte \
				and welt.fuerst.persoenlichkeit == durchgehend.fuerst.persoenlichkeit \
				and welt.kirche.persoenlichkeit == durchgehend.kirche.persoenlichkeit
		if not gleich:
			break
		portale += welt.statistik["portale_geschlossen"]
		befreite += welt.befreite
	_entferne(pfad)
	pruefe(gleich and portale > 0 and befreite > 0.0,
			"Spielstand: Eine Welt mit Bot läuft nach jedem Laden weiter wie ohne Unterbrechung (%d Portale zu)" % portale)


## Jedes Feld der Weltsimulation steht im Spielstand oder ist mit Grund ausgenommen.
## So fällt ein neues Feld auf, das im Spielstand fehlen würde.
func _teste_spielstand_vollstaendig() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", "gemischt", 0)
	var objekte: Dictionary = {
		"Welt": [welt, Spielstand.FELDER_WELT], "Front": [welt.front, Spielstand.FELDER_FRONT],
		"Front.Abschnitt": [welt.front.abschnitte[0], Spielstand.FELDER_ABSCHNITT],
		"Trupp": [welt.front.trupps[0], Spielstand.FELDER_TRUPP],
		"SimHeld": [welt.held, Spielstand.FELDER_HELD],
		"Fuerst": [welt.fuerst, Spielstand.FELDER_FUERST], "Kirche": [welt.kirche, Spielstand.FELDER_KIRCHE],
		"Bot": [welt.spieler, [] as Array[String]],
	}
	var fehlend: Array[String] = []
	var geprueft: int = 0
	for klasse: String in objekte:
		var objekt: Object = objekte[klasse][0]
		var felder: Array[String] = objekte[klasse][1]
		for eigenschaft: Dictionary in (objekt.get_script() as Script).get_script_property_list():
			var feld: String = eigenschaft["name"]
			if eigenschaft["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
				continue
			geprueft += 1
			var pfad: String = "%s.%s" % [klasse, feld]
			if not feld in felder and not Spielstand.NICHT_GESICHERT.has(pfad):
				fehlend.append(pfad)
	pruefe(fehlend.is_empty() and geprueft > 60, "Spielstand: Jedes der %d Felder der Welt ist gesichert oder mit Grund ausgenommen, offen: %s"
			% [geprueft, fehlend])


## Endet das Spiel in einem Einsatz, zählt er beim Laden als Tod ohne Beute (Konzept 7).
func _teste_spielstand_abbruch_im_einsatz() -> void:
	var pfad: String = _spielstand_pfad("abbruch")
	var welt := Welt.new(SimWerte.new(), 4, "mittel", Welt.OHNE_BOT, 0)
	_fuehre_von_aussen(welt, 6)
	var option: Option = null
	for angeboten in welt.optionen_held():
		if angeboten.art == "energie":
			option = angeboten
	var tode: int = welt.held.tode
	var fehler: String = Spielstand.speichere(welt, pfad, option)
	var inhalt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
	# Dieselbe Welt mit dem Tod im Einsatz, ohne Spielstand.
	pruefe(option != null and fehler.is_empty() and welt.fuehre_aus(option, Welt.Ausgang.new("tod")).is_empty(),
			"Spielstand: Die Welt vor dem Einsatz ist mit dem laufenden Einsatz gesichert")
	pruefe(geladen.fehler.is_empty() and geladen.welt != null and geladen.abgebrochen != null
			and geladen.abgebrochen.art == "energie" and geladen.abbruch_als_tod and geladen.welt.held.tode == tode + 1
			and geladen.welt.held.regeneration > 0 and _abdruck(geladen.welt) == _abdruck(welt),
			"Spielstand: Der beim Beenden laufende Einsatz zählt beim Laden als Tod, mit Regeneration und Tagen")
	geladen = Spielstand.lade(pfad, SimWerte.new())
	pruefe(FileAccess.get_file_as_bytes(pfad) == inhalt and geladen.welt != null and _abdruck(geladen.welt) == _abdruck(welt),
			"Spielstand: Laden ändert die Datei nicht, ein zweites Laden verbucht denselben Tod")
	var ohne := Spielstand.lade(pfad, SimWerte.new())
	pruefe(ohne.welt != null and Spielstand.speichere(ohne.welt, pfad).is_empty()
			and Spielstand.lade(pfad, SimWerte.new()).abgebrochen == null,
			"Spielstand: Nach dem Sichern in der Basis steht kein laufender Einsatz mehr darin")
	_entferne(pfad)


## Der Endkampf bricht einen laufenden Hölleneinsatz ab, bevor die Welt einen Tod dafür verbucht.
func _teste_spielstand_abbruch_am_thron() -> void:
	var pfad: String = _spielstand_pfad("thron")
	var welt := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
	welt._linien_fallen([welt.front.abschnitte[0]])
	welt.front.abschnitte[0].zustand = 0.1
	welt.held.tode = 2
	var fehler: String = Spielstand.speichere(welt, pfad, Option.new("energie", -1, 1))
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
	pruefe(fehler.is_empty() and geladen.fehler.is_empty() and geladen.welt != null and geladen.abgebrochen != null
			and geladen.welt.statistik["endkaempfe"] == 1 and geladen.welt.ende.is_empty()
			and not geladen.abbruch_als_tod and geladen.welt.held.tode == 2,
			"Spielstand: Wenn der Endkampf den Helden zurückruft und die Welt weiterläuft, zählt kein zusätzlicher Tod")
	_entferne(pfad)


func _teste_spielstand_nebendatei() -> void:
	var pfad: String = _spielstand_pfad("nebendatei")
	var neu: String = pfad + ".neu"
	var welt := Welt.new(SimWerte.new(), 5, "mittel", Welt.OHNE_BOT, 0)
	welt.beende_tag()
	var fehler: String = Spielstand.speichere(welt, pfad)
	var inhalt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	var verschoben: Error = DirAccess.rename_absolute(pfad, neu)
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
	pruefe(fehler.is_empty() and verschoben == OK and geladen.fehler.is_empty()
			and geladen.welt != null and _abdruck(geladen.welt) == _abdruck(welt)
			and not FileAccess.file_exists(pfad) and FileAccess.get_file_as_bytes(neu) == inhalt,
			"Spielstand: Fehlt der Hauptstand, lässt sich die Nebendatei unverändert laden")
	# Ein Verzeichnis am Ziel lässt die Übernahme scheitern, das Schreiben der Nebendatei wäre möglich.
	var blockiert: Error = DirAccess.make_dir_absolute(pfad)
	welt.beende_tag()
	var uebernahme: String = Spielstand.speichere(welt, pfad)
	pruefe(blockiert == OK and uebernahme.contains("Spielstand " + ProjectSettings.globalize_path(pfad) + " lässt sich nicht durch")
			and uebernahme.contains(ProjectSettings.globalize_path(neu))
			and FileAccess.get_file_as_bytes(neu) == inhalt,
			"Spielstand: Scheitert die Übernahme der einzigen Nebendatei, bleibt sie beim nächsten Sicherungsversuch unverändert")
	var freigegeben: Error = DirAccess.remove_absolute(pfad)
	fehler = Spielstand.speichere(welt, pfad)
	geladen = Spielstand.lade(pfad, SimWerte.new())
	pruefe(freigegeben == OK and fehler.is_empty() and geladen.welt != null and _abdruck(geladen.welt) == _abdruck(welt)
			and FileAccess.file_exists(pfad) and not FileAccess.file_exists(neu),
			"Spielstand: Nach Freigabe des Hauptpfads wird dort der nächste Stand gesichert")
	_entferne(pfad)


## Ersetzt die Nutzdaten eines gültigen Spielstands, übernimmt aber Kennung und Version.
func _mit_spielstand_daten(echt: PackedByteArray, daten: Dictionary) -> PackedByteArray:
	var kopf: int = Spielstand.KENNUNG.length()
	var bytes: PackedByteArray = echt.slice(0, kopf + 8)
	var inhalt: PackedByteArray = var_to_bytes(daten)
	bytes.encode_u32(kopf + 4, inhalt.size())
	bytes.append_array(inhalt)
	return bytes


## Fehlerfall: Unlesbare, unvollständige, fremde und neuere Spielstände melden den Pfad,
## die Datei bleibt dabei unverändert. Auch Schreibfehler nennen den Pfad.
func _teste_spielstand_fehler() -> void:
	var pfad: String = _spielstand_pfad("fehler")
	var anzeige: String = ProjectSettings.globalize_path(pfad)
	var welt := Welt.new(SimWerte.new(), 5, "mittel", Welt.OHNE_BOT, 0)
	Spielstand.speichere(welt, pfad)
	var echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	var kopf: int = Spielstand.KENNUNG.length()
	var neuere: PackedByteArray = echt.duplicate()
	neuere.encode_u32(kopf, Spielstand.VERSION + 1)
	var bisherige: PackedByteArray = echt.duplicate()
	bisherige.encode_u32(kopf, Spielstand.VERSION - 1)
	var daten: Dictionary = bytes_to_var(echt.slice(kopf + 8))
	var mit_falschem_typ: Dictionary = daten.duplicate(true)
	var negativ: Dictionary = daten.duplicate(true)
	negativ["held"]["attribute"]["macht"] = -1
	var ueberzogen: Dictionary = daten.duplicate(true)
	ueberzogen["held"]["kraft"] = 1
	ueberzogen["held"]["attribute"]["staerke"] = 1
	ueberzogen["held"]["attribute"]["zaehigkeit"] = 2
	var ueberlauf: Dictionary = daten.duplicate(true)
	ueberlauf["held"]["kraft"] = SimHeld.MAX_KRAFT + 1
	var voll: int = welt.werte.held_talente_je_zweig["klinge"]
	var talent_zu_viel: Dictionary = daten.duplicate(true)
	talent_zu_viel["held"]["kraft"] = voll + 1
	talent_zu_viel["held"]["talente"]["klinge"] = voll + 1
	var talent_negativ: Dictionary = daten.duplicate(true)
	talent_negativ["held"]["talente"]["bollwerk"] = -1
	var talente_ueberzogen: Dictionary = daten.duplicate(true)
	talente_ueberzogen["held"]["kraft"] = 1
	talente_ueberzogen["held"]["talente"]["klinge"] = 1
	talente_ueberzogen["held"]["talente"]["bollwerk"] = 1
	var fremder_zweig: Dictionary = daten.duplicate(true)
	var talente: Dictionary = fremder_zweig["held"]["talente"]
	talente.erase("klinge")
	talente["glueck"] = 0
	mit_falschem_typ["welt"]["tag"] = "Tag eins"
	var ohne_statistik: Dictionary = daten.duplicate(true)
	var statistik: Dictionary = ohne_statistik["welt"]["statistik"]
	statistik["warterunden"] = statistik["tage_warten"]
	statistik.erase("tage_warten")
	var ohne_ursache: Dictionary = daten.duplicate(true)
	var ursachen: Dictionary = ohne_ursache["front"]["abschnitte"][0]["ursachen"]
	ursachen.erase("portale")
	var unterste_linie: Dictionary = daten.duplicate(true)
	unterste_linie["front"]["abschnitte"][0]["linie"] = -1
	var hoechste_linie: Dictionary = daten.duplicate(true)
	hoechste_linie["front"]["abschnitte"][1]["linie"] = welt.werte.linien_je_abschnitt
	var ungueltig_im_rucksack: Dictionary = daten.duplicate(true)
	(ungueltig_im_rucksack["held"]["rucksack"] as Array).append(
			{"platz": "waffe", "seltenheit": "selten", "guete": 2, "boni": [{"attribut": "staerke", "betrag": 2}]})
	var ungueltig_angelegt: Dictionary = daten.duplicate(true)
	ungueltig_angelegt["held"]["plaetze"]["helm"] = {"platz": "helm", "seltenheit": "gewoehnlich", "guete": 2,
			"boni": [{"attribut": "zaehigkeit", "betrag": 0}]}
	var fremder_platz: Dictionary = daten.duplicate(true)
	fremder_platz["held"]["plaetze"]["helm"] = _gegenstand("waffe", "staerke", [2])
	var fehlender_platz: Dictionary = daten.duplicate(true)
	(fehlender_platz["held"]["plaetze"] as Dictionary).erase("amulett")
	var faelle: Dictionary[String, PackedByteArray] = {
		"ungültiger Gegenstand im Rucksack": _mit_spielstand_daten(echt, ungueltig_im_rucksack),
		"ungültiger Gegenstand auf einem Platz": _mit_spielstand_daten(echt, ungueltig_angelegt),
		"Gegenstand auf fremdem Platz": _mit_spielstand_daten(echt, fremder_platz),
		"fehlender Platz": _mit_spielstand_daten(echt, fehlender_platz),
		"kein Spielstand": "Das ist kein Spielstand.".to_utf8_buffer(),
		"leer": PackedByteArray(),
		"unvollständig": echt.slice(0, echt.size() - 5),
		"unbekannte Version": neuere,
		"bisherige Version": bisherige,
		"negatives Attribut": _mit_spielstand_daten(echt, negativ),
		"überzogenes Punktebudget": _mit_spielstand_daten(echt, ueberzogen),
		"Punktebudget zu groß": _mit_spielstand_daten(echt, ueberlauf),
		"Talent außerhalb des Zweigs": _mit_spielstand_daten(echt, talent_zu_viel),
		"negative Zahl an Talenten": _mit_spielstand_daten(echt, talent_negativ),
		"überzogene Talentpunkte": _mit_spielstand_daten(echt, talente_ueberzogen),
		"fremder Zweig": _mit_spielstand_daten(echt, fremder_zweig),
		"falscher Typ": _mit_spielstand_daten(echt, mit_falschem_typ),
		"falscher Statistikschlüssel": _mit_spielstand_daten(echt, ohne_statistik),
		"fehlende Ursache": _mit_spielstand_daten(echt, ohne_ursache),
		"Linie unterhalb des Bereichs": _mit_spielstand_daten(echt, unterste_linie),
		"Linie oberhalb des Bereichs": _mit_spielstand_daten(echt, hoechste_linie),
	}
	var meldungen: Dictionary[String, String] = {
		"ungültiger Gegenstand im Rucksack": "Der Gegenstand an Stelle 0 des Rucksacks ist ungültig. Ein Gegenstand der Seltenheit selten hat 2 Boni",
		"ungültiger Gegenstand auf einem Platz": "Der Gegenstand auf dem Platz helm ist ungültig. Ein Bonus der Güte 2 hat 1 bis 3 ganze Punkte, nicht 0.",
		"Gegenstand auf fremdem Platz": "Auf dem Platz helm liegt ein Gegenstand für den Platz waffe.",
		"fehlender Platz": "held.plaetze hat abweichende Schlüssel",
		"kein Spielstand": "kein Spielstand von Hellbound", "leer": "kein Spielstand von Hellbound",
		"unvollständig": "unvollständig", "unbekannte Version": "unbekannte Version %d" % (Spielstand.VERSION + 1),
		"falscher Typ": "welt.tag fehlt oder hat den falschen Typ",
		"bisherige Version": "unbekannte Version %d" % (Spielstand.VERSION - 1),
		"negatives Attribut": "Das Attribut macht ist negativ",
		"überzogenes Punktebudget": "Mehr Attributpunkte verteilt",
		"Punktebudget zu groß": "Ungültige Heldenstufe",
		"Talent außerhalb des Zweigs": "Der Zweig klinge hat %d gewählte Talente, möglich sind 0 bis %d." % [voll + 1, voll],
		"negative Zahl an Talenten": "Der Zweig bollwerk hat -1 gewählte Talente, möglich sind 0 bis ",
		"überzogene Talentpunkte": "Mehr Talente gewählt als durch Stufen erworben.",
		"fremder Zweig": "held.talente hat abweichende Schlüssel",
		"falscher Statistikschlüssel": "welt.statistik hat abweichende Schlüssel",
		"fehlende Ursache": "abschnitt 0.ursachen hat abweichende Schlüssel",
		"Linie unterhalb des Bereichs": "Abschnitt 0 hat die ungültige Linie -1.",
		"Linie oberhalb des Bereichs": "Abschnitt 1 hat die ungültige Linie %d." % welt.werte.linien_je_abschnitt,
	}
	for fall: String in faelle:
		var datei := FileAccess.open(pfad, FileAccess.WRITE)
		datei.store_buffer(faelle[fall])
		datei.close()
		var geladen: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
		pruefe(geladen.welt == null and geladen.abgebrochen == null and geladen.fehler.contains(anzeige)
				and geladen.fehler.contains("Version" if fall.ends_with("Version") else "beschädigt")
				and geladen.fehler.contains(meldungen[fall]) and FileAccess.get_file_as_bytes(pfad) == faelle[fall],
				"Spielstand %s: Meldung mit Pfad, die Datei bleibt erhalten (%s)" % [fall, geladen.fehler])
	_entferne(pfad)
	var fehlt: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
	pruefe(fehlt.welt == null and fehlt.fehler.contains(anzeige) and fehlt.fehler.contains("nicht lesen"),
			"Spielstand: Eine fehlende Datei meldet den Pfad")
	var ordner: String = "user://test_sim_%d_gibt_es_nicht/welt.spielstand" % OS.get_process_id()
	var schreibfehler: String = Spielstand.speichere(welt, ordner)
	pruefe(schreibfehler.contains(ProjectSettings.globalize_path(ordner)) and schreibfehler.contains("nicht schreiben")
			and not FileAccess.file_exists(ordner), "Spielstand: Ein Schreibfehler meldet den Pfad (%s)" % schreibfehler)
