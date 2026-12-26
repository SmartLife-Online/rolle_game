extends "res://tests/test_basis.gd"
## Rauchtest der Kampf-Probe. Ersetzt nicht das Spielen, findet aber kaputte
## Angriffe, Ankündigungen, Wellen und den Neustart.
##
## Aufruf: godot --headless --path . --fixed-fps 60 --script res://tests/test_kampf_probe.gd

# Testannahme: übliche einfache Reaktionszeit auf ein Bildschirm-Signal, 250 ms.
const REAKTIONSZEIT: float = 0.25


func _lauf() -> void:
	await _teste_schlagfolge()
	await _teste_schwerer_schlag_unterbricht_brecher()
	await _teste_stoss()
	await _teste_glut()
	await _teste_stoss_ohne_glut()
	await _teste_rundumschlag()
	await _teste_rundumschlag_ohne_wirkung()
	await _teste_rundumschlag_mit_staerke()
	await _teste_glutbastion_sofort()
	await _teste_glutbastion()
	await _teste_glutbastion_ende()
	await _teste_glutbastion_ohne_wirkung()
	await _teste_glutbastion_neben_rundumschlag()
	await _teste_feuerlanze()
	await _teste_feuerlanze_hindernis()
	await _teste_feuerlanze_saeulenecke()
	await _teste_feuerlanze_ohne_wirkung()
	await _teste_feuerlanze_mit_macht()
	await _teste_feuerlanze_raumwechsel()
	await _teste_feuerlanze_neben_anderen()
	_teste_heldenwerte()
	_teste_talente()
	await _teste_probestand()
	await _teste_probestand_talente()
	await _teste_imp_sprung()
	await _teste_imp_gestalt()
	await _teste_ausweichen_vor_dem_sprung()
	await _teste_bodenschlag()
	await _teste_reaktion_imp()
	await _teste_reaktion_brecher()
	await _teste_hieb_trifft()
	await _teste_bodenschlag_nach_hieb()
	await _teste_hieb_verfehlt()
	await _teste_angriffswahl_imp()
	await _teste_angriffswahl_brecher()
	await _teste_unterbrochene_erholung()
	await _teste_hieb_belegt_platz()
	await _teste_hieb_abbruch()
	await _teste_hiebpause_bei_abbruch()
	await _teste_hieb_grundformen()
	await _teste_hexer_zaubert()
	await _teste_hexer_abbruch()
	await _teste_hexer_haelt_abstand()
	await _teste_hexer_flieht_sofort()
	await _teste_hexer_an_fluchtgrenze()
	await _teste_hexer_in_der_ecke()
	await _teste_hexer_deckung()
	await _teste_hexer_ausweichen()
	await _teste_hexer_ohne_zauber()
	_teste_wegpunkt()
	_teste_enge_saeulenwege()
	await _teste_gemeinsame_zielverbindungen()
	await _teste_wegtakt()
	await _teste_imp_folgt_laufendem_helden()
	await _teste_versperrter_weg()
	await _teste_umgehen()
	await _teste_brecher_an_der_ersten_ecke()
	await _teste_umgehen_an_der_wand()
	await _teste_saeulenreihe()
	await _teste_ueberlappende_sperren()
	await _teste_brecher_in_schmaler_spur()
	await _teste_ansturm_vor_saeule()
	await _teste_ansturm_bei_held_an_saeule()
	await _teste_ansturm_mit_hindernis_hinter_held()
	await _teste_gedraenge_an_saeule()
	await _teste_brecher_vor_besetztem_durchgang()
	await _teste_brecher_in_engstelle()
	await _teste_hexer_sucht_sicht()
	await _teste_hexer_sucht_sicht_an_der_wand()
	await _teste_hexer_weicht_um_saeule()
	await _teste_hexer_fluchtziel_in_saeule()
	await _teste_zauber_treffer()
	await _teste_zauber_deckung()
	await _teste_zauber_abbruch()
	await _teste_hexer_klaenge(false)
	await _teste_hexer_klaenge(true)
	await _teste_hexer_pegel()
	await _teste_zauber_klang_fehlt()
	await _teste_zauberhand()
	await _teste_wellen()
	await _teste_tod_und_neustart()
	await _teste_rollen(false)
	await _teste_rollen(true)
	await _teste_einfache_klinge()
	await _teste_falscher_pfad_der_figur()
	await _teste_unvollstaendige_montur()
	await _teste_rollen_der_gegner(false)
	await _teste_rollen_der_gegner(true)
	await _teste_armglut_des_brechers()
	await _teste_fehlende_hexerfigur_beim_start()
	await _teste_fehler_der_gegnerfigur()
	await _teste_geteilter_clip()
	await _teste_raum()


## Ohne `eigene_werte` nutzt die Probe die Werte aus kampf_werte.gd.
func _neue_probe(mit_wellen: bool, eigene_werte: KampfWerte = null) -> KampfProbe:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var probe: KampfProbe = (load("res://kampf_probe/kampf_probe.tscn") as PackedScene).instantiate()
	probe.wellen_aktiv = mit_wellen
	probe.werte = eigene_werte
	root.add_child(probe)
	current_scene = probe
	await warte(0.05)
	return probe


func _klick(aktion: String) -> void:
	Input.action_press(aktion)
	await physics_frame
	await physics_frame
	Input.action_release(aktion)


## Bewegungstaste quer zu einer Richtung am Boden.
func _quer_zu(richtung: Vector3) -> String:
	return "hoch" if absf(richtung.x) > absf(richtung.z) else "links"


## Bewegungstaste entgegen der vorherrschenden Richtung am Boden.
func _weg_von(richtung: Vector3) -> String:
	if absf(richtung.x) > absf(richtung.z):
		return "links" if richtung.x > 0.0 else "rechts"
	return "hoch" if richtung.z > 0.0 else "runter"


func _teste_schlagfolge() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.6, true)
	await _klick("angriff_leicht")
	var getroffen := await warte_bis(func() -> bool: return imp.leben < imp.max_leben, 0.4)
	pruefe(getroffen, "Der erste Schlag trifft einen Imp vor dem Helden")
	pruefe(imp.zustand == Gegner.Zustand.TAUMELN, "Ein leichter Treffer lässt den Imp taumeln")
	for i in 6:
		if not is_instance_valid(imp) or imp.zustand == Gegner.Zustand.TOT:
			break
		await warte(0.2)
		await _klick("angriff_leicht")
	await warte(0.3)
	pruefe(not is_instance_valid(imp) or imp.zustand == Gegner.Zustand.TOT, "Die Schlagfolge besiegt den Imp")
	pruefe(probe.besiegt_gesamt == 1, "Besiegte Gegner werden gezählt")


func _teste_schwerer_schlag_unterbricht_brecher() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	var kuendigt_an := await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	pruefe(kuendigt_an, "Der Brecher kündigt seinen Bodenschlag an")
	Input.action_press("angriff_schwer")
	await warte(0.7)
	Input.action_release("angriff_schwer")
	await warte(0.15)
	pruefe(brecher.max_leben - brecher.leben > werte.schwer_schaden_min, "Aufgeladen macht der schwere Schlag mehr Schaden als ungeladen")
	pruefe(brecher.zustand == Gegner.Zustand.TAUMELN, "Ein aufgeladener schwerer Schlag unterbricht den Brecher")
	await warte(1.0)
	pruefe(held.leben == werte.held_leben, "Der unterbrochene Bodenschlag trifft nicht")


## Werte ohne Glut über die Zeit, damit die Glut nur durch Stoß und Treffer
## wechselt. Höchstwert und Kosten stehen fest, damit die Tests nicht an den
## Startwerten in kampf_werte.gd hängen: Die volle Glut reicht für zwei Stöße.
func _werte_ohne_glut_ueber_zeit() -> KampfWerte:
	var werte := KampfWerte.new()
	werte.glut_je_sekunde = 0.0
	werte.glut_max = 100.0
	werte.stoss_glut = 40.0
	return werte


func _teste_stoss() -> void:
	var werte := _werte_ohne_glut_ueber_zeit()
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var links := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(-2.0, 0.0, 0.0), true)
	var rechts := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(2.0, 0.0, 0.0), true)
	pruefe(held.glut == werte.glut_max, "Der Held beginnt mit voller Glut")
	await _klick("stoss")
	await warte(0.3)
	pruefe(links.leben < links.max_leben and rechts.leben < rechts.max_leben, "Der Stoß trifft Gegner auf beiden Seiten")
	pruefe(links.position.distance_to(held.position) > 3.0 and rechts.position.distance_to(held.position) > 3.0, "Der Stoß wirft Gegner zurück")
	pruefe(is_equal_approx(held.glut, werte.glut_max - werte.stoss_glut), "Der Stoß kostet %d Glut (Glut %.1f)" % [
			roundi(werte.stoss_glut), held.glut])
	pruefe(_balken_zeigt_glut(probe), "Der Balken zeigt die Glut")
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	var leben_vorher := links.leben
	var glut_vorher := held.glut
	await _klick("stoss")
	pruefe(held._stoss_wartet > 0.0 and held.zustand == Held.Zustand.FREI and links.leben == leben_vorher
			and held.glut == glut_vorher and probe._glut_fehlt_rest == 0.0,
			"Während der Abklingzeit gibt es keinen zweiten Stoß, Glut und Zustand des Helden bleiben")
	await warte_bis(func() -> bool: return held._stoss_wartet <= 0.0, werte.stoss_abklingzeit + 1.0)
	await _klick("stoss")
	pruefe(held.zustand == Held.Zustand.STOSS and is_equal_approx(held.glut, werte.glut_max - 2.0 * werte.stoss_glut),
			"Nach der Abklingzeit fällt der zweite Stoß und kostet wieder Glut")

	# In der Abklingzeit mit zu wenig Glut: Die Anzeige meldet die fehlende Glut.
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	var wartet_vorher: float = held._stoss_wartet
	leben_vorher = links.leben
	glut_vorher = held.glut
	await _klick("stoss")
	pruefe(wartet_vorher > 0.0 and glut_vorher < werte.stoss_glut and probe._glut_fehlt_rest > 0.0,
			"Fehlt in der Abklingzeit die Glut, meldet die Anzeige das")
	pruefe(held.zustand == Held.Zustand.FREI and links.leben == leben_vorher and held.glut == glut_vorher
			and held._stoss_wartet < wartet_vorher,
			"Dabei bleiben Glut und Zustand des Helden, und die Abklingzeit beginnt nicht neu")


## Zeigt der Balken den Anteil der Glut am Höchstwert?
func _balken_zeigt_glut(probe: KampfProbe) -> bool:
	return absf(probe._glut_balken.value - probe.held.glut / probe.werte.glut_max * 100.0) < 0.02


## Happy Path: Der Stoß kostet Glut, jeder getroffene Gegner füllt sie, über die
## Zeit wächst sie nur, solange Gegner im Raum sind.
func _teste_glut() -> void:
	var werte := _werte_ohne_glut_ueber_zeit()
	# Ohne Rückstoß bleiben die Gegner in Reichweite der Schläge.
	werte.stoss_rueckstoss = 0.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var quer: Vector3 = held.blick.cross(Vector3.UP)
	var links := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.6 + quer * 0.6, true)
	var rechts := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.6 - quer * 0.6, true)
	await _klick("stoss")
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	var nach_stoss: float = held.glut
	var leben_links: float = links.leben
	var leben_rechts: float = rechts.leben
	await _klick("angriff_leicht")
	await warte_bis(func() -> bool: return links.leben < leben_links and rechts.leben < leben_rechts, 0.4)
	pruefe(is_equal_approx(nach_stoss, werte.glut_max - werte.stoss_glut)
			and is_equal_approx(held.glut, nach_stoss + 2.0 * werte.glut_je_treffer),
			"Nach dem Stoß füllt ein Schlag die Glut je getroffenem Gegner (Glut %.1f nach %.1f)" % [held.glut, nach_stoss])
	pruefe(_balken_zeigt_glut(probe), "Der Balken folgt der Glut")

	probe = await _neue_probe(false, werte)
	held = probe.held
	held.aendere_glut(-50.0)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	Input.action_press("angriff_schwer")
	await warte(0.3)
	Input.action_release("angriff_schwer")
	await warte_bis(func() -> bool: return brecher.leben < brecher.max_leben, 0.4)
	pruefe(is_equal_approx(held.glut, werte.glut_max - 50.0 + werte.glut_je_treffer), "Auch der schwere Schlag füllt die Glut je Treffer")
	held.aendere_glut(werte.glut_max)
	pruefe(held.glut == werte.glut_max, "Die Glut steigt nicht über den Höchstwert")

	# Über die Zeit, mit den Werten aus kampf_werte.gd.
	probe = await _neue_probe(false)
	held = probe.held
	werte = probe.werte
	var halb: float = werte.glut_max * 0.5
	held.aendere_glut(halb - held.glut)
	await warte(0.5)
	pruefe(held.glut == halb, "Ohne Gegner im Raum wächst die Glut nicht")
	probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 8.0, true)
	await warte(0.5)
	var gewachsen: float = held.glut - halb
	var erwartet: float = werte.glut_je_sekunde * 0.5
	pruefe(erwartet > 0.0 and absf(gewachsen - erwartet) < 0.05,
			"Mit einem Gegner im Raum wächst die Glut um glut_je_sekunde (%.2f in 0,5 s, erwartet %.2f)" % [gewachsen, erwartet])


## Fehlerfall: Ohne genug Glut löst der Stoß nicht aus, und die Anzeige zeigt es.
func _teste_stoss_ohne_glut() -> void:
	var werte := _werte_ohne_glut_ueber_zeit()
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var links := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(-2.0, 0.0, 0.0), true)
	var rechts := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(2.0, 0.0, 0.0), true)
	held.aendere_glut(werte.stoss_glut - 1.0 - held.glut)
	var glut_vorher: float = held.glut
	await warte(0.05)
	pruefe(probe._glut_text.text.contains("Stoß (Q)") and probe._glut_text.modulate.a < 1.0,
			"Reicht die Glut nicht für den Stoß, ist sein Text in der Anzeige blass")
	await _klick("stoss")
	await warte(0.05)
	pruefe(held.zustand == Held.Zustand.FREI and held.rolle() != "stoss", "Ohne genug Glut bleibt der Held frei")
	pruefe(links.leben == links.max_leben and rechts.leben == rechts.max_leben, "Ohne genug Glut trifft der Stoß keinen Gegner")
	pruefe(held.glut == glut_vorher and is_zero_approx(held._stoss_wartet), "Die Glut bleibt, und es beginnt keine Abklingzeit")
	pruefe(probe._glut_text.text == "Zu wenig Glut" and probe._glut_text.modulate.a == 1.0,
			"Die Anzeige meldet die fehlende Glut")
	await warte(KampfProbe.GLUT_FEHLT_DAUER + 0.1)
	pruefe(probe._glut_text.text.contains("Stoß (Q)"), "Danach zeigt die Anzeige wieder die Kosten des Stoßes")
	await _klick("stoss")
	pruefe(probe._glut_fehlt_rest > 0.0, "Ein zweiter Versuch meldet die fehlende Glut erneut")
	held.aendere_glut(1.0)
	await warte(0.05)
	pruefe(probe._glut_text.text.contains("Stoß (Q)") and probe._glut_text.modulate == Color.WHITE
			and probe._glut_balken.modulate == Color.WHITE,
			"Reicht die Glut wieder, endet der Hinweis vor seiner Zeit")
	await _klick("stoss")
	pruefe(links.leben < links.max_leben and is_zero_approx(held.glut), "Mit genau genug Glut fällt der Stoß")
	await warte(0.05)
	pruefe(probe._glut_text.text.contains("Stoß (Q)"), "Nach dem Stoß kehrt der überholte Hinweis nicht zurück")


## Werte für den Rundumschlag: Der Probestand wählt zwei Talente der
## Klinge. Die Glut wechselt nur durch die Fähigkeit, und kein Gegner greift an.
## Kosten und Abklingzeit stehen fest, damit die Tests nicht an den Startwerten
## in kampf_werte.gd hängen.
func _werte_mit_rundumschlag() -> KampfWerte:
	var werte := _werte_ohne_glut_ueber_zeit()
	werte.probe_talente = {"klinge": 2}
	werte.rundumschlag_glut = 30.0
	werte.rundumschlag_abklingzeit = 1.5
	werte.max_gleichzeitige_angriffe = 0
	return werte


## Die Zeile der Anzeige zur ersten freigeschalteten Fähigkeit.
func _zeile_der_faehigkeit(probe: KampfProbe) -> Label:
	return probe._faehigkeit_texte[0]


## Happy Path: Mit dem zweiten Talent der Klinge trifft der Rundumschlag nach
## seinem Ausholen jeden Gegner im Umkreis und keinen außerhalb. Er kostet Glut
## und sperrt sich für die Abklingzeit. Die Anzeige nennt Taste, Kosten und
## Bereitschaft.
func _teste_rundumschlag() -> void:
	var werte := _werte_mit_rundumschlag()
	# Eigene Radien mit deutlichem Abstand, und die Brecher stehen still. So hängt
	# die Prüfung des Umkreises nicht an den Startwerten.
	werte.rundumschlag_radius = 3.0
	werte.stoss_radius = 5.0
	werte.brecher_tempo = 0.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var nah: float = werte.rundumschlag_radius - 0.5
	var links := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3(-nah, 0.0, 0.0), true)
	var hinten := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3(0.0, 0.0, nah), true)
	# Zwischen beiden Umkreisen: Mit dem Radius des Stoßes läge dieser Brecher im Umkreis.
	var aussen: float = werte.rundumschlag_radius + werte.brecher_radius
	var aussen_stoss: float = werte.stoss_radius + werte.brecher_radius
	var fern := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3((aussen + aussen_stoss) * 0.5, 0.0, 0.0), true)
	pruefe(werte.rundumschlag_frei and held.faehigkeiten.size() == 1 and held.faehigkeiten[0].name == "Rundumschlag"
			and held.ist_bereit(held.faehigkeiten[0]), "Das zweite Talent der Klinge schaltet den Rundumschlag frei")
	pruefe(probe._faehigkeit_texte.size() == 1 and _zeile_der_faehigkeit(probe).text == "1: Rundumschlag · kostet 30 Glut · bereit"
			and _zeile_der_faehigkeit(probe).modulate == Color.WHITE,
			"Die Anzeige zeigt die Fähigkeit mit Taste, Kosten und Bereitschaft (%s)" % _zeile_der_faehigkeit(probe).text)

	await _klick("rundumschlag")
	pruefe(held.zustand == Held.Zustand.FAEHIGKEIT and held.rolle() == "rundumschlag"
			and is_equal_approx(held.glut, werte.glut_max - werte.rundumschlag_glut),
			"Die Taste löst den Rundumschlag aus, er kostet sofort %d Glut (Glut %.1f)" % [roundi(werte.rundumschlag_glut), held.glut])
	pruefe(werte.rundumschlag_ausholen > 0.05 and links.leben == links.max_leben, "Vor dem Ende des Ausholens trifft er noch nicht")
	var getroffen := await warte_bis(func() -> bool: return links.leben < links.max_leben, werte.rundumschlag_ausholen + 0.2)
	pruefe(getroffen and is_equal_approx(links.max_leben - links.leben, werte.rundumschlag_schaden)
			and is_equal_approx(hinten.max_leben - hinten.leben, werte.rundumschlag_schaden) and werte.rundumschlag_schaden > 0.0,
			"Der Rundumschlag trifft zwei Gegner im Umkreis nach seinen Werten, auch hinter dem Helden (Schaden %.1f)" % [
			links.max_leben - links.leben])
	var fern_abstand: float = fern.position.distance_to(held.position)
	pruefe(fern_abstand > aussen and fern_abstand < aussen_stoss and fern.leben == fern.max_leben,
			"Ein Gegner außerhalb des Umkreises, aber in dem des Stoßes, bleibt unversehrt (Abstand %.2f m, Umkreis bis %.2f m, der des Stoßes bis %.2f m)" % [
			fern_abstand, aussen, aussen_stoss])
	pruefe(is_equal_approx(held.glut, werte.glut_max - werte.rundumschlag_glut) and _balken_zeigt_glut(probe),
			"Die Glut sinkt um die Kosten, Treffer füllen sie nicht")
	await warte(0.05)
	pruefe(_zeile_der_faehigkeit(probe).text.contains("bereit in ") and _zeile_der_faehigkeit(probe).modulate.a < 1.0,
			"In der Abklingzeit nennt die Anzeige die Restzeit und ist blass (%s)" % _zeile_der_faehigkeit(probe).text)

	# Abklingzeit: Die Taste bewirkt nichts.
	var frei := await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI,
			werte.rundumschlag_ausholen + werte.rundumschlag_nachlauf + 0.5)
	var leben_vorher: float = links.leben
	var glut_vorher: float = held.glut
	await _klick("rundumschlag")
	await warte(werte.rundumschlag_ausholen + 0.1)
	pruefe(frei and held.faehigkeiten[0].wartet > 0.0 and held.zustand == Held.Zustand.FREI and links.leben == leben_vorher
			and held.glut == glut_vorher and probe._glut_fehlt_rest == 0.0,
			"In der Abklingzeit passiert nichts, Glut und Zustand des Helden bleiben")
	await warte_bis(func() -> bool: return held.faehigkeiten[0].wartet <= 0.0, werte.rundumschlag_abklingzeit + 1.0)
	await warte(0.05)
	pruefe(_zeile_der_faehigkeit(probe).text.ends_with("· bereit") and _zeile_der_faehigkeit(probe).modulate == Color.WHITE,
			"Nach der Abklingzeit zeigt die Anzeige die Fähigkeit wieder als bereit")
	await _klick("rundumschlag")
	pruefe(held.zustand == Held.Zustand.FAEHIGKEIT and is_equal_approx(held.glut, werte.glut_max - 2.0 * werte.rundumschlag_glut),
			"Nach der Abklingzeit fällt der zweite Rundumschlag und kostet wieder Glut")

	# Der Stoß bleibt daneben, wie er war.
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.5)
	glut_vorher = held.glut
	await _klick("stoss")
	pruefe(held.zustand == Held.Zustand.STOSS and is_equal_approx(held.glut, glut_vorher - werte.stoss_glut),
			"Mit dem Rundumschlag fällt der Stoß wie zuvor")


## Fehlerfälle: Ohne das Talent und ohne genug Glut passiert nichts, Glut und
## Zustand des Helden bleiben. Fehlt die Glut, meldet die Anzeige das, bis sie
## für die Kosten der Fähigkeit reicht, auch in der Abklingzeit.
func _teste_rundumschlag_ohne_wirkung() -> void:
	# Ohne das Talent, auch mit dem ersten Talent der Klinge.
	for talente: int in [0, 1]:
		var ohne := _werte_mit_rundumschlag()
		ohne.probe_talente = {"klinge": talente}
		var probe := await _neue_probe(false, ohne)
		var held := probe.held
		var nah := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3(-2.0, 0.0, 0.0), true)
		await _klick("rundumschlag")
		await warte(ohne.rundumschlag_ausholen + 0.1)
		pruefe(not ohne.rundumschlag_frei and held.faehigkeiten.is_empty() and probe._faehigkeit_texte.is_empty()
				and held.zustand == Held.Zustand.FREI and held.rolle() != "rundumschlag" and held.glut == ohne.glut_max
				and nah.leben == nah.max_leben and probe._glut_fehlt_rest == 0.0,
				"Klinge %d: Die Taste bewirkt nichts, und die Anzeige zeigt keine Fähigkeit" % talente)

	# Ohne genug Glut. Die Kosten liegen über denen des Stoßes.
	var werte := _werte_mit_rundumschlag()
	werte.rundumschlag_glut = 60.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var nah := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3(-2.0, 0.0, 0.0), true)
	held.aendere_glut(werte.rundumschlag_glut - 2.0 - held.glut)
	var glut_vorher: float = held.glut
	await _klick("rundumschlag")
	await warte(werte.rundumschlag_ausholen + 0.1)
	pruefe(held.zustand == Held.Zustand.FREI and held.glut == glut_vorher and nah.leben == nah.max_leben
			and is_zero_approx(held.faehigkeiten[0].wartet),
			"Ohne genug Glut passiert nichts, Glut und Zustand des Helden bleiben, und es beginnt keine Abklingzeit")
	pruefe(probe._glut_fehlt_rest > 0.0 and probe._glut_text.text == "Zu wenig Glut"
			and _zeile_der_faehigkeit(probe).text.ends_with("· zu wenig Glut") and _zeile_der_faehigkeit(probe).modulate.a < 1.0,
			"Die Anzeige meldet die fehlende Glut (%s)" % _zeile_der_faehigkeit(probe).text)
	held.aendere_glut(1.0)
	pruefe(held.glut >= werte.stoss_glut and probe._glut_fehlt_rest > 0.0,
			"Der Hinweis bleibt, solange die Glut nur für den Stoß reicht")
	held.aendere_glut(1.0)
	await warte(0.05)
	pruefe(probe._glut_fehlt_rest == 0.0 and probe._glut_text.text.contains("Stoß (Q)")
			and _zeile_der_faehigkeit(probe).text.ends_with("· bereit"), "Reicht die Glut für die Fähigkeit, endet der Hinweis")
	await _klick("rundumschlag")
	var getroffen := await warte_bis(func() -> bool: return nah.leben < nah.max_leben, werte.rundumschlag_ausholen + 0.2)
	pruefe(getroffen and is_zero_approx(held.glut), "Mit genau genug Glut fällt der Rundumschlag")

	# Fehlt die Glut in der Abklingzeit, nennt die Zeile beides statt „bereit in“.
	await warte(0.05)
	var zeile: String = _zeile_der_faehigkeit(probe).text
	pruefe(held.faehigkeiten[0].wartet > 0.0 and held.glut < werte.rundumschlag_glut
			and zeile.begins_with("1: Rundumschlag · kostet 60 Glut · zu wenig Glut · Abklingzeit ") and zeile.ends_with(" s")
			and not zeile.contains("bereit") and _zeile_der_faehigkeit(probe).modulate.a < 1.0,
			"Fehlt die Glut in der Abklingzeit, nennt die Anzeige beides (%s)" % zeile)
	held.aendere_glut(werte.rundumschlag_glut)
	await warte(0.05)
	zeile = _zeile_der_faehigkeit(probe).text
	pruefe(held.faehigkeiten[0].wartet > 0.0 and zeile.contains("· bereit in ") and not zeile.contains("zu wenig Glut"),
			"Reicht die Glut in der Abklingzeit, steht dort nur die Restzeit (%s)" % zeile)
	held.aendere_glut(-1.0)
	await warte_bis(func() -> bool: return held.faehigkeiten[0].wartet <= 0.0, werte.rundumschlag_abklingzeit + 1.0)
	await warte(0.05)
	pruefe(_zeile_der_faehigkeit(probe).text.ends_with("· kostet 60 Glut · zu wenig Glut"),
			"Nach der Abklingzeit bleibt bei fehlender Glut „zu wenig Glut“ (%s)" % _zeile_der_faehigkeit(probe).text)


## Mit Punkten in Stärke macht der Rundumschlag mehr Schaden.
func _teste_rundumschlag_mit_staerke() -> void:
	var grund := KampfWerte.new()
	var werte := _werte_mit_rundumschlag()
	werte.probe_attribute = {"staerke": 2}
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var nah := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3(2.0, 0.0, 0.0), true)
	await _klick("rundumschlag")
	await warte_bis(func() -> bool: return nah.leben < nah.max_leben, werte.rundumschlag_ausholen + 0.2)
	var schaden: float = nah.max_leben - nah.leben
	pruefe(is_equal_approx(schaden, grund.rundumschlag_schaden * (1.0 + 2.0 * SimWerte.fuer_spiel().held_punktanteil))
			and schaden > grund.rundumschlag_schaden,
			"Mit zwei Punkten in Stärke trifft der Rundumschlag stärker (Schaden %.1f statt %.1f)" % [schaden, grund.rundumschlag_schaden])


## Werte für die Glutbastion: Der Probestand wählt zwei Talente des
## Bollwerks. Die Glut wechselt nur durch die Fähigkeit. Kosten, Dauer,
## Abklingzeit, Faktor und Zeiten stehen fest, damit die Tests nicht an den
## Startwerten in kampf_werte.gd hängen.
func _werte_mit_glutbastion() -> KampfWerte:
	var werte := _werte_ohne_glut_ueber_zeit()
	werte.probe_talente = {"bollwerk": 2}
	werte.glutbastion_glut = 30.0
	werte.glutbastion_dauer = 1.0
	werte.glutbastion_abklingzeit = 1.5
	werte.glutbastion_schaden_faktor = 0.4
	werte.glutbastion_ausholen = 0.0
	werte.glutbastion_nachlauf = 0.2
	return werte


## Wie weit steht der Held nach `sekunden` von `ort` entfernt?
func _weg_nach(held: Held, ort: Vector3, sekunden: float) -> float:
	await warte(sekunden)
	return held.position.distance_to(ort)


## Prüft einen Treffer im Physikschritt, in dem die Taste Glut verbraucht.
func _teste_glutbastion_sofort() -> void:
	var werte := _werte_mit_glutbastion()
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var glut_vorher: float = held.glut
	Input.action_press("glutbastion")
	var ausgeloest := await warte_bis(func() -> bool: return held.glut < glut_vorher, 0.5)
	Input.action_release("glutbastion")
	pruefe(ausgeloest and held.hat_glutbastion(), "Glutbastion schützt, sobald die Taste Glut verbraucht")
	var leben: float = held.leben
	var getroffen := held.nimm_schaden(20.0, held.position + Vector3.RIGHT, 10.0)
	pruefe(getroffen and is_equal_approx(leben - held.leben, 20.0 * werte.glutbastion_schaden_faktor)
			and held._rueckstoss == Vector3.ZERO, "Ein Treffer beim Auslösen macht verringerten Schaden ohne Rückstoß")


