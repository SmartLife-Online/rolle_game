extends "res://tests/test_basis.gd"
## Test des Verteidigungseinsatzes am Durchbruch: Halten gegen Wellen in der
## Mischung des Heers, Erfolg, Tod und die Meldung an die Welt. Die Testfälle
## steuern Held und Gegner.
##
## Aufruf: godot --headless --path . --fixed-fps 60 --script res://tests/test_verteidigungs_einsatz.gd

## Gegner, die der laufende Einsatz gezeigt hat: Instanz → Art.
var _gesehen: Dictionary[int, Gegner.Art] = {}


func _lauf() -> void:
	await _teste_massstab()
	await _teste_halten_schliesst_durchbruch()
	await _teste_halten_mit_lebendem_gegner()
	await _teste_tod_laesst_durchbruch_offen()
	await _teste_tod_mit_kleiner_energie()
	await _teste_tod_ohne_nennenswerte_energie()
	await _teste_ohne_durchbruch_nicht_waehlbar()
	await _teste_ungueltiger_auftrag()
	await _teste_tag_der_welt()
	await _teste_endkampf_nach_dem_einsatz()
	await _teste_durchbruch_laeuft_aus()
	await _teste_hexer_in_wellen()
	await _teste_mischung_des_heers()
	await _teste_ungueltige_mischung()
	await _teste_eigene_welt()
	await _teste_attribute()
	await _teste_talente()


## Werte mit kurzen Wartezeiten und kurzer Dauer. Alles andere gilt wie im Spiel.
func _werte() -> KampfWerte:
	var werte := KampfWerte.new()
	werte.erste_welle_nach = 0.2
	werte.erscheinen_ankuendigung = 0.1
	werte.erscheinen_abstand = 0.05
	werte.verteidigung_dauer = 2.0
	werte.verteidigung_wellen_abstand = 0.6
	return werte


## Eine Welt ohne Bot mit einem offenen Durchbruch in diesem Abschnitt. Das
## Heer dort ist ausgewogen gemischt. Mit `leit` hat diese Rolle 60 % Anteil,
## die beiden anderen je 20 %.
func _welt_mit_durchbruch(nummer: int, leit: String = "") -> Welt:
	var welt := Welt.new(SimWerte.fuer_spiel(), 3, "mittel", Welt.OHNE_BOT, 0)
	var anteile: Dictionary[String, float] = {"belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0}
	for rolle in SimWerte.KERNROLLEN:
		anteile[rolle] = 1.0 / SimWerte.KERNROLLEN.size() if leit.is_empty() else 0.6 if rolle == leit else 0.2
	var fehler: String = welt.setze_mischung(nummer, anteile)
	if not fehler.is_empty():
		push_error("Die Welt nimmt die Mischung %s nicht an: %s" % [anteile, fehler])
	welt.front.oeffne_durchbruch(welt.front.abschnitte[nummer])
	return welt


## Die Option „verteidigen“ für diesen Abschnitt, wie die Welt sie heute anbietet.
func _verteidigen(welt: Welt, nummer: int) -> Option:
	for option in welt.optionen_held():
		if option.art == "verteidigen" and option.ziel == nummer:
			return option
	return null


## Ohne Welt legt der Einsatz selbst eine an.
func _neuer_einsatz(welt: Welt, option: Option, werte: KampfWerte) -> VerteidigungsEinsatz:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	_gesehen.clear()
	var einsatz: VerteidigungsEinsatz = (load("res://spiel/verteidigungs_einsatz.tscn") as PackedScene).instantiate()
	einsatz.welt = welt
	einsatz.option = option
	einsatz.werte = werte
	root.add_child(einsatz)
	current_scene = einsatz
	await warte(0.05)
	return einsatz


func _klick(aktion: String) -> void:
	Input.action_press(aktion)
	await physics_frame
	await physics_frame
	Input.action_release(aktion)
	await physics_frame


## Merkt sich jeden Gegner und besiegt ihn, sobald er erschienen ist, bis die
## Bedingung gilt.
func _halte_durch(einsatz: VerteidigungsEinsatz, bedingung: Callable, sekunden: float) -> bool:
	return await warte_bis(func() -> bool:
		for einer: Gegner in einsatz.gegner.duplicate():
			_gesehen[einer.get_instance_id()] = einer.art
			einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
		return bedingung.call(), sekunden)


## Spielt den Einsatz bis zum Ausgang: Der Held hält den Kreis oder fällt.
func _spiele_bis(einsatz: VerteidigungsEinsatz, art: String) -> void:
	if art == "tod":
		einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
		await warte(0.2)
		return
	einsatz.held.position = Vector3.ZERO
	await _halte_durch(einsatz, func() -> bool: return einsatz.ausgang != null, einsatz.halte_dauer + 3.0)


## Die Zeile des Ergebnisses nach einem ganz gehaltenen Kreis: die volle Energie aus den Werten der Welt.
func _volle_energie(welt: Welt) -> String:
	return "\nDer Held gewinnt %s Energie." % ("%.1f" % welt.werte.verteidigung_energie).replace(".", ",")


func _teste_massstab() -> void:
	for nummer: int in [1, 2, 3]:
		var welt: Welt = _welt_mit_durchbruch(1)
		for stockwerk: int in range(1, nummer):
			var stand: Hoelle = welt.hoelle.kopie()
			stand.waechter_bis = stockwerk
			stand.tiefste_reihe = welt.werte.hoelle_reihen - 1
			pruefe(welt.steige_ab(Option.new("energie", -1, 1), stand).is_empty(), "Abstieg aus Stockwerk %d" % stockwerk)
		welt.front.trupps.append(Trupp.new(welt.front.abschnitte[1].ort, 10.0, "bogenschuetzen"))
		welt.held.kraft = (nummer - 1) * 7
		welt.abgerechnete_augenhoehe = welt.held.augenhoehe()
		var werte: KampfWerte = _werte()
		var faktor: float = pow(1.5, nummer - 1)
		var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
		einsatz.held.position = Vector3.ZERO
		einsatz.held.leben = werte.held_leben * 0.5
		var erschienen: bool = await warte_bis(func() -> bool: return not einsatz.gegner.is_empty(), 1.0)
		pruefe(erschienen and einsatz._salve != null, "Erste Welle und Mauersalve in Stockwerk %d" % nummer)
		if not erschienen or einsatz._salve == null:
			continue
		var imp: Gegner = einsatz.gegner[0]
		pruefe(imp.art == Gegner.Art.IMP and imp.leben == werte.imp_leben * faktor
				and imp._schaden == werte.imp_schaden * faktor and imp._hieb_schaden == werte.imp_hieb_schaden * faktor,
				"Leben, Sprung und Hieb im Maßstab von Stockwerk %d" % nummer)
		pruefe(is_equal_approx(einsatz._salve._schaden / imp.max_leben, 5.0 * werte.verteidigung_salven_schaden / werte.imp_leben),
				"Ein Pfeil nimmt in Stockwerk %d denselben Lebensanteil" % nummer)
		var zweite: bool = await _halte_durch(einsatz, func() -> bool: return einsatz.halte_welle == 2, 1.0)
		pruefe(zweite and is_equal_approx(einsatz.held.leben / werte.held_leben, 0.65)
				and is_equal_approx(einsatz.energie(), 2.0 * faktor * einsatz.gehalten / einsatz.halte_dauer),
				"Zweite Welle heilt 15 %% und die Energie wächst mit der Zeit in Stockwerk %d" % nummer)
		await _spiele_bis(einsatz, "erfolg")
		pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "erfolg" and einsatz.fehler.is_empty()
				and welt.held.energie == 2.0 * faktor and welt.tag_offen, "Voller Lohn in Stockwerk %d" % nummer)


