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
	await _teste_imp_sprung()
	await _teste_ausweichen_vor_dem_sprung()
	await _teste_bodenschlag()
	await _teste_reaktion_imp()
	await _teste_reaktion_brecher()
	await _teste_wellen()
	await _teste_tod_und_neustart()
	await _teste_rollen(false)
	await _teste_rollen(true)
	await _teste_falscher_pfad_der_figur()
	await _teste_rollen_der_gegner(false)
	await _teste_rollen_der_gegner(true)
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


func _teste_stoss() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var links := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(-2.0, 0.0, 0.0), true)
	var rechts := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + Vector3(2.0, 0.0, 0.0), true)
	await _klick("stoss")
	await warte(0.3)
	pruefe(links.leben < links.max_leben and rechts.leben < rechts.max_leben, "Der Stoß trifft Gegner auf beiden Seiten")
	pruefe(links.position.distance_to(held.position) > 3.0 and rechts.position.distance_to(held.position) > 3.0, "Der Stoß wirft Gegner zurück")
	pruefe(held.stoss_bereitschaft < 0.2, "Der Stoß hat eine Abklingzeit")
	var leben_vorher := links.leben
	await _klick("stoss")
	await warte(0.1)
	pruefe(links.leben == leben_vorher, "Während der Abklingzeit gibt es keinen zweiten Stoß")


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
	pruefe(probe.gegner.size() == werte.imp_basis + 3 and brecher == 1, "Welle 2 bringt %d Imps und einen Brecher" % (werte.imp_basis + 2))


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
	if not mit_figur:
		werte.held_figur = ""
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var wie: String = "Mit Figur" if mit_figur else "Ohne Figur"
	if not mit_figur:
		pruefe(held.figur == null and held.animation == null, "Mit leerem Pfad besteht der Held aus Grundformen")
		var ohne_clip: Array[String] = held.rollen().filter(
				func(eine: String) -> bool: return werte.held_clips.get(eine, "") == "")
		pruefe(held.rollen().size() == 11 and ohne_clip.is_empty(),
				"Jede der elf Rollen hat einen Clip in den Werten (ohne Clip: %s)" % str(ohne_clip))
	elif _assets_der_figur_da(werte):
		# Figur oder eine Bibliothek liegt da: Ein falscher Pfad, ein Lade- oder
		# Skelettfehler lässt den Test scheitern.
		pruefe(held.figur != null and held.animation != null, "Die Figur %s ist vorhanden und geladen" % werte.held_figur)
		if held.figur != null:
			# Figur und Klinge färben sich gemeinsam bei Treffer, Ausweichen und Unverwundbarkeit.
			var netze: Array[Node] = held.figur.find_children("*", "MeshInstance3D", true, false)
			var ohne_faerbung: Array[Node] = netze.filter(
					func(netz: Node) -> bool: return (netz as MeshInstance3D).material_overlay == null)
			pruefe(netze.size() > 1 and ohne_faerbung.is_empty(), "Jedes Netz der Figur samt Klinge trägt die Färbung (ohne: %d von %d)" % [
					ohne_faerbung.size(), netze.size()])
	else:
		print("  --      Figur und Bibliotheken fehlen (%s), geprüft wird nur die Rolle" % werte.held_figur)

	await _pruefe_rolle(held, "stehen", wie + ", ohne Eingabe")
	Input.action_press("rechts")
	await warte(0.1)
	await _pruefe_rolle(held, "laufen", wie + ", mit Bewegung")
	await _pruefe_richtung(held, Vector3.RIGHT, wie + ", beim Laufen nach rechts")
	Input.action_release("rechts")
	await warte(0.1)
	await _pruefe_rolle(held, "stehen", wie + ", nach der Bewegung")
	await _pruefe_richtung(held, held.blick, wie + ", im Stehen")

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