## Happy Path: Mit Bollwerk 2 löst die Taste die Glutbastion aus. Sie kostet
## Glut und verringert den Schaden eines Brechers ohne Rückstoß.
func _teste_glutbastion() -> void:
	var werte := _werte_mit_glutbastion()
	werte.glutbastion_dauer = werte.brecher_ankuendigung + 1.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	pruefe(werte.glutbastion_frei and held.faehigkeiten.size() == 1 and held.faehigkeiten[0].name == "Glutbastion"
			and held.ist_bereit(held.faehigkeiten[0]) and not held.hat_glutbastion() and not held._glutbastion_huelle.visible,
			"Das zweite Talent des Bollwerks schaltet die Glutbastion frei")
	pruefe(probe._faehigkeit_texte.size() == 1 and _zeile_der_faehigkeit(probe).text == "2: Glutbastion · kostet 30 Glut · bereit"
			and _zeile_der_faehigkeit(probe).modulate == Color.WHITE,
			"Die Anzeige zeigt die Fähigkeit mit Taste, Kosten und Bereitschaft (%s)" % _zeile_der_faehigkeit(probe).text)

	var leben: float = held.leben
	var ort: Vector3 = held.position
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	var kuendigt_an := await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	await _klick("glutbastion")
	pruefe(kuendigt_an and held.zustand == Held.Zustand.FAEHIGKEIT and held.rolle() == "glutbastion" and held.hat_glutbastion()
			and is_equal_approx(held.glut, werte.glut_max - werte.glutbastion_glut) and _balken_zeigt_glut(probe),
			"Die Taste löst die Glutbastion aus, sie kostet %d Glut (Glut %.1f)" % [roundi(werte.glutbastion_glut), held.glut])
	await warte(0.05)
	pruefe(held._glutbastion_huelle.visible and _zeile_der_faehigkeit(probe).text.contains("bereit in ")
			and _zeile_der_faehigkeit(probe).modulate.a < 1.0,
			"Solange sie wirkt, umgibt den Helden die Hülle, und die Anzeige nennt die Abklingzeit (%s)" % _zeile_der_faehigkeit(probe).text)
	var getroffen := await warte_bis(func() -> bool: return held.leben < leben, werte.brecher_ankuendigung + 0.5)
	var schaden: float = leben - held.leben
	pruefe(getroffen and held.hat_glutbastion() and is_equal_approx(schaden, werte.brecher_schaden * werte.glutbastion_schaden_faktor)
			and schaden < werte.brecher_schaden and schaden > 0.0,
			"Der Bodenschlag des Brechers macht nur den verringerten Schaden (%.1f statt %.1f)" % [schaden, werte.brecher_schaden])
	var weg: float = await _weg_nach(held, ort, 0.3)
	pruefe(werte.brecher_rueckstoss > 0.0 and weg < 0.01 and held._rueckstoss == Vector3.ZERO,
			"Der Bodenschlag wirft den Helden nicht zurück (Weg %.2f m)" % weg)


## Regression: In der Abklingzeit bewirkt die Taste nichts. Nach ihrer Dauer
## endet die Glutbastion, und der Bodenschlag eines Brechers macht wieder vollen
## Schaden mit Rückstoß. Nach der Abklingzeit löst sie erneut aus.
func _teste_glutbastion_ende() -> void:
	var werte := _werte_mit_glutbastion()
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	Input.action_press("glutbastion")
	var begann := await warte_bis(held.hat_glutbastion, 0.5)
	Input.action_release("glutbastion")
	var ablauf: int = Engine.get_physics_frames() + roundi(werte.glutbastion_dauer * Engine.physics_ticks_per_second)
	var frei := await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI,
			werte.glutbastion_ausholen + werte.glutbastion_nachlauf + 0.5)
	var glut_vorher: float = held.glut
	var rest_vorher: float = held._glutbastion_rest
	var wartet_vorher: float = held.faehigkeiten[0].wartet
	await _klick("glutbastion")
	pruefe(frei and wartet_vorher > 0.0 and held.zustand == Held.Zustand.FREI and held.glut == glut_vorher
			and held.hat_glutbastion() and held._glutbastion_rest < rest_vorher and held.faehigkeiten[0].wartet < wartet_vorher
			and probe._glut_fehlt_rest == 0.0,
			"In der Abklingzeit passiert nichts: Glut und Zustand bleiben, Wirkung und Abklingzeit beginnen nicht neu")

	var kurz_vor_ablauf := await warte_bis(func() -> bool: return Engine.get_physics_frames() >= ablauf - 3,
			werte.glutbastion_dauer)
	pruefe(begann and kurz_vor_ablauf and held.hat_glutbastion(), "Drei Physikschritte vor Ablauf wirkt die Glutbastion noch")
	for bild: int in 6:
		await physics_frame
	pruefe(not held.hat_glutbastion() and not held._glutbastion_huelle.visible,
			"Drei Physikschritte nach Ablauf sind Schutz und Hülle aus")
	var leben: float = held.leben
	var ort: Vector3 = held.position
	probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	var getroffen := await warte_bis(func() -> bool: return held.leben < leben, 1.5 + werte.brecher_ankuendigung + 0.5)
	var schaden: float = leben - held.leben
	var weg: float = await _weg_nach(held, ort, 0.3)
	pruefe(getroffen and is_equal_approx(schaden, werte.brecher_schaden) and weg > 0.5,
			"Nach ihrem Ende macht der Bodenschlag vollen Schaden und wirft den Helden zurück (Schaden %.1f, Weg %.2f m)" % [schaden, weg])

	var bereit := await warte_bis(func() -> bool: return held.ist_bereit(held.faehigkeiten[0]) and held.zustand == Held.Zustand.FREI,
			werte.glutbastion_abklingzeit + 1.0)
	await _klick("glutbastion")
	pruefe(bereit and held.hat_glutbastion() and is_equal_approx(held.glut, werte.glut_max - 2.0 * werte.glutbastion_glut),
			"Nach der Abklingzeit löst die Glutbastion erneut aus und kostet wieder Glut")


## Fehlerfälle: Ohne das Talent und ohne genug Glut passiert nichts, Glut und
## Zustand des Helden bleiben, und ein Treffer macht vollen Schaden mit Rückstoß.
func _teste_glutbastion_ohne_wirkung() -> void:
	# Ohne das Talent, auch mit dem ersten Talent des Bollwerks.
	for talente: int in [0, 1]:
		var ohne := _werte_mit_glutbastion()
		ohne.probe_talente = {"bollwerk": talente}
		var probe := await _neue_probe(false, ohne)
		var held := probe.held
		await _klick("glutbastion")
		await warte(0.05)
		pruefe(not ohne.glutbastion_frei and held.faehigkeiten.is_empty() and probe._faehigkeit_texte.is_empty()
				and held.zustand == Held.Zustand.FREI and held.rolle() != "glutbastion" and held.glut == ohne.glut_max
				and not held.hat_glutbastion() and not held._glutbastion_huelle.visible and probe._glut_fehlt_rest == 0.0,
				"Bollwerk %d: Die Taste bewirkt nichts, und die Anzeige zeigt keine Fähigkeit" % talente)
		var leben: float = held.leben
		var ort: Vector3 = held.position
		var zaehlt: bool = held.nimm_schaden(20.0, held.position + Vector3.RIGHT, 10.0)
		var weg: float = await _weg_nach(held, ort, 0.3)
		pruefe(zaehlt and is_equal_approx(leben - held.leben, 20.0) and weg > 0.3,
				"Bollwerk %d: Ein Treffer macht vollen Schaden mit Rückstoß (Weg %.2f m)" % [talente, weg])

	# Ohne genug Glut. Die Kosten liegen über denen des Stoßes.
	var werte := _werte_mit_glutbastion()
	werte.glutbastion_glut = 60.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	held.aendere_glut(werte.glutbastion_glut - 2.0 - held.glut)
	var glut_vorher: float = held.glut
	await _klick("glutbastion")
	await warte(0.05)
	pruefe(held.zustand == Held.Zustand.FREI and held.glut == glut_vorher and not held.hat_glutbastion()
			and not held._glutbastion_huelle.visible and is_zero_approx(held.faehigkeiten[0].wartet),
			"Ohne genug Glut passiert nichts, Glut und Zustand des Helden bleiben, und es beginnt keine Abklingzeit")
	pruefe(probe._glut_fehlt_rest > 0.0 and probe._glut_text.text == "Zu wenig Glut"
			and _zeile_der_faehigkeit(probe).text == "2: Glutbastion · kostet 60 Glut · zu wenig Glut",
			"Die Anzeige meldet die fehlende Glut (%s)" % _zeile_der_faehigkeit(probe).text)
	var leben: float = held.leben
	var ort: Vector3 = held.position
	held.nimm_schaden(20.0, held.position + Vector3.RIGHT, 10.0)
	var weg: float = await _weg_nach(held, ort, 0.3)
	pruefe(is_equal_approx(leben - held.leben, 20.0) and weg > 0.3, "Ohne genug Glut macht ein Treffer vollen Schaden mit Rückstoß")
	held.aendere_glut(2.0)
	await _bis_frei(held)
	await _klick("glutbastion")
	pruefe(held.hat_glutbastion() and is_zero_approx(held.glut), "Mit genau genug Glut löst die Glutbastion aus")


## Regression: Neben der Glutbastion verhalten sich Rundumschlag und
## Ausweichen wie zuvor. Der Tod beendet die Glutbastion.
func _teste_glutbastion_neben_rundumschlag() -> void:
	var werte := _werte_mit_glutbastion()
	werte.probe_talente = {"klinge": 5, "bollwerk": 5}
	werte.glutbastion_dauer = 10.0
	werte.rundumschlag_glut = 30.0
	werte.max_gleichzeitige_angriffe = 0
	werte.brecher_tempo = 0.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var nah := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3(2.0, 0.0, 0.0), true)
	await warte(0.05)
	pruefe(held.faehigkeiten.size() == 2 and probe._faehigkeit_texte.size() == 2
			and probe._faehigkeit_texte[0].text == "1: Rundumschlag · kostet 30 Glut · bereit"
			and probe._faehigkeit_texte[1].text == "2: Glutbastion · kostet 30 Glut · bereit",
			"Mit beiden Talenten zeigt die Anzeige beide Fähigkeiten mit ihrer Taste (%s | %s)" % [
			probe._faehigkeit_texte[0].text, probe._faehigkeit_texte[1].text])
	await _klick("glutbastion")
	pruefe(held.rolle() == "glutbastion" and held.hat_glutbastion() and nah.leben == nah.max_leben
			and is_zero_approx(held.faehigkeiten[0].wartet) and held.faehigkeiten[1].wartet > 0.0,
			"Die Taste der Glutbastion löst nur sie aus, der Rundumschlag bleibt bereit")
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	await _klick("rundumschlag")
	var getroffen := await warte_bis(func() -> bool: return nah.leben < nah.max_leben, werte.rundumschlag_ausholen + 0.2)
	pruefe(getroffen and is_equal_approx(nah.max_leben - nah.leben, werte.rundumschlag_schaden)
			and is_equal_approx(held.glut, werte.glut_max - werte.glutbastion_glut - werte.rundumschlag_glut),
			"Mit der Glutbastion trifft der Rundumschlag wie zuvor und kostet seine Glut")
	await _bis_frei(held)
	var leben: float = held.leben
	await _klick("ausweichen")
	var zaehlt: bool = held.nimm_schaden(20.0, held.position + Vector3.RIGHT, 10.0)
	pruefe(not zaehlt and held.leben == leben and held.hat_glutbastion(), "Beim Ausweichen bleibt der Held wie zuvor unverwundbar")
	await _bis_frei(held)
	var wirkte: bool = held.hat_glutbastion()
	held.nimm_schaden(10000.0, held.position + Vector3.RIGHT, 0.0)
	await warte(0.05)
	pruefe(wirkte and held.zustand == Held.Zustand.TOT and not held.hat_glutbastion() and not held._glutbastion_huelle.visible,
			"Der Tod beendet die Glutbastion")


## Werte für die Feuerlanze: Der Probestand wählt zwei Talente der
## Höllenmacht. Die Glut wechselt nur durch die Fähigkeit, die Brecher stehen
## still und greifen nicht an, und der Raum hat keine Säulen. Kosten, Zeiten und
## Flug stehen fest, damit die Tests nicht an den Startwerten in kampf_werte.gd
## hängen.
func _werte_mit_feuerlanze() -> KampfWerte:
	var werte := _werte_ohne_glut_ueber_zeit()
	werte.probe_talente = {"hoellenmacht": 2}
	werte.feuerlanze_glut = 25.0
	werte.feuerlanze_abklingzeit = 2.0
	werte.feuerlanze_ausholen = 0.2
	werte.feuerlanze_nachlauf = 0.2
	werte.feuerlanze_tempo = 30.0
	werte.feuerlanze_reichweite = 18.0
	werte.feuerlanze_radius = 0.3
	werte.max_gleichzeitige_angriffe = 0
	werte.brecher_tempo = 0.0
	werte.saeulen = []
	return werte


## Die Geschosse der Feuerlanze, die gerade im Raum fliegen.
func _geschosse(probe: KampfProbe) -> Array[Feuerlanze]:
	var liste: Array[Feuerlanze] = []
	for kind: Node in probe.get_children():
		if kind is Feuerlanze and not kind.is_queued_for_deletion():
			liste.append(kind as Feuerlanze)
	return liste


## Löst die Feuerlanze aus und liefert ihr Geschoss, sobald es fliegt. Sonst null.
func _schiesse(probe: KampfProbe) -> Feuerlanze:
	await _klick("feuerlanze")
	var fliegt := await warte_bis(func() -> bool: return _geschosse(probe).size() == 1, probe.werte.feuerlanze_ausholen + 0.3)
	return _geschosse(probe)[0] if fliegt else null


## Verfolgt ein Geschoss bis zu seinem Ende, höchstens `sekunden`. Liefert, wie
## weit es im Bild vor seinem Ende geflogen war.
func _flugweite(geschoss: Feuerlanze, sekunden: float) -> float:
	var weite: float = 0.0
	for i in ceili(sekunden * 60.0):
		if not is_instance_valid(geschoss) or geschoss.is_queued_for_deletion():
			break
		weite = geschoss.geflogen
		await physics_frame
	return weite


## Wie weit ist die Wand des Raums vom Helden in seiner Blickrichtung entfernt?
func _bis_zur_wand(held: Held) -> float:
	var weite: float = INF
	if absf(held.blick.x) > 0.001:
		weite = minf(weite, (signf(held.blick.x) * held.werte.arena_breite * 0.5 - held.position.x) / held.blick.x)
	if absf(held.blick.z) > 0.001:
		weite = minf(weite, (signf(held.blick.z) * held.werte.arena_tiefe * 0.5 - held.position.z) / held.blick.z)
	return weite


## Happy Path: Mit dem zweiten Talent der Höllenmacht fliegt nach dem Ausholen
## ein Geschoss in Blickrichtung und trifft zwei Gegner hintereinander je
## einmal. Gegner neben der Linie und im Rücken des Helden bleiben unversehrt.
## Die Feuerlanze kostet Glut und sperrt sich für die Abklingzeit.
func _teste_feuerlanze() -> void:
	var werte := _werte_mit_feuerlanze()
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var blick: Vector3 = held.blick
	var vorn := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + blick * 3.0, true)
	var dahinter := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + blick * 6.0, true)
	# Knapp neben der Bahn: weiter weg, als Geschoss und Brecher zusammen breit sind.
	var abseits: float = werte.feuerlanze_radius + werte.brecher_radius + 0.4
	var daneben := probe.gegner_erzeugen(Gegner.Art.BRECHER,
			held.position + blick * 4.5 + Vector3(-blick.z, 0.0, blick.x) * abseits, true)
	var im_ruecken := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position - blick * 2.5, true)
	pruefe(werte.feuerlanze_frei and held.faehigkeiten.size() == 1 and held.faehigkeiten[0].name == "Feuerlanze"
			and held.ist_bereit(held.faehigkeiten[0]), "Das zweite Talent der Höllenmacht schaltet die Feuerlanze frei")
	pruefe(probe._faehigkeit_texte.size() == 1 and _zeile_der_faehigkeit(probe).text == "3: Feuerlanze · kostet 25 Glut · bereit"
			and _zeile_der_faehigkeit(probe).modulate == Color.WHITE,
			"Die Anzeige zeigt die Feuerlanze mit Taste, Kosten und Bereitschaft (%s)" % _zeile_der_faehigkeit(probe).text)

	await _klick("feuerlanze")
	pruefe(held.zustand == Held.Zustand.FAEHIGKEIT and held.rolle() == "feuerlanze"
			and is_equal_approx(held.glut, werte.glut_max - werte.feuerlanze_glut),
			"Die Taste löst die Feuerlanze aus, sie kostet sofort %d Glut (Glut %.1f)" % [roundi(werte.feuerlanze_glut), held.glut])
	pruefe(_geschosse(probe).is_empty() and vorn.leben == vorn.max_leben, "Vor dem Ende des Ausholens fliegt noch kein Geschoss")
	var fliegt := await warte_bis(func() -> bool: return _geschosse(probe).size() == 1, werte.feuerlanze_ausholen + 0.2)
	pruefe(fliegt and _geschosse(probe)[0].richtung.is_equal_approx(blick), "Nach dem Ausholen fliegt ein Geschoss in Blickrichtung")
	var beide := await warte_bis(func() -> bool: return dahinter.leben < dahinter.max_leben, 0.6)
	var weg := await warte_bis(func() -> bool: return _geschosse(probe).is_empty(), werte.feuerlanze_reichweite / werte.feuerlanze_tempo + 0.5)
	pruefe(beide and weg and werte.feuerlanze_schaden > 0.0 and is_equal_approx(vorn.max_leben - vorn.leben, werte.feuerlanze_schaden)
			and is_equal_approx(dahinter.max_leben - dahinter.leben, werte.feuerlanze_schaden),
			"Das Geschoss trifft zwei Gegner hintereinander je einmal nach seinen Werten (Schaden %.1f und %.1f)" % [
			vorn.max_leben - vorn.leben, dahinter.max_leben - dahinter.leben])
	pruefe(daneben.leben == daneben.max_leben and im_ruecken.leben == im_ruecken.max_leben,
			"Gegner neben der Linie und im Rücken des Helden bleiben unversehrt (%.2f m neben der Linie)" % abseits)
	pruefe(is_equal_approx(held.glut, werte.glut_max - werte.feuerlanze_glut) and _balken_zeigt_glut(probe),
			"Die Glut sinkt um die Kosten, Treffer füllen sie nicht")
	pruefe(_zeile_der_faehigkeit(probe).text.contains("bereit in ") and _zeile_der_faehigkeit(probe).modulate.a < 1.0,
			"In der Abklingzeit nennt die Anzeige die Restzeit und ist blass (%s)" % _zeile_der_faehigkeit(probe).text)

	# Abklingzeit: Die Taste bewirkt nichts.
	var frei := await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 0.5)
	var leben_vorher: float = vorn.leben
	var glut_vorher: float = held.glut
	await _klick("feuerlanze")
	await warte(werte.feuerlanze_ausholen + 0.2)
	pruefe(frei and held.faehigkeiten[0].wartet > 0.0 and held.zustand == Held.Zustand.FREI and _geschosse(probe).is_empty()
			and vorn.leben == leben_vorher and held.glut == glut_vorher and probe._glut_fehlt_rest == 0.0,
			"In der Abklingzeit passiert nichts, Glut und Zustand des Helden bleiben")
	await warte_bis(func() -> bool: return held.faehigkeiten[0].wartet <= 0.0, werte.feuerlanze_abklingzeit + 1.0)
	await _klick("feuerlanze")
	var wieder := await warte_bis(func() -> bool: return vorn.leben < leben_vorher, werte.feuerlanze_ausholen + 0.5)
	pruefe(wieder and is_equal_approx(held.glut, werte.glut_max - 2.0 * werte.feuerlanze_glut),
			"Nach der Abklingzeit fliegt die zweite Feuerlanze und kostet wieder Glut")


## Fehlerfall: Eine Säule hält das Geschoss auf. Der Gegner davor wird
## getroffen, der dahinter bleibt unversehrt. Ohne die Säule trifft es auch ihn.
## Die Wand des Raums hält es ebenso auf: Ein Gegner hinter ihr bleibt
## unversehrt. Steht er in einem größeren Raum vor der Wand, trifft es ihn.
func _teste_feuerlanze_hindernis() -> void:
	var werte := _werte_mit_feuerlanze()
	werte.feuerlanze_abklingzeit = 0.5
	werte.brecher_leben = 1000.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var blick: Vector3 = held.blick
	var saeule: Vector3 = held.position + blick * 5.0
	werte.saeulen = [Vector2(saeule.x, saeule.z)]
	probe.baue_raum_neu()
	await warte(0.05)
	var davor := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + blick * 2.5, true)
	var dahinter := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + blick * 8.0, true)
	var geschoss: Feuerlanze = await _schiesse(probe)
	# Nach seinem Ende ist das Geschoss freigegeben und gleicht null.
	var flog: bool = geschoss != null
	var weite: float = await _flugweite(geschoss, 2.0)
	pruefe(flog and is_equal_approx(davor.max_leben - davor.leben, werte.feuerlanze_schaden),
			"Vor der Säule trifft das Geschoss (Schaden %.1f)" % (davor.max_leben - davor.leben))
	pruefe(dahinter.leben == dahinter.max_leben and _geschosse(probe).is_empty() and weite > 2.5 and weite < 5.0,
			"Die Säule hält das Geschoss auf, der Gegner dahinter bleibt unversehrt (Flug bis %.2f m, Säule bei 5 m)" % weite)

	werte.saeulen = []
	probe.baue_raum_neu()
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI and held.ist_bereit(held.faehigkeiten[0]), 2.0)
	geschoss = await _schiesse(probe)
	flog = geschoss != null
	await _flugweite(geschoss, 2.0)
	pruefe(flog and is_equal_approx(dahinter.max_leben - dahinter.leben, werte.feuerlanze_schaden)
			and is_equal_approx(davor.max_leben - davor.leben, 2.0 * werte.feuerlanze_schaden),
			"Gegenprobe ohne die Säule: Dasselbe Geschoss trifft beide Gegner (Schaden %.1f und %.1f)" % [
			davor.max_leben - davor.leben, dahinter.max_leben - dahinter.leben])

	# Die Wand. Die Reichweite reicht weit über den Raum hinaus.
	werte.feuerlanze_reichweite = 60.0
	var bis_wand: float = _bis_zur_wand(held)
	var draussen := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + blick * (bis_wand + 2.5), true)
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI and held.ist_bereit(held.faehigkeiten[0]), 2.0)
	geschoss = await _schiesse(probe)
	flog = geschoss != null
	weite = await _flugweite(geschoss, 3.0)
	pruefe(flog and draussen.leben == draussen.max_leben and _geschosse(probe).is_empty()
			and weite <= bis_wand + 0.01 and weite > bis_wand - 0.6,
			"Die Wand hält das Geschoss auf, ein Gegner hinter ihr bleibt unversehrt (Flug bis %.2f m, Wand bei %.2f m, Schaden %.1f)" % [
			weite, bis_wand, draussen.max_leben - draussen.leben])
	werte.arena_breite += 12.0
	werte.arena_tiefe += 12.0
	probe.baue_raum_neu()
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI and held.ist_bereit(held.faehigkeiten[0]), 2.0)
	geschoss = await _schiesse(probe)
	flog = geschoss != null
	await _flugweite(geschoss, 3.0)
	pruefe(flog and _bis_zur_wand(held) > bis_wand + 4.0
			and is_equal_approx(draussen.max_leben - draussen.leben, werte.feuerlanze_schaden),
			"Gegenprobe im größeren Raum: Vor der Wand trifft das Geschoss denselben Gegner (Schaden %.1f)" % (
			draussen.max_leben - draussen.leben))


## Die Flugbahn schneidet eine Säulenecke auf 0,1 m. Der Gegner hinter der
## Ecke steht schon vor dem Einschlag im Trefferradius eines Flugschritts.
func _teste_feuerlanze_saeulenecke() -> void:
	var werte := _werte_mit_feuerlanze()
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var blick: Vector3 = Vector3(1.0, 0.0, -1.0).normalized()
	var eintritt: Vector3 = held.position + blick * 3.35
	var austritt: Vector3 = eintritt + blick * 0.1
	var halb: float = werte.saeulen_groesse * 0.5
	werte.saeulen = [Vector2(eintritt.x + halb, austritt.z + halb)]
	probe.baue_raum_neu()
	await warte(0.05)
	var dahinter := probe.gegner_erzeugen(Gegner.Art.BRECHER, austritt + blick * 0.1, true)
	# Seitlich der Bahn, mit Mittelpunkt knapp vor dem Einschlag.
	var davor := probe.gegner_erzeugen(Gegner.Art.BRECHER, eintritt - blick * 0.1 + Vector3(-blick.z, 0.0, blick.x) * 0.95, true)
	dahinter.set_physics_process(false)
	davor.set_physics_process(false)
	var geschoss: Feuerlanze = probe.starte_feuerlanze(held.position, blick)
	var flugende: Array[Vector3] = []
	geschoss.tree_exiting.connect(func() -> void: flugende.append(geschoss.position))
	var beendet: bool = await warte_bis(func() -> bool: return not flugende.is_empty(), 1.0)
	var einschlag := Vector3(eintritt.x, Feuerlanze.HOEHE, eintritt.z)
	pruefe(beendet and flugende[0].is_equal_approx(einschlag), "Die Feuerlanze endet am Eintritt in die Säulenecke")
	pruefe(beendet and dahinter.leben == dahinter.max_leben,
			"Hinter der auf 0,1 m geschnittenen Säulenecke bleibt der Gegner unversehrt (Schaden %.1f)" % (dahinter.max_leben - dahinter.leben))
	pruefe(beendet and is_equal_approx(davor.max_leben - davor.leben, werte.feuerlanze_schaden),
			"Dasselbe Geschoss trifft den seitlichen Gegner vor dem Einschlag (Schaden %.1f)" % (davor.max_leben - davor.leben))


## Fehlerfälle: Ohne das Talent und ohne genug Glut passiert nichts, Glut und
## Zustand des Helden bleiben. Fehlt die Glut, meldet die Anzeige das.
func _teste_feuerlanze_ohne_wirkung() -> void:
	# Ohne das Talent, auch mit dem ersten Talent der Höllenmacht.
	for talente: int in [0, 1]:
		var ohne := _werte_mit_feuerlanze()
		ohne.probe_talente = {"hoellenmacht": talente}
		var probe := await _neue_probe(false, ohne)
		var held := probe.held
		var vorn := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 3.0, true)
		await _klick("feuerlanze")
		await warte(ohne.feuerlanze_ausholen + 0.3)
		pruefe(not ohne.feuerlanze_frei and held.faehigkeiten.is_empty() and probe._faehigkeit_texte.is_empty()
				and held.zustand == Held.Zustand.FREI and held.rolle() != "feuerlanze" and held.glut == ohne.glut_max
				and vorn.leben == vorn.max_leben and _geschosse(probe).is_empty() and probe._glut_fehlt_rest == 0.0,
				"Höllenmacht %d: Die Taste bewirkt nichts, und die Anzeige zeigt keine Fähigkeit" % talente)

	# Ohne genug Glut.
	var werte := _werte_mit_feuerlanze()
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var vorn := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 3.0, true)
	held.aendere_glut(werte.feuerlanze_glut - 1.0 - held.glut)
	var glut_vorher: float = held.glut
	await _klick("feuerlanze")
	await warte(werte.feuerlanze_ausholen + 0.3)
	pruefe(held.zustand == Held.Zustand.FREI and held.glut == glut_vorher and vorn.leben == vorn.max_leben
			and _geschosse(probe).is_empty() and is_zero_approx(held.faehigkeiten[0].wartet),
			"Ohne genug Glut passiert nichts, Glut und Zustand des Helden bleiben, und es beginnt keine Abklingzeit")
	pruefe(probe._glut_fehlt_rest > 0.0 and probe._glut_text.text == "Zu wenig Glut"
			and _zeile_der_faehigkeit(probe).text.ends_with("· zu wenig Glut") and _zeile_der_faehigkeit(probe).modulate.a < 1.0,
			"Die Anzeige meldet die fehlende Glut (%s)" % _zeile_der_faehigkeit(probe).text)
	held.aendere_glut(1.0)
	await warte(0.05)
	await _klick("feuerlanze")
	var getroffen := await warte_bis(func() -> bool: return vorn.leben < vorn.max_leben, werte.feuerlanze_ausholen + 0.5)
	pruefe(getroffen and is_zero_approx(held.glut), "Mit genau genug Glut fliegt die Feuerlanze")


## Mit Punkten in Macht macht die Feuerlanze mehr Schaden.
func _teste_feuerlanze_mit_macht() -> void:
	var grund := KampfWerte.new()
	var werte := _werte_mit_feuerlanze()
	werte.probe_attribute = {"macht": 2}
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var vorn := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 3.0, true)
	await _klick("feuerlanze")
	await warte_bis(func() -> bool: return vorn.leben < vorn.max_leben, werte.feuerlanze_ausholen + 0.5)
	var schaden: float = vorn.max_leben - vorn.leben
	pruefe(is_equal_approx(schaden, grund.feuerlanze_schaden * (1.0 + 2.0 * SimWerte.fuer_spiel().held_punktanteil))
			and schaden > grund.feuerlanze_schaden,
			"Mit zwei Punkten in Macht trifft die Feuerlanze stärker (Schaden %.1f statt %.1f)" % [schaden, grund.feuerlanze_schaden])


## Regression: Ein Geschoss, das beim Raumwechsel noch fliegt, verschwindet mit
## dem Raum und trifft danach keinen Gegner mehr.
func _teste_feuerlanze_raumwechsel() -> void:
	var werte := _werte_mit_feuerlanze()
	werte.feuerlanze_tempo = 2.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var geschoss: Feuerlanze = await _schiesse(probe)
	await warte(0.2)
	pruefe(geschoss != null and is_instance_valid(geschoss) and geschoss.geflogen > 0.0
			and geschoss.geflogen < werte.feuerlanze_reichweite and _geschosse(probe).size() == 1,
			"Ein langsames Geschoss fliegt beim Raumwechsel noch")
	probe.baue_raum_neu()
	pruefe(_geschosse(probe).is_empty(), "Mit dem Raum verschwindet das Geschoss")
	# In seiner Bahn, mit diesem Tempo nach einer Sekunde erreicht.
	var vorn := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 3.0, true)
	await warte(3.0)
	pruefe(vorn.leben == vorn.max_leben and _geschosse(probe).is_empty() and not is_instance_valid(geschoss),
			"Nach dem Raumwechsel fliegt kein Geschoss weiter, ein Gegner in seiner Bahn bleibt unversehrt")
	await warte_bis(func() -> bool: return held.ist_bereit(held.faehigkeiten[0]), 2.0)
	await _klick("feuerlanze")
	var getroffen := await warte_bis(func() -> bool: return vorn.leben < vorn.max_leben, werte.feuerlanze_ausholen + 2.0)
	pruefe(getroffen and is_equal_approx(vorn.max_leben - vorn.leben, werte.feuerlanze_schaden),
			"Im neuen Raum trifft die nächste Feuerlanze wie zuvor")


