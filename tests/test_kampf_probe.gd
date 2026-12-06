extends "res://tests/test_basis.gd"
## Rauchtest der Kampf-Probe. Ersetzt nicht das Spielen, findet aber kaputte
## Angriffe, Ankündigungen, Wellen und den Neustart.
##
## Aufruf: godot --headless --path . --fixed-fps 60 --script res://tests/test_kampf_probe.gd


func _lauf() -> void:
	await _teste_schlagfolge()
	await _teste_schwerer_schlag_unterbricht_brecher()
	await _teste_stoss()
	await _teste_kriecher_sprung()
	await _teste_ausweichen_vor_dem_sprung()
	await _teste_bodenschlag()
	await _teste_wellen()
	await _teste_tod_und_neustart()


func _neue_probe(mit_wellen: bool) -> KampfProbe:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var probe: KampfProbe = (load("res://kampf_probe/kampf_probe.tscn") as PackedScene).instantiate()
	probe.wellen_aktiv = mit_wellen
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


func _teste_schlagfolge() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var kriecher := probe.gegner_erzeugen(Gegner.Art.KRIECHER, held.position + held.blick * 1.6, true)
	await _klick("angriff_leicht")
	var getroffen := await warte_bis(func() -> bool: return kriecher.leben < kriecher.max_leben, 0.4)
	pruefe(getroffen, "Der erste Schlag trifft einen Kriecher vor dem Helden")
	pruefe(kriecher.zustand == Gegner.Zustand.TAUMELN, "Ein leichter Treffer lässt den Kriecher taumeln")
	for i in 6:
		if not is_instance_valid(kriecher) or kriecher.zustand == Gegner.Zustand.TOT:
			break
		await warte(0.2)
		await _klick("angriff_leicht")
	await warte(0.3)
	pruefe(not is_instance_valid(kriecher) or kriecher.zustand == Gegner.Zustand.TOT, "Die Schlagfolge besiegt den Kriecher")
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
	var links := probe.gegner_erzeugen(Gegner.Art.KRIECHER, held.position + Vector3(-2.0, 0.0, 0.0), true)
	var rechts := probe.gegner_erzeugen(Gegner.Art.KRIECHER, held.position + Vector3(2.0, 0.0, 0.0), true)
	await _klick("stoss")
	await warte(0.3)
	pruefe(links.leben < links.max_leben and rechts.leben < rechts.max_leben, "Der Stoß trifft Gegner auf beiden Seiten")
	pruefe(links.position.distance_to(held.position) > 3.0 and rechts.position.distance_to(held.position) > 3.0, "Der Stoß wirft Gegner zurück")
	pruefe(held.stoss_bereitschaft < 0.2, "Der Stoß hat eine Abklingzeit")
	var leben_vorher := links.leben
	await _klick("stoss")
	await warte(0.1)
	pruefe(links.leben == leben_vorher, "Während der Abklingzeit gibt es keinen zweiten Stoß")


func _teste_kriecher_sprung() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var kriecher := probe.gegner_erzeugen(Gegner.Art.KRIECHER, held.position + held.blick * 3.5, true)
	var kuendigt_an := await warte_bis(func() -> bool: return kriecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	pruefe(kuendigt_an, "Der Kriecher kündigt seinen Sprung an")
	var getroffen := await warte_bis(func() -> bool: return held.leben < werte.held_leben, 1.5)
	pruefe(getroffen, "Der Sprung trifft einen Helden, der stehen bleibt")
	pruefe(is_equal_approx(werte.held_leben - held.leben, werte.kriecher_schaden), "Der Sprung macht den Schaden aus den Werten")


func _teste_ausweichen_vor_dem_sprung() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	var werte := probe.werte
	var kriecher := probe.gegner_erzeugen(Gegner.Art.KRIECHER, held.position + held.blick * 3.5, true)
	await warte_bis(func() -> bool: return kriecher.zustand == Gegner.Zustand.ANKUENDIGEN, 1.5)
	# Mitten in der Ankündigung quer zur Linie ausweichen. Die Unverwundbarkeit
	# ist vorbei, bevor der Sprung ankommt: Er darf nur nicht nachsteuern.
	await warte(werte.kriecher_ankuendigung * 0.4)
	var quer := _quer_zu(held.blick)
	Input.action_press(quer)
	await _klick("ausweichen")
	await warte(0.15)
	Input.action_release(quer)
	await warte(1.0)
	pruefe(kriecher.zustand != Gegner.Zustand.ANKUENDIGEN, "Der Kriecher ist gesprungen")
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


func _teste_wellen() -> void:
	var probe := await _neue_probe(true)
	var werte := probe.werte
	var erste := await warte_bis(func() -> bool: return probe.welle == 1, werte.erste_welle_nach + 0.5)
	pruefe(erste, "Die erste Welle beginnt nach kurzer Pause")
	await warte(werte.erscheinen_ankuendigung + werte.erscheinen_abstand * 4.0 + 0.2)
	pruefe(probe.gegner.size() == werte.kriecher_basis + 1, "Welle 1 bringt %d Kriecher" % (werte.kriecher_basis + 1))
	for einer: Gegner in probe.gegner.duplicate():
		einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
	var zweite := await warte_bis(func() -> bool: return probe.welle == 2, werte.wellen_pause + 1.0)
	pruefe(zweite, "Nach einer besiegten Welle folgt die nächste")
	await warte(werte.erscheinen_ankuendigung + werte.erscheinen_abstand * 6.0 + 0.2)
	var brecher: int = probe.gegner.filter(func(g: Gegner) -> bool: return g.art == Gegner.Art.BRECHER).size()
	pruefe(probe.gegner.size() == werte.kriecher_basis + 3 and brecher == 1, "Welle 2 bringt %d Kriecher und einen Brecher" % (werte.kriecher_basis + 2))


func _teste_tod_und_neustart() -> void:
	var probe := await _neue_probe(false)
	var held := probe.held
	held.leben = 1.0
	probe.gegner_erzeugen(Gegner.Art.KRIECHER, held.position + held.blick * 3.0, true)
	var tot := await warte_bis(func() -> bool: return held.zustand == Held.Zustand.TOT, 3.0)
	pruefe(tot, "Der Held stirbt, wenn sein Leben aufgebraucht ist")
	await _klick("neustart")
	await warte(0.1)
	var neue := current_scene as KampfProbe
	pruefe(neue != null and neue != probe, "R startet die Probe neu")
	pruefe(neue != null and neue.held.leben == neue.werte.held_leben and neue.welle == 0, "Nach dem Neustart hat der Held volles Leben")