func _gesehene(art: Gegner.Art) -> int:
	return _gesehen.values().count(art)


func _hinweis(einsatz: VerteidigungsEinsatz) -> String:
	return einsatz._hinweis.text if einsatz._hinweis.visible else ""


## Imps, Brecher und Hexer jeder der nächsten Wellen. Der Held steht außerhalb
## des Kreises, damit die Zeit nicht läuft.
func _zaehle_wellen(einsatz: VerteidigungsEinsatz, wellen: int) -> Array[Vector3i]:
	einsatz.held.position = Vector3(einsatz.werte.verteidigung_radius + 2.0, 0.0, 0.0)
	var je_welle: Array[Vector3i] = []
	var bisher := Vector3i.ZERO
	for nummer in range(1, wellen + 1):
		await _halte_durch(einsatz, func() -> bool: return einsatz.halte_welle == nummer and einsatz._warteschlange.is_empty(), 3.0)
		var gesamt := Vector3i(_gesehene(Gegner.Art.IMP), _gesehene(Gegner.Art.BRECHER), _gesehene(Gegner.Art.HEXER))
		je_welle.append(gesamt - bisher)
		bisher = gesamt
	return je_welle


func _summe(je_welle: Array[Vector3i]) -> Vector3i:
	var summe := Vector3i.ZERO
	for welle in je_welle:
		summe += welle
	return summe