## Regression: Neben der Feuerlanze verhalten sich Rundumschlag, Glutbastion,
## Stoß, Schlagfolge, schwerer Schlag und Ausweichen wie zuvor.
func _teste_feuerlanze_neben_anderen() -> void:
	var werte := _werte_mit_feuerlanze()
	werte.probe_talente = {"klinge": 5, "bollwerk": 5, "hoellenmacht": 5}
	werte.rundumschlag_glut = 30.0
	werte.glutbastion_glut = 30.0
	werte.brecher_leben = 1000.0
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var vorn: Vector3 = held.position + held.blick * 2.0
	var nah := probe.gegner_erzeugen(Gegner.Art.BRECHER, vorn, true)
	await warte(0.05)
	pruefe(held.faehigkeiten.size() == 3 and probe._faehigkeit_texte.size() == 3
			and probe._faehigkeit_texte[0].text == "1: Rundumschlag · kostet 30 Glut · bereit"
			and probe._faehigkeit_texte[1].text == "2: Glutbastion · kostet 30 Glut · bereit"
			and probe._faehigkeit_texte[2].text == "3: Feuerlanze · kostet 25 Glut · bereit",
			"Mit allen drei Talenten zeigt die Anzeige drei Fähigkeiten mit ihrer Taste (%s)" % probe._faehigkeit_texte[2].text)
	await _klick("feuerlanze")
	var getroffen := await warte_bis(func() -> bool: return nah.leben < nah.max_leben, werte.feuerlanze_ausholen + 0.5)
	pruefe(getroffen and is_equal_approx(nah.max_leben - nah.leben, werte.feuerlanze_schaden) and not held.hat_glutbastion()
			and is_zero_approx(held.faehigkeiten[0].wartet) and is_zero_approx(held.faehigkeiten[1].wartet)
			and held.faehigkeiten[2].wartet > 0.0 and is_equal_approx(held.glut, werte.glut_max - werte.feuerlanze_glut),
			"Die Taste der Feuerlanze löst nur sie aus, Rundumschlag und Glutbastion bleiben bereit")

	await _bis_frei(held)
	nah.position = vorn
	var leben: float = nah.leben
	await _klick("rundumschlag")
	getroffen = await warte_bis(func() -> bool: return nah.leben < leben, werte.rundumschlag_ausholen + 0.2)
	pruefe(getroffen and is_equal_approx(leben - nah.leben, werte.rundumschlag_schaden)
			and is_equal_approx(held.glut, werte.glut_max - werte.feuerlanze_glut - werte.rundumschlag_glut),
			"Mit der Feuerlanze trifft der Rundumschlag wie zuvor und kostet seine Glut")
	await _bis_frei(held)
	nah.position = vorn
	leben = nah.leben
	var glut: float = held.glut
	await _klick("stoss")
	pruefe(held.zustand == Held.Zustand.STOSS and is_equal_approx(leben - nah.leben, werte.stoss_schaden)
			and is_equal_approx(held.glut, glut - werte.stoss_glut), "Der Stoß trifft wie zuvor und kostet seine Glut")
	await _bis_frei(held)
	nah.position = vorn
	leben = nah.leben
	await _klick("angriff_leicht")
	getroffen = await warte_bis(func() -> bool: return nah.leben < leben, 0.4)
	pruefe(getroffen and is_equal_approx(leben - nah.leben, werte.schlag_schaden[0]), "Der erste Schlag der Folge trifft wie zuvor")
	await _bis_frei(held)
	nah.position = vorn
	leben = nah.leben
	Input.action_press("angriff_schwer")
	await warte(0.1)
	Input.action_release("angriff_schwer")
	getroffen = await warte_bis(func() -> bool: return nah.leben < leben, 0.6)
	pruefe(getroffen and leben - nah.leben >= werte.schwer_schaden_min - 0.001 and leben - nah.leben <= werte.schwer_schaden_max + 0.001,
			"Der schwere Schlag trifft wie zuvor (Schaden %.1f)" % (leben - nah.leben))
	await _bis_frei(held)
	var leben_held: float = held.leben
	await _klick("ausweichen")
	var zaehlt: bool = held.nimm_schaden(20.0, held.position + Vector3.RIGHT, 10.0)
	pruefe(not zaehlt and held.leben == leben_held, "Beim Ausweichen bleibt der Held wie zuvor unverwundbar")


## Die Kampfwerte, die HeldWerte aus dem Stand des Helden bildet.
func _heldenwerte(werte: KampfWerte) -> Array:
	return [werte.held_leben, werte.schlag_schaden.duplicate(), werte.schwer_schaden_min, werte.schwer_schaden_max,
			werte.glut_max, werte.stoss_schaden, werte.rundumschlag_schaden, werte.feuerlanze_schaden]


## HeldWerte: Jedes Attribut hebt seine Kampfwerte um die Zahlen aus den Werten.
## Jedes hat andere Punkte, damit eine vertauschte Zuordnung auffällt. Ein Stand,
## der nicht gilt, liefert eine Meldung und lässt die Werte, wie sie sind.
func _teste_heldenwerte() -> void:
	var grund := KampfWerte.new()
	var werte := KampfWerte.new()
	var stand: Dictionary[String, int] = {"staerke": 1, "zaehigkeit": 2, "macht": 3}
	var ohne_talente: Dictionary[String, int] = {}
	var meldung: String = HeldWerte.wende_an(werte, stand, ohne_talente)
	var schlaege: float = 1.0 + SimWerte.fuer_spiel().held_punktanteil
	var staerke: bool = werte.schlag_schaden.size() == grund.schlag_schaden.size() and schlaege > 1.0
	for nr in grund.schlag_schaden.size():
		staerke = staerke and is_equal_approx(werte.schlag_schaden[nr], grund.schlag_schaden[nr] * schlaege)
	pruefe(meldung.is_empty() and staerke and is_equal_approx(werte.schwer_schaden_min, grund.schwer_schaden_min * schlaege)
			and is_equal_approx(werte.schwer_schaden_max, grund.schwer_schaden_max * schlaege)
			and is_equal_approx(werte.rundumschlag_schaden, grund.rundumschlag_schaden * schlaege),
			"Stärke hebt jeden Treffer der Schlagfolge, den schweren Schlag und den Rundumschlag (1 Punkt: %s)" % [werte.schlag_schaden])
	pruefe(SimWerte.fuer_spiel().held_punktanteil == 0.02
			and is_equal_approx(werte.held_leben, grund.held_leben * 1.04),
			"Zähigkeit hebt das Leben (2 Punkte: %.0f)" % werte.held_leben)
	pruefe(grund.macht_glut_je_punkt > 0.0 and SimWerte.fuer_spiel().held_punktanteil > 0.0
			and is_equal_approx(werte.glut_max, grund.glut_max + 3.0 * grund.macht_glut_je_punkt)
			and is_equal_approx(werte.stoss_schaden, grund.stoss_schaden * (1.0 + 3.0 * SimWerte.fuer_spiel().held_punktanteil))
			and is_equal_approx(werte.feuerlanze_schaden, grund.feuerlanze_schaden * (1.0 + 3.0 * SimWerte.fuer_spiel().held_punktanteil)),
			"Macht hebt die Glut und den Schaden von Stoß und Feuerlanze (3 Punkte: Glut %.0f, Stoß %.1f, Feuerlanze %.1f)" % [
			werte.glut_max, werte.stoss_schaden, werte.feuerlanze_schaden])

	werte = KampfWerte.new()
	var ohne_punkte: Dictionary[String, int] = {"staerke": 0, "zaehigkeit": 0, "macht": 0}
	var leer: Dictionary[String, int] = {}
	pruefe(HeldWerte.wende_an(werte, ohne_punkte, ohne_talente).is_empty() and HeldWerte.wende_an(werte, leer, ohne_talente).is_empty()
			and _alle_werte(werte) == _alle_werte(grund), "Ohne Punkte und mit leerem Stand bleiben alle Kampfwerte gleich")
	var unbekannt: Dictionary[String, int] = {"zaehigkeit": 2, "glueck": 1}
	meldung = HeldWerte.wende_an(werte, unbekannt, ohne_talente)
	pruefe(meldung.contains("glueck") and _alle_werte(werte) == _alle_werte(grund),
			"Ein Attribut ohne Wirkung liefert eine Meldung mit seinem Namen, die Werte bleiben")
	var negativ: Dictionary[String, int] = {"zaehigkeit": 2, "macht": -1}
	meldung = HeldWerte.wende_an(werte, negativ, ohne_talente)
	pruefe(meldung.contains("macht") and _alle_werte(werte) == _alle_werte(grund),
			"Negative Punkte liefern eine Meldung mit dem Attribut, die Werte bleiben")


## Alle Kampfwerte als Text, Name → Wert. Ohne die Liste der Talente, sie enthält Objekte.
func _alle_werte(werte: KampfWerte) -> Dictionary[String, String]:
	var bild: Dictionary[String, String] = {}
	for eintrag: Dictionary in werte.get_property_list():
		var feld: String = eintrag["name"]
		var nutzung: int = eintrag["usage"]
		if (nutzung & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and feld != "talente":
			bild[feld] = var_to_str(werte.get(feld))
	return bild


func _beschreibung(werte: KampfWerte, zweig: String, nr: int) -> String:
	return (werte.talente[zweig][nr] as KampfWerte.Talent).beschreibung


## HeldWerte: Jeder Rang eines Zweigs ändert seine Kampfwerte um die Zahlen aus
## den Werten, die Ränge davor eingeschlossen. Ein Stand, der nicht gilt, liefert
## eine Meldung und lässt die Werte, wie sie sind.
func _teste_talente() -> void:
	var grund := KampfWerte.new()
	var ohne: Dictionary[String, int] = {}

	# Regression: Beide Dateien nennen je Zweig gleich viele Talente, und jeder Rang ändert einen Kampfwert.
	var zweige: Dictionary[String, int] = SimWerte.fuer_spiel().held_talente_je_zweig
	var gleich: bool = zweige.size() == grund.talente.size() and zweige.size() == 3
	var benannt: bool = true
	var ohne_wirkung: PackedStringArray = []
	for zweig: String in zweige:
		gleich = gleich and grund.talente.has(zweig) and grund.talente[zweig].size() == zweige[zweig]
		if not gleich:
			break
		for talent: KampfWerte.Talent in grund.talente[zweig]:
			benannt = benannt and not talent.name.is_empty() and not talent.beschreibung.is_empty()
		var davor: Dictionary[String, String] = _alle_werte(grund)
		for rang: int in range(1, zweige[zweig] + 1):
			var mit_rang := KampfWerte.new()
			var stand: Dictionary[String, int] = {zweig: rang}
			var abgelehnt: String = HeldWerte.wende_an(mit_rang, ohne, stand)
			var bild: Dictionary[String, String] = _alle_werte(mit_rang)
			if not abgelehnt.is_empty() or bild == davor:
				ohne_wirkung.append("%s %d" % [zweig, rang])
			davor = bild
	pruefe(gleich, "sim_werte.gd und kampf_werte.gd nennen dieselben drei Zweige mit gleich vielen Talenten")
	pruefe(gleich and benannt and ohne_wirkung.is_empty(),
			"Jedes Talent hat Name und Beschreibung, jeder Rang ändert einen Kampfwert (ohne Wirkung: %s)" % [ohne_wirkung])
	pruefe(_beschreibung(grund, "klinge", 0).contains(" %s " % KampfWerte._prozent(grund.klinge_nachlauf_kuerzer))
			and _beschreibung(grund, "klinge", 2).contains(" %s m " % KampfWerte._zahl(grund.klinge_reichweite))
			and _beschreibung(grund, "bollwerk", 0) == "25 % mehr Leben.",
			"Die Beschreibungen nennen die Zahlen aus den Werten (%s)" % _beschreibung(grund, "klinge", 2))
	pruefe(KampfWerte._prozent(0.25) == "25 %" and KampfWerte._prozent(0.3) == "30 %" and KampfWerte._zahl(0.4) == "0,4"
			and KampfWerte._zahl(25.0) == "25" and KampfWerte._zahl(1.25) == "1,25" and KampfWerte._zahl(10.0) == "10",
			"Beschreibungen schreiben Anteile in Prozent und Zahlen mit Komma, ohne Nullen am Ende")

	# Happy Path: Drei Talente der Klinge wirken, das vierte und fünfte noch nicht.
	var werte := KampfWerte.new()
	var drei: Dictionary[String, int] = {"klinge": 3}
	var meldung: String = HeldWerte.wende_an(werte, ohne, drei)
	var nachlauf: bool = grund.klinge_nachlauf_kuerzer > 0.0 and grund.klinge_nachlauf_kuerzer < 1.0
	var reichweite: bool = grund.klinge_reichweite > 0.0
	for nr in grund.schlag_nachlauf.size():
		nachlauf = nachlauf and is_equal_approx(werte.schlag_nachlauf[nr], grund.schlag_nachlauf[nr] * (1.0 - grund.klinge_nachlauf_kuerzer))
		reichweite = reichweite and is_equal_approx(werte.schlag_reichweite[nr], grund.schlag_reichweite[nr] + grund.klinge_reichweite)
	reichweite = reichweite and is_equal_approx(werte.schwer_reichweite_min, grund.schwer_reichweite_min + grund.klinge_reichweite) \
			and is_equal_approx(werte.schwer_reichweite_max, grund.schwer_reichweite_max + grund.klinge_reichweite)
	pruefe(meldung.is_empty() and nachlauf and reichweite and werte.rundumschlag_frei and werte.schlag_schaden == grund.schlag_schaden
			and werte.schwer_ladezeit == grund.schwer_ladezeit,
			"Drei Talente der Klinge kürzen den Nachlauf, bringen den Rundumschlag und verlängern die Reichweite, mehr nicht (Nachlauf %s, Reichweite %s)" % [
			werte.schlag_nachlauf, werte.schlag_reichweite])

	# Alle Ränge, dazu Attribute: Beides wirkt zusammen.
	werte = KampfWerte.new()
	var attribute: Dictionary[String, int] = {"staerke": 1, "macht": 1}
	var alle: Dictionary[String, int] = {"klinge": 5, "bollwerk": 5, "hoellenmacht": 5}
	meldung = HeldWerte.wende_an(werte, attribute, alle)
	var staerke: float = 1.0 + SimWerte.fuer_spiel().held_punktanteil
	var macht: float = 1.0 + SimWerte.fuer_spiel().held_punktanteil
	pruefe(meldung.is_empty() and is_equal_approx(werte.schlag_schaden[0], grund.schlag_schaden[0] * staerke)
			and is_equal_approx(werte.schlag_schaden[1], grund.schlag_schaden[1] * staerke)
			and is_equal_approx(werte.schlag_schaden[2], grund.schlag_schaden[2] * staerke * (1.0 + grund.klinge_abschluss_schaden))
			and grund.klinge_abschluss_schaden > 0.0 and grund.klinge_ladezeit_kuerzer > 0.0 and grund.klinge_ladezeit_kuerzer < 1.0
			and is_equal_approx(werte.schwer_ladezeit, grund.schwer_ladezeit * (1.0 - grund.klinge_ladezeit_kuerzer)),
			"Klinge 4 und 5: Der dritte Treffer ist stärker, der schwere Schlag lädt schneller (%s, %.2f s)" % [
			werte.schlag_schaden, werte.schwer_ladezeit])
	# Das erste Talent jedes Zweigs schaltet noch keine Fähigkeit frei, das zweite schaltet sie frei und ändert sonst nichts.
	var mit_einem := KampfWerte.new()
	var eins: Dictionary[String, int] = {"klinge": 1, "bollwerk": 1, "hoellenmacht": 1}
	var mit_zwei := KampfWerte.new()
	var zwei: Dictionary[String, int] = {"klinge": 2, "bollwerk": 2, "hoellenmacht": 2}
	var nur_frei: bool = HeldWerte.wende_an(mit_einem, ohne, eins).is_empty() and HeldWerte.wende_an(mit_zwei, ohne, zwei).is_empty()
	var bild_eins: Dictionary[String, String] = _alle_werte(mit_einem)
	var bild_zwei: Dictionary[String, String] = _alle_werte(mit_zwei)
	for feld: String in bild_eins:
		var schaltet: bool = feld in ["rundumschlag_frei", "glutbastion_frei", "feuerlanze_frei"]
		nur_frei = nur_frei and (bild_eins[feld] == "false" and bild_zwei[feld] == "true" if schaltet else bild_eins[feld] == bild_zwei[feld])
	pruefe(nur_frei, "Das erste Talent jedes Zweigs schaltet keine Fähigkeit frei, das zweite schaltet sie frei und ändert sonst nichts")
	pruefe(not grund.rundumschlag_frei and werte.rundumschlag_frei
			and _beschreibung(grund, "klinge", 1).contains(" %s m " % KampfWerte._zahl(grund.rundumschlag_radius))
			and _beschreibung(grund, "klinge", 1).contains(" %s Glut" % KampfWerte._zahl(grund.rundumschlag_glut)),
			"Klinge 2 beschreibt den Rundumschlag, mit allen Talenten bleibt er frei (%s)" % _beschreibung(grund, "klinge", 1))
	pruefe(grund.bollwerk_leben > 0.0 and is_equal_approx(werte.held_leben, grund.held_leben * (1.0 + grund.bollwerk_leben))
			and grund.bollwerk_heilung > 0.0 and is_equal_approx(werte.heilung_nach_welle, grund.heilung_nach_welle + grund.bollwerk_heilung)
			and is_equal_approx(werte.hoelle_heilung_nach_raum, grund.hoelle_heilung_nach_raum + grund.bollwerk_heilung)
			and is_equal_approx(werte.verteidigung_heilung_je_welle, grund.verteidigung_heilung_je_welle + grund.bollwerk_heilung)
			and grund.bollwerk_ausweichen_unverwundbar > 0.0
			and is_equal_approx(werte.ausweichen_unverwundbar, grund.ausweichen_unverwundbar + grund.bollwerk_ausweichen_unverwundbar)
			and grund.bollwerk_hieb_schaden_weniger > 0.0 and grund.bollwerk_hieb_schaden_weniger < 1.0 and grund.held_hieb_schaden_faktor == 1.0
			and is_equal_approx(werte.held_hieb_schaden_faktor, 1.0 - grund.bollwerk_hieb_schaden_weniger)
			and werte.imp_hieb_schaden == grund.imp_hieb_schaden and werte.brecher_hieb_schaden == grund.brecher_hieb_schaden,
			"Bollwerk: mehr Leben, mehr Heilung nach Raum und Welle, längere Unverwundbarkeit, Faktor auf Hiebe (Leben %.0f, Faktor %.2f)" % [
			werte.held_leben, werte.held_hieb_schaden_faktor])
	pruefe(not grund.glutbastion_frei and werte.glutbastion_frei
			and grund.glutbastion_dauer > 0.0 and grund.glutbastion_schaden_faktor > 0.0 and grund.glutbastion_schaden_faktor < 1.0
			and grund.glutbastion_abklingzeit >= grund.glutbastion_dauer and grund.glutbastion_glut <= grund.glut_max
			and _beschreibung(grund, "bollwerk", 1).contains(" %s s lang " % KampfWerte._zahl(grund.glutbastion_dauer))
			and _beschreibung(grund, "bollwerk", 1).contains(" %s weniger Schaden " % KampfWerte._prozent(1.0 - grund.glutbastion_schaden_faktor))
			and _beschreibung(grund, "bollwerk", 1).contains(" %s Glut" % KampfWerte._zahl(grund.glutbastion_glut)),
			"Bollwerk 2 beschreibt die Glutbastion, mit allen Talenten bleibt sie frei (%s)" % _beschreibung(grund, "bollwerk", 1))
	pruefe(grund.hoellenmacht_glut > 0.0 and is_equal_approx(werte.glut_max, grund.glut_max + grund.macht_glut_je_punkt + grund.hoellenmacht_glut)
			and grund.hoellenmacht_glut_je_treffer > 0.0
			and is_equal_approx(werte.glut_je_treffer, grund.glut_je_treffer + grund.hoellenmacht_glut_je_treffer)
			and grund.hoellenmacht_stoss_radius > 0.0 and is_equal_approx(werte.stoss_radius, grund.stoss_radius + grund.hoellenmacht_stoss_radius)
			and grund.hoellenmacht_stoss_schaden > 0.0
			and is_equal_approx(werte.stoss_schaden, grund.stoss_schaden * macht * (1.0 + grund.hoellenmacht_stoss_schaden)),
			"Höllenmacht: mehr Glut, mehr Glut je Treffer, größerer und stärkerer Stoß (Glut %.0f, Stoß %.1f im Umkreis %.1f m)" % [
			werte.glut_max, werte.stoss_schaden, werte.stoss_radius])
	pruefe(not grund.feuerlanze_frei and werte.feuerlanze_frei
			and is_equal_approx(werte.feuerlanze_schaden, grund.feuerlanze_schaden * macht) and grund.feuerlanze_schaden > 0.0
			and grund.feuerlanze_tempo > 0.0 and grund.feuerlanze_reichweite > 0.0 and grund.feuerlanze_glut <= grund.glut_max
			and _beschreibung(grund, "hoellenmacht", 1).contains(" %s m weit " % KampfWerte._zahl(grund.feuerlanze_reichweite))
			and _beschreibung(grund, "hoellenmacht", 1).contains(" %s Schaden" % KampfWerte._zahl(grund.feuerlanze_schaden))
			and _beschreibung(grund, "hoellenmacht", 1).contains(" %s Glut" % KampfWerte._zahl(grund.feuerlanze_glut)),
			"Höllenmacht 2 beschreibt die Feuerlanze, mit allen Talenten bleibt sie frei (%s)" % _beschreibung(grund, "hoellenmacht", 1))

	werte = KampfWerte.new()
	var keine: Dictionary[String, int] = {"klinge": 0, "bollwerk": 0, "hoellenmacht": 0}
	pruefe(HeldWerte.wende_an(werte, ohne, keine).is_empty() and HeldWerte.wende_an(werte, ohne, ohne).is_empty()
			and _alle_werte(werte) == _alle_werte(grund), "Ohne Talente bleiben alle Kampfwerte gleich")
	var punkte: Dictionary[String, int] = {"staerke": 3}
	var faelle: Dictionary[String, Dictionary] = {
		"glueck": {"bollwerk": 1, "glueck": 1},
		"möglich sind 0 bis %d" % grund.talente["klinge"].size(): {"klinge": grund.talente["klinge"].size() + 1},
		"hoellenmacht hat -1": {"klinge": 1, "hoellenmacht": -1},
	}
	for erwartet: String in faelle:
		var ungueltig: Dictionary[String, int] = {}
		ungueltig.assign(faelle[erwartet])
		meldung = HeldWerte.wende_an(werte, punkte, ungueltig)
		pruefe(meldung.contains(erwartet) and _alle_werte(werte) == _alle_werte(grund),
				"Ein Stand der Talente, der nicht gilt, liefert eine Meldung, die Werte bleiben (%s)" % meldung)


## Der Probestand: Leer spielt die Probe mit den Werten, die sie bekommt. Mit
## Punkten ist der Held von Beginn an stärker. Gilt er nicht, beginnt sie nicht.
func _teste_probestand() -> void:
	var grund := KampfWerte.new()
	var werte := KampfWerte.new()
	werte.held_leben = 60.0
	werte.glut_max = 80.0
	var vorher: Array = _heldenwerte(werte)
	var probe := await _neue_probe(false, werte)
	pruefe(grund.probe_attribute.is_empty() and _heldenwerte(probe.werte) == vorher and probe.held.leben == 60.0
			and probe.held.glut == 80.0, "Mit leerem Probestand bleiben Kampfwerte, die ein Test vorgibt, erhalten")
	probe = await _neue_probe(false)
	pruefe(_heldenwerte(probe.werte) == _heldenwerte(grund) and probe.held.leben == grund.held_leben
			and probe.held.glut == grund.glut_max, "Mit leerem Probestand spielt die Probe mit den Grundwerten")

	werte = KampfWerte.new()
	werte.glut_je_sekunde = 0.0
	werte.probe_attribute = {"staerke": 1, "zaehigkeit": 2, "macht": 3}
	probe = await _neue_probe(false, werte)
	var held := probe.held
	var leben: float = grund.held_leben * 1.04
	var glut: float = grund.glut_max + 3.0 * grund.macht_glut_je_punkt
	pruefe(is_equal_approx(held.leben, leben) and held.leben > grund.held_leben and is_equal_approx(held.glut, glut)
			and held.glut > grund.glut_max, "Mit Probestand beginnt der Held mit mehr Leben und mehr Glut (%.0f und %.0f)" % [
			held.leben, held.glut])
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.0, true)
	await _klick("stoss")
	var stoss: float = brecher.max_leben - brecher.leben
	pruefe(is_equal_approx(stoss, grund.stoss_schaden * (1.0 + 3.0 * SimWerte.fuer_spiel().held_punktanteil)) and stoss > grund.stoss_schaden
			and is_equal_approx(held.glut, glut - werte.stoss_glut) and _balken_zeigt_glut(probe),
			"Der Stoß trifft stärker, der Balken zeigt die Glut am höheren Höchstwert (Schaden %.1f)" % stoss)
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	brecher = probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.0, true)
	await _klick("angriff_leicht")
	await warte_bis(func() -> bool: return brecher.leben < brecher.max_leben, 0.4)
	var schlag: float = brecher.max_leben - brecher.leben
	pruefe(is_equal_approx(schlag, grund.schlag_schaden[0] * (1.0 + SimWerte.fuer_spiel().held_punktanteil)) and schlag > grund.schlag_schaden[0],
			"Der erste Schlag der Folge trifft stärker (Schaden %.1f)" % schlag)
	held.heilen(1000.0)
	pruefe(is_equal_approx(held.leben, leben), "Heilung füllt bis zum höheren Leben")

	werte = KampfWerte.new()
	werte.erste_welle_nach = 0.1
	werte.probe_attribute = {"glueck": 1}
	probe = await _neue_probe(true, werte)
	await warte(0.5)
	pruefe(probe.welle == 0 and probe.gegner.is_empty() and probe._meldung.visible
			and probe._meldung.text == "Die Kampf-Probe beginnt nicht" and probe._info.text.contains("glueck")
			and _heldenwerte(werte) == _heldenwerte(grund),
			"Mit einem Attribut ohne Wirkung im Probestand beginnt die Probe nicht, der Grund steht im Bild")


## Der Probestand der Talente: Der Held beginnt mit ihren Werten, ein Hieb trifft
## ihn schwächer, ein großer Angriff nicht. Gilt der Stand nicht, beginnt die Probe nicht.
func _teste_probestand_talente() -> void:
	var grund := KampfWerte.new()
	var probe := await _neue_probe(false)
	pruefe(grund.probe_talente.is_empty() and _alle_werte(probe.werte) == _alle_werte(grund),
			"Mit leerem Probestand spielt die Probe ohne Talente mit allen Grundwerten")

	var werte := KampfWerte.new()
	werte.probe_talente = {"bollwerk": 5, "hoellenmacht": 1}
	probe = await _neue_probe(false, werte)
	var held := probe.held
	var leben: float = grund.held_leben * (1.0 + grund.bollwerk_leben)
	pruefe(is_equal_approx(held.leben, leben) and is_equal_approx(held.glut, grund.glut_max + grund.hoellenmacht_glut),
			"Mit Talenten im Probestand beginnt der Held mit mehr Leben und mehr Glut (%.0f und %.0f)" % [held.leben, held.glut])
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.0, true)
	var hieb: bool = await _bis_hieb(imp)
	var nach: float = await _zeit_bis_treffer(held, 1.0)
	var schaden: float = leben - held.leben
	pruefe(hieb and nach >= 0.0 and werte.imp_hieb_schaden == grund.imp_hieb_schaden
			and is_equal_approx(schaden, grund.imp_hieb_schaden * (1.0 - grund.bollwerk_hieb_schaden_weniger)) and schaden < grund.imp_hieb_schaden,
			"Mit dem fünften Talent des Bollwerks macht ein Hieb weniger Schaden, der Wert des Gegners bleibt (Schaden %.1f)" % schaden)

	werte = KampfWerte.new()
	werte.probe_talente = {"bollwerk": 5}
	probe = await _neue_probe(false, werte)
	held = probe.held
	imp = probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	var getroffen := await warte_bis(func() -> bool: return held.leben < leben, 2.0)
	pruefe(getroffen and is_equal_approx(leben - held.leben, grund.imp_schaden), "Der Sprung des Imps macht weiter vollen Schaden")

	werte = KampfWerte.new()
	werte.erste_welle_nach = 0.1
	werte.probe_talente = {"klinge": grund.talente["klinge"].size() + 1}
	probe = await _neue_probe(true, werte)
	await warte(0.5)
	pruefe(probe.welle == 0 and probe.gegner.is_empty() and probe._meldung.visible
			and probe._meldung.text == "Die Kampf-Probe beginnt nicht" and probe._info.text.contains("klinge")
			and is_equal_approx(werte.held_leben, grund.held_leben) and werte.schlag_nachlauf == grund.schlag_nachlauf,
			"Mit mehr Talenten im Probestand, als der Zweig hat, beginnt die Probe nicht, der Grund steht im Bild")


func _teste_imp_sprung() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	var kuendigt_an := await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	pruefe(kuendigt_an, "Der Imp kündigt seinen Sprung an")
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, 1.5)
	pruefe(getroffen, "Der Sprung trifft einen Helden, der stehen bleibt")
	pruefe(is_equal_approx(werte.held_leben - held.leben, werte.imp_schaden), "Der Sprung macht den Schaden aus den Werten")