## Ein falscher Pfad zur Figur: Der Held besteht aus Grundformen, und die Probe
## läuft. Die Fehlermeldung mit dem Pfad prüft der Test nicht, denn
## test_basis.gd erfasst nur Skriptfehler. Sie ist von Hand geprüft (T08).
func _teste_falscher_pfad_der_figur() -> void:
	var werte := KampfWerte.new()
	werte.held_figur = "res://assets/figuren/gibt_es_nicht.gltf"
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	pruefe(held.figur == null and held.animation == null, "Mit falschem Pfad zur Figur besteht der Held aus Grundformen")
	var imp := probe.gegner_erzeugen(Gegner.Art.IMP, held.position + held.blick * 1.6, true)
	await _klick("angriff_leicht")
	var getroffen := await warte_bis(func() -> bool: return imp.leben < imp.max_leben, 0.4)
	pruefe(getroffen, "Mit falschem Pfad zur Figur läuft die Probe: Der Schlag trifft")


## Clip je Rolle und Pfad der Figur einer Gegnerart aus den Werten.
func _clips_der_art(werte: KampfWerte, art: Gegner.Art) -> Dictionary[String, String]:
	return werte.imp_clips if art == Gegner.Art.IMP else werte.brecher_clips


func _figur_der_art(werte: KampfWerte, art: Gegner.Art) -> String:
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


## Die Rolle der Gegner folgt dem Zustand, ohne Figur genauso wie mit. Mit
## `mit_figur` gelten die Werte aus kampf_werte.gd, auf einem PC mit Assets
## prüft der Test dann zusätzlich den Clip jeder Rolle.
func _teste_rollen_der_gegner(mit_figur: bool) -> void:
	var werte := KampfWerte.new()
	if not mit_figur:
		werte.imp_figur = ""
		werte.brecher_figur = ""
	var wie: String = "Gegner mit Figur" if mit_figur else "Gegner ohne Figur"
	if not mit_figur:
		for art: Gegner.Art in [Gegner.Art.IMP, Gegner.Art.BRECHER]:
			var clips: Dictionary[String, String] = _clips_der_art(werte, art)
			var rollen: Array[String] = Gegner.rollen_der_art(art)
			var ohne_clip: Array[String] = rollen.filter(func(eine: String) -> bool: return clips.get(eine, "") == "")
			var unbekannt: Array = clips.keys().filter(func(eine: String) -> bool: return not eine in rollen)
			pruefe(ohne_clip.is_empty() and unbekannt.is_empty(), "%s: Jede Rolle hat einen Clip in den Werten, und jeder Eintrag ist eine Rolle (ohne Clip: %s, unbekannt: %s)" % [
					Gegner.Art.keys()[art], str(ohne_clip), str(unbekannt)])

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


## Ein falscher Pfad zur Figur des Brechers: Jeder Brecher besteht aus
## Grundformen, der Imp bleibt eine Figur, und die Probe läuft. Ebenso ein
## fehlender Clip des Imps. Die Fehlermeldungen prüft der Test nicht, denn
## test_basis.gd erfasst nur Skriptfehler. Sie sind von Hand geprüft (T17).
func _teste_fehler_der_gegnerfigur() -> void:
	var werte := KampfWerte.new()
	werte.brecher_figur = "res://assets/figuren/gibt_es_nicht.fbx"
	var probe := await _neue_probe(false, werte)
	var held := probe.held
	var brecher := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.2, true)
	var zweiter := probe.gegner_erzeugen(Gegner.Art.BRECHER, held.position - held.blick * 6.0, true)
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
	werte.imp_figur_groesse = 1.0
	werte.held_clip_tempo.clear()
	werte.imp_clip_tempo.clear()
	for rolle: String in werte.held_clips:
		werte.held_clips[rolle] = "test/lang"
	for rolle: String in werte.imp_clips:
		werte.imp_clips[rolle] = "test/lang"
	werte.imp_rollen_weiterspielen = ["angriff"]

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