## Die Wellen folgen der Mischung des Heers am Durchbruch: Ausgewogen kommen sie
## wie vor T62, sonst kommt mehr von der Art der Leitrolle. Der Hinweis nennt sie.
func _teste_mischung_des_heers() -> void:
	var werte: KampfWerte = _werte()
	werte.erscheinen_abstand = 0.02
	var bisher: Array[Vector3i] = []
	for nummer in range(1, 7):
		bisher.append(Vector3i(werte.verteidigung_imps_je_welle, 1 if nummer % werte.verteidigung_brecher_jede_welle == 0 else 0,
				1 if nummer % werte.verteidigung_hexer_jede_welle == 0 else 0))
	var welt: Welt = _welt_mit_durchbruch(1)
	for rolle in welt.front.rollen:
		welt.front.abschnitte[1].mischung[rolle] = 1.0 / 6.0
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
	var ohne_hinweis: bool = einsatz.fehler.is_empty() and not _hinweis(einsatz).contains("Mehr ")
	var ausgewogen: Array[Vector3i] = await _zaehle_wellen(einsatz, 6)
	pruefe(ohne_hinweis and ausgewogen == bisher and _summe(bisher) == Vector3i(24, 3, 2),
			"Bei sechs gleichen Rollen kommen in jeder der sechs Wellen Art und Zahl wie vor T62, ohne Hinweis auf eine Art (%s)" % [ausgewogen])

	# Stelle der Art in den gezählten Wellen und ihr Name im Hinweis.
	var arten: Dictionary[String, int] = {"schnelle": 0, "fussvolk": 1, "fernkampf": 2}
	for leit in SimWerte.KERNROLLEN:
		welt = _welt_mit_durchbruch(1, leit)
		einsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
		var name_art: String = StrategieTeil.DAEMONEN_NAMEN[leit]
		var hinweis: bool = einsatz.fehler.is_empty() and _hinweis(einsatz).ends_with("\nMehr %s als sonst" % name_art)
		var wellen: Array[Vector3i] = await _zaehle_wellen(einsatz, 6)
		var summe: Vector3i = _summe(wellen)
		var stelle: int = arten[leit]
		pruefe(hinweis and summe[stelle] > _summe(bisher)[stelle] and mini(summe.x, mini(summe.y, summe.z)) >= 1,
				"Führen %s das Heer mit 60 %%, nennt der Hinweis sie, es kommen in sechs Wellen mehr von ihnen als ausgewogen, und die anderen bleiben vertreten (%s statt %s)" % [
				name_art, summe, _summe(bisher)])
		if leit == "fussvolk":
			pruefe(wellen == [Vector3i(2, 0, 0), Vector3i(2, 1, 0), Vector3i(3, 0, 0), Vector3i(2, 2, 0), Vector3i(3, 0, 0), Vector3i(2, 2, 1)],
					"Es kommen ganze Gegner, der Rest je Art zählt zur nächsten Welle (%s)" % [wellen])

	var folge: Array[Vector3i] = []
	var meldung: String = ""
	for ersatz: float in [0.0, 0.4, 0.15]:
		welt = _welt_mit_durchbruch(1)
		var fehler: String = welt.setze_mischung(1, {"schnelle": 0.29 if ersatz == 0.0 else 0.09, "flieger": 0.0 if ersatz == 0.0 else 0.2,
				"fussvolk": 0.51 - ersatz,
				"fernkampf": 0.05 if ersatz == 0.15 else 0.20, "belagerung": ersatz,
				"unterstuetzung": 0.15 if ersatz == 0.15 else 0.0})
		einsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
		var hinweis: String = _hinweis(einsatz)
		var wellen: Array[Vector3i] = await _zaehle_wellen(einsatz, 6)
		pruefe(fehler.is_empty() and einsatz.fehler.is_empty() and hinweis.ends_with("Mehr Höllengolems als sonst")
				and (ersatz == 0.0 or (wellen == folge and hinweis == meldung)),
				"Flugdämonen, Belagerungsdämonen und Beschwörer zählen vor Hinweis, Rundung und Restübertrag als Imps, Brecher und Hexer (%s)" % [wellen])
		folge = wellen
		meldung = hinweis

	for paket: String in ["belagerung", "magie", "flieger"]:
		var modell := SimWerte.fuer_spiel()
		modell.schalte_ab(paket)
		welt = Welt.new(modell, 3, "mittel", Welt.OHNE_BOT, 0)
		var anteile: Dictionary[String, float] = {"schnelle": 0.29, "fussvolk": 0.51, "fernkampf": 0.20}
		var ersatzarten: Dictionary[String, String] = {"flieger": "schnelle", "belagerung": "fussvolk", "unterstuetzung": "fernkampf"}
		for rolle in ersatzarten:
			if rolle in welt.front.rollen:
				anteile[rolle] = 0.15
				anteile[ersatzarten[rolle]] -= 0.15
		var fehler: String = welt.setze_mischung(1, anteile)
		welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
		einsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
		var hinweis: String = _hinweis(einsatz)
		var wellen: Array[Vector3i] = await _zaehle_wellen(einsatz, 6)
		pruefe(fehler.is_empty() and einsatz.fehler.is_empty() and hinweis == meldung and wellen == folge,
				"Ohne %s bleiben Hinweis und sechs Wellen bei gleichen Summen unverändert" % paket)

	# Knapp unter einem Drittel rundet die Toleranz auf. Der Rest danach bleibt
	# bei 0, statt negativ zu werden und einer Welle -1 Gegner zu geben.
	welt = _welt_mit_durchbruch(1)
	var knapp: Dictionary[String, float] = {"fussvolk": 0.333334, "schnelle": 0.333333, "fernkampf": 0.333333, "belagerung": 0.0, "unterstuetzung": 0.0, "flieger": 0.0}
	var abgelehnt: String = welt.setze_mischung(1, knapp)
	einsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
	var knappe_wellen: Array[Vector3i] = await _zaehle_wellen(einsatz, 6)
	pruefe(abgelehnt.is_empty() and einsatz.fehler.is_empty() and einsatz._halte_rest.values().all(func(rest: float) -> bool: return rest >= 0.0)
			and knappe_wellen == [Vector3i(3, 0, 0), Vector3i(4, 1, 0), Vector3i(4, 0, 1), Vector3i(4, 1, 0), Vector3i(4, 0, 0), Vector3i(4, 1, 1)],
			"Bei Anteilen knapp unter einem Drittel bleibt der Rest nie negativ, und die Hexer kommen in Welle 3 und 6 (%s)" % [knappe_wellen])


## Fehlerfall: Eine Mischung, die nicht gilt, lässt den Einsatz nicht beginnen. Die Meldung nennt die Werte.
func _teste_ungueltige_mischung() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	var option: Option = _verteidigen(welt, 1)
	var mischung: Dictionary[String, float] = welt.front.abschnitte[1].mischung
	var abgelehnt: bool = not welt.setze_mischung(1, {"fussvolk": 0.6, "schnelle": 0.4, "fernkampf": 0.4}).is_empty()
	mischung["fussvolk"] = 0.6
	mischung["schnelle"] = 0.4
	mischung["fernkampf"] = 0.4
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, option, _werte())
	await _halte_durch(einsatz, func() -> bool: return false, 1.0)
	pruefe(abgelehnt and einsatz.fehler.contains("Abschnitt 2") and einsatz.fehler.contains("zusammen 1.4 statt 1")
			and einsatz.fehler.contains(str(mischung)) and _hinweis(einsatz) == einsatz.fehler and _gesehen.is_empty()
			and not einsatz._kreis.visible and einsatz._meldung.text == "Der Einsatz beginnt nicht"
			and einsatz.ausgang == null and welt.tag == 0 and welt.statistik["verteidigen"] == 0,
			"Ergeben die Anteile zusammen 1,4, beginnt der Einsatz nicht, die Meldung im Bild nennt die Werte")

	welt = _welt_mit_durchbruch(1)
	option = _verteidigen(welt, 1)
	welt.front.abschnitte[1].mischung["fremd"] = 0.0
	einsatz = await _neuer_einsatz(welt, option, _werte())
	await _halte_durch(einsatz, func() -> bool: return false, 1.0)
	pruefe(einsatz.fehler.contains("unbekannte Rolle fremd") and _hinweis(einsatz) == einsatz.fehler and _gesehen.is_empty()
			and einsatz.ausgang == null and welt.tag == 0,
			"Mit einer unbekannten Rolle in der Mischung beginnt der Einsatz nicht und nennt sie")

	welt = _welt_mit_durchbruch(1)
	option = _verteidigen(welt, 1)
	welt.front.abschnitte[1].mischung["fernkampf"] = NAN
	einsatz = await _neuer_einsatz(welt, option, _werte())
	await _halte_durch(einsatz, func() -> bool: return false, 1.0)
	pruefe(einsatz.fehler.contains("Rolle fernkampf ist keine endliche Zahl") and _gesehen.is_empty() and einsatz.ausgang == null,
			"Mit einem Anteil, der keine endliche Zahl ist, beginnt der Einsatz nicht")