func _teste_imp_gestalt() -> void:
	var werte := KampfWerte.new()
	if not _figur_da(werte, Gegner.Art.IMP):
		print("  --      Die Figur des Imps fehlt (%s), Haltung und Glut sind nur mit Assets prüfbar" % werte.imp_figur)
		return
	var probe := await _neue_probe(false, werte)
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, Vector3.FORWARD * 3.5, true)
	var anderer := probe.gegner_erzeugen(Gegner.Art.IMP, Vector3.RIGHT * 1.0, true)
	anderer.set_physics_process(false)
	pruefe(imp.figur != null and imp._imp_haut != null and anderer._imp_haut != null, "Die Spielfigur des Imps hat eine Aschehaut")
	if imp._imp_haut == null or anderer._imp_haut == null:
		return
	var netz: MeshInstance3D = imp._imp_haut
	pruefe(netz.skin != null and netz.get_node_or_null(netz.skeleton) == imp.figur.skelett
			and netz.material_overlay == null and imp.figur.faerbung == null,
			"Aschehaut folgt dem Skelett und braucht keine zusätzliche Farbschicht")
	var leuchtend: int = 0
	for i: int in netz.mesh.get_surface_count():
		var material := netz.get_active_material(i) as ShaderMaterial
		if material != null and material.shader != null:
			var risse := material.get_shader_parameter(&"risse") as Texture2D
			if risse != null and risse.get_image().has_mipmaps():
				leuchtend += 1
	pruefe(leuchtend == 2, "Glutrisse auf Körper und Details haben Mipmaps")
	anderer._aktualisiere_aussehen(0.0)
	var normal: Vector3 = anderer._imp_haut.get_instance_shader_parameter(&"imp_glut")
	var bereit := await warte_bis(func() -> bool:
		return imp.zustand == Gegner.Zustand.ANKUENDIGEN and imp._zeit >= werte.imp_ankuendigung * 0.85, 2.0)
	var warnung: Vector3 = netz.get_instance_shader_parameter(&"imp_glut")
	pruefe(bereit and imp._anzeige.visible and imp._figur.scale.is_equal_approx(Vector3.ONE),
			"Beim Ausholen bleibt das Modell ungestaucht und die Linie sichtbar")
	pruefe(warnung.y > 0.9 and normal.y == 0.0 and anderer._imp_haut.get_instance_shader_parameter(&"imp_glut") == normal,
			"Nur der angreifende Imp leuchtet auf")
	var springt := await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ANGRIFF and imp._zeit >= 0.1, 0.4)
	var s: Skeleton3D = imp.figur.skelett
	for hand: String in ["LeftHand", "RightHand"]:
		pruefe(springt and s.get_bone_global_pose(s.find_bone(hand)).origin.z > s.get_bone_global_pose(s.find_bone("Head")).origin.z,
				"Im Sprung greift der Imp mit %s nach vorn" % hand)
	imp.nimm_treffer(1.0, Vector3.ZERO, 0.0, 3)
	await physics_frame
	var abbruch: Vector3 = netz.get_instance_shader_parameter(&"imp_glut")
	pruefe(imp.zustand == Gegner.Zustand.TAUMELN and abbruch.y == 0.0 and abbruch.z == 1.0, "Beim Abbruch bleibt nur die Grundglut")
	var puls: float = netz.get_instance_shader_parameter(&"trefferglut")
	pruefe(puls > 0.0 and anderer._imp_haut.get_instance_shader_parameter(&"trefferglut") == 0.0
			and netz.material_overlay == null and imp._figur.scale.is_equal_approx(Vector3.ONE),
			"Nur die Risse des getroffenen Imps leuchten auf, ohne Überdeckung und Stauchung")
	await warte(werte.blitz_dauer)
	await physics_frame
	pruefe(netz.material_overlay == null and netz.get_instance_shader_parameter(&"trefferglut") == 0.0,
			"Nach der Blitzdauer bleibt nur die Grundglut")
	imp.nimm_treffer(1000.0, Vector3.ZERO, 0.0, 0)
	await warte(Gegner.ENTFERNEN_NACH * 0.8)
	var erloschen: Vector3 = netz.get_instance_shader_parameter(&"imp_glut")
	pruefe(erloschen.z == 0.0, "Beim Tod erlischt die Glut vor dem Verschwinden")


func _teste_ausweichen_vor_dem_sprung() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	# Mitten in der Ankündigung quer zur Linie ausweichen. Die Unverwundbarkeit
	# ist vorbei, bevor der Sprung ankommt: Er darf nur nicht nachsteuern.
	await warte(werte.imp_ankuendigung * 0.4)
	var quer := _quer_zu(held.blick)
	Input.action_press(quer)
	await _klick("ausweichen")
	await warte(0.15)
	Input.action_release(quer)
	await warte(1.0)
	pruefe(imp.zustand != Gegner.Zustand.ANKUENDIGEN, "Der Imp ist gesprungen")
	pruefe(held.leben == werte.held_leben, "Wer quer zur Linie ausweicht, entgeht dem Sprung")


func _teste_bodenschlag() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, werte.brecher_ankuendigung + 0.5)
	pruefe(getroffen, "Der Bodenschlag trifft im angekündigten Kreis")
	pruefe(is_equal_approx(werte.held_leben - held.leben, werte.brecher_schaden), "Der Bodenschlag macht den Schaden aus den Werten")


func _teste_reaktion_imp() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	var beginnt := await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	pruefe(beginnt, "Der Imp beginnt seine Ankündigung für den Reaktionstest")
	await warte(REAKTIONSZEIT)
	pruefe(imp.zustand == Gegner.Zustand.ANKUENDIGEN, "Der Imp kündigt nach der Reaktionszeit noch an")
	var quer := _quer_zu(held.blick)
	Input.action_press(quer)
	await _klick("ausweichen")
	Input.action_release(quer)
	await warte(werte.imp_ankuendigung + werte.imp_sprung_weite / werte.imp_sprung_tempo)
	pruefe(held.leben == werte.held_leben, "Ausweichen nach der Reaktionszeit entgeht dem Sprung")


func _teste_reaktion_brecher() -> void:
	pruefe(_weg_von(Vector3(2.0, 0.0, 1.0)) == "links"
			and _weg_von(Vector3(-2.0, 0.0, 1.0)) == "rechts"
			and _weg_von(Vector3(1.0, 0.0, 2.0)) == "hoch"
			and _weg_von(Vector3(1.0, 0.0, -2.0)) == "runter",
			"Die Ausweichtaste führt entgegen der vorherrschenden Blickrichtung")
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	var beginnt := await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	pruefe(beginnt, "Der Brecher beginnt seine Ankündigung für den Reaktionstest")
	await warte(REAKTIONSZEIT)
	pruefe(brecher.zustand == Gegner.Zustand.ANKUENDIGEN, "Der Brecher kündigt nach der Reaktionszeit noch an")
	var weg := _weg_von(held.blick)
	Input.action_press(weg)
	await _klick("ausweichen")
	Input.action_release(weg)
	await warte(werte.brecher_ankuendigung + 0.1)
	pruefe(held.leben == werte.held_leben, "Ausweichen nach der Reaktionszeit entgeht dem Bodenschlag")


## Wartet, bis der Gegner einen Hieb beginnt.
func _bis_hieb(einer: Gegner, sekunden: float = 2.0) -> bool:
	return await warte_bis(func() -> bool: return einer.zustand == Gegner.Zustand.HIEB, sekunden)


## Zählt die Physikbilder vom Beginn eines Hiebs bis zum Schaden am Helden und
## liefert sie als Sekunden, -1 ohne Treffer.
func _zeit_bis_treffer(held: Held, sekunden: float) -> float:
	var leben_vorher: float = held.leben
	for bild: int in ceili(sekunden * 60.0):
		if held.leben < leben_vorher:
			return bild / 60.0
		await physics_frame
	return -1.0


## Ohne sichtbare Marke am Boden? Die Marken sind die Bodenflächen des Gegners.
func _ohne_marke(einer: Gegner) -> bool:
	for kind: Node in einer.get_children():
		var flaeche := kind as MeshInstance3D
		if flaeche != null and flaeche.visible:
			return false
	return true


func _teste_hieb_trifft() -> void:
	var werte := KampfWerte.new()
	pruefe(werte.imp_hieb_reichweite + werte.held_radius < werte.schlag_reichweite[0] + werte.imp_radius
			and werte.brecher_hieb_reichweite + werte.held_radius < werte.schlag_reichweite[0] + werte.brecher_radius,
			"Der erste Schlag des Helden reicht weiter als der Hieb jeder Art")
	# Die Reichweite zählt bis zum Rand des Ziels, der Winkel bis zu dessen Rand.
	var vorn := Vector3.FORWARD
	pruefe(KampfProbe.im_bogen(Vector3.ZERO, vorn, 1.6, 110.0, vorn * 1.95, 0.4)
			and not KampfProbe.im_bogen(Vector3.ZERO, vorn, 1.6, 110.0, vorn * 2.05, 0.4),
			"Der Bogen reicht bis Reichweite plus Radius des Ziels")
	pruefe(KampfProbe.im_bogen(Vector3.ZERO, vorn, 1.6, 110.0, Vector3(1.0, 0.0, -0.5), 0.4)
			and not KampfProbe.im_bogen(Vector3.ZERO, vorn, 1.6, 110.0, Vector3(0.0, 0.0, 1.0), 0.4),
			"Der Bogen trifft ein Ziel am Rand des Winkels, aber keines im Rücken")

	var probe := await _neue_probe(false)
	var held := probe.held
	werte = probe.werte
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.0, true)
	pruefe(await _bis_hieb(imp), "Ein Imp 1,0 m vor dem Helden beginnt einen Hieb")
	pruefe(imp.greift_an() and _ohne_marke(imp), "Der Hieb des Imps belegt einen Platz und zeigt keine Marke am Boden")
	var nach: float = await _zeit_bis_treffer(held, 1.0)
	pruefe(absf(nach - werte.imp_hieb_ausholen) < 0.04, "Der Hieb des Imps trifft %.1f s nach Beginn (nach %.2f s)" % [
			werte.imp_hieb_ausholen, nach])
	pruefe(is_equal_approx(werte.held_leben - held.leben, werte.imp_hieb_schaden), "Der Hieb des Imps macht %d Schaden (macht %.1f)" % [
			int(werte.imp_hieb_schaden), werte.held_leben - held.leben])
	pruefe(_ohne_marke(imp), "Auch im Treffermoment zeigt der Hieb keine Marke")
	pruefe(not held.ist_unverwundbar(), "Ein Hieb macht den Helden nicht unverwundbar")
	var zurueck := await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.JAGEN, werte.imp_hieb_nachlauf + 0.1)
	pruefe(zurueck, "Nach dem Nachlauf jagt der Imp wieder")

	# Brecher: Solange die Abklingzeit des Bodenschlags läuft, schlägt er Hiebe.
	probe = await _neue_probe(false)
	held = probe.held
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 1.9, true)
	brecher.gross_wartet = 5.0
	pruefe(await _bis_hieb(brecher), "Ein Brecher mit laufender Abklingzeit des Bodenschlags beginnt einen Hieb")
	pruefe(_ohne_marke(brecher), "Der Hieb des Brechers zeigt keine Marke am Boden")
	nach = await _zeit_bis_treffer(held, 1.0)
	pruefe(absf(nach - werte.brecher_hieb_ausholen) < 0.04, "Der Hieb des Brechers trifft %.1f s nach Beginn (nach %.2f s)" % [
			werte.brecher_hieb_ausholen, nach])
	pruefe(is_equal_approx(werte.held_leben - held.leben, werte.brecher_hieb_schaden), "Der Hieb des Brechers macht %d Schaden (macht %.1f)" % [
			int(werte.brecher_hieb_schaden), werte.held_leben - held.leben])


func _teste_bodenschlag_nach_hieb() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3.RIGHT * 1.8, true)
	pruefe(await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5),
			"Der Brecher kündigt vor dem Hieb des Imps seinen Bodenschlag an")
	# Die Erscheinenssperre des Imps und sein Ausholen fallen in die Ankündigung.
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3.LEFT, true)
	pruefe(await _bis_hieb(imp), "Der Imp beginnt seinen Hieb")
	await _zeit_bis_treffer(held, werte.imp_hieb_ausholen + 0.1)
	pruefe(brecher.zustand == Gegner.Zustand.ANKUENDIGEN and is_equal_approx(
			werte.held_leben - held.leben, werte.imp_hieb_schaden), "Der Imp trifft vor dem Bodenschlag")
	var abstand: float = await _zeit_bis_treffer(held, werte.held_unverwundbar_nach_treffer)
	pruefe(abstand > 0.0 and abstand < werte.held_unverwundbar_nach_treffer
			and is_equal_approx(werte.held_leben - held.leben, werte.imp_hieb_schaden + werte.brecher_schaden),
			"Der Bodenschlag direkt nach dem Hieb verursacht seinen vollen Schaden")


## Der Hieb prüft den Helden an dessen Position im Treffermoment.
func _teste_hieb_verfehlt() -> void:
	# [Art, Abstand beim Start, Versatz im Ausholen als Vielfaches der Blickrichtung des Gegners, Beschreibung]
	var faelle: Array = [
		[Gegner.Art.IMP, 1.0, 1.6, "außerhalb der Reichweite"],
		[Gegner.Art.IMP, 1.0, -1.0, "im Rücken des Imps"],
		[Gegner.Art.BRECHER, 1.9, 2.15, "außerhalb der Reichweite"],
	]
	for fall: Array in faelle:
		var probe := await _neue_probe(false)
		var held := probe.held
		var art: Gegner.Art = fall[0]
		var abstand: float = fall[1]
		var versatz: float = fall[2]
		var einer := probe.gegner_erzeugen(art, held.position + held.blick * abstand, true)
		einer.gross_wartet = 5.0
		var wer: String = Gegner.Art.keys()[art]
		pruefe(await _bis_hieb(einer), "%s: beginnt einen Hieb, bevor der Held versetzt wird" % wer)
		await warte(0.1)
		held.position = einer.position - einer.global_basis.z * versatz
		var ausholen: float = probe.werte.imp_hieb_ausholen if art == Gegner.Art.IMP else probe.werte.brecher_hieb_ausholen
		await warte(ausholen)
		pruefe(held.leben == probe.werte.held_leben, "%s: Der Hieb trifft den Helden nicht %s" % [wer, fall[3]])

	# Gegenprobe mit dem Brecher: Knapp innerhalb der Reichweite trifft der Hieb.
	# Ohne held_radius in der Formel träfe er dort nicht.
	var gegenprobe := await _neue_probe(false)
	var ziel := gegenprobe.held
	var brecher := gegenprobe.gegner_erzeugen(Gegner.Art.BRECHER, ziel.position + ziel.blick * 1.9, true)
	brecher.gross_wartet = 5.0
	await _bis_hieb(brecher)
	await warte(0.1)
	ziel.position = brecher.position - brecher.global_basis.z * 1.95
	await warte(gegenprobe.werte.brecher_hieb_ausholen)
	pruefe(is_equal_approx(gegenprobe.werte.held_leben - ziel.leben, gegenprobe.werte.brecher_hieb_schaden),
			"Brecher: Der Hieb trifft den Helden bei 1,95 m, innerhalb von Reichweite plus held_radius")


func _teste_angriffswahl_imp() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	# Knapp über imp_ansturm_ab stürmt er an, mit Linie wie bisher.
	var ferner := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * (werte.imp_ansturm_ab + 0.2), true)
	var stuermt := await warte_bis(func() -> bool: return ferner.greift_an(), 1.5)
	pruefe(stuermt and ferner.zustand == Gegner.Zustand.ANKUENDIGEN and not _ohne_marke(ferner),
			"Ein Imp zwischen imp_ansturm_ab und imp_angriffsabstand kündigt den Ansturm mit Linie an")

	probe = await _neue_probe(false)
	held = probe.held
	var naher := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 2.0, true)
	var start: float = naher.position.distance_to(held.position)
	var greift_an := await warte_bis(func() -> bool: return naher.greift_an(), 2.0)
	var abstand: float = naher.position.distance_to(held.position)
	pruefe(greift_an and naher.zustand == Gegner.Zustand.HIEB, "Ein Imp bei 2,0 m schlägt einen Hieb statt anzustürmen")
	pruefe(abstand < start - 0.3 and abstand <= werte.imp_hieb_reichweite + werte.held_radius + 0.01,
			"Der Imp ist dafür herangelaufen (von %.2f m auf %.2f m)" % [start, abstand])
	var nach: float = await _zeit_bis_treffer(held, 1.0)
	pruefe(nach >= 0.0 and is_equal_approx(werte.held_leben - held.leben, werte.imp_hieb_schaden), "Der Hieb nach dem Heranlaufen trifft")
	# Auch nach der Pause bleibt er beim Hieb und weicht nicht für einen Ansturm zurück.
	await warte_bis(func() -> bool: return naher.zustand == Gegner.Zustand.JAGEN, 1.0)
	var wieder := await warte_bis(func() -> bool: return naher.greift_an(), werte.imp_hieb_abklingzeit + 0.5)
	pruefe(wieder and naher.zustand == Gegner.Zustand.HIEB, "Nach der Pause folgt der nächste Hieb, kein Ansturm")

	# Nach einem Ansturm bleibt der Imp beim Helden stehen und schlägt einen Hieb.
	probe = await _neue_probe(false)
	held = probe.held
	var stuermer := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	await warte_bis(func() -> bool: return stuermer.zustand == Gegner.Zustand.ERHOLEN, 3.0)
	var jagt := await warte_bis(func() -> bool: return stuermer.zustand == Gegner.Zustand.JAGEN, werte.imp_erholung + 0.2)
	pruefe(jagt, "Nach Ansturm und Erholung jagt der Imp wieder")
	var hiebabstand: float = werte.imp_hieb_reichweite + werte.held_radius - Gegner.HIEB_NAEHER
	var weg_in_hiebnaehe: float = 0.0
	var ort: Vector3 = stuermer.position
	var bis_hieb: float = 0.0
	for bild: int in ceili((werte.imp_abklingzeit + 1.0) * 60.0):
		if stuermer.zustand != Gegner.Zustand.JAGEN:
			break
		bis_hieb = (bild + 1) / 60.0
		if stuermer.position.distance_to(held.position) <= hiebabstand:
			weg_in_hiebnaehe += stuermer.position.distance_to(ort)
		ort = stuermer.position
		await physics_frame
	pruefe(stuermer.zustand == Gegner.Zustand.HIEB, "Nach dem Ansturm schlägt der Imp einen Hieb (ist %s)" % Gegner.Zustand.keys()[stuermer.zustand])
	pruefe(weg_in_hiebnaehe < 0.15, "Bis dahin bleibt er in Hiebnähe stehen, statt zu kreisen (Weg %.2f m)" % weg_in_hiebnaehe)
	pruefe(bis_hieb < 0.5, "Der Hieb beginnt kurz nach der Erholung, ohne die Pause des Ansturms (nach %.2f s)" % bis_hieb)

	# Den nächsten Ansturm sperrt die Pause weiter.
	probe = await _neue_probe(false)
	held = probe.held
	stuermer = probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	await warte_bis(func() -> bool: return stuermer.zustand == Gegner.Zustand.ERHOLEN, 3.0)
	await warte_bis(func() -> bool: return stuermer.zustand == Gegner.Zustand.JAGEN, werte.imp_erholung + 0.2)
	held.position = stuermer.position + Vector3(3.5, 0.0, 0.0)
	var bis_ansturm: float = 0.0
	for bild: int in ceili((werte.imp_abklingzeit + 1.0) * 60.0):
		if stuermer.greift_an():
			break
		bis_ansturm = (bild + 1) / 60.0
		await physics_frame
	pruefe(stuermer.zustand == Gegner.Zustand.ANKUENDIGEN and bis_ansturm >= werte.imp_abklingzeit - 0.05,
			"Der nächste Ansturm folgt erst nach imp_abklingzeit (nach %.2f s)" % bis_ansturm)


## Ein neuer Brecher beginnt mit dem Bodenschlag. Danach schlägt er Hiebe, bis
## die Abklingzeit des Bodenschlags abgelaufen ist.
func _teste_angriffswahl_brecher() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	var folge: Array[Gegner.Zustand] = []
	var hieb_ohne_sperre: bool = false
	var bodenschlag_trotz_sperre: bool = false
	var letzter: Gegner.Zustand = brecher.zustand
	# Zeit vom Ende der Erholung bis zum ersten Hieb, -1 ohne Hieb.
	var erholt_bei: int = -1
	var bis_hieb: float = -1.0
	for bild: int in 60 * 14:
		# Der Held soll die ganze Folge überleben.
		held.leben = werte.held_leben
		if brecher.zustand != letzter:
			letzter = brecher.zustand
			if letzter == Gegner.Zustand.ANKUENDIGEN:
				folge.append(letzter)
				bodenschlag_trotz_sperre = bodenschlag_trotz_sperre or brecher.gross_wartet > 0.0
			elif letzter == Gegner.Zustand.JAGEN and erholt_bei < 0 and not folge.is_empty():
				erholt_bei = bild
			elif letzter == Gegner.Zustand.HIEB:
				if bis_hieb < 0.0:
					bis_hieb = (bild - erholt_bei) / 60.0
				folge.append(letzter)
				hieb_ohne_sperre = hieb_ohne_sperre or brecher.gross_wartet <= 0.0
		if folge.count(Gegner.Zustand.ANKUENDIGEN) == 2:
			break
		await physics_frame
	var hiebe: int = folge.count(Gegner.Zustand.HIEB)
	pruefe(not folge.is_empty() and folge[0] == Gegner.Zustand.ANKUENDIGEN, "Ein neuer Brecher kündigt zuerst den Bodenschlag an")
	pruefe(folge.size() >= 3 and folge[-1] == Gegner.Zustand.ANKUENDIGEN and hiebe == folge.size() - 2 and hiebe >= 1,
			"Zwischen zwei Bodenschlägen schlägt der Brecher Hiebe (%d Hiebe)" % hiebe)
	pruefe(folge.size() >= 2 and folge[1] == Gegner.Zustand.HIEB and bis_hieb >= 0.0 and bis_hieb < 0.8,
			"Der erste Hieb beginnt kurz nach der Erholung vom Bodenschlag (nach %.2f s)" % bis_hieb)
	pruefe(not hieb_ohne_sperre and not bodenschlag_trotz_sperre,
			"Hiebe fallen nur bei laufender Abklingzeit des Bodenschlags, der Bodenschlag erst danach")

	# Ein abgebrochener Bodenschlag setzt seine Abklingzeit nicht.
	probe = await _neue_probe(false)
	held = probe.held
	brecher = probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	brecher.nimm_treffer(1.0, Vector3.FORWARD, 0.0, 3)
	var wieder := await warte_bis(func() -> bool: return brecher.greift_an(), werte.brecher_taumeln + 0.5)
	pruefe(wieder and brecher.zustand == Gegner.Zustand.ANKUENDIGEN and brecher.gross_wartet <= 0.0,
			"Nach einem abgebrochenen Bodenschlag folgt wieder ein Bodenschlag")


func _teste_unterbrochene_erholung() -> void:
	for art: Gegner.Art in [Gegner.Art.BRECHER, Gegner.Art.IMP]:
		var probe := await _neue_probe(false)
		var abstand: float = 1.8 if art == Gegner.Art.BRECHER else 3.5
		var einer := probe.gegner_erzeugen(art, probe.held.position + Vector3.RIGHT * abstand, true)
		var wer: String = Gegner.Art.keys()[art]
		pruefe(await warte_bis(func() -> bool: return einer.zustand == Gegner.Zustand.ERHOLEN, 3.0),
				"%s erholt sich nach dem großen Angriff" % wer)
		einer.nimm_treffer(1.0, Vector3.ZERO, 0.0, 3 if art == Gegner.Art.BRECHER else 1)
		pruefe(einer.zustand == Gegner.Zustand.TAUMELN and einer.gross_wartet > 0.0,
				"%s: Taumeln in der Erholung sperrt den nächsten großen Angriff" % wer)
		if art == Gegner.Art.BRECHER:
			var beginnt := await warte_bis(func() -> bool: return einer.greift_an(), 2.0)
			pruefe(beginnt and einer.zustand == Gegner.Zustand.HIEB, "Nach dem Taumeln schlägt der Brecher einen Hieb")


func _teste_hieb_belegt_platz() -> void:
	var werte := KampfWerte.new()
	werte.max_gleichzeitige_angriffe = 1
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var erster := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(-1.0, 0.0, 0.0), true)
	var zweiter := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(1.0, 0.0, 0.0), true)
	var beginnt := await warte_bis(func() -> bool: return erster.greift_an() or zweiter.greift_an(), 2.0)
	var schlaeger: Gegner = erster if erster.greift_an() else zweiter
	var wartender: Gegner = zweiter if schlaeger == erster else erster
	pruefe(beginnt and schlaeger.zustand == Gegner.Zustand.HIEB and not probe.angriff_frei(), "Ein laufender Hieb belegt den einzigen Platz")
	var gleichzeitig: bool = false
	for bild: int in ceili((werte.imp_hieb_ausholen + werte.imp_hieb_nachlauf + 0.2) * 60.0):
		if schlaeger.zustand != Gegner.Zustand.HIEB:
			break
		gleichzeitig = gleichzeitig or wartender.greift_an()
		await physics_frame
	pruefe(schlaeger.zustand != Gegner.Zustand.HIEB, "Der Hieb endet nach Ausholen und Nachlauf")
	pruefe(not gleichzeitig, "Der zweite Imp wartet, solange der Hieb läuft")
	var danach := await warte_bis(func() -> bool: return wartender.zustand == Gegner.Zustand.HIEB, 1.0)
	pruefe(danach, "Nach dem Ende des Hiebs schlägt der zweite Imp")


## Ein Treffer mit Wucht ab der Standfestigkeit bricht den Hieb ab.
func _teste_hieb_abbruch() -> void:
	# [Art, Abstand, Wucht, bricht ab]
	var faelle: Array = [
		[Gegner.Art.IMP, 1.0, 1, true],
		[Gegner.Art.IMP, 1.0, 3, true],
		[Gegner.Art.BRECHER, 1.9, 1, false],
		[Gegner.Art.BRECHER, 1.9, 3, true],
	]
	for fall: Array in faelle:
		var probe := await _neue_probe(false)
		var held := probe.held
		var werte := probe.werte
		var art: Gegner.Art = fall[0]
		var abstand: float = fall[1]
		var wucht: int = fall[2]
		var bricht_ab: bool = fall[3]
		var einer := probe.gegner_erzeugen(art, held.position + held.blick * abstand, true)
		einer.gross_wartet = 5.0
		var wer: String = "%s, Wucht %d" % [Gegner.Art.keys()[art], wucht]
		pruefe(await _bis_hieb(einer), "%s: beginnt einen Hieb" % wer)
		await warte(0.1)
		einer.nimm_treffer(1.0, Vector3.ZERO, 0.0, wucht)
		# Bis kurz nach dem Treffermoment, aber vor dem Ende des Taumelns.
		var ausholen: float = werte.imp_hieb_ausholen if art == Gegner.Art.IMP else werte.brecher_hieb_ausholen
		await warte(ausholen)
		var schaden: float = werte.held_leben - held.leben
		if bricht_ab:
			pruefe(einer.zustand == Gegner.Zustand.TAUMELN and schaden == 0.0 and not einer.greift_an(),
					"%s: Der Hieb bricht ab und macht keinen Schaden (Schaden %.1f)" % [wer, schaden])
		else:
			pruefe(einer.zustand == Gegner.Zustand.HIEB and is_equal_approx(schaden, werte.brecher_hieb_schaden),
					"%s: Der Hieb läuft weiter und trifft (Schaden %.1f)" % [wer, schaden])


func _teste_hiebpause_bei_abbruch() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3.RIGHT, true)
	pruefe(await _bis_hieb(imp), "Der Imp holt zum Hieb aus")
	imp.nimm_treffer(1.0, Vector3.ZERO, 0.0, 1)
	pruefe(imp.zustand == Gegner.Zustand.TAUMELN and is_zero_approx(imp._abklingzeit),
			"Wucht 1 im Ausholen lässt die Hiebpause bei null")

	pruefe(await _bis_hieb(imp), "Nach dem Taumeln holt der Imp erneut aus")
	var getroffen: float = await _zeit_bis_treffer(held, werte.imp_hieb_ausholen + 0.2)
	pruefe(getroffen >= 0.0 and imp.zustand == Gegner.Zustand.HIEB, "Der Hieb trifft und ist im Nachlauf")
	imp.nimm_treffer(1.0, Vector3.ZERO, 0.0, 1)
	pruefe(imp.zustand == Gegner.Zustand.TAUMELN and is_equal_approx(imp._abklingzeit, werte.imp_hieb_abklingzeit),
			"Wucht 1 im Nachlauf startet die volle Hiebpause")
	var startbild: int = Engine.get_physics_frames()
	var greift_an := await warte_bis(func() -> bool: return imp.greift_an(), werte.imp_hieb_abklingzeit + 1.0)
	var vergangen: float = float(Engine.get_physics_frames() - startbild) / Engine.physics_ticks_per_second
	pruefe(greift_an and vergangen >= werte.imp_hieb_abklingzeit,
			"Der nächste Angriff beginnt frühestens nach der Hiebpause (nach %.2f s)" % vergangen)


func _teste_hieb_grundformen() -> void:
	for ende: Gegner.Zustand in [Gegner.Zustand.JAGEN, Gegner.Zustand.TAUMELN, Gegner.Zustand.TOT]:
		var werte := KampfWerte.new()
		werte.imp_figur = ""
		var probe := await _neue_probe(false, werte)
		var imp := probe.gegner_erzeugen(Gegner.Art.IMP, probe.held.position + Vector3.RIGHT, true)
		pruefe(await _bis_hieb(imp), "Der Imp aus Grundformen beginnt den Hieb")
		await warte(0.1)
		pruefe(not is_zero_approx(imp._figur.position.z), "Im Ausholen bewegt sich der Körper des Imps")
		if ende == Gegner.Zustand.JAGEN:
			await warte_bis(func() -> bool: return imp.zustand != Gegner.Zustand.HIEB,
					werte.imp_hieb_ausholen + werte.imp_hieb_nachlauf + 0.2)
		else:
			imp.nimm_treffer(imp.leben if ende == Gegner.Zustand.TOT else 1.0, Vector3.ZERO, 0.0, 1)
		pruefe(imp.zustand == ende and is_zero_approx(imp._figur.position.z),
				"Beim Wechsel vom Hieb zu %s steht der Körper wieder auf z = 0" % Gegner.Zustand.keys()[ende])


## Ein Hexer in der Mitte zwischen Fluchtabstand und Reichweite, seitlich vom
## Helden: Dort steht in der Arena der Probe keine Säule dazwischen.
func _hexer_in_reichweite(probe: KampfProbe) -> Gegner:
	var abstand: float = (probe.werte.hexer_fluchtabstand + probe.werte.hexer_zauber_reichweite) * 0.5
	return probe.gegner_erzeugen(Gegner.Art.HEXER, probe.held.position + Vector3(abstand, 0.0, 0.0), true)


func _bis_zauber(hexer: Gegner, sekunden: float = 0.5) -> bool:
	return await warte_bis(func() -> bool: return hexer.zustand == Gegner.Zustand.ZAUBERN, sekunden)


