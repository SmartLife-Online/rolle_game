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
	_teste_gefangene()
	_teste_gefangene_befreien()
	_teste_offiziere()
	_teste_legenden()
	_teste_legendenschutz()
	_teste_offiziere_halt()
	_teste_offiziere_ketten()
	_teste_offiziere_bot()
	_teste_offiziere_laden()
	_teste_karte()
	_teste_marsch()
	_teste_gleichzeitige_faelle()
	_teste_rueckmarsch_laden()
	_teste_berechnete_werte()
	_teste_rueckzug()
	_teste_verlegen()
	_teste_marsch_laden()
	_teste_konter()
	_teste_mischung()
	_teste_listiger_fuerst()
	_teste_ausbaurollen()
	_teste_werkstatt()
	_teste_stellung()
	_teste_beschuss()
	_teste_belagerung_laden()
	_teste_belagerung_bot()
	_teste_magie()
	_teste_magie_produktion()
	_teste_beschwoerung()
	_teste_beschwoerer_bot()
	_teste_greifenhorst()
	_teste_flug()
	_teste_flug_am_thron()
	_teste_turm()
	_teste_flugschaden()
	_teste_aufklaerung()
	_teste_vorwarnung()
	_teste_vorwarnung_am_zeitlimit()
	_teste_flieger_bot()
	_teste_sicht()
	_teste_produktion()
	_teste_siedlungen()
	_teste_gesinnung()
	_teste_gesinnung_rettung()
	_teste_gesinnung_laden()
	_teste_kirchendorf_marsch()
	_teste_produktion_bot()
	_teste_produktion_laden()
	_teste_kampfbericht()
	_teste_feste_auftraege()
	_teste_mauerbau()
	_teste_besatzung()
	_teste_mauerschaden()
	_teste_mauer_bot()
	_teste_mauer_laden()
	_teste_haltung()
	_teste_reserve_gesamtverlust()
	_teste_reserve_prognose()
	_teste_reserve_laden()
	_teste_sturmmessung()
	_teste_haltung_bot()
	_teste_gegenart()
	_teste_sturmgefahr()
	_teste_mehrere_sturmgefahren()
	_teste_frontbefehle()
	_teste_von_aussen_bis_zum_ende()
	_teste_von_aussen_wie_bot()
	_teste_aktionen_von_aussen()
	_teste_energie_aus_verteidigung()
	_teste_heldenstufen()
	_teste_talente()
	_teste_gegenstaende()
	_teste_ausruestung()
	_teste_funde_von_aussen()
	_teste_befreite_von_aussen()
	_teste_offizier_von_aussen()
	_teste_legende_von_aussen()
	_teste_gegenstaende_im_bot_lauf()
	_teste_fehler_von_aussen()
	_teste_prognose_spanne()
	_teste_ursachen()
	_teste_feste_ursachen()
	_teste_setze()
	_teste_spielstand_von_aussen()
	for variante in Bot.FRONTEN:
		_teste_spielstand_bot(variante)
	_teste_spielstand_vollstaendig()
	_teste_spielstand_abbruch_im_einsatz()
	_teste_spielstand_abbruch_am_thron()
	_teste_spielstand_nebendatei()
	_teste_spielstand_fehler()
	_teste_heldenmassstab()
	_teste_talentpunkte_im_kern()
	_teste_frontmassstab()
	_teste_rueckhalt_augenhoehe()
	_teste_kern_offener_tag()
	_teste_kern_verteidigung()
	_teste_kern_laden()
	_teste_stockwerke()
	_teste_pforte()
	_teste_kern_abbruch()
	_teste_kern_tod_in_der_hoelle()
	_teste_freier_vorrat()
	_teste_gemeinsame_befreiung()
	_teste_raumzustand()
	_teste_kern_front()
	_teste_kern_aufruf()
	_teste_aufruf()


## Offiziere (Plan 4d, Geister): Wirkung am Ort, Reise mit Tempo 2 und höchstens einer je Frontort.
func _teste_offiziere() -> void:
	var front := Front.new(SimWerte.new())
	front.trupps.clear()
	front.stelle_auf("A1L1", 36.0, SimWerte.SOLDATEN)
	var linie: Front.Abschnitt = front.abschnitte[0]
	var ohne: float = front.verteidigung(linie)
	var fuehrer: Offizier = front.befreie_offizier()
	front.befreie_offizier()
	var am_thron: float = front.verteidigung(linie)
	var thron_ohne_bonus: bool = front.fuehrung(SimWerte.BASIS) == 1.0 and front.offizier_in(SimWerte.BASIS) == null
	fuehrer.ankommen("A1L1")
	pruefe(is_equal_approx(ohne, 36.0) and am_thron == ohne and is_equal_approx(front.verteidigung(linie) - ohne, 7.2)
			and thron_ohne_bonus and front.fuehrung(SimWerte.BASIS) == 1.0,
			"Ein Offizier hebt 36 Stärke Soldaten im Feld gegen eine ausgewogene Mischung um 7,2, am Thron wirken auch zwei nicht")
	var reserve: Welt = _reservewelt(4.0)
	var a: Front.Abschnitt = reserve.front.abschnitte[0]
	reserve.front.oeffne_durchbruch(a, true)
	var zusatz: float = reserve.front.zusatzverlust(a, a.mischung)
	var mauer: float = reserve.front.mauern[a.ort].punkte()
	var besatzung: float = reserve.front.verteidigung(a) - mauer
	reserve.front.befreie_offizier().ankommen(a.ort)
	pruefe(is_equal_approx(8.0 - reserve.front.zusatzverlust(a, a.mischung), (8.0 - zusatz) * 1.2)
			and is_equal_approx(reserve.front.verteidigung(a) - mauer, besatzung * 1.2) and mauer == 20.0,
			"Der Offizier stärkt auch die Reserve am Durchbruch und die Besatzung, nicht die Mauer")
	var ruhig := SimWerte.new()
	ruhig.verschleiss_truppen = 0.0
	var welt := Welt.new(ruhig, 1, "mittel", Welt.OHNE_BOT, 0)
	var eigene: Front.Abschnitt = welt.front.abschnitte[0]
	var vorher: float = welt.front.verteidigung(eigene)
	var erster: Offizier = welt.front.befreie_offizier()
	pruefe(erster.nummer == 1 and welt.wartende_offiziere() == [erster] and welt.sende_offizier(erster, "A1L1").is_empty()
			and welt.tag == 0 and erster.resttage(ruhig) == 2 and erster.zielort() == "A1L1" and welt.wartende_offiziere().is_empty(),
			"Ein Offizier am Thron zieht ohne Spielzeit los und braucht mit Tempo 2 zwei Tage zur Linie 1")
	var zweiter: Offizier = welt.front.befreie_offizier()
	var meldung: String = welt.sende_offizier(zweiter, "A1L1")
	pruefe(zweiter.nummer == 2 and meldung.contains("reserviert") and _abgelehnt(welt, welt.sende_offizier.bind(zweiter, "A1L1"))
			and _abgelehnt(welt, welt.sende_offizier.bind(erster, SimWerte.BASIS)),
			"Ein reserviertes Ziel wird mit Meldung abgelehnt, unterwegs gilt kein neuer Befehl")
	welt.beende_tag()
	pruefe(not erster.fuehrt("A1L1") and welt.front.verteidigung(eigene) == vorher, "Unterwegs wirkt der Offizier nicht")
	welt.beende_tag()
	pruefe(erster.fuehrt("A1L1") and is_equal_approx(welt.front.verteidigung(eigene), vorher * 1.2),
			"Nach zwei Tagen steht er an Linie 1, die Trupps dort zählen um 20 % stärker")
	meldung = welt.sende_offizier(zweiter, "A1L1")
	pruefe(meldung.contains("führt bereits Offizier 1") and _abgelehnt(welt, welt.sende_offizier.bind(zweiter, "A1L1")),
			"Ein besetztes Ziel wird mit Meldung abgelehnt")
	var dritter: Offizier = welt.front.befreie_offizier()
	pruefe(dritter.nummer == 3 and welt.wartende_offiziere() == [zweiter, dritter] and welt.sende_offizier(erster, SimWerte.BASIS).is_empty()
			and welt.sende_offizier(dritter, "A1L1").is_empty(),
			"Am besetzten Thron bleibt ein weiterer Fund gültig, dorthin darf auch ein dritter ziehen, der freie Ort ist wieder Ziel")
	var fremd: Offizier = Front.new(ruhig).befreie_offizier()
	for ziel: String in ["Dorf", "Portal1", "Aufmarsch1", "Unbekannt", SimWerte.BASIS]:
		pruefe(_abgelehnt(welt, welt.sende_offizier.bind(zweiter, ziel)), "Offizier: ungültiges Ziel %s abgelehnt" % ziel)
	pruefe(_abgelehnt(welt, welt.sende_offizier.bind(fremd, "A2L1")) and _abgelehnt(welt, welt.sende_offizier.bind(null, "A2L1")),
			"Ein fremder oder fehlender Offizier wird abgelehnt")
	welt._linien_fallen([welt.front.abschnitte[1]])
	pruefe(_abgelehnt(welt, welt.sende_offizier.bind(zweiter, "A2L1")) and welt.sende_offizier(zweiter, "A2L2").is_empty(),
			"Eine gefallene Linie ist kein Ziel, die Linie dahinter schon")
	var sofort := SimWerte.new()
	sofort.schalte_ab("reisezeit")
	var ohne_reise := Welt.new(sofort, 1, "mittel", Welt.OHNE_BOT, 0)
	var schnell: Offizier = ohne_reise.front.befreie_offizier()
	pruefe(ohne_reise.sende_offizier(schnell, "A3L1").is_empty() and schnell.fuehrt("A3L1"), "Ohne Reisezeit steht der Offizier sofort am Ziel")
	var gesetzt := SimWerte.new()
	pruefe(gesetzt.setze("offizier_chance=0/2/0/0").contains("0 bis 1") and gesetzt.setze("offizier_bonus=-0.1").contains("ab 0")
			and gesetzt.setze("offizier_tempo=0").contains("Tempo") and gesetzt.offizier_bonus == 0.2
			and gesetzt.setze("offizier_chance=0/0/0/1,offizier_bonus=0,offizier_tempo=1").is_empty() and gesetzt.offizier_tempo == 1.0,
			"--setze lehnt ungültige Werte für Offiziere ab und nimmt die Grenzen an")
	# Der Fund: nur mit der Regel zieht der Zufall eine Zahl, nur ein erfolgreicher Einsatz des Bots findet.
	var sicher := SimWerte.new()
	sicher.offizier_chance.fill(1.0)
	var mit := Welt.new(sicher, 1, "mittel", "hoelle", 0)
	var zufall: int = mit.rng.state
	mit._finde_offizier(1)
	var aus_werte := SimWerte.new()
	aus_werte.offizier_chance.fill(1.0)
	var aus := Welt.new(aus_werte, 1, "mittel", "hoelle", 0)
	pruefe("geister" in Lauf.ABSCHALTBAR and aus_werte.schalte_ab("geister") and not aus_werte.geister, "Die Geister lassen sich abschalten")
	aus._finde_offizier(1)
	pruefe(mit.rng.state != zufall and mit.statistik["offiziere"] == 1 and mit.wartende_offiziere().size() == 1
			and aus.rng.state == zufall and aus.statistik["offiziere"] == 0 and aus.front.offiziere.is_empty(),
			"Nur mit der Regel zieht der Fundwurf eine Zahl, der Offizier kommt am Thron an")
	var erfolge: int = 0
	var tode: int = 0
	var nur_erfolg: bool = true
	for seed_wert in range(1, 11):
		for fall: Array in [[1.0, 0.0], [0.0, 0.0], [1.0, 1.0]]:
			var probe := SimWerte.new()
			probe.offizier_chance.fill(1.0)
			_test_profil(probe, fall[1], fall[0])
			var lauf := Welt.new(probe, seed_wert, "test", "hoelle", 0)
			lauf.fuehre_aus(Option.new("energie", -1, 1))
			var gefunden: int = lauf.statistik["offiziere"]
			if fall[0] == 0.0:
				nur_erfolg = nur_erfolg and gefunden == 0
			elif fall[1] == 1.0:
				tode += 1 if lauf.held.tode > 0 else 0
				nur_erfolg = nur_erfolg and (gefunden == 0 or lauf.held.tode == 0)
			else:
				erfolge += gefunden
				nur_erfolg = nur_erfolg and gefunden == (1 if lauf.befreite > 0.0 else 0)
	var aussen := Welt.new(sicher, 3, "mittel", Welt.OHNE_BOT, 0)
	aussen.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("erfolg"))
	pruefe(nur_erfolg and erfolge >= 8 and tode >= 8 and aussen.front.offiziere.is_empty(),
			"Erfolg des Bots findet bei Chance 1 einen Offizier (%d von 10), Misserfolg, Tod und ein gespielter Einsatz keinen" % erfolge)


func _teste_legenden() -> void:
	var werte := SimWerte.new()
	for i in range(1, 4):
		pruefe(werte.legenden_chance[i] > 0.0 and werte.legenden_chance[i] < werte.offizier_chance[i],
				"Die Legende ist in Tiefe %d seltener als ein Offizier" % i)
	for wert: String in ["legenden_chance=0/-1/0/0", "legenden_chance=0/0/0/2", "legenden_staerke=0"]:
		pruefe(not werte.setze(wert).is_empty(), "Ungültiger Startwert abgelehnt: " + wert)
	var energie := Option.new("energie", -1, 1)
	var stand: int = 0
	for aus: String in ["", "legenden", "geister"]:
		werte = SimWerte.new()
		if not aus.is_empty():
			werte.schalte_ab(aus)
		werte.offizier_chance.fill(1.0)
		werte.legenden_chance.fill(1.0)
		_test_profil(werte, 0.0, 1.0)
		var welt := Welt.new(werte, 1, "test", "hoelle", 0)
		welt.fuehre_aus(energie)
		var front: Front = welt.front
		if aus.is_empty():
			stand = welt.rng.state
		pruefe(front.legende.steht_in(SimWerte.BASIS) == werte.legenden and front.legende.tempo == 2.0
				and front.offiziere.size() == int(werte.geister) and (aus == "geister" or stand == welt.rng.state),
				"Unabhängige Funde am Thron ohne Verschieben der Weltwürfe, abgeschaltet: " + aus)
		welt._finde_legende(1)
		pruefe(front.legendenfunde == int(werte.legenden), "Keine doppelte Legende")
		if werte.legenden:
			pruefe(welt.sende_legende("A2L1").is_empty(), "Legende zieht zur Kirche")
			welt._finde_legende(1)
			pruefe(front.legendenfunde == 1 and front.legende.unterwegs(), "Unterwegs bleibt Alvar einmalig")
	for fall: Array in [[0.0, 0.0], [1.0, 1.0], [0.0, 1.0]]:
		werte = SimWerte.new()
		werte.legenden_chance.fill(1.0)
		_test_profil(werte, fall[0], fall[1])
		var welt := Welt.new(werte, 1, "test", "hoelle", 0)
		var gespielt: Welt.Ausgang = Welt.Ausgang.new("erfolg") if fall == [0.0, 1.0] else null
		pruefe(welt.fuehre_aus(energie, gespielt).is_empty() and welt.front.legendenfunde == 0,
				"Kein Fund bei Misserfolg, Tod oder gespieltem Einsatz: %s" % [fall])
	var pfad: String = _spielstand_pfad("legende")
	for aus: String in Lauf.ABSCHALTBAR:
		for variante: String in Bot.FRONTEN:
			werte = SimWerte.new()
			werte.schalte_ab(aus)
			werte.legenden_chance.fill(1.0)
			var welt := Welt.new(werte, 91, "mittel", "gemischt", 0, variante)
			welt.front.abschnitte[1].zustand = 1.0
			welt._finde_legende(1)
			if werte.geister:
				welt.front.befreie_offizier().ankommen("A2L1")
			welt.spieler.verwalte(welt)
			var ziel: String = "A1L1" if variante == Bot.FAUL else "A2L1"
			var geladen: Welt = _gesichert_und_geladen(welt, pfad)
			pruefe(geladen != null and _abdruck(welt) == _abdruck(geladen)
					and welt.front.legende.zielort() == (ziel if werte.legenden else ""),
					"Auftrag und Spielstand mit %s ohne %s" % [variante, aus])
	_entferne(pfad)


func _teste_legendenschutz() -> void:
	var pfad: String = _spielstand_pfad("legendenschutz")
	var welt: Welt = _reservewelt(4.0)
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	welt.werte.legenden_chance.fill(1.0)
	welt.werte.durchbruch_chance = 0.0
	welt._finde_legende(1)
	var l: Front.Legende = front.legende
	front.befreie_offizier().ankommen(a.ort)
	var vorher: float = front.verteidigung(a)
	pruefe(_abgelehnt(welt, welt.sende_legende.bind("Portal1")) and welt.sende_legende(a.ort).is_empty()
			and _abgelehnt(welt, welt.sende_legende.bind("A2L1")) and front.verteidigung(a) == vorher,
			"Kein Beitrag auf Reisen, keine ungültige Reise")
	welt.beende_tag()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(l.unterwegs() and geladen != null and _abdruck(welt) == _abdruck(geladen), "Laden während der Reise")
	front.oeffne_durchbruch(a)
	welt.beende_tag()
	pruefe(l.steht_in(a.ort) and l.schutztage == 0 and a.ursachen["durchbrueche"] > 0.0,
			"Ankunft nach dem Öffnen schützt nicht rückwirkend")
	front.schliesse_durchbruch(a)
	var vergleich: Welt = _reservewelt(4.0)
	var b: Front.Abschnitt = vergleich.front.abschnitte[0]
	vergleich.front.befreie_offizier().ankommen(b.ort)
	var mit: Welt = _reservewelt(4.0)
	mit.werte.legenden_chance.fill(1.0)
	mit._finde_legende(1)
	mit.front.legende.ankommen(b.ort)
	mit.front.befreie_offizier().ankommen(b.ort)
	var c: Front.Abschnitt = mit.front.abschnitte[0]
	vergleich.front.oeffne_durchbruch(b, true)
	mit.front.oeffne_durchbruch(c, true)
	pruefe(is_equal_approx(mit.front.verteidigung(c) - vergleich.front.verteidigung(b), mit.werte.legenden_staerke)
			and mit.front.tage_bis_fall(c, 100.0, 1.0) > vergleich.front.tage_bis_fall(b, 100.0, 1.0),
			"Die Stärke bleibt neben dem Offizier fest und die Prognose länger")
	var rest: float = mit.front.zusatzverlust(c, c.mischung)
	var bedroht: Welt = _gesichert_und_geladen(mit, pfad)
	var allein: Welt = _gesichert_und_geladen(vergleich, pfad)
	mit.beende_tag()
	vergleich.beende_tag()
	pruefe(c.zustand > b.zustand and c.durchbruch_tage == 4 and c.ursachen["durchbrueche"] == 0.0
			and mit.verschleppte_heute == 0.0 and vergleich.verschleppte_heute > 0.0 and rest < mit.werte.durchbruch_verlust,
			"Beim gleichen Sturm weniger Linienverlust, kein Durchbruchsschaden und keine Verschleppung")
	if bedroht != null and allein != null:
		var grenze: float = 100.0 - (b.zustand + c.zustand) / 2.0
		for probe: Welt in [bedroht, allein]:
			probe.front.abschnitte[0].zustand = grenze
			probe.beende_tag()
	pruefe(allein != null and allein.front.abschnitte[0].linie == 1 and bedroht != null and bedroht.front.abschnitte[0].linie == 0,
			"Beim selben Sturm fällt die bedrohte Linie nur ohne Legende")
	geladen = _gesichert_und_geladen(mit, pfad)
	var meldung: Dictionary = {}
	for ereignis in mit.bericht:
		if ereignis["art"] == "legendenschutz":
			meldung = ereignis
	var gleich: bool = geladen != null and geladen.bericht == mit.bericht and meldung.get("name") == SimWerte.LEGENDE \
			and meldung.get("wert") == rest and meldung.get("ort") == c.ort and meldung.get("tag") == 1
	for tag in range(2, 6):
		mit.beende_tag()
		if geladen != null:
			geladen.beende_tag()
			gleich = gleich and _abdruck(mit) == _abdruck(geladen) and mit.bericht == geladen.bericht
		gleich = gleich and is_equal_approx(c.ursachen["durchbrueche"], (tag - 2) * rest)
	pruefe(gleich and c.durchbruch_tage == 0 and mit.front.schutzeinsaetze == 1,
			"Nach Laden noch ein Schutztag, danach drei Tage Reserve, ein Einsatz")
	front.oeffne_durchbruch(a, true)
	welt.beende_tag()
	front.oeffne_durchbruch(a, true)
	pruefe(l.schutztage == 2 and front.schutzeinsaetze == 2, "Folgesturm ersetzt den Schutz")
	front.schliesse_durchbruch(a)
	pruefe(l.schutztage == 0, "Schließung beendet den Schutz")
	front.oeffne_durchbruch(a)
	pruefe(welt.sende_legende(SimWerte.BASIS).is_empty() and l.schutztage == 0, "Abzug beendet den Schutz")
	l.name = "Unbekannt"
	_pruefe_ungueltigen_stand(welt, pfad, "Legende")
	l.name = SimWerte.LEGENDE
	l.ankommen("Dorf")
	_pruefe_ungueltigen_stand(welt, pfad, "Legende")
	l.ankommen(a.ort)
	l.schutztage = 3
	_pruefe_ungueltigen_stand(welt, pfad, "Legende")
	l.schutztage = 2
	a.zustand = 0.01
	welt.beende_tag()
	geladen = _gesichert_und_geladen(welt, pfad)
	var fall: Dictionary = {}
	for ereignis in welt.bericht:
		if ereignis["art"] == "legendenfall":
			fall = ereignis
	pruefe(geladen != null and geladen.bericht == welt.bericht and geladen.front.legende.ort.is_empty()
			and fall.get("name") == SimWerte.LEGENDE and fall.get("ort") == "A1L1" and fall.get("tag") == welt.tag,
			"Die Meldung nennt auch nach Laden die Legende am verlorenen Ort")
	if geladen != null:
		geladen._finde_legende(1)
		pruefe(geladen.front.legende.steht_in(SimWerte.BASIS) and geladen.front.legendenfunde == 2,
				"Erneuter Fund nach Laden der gefangenen Legende")
	l.rueckweg = -1.0
	_pruefe_ungueltigen_stand(welt, pfad, "Legende: In Ketten")
	l.rueckweg = 0.0
	fall["name"] = "Unbekannt"
	_pruefe_ungueltigen_stand(welt, pfad, "Legende")
	_entferne(pfad)


## Ein erzwungener Halt an einem besetzten oder reservierten Ort führt den Offizier zur Basis zurück.
func _teste_offiziere_halt() -> void:
	var ruhig := SimWerte.new()
	ruhig.verschleiss_truppen = 0.0
	for besetzt: bool in [true, false]:
		var welt := Welt.new(ruhig, 2, "mittel", Welt.OHNE_BOT, 0)
		var front: Front = welt.front
		var steht: Offizier = null
		if besetzt:
			steht = front.befreie_offizier()
			steht.ankommen("A1L2")
		var zieht: Offizier = front.befreie_offizier()
		welt.sende_offizier(zieht, "A1L1")
		front.abschnitte[0].zustand = 0.1
		welt.beende_tag()
		if besetzt:
			pruefe(front.abschnitte[0].linie == 1 and zieht.unterwegs() and zieht.zielort() == SimWerte.BASIS and zieht.resttage(ruhig) == 1
					and front.offizier_in("A1L2") == steht and front.fuehrung("A1L2") == 1.2,
					"Marschabbruch vor der besetzten Linie 2: zurück zur Basis mit regulärer Reisezeit, ohne zweiten Bonus")
			welt.beende_tag()
			pruefe(zieht.fuehrt(SimWerte.BASIS) and welt.wartende_offiziere() == [zieht] and front.fuehrung("A1L2") == 1.2,
					"Nach einem Tag wartet der Offizier wieder am Thron")
		else:
			pruefe(front.abschnitte[0].linie == 1 and zieht.fuehrt("A1L2") and front.fuehrung("A1L2") == 1.2,
					"Marschabbruch vor der freien Linie 2: Der Offizier hält dort und führt sie")
	# Ein reservierter Halt gilt wie ein besetzter. Der Rückmarsch zum Halt zählt zur Reisezeit.
	var quer := Welt.new(ruhig, 2, "mittel", Welt.OHNE_BOT, 0)
	var erster: Offizier = quer.front.befreie_offizier()
	var zweiter: Offizier = quer.front.befreie_offizier()
	erster.ort = "A2L2"
	erster.weg.assign(["A2L1", "A1L1"])
	erster.marsch_tage = 1
	pruefe(quer.sende_offizier(zweiter, "A2L1").is_empty(), "Der Durchgang des ersten ist für den zweiten frei")
	quer._linien_fallen([quer.front.abschnitte[0]])
	pruefe(erster.ort == "A2L1" and erster.rueckweg == 1.0 and erster.weg == ["A2L2", SimWerte.BASIS] and erster.resttage(ruhig) == 2
			and zweiter.zielort() == "A2L1",
			"Halt am reservierten Ort: ein Wegtag zurück und drei zur Basis dauern mit Tempo 2 zwei Tage")
	quer.front.marschiere()
	quer.front.marschiere()
	pruefe(erster.fuehrt(SimWerte.BASIS) and zweiter.fuehrt("A2L1") and quer.front.fuehrung("A2L1") == 1.2,
			"Der erste wartet am Thron, der zweite führt sein Ziel")


## Fällt die Linie, liegt ihr Offizier wieder in Ketten. Der nächste Fund bringt denselben zurück.
func _teste_offiziere_ketten() -> void:
	var welt := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
	var front: Front = welt.front
	var offizier: Offizier = front.befreie_offizier()
	var hinten: Offizier = front.befreie_offizier()
	offizier.ankommen("A1L1")
	hinten.ankommen("A1L2")
	welt.tag = 1
	welt._linien_fallen([front.abschnitte[0]])
	pruefe(offizier.in_ketten and offizier.ort.is_empty() and not hinten.in_ketten and front.offizier_in("A1L2") == hinten
			and welt.sende_offizier(offizier, "A2L1").contains("Ketten") and _abgelehnt(welt, welt.sende_offizier.bind(offizier, "A2L1")),
			"Fällt Linie 1, liegt ihr Offizier in Ketten und nimmt keinen Befehl an, der an Linie 2 führt weiter")
	var gemeldet: Array[Dictionary] = []
	for ereignis in front.ereignisse:
		if ereignis["art"] == "offizier":
			gemeldet.append(ereignis)
	pruefe(gemeldet.size() == 1 and gemeldet[0]["ort"] == "A1L1" and gemeldet[0]["wert"] == 1.0,
			"Der Kampfbericht nennt den Offizier, der beim Fall wieder in Ketten kommt: %s" % [gemeldet])
	var pfad: String = _spielstand_pfad("ketten")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	_entferne(pfad)
	var gleich_geladen: bool = geladen != null and _abdruck(geladen) == _abdruck(welt)
	var zurueck: Offizier = front.befreie_offizier()
	var neu: Offizier = front.befreie_offizier()
	pruefe(zurueck == offizier and offizier.nummer == 1 and offizier.fuehrt(SimWerte.BASIS) and not offizier.in_ketten
			and neu.nummer == 3 and front.offiziere.size() == 3,
			"Der nächste Fund bringt denselben Offizier an den Thron, erst der übernächste einen neuen")
	pruefe(gleich_geladen and geladen.front.offiziere.size() == 2
			and geladen.front.offiziere[0].in_ketten and geladen.front.befreie_offizier().nummer == 1
			and geladen.front.offiziere[0].fuehrt(SimWerte.BASIS) and geladen.front.offiziere.size() == 2,
			"Auch nach Speichern und Laden kehrt derselbe Offizier zurück")
	var werte := SimWerte.new()
	werte.profile["mittel"].endkampf = 1.0
	var thron := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	var abschnitt: Front.Abschnitt = thron.front.abschnitte[0]
	abschnitt.linie = 1
	var letzter: Offizier = thron.front.befreie_offizier()
	letzter.ankommen("A1L2")
	werte.legenden_chance.fill(1.0)
	thron._finde_legende(1)
	var legende: Front.Legende = thron.front.legende
	legende.ankommen("A1L2")
	thron.front.oeffne_durchbruch(abschnitt)
	thron._linien_fallen([abschnitt])
	var fall: bool = false
	for ereignis in thron.front.ereignisse:
		if ereignis["art"] == "legendenfall":
			fall = ereignis["ort"] == "A1L2" and ereignis["name"] == legende.name
	pruefe(fall and legende.ort.is_empty() and legende.schutztage == 0, "Legende fällt mit Namen auch beim gewonnenen Endkampf")
	thron._finde_legende(1)
	pruefe(legende.steht_in(SimWerte.BASIS) and thron.front.legendenfunde == 2, "Dieselbe Legende lässt sich wieder befreien")
	var im_bericht: bool = false
	for ereignis in thron.front.ereignisse:
		im_bericht = im_bericht or (ereignis["art"] == "offizier" and ereignis["ort"] == "A1L2" and ereignis["wert"] == 1.0)
	pruefe(thron.ende.is_empty() and abschnitt.wiederhergestellt and letzter.in_ketten and thron.front.fuehrung("A1L2") == 1.0
			and im_bericht, "Auch nach gewonnenem Endkampf liegt der Offizier der Linie wieder in Ketten, der Bericht nennt ihn")


## Der Bot schickt wartende Offiziere an einen freien Frontort mit eigenen Trupps, sonst warten sie.
func _teste_offiziere_bot() -> void:
	var ziele: Dictionary[String, Array] = {}
	for variante in Bot.FRONTEN:
		var welt := Welt.new(SimWerte.new(), 1, "mittel", "gemischt", 0, variante)
		welt.front.stelle_auf("A2L1", 150.0, SimWerte.SOLDATEN)
		welt.front.abschnitte[0].zustand = 5.0
		var orte: Array[String] = []
		for i in 3:
			var offizier: Offizier = welt.front.befreie_offizier()
			welt.spieler.verwalte(welt)
			orte.append(offizier.zielort())
		ziele[variante] = orte
	pruefe(ziele[Bot.WIE_HEUTE] == ["A2L1", "A1L1", SimWerte.BASIS],
			"„Wie heute“ schickt Offiziere zuerst an den Ort mit den meisten eigenen Trupps, ohne passenden Platz warten sie: %s" % [ziele[Bot.WIE_HEUTE]])
	pruefe(ziele[Bot.KONTERT] == ["A1L1", "A2L1", SimWerte.BASIS],
			"„Kontert“ schickt Offiziere zuerst an den bedrohten Ort: %s" % [ziele[Bot.KONTERT]])
	pruefe(ziele[Bot.FAUL] == ["A1L1", SimWerte.BASIS, SimWerte.BASIS],
			"„Faul“ schickt einen Offizier an die aktive eigene Linie, weitere warten am Thron: %s" % [ziele[Bot.FAUL]])
	# Eine ganze Welt mit vielen Funden läuft ohne abgelehnten Befehl bis zum Ende.
	var fehler := Schreibfehler.new()
	OS.add_logger(fehler)
	var funde: int = 0
	var gefangen: int = 0
	for variante in Bot.FRONTEN:
		var viele := SimWerte.new()
		viele.offizier_chance.fill(1.0)
		var lauf := Welt.new(viele, 5, "stark", "gemischt", 2, variante)
		lauf.spiele()
		funde += lauf.statistik["offiziere"]
		for offizier in lauf.front.offiziere:
			gefangen += 1 if offizier.in_ketten else 0
	OS.remove_logger(fehler)
	pruefe(fehler.texte.is_empty() and funde >= 9 and gefangen > 0,
			"Welten mit sicherem Fund enden ohne abgelehnten Befehl: %d Funde, %d Offiziere am Ende in Ketten %s" % [funde, gefangen, fehler.texte])


## Der Spielstand sichert Identität, Aufenthaltsort, Reise und Gefangenschaft der Offiziere.
func _teste_offiziere_laden() -> void:
	var pfad: String = _spielstand_pfad("offiziere")
	var welt := Welt.new(SimWerte.new(), 4, "mittel", Welt.OHNE_BOT, 0)
	var front: Front = welt.front
	var fuehrt: Offizier = front.befreie_offizier()
	var gefangen: Offizier = front.befreie_offizier()
	var reist: Offizier = front.befreie_offizier()
	var wartet: Offizier = front.befreie_offizier()
	fuehrt.ankommen("A1L1")
	gefangen.kette()
	welt.sende_offizier(reist, "A3L1")
	welt.beende_tag()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	var gleich: bool = geladen != null and _abdruck(welt) == _abdruck(geladen) and geladen.front.offiziere.size() == 4
	if gleich:
		var kopie: Offizier = geladen.front.offiziere[2]
		gleich = kopie.weg == ["A3L2", "A3L1"] and kopie.marsch_tage == 1 and kopie.resttage(geladen.werte) == 1 \
				and geladen.front.offiziere[1].in_ketten and geladen.front.offizier_in("A1L1").nummer == 1 \
				and geladen.wartende_offiziere().size() == 1 and geladen.wartende_offiziere()[0].nummer == wartet.nummer
		for i in 3:
			welt.beende_tag()
			geladen.beende_tag()
			gleich = gleich and _abdruck(welt) == _abdruck(geladen)
		gleich = gleich and kopie.fuehrt("A3L1") and reist.fuehrt("A3L1")
	pruefe(gleich, "Laden erhält Identität, Ort, Reise und Ketten der Offiziere und die weitere Welt")
	welt = Welt.new(SimWerte.new(), 4, "mittel", Welt.OHNE_BOT, 0)
	front = welt.front
	front.befreie_offizier().ankommen("A1L1")
	welt.sende_offizier(front.befreie_offizier(), "A3L1")
	welt.beende_tag()
	Spielstand.speichere(welt, pfad)
	var echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	var daten: Dictionary = bytes_to_var(echt.slice(Spielstand.KENNUNG.length() + 8))
	for fall: Array in [[0, "nummer", 2], [1, "nummer", 1], [0, "ort", "Nirgendwo"], [0, "ort", "Dorf"], [0, "ort", "Aufmarsch1"],
			[0, "in_ketten", true], [0, "marsch_tage", 1], [0, "rueckweg", -1.0], [0, "rueckweg", NAN], [0, "ort", "A3L1"],
			[1, "weg", ["A1L1"]], [1, "weg", ["A3L2", "A3L1", "Aufmarsch3"]], [1, "weg", ["A3L2"]], [1, "marsch_tage", 2],
			[1, "marsch_tage", -1], [1, "nummer", "zwei"], [1, "", null], [1, "ort", "Portal1", ["Aufmarsch1", "A1L1"]],
			[1, "weg", ["A3L2", SimWerte.BASIS, "A3L2", "A3L1"]], [1, "weg", ["A2L2", "A2L1", "A3L1"]]]:
		var kopie: Dictionary = daten.duplicate(true)
		var eintraege: Array = kopie["front"]["offiziere"]
		var eintrag: Dictionary = eintraege[fall[0]]
		if fall[1] == "":
			kopie["front"]["offiziere"] = [eintraege[0], 7]
		elif fall[1] == "weg":
			(eintrag["weg"] as Array).assign(fall[2])
		else:
			eintrag[fall[1]] = fall[2]
		if fall.size() > 3:
			(eintrag["weg"] as Array).assign(fall[3])
		var datei := FileAccess.open(pfad, FileAccess.WRITE)
		datei.store_buffer(_mit_spielstand_daten(echt, kopie))
		datei.close()
		var stand: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
		pruefe(stand.welt == null and stand.fehler.contains("Offizier %d" % (fall[0] + 1)),
				"Ungültiger Offizier wird gemeldet: %s (%s)" % [fall, stand.fehler])
	# Ist der Halt besetzt, zieht der Offizier von dort auf der Rückzugslinie zur Basis: nach einem
	# Hinmarsch bis zum Halt oder nach einem Rückmarsch zu ihm. Beides lädt, ein falscher Weg nicht.
	for fall: Array in [[2, "A3L2", "A1L2", ["A2L2", "A3L2", "A3L1"], ["A2L2", "A1L2", SimWerte.BASIS]],
			[0, "A2L1", "A2L2", ["A2L1", "A1L1"], ["A2L2"]]]:
		var halt := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
		halt.front.befreie_offizier().ankommen(fall[1])
		var zieht: Offizier = halt.front.befreie_offizier()
		zieht.ankommen(fall[2])
		zieht.weg.assign(fall[3])
		halt.front.abschnitte[fall[0]].zustand = 0.1
		halt.beende_tag()
		var halt_geladen: Welt = _gesichert_und_geladen(halt, pfad)
		var halt_gleich: bool = zieht.zielort() == SimWerte.BASIS and (zieht.rueckweg > 0.0) == (fall[0] == 0) \
				and halt_geladen != null and _abdruck(halt_geladen) == _abdruck(halt)
		var halt_echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
		for tag in 2:
			if halt_gleich:
				halt.beende_tag()
				halt_geladen.beende_tag()
				halt_gleich = _abdruck(halt_geladen) == _abdruck(halt)
		pruefe(halt_gleich and zieht.fuehrt(SimWerte.BASIS),
				"Laden erhält den Weg vom besetzten Halt %s zur Basis%s" % [fall[1], " nach einem Rückmarsch" if fall[0] == 0 else ""])
		var halt_daten: Dictionary = bytes_to_var(halt_echt.slice(Spielstand.KENNUNG.length() + 8))
		((halt_daten["front"]["offiziere"] as Array)[1]["weg"] as Array).assign(fall[4])
		var halt_datei := FileAccess.open(pfad, FileAccess.WRITE)
		halt_datei.store_buffer(_mit_spielstand_daten(halt_echt, halt_daten))
		halt_datei.close()
		var halt_stand: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
		pruefe(halt_stand.welt == null and halt_stand.fehler.contains("Offizier 2"),
				"Ungültiger Weg vom Halt %s zur Basis wird gemeldet: %s (%s)" % [fall[1], fall[4], halt_stand.fehler])
	var ohne := SimWerte.new()
	ohne.schalte_ab("geister")
	Spielstand.speichere(welt, pfad)
	var ohne_regel: Spielstand.Geladen = Spielstand.lade(pfad, ohne)
	_entferne(pfad)
	pruefe(ohne_regel.welt == null and ohne_regel.fehler.contains("Geister"), "Offiziere ohne die Regel der Geister werden beim Laden gemeldet")


func _teste_karte() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	var start: Array[Trupp] = welt.trupps_in("A1L1")
	var gleich: bool = start.size() == 9
	var je_art: Dictionary[String, int] = {"soldaten": 0, "bogenschuetzen": 0, "reiter": 0}
	for trupp in start:
		gleich = gleich and trupp.tempo == (2.0 if trupp.art == "reiter" else 1.0) and trupp.staerke == 100.0 / 9
		je_art[trupp.art] += 1
	pruefe(gleich and je_art["soldaten"] == 3 and je_art["bogenschuetzen"] == 3 and je_art["reiter"] == 3
			and is_equal_approx(welt.front.abschnitte[0].truppen_eigen, 100.0),
			"Neun gleich starke Trupps an der ersten eigenen Linie: je drei Soldaten, Bogenschützen und Reiter mit Tempo 1, 1 und 2")
	var direkt: Array[String] = welt.front.weg("A1L1", "A3L1")
	welt._linien_fallen([welt.front.abschnitte[1]])
	var umweg: Array[String] = welt.front.weg("A1L1", "A3L1")
	pruefe(Trupp.reisezeit(werte, "Dorf", welt.front.weg("Dorf", "A3L1"), 1.0) == 7,
			"Vom Dorf zur dritten Vorderlinie sind mit Umweg sieben Wegtage möglich")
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
	pruefe("konter" in Lauf.ABSCHALTBAR and "sicht" in Lauf.ABSCHALTBAR and ohne.schalte_ab("konter") and ohne.schalte_ab("sicht")
			and not ohne.konter and not ohne.sicht and ohne.setze("reiter_tempo=1,reiter_erz=0").is_empty()
			and ohne.tempo("reiter") == 1.0 and ohne.erzkosten("reiter") == 0.0,
			"Konter, Sicht, Tempo und Erzpreis der Reiter lassen sich für die Referenz nach T54 zurücknehmen")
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
	for rolle in klein.front.rollen:
		abschnitt.mischung[rolle] = 1.0 / klein.front.rollen.size()
	klein.front.schlacht(85.0, 85.0, 1.0, klein.rng)
	klein._linien_fallen([abschnitt])
	pruefe(rest.staerke == 0.0 and not rest in klein.front.trupps and abschnitt.truppen_kirche == 0.0
			and abschnitt.truppen_eigen == 15.0, "Druck 85 gegen 4 reibt beide Seiten auf, nur die Flüchtlinge bleiben")
	var thron := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	abschnitt = thron.front.abschnitte[0]
	thron._linien_fallen([abschnitt])
	var mauer: Front.Mauer = thron.front.mauern[abschnitt.ort]
	mauer.stufe = 1
	mauer.zustand = 100.0
	thron.front.besetze(abschnitt.ort)
	abschnitt.zustand = 0.1
	werte.verschleiss_truppen = 0.0
	vorher = abschnitt.truppen_eigen
	thron.beende_tag()
	thron._neuer_trupp(12.0)
	pruefe(thron.ende.is_empty() and abschnitt.wiederhergestellt and mauer.stufe == 0 and mauer.besatzung.is_empty()
			and abschnitt.truppen_eigen == vorher and thron.weise_zu(0).is_empty() and not thron.front.gehalten("A1L1"),
			"Gewonnener Endkampf stellt nur Linie 2 als Ziel wieder her, ohne Rückzugsverlust")
	var verloren: float = thron.verlorene
	var gefangen: float = thron.gefangene
	thron._linien_fallen([abschnitt])
	pruefe(thron.verlorene == verloren and thron.gefangene == gefangen, "Kein zweiter Verlust bereits verlorener Menschen")


func _teste_verlegen() -> void:
	# Soldaten brauchen zwei Tage zum Nachbarn, Reiter einen.
	for tage: int in [1, 2, 3]:
		var welt := Welt.new(SimWerte.new(), 1, "mittel", "gemischt", 0)
		welt.front.abschnitte[0].truppen_kirche += 50.0
		var ziel: Front.Abschnitt = welt.front.abschnitte[1]
		ziel.zustand = (tage - 0.5) * welt.front.verlust(85.0, 100.0)
		welt.spieler.verwalte(welt)
		var verlegt: Array[Trupp] = []
		for trupp in welt.front.trupps:
			if trupp.weg == ["A2L1"]:
				verlegt.append(trupp)
		var reiter: Trupp = welt.front.trupps[2]
		var erwartet: Array[Trupp] = []
		if tage > 1:
			erwartet.append(reiter if tage == 2 else welt.front.trupps[0])
		pruefe(verlegt == erwartet and reiter.art == "reiter" and welt.trupps_in("A1L1").size() == 9 - erwartet.size(),
				"Bot verlegt nur, wer vor dem erwarteten Fall in %d Tagen ankommt: %s"
				% [tage, ["niemanden", "einen Trupp Reiter", "den ersten Trupp"][tage - 1]])
	var gleich := Welt.new(SimWerte.new(), 1, "mittel", "gemischt", 0)
	gleich.front.abschnitte[1].truppen_kirche += 500.0
	gleich.front.abschnitte[2].truppen_kirche += 500.0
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


func _teste_ausbaurollen() -> void:
	var werte := SimWerte.new()
	# Alle acht Kombinationen der drei Ausbaurollen.
	for maske in 8:
		var rollen: Array[String] = SimWerte.KERNROLLEN.duplicate()
		for i in 3:
			if maske & (1 << i):
				rollen.append(SimWerte.ROLLEN[3 + i])
		for daemonen: bool in [true, false]:
			var matrix: Array[PackedFloat64Array] = werte.normiere(rollen, daemonen)
			var basis: Array = SimWerte.ausgangsfaktoren(daemonen)
			var korrekt: bool = basis[0][5] == 0.3 and basis[1][5] == 0.3 and matrix.size() == rollen.size()
			for i in matrix.size():
				var zeile: float = 0.0
				var spalte: float = 0.0
				for j in matrix.size():
					var f: float = matrix[i][j]
					var roh: float = basis[SimWerte.ROLLEN.find(rollen[i])][SimWerte.ROLLEN.find(rollen[j])]
					korrekt = korrekt and is_finite(f) and f >= 0.0 and (roh == 1.0 or (roh - 1.0) * (f - 1.0) > 0.0)
					if i == j and rollen[i] in ["belagerung", "flieger"]:
						korrekt = korrekt and (f > 1.0) != daemonen
					zeile += f
					spalte += matrix[j][i]
				korrekt = korrekt and absf(zeile - rollen.size()) < 1e-9 and absf(spalte - rollen.size()) < 1e-9
			pruefe(korrekt, "Paarungen, neutrale Zeilen und Spalten für %s, Dämonen %s" % [rollen, daemonen])

	var pfad: String = _spielstand_pfad("rollen")
	for aus: String in ["", "belagerung", "magie", "flieger", "belagerung,magie", "belagerung,flieger", "magie,flieger", "kern", "gesinnung", "siedlungen", "befestigungen", "konter", "sicht"]:
		werte = SimWerte.new()
		if aus == "kern":
			werte.schalte_ab("magie")
			werte.schalte_ab("belagerung")
			werte.schalte_ab("flieger")
		elif not aus.is_empty():
			for paket in aus.split(","):
				werte.schalte_ab(paket)
		var welt := Welt.new(werte, 91, "mittel", Welt.OHNE_BOT, 0)
		var front: Front = welt.front
		var rollen: Array[String] = front.rollen
		var leitrollen: Array[String] = []
		var korrekt: bool = rollen.size() == 3 + int(werte.belagerung) + int(werte.magie) + int(werte.flieger)
		var stand: int = welt.rng.state
		for i in 50:
			welt.tag = i * werte.schub_intervall
			welt.fuerst.mische(welt)
			for abschnitt in front.abschnitte:
				var bild: Front.Sicht = front.sicht(abschnitt)
				var anteile: Dictionary[String, float] = abschnitt.mischung
				var leit: int = rollen.find(bild.leitrolle)
				if bild.leitrolle not in leitrollen:
					leitrollen.append(bild.leitrolle)
				var zweite: float = anteile[rollen[(leit + 1) % rollen.size()]]
				var rest: float = 1.0 - anteile[bild.leitrolle]
				korrekt = korrekt and front.pruefe_mischung(anteile).is_empty() and front.pruefe_mischung(bild.anteile).is_empty() \
						and zweite >= rest * SimWerte.REST_MIN - 1e-7 and zweite <= rest * SimWerte.REST_MAX + 1e-7
				for j in range(2, rollen.size()):
					korrekt = korrekt and is_equal_approx(anteile[rollen[(leit + j) % rollen.size()]], (rest - zweite) / (rollen.size() - 2))
		pruefe(korrekt and stand == welt.rng.state and leitrollen.size() == rollen.size(),
				"Jede aktive Leitrolle, Rest, Sicht und eigener Zufall, Abschaltung '%s'" % aus)
		welt.tag = 0
		if werte.belagerung:
			front.stelle_auf("A2L1", 12.0, SimWerte.KATAPULTE)
		if werte.magie:
			front.stelle_auf("A2L1", 12.0, SimWerte.PRIESTER)
		if werte.flieger:
			front.stelle_auf("A2L1", 12.0, SimWerte.GREIFENREITER)
		welt._lagebild_merken()
		var geladen: Welt = _gesichert_und_geladen(welt, pfad)
		var bild: PackedFloat32Array = welt.lagebild_vor(0)
		var index: int = Welt.LAGEBILD_WERTE + Welt.LAGEBILD_ROLLEN
		pruefe(geladen != null and geladen.lagebild_vor(0) == bild and bild.size() == 24
				and bild[index + 3] == (12.0 if werte.belagerung else 0.0) and bild[index + 4] == (6.0 if werte.magie else 0.0) \
				and bild[index + 5] == (12.0 if werte.flieger else 0.0),
				"Sechs feste Rollenpositionen je Abschnitt auch nach Laden, Abschaltung '%s'" % aus)
		if aus == "kern":
			var kern: Dictionary[String, float] = front.rollenfaktoren(_mischung(0.6, 0.3, 0.1))
			pruefe(kern["fernkampf"] == (0.6 * 2.0 + 0.3 * 0.5 + 0.1) / (7.0 / 6.0)
					and _abgelehnt(welt, welt.kaufe_werkstatt) and _abgelehnt(welt, welt.baue_stellung.bind("A1L1"))
					and not welt.angebot(SimWerte.KATAPULTE).sperrgrund.is_empty(), "Ohne Belagerung nur T58")
		elif aus == "befestigungen":
			welt.erz = 40.0
			pruefe(_abgelehnt(welt, welt.baue_stellung.bind("A1L1")), "Ohne Befestigungen keine Geschützstellung")
		elif aus == "siedlungen":
			pruefe(welt.angebot("reiter").herkunft == SimWerte.BASIS and not welt.angebot(SimWerte.KATAPULTE).sperrgrund.is_empty(),
					"Auch ohne Siedlungen ersetzt die Basis nicht die Werkstatt")
	_entferne(pfad)


func _teste_werkstatt() -> void:
	var welt := Welt.new(SimWerte.new(), 91, "mittel", Welt.OHNE_BOT, 0)
	var werte: SimWerte = welt.werte
	var art: String = SimWerte.KATAPULTE
	welt._produktion_folge = welt.front.arten.find(art)
	pruefe(welt.naechste_art() == SimWerte.SOLDATEN, "Reihum überspringt Katapulte ohne Werkstatt")
	welt.versorgung = 2.0 * werte.einheit_kosten
	welt.erz = werte.werkstatt_erz - 1.0
	pruefe(_abgelehnt(welt, welt.kaufe_werkstatt) and _abgelehnt(welt, welt.waehle_produktion.bind(art))
			and _abgelehnt(welt, welt.waehle_produktion.bind(art, "", SimWerte.BASIS))
			and welt.angebot(art).sperrgrund.contains("Werkstatt"), "Ohne Werkstatt weder automatische noch feste Katapultproduktion")
	welt.erz = werte.werkstatt_erz + werte.katapult_erz
	pruefe(welt.kaufe_werkstatt().is_empty() and _abgelehnt(welt, welt.kaufe_werkstatt)
			and _abgelehnt(welt, welt.waehle_produktion.bind(art, "", "Stadt")) and welt.waehle_produktion(art).is_empty(),
			"Einmaliger Werkstattkauf, kein Katapult aus der Stadt")
	welt.beende_tag()
	pruefe(welt.erz == 0.0 and welt.erz_werkstatt == werte.werkstatt_erz and welt.erz_katapulte == werte.katapult_erz
			and welt.erz_reiter == 0.0 and _arten_in_arbeit(welt) == [art] and welt.naechste_art().is_empty()
			and welt.versorgung == werte.einheit_kosten + 12.0, "Feste Wahl pausiert nach dem ersten Start ohne zweite Abbuchung")
	var pfad: String = _spielstand_pfad("werkstatt")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and _abdruck(geladen) == _abdruck(welt), "Werkstatt und laufender Auftrag bleiben beim Laden erhalten")
	var auftrag: Dictionary = welt._produktion[0].duplicate()
	werte.profile["mittel"].endkampf = 1.0
	var a: Front.Abschnitt = welt.front.abschnitte[0]
	welt._linien_fallen([a])
	welt.beende_tag()
	welt._linien_fallen([a])
	geladen = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and a.wiederhergestellt and not geladen.werkstatt and geladen.erz == 0.0
			and geladen.laufende_produktion().is_empty() and geladen.produktion_meldung().contains("Werkstatt")
			and geladen.erz_katapulte == werte.katapult_erz and geladen.katapulte_fertig == 0,
			"Stadtverlust beendet Auftrag und Werkstatt auch nach Thronsieg und Laden ohne Erstattung")
	welt.erz = 100.0
	pruefe(_abgelehnt(welt, welt.kaufe_werkstatt), "Keine zweite Werkstatt nach der Rückkehr an den Thron")
	welt._produktion.append(auftrag)
	_pruefe_ungueltigen_stand(welt, pfad, "Katapultauftrag ohne Werkstatt")
	welt._produktion.clear()
	welt.werkstatt = true
	_pruefe_ungueltigen_stand(welt, pfad, "Werkstatt")
	_entferne(pfad)

	welt = Welt.new(SimWerte.new(), 91, "mittel", "gemischt", 0, Bot.KONTERT)
	welt.erz = werte.werkstatt_erz + werte.katapult_erz
	welt.kaufe_werkstatt()
	welt.waehle_produktion(art, "A1L1")
	welt.versorgung = werte.einheit_kosten * 2
	welt.beende_tag()
	pruefe(_arten_in_arbeit(welt) == [art, "soldaten"] and welt.produktion_art.is_empty() and welt.erz == 0.0
			and welt.erz_katapulte == werte.katapult_erz and welt.erz_reiter == 0.0, "Bot wechselt noch am selben Tag zu Reihum")
	welt.beende_tag()
	welt.beende_tag()
	var katapult: Trupp = welt.front.trupps[-1]
	pruefe(welt.katapulte_fertig == 1 and katapult.art == art and katapult.ort == SimWerte.BASIS
			and katapult.tempo == 0.5 and katapult.resttage(werte) == 6, "Fertiges Katapult braucht von der Basis nach A1L1 sechs Tage")


func _teste_stellung() -> void:
	var welt := Welt.new(SimWerte.new(), 91, "mittel", Welt.OHNE_BOT, 0)
	var ort: String = "A2L2"
	var mauer: Front.Mauer = welt.front.mauern[ort]
	var stellung: Front.Befestigung = welt.front.stellungen[ort]
	welt.erz = 100.0
	var katapult: Trupp = welt.front.stelle_auf(ort, 12.0, SimWerte.KATAPULTE)
	var reiter: Trupp = welt.front.stelle_auf(ort, 12.0, SimWerte.REITER)
	pruefe(welt.baue_mauer(ort).is_empty() and welt.baue_stellung(ort).is_empty()
			and _abgelehnt(welt, welt.baue_stellung.bind(ort)) and welt.erz == 80.0, "Mauer und Stellung bauen gleichzeitig")
	welt.beende_tag()
	welt.beende_tag()
	pruefe(stellung.stufe == 1 and mauer.stufe == 1 and stellung.besatzung == [katapult]
			and _abgelehnt(welt, welt.tausche_platz.bind(ort, 0, reiter, true)), "Nur Katapulte besetzen die fertige Stellung")
	var zweites: Trupp = welt.front.stelle_auf(ort, 12.0, SimWerte.KATAPULTE)
	pruefe(welt.tausche_platz(ort, 0, zweites, true).is_empty() and stellung.besatzung == [zweites]
			and welt.ziehe([zweites], "A1L1").is_empty() and stellung.besatzung == [katapult], "Tausch und Nachrücken beim Abzug")
	welt.baue_stellung(ort)
	welt._mauern_am_abend()
	welt.baue_mauer(ort)
	welt._mauern_am_abend()
	pruefe(stellung.plaetze() == 2 and mauer.stufe == 1 and mauer.bautage == 1, "Getrennte Bautimer für den Ausbau")
	welt.baue_stellung(ort)
	welt.setze_reparatur(ort, false)
	stellung.zustand = 77.0
	mauer.zustand = 90.0
	welt._mauern_am_abend()
	welt._mauern_am_abend()
	pruefe(stellung.plaetze() == 3 and stellung.zustand == 77.0 and mauer.zustand == 90.0
			and _abgelehnt(welt, welt.baue_stellung.bind(ort)), "Ausbau erhält Schaden, Reparaturschalter gilt für den Ort")
	welt.setze_reparatur(ort, true)
	welt.erz = 3.0
	welt._mauern_am_abend()
	pruefe(mauer.zustand == 100.0 and stellung.zustand == 82.0 and welt.erz_reparatur == 3.0, "Mauer vor Stellung repariert")
	var a: Front.Abschnitt = welt.front.abschnitte[1]
	a.aufmarsch = 50.0
	welt.front.beschiesse_aufmarsch()
	pruefe(a.aufmarsch == 50.0, "Eine hintere Stellung schießt nicht")
	welt._linien_fallen([a])
	welt._linien_fallen([a])
	pruefe(stellung.stufe == 0 and stellung.besatzung.is_empty() and mauer.stufe == 0, "Linienfall räumt beide Befestigungen")


func _belagerungswelt(seed_wert: int = 91) -> Welt:
	var welt := Welt.new(SimWerte.new(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
	welt.werte.durchbruch_chance = 0.0
	welt.erz = 100.0
	welt.kaufe_werkstatt()
	welt.baue_stellung("A1L1")
	welt._mauern_am_abend()
	welt._mauern_am_abend()
	welt.front.stelle_auf("A1L1", 12.0, SimWerte.KATAPULTE)
	welt.setze_mischung(0, {"fussvolk": 0.5, "schnelle": 0.0, "fernkampf": 0.0, "belagerung": 0.5, "unterstuetzung": 0.0, "flieger": 0.0})
	return welt


func _teste_beschuss() -> void:
	var welt: Welt = _belagerungswelt()
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	var stellung: Front.Befestigung = front.stellungen[a.ort]
	var abzug: Array[float] = []
	var schaden: Array[float] = []
	for leit: String in ["fussvolk", "schnelle", "belagerung"]:
		var anteile: Dictionary[String, float] = {}
		for rolle in front.rollen:
			anteile[rolle] = 1.0 if rolle == leit else 0.0
		welt.setze_mischung(0, anteile)
		a.aufmarsch = 50.0
		front.beschiesse_aufmarsch()
		abzug.append(50.0 - a.aufmarsch)
		stellung.zustand = 100.0
		front.schlacht(85.0, 85.0, 1.0, welt.rng)
		schaden.append(100.0 - stellung.zustand)
		stellung.besatzung[0].staerke = 12.0
	pruefe(abzug[0] > abzug[1] and abzug[1] > 0.0 and schaden[2] > schaden[0] and schaden[0] > schaden[1]
			and schaden[1] == 0.0, "Beschuss wirkt stärker gegen Brecher als gegen Imps, Belagerungsdämonen schaden stärker als Brecher")

	# Ein Seed, bei dem der Fürst 20 Stärke tatsächlich zum Sturm einsetzt.
	var seed_sturm: int = 0
	for i in range(1, 200):
		var ohne := Welt.new(SimWerte.new(), i, "mittel", Welt.OHNE_BOT, 0)
		ohne.front.abschnitte[0].aufmarsch = 20.0
		ohne.beende_tag()
		if not _meldung(ohne, "sturm", "A1L1").is_empty():
			seed_sturm = i
			break
	welt = _belagerungswelt(seed_sturm)
	a = welt.front.abschnitte[0]
	welt.front.stellungen[a.ort].stufe = 2
	var trupp: Trupp = welt.front.stelle_auf("A1L2", 12.0, SimWerte.KATAPULTE)
	welt.ziehe([trupp], a.ort)
	trupp.marsch_tage = 1
	a.aufmarsch = 20.0
	var soll: float = 24 * welt.werte.beschuss * welt.front.rollenfaktoren(a.mischung)["belagerung"]
	welt.beende_tag()
	pruefe(seed_sturm > 0 and trupp.steht_in(a.ort) and a.sturm_tage == 0 and _meldung(welt, "sturm", a.ort).is_empty()
			and _meldung(welt, "beschuss", a.ort).get("wert") == soll, "Ankunft und Beschuss beider Katapulte verhindern den Sturm bei 20 Stärke")
	welt = _belagerungswelt(seed_sturm)
	a = welt.front.abschnitte[0]
	a.aufmarsch = 150.0
	welt.beende_tag()
	var beschuss: Dictionary = _meldung(welt, "beschuss", a.ort)
	var sturm: Dictionary = _meldung(welt, "sturm", a.ort)
	pruefe(not beschuss.is_empty() and not sturm.is_empty() and welt.bericht.find(beschuss) < welt.bericht.find(sturm)
			and sturm["wert"] == (150.0 - beschuss["wert"]) * welt.werte.sturm_wirkung,
			"Der Bericht nennt vor dem Sturm den tatsächlichen Abzug, der Sturm nutzt die verbleibende Stärke")

	for konter: bool in [true, false]:
		welt = _belagerungswelt()
		welt.werte.konter = konter
		front = welt.front
		a = front.abschnitte[0]
		stellung = front.stellungen[a.ort]
		trupp = stellung.besatzung[0]
		front.mauern[a.ort].stufe = 1
		front.mauern[a.ort].zustand = 100.0
		front.besetze(a.ort)
		welt.setze_haltung(a.ort, SimWerte.RESERVE)
		a.aufmarsch = 0.25
		var mit: float = front.verteidigung(a)
		stellung.zustand = 0.5
		welt.beende_tag()
		pruefe(front.beschuss == 0.25 and stellung.stufe == 0 and mit > front.verteidigung(a) and trupp.staerke < 12.0,
				"Auf der Stellung tägliche Verteidigung, Verschleiß und höchstens vorhandener Aufmarsch, Konter %s" % konter)
		a.aufmarsch = 20.0
		front.beschiesse_aufmarsch()
		var vorher: float = trupp.staerke
		front.schlacht(20.0, 20.0, 1.0, welt.rng)
		pruefe(a.aufmarsch == 20.0 and trupp.staerke == vorher and front.in_reserve(trupp),
				"Nach Zerstörung kein Beschuss, in Reserve kein Verschleiß, Konter %s" % konter)
		welt.setze_haltung(a.ort, SimWerte.FELD)
		var feld: float = front.verteidigung(a)
		trupp.staerke *= 2.0
		pruefe(front.verteidigung(a) == feld, "Katapulte im Feld verteidigen nie, Konter %s" % konter)
		front.schlacht(20.0, 20.0, 1.0, welt.rng)
		pruefe(trupp.staerke < vorher * 2.0, "Katapulte im Feld verschleißen, Konter %s" % konter)


func _teste_belagerung_laden() -> void:
	var welt: Welt = _belagerungswelt()
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	var mauer: Front.Mauer = front.mauern[a.ort]
	mauer.stufe = 1
	mauer.zustand = 0.25
	front.besetze(a.ort)
	welt.baue_stellung(a.ort)
	a.aufmarsch = 0.75
	welt.beende_tag()
	var erste: Dictionary = _meldung(welt, "schaden", a.ort)
	var zweite: Dictionary = {}
	for meldung in welt.bericht:
		if meldung.get("bau") == "stellung":
			zweite = meldung
	pruefe(erste.get("bau") == "mauer" and erste.get("tag") == 1 and erste.get("wert") == 0.25
			and erste.get("ursachen") == PackedStringArray(["fussvolk", "belagerung"]) and mauer.stufe == 0
			and zweite.get("ursachen") == erste.get("ursachen") and zweite.get("wert", 0.0) > 100.0 - front.stellungen[a.ort].zustand,
			"Beide Ursachen und tatsächlicher Verlust je Gebäude vor Reparatur, höchstens der Restzustand")
	var pfad: String = _spielstand_pfad("belagerung")
	var vorher: Array[Dictionary] = welt.bericht.duplicate(true)
	welt.setze_mischung(0, {"fussvolk": 0.0, "schnelle": 1.0, "fernkampf": 0.0, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.bericht == vorher and _abdruck(welt) == _abdruck(geladen),
			"Beschuss, Ursachen und laufender Ausbau bleiben nach Sichtwechsel und Laden erhalten")
	if geladen != null:
		for i in 3:
			welt.beende_tag()
			geladen.beende_tag()
			pruefe(_abdruck(welt) == _abdruck(geladen) and welt.bericht == geladen.bericht, "Gleiche Fortsetzung mit Geschützstellung")
	welt.bericht = vorher
	_meldung(welt, "schaden", a.ort)["ursachen"] = PackedStringArray(["schnelle"])
	_pruefe_ungueltigen_stand(welt, pfad, "Schadensursache")
	_meldung(welt, "schaden", a.ort)["art"] = 1
	_pruefe_ungueltigen_stand(welt, pfad, "falschen Typ")
	welt.bericht.clear()
	front.stellungen[a.ort].besatzung[0] = front.trupps[0]
	_pruefe_ungueltigen_stand(welt, pfad, "Besatzung")
	front.stellungen[a.ort].zustand = INF
	_pruefe_ungueltigen_stand(welt, pfad, "zustand")
	var ohne_flug := SimWerte.new()
	ohne_flug.schalte_ab("flieger")
	welt = Welt.new(ohne_flug, 91, "mittel", Welt.OHNE_BOT, 0)
	welt._lagebilder[0][Welt.LAGEBILD_ROLLEN + 5] = 1.0
	_pruefe_ungueltigen_stand(welt, pfad, "Inaktive Rolle")
	welt = _belagerungswelt()
	welt.erz_katapulte = -1.0
	_pruefe_ungueltigen_stand(welt, pfad, "Bilanz")
	welt = _belagerungswelt()
	front = welt.front
	a = front.abschnitte[0]
	front.stellungen[a.ort].zerstoere()
	front.mauern[a.ort].stufe = 1
	front.mauern[a.ort].zustand = 100.0
	front.besetze(a.ort)
	welt.setze_haltung(a.ort, SimWerte.RESERVE)
	front.oeffne_durchbruch(a)
	front.mauern[a.ort].berechtigt.append(front.trupps[-1])
	_pruefe_ungueltigen_stand(welt, pfad, "Reserve")
	_entferne(pfad)


func _teste_greifenhorst() -> void:
	var welt: Welt = _kirchenwelt()
	var art: String = SimWerte.GREIFENREITER
	var horst: String = SimWerte.GREIFENHORST
	welt.front.abschnitte[2].gesinnung = 50.0
	welt.beende_tag()
	welt.erz = welt.werte.erzkosten(art)
	welt.versorgung = 2.0 * welt.werte.einheit_kosten
	pruefe(_abgelehnt(welt, welt.waehle_produktion.bind(art, "", SimWerte.BASIS))
			and welt.waehle_produktion(art).is_empty() and welt.naechstes_angebot().herkunft == horst
			and _abgelehnt(welt, welt.waehle_produktion.bind(art, SimWerte.STADT)), "Nur der gewonnene Horst liefert Greifenreiter")
	welt.beende_tag()
	pruefe(_arten_in_arbeit(welt) == [art] and welt.erz == 0.0 and welt.erz_reiter == 0.0
			and welt.erz_greifenreiter == welt.werte.erzkosten(art), "Nur der erste Start ist bezahlbar")
	var pfad: String = _spielstand_pfad("horst")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	if geladen != null:
		for i in welt.werte.produktion_tage - 1:
			welt.beende_tag()
			geladen.beende_tag()
		pruefe(welt.greifenreiter_fertig == 1 and welt.trupps_in(horst).size() == 1
				and welt.trupps_in(horst)[0].tempo == 3.0 and _abdruck(welt) == _abdruck(geladen),
				"Der fertige Greifenreiter wartet am Horst, auch nach Laden")
	else:
		pruefe(false, "Laufender Auftrag am Horst ist ladbar")
	welt.erz_greifenreiter += 0.5
	_pruefe_ungueltigen_stand(welt, pfad, "Auftragsbilanz")
	_entferne(pfad)


func _teste_flug() -> void:
	# Dreiecksungleichung: Passt jede Kante, passt auch jeder kürzeste Weg, einschließlich Vorfeld.
	for kante: Array in SimWerte.WEGE:
		var luftlinie: float = SimWerte.LAGEN[kante[0]].distance_to(SimWerte.LAGEN[kante[1]])
		pruefe(luftlinie <= kante[2], "Luftlinie %s–%s höchstens %d Wegtage" % kante)
	var welt: Welt = _kirchenwelt()
	var front: Front = welt.front
	var start: String = "A1L1"
	var ziel: String = "A2L1"
	# Eine gesperrte Direktverbindung zwingt den Bodenweg über die hinteren Linien.
	welt.werte.nachbarn[start].erase(ziel)
	welt.werte.nachbarn[ziel].erase(start)
	var reiter: Trupp = front.stelle_auf(start, 12.0, SimWerte.GREIFENREITER)
	var soldat: Trupp = front.trupps[0]
	soldat.tempo = reiter.tempo
	var gruppe: Array[Trupp] = [reiter, soldat]
	reiter.tempo = 4.0
	pruefe(_abgelehnt(welt, welt.ziehe.bind(gruppe, ziel)), "Falsches Flugtempo sperrt den ganzen Zug")
	reiter.tempo = SimWerte.GREIFENREITER_TEMPO
	front.mauern[start].stufe = 2
	front.mauern[start].zustand = 100.0
	front.tuerme[start].stufe = 1
	front.tuerme[start].zustand = 100.0
	front.besetze(start)
	pruefe(_abgelehnt(welt, welt.ziehe.bind(gruppe, "Portal1")) and _abgelehnt(welt, welt.ziehe.bind(gruppe, "Aufmarsch1"))
			and _abgelehnt(welt, welt.ziehe.bind(gruppe, "Portal4")) and front.platz_von(reiter) != null
			and front.platz_von(soldat) != null, "Ein ungültiger gemeinsamer Zug lässt beide Plätze unverändert")
	pruefe(reiter.reisetage(welt.werte, front.route_fuer(reiter, ziel)) == 1
			and soldat.reisetage(welt.werte, front.route_fuer(soldat, ziel)) == 2 and welt.ziehe(gruppe, ziel).is_empty()
			and reiter.weg == [ziel] and soldat.weg == ["A1L2", "A2L2", ziel]
			and reiter.resttage(welt.werte) == 1 and soldat.resttage(welt.werte) == 2, "Gemeinsamer Zug mit Tempo drei, ein Flugtag und zwei Marschtage")
	welt.beende_tag()
	pruefe(reiter.steht_in(ziel) and front.in_der_luft(reiter) and soldat.unterwegs(), "Flug vor dem Umweg beendet")
	welt.beende_tag()
	pruefe(soldat.steht_in(ziel), "Der Soldat kommt nach dem Umweg an")
	var pfad: String = _spielstand_pfad("rueckflug")
	for start_faellt: bool in [true, false]:
		welt = _kirchenwelt()
		front = welt.front
		reiter = front.stelle_auf(start, 12.0, SimWerte.GREIFENREITER)
		welt.ziehe([reiter], "A3L1")
		if start_faellt:
			front.abschnitte[0].zustand = 0.01
		welt.beende_tag()
		var geladen: Welt = _gesichert_und_geladen(welt, pfad)
		pruefe(geladen != null and reiter.resttage(welt.werte) == 1, "Hinflug nach einem Tag ladbar")
		if geladen == null:
			continue
		for stand: Welt in [welt, geladen]:
			stand._linien_fallen([stand.front.abschnitte[2]])
		var halt: String = SimWerte.BASIS if start_faellt else start
		var rueckflug: Welt = _gesichert_und_geladen(geladen, pfad)
		pruefe(rueckflug != null and reiter.zielort() == halt and reiter.unterwegs()
				and _abdruck(welt) == _abdruck(rueckflug), "Verlorenes Flugziel führt zum Rückflug nach %s" % halt)
		if rueckflug != null:
			for tag in reiter.resttage(welt.werte):
				welt.beende_tag()
				rueckflug.beende_tag()
			pruefe(reiter.steht_in(halt) and _abdruck(welt) == _abdruck(rueckflug), "Rückkehr nach %s auch nach Laden" % halt)
	_entferne(pfad)


func _teste_flug_am_thron() -> void:
	var welt: Welt = _kirchenwelt()
	welt.werte.profile["mittel"].endkampf = 0.0
	var front: Front = welt.front
	front.abschnitte[0].zustand = 0.01
	welt.beende_tag()
	var greif: Trupp = front.stelle_auf("Portal1", 12.0, SimWerte.GREIFENREITER)
	var pfad: String = _spielstand_pfad("flug_am_thron")
	greif.rueckweg = -1.0
	_pruefe_ungueltigen_stand(welt, pfad, "Aufenthalt")
	greif.rueckweg = greif.tempo
	greif.vom_vorfeld = true
	greif.flugziel_verloren = "A3L1"
	_pruefe_ungueltigen_stand(welt, pfad, "Umkehrpunkt")
	greif.flugziel_verloren = ""
	greif.vom_vorfeld = false
	greif.rueckweg = 0.0
	pruefe(front.abschnitte[0].ort == "A1L2" and welt.ziehe([greif], "A3L1").is_empty(), "Flug vor dem Endkampf")
	front.abschnitte[0].zustand = 0.01
	front.abschnitte[2].zustand = 0.01
	welt.beende_tag()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(welt.ende == "thron" and greif.flugziel_verloren == "A3L1" and front.gehalten("A3L1")
			and geladen != null and _abdruck(geladen) == _abdruck(welt), "Rückflug beim gleichzeitigen Fall am Thron ladbar")
	_entferne(pfad)


func _teste_turm() -> void:
	var welt: Welt = _kirchenwelt()
	var front: Front = welt.front
	var ort: String = "A1L1"
	var mauer: Front.Mauer = front.mauern[ort]
	var turm: Front.Turm = front.tuerme[ort]
	front.trupps.clear()
	var bogen: Trupp = front.stelle_auf(ort, 12.0, "bogenschuetzen")
	var soldat: Trupp = front.stelle_auf(ort, 12.0, SimWerte.SOLDATEN)
	welt.erz = 100.0
	welt.baue_mauer(ort)
	welt._mauern_am_abend()
	welt.baue_turm(ort)
	welt._mauern_am_abend()
	welt._mauern_am_abend()
	pruefe(mauer.besatzung == [bogen, soldat] and turm.plaetze() == 1 and turm.besatzung.is_empty()
			and welt.erz == 80.0, "Der spätere Turmbau lässt die Mauer besetzt")
	pruefe(_abgelehnt(welt, welt.tausche_platz.bind(ort, 0, soldat, false, true))
			and welt.tausche_platz(ort, 0, bogen, false, true).is_empty() and mauer.besatzung == [soldat]
			and turm.besatzung == [bogen], "Nur der Schütze wechselt auf den freien Turmplatz")
	var magier: Trupp = front.stelle_auf(ort, 12.0, SimWerte.MAGIER)
	pruefe(welt.tausche_platz(ort, 0, magier, false, true).is_empty() and turm.besatzung == [magier]
			and mauer.besatzung == [soldat, bogen] and _abgelehnt(welt, welt.tausche_platz.bind(ort, 0, magier)),
			"Tausch zwischen Mauer und Turm prüft und ändert beide Plätze gemeinsam")
	var pfad: String = _spielstand_pfad("turm")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and _abdruck(welt) == _abdruck(geladen), "Der Tausch bleibt beim Laden erhalten")
	turm.besatzung[0] = bogen
	_pruefe_ungueltigen_stand(welt, pfad, "doppelte Besatzung")
	turm.besatzung[0] = magier
	welt.tausche_platz(ort, 0, bogen, false, true)
	welt.ziehe([soldat], SimWerte.BASIS)
	turm.zustand = 1.0
	front.abschnitte[0].truppen_kirche = 100.0
	front.abschnitte[0].mischung["fussvolk"] = 1.0
	front._belagerung(front.abschnitte[0], 50.0)
	pruefe(turm.stufe == 0 and bogen in mauer.besatzung, "Nach Turmverlust bezieht der Bogenschütze einen freien Mauerplatz")
	welt.setze_haltung(ort, SimWerte.RESERVE)
	var greif: Trupp = front.stelle_auf(ort, 12.0, SimWerte.GREIFENREITER)
	front.oeffne_durchbruch(front.abschnitte[0])
	pruefe(greif in mauer.berechtigt and front.in_der_luft(greif), "Ohne Platz gilt die Reserve hinter der Mauer")
	turm.stufe = 1
	turm.zustand = 100.0
	front.besetze(ort)
	pruefe(turm.besatzung == [greif] and not front.in_der_luft(greif) and greif not in mauer.berechtigt
			and front._platzfaktor(greif) == 1.0, "Landung auf dem Turm beendet die Reserve, ohne Verstärkung")
	turm.zerstoere()
	pruefe(front.in_der_luft(greif) and front.in_reserve(greif) and greif not in mauer.berechtigt,
			"Turmverlust gibt keinen Wiedereintritt in den laufenden Durchbruch")
	mauer.zerstoere()
	pruefe(not front.in_reserve(greif), "Die wirksame Reserve braucht die Mauer")
	_entferne(pfad)


func _teste_flugschaden() -> void:
	for reserve: bool in [false, true]:
		var welt: Welt = _kirchenwelt()
		var front: Front = welt.front
		var ort: String = "A1L1"
		front.trupps.clear()
		welt.werte.verschleiss_truppen = 0.15
		for bau: Front.Befestigung in [front.mauern[ort], front.tuerme[ort], front.stellungen[ort]]:
			bau.stufe = 1
			bau.zustand = 100.0
		for art: String in ["bogenschuetzen", SimWerte.MAGIER, SimWerte.SOLDATEN, "bogenschuetzen", SimWerte.KATAPULTE]:
			front.stelle_auf(ort, 12.0, art)
		var a: Front.Abschnitt = front.abschnitte[0]
		for rolle in front.rollen:
			a.mischung[rolle] = 1.0 if rolle == "flieger" else 0.0
		if reserve:
			welt.setze_haltung(ort, SimWerte.RESERVE)
		var anteil: float = front.verlust(78.0, front.verteidigung(a)) * welt.werte.verschleiss_truppen / 100.0
		front.schlacht(78.0, 78.0, 1.0, welt.rng)
		var soll: Array[float] = [1.0, 2.0, 1.0, 0.0 if reserve else 2.0, 2.0]
		for i in soll.size():
			pruefe(is_equal_approx(front.trupps[i].staerke, 12.0 * (1.0 - anteil * soll[i])),
					"Tagesverschleiß je Trupp auf Turm, Mauer, im Feld und auf Stellung, Trupp %d, Reserve %s" % [i, reserve])
		pruefe(is_equal_approx(front.flugschaden, 12.0 * anteil * (2 if reserve else 3)), "Nur tatsächlicher Zusatzverlust zählt")


func _teste_aufklaerung() -> void:
	var welt: Welt = _kirchenwelt()
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	var alt: String = a.aufmarschraum
	var trupp: Trupp = front.stelle_auf(a.ort, 12.0, SimWerte.GREIFENREITER)
	var zweiter: Trupp = front.stelle_auf(a.ort, 12.0, SimWerte.GREIFENREITER)
	a.aufmarsch = 13.0
	a.portale = 1
	pruefe(welt.ziehe([trupp, zweiter], alt).is_empty() and front.sicht(a).heer == 10.0, "Auf dem Hinflug bleibt das Heer grob sichtbar")
	welt.beende_tag()
	pruefe(front.sicht(a).heer == 13.0 and front.sicht(a).anteile == a.mischung and not front.sicht(a).portale_sichtbar
			and welt.ziehe([zweiter], a.portalort).is_empty() and front.sicht(a).heer_genau, "Der letzte Aufklärer hält die genaue Sicht auf das Heer")
	a.zustand = 0.01
	welt.beende_tag()
	pruefe(a.aufmarschraum == "A1L1" and trupp.steht_in(alt) and not front.sicht(a).heer_genau
			and front.sicht(a).portale == a.portale and front.sicht(a).portale_sichtbar,
			"Nach Linienfall bleibt der alte Aufklärer zurück, das Portal bleibt sichtbar")
	var pfad: String = _spielstand_pfad("vorfeld")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and welt.ziehe([trupp], a.aufmarschraum).is_empty() and not front.sicht(a).heer_genau,
			"Das alte Vorfeld bleibt ladbar und der neue Aufmarsch braucht einen Flug")
	welt.beende_tag()
	pruefe(front.sicht(a).heer_genau and welt.ziehe([zweiter], SimWerte.BASIS).is_empty()
			and not front.sicht(a).portale_sichtbar and front.sicht(a).heer_genau,
			"Der letzte Abzug am Portal beendet nur die Portalsicht")
	_entferne(pfad)


func _teste_vorwarnung_am_zeitlimit() -> void:
	for limit: int in [7, 8, 9]:
		var welt: Welt = _kirchenwelt()
		welt.werte.max_tage = limit
		var a: Front.Abschnitt = welt.front.abschnitte[0]
		welt.front.stelle_auf(a.portalort, 12.0, SimWerte.GREIFENREITER)
		for tag in range(1, 8):
			welt.beende_tag()
			if tag < 6:
				continue
			var bild: Front.Sicht = welt.front.sicht(a)
			var meldung: Dictionary = _meldung(welt, "vorwarnung", a.portalort)
			if limit <= 8:
				pruefe(bild.schub_tag == 0 and bild.schub_rolle.is_empty() and bild.schub_grunddruck == 0.0
						and welt.vorwarnungen == 0 and welt.vorlauf_tage == 0 and meldung.is_empty(),
						"Tag %d: kein Schub am oder nach dem Zeitlimit %d" % [tag, limit])
			else:
				pruefe(bild.schub_tag == 8 and not bild.schub_rolle.is_empty() and bild.schub_grunddruck > 0.0
						and welt.vorwarnungen == 1 and welt.vorlauf_tage == 2
						and (meldung.get("wechsel") == 8 if tag == 6 else meldung.is_empty()),
						"Tag %d: einmalige Warnung vor dem letzten Schub" % tag)


func _teste_vorwarnung() -> void:
	var welt: Welt = _kirchenwelt()
	welt.fuerst = Fuerst.new(welt.rng, welt.werte, "listig")
	welt.werte.fuerst_neigung[1] = 1.0
	var a: Front.Abschnitt = welt.front.abschnitte[0]
	var index: int = welt.front.trupps.size()
	welt.front.stelle_auf(a.ort, 50.0, SimWerte.REITER)
	for i in 3:
		welt.beende_tag()
	var greif: Trupp = welt.front.stelle_auf(SimWerte.BASIS, 12.0, SimWerte.GREIFENREITER)
	a.portale = 0
	pruefe(welt.ziehe([greif], a.portalort).is_empty() and greif.resttage(welt.werte) == 2,
			"Auch ohne offenes Portal ist der Portalort ein festes Flugziel")
	welt.beende_tag()
	var pfad: String = _spielstand_pfad("vorwarnung")
	var ohne_abfrage: Welt = _gesichert_und_geladen(welt, pfad)
	greif.weg.append("Portal2")
	_pruefe_ungueltigen_stand(welt, pfad, "Umweg")
	greif.weg.pop_back()
	greif.marsch_tage = 2
	_pruefe_ungueltigen_stand(welt, pfad, "beendet")
	greif.marsch_tage = 1
	pruefe(ohne_abfrage != null and ohne_abfrage.front.trupps[-1].resttage(welt.werte) == 1, "Restzeit des Flugs nach Laden")
	if ohne_abfrage == null:
		return
	pruefe(not welt.front.sicht(a).portale_sichtbar and welt.front.sicht(a).schub_rolle.is_empty(),
			"Vor Ankunft keine Sicht oder Ankündigung")
	welt.beende_tag()
	ohne_abfrage.beende_tag()
	pruefe(welt.front.sicht(a).portale_sichtbar and welt.front.sicht(a).schub_rolle.is_empty(),
			"Bei Ankunft an Tag fünf sind nur die Portale sichtbar")
	welt.beende_tag()
	ohne_abfrage.beende_tag()
	var bild: Front.Sicht = welt.front.sicht(a)
	var meldung: Dictionary = _meldung(welt, "vorwarnung", a.portalort)
	pruefe(bild.portale_sichtbar and not bild.heer_genau and bild.schub_tag == 8 and bild.schub_rolle == "fussvolk"
			and bild.schub_grunddruck > welt.grunddruck() and meldung.get("rolle") == bild.schub_rolle
			and meldung.get("tag") == 6 and welt.vorwarnungen == 1 and welt.vorlauf_tage == 2,
			"Erste Warnung zwei Tage vor dem Schub mit der Gegenrolle zur stärksten Rolle")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.bericht == welt.bericht and geladen.front.sicht(geladen.front.abschnitte[0]).schub_rolle == bild.schub_rolle,
			"Das Lagebild und das Ereignis sind nach Laden erhalten")
	if geladen == null:
		return
	var abzug: Welt = _gesichert_und_geladen(welt, pfad)
	if abzug != null:
		var aufklaerer: Trupp = abzug.trupps_in(a.portalort)[0]
		abzug.ziehe([aufklaerer], SimWerte.BASIS)
		var danach: Front.Sicht = abzug.front.sicht(abzug.front.abschnitte[0])
		pruefe(danach.schub_rolle.is_empty() and danach.schub_tag == 0 and danach.schub_grunddruck == 0.0
				and not danach.portale_sichtbar and abzug.bericht == welt.bericht,
				"Abzug beendet die Vorschau, die bereits gemeldete Warnung bleibt erhalten")
		_meldung(abzug, "vorwarnung", a.portalort)["wechsel"] = 9
		_pruefe_ungueltigen_stand(abzug, pfad, "Vorwarnung")
	for stand: Welt in [welt, geladen, ohne_abfrage]:
		var verlegen: Trupp = stand.front.trupps[index]
		pruefe(verlegen.art == SimWerte.REITER and stand.ziehe([verlegen], "A2L1").is_empty(), "Die stärkste Rolle verlegt nach der Warnung")
	for i in 2:
		var gleich: bool = true
		for abfrage in 10:
			gleich = gleich and welt.front.sicht(a).schub_rolle == bild.schub_rolle
		pruefe(gleich and welt.vorwarnungen == 1, "Verlegung ändert weder Warnung noch Zählung")
		for stand: Welt in [welt, geladen, ohne_abfrage]:
			stand.beende_tag()
	pruefe(welt.tag == bild.schub_tag and Front.leitrolle(a.mischung) == bild.schub_rolle and welt.grunddruck() == bild.schub_grunddruck
			and welt.front.sicht(a).schub_rolle.is_empty() and welt.vorwarnungen == 1 and welt.vorlauf_tage == 2,
			"Der Schub folgt der Vorschau, die nächste Wahl ist noch verborgen")
	for i in 3:
		for stand: Welt in [welt, geladen, ohne_abfrage]:
			stand.beende_tag()
	pruefe(Spielstand._daten(welt, null) == Spielstand._daten(ohne_abfrage, null)
			and Spielstand._daten(welt, null) == Spielstand._daten(geladen, null),
			"Gleiche Fürstenentscheidungen und Zufallsfolge mit und ohne Abfragen und nach Laden")
	welt.vorlauf_tage = 3
	_pruefe_ungueltigen_stand(welt, pfad, "Bilanz")
	_entferne(pfad)


func _teste_flieger_bot() -> void:
	for variante: String in [Bot.WIE_HEUTE, Bot.KONTERT]:
		var welt := Welt.new(SimWerte.new(), 93, "mittel", "gemischt", 0, variante)
		welt.erz = 100.0
		welt.front.abschnitte[2].gesinnung = 50.0
		welt.beende_tag()
		welt.front.mauern["A1L1"].stufe = 1
		welt.front.mauern["A1L1"].zustand = 100.0
		welt.front.besetze("A1L1")
		welt.spieler.verwalte(welt)
		pruefe(welt.front.tuerme["A1L1"].bautage == 2, "%s baut einen Turm für die Fernkämpfer" % variante)
		if variante == Bot.WIE_HEUTE:
			welt._produktion_folge = welt.front.arten.find(SimWerte.GREIFENREITER)
		pruefe(welt.naechste_art() == SimWerte.GREIFENREITER, "%s wählt Greifenreiter am gewonnenen Horst" % variante)
		var greif: Trupp = welt.front.stelle_auf(SimWerte.GREIFENHORST, 12.0, SimWerte.GREIFENREITER)
		welt.spieler.verwalte(welt)
		pruefe(greif.unterwegs() and welt.front.aufklaerungsort(greif.zielort()), "%s schickt den Greifenreiter zur Aufklärung" % variante)

	# Keine aktuelle Sturmgefahr. Nur die Warnung veranlasst eine Verstärkung.
	for aufklaeren: bool in [true, false]:
		var welt: Welt = _kirchenwelt()
		var front: Front = welt.front
		welt.fuerst = Fuerst.new(welt.rng, welt.werte, "aggressiv")
		welt.werte.fuerst_neigung[0] = 1.0
		for i in 6:
			welt.beende_tag()
		var ziel: Front.Abschnitt = front.abschnitte[1]
		for a in front.abschnitte:
			for rolle in front.rollen:
				a.mischung[rolle] = 1.0 if rolle == "schnelle" else 0.0
		if aufklaeren:
			front.stelle_auf(ziel.portalort, 12.0, SimWerte.GREIFENREITER)
		var bot := Bot.new(welt.rng, welt.werte, "gemischt", Bot.KONTERT)
		bot.verwalte(welt)
		var verlegt: bool = false
		for trupp in front.trupps:
			if trupp.art == "bogenschuetzen" and trupp.zielort() == ziel.ort:
				verlegt = true
		pruefe(verlegt == aufklaeren, "Kontert verlegt vor dem Schub nur mit sichtbarer Vorwarnung")


func _teste_magie() -> void:
	var welt: Welt = _kirchenwelt()
	var front: Front = welt.front
	var ort: String = "A1L1"
	front.trupps.clear()
	welt.werte.haltetage_bei_gleichstand = 1000.0
	var voll: Trupp = front.stelle_auf(ort, 12.0, SimWerte.SOLDATEN)
	var halb: Trupp = front.stelle_auf(ort, 6.0, SimWerte.MAGIER)
	var priester: Trupp = front.stelle_auf(ort, 12.0, SimWerte.PRIESTER)
	front.stelle_auf(ort, 12.0, SimWerte.PRIESTER)
	var marsch: Trupp = front.stelle_auf(ort, 5.0, SimWerte.SOLDATEN)
	welt.ziehe([marsch], "A3L1")
	welt.beende_tag()
	pruefe(voll.staerke == 12.0 and halb.staerke == 7.0 and marsch.staerke == 5.0
			and _meldung(welt, "heilung", ort).get("wert") == 1.0, "Zwei Priester teilen sich eine Heilung, Marsch und volle Stärke bleiben gleich")
	for tag in 5:
		welt.beende_tag()
	pruefe(halb.staerke == 12.0 and front.geheilt == 6.0, "Nach sechs Tagen ist der Magier voll geheilt")
	halb.staerke = 11.75
	priester.staerke = 8.0
	welt.beende_tag()
	pruefe(halb.staerke == 12.0 and priester.staerke == 8.75, "Übriges Budget in Truppreihenfolge")
	var hinten: Trupp = front.stelle_auf(SimWerte.BASIS, 8.0, SimWerte.SOLDATEN)
	front.stelle_auf(SimWerte.BASIS, 12.0, SimWerte.PRIESTER)
	welt.beende_tag()
	pruefe(hinten.staerke == 9.0 and priester.staerke == 9.75, "Ein eigenes Tagesbudget je Ort, auch an der Basis")
	var pfad: String = _spielstand_pfad("magie")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.front.geheilt == 9.0 and geladen.bericht == welt.bericht, "Heilung nach Laden")
	_meldung(welt, "heilung", ort)["wert"] = 1.1
	_pruefe_ungueltigen_stand(welt, pfad, "Heilung")
	_entferne(pfad)

	welt = _kirchenwelt()
	front = welt.front
	front.trupps.clear()
	var magier: Trupp = front.stelle_auf(ort, 12.0, SimWerte.MAGIER)
	var bogen: Trupp = front.stelle_auf(ort, 12.0, "bogenschuetzen")
	var vorher: float = welt.gefangene
	var linie: Front.Abschnitt = front.abschnitte[0]
	linie.zustand = 0.01
	welt.beende_tag()
	pruefe(_meldung(welt, "magierverlust", ort).get("wert") == 6.0 and _meldung(welt, "magierverlust", ort).get("tag") == 1,
			"Der Bericht nennt den tatsächlichen Magierverlust am alten Ort")
	geladen = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.bericht == welt.bericht, "Magierverlust bleibt im Spielstand")
	_entferne(pfad)
	pruefe(magier.staerke == 6.0 and bogen.staerke == 9.0 and welt.gefangene - vorher == 45.0,
			"Neun Stärke Rückzugsverlust ergeben 45 Gefangene")
	magier.staerke = 12.0
	bogen.staerke = 12.0
	welt.werte.profile["mittel"].endkampf = 1.0
	linie.bevoelkerung = 0.0
	linie.zustand = 0.01
	welt.beende_tag()
	pruefe(_meldung(welt, "magierverlust", linie.ort).is_empty() and linie.wiederhergestellt and magier.staerke == 12.0 and bogen.staerke == 12.0
			and welt.gefangene - vorher == 45.0, "Kein Rückzug nach gewonnenem Endkampf")

	front = Front.new(SimWerte.new())
	front.trupps.clear()
	priester = front.stelle_auf(ort, 12.0, SimWerte.PRIESTER)
	pruefe(is_equal_approx(front.verteidigung(front.abschnitte[0]), 6.0), "Priester zählt ausgewogen halb")
	front.mauern[ort].stufe = 1
	front.mauern[ort].zustand = 100.0
	magier = front.stelle_auf(ort, 12.0, SimWerte.MAGIER)
	pruefe(magier.tempo == 2.0 and priester.tempo == 1.0 and magier in front.mauern[ort].besatzung
			and priester in front.mauern[ort].besatzung, "Tempo und Mauerplätze der beiden neuen Arten")
	front.mauern[ort].haltung = SimWerte.RESERVE
	front.stelle_auf(ort, 12.0, SimWerte.MAGIER)
	front.oeffne_durchbruch(front.abschnitte[0], true)
	pruefe(front.abschnitte[0].vorbereitet, "Magierreserve bereitet gegen Brecher vor")


func _teste_magie_produktion() -> void:
	for aus: String in ["", "magie", "gesinnung", "siedlungen"]:
		var werte := SimWerte.new()
		if not aus.is_empty():
			werte.schalte_ab(aus)
		var probe := Welt.new(werte, 92, "mittel", Welt.OHNE_BOT, 0)
		probe.erz = 100.0
		probe.versorgung = 100.0
		for art in SimWerte.SPEZIALORTE:
			pruefe(_abgelehnt(probe, probe.waehle_produktion.bind(art)) and _abgelehnt(probe,
					probe.waehle_produktion.bind(art, "", SimWerte.BASIS)), "Ohne gewonnenen Ort kein Auftrag für %s (%s)" % [art, aus])
	var welt: Welt = _kirchenwelt()
	welt.werte.profile["mittel"].endkampf = 1.0
	welt.front.abschnitte[2].gesinnung = 50.0
	welt.beende_tag()
	welt.erz = 10.0
	welt.versorgung = 2 * welt.werte.einheit_kosten
	welt._produktion_folge = welt.front.arten.find(SimWerte.MAGIER)
	welt.beende_tag()
	pruefe(_arten_in_arbeit(welt) == ["magier", "priester"] and welt.erz == 0.0 and welt.erz_magier == 5.0
			and welt.erz_priester == 5.0 and welt.erz_reiter == 0.0, "Reihum startet an Schule und Kloster und bezahlt einmal")
	var pfad: String = _spielstand_pfad("kloster")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and _abdruck(geladen) == _abdruck(welt), "Beide Aufträge nach Laden")
	var linie: Front.Abschnitt = welt.front.abschnitte[1]
	linie.zustand = 0.01
	welt.beende_tag()
	linie.zustand = 0.01
	welt.beende_tag()
	geladen = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.erz == 0.0 and geladen.priester_fertig == 0 and geladen.magier_fertig == 1
			and SimWerte.KLOSTER in geladen.abbrueche and geladen.produktion_meldung().contains("Kloster"),
			"Verlust des Klosters beendet nur den Priesterauftrag ohne Erstattung")
	welt.erz_magier = 4.0
	_pruefe_ungueltigen_stand(welt, pfad, "Auftragsbilanz")
	_entferne(pfad)
	for gewonnen: bool in [true, false]:
		var bot := Welt.new(SimWerte.new(), 92, "mittel", "gemischt", 0, Bot.KONTERT)
		bot.erz = 20.0
		if gewonnen:
			bot.front.gewinntag[SimWerte.MAGIERSCHULE] = 1
		for abschnitt in bot.front.abschnitte:
			for rolle in bot.front.rollen:
				abschnitt.mischung[rolle] = 1.0 if rolle == "fussvolk" else 0.0
		bot.front.abschnitte[0].aufmarsch = 50.0
		bot.spieler.verwalte(bot)
		pruefe(bot.produktion_art == (SimWerte.MAGIER if gewonnen else "bogenschuetzen"), "Gegen Brecher Magier vor Bogenschützen")


func _teste_beschwoerer_bot() -> void:
	var welt := Welt.new(SimWerte.new(), 92, "mittel", "gemischt", 0, Bot.KONTERT)
	welt.werte.sicht = false
	welt.erz = 20.0
	var front: Front = welt.front
	var ziel: Front.Abschnitt = front.abschnitte[1]
	var mauer: Front.Mauer = front.mauern[ziel.ort]
	mauer.stufe = 1
	mauer.zustand = 100.0
	front.trupps.clear()
	for a in front.abschnitte:
		for rolle in front.rollen:
			a.mischung[rolle] = 1.0 if rolle == "fussvolk" else 0.0
	ziel.mischung["fussvolk"] = 0.8
	ziel.mischung["unterstuetzung"] = 0.2
	ziel.aufmarsch = 50.0
	welt.spieler.verwalte(welt)
	pruefe(mauer.haltung == SimWerte.RESERVE, "Ohne Reiter bleibt bei Sturmgefahr die Reserve bereit")
	pruefe(welt.produktion_art == SimWerte.REITER and welt.produktion_sammelpunkt == ziel.ort,
			"Bei genauer Sicht bestellt kontert Reiter auch gegen Beschwörer hinter Brechern")
	var reiter := Trupp.new(front.abschnitte[0].ort, 6.0, SimWerte.REITER)
	front.trupps.append(reiter)
	welt.spieler.verwalte(welt)
	pruefe(reiter.unterwegs() and reiter.zielort() == ziel.ort and welt.produktion_art == "bogenschuetzen",
			"Mit rechtzeitig anrückendem Reiter bestellt kontert wieder gegen Brecher")
	for tag in reiter.resttage(welt.werte):
		front.marschiere()
	var bogen := Trupp.new(front.abschnitte[0].ort, 12.0, "bogenschuetzen")
	front.trupps.append(bogen)
	welt.spieler.verwalte(welt)
	pruefe(bogen.zielort() == ziel.ort and mauer.haltung == SimWerte.FELD,
			"Bei Reitern im Feld verstärkt kontert gegen führende Brecher mit freien Bogenschützen")
	welt.setze_haltung(ziel.ort, SimWerte.RESERVE)
	front.oeffne_durchbruch(ziel)
	ziel.mischung["fussvolk"] = 0.2
	ziel.mischung["unterstuetzung"] = 0.8
	welt.spieler.haltung_setzen(welt)
	pruefe(mauer.haltung == SimWerte.RESERVE and reiter in mauer.berechtigt,
			"Übernehmen Beschwörer am offenen Durchbruch die Führung, kämpft die Reserve weiter")

	# Mauer und Reserve wirken gegen dieselbe um die Imps ergänzte Mischung.
	var soldat := Trupp.new(ziel.ort, 12.0)
	front.trupps.append(soldat)
	mauer.besatzung.append(soldat)
	var bot: Bot = welt.spieler
	bot._lage_erfassen(welt, true)
	var zuwachs: float = 0.8 * SimWerte.BESCHWOERUNG
	var druck: float = front.druck(ziel, bot._grunddruck, bot._faktor) * (1.0 + zuwachs)
	var anteile: Dictionary[String, float] = ziel.mischung.duplicate()
	anteile["schnelle"] += zuwachs
	for rolle in anteile:
		anteile[rolle] /= 1.0 + zuwachs
	var staerke: float = front._verteidigung(ziel, anteile)
	var verlust: float = front.verlust(druck, staerke)
	var mehr: float = front.verlust(druck + 1.0 + zuwachs, staerke) - verlust
	pruefe(is_equal_approx(bot._verlust_je_druck(welt, ziel), mehr), "Ein weiterer Druckpunkt verstärkt auch die Imps")
	var entlastung: float = verlust - front.verlust(druck, staerke + welt.held.verteidigungsstaerke())
	var geschlossen: float = welt.werte.verteidigung_reparatur + front.zusatzverlust(ziel, anteile) * (ziel.durchbruch_tage - 1)
	welt.werte.verteidigung_energie = 0.0
	var gewinn: float = (entlastung + bot._erfolg(welt.held, 0) * geschlossen) * bot._wichtigkeit[ziel.nummer]
	pruefe(is_equal_approx(bot.bewerte(welt, Option.new("verteidigen", ziel.nummer)), bot._je_tag(welt, gewinn, 1, 0)),
			"Die Heldenwahl berücksichtigt Impdruck und Kampfmischung für Mauer und Reserve")


func _teste_beschwoerung() -> void:
	var bot := Welt.new(SimWerte.new(), 92, "mittel", "gemischt", 0, Bot.KONTERT)
	bot.werte.sicht = false
	var linie: Front.Abschnitt = bot.front.abschnitte[1]
	for a in bot.front.abschnitte:
		bot.setze_mischung(a.nummer, {"fussvolk": 0.0, "schnelle": 1.0, "fernkampf": 0.0,
				"belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0})
	linie.mischung["schnelle"] = 0.8
	linie.mischung["unterstuetzung"] = 0.2
	bot.spieler.verwalte(bot)
	var reitet: bool = false
	for trupp in bot.front.trupps:
		if trupp.art == SimWerte.REITER and trupp.zielort() == linie.ort:
			reitet = true
	pruefe(reitet, "Bei genauer Sicht schickt kontert auch gegen nicht führende Beschwörer Reiter")
	var mauer: Front.Mauer = bot.front.mauern[linie.ort]
	mauer.stufe = 1
	mauer.zustand = 100.0
	bot.front.marschiere()
	bot.setze_haltung(linie.ort, SimWerte.RESERVE)
	pruefe(not bot.front.sicht(linie).unterbunden, "Reiter in Reserve verhindern keine Beschwörung")
	bot.spieler.haltung_setzen(bot)
	pruefe(bot.front.sicht(linie).unterbunden, "Kontert stellt die Reiter ins Feld")
	for variante in Bot.FRONTEN:
		var ergebnisse: Array[Array] = []
		for anteil: float in [0.0, 0.3]:
			var probe := Welt.new(SimWerte.new(), 92, "mittel", "gemischt", 0, variante)
			var ziel: Front.Abschnitt = probe.front.abschnitte[1]
			probe.erz = 20.0
			ziel.aufmarsch = 50.0
			probe.setze_mischung(1, {"fussvolk": 0.6, "schnelle": 0.4 - anteil, "fernkampf": 0.0,
					"belagerung": 0.0, "unterstuetzung": anteil, "flieger": 0.0})
			var sicht: Front.Sicht = probe.front.sicht(ziel)
			pruefe(not sicht.beschwoerer and sicht.gegenmittel.is_empty(), "Grobe Sicht gibt verborgene Beschwörer nicht preis")
			probe.spieler.verwalte(probe)
			var stand: Array = [probe.produktion_art, probe.produktion_sammelpunkt, probe.erz, probe.spieler._prognose.duplicate()]
			for ort in probe.front.mauern:
				stand.append([probe.front.mauern[ort].haltung, probe.front.mauern[ort].bautage])
			for trupp in probe.front.trupps:
				stand.append(trupp.zielort())
			ergebnisse.append(stand)
			probe.beende_tag()
			pruefe(_meldung(probe, "beschwoerung", ziel.ort).is_empty() and _meldung(probe, "unterbunden", ziel.ort).is_empty(),
					"Kein Bericht über verborgene Beschwörer")
		pruefe(ergebnisse[0] == ergebnisse[1], "Gleiche Prognose und Frontbefehle trotz verborgener Beschwörer bei %s" % variante)
	_teste_tageskampf()
	_teste_magie_sturm()


func _teste_tageskampf() -> void:
	var pfad: String = _spielstand_pfad("beschwoerung")
	for genau: bool in [false, true]:
		var welt: Welt = _kirchenwelt()
		welt.werte.sicht = not genau
		var front: Front = welt.front
		for a in front.abschnitte:
			for rolle in front.rollen:
				a.mischung[rolle] = 1.0 if rolle == "unterstuetzung" and a.nummer != 2 or rolle == "schnelle" and a.nummer == 2 else 0.0
		var linie: Front.Abschnitt = front.abschnitte[1]
		var bild: Front.Sicht = front.sicht(front.abschnitte[0])
		pruefe(bild.beschwoerer and bild.gegenmittel == SimWerte.REITER and bild.unterbunden, "Reiter im Feld verhindern sichtbare Beschwörung")
		var imps: float = front.druck(linie, welt.grunddruck(), welt.fuerst.druckfaktor(welt)) * 0.2
		welt.beende_tag()
		var meldung: Dictionary = _meldung(welt, "beschwoerung", linie.ort)
		pruefe(is_equal_approx(linie.zustand, 100.0 - front.verlust(imps * 6.0, 120.0)), "Imps kämpfen sofort mit")
		pruefe(linie.aufmarsch == 0.0 and front.unterbunden == 1 and is_equal_approx(front.beschworen, imps)
				and meldung.get("genau") == genau and meldung.get("wert") == (imps if genau else 0.0)
				and _meldung(welt, "unterbunden", "A1L1").get("tag") == 1, "Tageskampf ab null, Bericht nach damaliger Sicht")
		meldung["genau"] = not genau
		_pruefe_ungueltigen_stand(welt, pfad, "Sicht")
		meldung["genau"] = genau
		linie.mischung["unterstuetzung"] = 0.0
		linie.mischung["schnelle"] = 1.0
		welt.werte.sicht = genau
		var geladen: Welt = _gesichert_und_geladen(welt, pfad)
		pruefe(geladen != null and geladen.bericht == welt.bericht and not front.sicht(linie).beschwoerer, "Beschwörung bleibt nach Sichtwechsel und Laden im Bericht")
		if geladen != null:
			for i in 9:
				welt.beende_tag()
				geladen.beende_tag()
				pruefe(_abdruck(geladen) == _abdruck(welt) and geladen.bericht == welt.bericht, "Gleicher Verlauf über den Schubwechsel")
	_entferne(pfad)


func _teste_magie_sturm() -> void:
	var pfad: String = _spielstand_pfad("magie_sturm")
	var welt := Welt.new(SimWerte.new(), 92, "mittel", "gemischt", 0)
	welt.werte.sicht = false
	welt.werte.aufmarsch_je_tag = 0.0
	welt.werte.durchbruch_chance = 0.0
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	welt.erz = 100.0
	welt.kaufe_werkstatt()
	welt.baue_stellung(a.ort)
	welt._mauern_am_abend()
	welt._mauern_am_abend()
	front.stelle_auf(a.ort, 12.0, SimWerte.KATAPULTE)
	for trupp in front.trupps:
		if trupp.art == SimWerte.REITER:
			trupp.ort = "A1L2"
	for abschnitt in front.abschnitte:
		welt.setze_mischung(abschnitt.nummer, {"fussvolk": 0.0, "schnelle": 0.6, "fernkampf": 0.0,
				"belagerung": 0.0, "unterstuetzung": 0.4, "flieger": 0.0})
	a.aufmarsch = welt.werte.sturm_minimum
	var vorher: Dictionary = a.mischung.duplicate()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	if geladen == null:
		pruefe(false, "Spielstand vor Nachschubeinsatz")
		return
	for stand: Welt in [welt, geladen]:
		var fehler: String = stand.fuehre_aus(Option.new("nachschub", 0, 1), Welt.Ausgang.new("erfolg"))
		pruefe(fehler.is_empty(), "Nachschubeinsatz mit Beschwörern möglich")
	var rest: float = (welt.werte.sturm_minimum - front.beschuss) * (1.0 - welt.werte.nachschub_wirkung[1])
	pruefe(front.beschuss > 0.0 and a.sturm_tage == 0 and is_equal_approx(a.aufmarsch, rest)
			and a.mischung == vorher and _meldung(welt, "beschwoerung", a.ort).get("wert", 0.0) > 0.0
			and _abdruck(welt) == _abdruck(geladen), "Beschuss und Nachschub mindern nur den Aufmarsch, auch bei nicht führenden Beschwörern")
	var sturm: bool = false
	for i in 12:
		a.aufmarsch = welt.werte.aufmarsch_max
		geladen.front.abschnitte[0].aufmarsch = a.aufmarsch
		welt.beende_tag()
		geladen.beende_tag()
		if a.sturm_tage > 0:
			sturm = true
			break
	pruefe(sturm and a.aufmarsch == 0.0 and _abdruck(welt) == _abdruck(geladen)
			and welt.bericht == geladen.bericht and _meldung(welt, "beschwoerung", a.ort).get("wert", 0.0) > 0.0,
			"Sturm leert vollen Aufmarsch, die Imps verstärken auch den Sturmtag nach Laden")
	_entferne(pfad)


func _teste_belagerung_bot() -> void:
	for leit: String in ["belagerung", "fussvolk"]:
		var ohne := SimWerte.new()
		ohne.schalte_ab("magie")
		var welt := Welt.new(ohne, 91, "mittel", "gemischt", 0, Bot.KONTERT)
		var a: Front.Abschnitt = welt.front.abschnitte[0]
		a.aufmarsch = 60.0
		for rolle in welt.front.rollen:
			a.mischung[rolle] = 1.0 if rolle == leit else 0.0
		welt.erz = 15.0
		welt.spieler.verwalte(welt)
		pruefe(welt.werkstatt and welt.produktion_art == SimWerte.KATAPULTE and welt.erz == 5.0,
				"Kontert wählt Katapulte gegen %s und lässt den Aufpreis in der Basis" % leit)

	for falltag: int in [2, 3]:
		var verlegung := Welt.new(SimWerte.new(), 91, "mittel", "gemischt", 0, Bot.KONTERT)
		var front: Front = verlegung.front
		var ziel: Front.Abschnitt = front.abschnitte[0]
		for rolle in front.rollen:
			ziel.mischung[rolle] = 1.0 if rolle == "belagerung" else 0.0
		verlegung.erz = 10.0
		pruefe(verlegung.baue_stellung(ziel.ort).is_empty(), "Geschützstellung für die Verstärkung begonnen")
		var anrueckend: Trupp = front.stelle_auf("A1L2", 12.0, SimWerte.KATAPULTE)
		pruefe(verlegung.ziehe([anrueckend], ziel.ort).is_empty() and anrueckend.resttage(verlegung.werte) == 2,
				"Ein Katapult kommt am zweiten Tag an")
		var reiter: Trupp = front.stelle_auf(SimWerte.BASIS, 12.0, SimWerte.REITER)
		verlegung.spieler._verstaerke(verlegung, ziel, front.gegenarten["belagerung"], falltag, [ziel.ort])
		pruefe(reiter.unterwegs() == (falltag == 2),
				"Bis Tag %d zählt ein anrückendes Katapult nur mit einsatzbereiter Stellung" % falltag)

	var verlegung: Welt = _belagerungswelt()
	var linie: Front.Abschnitt = verlegung.front.abschnitte[0]
	var stellung: Front.Befestigung = verlegung.front.stellungen[linie.ort]
	var besatzung: Trupp = stellung.besatzung[0]
	var ersatz: Trupp = verlegung.front.stelle_auf("A1L2", 12.0, SimWerte.KATAPULTE)
	var reiter: Trupp = verlegung.front.stelle_auf(SimWerte.BASIS, 12.0, SimWerte.REITER)
	var gegenarten: Array = verlegung.front.gegenarten["belagerung"]
	var bot := Bot.new(verlegung.rng, verlegung.werte, "gemischt", Bot.KONTERT)
	bot._verstaerke(verlegung, linie, gegenarten, 2.0, [linie.ort])
	pruefe(reiter.zielort() == linie.ort and not ersatz.unterwegs(),
			"Ein besetzter Geschützplatz lässt nur die andere Gegenart als Verstärkung zu")
	reiter.ankommen(SimWerte.BASIS)
	stellung.besatzung.clear()
	verlegung.front.trupps.erase(besatzung)
	bot._verstaerke(verlegung, linie, gegenarten, 2.0, [linie.ort])
	pruefe(ersatz.zielort() == linie.ort and not reiter.unterwegs(),
			"Mit freiem Geschützplatz wird das gleich schnelle Katapult zuerst verlegt")

	var welt: Welt = _belagerungswelt()
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	front.stellungen[a.ort].zerstoere()
	front.trupps.clear()
	front.mauern[a.ort].stufe = 1
	front.mauern[a.ort].zustand = 100.0
	welt.setze_haltung(a.ort, SimWerte.RESERVE)
	var katapult: Trupp = front.stelle_auf(a.ort, 12.0, SimWerte.KATAPULTE)
	welt.setze_mischung(0, {"fussvolk": 0.0, "schnelle": 0.0, "fernkampf": 0.0, "belagerung": 1.0, "unterstuetzung": 0.0, "flieger": 0.0})
	front.oeffne_durchbruch(a, true)
	pruefe(front.in_reserve(katapult) and not a.vorbereitet and front.mauern[a.ort].berechtigt.is_empty()
			and front.zusatzverlust(a, a.mischung) == 8.0 and front.zusatzverlust(a, a.mischung, true) == 8.0,
			"Katapulte bereiten den Sturm nicht vor und mindern auch in der Prognose keinen Durchbruch")
	for i in 2:
		front.stelle_auf(a.ort, 2.0, SimWerte.REITER)
	front.oeffne_durchbruch(a, true)
	pruefe(a.vorbereitet and front.mauern[a.ort].berechtigt.size() == 2 and front.stuerme["vorbereitet_stuerme"] == 1.0
			and front.zusatzverlust(a, a.mischung) < 8.0, "Mehrere passende Reservisten bereiten einen Sturm genau einmal vor")
	welt.fuerst = Fuerst.new(welt.rng, welt.werte, "listig")
	front.stelle_auf(a.ort, 40.0, SimWerte.SOLDATEN)
	for i in 3:
		welt._lagebild_merken()
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 91
	var neigungen: Array[String] = []
	for i in 50:
		var rolle: String = welt.fuerst.neigung(welt, 0, zufall)
		if rolle not in neigungen:
			neigungen.append(rolle)
	pruefe(neigungen.size() == 2 and "fernkampf" in neigungen and "belagerung" in neigungen,
			"Der listige Fürst berücksichtigt beide Gegenrollen zum Fußvolk")
	welt = Welt.new(SimWerte.new(), 1, "mittel", "gemischt", 0, Bot.WIE_HEUTE)
	welt.erz = 100.0
	welt.spieler.verwalte(welt)
	welt._produktion_folge = welt.front.arten.find(SimWerte.KATAPULTE)
	welt.versorgung = welt.werte.einheit_kosten
	for i in welt.werte.produktion_tage:
		welt.beende_tag()
	welt.spieler.verwalte(welt)
	var ziel: String = welt.front.trupps[-1].zielort()
	pruefe(welt.werkstatt and welt.katapulte_fertig == 1 and welt.front.stellungen[ziel].bautage > 0,
			"Wie heute baut Werkstatt, Katapult reihum und Stellung am Marschziel")


## Für Vergleichswerte, Aufträge und Mischungen aus dem Rollendreieck.
func _kernwerte() -> SimWerte:
	var werte := SimWerte.new()
	werte.schalte_ab("belagerung")
	werte.schalte_ab("magie")
	werte.schalte_ab("flieger")
	return werte


func _mischung(fussvolk: float, schnelle: float, fernkampf: float) -> Dictionary[String, float]:
	return {"fussvolk": fussvolk, "schnelle": schnelle, "fernkampf": fernkampf}


## Eine Front, an deren erster eigener Linie fünf gleich starke Trupps einer Art stehen.
func _front_mit(werte: SimWerte, art: String, mischung: Dictionary[String, float]) -> Front:
	var front := Front.new(werte)
	front.trupps.clear()
	for i in 5:
		front.stelle_auf("A1L1", 20.0, art)
	front.abschnitte[0].mischung = mischung
	return front


## Arten und Konter (Plan 4d): Jeder Trupp zählt mit dem Faktor seiner Rolle gegen die
## Mischung der Dämonen, sein Verschleiß wächst mit ihrem Faktor gegen seine Rolle.
func _teste_konter() -> void:
	var werte := _kernwerte()
	var front := Front.new(werte)
	var brecher: Dictionary[String, float] = _mischung(0.6, 0.2, 0.2)
	var faktoren: Dictionary[String, float] = front.rollenfaktoren(brecher)
	pruefe(is_equal_approx(snappedf(faktoren["fernkampf"], 0.01), 1.29) and is_equal_approx(snappedf(faktoren["fussvolk"], 0.01), 0.94)
			and is_equal_approx(snappedf(faktoren["schnelle"], 0.01), 0.77),
			"Gegen 60 % Brecher und je 20 % Imps und Hexer zählen Bogenschützen 1,29-fach, Soldaten 0,94-fach, Reiter 0,77-fach "
			+ "(%.4f, %.4f, %.4f)" % [faktoren["fernkampf"], faktoren["fussvolk"], faktoren["schnelle"]])
	var einfach: bool = true
	for faktor: float in front.rollenfaktoren(_mischung(1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0)).values():
		einfach = einfach and absf(faktor - 1.0) < 0.001
	var abschnitt: Front.Abschnitt = front.abschnitte[0]
	var nie_weniger: bool = true
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 55
	for i in 200:
		var erster: float = zufall.randf()
		var zweiter: float = zufall.randf() * (1.0 - erster)
		abschnitt.mischung = _mischung(erster, zweiter, 1.0 - erster - zweiter)
		var vorher: float = front.verteidigung(abschnitt)
		einfach = einfach and absf(vorher / 100.0 - 1.0) < 0.001
		for art: String in SimWerte.KERNARTEN:
			var trupp: Trupp = front.stelle_auf(abschnitt.ort, 12.0, art)
			nie_weniger = nie_weniger and front.verteidigung(abschnitt) >= vorher
			front.trupps.erase(trupp)
	pruefe(einfach, "Ist eine Seite ausgewogen gemischt, zählt die eigene Truppe zusammen einfach, auf 0,001 genau")
	pruefe(nie_weniger, "Ein weiterer Trupp senkt die Verteidigung bei keiner Mischung, auch ein unterlegener nicht")
	# Ausgewogene eigene Aufstellung: Rundungsrauschen zählt nicht als Konter.
	var mit_konter: int = 0
	for i in 2000:
		var erster: float = zufall.randf()
		var zweiter: float = zufall.randf() * (1.0 - erster)
		var ausgewogen := Front.new(werte)
		ausgewogen.abschnitte[0].mischung = _mischung(erster, zweiter, 1.0 - erster - zweiter)
		ausgewogen.schlacht(85.0, 85.0, 1.0, zufall)
		if ausgewogen.abschnitte[0].ursachen["konter"] != 0.0:
			mit_konter += 1
	pruefe(mit_konter == 0, "Gleich starke Trupps aller drei Arten zählen gegen jede Mischung keinen Konter (%d von 2000 Mischungen)" % mit_konter)
	var verlust: Dictionary[String, float] = {}
	var mehrverlust: Dictionary[String, float] = {}
	for art: String in SimWerte.KERNARTEN:
		var feld: Front = _front_mit(werte, art, brecher)
		var wuerfel := RandomNumberGenerator.new()
		wuerfel.seed = 3
		feld.schlacht(85.0, 85.0, 1.0, wuerfel)
		verlust[art] = 100.0 - feld.abschnitte[0].zustand
		mehrverlust[art] = feld.abschnitte[0].ursachen["konter"]
	pruefe(verlust["bogenschuetzen"] < verlust["soldaten"] and verlust["soldaten"] < verlust["reiter"],
			"Gegen vor allem Brecher verliert die Linie mit Bogenschützen weniger als mit Soldaten und mit Reitern am meisten "
			+ "(%.2f, %.2f, %.2f)" % [verlust["bogenschuetzen"], verlust["soldaten"], verlust["reiter"]])
	pruefe(mehrverlust["reiter"] > mehrverlust["soldaten"] and mehrverlust["soldaten"] > 0.0 and mehrverlust["bogenschuetzen"] == 0.0
			and is_equal_approx(mehrverlust["reiter"], verlust["reiter"] - front.verlust(85.0, 100.0)),
			"Die Ursache Konter zählt nur den Mehrverlust gegenüber ausgewogener Mischung, ein Vorteil zählt nicht")
	# Verschleiß: Brecher schlagen Reiter und unterliegen Bogenschützen.
	var gemischt := Front.new(werte)
	gemischt.abschnitte[0].mischung = brecher
	gemischt.schlacht(85.0, 85.0, 1.0, zufall)
	var soldaten: Trupp = gemischt.trupps[0]
	var schuetzen: Trupp = gemischt.trupps[1]
	var reiter: Trupp = gemischt.trupps[2]
	pruefe(soldaten.art == "soldaten" and schuetzen.art == "bogenschuetzen" and reiter.art == "reiter"
			and reiter.staerke < soldaten.staerke and soldaten.staerke < schuetzen.staerke and schuetzen.staerke < 100.0 / 9,
			"Am selben Tag verschleißen Reiter gegen vor allem Brecher stärker als Soldaten, Bogenschützen am wenigsten")
	var kirche: Front.Abschnitt = gemischt.abschnitte[1]
	kirche.mischung = brecher
	gemischt.mauern[kirche.ort].stufe = 3
	gemischt.mauern[kirche.ort].zustand = 60.0
	kirche.held_heute = 40.0
	pruefe(gemischt.verteidigung(kirche) == kirche.truppen_kirche + 70.0, "Kirche, Befestigung und Held zählen gegen jede Mischung einfach")
	var ohne := _kernwerte()
	ohne.schalte_ab("konter")
	var flach: Front = _front_mit(ohne, "reiter", brecher)
	var linie: Front.Abschnitt = flach.abschnitte[0]
	var staerke: float = flach.verteidigung(linie)
	flach.schlacht(85.0, 85.0, 1.0, zufall)
	pruefe(staerke == 100.0 and is_equal_approx(100.0 - linie.zustand, flach.verlust(85.0, 100.0)) and linie.ursachen["konter"] == 0.0
			and Front.leitrolle(linie.mischung) == "fussvolk" and flach.trupps[0].staerke == flach.trupps[4].staerke,
			"Ohne Konter zählt jede Rolle einfach, die Mischung der Dämonen bleibt")


## Die Mischung der Dämonen je Abschnitt und Schub: Anteil der Leitrolle, Neigung des
## Fürsten, eigener Zufall. Ungültige Mischungen meldet die Welt.
func _teste_mischung() -> void:
	var werte := _kernwerte()
	var summe: float = 0.0
	var proben: int = 0
	var gueltig: bool = true
	var zufall_unberuehrt: bool = true
	var schuebe: Dictionary[String, int] = {"aggressiv": 0, "listig": 0, "geduldig": 0}
	var brecher: Dictionary[String, int] = schuebe.duplicate()
	var hexer: Dictionary[String, int] = schuebe.duplicate()
	for seed_wert in range(1, 1001):
		var welt := Welt.new(werte, seed_wert, "mittel", Welt.OHNE_BOT, 0)
		var zustand: int = welt.rng.state
		for schub in 5:
			welt.tag = schub * werte.schub_intervall
			welt.fuerst.mische(welt)
			for abschnitt in welt.front.abschnitte:
				var leit: String = Front.leitrolle(abschnitt.mischung)
				gueltig = gueltig and welt.front.pruefe_mischung(abschnitt.mischung).is_empty() and abschnitt.mischung[leit] > 0.4999
				summe += abschnitt.mischung[leit]
				proben += 1
				schuebe[welt.fuerst.persoenlichkeit] += 1
				brecher[welt.fuerst.persoenlichkeit] += 1 if leit == "fussvolk" else 0
				hexer[welt.fuerst.persoenlichkeit] += 1 if leit == "fernkampf" else 0
		zufall_unberuehrt = zufall_unberuehrt and welt.rng.state == zustand
	var aggressiv: float = float(brecher["aggressiv"]) / schuebe["aggressiv"]
	var geduldig: float = float(hexer["geduldig"]) / schuebe["geduldig"]
	var listig: float = float(brecher["listig"]) / schuebe["listig"]
	pruefe(gueltig and absf(summe / proben - 0.6) < 0.005,
			"Über 1.000 Welten hat die Leitrolle im Mittel 60 %% Anteil und ist stets die größte Rolle (%.4f)" % (summe / proben))
	pruefe(absf(aggressiv - 2.0 / 3.0) < 0.03 and absf(geduldig - 2.0 / 3.0) < 0.03 and absf(listig - 1.0 / 3.0) < 0.03,
			"Der aggressive Fürst wählt in etwa zwei Dritteln der Schübe Brecher, der geduldige ebenso oft Hexer, "
			+ "der listige ohne Neigung gleichverteilt (%.3f, %.3f, %.3f)" % [aggressiv, geduldig, listig])
	pruefe(zufall_unberuehrt, "Das Mischen lässt die Zufallsfolge der Welt unberührt")
	var erste := Welt.new(werte, 7, "mittel", Welt.OHNE_BOT, 0)
	var zweite := Welt.new(werte, 7, "mittel", "gemischt", 0)
	var start: Dictionary = erste.front.abschnitte[0].mischung.duplicate()
	var gleich: bool = start == zweite.front.abschnitte[0].mischung
	for i in werte.schub_intervall:
		gleich = gleich and erste.front.abschnitte[0].mischung == start
		erste.beende_tag()
	zweite.tag = werte.schub_intervall
	zweite.fuerst.mische(zweite)
	pruefe(gleich and erste.schub() == 1 and erste.front.abschnitte[0].mischung != start
			and erste.front.abschnitte[0].mischung == zweite.front.abschnitte[0].mischung
			and erste.front.abschnitte[0].mischung != erste.front.abschnitte[1].mischung,
			"Die Mischung gilt je Abschnitt bis zum nächsten Schub und folgt allein aus Seed, Schub und Abschnitt")
	var faelle: Dictionary[String, Array] = {
		"unbekannte Rolle": [{"fussvolk": 0.5, "schnelle": 0.3, "flieger": 0.2}, "unbekannte Rolle flieger"],
		"zusätzliche Rolle": [{"fussvolk": 0.5, "schnelle": 0.3, "fernkampf": 0.2, "flieger": 0.0}, "unbekannte Rolle flieger"],
		"fehlende Rolle": [{"fussvolk": 0.5, "schnelle": 0.5}, "fernkampf fehlt"],
		"nicht endlicher Anteil": [{"fussvolk": NAN, "schnelle": 0.3, "fernkampf": 0.2}, "keine endliche Zahl"],
		"unendlicher Anteil": [{"fussvolk": 0.5, "schnelle": INF, "fernkampf": 0.2}, "keine endliche Zahl"],
		"negativer Anteil": [{"fussvolk": -0.1, "schnelle": 0.6, "fernkampf": 0.5}, "nicht zwischen 0 und 1"],
		"Anteil über 1": [{"fussvolk": 1.2, "schnelle": 0.0, "fernkampf": 0.0}, "nicht zwischen 0 und 1"],
		"Summe unter 1": [{"fussvolk": 0.5, "schnelle": 0.2, "fernkampf": 0.2}, "zusammen 0.9 statt 1"],
		"Summe über 1": [{"fussvolk": 0.5, "schnelle": 0.3, "fernkampf": 0.3}, "zusammen 1.1 statt 1"],
	}
	for fall: String in faelle:
		var anteile: Dictionary = faelle[fall][0]
		var meldung: String = erste.setze_mischung(1, anteile)
		pruefe(_abgelehnt(erste, erste.setze_mischung.bind(1, anteile)) and meldung.contains(faelle[fall][1]),
				"Die Welt meldet eine Mischung mit %s und behält die bisherige (%s)" % [fall, meldung])
	# 0,1 + 0,2 + 0,7 ergibt als Kommazahl nicht genau 1.
	pruefe(erste.setze_mischung(1, {"fussvolk": 0.1, "schnelle": 0.2, "fernkampf": 0.7}).is_empty()
			and erste.front.abschnitte[1].mischung == _mischung(0.1, 0.2, 0.7) and not erste.setze_mischung(3, start).is_empty(),
			"Eine Summe von 1 gilt im Rahmen der Rechengenauigkeit, ein unbekannter Abschnitt nicht")
	# Werte an setze() vorbei: Der Fürst meldet je Abschnitt die ungültige Mischung.
	var bild: Array = _abdruck(erste)
	erste.werte.leitrolle_anteil = 1.5
	var fehler := Schreibfehler.new()
	OS.add_logger(fehler)
	erste.fuerst.mische(erste)
	OS.remove_logger(fehler)
	erste.werte.leitrolle_anteil = 0.6
	pruefe(fehler.texte.size() == 3 and "nicht zwischen 0 und 1" in fehler.texte[0] and _abdruck(erste) == bild,
			"Eine ungültige Mischung des Fürsten wird je Abschnitt gemeldet, die bisherige bleibt")
	var einstellbar := _kernwerte()
	pruefe(einstellbar.setze("leitrolle_anteil=0.7,leitrolle_streuung=0.05,fuerst_neigung=1/0/0.25").is_empty()
			and einstellbar.leitrolle_anteil == 0.7 and einstellbar.fuerst_neigung == [1.0, 0.0, 0.25],
			"Anteil der Leitrolle und Neigungen des Fürsten sind über --setze erreichbar")
	for falsch: String in ["leitrolle_anteil=0.45", "leitrolle_anteil=0.96", "leitrolle_streuung=-0.1", "leitrolle_streuung=0.31",
			"fuerst_neigung=1.5/0/0", "fuerst_neigung=0.5/-0.1/0.5", "fuerst_neigung=0.5/0.5", "konter_stark=0", "konter_schwach=-1",
			"reiter_tempo=0", "reiter_tempo=-2", "reiter_erz=-1"]:
		pruefe(not einstellbar.setze(falsch).is_empty() and einstellbar.leitrolle_anteil == 0.7 and einstellbar.reiter_tempo == 2.0,
				"Ungültiger Wert für Konter oder Mischung wird abgelehnt: " + falsch)
	var immer := _kernwerte()
	immer.setze("fuerst_neigung=1/1/1,leitrolle_streuung=0")
	var treu: bool = true
	for seed_wert in range(1, 41):
		var welt := Welt.new(immer, seed_wert, "mittel", Welt.OHNE_BOT, 0)
		if welt.fuerst.persoenlichkeit == "listig":
			continue
		var erwartet: String = Fuerst.NEIGUNGEN[welt.fuerst.persoenlichkeit]
		for abschnitt in welt.front.abschnitte:
			treu = treu and Front.leitrolle(abschnitt.mischung) == erwartet and is_equal_approx(abschnitt.mischung[erwartet], 0.6)
	pruefe(treu, "Mit Neigung 1 und ohne Streuung führen der aggressive und der geduldige Fürst stets ihre Rolle mit 60 %")


## Der listige Fürst kontert die stärkste Rolle der Menschen, wie er sie aus seinem
## zwei Tage alten Lagebild kennt.
func _teste_listiger_fuerst() -> void:
	var werte := _kernwerte()
	werte.verschleiss_truppen = 0.0
	werte.setze("fuerst_neigung=0.5/1/0.5")
	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	welt.fuerst = Fuerst.new(welt.rng, werte, "listig")
	var bild: PackedFloat32Array = welt.lagebild_vor(0)
	pruefe(bild.size() == werte.abschnitte * Welt.LAGEBILD_WERTE and Welt.LAGEBILD_WERTE == Welt.LAGEBILD_ROLLEN + SimWerte.ROLLEN.size()
			and is_equal_approx(bild[2], 100.0 / 3.0) and bild[2] == bild[3] and bild[3] == bild[4] and bild[Welt.LAGEBILD_WERTE + 2] == 0.0,
			"Das Lagebild nennt je Abschnitt die Stärke der eigenen Rollen")
	pruefe(welt.fuerst.neigung(welt, 0).is_empty() and welt.fuerst.neigung(welt, 1).is_empty(),
			"Bei Gleichstand und ohne eigene Trupps hat der listige Fürst keine Neigung")
	welt.front.stelle_auf("A1L1", 12.0, "bogenschuetzen")
	var ohne_wirkung: bool = welt.fuerst.neigung(welt, 0).is_empty()
	for i in 2:
		welt.beende_tag()
		ohne_wirkung = ohne_wirkung and welt.fuerst.neigung(welt, 0).is_empty()
	welt.beende_tag()
	pruefe(ohne_wirkung and welt.fuerst.neigung(welt, 0) == "schnelle",
			"Ein Rollenwechsel ändert die Neigung des listigen Fürsten frühestens nach zwei Tagen, dann kontert er Bogenschützen mit Imps")
	welt.fuerst.mische(welt)
	pruefe(Front.leitrolle(welt.front.abschnitte[0].mischung) == "schnelle",
			"Folgt der listige Fürst seiner Neigung, führt er vor diesem Abschnitt Imps")
	for fall: Array in [["soldaten", "fernkampf"], ["reiter", "fussvolk"]]:
		var andere := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
		andere.fuerst = Fuerst.new(andere.rng, werte, "listig")
		andere.front.stelle_auf("A1L1", 12.0, fall[0])
		for i in 3:
			andere.beende_tag()
		pruefe(andere.fuerst.neigung(andere, 0) == fall[1], "Gegen vor allem %s neigt der listige Fürst zu %s" % fall)


## Die gemeinsame Sicht: Leitrolle und auf zehn gerundetes Heer, Portale bleiben verborgen.
## Prognose und Frontbefehle des Bots rechnen nur damit.
func _teste_sicht() -> void:
	var werte := _kernwerte()
	var sichten: Array[Array] = []
	var prognosen: Array[Array] = []
	var genaue: Array[float] = []
	var lagen: Array[Array] = []
	for fall: Array in [[76.0, 0, _mischung(0.55, 0.3, 0.15)], [84.0, 2, _mischung(0.68, 0.12, 0.2)]]:
		var welt := Welt.new(werte, 1, "mittel", "gemischt", 0)
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
		abschnitt.aufmarsch = fall[0]
		abschnitt.portale = fall[1]
		welt.setze_mischung(0, fall[2])
		var bild: Front.Sicht = welt.front.sicht(abschnitt)
		sichten.append([bild.leitrolle, bild.heer, bild.portale, bild.anteile])
		prognosen.append([welt.front.tage_bis_fall(abschnitt, 85.0, 1.0), welt.front.tage_bis_fall_bei_sturm(abschnitt, 85.0, 1.0)])
		genaue.append(welt.front.tage_bis_fall(abschnitt, 85.0, 1.0, true))
		welt.spieler._lage_erfassen(welt, false)
		lagen.append([welt.spieler._prognose.duplicate(), welt.spieler.zuweisung(welt).nummer])
	pruefe(sichten[0] == ["fussvolk", 80.0, 0, _mischung(0.6, 0.2, 0.2)] and sichten[0] == sichten[1],
			"Die Sicht nennt Leitrolle und das auf zehn gerundete Heer, schätzt die Anteile und verbirgt Portale: %s" % [sichten[0]])
	pruefe(prognosen[0] == prognosen[1] and prognosen[0][1] < prognosen[0][0] and lagen[0] == lagen[1],
			"Gleiche Sicht ergibt dieselbe Prognose und dieselbe Lage des Bots, auch bei anderer Portalzahl und genauer Mischung")
	pruefe(genaue[1] < genaue[0] and genaue[1] < prognosen[1][0], "Genau gerechnet verkürzen zwei verborgene Portale die Haltedauer")
	var front := Front.new(werte)
	var linie: Front.Abschnitt = front.abschnitte[0]
	linie.aufmarsch = 16.0
	pruefe(front.sicht(linie).heer == 20.0 and front.tage_bis_fall_bei_sturm(linie, 85.0, 1.0) < front.tage_bis_fall(linie, 85.0, 1.0)
			and front.tage_bis_fall_bei_sturm(linie, 85.0, 1.0, true) == front.tage_bis_fall(linie, 85.0, 1.0, true),
			"Die Sturmgefahr folgt dem sichtbaren Heer: 16 erscheint als 20 und erreicht das Sturm-Minimum")
	var ohne := _kernwerte()
	ohne.schalte_ab("sicht")
	var offen := Front.new(ohne)
	linie = offen.abschnitte[0]
	linie.aufmarsch = 76.0
	linie.portale = 2
	linie.mischung = _mischung(0.2, 0.7, 0.1)
	var genau: Front.Sicht = offen.sicht(linie)
	pruefe(genau.heer == 76.0 and genau.portale == 2 and genau.anteile == linie.mischung and genau.leitrolle == "schnelle"
			and offen.tage_bis_fall(linie, 85.0, 1.0) == offen.tage_bis_fall(linie, 85.0, 1.0, true),
			"Ohne die Regel der Sicht gelten Heer, Portale und Mischung genau")


func _arten_in_arbeit(welt: Welt) -> Array[String]:
	var arten: Array[String] = []
	for auftrag in welt.laufende_produktion():
		arten.append(auftrag["art"])
	return arten


## Produktion je Art: reihum oder gewählt, bezahlt beim Start, mit Sammelpunkt.
func _teste_produktion() -> void:
	var werte := SimWerte.new()
	werte.schalte_ab("siedlungen") # T58 einschließlich Basis und Zuweisung.
	var kosten: float = werte.einheit_kosten
	var welt := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	# Mit der Basis als Sammelpunkt bleiben die fertigen Trupps dort.
	welt.waehle_produktion("", SimWerte.BASIS)
	welt.versorgung = kosten * 3.0
	welt.beende_tag()
	var einnahme: float = welt.versorgung
	pruefe(_arten_in_arbeit(welt) == ["soldaten", "bogenschuetzen", "soldaten"] and welt.erz == 0.0 and einnahme < kosten
			and welt.produktion_meldung().is_empty(),
			"Ohne Erz läuft die Produktion reihum mit den bezahlbaren Arten weiter und überspringt Reiter")
	welt.erz = 12.0
	welt.versorgung = kosten * 3.0
	welt.beende_tag()
	pruefe(_arten_in_arbeit(welt) == ["soldaten", "bogenschuetzen", "soldaten", "bogenschuetzen", "reiter", "soldaten"]
			and is_equal_approx(welt.erz, 12.0 - werte.reiter_erz) and is_equal_approx(welt.versorgung, einnahme),
			"Mit Erz gehören Reiter zur Folge, ihr Start kostet einmal Versorgung und einmal 5 Erz")
	welt.beende_tag()
	var fertig: Array[Trupp] = welt.trupps_in(SimWerte.BASIS)
	pruefe(fertig.size() == 3 and fertig[0].art == "soldaten" and fertig[1].art == "bogenschuetzen" and fertig[2].art == "soldaten"
			and fertig[0].staerke == werte.einheit_staerke and _arten_in_arbeit(welt) == ["bogenschuetzen", "reiter", "soldaten"],
			"Nach drei Produktionstagen stehen die Trupps mit ihrer Art in der Basis")
	welt.beende_tag()
	var reiter: Trupp = welt.trupps_in(SimWerte.BASIS)[4]
	pruefe(reiter.art == "reiter" and reiter.tempo == 2.0 and is_equal_approx(welt.erz, 12.0 - werte.reiter_erz),
			"Der fertige Trupp Reiter hat Tempo 2, bezahlt ist er seit dem Start")
	# Wahl: Ungültiges ändert nichts, Gültiges gilt ab dem nächsten Start.
	var wahl := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	wahl.versorgung = kosten
	wahl.beende_tag()
	wahl._linien_fallen([wahl.front.abschnitte[2]])
	for fall: Array in [["drachen", "", "Unbekannte Art"], ["reiter", "", "Erz"], ["soldaten", "Portal1", "Sammelpunkt"],
			["soldaten", "Aufmarsch1", "Sammelpunkt"], ["soldaten", "Nirgendwo", "Sammelpunkt"], ["soldaten", "A3L1", "Sammelpunkt"]]:
		var meldung: String = wahl.waehle_produktion(fall[0], fall[1])
		pruefe(_abgelehnt(wahl, wahl.waehle_produktion.bind(fall[0], fall[1])) and meldung.contains(fall[2]),
				"Die Wahl %s mit Sammelpunkt „%s“ lässt laufende Produktion, letzte Wahl und Vorräte unverändert (%s)"
				% [fall[0], fall[1], meldung])
	pruefe(wahl.waehle_produktion("bogenschuetzen", "A1L1").is_empty() and wahl.laufende_produktion()[0]["art"] == "soldaten"
			and wahl.laufende_produktion()[0]["sammelpunkt"] == "" and wahl.naechste_art() == "bogenschuetzen",
			"Eine gültige Wahl gilt für den nächsten Start, die laufende Produktion behält Art und Sammelpunkt")
	wahl.versorgung = kosten
	wahl.beende_tag()
	wahl.erz = werte.reiter_erz
	pruefe(wahl.waehle_produktion("reiter", "A2L2").is_empty() and _arten_in_arbeit(wahl) == ["soldaten", "bogenschuetzen"]
			and wahl.laufende_produktion()[1]["sammelpunkt"] == "A1L1",
			"Eine neue Wahl ändert die schon laufenden Produktionen nicht")
	wahl.beende_tag()
	var ohne_ziel: Trupp = wahl.front.trupps[-1]
	pruefe(ohne_ziel.art == "soldaten" and ohne_ziel.ort == SimWerte.BASIS and ohne_ziel.zielort() == "A1L1",
			"Ohne Bot und ohne Sammelpunkt zieht der fertige Trupp zur aktiven eigenen Linie")
	wahl.versorgung = kosten
	wahl.beende_tag()
	var schuetzen: Trupp = wahl.front.trupps[-1]
	pruefe(schuetzen.art == "bogenschuetzen" and schuetzen.zielort() == "A1L1" and schuetzen.resttage(werte) == 3
			and _arten_in_arbeit(wahl) == ["reiter"] and is_zero_approx(wahl.erz),
			"Der fertige Trupp zieht von selbst zum Sammelpunkt seines Produktionsstarts, die gewählte Art wiederholt sich")
	wahl.beende_tag()
	wahl.beende_tag()
	var zweiter: Trupp = wahl.front.trupps[-1]
	var unterwegs: bool = zweiter.art == "reiter" and zweiter.zielort() == "A2L2" and zweiter.resttage(werte) == 1 \
			and schuetzen.resttage(werte) == 1
	wahl.beende_tag()
	pruefe(unterwegs and schuetzen.steht_in("A1L1") and zweiter.steht_in("A2L2"),
			"Bogenschützen brauchen von der Basis zur vorderen Linie drei Tage, Reiter zur hinteren einen")
	# Später fehlt das Erz: Die Wiederholung pausiert mit Meldung, die Versorgung bleibt liegen.
	var pause := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	pause.erz = 10.0
	pruefe(pause.produktion_meldung().is_empty() and pause.waehle_produktion("reiter").is_empty()
			and pause.baue_mauer("A1L1").is_empty(), "Reiter gewählt, dann das Erz verbaut")
	pause.versorgung = kosten
	pause.beende_tag()
	pruefe(pause.laufende_produktion().is_empty() and pause.versorgung > kosten and pause.naechste_art().is_empty()
			and pause.produktion_meldung().contains("pausiert") and pause.produktion_meldung().contains("5.0 Erz"),
			"Fehlt später das Erz, pausiert die Wiederholung mit Meldung: %s" % pause.produktion_meldung())
	pause.erz = werte.reiter_erz
	pause.beende_tag()
	pruefe(_arten_in_arbeit(pause) == ["reiter"] and is_zero_approx(pause.erz) and pause.versorgung < kosten,
			"Mit neuem Erz startet die gewählte Produktion wieder")
	pruefe(pause.waehle_produktion("").is_empty() and pause.produktion_meldung().is_empty() and pause.naechste_art() == "soldaten",
			"Ohne gewählte Art gilt wieder die Folge reihum")
	# Fällt der Sammelpunkt während des Baus, wartet der fertige Trupp in der Basis.
	var fall_ziel := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	fall_ziel.waehle_produktion("soldaten", "A3L1")
	fall_ziel.versorgung = kosten
	fall_ziel.beende_tag()
	fall_ziel._linien_fallen([fall_ziel.front.abschnitte[2]])
	fall_ziel.beende_tag()
	fall_ziel.beende_tag()
	var wartend: Array[Trupp] = fall_ziel.trupps_in(SimWerte.BASIS)
	pruefe(wartend.size() == 1 and wartend[0].art == "soldaten" and not wartend[0].unterwegs() and fall_ziel.laufende_produktion().is_empty(),
			"Fällt der Sammelpunkt während des Baus, wartet der fertige Trupp in der Basis")
	# Ist der gewählte Sammelpunkt bei einem wiederholten Start schon gefallen, läuft die
	# Produktion weiter, der Trupp wartet in der Basis und die Meldung nennt den Verlust.
	var verloren := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	pruefe(verloren.waehle_produktion("soldaten", "A3L1").is_empty() and verloren.produktion_meldung().is_empty(),
			"Mit gehaltenem Sammelpunkt meldet die Produktion nichts")
	verloren._linien_fallen([verloren.front.abschnitte[2]])
	var meldung: String = verloren.produktion_meldung()
	verloren.versorgung = kosten
	var erz_vorher: float = verloren.erz
	verloren.beende_tag()
	var bezahlt: bool = _arten_in_arbeit(verloren) == ["soldaten"] and verloren.versorgung < kosten and verloren.erz == erz_vorher
	for i in werte.produktion_tage - 1:
		verloren.beende_tag()
	var in_basis: Array[Trupp] = verloren.trupps_in(SimWerte.BASIS)
	pruefe(meldung.contains("Sammelpunkt A3L1 ist verloren") and verloren.produktion_meldung() == meldung and bezahlt
			and in_basis.size() == 1 and in_basis[0].art == "soldaten" and not in_basis[0].unterwegs()
			and verloren.laufende_produktion().is_empty(),
			"Ist der Sammelpunkt gefallen, startet die Produktion zum Preis eines Trupps, er wartet in der Basis, die Meldung bleibt (%s)" % meldung)
	pruefe(verloren.waehle_produktion("soldaten", "A1L1").is_empty() and verloren.produktion_meldung().is_empty(),
			"Mit neuem Sammelpunkt verschwindet die Meldung")
	# Zu teure Art und verlorener Sammelpunkt zugleich: Geprüft wird nur, was sich ändert.
	var klemme := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	klemme.erz = werte.reiter_erz
	var gewaehlt: bool = klemme.waehle_produktion("reiter", "A3L1").is_empty()
	klemme.erz = 0.0
	klemme._linien_fallen([klemme.front.abschnitte[2]])
	var stand: Array = [klemme.produktion_art, klemme.produktion_sammelpunkt]
	var andere_art: String = klemme.waehle_produktion("bogenschuetzen", "A3L1")
	var ruecksetzen: String = klemme.waehle_produktion("reiter", "A3L1")
	pruefe(gewaehlt and andere_art.is_empty() and klemme.produktion_art == "bogenschuetzen" and klemme.produktion_sammelpunkt == "A3L1"
			and ruecksetzen.contains("Erz") and klemme.produktion_art == "bogenschuetzen" and stand == ["reiter", "A3L1"],
			"Bei verlorenem Sammelpunkt lässt sich die Art wechseln, Reiter ohne Erz bleiben als neue Wahl abgelehnt")
	var klemme_ziel := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	klemme_ziel.erz = werte.reiter_erz
	klemme_ziel.waehle_produktion("reiter", "A3L1")
	klemme_ziel.erz = 0.0
	klemme_ziel._linien_fallen([klemme_ziel.front.abschnitte[2]])
	var neues_ziel: String = klemme_ziel.waehle_produktion("reiter", "A1L1")
	var anderes_verloren: String = klemme_ziel.waehle_produktion("reiter", "A3L2")
	klemme_ziel._linien_fallen([klemme_ziel.front.abschnitte[1]])
	var neu_verloren: String = klemme_ziel.waehle_produktion("reiter", "A2L1")
	pruefe(neues_ziel.is_empty() and klemme_ziel.produktion_art == "reiter" and anderes_verloren.is_empty()
			and neu_verloren.contains("Sammelpunkt A2L1") and klemme_ziel.produktion_sammelpunkt == "A3L2",
			"Mit zu teurer Art lässt sich der Sammelpunkt wechseln, ein neuer verlorener Sammelpunkt bleibt abgelehnt")


func _teste_siedlungen() -> void:
	var werte := SimWerte.new()
	var pause := Welt.new(werte, 4, "mittel", Welt.OHNE_BOT, 0)
	pause.erz = werte.reiter_erz
	pause.waehle_produktion("reiter")
	pause.erz = 0.0
	pruefe(pause.waehle_produktion("reiter", "", "Gestüt").is_empty() and pause.produktion_herkunft == "Gestüt"
			and pause.naechste_art().is_empty() and _abgelehnt(pause, pause.waehle_produktion.bind("reiter", "", "Stadt"))
			and pause.waehle_produktion("reiter").is_empty() and pause.produktion_herkunft.is_empty()
			and pause.naechste_art().is_empty(), "Ohne Erz bleibt der Wechsel zwischen Gestüt und Automatik möglich, der Start gesperrt")
	var welt := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	var eigene: Front.Abschnitt = welt.front.abschnitte[0]
	welt.erz = 20.0
	for ort in SimWerte.SIEDLUNGEN:
		var linie: String = SimWerte.SIEDLUNGEN[ort]
		var weg: Array[String] = welt.front.weg(ort, linie)
		pruefe((weg.is_empty() if ort in SimWerte.KIRCHENSIEDLUNGEN else weg == [linie]) and werte.nachbarn[ort][linie] == 1,
				"%s liegt einen Tag hinter %s" % [ort, linie])
	welt.beende_tag()
	pruefe(welt.versorgung == 12.0 and welt.ertrag("Dorf") == 4.0 and welt.ertrag("Stadt") == 8.0
			and welt.ertrag("Gestüt") == 0.0, "Nur Dorf und Stadt liefern Versorgung")
	welt.rueckhalt = 0.0
	pruefe(is_equal_approx(welt.ertrag("Stadt"), 8.0 * werte.versorgung_bei_misstrauen), "Misstrauen kürzt den Ertrag")
	welt.rueckhalt = 100.0
	pruefe(_abgelehnt(welt, welt.waehle_produktion.bind("reiter", "", "Stadt"))
			and _abgelehnt(welt, welt.waehle_produktion.bind("soldaten", "", "Gestüt"))
			and _abgelehnt(welt, welt.waehle_produktion.bind("soldaten", "", "Fremd")),
			"Unpassende oder unbekannte Herkunft wird ohne Änderung abgelehnt")
	pruefe(welt.waehle_produktion("bogenschuetzen", "A2L2").is_empty() and welt.herkunft_fuer("bogenschuetzen") == "Stadt"
			and welt.waehle_produktion("soldaten").is_empty() and welt.herkunft_fuer("soldaten") == "Dorf",
			"Der kürzeste Weg zählt, ohne Ziel der Weg zur aktiven Linie")
	welt.versorgung = werte.einheit_kosten
	welt.waehle_produktion("soldaten", "A3L1", "Dorf")
	welt.beende_tag()
	welt._linien_fallen([welt.front.abschnitte[2]])
	welt.beende_tag()
	welt.beende_tag()
	pruefe(welt.trupps_in("Dorf").size() == 1 and welt.versorgung == 36.0,
			"Bei Zielverlust wartet der Trupp im Dorf, der Fall der Kirchenlinie kostet keine Versorgung")
	var wartend: Trupp = welt.front.trupps[-1]
	welt.beende_tag()
	pruefe(welt.laufende_produktion()[0]["herkunft"] == "Dorf" and welt.versorgung == 8.0, "Wiederholung bezahlt")
	welt._linien_fallen([eigene])
	pruefe(wartend.steht_in("A1L2") and wartend.staerke == werte.einheit_staerke * (1.0 - werte.rueckzug_verlust)
			and welt.versorgung == 8.0 and welt.laufende_produktion().is_empty() and welt.produktion_meldung().contains("Dorf"),
			"Rückzug des wartenden Trupps und Abbruch ohne Erstattung")
	welt.versorgung = werte.einheit_kosten
	welt.beende_tag()
	pruefe(welt.versorgung == werte.einheit_kosten + 8.0 and welt.laufende_produktion().is_empty()
			and welt.naechste_art().is_empty() and welt.produktion_meldung().contains("pausiert"),
			"Nur Stadtertrag, kein erneutes Bezahlen oder Verlegen bei verlorener fester Wahl")
	pruefe(welt.waehle_produktion("bogenschuetzen", "A1L2", "Dorf").is_empty() and welt.produktion_herkunft == "Dorf"
			and welt.produktion_art == "bogenschuetzen" and welt.produktion_sammelpunkt == "A1L2" and welt.naechste_art().is_empty()
			and welt.produktion_meldung().contains("Die Produktion pausiert. Dorf ist verloren."),
			"Die verlorene feste Herkunft blockiert Sammelpunkt und Art nicht und bleibt als Pause stehen")
	var pfad: String = _spielstand_pfad("siedlungen")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.produktion_herkunft == "Dorf" and geladen.produktion_meldung() == welt.produktion_meldung(),
			"Verlorene feste Wahl und Abbruch bleiben beim Laden erhalten")
	welt.waehle_produktion("soldaten")
	pruefe(welt.herkunft_fuer("soldaten") == "Stadt" and _abgelehnt(welt, welt.waehle_produktion.bind("soldaten", "", "Dorf"))
			and welt.waehle_produktion("reiter").is_empty(),
			"Automatische Herkunft wechselt zur Stadt, das verlorene Dorf ist nicht neu wählbar, Reiter bleiben möglich")
	for i in werte.produktion_tage:
		welt.beende_tag()
	var gestuet: Trupp = welt.front.trupps[-1]
	pruefe(gestuet.art == "reiter" and gestuet.ort == "Gestüt" and gestuet.zielort() == "A1L2",
			"Reiter entstehen auch nach dem Fall des Dorfes im Gestüt und ziehen zur aktiven eigenen Linie")
	welt.versorgung = werte.einheit_kosten
	welt.beende_tag()
	werte.profile["mittel"].endkampf = 1.0
	welt._linien_fallen([eigene])
	pruefe(eigene.wiederhergestellt and welt.trupps_in("Gestüt").is_empty() and welt.laufende_produktion().is_empty()
			and welt.versorgung == 8.0 and welt.erz == 20.0 - 2.0 * werte.reiter_erz,
			"Gewonnener Endkampf rettet die Linie, die Reiterproduktion verfällt ohne Erstattung")
	geladen = _gesichert_und_geladen(welt, pfad)
	_entferne(pfad)
	pruefe(geladen != null and not geladen.front.gehalten("Stadt") and not geladen.front.gehalten("Gestüt")
			and _abgelehnt(geladen, geladen.waehle_produktion.bind("reiter", "", "Gestüt"))
			and _abgelehnt(geladen, geladen.waehle_produktion.bind("reiter")), "Auch nach Laden keine Reiter ohne Gestüt")
	if geladen != null:
		geladen.versorgung = werte.einheit_kosten
		geladen.beende_tag()
		pruefe(geladen.versorgung == werte.einheit_kosten and geladen.laufende_produktion().is_empty(),
				"Kein Ertrag und kein Produktionsstart trotz Vorrat")
	var ohne_auftrag: Welt = _kirchenwelt(false)
	ohne_auftrag.werte.profile["mittel"].endkampf = 1.0
	ohne_auftrag.front.abschnitte[0].zustand = 0.01
	ohne_auftrag.beende_tag()
	ohne_auftrag.waehle_produktion("soldaten", "", "Kirchendorf")
	ohne_auftrag.tag = 2
	ohne_auftrag._linien_fallen([ohne_auftrag.front.abschnitte[0], ohne_auftrag.front.abschnitte[1]])
	pruefe(ohne_auftrag.abbrueche.is_empty() and ohne_auftrag.produktion_meldung().contains("Keine Produktion möglich")
			and ohne_auftrag.produktion_meldung().contains("Kirchendorf ist verloren."),
			"Auch ohne Abbruch nennt die Meldung den Verlust der letzten fest gewählten Herkunft")
	# Beide Aufträge laufen schon, wenn die Stadt fällt. Die feste Wahl bleibt auf dem Gestüt.
	var krieg: Welt = _kirchenwelt(false)
	krieg.werte.profile["mittel"].endkampf = 1.0
	krieg.front.abschnitte[0].zustand = 0.01
	krieg.beende_tag()
	krieg.versorgung = werte.einheit_kosten
	krieg.waehle_produktion("soldaten", "A2L1", "Kirchendorf")
	krieg.beende_tag()
	krieg.erz = 10.0
	krieg.versorgung = werte.einheit_kosten
	krieg.waehle_produktion("reiter", "A1L2", "Gestüt")
	krieg.beende_tag()
	krieg._linien_fallen([krieg.front.abschnitte[0]])
	geladen = _gesichert_und_geladen(krieg, pfad)
	_entferne(pfad)
	pruefe(geladen != null and geladen.front.abschnitte[0].wiederhergestellt and geladen.ertrag("Stadt") == 0.0
			and geladen.ertrag("Dorf") == 0.0 and geladen.ertrag("Kirchendorf") > 0.0
			and geladen.erz == 5.0 and geladen.erz_reiter == 5.0 and geladen.versorgung == krieg.versorgung
			and _arten_in_arbeit(geladen) == ["soldaten"] and geladen.produktion_meldung().contains("abgebrochen, weil Gestüt")
			and geladen.naechste_art().is_empty(), "Endkampf und Laden erhalten nur den Auftrag im Kirchendorf")
	if geladen != null:
		geladen.versorgung = 3.0 * werte.einheit_kosten
		geladen.waehle_produktion("", "A2L1")
		geladen.beende_tag()
		pruefe(geladen.front.trupps[-1].ort == "Kirchendorf" and _arten_in_arbeit(geladen) == ["soldaten", "bogenschuetzen", "soldaten"]
				and geladen.erz == 5.0 and is_equal_approx(geladen.versorgung, geladen.ertrag("Kirchendorf"))
				and _abgelehnt(geladen, geladen.waehle_produktion.bind("reiter")),
				"Reihum startet nach dem Endkampf nur verfügbare Arten im Kirchendorf, der alte Auftrag wird fertig (%s, %s)" % [
						geladen.laufende_produktion(), geladen.versorgung])


## Ohne Schübe durch Stürme oder Kirchenverstärkung entsprechen 20 eigene von 120 genau einem Punkt.
func _kirchenwelt(magie: bool = true) -> Welt:
	var werte := SimWerte.new()
	werte.magie = magie
	werte.konter = false
	werte.aufmarsch_je_tag = 0.0
	werte.kirche_schritt = 0.0
	werte.verschleiss_truppen = 0.0
	werte.durchbruch_chance = 0.0
	var welt := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	for abschnitt in welt.front.abschnitte:
		abschnitt.bevoelkerung = 0.0
	welt.front.abschnitte[1].gesinnung = 49.0
	welt.front.stelle_auf("A2L1", 20.0, SimWerte.SOLDATEN)
	return welt


func _meldung(welt: Welt, art: String, ort: String) -> Dictionary:
	for eintrag in welt.bericht:
		if eintrag["art"] == art and eintrag["ort"] == ort:
			return eintrag
	return {}


func _teste_gesinnung() -> void:
	var welt: Welt = _kirchenwelt()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
	pruefe(welt.front.abschnitte[0].gesinnung == 100.0 and welt.front.abschnitte[2].gesinnung < 50.0
			and welt.ertrag("Dorf") + welt.ertrag("Stadt") == 12.0 and welt.ertrag("Kirchendorf") == 0.0
			and _abgelehnt(welt, welt.waehle_produktion.bind("soldaten", "", "Kirchendorf")), "Anfangs gehören nur die eigenen Orte dem Helden")
	welt.rueckhalt = 7.0
	welt.beende_tag()
	pruefe(abschnitt.gesinnung == 50.0 and welt.front.gehalten("Kirchendorf") and welt.front.gehalten("Kloster")
			and welt.trupps_in("A2L2").is_empty() and welt.rueckhalt == 0.0
			and _meldung(welt, "gewinn", "Kirchendorf").get("wert") == 5.0 and _meldung(welt, "gewinn", "Kloster").get("wert") == 2.0
			and is_equal_approx(welt.versorgung, 14.0 * 0.7), "Schutz vorn gewinnt beide Orte, der Restvorrat begrenzt nur die Kosten. Misstrauen gilt sofort")
	welt.rueckhalt = 50.0
	pruefe(welt.ertrag("Dorf") + welt.ertrag("Stadt") + welt.ertrag("Kirchendorf") == 14.0
			and welt.angebot("soldaten", "A2L1").herkunft == "Kirchendorf"
			and welt.angebot("bogenschuetzen", "A1L1").herkunft == "Dorf"
			and welt.angebot("soldaten", "Portal1").sperrgrund.contains("Sammelpunkt")
			and not welt.angebot("soldaten", "A2L1", "Kloster").sperrgrund.is_empty(),
			"Beide Dörfer bieten Soldaten und Bogenschützen an, der kürzeste Weg zum gültigen Sammelpunkt entscheidet")
	abschnitt.gesinnung = 100.0
	welt.versorgung = 0.0
	welt.beende_tag()
	pruefe(welt.versorgung == 16.0 and welt.ertrag("Kloster") == 0.0 and welt.rueckhalt == 50.0, "Beide Dörfer und die Stadt liefern zusammen 16")
	welt.rueckhalt = 0.0
	welt.versorgung = 0.0
	welt.beende_tag()
	pruefe(is_equal_approx(welt.versorgung, 11.2), "Misstrauen kürzt 16 auf 11,2")
	welt = _kirchenwelt()
	welt.werte.durchbruch_chance = 100.0
	welt.beende_tag()
	var bilanz: Dictionary = _meldung(welt, "gesinnung", "A2L1")
	pruefe(welt.front.abschnitte[1].gesinnung == 45.0 and welt.front.gewinntag["Kirchendorf"] == 0 and welt.rueckhalt == 50.0
			and bilanz.get("wert") == -4.0 and bilanz.get("schutz") == 1.0 and bilanz.get("abzug") == 5.0
			and _meldung(welt, "gesinnung", "A1L1").get("wert") == 0.0, "Einmalige Begrenzung nach Schutz und Durchbruch, kein vorzeitiger Gewinn")
	welt.werte.durchbruch_chance = 0.0
	welt.beende_tag()
	pruefe(welt.front.abschnitte[1].gesinnung == 46.0 and _meldung(welt, "gesinnung", "A2L1").is_empty(),
			"Ein offener Durchbruch senkt die Gesinnung kein zweites Mal")
	welt = _kirchenwelt()
	welt.front.abschnitte[1].zustand = 0.01
	welt.beende_tag()
	pruefe(welt.front.gewinntag["Kirchendorf"] == 0 and welt.front.gewinntag["Kloster"] == 1
			and welt.front.gehalten("Dorf") and welt.front.gehalten("Kloster") and not welt.front.gehalten("Kirchendorf")
			and _meldung(welt, "siedlung", "Kirchendorf").get("tag") == 1 and welt.rueckhalt == 50.0 - 6.0 + 240.0 / 400.0 - 5.0,
			"Fällt A2L1 am Gewinntag, kostet nur das Kloster Rückhalt. Das eigene Dorf bleibt erhalten")
	var ohne := SimWerte.new()
	ohne.schalte_ab("gesinnung")
	var alt := Welt.new(ohne, 2, "mittel", "gemischt", 0, Bot.KONTERT)
	var neu := Welt.new(SimWerte.new(), 2, "mittel", "gemischt", 0, Bot.KONTERT)
	alt.werte.konter = false
	neu.werte.konter = false
	pruefe("gesinnung" in Lauf.ABSCHALTBAR and alt.front.siedlungen.size() == 3 and alt.rng.state == neu.rng.state
			and alt.spieler.zuweisung(alt).nummer == 0 and neu.spieler.zuweisung(neu).nummer == 1,
			"Bei gleicher Prognose bevorzugt Kontert gewinnbare Siedlungen, ohne Paket bleibt die bisherige Wahl")
	ohne = SimWerte.new()
	ohne.schalte_ab("siedlungen")
	alt = Welt.new(ohne, 2, "mittel", Welt.OHNE_BOT, 0)
	pruefe(alt.front.siedlungen.is_empty() and alt.angebot("reiter").herkunft == "Basis" and not alt.liefert("Basis", "magier"),
			"Ohne Siedlungen liefert die Basis nur Kernarten")


func _teste_gesinnung_rettung() -> void:
	for ausgang: String in ["erfolg", "misserfolg", "tod", "fall"]:
		var welt: Welt = _kirchenwelt()
		welt.front.abschnitte[1].gesinnung = 20.0
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[2]
		abschnitt.gesinnung = 20.0
		abschnitt.bevoelkerung = 1000.0 / (1.0 - welt.werte.durchbruch_verschleppt)
		welt.front.oeffne_durchbruch(abschnitt)
		if ausgang == "fall":
			abschnitt.zustand = 0.01
		var fehler: String = welt.fuehre_aus(Option.new("verteidigen", 2), Welt.Ausgang.new("erfolg" if ausgang == "fall" else ausgang))
		var bilanz: Dictionary = _meldung(welt, "gesinnung", "A3L1")
		var richtig: bool = bilanz.is_empty() and abschnitt.gesinnung == 20.0
		if ausgang == "erfolg":
			richtig = is_equal_approx(welt.gerettete, 160.0) and is_equal_approx(welt.rueckhalt, 50.4) \
					and is_equal_approx(bilanz.get("zusaetzlich", 0.0), 80.0) and is_equal_approx(abschnitt.gesinnung, 24.0)
		pruefe(fehler.is_empty() and richtig, "Nur bei Erfolg an derselben Linie zählen von 160 Geretteten 80 zusätzlich (%s)" % ausgang)
	var welt: Welt = _kirchenwelt()
	var mauer: Front.Mauer = welt.front.mauern["A2L1"]
	mauer.stufe = 1
	mauer.zustand = 100.0
	mauer.haltung = SimWerte.RESERVE
	welt.front.besetze("A2L1")
	welt.front.stelle_auf("A2L1", 200.0, SimWerte.REITER)
	welt.front.stelle_auf("A2L2", 200.0, SimWerte.SOLDATEN)
	var unterwegs: Trupp = welt.front.stelle_auf("A2L1", 200.0, SimWerte.SOLDATEN)
	welt.ziehe([unterwegs], "A3L1")
	var linie: Front.Abschnitt = welt.front.abschnitte[1]
	linie.gesinnung = 10.0
	linie.held_heute = 30.0
	var anteil: float = 20.0 * SimWerte.MAUER_FAKTOR / welt.front.verteidigung(linie)
	welt.beende_tag()
	pruefe(is_equal_approx(linie.gesinnung, 10.0 + anteil * welt.werte.gesinnung_schutz),
			"Nur wirksame Trupps zählen im Zähler, Kirche, Mauer und Held nur im Nenner. Reserve, Marsch und Hinterland fehlen")


func _teste_gesinnung_laden() -> void:
	var welt: Welt = _kirchenwelt()
	var pfad: String = _spielstand_pfad("gesinnung")
	welt.beende_tag()
	var gewinn: Dictionary = _meldung(welt, "gewinn", "Kirchendorf")
	var mit_gewinn: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(mit_gewinn != null and mit_gewinn.bericht == welt.bericht and mit_gewinn.gewinnkosten == welt.gewinnkosten,
			"Gewinnmeldungen und tatsächlich gezahlte Kosten bleiben beim Laden erhalten")
	gewinn["wert"] = 20.0
	_pruefe_ungueltigen_stand(welt, pfad, "Gewinn")
	welt.waehle_produktion("soldaten", "A2L1", "Kirchendorf")
	welt.versorgung = welt.werte.einheit_kosten
	welt.trupps_in("A2L1")[0].staerke = 200.0
	welt.werte.durchbruch_chance = 100.0
	welt.beende_tag()
	welt.werte.durchbruch_chance = 0.0
	welt.trupps_in("A2L1")[0].staerke = 20.0
	pruefe(Spielstand.speichere(welt, pfad).is_empty(), "Welt mit gesunkener Gesinnung und Auftrag gesichert")
	var geladen: Welt = Spielstand.lade(pfad, welt.werte).welt
	pruefe(geladen != null and geladen.front.abschnitte[1].gesinnung == 49.0 and geladen.front.gehalten("Kirchendorf")
			and geladen.laufende_produktion()[0]["herkunft"] == "Kirchendorf" and geladen.bericht == welt.bericht
			and _abdruck(geladen) == _abdruck(welt), "Bei 49 bleiben Besitz, Auftrag und die Tagesbilanz nach Laden erhalten")
	if geladen == null:
		return
	var alt: Dictionary = _meldung(geladen, "gesinnung", "A2L1")
	var bilanz: Dictionary = _meldung(welt, "gesinnung", "A2L1")
	bilanz["siedlungen"] = PackedStringArray(["Dorf"])
	_pruefe_ungueltigen_stand(welt, pfad, "Siedlungen")
	bilanz["siedlungen"] = alt["siedlungen"]
	bilanz["zusaetzlich"] = NAN
	_pruefe_ungueltigen_stand(welt, pfad, "zusaetzlich")
	geladen.beende_tag()
	welt.beende_tag()
	pruefe(_abdruck(geladen) == _abdruck(welt) and geladen.front.abschnitte[1].gesinnung == 50.0
			and geladen.front.gewinntag["Kirchendorf"] == 1 and geladen.rueckhalt == 40.0
			and geladen.laufende_produktion()[0]["tage"] == 1 and _meldung(geladen, "gewinn", "Kirchendorf").is_empty(),
			"49 → 50 → 49 → 50 erhält den Auftrag und kostet auch nach Laden nur einmal Rückhalt")
	var wartend: Trupp = geladen.front.stelle_auf("Kirchendorf", 12.0, SimWerte.SOLDATEN)
	geladen.front.abschnitte[1].zustand = 0.01
	geladen.beende_tag()
	pruefe(wartend.steht_in("A2L2") and wartend.staerke == 9.0 and geladen.front.gehalten("Kloster")
			and geladen.front.gehalten("Dorf") and geladen.abbrueche == ["Kirchendorf"]
			and alt.get("siedlungen") == PackedStringArray(["Kirchendorf", "Kloster"]) and alt.get("wert") == -1.0,
			"Rückzug und Abbruch betreffen nur das Kirchendorf, die frühere Bilanz bleibt erhalten")
	welt = _gesichert_und_geladen(geladen, pfad)
	pruefe(welt != null and welt.front.gewinntag["Kirchendorf"] == 1 and not welt.front.gehalten("Kirchendorf")
			and welt.produktion_herkunft == "Kirchendorf" and welt.naechste_art().is_empty()
			and welt.waehle_produktion("bogenschuetzen", "A2L2", "Kirchendorf").is_empty()
			and welt.waehle_produktion("soldaten").is_empty()
			and _abgelehnt(welt, welt.waehle_produktion.bind("soldaten", "", "Kirchendorf")),
			"Der Gewinntag bleibt, die verlorene feste Wahl pausiert und lässt sich nach Wechsel nicht erneut wählen")
	var falltag: int = geladen.front.verlusttag["Kirchendorf"]
	geladen.front.verlusttag["Kirchendorf"] = 0
	_pruefe_ungueltigen_stand(geladen, pfad, "Ungültiger Verlusttag für Kirchendorf")
	geladen.front.verlusttag["Kirchendorf"] = falltag
	for wert: float in [-0.1, 100.1, INF]:
		geladen.front.abschnitte[1].gesinnung = wert
		_pruefe_ungueltigen_stand(geladen, pfad, "gesinnung")
	geladen.front.abschnitte[1].gesinnung = 49.0
	for tag: int in [-1, 0, 2, geladen.tag, geladen.tag + 1]:
		geladen.front.gewinntag["Kirchendorf"] = tag
		_pruefe_ungueltigen_stand(geladen, pfad, "Kirchendorf")
	geladen.front.gewinntag["Kirchendorf"] = 1
	# Beide Orte gehörten dem Helden schon vor dem Fall des Kirchendorfs.
	geladen.front.gewinntag["Kloster"] = geladen.tag
	_pruefe_ungueltigen_stand(geladen, pfad, "Gewinntag")
	geladen.front.gewinntag["Kloster"] = 1
	geladen._produktion.append({"art": "soldaten", "sammelpunkt": "", "herkunft": "Kirchendorf", "tage": 1})
	_pruefe_ungueltigen_stand(geladen, pfad, "Herkunft")
	_entferne(pfad)


func _pruefe_ungueltigen_stand(welt: Welt, pfad: String, grund: String) -> void:
	var gespeichert: String = Spielstand.speichere(welt, pfad)
	var stand: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	pruefe(gespeichert.is_empty() and stand.welt == null and stand.fehler.findn(grund) >= 0,
			"Ungültiger Spielstand wird mit Grund abgelehnt (%s): %s" % [grund, stand.fehler])


func _teste_kirchendorf_marsch() -> void:
	var welt: Welt = _kirchenwelt()
	var pfad: String = _spielstand_pfad("magierschule")
	welt.front.abschnitte[1].zustand = 0.01
	welt.front.abschnitte[2].gesinnung = 49.0
	welt.front.stelle_auf("A3L1", 20.0, SimWerte.SOLDATEN)
	welt.beende_tag()
	var trupp: Trupp = welt.front.stelle_auf("Dorf", 12.0, SimWerte.SOLDATEN)
	pruefe(SimWerte.MAX_WEGTAGE == 8 and welt.ziehe([trupp], "Magierschule").is_empty()
			and trupp.resttage(welt.werte) == 8 and not "A2L1" in trupp.weg
			and welt.front.gehalten("Greifenhorst") and welt.ertrag("Magierschule") == 0.0,
			"Vom Dorf zur gewonnenen Magierschule dauert der Umweg acht Wegtage")
	trupp.tempo = 0.9
	for i in 7:
		welt.beende_tag()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and trupp.resttage(welt.werte) == 2 and _abdruck(geladen) == _abdruck(welt),
			"Laden erhält die Restzeit auf dem Hinweg zur Magierschule")
	welt.front.abschnitte[2].zustand = 0.01
	welt.beende_tag()
	geladen = _gesichert_und_geladen(welt, pfad)
	_entferne(pfad)
	pruefe(geladen != null and trupp.zielort() == "A3L2" and is_equal_approx(trupp.rueckweg, 1.2)
			and trupp.resttage(welt.werte) == 2 and _abdruck(geladen) == _abdruck(welt),
			"Nach 7,2 Wegtagen erzwingt der Fall von A3L1 die Umkehr. Laden erhält die beiden Rückmarschtage")


## Welt mit einem Heer aus vor allem Brechern, das Abschnitt 1 heute stürmen kann.
## Liefert null, wenn der Fürst bei diesem Seed nicht dort stürmt und die Linie fällt.
func _sturm_mit_fall(seed_wert: int) -> Welt:
	var welt := Welt.new(_kernwerte(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	abschnitt.aufmarsch = welt.werte.aufmarsch_max
	abschnitt.zustand = 0.5
	welt.beende_tag()
	var arten: Array[String] = []
	for ereignis in welt.bericht:
		if ereignis["ort"] == "A1L1" and ereignis["tag"] == 1:
			arten.append(ereignis["art"])
	return welt if arten.has("sturm") and arten.has("durchbruch") and arten.has("fall") else null


## Kampfbericht: Ereignisse seit dem letzten Basisbesuch mit Ort und Tag, Konter mit
## der Differenz der Schlacht, gesichert im Spielstand.
func _teste_kampfbericht() -> void:
	var welt: Welt = null
	for seed_wert in range(1, 200):
		welt = _sturm_mit_fall(seed_wert)
		if welt != null:
			break
	pruefe(welt != null and welt.bericht_mit_sturm_oder_durchbruch() and welt.front.abschnitte[0].linie == 1,
			"Sturm, Durchbruch und Fall am selben Tag stehen mit Ort und Tag im Bericht")
	if welt == null:
		return
	var reihenfolge: Array[String] = []
	for ereignis in welt.bericht:
		if ereignis["ort"] == "A1L1" and ereignis["art"] != "konter":
			reihenfolge.append(ereignis["art"])
	pruefe(reihenfolge == ["sturm", "durchbruch", "fall", "gesinnung", "verschleppt"],
			"Der Bericht nennt die Ereignisse in der Reihenfolge des Tages, am Ende die Verschleppten: %s" % [reihenfolge])
	var bilanz: Dictionary = _meldung(welt, "gesinnung", "A1L1")
	pruefe(bilanz.get("durchbrueche") == 1 and bilanz.get("abzug") == welt.werte.gesinnung_durchbruch
			and bilanz.get("siedlungen") == PackedStringArray(["Stadt", "Gestüt"]), "Der Sturm zählt einmal für die verbliebenen Orte")
	var pfad: String = _spielstand_pfad("bericht")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.bericht == welt.bericht and geladen.bericht_mit_sturm_oder_durchbruch(),
			"Der Bericht steht nach dem Laden unverändert im Spielstand")
	# Ein ruhiger Folgetag: ausgewogene Heere, kein Heer, das stürmt, kein zufälliger Durchbruch.
	welt.werte.durchbruch_chance = 0.0
	for abschnitt in welt.front.abschnitte:
		welt.setze_mischung(abschnitt.nummer, {"fussvolk": 1.0 / 3.0, "schnelle": 1.0 / 3.0, "fernkampf": 1.0 / 3.0})
		abschnitt.aufmarsch = 0.0
	welt.beende_tag()
	pruefe(welt.bericht.is_empty() and not welt.bericht_mit_sturm_oder_durchbruch(), "Ein ruhiger Folgetag leert den Bericht")

	# Ein offener Durchbruch zählt an Folgetagen nicht als neu.
	var offen := Welt.new(_kernwerte(), 3, "mittel", Welt.OHNE_BOT, 0)
	offen.werte.durchbruch_chance = 0.0
	offen.front.oeffne_durchbruch(offen.front.abschnitte[1])
	offen.beende_tag()
	pruefe(offen.front.abschnitte[1].durchbruch_tage > 0 and not offen.bericht_mit_sturm_oder_durchbruch(),
			"Ein bereits offener Durchbruch allein ist kein neues Ereignis")
	var verschleppt: Array[Dictionary] = []
	for ereignis in offen.bericht:
		if ereignis["art"] == "verschleppt":
			verschleppt.append(ereignis)
	pruefe(verschleppt.size() == 1 and verschleppt[0]["ort"] == offen.front.abschnitte[1].ort and verschleppt[0]["tag"] == 1
			and verschleppt[0]["wert"] > 0.0 and is_equal_approx(verschleppt[0]["wert"], offen.verschleppte_heute),
			"Die Verschleppten des offenen Durchbruchs stehen mit Linie und Zahl im Bericht: %s" % [verschleppt])
	var ohne_gefangene := _kernwerte()
	ohne_gefangene.schalte_ab("gefangene")
	var alt := Welt.new(ohne_gefangene, 3, "mittel", Welt.OHNE_BOT, 0)
	alt.werte.durchbruch_chance = 0.0
	alt.front.oeffne_durchbruch(alt.front.abschnitte[1])
	alt.beende_tag()
	var keine_verschleppten: bool = true
	for ereignis in alt.bericht:
		keine_verschleppten = keine_verschleppten and ereignis["art"] != "verschleppt"
	pruefe(keine_verschleppten, "Ohne das Gefangenenmodell nennt der Bericht keine Verschleppten")

	# Konter: gleiche Aufstellung, wechselnde Mischung. Der Bericht übernimmt die Differenz der Schlacht.
	var konter := Welt.new(_kernwerte(), 3, "mittel", Welt.OHNE_BOT, 0)
	konter.werte.durchbruch_chance = 0.0
	for trupp in konter.trupps_in("A1L1"):
		if trupp.art == SimWerte.REITER:
			konter.front.trupps.erase(trupp)
	var linie: Front.Abschnitt = konter.front.abschnitte[0]
	konter.setze_mischung(0, {"fussvolk": 0.6, "schnelle": 0.2, "fernkampf": 0.2})
	var vorher: float = linie.ursachen["konter"]
	konter.beende_tag()
	var vorteil: Dictionary = _konter_im_bericht(konter)
	pruefe(not vorteil.is_empty() and vorteil["wert"] > 0.0 and vorteil["tag"] == 1 and vorteil["vorteil"] == PackedStringArray(["bogenschuetzen"])
			and vorteil["nachteil"] == PackedStringArray(["soldaten"]) and linie.ursachen["konter"] == vorher,
			"Gegen vor allem Brecher nennt der Bericht Bogenschützen im Vorteil und eingesparte Linienpunkte: %s" % vorteil)
	konter.setze_mischung(0, {"fussvolk": 0.2, "schnelle": 0.2, "fernkampf": 0.6})
	vorher = linie.ursachen["konter"]
	konter.beende_tag()
	var nachteil: Dictionary = _konter_im_bericht(konter)
	pruefe(not nachteil.is_empty() and nachteil["wert"] < 0.0 and nachteil["tag"] == 2 and nachteil["vorteil"] == PackedStringArray()
			and nachteil["nachteil"] == PackedStringArray(["soldaten", "bogenschuetzen"])
			and is_equal_approx(linie.ursachen["konter"] - vorher, -nachteil["wert"]),
			"Gegen vor allem Hexer nennt der Bericht den Nachteil mit dem Mehrverlust der Ursache „Konter“: %s" % nachteil)
	var genau: Welt = _gesichert_und_geladen(konter, pfad)
	pruefe(genau != null and genau.bericht == konter.bericht, "Konter mit Arten und Differenz bleiben beim Laden erhalten")
	konter.setze_mischung(0, {"fussvolk": 1.0 / 3.0, "schnelle": 1.0 / 3.0, "fernkampf": 1.0 / 3.0})
	konter.beende_tag()
	pruefe(_konter_im_bericht(konter).is_empty(), "Gegen eine ausgewogene Mischung nennt der Bericht keinen Konter")

	# Am Durchbruch zählt die Reserve mit: dieselbe Aufstellung einmal mit, einmal ohne offenen Durchbruch.
	var konter_je_fall: Array[Dictionary] = []
	var ursache_je_fall: Array[float] = []
	var reserve_eingespart: float = 0.0
	for mit_durchbruch: bool in [false, true]:
		var reserve: Welt = _reservewelt(4.0)
		reserve.werte.durchbruch_chance = 0.0
		var linie_a: Front.Abschnitt = reserve.front.abschnitte[0]
		if mit_durchbruch:
			reserve.front.oeffne_durchbruch(linie_a)
			reserve_eingespart = reserve.front.zusatzverlust(linie_a, _mischung(1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0)) \
					- reserve.front.zusatzverlust(linie_a, linie_a.mischung)
		reserve.front.ereignisse.clear()
		reserve.front.schlacht(30.0, 30.0, 1.0, reserve.rng)
		var gefunden: Dictionary = {}
		for ereignis in reserve.front.ereignisse:
			if ereignis["art"] == "konter" and ereignis["ort"] == "A1L1":
				gefunden = ereignis
		konter_je_fall.append(gefunden)
		ursache_je_fall.append(linie_a.ursachen["konter"])
	var ohne_bruch: Dictionary = konter_je_fall[0]
	var mit_bruch: Dictionary = konter_je_fall[1]
	var wert_ohne: float = ohne_bruch.get("wert", 0.0)
	pruefe(reserve_eingespart > 0.0 and not mit_bruch.is_empty()
			and is_equal_approx(mit_bruch["wert"], wert_ohne + reserve_eingespart)
			and "bogenschuetzen" in (mit_bruch["vorteil"] as PackedStringArray)
			and "bogenschuetzen" not in (ohne_bruch.get("vorteil", PackedStringArray()) as PackedStringArray)
			and ursache_je_fall[0] == ursache_je_fall[1],
			"Am Durchbruch nennt der Konter die Bogenschützen der Reserve im Vorteil und rechnet ihre Ersparnis von %.2f ein, die Ursache „Konter“ bleibt: %s"
			% [reserve_eingespart, mit_bruch])

	# Ungültige Berichte lehnt das Laden mit Meldung ab.
	var gueltig: Dictionary = {"tag": 1, "art": "konter", "ort": "A1L1", "wert": 1.0,
			"vorteil": PackedStringArray(["reiter"]), "nachteil": PackedStringArray()}
	var faelle: Dictionary[String, Array] = {
		"unbekannte Art": [{"art": "drachen"}, "unbekannte Art drachen"],
		"künftiger Tag": [{"tag": 99}, "ungültigen Tag 99"],
		"unbekannter Ort": [{"ort": "Portal1"}, "unbekannten Ort Portal1"],
		"Siedlung statt Linie": [{"ort": "Dorf"}, "unbekannten Ort Dorf"],
		"Linie statt Siedlung": [{"art": "siedlung"}, "keine verlorene Siedlung"],
		"gehaltene Siedlung": [{"art": "siedlung", "ort": "Stadt", "vorteil": PackedStringArray()}, "keine verlorene Siedlung"],
		"unendlicher Wert": [{"wert": INF}, "keinen endlichen Wert"],
		"Arten ohne Konter": [{"art": "fall"}, "obwohl es kein Konter ist"],
		"Verschleppte ohne Menschen": [{"art": "verschleppt", "wert": 0.0, "vorteil": PackedStringArray()}, "keine Verschleppten"],
		"unbekannter Offizier": [{"art": "offizier", "wert": 1.0, "vorteil": PackedStringArray()}, "keinen bekannten Offizier"],
		"unbekannte eigene Art": [{"vorteil": PackedStringArray(["drachen"])}, "unbekannte Art drachen"],
		"falscher Typ": [{"tag": "eins"}, "fehlt ein Feld"],
	}
	for fall in faelle:
		var falsch := Welt.new(_kernwerte(), 3, "mittel", Welt.OHNE_BOT, 0)
		falsch.beende_tag()
		var ereignis: Dictionary = gueltig.duplicate(true)
		ereignis.merge(faelle[fall][0], true)
		falsch.bericht = [ereignis]
		Spielstand.speichere(falsch, pfad)
		var ergebnis: Spielstand.Geladen = Spielstand.lade(pfad, _kernwerte())
		pruefe(ergebnis.welt == null and ergebnis.fehler.contains(faelle[fall][1]),
				"Ein Bericht mit %s wird beim Laden abgelehnt: %s" % [fall, ergebnis.fehler])
	_entferne(pfad)


func _konter_im_bericht(welt: Welt) -> Dictionary:
	for ereignis in welt.bericht:
		if ereignis["art"] == "konter" and ereignis["ort"] == "A1L1":
			return ereignis
	return {}


## Der Bot hält beim Befestigen das Erz für die nächste geplante Produktion von Reitern zurück.
func _teste_produktion_bot() -> void:
	var kirche := Welt.new(SimWerte.new(), 2, "mittel", "gemischt", 0, Bot.KONTERT)
	kirche.erz = 10.0
	kirche.front.abschnitte[1].gesinnung = 49.0
	kirche.front.stelle_auf("A2L1", 100.0, SimWerte.SOLDATEN)
	kirche.werte.durchbruch_chance = 0.0
	kirche.beende_tag()
	kirche.waehle_produktion("reiter", "A2L1")
	kirche.werte.profile["mittel"].endkampf = 1.0
	kirche._linien_fallen([kirche.front.abschnitte[0]])
	kirche._linien_fallen([kirche.front.abschnitte[0]])
	kirche.versorgung = kirche.werte.einheit_kosten
	kirche.beende_tag()
	pruefe(kirche.produktion_art.is_empty() and kirche.erz_reiter == 0.0 and _arten_in_arbeit(kirche) == ["soldaten"]
			and kirche.laufende_produktion()[0]["herkunft"] == "Kirchendorf",
			"Der Bot wechselt nach dem Verlust des Gestüts trotz ausreichenden Erzes zu Reihum")
	var werte := SimWerte.new()
	werte.schalte_ab("befestigungen")
	var welt := Welt.new(werte, 3, "mittel", "gemischt", 0)
	welt._produktion_folge = SimWerte.ARTEN.keys().find("reiter")
	welt.erz = 20.0
	welt.versorgung = werte.einheit_kosten
	welt.spieler.verwalte(welt)
	var befestigung: float = 0.0
	for abschnitt in welt.front.abschnitte:
		befestigung += abschnitt.befestigung
	pruefe(welt.naechste_art() == "reiter" and is_equal_approx(welt.erz, werte.reiter_erz)
			and is_equal_approx(befestigung, (20.0 - werte.reiter_erz) * werte.befestigung_je_erz),
			"Stehen Reiter an, verbaut der Bot nur das Erz über ihrem Preis als Befestigung")
	welt.fuehre_aus(Option.new("warten"))
	var einnahme: float = welt.versorgung
	pruefe(_arten_in_arbeit(welt) == ["reiter"] and is_zero_approx(welt.erz) and einnahme < werte.einheit_kosten,
			"Reichen Erz und Versorgung, beginnt trotz Befestigung ein Trupp Reiter")
	for i in 2:
		welt.spieler.verwalte(welt)
		welt.fuehre_aus(Option.new("warten"))
	var neu: Trupp = welt.front.trupps[-1]
	pruefe(neu.art == "reiter" and neu.staerke == werte.einheit_staerke and neu.tempo == 2.0 and neu.unterwegs()
			and is_zero_approx(welt.erz) and is_equal_approx(welt.versorgung, einnahme * 3.0) and welt.laufende_produktion().is_empty(),
			"Der Bot baut den Trupp Reiter und zahlt Versorgung und Erz genau einmal")
	var fest := Welt.new(werte, 3, "mittel", "gemischt", 0)
	fest.waehle_produktion("soldaten")
	fest.erz = 20.0
	fest.spieler.verwalte(fest)
	pruefe(is_zero_approx(fest.erz), "Sind keine Reiter geplant, verbaut der Bot das ganze Erz")


## Nach dem Laden während einer Produktion stimmen Kosten, Ankunft und die nächste Mischung.
func _teste_produktion_laden() -> void:
	var pfad: String = _spielstand_pfad("produktion")
	var welt := Welt.new(SimWerte.new(), 6, "mittel", Welt.OHNE_BOT, 0)
	welt.erz = 20.0
	welt.versorgung = welt.werte.einheit_kosten
	var gewaehlt: bool = welt.waehle_produktion("reiter", "A2L1").is_empty()
	welt.beende_tag()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	var gleich: bool = gewaehlt and geladen != null and _abdruck(geladen) == _abdruck(welt) and _arten_in_arbeit(geladen) == ["reiter"] \
			and geladen.produktion_art == "reiter" and geladen.produktion_sammelpunkt == "A2L1" \
			and geladen.laufende_produktion()[0] == {"art": "reiter", "herkunft": "Gestüt", "sammelpunkt": "A2L1", "tage": 2}
	var mischung: Dictionary = welt.front.abschnitte[0].mischung.duplicate()
	var angekommen: int = -1
	while gleich and welt.tag < welt.werte.schub_intervall + 2:
		welt.beende_tag()
		geladen.beende_tag()
		gleich = _abdruck(welt) == _abdruck(geladen)
		if angekommen < 0 and not geladen.trupps_in("A2L1").is_empty():
			angekommen = geladen.tag
	_entferne(pfad)
	pruefe(gleich and angekommen == 5 and geladen.trupps_in("A2L1")[0].art == "reiter" and geladen.erz == welt.erz
			and geladen.erz < 20.0 and geladen.schub() == 1 and geladen.front.abschnitte[0].mischung != mischung
			and geladen.front.abschnitte[0].mischung == welt.front.abschnitte[0].mischung,
			"Nach dem Laden während der Produktion stimmen Kosten, Ankunft am Sammelpunkt (Tag %d) und die nächste Mischung "
			% angekommen + "mit dem durchgehenden Lauf überein")


func _teste_mauerbau() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
	var hinten: Front.Mauer = welt.front.mauern["A1L2"]
	welt.erz = 30.0
	pruefe(welt.baue_mauer("A1L2").is_empty() and welt.erz == 20.0 and hinten.bautage == 2
			and hinten.punkte() == 0.0, "Neubau an der unbesetzten zweiten Linie kostet sofort 10 Erz")
	pruefe(_abgelehnt(welt, welt.baue_mauer.bind("A1L2")) and _abgelehnt(welt, welt.baue_mauer.bind("Basis"))
			and _abgelehnt(welt, welt.baue_mauer.bind("Portal1")) and _abgelehnt(welt, welt.befestige.bind(0, 1.0)),
			"Weder Doppelbau noch Bau außerhalb der Linien oder alte Befestigung")
	pruefe(welt.baue_mauer("A2L1").is_empty() and welt.baue_mauer("A2L2").is_empty()
			and _abgelehnt(welt, welt.baue_mauer.bind("A3L1")), "Beide Kirchenlinien bauen zugleich, das Erz ist verbraucht")
	welt.beende_tag()
	pruefe(hinten.bautage == 1 and hinten.plaetze() == 0 and hinten.punkte() == 0.0, "Keine Wirkung am ersten Bautag")
	welt.beende_tag()
	pruefe(hinten.punkte() == 20.0 and hinten.zustand == 100.0 and hinten.plaetze() == 2 and hinten.besatzung.is_empty()
			and welt.erz_bau == 30.0 and welt.front.mauern["A2L1"].punkte() == 20.0
			and welt.front.mauern["A2L2"].punkte() == 20.0, "Alle Neubauten stehen nach zwei Tagen")
	welt.erz = 50.0
	welt.setze_reparatur("A2L1", false)
	hinten.zustand = 50.0
	pruefe(welt.setze_reparatur("A1L2", false).is_empty() and welt.baue_mauer("A1L2").is_empty()
			and welt.erz == 35.0, "Stufe 2 kostet 15 Erz")
	welt.beende_tag()
	pruefe(hinten.punkte() == 10.0 and hinten.plaetze() == 2, "Beim Ausbau gilt die bisherige Stufe")
	welt.beende_tag()
	pruefe(hinten.punkte() == 17.5 and hinten.plaetze() == 4 and welt.baue_mauer("A1L2").is_empty()
			and welt.erz == 15.0, "Stufe 2 behält den Schaden, Stufe 3 kostet 20 Erz")
	welt.beende_tag()
	welt.beende_tag()
	pruefe(hinten.punkte() == 25.0 and hinten.plaetze() == 6 and _abgelehnt(welt, welt.baue_mauer.bind("A1L2")),
			"Stufe 3 bei Zustand 50 liefert 25 Punkte und sechs Plätze, weiterer Ausbau ausgeschlossen")
	welt.baue_mauer("A1L1")
	welt._linien_fallen([welt.front.abschnitte[0]])
	welt.erz = 30.0
	pruefe(welt.front.mauern["A1L1"].bautage == 0 and hinten.besatzung.size() == 6
			and _abgelehnt(welt, welt.baue_mauer.bind("A1L1")) and _abgelehnt(welt, welt.setze_reparatur.bind("A1L1", true)),
			"Linienfall beendet den Bau, die zurückweichenden Trupps besetzen die hintere Mauer")
	welt.ende = "zeitlimit"
	pruefe(_abgelehnt(welt, welt.baue_mauer.bind("A3L1")) and _abgelehnt(welt, welt.setze_reparatur.bind("A1L2", true)),
			"Nach Weltende keine Mauerbefehle")


func _teste_besatzung() -> void:
	var welt := Welt.new(_kernwerte(), 3, "mittel", Welt.OHNE_BOT, 0)
	var front: Front = welt.front
	var ort: String = "A1L1"
	var mauer: Front.Mauer = front.mauern[ort]
	welt.erz = 50.0
	welt.baue_mauer(ort)
	welt.beende_tag()
	welt.beende_tag()
	var soldat: Trupp = front.trupps[0]
	var bogen: Trupp = front.trupps[1]
	var reiter: Trupp = front.trupps[2]
	pruefe(mauer.besatzung == [bogen, front.trupps[4]] and not reiter in mauer.besatzung,
			"Bei Fertigstellung haben Bogenschützen Vorrang")
	pruefe(_abgelehnt(welt, welt.tausche_platz.bind(ort, 0, reiter))
			and _abgelehnt(welt, welt.tausche_platz.bind(ort, 1, bogen))
			and _abgelehnt(welt, welt.tausche_platz.bind(ort, -1, soldat))
			and _abgelehnt(welt, welt.tausche_platz.bind(ort, 0, Trupp.new(ort, 1.0)))
			and welt.tausche_platz(ort, 0, soldat).is_empty(), "Nur freie, geeignete eigene Trupps dürfen tauschen")
	pruefe(welt.ziehe([soldat], "A1L2").is_empty() and bogen in mauer.besatzung
			and _abgelehnt(welt, welt.tausche_platz.bind(ort, 0, soldat)), "Abmarsch gibt den Platz sofort frei")
	var ziel: Front.Mauer = front.mauern["A1L2"]
	ziel.stufe = 1
	ziel.zustand = 100.0
	welt.ziehe([reiter, bogen, front.trupps[3]], "A1L2")
	welt.beende_tag()
	pruefe(ziel.besatzung == [bogen, soldat], "Gleichzeitige Ankunft bevorzugt Fernkampf und lässt Reiter draußen")
	var fall := Welt.new(_kernwerte(), 3, "mittel", Welt.OHNE_BOT, 0)
	fall.front.trupps.clear()
	var rueckzug: Trupp = fall.front.stelle_auf(ort, 10.0, SimWerte.SOLDATEN)
	var halt: Trupp = fall.front.stelle_auf(SimWerte.BASIS, 10.0, "bogenschuetzen")
	var hinten: Front.Mauer = fall.front.mauern["A1L2"]
	hinten.stufe = 1
	hinten.zustand = 100.0
	fall.ziehe([halt], ort)
	halt.marsch_tage = 2
	fall._linien_fallen([fall.front.abschnitte[0]])
	pruefe(halt.steht_in("A1L2") and hinten.besatzung == [halt, rueckzug],
			"Beim Linienfall erhält ein dort haltender Bogenschütze vor Rückzug und Flüchtlingen einen Platz")
	front = Front.new(welt.werte)
	front.trupps.clear()
	var linie: Front.Abschnitt = front.abschnitte[0]
	linie.mischung = _mischung(0.6, 0.2, 0.2)
	mauer = front.mauern[ort]
	mauer.stufe = 1
	mauer.zustand = 100.0
	front.stelle_auf(ort, 10.0, "bogenschuetzen")
	var faktor: float = (front.verteidigung(linie) - 20.0) / 15.0
	pruefe(is_equal_approx(snappedf(faktor, 0.01), 1.29), "Bogenschützen zählen auf der Mauer rund 1,5 × 1,29")
	welt.werte.konter = false
	pruefe(front.verteidigung(linie) == 35.0, "Der Platzbonus gilt auch ohne Konter")


func _teste_mauerschaden() -> void:
	var werte := _kernwerte()
	var welt := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
	var mauer: Front.Mauer = welt.front.mauern["A1L1"]
	var zweite: Front.Mauer = welt.front.mauern["A2L1"]
	for ort: String in ["A1L1", "A2L1"]:
		welt.front.mauern[ort].stufe = 1
		welt.front.mauern[ort].zustand = 100.0
		welt.front.besetze(ort)
	welt.setze_mischung(0, _mischung(0.6, 0.2, 0.2))
	welt.setze_mischung(1, _mischung(0.4, 0.3, 0.3))
	welt.front.schlacht(200.0, 200.0, 1.0, welt.rng)
	pruefe(mauer.zustand == 88.0 and zweite.zustand == 92.0, "Schaden folgt dem Druckanteil der Brecher")
	welt.erz = 1.75
	welt._mauern_am_abend()
	pruefe(mauer.zustand == 93.0 and zweite.zustand == 92.0 and welt.erz == 0.75,
			"Nur das erste Gebäude erhält die bezahlbaren fünf Punkte")
	welt.erz = 30.0
	welt.setze_reparatur("A1L1", false)
	welt._mauern_am_abend()
	pruefe(mauer.zustand == 93.0 and zweite.zustand == 97.0 and welt.erz == 29.0 and welt.erz_reparatur == 2.0,
			"Abgeschaltete Reparatur und Restschaden unter fünf kosten nichts")
	welt.setze_reparatur("A1L1", true)
	welt.baue_mauer("A1L1")
	mauer.zustand = 1.0
	welt.beende_tag()
	pruefe(mauer.stufe == 0 and mauer.zustand == 0.0 and mauer.bautage == 0 and mauer.punkte() == 0.0
			and mauer.plaetze() == 0 and mauer.besatzung.is_empty() and welt.front.gehalten("A1L1"),
			"Zerstörung im Ausbau beendet Auftrag und Bonus vor der Reparatur")
	var vorher: float = welt.erz
	pruefe(welt.baue_mauer("A1L1").is_empty() and welt.erz == vorher - 10.0, "Nach Zerstörung beginnt der Neubau bei Stufe 1")
	pruefe(werte.setze("mauer_kosten=9/14/19,brecher_schaden=0").is_empty()
			and werte.mauer_kosten == [9, 14, 19] and werte.brecher_schaden == 0.0, "Kosten und Brecherschaden über --setze")


func _teste_mauer_bot() -> void:
	for variante in Bot.FRONTEN:
		var welt := Welt.new(_kernwerte(), 3, "mittel", "gemischt", 0, variante)
		welt.front.abschnitte[1].zustand = 0.1
		welt.erz = 15.0
		welt.spieler.verwalte(welt)
		var ziel: String = {Bot.WIE_HEUTE: "A2L1", Bot.KONTERT: "A2L2", Bot.FAUL: "A1L1"}[variante]
		pruefe(welt.front.mauern[ziel].bautage == 2 and welt.erz == 5.0, "%s baut an %s" % [variante, ziel])
	for variante: String in [Bot.WIE_HEUTE, Bot.KONTERT]:
		var welt := Welt.new(_kernwerte(), 3, "mittel", "gemischt", 0, variante)
		welt.front.abschnitte[1].zustand = 30.0
		welt.erz = 15.0
		welt.spieler._lage_erfassen(welt, false)
		welt.ziehe(welt.trupps_in("A1L1"), "A1L2")
		welt.spieler._baue_mauer(welt, welt.erz)
		var ziel: String = {Bot.WIE_HEUTE: "A1L1", Bot.KONTERT: "A1L2"}[variante]
		pruefe(welt.front.mauern[ziel].bautage == 2, "%s baut nach dem Abzug an %s" % [variante, ziel])
	var alt := _kernwerte()
	alt.schalte_ab("befestigungen")
	var referenz := Welt.new(alt, 3, "mittel", "gemischt", 0)
	referenz.erz = 10.0
	pruefe(_abgelehnt(referenz, referenz.baue_mauer.bind("A1L1")) and referenz.befestige(0, 10.0).is_empty(),
			"Ohne Mauern gilt nur das Befestigen mit Erz")
	referenz.beende_tag()
	pruefe(is_equal_approx(referenz.front.abschnitte[0].befestigung, 39.2),
			"Die alte Befestigung verfällt täglich um zwei Prozent")
	var knapp := Welt.new(_kernwerte(), 3, "mittel", "gemischt", 0)
	knapp.erz = 14.0
	knapp.waehle_produktion("reiter")
	knapp.versorgung = knapp.werte.einheit_kosten
	knapp.spieler.verwalte(knapp)
	knapp.beende_tag()
	pruefe(knapp.erz_bau == 0.0 and knapp.erz_reiter == 5.0 and knapp.erz == 9.0,
			"Der Bot lässt den Aufpreis der gewählten Reiter in der Basis")


func _teste_mauer_laden() -> void:
	var pfad: String = _spielstand_pfad("mauer")
	var welt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	welt.erz = 50.0
	welt.baue_mauer("A1L1")
	welt.beende_tag()
	welt.beende_tag()
	welt.tausche_platz("A1L1", 0, welt.front.trupps[0])
	welt.setze_reparatur("A1L1", false)
	welt.baue_mauer("A1L1")
	welt.beende_tag()
	welt.front.stelle_auf("A2L1", 10.0, SimWerte.SOLDATEN)
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and _abdruck(geladen) == _abdruck(welt), "Spielstand erhält Tausch, Reparaturschalter und laufenden Ausbau")
	if geladen != null:
		welt.beende_tag()
		geladen.beende_tag()
		var mauer: Front.Mauer = geladen.front.mauern["A1L1"]
		pruefe(_abdruck(geladen) == _abdruck(welt) and geladen.erz_bau == 25.0 and mauer.stufe == 2
				and mauer.besatzung.size() == 4 and mauer.besatzung[0] == geladen.front.trupps[0],
				"Ausbau endet am selben Tag mit denselben Kosten und vier Plätzen")
	var echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	for fall: Dictionary in [{"besatzung": []}, {"besatzung": [1, 1]}, {"besatzung": [2]}, {"besatzung": [100]}, {"besatzung": [-1]},
			{"besatzung": [0, welt.front.trupps.size() - 1]}, {"besatzung": [0, 1, 4]}, {"besatzung": ["0"]}, {"bautage": 3}, {"zustand": NAN}, {"zustand": 101.0},
			{"zustand": 0.0}, {"stufe": 4}, {"stufe": 3}, {"reparatur": 1}]:
		var daten: Dictionary = bytes_to_var(echt.slice(Spielstand.KENNUNG.length() + 8))
		var teil: Dictionary = daten["front"]["mauern"]["A1L1"]
		teil.merge(fall, true)
		var datei := FileAccess.open(pfad, FileAccess.WRITE)
		datei.store_buffer(_mit_spielstand_daten(echt, daten))
		datei.close()
		var ergebnis: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
		pruefe(ergebnis.welt == null and ergebnis.fehler.contains("A1L1"), "Spielstand lehnt ungültige Mauer ab: %s" % [fall])
	_entferne(pfad)


## Mit 4 Stärke bleiben Konter und Offizier oberhalb der Untergrenze messbar.
func _reservewelt(bogenstaerke: float = 24.0) -> Welt:
	var welt := Welt.new(_kernwerte(), 3, "mittel", Welt.OHNE_BOT, 0)
	var front: Front = welt.front
	front.trupps.clear()
	front.abschnitte[0].mischung = _mischung(0.6, 0.2, 0.2)
	var mauer: Front.Mauer = front.mauern["A1L1"]
	mauer.stufe = 1
	mauer.zustand = 100.0
	front.stelle_auf("A1L1", 10.0, SimWerte.SOLDATEN)
	front.stelle_auf("A1L1", 10.0, SimWerte.SOLDATEN)
	front.stelle_auf("A1L1", bogenstaerke, "bogenschuetzen")
	welt.setze_haltung("A1L1", SimWerte.RESERVE)
	return welt


func _teste_haltung() -> void:
	var welt: Welt = _reservewelt(4.0)
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	var bogen: Trupp = front.trupps[2]
	var mauer: Front.Mauer = front.mauern[a.ort]
	pruefe(_abgelehnt(welt, welt.setze_haltung.bind(a.ort, "unbekannt"))
			and _abgelehnt(welt, welt.setze_haltung.bind("Portal1", SimWerte.RESERVE)), "Haltung und Ort werden geprüft")
	for falsch: String in ["reserve_je_punkt=0", "reserve_je_punkt=-1", "reserve_untergrenze=-1",
			"reserve_untergrenze=9", "reserve_untergrenze=1e999", "durchbruch_dauer=0"]:
		pruefe(not welt.werte.setze(falsch).is_empty(), "Ungültiger Wert abgelehnt: " + falsch)
	var staerke: float = front.verteidigung(a)
	front.oeffne_durchbruch(a, true)
	var zusatz: float = front.zusatzverlust(a, a.mischung)
	pruefe(roundi(zusatz * 100) == 543 and a.vorbereitet, "4 Stärke Bogenschützen gegen Brecher senken den Verlust mit härteren Kontern auf 5,43")
	var referenz: Welt = _reservewelt(4.0)
	referenz.werte.setze("konter_stark=1.5,konter_schwach=0.67")
	var linie: Front.Abschnitt = referenz.front.abschnitte[0]
	referenz.front.oeffne_durchbruch(linie, true)
	pruefe(roundi(referenz.front.zusatzverlust(linie, linie.mischung) * 100) == 566, "Mit den Startfaktoren kostet der Durchbruch 5,66")
	var vorher: float = a.zustand
	front.schlacht(30.0, 30.0, 1.0, welt.rng)
	pruefe(bogen.staerke == 4.0 and front.trupps[0].staerke < 10.0
			and is_equal_approx(vorher - a.zustand, front.verlust(30.0, staerke) + zusatz),
			"Nur die Besatzung verschleißt, der Durchbruch kostet den ungerundeten Zusatz")
	staerke = front.verteidigung(a)
	front.stelle_auf(a.ort, 100.0, SimWerte.REITER)
	pruefe(front.verteidigung(a) == staerke and front.zusatzverlust(a, a.mischung) == zusatz
			and front.zusatzverlust(a, a.mischung, true) == 0.5, "Späte Reserve zählt erst beim nächsten Sturm bis zur Untergrenze")
	a.zustand = 2.0
	a.aufmarsch = 80.0
	welt.werte.sturm_wirkung = 0.0
	pruefe(front.tage_bis_fall(a, 0.0, 1.0) == 1 and front.tage_bis_fall_bei_sturm(a, 0.0, 1.0) == 4,
			"Prognose trennt den offenen Durchbruch von einem möglichen Folgesturm")
	welt.ziehe([bogen], "A1L2")
	pruefe(front.zusatzverlust(a, a.mischung) == 8.0, "Abzug beendet die Teilnahme sofort")
	front.marschiere()
	welt.ziehe([bogen], a.ort)
	front.marschiere()
	pruefe(bogen.steht_in(a.ort) and mauer.berechtigt.is_empty(), "Rückkehr hilft erst beim nächsten Durchbruch")
	front.oeffne_durchbruch(a)
	welt.tausche_platz(a.ort, 0, bogen)
	welt.tausche_platz(a.ort, 0, front.trupps[0])
	pruefe(bogen not in mauer.berechtigt and mauer.berechtigt.size() == 1, "Platztausch beendet die Teilnahme dauerhaft")
	welt.setze_haltung(a.ort, SimWerte.FELD)
	pruefe(front.verteidigung(a) > staerke and mauer.berechtigt.is_empty(), "Das Feld verteidigt täglich")
	welt.setze_haltung(a.ort, SimWerte.RESERVE)
	pruefe(mauer.berechtigt.is_empty(), "Zurückschalten stellt die Berechtigungen nicht wieder her")
	front.oeffne_durchbruch(a)
	mauer.zerstoere()
	pruefe(mauer.berechtigt.is_empty() and front.verteidigung(a) > staerke, "Ohne Mauer gilt das Feld")
	welt._linien_fallen([a])
	pruefe(_abgelehnt(welt, welt.setze_haltung.bind("A1L1", SimWerte.RESERVE)), "Gefallene Linie lehnt Haltung ab")


## Gleicher Sturmtag mit Feld und mit Reserve: Die Reserve senkt den Zusatzverlust,
## fehlt aber in der täglichen Verteidigung.
func _teste_reserve_gesamtverlust() -> void:
	var zusatz: Dictionary[String, float] = {}
	var gesamt: Dictionary[String, float] = {}
	for haltung: String in [SimWerte.FELD, SimWerte.RESERVE]:
		var welt: Welt = _reservewelt()
		welt.setze_haltung("A1L1", haltung)
		var a: Front.Abschnitt = welt.front.abschnitte[0]
		welt.front.oeffne_durchbruch(a, true)
		zusatz[haltung] = welt.front.zusatzverlust(a, a.mischung)
		var vorher: float = a.zustand
		welt.front.schlacht(100.0, 100.0, 1.0, welt.rng)
		gesamt[haltung] = vorher - a.zustand
	pruefe(zusatz[SimWerte.RESERVE] < zusatz[SimWerte.FELD] and gesamt[SimWerte.RESERVE] > gesamt[SimWerte.FELD],
			"Mit Reserve sinkt der Zusatzverlust (%.2f statt %.2f), der Tag kostet trotzdem mehr (%.2f statt %.2f)"
			% [zusatz[SimWerte.RESERVE], zusatz[SimWerte.FELD], gesamt[SimWerte.RESERVE], gesamt[SimWerte.FELD]])


## Die Prognose rechnet die Reserve hinter stehender Mauer nicht in die tägliche Verteidigung.
func _teste_reserve_prognose() -> void:
	var reserve: Welt = _reservewelt()
	var feld: Welt = _reservewelt()
	feld.setze_haltung("A1L1", SimWerte.FELD)
	var ohne: Welt = _reservewelt()
	ohne.front.trupps.erase(ohne.front.trupps[2])
	var tage: Array[float] = []
	for welt: Welt in [reserve, feld, ohne]:
		tage.append(welt.front.tage_bis_fall(welt.front.abschnitte[0], 30.0, 1.0))
	pruefe(tage[0] < tage[1] and tage[0] == tage[2],
			"Prognose ohne Durchbruch: Reserve %d Tage wie ohne den Trupp (%d), Feld %d Tage" % [tage[0], tage[2], tage[1]])


func _teste_reserve_laden() -> void:
	var welt: Welt = _reservewelt()
	var pfad: String = _spielstand_pfad("reserve")
	var a: Front.Abschnitt = welt.front.abschnitte[0]
	welt.front.oeffne_durchbruch(a, true)
	welt.front.schlacht(20.0, 20.0, 1.0, welt.rng)
	welt.front.stelle_auf(a.ort, 50.0, SimWerte.REITER)
	welt.front.stelle_auf("A2L1", 5.0, SimWerte.REITER)
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and _abdruck(geladen) == _abdruck(welt), "Laden erhält nur die ursprüngliche Reserve und die Sturmsummen")
	if geladen != null:
		var b: Front.Abschnitt = geladen.front.abschnitte[0]
		pruefe(geladen.front.zusatzverlust(b, b.mischung) == welt.front.zusatzverlust(a, a.mischung), "Gleicher Zusatz nach Laden")
		for i in 5:
			welt.beende_tag()
			geladen.beende_tag()
			pruefe(_abdruck(geladen) == _abdruck(welt), "Gleiche Fortsetzung am Durchbruch")
	var echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	for fall: Dictionary in [{"haltung": "falsch"}, {"haltung": "feld"}, {"berechtigt": [0]}, {"berechtigt": [2, 2]},
			{"berechtigt": [4]}, {"berechtigt": [-1]}, {"berechtigt": [5]}, {"berechtigt": ["2"]}]:
		var daten: Dictionary = bytes_to_var(echt.slice(Spielstand.KENNUNG.length() + 8))
		var teil: Dictionary = daten["front"]["mauern"]["A1L1"]
		teil.merge(fall, true)
		var datei := FileAccess.open(pfad, FileAccess.WRITE)
		datei.store_buffer(_mit_spielstand_daten(echt, daten))
		datei.close()
		var ergebnis: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
		pruefe(ergebnis.welt == null and ergebnis.fehler.contains("A1L1"), "Ungültige Reserve abgelehnt: %s" % [fall])
	_entferne(pfad)


func _teste_sturmmessung() -> void:
	var welt: Welt = _reservewelt()
	var front: Front = welt.front
	var a: Front.Abschnitt = front.abschnitte[0]
	a.zustand = 20.0
	front.oeffne_durchbruch(a, true)
	var gefallene: Array[Front.Abschnitt] = front.schlacht(200.0, 200.0, 1.0, welt.rng)
	welt._linien_fallen(gefallene)
	pruefe(a.zustand == 100.0 and front.stuerme["sturm_verlust"] == 20.0 and front.stuerme["vorbereitet_sturm_fall"] == 1,
			"Beim Fall zählen höchstens die 20 Restpunkte vor Wiederherstellung")
	for i in 2:
		front.oeffne_durchbruch(a, true)
		front.schlacht(0.0, 0.0, 1.0, welt.rng)
	front.schliesse_durchbruch(a)
	front.schlacht(0.0, 0.0, 1.0, welt.rng)
	pruefe(front.stuerme["stuerme"] == 3 and front.stuerme["sturm_verlust"] == 36.0
			and front.stuerme["sturm_geschlossen"] == 1, "Folgesturm zählt keinen Tag doppelt, Schließen beendet die Messung")


func _teste_haltung_bot() -> void:
	for variante in Bot.FRONTEN:
		var welt := Welt.new(_kernwerte(), 1, "mittel", "gemischt", 0, variante)
		var a: Front.Abschnitt = welt.front.abschnitte[0]
		var mauer: Front.Mauer = welt.front.mauern[a.ort]
		mauer.stufe = 1
		mauer.zustand = 100.0
		welt.front.besetze(a.ort)
		a.mischung = _mischung(0.6, 0.2, 0.2)
		a.aufmarsch = 80.0
		welt.spieler.haltung_setzen(welt)
		pruefe((mauer.haltung == SimWerte.RESERVE) == (variante == Bot.KONTERT)
				and (mauer.besatzung[0].art == SimWerte.SOLDATEN) == (variante == Bot.KONTERT),
				"Nur kontert tauscht bei Gefahr die Bogenschützen in die Reserve")
		a.aufmarsch = 0.0
		welt.spieler.haltung_setzen(welt)
		pruefe(mauer.haltung == SimWerte.FELD, "Nach der Gefahr gilt wieder Feld")
	var einsatz := Welt.new(_kernwerte(), 3, "mittel", "gemischt", 0, Bot.KONTERT)
	var linie: Front.Abschnitt = einsatz.front.abschnitte[0]
	var bau: Front.Mauer = einsatz.front.mauern[linie.ort]
	bau.stufe = 1
	bau.zustand = 100.0
	einsatz.front.besetze(linie.ort)
	einsatz.werte.durchbruch_chance = 100.0
	einsatz.fuehre_aus(Option.new("energie", -1, 1))
	pruefe(not bau.berechtigt.is_empty() and bau.haltung == SimWerte.RESERVE,
			"Schon am ersten Höllentag steht die Reserve bereit und bleibt am offenen Durchbruch")
	einsatz.front.schliesse_durchbruch(linie)
	einsatz.spieler.haltung_setzen(einsatz)
	pruefe(bau.haltung == SimWerte.FELD and bau.berechtigt.is_empty(), "Nach Einsatz und Schließung gilt wieder Feld")
	var erholung := Welt.new(_kernwerte(), 3, "mittel", "gemischt", 0, Bot.KONTERT)
	var ort: Front.Abschnitt = erholung.front.abschnitte[0]
	var stand: Front.Mauer = erholung.front.mauern[ort.ort]
	stand.stufe = 1
	stand.zustand = 100.0
	erholung.front.besetze(ort.ort)
	erholung.werte.durchbruch_chance = 0.0
	erholung.setze_haltung(ort.ort, SimWerte.RESERVE)
	erholung.front.oeffne_durchbruch(ort)
	ort.durchbruch_tage = 1
	erholung.held.regeneration = 1
	erholung.beende_tag()
	pruefe(erholung.ende.is_empty() and ort.durchbruch_tage == 0 and ort.aufmarsch < erholung.werte.sturm_minimum
			and stand.haltung == SimWerte.FELD, "Läuft der Durchbruch in der Regeneration ab, gilt danach wieder Feld")
	var welt: Welt = _reservewelt()
	welt.werte.schalte_ab("befestigungen")
	pruefe(not welt.front.in_reserve(welt.front.trupps[2]), "Abgeschaltete Befestigungen erzwingen Feldwirkung")
	welt.werte.schalte_ab("haltung")
	pruefe(not welt.setze_haltung("A1L1", SimWerte.RESERVE).is_empty(), "Abgeschaltete Haltung weist Befehle ab")


func _teste_feste_auftraege() -> void:
	var welt := Welt.new(_kernwerte(), 1, "mittel", "gemischt", 0, Bot.FAUL)
	var eigene: Front.Abschnitt = welt.front.abschnitte[0]
	var andere: Front.Abschnitt = welt.front.abschnitte[1]
	welt.erz = 20.0
	welt.spieler.verwalte(welt)
	pruefe(welt.produktion_sammelpunkt == eigene.ort and welt.produktion_art.is_empty() and welt.front.mauern[eigene.ort].bautage == 2,
			"Faul produziert vom ersten Tag an reihum für die eigene Linie und befestigt dort")
	var arten: Array[String] = []
	for i in 3:
		welt.versorgung = welt.werte.einheit_kosten
		welt.beende_tag()
		arten.append(welt.laufende_produktion()[-1]["art"])
		# Ein sichtbares Heer und die knappste Prognose an einer fremden Linie.
		andere.zustand = 35.0
		andere.aufmarsch = 80.0
		andere.mischung = _mischung(0.1, 0.2, 0.7)
		welt.spieler.verwalte(welt)
	pruefe(arten == SimWerte.KERNARTEN and welt.front.trupps[-1].zielort() == eigene.ort
			and welt.trupps_in(eigene.ort).size() == SimWerte.START_TRUPPS,
			"Faul hält Folge und Sammelpunkt trotz sichtbarer Gefahr anderswo ein und verlegt niemanden")
	welt._linien_fallen([eigene, andere])
	andere.zustand = 1.0
	welt.erz = 20.0
	welt.front.stelle_auf(SimWerte.BASIS, 10.0, SimWerte.SOLDATEN)
	welt.spieler.verwalte(welt)
	pruefe(welt.produktion_sammelpunkt == "A1L2" and welt.front.trupps[-1].zielort() == "A1L2"
			and welt.front.mauern[eigene.ort].bautage == 2 and welt.front.mauern[andere.ort].bautage == 0 and welt.statistik["bitten"] == 0,
			"Faul folgt der aktiven eigenen Linie auch mit Reserve und Erz, ohne taktische Bitten")


func _teste_gegenart() -> void:
	for fall: Array in [[_mischung(0.6, 0.2, 0.2), "bogenschuetzen"], [_mischung(0.2, 0.6, 0.2), "soldaten"],
			[_mischung(0.2, 0.2, 0.6), "reiter"]]:
		var welt := Welt.new(_kernwerte(), 2, "mittel", "gemischt", 0, Bot.KONTERT)
		welt.front.abschnitte[0].aufmarsch = 60.0
		welt.setze_mischung(0, fall[0])
		welt.erz = 20.0
		welt.versorgung = welt.werte.einheit_kosten
		welt.spieler.verwalte(welt)
		welt.beende_tag()
		pruefe(_arten_in_arbeit(welt) == [fall[1]] and welt.laufende_produktion()[0]["sammelpunkt"] == "A1L1"
				and welt.erz_bau == 10.0 and welt.erz == 10.0 - welt.werte.erzkosten(fall[1]),
				"Kontert baut am bedrohten Ort die Gegenart %s und zahlt genau einmal" % fall[1])
	var arm := Welt.new(_kernwerte(), 2, "mittel", "gemischt", 0, Bot.KONTERT)
	arm.front.abschnitte[1].aufmarsch = 60.0
	arm.setze_mischung(1, _mischung(0.2, 0.2, 0.6))
	arm._produktion_folge = SimWerte.KERNARTEN.find("reiter")
	arm.spieler.verwalte(arm)
	pruefe(arm.produktion_art.is_empty() and arm.naechste_art() == "soldaten" and arm.produktion_sammelpunkt == "A2L1",
			"Kontert lässt ohne Erz die automatische Folge die Reiter überspringen")
	arm.erz = arm.werte.reiter_erz
	arm.versorgung = 2.0 * arm.werte.einheit_kosten
	arm.spieler.verwalte(arm)
	arm.beende_tag()
	pruefe(_arten_in_arbeit(arm) == ["reiter", "soldaten"] and arm.produktion_art.is_empty(),
			"Kontert produziert auch weiter, wenn der vorige Start das letzte Erz verbraucht hat")


func _teste_sturmgefahr() -> void:
	# Bogenschützen brauchen zwei Tage. 16 erscheint als 20, 14 als 10.
	for fall: Array in [[16.0, 0, 2, true], [14.0, 0, 2, false], [20.0, 1, 2, false], [20.0, 0, 1, false]]:
		var welt := Welt.new(_kernwerte(), 1, "mittel", "gemischt", 0, Bot.KONTERT)
		var ziel: Front.Abschnitt = welt.front.abschnitte[1]
		ziel.mischung = _mischung(0.6, 0.2, 0.2)
		ziel.aufmarsch = fall[0]
		ziel.sturm_tage = fall[1]
		var verlust: float = welt.front.verlust(welt.grunddruck() + 20.0 * welt.werte.sturm_wirkung,
				ziel.truppen_kirche) + welt.werte.durchbruch_verlust
		ziel.zustand = (fall[2] - 0.5) * verlust
		welt.spieler.verwalte(welt)
		welt.spieler.verwalte(welt)
		var unterwegs: Array[String] = []
		for trupp in welt.front.trupps:
			if trupp.unterwegs() and trupp.zielort() == ziel.ort:
				unterwegs.append(trupp.art)
		pruefe(unterwegs == (["bogenschuetzen"] if fall[3] else []),
				"Kontert berücksichtigt sichtbare Sturmgefahr, Ankunft und bereits Marschierende: %s" % [fall])


## Zwei Kirchenabschnitte mit Brechern vor der Linie, beide mit sichtbarer Sturmgefahr.
func _teste_mehrere_sturmgefahren() -> void:
	for reisezeit: bool in [true, false]:
		var werte := _kernwerte()
		if not reisezeit:
			werte.schalte_ab("reisezeit")
		var welt := Welt.new(werte, 1, "mittel", "gemischt", 0, Bot.KONTERT)
		var eigene: Array[Trupp] = []
		for nummer: int in [1, 2]:
			var abschnitt: Front.Abschnitt = welt.front.abschnitte[nummer]
			eigene.append(welt.front.stelle_auf(abschnitt.ort, 12.0, "bogenschuetzen"))
			abschnitt.aufmarsch = 40.0
			welt.setze_mischung(nummer, _mischung(0.6, 0.2, 0.2))
			abschnitt.zustand = 3.5 * (welt.front.verlust(welt.grunddruck() + 40.0 * welt.werte.sturm_wirkung,
					abschnitt.truppen_kirche) + welt.werte.durchbruch_verlust)
		welt.spieler.verwalte(welt)
		var ankunft: Array[int] = [0, 0]
		for trupp in welt.front.trupps:
			for i in 2:
				if trupp.art == "bogenschuetzen" and trupp.zielort() == welt.front.abschnitte[i + 1].ort:
					ankunft[i] += 1
		pruefe(not eigene[0].unterwegs() and eigene[0].ort == "A2L1" and not eigene[1].unterwegs() and eigene[1].ort == "A3L1"
				and ankunft == [2, 2],
				"Kontert verstärkt beide gefährdeten Orte, ohne ihre eigenen Bogenschützen abzuziehen (Reisezeit %s)" % reisezeit)
	# Ein einziger Bogenschütze erreicht beide Orte rechtzeitig. Abschnitt 2 fällt früher.
	var vorrang := Welt.new(_kernwerte(), 1, "mittel", "gemischt", 0, Bot.KONTERT)
	var bogen: Array[Trupp] = []
	for trupp in vorrang.front.trupps:
		if trupp.art == "bogenschuetzen":
			bogen.append(trupp)
	for trupp: Trupp in bogen.slice(1):
		vorrang.front.trupps.erase(trupp)
	vorrang.front.abschnitte[0].aufmarsch = 0.0
	for fall: Array in [[1, 90.0], [2, 50.0]]:
		var abschnitt: Front.Abschnitt = vorrang.front.abschnitte[fall[0]]
		abschnitt.aufmarsch = 20.0
		vorrang.setze_mischung(fall[0], _mischung(0.6, 0.2, 0.2))
		abschnitt.zustand = fall[1]
	var tage: Array[float] = []
	var reise: Array[int] = []
	for nummer: int in [1, 2]:
		var abschnitt: Front.Abschnitt = vorrang.front.abschnitte[nummer]
		tage.append(vorrang.front.tage_bis_fall_bei_sturm(abschnitt, vorrang.grunddruck(), 1.0))
		reise.append(Trupp.reisezeit(vorrang.werte, bogen[0].ort, vorrang.front.weg(bogen[0].ort, abschnitt.ort), bogen[0].tempo))
	vorrang.spieler.verwalte(vorrang)
	pruefe(tage[1] < tage[0] and reise[0] <= tage[0] and reise[1] <= tage[1] and bogen[0].zielort() == "A3L1",
			"Kontert schickt einen knappen Trupp zum Ort mit der kürzeren Haltedauer: Tage %s, Reise %s" % [tage, reise])


func _teste_frontbefehle() -> void:
	for variante in Bot.FRONTEN:
		var befehle: Array[Array] = []
		for fall: Array in [[16.0, 0, _mischung(0.55, 0.3, 0.15)], [24.0, 3, _mischung(0.68, 0.12, 0.2)]]:
			var welt := Welt.new(_kernwerte(), 4, "mittel", "gemischt", 0, variante)
			var ziel: Front.Abschnitt = welt.front.abschnitte[1]
			ziel.aufmarsch = fall[0]
			ziel.portale = fall[1]
			welt.setze_mischung(1, fall[2])
			welt.front.stelle_auf(ziel.ort, 10.0, "reiter")
			welt.front.stelle_auf(SimWerte.BASIS, 10.0, "soldaten")
			welt.erz = 20.0
			# Dieselbe Heldenaktion (Warten), vor dem Tageswechsel nur die Befehle vergleichen.
			welt.spieler.verwalte(welt)
			var stand: Array = [welt.produktion_art, welt.produktion_sammelpunkt, welt.erz, welt.statistik["bitten"]]
			for abschnitt in welt.front.abschnitte:
				stand.append(abschnitt.truppen_kirche)
			for ort in welt.front.mauern:
				stand.append(welt.front.mauern[ort].bautage)
			for trupp in welt.front.trupps:
				stand.append(trupp.zielort())
			befehle.append(stand)
			welt.beende_tag()
		pruefe(befehle[0] == befehle[1], "%s: Gleiche Sicht und Heldenaktion ergeben gleiche Frontbefehle" % variante)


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
		welt.spieler._lage_erfassen(welt, true)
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


## Regeln aus T59, ohne das Gefangenenmodell: Fällt eine Linie, liegen Gefangene in der
## Hölle. Ein erfolgreicher Einsatz bringt einen Anteil davon an den Abschnitt, den der
## Spieler zuweist. Misserfolg, Tod und eine abgeschaltete Regel befreien niemanden.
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
	werte.schalte_ab("gefangene")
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


## Gefangene zählen in Menschen: Durchbruch, Linienfall und Rückzugsverlust füllen den
## Vorrat, und der Vorrat speist das Budget des Fürsten (Plan 4d, Gefangene).
func _teste_gefangene() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", Welt.OHNE_BOT, 0)
	var start: float = werte.gefangene_start
	welt.fuerst.budget = 0.0
	welt.fuerst.handle(welt)
	var anfangs: float = welt.fuerst.budget
	welt.gefangene = start / 2.0
	var halb: float = welt.budgetzuwachs()
	welt.gefangene = 0.0
	welt.fuerst.handle(welt)
	pruefe(start > 0.0 and is_equal_approx(anfangs, 1.1) and is_equal_approx(halb, 0.85)
			and is_equal_approx(welt.fuerst.budget - anfangs, 0.6),
			"Das Budget wächst anfangs um 1,1 je Tag, bei halbem Vorrat um 0,85 und bei geleertem um 0,6")
	var fester := SimWerte.new()
	var mehr := Welt.new(fester, 1, "mittel", Welt.OHNE_BOT, 0)
	pruefe(fester.setze("fuerst_budget_fest=0.8,fuerst_budget_variabel=0.5").is_empty() and is_equal_approx(mehr.budgetzuwachs(), 1.3)
			and is_equal_approx(mehr.budgetzuwachs() - 0.8, anfangs - werte.fuerst_budget_fest),
			"Ein anderer fester Anteil lässt den Zuwachs je Gefangenem gleich")
	var ohne := SimWerte.new()
	var alt := Welt.new(ohne, 1, "mittel", Welt.OHNE_BOT, 0)
	pruefe("gefangene" in Lauf.ABSCHALTBAR and ohne.schalte_ab("gefangene") and alt.budgetzuwachs() == 1.0,
			"Ohne das Gefangenenmodell wächst das Budget fest")
	# 1.000 nicht Evakuierte und 20 Stärke Rückzugsverlust der Kirche.
	var fall := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
	var abschnitt: Front.Abschnitt = fall.front.abschnitte[1]
	abschnitt.bevoelkerung = 1000.0
	abschnitt.truppen_kirche = 80.0
	fall._linien_fallen([abschnitt])
	pruefe(is_equal_approx(fall.gefangene, start + 1100.0) and is_equal_approx(fall.verschleppte, 1100.0)
			and fall.verlorene == 1000.0 and abschnitt.truppen_kirche == 60.0,
			"Der Linienfall verschleppt 1.000 nicht Evakuierte und die Hälfte von 20 Stärke Rückzugsverlust: 1.100 Gefangene")
	var ruhig := SimWerte.new()
	ruhig.verschleiss_truppen = 0.0
	var bruch := Welt.new(ruhig, 2, "mittel", Welt.OHNE_BOT, 0)
	bruch.kirche.reserve = 0.0
	abschnitt = bruch.front.abschnitte[1]
	abschnitt.bevoelkerung = 1000.0
	abschnitt.truppen_kirche = 80.0
	abschnitt.durchbruch_tage = 2
	abschnitt.zustand = 0.0
	bruch.tag_vergeht()
	pruefe(abschnitt.linie == 1 and is_equal_approx(bruch.verschleppte_heute, 1100.0) and is_equal_approx(bruch.verlorene, 1000.0)
			and is_equal_approx(bruch.gefangene, start + 1100.0),
			"Auch mit Durchbruch am Falltag kommen 1.100 Gefangene hinzu, jeder Verschleppte ist einmal verloren")
	var eigene := Welt.new(SimWerte.new(), 2, "mittel", Welt.OHNE_BOT, 0)
	abschnitt = eigene.front.abschnitte[0]
	abschnitt.bevoelkerung = 0.0
	var truppen: float = abschnitt.truppen_eigen
	eigene._linien_fallen([abschnitt])
	pruefe(is_equal_approx(eigene.verschleppte, truppen * ruhig.rueckzug_verlust * 0.5 * ruhig.menschen_je_staerke) and eigene.verlorene == 0.0,
			"Die Hälfte des Rückzugsverlusts eigener Trupps gerät in Ketten, 10 Menschen je Stärkepunkt")
	werte.profile["mittel"].endkampf = 1.0
	var thron := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	abschnitt = thron.front.abschnitte[0]
	abschnitt.linie = 1
	abschnitt.bevoelkerung = 500.0
	thron._linien_fallen([abschnitt])
	pruefe(abschnitt.wiederhergestellt and is_equal_approx(thron.verschleppte, 500.0),
			"Ein gewonnener Endkampf verschleppt die nicht Evakuierten, aber keine Truppen")
	# Jeder Tag öffnet sofort einen Durchbruch, der Fürst stürmt nie.
	var offen := SimWerte.new()
	offen.durchbruch_chance = 1000.0
	offen.sturm_minimum = 1e9
	var tage := Welt.new(offen, 3, "mittel", Welt.OHNE_BOT, 0)
	for linie in tage.front.abschnitte:
		linie.truppen_kirche = 1000.0
	tage.tag_vergeht()
	var eroeffnung: bool = tage.verschleppte_heute == 0.0 and tage.verschleppte == 0.0
	var je_tag: bool = true
	for i in offen.durchbruch_dauer:
		var erwartet: float = 0.0
		var rest: float = 0.0
		eroeffnung = eroeffnung and tage.front.abschnitte[1].durchbruch_tage == offen.durchbruch_dauer - i
		for linie in tage.front.abschnitte:
			erwartet += linie.bevoelkerung * 0.05
			rest += linie.bevoelkerung * 0.95 * (1.0 - offen.evakuierung_je_tag)
		tage.tag_vergeht()
		var bleibt: float = 0.0
		for linie in tage.front.abschnitte:
			bleibt += linie.bevoelkerung
		je_tag = je_tag and erwartet > 0.0 and is_equal_approx(tage.verschleppte_heute, erwartet) and is_equal_approx(bleibt, rest)
	var gesamt: float = tage.verschleppte
	tage.tag_vergeht()
	pruefe(eroeffnung and tage.verschleppte_heute == 0.0 and tage.verschleppte == gesamt,
			"Die Eröffnung eines Durchbruchs ohne Schaden verschleppt noch niemanden")
	pruefe(je_tag and tage.linien_gefallen() == 0 and is_equal_approx(tage.verlorene, gesamt)
			and is_equal_approx(tage.gefangene, start + gesamt),
			"Vom ersten bis zum letzten Tag mit Durchbruchsschaden gehen je 5 % des Bestands vor der Evakuierung in Ketten")
	# Ein offener Durchbruch ohne Schaden verschleppt niemanden.
	var schadlos := SimWerte.new()
	schadlos.durchbruch_chance = 1000.0
	schadlos.sturm_minimum = 1e9
	var gesetzt_schadlos: bool = schadlos.setze("durchbruch_verlust=0,reserve_untergrenze=0").is_empty()
	var ohne_schaden := Welt.new(schadlos, 3, "mittel", Welt.OHNE_BOT, 0)
	for linie in ohne_schaden.front.abschnitte:
		linie.truppen_kirche = 1000.0
	ohne_schaden.tag_vergeht()
	var bestand: float = ohne_schaden.front.abschnitte[1].bevoelkerung
	var war_offen: bool = ohne_schaden.front.abschnitte[1].durchbruch_tage > 0
	ohne_schaden.tag_vergeht()
	pruefe(gesetzt_schadlos and war_offen and bestand > 0.0 and ohne_schaden.verschleppte == 0.0 and ohne_schaden.gefangene == start,
			"Ein offener Durchbruch ohne Schaden verschleppt niemanden")
	# Fehlerfälle: Die Welt beginnt nicht, statt durch 0 zu teilen.
	for ungueltig: float in [0.0, -1.0]:
		var falsch := SimWerte.new()
		falsch.gefangene_start = ungueltig
		var keine := Welt.new(falsch, 1, "mittel", "gemischt", 0)
		keine.spiele()
		pruefe(keine.ende == "werte" and keine.ursache.contains("gefangene_start") and keine.tag == 0
				and keine.beende_tag() == "Die Welt ist beendet.", "Ein Startvorrat von %s wird beim Start der Welt gemeldet" % ungueltig)
	var gesetzt := SimWerte.new()
	pruefe(gesetzt.setze("gefangene_start=0").contains("positiv") and gesetzt.setze("gefangene_start=-5").contains("positiv")
			and gesetzt.setze("durchbruch_verschleppt=1.5").contains("0 bis 1") and gesetzt.setze("fuerst_budget_fest=-0.1").contains("ab 0")
			and gesetzt.gefangene_start == start and gesetzt.setze("fuerst_budget_fest=0,fuerst_budget_variabel=1").is_empty(),
			"--setze lehnt ungültige Werte für Gefangene ab und lässt die bisherigen stehen")
	var anteile := SimWerte.new()
	var bisher: Array[float] = anteile.befreiung_anteil.duplicate()
	var abgelehnt: bool = anteile.setze("befreiung_anteil=0/0.2/1.5/0.5").contains("befreiung_anteil") \
			and anteile.setze("befreiung_anteil=0/-0.1/0.35/0.5").contains("befreiung_anteil") and anteile.befreiung_anteil == bisher \
			and anteile.setze("befreiung_anteil=0/0/1/1").is_empty()
	anteile.befreiung_anteil[2] = 1.5
	pruefe(abgelehnt and anteile.pruefe_gefangene().contains("befreiung_anteil"),
			"Ein Anteil der Befreiung unter 0 oder über 1 wird bei --setze und beim Start der Welt abgelehnt")


## Nur ein erfolgreicher Einsatz des Bots befreit Gefangene. Sie kommen als Versorgung an, ohne Versorgung als Erz.
func _teste_gefangene_befreien() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", "hoelle", 0)
	var vorrat: float = welt.gefangene
	var zuwachs: float = welt.budgetzuwachs()
	welt._befreie_gefangene(2)
	pruefe(is_equal_approx(welt.befreite, vorrat * werte.befreiung_anteil[2]) and is_equal_approx(welt.gefangene, vorrat - welt.befreite)
			and is_equal_approx(welt.versorgung, welt.befreite * werte.versorgung_je_befreitem) and welt.front.trupps.size() == SimWerte.START_TRUPPS
			and welt.budgetzuwachs() < zuwachs and welt.verschleppte == 0.0,
			"Befreite kommen als Menschen in die Versorgung, der Vorrat und der Budgetzuwachs sinken")
	pruefe(is_equal_approx(welt.staerke_aus_befreiten(werte.einheit_kosten / werte.versorgung_je_befreitem), werte.einheit_staerke),
			"Die Versorgung der Befreiten zählt über Einheitenkosten und Stärke")
	var erz_werte := SimWerte.new()
	erz_werte.schalte_ab("versorgung")
	var als_erz := Welt.new(erz_werte, 1, "mittel", "hoelle", 0)
	als_erz._befreie_gefangene(2)
	pruefe(als_erz.versorgung == 0.0 and is_equal_approx(als_erz.erz, als_erz.staerke_aus_befreiten(als_erz.befreite) / erz_werte.befestigung_je_erz)
			and als_erz.erz > 0.0 and als_erz.erz_ertrag == als_erz.erz,
			"Ohne Versorgung kommt die Gutschrift der Befreiten als Erz an")
	var aussen := Welt.new(SimWerte.new(), 1, "mittel", Welt.OHNE_BOT, 0)
	aussen._befreie_gefangene(2)
	pruefe(aussen.befreite == 0.0 and aussen.gefangene == vorrat, "Ohne Bot befreit ein Einsatz niemanden")
	# --ohne befreite: Vorrat und Budget bleiben, nur die Befreiung und ihre Bewertung entfallen.
	var befreit: int = 0
	var niemand: bool = true
	var tode: int = 0
	var tod_leer: bool = true
	var misserfolg_leer: bool = true
	for seed_wert in range(1, 11):
		for fall: Array in [[true, 1.0, 0.0], [false, 1.0, 0.0], [true, 0.0, 0.0], [true, 1.0, 1.0]]:
			var probe := SimWerte.new()
			_test_profil(probe, fall[2], fall[1])
			if not fall[0]:
				probe.schalte_ab("befreite")
			var lauf := Welt.new(probe, seed_wert, "test", "hoelle", 0)
			var vor_fall: float = lauf.budgetzuwachs()
			lauf.front.abschnitte[1].zustand = 0.0
			lauf.tag_vergeht()
			var gefangen: float = lauf.gefangene
			var waechst: bool = gefangen > probe.gefangene_start and lauf.budgetzuwachs() > vor_fall
			lauf.fuehre_aus(Option.new("energie", -1, 1))
			var leer: bool = lauf.befreite == 0.0 and lauf.gefangene >= gefangen
			if not fall[0]:
				niemand = niemand and waechst and leer
			elif fall[2] == 1.0:
				if lauf.held.tode > 0:
					tode += 1
					tod_leer = tod_leer and leer
			elif fall[1] == 0.0:
				misserfolg_leer = misserfolg_leer and leer
			elif lauf.befreite > 0.0 and waechst:
				befreit += 1
	pruefe(befreit == 10, "Ein erfolgreicher Einsatz in der Hölle befreit Gefangene (%d von 10)" % befreit)
	pruefe(niemand, "Ohne Befreite erhöhen Verschleppte weiter Vorrat und Budget, ein erfolgreicher Einsatz befreit niemanden")
	pruefe(misserfolg_leer and tode >= 8 and tod_leer, "Misserfolg und Tod befreien niemanden (%d Tode von 10)" % tode)
	# Der Bot bewertet die Befreiung nur, wenn sie zählt und ein Produktionsort die Versorgung nutzt.
	var wert: Array[float] = []
	for fall: String in ["", "befreite", "ohne_ort", "versorgung"]:
		var probe := SimWerte.new()
		probe.schalte_ab(fall)
		var lage := Welt.new(probe, 1, "mittel", "hoelle", 0)
		if fall == "ohne_ort":
			lage.front.abschnitte[0].linie = 1
			lage.front.abschnitte[0].wiederhergestellt = true
		lage.spieler._lage_erfassen(lage, true)
		wert.append(lage.spieler.bewerte(lage, Option.new("energie", -1, 1)))
		if fall == "ohne_ort":
			probe.schalte_ab("befreite")
			wert.append(lage.spieler.bewerte(lage, Option.new("energie", -1, 1)))
	pruefe(wert[0] > wert[1] and is_equal_approx(wert[2], wert[3]) and is_equal_approx(wert[4], wert[0]),
			"Der Bot bewertet Befreite über die Stärke ihrer Versorgung, ohne Produktionsort entfällt der Wert")
	# Nach dem Laden stimmen Gefangene, Versorgung und der nächste Budgetzuwachs.
	var stand := Welt.new(SimWerte.new(), 4, "mittel", "hoelle", 0)
	stand.front.abschnitte[1].bevoelkerung = 1000.0
	stand.tag = 1
	stand._linien_fallen([stand.front.abschnitte[1]])
	stand._befreie_gefangene(1)
	var pfad: String = _spielstand_pfad("gefangene")
	var geladen: Welt = _gesichert_und_geladen(stand, pfad)
	pruefe(geladen != null and stand.verschleppte > 1000.0 and geladen.gefangene == stand.gefangene and geladen.versorgung == stand.versorgung
			and geladen.verschleppte == stand.verschleppte and geladen.verschleppte_heute == stand.verschleppte_heute
			and geladen.befreite == stand.befreite and geladen.budgetzuwachs() == stand.budgetzuwachs() and geladen.budgetzuwachs() != zuwachs,
			"Nach dem Laden stimmen Gefangene, Versorgung und nächster Budgetzuwachs")
	stand.gefangene += 100.0
	var fehler: String = Spielstand.speichere(stand, pfad)
	var falsch: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.new())
	pruefe(fehler.is_empty() and falsch.welt == null and falsch.fehler.contains("Anfangsvorrat"),
			"Ein Spielstand, dessen Gefangene nicht zu Verschleppten und Befreiten passen, wird abgelehnt")
	stand.gefangene = -1.0
	fehler = Spielstand.speichere(stand, pfad)
	falsch = Spielstand.lade(pfad, SimWerte.new())
	_entferne(pfad)
	pruefe(fehler.is_empty() and falsch.welt == null and falsch.fehler.contains("Negative Zahl Gefangener"),
			"Ein Spielstand mit negativem Vorrat Gefangener wird abgelehnt")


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
	var mauer: Front.Mauer = welt.front.mauern[ziel.ort]
	if mauer.bautage == 0 and mauer.stufe < welt.werte.mauer_kosten.size() and welt.erz >= welt.werte.mauer_kosten[mauer.stufe]:
		ok = ok and welt.baue_mauer(ziel.ort).is_empty()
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
		werte.schalte_ab("befestigungen")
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
	var gemeldet_erfolg := Welt.Ausgang.new("erfolg", 4.0, 12.0)
	pruefe(welt.fuehre_aus(energie, gemeldet_erfolg).is_empty() and welt.tag == 1
			and welt.erz == 12.0 and welt.held.energie == energie_held + 4.0
			and gemeldet_erfolg.energie_angekommen == 4.0 and gemeldet_erfolg.erz_angekommen == 12.0,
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
	pruefe(welt.baue_mauer(abschnitt.ort).is_empty() and welt.front.mauern[abschnitt.ort].bautage == 2
			and is_equal_approx(welt.erz, 2.0) and welt.held.energie == energie_held + 4.0,
			"Befestigen verbaut Erz der Basis im Abschnitt, die Energie des Helden bleibt")
	welt.held.energie = welt.held.aufstiegskosten() + 1.0
	var rueckhalt: float = welt.rueckhalt
	pruefe(welt.steige_auf().is_empty() and welt.held.kraft == 1 and is_equal_approx(welt.held.energie, 1.0)
			and is_equal_approx(welt.rueckhalt, rueckhalt - werte.kraft_rueckhalt)
			and welt.statistik["aufstiege"] == 1 and is_equal_approx(welt.erz, 2.0),
			"Aufsteigen kostet Energie des Helden und Rückhalt, das Erz der Basis bleibt")
	# Mit der Basis als Sammelpunkt warten fertige Einheiten in der Reserve. Bis dahin fällt in dieser Welt keine Linie.
	pruefe(welt.waehle_produktion("", SimWerte.BASIS).is_empty(), "Die Basis ist als Sammelpunkt wählbar")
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
	var bereit: Trupp = welt.reserve_trupps()[0] if welt.reserve_einheiten > 0 else null
	pruefe(welt.weise_zu(2).is_empty() and welt.reserve_einheiten == 0
			and _truppen_je_abschnitt(welt) == truppen and bereit.weg[-1] == "A3L1"
			and bereit.staerke == werte.einheit_staerke,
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


## Gespielte Befreite: Die Welt prüft die gemeldete Zahl vor dem Tag, zieht nur
## Angekommene von den Gefangenen ab und rechnet sie in Versorgung um. Nach Tiefe
## befreit sie dabei niemanden.
func _teste_befreite_von_aussen() -> void:
	var energie := Option.new("energie", -1, 1)
	var keine: Array[Dictionary] = []
	# Happy Path: 600 Befreite kommen an, verglichen mit derselben Welt ohne Befreite.
	var welt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var zwilling := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var ausgang := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 600)
	pruefe(welt.fuehre_aus(energie, ausgang).is_empty() and zwilling.fuehre_aus(energie, Welt.Ausgang.new("erfolg", 1.0, 0.0)).is_empty()
			and ausgang.befreite_angekommen == 600 and is_equal_approx(welt.befreite - zwilling.befreite, 600.0)
			and is_equal_approx(zwilling.gefangene - welt.gefangene, 600.0)
			and is_equal_approx(welt.versorgung - zwilling.versorgung, 600.0 * welt.werte.versorgung_je_befreitem)
			and welt.budgetzuwachs() < zwilling.budgetzuwachs() and welt.rng.state == zwilling.rng.state,
			"600 gemeldete Befreite fehlen danach den Gefangenen und bringen %s Versorgung, sonst verläuft der Tag gleich" % (
			600.0 * welt.werte.versorgung_je_befreitem))
	var pfad: String = _spielstand_pfad("befreite")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.befreite == welt.befreite and geladen.gefangene == welt.gefangene
			and geladen.versorgung == welt.versorgung, "Befreite, Gefangene und Versorgung stehen auch im Spielstand")
	_entferne(pfad)
	# Fehlerfall: Tod. Von den Befreiten fallen so viele zurück in Ketten wie Funde verloren gehen, aufgerundet.
	var tod_gilt: bool = true
	for paar: Array in [[600, 300], [7, 3], [1, 0]]:
		var getragen: int = paar[0]
		var erwartet: int = paar[1]
		var gestorben := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
		var vorrat: float = gestorben.gefangene
		var tot := Welt.Ausgang.new("tod", 0.0, 0.0, keine, getragen)
		tod_gilt = tod_gilt and gestorben.fuehre_aus(energie, tot).is_empty() and gestorben.held.tode == 1 \
				and tot.befreite_angekommen == erwartet and is_equal_approx(gestorben.befreite, erwartet) \
				and is_equal_approx(gestorben.gefangene, vorrat + gestorben.verschleppte - erwartet)
	pruefe(tod_gilt, "Nach dem Tod mindert nur der angekommene Teil den Vorrat: von 600 kommen 300, von 7 kommen 3, von 1 keiner an")
	# Abbruch durch das Zeitlimit und durch einen Endkampf: Niemand kommt an.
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
		var befreite_vorher: float = abgebrochen.befreite
		var gefangene_vorher: float = abgebrochen.gefangene
		var verschleppte_vorher: float = abgebrochen.verschleppte
		var zurueck := Welt.Ausgang.new("erfolg", 1.0, 1.0, keine, 600)
		abbruch_gilt = abbruch_gilt and abgebrochen.fuehre_aus(energie, zurueck).is_empty() and zurueck.befreite_angekommen == 0 \
				and abgebrochen.befreite == befreite_vorher \
				and is_equal_approx(abgebrochen.gefangene, gefangene_vorher + abgebrochen.verschleppte - verschleppte_vorher) \
				and (abgebrochen.ende == "zeitlimit" if grund == "zeitlimit" else abgebrochen.statistik["endkaempfe"] == 1)
	pruefe(abbruch_gilt, "Bricht ein Endkampf oder das Weltende den Einsatz ab, kommt kein Befreiter an, die Gefangenen bleiben")
	# Fehlerfälle: Die Welt lehnt den Ausgang vor jeder Änderung mit Meldung ab.
	var pruef := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var zu_viele := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, pruef.befreibare() + 1)
	pruefe(pruef.befreibare() == 5000 and _abgelehnt(pruef, pruef.fuehre_aus.bind(energie, zu_viele))
			and pruef.fuehre_aus(energie, zu_viele) == "Der Einsatz meldet 5001 Befreite, befreien lassen sich heute höchstens 5000.",
			"Mehr Befreite als Gefangene zu Einsatzbeginn lehnt die Welt mit einer Meldung ab")
	var negativ := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, -1)
	pruefe(_abgelehnt(pruef, pruef.fuehre_aus.bind(energie, negativ)) and pruef.fuehre_aus(energie, negativ).contains("ab 0, nicht -1"),
			"Eine negative Zahl Befreiter lehnt die Welt mit einer Meldung ab")
	pruef.front.oeffne_durchbruch(pruef.front.abschnitte[1])
	var verteidigen := Option.new("verteidigen", 1)
	var aus_verteidigung := Welt.Ausgang.new("erfolg", 0.0, 0.0, keine, 1)
	pruefe(_abgelehnt(pruef, pruef.fuehre_aus.bind(verteidigen, aus_verteidigung))
			and pruef.fuehre_aus(verteidigen, aus_verteidigung) == "Ein Verteidigungseinsatz befreit keine Gefangenen.",
			"Befreite aus einem Verteidigungseinsatz lehnt die Welt mit einer Meldung ab")
	for regel: String in ["gefangene", "befreite"]:
		var werte := SimWerte.new()
		werte.schalte_ab(regel)
		var ohne := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
		var einer := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 1)
		pruefe(ohne.befreibare() == 0 and _abgelehnt(ohne, ohne.fuehre_aus.bind(energie, einer))
				and ohne.fuehre_aus(energie, einer).contains("höchstens 0"),
				"Ohne die Regel „%s“ lässt sich niemand befreien, die Welt lehnt gemeldete Befreite ab" % regel)
	# Mit Bot: Ein gespielter Erfolg ohne Befreite befreit niemanden nach Tiefe.
	var bot := Welt.new(SimWerte.new(), 3, "mittel", "gemischt", 0)
	var bot_option: Option = null
	for option in bot.optionen_held():
		if option.art == "energie" and option.tiefe == 1:
			bot_option = option
	var vorrat_bot: float = bot.gefangene
	pruefe(bot_option != null and bot.fuehre_aus(bot_option, Welt.Ausgang.new("erfolg", 1.0, 0.0)).is_empty()
			and bot.befreite == 0.0 and is_equal_approx(bot.gefangene, vorrat_bot + bot.verschleppte),
			"Ein gespielter Erfolg befreit auch mit Bot nur die gemeldeten Menschen, nicht den Anteil der Tiefe")


## Ein gespielter Einsatz meldet höchstens einen befreiten Offizier. Die Welt
## übernimmt nur ihn, ohne eigenen Wurf. Bei Tod und Abbruch kommt keiner an.
func _teste_offizier_von_aussen() -> void:
	var energie := Option.new("energie", -1, 1)
	var keine: Array[Dictionary] = []
	# Happy Path: Der Offizier kommt am Thron an, sonst verläuft der Tag wie ohne ihn.
	var welt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var zwilling := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var ausgang := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 1)
	pruefe(welt.fuehre_aus(energie, ausgang).is_empty() and zwilling.fuehre_aus(energie, Welt.Ausgang.new("erfolg", 1.0, 0.0)).is_empty()
			and ausgang.offizier_angekommen == 1 and welt.front.offiziere.size() == 1 and welt.statistik["offiziere"] == 1
			and welt.wartende_offiziere() == welt.front.offiziere and welt.front.offiziere[0].tempo == 2.0
			and zwilling.front.offiziere.is_empty() and welt.rng.state == zwilling.rng.state,
			"Ein gemeldeter Offizier steht danach mit Tempo 2 am Thron, ohne weiteren Wurf der Welt")
	var zweiter := Welt.Ausgang.new("misserfolg", 0.0, 0.0, keine, 0, 1)
	pruefe(welt.fuehre_aus(energie, zweiter).is_empty() and zweiter.offizier_angekommen == 2
			and welt.wartende_offiziere().size() == 2, "Auch nach einem Misserfolg kommt er an, ein zweiter wartet ebenfalls am Thron")
	var pfad: String = _spielstand_pfad("offizier_aussen")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	_entferne(pfad)
	pruefe(geladen != null and geladen.front.offiziere.size() == 2 and geladen.wartende_offiziere().size() == 2,
			"Die befreiten Offiziere stehen auch im Spielstand")
	# Fällt seine Linie, nennt der Bericht des Tages ihn. Der Bericht bleibt beim Laden gültig.
	var gefallen := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var vorne: Offizier = gefallen.front.befreie_offizier()
	vorne.ankommen("A1L1")
	gefallen.front.abschnitte[0].zustand = 0.01
	var tag_ende: String = gefallen.beende_tag()
	var nennt: bool = false
	for ereignis in gefallen.bericht:
		nennt = nennt or (ereignis["art"] == "offizier" and ereignis["ort"] == "A1L1" and ereignis["wert"] == 1.0
				and ereignis["tag"] == 1)
	var bericht_geladen: Welt = _gesichert_und_geladen(gefallen, pfad)
	_entferne(pfad)
	pruefe(tag_ende.is_empty() and nennt and vorne.in_ketten and bericht_geladen != null and bericht_geladen.bericht == gefallen.bericht,
			"Der Bericht des Tages nennt den Offizier in Ketten, auch nach dem Laden: %s" % [gefallen.bericht])
	# Tod: Ein gefesselter Offizier bleibt in Ketten, kein neuer entsteht.
	var gestorben := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var gefesselt: Offizier = gestorben.front.befreie_offizier()
	gefesselt.kette()
	var tot := Welt.Ausgang.new("tod", 0.0, 0.0, keine, 0, 1)
	pruefe(gestorben.fuehre_aus(energie, tot).is_empty() and gestorben.held.tode == 1 and tot.offizier_angekommen == 0
			and gefesselt.in_ketten and gestorben.front.offiziere.size() == 1 and gestorben.statistik["offiziere"] == 0,
			"Stirbt der Held, kommt der Offizier nicht an und liegt wieder in Ketten")
	# Abbruch durch das Zeitlimit und durch einen Endkampf: Niemand kommt an.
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
		var zurueck := Welt.Ausgang.new("erfolg", 1.0, 1.0, keine, 0, 1)
		abbruch_gilt = abbruch_gilt and abgebrochen.fuehre_aus(energie, zurueck).is_empty() and zurueck.offizier_angekommen == 0 \
				and abgebrochen.front.offiziere.is_empty() \
				and (abgebrochen.ende == "zeitlimit" if grund == "zeitlimit" else abgebrochen.statistik["endkaempfe"] == 1)
	pruefe(abbruch_gilt, "Bricht ein Endkampf oder das Weltende den Einsatz ab, kommt kein Offizier an")
	# Fehlerfälle: Die Welt lehnt den Ausgang vor dem Tagesfortschritt mit Meldung ab.
	var pruef := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var zwei := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 2)
	pruefe(_abgelehnt(pruef, pruef.fuehre_aus.bind(energie, zwei)) and pruef.tag == 0
			and pruef.fuehre_aus(energie, zwei) == "Ein Einsatz bringt höchstens einen Offizier, gemeldet sind 2.",
			"Zwei Offiziere in einem Einsatz lehnt die Welt mit einer Meldung ab")
	var negativ := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, -1)
	pruefe(_abgelehnt(pruef, pruef.fuehre_aus.bind(energie, negativ)), "Eine negative Zahl Offiziere lehnt die Welt ab")
	pruef.front.oeffne_durchbruch(pruef.front.abschnitte[1])
	var aus_verteidigung := Welt.Ausgang.new("erfolg", 0.0, 0.0, keine, 0, 1)
	pruefe(_abgelehnt(pruef, pruef.fuehre_aus.bind(Option.new("verteidigen", 1), aus_verteidigung))
			and pruef.fuehre_aus(Option.new("verteidigen", 1), aus_verteidigung) == "Ein Verteidigungseinsatz befreit keinen Offizier.",
			"Einen Offizier aus einem Verteidigungseinsatz lehnt die Welt mit einer Meldung ab")
	var ohne_werte := SimWerte.new()
	ohne_werte.schalte_ab("geister")
	var ohne := Welt.new(ohne_werte, 3, "mittel", Welt.OHNE_BOT, 0)
	var einer := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 1)
	pruefe(_abgelehnt(ohne, ohne.fuehre_aus.bind(energie, einer)) and ohne.fuehre_aus(energie, einer).contains("Geister"),
			"Ohne Geister lehnt die Welt einen gemeldeten Offizier ab")
	# Mit Bot: Ein gespielter Erfolg ohne Offizier würfelt keinen aus, auch bei Chance 1.
	var sicher := SimWerte.new()
	sicher.offizier_chance.fill(1.0)
	var bot := Welt.new(sicher, 3, "mittel", "gemischt", 0)
	var bot_option: Option = null
	for option in bot.optionen_held():
		if option.art == "energie" and option.tiefe == 1:
			bot_option = option
	pruefe(bot_option != null and bot.fuehre_aus(bot_option, Welt.Ausgang.new("erfolg", 1.0, 0.0)).is_empty()
			and bot.front.offiziere.is_empty(), "Ein gespielter Erfolg bringt auch mit Bot und Chance 1 nur den gemeldeten Offizier")


## Ein gespielter Einsatz meldet über ihre Kennung höchstens eine Legende. Die Welt
## prüft Quelle, Kennung und Verfügbarkeit vor dem Tagesfortschritt und würfelt
## keinen zweiten Fund. Bei lebender Rückkehr steht dieselbe Legende am Thron,
## bei Tod, Rückruf oder Weltende bleibt sie in Ketten.
func _teste_legende_von_aussen() -> void:
	var energie := Option.new("energie", -1, 1)
	var keine: Array[Dictionary] = []
	var alvar: String = SimWerte.LEGENDE
	# Happy Path: Die Linie fällt während der Abrechnung, die Legende kommt trotzdem an.
	var welt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var zwilling := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	pruefe(welt.verfuegbare_legende() == alvar and zwilling.verfuegbare_legende() == alvar,
			"Vor dem ersten Fund ist die einzige Legende verfügbar")
	for probe: Welt in [welt, zwilling]:
		probe.front.abschnitte[0].zustand = 0.01
	var ausgang := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 0, alvar)
	pruefe(welt.fuehre_aus(energie, ausgang).is_empty() and zwilling.fuehre_aus(energie, Welt.Ausgang.new("erfolg", 1.0, 0.0)).is_empty()
			and welt.front.abschnitte[0].linie == 1 and ausgang.legende_angekommen == alvar
			and welt.front.legende.steht_in(SimWerte.BASIS) and welt.front.legende.tempo == 2.0 and welt.front.legendenfunde == 1
			and zwilling.front.legendenfunde == 0 and welt.rng.state == zwilling.rng.state and welt.verfuegbare_legende().is_empty(),
			"Nach einem Linienfall während der Abrechnung steht Alvar am Thron, ohne weiteren Wurf der Welt")
	pruefe(welt.sende_legende("A1L2").is_empty() and welt.front.legende.zielort() == "A1L2",
			"Die befreite Legende lässt sich zuweisen")
	# Fehlerfälle: Die Welt lehnt vor dem Tagesfortschritt mit Meldung ab.
	var pruef := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var unbekannt := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 0, "Unbekannt")
	pruefe(_abgelehnt(pruef, pruef.fuehre_aus.bind(energie, unbekannt)) and pruef.tag == 0
			and pruef.fuehre_aus(energie, unbekannt) == "Unbekannter Kamerad: Unbekannt.", "Eine unbekannte Legende lehnt die Welt ab")
	pruef.front.oeffne_durchbruch(pruef.front.abschnitte[1])
	var aus_verteidigung := Welt.Ausgang.new("erfolg", 0.0, 0.0, keine, 0, 0, alvar)
	pruefe(_abgelehnt(pruef, pruef.fuehre_aus.bind(Option.new("verteidigen", 1), aus_verteidigung))
			and pruef.fuehre_aus(Option.new("verteidigen", 1), aus_verteidigung) == "Ein Verteidigungseinsatz befreit keinen Kameraden.",
			"Eine Legende aus einem Verteidigungseinsatz lehnt die Welt ab")
	var gesperrt_werte := SimWerte.new()
	gesperrt_werte.schalte_ab("legenden")
	var gesperrt := Welt.new(gesperrt_werte, 3, "mittel", Welt.OHNE_BOT, 0)
	var gemeldet := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 0, alvar)
	pruefe(gesperrt.verfuegbare_legende().is_empty() and _abgelehnt(gesperrt, gesperrt.fuehre_aus.bind(energie, gemeldet))
			and gesperrt.fuehre_aus(energie, gemeldet).contains("Ohne Kameraden"), "Mit gesperrten Legenden lehnt die Welt eine gemeldete ab")
	var doppelt := Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 0, alvar)
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(energie, doppelt))
			and welt.fuehre_aus(energie, doppelt) == "Alvar liegt nicht in Ketten und lässt sich nicht befreien."
			and welt.front.legendenfunde == 1, "Eine nicht verfügbare Legende lehnt die Welt ab, auch auf dem Weg")
	# Ein Misserfolg bringt sie wie den Offizier heim.
	var misserfolg := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var zurueck := Welt.Ausgang.new("misserfolg", 0.0, 0.0, keine, 0, 1, alvar)
	pruefe(misserfolg.fuehre_aus(energie, zurueck).is_empty() and zurueck.legende_angekommen == alvar
			and zurueck.offizier_angekommen == 1 and misserfolg.front.legende.steht_in(SimWerte.BASIS),
			"Auch nach einem Misserfolg kommen Offizier und Legende zusammen an")
	# Tod, Rückruf und Weltende: Sie bleibt in Ketten und lässt sich später befreien.
	var gestorben := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	var tot := Welt.Ausgang.new("tod", 0.0, 0.0, keine, 0, 0, alvar)
	pruefe(gestorben.fuehre_aus(energie, tot).is_empty() and gestorben.held.tode == 1 and tot.legende_angekommen.is_empty()
			and gestorben.front.legende.ort.is_empty() and gestorben.front.legendenfunde == 0 and gestorben.verfuegbare_legende() == alvar,
			"Stirbt der Held, bleibt Alvar in Ketten und verfügbar")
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
		var getragen := Welt.Ausgang.new("erfolg", 1.0, 1.0, keine, 0, 0, alvar)
		abbruch_gilt = abbruch_gilt and abgebrochen.fuehre_aus(energie, getragen).is_empty() and getragen.legende_angekommen.is_empty() \
				and abgebrochen.front.legende.ort.is_empty() and abgebrochen.front.legendenfunde == 0 \
				and (abgebrochen.ende == "zeitlimit" if grund == "zeitlimit" else abgebrochen.statistik["endkaempfe"] == 1)
	pruefe(abbruch_gilt, "Bricht ein Endkampf oder das Weltende den Einsatz ab, bleibt Alvar in Ketten")
	# Mit Bot und sicherem Fund: nur die gemeldete Legende, kein zweiter Wurf.
	var sicher := SimWerte.new()
	sicher.legenden_chance.fill(1.0)
	var bot := Welt.new(sicher, 3, "mittel", "gemischt", 0)
	var bot_option: Option = null
	for option in bot.optionen_held():
		if option.art == "energie" and option.tiefe == 1:
			bot_option = option
	pruefe(bot_option != null and bot.fuehre_aus(bot_option, Welt.Ausgang.new("erfolg", 1.0, 0.0, keine, 0, 0, alvar)).is_empty()
			and bot.front.legendenfunde == 1, "Mit Bot und Chance 1 zählt nur die gemeldete Legende")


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
	werte.schalte_ab("befestigungen")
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
			welt.verschleppte, welt.verschleppte_heute, welt.befreite, welt.statistik.duplicate(), welt.verlauf_linien.duplicate(), welt.held.energie, welt.held.kraft,
			welt.held.attribute.duplicate(), welt.held.talente.duplicate(), welt.held.rucksack.duplicate(true),
			welt.held.plaetze.duplicate(true), welt.held.regeneration, welt.held.tode, welt.held.taten,
			welt.kirche.reserve, welt.fuerst.budget, welt.front.durchbrueche]
	bild.append_array([welt.tag_offen, welt.verteidigt_ziel, welt.verteidigt_ausgang, welt.verteidigt_staerke])
	bild.append_array([welt.erz_ertrag, welt.erz_bau, welt.erz_reparatur, welt.erz_reiter])
	bild.append(welt.front.stuerme.duplicate())
	bild.append_array([welt.front.legendenfunde, welt.front.schutzeinsaetze, Spielstand._felder(welt.front.legende, Spielstand.FELDER_LEGENDE)])
	bild.append_array([welt.front.gewinntag.duplicate(), welt.front.verlusttag.duplicate(), welt.gewinnkosten.duplicate(), welt.versorgung_kirchendorf])
	bild.append_array([welt.werkstatt, welt.erz_werkstatt, welt.erz_katapulte, welt.katapulte_fertig, welt.front.beschuss])
	bild.append_array([welt.magier_fertig, welt.priester_fertig, welt.erz_magier, welt.erz_priester,
			welt.front.geheilt, welt.front.beschworen, welt.front.unterbunden])
	var front: Dictionary = Spielstand._daten(welt, null)["front"]
	bild.append_array([front["mauern"], front["stellungen"], front["tuerme"], welt.greifenreiter_fertig,
			welt.erz_greifenreiter, welt.vorwarnungen, welt.vorlauf_tage, welt.front.flugschaden])
	bild.append_array([welt.produktion_art, welt.produktion_sammelpunkt, welt.produktion_herkunft, welt.abbrueche.duplicate(), welt._produktion_folge, welt.laufende_produktion(),
			welt._lagebilder.duplicate()])
	for trupp in welt.front.trupps:
		bild.append([trupp.ort, trupp.staerke, trupp.art, trupp.tempo, trupp.weg.duplicate(), trupp.marsch_tage, trupp.rueckweg,
				trupp.flugziel_verloren, trupp.vom_vorfeld])
	for offizier in welt.front.offiziere:
		bild.append([offizier.nummer, offizier.in_ketten, offizier.ort, offizier.tempo, offizier.weg.duplicate(),
				offizier.marsch_tage, offizier.rueckweg])
	for abschnitt in welt.front.abschnitte:
		bild.append_array([abschnitt.linie, abschnitt.zustand, abschnitt.truppen_eigen, abschnitt.truppen_kirche,
				abschnitt.befestigung, abschnitt.mischung.duplicate(), abschnitt.aufmarsch, abschnitt.sturm_tage, abschnitt.portale,
				abschnitt.bevoelkerung, abschnitt.gefallen, abschnitt.durchbruch_tage, abschnitt.abzug_in,
				abschnitt.wiederhergestellt, abschnitt.sturm_messung, abschnitt.vorbereitet, abschnitt.gesinnung, abschnitt.gewarnter_schub])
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
		[{"stuerme": 4.0, "portale": 5.0, "truppenmangel": 3.0, "konter": 4.5},
				["portale", "konter", "stuerme"], "portale", "dem Konter unter den drei größten"],
		[{"schuebe": 2.0, "stuerme": 4.0, "portale": 5.0, "konter": 1.0},
				["portale", "stuerme", "schuebe"], "portale", "dem Konter als viertgrößter"],
		[{"stuerme": 4.0, "konter": 4.0}, ["stuerme", "konter"], "stuerme", "Konter und Stürmen gleichauf"],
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
	# Gesehen wird das Heer auf zehn gerundet: 14 erscheint als 10 und liegt unter dem Minimum von 20.
	abschnitt.aufmarsch = werte.sturm_minimum - 6.0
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
	pruefe(werte.setze("konter_stark=1e300").contains("normieren") and werte.konter_stark == SimWerte.KONTER_STARK,
			"Nicht normierbare Faktoren bleiben ohne Wirkung")
	var neutral := SimWerte.new()
	pruefe(neutral.setze("konter_stark=1,konter_schwach=1").is_empty()
			and Front.new(neutral).gegenarten == Front.new(werte).gegenarten, "Geänderte Kontergewichte erhalten die Paarungen")
	for falsch: String in ["greifenreiter_erz=0", "flugverschleiss=-1", "fuerst_verzoegerung=-1", "schub_intervall=0", "magier_erz=0", "priester_erz=-1", "werkstatt_erz=0", "katapult_erz=-1", "beschuss=-0.1", "belagerungsdaemon_schaden=-1", "beschuss=1e400"]:
		pruefe(not werte.setze(falsch).is_empty(), "--setze lehnt ungültigen Belagerungswert ab: " + falsch)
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


## Eine Welt ohne Bot mit den Werten des Spiels, also mit den Regeln des Kerns.
func _kernwelt(seed_wert: int = 3) -> Welt:
	return Welt.new(SimWerte.fuer_spiel(), seed_wert, "mittel", Welt.OHNE_BOT, 0)


func _teste_heldenmassstab() -> void:
	var alt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	pruefe(alt.held.energie == 10.0 and alt.held.aufstiegskosten() == 2.3 and alt.steige_auf().is_empty()
			and is_equal_approx(alt.held.aufstiegskosten(), 2.7) and is_equal_approx(alt.held.energie, 7.7)
			and alt.held.wirksame_kraft() == 1.0, "Ohne Kern bleiben Startenergie, Kosten und Kraft unverändert")
	var welt: Welt = _kernwelt()
	var held: SimHeld = welt.held
	var start: bool = held.energie == 0.0 and held.aufstiegskosten() == 4.6 and held.augenhoehe() == 1.0
	for platz: String in held.plaetze:
		var ding: Dictionary = held.plaetze[platz]
		start = start and Gegenstand.pruefe(ding).is_empty() and ding["guete"] == 1 and ding["seltenheit"] == "gewoehnlich"
	held.talente["bollwerk"] = 2
	pruefe(start and held.augenhoehe() == 1.0 and held.plaetze == _kernwelt(42).held.plaetze,
			"Vier feste Startgegenstände, Augenhöhe 1 unabhängig von Talenten und Seed, keine Startenergie")
	pruefe(held.gefahr(1, 0.79) == "gering" and held.gefahr(1, 0.8) == "mittel" and held.gefahr(1, 1.2) == "mittel"
			and held.gefahr(2) == "hoch" and held.gefahr(1, 1.6) == "hoch" and held.gefahr(3) == "sehr hoch",
			"Die vier Gefahrenstufen beziehen sich auf die Augenhöhe, einschließlich der Grenzwerte")
	held.talente["bollwerk"] = 0
	held.energie = 4.6
	pruefe(welt.steige_auf().is_empty() and held.energie == 0.0 and is_equal_approx(held.aufstiegskosten(), 4.83)
			and held.augenhoehe() > 1.0 and held.augenhoehe() < 2.0, "Die nächste Stufe kostet 5 % mehr, Augenhöhe hat Bruchteile")
	held.kraft = 14
	held.attribute = {"staerke": 10, "zaehigkeit": 9, "macht": 9}
	for platz: String in held.plaetze:
		held.plaetze[platz] = Gegenstand.gewoehnlich(platz, 3)
	var hoehe: float = held.augenhoehe()
	held.attribute["staerke"] = 9
	held.attribute["macht"] = 10
	pruefe(absf(hoehe - 3.0) <= 0.2 and is_equal_approx(hoehe, held.augenhoehe()) and held.gefahr(3) == "mittel"
			and is_equal_approx(held.aufstiegskosten(), 4.6 * pow(1.05, 14)), "Stockwerk 3 auf Augenhöhe, der stärkere Schaden zählt")
	var pfad: String = _spielstand_pfad("massstab")
	for nummer: int in [9, 21]:
		welt = _kernwelt()
		welt.hoelle.stockwerk = nummer
		welt.hoelle.tiefstes_stockwerk = nummer
		welt.hoelle.waechter_bis = nummer - 1
		var fund: Dictionary = Gegenstand.erzeuge(welt.werte, welt.rng, nummer, 0)
		var funde: Array[Dictionary] = [fund]
		var gilt: bool = fund.get("guete") == nummer and Gegenstand.pruefe(fund).is_empty() \
				and welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("erfolg", 1.0, 0.0, funde)).is_empty() \
				and welt.lege_an(0).is_empty()
		var geladen: Welt = _gesichert_und_geladen(welt, pfad)
		pruefe(gilt and geladen != null and geladen.held.plaetze[fund["platz"]] == fund
				and geladen.held.augenhoehe() == welt.held.augenhoehe() and _abdruck(geladen) == _abdruck(welt),
				"Güte %d übersteht Abrechnung, Tausch, Speichern und Laden" % nummer)
	welt.held.kraft = 100000
	var gesichert: String = Spielstand.speichere(welt, pfad)
	var ungueltig: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	pruefe(gesichert.is_empty() and ungueltig.welt == null and ungueltig.fehler.contains("100000"),
			"Ein Überlauf des Stufenfaktors verhindert das Laden und nennt die Heldenstufe")
	_entferne(pfad)


## Mit dem Schalter bringen nur die Heldenstufen 2, 5, 8 und jede weitere dritte einen
## Talentpunkt, ohne ihn jede. Zu viele gewählte Talente lehnt das Laden ab.
func _teste_talentpunkte_im_kern() -> void:
	var welt: Welt = _kernwelt()
	var held: SimHeld = welt.held
	# Heldenstufe → Talentpunkte und die Stufe des nächsten.
	var erwartet: Dictionary[int, Vector2i] = {0: Vector2i(0, 2), 1: Vector2i(0, 2), 2: Vector2i(1, 5), 3: Vector2i(1, 5),
			4: Vector2i(1, 5), 5: Vector2i(2, 8), 7: Vector2i(2, 8), 8: Vector2i(3, 11), 17: Vector2i(6, 20)}
	for stufe: int in erwartet:
		held.kraft = stufe
		var ist := Vector2i(held.freie_talentpunkte(), held.naechste_talentstufe())
		pruefe(ist == erwartet[stufe], "Kern: Heldenstufe %d bringt %d Talentpunkte, den nächsten Stufe %d" % [stufe, ist.x, ist.y])
	var alt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	alt.held.kraft = 4
	pruefe(alt.held.freie_talentpunkte() == 4, "Ohne Kern bringt weiter jede Heldenstufe einen Talentpunkt")

	held.kraft = 5
	welt.abgerechnete_augenhoehe = held.augenhoehe()
	pruefe(welt.waehle_talent("klinge").is_empty() and welt.waehle_talent("klinge").is_empty() and held.freie_talentpunkte() == 0
			and _abgelehnt(welt, welt.waehle_talent.bind("klinge")), "Kern: Heldenstufe 5 reicht für zwei Talente, ein drittes wird abgelehnt")
	var pfad: String = _spielstand_pfad("talentpunkte")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and _abdruck(geladen) == _abdruck(welt) and geladen.held.freie_talentpunkte() == 0,
			"Kern: Zwei Talente auf Heldenstufe 5 überstehen das Laden")
	held.talente["klinge"] = 3
	var gesichert: String = Spielstand.speichere(welt, pfad)
	var ungueltig: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	pruefe(gesichert.is_empty() and ungueltig.welt == null and ungueltig.fehler.contains("Mehr Talente gewählt als durch Stufen erworben."),
			"Kern: Drei Talente auf Heldenstufe 5 lehnt das Laden mit Meldung ab")
	_entferne(pfad)
	held.kraft = 44
	for zweig: String in held.talente:
		held.talente[zweig] = welt.werte.held_talente_je_zweig[zweig]
	pruefe(held.freie_talentpunkte() == 0 and held.naechste_talentstufe() == 0,
			"Kern: Heldenstufe 44 reicht für alle 15 Talente, danach bringt keine Stufe mehr einen Talentpunkt")

	# Fehlerfall: Mit ungültigen Werten hat der Held keinen Talentpunkt, statt durch 0 zu teilen.
	var ungueltige: Welt = _kernwelt()
	ungueltige.held.kraft = 5
	ungueltige.werte.held_talentpunkt_erste_stufe = 0
	ungueltige.werte.held_talentpunkt_abstand = 0
	pruefe(ungueltige.werte.pruefe_stockwerke().contains("held_talentpunkt_erste_stufe") and ungueltige.held.freie_talentpunkte() == 0
			and ungueltige.held.naechste_talentstufe() == 0,
			"Kern: Ungültige Talentwerte meldet die Prüfung der Werte, der Held hat dann keinen Talentpunkt")


func _teste_frontmassstab() -> void:
	var werte := SimWerte.fuer_spiel()
	pruefe(werte.setze("front_stufen_je_stockwerk=-2").contains("-2") and werte.front_stufen_je_stockwerk == 5.0,
			"Ungültige Stufen je Stockwerk werden mit Wert abgelehnt")
	# Ohne Gegenstände entspricht hier jeder Aufstieg genau einem Stockwerk.
	werte.ausruestung_aktiv = false
	werte.held_stufenzuwachs = 0.5
	var welt := Welt.new(werte, 3, "mittel", Welt.OHNE_BOT, 0)
	welt.held.energie = 20.0
	var alt := Welt.new(SimWerte.new(), 3, "mittel", Welt.OHNE_BOT, 0)
	alt.held.energie = 100.0
	for i: int in 10:
		alt.steige_auf()
	pruefe(welt.steige_auf().is_empty() and welt.steige_auf().is_empty() and is_equal_approx(welt.held.augenhoehe(), 3.0)
			and is_equal_approx(welt.held.verteidigungsstaerke(), alt.held.verteidigungsstaerke())
			and is_equal_approx(welt.held.endkampf_chance(0), alt.held.endkampf_chance(0))
			and is_equal_approx(welt.rueckhalt, alt.rueckhalt), "Augenhöhe 3 zählt an Front, Thron und bei der Kirche wie zehn Stufen")
	welt.held.kraft = 100
	alt.held.kraft = 200
	pruefe(welt.held.endkampf_chance(0) == 0.95 and is_equal_approx(welt.held.endkampf_chance(2), 0.65)
			and alt.held.endkampf_chance(2) == 0.95, "Nur im Kern begrenzt der Thron die Chance vor dem Abschlag")

	welt = _kernwelt()
	welt.hoelle.stockwerk = 3
	welt.hoelle.tiefstes_stockwerk = 3
	welt.hoelle.waechter_bis = 2
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	var option := Option.new("verteidigen", 1)
	var zu_viel := Welt.Ausgang.new("erfolg", 4.51)
	pruefe(_abgelehnt(welt, welt.fuehre_aus.bind(option, zu_viel)) and welt.fuehre_aus(option, zu_viel).contains("4.5")
			and welt.fuehre_aus(option, Welt.Ausgang.new("erfolg", 4.5)).is_empty() and welt.held.energie == 4.5,
			"In Stockwerk 3 lehnt die Welt mehr als 4,5 Energie ohne Folgen ab und nimmt den Höchstwert an")


func _teste_rueckhalt_augenhoehe() -> void:
	var welt: Welt = _kernwelt()
	var held: SimHeld = welt.held
	held.energie = 20.0
	held.rucksack.append(Gegenstand.gewoehnlich("waffe", 5))
	for aktion: Callable in [welt.steige_auf, welt.verteile_attribut.bind("staerke"), welt.lege_an.bind(0)]:
		var vorher: float = held.augenhoehe()
		var meldung: String = aktion.call()
		var stufen: float = (held.augenhoehe() - 1.0) * 5.0
		pruefe(meldung.is_empty() and held.augenhoehe() > vorher and welt.abgerechnete_augenhoehe == held.augenhoehe()
				and is_equal_approx(welt.rueckhalt, welt.werte.rueckhalt_start - stufen * 0.375)
				and is_equal_approx(held.verteidigungsstaerke(), 40.0 * (1.0 + stufen * 0.02))
				and is_equal_approx(held.endkampf_chance(0), welt.profil.endkampf + stufen * 0.0075),
				"%s zählt mit Bruchteilen für Rückhalt, Verteidigung und Thron" % aktion.get_method())
	var pfad: String = _spielstand_pfad("augenhoehe")
	var bezahlt: float = welt.rueckhalt
	var maximum: float = held.augenhoehe()
	pruefe(welt.lege_an(0).is_empty() and held.augenhoehe() < maximum and welt.rueckhalt == bezahlt,
			"Ein schwächerer Gegenstand gibt keinen Rückhalt zurück")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.abgerechnete_augenhoehe == maximum and geladen.lege_an(0).is_empty()
			and welt.lege_an(0).is_empty() and geladen.rueckhalt == bezahlt and _abdruck(geladen) == _abdruck(welt)
			and geladen.verteile_attribut("zaehigkeit").is_empty() and welt.verteile_attribut("zaehigkeit").is_empty()
			and geladen.rueckhalt < bezahlt and _abdruck(geladen) == _abdruck(welt),
			"Erneutes Anlegen bleibt auch nach Laden kostenlos und nur der nächste Zuwachs zählt")
	for falsch: float in [0.5, 1.0, INF, NAN]:
		welt.abgerechnete_augenhoehe = falsch
		var fehler: String = Spielstand.speichere(welt, pfad)
		var stand: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
		pruefe(fehler.is_empty() and stand.welt == null and (stand.fehler.contains("Augenhöhe") or stand.fehler.contains("abgerechnete_augenhoehe")),
				"Ungültige abgerechnete Augenhöhe %s verhindert das Laden mit Meldung" % falsch)
	_entferne(pfad)


## Happy Path und Fehlerfall des Kerns: Die Beute ist vor der Front da, im offenen Tag lässt
## sie sich ausgeben, ein zweiter Einsatz wird abgelehnt, und „Tag beenden“ lässt genau einen Tag vergehen.
func _teste_kern_offener_tag() -> void:
	var welt: Welt = _kernwelt()
	var hoelle := Option.new("energie", -1, 1)
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 11
	var funde: Array[Dictionary] = [Gegenstand.erzeuge(welt.werte, zufall, 1, 0)]
	var energie: float = welt.held.energie
	var kosten: float = welt.held.aufstiegskosten()
	var front: Dictionary = Spielstand._daten(welt, null)["front"]
	var lagebilder: Array[PackedFloat32Array] = welt._lagebilder.duplicate(true)
	var gilt: bool = welt.fuehre_aus(hoelle, Welt.Ausgang.new("erfolg", kosten + 5.0, 7.0, funde)).is_empty()
	pruefe(gilt and welt.tag == 0 and welt.tag_offen and welt.erz == 7.0
			and is_equal_approx(welt.held.energie, energie + kosten + 5.0) and welt.held.rucksack.size() == 1
			and Spielstand._daten(welt, null)["front"] == front and welt._lagebilder == lagebilder,
			"Kern: Nach dem Einsatz ist die Beute da, der Tag ist offen und die Front hat nicht gerechnet")
	pruefe(welt.steige_auf().is_empty() and welt.lege_an(0).is_empty() and welt.held.kraft == 1
			and is_equal_approx(welt.held.energie, energie + 5.0)
			and welt.held.rucksack == [Gegenstand.gewoehnlich(funde[0]["platz"], 1)],
			"Kern: Im offenen Tag lassen sich eine Stufe kaufen und ein Gegenstand anlegen")
	pruefe(welt.optionen_held().is_empty()
			and _abgelehnt(welt, func() -> String: return welt.fuehre_aus(hoelle, Welt.Ausgang.new("erfolg", 5.0)))
			and welt.fuehre_aus(hoelle, Welt.Ausgang.new("erfolg", 5.0)).contains("Der Einsatz dieses Tages ist vorbei"),
			"Kern: Ein zweiter Einsatz am selben Tag wird mit Meldung abgelehnt und ändert nichts")
	gilt = welt.beende_tag().is_empty()
	pruefe(gilt and welt.tag == 1 and not welt.tag_offen and welt.verlauf_linien.size() == 1
			and welt.statistik["energie"] == 1 and welt.statistik["tage_warten"] == 0
			and welt.statistik["tage_regeneration"] == 0 and not welt.optionen_held().is_empty(),
			"Kern: „Tag beenden“ lässt genau einen Spieltag vergehen, ohne Wartetag, dann gibt es wieder Einsätze")
	pruefe(welt.uebergangskosten(1) == 0.0 and welt.uebergangskosten(2) == 0.0 and welt.uebergangskosten(3) == 0.0,
			"Kern: Der Weg kostet in keiner Tiefe Energie")


## Eine gehaltene Verteidigung bringt die Energie sofort und schließt den Durchbruch erst mit dem
## Tageswechsel. Der Kampfbericht des Morgens bleibt bis dahin stehen.
func _teste_kern_verteidigung() -> void:
	for art: String in ["erfolg", "tod"]:
		var welt: Welt = _kernwelt()
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
		welt.front.oeffne_durchbruch(abschnitt)
		welt.beende_tag()
		var bericht: Array[Dictionary] = welt.bericht.duplicate(true)
		var tage: int = abschnitt.durchbruch_tage
		var energie: float = welt.held.energie
		var gilt: bool = welt.fuehre_aus(Option.new("verteidigen", 1), Welt.Ausgang.new(art, 1.0)).is_empty()
		var bleibt: float = energie + 1.0 if art == "erfolg" else energie * (1.0 - welt.werte.tod_energie_verlust) + 1.0 - welt.werte.tod_beute_verlust
		pruefe(gilt and welt.tag == 1 and welt.tag_offen and is_equal_approx(welt.held.energie, bleibt)
				and abschnitt.durchbruch_tage == tage and tage > 0 and welt.statistik["durchbrueche_geschlossen"] == 0
				and not bericht.is_empty() and welt.bericht == bericht and welt.held.regeneration == 0,
				"Kern: Nach der Verteidigung (%s) ist die Energie verbucht, Durchbruch und Bericht sind unverändert" % art)
		welt.beende_tag()
		if art == "erfolg":
			pruefe(welt.tag == 2 and abschnitt.durchbruch_tage == 0 and welt.statistik["durchbrueche_geschlossen"] == 1
					and not welt.optionen_held().is_empty(), "Kern: „Tag beenden“ schließt den verteidigten Durchbruch")
			continue
		pruefe(welt.tag == 2 and abschnitt.durchbruch_tage == tage - 1 and welt.held.regeneration == 1 and welt.optionen_held().is_empty(),
				"Kern: Nach dem Tod am Durchbruch beginnt die Regeneration mit dem ersten Tageswechsel")
		welt.beende_tag()
		pruefe(welt.tag == 3 and welt.held.regeneration == 0 and welt.statistik["tage_regeneration"] == 1
				and not welt.optionen_held().is_empty(), "Kern: Nach dem zweiten Tageswechsel gibt es wieder Einsätze")
	# Geschwächt hielte der Held den Thron hier fast nie, ungeschwächt fast immer.
	var gehalten: int = 0
	for seed_wert in range(1, 21):
		var welt: Welt = _kernwelt(seed_wert)
		welt.werte.endkampf_geschwaecht = 0.0
		welt.profil.endkampf = 1.0
		welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
		welt.front.abschnitte[0].linie = welt.werte.linien_je_abschnitt - 1
		welt.front.abschnitte[0].zustand = 0.01
		welt.fuehre_aus(Option.new("verteidigen", 1), Welt.Ausgang.new("tod"))
		welt.beende_tag()
		if welt.statistik["endkaempfe"] == 1 and welt.ende.is_empty() and welt.held.regeneration == 1:
			gehalten += 1
	pruefe(gehalten >= 15, "Kern: Nach einem Tod am Durchbruch kämpft der Held am Thron ohne den Abschlag der Regeneration (%d von 20 gehalten)" % gehalten)


## Ein Stand im offenen Tag lädt offen und ohne Einsatz. Danach läuft die Welt wie ohne Laden.
func _teste_kern_laden() -> void:
	var pfad: String = _spielstand_pfad("kern")
	for fall: Array in [["energie", "erfolg"], ["energie", "tod"], ["verteidigen", "erfolg"], ["verteidigen", "tod"]]:
		var welt: Welt = _kernwelt(5)
		welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
		var option := Option.new(fall[0], 1 if fall[0] == "verteidigen" else -1, 1 if fall[0] == "energie" else 0)
		for angeboten in welt.optionen_held():
			if angeboten.art == fall[0] and (angeboten.art == "verteidigen" or angeboten.tiefe == 1):
				option = angeboten
		var gilt: bool = welt.fuehre_aus(option, Welt.Ausgang.new(fall[1], 1.0)).is_empty()
		var geladen: Welt = _gesichert_und_geladen(welt, pfad)
		gilt = gilt and geladen != null and geladen.tag_offen and geladen.optionen_held().is_empty() and _abdruck(geladen) == _abdruck(welt)
		pruefe(gilt, "Kern: Der offene Tag nach %s (%s) lädt offen und ohne Einsatz im Angebot" % fall)
		if not gilt:
			continue
		for i in 8:
			welt.beende_tag()
			geladen.beende_tag()
			gilt = gilt and _abdruck(geladen) == _abdruck(welt) and geladen.bericht == welt.bericht
		pruefe(gilt and welt.tag == 8, "Kern: Danach entwickelt sich die geladene Welt wie die ohne Laden (%s, %s)" % fall)
	_entferne(pfad)


func _teste_stockwerke() -> void:
	var welt: Welt = _kernwelt()
	var pfad: String = _spielstand_pfad("stockwerke")
	var option := Option.new("energie", -1, 1)
	var stand: Hoelle = welt.hoelle.kopie()
	pruefe(not welt.steige_ab(option, stand).is_empty() and welt.hoelle.stockwerk == 1, "Kein Abstieg vor dem Sieg")
	stand.waechter_bis = 1
	pruefe(not welt.steige_ab(option, stand).is_empty(), "Kein Sieg ohne Erreichen des Nordrands")
	stand.tiefste_reihe = welt.werte.hoelle_reihen - 1
	var tod := Welt.Ausgang.new("tod")
	tod.hoelle = stand
	var gilt: bool = welt.fuehre_aus(option, tod).is_empty()
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(gilt and geladen != null and geladen.hoelle.waechter_bis == 1 and geladen.hoelle.tiefste_reihe == 7,
			"Auch beim Tod zählt der Sieg und der tiefste Punkt bleibt nach dem Laden erhalten")
	if geladen != null:
		for weiter: Welt in [welt, geladen]:
			weiter.beende_tag()
			gilt = gilt and weiter.steige_ab(option, weiter.hoelle).is_empty()
			gilt = gilt and weiter.fuehre_aus(option, Welt.Ausgang.new("erfolg")).is_empty()
		pruefe(gilt and geladen.hoelle.stockwerk == 2 and geladen.hoelle.tiefste_reihe == 0
				and _abdruck(geladen) == _abdruck(welt), "Der Abstieg am Folgetag entspricht der durchgehenden Welt")
	for fall: Array in [["stockwerk", 0], ["stockwerk", 22], ["tiefstes_stockwerk", 2], ["tiefste_reihe", 8],
			["waechter_bis", -1], ["waechter_bis", 2]]:
		welt.hoelle = Hoelle.new()
		welt.hoelle.set(fall[0], fall[1])
		var gesichert: bool = Spielstand.speichere(welt, pfad).is_empty()
		var falsch: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
		pruefe(gesichert and falsch.welt == null and falsch.fehler.contains(str(fall[1])),
				"Ungültiger Höllenstand %s = %s wird abgelehnt" % fall)
	_entferne(pfad)
	for feld: String in ["hoelle_spalten", "hoelle_reihen", "stockwerke", "stockwerke_je_tiefe",
			"stockwerk_faktor", "stockwerk_front_zuwachs", "held_stufenzuwachs", "held_punktanteil", "held_erste_kosten",
			"held_kostenzuwachs", "held_talentpunkt_erste_stufe", "held_talentpunkt_abstand",
			"gefahr_mittel", "gefahr_hoch", "gefahr_sehr_hoch", "gegenstand_leben", "gegenstand_schaden"]:
		var werte := SimWerte.fuer_spiel()
		var grund: String = werte.setze(feld + "=0")
		pruefe(grund.contains(feld) and grund.contains("0") and werte.get(feld) > 0, "Ungültiger Wert abgelehnt: " + feld)


func _teste_pforte() -> void:
	var welt: Welt = _kernwelt()
	var pfad: String = _spielstand_pfad("pforte")
	var option := Option.new("energie", -1, 1)
	var ort := Vector3i(6, 4, 1)
	var erfolg := Welt.Ausgang.new("erfolg")
	erfolg.hoelle = welt.hoelle.kopie()
	erfolg.hoelle.tiefste_reihe = ort.y
	erfolg.hoelle.raeume[ort] = Hoelle.Zustand.GERAEUMT
	erfolg.hoelle.pforte = ort
	pruefe(welt.fuehre_aus(option, erfolg).is_empty() and welt.hoelle.pforte == ort, "Pforte nach Erfolg")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	if geladen != null:
		for weiter: Welt in [welt, geladen]:
			weiter.beende_tag()
			var tod := Welt.Ausgang.new("tod")
			tod.hoelle = weiter.hoelle.kopie()
			tod.hoelle.pforte = Vector3i.ZERO
			pruefe(weiter.fuehre_aus(option, tod).contains("Pforte") and not weiter.tag_offen, "Tod darf die Pforte nicht schließen")
			tod.hoelle.pforte = ort
			pruefe(weiter.fuehre_aus(option, tod).is_empty() and weiter.hoelle.pforte == ort, "Die Pforte übersteht den Tod")
	pruefe(geladen != null and _abdruck(geladen) == _abdruck(welt), "Mit Pforte läuft die geladene Welt wie die durchgehende")
	welt.hoelle.raeume[Vector3i(6, 0, 1)] = Hoelle.Zustand.GERAEUMT
	welt.hoelle.raeume[Vector3i(5, 4, 1)] = Hoelle.Zustand.GESEHEN
	for falsch: Vector3i in [Vector3i(12, 4, 1), Vector3i(6, 8, 1), Vector3i(6, 4, 2), Vector3i(6, 0, 1), Vector3i(5, 4, 1)]:
		welt.hoelle.pforte = falsch
		var ok: bool = Spielstand.speichere(welt, pfad).is_empty()
		var abgelehnt: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
		pruefe(ok and abgelehnt.welt == null and abgelehnt.fehler.contains("Pforte") and abgelehnt.fehler.contains(str(falsch)),
				"Ungültige Pforte %s beim Laden abgelehnt" % falsch)
	_entferne(pfad)
	# Im letzten Stockwerk genau den Raum schützen, den der Gefallene sonst bekäme.
	for herkunft: int in [0, 1]:
		var h := Hoelle.new()
		h.stockwerk = welt.werte.stockwerke
		h.tiefstes_stockwerk = h.stockwerk
		var probe: Hoelle = h.kopie()
		var zustand: int = welt.rng.state
		probe.fessle(welt.werte, welt.seed_wert, welt.rng, herkunft)
		h.pforte = probe.legendenraum if herkunft == 0 else probe.offiziersorte[herkunft]
		h.raeume[h.pforte] = Hoelle.Zustand.GERAEUMT
		welt.rng.state = zustand
		h.fessle(welt.werte, welt.seed_wert, welt.rng, herkunft)
		var ziel: Vector3i = h.legendenraum if herkunft == 0 else h.offiziersorte[herkunft]
		pruefe(ziel != h.pforte and h.raeume[h.pforte] == Hoelle.Zustand.GERAEUMT,
				"Gefallene lassen die Pforte auch im letzten Stockwerk frei")


## Ein Einsatz, in dem das Spiel endet, zählt genau einmal als Tod ohne Beute. Ungültige
## Einsätze und Felder des offenen Tags lehnt das Laden mit Meldung ab.
func _teste_kern_abbruch() -> void:
	var pfad: String = _spielstand_pfad("kern_abbruch")
	var welt: Welt = _kernwelt()
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	var energie: float = welt.held.energie
	var gesichert: bool = Spielstand.speichere(welt, pfad, Option.new("energie", -1, 1)).is_empty()
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.fuer_spiel())
	pruefe(gesichert and geladen.fehler.is_empty() and geladen.welt != null and geladen.abgebrochen != null and geladen.abbruch_als_tod
			and geladen.welt.held.tode == 1 and geladen.welt.statistik["energie"] == 1 and geladen.welt.held.energie == energie
			and geladen.welt.held.regeneration == 0 and geladen.welt.tag == 0 and geladen.welt.tag_offen
			and geladen.welt.optionen_held().is_empty(),
			"Kern: Der abgebrochene Einsatz zählt als Einsatz des Tages und als Tod ohne Beute, danach ist der Tag offen")
	pruefe(geladen.einstieg == 1, "Kern: Der Abbruch kennt den Einstieg")
	var original: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	for einstieg: Variant in [0, 2, "1", null]:
		var falsch: Dictionary = bytes_to_var(original.slice(Spielstand.KENNUNG.length() + 8))
		falsch["einsatz"]["einstieg"] = einstieg
		var ausgabe := FileAccess.open(pfad, FileAccess.WRITE)
		ausgabe.store_buffer(_mit_spielstand_daten(original, falsch))
		ausgabe.close()
		var defekt: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
		pruefe(defekt.welt == null and defekt.fehler.to_lower().contains("einstieg"),
				"Kern: Ungültiger Einstieg %s wird abgelehnt" % str(einstieg))
	if geladen.welt != null:
		var erneut: Welt = _gesichert_und_geladen(geladen.welt, pfad)
		pruefe(erneut != null and erneut.held.tode == 1 and _abdruck(erneut) == _abdruck(geladen.welt),
				"Kern: Nach dem nächsten Sichern und Laden zählt der Abbruch nicht noch einmal")
	for option: Option in [Option.new("unbekannt", -1, 1), Option.new("verteidigen", 0), Option.new("verteidigen", 9), Option.new("energie", -1, 7)]:
		gesichert = Spielstand.speichere(welt, pfad, option).is_empty()
		geladen = Spielstand.lade(pfad, SimWerte.fuer_spiel())
		pruefe(gesichert and geladen.welt == null and geladen.fehler.contains("lässt sich nicht verbuchen"),
				"Kern: Das Laden lehnt den abgebrochenen Einsatz „%s“ (Ziel %d, Tiefe %d) mit Meldung ab" % [option.art, option.ziel, option.tiefe])
	welt.fuehre_aus(Option.new("verteidigen", 1), Welt.Ausgang.new("erfolg"))
	Spielstand.speichere(welt, pfad)
	var echt: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	for fall: Array in [["tag_offen", false, "Verteidigung ohne offenen Tag"], ["verteidigt_ziel", 9, "unbekannten Abschnitt"],
			["verteidigt_ziel", 0, "ohne offenen Durchbruch"], ["verteidigt_ziel", -1, "ohne Abschnitt"],
			["verteidigt_ausgang", "flucht", "Unbekannter Ausgang"], ["verteidigt_staerke", -1.0, "Ungültige Stärke"],
			["verteidigt_staerke", NAN, "verteidigt_staerke"]]:
		var daten: Dictionary = bytes_to_var(echt.slice(Spielstand.KENNUNG.length() + 8))
		daten["welt"][fall[0]] = fall[1]
		var datei := FileAccess.open(pfad, FileAccess.WRITE)
		datei.store_buffer(_mit_spielstand_daten(echt, daten))
		datei.close()
		geladen = Spielstand.lade(pfad, SimWerte.fuer_spiel())
		pruefe(geladen.welt == null and geladen.fehler.contains(fall[2]), "Kern: Der Spielstand mit %s = %s wird mit Meldung abgelehnt: %s" % [fall[0], fall[1], geladen.fehler.get_slice("\n", 0).right(110)])
	var datei := FileAccess.open(pfad, FileAccess.WRITE)
	datei.store_buffer(echt)
	datei.close()
	geladen = Spielstand.lade(pfad, SimWerte.new())
	pruefe(geladen.welt == null and geladen.fehler.contains("ohne die Regeln des Kerns"), "Kern: Ohne den Schalter lädt kein offener Tag")
	_entferne(pfad)


## Ein Tod in der Hölle kostet im Mittel die Hälfte des Getragenen, auch bei einem einzelnen
## Stück, aber keine eigene Energie und keine Regeneration.
func _teste_kern_tod_in_der_hoelle() -> void:
	const TODE: int = 1000
	var welt: Welt = _kernwelt()
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 11
	var drei: Array[Dictionary] = []
	for i in 3:
		drei.append(Gegenstand.erzeuge(welt.werte, zufall, 1, 0))
	var energie: float = welt.held.energie
	var gilt: bool = true
	var einzeln: int = 0
	var von_dreien: int = 0
	var befreite: int = 0
	var offiziere: int = 0
	var legenden: int = 0
	for i in TODE:
		var getragen: Array[Dictionary] = []
		getragen.assign(drei if i % 2 == 0 else drei.slice(0, 1))
		var ausgang := Welt.Ausgang.new("tod", 0.0, 0.0, getragen, 3, 1, SimWerte.LEGENDE)
		ausgang.hoelle = welt.hoelle.kopie()
		ausgang.legendenraum = welt.hoelle.legendenraum
		ausgang.hoelle.raeume[ausgang.legendenraum] = Hoelle.Zustand.GERAEUMT
		_trage_offizier(welt, ausgang, 1)
		_trage_gruppe(ausgang, Vector3i(0, 1, 1), 3)
		gilt = gilt and welt.fuehre_aus(Option.new("energie", -1, 1), ausgang).is_empty()
		if i % 2 == 0:
			von_dreien += welt.held.rucksack.size()
			gilt = gilt and welt.held.rucksack.size() in [1, 2]
		else:
			einzeln += welt.held.rucksack.size()
		befreite += ausgang.befreite_angekommen
		offiziere += 1 if ausgang.offizier_angekommen > 0 else 0
		legenden += 0 if ausgang.legende_angekommen.is_empty() else 1
		# Dieselbe Welt trägt den nächsten Tod, ihr Zufall läuft weiter.
		welt.held.rucksack.clear()
		welt.front.offiziere.clear()
		welt.hoelle = Hoelle.new()
		welt.hoelle.legendenraum = Hoelle.alvar(welt.werte, welt.seed_wert)
		welt.front.legende.ort = ""
		welt.tag_offen = false
	pruefe(gilt and welt.held.tode == TODE and welt.held.energie == energie and welt.held.regeneration == 0 and welt.tag == 0,
			"Kern: %d Tode in der Hölle kosten keine eigene Energie und keine Regeneration" % TODE)
	var anteile: Dictionary[String, float] = {"ein Gegenstand": einzeln / (TODE * 0.5), "drei Gegenstände": von_dreien / (TODE * 1.5),
			"drei Befreite": befreite / (TODE * 3.0), "Offizier": offiziere / float(TODE), "Legende": legenden / float(TODE)}
	for was in anteile:
		pruefe(absf(anteile[was] - 0.5) < 0.07, "Kern: Im Mittel kommt nach einem Tod die Hälfte an (%s: %.3f)" % [was, anteile[was]])
	welt.erz = 0.0
	welt.fuehre_aus(Option.new("energie", -1, 1), Welt.Ausgang.new("tod", 4.0, 6.0))
	pruefe(is_equal_approx(welt.held.energie, energie + 2.0) and is_equal_approx(welt.erz, 3.0),
			"Kern: Von getragener Energie und getragenem Erz kommt die Hälfte an")


func _trage_offizier(welt: Welt, a: Welt.Ausgang, nummer: int) -> void:
	var ort: Vector3i = Hoelle.ursprung(welt.werte, welt.seed_wert, nummer)
	a.offiziersraeume.append(ort)
	a.hoelle.raeume[ort] = Hoelle.Zustand.GERAEUMT
	a.hoelle.tiefste_reihe = welt.werte.hoelle_reihen - 1


func _trage_gruppe(a: Welt.Ausgang, ort: Vector3i, zahl: int) -> void:
	a.hoelle.raeume[ort] = Hoelle.Zustand.GERAEUMT
	a.hoelle.gruppen[ort] = zahl
	a.gruppen[ort] = zahl


func _teste_freier_vorrat() -> void:
	var pfad: String = _spielstand_pfad("vorrat")
	var welt: Welt = _kernwelt()
	# Bei der Addition zu 5000 wird 0,15 etwas kleiner als im Wartebestand.
	welt._verschleppe(0.15, "A1L1")
	welt._befreie(4999)
	pruefe(welt.befreibare() == 1, "Der letzte freie Gefangene bleibt trotz Rundungsrest befreibar")
	welt._befreie(1)
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.hoelle.wartende == 0.15 and geladen.freier_vorrat() == 0.0
			and geladen.befreibare() == 0, "Leerer Vorrat mit kleinem Wartebestand lädt nach der letzten Befreiung")
	welt._befreie(0.001)
	var gespeichert: String = Spielstand.speichere(welt, pfad)
	var ungueltig: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	pruefe(gespeichert.is_empty() and ungueltig.welt == null and ungueltig.fehler.contains("Ungültiger freier Vorrat"),
			"Eine echte Unterdeckung um 0,001 verhindert das Laden")
	_entferne(pfad)

	var knapp: Welt = _kernwelt()
	knapp._verschleppe(1.0, "A1L1")
	knapp._befreie(4999.001)
	pruefe(knapp.befreibare() == 0, "Echte Bruchteile im freien Vorrat werden nicht aufgerundet")
	var grenze: Welt = _kernwelt()
	grenze._befreie(4999.0 + 1e-12)
	pruefe(grenze.befreibare() == 0, "Eine Befreiung darf den Gesamtbestand nicht unter null drücken")


func _teste_gemeinsame_befreiung() -> void:
	var welt: Welt = _kernwelt()
	# Die drei Verschleppungen ergeben zusammen 1, zum Startvorrat addiert
	# aber knapp weniger als 5001. Nach dem Abstieg bleiben zwei Menschen.
	for menge: float in [0.4, 0.4, 0.2]:
		welt._verschleppe(menge, "A1L1")
	welt._befreie(4999)
	var option := Option.new("energie", -1, 1)
	var stand: Hoelle = welt.hoelle.kopie()
	stand.tiefste_reihe = welt.werte.hoelle_reihen - 1
	stand.waechter_bis = 1
	pruefe(welt.steige_ab(option, stand).is_empty(), "Abstieg gibt die Verschleppten frei")
	var reserviert := Vector3i(7, 0, 2)
	welt.hoelle.raeume[reserviert] = Hoelle.Zustand.BETRETEN
	welt.hoelle.gruppen[reserviert] = 1
	var a := Welt.Ausgang.new("erfolg")
	a.hoelle = welt.hoelle.kopie()
	_trage_gruppe(a, reserviert, 1)
	_trage_gruppe(a, Vector3i(5, 0, 2), 1)
	a.befreite = 2
	var fehler: String = welt.fuehre_aus(option, a)
	pruefe(fehler.is_empty() and a.befreite_angekommen == 2 and welt.gefangene == 0.0,
			"Reservierte und neue Gruppe leeren den Gesamtbestand (Rest %s) %s" % [welt.gefangene, fehler])
	var pfad: String = _spielstand_pfad("gemeinsame_befreiung")
	var geladen: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(geladen != null and geladen.gefangene == 0.0 and geladen.befreite == 5001 and geladen.hoelle.gruppen.is_empty(),
			"Spielstand nach gemeinsamer Befreiung lädt mit leerem Gesamtbestand")
	welt._befreie(0.001)
	var gespeichert: String = Spielstand.speichere(welt, pfad)
	var ungueltig: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	pruefe(gespeichert.is_empty() and ungueltig.welt == null and ungueltig.fehler.contains("Negative Zahl Gefangener"),
			"Echte Unterdeckung im Gesamtbestand verhindert das Laden")
	_entferne(pfad)


func _teste_raumzustand() -> void:
	var pfad: String = _spielstand_pfad("raumzustand")
	# Die letzten 500 Menschen sind reserviert. Der Bruchteil der Verschleppten
	# rundet sich beim Addieren zu 5000 anders als im getrennten Wartebestand.
	var leer: Welt = _kernwelt()
	leer._verschleppe(3100.4, "A1L1")
	leer._befreie(4500)
	var raum := Vector3i(7, 0, 1)
	leer.hoelle.raeume[raum] = Hoelle.Zustand.BETRETEN
	leer.hoelle.gruppen[raum] = 500
	pruefe(leer.freier_vorrat() == 0.0 and leer.befreibare() == 0, "Kein negativer Rundungsrest bei leerem Vorrat")
	var geladen_leer: Welt = _gesichert_und_geladen(leer, pfad)
	pruefe(geladen_leer != null and geladen_leer.freier_vorrat() == 0.0 and geladen_leer.befreibare() == 0,
			"Ein leerer Vorrat mit Rundungsrest lädt und bleibt leer")

	var option := Option.new("energie", -1, 1)
	var welt: Welt = _kernwelt()
	welt._verschleppe(123.0, "A1L1")
	var budget: float = welt.budgetzuwachs()
	pruefe(welt.freier_vorrat() == 5000 and welt.hoelle.wartende == 123 and budget > _kernwelt().budgetzuwachs(),
			"Verschleppte stärken den Fürsten sofort, warten aber unten")
	var stand: Hoelle = welt.hoelle.kopie()
	stand.tiefste_reihe = 7
	stand.waechter_bis = 1
	stand.raeume[Vector3i(3, 3, 1)] = Hoelle.Zustand.GERAEUMT
	pruefe(welt.steige_ab(option, stand).is_empty() and welt.freier_vorrat() == 5123 and welt.budgetzuwachs() == budget
			and welt.hoelle.raeume.is_empty(), "Beim Abstieg wird nur der Vorrat sofort frei")
	for tod: bool in [true, false]:
		var probe: Welt = _kernwelt()
		probe.hoelle = welt.hoelle.kopie()
		var a := Welt.Ausgang.new("tod" if tod else "erfolg")
		a.hoelle = probe.hoelle.kopie()
		a.offiziere = 2
		_trage_offizier(probe, a, 1)
		_trage_offizier(probe, a, 2)
		a.befreite = 300
		_trage_gruppe(a, Vector3i(0, 1, 1), 100)
		_trage_gruppe(a, Vector3i(0, 2, 2), 200)
		var fehler: String = probe.fuehre_aus(option, a)
		var geladen: Welt = _gesichert_und_geladen(probe, pfad)
		pruefe(fehler.is_empty() and geladen != null and a.offiziere_angekommen.size() == (1 if tod else 2)
				and geladen.front.offiziere.size() == a.offiziere_angekommen.size()
				and geladen.freier_vorrat() == 4700 and geladen.gefangene == (4850 if tod else 4700)
				and geladen.hoelle.gruppen == ({Vector3i(0, 1, 1): 50, Vector3i(0, 2, 2): 100} if tod else {}),
				"Zwei Gruppen und zwei Offiziere mit Fundräumen nach %s und Laden: %s" % [a.art, fehler])
	var erster := Welt.Ausgang.new("erfolg")
	erster.hoelle = welt.hoelle.kopie()
	erster.offiziere = 1
	_trage_offizier(welt, erster, 2)
	pruefe(welt.fuehre_aus(option, erster).is_empty() and erster.offizier_angekommen == 1, "Stockwerk 2 zuerst befreit")
	welt = _gesichert_und_geladen(welt, pfad)
	if welt == null:
		pruefe(false, "Offizier aus Stockwerk 2 lädt als erster")
		return
	welt.beende_tag()
	stand = welt.hoelle.kopie()
	stand.waechter_bis = 2
	welt.steige_ab(option, stand)
	var zweiter := Welt.Ausgang.new("erfolg")
	zweiter.hoelle = welt.hoelle.kopie()
	zweiter.offiziere = 1
	_trage_offizier(welt, zweiter, 3)
	pruefe(welt.fuehre_aus(option, zweiter).is_empty(), "Offizier aus Stockwerk 3 befreit")
	var neu: Welt = _gesichert_und_geladen(welt, pfad)
	pruefe(neu != null and neu.front.offiziere.size() == 2 and neu.front.offiziere[0].herkunft == 2
			and neu.front.offiziere[1].bonus == 1.2 * neu.werte.offizier_bonus, "Herkunft und Bonus nach Laden")
	if neu != null and neu.front.offiziere.size() == 2:
		# Zwei Gefallene. Nur den zweiten aus seinem neuen Raum zurückholen.
		for o in neu.front.offiziere:
			o.kette()
			neu.hoelle.fessle(neu.werte, neu.seed_wert, neu.rng, o.herkunft)
		neu = _gesichert_und_geladen(neu, pfad)
		pruefe(neu != null, "Die wartenden Offiziere laden mit ihren Räumen")
		if neu != null:
			var ziel: Vector3i = neu.hoelle.offiziersorte[3]
			neu.beende_tag()
			neu.hoelle.stockwerk = ziel.z
			neu.hoelle.tiefstes_stockwerk = ziel.z
			neu.hoelle.tiefste_reihe = ziel.y
			neu.hoelle.waechter_bis = ziel.z - 1
			var wieder := Welt.Ausgang.new("erfolg")
			wieder.hoelle = neu.hoelle.kopie()
			wieder.hoelle.raeume[ziel] = Hoelle.Zustand.GERAEUMT
			wieder.offiziere = 1
			wieder.offiziersraeume.append(ziel)
			pruefe(neu.fuehre_aus(option, wieder).is_empty() and wieder.offizier_angekommen == 2
					and neu.front.offiziere[0].in_ketten and neu.front.offiziere[1].fuehrt(SimWerte.BASIS)
					and neu.front.offiziere[1].fundstockwerk == ziel.z, "Genau der zweite Gefallene kehrt mit seiner Nummer heim")
	for nummer: int in [5, 20, 21]:
		for i in 100:
			var h := Hoelle.new()
			h.tiefstes_stockwerk = nummer
			h.fessle(welt.werte, i, welt.rng, 1)
			h.fessle(welt.werte, i, welt.rng, 2)
			h.fessle(welt.werte, i, welt.rng)
			var ziel: Vector3i = h.offiziersorte[1]
			if ziel.z not in ([6, 7] if nummer == 5 else [21]) or not Hoelle.abseits(welt.werte, i, ziel) \
					or not Hoelle.abseits(welt.werte, i, h.legendenraum) or ziel == h.offiziersorte[2] \
					or ziel == Hoelle.ursprung(welt.werte, i, ziel.z):
				pruefe(false, "Ungültiger Ort nach Linienfall bei Stockwerk %d, Seed %d" % [nummer, i])
				break
	for fall in 5:
		var falsch: Welt = _kernwelt()
		var ort := Vector3i(0, 0, 1)
		match fall:
			0: falsch.hoelle.raeume[Vector3i(12, 0, 1)] = Hoelle.Zustand.GESEHEN
			1: falsch.hoelle.raeume[ort] = 77
			2:
				falsch.hoelle.raeume[ort] = Hoelle.Zustand.BETRETEN
				falsch.hoelle.gruppen[ort] = 5001
			3: falsch.hoelle.legendenraum = Vector3i(6, 0, 1)
			4: falsch.hoelle.raeume[ort] = Hoelle.Zustand.NEU_BEWACHT
		var ok: bool = Spielstand.speichere(falsch, pfad).is_empty()
		var abgelehnt: Spielstand.Geladen = Spielstand.lade(pfad, falsch.werte)
		pruefe(ok and abgelehnt.welt == null and not abgelehnt.fehler.is_empty(), "Ungültiger Raumstand %d abgelehnt" % fall)
	_entferne(pfad)


## Haltetage, Durchbruchchance und Budget des Fürsten haben im Kern eigene Werte, ohne Schalter gelten die alten.
func _teste_kern_front() -> void:
	var alt := SimWerte.new()
	var neu := SimWerte.fuer_spiel()
	pruefe(is_equal_approx(Front.new(alt).verlust(50.0, 50.0), 100.0 / alt.haltetage_bei_gleichstand)
			and is_equal_approx(Front.new(neu).verlust(50.0, 50.0), 100.0 / neu.kern_haltetage)
			and neu.kern_haltetage < alt.haltetage_bei_gleichstand, "Kern: Eine Linie fällt schneller, nur mit Schalter")
	var vorher := Welt.new(alt, 3, "mittel", Welt.OHNE_BOT, 0)
	var welt: Welt = _kernwelt()
	pruefe(is_equal_approx(welt.budgetzuwachs() / neu.kern_fuerst_budget_je_tag, vorher.budgetzuwachs() / alt.fuerst_budget_je_tag)
			and welt.budgetzuwachs() > vorher.budgetzuwachs(), "Kern: Das Budget des Fürsten wächst schneller, nur mit Schalter")
	for kern: bool in [false, true]:
		var werte: SimWerte = SimWerte.fuer_spiel() if kern else SimWerte.new()
		werte.durchbruch_chance = 1000.0
		werte.kern_durchbruch_chance = 0.0
		var front := Front.new(werte)
		var zufall := RandomNumberGenerator.new()
		zufall.seed = 3
		front.schlacht(werte.grunddruck, werte.grunddruck, 1.0, zufall)
		pruefe((front.abschnitte[0].durchbruch_tage > 0) == not kern, "Durchbruchchance folgt dem Schalter, kern=%s" % kern)
	for falsch: String in ["kern_haltetage=0", "kern_haltetage=-1", "kern_haltetage=1e-320", "kern_durchbruch_chance=-0.1",
			"kern_fuerst_budget_je_tag=-1", "haltetage_bei_gleichstand=7", "durchbruch_chance=0.1", "fuerst_budget_je_tag=1"]:
		var werte := SimWerte.new()
		var fehler: String = werte.setze("kern=true," + falsch)
		pruefe(falsch.get_slice("=", 0) in fehler and not werte.kern, "Kern: --setze lehnt %s mit Meldung ab" % falsch)
	pruefe("kern_haltetage" in SimWerte.new().setze("kern_haltetage=0"), "Kern: --setze lehnt kern_haltetage=0 auch ohne Schalter ab")
	pruefe(SimWerte.new().setze("kern=true,kern_haltetage=7").is_empty(), "Kern: --setze nimmt gültige Haltetage an")


## Der Bot kennt die Regeln des Kerns nicht: Nur „untaetig“ läuft, alles andere endet mit Code 2.
func _teste_kern_aufruf() -> void:
	var csv: String = "user://test_sim_%d_kern.csv" % OS.get_process_id()
	var grund: Array = ["--welten", "3", "--profile", "mittel", "--stufen", "0", "--setze", "kern=true",
			"--csv", ProjectSettings.globalize_path(csv)]
	var ausgabe: Array = []
	var code: int = OS.execute(OS.get_executable_path(), _aufruf(grund + ["--strategien", "untaetig"]), ausgabe, true)
	var zeilen: PackedStringArray = FileAccess.get_file_as_string(csv).strip_edges().split("\n")
	pruefe(code == 0 and zeilen.size() == 4, "Kern: sim/lauf.gd rechnet mit kern=true und untaetig alle Welten")
	var spalte: int = zeilen[0].split(",").find("kraft")
	var stufen: PackedStringArray = []
	for nummer: int in range(1, zeilen.size()):
		stufen.append(zeilen[nummer].split(",")[spalte])
	pruefe(spalte >= 0 and ",".join(stufen) == "0,0,0",
			"Kern: Der Lauf ohne Helden kauft mit kern=true keine Heldenstufe")
	for zusatz: Array in [[], ["--strategien", "untaetig,hoelle"], ["--strategien", "untaetig", "--vergleich"]]:
		ausgabe.clear()
		code = OS.execute(OS.get_executable_path(), _aufruf(grund + zusatz), ausgabe, true)
		pruefe(code == 2 and "kern=true" in "".join(ausgabe), "Kern: sim/lauf.gd lehnt %s mit Meldung und Code 2 ab" % [zusatz])
	ausgabe.clear()
	code = OS.execute(OS.get_executable_path(), _aufruf(grund + ["--strategien", "untaetig", "--setze", "kern_haltetage=0"]), ausgabe, true)
	pruefe(code == 2 and "kern_haltetage" in "".join(ausgabe), "Kern: sim/lauf.gd lehnt kern_haltetage=0 mit Meldung und Code 2 ab")
	# Kleine Stichprobe des Ziels aus T110, 12 bis 16 Tage gelten im Mittel über 200 Welten.
	var summe: float = 0.0
	for seed_wert in range(1, 41):
		var welt := Welt.new(SimWerte.fuer_spiel(), seed_wert, "mittel", "untaetig", 0)
		welt.spiele()
		summe += welt.tag
	pruefe(summe / 40.0 >= 12.0 and summe / 40.0 <= 16.0, "Kern: Ohne Helden fällt die erste Welt nach 12 bis 16 Tagen, hier %.1f" % (summe / 40.0))
	DirAccess.remove_absolute(csv)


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
	pruefe("Dauervergleich nicht" in text and "Sturmvergleich nicht" in text, "Ohne Vergleichsgruppen bleiben beide Frontziele ungeprüft")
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
	pruefe(zeilen.size() == 1 + 3 * 3 and zeilen[0].begins_with("seed,profil,strategie,front,stufe")
			and zeilen[1].split(",")[3] == Bot.WIE_HEUTE
			and ",ausruestung,erz_ertrag,erz_bau,erz_reparatur,erz_reiter,erz_rest,stuerme," in zeilen[0]
			and ",vorbereitet_sturm_geschlossen,gefangene,verschleppte,befreite_staerke,portal_tage,offiziere," in zeilen[0]
			and zeilen[0].ends_with("gewinntag_kirchendorf,rueckhalt_kirchendorf,gewinntag_kloster,rueckhalt_kloster,"
					+ "gewinntag_magierschule,rueckhalt_magierschule,gewinntag_greifenhorst,rueckhalt_greifenhorst,versorgung_kirchendorf,"
					+ "beschuss,erz_werkstatt,katapulte_fertig,erz_katapulte,"
					+ "magier_fertig,erz_magier,priester_fertig,erz_priester,geheilt,beschworen,unterbunden,"
					+ "greifenreiter_fertig,erz_greifenreiter,vorwarnungen,vorlauf_tage,flugschaden,legendenfunde,schutzeinsaetze"),
			"Die CSV enthält je Welt die Siedlungsgewinne, Beschuss, fertige Katapulte und Erzbilanz")
	datei.close()
	_teste_front_aufruf(csv)
	_teste_ohne_vor_setze(csv)
	for falsch: Array in [["--front", "schnell"], ["--front", "faul,schnell"], ["--front", "kontert,"],
			["--front", "faul,faul"], ["--front"], ["--welten", "0"], ["--profile", "mittelmaessig"], ["--setze", "grundruck=90"],
			["--setze", "kraft_kosten=0"], ["--setze", "kraft_kostenanstieg=-1"],
			["--setze", "gegenstand_reihen_je_guete=0"], ["--setze", "gegenstand_chance_selten=0.95"],
			["--setze", "gegenstand_chance_selten=0.6", "--setze", "gegenstand_chance_aussergewoehnlich=0.5"],
			["--setze", "ausruestung_kraft_je_punkt=1e400"], ["--setze", "GEGENSTAND_TIEFEN=5"],
			["--setze", "GEGENSTAND_SPANNEN=1/2/3/4/5/6/7/8"], ["--setze", "gegenstand_reihen_je_guete=99999999999999999999"],
			["--setze", "kraft_kosten=0.000000000001,kraft_kostenanstieg=0,start_energie_held=0,max_tage=1"], ["--unbekannt"],
			["--ohne", "kontern"], ["--setze", "leitrolle_anteil=0.3"], ["--setze", "fuerst_neigung=2/0/0"],
			["--setze", "reiter_tempo=0"], ["--setze", "reiter_erz=-1"], ["--setze", "mauer_kosten=1/0/3"],
			["--setze", "mauer_kosten=1/2"], ["--setze", "brecher_schaden=-1"], ["--setze", "brecher_schaden=1e400"],
			["--setze", "offizier_chance=0/2/0/0"], ["--setze", "gesinnung_kirche=50"], ["--setze", "rueckhalt_gewinn=-1"],
			["--ohne", "magie,flieger", "--setze", "konter_stark=30"], ["--setze", "konter_stark=3000"]]:
		# Bei einer Regression nur eine Welt spielen und die CSV des Tests verwenden.
		var argumente: Array = ["--welten", "1", "--profile", "mittel", "--strategien", "gemischt", "--stufen", "0", "--csv", csv]
		argumente.append_array(falsch)
		code = OS.execute(OS.get_executable_path(), _aufruf(argumente), [], true)
		pruefe(code == 2, "Ungültiger Aufruf endet mit Code 2: %s" % " ".join(falsch))


func _teste_front_aufruf(csv: String) -> void:
	var argumente: Array = ["--welten", "3", "--profile", "mittel", "--stufen", "0", "--csv", csv]
	var einzeln: PackedStringArray = []
	var standard: String = ""
	for variante: String in ["", "wie_heute", "faul", "kontert"]:
		var aufruf: Array = argumente if variante.is_empty() else argumente + ["--front", variante]
		var code: int = OS.execute(OS.get_executable_path(), _aufruf(aufruf), [], true)
		var daten: String = FileAccess.get_file_as_string(csv)
		if variante.is_empty():
			standard = daten
			pruefe(code == 0 and not standard.is_empty(), "Ohne --front entsteht die Standard-CSV")
			continue
		if variante == Bot.WIE_HEUTE:
			pruefe(standard == daten, "Ohne --front ist die CSV bytegleich zu --front wie_heute")
		var zeilen: PackedStringArray = daten.strip_edges().split("\n")
		var richtig: bool = zeilen.size() == 10
		if einzeln.is_empty():
			einzeln.append(zeilen[0])
		for i in range(1, zeilen.size()):
			richtig = richtig and zeilen[i].split(",")[3] == variante
			einzeln.append(zeilen[i])
		pruefe(code == 0 and richtig, "CSV nennt %s für jede Welt des Einzellaufs" % variante)
	var zusammen: Array = argumente + ["--front", ",".join(Bot.FRONTEN)]
	var ausgabe: Array = []
	var code: int = OS.execute(OS.get_executable_path(), _aufruf(zusammen), ausgabe, true)
	pruefe(code == 0 and FileAccess.get_file_as_string(csv).strip_edges() == "\n".join(einzeln)
			and "".join(ausgabe).count("Zielwerte aus dem Umsetzungsplan") == 1,
			"Gemeinsamer Lauf wie die Einzelläufe, die Ziele aus Plan 1b gelten nur für wie_heute")
	pruefe("Kontert" in "".join(ausgabe) and "Vorbereitete" in "".join(ausgabe), "Beide Frontziele erscheinen")
	ausgabe.clear()
	code = OS.execute(OS.get_executable_path(), _aufruf(zusammen + ["--ohne", "haltung"]), ausgabe, true)
	pruefe(code == 0 and "Kontert" in "".join(ausgabe) and "Sturmvergleich nicht" in "".join(ausgabe),
			"Ohne vorbereitete Stürme bleibt nur das Sturmziel ungeprüft")
	ausgabe.clear()
	code = OS.execute(OS.get_executable_path(), _aufruf(zusammen + ["--vergleich"]), ausgabe, true)
	var text: String = "".join(ausgabe)
	pruefe(code == 0 and text.count("alle Regeln") == 3 and text.count("ohne belagerung") == 3 and text.count("ohne magie") == 3
			and text.count("ohne legenden") == 3 and text.count("ohne flieger") == 3 and text.count("ohne haltung") == 3 and text.count("ohne sicht") == 3 and text.count("ohne befestigungen") == 3
			and "Front: wie_heute" in text and "Front: faul" in text and "Front: kontert" in text,
			"Der Regelvergleich trennt die drei Frontvarianten")
	ausgabe.clear()
	var vorher: PackedByteArray = FileAccess.get_file_as_bytes(csv)
	code = OS.execute(OS.get_executable_path(), _aufruf(argumente + ["--front", "schnell"]), ausgabe, true)
	pruefe(code == 2 and "schnell" in "".join(ausgabe) and FileAccess.get_file_as_bytes(csv) == vorher,
			"Unbekannte Frontvariante mit Meldung und Code 2, die CSV bleibt erhalten")


## konter_stark=30 scheitert mit Belagerung allein, gilt aber mit den drei Kernrollen.
func _teste_ohne_vor_setze(csv: String) -> void:
	var argumente: Array = ["--welten", "3", "--profile", "mittel", "--strategien", "gemischt", "--stufen", "0", "--csv", csv]
	var daten: PackedStringArray = []
	var gestartet: bool = true
	for schalter: Array in [["--setze", "flieger=false,magie=false,belagerung=false,konter_stark=30"], ["--ohne", "belagerung,magie,flieger", "--setze", "konter_stark=30"],
			["--ohne", "belagerung,magie,flieger"], ["--ohne", "belagerung,magie,flieger", "--setze", "belagerung=true,magie=true"]]:
		DirAccess.remove_absolute(csv)
		gestartet = OS.execute(OS.get_executable_path(), _aufruf(argumente + schalter), [], true) == 0 and gestartet
		daten.append(FileAccess.get_file_as_string(csv))
	pruefe(gestartet and not daten[0].is_empty() and daten[0] == daten[1] and daten[1] != daten[2],
			"Mit --ohne belagerung,magie gilt --setze konter_stark=30 für die drei Kernrollen")
	pruefe(not daten[2].is_empty() and daten[2] == daten[3], "--ohne hat Vorrang vor --setze")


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
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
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
func _teste_spielstand_bot(variante: String) -> void:
	var pfad: String = _spielstand_pfad("bot")
	var gleich: bool = true
	var portale: int = 0
	var befreite: float = 0.0
	for seed_wert in range(1, 6):
		var durchgehend := Welt.new(SimWerte.new(), seed_wert, "stark", "gemischt", 2, variante)
		durchgehend.spiele()
		var welt := Welt.new(SimWerte.new(), seed_wert, "stark", "gemischt", 2, variante)
		var schritte: int = 0
		while gleich and welt.ende.is_empty():
			if schritte % 7 == 3:
				var geladen: Welt = _gesichert_und_geladen(welt, pfad)
				gleich = gleich and geladen != null and geladen.spieler != null and geladen.spieler.strategie == "gemischt"
				gleich = gleich and geladen.spieler.frontvariante == variante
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
			"Spielstand: Eine Welt mit Bot %s läuft nach jedem Laden weiter wie ohne Unterbrechung (%d Portale zu)" % [variante, portale])


## Jedes Feld der Weltsimulation steht im Spielstand oder ist mit Grund ausgenommen.
## So fällt ein neues Feld auf, das im Spielstand fehlen würde.
func _teste_spielstand_vollstaendig() -> void:
	var werte := SimWerte.new()
	var welt := Welt.new(werte, 1, "mittel", "gemischt", 0)
	var objekte: Dictionary = {
		"Welt": [welt, Spielstand.FELDER_WELT], "Front": [welt.front, Spielstand.FELDER_FRONT],
		"Front.Mauer": [welt.front.mauern["A1L1"], Spielstand.FELDER_MAUER],
		"Front.Befestigung": [welt.front.stellungen["A1L1"], Spielstand.FELDER_STELLUNG],
		"Front.Abschnitt": [welt.front.abschnitte[0], Spielstand.FELDER_ABSCHNITT],
		"Trupp": [welt.front.trupps[0], Spielstand.FELDER_TRUPP],
		"Front.Legende": [welt.front.legende, Spielstand.FELDER_LEGENDE],
		"Offizier": [welt.front.befreie_offizier(), Spielstand.FELDER_OFFIZIER],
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
	var werte := SimWerte.new()
	werte.profile["mittel"].endkampf = 1.0
	var welt := Welt.new(werte, 2, "mittel", Welt.OHNE_BOT, 0)
	welt.front.abschnitte[0].zustand = 0.1
	welt.beende_tag()
	welt.front.abschnitte[0].zustand = 0.1
	welt.held.tode = 2
	var fehler: String = Spielstand.speichere(welt, pfad, Option.new("energie", -1, 1))
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, werte)
	pruefe(fehler.is_empty() and geladen.fehler.is_empty() and geladen.welt != null and geladen.abgebrochen != null
			and geladen.welt.statistik["endkaempfe"] == 1 and geladen.welt.ende.is_empty()
			and not geladen.abbruch_als_tod and geladen.welt.held.tode == 2,
			"Spielstand: Wenn der Endkampf den Helden zurückruft und die Welt weiterläuft, zählt kein zusätzlicher Tod. " + geladen.fehler)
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
	var fremde_art: Dictionary = daten.duplicate(true)
	fremde_art["front"]["trupps"][0]["art"] = "drachen"
	var schiefe_mischung: Dictionary = daten.duplicate(true)
	schiefe_mischung["front"]["abschnitte"][1]["mischung"]["fussvolk"] = 0.95
	var endlose_mischung: Dictionary = daten.duplicate(true)
	endlose_mischung["front"]["abschnitte"][2]["mischung"]["fernkampf"] = NAN
	var fremde_rolle: Dictionary = daten.duplicate(true)
	var rollen: Dictionary = fremde_rolle["front"]["abschnitte"][0]["mischung"]
	rollen["fremd"] = rollen["schnelle"]
	rollen.erase("schnelle")
	var kurzes_lagebild: Dictionary = daten.duplicate(true)
	kurzes_lagebild["welt"]["_lagebilder"][0] = PackedFloat32Array([100.0, 100.0, 100.0, 100.0, 100.0, 100.0])
	var lagebild_werte: Dictionary[String, Array] = {
		"Lagebild mit NAN": [0, NAN], "Lagebild mit INF": [1, INF],
		"Lagebild mit negativer Rollenstärke": [Welt.LAGEBILD_ROLLEN, -1.0],
	}
	var lagebild_daten: Dictionary[String, Dictionary] = {}
	for fall: String in lagebild_werte:
		var kaputt: Dictionary = daten.duplicate(true)
		var bild: PackedFloat32Array = (kaputt["welt"]["_lagebilder"][0] as PackedFloat32Array).duplicate()
		bild[lagebild_werte[fall][0] as int] = lagebild_werte[fall][1] as float
		kaputt["welt"]["_lagebilder"][0] = bild
		lagebild_daten[fall] = kaputt
	var fremde_wahl: Dictionary = daten.duplicate(true)
	fremde_wahl["welt"]["produktion_art"] = "drachen"
	var fremder_sammelpunkt: Dictionary = daten.duplicate(true)
	fremder_sammelpunkt["welt"]["produktion_sammelpunkt"] = "Portal1"
	var folge_zu_weit: Dictionary = daten.duplicate(true)
	folge_zu_weit["welt"]["_produktion_folge"] = SimWerte.ARTEN.size()
	var auftraege: Dictionary[String, Dictionary] = {
		"Reiter aus Stadt": {"art": "reiter", "herkunft": "Stadt", "sammelpunkt": "", "tage": 2},
		"fremde Herkunft": {"art": "soldaten", "herkunft": "Burg", "sammelpunkt": "", "tage": 2},
		"laufende Produktion mit unbekannter Art": {"art": "drachen", "sammelpunkt": "", "tage": 2},
		"laufende Produktion ohne Resttage": {"art": "reiter", "sammelpunkt": "", "tage": 0},
		"laufende Produktion mit zu vielen Resttagen": {"art": "reiter", "sammelpunkt": "", "tage": welt.werte.produktion_tage + 1},
		"laufende Produktion ohne Sammelpunkt-Feld": {"art": "reiter", "tage": 2},
		"laufende Produktion mit unbekanntem Sammelpunkt": {"art": "reiter", "sammelpunkt": "Aufmarsch1", "tage": 2},
	}
	var faelle: Dictionary[String, PackedByteArray] = {
		"unbekannte Art eines Trupps": _mit_spielstand_daten(echt, fremde_art),
		"Mischung mit falscher Summe": _mit_spielstand_daten(echt, schiefe_mischung),
		"Mischung mit nicht endlichem Anteil": _mit_spielstand_daten(echt, endlose_mischung),
		"Mischung mit fremder Rolle": _mit_spielstand_daten(echt, fremde_rolle),
		"zu kurzes Lagebild": _mit_spielstand_daten(echt, kurzes_lagebild),
		"unbekannte Art der Produktion": _mit_spielstand_daten(echt, fremde_wahl),
		"unbekannter Sammelpunkt der Produktion": _mit_spielstand_daten(echt, fremder_sammelpunkt),
		"Produktion reihum außerhalb der Arten": _mit_spielstand_daten(echt, folge_zu_weit),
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
	for fall: Array in [["unbekannte Frontvariante", "gemischt", "schnell"], ["Frontvariante ohne Bot", "", "faul"],
			["fehlende Frontvariante", "gemischt", null], ["leere Frontvariante", "gemischt", ""]]:
		var mit_bot: Dictionary = daten.duplicate(true)
		mit_bot["welt"]["strategie"] = fall[1]
		mit_bot["welt"]["frontvariante"] = fall[2]
		faelle[fall[0]] = _mit_spielstand_daten(echt, mit_bot)
	for fall: String in lagebild_daten:
		faelle[fall] = _mit_spielstand_daten(echt, lagebild_daten[fall])
	for fall: String in auftraege:
		var mit_auftrag: Dictionary = daten.duplicate(true)
		auftraege[fall].get_or_add("herkunft", SimWerte.GESTUET)
		(mit_auftrag["welt"]["_produktion"] as Array).append(auftraege[fall])
		faelle[fall] = _mit_spielstand_daten(echt, mit_auftrag)
	var meldungen: Dictionary[String, String] = {
		"unbekannte Frontvariante": "Unbekannte Frontvariante schnell",
		"Frontvariante ohne Bot": "Frontvariante faul ohne Bot",
		"fehlende Frontvariante": "frontvariante fehlt oder hat den falschen Typ",
		"leere Frontvariante": "Unbekannte Frontvariante",
		"unbekannte Art eines Trupps": "Trupp 0: Unbekannte Art drachen.",
		"Mischung mit falscher Summe": "Abschnitt 1: Die Anteile der Mischung ergeben zusammen",
		"Mischung mit nicht endlichem Anteil": "Abschnitt 2: Der Anteil der Rolle fernkampf ist keine endliche Zahl",
		"Mischung mit fremder Rolle": "abschnitt 0.mischung hat abweichende Schlüssel",
		"zu kurzes Lagebild": "Die Lagebilder passen nicht zu den Abschnitten.",
		"Lagebild mit NAN": "Lagebild 0, Abschnitt 0: Der Wert nan an Stelle 0 ist keine endliche Zahl ab 0.",
		"Lagebild mit INF": "Lagebild 0, Abschnitt 0: Der Wert inf an Stelle 1 ist keine endliche Zahl.",
		"Lagebild mit negativer Rollenstärke": "Lagebild 0, Abschnitt 0: Der Wert -1.0 an Stelle %d ist keine endliche Zahl ab 0." % Welt.LAGEBILD_ROLLEN,
		"unbekannte Art der Produktion": "Die Produktion nennt die unbekannte Art drachen.",
		"unbekannter Sammelpunkt der Produktion": "Die Produktion nennt den unbekannten Sammelpunkt Portal1.",
		"Produktion reihum außerhalb der Arten": "Die Produktion reihum steht an der ungültigen Stelle %d." % SimWerte.ARTEN.size(),
		"Reiter aus Stadt": "Die laufende Produktion 0 hat eine ungültige Herkunft.",
		"fremde Herkunft": "Die laufende Produktion 0 hat eine ungültige Herkunft.",
		"laufende Produktion mit unbekannter Art": "Die laufende Produktion 0 nennt die unbekannte Art drachen.",
		"laufende Produktion ohne Resttage": "Die laufende Produktion 0 hat 0 Resttage, möglich sind 1 bis %d." % welt.werte.produktion_tage,
		"laufende Produktion mit zu vielen Resttagen": "Die laufende Produktion 0 hat %d Resttage" % (welt.werte.produktion_tage + 1),
		"laufende Produktion ohne Sammelpunkt-Feld": "Der laufenden Produktion 0 fehlt Art, Herkunft, Sammelpunkt oder Resttage.",
		"laufende Produktion mit unbekanntem Sammelpunkt": "Die laufende Produktion 0 nennt den unbekannten Sammelpunkt Aufmarsch1.",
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