## Jede so vielte Welle aus den Werten bringt einen Hexer, mit 0 keine.
func _teste_hexer_in_wellen() -> void:
	for jede: int in [3, 0]:
		var welt: Welt = _welt_mit_durchbruch(1)
		var werte: KampfWerte = _werte()
		werte.verteidigung_dauer = 10.0
		werte.verteidigung_brecher_jede_welle = 2
		werte.verteidigung_hexer_jede_welle = jede
		var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
		var dritte: bool = await _halte_durch(einsatz,
				func() -> bool: return einsatz.halte_welle == 3 and einsatz._warteschlange.is_empty() and not einsatz.gegner.is_empty(), 3.0)
		var hexer: int = 1 if jede > 0 else 0
		pruefe(dritte and _gesehene(Gegner.Art.HEXER) == hexer and _gesehene(Gegner.Art.BRECHER) == 1
				and _gesehene(Gegner.Art.IMP) == 3 * werte.verteidigung_imps_je_welle,
				"Mit verteidigung_hexer_jede_welle = %d bringen drei Wellen %d Hexer (gesehen %d)" % [
				jede, hexer, _gesehene(Gegner.Art.HEXER)])


## Happy Path: Der Held hält den Punkt, und der Durchbruch ist danach geschlossen.
func _teste_halten_schliesst_durchbruch() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
	var werte: KampfWerte = _werte()
	var energie_vorher: float = welt.held.energie
	var erz_vorher: float = welt.erz
	var lohn: float = welt.werte.verteidigung_energie
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	pruefe(einsatz.fehler.is_empty() and einsatz.ausgang == null and einsatz._kreis.visible and einsatz.haelt_kreis()
			and is_equal_approx(einsatz.halte_dauer, werte.verteidigung_dauer) and einsatz.rng.seed == hash([welt.seed_wert, welt.tag]),
			"Der Einsatz beginnt am offenen Durchbruch, der Held steht im Kreis, der Zufall folgt aus Seed und Tag der Welt")

	# Glut: Der Stoß kostet sie auch im Einsatz.
	await _klick("stoss")
	var glut_nach_stoss: float = einsatz.held.glut
	pruefe(einsatz.gegner.is_empty() and is_equal_approx(glut_nach_stoss, werte.glut_max - werte.stoss_glut)
			and absf(einsatz._glut_balken.value - glut_nach_stoss / werte.glut_max * 100.0) < 0.02,
			"Der Stoß kostet im Einsatz Glut, der Balken zeigt sie (Glut %.1f)" % glut_nach_stoss)

	# Außerhalb des Kreises kommen die Wellen, die Zeit läuft nicht.
	einsatz.held.position = Vector3(werte.verteidigung_radius + 2.0, 0.0, 0.0)
	einsatz.held.leben = 50.0
	var gehalten: float = einsatz.gehalten
	var erste: bool = await _halte_durch(einsatz, func() -> bool: return einsatz.halte_welle == 1, 2.0)
	var leben_erste: float = einsatz.held.leben
	var zweite: bool = await _halte_durch(einsatz,
			func() -> bool: return einsatz.halte_welle == 2 and einsatz._warteschlange.is_empty() and not einsatz.gegner.is_empty(), 2.0)
	pruefe(erste and zweite and _gesehene(Gegner.Art.IMP) == 2 * werte.verteidigung_imps_je_welle and _gesehene(Gegner.Art.BRECHER) == 1,
			"Wellen kommen in festem Abstand: nach zwei Wellen %d Imps und %d Brecher" % [
			_gesehene(Gegner.Art.IMP), _gesehene(Gegner.Art.BRECHER)])
	pruefe(is_equal_approx(leben_erste, 50.0) and is_equal_approx(einsatz.held.leben, 50.0 + werte.held_leben * werte.verteidigung_heilung_je_welle),
			"Jede Welle nach der ersten heilt den Helden (Leben %.0f nach %.0f)" % [einsatz.held.leben, leben_erste])
	pruefe(not einsatz.haelt_kreis() and einsatz.gehalten == gehalten and _hinweis(einsatz).contains("Durchbruch in Abschnitt 2")
			and _hinweis(einsatz).contains("in den Kreis!"), "Außerhalb des Kreises läuft die Zeit nicht, der Hinweis steht im Bild")
	pruefe(gehalten > 0.0 and gehalten < einsatz.halte_dauer and lohn > 0.0
			and is_equal_approx(einsatz.energie(), lohn * gehalten / einsatz.halte_dauer)
			and _hinweis(einsatz).ends_with(" · Energie %s von %s" % [einsatz._zahl(einsatz.energie()), einsatz._zahl(lohn)])
			and einsatz._info.text.contains("Energie %s   " % einsatz._zahl(einsatz.energie())),
			"Die Energie wächst nur mit der gehaltenen Zeit, Hinweis und Kopfzeile zeigen sie (%.2f von %.1f)" % [einsatz.energie(), lohn])
	pruefe(welt.tag == 0 and abschnitt.durchbruch_tage == welt.werte.durchbruch_dauer and welt.statistik["verteidigen"] == 0
			and welt.held.energie == energie_vorher,
			"Solange der Einsatz läuft, ist die Welt unverändert")
	pruefe(einsatz.held.glut > glut_nach_stoss and einsatz.held.glut <= werte.glut_max,
			"Mit Gegnern im Raum wächst die Glut über die Zeit (Glut %.1f nach %.1f)" % [einsatz.held.glut, glut_nach_stoss])

	await _spiele_bis(einsatz, "erfolg")
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "erfolg" and einsatz.ausgang.energie == lohn and einsatz.ausgang.erz == 0.0
			and einsatz.ausgang.funde.is_empty() and einsatz.fehler.is_empty()
			and gemeldet.size() == 1 and gemeldet[0] == einsatz.ausgang and einsatz.gehalten >= einsatz.halte_dauer,
			"Hält der Held den Kreis, meldet der Einsatz einmal den Ausgang „erfolg“ mit der vollen Energie, ohne Erz und Funde")
	pruefe(is_equal_approx(welt.held.energie, energie_vorher + lohn) and welt.erz == erz_vorher and einsatz.ausgang.energie_angekommen == lohn,
			"Der Held gewinnt die Energie der Verteidigung, die Basis bekommt kein Erz")
	pruefe(abschnitt.durchbruch_tage == welt.werte.durchbruch_dauer and welt.statistik["durchbrueche_geschlossen"] == 0
			and welt.statistik["verteidigen"] == 1 and welt.tag == 0 and welt.tag_offen
			and welt.held.tode == 0 and welt.held.regeneration == 0,
			"Der Tag bleibt offen, der Durchbruch schließt noch nicht")
	pruefe(einsatz.gegner.is_empty() and not einsatz._kreis.visible and einsatz._meldung.text == "Punkt gehalten"
			and _hinweis(einsatz) == "Der Durchbruch in Abschnitt 2 schließt mit dem Tageswechsel.\nDer Held gewinnt 2,0 Energie."
			and _volle_energie(welt) == "\nDer Held gewinnt 2,0 Energie.",
			"Danach sind keine Gegner mehr da, das Ergebnis steht mit der Energie im Bild")
	var endzeit: float = einsatz._spielzeit
	einsatz.held.aendere_glut(-1.0)
	var glut_am_ende: float = einsatz.held.glut
	await warte(1.0)
	pruefe(endzeit > 0.0 and einsatz._spielzeit == endzeit and einsatz.gegner.is_empty() and welt.tag == 0,
			"Nach dem Ausgang steht der Einsatz: keine Zeit, keine Wellen, kein Tageswechsel")
	pruefe(glut_am_ende < werte.glut_max and einsatz.held.glut == glut_am_ende, "Ohne Gegner im Raum wächst die Glut nicht")
	pruefe(welt.beende_tag().is_empty() and welt.tag == 1 and abschnitt.durchbruch_tage == 0
			and welt.statistik["durchbrueche_geschlossen"] == 1 and is_equal_approx(welt.held.energie, energie_vorher + lohn),
			"Erst „Tag beenden“ schließt den Durchbruch, ein Tag ist vergangen")