## Happy Path: Der Hexer zaubert aus der Ferne. Die Linie am Boden wächst über
## die Wirkzeit zum Helden, an ihrem Ende trifft der Zauber.
func _teste_hexer_zaubert() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var hexer := _hexer_in_reichweite(probe)
	var abstand: float = hexer.position.distance_to(held.position)
	pruefe(hexer.max_leben == werte.hexer_leben and werte.hexer_leben < werte.imp_leben,
			"Der Hexer hält weniger aus als ein Imp (%.0f Leben)" % hexer.max_leben)
	var zaubert := await _bis_zauber(hexer)
	pruefe(zaubert and hexer._anzeige.visible and hexer._anzeige_fuellung.visible and is_equal_approx(hexer._anzeige.scale.z, abstand),
			"In Reichweite beginnt der Hexer zu zaubern, eine Linie am Boden reicht von ihm zum Helden")
	pruefe(not hexer.greift_an() and probe.angriff_frei(), "Der Zauber belegt keinen Platz der gleichzeitigen Angriffe")
	await warte(werte.hexer_wirkzeit * 0.5)
	pruefe(hexer.zustand == Gegner.Zustand.ZAUBERN and held.leben == werte.held_leben
			and absf(hexer._anzeige_fuellung.scale.z - abstand * 0.5) < abstand * 0.1 and hexer.position.distance_to(held.position) == abstand,
			"Nach der halben Wirkzeit steht der Hexer, die Linie ist halb gefüllt, der Held unverletzt")
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, werte.hexer_wirkzeit * 0.5 + 0.2)
	pruefe(getroffen and is_equal_approx(werte.held_leben - held.leben, werte.hexer_zauber_schaden),
			"Am Ende der Wirkzeit trifft der Zauber mit dem Schaden aus den Werten (Schaden %.1f)" % (werte.held_leben - held.leben))
	pruefe(hexer.zustand == Gegner.Zustand.JAGEN and _ohne_marke(hexer) and hexer.gross_wartet > 0.0,
			"Danach ist die Linie weg, und die Abklingzeit des Zaubers läuft")
	# Der Rückstoß hat den Helden bewegt, er bleibt aber in Reichweite.
	var leben: float = held.leben
	var wieder := await _bis_zauber(hexer, werte.hexer_zauber_abklingzeit + 0.5)
	pruefe(wieder and held.leben == leben, "Nach der Abklingzeit zaubert der Hexer erneut")


## Jeder Treffer bricht den Zauber ab, auch einer ohne Wucht. Der Hexer beginnt
## danach von vorn und braucht wieder die ganze Wirkzeit.
func _teste_hexer_abbruch() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var hexer := _hexer_in_reichweite(probe)
	await _bis_zauber(hexer)
	await warte(werte.hexer_wirkzeit * 0.8)
	hexer.nimm_treffer(1.0, Vector3.RIGHT, 0.0, 0)
	pruefe(hexer.zustand == Gegner.Zustand.TAUMELN and _ohne_marke(hexer) and is_equal_approx(hexer.leben, werte.hexer_leben - 1.0),
			"Ein Treffer ohne Wucht bricht den Zauber ab, die Linie verschwindet")
	var neu := await _bis_zauber(hexer, werte.hexer_taumeln + 0.3)
	pruefe(neu and held.leben == werte.held_leben, "Der abgebrochene Zauber trifft nicht, der Hexer beginnt von vorn")
	var dauer: float = await _zeit_bis_treffer(held, werte.hexer_wirkzeit + 0.5)
	pruefe(absf(dauer - werte.hexer_wirkzeit) < 0.1, "Der neue Zauber braucht wieder die ganze Wirkzeit (%.2f s bei %.2f s)" % [
			dauer, werte.hexer_wirkzeit])

	# Regression: Andere Arten bricht nur ein Treffer mit genug Wucht ab.
	probe = await _neue_probe(false)
	held = probe.held
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	brecher.nimm_treffer(1.0, Vector3.FORWARD, 0.0, 0)
	pruefe(brecher.zustand == Gegner.Zustand.ANKUENDIGEN, "Ein Treffer ohne Wucht bricht die Ankündigung des Brechers nicht ab")
	probe = await _neue_probe(false)
	held = probe.held
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	imp.nimm_treffer(1.0, Vector3.FORWARD, 0.0, 0)
	pruefe(imp.zustand == Gegner.Zustand.ANKUENDIGEN, "Ein Treffer ohne Wucht bricht den Ansturm des Imps in der Ankündigung nicht ab")


## Der Hexer hält Abstand: Kommt der Held zu nah, weicht er zurück und zaubert
## erst wieder aus der Ferne. Ist der Held zu weit weg, rückt er nach.
func _teste_hexer_haelt_abstand() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, held.position + Vector3(3.0, 0.0, 0.0), true)
	await warte(0.4)
	var abstand: float = hexer.position.distance_to(held.position)
	pruefe(hexer.zustand == Gegner.Zustand.JAGEN and abstand > 3.5 and abstand < werte.hexer_fluchtabstand and held.leben == werte.held_leben,
			"Ein Hexer nah am Helden weicht zurück, statt zu zaubern (Abstand %.1f m nach 3,0 m)" % abstand)
	var zaubert := await _bis_zauber(hexer, 1.5)
	abstand = hexer.position.distance_to(held.position)
	pruefe(zaubert and abstand >= werte.hexer_fluchtabstand and abstand < werte.hexer_fluchtabstand + 0.5,
			"Hinter dem Fluchtabstand bleibt er stehen und zaubert (Abstand %.1f m bei %.1f m)" % [abstand, werte.hexer_fluchtabstand])

	probe = await _neue_probe(false)
	held = probe.held
	held.position = Vector3(-6.0, 0.0, 0.0)
	var weit: float = werte.hexer_zauber_reichweite + 2.5
	hexer = probe.gegner_erzeugen(Gegner.Art.HEXER, held.position + Vector3(weit, 0.0, 0.0), true)
	await warte(0.3)
	pruefe(hexer.zustand == Gegner.Zustand.JAGEN and hexer.position.distance_to(held.position) < weit - 0.5,
			"Ein Hexer außer Reichweite rückt nach, ohne zu zaubern")
	zaubert = await _bis_zauber(hexer, 1.5)
	abstand = hexer.position.distance_to(held.position)
	pruefe(zaubert and abstand <= werte.hexer_zauber_reichweite and abstand > werte.hexer_zauber_reichweite - 0.5,
			"In Reichweite bleibt er stehen und zaubert (Abstand %.1f m bei %.1f m)" % [abstand, werte.hexer_zauber_reichweite])


## In der Ecke kann der Hexer nicht weiter zurück. Erreicht ihn der Held dort,
## schlägt er einen Hieb, zaubern kann er aus der Nähe nicht.
func _teste_hexer_in_der_ecke() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var ecke := Vector3(werte.arena_breite * 0.5 - werte.hexer_radius, 0.0, werte.arena_tiefe * 0.5 - werte.hexer_radius)
	held.position = ecke - Vector3(0.85, 0.0, 0.85)
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, ecke, true)
	var gezaubert: Array[bool] = [false]
	var schlaegt := await warte_bis(func() -> bool:
		gezaubert[0] = gezaubert[0] or hexer.zustand == Gegner.Zustand.ZAUBERN
		return hexer.zustand == Gegner.Zustand.HIEB, 2.0)
	pruefe(schlaegt and hexer.greift_an() and not gezaubert[0], "Ein Hexer in der Ecke schlägt einen Hieb, statt zu zaubern")
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, werte.hexer_hieb_ausholen + 0.2)
	pruefe(_klang_spielt(probe, "hexer_hieb"), "Zum Hieb des Hexers erklingt sein Schwung")
	pruefe(getroffen and is_equal_approx(werte.held_leben - held.leben, werte.hexer_hieb_schaden)
			and werte.hexer_hieb_schaden < werte.hexer_zauber_schaden,
			"Der Hieb des Hexers trifft mit dem Schaden aus den Werten, schwächer als sein Zauber (Schaden %.1f)" % (werte.held_leben - held.leben))


## Tritt der Held während der Wirkzeit hinter eine Säule, hält sie den Zauber
## auf. Die Linie am Boden reicht schon vorher nur bis zur Säule.
func _teste_hexer_deckung() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var saeule: Vector2 = werte.saeulen[1]
	# Schräg vor der Säule sieht der Hexer den Helden.
	held.position = Vector3(saeule.x - 3.0, 0.0, saeule.y + 3.0)
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3(saeule.x + 5.0, 0.0, saeule.y), true)
	var zaubert := await _bis_zauber(hexer)
	held.position = Vector3(saeule.x - 3.0, 0.0, saeule.y)
	await physics_frame
	await physics_frame
	var bis_saeule: float = 5.0 - werte.saeulen_groesse * 0.5
	pruefe(zaubert and hexer.zustand == Gegner.Zustand.ZAUBERN and absf(hexer._anzeige.scale.z - bis_saeule) < 0.05,
			"Tritt der Held während der Wirkzeit hinter eine Säule, reicht die Linie nur bis zur Säule (%.2f m bei %.2f m)" % [
			hexer._anzeige.scale.z, bis_saeule])
	var fertig := await warte_bis(func() -> bool: return hexer.zustand != Gegner.Zustand.ZAUBERN, werte.hexer_wirkzeit + 0.3)
	await warte(0.2)
	pruefe(fertig and hexer.gross_wartet > 0.0 and held.leben == werte.held_leben, "Der Zauber endet an der Säule, der Held bleibt unverletzt")


## Wer im Augenblick des Zaubers ausweicht, bleibt unverletzt.
func _teste_hexer_ausweichen() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var hexer := _hexer_in_reichweite(probe)
	await _bis_zauber(hexer)
	await warte_bis(func() -> bool: return hexer._zeit >= werte.hexer_wirkzeit - 0.1, werte.hexer_wirkzeit)
	Input.action_press("hoch")
	await _klick("ausweichen")
	Input.action_release("hoch")
	var fertig := await warte_bis(func() -> bool: return hexer.zustand != Gegner.Zustand.ZAUBERN, 0.5)
	pruefe(_klang_spielt(probe, "zauber_entladen") and not _klang_spielt(probe, "hexer_abprall")
			and not _klang_spielt(probe, "zauber_einschlag") and not _klang_spielt(probe, "schwer"),
			"Beim Ausweichen hört man die Entladung ohne Einschlag")
	await warte(0.3)
	pruefe(fertig and hexer.gross_wartet > 0.0 and held.leben == werte.held_leben, "Wer im Augenblick des Zaubers ausweicht, bleibt unverletzt")


## Fehlerfall: Mit Werten, die keinen Zauber erlauben, zaubert kein Hexer. Die
## Probe läuft weiter, die Meldung nennt den Wert.
func _teste_hexer_ohne_zauber() -> void:
	var ohne_wirkzeit := KampfWerte.new()
	ohne_wirkzeit.hexer_wirkzeit = 0.0
	var ohne_platz := KampfWerte.new()
	ohne_platz.hexer_zauber_reichweite = ohne_platz.hexer_fluchtabstand
	pruefe(Gegner.pruefe_zauber(KampfWerte.new()).is_empty() and Gegner.pruefe_zauber(ohne_wirkzeit).contains("hexer_wirkzeit")
			and Gegner.pruefe_zauber(ohne_platz).contains("hexer_zauber_reichweite"),
			"Die Werte aus kampf_werte.gd erlauben den Zauber, ohne Wirkzeit oder ohne Platz hinter dem Fluchtabstand nennt die Prüfung den Wert")
	var probe := await _neue_probe(false, ohne_wirkzeit)
	var held := probe.held
	var hexer := _hexer_in_reichweite(probe)
	var gezaubert: Array[bool] = [false]
	await warte_bis(func() -> bool:
		gezaubert[0] = gezaubert[0] or hexer.zustand == Gegner.Zustand.ZAUBERN
		return false, 1.0)
	pruefe(not probe.hexer_zaubert and not gezaubert[0] and held.leben == ohne_wirkzeit.held_leben and hexer.ist_aktiv(),
			"Ohne Wirkzeit zaubert der Hexer nicht, die Probe läuft weiter")
	held.position = hexer.position - Vector3(2.0, 0.0, 0.0)
	await warte(0.4)
	pruefe(hexer.position.distance_to(held.position) > 2.5, "Auch ohne Zauber weicht der Hexer vor dem Helden zurück")


## Der Weg um Säulen, ohne Szene: Frei bleibt er gerade, sonst führt er über
## die Ecke mit dem kürzesten Umweg. Ecken hinter einer Wand zählen nicht.
func _teste_wegpunkt() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	var radius: float = werte.imp_radius
	var aussen: float = werte.saeulen_groesse * 0.5 + radius + werte.saeulen_abstand
	var ziel := Vector2(-4.0, 0.0)
	pruefe(Gegner.wegpunkt(Vector2(4.0, 3.0), Vector2(-4.0, 3.0), radius, werte) == Vector2(-4.0, 3.0)
			and Gegner.wegpunkt(Vector2(4.0, 0.0), Vector2(2.0, 0.0), radius, werte) == Vector2(2.0, 0.0),
			"Ohne Säule im geraden Weg ist der Wegpunkt das Ziel")
	var oben: Vector2 = Gegner.wegpunkt(Vector2(4.0, -0.2), ziel, radius, werte)
	var unten: Vector2 = Gegner.wegpunkt(Vector2(4.0, 0.2), ziel, radius, werte)
	pruefe(oben.is_equal_approx(Vector2(aussen, -aussen)) and unten.is_equal_approx(Vector2(aussen, aussen)),
			"Mit einer Säule im Weg ist er die Ecke auf der Seite des kürzeren Umwegs, mit Radius und saeulen_abstand Abstand (%s und %s)" % [oben, unten])
	pruefe(Gegner.wegpunkt(Vector2(aussen, -aussen), ziel, radius, werte).is_equal_approx(Vector2(-aussen, -aussen))
			and Gegner.wegpunkt(Vector2(-aussen, -aussen), ziel, radius, werte) == ziel,
			"Von der ersten Ecke führt er zur zweiten und von dort zum Ziel")
	var lehnt := Vector2(werte.saeulen_groesse * 0.5 + radius, 0.1)
	pruefe(Gegner.wegpunkt(lehnt, ziel, radius, werte).is_equal_approx(Vector2(aussen, aussen)),
			"Auch wer an der Säule lehnt, bekommt eine Ecke")
	# Zwischen Säule und Wand bleiben 0,5 m, zu wenig für jeden Gegner.
	var an_der_wand := Vector2(0.0, werte.arena_tiefe * 0.5 - werte.saeulen_groesse * 0.5 - 0.5)
	werte.saeulen = [an_der_wand]
	var frei: Vector2 = Gegner.wegpunkt(Vector2(4.0, an_der_wand.y + 0.3), Vector2(-4.0, an_der_wand.y + 0.3), radius, werte)
	pruefe(frei.is_equal_approx(Vector2(aussen, an_der_wand.y - aussen)),
			"Steht die Säule an der Wand, führt er über die freie Seite, auch wenn die andere kürzer wäre (%s)" % frei)
	werte.saeulen = [Vector2.ZERO]
	werte.arena_tiefe = werte.saeulen_groesse + 1.0
	pruefe(Gegner.wegpunkt(Vector2(4.0, 0.0), ziel, radius, werte) == Vector2.INF, "Ist keine Seite frei, ist der Weg versperrt")


func _teste_enge_saeulenwege() -> void:
	var werte := KampfWerte.new()
	var radius: float = werte.brecher_radius
	var sperre: float = werte.saeulen_groesse * 0.5 + radius + werte.saeulen_abstand * 0.5
	werte.saeulen = [Vector2(-1.35, 0), Vector2(1.35, 0)]
	var netz := Saeulenweg.new(werte, radius)
	var start := Vector2(0, -5)
	var weg: PackedVector2Array = netz.route(start, Vector2.ZERO)
	pruefe(not weg.is_empty() and weg[-1].is_equal_approx(Vector2(0, -sperre))
			and netz.gerade_frei(start, weg[-1]),
			"Bei überlappenden Säulensperren führt der Weg zum nächsten freien Randpunkt in Hiebweite")

	werte.saeulen = [Vector2(0, -1.1), Vector2(0, 1.1)]
	netz = Saeulenweg.new(werte, radius)
	for seite: float in [-1.0, 1.0]:
		for x: float in [-0.1, 0.0, 0.1]:
			weg = netz.route(Vector2(4.0 * seite, 0), Vector2(x, 0))
			pruefe(weg.size() == 1 and weg[0].is_equal_approx(Vector2(sperre * seite, 0)),
					"Brecher von x=%.1f läuft direkt zum Rand auf seiner Seite bei Held x=%.1f" % [4.0 * seite, x])

	werte.arena_breite = 7.0
	werte.saeulen = [Vector2(-1.65, 0), Vector2(1.65, 0)]
	netz = Saeulenweg.new(werte, radius)
	start = Vector2(1, -4)
	var ziel := Vector2(1, 4)
	weg = netz.route(start, ziel)
	var begehbar: bool = not weg.is_empty() and weg[-1] == ziel
	var von: Vector2 = start
	for punkt: Vector2 in weg:
		begehbar = begehbar and netz.gerade_frei(von, punkt)
		von = punkt
	pruefe(netz.gerade_frei(Vector2(0, -4), Vector2(0, 4)) and begehbar,
			"Die Wegsuche führt durch die schmale freie Spur zwischen zwei Säulen")


class Wegzaehler extends Saeulenweg:
	var planungen: int = 0
	var zielpruefungen: int = 0

	func _verbinde_ecken(id: int, ort: Vector2) -> void:
		if id == ZIEL:
			zielpruefungen += 1
		super(id, ort)

	func route(von: Vector2, ziel: Vector2, bei_sperre: Callable = Callable()) -> PackedVector2Array:
		planungen += 1
		return super(von, ziel, bei_sperre)


func _teste_hexer_flieht_sofort() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = []
	var probe := await _neue_probe(false, werte)
	var start := Vector3(-2.0, 0.0, 0.0)
	probe.held.position = start + Vector3(werte.hexer_zauber_reichweite + 1.0, 0.0, 0.0)
	var netz := Wegzaehler.new(werte, werte.hexer_radius)
	probe._saeulenwege[werte.hexer_radius] = netz
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, start, true)
	await physics_frame
	var geplanter_weg: bool = netz.planungen == 1 and hexer.position.x > start.x
	var runde: int = hexer._wegrunde
	probe.held.position = hexer.position + Vector3(3.0, 0.0, 0.0)
	var abstand: float = hexer.position.distance_to(probe.held.position)
	await physics_frame
	pruefe(geplanter_weg and hexer._wegrunde == runde and netz.planungen == 2
			and hexer.position.distance_to(probe.held.position) > abstand,
			"Der Hexer wechselt im nächsten Physikschritt von Annäherung zu Flucht, noch in derselben Wegrunde")
	await physics_frame
	pruefe(hexer._wegrunde == runde and netz.planungen == 2,
			"Im selben Laufmodus wartet der Hexer mit der Neuplanung bis zur nächsten Wegrunde")


func _teste_hexer_an_fluchtgrenze() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = []
	var probe := await _neue_probe(false, werte)
	probe.hexer_zaubert = false
	probe.held.position = Vector3.LEFT * werte.hexer_fluchtabstand
	var netz := Wegzaehler.new(werte, werte.hexer_radius)
	probe._saeulenwege[werte.hexer_radius] = netz
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3.ZERO, true)
	var runde: int = -1
	var vorher: int = 0
	var spitze: int = 0
	var wechsel: int = 0
	for schritt: int in 120:
		var modus: Gegner.HexerLaufmodus = hexer._hexer_laufmodus
		var vor_schritt: int = netz.planungen
		probe.held.position.x += 2.0 / 60.0
		await physics_frame
		if modus != hexer._hexer_laufmodus:
			wechsel += 1
		if probe.wegrunde(hexer.weggruppe) != runde:
			runde = probe.wegrunde(hexer.weggruppe)
			vorher = vor_schritt
		spitze = maxi(spitze, netz.planungen - vorher)
	pruefe(wechsel > 12 and hexer.position.x > 3.5 and spitze == 1,
			"Bei 2 m/s plant der Hexer trotz %d Wechseln zwischen Ruhe und Flucht nur einmal je Wegrunde (%d Planungen)" % [wechsel, netz.planungen])


func _teste_gemeinsame_zielverbindungen() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	werte.hexer_radius = werte.imp_radius
	var probe := await _neue_probe(false, werte)
	var klein := Wegzaehler.new(werte, werte.imp_radius)
	probe._saeulenwege[werte.imp_radius] = klein
	var ziel := Vector2(4, 0)
	var oben: Vector2 = klein.wegpunkt(Vector2(-4, -0.5), ziel)
	# Ein individuelles Fluchtziel zwischen den Anfragen zum Helden.
	klein.wegpunkt(Vector2(4, 0), Vector2(-4, 1))
	var unten: Vector2 = probe.saeulenweg(werte.hexer_radius).wegpunkt(Vector2(-4, 0.5), ziel)
	pruefe(klein.zielpruefungen == 2 and oben.y < 0 and unten.y > 0,
			"Imp und Hexer teilen die Zielprüfung auch nach einem Fluchtziel und wählen jeweils ihre eigene freie Seite")
	var breiter: Vector2 = probe.saeulenweg(werte.brecher_radius).wegpunkt(Vector2(-4, 0.5), ziel)
	pruefe(breiter.y > unten.y and klein.zielpruefungen == 2, "Der Brecher verwendet die Ecken für seinen eigenen Radius")
	var neu := Vector2(4, -1.5)
	var weg: PackedVector2Array = klein.route(Vector2(-4, 0.5), neu)
	pruefe(klein.zielpruefungen == 3 and not weg.is_empty() and weg[-1] == neu and weg[0].y < 0,
			"Schon im selben Physikschritt hat ein verschobenes Ziel eigene Verbindungen und eine neue Route")


func _teste_wegtakt() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = []
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(9, 0, 0)
	var netz := Wegzaehler.new(werte, werte.brecher_radius)
	probe._saeulenwege[werte.brecher_radius] = netz
	for i: int in 4:
		probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(-9, 0, -6 + 4 * i), true)
	await warte(0.2)
	# Auch ohne Aktualisierung im Renderprozess muss der Planungstakt weiterlaufen.
	probe.set_process(false)
	var vorher: int = netz.planungen
	var spitze: int = 0
	for i: int in 60:
		probe.held.position.z = sin(i * 0.1) * 2.0
		var vor_schritt: int = netz.planungen
		await physics_frame
		spitze = maxi(spitze, netz.planungen - vor_schritt)
	pruefe(netz.planungen - vorher == 12 and spitze == 1,
			"Vier Verfolger planen auch ohne Render-Updates je dreimal pro Spielsekunde in versetzten Physikschritten (%d Planungen)" % (netz.planungen - vorher))
	probe.held.position.z = 5.0
	await warte(0.35)
	var ziel := Vector2(probe.held.position.x, probe.held.position.z)
	var aktuell: bool = true
	for einer: Gegner in probe.gegner:
		aktuell = aktuell and not einer._route.is_empty() and einer._route[-1] == ziel
	pruefe(aktuell, "Alle vier Gegner folgen spätestens in der nächsten Wegrunde dem versetzten Helden")


func _teste_imp_folgt_laufendem_helden() -> void:
	var normal: float = await _mittlerer_imp_abstand(false)
	var je_bild: float = await _mittlerer_imp_abstand(true)
	pruefe(normal <= je_bild + 0.001,
			"Auf freier Strecke folgt der Imp so dicht wie bei einer Planung je Bild (%.3f m gegenüber %.3f m)" % [normal, je_bild])


func _mittlerer_imp_abstand(plant_je_bild: bool) -> float:
	var werte := KampfWerte.new()
	werte.saeulen = []
	werte.imp_ansturm_ab = werte.imp_angriffsabstand + 1.0
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(0, 0, -8)
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, Vector3(-3.0, 0.0, -8.0), true)
	var abstand: float = 0.0
	for i: int in 150:
		probe.held.position.z += 6.5 / 60.0
		if plant_je_bild:
			imp._wegrunde = -1
		await physics_frame
		abstand += imp.position.distance_to(probe.held.position)
	return abstand / 150.0


func _teste_versperrter_weg() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	werte.arena_tiefe = werte.saeulen_groesse + 1.0
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(-4.0, 0.0, 0.0)
	var start := Vector3(4.0, 0.0, 0.0)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, start, true)
	var meldungen := Meldungen.new()
	OS.add_logger(meldungen)
	await warte(0.2)
	OS.remove_logger(meldungen)
	pruefe(brecher.position.is_equal_approx(start) and not brecher._weg_frei(probe.held.position),
			"Bei versperrtem Weg bleibt der Brecher stehen")
	pruefe(meldungen.zahl("Säule %s" % werte.saeulen[0]) == 1
			and meldungen.zahl("saeulen_abstand %s, Radius %s" % [werte.saeulen_abstand, brecher.radius]) == 1,
			"Der Gegner meldet die blockierende Säule, den Sicherheitsabstand und seinen Radius genau einmal")


## Happy Path: Imp und Brecher, denen eine Säule genau im Weg steht, laufen um
## sie herum und greifen den Helden nach der Zeit des Umwegs an.
func _teste_umgehen() -> void:
	for art: Gegner.Art in [Gegner.Art.IMP, Gegner.Art.BRECHER]:
		var werte := KampfWerte.new()
		# Ohne Ansturm läuft der Imp bis zum Hieb heran.
		werte.imp_ansturm_ab = werte.imp_angriffsabstand + 1.0
		var probe := await _neue_probe(false, werte)
		var held := probe.held
		var saeule: Vector2 = werte.saeulen[1]
		held.position = Vector3(saeule.x - 4.0, 0.0, saeule.y)
		var einer := probe.gegner_erzeugen(art, Vector3(saeule.x + 4.0, 0.0, saeule.y), true)
		var name_der_art: String = "Imp" if art == Gegner.Art.IMP else "Brecher"
		var tempo: float = werte.imp_tempo if art == Gegner.Art.IMP else werte.brecher_tempo
		var bis_angriff: float = werte.imp_hieb_reichweite + werte.held_radius if art == Gegner.Art.IMP else werte.brecher_angriffsabstand
		# Der Umweg über beide Ecken derselben Seite.
		var aussen: float = werte.saeulen_groesse * 0.5 + einer.radius + werte.saeulen_abstand
		var umweg: float = 2.0 * Vector2(4.0 - aussen, aussen).length() + 2.0 * aussen
		var zeit: float = (umweg - bis_angriff) / tempo + 0.3
		var greift_an := await warte_bis(func() -> bool: return einer.greift_an(), zeit)
		pruefe(greift_an and einer.position.x < saeule.x - werte.saeulen_groesse * 0.5 and einer.position.distance_to(held.position) <= bis_angriff + 0.01,
				"%s: Mit einer Säule genau im Weg läuft er um sie herum und greift den Helden an (in höchstens %.1f s für %.1f m Umweg)" % [
				name_der_art, zeit, umweg])


func _teste_brecher_an_der_ersten_ecke() -> void:
	var probe := await _neue_probe(false)
	probe.held.position = Vector3(10.0, 0.0, -3.0)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(2.05, 0.0, -4.75), true)
	var greift_an := await warte_bis(func() -> bool: return brecher.greift_an(), 4.0)
	pruefe(greift_an and brecher.position.distance_to(probe.held.position) <= probe.werte.brecher_angriffsabstand,
			"Auf Höhe der ersten Säulenecke läuft der Brecher zur nächsten weiter und greift den Helden an")


## Fehlerfall: Steht die Säule so nah an der Wand, dass der Brecher dort nicht
## durchpasst, nimmt er die freie Seite, auch wenn die andere kürzer wäre.
func _teste_umgehen_an_der_wand() -> void:
	var werte := KampfWerte.new()
	# Zwischen Säule und Wand bleiben 0,6 m.
	var saeule := Vector2(0.0, werte.arena_tiefe * 0.5 - werte.saeulen_groesse * 0.5 - 0.6)
	werte.saeulen = [saeule]
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	# Beide stehen auf der Wandseite der Säulenmitte.
	held.position = Vector3(-3.5, 0.0, saeule.y + 0.3)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(3.5, 0.0, saeule.y + 0.3), true)
	var aussen: float = werte.saeulen_groesse * 0.5 + brecher.radius + werte.saeulen_abstand
	var umweg: float = 2.0 * Vector2(3.5 - aussen, aussen + 0.3).length() + 2.0 * aussen
	var zeit: float = (umweg - werte.brecher_angriffsabstand) / werte.brecher_tempo + 0.3
	var kleinstes_z: Array[float] = [brecher.position.z]
	var greift_an := await warte_bis(func() -> bool:
		kleinstes_z[0] = minf(kleinstes_z[0], brecher.position.z)
		return brecher.greift_an(), zeit)
	pruefe(greift_an and kleinstes_z[0] < saeule.y - werte.saeulen_groesse * 0.5 and brecher.position.x < saeule.x - werte.saeulen_groesse * 0.5,
			"Steht die Säule an der Wand, läuft der Brecher über die freie Seite und greift den Helden an (in höchstens %.1f s)" % zeit)


func _teste_saeulenreihe() -> void:
	var werte := KampfWerte.new()
	# Die Lücken zwischen den Säulen sind für den Brecher zu schmal.
	werte.saeulen = [Vector2.ZERO, Vector2(0.0, -2.7), Vector2(0.0, 2.7)]
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(4.0, 0.0, 0.0)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(-4.0, 0.0, 0.0), true)
	var greift_an := await warte_bis(func() -> bool: return brecher.greift_an(), 7.0)
	pruefe(greift_an and brecher.position.x > 0.0, "Der Brecher umläuft die ganze Säulenreihe und erreicht den Helden")
	werte.saeulen = [Vector2(7.0, 4.0)]
	probe.baue_raum_neu()
	var ziel := Vector2(4.0, 0.0)
	pruefe(probe.saeulenweg(brecher.radius).wegpunkt(Vector2(-4.0, 0.0), ziel) == ziel,
			"Nach einem Raumwechsel ist der Weg an der Stelle der früheren Säulenreihe wieder frei")


func _teste_brecher_in_schmaler_spur() -> void:
	var werte := KampfWerte.new()
	werte.arena_breite = 7.0
	werte.saeulen = [Vector2(-1.65, 0), Vector2(1.65, 0)]
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(1, 0, 4)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(1, 0, -4), true)
	brecher.gross_wartet = 6.0
	var greift_an: bool = await warte_bis(func() -> bool: return brecher.greift_an(), 6.0)
	var sperre: float = werte.saeulen_groesse * 0.5 + brecher.radius + werte.saeulen_abstand * 0.5
	pruefe(greift_an and brecher.position.z > sperre,
			"Der Brecher durchquert die schmale freie Spur und greift an (Ende %s)" % brecher.position)