func _teste_halten_mit_lebendem_gegner() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	var werte: KampfWerte = _werte()
	werte.verteidigung_dauer = 0.5
	werte.verteidigung_imps_je_welle = 1
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	var schritt: float = einsatz.get_process_delta_time()
	var letzter_schritt: bool = await warte_bis(func() -> bool:
		return einsatz.gehalten + schritt >= einsatz.halte_dauer, 1.0)
	pruefe(letzter_schritt and einsatz.ausgang == null and einsatz.gehalten < einsatz.halte_dauer
			and einsatz.gegner.size() == 1 and einsatz.gegner[0].leben > 0.0,
			"Unmittelbar vor Ablauf der Haltezeit lebt der Imp")
	await physics_frame
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "erfolg" and einsatz.fehler.is_empty()
			and einsatz.gegner.is_empty() and einsatz.besiegt_gesamt == 0,
			"Die Haltezeit endet sofort mit Erfolg und räumt den lebenden Gegner ab")
	await warte(1.0)
	pruefe(gemeldet.size() == 1 and gemeldet[0] == einsatz.ausgang and welt.statistik["verteidigen"] == 1
			and welt.tag == 0 and einsatz.gegner.is_empty(),
			"Der Einsatz meldet den Erfolg einmal, die Welt verarbeitet ihn einmal und es kommen keine Gegner mehr")


## Fehlerfall: Der Held stirbt, der Durchbruch bleibt offen, die Welt zählt einen Tod.
func _teste_tod_laesst_durchbruch_offen() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	welt.werte.tod_beute_verlust = 0.25
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
	var energie_vorher: float = welt.held.energie
	var lohn: float = welt.werte.verteidigung_energie
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), _werte())
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	# Der Held hält den Kreis die halbe Zeit, dann fällt er.
	await _halte_durch(einsatz, func() -> bool: return einsatz.gehalten >= einsatz.halte_dauer * 0.5, einsatz.halte_dauer)
	await _spiele_bis(einsatz, "tod")
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "tod" and gemeldet.size() == 1 and einsatz.fehler.is_empty(),
			"Der Tod beendet den Einsatz mit dem Ausgang „tod“")
	var getragen: float = einsatz.ausgang.energie
	var bleibt: float = 1.0 - welt.werte.tod_beute_verlust
	pruefe(getragen >= lohn * 0.5 and getragen < lohn * 0.75 and is_equal_approx(getragen, lohn * einsatz.gehalten / einsatz.halte_dauer)
			and bleibt < 1.0 and is_equal_approx(einsatz.ausgang.energie_angekommen, getragen * bleibt)
			and is_equal_approx(welt.held.energie, energie_vorher * (1.0 - welt.werte.tod_energie_verlust) + getragen * bleibt)
			and welt.erz == 0.0,
			"Nach halber Haltezeit meldet der Einsatz die halbe Energie, beim Tod kommt davon nur ein Teil an (%.2f von %.2f)" % [
			einsatz.ausgang.energie_angekommen, getragen])
	pruefe(_hinweis(einsatz).contains("\nDer Held gewinnt %s Energie. Beim Tod gehen 25 %% der getragenen Energie verloren.\n" %
			einsatz._zahl(getragen * bleibt)), "Das Ergebnis nennt, wie viel der Energie ankommt")
	pruefe(welt.held.tode == 1 and welt.held.regeneration == 0 and welt.tag == 0 and welt.tag_offen
			and welt.optionen_held().is_empty(), "Die Welt zählt einen Tod, die Regeneration beginnt noch nicht")
	pruefe(einsatz._meldung.text == "Gefallen am Durchbruch"
			and _hinweis(einsatz).contains("Der Durchbruch in Abschnitt 2 ist nicht geschlossen.")
			and _hinweis(einsatz).contains("Der Held regeneriert nach dem Tageswechsel 1 Tag."),
			"Offener Durchbruch und kommende Regeneration stehen im Bild")
	await _klick("neustart")
	await warte(0.1)
	pruefe(current_scene == einsatz and einsatz.ausgang.art == "tod" and welt.statistik["verteidigen"] == 1,
			"In einer Welt von außen startet R den Einsatz nicht neu")
	pruefe(welt.beende_tag().is_empty() and abschnitt.durchbruch_tage == welt.werte.durchbruch_dauer - 1
			and welt.statistik["durchbrueche_geschlossen"] == 0
			and welt.held.regeneration == welt.werte.tod_regeneration[0] and welt.optionen_held().is_empty(),
			"Nach „Tag beenden“ bleibt der Durchbruch offen, noch %d Tage, und der Held regeneriert" % abschnitt.durchbruch_tage)


func _teste_tod_mit_kleiner_energie() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), _werte())
	einsatz.gehalten = einsatz.halte_dauer / 16.0
	await _spiele_bis(einsatz, "tod")
	pruefe(is_equal_approx(einsatz.ausgang.energie, 0.125) and is_equal_approx(einsatz.ausgang.energie_angekommen, 0.0625)
			and _hinweis(einsatz).contains("Der Held gewinnt 0,1 Energie. Beim Tod gehen 50 % der getragenen Energie verloren."),
			"Auch wenn beide Mengen auf 0,1 runden, bleibt der Verlust sichtbar")


## Fällt der Held gleich zu Beginn, nennt das Ergebnis keine Energie von 0,0.
func _teste_tod_ohne_nennenswerte_energie() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	var werte: KampfWerte = _werte()
	werte.verteidigung_dauer = 20.0
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
	await _spiele_bis(einsatz, "tod")
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "tod" and einsatz.fehler.is_empty()
			and einsatz.ausgang.energie < 0.05 and einsatz._zahl(einsatz.ausgang.energie) == "0,0",
			"Der Held fällt, bevor er nennenswert Energie gewonnen hat (%.3f)" % einsatz.ausgang.energie)
	pruefe(_hinweis(einsatz) == "Der Durchbruch in Abschnitt 2 ist nicht geschlossen.\nDer Held regeneriert nach dem Tageswechsel 1 Tag.",
			"Das Ergebnis nennt dann keine Energie")


## Ohne offenen Durchbruch bieten weder Welt noch Strategie-Teil den Einsatz
## an, und der Einsatz selbst beginnt nicht.
func _teste_ohne_durchbruch_nicht_waehlbar() -> void:
	var welt := Welt.new(SimWerte.fuer_spiel(), 3, "mittel", Welt.OHNE_BOT, 0)
	var schirm: StrategieTeil = (load("res://spiel/strategie.tscn") as PackedScene).instantiate()
	schirm.welt = welt
	root.add_child(schirm)
	var knoepfe: int = 0
	for knopf: Button in schirm._einsaetze.get_children():
		if knopf.text.contains("verteidigen"):
			knoepfe += 1
	pruefe(_verteidigen(welt, 1) == null and knoepfe == 0,
			"Ohne offenen Durchbruch bieten Welt und Strategie-Teil keinen Verteidigungseinsatz an")
	schirm.queue_free()
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, Option.new("verteidigen", 1), _werte())
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	await _halte_durch(einsatz, func() -> bool: return false, 1.0)
	pruefe(einsatz.fehler.contains("heute nicht an") and _hinweis(einsatz) == einsatz.fehler and _gesehen.is_empty()
			and not einsatz._kreis.visible and einsatz._meldung.text == "Der Einsatz beginnt nicht",
			"Ohne offenen Durchbruch beginnt der Einsatz nicht und nennt den Grund")
	pruefe(gemeldet.is_empty() and einsatz.ausgang == null and welt.tag == 0 and welt.statistik["verteidigen"] == 0,
			"Die Welt bleibt dabei unverändert")


## Ein Auftrag, der nicht gilt, beginnt nicht und ändert die Welt nicht.
func _teste_ungueltiger_auftrag() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	var option: Option = _verteidigen(welt, 1)
	welt.held.regeneration = 2
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, option, _werte())
	var regeneration: bool = einsatz.fehler.contains("heute nicht an")
	welt.held.regeneration = 0
	einsatz = await _neuer_einsatz(welt, null, _werte())
	pruefe(regeneration and einsatz.fehler.contains("Es fehlt die Option") and welt.tag == 0,
			"Während der Regeneration und ohne Option beginnt der Einsatz nicht")
	for option_energie in welt.optionen_held():
		if option_energie.art == "energie":
			einsatz = await _neuer_einsatz(welt, option_energie, _werte())
	pruefe(einsatz.option != null and einsatz.option.art == "energie" and einsatz.fehler.contains("nur den Einsatz „verteidigen“"),
			"Eine andere Einsatzart spielt der Verteidigungseinsatz nicht")
	var werte: KampfWerte = _werte()
	werte.verteidigung_dauer = 0.0
	einsatz = await _neuer_einsatz(welt, option, werte)
	var ohne_dauer: bool = einsatz.fehler.contains("verteidigung_dauer = 0")
	werte = _werte()
	werte.verteidigung_wellen_abstand = 0.0
	einsatz = await _neuer_einsatz(welt, option, werte)
	pruefe(ohne_dauer and einsatz.fehler.contains("verteidigung_wellen_abstand = 0") and einsatz.ausgang == null and welt.tag == 0,
			"Ohne Dauer oder ohne Wellenabstand beginnt der Einsatz nicht und nennt die Werte")
	var bot_welt := Welt.new(SimWerte.fuer_spiel(), 3, "mittel", "gemischt", 0)
	bot_welt.front.oeffne_durchbruch(bot_welt.front.abschnitte[1])
	option = _verteidigen(bot_welt, 1)
	var statistik: Dictionary[String, int] = bot_welt.statistik.duplicate()
	einsatz = await _neuer_einsatz(bot_welt, option, _werte())
	await warte(0.5)
	pruefe(option != null and einsatz.fehler.contains("Bot") and einsatz.gegner.is_empty() and einsatz.ausgang == null
			and bot_welt.tag == 0 and bot_welt.statistik == statistik,
			"Auch eine gültige Option startet in einer Welt mit Bot keinen Einsatz")