func _teste_ueberlappende_sperren() -> void:
	var werte := KampfWerte.new()
	werte.arena_breite = 7.0
	werte.saeulen = [Vector2(-1.35, 0), Vector2(1.35, 0)]
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(0, 0, -0.2)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(0, 0, 5), true)
	brecher.gross_wartet = 6.0
	var angriff: bool = await warte_bis(func() -> bool: return brecher.greift_an(), 5.0)
	pruefe(angriff and brecher.position.z > 0.0,
			"Bei unerreichbarem Zielrand greift der Brecher von der erreichbaren Seite an")

	werte = KampfWerte.new()
	werte.saeulen = [Vector2(-1.5, 0), Vector2(1.5, 0)]
	probe = await _neue_probe(false, werte)
	probe.held.position = Vector3(1, 0, 4)
	brecher = probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3.ZERO, true)
	brecher.gross_wartet = 6.0
	angriff = await warte_bis(func() -> bool: return brecher.greift_an(), 5.0)
	pruefe(angriff and brecher.position.z > 1.6,
			"Der Brecher verlässt beide Sperren zwischen den Säulen und erreicht den Helden")

	# Die Säule sperrt den Raum in voller Breite. Ecken gibt es keine, der
	# fernere Nordrand ist nur auf gerader Strecke erreichbar.
	werte = KampfWerte.new()
	werte.arena_breite = 4.2
	werte.saeulen = [Vector2.ZERO]
	var nordrand := Vector2(1.2, werte.saeulen_groesse * 0.5 + werte.brecher_radius + werte.saeulen_abstand * 0.5)
	var weg: PackedVector2Array = Saeulenweg.new(werte, werte.brecher_radius).route(Vector2(1.2, 5), Vector2(1.2, -0.2))
	probe = await _neue_probe(false, werte)
	probe.held.position = Vector3(1.2, 0, -0.2)
	brecher = probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(1.2, 0, 5), true)
	angriff = await warte_bis(func() -> bool: return brecher.greift_an(), 5.0)
	pruefe(weg.size() == 1 and weg[0].is_equal_approx(nordrand) and angriff and brecher.position.z >= nordrand.y - 0.01,
			"Ist nur der fernere Zielrand gerade erreichbar, rückt der Brecher bis dorthin vor und greift an (Weg %s)" % weg)

	# Vom Start aus führt jede gerade Strecke zu einer Kante auf eine der
	# beiden Säulen zu. Frei ist nur ein schräger Ausstieg von der Fläche weg.
	werte = KampfWerte.new()
	werte.saeulen = [Vector2.ZERO, Vector2(2.3, -2.75)]
	probe = await _neue_probe(false, werte)
	probe.held.position = Vector3(4, 0, 5)
	brecher = probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(0.95, 0, -1.55), true)
	brecher.gross_wartet = 6.0
	angriff = await warte_bis(func() -> bool: return brecher.greift_an(), 6.0)
	pruefe(angriff, "Zwischen überlappenden Sperren findet der Brecher einen schrägen Ausstieg und erreicht den Helden (Ende %s)" % brecher.position)


func _teste_ansturm_vor_saeule() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(-1.7, 0.0, 0.0)
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, Vector3(2.0, 0.0, 0.0), true)
	imp._abklingzeit = 0.0
	var verfrueht: Array[bool] = [false]
	var trifft := await warte_bis(func() -> bool:
		if imp.zustand == Gegner.Zustand.ANKUENDIGEN and not imp._hindernis_zum(probe.held).is_empty():
			verfrueht[0] = true
		return probe.held.leben < werte.held_leben, 4.0)
	pruefe(trifft and not verfrueht[0], "Der Imp umläuft die Deckung vor seinem Angriff und trifft den Helden")


func _teste_ansturm_bei_held_an_saeule() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3.LEFT * (werte.saeulen_groesse * 0.5 + werte.held_radius)
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, probe.held.position + Vector3.LEFT * 3.8, true)
	imp._abklingzeit = 0.0
	await physics_frame
	pruefe(imp.zustand == Gegner.Zustand.ANKUENDIGEN,
			"Der Imp stürmt aus 3,8 m an, wenn der Held mit dem Rücken an der Säule steht")


func _teste_ansturm_mit_hindernis_hinter_held() -> void:
	for mit_saeule: bool in [true, false]:
		var werte := KampfWerte.new()
		werte.saeulen = []
		if mit_saeule:
			werte.saeulen.append(Vector2.ZERO)
		var probe := await _neue_probe(false, werte)
		var held_x: float = -werte.saeulen_groesse * 0.5 - 1.1 if mit_saeule else werte.arena_breite * 0.5 - 0.8
		probe.held.position = Vector3(held_x, 0, 0)
		var imp := probe.gegner_erzeugen(Gegner.Art.IMP, probe.held.position + Vector3.LEFT * 4.0, true)
		imp._abklingzeit = 0.0
		var freie_bahn: bool = imp._weg_frei(probe.held.position) \
				and not imp._weg_frei(imp.position + Vector3.RIGHT * werte.imp_sprung_weite)
		var ansturm: bool = await warte_bis(func() -> bool:
			return imp.zustand == Gegner.Zustand.ANKUENDIGEN, 0.2)
		pruefe(freie_bahn and ansturm, "Der Imp kündigt den Ansturm an, wenn %s erst hinter dem Helden liegt" %
				("die Säule" if mit_saeule else "die Wand"))


func _teste_gedraenge_an_saeule() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	var probe := await _neue_probe(false, werte)
	probe.rng.seed = 713
	probe.held.position = Vector3(1.62, 0.0, -4.6)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(1.62, 0.0, 1.6), true)
	var nachbar := probe.gegner_erzeugen(Gegner.Art.IMP, Vector3(2.85, 0.0, 0.2), true)
	nachbar.set_physics_process(false)
	var min_x: Array[float] = [brecher.position.x]
	var greift_an := await warte_bis(func() -> bool:
		min_x[0] = minf(min_x[0], brecher.position.x)
		return brecher.greift_an(), 3.0)
	var sperre: float = werte.saeulen_groesse * 0.5 + brecher.radius + werte.saeulen_abstand * 0.5
	pruefe(greift_an and min_x[0] >= sperre - 0.01, "Beim Vorbeilaufen hält der Brecher auch neben einem anderen Gegner Abstand zur Säule (x = %.2f)" % min_x[0])

	# Jetzt belegt der Imp den geplanten Weg direkt neben der Säule.
	brecher.position = Vector3(1.62, 0.0, 3.8)
	brecher.zustand = Gegner.Zustand.JAGEN
	nachbar.position.x = brecher.position.x
	await _pruefe_besetzten_durchgang(brecher, nachbar, sperre)


func _teste_brecher_vor_besetztem_durchgang() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	var probe := await _neue_probe(false, werte)
	probe.held.position = Vector3(1.62, 0.0, -5.0)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, Vector3(1.62, 0.0, 3.8), true)
	var nachbar := probe.gegner_erzeugen(Gegner.Art.IMP, Vector3(1.90, 0.0, 1.10), true)
	nachbar.set_physics_process(false)
	var sperre: float = werte.saeulen_groesse * 0.5 + brecher.radius + werte.saeulen_abstand * 0.5
	await _pruefe_besetzten_durchgang(brecher, nachbar, sperre)


func _pruefe_besetzten_durchgang(brecher: Gegner, nachbar: Gegner, sperre: float) -> void:
	var vorher: Vector3 = brecher.position
	var abstand: float = INF
	var kreuzung: float = -INF
	for i: int in 361:
		var ort: Vector3 = brecher.position
		abstand = minf(abstand, maxf(absf(ort.x), absf(ort.z)))
		if vorher.z > nachbar.position.z and ort.z <= nachbar.position.z:
			var anteil: float = inverse_lerp(vorher.z, ort.z, nachbar.position.z)
			kreuzung = lerpf(vorher.x, ort.x, anteil)
		if brecher.greift_an() or i == 360:
			break
		vorher = ort
		await physics_frame
	pruefe(brecher.greift_an() and brecher.position.z < -1.0 and abstand >= sperre - 0.002
			and (kreuzung <= -sperre + 0.002 or kreuzung > nachbar.position.x) and is_finite(kreuzung),
			"Der Brecher passiert den Imp bei %s mit Säulenabstand %.3f m und greift binnen 6 s an (Kreuzung x = %.3f, Ende %s)" %
			[nachbar.position, abstand, kreuzung, brecher.position])


## Der zweite Körper versperrt auch den seitlichen Schritt. Erst schräg
## zurück kann der Brecher die Gruppe außen umrunden.
func _teste_brecher_in_engstelle() -> void:
	var werte := KampfWerte.new()
	werte.saeulen = [Vector2.ZERO]
	var probe := await _neue_probe(false, werte)
	probe.rng.seed = 713
	probe.held.position = Vector3(1.62, 0.0, -5.0)
	var start := Vector3(1.62, 0.0, 0.6)
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, start, true)
	for versatz: Vector3 in [Vector3(0.0, 0.0, -1.23), Vector3(1.17, 0.0, -0.35)]:
		var imp := probe.gegner_erzeugen(Gegner.Art.IMP, start + versatz, true)
		imp.set_physics_process(false)
	var greift_an := await warte_bis(func() -> bool: return brecher.greift_an(), 7.0)
	pruefe(greift_an and brecher.position.z < 0.0, "Ein Brecher verlässt die von zwei Imps besetzte Engstelle an der Säule und erreicht den Helden")


## Ein Hexer in Reichweite hinter einer Säule zaubert nicht. Er sucht einen
## Platz mit freier Sicht und zaubert erst dort.
func _teste_hexer_sucht_sicht() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var saeule: Vector2 = werte.saeulen[1]
	held.position = Vector3(saeule.x - 4.0, 0.0, saeule.y)
	var start := Vector3(saeule.x + 4.5, 0.0, saeule.y)
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, start, true)
	var gezaubert: Array[bool] = [false]
	await warte_bis(func() -> bool:
		gezaubert[0] = gezaubert[0] or hexer.zustand == Gegner.Zustand.ZAUBERN
		return false, 0.2)
	pruefe(not gezaubert[0] and hexer.rolle() == "laufen" and hexer.position.distance_to(start) > 0.3,
			"Ein Hexer in Reichweite hinter einer Säule zaubert nicht, er läuft los")
	var zaubert := await _bis_zauber(hexer, 2.0)
	var abstand: float = hexer.position.distance_to(held.position)
	pruefe(zaubert and is_equal_approx(hexer._anzeige.scale.z, abstand)
			and abstand >= werte.hexer_fluchtabstand and abstand <= werte.hexer_zauber_reichweite,
			"Er zaubert erst mit freier Sicht, zwischen Fluchtabstand und Reichweite (Abstand %.1f m, Linie %.1f m)" % [abstand, hexer._anzeige.scale.z])
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, werte.hexer_wirkzeit + 0.2)
	pruefe(getroffen and is_equal_approx(werte.held_leben - held.leben, werte.hexer_zauber_schaden), "Von dort trifft der Zauber")


func _teste_hexer_sucht_sicht_an_der_wand() -> void:
	var probe := await _neue_probe(false)
	probe.held.position = Vector3(7.12, 0.0, 4.0)
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3(0.85, 0.0, 4.2), true)
	var zaubert := await _bis_zauber(hexer, 6.0)
	var abstand: float = hexer.position.distance_to(probe.held.position)
	pruefe(zaubert and is_equal_approx(hexer._anzeige.scale.z, abstand)
			and abstand >= probe.werte.hexer_fluchtabstand and abstand <= probe.werte.hexer_zauber_reichweite,
			"Bei der Platzsuche an der Wand findet der Hexer freie Sicht und zaubert in Reichweite")


## Ein Hexer, der beim Zurückweichen eine Säule im Rücken hat, läuft um sie
## herum bis hinter den Fluchtabstand.
func _teste_hexer_weicht_um_saeule() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var saeule: Vector2 = werte.saeulen[1]
	held.position = Vector3(saeule.x - 4.0, 0.0, saeule.y)
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3(saeule.x - 1.4, 0.0, saeule.y), true)
	var weit_genug := await warte_bis(func() -> bool:
		return hexer.position.distance_to(held.position) >= werte.hexer_fluchtabstand, 1.6)
	pruefe(weit_genug and hexer.position.x > saeule.x and held.leben == werte.held_leben,
			"Ein Hexer mit einer Säule im Rücken weicht um sie herum bis hinter den Fluchtabstand (Abstand %.1f m)" % hexer.position.distance_to(held.position))
	pruefe(await _bis_zauber(hexer, 0.5), "Von dort sieht er den Helden und zaubert")


func _teste_hexer_fluchtziel_in_saeule() -> void:
	var probe := await _neue_probe(false)
	probe.held.position = Vector3(-1.05, 0.0, -3.0)
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3(3.0, 0.0, -3.0), true)
	var zaubert := await _bis_zauber(hexer, 3.0)
	pruefe(zaubert and hexer.position.distance_to(probe.held.position) >= probe.werte.hexer_fluchtabstand,
			"Liegt sein Fluchtziel in der Säule, weicht der Hexer um sie herum bis zum Fluchtabstand und zaubert")


## Effekte der Probe in einer Gruppe, etwa KampfProbe.GRUPPE_STRAHL.
func _effekte(probe: KampfProbe, gruppe: StringName) -> Array[Node3D]:
	var gefunden: Array[Node3D] = []
	for kind: Node in probe.get_children():
		if kind.is_in_group(gruppe):
			gefunden.append(kind as Node3D)
	return gefunden


## Spielt gerade ein Spieler der Probe diesen Klang?
func _klang_spielt(probe: KampfProbe, name_klang: String) -> bool:
	for spieler: AudioStreamPlayer in probe.geraeusche._spieler:
		if spieler.playing and spieler.stream == probe.geraeusche._klaenge[name_klang]:
			return true
	return false


## Anfang und Ende eines Strahls. Sein Netz ist ein Zylinder entlang seiner
## Y-Achse.
func _strahl_enden(strahl: Node3D) -> Array[Vector3]:
	var netz := (strahl as MeshInstance3D).mesh as CylinderMesh
	var halb: Vector3 = strahl.global_basis.y.normalized() * netz.height * 0.5
	return [strahl.global_position - halb, strahl.global_position + halb]


## Der Zauber zeigt sich: Beim Wirken wächst die Kugel am Hexer, und der Klang
## des Wirkens spielt. Am Ende reicht ein Strahl von dort bis zum Helden, mit
## Einschlag und dem Klang des Entladens.
func _teste_zauber_treffer() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var hexer := _hexer_in_reichweite(probe)
	pruefe(not hexer._zauber_effekt.visible and not hexer._wirken_klang.playing, "Vor dem Zauber zeigt der Hexer keinen Effekt, und kein Klang spielt")
	await _bis_zauber(hexer)
	await physics_frame
	var klein: float = hexer._zauberkugel.scale.x
	var schwach: float = hexer._feuerschein.light_energy
	var tief: float = hexer._wirken_klang.pitch_scale
	var laut: float = hexer._wirken_klang.volume_db
	var hand: Vector3 = hexer._zauber_effekt.global_position - hexer.global_position
	pruefe(hexer._zauber_effekt.visible and hexer._zauber_sog.emitting and hexer._wirken_klang.playing and hand.y > 0.5 and hand.length() < 2.0,
			"Mit dem Zauber beginnen der Effekt am Hexer und der Klang des Wirkens")
	await warte(werte.hexer_wirkzeit * 0.5)
	var halb: float = hexer._zauberkugel.scale.x
	await warte(werte.hexer_wirkzeit * 0.4)
	var gross: float = hexer._zauberkugel.scale.x
	pruefe(hexer._feuerschein.is_visible_in_tree() and hexer._feuerschein.light_energy > schwach
			and hexer._feuerschein.global_position.is_equal_approx(hexer._zauber_effekt.global_position)
			and hexer._feuerschein.light_color.r > hexer._feuerschein.light_color.g,
			"Der rote Feuerschein folgt der Kugel und wird beim Wirken stärker")
	pruefe(klein < halb and halb < gross and hexer._zauber_effekt.visible and _effekte(probe, KampfProbe.GRUPPE_STRAHL).is_empty(),
			"Über die Wirkzeit wächst die Kugel, ein Strahl erscheint noch nicht (Größe %.2f, %.2f, %.2f)" % [klein, halb, gross])
	pruefe(hexer._wirken_klang.playing and tief < hexer._wirken_klang.pitch_scale,
			"Der Klang des Wirkens spielt weiter und steigt in der Tonhöhe (%.2f, %.2f)" % [tief, hexer._wirken_klang.pitch_scale])
	hexer._wirken_klang.stop()
	hexer._wirken_klang.finished.emit()
	pruefe(hexer._wirken_klang.playing, "Endet der Klang des Wirkens vor der Wirkzeit, beginnt er von vorn")
	await warte_bis(func() -> bool: return hexer._zeit >= werte.hexer_wirkzeit * 0.96, 0.25)
	pruefe(hexer._wirken_klang.playing and hexer._wirken_klang.volume_db < laut - 15.0
			and _effekte(probe, KampfProbe.GRUPPE_STRAHL).is_empty() and not _klang_spielt(probe, "zauber_entladen"),
			"Kurz vor dem Strahl wird die Beschwörung leise, ohne dass der Zauber vorzeitig losgeht")
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, werte.hexer_wirkzeit * 0.1 + 0.2)
	var strahlen := _effekte(probe, KampfProbe.GRUPPE_STRAHL)
	var einschlaege := _effekte(probe, KampfProbe.GRUPPE_EINSCHLAG)
	pruefe(not hexer._feuerschein.is_visible_in_tree() and not hexer._anzeige_fuellung.visible,
			"Mit der Entladung erlöschen der Feuerschein und die Linie")
	pruefe(getroffen and strahlen.size() == 1 and einschlaege.size() == 1 and _klang_spielt(probe, "zauber_entladen"),
			"Am Ende der Wirkzeit erscheinen ein Strahl und ein Einschlag, und der Klang des Entladens spielt")
	pruefe(_klang_spielt(probe, "zauber_einschlag") and not _klang_spielt(probe, "schwer")
			and not _klang_spielt(probe, "hexer_abprall"),
			"Trifft der Zauber, hört man den Stahlpanzer ohne zusätzlichen schweren Treffer oder Abprall")
	if strahlen.size() == 1 and einschlaege.size() == 1:
		var enden := _strahl_enden(strahlen[0])
		var ziel: Vector3 = held.position + Vector3(0.0, Gegner.ZAUBER_HOEHE, 0.0)
		pruefe(enden[0].distance_to(hexer._zauber_effekt.global_position) < 0.01 and enden[1].distance_to(ziel) < 0.3
				and einschlaege[0].global_position.distance_to(enden[1]) < 0.01,
				"Der Strahl reicht vom Effekt am Hexer bis zum Helden, an seinem Ende sitzt der Einschlag")
	pruefe(not hexer._zauber_effekt.visible and not hexer._wirken_klang.playing and _effekte(probe, KampfProbe.GRUPPE_ABPRALL).is_empty()
			and _effekte(probe, KampfProbe.GRUPPE_VERPUFFEN).is_empty() and is_equal_approx(werte.held_leben - held.leben, werte.hexer_zauber_schaden),
			"Nach dem Treffer enden Effekt und Klang des Wirkens, der Held nimmt den Schaden aus den Werten")
	await warte(0.5 + werte.trefferstopp_held)
	pruefe(_effekte(probe, KampfProbe.GRUPPE_STRAHL).is_empty() and _effekte(probe, KampfProbe.GRUPPE_EINSCHLAG).is_empty(),
			"Strahl und Einschlag verschwinden nach kurzer Zeit")


## Hält eine Säule den Zauber auf, enden Strahl und Einschlag an ihr.
func _teste_zauber_deckung() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var saeule: Vector2 = werte.saeulen[1]
	held.position = Vector3(saeule.x - 3.0, 0.0, saeule.y + 3.0)
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3(saeule.x + 5.0, 0.0, saeule.y), true)
	await _bis_zauber(hexer)
	held.position = Vector3(saeule.x - 3.0, 0.0, saeule.y)
	var fertig := await warte_bis(func() -> bool: return hexer.zustand != Gegner.Zustand.ZAUBERN, werte.hexer_wirkzeit + 0.3)
	var strahlen := _effekte(probe, KampfProbe.GRUPPE_STRAHL)
	var abpraller := _effekte(probe, KampfProbe.GRUPPE_ABPRALL)
	pruefe(fertig and strahlen.size() == 1 and abpraller.size() == 1 and _effekte(probe, KampfProbe.GRUPPE_EINSCHLAG).is_empty()
			and _klang_spielt(probe, "zauber_entladen"),
			"Hält eine Säule den Zauber auf, erscheinen Strahl und Abprall, aber kein Einschlag am Helden")
	pruefe(_klang_spielt(probe, "hexer_abprall") and not _klang_spielt(probe, "zauber_einschlag")
			and not _klang_spielt(probe, "schwer"),
			"An der Säule erklingt Stein, der Trefferklang des Helden bleibt aus")
	if strahlen.size() == 1 and abpraller.size() == 1:
		var flaeche := Vector3(saeule.x + werte.saeulen_groesse * 0.5, Gegner.ZAUBER_HOEHE, saeule.y)
		var ende: Vector3 = _strahl_enden(strahlen[0])[1]
		pruefe(ende.distance_to(flaeche) < 0.05 and abpraller[0].global_position.distance_to(flaeche) < 0.1,
				"Strahl und Abprall enden an der Fläche der Säule (Abstand %.2f m)" % ende.distance_to(flaeche))
	await warte(0.2)
	pruefe(held.leben == werte.held_leben, "Hinter der Säule bleibt der Held unverletzt")


## Bricht ein Treffer den Zauber ab, verpufft er sichtbar und hörbar. Strahl,
## Einschlag und der Klang des Entladens bleiben aus.
func _teste_zauber_abbruch() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var hexer := _hexer_in_reichweite(probe)
	await _bis_zauber(hexer)
	await warte(werte.hexer_wirkzeit * 0.8)
	var hand: Vector3 = hexer._zauber_effekt.global_position
	hexer.nimm_treffer(1.0, Vector3.RIGHT, 0.0, 0)
	var verpufft := _effekte(probe, KampfProbe.GRUPPE_VERPUFFEN)
	pruefe(verpufft.size() == 1 and verpufft[0].global_position.distance_to(hand) < 0.01 and _klang_spielt(probe, "zauber_abbruch"),
			"Bricht ein Treffer den Zauber ab, verpufft er am Hexer, und der Klang des Abbruchs spielt")
	pruefe(not hexer._zauber_effekt.visible and not hexer._zauber_sog.emitting and not hexer._wirken_klang.playing
			and not hexer._feuerschein.is_visible_in_tree() and not hexer._anzeige_fuellung.visible,
			"Mit dem Abbruch enden Effekt und Klang des Wirkens")
	# Über das Ende der abgebrochenen Wirkzeit hinaus.
	var entladen: Array[bool] = [false]
	await warte_bis(func() -> bool:
		entladen[0] = (entladen[0] or not _effekte(probe, KampfProbe.GRUPPE_STRAHL).is_empty()
				or not _effekte(probe, KampfProbe.GRUPPE_EINSCHLAG).is_empty() or _klang_spielt(probe, "zauber_entladen"))
		return false, werte.hexer_wirkzeit * 0.2 + 0.3)
	pruefe(not entladen[0] and held.leben == werte.held_leben, "Nach dem Abbruch erscheinen weder Strahl noch Einschlag, und kein Entladen erklingt")
	# Auch ein tödlicher Treffer lässt den Zauber verpuffen.
	await _bis_zauber(hexer, werte.hexer_taumeln + 0.5)
	await warte(0.3)
	hexer.nimm_treffer(hexer.leben, Vector3.RIGHT, 0.0, 0)
	pruefe(hexer.zustand == Gegner.Zustand.TOT and _effekte(probe, KampfProbe.GRUPPE_VERPUFFEN).size() == 1
			and not hexer._zauber_effekt.visible and not hexer._wirken_klang.playing,
			"Stirbt der Hexer im Zauber, verpufft er ebenso")
	pruefe(_klang_spielt(probe, "hexer_tod") and _klang_spielt(probe, "zauber_abbruch")
			and not _klang_spielt(probe, "hexer_schmerz"), "Beim Tod im Zauber hört man Abbruch und Tod ohne zusätzlichen Schmerzlaut")


func _teste_hexer_klaenge(nur_platzhalter: bool) -> void:
	var werte := KampfWerte.new()
	if nur_platzhalter:
		werte.geraeusch_dateien.clear()
	var probe := await _neue_probe(false, werte)
	var klaenge := probe.geraeusche._klaenge
	if nur_platzhalter:
		for schluessel: String in ["hexer_abprall", "hexer_hieb", "hexer_schmerz", "hexer_tod"]:
			pruefe(klaenge.values().count(klaenge[schluessel]) == 1, "Eigener Platzhalter für " + schluessel)
	var links := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3.LEFT * 8.0, true)
	var rechts := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3.RIGHT * 8.0, true)
	await _bis_zauber(links)
	await _bis_zauber(rechts)
	pruefe(links._wirken_klang.playing and rechts._wirken_klang.playing
			and links._wirken_klang.global_position.x < 0 and rechts._wirken_klang.global_position.x > 0,
			"Beide Beschwörungen spielen gleichzeitig am Ort ihres Hexers")
	var stimmen: Array[AudioStream] = [links._wirken_klang.stream, rechts._wirken_klang.stream]
	var gemeinsam_db: float = rechts._wirken_klang.volume_db
	links.nimm_treffer(1.0, Vector3.RIGHT, 0.0, 0)
	pruefe(not links._wirken_klang.playing and rechts._wirken_klang.playing,
			"Ein Abbruch beendet nur die eigene Beschwörung")
	await physics_frame
	await physics_frame
	pruefe(absf(rechts._wirken_klang.volume_db - gemeinsam_db - 3.0) < 0.1,
			"Zwei Hexer teilen den Pegel, nach dem Abbruch gewinnt der zweite rund 3 dB zurück")
	await _bis_zauber(links, probe.werte.hexer_taumeln + 0.5)
	stimmen.append(links._wirken_klang.stream)
	pruefe(stimmen[0] != stimmen[1] and stimmen[0] != stimmen[2] and stimmen[1] != stimmen[2],
			"Drei aufeinanderfolgende Beschwörungen spielen drei verschiedene Streams")
	for klang: String in Geraeusche.WIRKEN:
		pruefe(klaenge[klang] in stimmen, "In drei Beschwörungen spielt auch " + klang)
	var vorher: int = probe.geraeusche._naechster
	for i: int in 5:
		probe.geraeusche.spiele("zauber_entladen")
	pruefe(probe.geraeusche._naechster == (vorher + 1) % Geraeusche.SPIELER_ANZAHL,
			"Fünf gleichzeitige Entladungen belegen nur einen Spieler")
	var neu := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3.FORWARD * 4.0, true)
	var zufallsstand: int = probe.rng.state
	neu.nimm_treffer(1.0, Vector3.RIGHT, 0.0, 0)
	pruefe(_klang_spielt(probe, "hexer_schmerz") and probe.rng.state == zufallsstand,
			"Ein Treffer außerhalb des Zaubers löst den Schmerzlaut aus und lässt den Kampfzufall unverändert")


func _teste_hexer_pegel() -> void:
	var probe := await _neue_probe(false)
	var ton := probe.geraeusche
	for klang: String in ["zauber_entladen", "zauber_abbruch", "hexer_hieb"]:
		var leise: float = -6.0 if klang == "zauber_entladen" else -3.0
		for leise_zuerst: bool in [true, false]:
			await physics_frame
			var vorher: int = ton._naechster
			ton.spiele(klang, 1.0, leise if leise_zuerst else 0.0)
			var spieler: AudioStreamPlayer = ton._spieler[vorher]
			var erster_pegel: float = probe.werte.lautstaerke_db + (leise if leise_zuerst else 0.0)
			pruefe(is_equal_approx(spieler.volume_db, erster_pegel), "%s startet mit dem angeforderten Pegel %.1f dB" % [klang, erster_pegel])
			var tonhoehe: float = spieler.pitch_scale
			ton.spiele(klang, 1.0, 0.0 if leise_zuerst else leise)
			pruefe(ton._naechster == (vorher + 1) % Geraeusche.SPIELER_ANZAHL
					and spieler.playing and spieler.stream == ton._klaenge[klang]
					and spieler.pitch_scale == tonhoehe and is_equal_approx(spieler.volume_db, probe.werte.lautstaerke_db),
					"%s spielt im selben Schritt einmal mit dem höheren Pegel (%s zuerst)" % [klang, "leise" if leise_zuerst else "laut"])
	await physics_frame
	var index: int = ton._naechster
	ton.spiele("zauber_entladen", 1.0, -6.0)
	ton.spiele("hexer_abprall")
	ton.spiele("zauber_entladen", 1.0, -6.0)
	pruefe(ton._naechster == (index + 2) % Geraeusche.SPIELER_ANZAHL
			and is_equal_approx(ton._spieler[index].volume_db, probe.werte.lautstaerke_db - 6.0),
			"Zwei Treffer an der Säule teilen sich eine leise Entladung, der Abprall spielt getrennt")


## Fehlerfall: Fehlt die Datei eines Klangs, nennt eine Meldung den Pfad, und
## der Platzhalter spielt.
func _teste_zauber_klang_fehlt() -> void:
	var werte := KampfWerte.new()
	var pfad: String = "res://assets/geraeusche/gibt_es_nicht.ogg"
	werte.geraeusch_dateien["zauber_abbruch"] = pfad
	var meldungen := Meldungen.new()
	OS.add_logger(meldungen)
	var probe := await _neue_probe(false, werte)
	OS.remove_logger(meldungen)
	pruefe(meldungen.zahl("zauber_abbruch") == 1 and meldungen.zahl(pfad) >= 1,
			"Fehlt die Datei eines Klangs, nennt eine Meldung Klang und Pfad")
	var hexer := _hexer_in_reichweite(probe)
	await _bis_zauber(hexer)
	hexer.nimm_treffer(1.0, Vector3.RIGHT, 0.0, 0)
	pruefe(probe.geraeusche._klaenge["zauber_abbruch"] is AudioStreamWAV and _klang_spielt(probe, "zauber_abbruch"),
			"Ohne die Datei spielt der Platzhalter, den der Code erzeugt")
	var unbekannt := KampfWerte.new()
	unbekannt.geraeusch_dateien["zauber_gibt_es_nicht"] = ""
	OS.add_logger(meldungen)
	await _neue_probe(false, unbekannt)
	OS.remove_logger(meldungen)
	pruefe(meldungen.zahl("zauber_gibt_es_nicht") == 1, "Ein unbekannter Klang in den Werten erscheint als Meldung")