## Der Einsatz endet vor dem Tageswechsel, das Bild nennt nur seinen Ausgang. Was danach
## mit „Tag beenden“ an der Front geschieht, entscheidet, ob der Durchbruch als geschlossen
## gilt. Die Energie bleibt dem Helden.
func _teste_tag_der_welt() -> void:
	var welt: Welt = _welt_mit_durchbruch(0)
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
	abschnitt.zustand = 0.01
	await _pruefe_vor_dem_tageswechsel(welt, 0, "erfolg")
	var energie: float = welt.held.energie
	pruefe(welt.beende_tag().is_empty() and abschnitt.linie == 1 and welt.statistik["linien_gefallen"] == 1
			and welt.statistik["durchbrueche_geschlossen"] == 0 and welt.held.energie == energie,
			"Fällt die Linie mit dem Tageswechsel, gilt der Durchbruch nicht als geschlossen, die Energie bleibt dem Helden")
	welt = _welt_mit_durchbruch(1)
	welt.werte.max_tage = 1
	await _pruefe_vor_dem_tageswechsel(welt, 1, "erfolg")
	energie = welt.held.energie
	pruefe(welt.beende_tag().is_empty() and welt.ende == "zeitlimit" and welt.tag == 1
			and welt.statistik["durchbrueche_geschlossen"] == 0 and welt.held.energie == energie,
			"Endet die Welt mit dem Tageswechsel, bleibt die Energie verbucht, der Durchbruch gilt nicht als geschlossen")


## Spielt die Verteidigung bis zum Ausgang und prüft Welt und Bild vor dem Tageswechsel.
func _pruefe_vor_dem_tageswechsel(welt: Welt, nummer: int, art: String) -> void:
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[nummer]
	var tage: int = abschnitt.durchbruch_tage
	var linie: int = abschnitt.linie
	var energie_vorher: float = welt.held.energie
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, nummer), _werte())
	await _spiele_bis(einsatz, art)
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == art and einsatz.fehler.is_empty()
			and welt.tag == 0 and welt.tag_offen and welt.ende.is_empty() and welt.statistik["endkaempfe"] == 0
			and abschnitt.linie == linie and abschnitt.durchbruch_tage == tage
			and (art == "tod" or is_equal_approx(welt.held.energie, energie_vorher + welt.werte.verteidigung_energie)),
			"Vor dem Tageswechsel hat die Front noch nicht gerechnet, Abschnitt %d ist unverändert" % (nummer + 1))
	var erwartet: String = "Der Durchbruch in Abschnitt %d schließt mit dem Tageswechsel." % (nummer + 1) + _volle_energie(welt)
	if art == "tod":
		erwartet = "Der Durchbruch in Abschnitt %d ist nicht geschlossen.\nDer Held gewinnt %s Energie. Beim Tod gehen 50 %% der getragenen Energie verloren.\nDer Held regeneriert nach dem Tageswechsel 1 Tag." % [
				nummer + 1, einsatz._zahl(einsatz.ausgang.energie_angekommen)]
	pruefe(einsatz._meldung.text == ("Punkt gehalten" if art == "erfolg" else "Gefallen am Durchbruch")
			and _hinweis(einsatz) == erwartet, "Das Bild nennt den Ausgang des Einsatzes („%s“) und was der Tageswechsel bringt" % art)


## Fällt mit dem Tageswechsel nach einer Verteidigung die letzte Linie, gibt es einen Endkampf.
func _teste_endkampf_nach_dem_einsatz() -> void:
	await _pruefe_endkampf(0, "erfolg", 5, 0)
	await _pruefe_endkampf(1, "erfolg", 5, 1)
	await _pruefe_endkampf(1, "tod", 5, 0)
	await _pruefe_endkampf(1, "erfolg", 1, 0)
	await _pruefe_endkampf(1, "erfolg", 5, 0, true)


func _pruefe_endkampf(nummer: int, art: String, durchbruch_tage: int, geschlossen: int,
		erste_linie_faellt: bool = false) -> void:
	var welt: Welt = _welt_mit_durchbruch(0)
	welt.profil.endkampf = 1.0
	var verteidigt: Front.Abschnitt = welt.front.abschnitte[0]
	verteidigt.durchbruch_tage = durchbruch_tage
	if erste_linie_faellt:
		verteidigt.zustand = 0.01
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[nummer]
	var letzte_linie: int = welt.werte.linien_je_abschnitt - 1
	abschnitt.linie = letzte_linie
	abschnitt.zustand = 0.01
	await _pruefe_vor_dem_tageswechsel(welt, 0, art)
	pruefe(welt.beende_tag().is_empty() and welt.tag == 1 and welt.statistik["endkaempfe"] == 1 and welt.ende.is_empty()
			and welt.statistik["linien_gefallen"] == (2 if erste_linie_faellt else 1) and abschnitt.linie == letzte_linie
			and welt.statistik["durchbrueche_geschlossen"] == geschlossen
			and welt.held.regeneration == (welt.werte.tod_regeneration[0] if art == "tod" else 0),
			"Mit „Tag beenden“ fällt die letzte Linie in Abschnitt %d, der Endkampf wird gewonnen (%s, %d geschlossen)" % [
			nummer + 1, art, geschlossen])


func _teste_durchbruch_laeuft_aus() -> void:
	var welt: Welt = _welt_mit_durchbruch(1)
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
	abschnitt.durchbruch_tage = 1
	await _pruefe_vor_dem_tageswechsel(welt, 1, "erfolg")
	pruefe(welt.beende_tag().is_empty() and welt.tag == 1 and abschnitt.durchbruch_tage == 0
			and welt.statistik["durchbrueche_geschlossen"] == 0,
			"Am letzten Tag läuft der Durchbruch trotz erfolgreichem Halten von selbst aus")


## Als eigene Szene gestartet legt der Einsatz eine Welt mit offenem Durchbruch an, und R startet einen neuen.
func _teste_eigene_welt() -> void:
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(null, null, _werte())
	var welt: Welt = einsatz.welt
	pruefe(welt != null and welt.spieler == null and einsatz.option.art == "verteidigen" and einsatz.fehler.is_empty()
			and welt.front.abschnitte[einsatz.option.ziel].durchbruch_tage > 0 and einsatz._kreis.visible,
			"Ohne übergebene Welt beginnt der Einsatz in einer neuen Welt ohne Bot mit offenem Durchbruch")
	await _spiele_bis(einsatz, "tod")
	pruefe(welt.held.tode == 1 and _hinweis(einsatz).contains("R: neuer Einsatz"), "Auch die eigene Welt erhält den Ausgang")
	await _klick("neustart")
	await warte(0.1)
	var neuer := current_scene as VerteidigungsEinsatz
	pruefe(neuer != null and neuer != einsatz and neuer.welt != welt and neuer.ausgang == null and neuer._kreis.visible,
			"R startet einen neuen Einsatz in einer neuen Welt")


## Der Held kämpft mit den Attributen der Welt, ohne übergebene Welt mit dem
## Probestand. Ein Attribut ohne Wirkung lässt den Einsatz nicht beginnen.
func _teste_attribute() -> void:
	var grund := KampfWerte.new()
	var leben: float = grund.held_leben * (pow(1.045, 3) * 1.08 + 1.0 / 3.0)
	var welt: Welt = _welt_mit_durchbruch(1)
	welt.held.kraft = 3
	welt.held.attribute = {"staerke": 1, "zaehigkeit": 2, "macht": 3}
	var werte: KampfWerte = _werte()
	werte.probe_attribute = {"staerke": 9, "zaehigkeit": 9, "macht": 9}
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
	pruefe(einsatz.fehler.is_empty() and einsatz._kreis.visible and is_equal_approx(einsatz.held.leben, leben) and leben > grund.held_leben
			and is_equal_approx(einsatz.held.glut, grund.glut_max + 5.0 * grund.macht_glut_je_punkt)
			and is_equal_approx(werte.schlag_schaden[0], grund.schlag_schaden[0] * (pow(1.045, 3) * 1.06 + 1.0 / 3.0))
			and is_equal_approx(werte.stoss_schaden, grund.stoss_schaden * (pow(1.045, 3) * 1.10 + 1.0 / 3.0)),
			"Der Held verteidigt mit den Attributen der Welt, der Probestand zählt nicht (Leben %.0f, Glut %.0f)" % [
			einsatz.held.leben, einsatz.held.glut])

	welt = _welt_mit_durchbruch(1)
	var option: Option = _verteidigen(welt, 1)
	welt.held.attribute["glueck"] = 1
	einsatz = await _neuer_einsatz(welt, option, _werte())
	await _halte_durch(einsatz, func() -> bool: return false, 1.0)
	pruefe(einsatz.fehler.contains("glueck") and _hinweis(einsatz) == einsatz.fehler and _gesehen.is_empty()
			and not einsatz._kreis.visible and einsatz._meldung.text == "Der Einsatz beginnt nicht"
			and einsatz.ausgang == null and welt.tag == 0 and welt.statistik["verteidigen"] == 0,
			"Mit einem Attribut ohne Wirkung beginnt der Einsatz nicht, die Meldung im Bild nennt das Attribut")

	werte = _werte()
	werte.probe_attribute = {"zaehigkeit": 2}
	einsatz = await _neuer_einsatz(null, null, werte)
	pruefe(einsatz.fehler.is_empty() and is_equal_approx(einsatz.held.leben, grund.held_leben * 1.04), "Ohne übergebene Welt gilt der Probestand")
	einsatz = await _neuer_einsatz(null, null, _werte())
	pruefe(einsatz.fehler.is_empty() and einsatz.held.leben == grund.held_leben and einsatz.held.glut == grund.glut_max,
			"Mit leerem Probestand spielt der Einsatz ohne übergebene Welt mit den Grundwerten")


## Der Held verteidigt mit den Talenten der Welt: mehr Leben, und jede Welle nach
## der ersten heilt ihn stärker. Der Probestand zählt in einer Welt nicht.
func _teste_talente() -> void:
	var grund := KampfWerte.new()
	var heilung: float = grund.verteidigung_heilung_je_welle + grund.bollwerk_heilung
	var welt: Welt = _welt_mit_durchbruch(1)
	welt.held.kraft = 8
	var gewaehlt: bool = true
	for nr: int in 3:
		gewaehlt = gewaehlt and welt.waehle_talent("bollwerk").is_empty()
	var werte: KampfWerte = _werte()
	werte.probe_talente = {"klinge": 5}
	var einsatz: VerteidigungsEinsatz = await _neuer_einsatz(welt, _verteidigen(welt, 1), werte)
	pruefe(gewaehlt and einsatz.fehler.is_empty() and einsatz._kreis.visible
			and is_equal_approx(einsatz.held.leben, grund.held_leben * (pow(1.045, 8) * 1.04 + 1.0 / 3.0) * 1.25) and grund.bollwerk_leben > 0.0
			and is_equal_approx(werte.verteidigung_heilung_je_welle, heilung) and werte.schlag_nachlauf == grund.schlag_nachlauf
			and werte.schwer_ladezeit == grund.schwer_ladezeit,
			"Der Held verteidigt mit den Talenten der Welt, der Probestand zählt nicht (Leben %.0f)" % einsatz.held.leben)
	einsatz.held.position = Vector3(werte.verteidigung_radius + 2.0, 0.0, 0.0)
	einsatz.held.leben = 50.0
	var erste: bool = await _halte_durch(einsatz, func() -> bool: return einsatz.halte_welle == 1, 2.0)
	var leben_erste: float = einsatz.held.leben
	var zweite: bool = await _halte_durch(einsatz, func() -> bool: return einsatz.halte_welle == 2, 2.0)
	pruefe(erste and zweite and is_equal_approx(leben_erste, 50.0) and is_equal_approx(einsatz.held.leben, 50.0 + werte.held_leben * heilung)
			and heilung > grund.verteidigung_heilung_je_welle,
			"Mit dem dritten Talent des Bollwerks heilt die Welle stärker (Leben %.0f nach %.0f)" % [einsatz.held.leben, leben_erste])