## Ohne Figur sammelt sich der Zauber vor dem Hexer. Mit Figur sitzt er vor
## der Hand aus hexer_zauber_hand. Fehlt der Knochen, nennt eine Meldung ihn
## einmal, der Hexer bleibt eine Figur, und der Zauber sammelt sich vor ihm.
func _teste_zauberhand() -> void:
	var vorn := Vector3(0.0, Gegner.ZAUBER_HOEHE, -0.6)
	var grund := KampfWerte.new()
	grund.hexer_figur = ""
	var probe := await _neue_probe(false, grund)
	var hexer := _hexer_in_reichweite(probe)
	await _bis_zauber(hexer)
	await warte(0.3)
	pruefe(hexer._zauberhand < 0 and _zauber_ort(hexer).distance_to(vorn) < 0.01, "Ohne Figur sammelt sich der Zauber vor dem Hexer")
	var werte := KampfWerte.new()
	if not _figur_da(werte, Gegner.Art.HEXER):
		return
	probe = await _neue_probe(false, werte)
	hexer = _hexer_in_reichweite(probe)
	await _bis_zauber(hexer)
	await warte(0.3)
	var skelett: Skeleton3D = hexer.figur.skelett
	var hand: Vector3 = skelett.global_transform * skelett.get_bone_global_pose(skelett.find_bone(werte.hexer_zauber_hand)).origin
	var abstand: float = hexer._zauber_effekt.global_position.distance_to(hand)
	pruefe(hexer._zauberhand >= 0 and absf(abstand - Gegner.KUGEL_VOR_DER_HAND) < 0.05 and _zauber_ort(hexer).distance_to(vorn) > 0.3,
			"Mit Figur sitzt der Zauber vor der Hand aus hexer_zauber_hand (%.2f m vor dem Handgelenk)" % abstand)

	var falsch := KampfWerte.new()
	falsch.hexer_zauber_hand = "GibtEsNicht"
	var meldungen := Meldungen.new()
	OS.add_logger(meldungen)
	probe = await _neue_probe(false, falsch)
	hexer = _hexer_in_reichweite(probe)
	var zweiter := probe.gegner_erzeugen(Gegner.Art.HEXER, probe.held.position - Vector3(9.0, 0.0, 0.0), true)
	OS.remove_logger(meldungen)
	pruefe(meldungen.zahl("GibtEsNicht") == 1 and hexer.figur != null and zweiter.figur != null and hexer._zauberhand < 0,
			"Fehlt der Knochen der Zauberhand, nennt eine Meldung ihn einmal, jeder Hexer bleibt eine Figur")
	var zaubert := await _bis_zauber(hexer)
	await warte(0.3)
	pruefe(zaubert and _zauber_ort(hexer).distance_to(vorn) < 0.01, "Ohne den Knochen sammelt sich der Zauber vor dem Hexer")


## Ort des Effekts am Hexer, aus dessen Sicht.
func _zauber_ort(hexer: Gegner) -> Vector3:
	return hexer.global_transform.affine_inverse() * hexer._zauber_effekt.global_position


## Sammelt die Texte von Fehlermeldungen, etwa aus push_error(), damit ein
## Test sie prüfen kann. Anmelden mit OS.add_logger().
class Meldungen extends Logger:
	# Godot ruft _log_error() aus dem Thread auf, in dem der Fehler entsteht.
	var _sperre := Mutex.new()
	var _texte: PackedStringArray = []

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		_sperre.lock()
		_texte.append(code + " " + rationale)
		_sperre.unlock()

	## So viele Meldungen enthalten den Text.
	func zahl(text: String) -> int:
		_sperre.lock()
		var treffer: int = 0
		for einer: String in _texte:
			if einer.contains(text):
				treffer += 1
		_sperre.unlock()
		return treffer


func _teste_wellen() -> void:
	var probe := await _neue_probe(true)
	var werte := probe.werte
	var erste := await warte_bis(func() -> bool: return probe.welle == 1, werte.erste_welle_nach + 0.5)
	pruefe(erste, "Die erste Welle beginnt nach kurzer Pause")
	await warte(werte.erscheinen_ankuendigung + werte.erscheinen_abstand * 4.0 + 0.2)
	pruefe(probe.gegner.size() == werte.imp_basis + 1, "Welle 1 bringt %d Imps" % (werte.imp_basis + 1))
	for einer: Gegner in probe.gegner.duplicate():
		einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
	var zweite := await warte_bis(func() -> bool: return probe.welle == 2, werte.wellen_pause + 1.0)
	pruefe(zweite, "Nach einer besiegten Welle folgt die nächste")
	await warte(werte.erscheinen_ankuendigung + werte.erscheinen_abstand * 6.0 + 0.2)
	var brecher: int = probe.gegner.filter(func(g: Gegner) -> bool: return g.art == Gegner.Art.BRECHER).size()
	var hexer: int = probe.gegner.filter(func(g: Gegner) -> bool: return g.art == Gegner.Art.HEXER).size()
	pruefe(probe.gegner.size() == werte.imp_basis + 3 and brecher == 1 and hexer == 0,
			"Welle 2 bringt %d Imps und einen Brecher, keinen Hexer" % (werte.imp_basis + 2))
	for einer: Gegner in probe.gegner.duplicate():
		einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
	var dritte := await warte_bis(func() -> bool: return probe.welle == 3, werte.wellen_pause + 1.0)
	await warte(werte.erscheinen_abstand * 7.0 + 0.1)
	brecher = probe.gegner.filter(func(g: Gegner) -> bool: return g.art == Gegner.Art.BRECHER).size()
	hexer = probe.gegner.filter(func(g: Gegner) -> bool: return g.art == Gegner.Art.HEXER).size()
	pruefe(dritte and probe.gegner.size() == werte.imp_basis + 5 and brecher == 1 and hexer == 1,
			"Welle 3 bringt %d Imps, einen Brecher und einen Hexer (%d Gegner, %d Hexer)" % [
			werte.imp_basis + 3, probe.gegner.size(), hexer])
	probe = await _neue_probe(false)
	probe.werte.hexer_jede_welle = 0
	probe.welle = 2
	probe._welle_starten()
	pruefe(probe.welle == 3 and probe._warteschlange.size() == probe.werte.imp_basis + 4
			and not probe._warteschlange.has(Gegner.Art.HEXER), "Mit hexer_jede_welle = 0 bleibt Welle 3 ohne Hexer")


func _teste_tod_und_neustart() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	held.leben = 1.0
	probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.0, true)
	var tot := await warte_bis(func() -> bool: return held.zustand == Held.Zustand.TOT, 3.0)
	pruefe(tot, "Der Held stirbt, wenn sein Leben aufgebraucht ist")
	await _pruefe_rolle(held, "tod", "Nach dem Tod")
	await _klick("neustart")
	await warte(0.1)
	var neue := current_scene as KampfProbe
	pruefe(neue != null and neue != probe, "R startet die Probe neu")
	pruefe(neue != null and neue.held.leben == neue.werte.held_leben and neue.welle == 0, "Nach dem Neustart hat der Held volles Leben")


## Wartet zwei Physikbilder, damit der Held den Clip der Rolle startet, und prüft
## die Rolle. Ist die Figur geladen, auch den Clip, den sie spielt.
func _pruefe_rolle(held: Held, erwartet: String, wann: String) -> void:
	await physics_frame
	await physics_frame
	pruefe(held.rolle() == erwartet, "%s: Rolle %s (ist %s)" % [wann, erwartet, held.rolle()])
	if held.figur == null:
		return
	var clip: String = held.werte.held_clips.get(erwartet, "")
	pruefe(held.animation.current_animation == clip, "%s: Die Figur spielt %s (spielt '%s')" % [wann, clip,
			held.animation.current_animation])


## Prüft, wohin die Figur schauen soll, und bei geladener Figur, ob sie sich
## dorthin gedreht hat. Die Figur blickt in ihrem eigenen Raum nach +Z.
func _pruefe_richtung(held: Held, erwartet: Vector3, wann: String) -> void:
	pruefe(held.richtung_der_figur().is_equal_approx(erwartet), "%s: Die Figur soll nach %s schauen (soll %s)" % [
			wann, erwartet, held.richtung_der_figur()])
	if held.figur == null:
		return
	var gedreht := await warte_bis(func() -> bool: return held.figur.global_basis.z.dot(erwartet) > 0.98, 1.0)
	pruefe(gedreht, "%s: Die Figur hat sich dorthin gedreht" % wann)


## Wartet, bis der Held frei und verwundbar ist und keine Schlagfolge mehr offen hat.
func _bis_frei(held: Held) -> void:
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI and not held.ist_unverwundbar(), 2.0)
	await warte(held.werte.schlag_kettenfenster + 0.05)


## Liegen die Assets aus T07 vor? Ja, sobald die Figur oder eine der Bibliotheken
## aus den Werten existiert. So fällt auch ein Tippfehler im Pfad der Figur auf.
## In einem frischen Klon fehlen alle.
func _assets_der_figur_da(werte: KampfWerte) -> bool:
	if FileAccess.file_exists(werte.held_figur):
		return true
	for pfad: String in werte.held_bibliotheken.values():
		if FileAccess.file_exists(pfad):
			return true
	return false


## Die Rolle der Animation folgt dem Kampfzustand, ohne Figur genauso wie mit.
## Mit `mit_figur` gelten die Werte aus kampf_werte.gd. Auf einem PC mit Assets
## prüft der Test dann zusätzlich den Clip jeder Rolle, ohne Assets nur die Rolle.
func _teste_rollen(mit_figur: bool) -> void:
	var werte := KampfWerte.new()
	werte.rundumschlag_frei = true
	werte.glutbastion_frei = true
	werte.feuerlanze_frei = true
	if not mit_figur:
		werte.held_figur = ""
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var wie: String = "Mit Figur" if mit_figur else "Ohne Figur"
	if not mit_figur:
		pruefe(held.figur == null and held.animation == null, "Mit leerem Pfad besteht der Held aus Grundformen")
		var ohne_clip: Array[String] = held.rollen().filter(
				func(eine: String) -> bool: return werte.held_clips.get(eine, "") == "")
		pruefe(held.rollen().size() == 16 and ohne_clip.is_empty(),
				"Jede der sechzehn Rollen hat einen Clip in den Werten (ohne Clip: %s)" % str(ohne_clip))
	elif _assets_der_figur_da(werte):
		# Figur oder eine Bibliothek liegt da: Ein falscher Pfad, ein Lade- oder
		# Skelettfehler lässt den Test scheitern.
		pruefe(held.figur != null and held.animation != null, "Die Figur %s ist vorhanden und geladen" % werte.held_figur)
		if held.figur != null:
			# Figur und Klinge färben sich gemeinsam bei Treffer, Ausweichen und Unverwundbarkeit.
			var netze: Array[Node] = held.figur.find_children("*", "MeshInstance3D", true, false)
			var abweichend: Array[Node] = netze.filter(
					func(netz: Node) -> bool: return (netz as MeshInstance3D).material_overlay != held._exemplar.faerbung)
			pruefe(held._exemplar.faerbung != null and netze.size() > 1 and abweichend.is_empty(),
					"Figur und Klinge teilen die Trefferfärbung (abweichend: %d von %d)" % [abweichend.size(), netze.size()])
			var schwert := held.figur.find_child("Schwert", true, false) as MeshInstance3D
			var hand := schwert.get_parent() as BoneAttachment3D if schwert != null else null
			pruefe(hand != null and hand.bone_name == "RightHand" and hand.bone_idx >= 0
					and schwert.material_overlay == held._exemplar.faerbung
					and schwert.global_basis.get_scale().is_equal_approx(Vector3.ONE),
					"Das Schwert folgt der rechten Hand in Originalgröße und teilt die Trefferfärbung")
			pruefe(not werte.held_schwert.is_empty() and FileAccess.file_exists(werte.held_schwert)
					and schwert != null and schwert.mesh != null and schwert.mesh.resource_path == werte.held_schwert,
					"Die Hand trägt das eingestellte Schwert '%s'" % werte.held_schwert)
			if werte.held_figur == KampfWerte.HELD_NACHHUT:
				var skelett := held.figur.find_child("GeneralSkeleton", true, false) as Skeleton3D
				var montur := held.figur.find_child("Nachhut", true, false) as MeshInstance3D
				pruefe(skelett != null and montur != null and montur.skin != null
						and montur.get_node_or_null(montur.skeleton) == skelett,
						"Die Montur der Nachhut ist an das Skelett des Helden gebunden")
				var tuch := held._tuch
				pruefe(tuch != null and tuch.skin != null and tuch.get_node_or_null(tuch.skeleton) == skelett
						and tuch.find_blend_shape_by_name("Anheben") == 0 and tuch.find_blend_shape_by_name("Schwingen") == 1,
						"Das Rückentuch folgt dem Skelett und hat zwei bewegliche Formen")
				var licht := held.get_node_or_null("Kantenlicht") as DirectionalLight3D
				pruefe(licht != null and licht.top_level and licht.light_cull_mask == 2
						and montur != null and tuch != null and schwert != null
						and montur.get_layer_mask_value(2) and tuch.get_layer_mask_value(2)
						and not schwert.get_layer_mask_value(2), "Das Kantenlicht trifft nur die Figur")
				pruefe(held._glutkern != null and held._glutkern.emission_enabled and held._grundglut > 0.0,
						"Der Glutkern leuchtet in der Ruhepose")
	else:
		print("  --      Figur und Bibliotheken fehlen (%s), geprüft wird nur die Rolle" % werte.held_figur)

	await _pruefe_rolle(held, "stehen", wie + ", ohne Eingabe")
	Input.action_press("rechts")
	await warte(0.1)
	await _pruefe_rolle(held, "laufen", wie + ", mit Bewegung")
	await _pruefe_richtung(held, Vector3.RIGHT, wie + ", beim Laufen nach rechts")
	if held._tuch != null:
		pruefe(held._tuch.get_blend_shape_value(0) > 0.0 and not is_zero_approx(held._tuch.get_blend_shape_value(1)),
				"Beim Laufen hebt sich das Tuch und schwingt seitlich")
	Input.action_release("rechts")
	await warte(0.1)
	await _pruefe_rolle(held, "stehen", wie + ", nach der Bewegung")
	await _pruefe_richtung(held, held.blick, wie + ", im Stehen")
	if held._tuch != null:
		await warte(0.3)
		pruefe(is_zero_approx(held._tuch.get_blend_shape_value(0)) and is_zero_approx(held._tuch.get_blend_shape_value(1)),
				"Nach dem Anhalten kommt das Tuch zur Ruhe")

	# Schlagfolge: Jeder Klick während eines Schlags merkt den nächsten vor.
	await _klick("angriff_leicht")
	await _pruefe_rolle(held, "schlag_1", wie + ", Schlag 1")
	for nr: int in [2, 3]:
		await _klick("angriff_leicht")
		var folgt := await warte_bis(func() -> bool: return held.rolle() == "schlag_%d" % nr, 0.6)
		pruefe(folgt and held.zustand == Held.Zustand.SCHLAG, "%s: Schlag %d folgt in der Kette" % [wie, nr])
		await _pruefe_rolle(held, "schlag_%d" % nr, "%s, Schlag %d" % [wie, nr])
	await _bis_frei(held)

	Input.action_press("angriff_schwer")
	await warte(0.1)
	await _pruefe_rolle(held, "laden", wie + ", Laden")
	Input.action_release("angriff_schwer")
	await _pruefe_rolle(held, "schwer", wie + ", schwerer Schlag")
	await _bis_frei(held)
	await _klick("stoss")
	await _pruefe_rolle(held, "stoss", wie + ", Stoß")
	if held._glutkern != null:
		pruefe(held._glutkern.emission_energy_multiplier > held._grundglut, "Beim Stoß flammt der Glutkern auf")
	await _bis_frei(held)
	if held._glutkern != null:
		pruefe(is_equal_approx(held._glutkern.emission_energy_multiplier, held._grundglut),
				"Nach dem Stoß hat der Kern wieder seine Grundhelligkeit")
	await _klick("rundumschlag")
	await _pruefe_rolle(held, "rundumschlag", wie + ", Rundumschlag")
	if not mit_figur:
		var dreht: bool = held._waffe.rotation_degrees.y < Held.WAFFE_RUHE
		await _bis_frei(held)
		pruefe(dreht and is_equal_approx(held._waffe.rotation_degrees.y, Held.WAFFE_RUHE),
				"Ohne Figur dreht sich die Klinge der Grundformen im Kreis und steht danach wieder in der Ruhelage")
	await _bis_frei(held)
	held.aendere_glut(werte.glut_max)
	await _klick("feuerlanze")
	await _pruefe_rolle(held, "feuerlanze", wie + ", Feuerlanze")
	if held._glutkern != null:
		pruefe(is_equal_approx(held._glutkern.emission_energy_multiplier, held._grundglut),
				"Beim Ausholen der Feuerlanze ist der Glutkern noch ruhig")
		var leuchtet: bool = await warte_bis(func() -> bool:
			return held._glutkern.emission_energy_multiplier > held._grundglut, werte.feuerlanze_ausholen + 0.1)
		pruefe(leuchtet, "Beim Abschuss der Feuerlanze flammt der Glutkern auf")
	await _bis_frei(held)
	Input.action_press("rechts")
	await _klick("ausweichen")
	await _pruefe_rolle(held, "ausweichen", wie + ", Ausweichen")
	pruefe(held.richtung_der_figur().is_equal_approx(Vector3.RIGHT),
			"%s: Beim Ausweichen nach rechts soll die Figur nach rechts schauen" % wie)
	if held.figur != null:
		var gedreht := await warte_bis(func() -> bool: return (held.zustand == Held.Zustand.AUSWEICHEN
				and held.figur.global_basis.z.dot(Vector3.RIGHT) > 0.98), werte.ausweichen_dauer)
		pruefe(gedreht, "%s: Die Figur dreht sich noch während des Ausweichens nach rechts" % wie)
	Input.action_release("rechts")
	await _bis_frei(held)

	# Treffer in FREI: Trefferreaktion für held_unverwundbar_nach_treffer.
	var zaehlt: bool = held.nimm_schaden(5.0, held.position + Vector3.RIGHT, 0.0)
	await _pruefe_rolle(held, "treffer", wie + ", Treffer im Stehen")
	await warte(werte.held_unverwundbar_nach_treffer * 0.5)
	pruefe(zaehlt and held.rolle() == "treffer", "%s: Die Trefferreaktion hält an" % wie)
	var vorbei := await warte_bis(func() -> bool: return held.rolle() == "stehen", werte.held_unverwundbar_nach_treffer)
	pruefe(vorbei, "%s: Nach der Trefferreaktion steht der Held wieder" % wie)

	# Treffer während eines Schlags: Der Schlag läuft weiter, keine Reaktion danach.
	await _bis_frei(held)
	await _klick("angriff_leicht")
	zaehlt = held.nimm_schaden(5.0, held.position + Vector3.RIGHT, 0.0)
	await _pruefe_rolle(held, "schlag_1", wie + ", Treffer während Schlag 1")
	pruefe(zaehlt, "%s: Der Treffer während des Schlags zählt" % wie)
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	await _pruefe_rolle(held, "stehen", wie + ", nach dem getroffenen Schlag")

	# Eine Aktion verdrängt die Trefferreaktion, sie kehrt danach nicht zurück.
	await _bis_frei(held)
	held.nimm_schaden(5.0, held.position + Vector3.RIGHT, 0.0)
	await _pruefe_rolle(held, "treffer", wie + ", zweiter Treffer im Stehen")
	await _klick("angriff_leicht")
	await _pruefe_rolle(held, "schlag_1", wie + ", Schlag verdrängt die Trefferreaktion")
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	await _pruefe_rolle(held, "stehen", wie + ", nach dem verdrängenden Schlag")

	# Zuletzt die Glutbastion: Alle Prüfungen davor laufen ohne sie.
	await _bis_frei(held)
	held.aendere_glut(werte.glut_max)
	await _klick("glutbastion")
	await _pruefe_rolle(held, "glutbastion", wie + ", Glutbastion")


## Eine fehlende Waffe lässt die animierte Figur und ihre Färbung bestehen.
func _teste_einfache_klinge() -> void:
	var werte := KampfWerte.new()
	if not FileAccess.file_exists(werte.held_figur):
		return
	for pfad: String in ["", "res://assets/waffen/gibt_es_nicht.res"]:
		werte.held_schwert = pfad
		var meldungen := Meldungen.new()
		OS.add_logger(meldungen)
		var probe := await _neue_probe(false, werte)
		OS.remove_logger(meldungen)
		if pfad.is_empty():
			pruefe(meldungen.zahl("Schwert des Helden") == 0, "Ein leerer Schwertpfad bleibt ohne Fehlermeldung")
		else:
			pruefe(meldungen.zahl("Schwert des Helden nicht ladbar: " + pfad) > 0,
					"Die Fehlermeldung nennt den Pfad des fehlenden Schwerts")
		var held := probe.held
		var ersatz := held.find_child("Schwert", true, false) as MeshInstance3D
		pruefe(held.animation != null and ersatz != null and ersatz.mesh is BoxMesh
				and ersatz.material_overlay == held._exemplar.faerbung,
				"Schwertpfad '%s' behält die Figur mit einfacher Klinge" % pfad)


## Die Probe meldet den fehlenden Figurenpfad einmal. Der Held bleibt aus Grundformen spielbar.
func _teste_falscher_pfad_der_figur() -> void:
	var werte := KampfWerte.new()
	werte.held_figur = "res://assets/figuren/held_fehlt.scn"
	var meldung: String = "Figur des Helden nicht ladbar: " + werte.held_figur
	var meldungen := Meldungen.new()
	OS.add_logger(meldungen)
	var probe := await _neue_probe(false, werte)
	OS.remove_logger(meldungen)
	pruefe(meldungen.zahl(meldung) == 1, "Beim Start nennt genau eine Meldung den Pfad der fehlenden Heldenfigur")
	var held := probe.held
	pruefe(held.figur == null and held.animation == null, "Mit falschem Pfad zur Figur besteht der Held aus Grundformen")
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.6, true)
	await _klick("angriff_leicht")
	var getroffen := await warte_bis(func() -> bool: return imp.leben < imp.max_leben, 0.4)
	pruefe(getroffen, "Mit falschem Pfad zur Figur läuft die Probe: Der Schlag trifft")


## Eine Szene ohne bewegliches Tuch behält ihre Figur. Die Meldung nennt Pfad und fehlenden Knoten.
func _teste_unvollstaendige_montur() -> void:
	var werte := KampfWerte.new()
	werte.held_figur = "res://assets/figuren/held_nachhut/held_nachhut.scn"
	if not FileAccess.file_exists(werte.held_figur):
		print("  --      Die Montur aus T75 fehlt (%s), die Meldung zur Montur ist nur mit Assets prüfbar" % werte.held_figur)
		return
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var meldungen := Meldungen.new()
	OS.add_logger(meldungen)
	held._montur_einrichten(held.figur)
	OS.remove_logger(meldungen)
	pruefe(meldungen.zahl("Montur der Nachhut unvollständig in %s: Es fehlt der Knoten 'Nachhuttuch'" % werte.held_figur) == 1,
			"Fehlt das Tuch, nennt genau eine Meldung Pfad und Knoten")
	await physics_frame
	pruefe(held.figur != null and held.animation != null and held._tuch == null and held._glutkern == null
			and held.get_node_or_null("Kantenlicht") == null, "Ohne Tuch behält der Held seine Figur ohne Tuch, Licht und Glutkern")


## Clip je Rolle und Pfad der Figur einer Gegnerart aus den Werten.
func _clips_der_art(werte: KampfWerte, art: Gegner.Art) -> Dictionary[String, String]:
	if art == Gegner.Art.HEXER:
		return werte.hexer_clips
	return werte.imp_clips if art == Gegner.Art.IMP else werte.brecher_clips


func _figur_der_art(werte: KampfWerte, art: Gegner.Art) -> String:
	if art == Gegner.Art.HEXER:
		return werte.hexer_figur
	return werte.imp_figur if art == Gegner.Art.IMP else werte.brecher_figur


## Liegt die Figur der Art vor? In einem frischen Klon fehlt sie.
func _figur_da(werte: KampfWerte, art: Gegner.Art) -> bool:
	return FileAccess.file_exists(_figur_der_art(werte, art))


## Prüft die Rolle des Gegners und, mit Figur, den Clip, den sie spielt. Direkt
## nach dem Physikbild aufrufen, in dem der Zustand gewechselt hat.
func _pruefe_rolle_gegner(einer: Gegner, erwartet: String, wann: String) -> void:
	pruefe(einer.rolle() == erwartet, "%s: Rolle %s (ist %s)" % [wann, erwartet, einer.rolle()])
	if einer.figur == null:
		return
	var clip: String = _clips_der_art(einer.werte, einer.art).get(erwartet, "")
	pruefe(einer.figur.animation.current_animation == clip, "%s: Die Figur spielt %s (spielt '%s')" % [wann, clip,
			einer.figur.animation.current_animation])


## Prüft, ob der Gegner die Figur aus den Werten trägt: Liegt die Datei vor, muss
## sie geladen sein, ein Lade- oder Skelettfehler lässt den Test scheitern.
func _pruefe_figur_geladen(einer: Gegner, wie: String) -> void:
	var pfad: String = _figur_der_art(einer.werte, einer.art)
	if pfad.is_empty():
		pruefe(einer.figur == null, "%s: Mit leerem Pfad besteht der %s aus Grundformen" % [wie, einer.name])
	elif _figur_da(einer.werte, einer.art):
		pruefe(einer.figur != null and einer.figur.animation != null, "%s: Die Figur %s ist vorhanden und geladen" % [wie, pfad])
	else:
		print("  --      Die Figur fehlt (%s), geprüft wird nur die Rolle" % pfad)


func _pruefe_glutfigur(figur: Figur.Exemplar, netzname: String, leuchtflaechen: int = 2) -> void:
	var netz := figur.skelett.get_node_or_null(NodePath(netzname)) as MeshInstance3D
	pruefe(netz != null and netz.skin != null and netz.get_node_or_null(netz.skeleton) == figur.skelett
			and netz.material_overlay == null and figur.faerbung == null,
			"%s folgt dem Skelett und braucht keine zusätzliche Farbschicht" % netzname)
	var leuchtend: int = 0
	if netz != null and netz.mesh != null:
		for i: int in netz.mesh.get_surface_count():
			var material := netz.get_active_material(i) as StandardMaterial3D
			if material != null and material.emission_enabled and material.emission_texture != null:
				leuchtend += 1
	pruefe(leuchtend == leuchtflaechen, "%s hat %d Flächen mit Leuchttexturen" % [netzname, leuchtflaechen])


func _teste_armglut_des_brechers() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	if brecher.figur == null:
		return
	var nachbar := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3.RIGHT * 6.0, true)
	nachbar.process_mode = Node.PROCESS_MODE_DISABLED
	var panzer := brecher.figur.skelett.get_node("Basaltpanzer") as MeshInstance3D
	var anderer := nachbar.figur.skelett.get_node("Basaltpanzer") as MeshInstance3D
	var arme: Array[StandardMaterial3D] = []
	var ruhe: Array[float] = []
	var nachbar_arme: Array[StandardMaterial3D] = []
	var nachbar_ruhe: Array[float] = []
	for i: int in panzer.mesh.get_surface_count():
		var material := panzer.get_active_material(i) as StandardMaterial3D
		if panzer.mesh.surface_get_material(i).resource_name in Gegner.ARMGLUT_MATERIALIEN:
			var fremdes := anderer.get_active_material(i) as StandardMaterial3D
			pruefe(material != fremdes, "Jeder Brecher hat seine eigene %s" % material.resource_name)
			arme.append(material)
			ruhe.append(material.emission_energy_multiplier)
			nachbar_arme.append(fremdes)
			nachbar_ruhe.append(fremdes.emission_energy_multiplier)
	pruefe(arme.size() == 2, "Unterarme und Fäuste haben Leuchtmaterialien")
	var nachbar_unveraendert := func(wann: String) -> void:
		for i: int in nachbar_arme.size():
			pruefe(is_equal_approx(nachbar_arme[i].emission_energy_multiplier, nachbar_ruhe[i]),
					"%s: Der zweite Brecher behält seine %s" % [wann, nachbar_arme[i].resource_name])
	await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	await warte(probe.werte.brecher_ankuendigung * 0.5)
	var halb: Array[float] = []
	for material: StandardMaterial3D in arme:
		halb.append(material.emission_energy_multiplier)
	nachbar_unveraendert.call("Beim Ausholen")
	await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ERHOLEN, 1.5)
	for i: int in arme.size():
		pruefe(ruhe[i] < halb[i] and halb[i] < arme[i].emission_energy_multiplier,
				"%s steigt bis zum Einschlag" % arme[i].resource_name)
		pruefe(is_equal_approx(arme[i].emission_energy_multiplier, ruhe[i] * Gegner.ARMGLUT_FAKTOR),
				"%s erreicht beim Einschlag die %s-fache Leuchtstärke (ist %s, Ruhe %s)" % [arme[i].resource_name,
				Gegner.ARMGLUT_FAKTOR, arme[i].emission_energy_multiplier, ruhe[i]])
	nachbar_unveraendert.call("Beim Einschlag")
	await warte(probe.werte.brecher_erholung * 0.75)
	for i: int in arme.size():
		pruefe(ruhe[i] < arme[i].emission_energy_multiplier and arme[i].emission_energy_multiplier < halb[i],
				"%s klingt bei der Erholung ab" % arme[i].resource_name)
	nachbar_unveraendert.call("In der Erholung")
	await warte(probe.werte.brecher_erholung * 0.35)
	for i: int in arme.size():
		pruefe(is_equal_approx(arme[i].emission_energy_multiplier, ruhe[i]), "Nach dem Bodenschlag ist die Glut wieder normal")
	brecher._ankuendigen_beginnen(held.blick)
	await warte(0.3)
	for i: int in arme.size():
		pruefe(arme[i].emission_energy_multiplier > ruhe[i], "%s glüht vor dem Abbruch auf" % arme[i].resource_name)
	brecher.nimm_treffer(1.0, Vector3.ZERO, 0.0, probe.werte.brecher_standfestigkeit)
	pruefe(brecher.zustand == Gegner.Zustand.TAUMELN, "Der Treffer bricht das Ausholen ab")
	for i: int in arme.size():
		pruefe(is_equal_approx(arme[i].emission_energy_multiplier, ruhe[i]), "Ein Abbruch beendet die Glut sofort")
	nachbar_unveraendert.call("Nach dem Abbruch")


## Die Rolle der Gegner folgt dem Zustand, ohne Figur genauso wie mit. Mit
## `mit_figur` gelten die Werte aus kampf_werte.gd, auf einem PC mit Assets
## prüft der Test dann zusätzlich den Clip jeder Rolle.
func _teste_rollen_der_gegner(mit_figur: bool) -> void:
	var werte := KampfWerte.new()
	if not mit_figur:
		werte.imp_figur = ""
		werte.brecher_figur = ""
		werte.hexer_figur = ""
	var wie: String = "Gegner mit Figur" if mit_figur else "Gegner ohne Figur"
	if not mit_figur:
		for art: Gegner.Art in [Gegner.Art.IMP, Gegner.Art.BRECHER, Gegner.Art.HEXER]:
			var clips: Dictionary[String, String] = _clips_der_art(werte, art)
			var rollen: Array[String] = Gegner.rollen_der_art(art)
			var ohne_clip: Array[String] = rollen.filter(func(eine: String) -> bool: return clips.get(eine, "") == "")
			var unbekannt: Array = clips.keys().filter(func(eine: String) -> bool: return not eine in rollen)
			pruefe(ohne_clip.is_empty() and unbekannt.is_empty(), "%s: Jede Rolle hat einen Clip in den Werten, und jeder Eintrag ist eine Rolle (ohne Clip: %s, unbekannt: %s)" % [
					Gegner.Art.keys()[art], str(ohne_clip), str(unbekannt)])
		pruefe(not werte.hexer_clips["zaubern"] in [werte.hexer_clips["treffer"], werte.hexer_clips["stehen"], werte.hexer_clips["laufen"]],
				"Hexer: Das Zaubern hat einen eigenen Clip, der Abbruch zeigt sich am Wechsel in die Rolle treffer")

	# Imp: laufen, ankündigen, springen, erholen, taumeln, sterben.
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 8.0, true)
	_pruefe_figur_geladen(imp, wie)
	await physics_frame
	await physics_frame
	_pruefe_rolle_gegner(imp, "laufen", wie + ", Imp jagt")
	var zustaende: Array = [[Gegner.Zustand.ANKUENDIGEN, "ankuendigen"], [Gegner.Zustand.ANGRIFF, "angriff"],
			[Gegner.Zustand.ERHOLEN, "erholen"]]
	for paar: Array in zustaende:
		var zustand: Gegner.Zustand = paar[0]
		var erreicht := await warte_bis(func() -> bool: return imp.zustand == zustand, 3.0)
		pruefe(erreicht, "%s: Der Imp erreicht den Zustand %s" % [wie, Gegner.Zustand.keys()[zustand]])
		_pruefe_rolle_gegner(imp, paar[1], "%s, Imp im Zustand %s" % [wie, Gegner.Zustand.keys()[zustand]])
	imp.nimm_treffer(1.0, Vector3.FORWARD, 0.0, 3)
	await physics_frame
	_pruefe_rolle_gegner(imp, "treffer", wie + ", Imp taumelt")
	imp.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
	await physics_frame
	_pruefe_rolle_gegner(imp, "tod", wie + ", Imp stirbt")

	# Brecher in der Ferne: Während er erscheint, steht er, danach läuft er.
	probe = await _neue_probe(false, werte)
	held = probe.held
	var ferner := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 8.0)
	await physics_frame
	await physics_frame
	pruefe(ferner.zustand == Gegner.Zustand.ERSCHEINEN, wie + ": Ohne sofort erscheint der Brecher erst")
	_pruefe_rolle_gegner(ferner, "stehen", wie + ", Brecher erscheint")
	var jagt_fern := await warte_bis(func() -> bool: return ferner.zustand == Gegner.Zustand.JAGEN, werte.erscheinen_ankuendigung + 0.2)
	await physics_frame
	await physics_frame
	pruefe(jagt_fern, wie + ": Nach dem Erscheinen jagt der Brecher")
	_pruefe_rolle_gegner(ferner, "laufen", wie + ", Brecher jagt aus der Ferne")

	# Brecher: steht zu Beginn nah am Helden, kündigt an, erholt sich nach dem
	# Bodenschlag, taumelt und stirbt. Einen Zustand ANGRIFF hat er nicht.
	probe = await _neue_probe(false, werte)
	held = probe.held
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 1.8, true)
	_pruefe_figur_geladen(brecher, wie)
	if brecher.figur != null:
		# Vier Flächen mit Leuchttexturen, die übrigen nutzen die Stein- und Glutshader.
		_pruefe_glutfigur(brecher.figur, "Basaltpanzer", 4)
	await physics_frame
	await physics_frame
	_pruefe_rolle_gegner(brecher, "stehen", wie + ", Brecher steht nah am Helden")
	var kuendigt_an := await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ANKUENDIGEN, 2.0)
	pruefe(kuendigt_an, wie + ": Der Brecher kündigt an")
	_pruefe_rolle_gegner(brecher, "ankuendigen", wie + ", Brecher kündigt an")
	var erholt := await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.ERHOLEN, 2.0)
	pruefe(erholt, wie + ": Der Brecher erholt sich nach dem Bodenschlag")
	_pruefe_rolle_gegner(brecher, "erholen", wie + ", Brecher erholt sich")
	brecher.nimm_treffer(1.0, Vector3.FORWARD, 0.0, 3)
	await physics_frame
	_pruefe_rolle_gegner(brecher, "treffer", wie + ", Brecher taumelt")
	var jagt := await warte_bis(func() -> bool: return brecher.zustand == Gegner.Zustand.JAGEN, 1.0)
	pruefe(jagt, wie + ": Nach dem Taumeln jagt der Brecher wieder")
	pruefe(brecher.rolle() == "stehen" or brecher.rolle() == "laufen", "%s: Beim Jagen steht oder läuft der Brecher (ist %s)" % [
			wie, brecher.rolle()])
	brecher.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
	await physics_frame
	_pruefe_rolle_gegner(brecher, "tod", wie + ", Brecher stirbt")

	# In Hiebnähe steht der Imp, bis die Abklingzeit nach dem Erscheinen endet.
	probe = await _neue_probe(false, werte)
	held = probe.held
	imp = probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.0, true)
	await physics_frame
	await physics_frame
	pruefe(imp.zustand == Gegner.Zustand.JAGEN, wie + ": Der nahe Imp ist im Zustand JAGEN")
	_pruefe_rolle_gegner(imp, "stehen", wie + ", Imp wartet vor dem Hieb")
	pruefe(await _bis_hieb(imp), wie + ": Der Imp erreicht den Zustand HIEB")
	_pruefe_rolle_gegner(imp, "hieb", wie + ", Imp im Zustand HIEB")

	# Der Brecher schlägt bei laufender Abklingzeit des Bodenschlags zu.
	probe = await _neue_probe(false, werte)
	held = probe.held
	brecher = probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 1.9, true)
	brecher.gross_wartet = 5.0
	pruefe(await _bis_hieb(brecher), wie + ": Der Brecher erreicht den Zustand HIEB")
	_pruefe_rolle_gegner(brecher, "hieb", wie + ", Brecher im Zustand HIEB")

	# Hexer: weicht zurück, zaubert, taumelt und stirbt. In der Ecke schlägt er einen Hieb.
	probe = await _neue_probe(false, werte)
	held = probe.held
	var hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, held.position + Vector3(3.0, 0.0, 0.0), true)
	_pruefe_figur_geladen(hexer, wie)
	if hexer.figur != null and werte.hexer_figur.get_file() == "hexer_glutkrone.scn":
		_pruefe_glutfigur(hexer.figur, "Glutkrone")
	await physics_frame
	await physics_frame
	_pruefe_rolle_gegner(hexer, "laufen", wie + ", Hexer weicht zurück")
	pruefe(await _bis_zauber(hexer, 1.5), wie + ": Der Hexer erreicht den Zustand ZAUBERN")
	_pruefe_rolle_gegner(hexer, "zaubern", wie + ", Hexer zaubert")
	hexer.nimm_treffer(1.0, Vector3.FORWARD, 0.0, 0)
	await physics_frame
	_pruefe_rolle_gegner(hexer, "treffer", wie + ", Hexer taumelt")
	hexer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
	await physics_frame
	_pruefe_rolle_gegner(hexer, "tod", wie + ", Hexer stirbt")
	probe = await _neue_probe(false, werte)
	held = probe.held
	var ecke := Vector3(werte.arena_breite * 0.5 - werte.hexer_radius, 0.0, werte.arena_tiefe * 0.5 - werte.hexer_radius)
	held.position = ecke - Vector3(0.85, 0.0, 0.85)
	hexer = probe.gegner_erzeugen(Gegner.Art.HEXER, ecke, true)
	pruefe(await _bis_hieb(hexer), wie + ": Der Hexer erreicht den Zustand HIEB")
	_pruefe_rolle_gegner(hexer, "hieb", wie + ", Hexer im Zustand HIEB")

	# Hexer wirkt den Zauber zu Ende: Der Clip trägt die ganze Wirkzeit. Danach
	# zeigt der stehende Hexer kurz das Entladen, dann steht er.
	probe = await _neue_probe(false, werte)
	held = probe.held
	hexer = _hexer_in_reichweite(probe)
	pruefe(await _bis_zauber(hexer), wie + ": Der Hexer in Reichweite zaubert")
	if hexer.figur != null:
		var zauber_name: String = werte.hexer_clips["zaubern"]
		var zauber_clip: Animation = hexer.figur.animation.get_animation(zauber_name)
		var zauber_dauer: float = zauber_clip.length / werte.hexer_clip_tempo.get(zauber_name, 1.0)
		pruefe(zauber_clip.loop_mode != Animation.LOOP_NONE or zauber_dauer >= werte.hexer_wirkzeit,
				"%s: Der Clip der Rolle zaubern endet nicht vor der Wirkzeit (Schleife oder %.2f s bei %.2f s)" % [
				wie, zauber_dauer, werte.hexer_wirkzeit])
	await warte_bis(func() -> bool: return hexer._zeit >= werte.hexer_wirkzeit - 0.1, werte.hexer_wirkzeit)
	_pruefe_rolle_gegner(hexer, "zaubern", wie + ", Hexer kurz vor dem Ende der Wirkzeit")
	pruefe(hexer.figur == null or hexer.figur.animation.is_playing(), wie + ": Der Clip des Zauberns läuft bis zum Ende der Wirkzeit")
	var gewirkt := await warte_bis(func() -> bool: return hexer.zustand != Gegner.Zustand.ZAUBERN, 0.3)
	pruefe(gewirkt and hexer.zustand == Gegner.Zustand.JAGEN and held.leben < werte.held_leben, wie + ": Der Hexer wirkt den Zauber")
	_pruefe_rolle_gegner(hexer, "entladen", wie + ", Hexer hat gezaubert")
	await warte(Gegner.ENTLADEN_DAUER + 0.1)
	_pruefe_rolle_gegner(hexer, "stehen", wie + ", Hexer nach dem Entladen")

	# Läuft der Hexer nach dem Zauber los, endet das Entladen und beginnt nicht
	# erneut, wenn er gleich wieder steht.
	hexer.gross_wartet = 0.0
	pruefe(await _bis_zauber(hexer), wie + ": Der Hexer zaubert erneut")
	hexer._zeit = werte.hexer_wirkzeit - 0.05
	await warte_bis(func() -> bool: return hexer.zustand != Gegner.Zustand.ZAUBERN, 0.3)
	_pruefe_rolle_gegner(hexer, "entladen", wie + ", Hexer hat erneut gezaubert")
	held.position = hexer.position - Vector3(3.0, 0.0, 0.0)
	await physics_frame
	await physics_frame
	_pruefe_rolle_gegner(hexer, "laufen", wie + ", Hexer weicht nach dem Zauber zurück")
	held.position = hexer.position - Vector3((werte.hexer_fluchtabstand + werte.hexer_zauber_reichweite) * 0.5, 0.0, 0.0)
	await physics_frame
	await physics_frame
	_pruefe_rolle_gegner(hexer, "stehen", wie + ", Hexer steht wieder, ohne erneut zu entladen")

	var an_der_wand := Vector3(werte.arena_breite * 0.5 - werte.hexer_radius, 0.0, 0.0)
	hexer.position = an_der_wand
	held.position = an_der_wand - Vector3(3.0, 0.0, 0.0)
	await warte(0.1)
	_pruefe_rolle_gegner(hexer, "stehen", wie + ", die Wand stoppt den zurückweichenden Hexer")


func _teste_fehlende_hexerfigur_beim_start() -> void:
	var werte := KampfWerte.new()
	werte.hexer_figur = "res://assets/figuren/hexer_fehlt.fbx"
	var meldung: String = "Figur des Hexers nicht ladbar: " + werte.hexer_figur
	var meldungen := Meldungen.new()
	OS.add_logger(meldungen)
	var probe := await _neue_probe(false, werte)
	pruefe(meldungen.zahl(meldung) == 1, "Schon beim Start der Probe nennt eine Meldung die fehlende Hexerfigur")
	var erster := _hexer_in_reichweite(probe)
	var zweiter := probe.gegner_erzeugen(Gegner.Art.HEXER, Vector3.ZERO, true)
	OS.remove_logger(meldungen)
	pruefe(meldungen.zahl(meldung) == 1 and erster.figur == null and zweiter.figur == null,
			"Beide Hexer bestehen aus Grundformen, ohne die Pfadmeldung zu wiederholen")


## Fehlt die Impfigur, nennt die Meldung den Pfad und die Grundformen bleiben.
## Auch ohne Brecherfigur, Imp-Clip oder Hexer-Clip läuft die Probe weiter.
## Nur die Meldungen zur fehlenden Brecherfigur und zum fehlenden Imp-Clip
## wurden von Hand geprüft (T17).
func _teste_fehler_der_gegnerfigur() -> void:
	var ohne_imp := KampfWerte.new()
	ohne_imp.imp_figur = "res://assets/figuren/imp_fehlt.scn"
	var imp_fehler := Meldungen.new()
	OS.add_logger(imp_fehler)
	var vorlage := Gegner.lade_figur(Gegner.Art.IMP, ohne_imp)
	OS.remove_logger(imp_fehler)
	pruefe(vorlage == null and imp_fehler.zahl("Figur des Imps nicht ladbar: " + ohne_imp.imp_figur) == 1,
			"Fehlt die Figur des Imps, meldet die Probe den Pfad und nutzt Grundformen")

	var ohne_clips := KampfWerte.new()
	ohne_clips.imp_bibliothek = "res://assets/figuren/imp_glut/gibt_es_nicht.res"
	if _figur_da(ohne_clips, Gegner.Art.IMP):
		var clip_fehler := Meldungen.new()
		OS.add_logger(clip_fehler)
		var ohne_bibliothek := Gegner.lade_figur(Gegner.Art.IMP, ohne_clips)
		OS.remove_logger(clip_fehler)
		pruefe(ohne_bibliothek == null and clip_fehler.zahl("Animationsbibliothek 'imp' nicht ladbar: " + ohne_clips.imp_bibliothek) == 1,
				"Fehlt die Bibliothek des Imps, meldet die Probe den Pfad und nutzt Grundformen")
	else:
		print("  --      Die Figur des Imps fehlt (%s), die Meldung zur Bibliothek ist nur mit Assets prüfbar" % ohne_clips.imp_figur)

	var werte := KampfWerte.new()
	werte.brecher_figur = "res://assets/figuren/gibt_es_nicht.fbx"
	var brecher_fehler := Meldungen.new()
	OS.add_logger(brecher_fehler)
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	var zweiter := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position - held.blick * 6.0, true)
	OS.remove_logger(brecher_fehler)
	pruefe(brecher_fehler.zahl("Figur des Höllengolems nicht ladbar: " + werte.brecher_figur) == 1,
			"Fehlt die Figur des Brechers, nennt genau eine Meldung den Pfad")
	pruefe(brecher.figur == null and zweiter.figur == null, "Mit falschem Pfad zur Figur besteht jeder Brecher aus Grundformen")
	# Der erste Treffer kommt vom nahen Brecher. Der Imp entsteht erst danach,
	# damit sein Sprung den Bodenschlag nicht vortäuscht.
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, 2.5)
	pruefe(getroffen and is_equal_approx(werte.held_leben - held.leben, werte.brecher_schaden),
			"Mit falschem Pfad zum Brecher läuft die Probe: Der Bodenschlag trifft mit dem Schaden aus den Werten (Schaden %.1f)" % [
			werte.held_leben - held.leben])
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(0.0, 0.0, 6.0), true)
	_pruefe_figur_geladen(imp, "Mit falschem Pfad zum Brecher")

	var ohne_clip := KampfWerte.new()
	ohne_clip.imp_clips["angriff"] = "ual1/Gibt_Es_Nicht"
	probe = await _neue_probe(false, ohne_clip)
	held = probe.held
	imp = probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	brecher = probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position - held.blick * 8.0, true)
	pruefe(imp.figur == null, "Mit fehlendem Clip besteht der Imp aus Grundformen")
	_pruefe_figur_geladen(brecher, "Mit fehlendem Clip des Imps")
	var springt := await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ANGRIFF, 2.0)
	pruefe(springt, "Mit fehlendem Clip läuft die Probe: Der Imp springt")

	var falscher_clip := KampfWerte.new()
	falscher_clip.hexer_clips["zaubern"] = "ual1/Gibt_Es_Nicht"
	var meldungen := Meldungen.new()
	OS.add_logger(meldungen)
	probe = await _neue_probe(false, falscher_clip)
	var hexer := _hexer_in_reichweite(probe)
	var zweiter_hexer := probe.gegner_erzeugen(Gegner.Art.HEXER, probe.held.position - Vector3(9.0, 0.0, 0.0), true)
	OS.remove_logger(meldungen)
	if _figur_da(falscher_clip, Gegner.Art.HEXER):
		pruefe(meldungen.zahl("ual1/Gibt_Es_Nicht") == 1, "Bei zwei Hexern nennt genau eine Meldung den fehlenden Zauberclip")
	pruefe(hexer.figur == null and zweiter_hexer.figur == null, "Mit falschem Clipnamen besteht jeder Hexer aus Grundformen")
	pruefe(await _bis_zauber(hexer), "Mit falschem Clipnamen läuft die Probe: Der Hexer zaubert")


## Teilen zwei aufeinanderfolgende Rollen einen Clip, spielt er nur in einer
## Rolle aus imp_rollen_weiterspielen weiter, sonst beginnt er von vorn, beim
## Helden immer. Läuft ohne Assets: Figur und Bibliothek entstehen unter user://.
func _teste_geteilter_clip() -> void:
	var ordner: String = "user://test_kampf_probe_%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(ordner)
	var wurzel := Node3D.new()
	var skelett := Skeleton3D.new()
	skelett.name = "GeneralSkeleton"
	skelett.add_bone("RightHand")
	wurzel.add_child(skelett)
	skelett.owner = wurzel
	skelett.unique_name_in_owner = true
	var szene := PackedScene.new()
	szene.pack(wurzel)
	wurzel.free()
	var bibliothek := AnimationLibrary.new()
	var lang := Animation.new()
	lang.length = 3.0
	bibliothek.add_animation("lang", lang)
	var dateien: Dictionary[String, Resource] = {"figur.tscn": szene, "clips.tres": bibliothek}
	for datei: String in dateien:
		var gespeichert: Error = ResourceSaver.save(dateien[datei], ordner.path_join(datei))
		pruefe(gespeichert == OK, "Geteilter Clip: %s ist unter user:// angelegt" % datei)

	var werte := KampfWerte.new()
	werte.held_bibliotheken = {"test": ordner.path_join("clips.tres")}
	werte.held_figur = ordner.path_join("figur.tscn")
	werte.held_figur_groesse = 1.0
	werte.imp_figur = werte.held_figur
	werte.imp_bibliothek = ""
	werte.imp_figur_groesse = 1.0
	werte.held_clip_tempo.clear()
	werte.imp_clip_tempo.clear()
	for rolle: String in werte.held_clips:
		werte.held_clips[rolle] = "test/lang"
	for rolle: String in werte.imp_clips:
		werte.imp_clips[rolle] = "test/lang"
	werte.imp_rollen_weiterspielen = ["angriff"]

	# Der Figur des Tests fehlt die Aschehaut: eine Meldung mit Pfad, die Figur bleibt.
	var ohne_glut := Meldungen.new()
	OS.add_logger(ohne_glut)
	var vorlage := Gegner.lade_figur(Gegner.Art.IMP, werte)
	OS.remove_logger(ohne_glut)
	pruefe(vorlage != null and ohne_glut.zahl("Figur des Imps ohne Netz 'Aschehaut' mit dem Shader %s: %s" % [
			Gegner.IMP_GLUT, werte.imp_figur]) == 1, "Ohne Glutnetz meldet die Probe den Pfad und behält die Figur des Imps")

	# Held: stehen und laufen teilen den Clip, beim Wechsel beginnt er von vorn.
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	pruefe(held.animation != null, "Geteilter Clip: Der Held trägt die Figur des Tests")
	if held.animation != null:
		await warte(0.4)
		var im_stehen: float = held.animation.current_animation_position
		Input.action_press("rechts")
		await warte_bis(func() -> bool: return held.rolle() == "laufen", 0.5)
		await physics_frame
		await physics_frame
		var im_laufen: float = held.animation.current_animation_position
		Input.action_release("rechts")
		pruefe(held.rolle() == "laufen" and im_stehen > 0.3 and im_laufen < 0.15,
				"Beim Helden beginnt ein geteilter Clip beim Wechsel der Rolle von vorn (vorher %.2f s, danach %.2f s)" % [
				im_stehen, im_laufen])

	# Imp: Der Clip läuft von der Ankündigung in den Sprung weiter und beginnt
	# in der Erholung, die nicht in imp_rollen_weiterspielen steht, von vorn.
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 3.5, true)
	pruefe(imp.figur != null, "Geteilter Clip: Der Imp trägt die Figur des Tests")
	if imp.figur != null:
		var springt := await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ANGRIFF, 3.0)
		var im_sprung: float = imp.figur.animation.current_animation_position
		pruefe(springt and absf(im_sprung - werte.imp_ankuendigung) < 0.1,
				"Beim Imp spielt der geteilte Clip im Sprung weiter (Stand %.2f s nach %.2f s Ankündigung)" % [
				im_sprung, werte.imp_ankuendigung])
		var erholt := await warte_bis(func() -> bool: return imp.zustand == Gegner.Zustand.ERHOLEN, 1.0)
		var in_erholung: float = imp.figur.animation.current_animation_position
		pruefe(erholt and in_erholung < 0.1,
				"Ohne Eintrag in imp_rollen_weiterspielen beginnt der geteilte Clip von vorn (Stand %.2f s)" % in_erholung)

	for datei: String in dateien:
		DirAccess.remove_absolute(ordner.path_join(datei))
	DirAccess.remove_absolute(ordner)


## Ort und Maße aller Kollisionsquader der Arena. Sie bestimmen, wo Held und
## Gegner abprallen, und dürfen sich mit dem Bausatz nicht ändern.
func _kollisionsformen(probe: KampfProbe) -> Array[String]:
	var formen: Array[String] = []
	for koerper: StaticBody3D in _quader_der_arena(probe):
		for kind: Node in koerper.get_children():
			var form := kind as CollisionShape3D
			if form != null:
				formen.append("%s %s" % [koerper.position, (form.shape as BoxShape3D).size])
	return formen


func _quader_der_arena(probe: KampfProbe) -> Array[StaticBody3D]:
	var quader: Array[StaticBody3D] = []
	for kind: Node in probe.get_children():
		if kind is StaticBody3D:
			quader.append(kind as StaticBody3D)
	return quader


## Besteht die sichtbare Hülle des Quaders aus der Grundform, einem BoxMesh?
func _ist_grundform(koerper: StaticBody3D) -> bool:
	for kind: Node in koerper.get_children():
		var ansicht := kind as MeshInstance3D
		if ansicht != null and ansicht.mesh is BoxMesh:
			return true
	return false


## Wände sind die vier ersten Quader der Arena, danach folgen die Säulen.
func _grundformen(probe: KampfProbe, teil: String) -> int:
	var quader: Array[StaticBody3D] = _quader_der_arena(probe)
	var gewaehlt: Array[StaticBody3D] = quader.slice(0, 4) if teil == "wand" else quader.slice(4)
	return gewaehlt.filter(_ist_grundform).size()


## Ausdehnung aller sichtbaren Netze unter einem Knoten, in dessen eigenem Raum.
func _ausdehnung(wurzel: Node3D) -> AABB:
	var kasten := AABB()
	var erstes: bool = true
	for knoten: Node in wurzel.find_children("*", "MeshInstance3D", true, false):
		var netz := knoten as MeshInstance3D
		var teil: AABB = wurzel.global_transform.affine_inverse() * netz.global_transform * netz.get_aabb()
		kasten = teil if erstes else kasten.merge(teil)
		erstes = false
	return kasten


## Der Held läuft gegen die rechte Wand und gegen eine Säule und bleibt dort
## stehen, wo die Maße aus den Werten es verlangen.
func _pruefe_abprallen(probe: KampfProbe, wann: String) -> void:
	var held := probe.held
	var werte := probe.werte
	held.position = Vector3(werte.arena_breite * 0.5 - 2.0, 0.0, 0.0)
	Input.action_press("rechts")
	await warte(0.6)
	Input.action_release("rechts")
	var an_der_wand: float = werte.arena_breite * 0.5 - werte.held_radius
	pruefe(absf(held.position.x - an_der_wand) < 0.05, "%s: Der Held prallt an der Wand ab, bei x = %.2f (ist %.2f)" % [
			wann, an_der_wand, held.position.x])
	var saeule: Vector2 = werte.saeulen[0]
	held.position = Vector3(saeule.x, 0.0, saeule.y + 2.5)
	Input.action_press("hoch")
	await warte(0.6)
	Input.action_release("hoch")
	var an_der_saeule: float = saeule.y + werte.saeulen_groesse * 0.5 + werte.held_radius
	pruefe(absf(held.position.z - an_der_saeule) < 0.05, "%s: Der Held prallt an der Säule ab, bei z = %.2f (ist %.2f)" % [
			wann, an_der_saeule, held.position.z])


## Der Raum aus Bausatzteilen: Sie sind nur die sichtbare Hülle, die Kollision
## bleibt. Ohne Assets, etwa in einem frischen Klon, prüft der Test die
## Grundformen und den falschen Pfad. Liegt der Bausatz vor, prüft er
## zusätzlich, ob jedes Teil mit Pfad geladen ist und ob die Hülle so groß ist
## wie die Kollisionsform. Ein Teil mit leerem Pfad bleibt auch dann Grundform.
func _teste_raum() -> void:
	var leer := KampfWerte.new()
	for teil: String in leer.raum_teile:
		leer.raum_teile[teil] = ""
	var probe := await _neue_probe(false, leer)
	var formen_grund: Array[String] = _kollisionsformen(probe)
	pruefe(probe.raum_szenen.is_empty() and _grundformen(probe, "wand") == 4
			and _grundformen(probe, "saeule") == leer.saeulen.size() and probe.get_node("Boden") is MeshInstance3D,
			"Mit leeren Pfaden besteht der Raum aus Grundformen")
	pruefe(formen_grund.size() == 4 + leer.saeulen.size(), "Die Arena hat vier Wände und %d Säulen mit Kollision" % leer.saeulen.size())
	await _pruefe_abprallen(probe, "Mit Grundformen")

	# Die Werte der Probe: mit Assets der Bausatz, ohne Assets Grundformen und
	# je Teil eine Fehlermeldung mit dem Pfad.
	var werte := KampfWerte.new()
	probe = await _neue_probe(false, werte)
	pruefe(_kollisionsformen(probe) == formen_grund, "Mit den Werten der Probe stehen dieselben Kollisionsformen an denselben Stellen")
	var vorhanden: Array = werte.raum_teile.values().filter(func(pfad: String) -> bool: return FileAccess.file_exists(pfad))
	if vorhanden.is_empty():
		print("  --      Der Bausatz fehlt (%s), geprüft werden nur die Grundformen" % werte.raum_teile.get("wand", ""))
		pruefe(probe.raum_szenen.is_empty(), "Ohne Bausatz besteht der Raum aus Grundformen")
	else:
		# Ein Teil liegt da: Jedes Teil mit Pfad muss geladen sein, ein falscher
		# Pfad oder ein Ladefehler lässt den Test scheitern. Ein Teil mit leerem
		# Pfad bleibt Grundform.
		var erwartet: Array[String] = []
		var geladen: Array[String] = []
		for teil: String in KampfProbe.RAUM_TEILE:
			var pfad: String = werte.raum_teile.get(teil, "")
			if not pfad.is_empty():
				erwartet.append(teil)
			if probe.raum_szenen.has(teil):
				geladen.append(teil)
		pruefe(geladen == erwartet, "Jedes Teil mit Pfad ist aus dem Bausatz geladen, kein anderes (erwartet: %s, geladen: %s)" % [
				str(erwartet), str(geladen)])
		var waende_grund: int = 0 if "wand" in erwartet else 4
		var saeulen_grund: int = 0 if "saeule" in erwartet else werte.saeulen.size()
		pruefe(_grundformen(probe, "wand") == waende_grund and _grundformen(probe, "saeule") == saeulen_grund,
				"Wände und Säulen zeigen Bausatzteile, wo ein Pfad steht, sonst Grundformen (Grundformen erwartet: Wand %d, Säule %d, sind: Wand %d, Säule %d)" % [
				waende_grund, saeulen_grund, _grundformen(probe, "wand"), _grundformen(probe, "saeule")])
		var passend: int = 0
		for koerper: StaticBody3D in _quader_der_arena(probe):
			var kasten: AABB = _ausdehnung(koerper)
			var quader := (koerper.get_child(0) as CollisionShape3D).shape as BoxShape3D
			# Auf einen Millimeter genau, die Netze sind nicht exakt symmetrisch.
			if (kasten.size - quader.size).length() < 0.001 and kasten.get_center().length() < 0.001:
				passend += 1
			else:
				printerr("          Hülle %s um %s statt Quader %s bei %s" % [kasten.size, kasten.get_center(), quader.size, koerper.position])
		pruefe(passend == formen_grund.size(), "Die Hülle jedes Quaders ist so groß wie seine Kollisionsform (%d von %d)" % [passend, formen_grund.size()])
		if "boden" in erwartet:
			var boden: AABB = _ausdehnung(probe.get_node("Boden") as Node3D)
			pruefe(not probe.get_node("Boden") is MeshInstance3D and absf(boden.end.y) < 0.001,
					"Der Boden besteht aus Bausatzteilen, ihre Oberseite liegt auf Höhe 0 (ist %.3f)" % boden.end.y)
			pruefe(boden.position.x <= -(werte.arena_breite * 0.5 + 6.0) and boden.end.x >= werte.arena_breite * 0.5 + 6.0
					and boden.position.z <= -(werte.arena_tiefe * 0.5 + 6.0) and boden.end.z >= werte.arena_tiefe * 0.5 + 6.0,
					"Der Boden deckt die bisherige Bodenfläche (%s bis %s)" % [boden.position, boden.end])
		else:
			pruefe(probe.get_node("Boden") is MeshInstance3D, "Mit leerem Pfad zum Boden bleibt der Boden die Grundform")
	await _pruefe_abprallen(probe, "Mit den Werten der Probe")

	# Ein falscher Pfad zur Wand: Die Wände bestehen aus Grundformen, und die
	# Probe läuft. Die Fehlermeldung mit dem Pfad prüft der Test nicht, denn
	# test_basis.gd erfasst nur Skriptfehler. Sie ist von Hand geprüft (T09).
	var falsch := KampfWerte.new()
	falsch.raum_teile["wand"] = "res://assets/bausaetze/gibt_es_nicht.gltf"
	probe = await _neue_probe(false, falsch)
	pruefe(not probe.raum_szenen.has("wand") and _grundformen(probe, "wand") == 4, "Mit falschem Pfad zur Wand bestehen die Wände aus Grundformen")
	pruefe(_kollisionsformen(probe) == formen_grund, "Mit falschem Pfad zur Wand bleibt die Kollision gleich")
	await _pruefe_abprallen(probe, "Mit falschem Pfad zur Wand")
