extends "res://tests/test_basis.gd"
## Test des Einsatzes „Energie und Erz gewinnen“: Stockwerke aus dem Weltseed,
## Räume mit Energie, deren Inhalt Schilder und Karte verbergen, Ausgänge und Tore, freier Weg durch die Räume, Erz und Gegenstände als Funde,
## Gegner, die im Raum stehen, Verstärkung nach Zeit in der Hölle, Rückkehr-Ritual, Tod und die Meldung an die Welt. Der Test besiegt die Gegner selbst, das Spielen ersetzt er nicht.
##
## Aufruf: godot --headless --path . --fixed-fps 60 --script res://tests/test_hoellen_einsatz.gd

const HINTEN: int = KampfProbe.Seite.HINTEN
const VORN: int = KampfProbe.Seite.VORN
const RECHTS: int = KampfProbe.Seite.RECHTS
## So viele Reihen der Karte prüft der Test je Seed.
const REIHEN: int = 8
const SPALTEN: int = 12

var _meldungen := Meldungen.new()


func _lauf() -> void:
	OS.add_logger(_meldungen)
	_teste_raumkarte()
	_teste_gegenstaende_der_karte()
	_teste_gefangene_der_karte()
	_teste_gruppengroessen()
	await _teste_nachbarn()
	_teste_offizier_der_karte()
	await _teste_zwei_raeume_und_rueckkehr()
	await _teste_fund_im_zweiten_raum()
	await _teste_gefangene_befreien()
	await _teste_offizier_befreien()
	await _teste_tod_mit_offizier()
	await _teste_legende_befreien()
	await _teste_legende_ohne_verfuegbare()
	await _teste_legendenschalter()
	await _teste_tod_mit_legende()
	await _teste_gegner_stehen_im_raum()
	await _teste_glutwaechter()
	await _teste_gegner_umgehen_saeule()
	await _teste_verstaerkung()
	await _teste_ritual_verstaerkung()
	await _teste_gemeinsamer_termin()
	await _teste_verstaerkung_mit_hexern()
	await _teste_ohne_aufmerksamkeit()
	await _teste_tod_im_zweiten_raum()
	await _teste_tod_mit_drei_funden()
	await _teste_tod_mit_befreiten()
	await _teste_tod_im_ritual()
	await _teste_wellen_im_ritual()
	await _teste_einsatz_vor_dem_tageswechsel()
	await _teste_stockwerke()
	await _teste_spaeteren_abstieg()
	await _teste_massstab()
	await _teste_heilung_auf_augenhoehe()
	await _teste_fehlende_teile()
	await _teste_ungueltiger_auftrag()
	await _teste_eigene_welt()
	_teste_attribute_der_welt()
	await _teste_attribute_im_einsatz()
	await _teste_attribut_ohne_wirkung()
	await _teste_probestand()
	await _teste_talente_im_einsatz()
	await _teste_talente_ohne_geltung()
	await _teste_rundumschlag_im_einsatz()
	await _teste_glutbastion_im_einsatz()
	await _teste_feuerlanze_im_einsatz()
	await _teste_ausruestung_im_einsatz()
	OS.remove_logger(_meldungen)


## Werte mit kurzen Wartezeiten und kurzem Ritual, ohne Räume mit Gegenstand,
## ohne Gefangene, Offizier und Legende. Die Tests der Funde setzen die Chancen selbst.
func _werte() -> KampfWerte:
	var werte := KampfWerte.new()
	werte.erste_welle_nach = 0.2
	werte.erscheinen_ankuendigung = 0.1
	werte.ritual_grunddauer = 1.0
	werte.ritual_dauer_je_beute = 0.5
	werte.ritual_dauer_je_fund = 1.0
	werte.ritual_wellen_abstand = 0.6
	werte.hoelle_gegenstand_chance = 0.0
	werte.hoelle_gefangene_chance = 0.0
	werte.hoelle_offizier_chance = 0.0
	werte.hoelle_legenden_chance = 0.0
	return werte


func _neue_welt() -> Welt:
	return Welt.new(SimWerte.fuer_spiel(), 3, "mittel", Welt.OHNE_BOT, 0)


## Die Option „Energie und Erz gewinnen“, wie die Welt sie heute anbietet.
func _energie(welt: Welt) -> Option:
	for option in welt.optionen_held():
		if option.art == "energie":
			return option
	return null


## Ohne Welt legt der Einsatz selbst eine an. `vorher` bekommt den Einsatz,
## bevor er beginnt, etwa um ein Signal zu verbinden.
func _neuer_einsatz(welt: Welt, option: Option, werte: KampfWerte, vorher: Callable = Callable()) -> HoellenEinsatz:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	var einsatz: HoellenEinsatz = (load("res://spiel/hoellen_einsatz.tscn") as PackedScene).instantiate()
	einsatz.welt = welt
	einsatz.option = option
	einsatz.werte = werte
	if vorher.is_valid():
		vorher.call(einsatz)
	root.add_child(einsatz)
	current_scene = einsatz
	await warte(0.05)
	return einsatz


## Der erste Kampfraum liegt rechts neben dem freien Eingang.
func _im_kampfraum(welt: Welt, option: Option, werte: KampfWerte, vorher: Callable = Callable()) -> HoellenEinsatz:
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, option, werte, vorher)
	await _gehe_durch(einsatz, RECHTS)
	return einsatz


func _klick(aktion: String) -> void:
	Input.action_press(aktion)
	await physics_frame
	await physics_frame
	Input.action_release(aktion)
	await physics_frame


## Besiegt jeden Gegner, sobald er erschienen ist, bis die Phase wechselt.
func _raeume(einsatz: HoellenEinsatz, phase: HoellenEinsatz.Phase, sekunden: float) -> bool:
	return await warte_bis(func() -> bool:
		for einer: Gegner in einsatz.gegner.duplicate():
			einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
		return einsatz.phase != phase, sekunden)


func _raum(einsatz: HoellenEinsatz) -> Raumkarte.Raum:
	return einsatz.karte.raum(einsatz.platz)


## Stärke aller Gegner im Raum und in der Warteschlange: ein Imp zählt 1, ein
## Brecher hoelle_brecher_staerke, ein Glutwächter doppelt so viel, ein Hexer
## hoelle_hexer_staerke.
func _staerke_im_raum(einsatz: HoellenEinsatz) -> int:
	var arten: Array[Gegner.Art] = einsatz._warteschlange.duplicate()
	for einer: Gegner in einsatz.gegner:
		arten.append(einer.art)
	var staerke: int = 0
	for art: Gegner.Art in arten:
		if art == Gegner.Art.BRECHER:
			staerke += einsatz.werte.hoelle_brecher_staerke
		elif art == Gegner.Art.GLUTWAECHTER:
			staerke += 2 * einsatz.werte.hoelle_brecher_staerke
		elif art == Gegner.Art.HEXER:
			staerke += einsatz.werte.hoelle_hexer_staerke
		else:
			staerke += 1
	return staerke


func _hinweis(einsatz: HoellenEinsatz) -> String:
	return einsatz._hinweis.text if einsatz._hinweis.visible else ""


## Stellt den Helden vor die Mitte der Wand einer Seite. Ein negativer Abstand
## liegt hinter der Wand.
func _stelle(einsatz: HoellenEinsatz, seite: int, abstand: float) -> void:
	var ort: Vector2 = _raum(einsatz).vor_wand(seite, abstand)
	einsatz.held.position = Vector3(ort.x, 0.0, ort.y)


## Führt den Helden durch den Ausgang einer Seite in den Nachbarraum.
func _gehe_durch(einsatz: HoellenEinsatz, seite: int) -> void:
	_stelle(einsatz, seite, -1.0)
	await warte(0.1)


## Kollisionsquader des Raums: die Wände mit ihren Toren, danach die Säulen.
func _quader(einsatz: HoellenEinsatz) -> Array[StaticBody3D]:
	var quader: Array[StaticBody3D] = []
	for kind: Node in einsatz.get_children():
		if kind is StaticBody3D:
			quader.append(kind as StaticBody3D)
	return quader


## Zahl der Quader, aus denen die Wände bestehen: je Ausgang zwei Wandstücke und ein Tor.
func _wandquader(einsatz: HoellenEinsatz) -> int:
	return 4 + _raum(einsatz).nachbarn.size() * 2


## Der Text des Felds, das die Karte im Bild für einen Raum zeigt.
func _feld(einsatz: HoellenEinsatz, platz: Vector2i) -> String:
	for i in einsatz._karten_felder.size():
		if einsatz.karten_raum(i).platz == platz:
			return einsatz._karten_felder[i].text
	return ""


func _pruefe_kartenfelder(einsatz: HoellenEinsatz, heldenraum: Vector2i, geraeumte: Array[Vector2i]) -> void:
	var heldenfelder: int = 0
	for i: int in einsatz._karten_felder.size():
		var feld: Label = einsatz._karten_felder[i]
		var platz: Vector2i = einsatz.karten_raum(i).platz
		var beim_helden: bool = platz == heldenraum
		var erwartet: String = "?"
		var raum: Raumkarte.Raum = einsatz.karten_raum(i)
		if platz in _raum(einsatz).nachbarn.values() and not raum.geraeumt:
			erwartet = einsatz.welt.held.gefahr(einsatz.karte.stockwerk, raum.zufallsfaktor)
			if raum.erz > 0.0:
				erwartet += " · Erz"
		if beim_helden:
			heldenfelder += 1
			erwartet = "Kampf"
		if platz in geraeumte or platz == einsatz.karte.start:
			erwartet = "geräumt"
		pruefe(feld.text == erwartet, "Kartenfeld %s zeigt „%s“ (Held in %s)" % [platz, erwartet, heldenraum])
		var stil := feld.get_theme_stylebox("normal") as StyleBoxFlat
		var umrahmt: bool = stil != null and stil.border_width_top > 0
		pruefe(umrahmt == beim_helden, "Nur der Heldenraum %s trägt den Rahmen (Feld %s)" % [heldenraum, platz])
	pruefe(heldenfelder == 1, "Der Heldenraum %s erscheint genau einmal auf der Karte" % heldenraum)


## Der Text des Schilds über dem Ausgang einer Seite.
func _schild(einsatz: HoellenEinsatz, seite: int) -> String:
	for kind: Node in einsatz.get_children():
		var schild := kind as Label3D
		if schild != null and is_equal_approx(schild.position.x, einsatz.tore[seite].position.x) \
				and is_equal_approx(schild.position.z, einsatz.tore[seite].position.z):
			return schild.text
	return ""


## Wahr, wenn der gebaute Raum die Maße, Ausgänge und Säulen des Raums der Karte hat.
func _raum_gebaut(einsatz: HoellenEinsatz) -> bool:
	var raum: Raumkarte.Raum = _raum(einsatz)
	var quader: Array[StaticBody3D] = _quader(einsatz)
	var waende: int = _wandquader(einsatz)
	if quader.size() != waende + raum.saeulen.size() or einsatz.tore.size() != raum.nachbarn.size():
		return false
	var passt: bool = is_equal_approx(einsatz.werte.arena_breite, raum.breite) and is_equal_approx(einsatz.werte.arena_tiefe, raum.tiefe)
	for seite: int in raum.nachbarn:
		# Das Tor steht in der Mitte der Wand und füllt den Ausgang.
		var mitte: Vector2 = raum.vor_wand(seite, -0.5)
		var tor: StaticBody3D = einsatz.tore.get(seite)
		passt = passt and tor != null and is_equal_approx(tor.position.x, mitte.x) and is_equal_approx(tor.position.z, mitte.y)
	for i in raum.saeulen.size():
		passt = passt and is_equal_approx(quader[waende + i].position.x, raum.saeulen[i].x) \
				and is_equal_approx(quader[waende + i].position.z, raum.saeulen[i].y)
	return passt


## Das Rechteck, das ein einzeiliger Text in einem Label mit Text in der Mitte belegt.
func _textbereich(label: Label, text: String) -> Rect2:
	var breite: float = label.get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			label.get_theme_font_size("font_size")).x
	var ganz: Rect2 = label.get_global_rect()
	return Rect2(ganz.position.x + (ganz.size.x - breite) * 0.5, ganz.position.y, breite, label.get_combined_minimum_size().y)


## Wahr, wenn alle Tore des Raums offen oder alle zu sind.
func _tore_offen(einsatz: HoellenEinsatz, offen: bool) -> bool:
	for tor: StaticBody3D in einsatz.tore.values():
		if tor.visible == offen or (tor.collision_layer == 0) != offen:
			return false
	return true


## Alle Würfe eines Raums außer seinem Erzfund und seinem Gegenstand.
func _masse(raum: Raumkarte.Raum) -> String:
	return "%s %s %s %s %d %d %d %d %s" % [raum.breite, raum.tiefe, raum.saeulen, raum.nachbarn,
			raum.imps, raum.brecher, raum.hexer, raum.glutwaechter, raum.energie]


func _abdruck(raum: Raumkarte.Raum) -> String:
	return "%s %s" % [_masse(raum), raum.erz]


## Rechts vom Eingang liegt kein Erz, im Raum dahinter schon.
func _welt_mit_erzfund(werte: KampfWerte) -> Welt:
	for seed_wert in 200:
		var probe := Welt.new(SimWerte.fuer_spiel(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
		var karte := Raumkarte.new(werte, probe.werte, 1, probe.seed_wert)
		var start: Raumkarte.Raum = karte.raum(karte.start + Vector2i.RIGHT)
		if _energie(probe) != null and start.erz == 0.0 and karte.raum(start.nachbarn[HINTEN]).erz > 0.0:
			return probe
	return null


## Alle Räume und Gegenrichtungen des Stockwerks, in beiden Erzeugungsfolgen.
func _teste_raumkarte() -> void:
	var werte := KampfWerte.new()
	var gleich: bool = true
	var grenzen: bool = true
	var ausgaenge: bool = true
	var staerke: bool = true
	var wege: bool = false
	var saeulen: bool = true
	var erzfunde: bool = true
	var erz_raeume: int = 0
	var deckung: bool = true
	var hexer_raeume: int = 0
	var ohne_erz_werte := KampfWerte.new()
	ohne_erz_werte.hoelle_erz_chance = 0.0
	var immer_erz_werte := KampfWerte.new()
	immer_erz_werte.hoelle_erz_chance = 1.0
	var abdruecke: Dictionary[String, bool] = {}
	for karten_seed in 100:
		var karte := Raumkarte.new(werte, SimWerte.fuer_spiel(), 1, karten_seed)
		var ohne_erz := Raumkarte.new(ohne_erz_werte, SimWerte.fuer_spiel(), 1, karten_seed)
		var immer_erz := Raumkarte.new(immer_erz_werte, SimWerte.fuer_spiel(), 1, karten_seed)
		# Die zweite Karte fragt ihre Räume von hinten nach vorn ab.
		var zweite := Raumkarte.new(werte, SimWerte.fuer_spiel(), 1, karten_seed)
		for reihe in range(REIHEN - 1, -1, -1):
			for spalte in range(SPALTEN - 1, -1, -1):
				zweite.raum(Vector2i(spalte, reihe))
		var alle: String = ""
		var start: Raumkarte.Raum = karte.raum(karte.start)
		ausgaenge = ausgaenge and karte.start == Vector2i(6, 0) and not start.nachbarn.has(VORN) and start.geraeumt \
				and start.energie == 0.0 and start.erz == 0.0 and start.staerke == 0 and karte.abstieg.y == REIHEN - 1
		var hinter_start: Dictionary[String, bool] = {}
		for nachbar: Vector2i in start.nachbarn.values():
			hinter_start["%d %d %d %s" % [karte.raum(nachbar).imps, karte.raum(nachbar).brecher, karte.raum(nachbar).hexer,
					karte.raum(nachbar).energie]] = true
		wege = wege or hinter_start.size() > 1
		for reihe in REIHEN:
			for spalte in SPALTEN:
				var platz := Vector2i(spalte, reihe)
				var raum: Raumkarte.Raum = karte.raum(platz)
				alle += _abdruck(raum)
				gleich = gleich and raum.platz == platz and karte.raum(platz) == raum and _abdruck(raum) == _abdruck(zweite.raum(platz))
				grenzen = grenzen and raum.breite >= werte.hoelle_raum_breite.x and raum.breite <= werte.hoelle_raum_breite.y \
						and raum.tiefe >= werte.hoelle_raum_tiefe.x and raum.tiefe <= werte.hoelle_raum_tiefe.y
				for seite: int in Raumkarte.SCHRITT:
					ausgaenge = ausgaenge and raum.nachbarn.has(seite) == karte.gibt_es(platz + Raumkarte.SCHRITT[seite])
				for seite: int in raum.nachbarn:
					var nachbar: Raumkarte.Raum = karte.raum(raum.nachbarn[seite])
					ausgaenge = ausgaenge and karte.gibt_es(nachbar.platz) and nachbar.platz == platz + Raumkarte.SCHRITT[seite] \
							and nachbar.nachbarn.get(Raumkarte.GEGENUEBER[seite], Vector2i(-1, -1)) == platz
				if platz == karte.start or platz == karte.abstieg:
					continue
				var schwere: int = raum.brecher + 2 * raum.glutwaechter
				staerke = staerke and raum.imps >= 1 and raum.brecher >= 0 and raum.hexer >= 0 \
						and raum.glutwaechter == (1 if schwere >= 2 else 0) \
						and raum.imps + schwere * werte.hoelle_brecher_staerke + raum.hexer * werte.hoelle_hexer_staerke == raum.staerke \
						and raum.zufallsfaktor >= 0.5 and raum.zufallsfaktor <= 1.5 \
						and raum.staerke == roundi(6.0 * raum.zufallsfaktor) \
						and is_equal_approx(raum.energie, werte.hoelle_energie_je_staerke * raum.staerke) \
						and (raum.erz == 0.0 or is_equal_approx(raum.erz, werte.hoelle_erz_je_staerke * raum.staerke))
				erz_raeume += 1 if raum.erz > 0.0 else 0
				deckung = deckung and raum.imps >= schwere + 2 * raum.hexer and (reihe > 0 or raum.hexer == 0)
				hexer_raeume += 1 if raum.hexer > 0 else 0
				for andere: Raumkarte.Raum in [ohne_erz.raum(platz), immer_erz.raum(platz)]:
					erzfunde = erzfunde and _masse(andere) == _masse(raum) and andere.gegenstand == raum.gegenstand
				erzfunde = erzfunde and ohne_erz.raum(platz).erz == 0.0 \
						and is_equal_approx(immer_erz.raum(platz).erz, werte.hoelle_erz_je_staerke * raum.staerke)
				saeulen = saeulen and raum.saeulen.size() % 2 == 0 and raum.saeulen.size() <= werte.hoelle_saeulenpaare.y * 2
				for nr in raum.saeulen.size():
					var ort: Vector2 = raum.saeulen[nr]
					var rand: float = werte.hoelle_durchgang + werte.saeulen_groesse * 0.5
					saeulen = saeulen and ort.length() >= werte.ritual_radius + werte.saeulen_groesse \
							and absf(ort.x) <= raum.breite * 0.5 - rand + 0.001 and absf(ort.y) <= raum.tiefe * 0.5 - rand + 0.001
					for seite: int in Raumkarte.SCHRITT:
						saeulen = saeulen and ort.distance_to(raum.vor_wand(seite, werte.hoelle_durchgang)) >= rand - 0.001
					for andere: Vector2 in raum.saeulen.slice(nr + 1):
						var abstand: Vector2 = (ort - andere).abs()
						saeulen = saeulen and maxf(abstand.x, abstand.y) >= werte.hoelle_durchgang + werte.saeulen_groesse - 0.001
		abdruecke[alle] = true
	pruefe(gleich, "Derselbe Seed liefert dieselbe Karte, gleich in welcher Folge die Räume entstehen")
	pruefe(abdruecke.size() == 100, "Verschiedene Seeds liefern verschiedene Karten (%d von 100)" % abdruecke.size())
	pruefe(grenzen, "Jeder Raum hält die Maße aus den Werten ein")
	pruefe(ausgaenge, "Alle Tore verbinden genau die Nachbarn, der freie Eingang liegt mittig im Süden und der Abstieg im Norden")
	pruefe(staerke, "Die einmal gerundete Stärke bestimmt Gegner, Energie und Erz")
	pruefe(wege, "Hinter den Ausgängen des ersten Raums warten verschiedene Gegner und verschiedene Beute")
	pruefe(deckung and hexer_raeume > 0 and hexer_raeume < 100 * (REIHEN - 1) * SPALTEN,
			"Manche Räume hinter der ersten Reihe haben Hexer, je Brecher bleibt ein Imp und je Hexer bleiben zwei weitere (%d Räume mit Hexer)" % hexer_raeume)
	pruefe(saeulen, "Säulen stehen paarweise und lassen Ritualkreis, Ausgänge und Durchgänge frei")
	var raeume: int = 100 * (REIHEN * SPALTEN - 2)
	pruefe(absf(float(erz_raeume) / raeume - werte.hoelle_erz_chance) < 0.03 and werte.hoelle_erz_chance < 0.5,
			"Nur der Anteil der Räume aus den Werten hat einen Erzfund (%d von %d Räumen)" % [erz_raeume, raeume])
	pruefe(erzfunde, "Mit Chance 0 liegt in keinem Raum Erz, mit Chance 1 in jedem, alle anderen Würfe des Raums bleiben gleich")
	var leichte_hexer := KampfWerte.new()
	leichte_hexer.hoelle_hexer_staerke = 1
	var vorn_ohne_hexer: bool = true
	for karten_seed: int in 100:
		var karte := Raumkarte.new(leichte_hexer, SimWerte.fuer_spiel(), 1, karten_seed)
		for spalte: int in SPALTEN:
			if karte.raum(Vector2i(spalte, 0)).hexer > 0:
				vorn_ohne_hexer = false
	pruefe(vorn_ohne_hexer, "Auch mit Hexerstärke 1 bleibt jeder Raum der vordersten Reihe ohne Hexer")
	var schmale_werte := KampfWerte.new()
	schmale_werte.hoelle_saeulenpaare = Vector2i.ONE
	schmale_werte.hoelle_raum_breite = Vector2(8.0, 8.0)
	var schmale_karte := Raumkarte.new(schmale_werte, SimWerte.fuer_spiel(), 1, 1)
	pruefe(schmale_karte.raum(schmale_karte.start).saeulen.is_empty(),
			"Ein Raum ohne Platz für beide Säulen und ihre Durchgänge bleibt frei")
	var karte := Raumkarte.new(werte, SimWerte.fuer_spiel(), 1, 1)
	_meldungen.leere()
	pruefe(not karte.gibt_es(Vector2i(12, 0)) and not karte.gibt_es(Vector2i(0, -1))
			and karte.raum(Vector2i(0, 8)) == null and _meldungen.mit("außerhalb") == 1,
			"Die Karte meldet einen Raum jenseits des Nordrands")
	pruefe(is_equal_approx(werte.hoelle_energie_je_staerke, werte.hoelle_erz_chance * werte.hoelle_erz_je_staerke),
			"Im Mittel bringt ein Raum so viel Erz wie Energie")


## Gleiche Chance je Raum. Die Güte folgt dem Stockwerk.
func _teste_gegenstaende_der_karte() -> void:
	var sim := SimWerte.fuer_spiel()
	var werte := KampfWerte.new()
	var ohne_werte := KampfWerte.new()
	ohne_werte.hoelle_gegenstand_chance = 0.0
	var alle_werte := KampfWerte.new()
	alle_werte.hoelle_gegenstand_chance = 1.0
	var gleich: bool = true
	var gueltig: bool = true
	var raeume_gleich: bool = true
	var vorn: int = 0
	var hinten: int = 0
	var anzahl: int = 0
	var wichtig: int = 0
	for karten_seed in 300:
		var karte := Raumkarte.new(werte, sim, 8, karten_seed)
		var zweite := Raumkarte.new(werte, sim, 8, karten_seed)
		var ohne := Raumkarte.new(ohne_werte, sim, 8, karten_seed)
		var alle := Raumkarte.new(alle_werte, sim, 8, karten_seed)
		for reihe in range(REIHEN - 1, -1, -1):
			for spalte in range(SPALTEN - 1, -1, -1):
				zweite.raum(Vector2i(spalte, reihe))
		for reihe in REIHEN:
			for spalte in SPALTEN:
				var platz := Vector2i(spalte, reihe)
				var raum: Raumkarte.Raum = karte.raum(platz)
				gleich = gleich and raum.gegenstand == zweite.raum(platz).gegenstand
				if platz == karte.start or platz == karte.abstieg:
					continue
				for mit: Raumkarte.Raum in [raum, alle.raum(platz)]:
					if not mit.gegenstand.is_empty():
						gueltig = gueltig and Gegenstand.pruefe(mit.gegenstand).is_empty() \
								and mit.gegenstand["guete"] == 8
					if mit.gegenstand.get("seltenheit", "gewoehnlich") != "gewoehnlich":
						wichtig += 1
						gueltig = gueltig and mit.zufallsfaktor >= 1.0
				raeume_gleich = raeume_gleich and ohne.raum(platz).gegenstand.is_empty() and not alle.raum(platz).gegenstand.is_empty() \
						and ohne.raum(platz).saeulen == alle.raum(platz).saeulen
				if not raum.gegenstand.is_empty():
					anzahl += 1
					vorn += 1 if reihe == 0 else 0
					hinten += 1 if reihe == REIHEN - 1 else 0
	pruefe(gleich, "Derselbe Seed ergibt dieselben Gegenstände, gleich in welcher Folge die Räume entstehen")
	pruefe(gueltig, "Jeder Gegenstand der Karte ist gültig, seine Güte folgt dem Stockwerk")
	var rate: float = float(anzahl) / (300 * (SPALTEN * REIHEN - 2))
	pruefe(wichtig > 0 and absf(rate - 0.08) < 0.01 and absf(vorn / 3300.0 - 0.08) < 0.02 and absf(hinten / 3300.0 - 0.08) < 0.02,
			"Etwa 8 %% Gegenstände (%.3f, vorn %d, hinten %d) und mindestens Faktor 1 bei wichtigen Funden" % [rate, vorn, hinten])
	var tief := Raumkarte.new(alle_werte, sim, 8, 1)
	pruefe(tief.raum(tief.abstieg).gegenstand["guete"] == 8 and tief.raum(Vector2i(0, 0)).gegenstand["guete"] == 8,
			"Der Wächter und ein gewöhnlicher Raum geben Gegenstände desselben Stockwerks")
	pruefe(raeume_gleich, "Chance 0 und 1 wirken in jedem gewöhnlichen Raum und lassen die Säulen unverändert")
	var abgeschaltet := SimWerte.fuer_spiel()
	abgeschaltet.schalte_ab("ausruestung")
	var leer := Raumkarte.new(alle_werte, abgeschaltet, 1, 1)
	var keiner: bool = true
	for reihe in REIHEN:
		keiner = keiner and leer.raum(Vector2i(0, reihe)).gegenstand.is_empty()
	pruefe(keiner, "Mit abgeschalteter Ausrüstung bringt kein Raum einen Gegenstand")
	var welt: Welt = _neue_welt()
	var zufall: int = welt.rng.state
	var karte := Raumkarte.new(alle_werte, welt.werte, 1, welt.seed_wert)
	for reihe in REIHEN:
		for spalte in SPALTEN:
			karte.raum(Vector2i(spalte, reihe))
	pruefe(welt.rng.state == zufall, "Die Karte erzeugt ihre Gegenstände ohne den Zufall der Welt")
	pruefe(HoellenEinsatz.PLATZ_TEXTE.keys() == SimWerte.GEGENSTAND_PLAETZE.keys()
			and HoellenEinsatz.SELTENHEIT_TEXTE.keys() == SimWerte.GEGENSTAND_SELTENHEITEN.keys(),
			"Jeder Platz und jede Seltenheit hat einen Namen im Bild")


## Gefangene als Fund der Karte: Nur große Gruppen heben die Untergrenze der
## Stärke an. Mit Chance 0 liegt nirgends eine
## Gruppe. Die Karte selbst teilt niemandem Menschen zu.
func _teste_gefangene_der_karte() -> void:
	var sim := SimWerte.fuer_spiel()
	var werte := KampfWerte.new()
	var ohne_werte := KampfWerte.new()
	ohne_werte.hoelle_gefangene_chance = 0.0
	var alle_werte := KampfWerte.new()
	alle_werte.hoelle_gefangene_chance = 1.0
	var gleich: bool = true
	var raeume_gleich: bool = true
	var ohne_menschen: bool = true
	var funde: int = 0
	var raeume: int = 0
	for karten_seed in 100:
		var karte := Raumkarte.new(werte, sim, 1, karten_seed)
		var zweite := Raumkarte.new(werte, sim, 1, karten_seed)
		var ohne := Raumkarte.new(ohne_werte, sim, 1, karten_seed)
		var alle := Raumkarte.new(alle_werte, sim, 1, karten_seed)
		for reihe in range(REIHEN - 1, -1, -1):
			for spalte in range(SPALTEN - 1, -1, -1):
				zweite.raum(Vector2i(spalte, reihe))
		for reihe in REIHEN:
			for spalte in SPALTEN:
				var platz := Vector2i(spalte, reihe)
				var raum: Raumkarte.Raum = karte.raum(platz)
				if platz == karte.start or platz == karte.abstieg:
					continue
				gleich = gleich and raum.gefangenen_fund == zweite.raum(platz).gefangenen_fund \
						and raum.viele_gefangene == zweite.raum(platz).viele_gefangene
				for andere: Raumkarte.Raum in [ohne.raum(platz), alle.raum(platz)]:
					raeume_gleich = raeume_gleich and andere.saeulen == raum.saeulen and andere.gegenstand == raum.gegenstand
					if andere.viele_gefangene == raum.viele_gefangene:
						raeume_gleich = raeume_gleich and _abdruck(andere) == _abdruck(raum)
					ohne_menschen = ohne_menschen and andere.gefangene == 0
				raeume_gleich = raeume_gleich and not ohne.raum(platz).gefangenen_fund and alle.raum(platz).gefangenen_fund
				ohne_menschen = ohne_menschen and raum.gefangene == 0
				raeume += 1
				if raum.gefangenen_fund:
					funde += 1
	pruefe(gleich, "Derselbe Seed ergibt dieselben Gefangenen, gleich in welcher Folge die Räume entstehen")
	pruefe(raeume_gleich, "Die Fundchance lässt Säulen und Gegenstände gleich, nur große Gruppen können Gegner und Ertrag ändern")
	pruefe(absf(float(funde) / raeume - werte.hoelle_gefangene_chance) < 0.03,
			"Etwa jeder Raum mit der Chance aus den Werten hat Gefangene (%d von %d)" % [funde, raeume])
	pruefe(ohne_menschen, "Die Karte allein teilt keinem Raum Menschen zu, auch nicht in der Vorschau")
	var welt: Welt = _neue_welt()
	var zufall: int = welt.rng.state
	var karte := Raumkarte.new(alle_werte, welt.werte, 1, welt.seed_wert)
	for reihe in REIHEN:
		for spalte in SPALTEN:
			karte.raum(Vector2i(spalte, reihe))
	pruefe(welt.rng.state == zufall and welt.gefangene == welt.werte.gefangene_start,
			"Die Karte würfelt ihre Gefangenen ohne den Zufall der Welt und belegt keinen Vorrat")


func _teste_gruppengroessen() -> void:
	var werte := KampfWerte.new()
	var sim := SimWerte.fuer_spiel()
	for stockwerk: int in [1, 3]:
		var gruppen: int = 0
		var grosse: int = 0
		var menschen: int = 0
		var passt: bool = true
		for karten_seed in 100:
			var karte := Raumkarte.new(werte, sim, stockwerk, karten_seed)
			for y in REIHEN:
				for x in SPALTEN:
					var raum: Raumkarte.Raum = karte.raum(Vector2i(x, y))
					if not raum.gefangenen_fund:
						continue
					gruppen += 1
					if raum.viele_gefangene:
						grosse += 1
						passt = passt and raum.zufallsfaktor >= 1.0
					var zahl: int = karte.gruppengroesse(raum, 1000, 1000)
					menschen += zahl
					passt = passt and zahl == (240 if raum.viele_gefangene else 80) * (1.2 if stockwerk == 3 else 1.0) \
							and karte.gruppengroesse(raum, 1000, 7) == 7
		pruefe(passt and gruppen > 2000 and absf(float(grosse) / gruppen - 0.25) < 0.03 \
				and absf(float(menschen) / gruppen - (144 if stockwerk == 3 else 120)) < 6,
				"Stockwerk %d: %d von %d Gruppen groß und gut bewacht, %d Menschen bei je 1000 Vorrat" % [
				stockwerk, grosse, gruppen, menschen])


func _teste_nachbarn() -> void:
	for stufe: int in [0, 7, 14]:
		var welt: Welt = _neue_welt()
		welt.hoelle.stockwerk = 2
		welt.hoelle.tiefstes_stockwerk = 2
		welt.hoelle.waechter_bis = 1
		welt.held.kraft = stufe
		if stufe > 0:
			if stufe == 7:
				welt.held.attribute = {"staerke": 5, "zaehigkeit": 5, "macht": 4}
			else:
				welt.held.attribute = {"staerke": 10, "zaehigkeit": 9, "macht": 9}
			for platz: String in welt.held.plaetze:
				welt.held.plaetze[platz] = Gegenstand.gewoehnlich(platz, 2 if stufe == 7 else 3)
		var w: KampfWerte = _werte()
		w.hoelle_faktor_min = 1.4
		w.hoelle_faktor_wichtig = 1.4
		w.hoelle_faktor_max = 1.4
		w.hoelle_gefangene_chance = 1.0
		w.hoelle_gefangene_gross_chance = 1.0 if stufe == 7 else 0.0
		w.hoelle_gegenstand_chance = 1.0
		w.hoelle_erz_chance = 1.0
		var h: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), w)
		var gefahr: String = {0: "sehr hoch", 7: "hoch", 14: "mittel"}[stufe]
		var gruppe: String = "viele Gefangene" if stufe == 7 else "wenige Gefangene"
		for seite: int in _raum(h).nachbarn:
			var raum: Raumkarte.Raum = h.karte.raum(_raum(h).nachbarn[seite])
			var text: String = "%s · Erz\n%s\n%s" % [gefahr, gruppe, HoellenEinsatz.gegenstand_text(raum.gegenstand).replace(", ", "\n")]
			pruefe(_schild(h, seite) == text and _feld(h, raum.platz) == text and raum.gefangene == 0,
					"Stockwerk 2, Augenhöhe %.2f, Tor %d und Karte zeigen %s" % [welt.held.augenhoehe(), seite, text.replace("\n", " ")])
		pruefe(h.tore.size() == 3 and _feld(h, h.platz + Vector2i.ONE) == "?", "Drei Ausgänge, keine Sicht auf die Diagonale")
		await _gehe_durch(h, RECHTS)
		var abgang: ColorRect = h.hud.karte._abgang.back()
		pruefe(abgang.visible and (abgang.get_child(0) as Label).text == "?",
				"Bei der Kartenbewegung verschwindet die Vorschau des bisherigen linken Nachbarn sofort")
		var r: Raumkarte.Raum = _raum(h)
		pruefe(h._meldung.text == h._gegner_text(r.imps, r.brecher, r.hexer, r.glutwaechter)
				and r.gefangene == roundi(h.gefangene_zu_beginn * (0.24 if stufe == 7 else 0.08) * 1.1),
				"Erst beim Eintritt erscheinen die Gegnerarten und die angekündigte Gruppe wird zugeteilt")


## Der Offizier ist ein Fund nach allen anderen Würfen. Die Karte allein teilt
## keinen zu. Die Chance je Raum ergibt für den Referenzeinsatz aus T67 etwa die
## Chance je Einsatz aus dem Zahlenmodell.
func _teste_offizier_der_karte() -> void:
	var sim := SimWerte.fuer_spiel()
	var werte := KampfWerte.new()
	var ohne_werte := KampfWerte.new()
	ohne_werte.hoelle_offizier_chance = 0.0
	var alle_werte := KampfWerte.new()
	alle_werte.hoelle_offizier_chance = 1.0
	var gleich: bool = true
	var raeume_gleich: bool = true
	var keiner_zugeteilt: bool = true
	for karten_seed in 100:
		var karte := Raumkarte.new(werte, sim, 1, karten_seed)
		var zweite := Raumkarte.new(werte, sim, 1, karten_seed)
		var ohne := Raumkarte.new(ohne_werte, sim, 1, karten_seed)
		var alle := Raumkarte.new(alle_werte, sim, 1, karten_seed)
		for reihe in range(REIHEN - 1, -1, -1):
			for spalte in range(SPALTEN - 1, -1, -1):
				zweite.raum(Vector2i(spalte, reihe))
		for reihe in REIHEN:
			for spalte in SPALTEN:
				var platz := Vector2i(spalte, reihe)
				var raum: Raumkarte.Raum = karte.raum(platz)
				if platz == karte.start or platz == karte.abstieg:
					continue
				gleich = gleich and raum.offizier_fund == zweite.raum(platz).offizier_fund
				for andere: Raumkarte.Raum in [ohne.raum(platz), alle.raum(platz)]:
					raeume_gleich = raeume_gleich and _abdruck(andere) == _abdruck(raum) and andere.gegenstand == raum.gegenstand \
							and andere.gefangenen_fund == raum.gefangenen_fund
					keiner_zugeteilt = keiner_zugeteilt and not andere.offizier
				raeume_gleich = raeume_gleich and not ohne.raum(platz).offizier_fund and alle.raum(platz).offizier_fund
				keiner_zugeteilt = keiner_zugeteilt and not raum.offizier
	pruefe(gleich, "Derselbe Seed ergibt dieselben Offiziere, gleich in welcher Folge die Räume entstehen")
	pruefe(raeume_gleich, "Mit Chance 0 und 1 für Offiziere sind Maße, Säulen, Ausgänge, Gegner, Beute, Gegenstände und Gefangene der Karte gleich")
	pruefe(keiner_zugeteilt, "Die Karte allein teilt keinem Raum einen Offizier zu, auch nicht in der Vorschau")
	var funde: int = 0
	var raeume: int = 0
	for karten_seed in 300:
		var karte := Raumkarte.new(werte, sim, 1, karten_seed)
		for reihe in REIHEN:
			for spalte in SPALTEN:
				raeume += 1
				funde += 1 if karte.raum(Vector2i(spalte, reihe)).offizier_fund else 0
	pruefe(absf(float(funde) / raeume - werte.hoelle_offizier_chance) < 0.005,
			"Etwa jeder Raum mit der Chance aus den Werten hat einen Offizier (%d von %d)" % [funde, raeume])
	# Referenzeinsatz aus T67: Tiefe 1 mit 6 bis 7 Räumen, verglichen mit der Chance je Einsatz aus T61.
	var spiel: float = 0.0
	for anzahl: int in [6, 7]:
		spiel += (1.0 - pow(1.0 - werte.hoelle_offizier_chance, anzahl)) / 2.0
	var modell: float = sim.offizier_chance[1]
	pruefe(absf(spiel - modell) < modell * 0.1,
			"Ein Einsatz mit 6 bis 7 Räumen findet etwa so oft einen Offizier wie ein Einsatz der Tiefe 1 im Zahlenmodell (%.3f zu %.3f)" % [
			spiel, modell])
	# Die Legende würfelt die Karte nach dem Offizier. Mit Chance 0 bleiben Räume und Offiziere wie in T68.
	var ohne_legende := KampfWerte.new()
	ohne_legende.hoelle_legenden_chance = 0.0
	var sichere := KampfWerte.new()
	sichere.hoelle_legenden_chance = 1.0
	var gesperrt_sim := SimWerte.fuer_spiel()
	gesperrt_sim.schalte_ab("legenden")
	gleich = true
	raeume_gleich = true
	keiner_zugeteilt = true
	var gesperrt_ohne: bool = true
	for karten_seed in 100:
		var karte := Raumkarte.new(werte, sim, 1, karten_seed)
		var zweite := Raumkarte.new(werte, sim, 1, karten_seed)
		var ohne := Raumkarte.new(ohne_legende, sim, 1, karten_seed)
		var alle := Raumkarte.new(sichere, sim, 1, karten_seed)
		var gesperrt := Raumkarte.new(sichere, gesperrt_sim, 1, karten_seed)
		for reihe in range(REIHEN - 1, -1, -1):
			for spalte in range(SPALTEN - 1, -1, -1):
				zweite.raum(Vector2i(spalte, reihe))
		for reihe in REIHEN:
			for spalte in SPALTEN:
				var platz := Vector2i(spalte, reihe)
				var raum: Raumkarte.Raum = karte.raum(platz)
				gleich = gleich and raum.legenden_fund == zweite.raum(platz).legenden_fund
				if platz == karte.start or platz == karte.abstieg:
					continue
				for andere: Raumkarte.Raum in [ohne.raum(platz), alle.raum(platz), gesperrt.raum(platz)]:
					raeume_gleich = raeume_gleich and _abdruck(andere) == _abdruck(raum) and andere.gegenstand == raum.gegenstand \
							and andere.gefangenen_fund == raum.gefangenen_fund and andere.offizier_fund == raum.offizier_fund
					keiner_zugeteilt = keiner_zugeteilt and andere.legende.is_empty()
				raeume_gleich = raeume_gleich and not ohne.raum(platz).legenden_fund and alle.raum(platz).legenden_fund
				gesperrt_ohne = gesperrt_ohne and not gesperrt.raum(platz).legenden_fund
				keiner_zugeteilt = keiner_zugeteilt and raum.legende.is_empty()
	pruefe(gleich, "Derselbe Seed ergibt dieselben Legendenfunde, gleich in welcher Folge die Räume entstehen")
	pruefe(raeume_gleich, "Mit Chance 0 und 1 für Legenden sind Räume, Gefangene und Offiziere der Karte gleich")
	pruefe(gesperrt_ohne, "Ohne Legenden in der Welt würfelt die Karte auch bei Chance 1 keine")
	pruefe(keiner_zugeteilt, "Die Karte allein teilt keinem Raum eine Legende zu, auch nicht in der Vorschau")
	funde = 0
	raeume = 0
	for karten_seed in 300:
		var karte := Raumkarte.new(werte, sim, 1, karten_seed)
		for reihe in REIHEN:
			for spalte in SPALTEN:
				raeume += 1
				funde += 1 if karte.raum(Vector2i(spalte, reihe)).legenden_fund else 0
	pruefe(absf(float(funde) / raeume - werte.hoelle_legenden_chance) < 0.001,
			"Etwa jeder Raum mit der Chance aus den Werten hat eine Legende (%d von %d)" % [funde, raeume])
	# Referenzeinsatz aus T67 mit verfügbarer Legende, verglichen mit der Chance je Einsatz aus T94.
	spiel = 0.0
	for anzahl: int in [6, 7]:
		spiel += (1.0 - pow(1.0 - werte.hoelle_legenden_chance, anzahl)) / 2.0
	modell = sim.legenden_chance[1]
	pruefe(absf(spiel - modell) < modell * 0.1,
			"Ein Einsatz mit 6 bis 7 Räumen findet etwa so oft eine Legende wie ein Einsatz der Tiefe 1 im Zahlenmodell (%.4f zu %.4f)" % [
			spiel, modell])


## Happy Path: ein Raum ohne und einer mit Erzfund, dann zurück, das Ritual
## hält, die Energie beider Räume kommt beim Helden an und das Erz bei der Basis.
func _teste_zwei_raeume_und_rueckkehr() -> void:
	var werte: KampfWerte = _werte()
	werte.erste_welle_nach = 1.5
	var welt: Welt = _welt_mit_erzfund(werte)
	pruefe(welt != null, "Eine Welt ohne Erzfund im ersten Kampfraum und mit einem im Raum dahinter findet sich")
	if welt == null:
		return
	var energie_vorher: float = welt.held.energie
	var erz_vorher: float = welt.erz
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	var karte: Raumkarte = einsatz.karte
	var erster: Raumkarte.Raum = _raum(einsatz)
	var zweiter: Raumkarte.Raum = karte.raum(erster.nachbarn[HINTEN])
	pruefe(karte.seed_wert == hash([welt.seed_wert, 1]) and _abdruck(Raumkarte.new(werte, welt.werte, 1, welt.seed_wert).raum(zweiter.platz)) == _abdruck(zweiter),
			"Die Karte folgt aus Weltseed und Stockwerk")
	var eingang: Vector2 = erster.vor_wand(KampfProbe.Seite.LINKS, werte.hoelle_durchgang)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.KAMPF and einsatz.platz == erster.platz and _raum_gebaut(einsatz)
			and einsatz.held.position.distance_to(Vector3(eingang.x, 0.0, eingang.y)) < 0.5,
			"Der Held steht hinter dem durchschrittenen Tor des ersten Kampfraums")
	_pruefe_kartenfelder(einsatz, erster.platz, [])
	for seite: int in erster.nachbarn:
		pruefe(_schild(einsatz, seite) == _feld(einsatz, erster.nachbarn[seite]), "Schild und Kartenfeld an Seite %d stimmen überein" % seite)
	pruefe(einsatz._karten_felder.size() == 9,
			"Die Karte zeigt alle Felder")

	# Solange Gegner im Raum sind, hält das Tor.
	_stelle(einsatz, HINTEN, 1.5)
	Input.action_press("hoch")
	await warte(1.0)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.KAMPF and einsatz.platz == erster.platz and _tore_offen(einsatz, false)
			and einsatz.held.position.z > -erster.tiefe * 0.5 and einsatz.held.position.z < -erster.tiefe * 0.5 + 1.0,
			"Im Kampf sind die Ausgänge zu: Der Held läuft gegen das Tor")
	Input.action_release("hoch")
	var geraeumt: bool = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	pruefe(geraeumt and einsatz.phase == HoellenEinsatz.Phase.FREI and erster.geraeumt and einsatz.geraeumt == 1
			and einsatz.besiegt_gesamt == erster.imps + erster.brecher + erster.glutwaechter and erster.hexer == 0,
			"Nach %d Imps und %d Brechern ist der erste Raum geräumt" % [erster.imps, erster.brecher])
	pruefe(is_equal_approx(einsatz.energie, erster.energie) and einsatz.erz == 0.0
			and einsatz._meldung.text == "Raum geräumt · Energie +%s" % einsatz._zahl(erster.energie)
			and welt.tag == 0 and welt.erz == erz_vorher and welt.held.energie == energie_vorher,
			"Der Held trägt die Energie des Raums, die Welt ist noch unverändert")
	_pruefe_kartenfelder(einsatz, erster.platz, [erster.platz])
	pruefe(_schild(einsatz, HINTEN).ends_with(" · Erz"), "Das hintere Schild kündigt Erz an")
	pruefe(_tore_offen(einsatz, true) and _hinweis(einsatz).contains("Die Ausgänge sind offen")
			and _hinweis(einsatz).contains("Getragene Beute: Energie %s · Erz 0,0" % einsatz._zahl(erster.energie))
			and _hinweis(einsatz).contains("F – Rückkehr-Ritual: den Kreis %d Sekunden" % ceili(einsatz.ritual_dauer_jetzt())),
			"Nach dem Raum sind die Ausgänge offen, Beute und Dauer des Rituals stehen im Bild")

	# Glut: Der Stoß kostet sie auch im Einsatz. Im geräumten Raum wächst sie nicht.
	await _klick("stoss")
	var glut_nach_stoss: float = einsatz.held.glut
	await warte(0.5)
	pruefe(is_equal_approx(glut_nach_stoss, werte.glut_max - werte.stoss_glut) and einsatz.held.glut == glut_nach_stoss
			and absf(einsatz._glut_balken.value - glut_nach_stoss / werte.glut_max * 100.0) < 0.02,
			"Der Stoß kostet im Einsatz Glut, im geräumten Raum wächst sie nicht, der Balken zeigt sie (Glut %.1f)" % einsatz.held.glut)

	# Der Held läuft selbst durch den hinteren Ausgang.
	_stelle(einsatz, HINTEN, 1.5)
	Input.action_press("hoch")
	var gewechselt: bool = await warte_bis(func() -> bool: return einsatz.platz != erster.platz, 3.0)
	Input.action_release("hoch")
	eingang = zweiter.vor_wand(VORN, werte.hoelle_durchgang)
	pruefe(gewechselt and einsatz.platz == zweiter.platz and einsatz.phase == HoellenEinsatz.Phase.KAMPF and _raum_gebaut(einsatz)
			and _tore_offen(einsatz, false) and einsatz.held.position.distance_to(Vector3(eingang.x, 0.0, eingang.y)) < 1.5,
			"Durch den hinteren Ausgang kommt der Held in den Raum dahinter, mit dessen Maßen, Ausgängen und Säulen")
	# Die Gegner stehen schon im Raum. Bevor der Test sie besiegt, vergeht Zeit mit ihnen.
	_pruefe_kartenfelder(einsatz, zweiter.platz, [erster.platz])
	await warte(0.3)
	geraeumt = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	var getragen: float = erster.energie + zweiter.energie + zweiter.erz
	pruefe(geraeumt and is_equal_approx(einsatz.beute(), getragen) and zweiter.energie > 0.0 and einsatz.geraeumt == 2,
			"Die Beute beider Räume zählt zusammen")
	pruefe(einsatz._meldung.text == "Fund: Energie +%s · Erz +%s" % [einsatz._zahl(zweiter.energie), einsatz._zahl(zweiter.erz)]
			and zweiter.erz > zweiter.energie
			and einsatz.funde.is_empty() and not _hinweis(einsatz).contains("Funde:"),
			"Der Erzfund steht als Fund in der Meldung und zählt nicht als Gegenstand (%.1f Erz)" % zweiter.erz)
	# Die Zeile oben im Bild folgt, sobald das nächste Bild berechnet ist.
	await process_frame
	await process_frame
	var energie: float = erster.energie + zweiter.energie
	pruefe(is_equal_approx(einsatz.energie, energie) and is_equal_approx(einsatz.erz, zweiter.erz)
			and einsatz._info.text.contains("Energie %s   Erz %s" % [einsatz._zahl(energie), einsatz._zahl(zweiter.erz)]),
			"Auch der Raum mit Erzfund hebt die getragene Energie, der Fund füllt das getragene Erz, beides steht im Bild")
	pruefe(einsatz.held.glut > glut_nach_stoss and einsatz.held.glut <= werte.glut_max,
			"Mit Gegnern im Raum wächst die Glut über die Zeit (Glut %.1f nach %.1f)" % [einsatz.held.glut, glut_nach_stoss])

	# Zurück in den geräumten Raum: keine Gegner, keine Beute.
	await _gehe_durch(einsatz, VORN)
	await warte(werte.erste_welle_nach + 0.5)
	_pruefe_kartenfelder(einsatz, erster.platz, [erster.platz, zweiter.platz])
	eingang = erster.vor_wand(HINTEN, werte.hoelle_durchgang)
	pruefe(einsatz.platz == erster.platz and einsatz.phase == HoellenEinsatz.Phase.FREI and einsatz.gegner.is_empty()
			and is_equal_approx(einsatz.beute(), getragen) and _tore_offen(einsatz, true) and _schild(einsatz, HINTEN) == "geräumt"
			and einsatz.held.position.distance_to(Vector3(eingang.x, 0.0, eingang.y)) < 0.5,
			"Der Weg zurück steht offen: Ein geräumter Raum bleibt leer und bringt keine Beute mehr")

	var kurz: float = werte.ritual_grunddauer + werte.ritual_dauer_je_beute * erster.energie
	# Die erste Welle des Rituals kommt, bevor es endet.
	werte.erste_welle_nach = 0.2
	# An der Wand steht der Held außerhalb des Kreises.
	_stelle(einsatz, HINTEN, 1.0)
	await _klick("rueckkehr")
	pruefe(einsatz.phase == HoellenEinsatz.Phase.RITUAL and _tore_offen(einsatz, false)
			and is_equal_approx(einsatz.halte_dauer, werte.ritual_grunddauer + werte.ritual_dauer_je_beute * getragen)
			and einsatz.halte_dauer > kurz, "Mehr Beute verlängert das Ritual (%.1f s statt %.1f s nach einem Raum), die Ausgänge schließen sich" % [
			einsatz.halte_dauer, kurz])
	await warte(0.3)
	pruefe(not einsatz.haelt_kreis() and einsatz.gehalten == 0.0 and _hinweis(einsatz).contains("in den Kreis!"),
			"Außerhalb des Kreises läuft die Zeit des Rituals nicht")
	einsatz.held.position = Vector3.ZERO
	var besiegt_vorher: int = einsatz.besiegt_gesamt
	var zurueck: bool = await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, einsatz.halte_dauer + 3.0)
	pruefe(zurueck and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.besiegt_gesamt - besiegt_vorher >= werte.ritual_imps_je_welle,
			"Der Held hält den Kreis gegen Wellen, bis das Ritual endet (%d Gegner besiegt)" % (einsatz.besiegt_gesamt - besiegt_vorher))
	pruefe(gemeldet.size() == 1 and gemeldet[0] == einsatz.ausgang and einsatz.ausgang.art == "erfolg"
			and is_equal_approx(einsatz.ausgang.energie, energie) and is_equal_approx(einsatz.ausgang.erz, zweiter.erz)
			and einsatz.ausgang.funde.is_empty() and einsatz.fehler.is_empty(),
			"Der Einsatz meldet einmal den Ausgang „erfolg“ mit getragener Energie, getragenem Erz und ohne Funde")
	pruefe(is_equal_approx(welt.held.energie, energie_vorher + energie) and is_equal_approx(welt.erz, erz_vorher + zweiter.erz)
			and welt.tag == 0 and welt.tag_offen and welt.statistik["energie"] == 1 and welt.held.tode == 0 and welt.held.regeneration == 0,
			"Die Energie kommt beim Helden an, das Erz bei der Basis, der Tag ist noch offen")
	pruefe(einsatz.gegner.is_empty() and _hinweis(einsatz).contains(
			"Am Thron kommen an: %s von %s Energie für den Helden und %s von %s Erz für die Basis." % [
			einsatz._zahl(energie), einsatz._zahl(energie), einsatz._zahl(zweiter.erz), einsatz._zahl(zweiter.erz)])
			and not _hinweis(einsatz).contains("Fund") and welt.held.rucksack.is_empty(),
			"Nach der Rückkehr sind keine Gegner mehr da, das Ergebnis steht im Bild, ohne Funde")
	var endzeit: float = einsatz._spielzeit
	await warte(1.1)
	pruefe(endzeit > 0.0 and einsatz._spielzeit == endzeit and einsatz._info.text.contains("Zeit " + einsatz._zeit_text()),
			"Nach dem Ritual bleibt die angezeigte Einsatzzeit stehen")


## Happy Path der Funde: Der zweite Raum bringt einen Gegenstand. Kein Schild
## kündigt ihn an, geräumt trägt ihn der Held, und nach dem Ritual liegt er im Rucksack.
func _teste_fund_im_zweiten_raum() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_gegenstand_chance = 0.4
	# Eine Welt, deren Karte im Startraum keinen Fund hat, dahinter Erz und einen Gegenstand.
	var welt: Welt = null
	for seed_wert in 400:
		var probe := Welt.new(SimWerte.fuer_spiel(), seed_wert, "mittel", Welt.OHNE_BOT, 0)
		var probe_karte := Raumkarte.new(werte, probe.werte, 1, probe.seed_wert)
		var start: Raumkarte.Raum = probe_karte.raum(probe_karte.start)
		var dahinter: Raumkarte.Raum = probe_karte.raum(start.nachbarn[HINTEN])
		if _energie(probe) != null and start.gegenstand.is_empty() and start.erz == 0.0 \
				and not dahinter.gegenstand.is_empty() and dahinter.erz > 0.0:
			welt = probe
			break
	pruefe(welt != null, "Eine Welt mit Erz und einem Gegenstand nur im Raum hinter dem Start findet sich")
	if welt == null:
		return
	var zufall: int = welt.rng.state
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	var erster: Raumkarte.Raum = _raum(einsatz)
	var zweiter: Raumkarte.Raum = einsatz.karte.raum(erster.nachbarn[HINTEN])
	var text: String = HoellenEinsatz.gegenstand_text(zweiter.gegenstand)
	pruefe(text == "%s, %s" % [HoellenEinsatz.PLATZ_TEXTE[zweiter.gegenstand["platz"]], HoellenEinsatz.SELTENHEIT_TEXTE[zweiter.gegenstand["seltenheit"]]]
			and _schild(einsatz, HINTEN) == _feld(einsatz, zweiter.platz)
			and _schild(einsatz, HINTEN).ends_with(" · Erz\n" + text.replace(", ", "\n")),
			"Schild und Karte kündigen Erz und den Gegenstand an (%s)" % text)
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	pruefe(einsatz.funde.is_empty() and einsatz.erz == 0.0 and not einsatz._meldung.text.contains("Fund")
			and not _hinweis(einsatz).contains("Funde"),
			"Ein Raum ohne Erz und ohne Gegenstand bringt keinen Fund")
	await _gehe_durch(einsatz, HINTEN)
	var geraeumt: bool = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	pruefe(geraeumt and einsatz.funde.size() == 1 and einsatz.funde[0] == zweiter.gegenstand
			and is_equal_approx(einsatz.erz, zweiter.erz)
			and einsatz._meldung.text == "Fund: Energie +%s · Erz +%s · %s" % [einsatz._zahl(zweiter.energie), einsatz._zahl(zweiter.erz), text]
			and _hinweis(einsatz).contains("Funde: 1"),
			"Der geräumte Raum gibt Erz und Gegenstand als Fund, mit Meldung im Bild, nur der Gegenstand zählt zu den Funden")
	# Die übrigen Fälle der Meldung, an den Räumen einer Karte mit selteneren Gegenständen.
	var andere_werte: KampfWerte = _werte()
	andere_werte.hoelle_gegenstand_chance = 0.1
	var andere_karte := Raumkarte.new(andere_werte, welt.werte, 1, 5)
	var nur_gegenstand: bool = false
	var nur_erz: bool = false
	var ohne_fund_raum: bool = false
	var texte: bool = true
	for reihe in REIHEN:
		for spalte in SPALTEN:
			var raum: Raumkarte.Raum = andere_karte.raum(Vector2i(spalte, reihe))
			var erwartet: PackedStringArray = []
			if raum.erz > 0.0:
				erwartet.append("Erz +%s" % einsatz._zahl(raum.erz))
			if not raum.gegenstand.is_empty():
				erwartet.append(HoellenEinsatz.gegenstand_text(raum.gegenstand))
			texte = texte and einsatz._fund_text(raum) == " · ".join(erwartet)
			nur_gegenstand = nur_gegenstand or (raum.erz == 0.0 and not raum.gegenstand.is_empty())
			nur_erz = nur_erz or (raum.erz > 0.0 and raum.gegenstand.is_empty())
			ohne_fund_raum = ohne_fund_raum or (raum.erz == 0.0 and raum.gegenstand.is_empty())
	pruefe(texte and nur_gegenstand and nur_erz and ohne_fund_raum,
			"Der Fundtext nennt nur Erz, nur den Gegenstand, beides oder nichts, je nach Raum")
	await process_frame
	var meldung: Label = einsatz._meldung
	var gitter := einsatz._karten_felder[0].get_parent() as GridContainer
	var karte: Rect2 = gitter.get_global_rect()
	var hinweis: Rect2 = einsatz._hinweis.get_global_rect()
	var spalten: int = einsatz.kartengroesse().x
	var kartenbreite: float = spalten * einsatz._karten_felder[0].custom_minimum_size.x + (spalten - 1) * gitter.get_theme_constant("h_separation")
	var bereich: Rect2 = _textbereich(meldung, meldung.text)
	pruefe(meldung.visible and meldung.get_line_count() == 1 and meldung.size.x == 1600.0 and is_equal_approx(karte.size.x, kartenbreite)
			and not bereich.intersects(karte) and not bereich.intersects(hinweis),
			"Die Meldung des Funds überschneidet bei 1600 px Breite weder die Karte noch den Hinweis (x %.0f bis %.0f, Karte ab x %.0f)" % [
			bereich.position.x, bereich.end.x, karte.position.x])
	var frei: bool = true
	for platz: String in HoellenEinsatz.PLATZ_TEXTE:
		for seltenheit: String in HoellenEinsatz.SELTENHEIT_TEXTE:
			var laengster: Rect2 = _textbereich(meldung, "Fund: Energie +999,9 · Erz +999,9 · %s, %s" % [
					HoellenEinsatz.PLATZ_TEXTE[platz], HoellenEinsatz.SELTENHEIT_TEXTE[seltenheit]])
			frei = frei and not laengster.intersects(karte) and not laengster.intersects(hinweis)
	pruefe(frei, "Auch mit viel Erz, jedem anderen Platz und jeder Seltenheit bleibt die Meldung frei von Karte und Hinweis")
	pruefe(welt.rng.state == zufall and welt.tag == 0 and welt.held.rucksack.is_empty(),
			"Erzeugen, Anzeigen und Betreten der Karte lassen den Zufall der Welt unverändert")
	einsatz.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	var ohne_fund: float = werte.ritual_grunddauer + werte.ritual_dauer_je_beute * einsatz.beute()
	pruefe(einsatz.phase == HoellenEinsatz.Phase.RITUAL and is_equal_approx(einsatz.halte_dauer, ohne_fund + werte.ritual_dauer_je_fund),
			"Nur der Gegenstand verlängert das Ritual um den festen Wert, das Erz zählt als Beute (%.1f s statt %.1f s)" % [
			einsatz.halte_dauer, ohne_fund])
	await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, einsatz.halte_dauer + 3.0)
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "erfolg" and einsatz.ausgang.funde.size() == 1
			and welt.held.rucksack.size() == 1 and welt.held.rucksack[0] == zweiter.gegenstand and welt.statistik["gegenstaende"] == 1
			and _hinweis(einsatz).contains("Von 1 Fund kommt 1 am Thron an.") and is_equal_approx(welt.erz, zweiter.erz),
			"Nach dem Ritual liegt der Gegenstand im Rucksack und das Erz in der Basis, die Anzeige nennt den Fund")


## Happy Path der Gefangenen: Nur ein Mensch liegt noch in Ketten, jeder Raum
## hat Gefangene. Der ersten Kampfraum bekommt ihn, der Raum dahinter niemanden. Genau
## ein Mensch kommt an, das Ritual dauert einen Fund länger.
func _teste_gefangene_befreien() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_gefangene_chance = 1.0
	var welt: Welt = _neue_welt()
	welt.gefangene = 1.0
	var befreite_vorher: float = welt.befreite
	var verschleppte_vorher: float = welt.verschleppte
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var erster: Raumkarte.Raum = _raum(einsatz)
	var zweiter: Raumkarte.Raum = einsatz.karte.raum(erster.nachbarn[HINTEN])
	var gruppe: Node3D = einsatz._gefangene_im_raum
	pruefe(not _schild(einsatz, HINTEN).contains("Gefangene") and not _feld(einsatz, zweiter.platz).contains("Gefangene"),
			"Nach Zuteilung des letzten Gefangenen kündigen Schild und Karte keine weitere Gruppe an")
	pruefe(einsatz.gefangene_zu_beginn == 1 and erster.gefangene == 1 and zweiter.gefangenen_fund and zweiter.gefangene == 0
			and is_instance_valid(gruppe) and gruppe.is_inside_tree() and gruppe.visible and einsatz.befreite == 0,
			"Beim Betreten ist der letzte Gefangene im ersten Kampfraum sichtbar, der Raum dahinter ist noch nicht zugeteilt")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	pruefe(einsatz.befreite == 1 and einsatz.gruppen == 1 and not gruppe.visible
			and einsatz._fund_text(erster).contains("Befreite +1")
			and einsatz._meldung.text == "Fund: Energie +%s · %s" % [einsatz._zahl(erster.energie), einsatz._fund_text(erster)]
			and _hinweis(einsatz).contains("Befreite: 1"),
			"Geräumt nimmt der Held die Gruppe wie Erz von selbst mit, Meldung und Hinweis nennen sie")
	await _gehe_durch(einsatz, HINTEN)
	pruefe(einsatz.platz == zweiter.platz and zweiter.gefangene == 0 and not einsatz._fund_text(zweiter).contains("Befreite"),
			"Mehr als die Gefangenen zu Einsatzbeginn teilt der Einsatz nicht zu: Der zweite Raum hat niemanden")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	await process_frame
	await process_frame
	pruefe(einsatz.befreite == 1 and einsatz.gruppen == 1 and einsatz._info.text.contains("Befreite 1"),
			"Nach dem zweiten Raum trägt der Held weiter einen Befreiten, die Zeile oben nennt ihn")
	einsatz.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	var ohne_gruppe: float = werte.ritual_grunddauer + werte.ritual_dauer_je_beute * einsatz.beute()
	pruefe(einsatz.phase == HoellenEinsatz.Phase.RITUAL and is_equal_approx(einsatz.halte_dauer, ohne_gruppe + werte.ritual_dauer_je_fund),
			"Die Gruppe verlängert das Ritual einmal um den festen Wert eines Funds (%.1f s statt %.1f s)" % [einsatz.halte_dauer, ohne_gruppe])
	await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, einsatz.halte_dauer + 3.0)
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "erfolg" and einsatz.ausgang.befreite == 1
			and einsatz.ausgang.befreite_angekommen == 1 and is_equal_approx(welt.befreite, befreite_vorher + 1.0)
			and welt.gefangene == 0.0 and welt.verschleppte == verschleppte_vorher and welt.tag == 0,
			"Genau ein Mensch kommt an und fehlt danach den Gefangenen")
	pruefe(_hinweis(einsatz).contains("Von 1 Befreiten kehrt 1 heim."), "Das Ergebnis nennt getragene und angekommene Befreite")


## Happy Path: Im ersten Kampfraum liegt ein Offizier in Ketten. Der Held befreit ihn
## beim Räumen und kehrt zurück, er steht danach am Thron. Auch bei Chance 1
## zeigt sich je Einsatz nur einer.
func _teste_offizier_befreien() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_offizier_chance = 1.0
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var erster: Raumkarte.Raum = _raum(einsatz)
	var zweiter: Raumkarte.Raum = einsatz.karte.raum(erster.nachbarn[HINTEN])
	var form: Node3D = einsatz._offizier_im_raum
	pruefe(erster.offizier and zweiter.offizier_fund and not zweiter.offizier and einsatz.offiziere == 0
			and is_instance_valid(form) and form.is_inside_tree() and form.visible,
			"Beim Betreten zeigt sich der Offizier des ersten Kampfraums, der Raum dahinter hat noch keinen")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	pruefe(einsatz.offiziere == 1 and not form.visible and einsatz._fund_text(erster).contains("Offizier")
			and einsatz._meldung.text == "Fund: Energie +%s · %s" % [einsatz._zahl(erster.energie), einsatz._fund_text(erster)]
			and _hinweis(einsatz).contains("Offizier befreit"),
			"Geräumt nimmt der Held den Offizier von selbst mit, Meldung und Hinweis nennen ihn")
	await _gehe_durch(einsatz, HINTEN)
	pruefe(einsatz.platz == zweiter.platz and not zweiter.offizier and not einsatz._fund_text(zweiter).contains("Offizier")
			and (not is_instance_valid(einsatz._offizier_im_raum) or not einsatz._offizier_im_raum.is_inside_tree()),
			"Je Einsatz zeigt sich höchstens ein Offizier, auch bei Chance 1")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	await process_frame
	await process_frame
	pruefe(einsatz.offiziere == 1 and einsatz._info.text.contains("Offizier"),
			"Nach dem zweiten Raum trägt der Held weiter genau einen Offizier, die Zeile oben nennt ihn")
	einsatz.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	var ohne: float = werte.ritual_grunddauer + werte.ritual_dauer_je_beute * einsatz.beute()
	pruefe(einsatz.phase == HoellenEinsatz.Phase.RITUAL and is_equal_approx(einsatz.halte_dauer, ohne + werte.ritual_dauer_je_fund),
			"Der Offizier verlängert das Ritual um einen Fund (%.1f s statt %.1f s)" % [einsatz.halte_dauer, ohne])
	await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, einsatz.halte_dauer + 3.0)
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "erfolg" and einsatz.ausgang.offiziere == 1
			and einsatz.ausgang.offizier_angekommen == 1 and welt.front.offiziere.size() == 1
			and welt.front.offiziere[0].fuehrt(SimWerte.BASIS) and welt.front.offiziere[0].tempo == 2.0
			and welt.statistik["offiziere"] == 1,
			"Zurück am Thron steht Offizier 1 dort und zieht mit Tempo 2")
	pruefe(_hinweis(einsatz).contains("Offizier 1 ist befreit und wartet am Thron auf seinen Befehl."),
			"Das Ergebnis nennt den angekommenen Offizier")
	# Ohne Geister zeigt sich keiner.
	var ohne_geister: Welt = _neue_welt()
	ohne_geister.werte.schalte_ab("geister")
	einsatz = await _im_kampfraum(ohne_geister, _energie(ohne_geister), werte)
	pruefe(einsatz.fehler.is_empty() and _raum(einsatz).offizier_fund and not _raum(einsatz).offizier
			and einsatz._offizier_im_raum == null, "Ohne Geister zeigt sich kein Offizier")


## Stirbt der Held mit dem Offizier, entscheidet der Zufall der Welt, ob er ankommt.
## Ein Offizier, der schon in Ketten lag, bleibt sonst in Ketten.
func _teste_tod_mit_offizier() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_offizier_chance = 1.0
	for verloren: bool in [true, false]:
		var welt: Welt = _neue_welt()
		var gefesselt: Offizier = welt.front.befreie_offizier()
		gefesselt.kette()
		var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
		await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
		await _gehe_durch(einsatz, HINTEN)
		_setze_todeszufall(welt, verloren)
		einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
		await warte(0.2)
		pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "tod" and einsatz.ausgang.offiziere == 1
				and (einsatz.ausgang.offizier_angekommen == 0) == verloren and gefesselt.in_ketten == verloren
				and welt.front.offiziere.size() == 1 and welt.held.tode == 1
				and _hinweis(einsatz).contains("Der befreite Offizier bleibt in der Hölle in Ketten." if verloren
						else "Offizier 1 ist befreit und wartet am Thron auf seinen Befehl."),
				"Nach dem Tod %s, das Ergebnis nennt ihn" % (
				"liegt der Offizier weiter in Ketten" if verloren else "steht der Offizier am Thron"))


## Happy Path und Wiederbesuch: Im ersten Kampfraum liegen Offizier und Legende in Ketten.
## Erst das Betreten zeigt die Legende, der Raum dahinter hat trotz Fund keine.
## Jeder Geist verlängert das Ritual einmal, auch nach erneutem Betreten und
## Räumen weiterer Räume. Nach dem Fall ihrer Linie bringt ein zweiter Einsatz
## dieselbe Legende genau einmal an den Thron zurück.
func _teste_legende_befreien() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_offizier_chance = 1.0
	werte.hoelle_legenden_chance = 1.0
	var welt: Welt = _neue_welt()
	var alvar: String = SimWerte.LEGENDE
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var erster: Raumkarte.Raum = _raum(einsatz)
	var zweiter: Raumkarte.Raum = einsatz.karte.raum(erster.nachbarn[HINTEN])
	var form: Node3D = einsatz._legende_im_raum
	pruefe(erster.offizier and erster.legende == alvar and zweiter.legenden_fund and zweiter.legende.is_empty()
			and einsatz.legende.is_empty() and is_instance_valid(form) and form.is_inside_tree() and form.visible
			and is_instance_valid(einsatz._offizier_im_raum) and einsatz._offizier_im_raum.visible,
			"Beim Betreten zeigen sich Offizier und Alvar im ersten Kampfraum, der Raum dahinter hat noch keine Legende")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	pruefe(einsatz.legende == alvar and einsatz.offiziere == 1 and not form.visible and einsatz._fund_text(erster).contains(alvar)
			and einsatz._meldung.text.contains(alvar) and _hinweis(einsatz).contains("Alvar befreit")
			and _hinweis(einsatz).contains("Offizier befreit"),
			"Geräumt nimmt der Held Offizier und Alvar von selbst mit, Meldung und Hinweis nennen beide")
	var mit_beiden: float = werte.ritual_grunddauer + werte.ritual_dauer_je_beute * einsatz.beute() + 2.0 * werte.ritual_dauer_je_fund
	pruefe(is_equal_approx(einsatz.ritual_dauer_jetzt(), mit_beiden), "Offizier und Legende verlängern das Ritual je um einen Fund")
	await _gehe_durch(einsatz, HINTEN)
	pruefe(einsatz.platz == zweiter.platz and zweiter.legende.is_empty() and not einsatz._fund_text(zweiter).contains(alvar),
			"Je Einsatz zeigt sich höchstens eine Legende, auch bei Chance 1")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	await _gehe_durch(einsatz, VORN)
	await process_frame
	await process_frame
	var ohne: float = werte.ritual_grunddauer + werte.ritual_dauer_je_beute * einsatz.beute()
	pruefe(einsatz.platz == erster.platz and einsatz.phase == HoellenEinsatz.Phase.FREI and einsatz.legende == alvar
			and einsatz.offiziere == 1 and is_equal_approx(einsatz.ritual_dauer_jetzt(), ohne + 2.0 * werte.ritual_dauer_je_fund)
			and einsatz._info.text.contains(alvar),
			"Nach Wiederbesuch und weiterem Raum verlängern Offizier und Legende das Ritual je einmal (%.1f s statt %.1f s)" % [
			einsatz.ritual_dauer_jetzt(), ohne])
	einsatz.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, einsatz.halte_dauer + 3.0)
	var legende: Front.Legende = welt.front.legende
	pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "erfolg" and einsatz.ausgang.legende == alvar
			and einsatz.ausgang.legende_angekommen == alvar and legende.steht_in(SimWerte.BASIS) and welt.front.legendenfunde == 1
			and _hinweis(einsatz).contains("Alvar ist befreit und wartet am Thron auf seinen Befehl."),
			"Zurück am Thron steht Alvar dort, das Ergebnis nennt ihn")
	# Ihre Linie fällt, ein zweiter Einsatz befreit dieselbe Legende erneut.
	pruefe(welt.sende_legende("A1L1").is_empty(), "Die befreite Legende lässt sich an die Linie schicken")
	for i in 5:
		if legende.steht_in("A1L1"):
			break
		welt.beende_tag()
	welt.front.abschnitte[0].zustand = 0.01
	welt.beende_tag()
	pruefe(legende.ort.is_empty() and welt.verfuegbare_legende() == alvar and welt.front.abschnitte[0].linie == 1,
			"Nach dem Fall seiner Linie liegt Alvar wieder in Ketten")
	einsatz = await _im_kampfraum(welt, _energie(welt), werte)
	pruefe(_raum(einsatz).legende == alvar, "Der nächste Einsatz zeigt dieselbe Legende")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	einsatz.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, einsatz.halte_dauer + 3.0)
	pruefe(einsatz.ausgang != null and einsatz.ausgang.legende_angekommen == alvar and legende == welt.front.legende
			and legende.steht_in(SimWerte.BASIS) and welt.front.legendenfunde == 2 and welt.verfuegbare_legende().is_empty(),
			"Nach erneuter Befreiung steht derselbe Alvar genau einmal am Thron")


## Ist keine Legende verfügbar, entfallen Anzeige und Ritualverlängerung.
func _teste_legende_ohne_verfuegbare() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_legenden_chance = 1.0
	var welt: Welt = _neue_welt()
	welt.front.legende.ankommen(SimWerte.BASIS)
	welt.front.legendenfunde = 1
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var erster: Raumkarte.Raum = _raum(einsatz)
	pruefe(erster.legenden_fund and erster.legende.is_empty() and einsatz._legende_im_raum == null,
			"Ohne verfügbare Legende zeigt sich trotz Fund keine")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	var ohne: float = werte.ritual_grunddauer + werte.ritual_dauer_je_beute * einsatz.beute()
	pruefe(einsatz.legende.is_empty() and is_equal_approx(einsatz.ritual_dauer_jetzt(), ohne)
			and not einsatz._meldung.text.contains(SimWerte.LEGENDE), "Ohne verfügbare Legende bleibt das Ritual unverändert")


## Bei sicherer Fundchance zeigt sich die Legende auch ohne Offiziere und der Offizier auch ohne Legenden.
func _teste_legendenschalter() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_offizier_chance = 1.0
	werte.hoelle_legenden_chance = 1.0
	for aus: String in ["geister", "legenden"]:
		var welt: Welt = _neue_welt()
		welt.werte.schalte_ab(aus)
		var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
		var raum: Raumkarte.Raum = _raum(einsatz)
		await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
		if aus == "geister":
			pruefe(einsatz.fehler.is_empty() and not raum.offizier and einsatz.offiziere == 0 and einsatz.legende == SimWerte.LEGENDE,
					"Ohne Offiziere ist die Legende auffindbar")
		else:
			pruefe(einsatz.fehler.is_empty() and raum.offizier and einsatz.offiziere == 1 and not raum.legenden_fund
					and einsatz.legende.is_empty(), "Ohne Legenden ist der Offizier auffindbar")


## Stirbt der Held nach der Befreiung, entscheidet der Zufall der Welt: Die Legende
## kommt an oder bleibt für eine spätere Befreiung in Ketten.
func _teste_tod_mit_legende() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_legenden_chance = 1.0
	for verloren: bool in [true, false]:
		var welt: Welt = _neue_welt()
		var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
		await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
		await _gehe_durch(einsatz, HINTEN)
		_setze_todeszufall(welt, verloren)
		einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
		await warte(0.2)
		pruefe(einsatz.ausgang != null and einsatz.ausgang.art == "tod" and einsatz.ausgang.legende == SimWerte.LEGENDE
				and einsatz.ausgang.legende_angekommen.is_empty() == verloren
				and welt.front.legende.ort == ("" if verloren else SimWerte.BASIS)
				and welt.front.legendenfunde == (0 if verloren else 1)
				and (welt.verfuegbare_legende() == SimWerte.LEGENDE) == verloren and welt.held.tode == 1
				and _hinweis(einsatz).contains("Alvar bleibt in der Hölle in Ketten." if verloren
						else "Alvar ist befreit und wartet am Thron auf seinen Befehl."),
				"Nach dem Tod %s, das Ergebnis nennt Alvars Verbleib" % (
				"bleibt Alvar in Ketten und verfügbar" if verloren else "steht Alvar am Thron"))


## Stellt den Zufall der Welt so, dass seine nächste Entscheidung nach einem Tod
## in der Hölle (Welt._todesverlust()) ein Stück kostet oder nicht.
func _setze_todeszufall(welt: Welt, verloren: bool) -> void:
	var zustand: int = 0
	var gestellt: bool = false
	while not gestellt:
		zustand += 1
		welt.rng.seed = zustand
		gestellt = (welt.rng.randf() < fposmod(welt.werte.tod_beute_verlust, 1.0)) == verloren
	welt.rng.seed = zustand


## Die Gegner eines Raums stehen schon darin, wenn der Held ihn betritt, mit
## Abstand zu ihm. Sie kündigen sich nicht am Boden an.
func _teste_gegner_stehen_im_raum() -> void:
	var werte: KampfWerte = _werte()
	# Wer sich erst ankündigte, stünde bei der Prüfung noch nicht im Raum.
	werte.erste_welle_nach = 5.0
	werte.erscheinen_ankuendigung = 5.0
	# Auf dem Weg nach Norden rechts vom Eingang kommen alle vier Arten vor.
	var welt := Welt.new(SimWerte.fuer_spiel(), 2, "mittel", Welt.OHNE_BOT, 0)
	# Abstand jedes Gegners zum Helden und sein Platz im Raum in dem Augenblick, in dem er entsteht.
	var abstaende: Array[float] = []
	var im_raum: Array[bool] = []
	var merke: Callable = func(einsatz: HoellenEinsatz) -> void:
		einsatz.child_entered_tree.connect(func(kind: Node) -> void:
			if kind is Gegner:
				var ort: Vector3 = (kind as Gegner).position
				abstaende.append(ort.distance_to(einsatz.held.position))
				im_raum.append(absf(ort.x) < einsatz.werte.arena_breite * 0.5 - 1.0 and absf(ort.z) < einsatz.werte.arena_tiefe * 0.5 - 1.0))
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte, merke)
	var stehen: bool = true
	var gegner_gesamt: int = 0
	var brecher_gesamt: int = 0
	var waechter_gesamt: int = 0
	var hexer_gesamt: int = 0
	var reihen: int = REIHEN
	for reihe in reihen:
		var raum: Raumkarte.Raum = _raum(einsatz)
		var imps: int = 0
		var brecher: int = 0
		var waechter: int = 0
		var hexer: int = 0
		for einer: Gegner in einsatz.gegner:
			stehen = stehen and einer.ist_aktiv()
			if einer.art == Gegner.Art.BRECHER:
				brecher += 1
			elif einer.art == Gegner.Art.GLUTWAECHTER:
				waechter += 1
			elif einer.art == Gegner.Art.HEXER:
				hexer += 1
			else:
				imps += 1
		gegner_gesamt += raum.imps + raum.brecher + raum.hexer + raum.glutwaechter
		waechter_gesamt += waechter
		brecher_gesamt += raum.brecher
		hexer_gesamt += raum.hexer
		stehen = stehen and einsatz.phase == HoellenEinsatz.Phase.KAMPF and imps == raum.imps and brecher == raum.brecher \
				and hexer == raum.hexer and einsatz._warteschlange.is_empty() and abstaende.size() == gegner_gesamt \
				and waechter == raum.glutwaechter and _staerke_im_raum(einsatz) == raum.staerke \
				and einsatz._meldung.text.contains("Glutwächter") == (waechter == 1) \
				and einsatz._meldung.text == einsatz._gegner_text(raum.imps, raum.brecher, raum.hexer, raum.glutwaechter)
		stehen = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 2.0) and stehen
		if reihe < reihen - 1:
			await _gehe_durch(einsatz, HINTEN)
	pruefe(stehen and einsatz.geraeumt == reihen and einsatz.besiegt_gesamt == gegner_gesamt
			and brecher_gesamt > 0 and hexer_gesamt > 0 and waechter_gesamt > 0
			and gegner_gesamt > brecher_gesamt + hexer_gesamt + waechter_gesamt,
			"Die Gegner stehen wie angekündigt im Raum (%d Gegner in %d Räumen, davon %d Brecher, %d Hexer und %d Glutwächter)" % [
			gegner_gesamt, reihen, brecher_gesamt, hexer_gesamt, waechter_gesamt])
	pruefe(abstaende.min() >= werte.erscheinen_mindestabstand_zum_held and not im_raum.has(false),
			"Kein Gegner steht näher am Helden als der Mindestabstand (kleinster Abstand %.1f m bei %.1f m)" % [
			abstaende.min(), werte.erscheinen_mindestabstand_zum_held])
	pruefe(einsatz.verstaerkungen == 0 and einsatz.aufmerksamkeit() == 0 and einsatz._info.text.contains("Aufmerksamkeit 0"),
			"Wer die Räume schnell räumt, sieht keine Verstärkung, die Kopfzeile nennt die Aufmerksamkeit")


func _teste_glutwaechter() -> void:
	var werte: KampfWerte = _werte()
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 2.0)
	var held: Held = einsatz.held
	var leben: float = held.leben
	var ort: Vector3 = held.position + Vector3.FORWARD * 2.0
	var elite: Gegner = einsatz.gegner_erzeugen(Gegner.Art.GLUTWAECHTER, ort, true)
	pruefe(elite.max_leben == werte.glutwaechter_leben and elite.max_leben > werte.brecher_leben
			and elite._hieb_schaden > werte.brecher_hieb_schaden, "Der Glutwächter ist stärker als ein Brecher")
	var angekuendigt: bool = await warte_bis(func() -> bool: return elite.zustand == Gegner.Zustand.ANKUENDIGEN, 1.0)
	pruefe(angekuendigt and elite._anzeige.visible and held.leben == leben, "Der Kreis kündigt den Bodenschlag vor dem Schaden an")
	if ResourceLoader.exists(werte.glutwaechter_figur):
		var figur: Figur.Exemplar = elite.figur
		pruefe(figur != null and figur.skelett.find_bone("WingL") >= 0 and figur.skelett.find_bone("WingR") >= 0
				and figur.animation.current_animation == werte.glutwaechter_clips["ankuendigen"],
				"Die Spielfigur hat zwei Flügelknochen und holt zum Bodenschlag aus")
	var getroffen: bool = await warte_bis(func() -> bool: return elite.zustand == Gegner.Zustand.ERHOLEN, werte.brecher_ankuendigung + 0.2)
	pruefe(getroffen and is_equal_approx(leben - held.leben, werte.glutwaechter_schaden)
			and werte.glutwaechter_schaden > werte.brecher_schaden, "Der Bodenschlag trifft mit dem Schaden des Glutwächters")
	elite.nimm_treffer(elite.leben, Vector3.FORWARD, 0.0, 0)
	pruefe(elite.zustand == Gegner.Zustand.TOT and not elite in einsatz.gegner, "Der Glutwächter lässt sich besiegen")
	werte.glutwaechter_figur = ""
	_meldungen.leere()
	pruefe(Gegner.lade_figur(Gegner.Art.GLUTWAECHTER, werte) == null and _meldungen.mit("Glutwächter") == 0,
			"Ein leerer Figurenpfad lässt den Glutwächter ohne Meldung aus Grundformen")
	werte.glutwaechter_figur = "res://assets/figuren/fehlender_waechter.scn"
	var groesse: float = werte.glutwaechter_figur_groesse
	werte.glutwaechter_figur_groesse = 0.0
	_meldungen.leere()
	pruefe(Gegner.lade_figur(Gegner.Art.GLUTWAECHTER, werte) == null and _meldungen.mit("Glutwächter") == 1
			and _meldungen.mit("KampfWerte.glutwaechter_figur_groesse = 0") == 1,
			"Eine ungültige Größe des Glutwächters nennt ihren eigenen Wert")
	werte.glutwaechter_figur_groesse = groesse
	_meldungen.leere()
	pruefe(Gegner.lade_figur(Gegner.Art.GLUTWAECHTER, werte) == null
			and _meldungen.mit("Figur des Glutwächters nicht ladbar: " + werte.glutwaechter_figur) == 1,
			"Fehlt die Figur des Glutwächters, nennt die Meldung ihren Pfad")


## Auch in einem Raum der Hölle läuft ein Gegner um eine Säule herum: Der Weg
## nutzt die Säulen des Raums, in dem der Held gerade steht.
func _teste_gegner_umgehen_saeule() -> void:
	var werte: KampfWerte = _werte()
	# Ohne Ansturm läuft der Imp bis zum Hieb heran.
	werte.imp_ansturm_ab = werte.imp_angriffsabstand + 1.0
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	var geraeumt: bool = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 2.0)
	var raum: Raumkarte.Raum = _raum(einsatz)
	if not geraeumt or raum.saeulen.is_empty():
		pruefe(false, "Der erste Raum ist geräumt und hat Säulen (geräumt: %s, Säulen: %d)" % [geraeumt, raum.saeulen.size()])
		return
	# Held und Imp stehen sich an einer Säule gegenüber, im Durchgang zu Wand
	# oder Nachbarsäule.
	var saeule: Vector2 = raum.saeulen[0]
	einsatz.held.position = Vector3(saeule.x, 0.0, saeule.y - 2.2)
	var imp: Gegner = einsatz.gegner_erzeugen(Gegner.Art.IMP, Vector3(saeule.x, 0.0, saeule.y + 2.2), true)
	var aussen: float = werte.saeulen_groesse * 0.5 + imp.radius + werte.saeulen_abstand
	var umweg: float = 2.0 * Vector2(aussen, 2.2 - aussen).length() + 2.0 * aussen
	var bis_hieb: float = werte.imp_hieb_reichweite + werte.held_radius
	var zeit: float = (umweg - bis_hieb) / werte.imp_tempo + 0.3
	var greift_an: bool = await warte_bis(func() -> bool: return imp.greift_an(), zeit)
	pruefe(greift_an and imp.position.z < saeule.y - werte.saeulen_groesse * 0.5 and imp.position.distance_to(einsatz.held.position) <= bis_hieb + 0.01,
			"Im Raum der Hölle läuft ein Imp um die Säule im Weg herum und greift den Helden an (in höchstens %.1f s)" % zeit)


## Die Verstärkung teilt ihre Stärke wie ein Raum auf: Bei hoher
## Aufmerksamkeit kommen auch Hexer, und die Meldung nennt sie.
func _teste_verstaerkung_mit_hexern() -> void:
	var werte: KampfWerte = _werte()
	var aufteilung: bool = true
	var mit_hexer: int = 0
	var rng := RandomNumberGenerator.new()
	for staerke in range(1, 31):
		for wurf in 20:
			rng.seed = hash([staerke, wurf])
			var trupp: Vector3i = Raumkarte.teile_auf(werte, rng, staerke)
			aufteilung = aufteilung and trupp.x >= 1 and trupp.y >= 0 and trupp.z >= 0 and trupp.x >= trupp.y + 2 * trupp.z \
					and trupp.x + trupp.y * werte.hoelle_brecher_staerke + trupp.z * werte.hoelle_hexer_staerke == staerke
			mit_hexer += 1 if trupp.z > 0 else 0
	pruefe(aufteilung and mit_hexer > 0, "Jede Aufteilung ergibt genau die Stärke und lässt je Brecher einen Imp und je Hexer zwei weitere (%d von 600 mit Hexer)" % mit_hexer)

	werte.hoelle_aufmerksamkeit_alle = 0.05
	werte.hoelle_verstaerkung_abstand = 1.0
	werte.held_leben = 100000.0
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var raum: Raumkarte.Raum = _raum(einsatz)
	var hexer_gekommen: bool = false
	var staerke_stimmt: bool = true
	for nr in range(1, 9):
		var gekommen: bool = await warte_bis(func() -> bool: return einsatz.verstaerkungen == nr, 1.5)
		var hexer: int = einsatz._warteschlange.count(Gegner.Art.HEXER)
		for einer: Gegner in einsatz.gegner:
			hexer += 1 if einer.art == Gegner.Art.HEXER and not einer.ist_aktiv() else 0
		staerke_stimmt = staerke_stimmt and gekommen and einsatz._meldung.text.begins_with("Verstärkung: ") \
				and einsatz._meldung.text.contains(" Hexer") == (hexer > 0)
		hexer_gekommen = hexer_gekommen or hexer > 0
		for einer: Gegner in einsatz.gegner.duplicate():
			if einer.ist_aktiv():
				einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
		if hexer_gekommen:
			break
	pruefe(raum.hexer == 0 and staerke_stimmt and hexer_gekommen,
			"Bei hoher Aufmerksamkeit bringt die Verstärkung auch Hexer, die Meldung nennt sie (nach %d Verstärkungen)" % einsatz.verstaerkungen)


## Happy Path der Verstärkung: Die Aufmerksamkeit wächst mit der Zeit im
## Einsatz. Dauert ein Kampf, erscheint Verstärkung mit ihrer Stärke, später
## mehr. Im geräumten Raum und im Ritual kommt keine.
func _teste_verstaerkung() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_aufmerksamkeit_alle = 1.0
	# Kein Vielfaches der Zeitspanne, damit die Aufmerksamkeit im Augenblick der Verstärkung feststeht.
	werte.hoelle_verstaerkung_abstand = 2.3
	werte.ritual_grunddauer = 3.0
	# Der Held übersteht den Kampf, ohne dass der Test die Gegner besiegt.
	werte.held_leben = 100000.0
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var raum: Raumkarte.Raum = _raum(einsatz)
	pruefe(einsatz.verstaerkungen == 0 and einsatz.aufmerksamkeit() == 0 and _staerke_im_raum(einsatz) == raum.staerke,
			"Zu Beginn ist die Hölle nicht aufmerksam, im Raum stehen nur seine eigenen Gegner (Stärke %d)" % raum.staerke)
	var erste: bool = await warte_bis(func() -> bool: return einsatz.verstaerkungen == 1, 4.0)
	var angekuendigt: int = 0
	for einer: Gegner in einsatz.gegner:
		angekuendigt += 0 if einer.ist_aktiv() else 1
	pruefe(erste and einsatz.aufmerksamkeit() == 2 and _staerke_im_raum(einsatz) == raum.staerke + 2
			and einsatz.phase == HoellenEinsatz.Phase.KAMPF and einsatz._meldung.text == "Verstärkung: 2 Imps",
			"Dauert der Kampf länger als der Abstand, kommt Verstärkung mit der Stärke der Aufmerksamkeit, eine Meldung nennt sie")
	pruefe(angekuendigt == 1 and einsatz._warteschlange.size() == 1,
			"Die Verstärkung erscheint nacheinander und kündigt sich am Boden an")
	var zweite: bool = await warte_bis(func() -> bool: return einsatz.verstaerkungen == 2, 4.0)
	pruefe(zweite and einsatz.aufmerksamkeit() == 4 and _staerke_im_raum(einsatz) == raum.staerke + 2 + 4
			and einsatz._meldung.text.begins_with("Verstärkung: "),
			"Später im Einsatz ist die Verstärkung stärker (Stärke 4 nach 2)")
	await process_frame
	await process_frame
	pruefe(einsatz._info.text.contains("Aufmerksamkeit 4"), "Die Kopfzeile zeigt die Aufmerksamkeit")
	var geraeumt: bool = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 2.2)
	pruefe(geraeumt and einsatz.verstaerkungen == 2 and einsatz.besiegt_gesamt > raum.imps + raum.brecher + raum.hexer
			and is_equal_approx(einsatz.energie, raum.energie) and is_equal_approx(einsatz.erz, raum.erz),
			"Geräumt ist der Raum erst ohne die Verstärkung, seine Beute hängt nicht von ihr ab (%d Gegner besiegt, %d aus dem Raum)" % [
			einsatz.besiegt_gesamt, raum.imps + raum.brecher + raum.hexer])
	var vorher: int = einsatz.aufmerksamkeit()
	await warte(werte.hoelle_verstaerkung_abstand + 0.7)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.FREI and einsatz.verstaerkungen == 2 and einsatz.gegner.is_empty()
			and einsatz._warteschlange.is_empty() and einsatz.aufmerksamkeit() > vorher,
			"Im geräumten Raum kommt keine Verstärkung, die Aufmerksamkeit wächst weiter (%d nach %d)" % [einsatz.aufmerksamkeit(), vorher])
	einsatz.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	var dauer: float = einsatz.halte_dauer
	var zurueck: bool = await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, dauer + 3.0)
	pruefe(zurueck and dauer > werte.hoelle_verstaerkung_abstand and einsatz.verstaerkungen > 2 and einsatz.halte_welle >= 1
			and einsatz.ausgang != null and einsatz.ausgang.art == "erfolg",
			"Im Ritual kommen Wellen und Verstärkung zusammen (%.1f s gehalten)" % dauer)


func _teste_ritual_verstaerkung() -> void:
	for faktor: float in [0.5, 0.25, 0.0]:
		var w: KampfWerte = _werte()
		w.ritual_verstaerkung_faktor = faktor
		w.hoelle_verstaerkung_abstand = 1.0
		w.erste_welle_nach = 10.0
		var welt: Welt = _neue_welt()
		var h: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), w)
		await _raeume(h, HoellenEinsatz.Phase.KAMPF, 2.0)
		h._spielzeit += 8.0 * w.hoelle_aufmerksamkeit_alle
		await _gehe_durch(h, KampfProbe.Seite.LINKS)
		await _klick("rueckkehr")
		await warte(0.9)
		pruefe(h.aufmerksamkeit() == 8 and h.verstaerkungen == 0 and h.phase == HoellenEinsatz.Phase.RITUAL,
				"Kein Nachholen nach langem Rückweg durch geräumte Räume")
		for i: int in [1, 2]:
			await warte(0.2)
			var anzahl: int = i if faktor > 0 else 0
			pruefe(h.verstaerkungen == anzahl and _staerke_im_raum(h) == i * roundi(8 * faktor) and h.halte_welle == 0,
					"Ritual außerhalb des Kreises, Abstand %d, Faktor %s" % [i, faktor])
			await warte(0.8)
			pruefe(h.verstaerkungen == anzahl, "Höchstens eine Verstärkung je Abstand")


## Die erste Welle und die erste Stufe der Aufmerksamkeit haben denselben Termin.
func _teste_gemeinsamer_termin() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_aufmerksamkeit_alle = 1.0
	werte.hoelle_verstaerkung_abstand = 1.0
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var erste: bool = await warte_bis(func() -> bool: return einsatz.verstaerkungen == 1, 1.1)
	pruefe(erste and einsatz._meldung.text == "Verstärkung: 1 Imp",
			"Am ersten gemeinsamen Termin erscheint im ersten Raum genau ein Imp als Verstärkung")
	var zweite: bool = await warte_bis(func() -> bool: return einsatz.verstaerkungen == 2, 1.1)
	pruefe(zweite and _staerke_im_raum(einsatz) == _raum(einsatz).staerke + 1 + 2,
			"Am zweiten gemeinsamen Termin hat die Verstärkung bereits Stärke 2")
	# Im Bild des nächsten Termins fällt der letzte Gegner.
	await warte_bis(func() -> bool:
		return einsatz._warteschlange.is_empty() and einsatz.gegner.all(func(einer: Gegner) -> bool: return einer.ist_aktiv()), 0.9)
	for einer: Gegner in einsatz.gegner.duplicate():
		einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
	einsatz._process(einsatz._naechste_verstaerkung - einsatz._spielzeit)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.FREI and _raum(einsatz).geraeumt and einsatz.verstaerkungen == 2,
			"Fällt der letzte Gegner am Verstärkungstermin, öffnet sich der Raum ohne weitere Welle")


## Regression: Bei Aufmerksamkeit 0 kommt keine Verstärkung, auch wenn der Kampf dauert.
func _teste_ohne_aufmerksamkeit() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_aufmerksamkeit_alle = 1000.0
	werte.hoelle_verstaerkung_abstand = 0.5
	werte.held_leben = 100000.0
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var raum: Raumkarte.Raum = _raum(einsatz)
	await warte(2.0)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.KAMPF and einsatz.aufmerksamkeit() == 0 and einsatz.verstaerkungen == 0
			and _staerke_im_raum(einsatz) == raum.staerke and einsatz._warteschlange.is_empty(),
			"Bei Aufmerksamkeit 0 kommt keine Verstärkung, auch nach mehreren Abständen im Kampf")
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 2.0)
	await _klick("rueckkehr")
	await warte(1.2)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.RITUAL and einsatz.halte_welle > 0 and einsatz.verstaerkungen == 0,
			"Bei Aufmerksamkeit 0 kommen im Ritual nur die regulären Wellen")


## Fehlerfall: Tod im zweiten Raum, ein Teil der Beute geht verloren, die Welt zählt einen Tod.
func _teste_tod_im_zweiten_raum() -> void:
	var welt: Welt = _neue_welt()
	# Der Held besitzt schon Energie, die Basis schon Erz.
	welt.held.energie = 10.0
	welt.erz = 3.0
	# Jeder Raum hat einen Erzfund, damit der Held beide Währungen trägt.
	var werte: KampfWerte = _werte()
	werte.hoelle_erz_chance = 1.0
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	# Ein anderer Weg als im Happy Path: durch den rechten Ausgang.
	var zweiter: Vector2i = _raum(einsatz).nachbarn[KampfProbe.Seite.RECHTS]
	await _gehe_durch(einsatz, KampfProbe.Seite.RECHTS)
	var getragen: float = einsatz.beute()
	einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
	await warte(0.2)
	pruefe(einsatz.platz == zweiter and einsatz.phase == HoellenEinsatz.Phase.ENDE and gemeldet.size() == 1
			and einsatz.ausgang.art == "tod" and einsatz.ausgang.energie == einsatz.energie and einsatz.ausgang.erz == einsatz.erz
			and einsatz.energie > 0.0 and einsatz.erz > 0.0 and is_equal_approx(getragen, einsatz.energie + einsatz.erz),
			"Der Tod im zweiten Raum beendet den Einsatz mit dem Ausgang „tod“ und der getragenen Beute aus Energie und Erz")
	var bleibt: float = 1.0 - welt.werte.tod_beute_verlust
	pruefe(is_equal_approx(einsatz.ausgang.energie_angekommen + einsatz.ausgang.erz_angekommen, getragen * bleibt) and bleibt < 1.0
			and is_equal_approx(welt.erz, 3.0 + einsatz.erz * bleibt)
			and is_equal_approx(welt.held.energie, 10.0 + einsatz.energie * bleibt),
			"Nur ein Teil der Beute geht verloren, die Energie des Helden und das Erz der Basis bleiben (von %.1f kommen %.1f an)" % [
			getragen, getragen * bleibt])
	pruefe(_hinweis(einsatz).contains("Am Thron kommen an: %s von %s Energie für den Helden und %s von %s Erz für die Basis." % [
			einsatz._zahl(einsatz.energie * bleibt), einsatz._zahl(einsatz.energie), einsatz._zahl(einsatz.erz * bleibt), einsatz._zahl(einsatz.erz)]),
			"Das Ergebnis nennt je Währung, wie viel ankommt")
	pruefe(welt.held.tode == 1 and welt.held.regeneration == 0 and welt.tag == 0 and welt.tag_offen,
			"Die Welt zählt einen Tod ohne Regeneration, der Tag bleibt offen")
	pruefe(einsatz._meldung.text == "Gefallen im Kampf" and not _hinweis(einsatz).contains("regeneriert"),
			"Der Tod steht im Bild, ohne Regeneration")
	await _klick("neustart")
	await warte(0.1)
	pruefe(current_scene == einsatz and einsatz.phase == HoellenEinsatz.Phase.ENDE and welt.statistik["energie"] == 1,
			"In einer Welt von außen startet R den Einsatz nicht neu")


## Fehlerfall der Funde: Mit drei Funden stirbt der Held. Einer geht sicher verloren,
## über den Rest entscheidet der Zufall der Welt, hier gegen den Helden. Einer kommt an,
## derselbe Seed ergibt denselben Verlust, Ausrüstung und Rucksack bleiben.
func _teste_tod_mit_drei_funden() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_gegenstand_chance = 1.0
	var welt: Welt = _neue_welt()
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 11
	var im_rucksack: Dictionary = Gegenstand.erzeuge(welt.werte, zufall, 1, 0)
	var angelegt: Dictionary = Gegenstand.erzeuge(welt.werte, zufall, 1, 0)
	welt.held.rucksack.append(im_rucksack.duplicate(true))
	welt.held.plaetze[angelegt["platz"]] = angelegt.duplicate(true)
	var vergleich: Welt = _neue_welt()
	vergleich.held.rucksack = welt.held.rucksack.duplicate(true)
	vergleich.held.plaetze = welt.held.plaetze.duplicate(true)
	var option: Option = _energie(welt)
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, option, werte)
	for raum in 3:
		await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 10.0)
		if raum < 2:
			await _gehe_durch(einsatz, HINTEN)
	var funde: Array[Dictionary] = einsatz.funde.duplicate(true)
	_setze_todeszufall(welt, true)
	_setze_todeszufall(vergleich, true)
	einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
	await warte(0.2)
	var rucksack: Array[Dictionary] = welt.held.rucksack
	pruefe(funde.size() == 3 and einsatz.ausgang != null and einsatz.ausgang.art == "tod" and welt.held.tode == 1
			and rucksack.size() == 2 and rucksack[0] == im_rucksack and rucksack[1] in funde and welt.statistik["gegenstaende"] == 1
			and welt.held.plaetze[angelegt["platz"]] == angelegt,
			"Nach einem Tod mit drei Funden kommt hier einer an, angelegte Ausrüstung und Rucksack bleiben")
	pruefe(_hinweis(einsatz).contains("Von 3 Funden kommt 1 am Thron an."), "Die Anzeige nennt, wie viele Funde ankommen")
	pruefe(vergleich.fuehre_aus(option, Welt.Ausgang.new("tod", einsatz.ausgang.energie, einsatz.ausgang.erz, funde)).is_empty()
			and vergleich.held.rucksack == rucksack and vergleich.rng.state == welt.rng.state,
			"Derselbe Seed ergibt denselben Verlust")


## Fehlerfall der Gefangenen: Der Held trägt eine Gruppe und stirbt im Raum der
## nächsten. Nur die getragene zählt, davon kommt der Teil nach tod_beute_verlust nicht an.
func _teste_tod_mit_befreiten() -> void:
	var werte: KampfWerte = _werte()
	werte.hoelle_gefangene_chance = 1.0
	var welt: Welt = _neue_welt()
	var vorrat: float = welt.gefangene
	var verschleppte_vorher: float = welt.verschleppte
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var gruppe: int = roundi((0.24 if _raum(einsatz).viele_gefangene else 0.08) * vorrat)
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	await _gehe_durch(einsatz, HINTEN)
	var zweiter: Raumkarte.Raum = _raum(einsatz)
	einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
	await warte(0.2)
	var angekommen: int = gruppe - ceili(gruppe * welt.werte.tod_beute_verlust)
	var verschleppt: float = welt.verschleppte - verschleppte_vorher
	pruefe(gruppe > 1 and einsatz.gefangene_zu_beginn == int(vorrat) and einsatz.befreite == gruppe
			and zweiter.gefangene == roundi((0.24 if zweiter.viele_gefangene else 0.08) * vorrat)
			and einsatz.ausgang != null and einsatz.ausgang.art == "tod" and einsatz.ausgang.befreite == gruppe
			and einsatz.ausgang.befreite_angekommen == angekommen and angekommen < gruppe
			and is_equal_approx(welt.gefangene, vorrat + verschleppt - angekommen),
			"Nach dem Tod mindert nur der angekommene Teil der getragenen Gruppe den Vorrat (%d von %d)" % [angekommen, gruppe])
	pruefe(_hinweis(einsatz).contains("Von %d Befreiten kehren %d heim." % [gruppe, angekommen]),
			"Das Ergebnis nennt, wie viele Befreite nach dem Tod heimkehren")


## Der Tod ist auch im Ritual der Notrückruf.
func _teste_tod_im_ritual() -> void:
	var welt: Welt = _neue_welt()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), _werte())
	await _klick("rueckkehr")
	var erst_raeumen: bool = einsatz.phase == HoellenEinsatz.Phase.KAMPF
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	# Wer im Ausgang steht, steht zu Beginn des Rituals vor dem Tor.
	_stelle(einsatz, HINTEN, -0.4)
	await _klick("rueckkehr")
	var im_ritual: bool = einsatz.phase == HoellenEinsatz.Phase.RITUAL
	pruefe(erst_raeumen and im_ritual and einsatz.held.position.z >= -_raum(einsatz).tiefe * 0.5,
			"Das Ritual beginnt erst im geräumten Raum, der Held steht dann im Raum")
	einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
	await warte(0.2)
	pruefe(im_ritual and einsatz.ausgang != null and einsatz.ausgang.art == "tod" and welt.held.tode == 1
			and einsatz._meldung.text == "Gefallen im Ritual", "Ein Tod im Ritual endet als Tod, nicht als Rückkehr")


## Das Ritual bringt seine Wellen aus den Werten, auch wenn die Welt die Dämonen
## an der Front ungleich mischt: Die Mischung des Heers gilt nur im
## Verteidigungseinsatz.
func _teste_wellen_im_ritual() -> void:
	for jede: int in [3, 0]:
		var welt: Welt = _neue_welt()
		var mischung: Dictionary[String, float] = welt.front.abschnitte[0].mischung
		var werte: KampfWerte = _werte()
		werte.ritual_hexer_jede_welle = jede
		werte.ritual_grunddauer = 10.0
		werte.erscheinen_abstand = 0.05
		var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
		await _klick("rueckkehr")
		pruefe(einsatz.halte_mischung.is_empty() and mischung[Front.leitrolle(mischung)] > 0.4,
				"Das Ritual übernimmt die ungleiche Mischung der Front nicht (%s)" % [mischung])
		var gesehen: Dictionary[int, Gegner.Art] = {}
		var merke: Callable = func() -> void:
			for einer: Gegner in einsatz.gegner.duplicate():
				gesehen[einer.get_instance_id()] = einer.art
				einer.nimm_treffer(1000.0, Vector3.FORWARD, 0.0, 0)
		var bisher := Vector3i.ZERO
		for welle: int in range(1, 4):
			var erschienen: bool = await warte_bis(func() -> bool:
				merke.call()
				return einsatz.halte_welle == welle and einsatz._warteschlange.is_empty(), 2.0)
			merke.call()
			var arten: Array = gesehen.values()
			var gesamt := Vector3i(arten.count(Gegner.Art.IMP), arten.count(Gegner.Art.BRECHER), arten.count(Gegner.Art.HEXER))
			var erwartet := Vector3i(werte.ritual_imps_je_welle, 1 if welle % werte.ritual_brecher_jede_welle == 0 else 0,
					1 if jede > 0 and welle % jede == 0 else 0)
			pruefe(erschienen and gesamt - bisher == erwartet,
					"Mit ritual_hexer_jede_welle = %d bringt Welle %d Imps, Brecher und Hexer %s wie in den Werten (gesehen %s)" % [
					jede, welle, erwartet, gesamt - bisher])
			bisher = gesamt


## Der Einsatz endet vor dem Tageswechsel: Was der Held heimbringt, ist da, bevor
## die Front rechnet. Endkampf und Weltende kommen erst mit „Tag beenden“ und nehmen nichts zurück.
func _teste_einsatz_vor_dem_tageswechsel() -> void:
	for grund: String in ["endkampf", "thron", "zeitlimit"]:
		var welt := Welt.new(SimWerte.fuer_spiel(), 4 if grund == "endkampf" else 3, "mittel", Welt.OHNE_BOT, 0)
		if grund == "zeitlimit":
			welt.werte.max_tage = 1
		else:
			var abschnitt: Front.Abschnitt = welt.front.abschnitte[0]
			abschnitt.linie = welt.werte.linien_je_abschnitt - 1
			abschnitt.zustand = 0.01
			welt.profil.endkampf = 1.0 if grund == "endkampf" else 0.0
		# Jeder Raum bringt einen Gegenstand und Gefangene, der erste Offizier und Legende.
		var werte: KampfWerte = _werte()
		werte.hoelle_gegenstand_chance = 1.0
		werte.hoelle_gefangene_chance = 1.0
		werte.hoelle_offizier_chance = 1.0
		werte.hoelle_legenden_chance = 1.0
		var energie_vorher: float = welt.held.energie
		var gefangene_vorher: float = welt.gefangene
		var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
		var gemeldet: Array[Welt.Ausgang] = []
		einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
		await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
		einsatz.held.position = Vector3.ZERO
		await _klick("rueckkehr")
		await _raeume(einsatz, HoellenEinsatz.Phase.RITUAL, einsatz.halte_dauer + 3.0)
		pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.is_empty() and gemeldet.size() == 1
				and welt.tag == 0 and welt.tag_offen and welt.ende.is_empty() and welt.statistik["endkaempfe"] == 0
				and einsatz._meldung.text == "Zurück am Thron" and einsatz.energie > 0.0
				and is_equal_approx(welt.held.energie, energie_vorher + einsatz.energie) and welt.held.rucksack.size() == 1
				and einsatz.befreite > 0 and is_equal_approx(welt.gefangene, gefangene_vorher - einsatz.befreite)
				and welt.front.offiziere.size() == 1 and welt.front.legende.ort == SimWerte.BASIS,
				"Vor dem Tageswechsel (%s) kommt alles an, die Front hat noch nicht gerechnet" % grund)
		var energie_danach: float = welt.held.energie
		pruefe(welt.beende_tag().is_empty() and welt.tag == 1 and not welt.tag_offen
				and welt.ende == ("" if grund == "endkampf" else grund)
				and welt.statistik["endkaempfe"] == (0 if grund == "zeitlimit" else 1)
				and welt.statistik["energie"] == 1 and welt.held.energie == energie_danach and welt.held.rucksack.size() == 1,
				"Erst „Tag beenden“ bringt den Ausgang der Front (%s), die Beute bleibt" % grund)


func _teste_stockwerke() -> void:
	var welt: Welt = _neue_welt()
	var werte: KampfWerte = _werte()
	var h: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	pruefe(h.phase == HoellenEinsatz.Phase.FREI and _tore_offen(h, true) and h.geraeumt == 0
			and h.gegner.is_empty() and h.beute() == 0.0 and h.funde.is_empty(), "Freier Eingang ohne Ertrag")
	var passt: bool = true
	var rahmen: Rect2 = h.hud.karte.get_global_rect()
	for y in REIHEN:
		for x in SPALTEN:
			h.platz = Vector2i(x, y)
			h._aktualisiere_karte()
			var markiert: int = 0
			for i in h._karten_felder.size():
				var stil := h._karten_felder[i].get_theme_stylebox("normal") as StyleBoxFlat
				if stil.border_width_top > 0:
					markiert += 1
					passt = passt and h.karten_raum(i).platz == h.platz
			passt = passt and markiert == 1 and h.hud.karte.get_global_rect() == rahmen \
					and h.karten_raum(0).platz == Vector2i(clampi(x - 1, 0, 9), clampi(y + 1, 2, 7))
	pruefe(passt and rahmen.end.x == 1580 and rahmen.position.y == 16 and rahmen.end.y < 330,
			"Alle 96 Positionen halten den Ausschnitt oben rechts und markieren genau einen Raum")
	var alt: String = _abdruck(h.karte.raum(Vector2i(1, 4)))
	welt.beende_tag()
	h = await _neuer_einsatz(welt, _energie(welt), _werte())
	pruefe(alt == _abdruck(h.karte.raum(Vector2i(1, 4))), "Ein anderer Tag liefert dieselben Räume")
	welt = _neue_welt()
	welt.werte.hoelle_spalten = 1
	welt.werte.hoelle_reihen = 2
	welt.hoelle.stockwerk = 7
	welt.hoelle.tiefstes_stockwerk = 7
	welt.hoelle.waechter_bis = 6
	werte = _werte()
	werte.hoelle_aufmerksamkeit_alle = 0.1
	werte.hoelle_verstaerkung_abstand = 0.1
	h = await _neuer_einsatz(welt, _energie(welt), werte)
	pruefe(h._tiefenlicht == Tiefenlicht.der_tiefe(1), "Licht in Stockwerk 7")
	for nummer: int in [7, 8]:
		pruefe(_schild(h, HINTEN).begins_with(welt.held.gefahr(nummer + 1) + "\n"), "Wächter zeigt Gefahr des nächsten Stockwerks")
		await _gehe_durch(h, HINTEN)
		pruefe(_schild(h, HINTEN) == "Abstieg %d · sehr hoch\nAugenhöhe 1,0" % (nummer + 1), "Abstieg zeigt Ziel, Gefahr und Augenhöhe")
		await warte(0.2)
		pruefe(h.gegner.size() == 1 and h.gegner[0].art == Gegner.Art.GLUTWAECHTER and h.verstaerkungen == 0
				and is_equal_approx(h.gegner[0].leben, werte.glutwaechter_leben * welt.werte.massstab(nummer + 1))
				and h.tore.has(HINTEN) and _tore_offen(h, false) and h.aufmerksamkeit() > 0, "Nur der Wächter sperrt den Abstieg")
		for einer: Gegner in h.gegner.duplicate():
			einer.nimm_treffer(einer.leben, Vector3.FORWARD, 0.0, 0)
		await warte(0.1)
		pruefe(_tore_offen(h, true) and h.funde.size() == nummer - 6 and h.erz == 0.0
				and h.geraeumt == nummer - 6 and is_equal_approx(_raum(h).energie, 6 * werte.hoelle_energie_je_staerke * welt.werte.massstab(nummer + 1)),
				"Sieg bringt genau einen Gegenstand und die Energie des Wächters")
		var dauer: float = h.ritual_dauer_jetzt()
		await _gehe_durch(h, HINTEN)
		pruefe(h.ritual_dauer_jetzt() == dauer and dauer == 1.0 + (nummer - 6) * (1.0 + 0.5 * 0.75),
				"Abstieg ohne neue Beute erhält die Dauer samt bisherigen Wächterfunden")
		pruefe(welt.hoelle.stockwerk == nummer + 1 and welt.hoelle.waechter_bis == nummer and h.platz == h.karte.start
				and h.phase == HoellenEinsatz.Phase.FREI and h.aufmerksamkeit() == 0 and h.option.tiefe == 1
				and h._umgebung.environment == Tiefenlicht.der_tiefe(2).umgebung and not welt.tag_offen, "Abstieg ins freie Stockwerk %d mit neuer Umgebung und ohne Aufmerksamkeit" % (nummer + 1))
	h._schliesse_ab("tod")
	pruefe(welt.tag_offen and welt.statistik["tiefe_2"] == 1 and welt.hoelle.stockwerk == 9, "Zwei Abstiege zählen als ein Einsatz")
	for nummer: int in [8, 15, 21]:
		welt = _neue_welt()
		welt.hoelle.stockwerk = nummer
		welt.hoelle.tiefstes_stockwerk = nummer
		welt.hoelle.waechter_bis = nummer - 1
		h = await _neuer_einsatz(welt, _energie(welt), _werte())
		var tiefe: int = 2 if nummer == 8 else 3
		pruefe(h._tiefenlicht == Tiefenlicht.der_tiefe(tiefe) and h.karte.gibt_es(h.karte.abstieg) == (nummer < 21),
				"Licht und Abstieg in Stockwerk %d" % nummer)
		h._schliesse_ab("erfolg")
		pruefe(h.fehler.is_empty() and welt.tag_offen and welt.statistik["tiefe_%d" % tiefe] == 1, "Einsatz in Stockwerk %d verbucht" % nummer)


func _teste_spaeteren_abstieg() -> void:
	var welt: Welt = _neue_welt()
	welt.werte.hoelle_spalten = 1
	welt.werte.hoelle_reihen = 2
	var h: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), _werte())
	await _gehe_durch(h, HINTEN)
	await _raeume(h, HoellenEinsatz.Phase.KAMPF, 2.0)
	h.held.position = Vector3.ZERO
	await _klick("rueckkehr")
	await _raeume(h, HoellenEinsatz.Phase.RITUAL, 6.0)
	var pfad: String = "user://test_hoellen_einsatz_%d_abstieg.spielstand" % OS.get_process_id()
	var gesichert: String = Spielstand.speichere(welt, pfad)
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, welt.werte)
	DirAccess.remove_absolute(pfad)
	pruefe(gesichert.is_empty() and geladen.welt != null and geladen.welt.hoelle.stockwerk == 1
			and geladen.welt.hoelle.waechter_bis == 1 and geladen.welt.held.rucksack.size() == 1,
			"Nach Sieg und Rückkehr bleiben Wächter und Gegenstand im Spielstand")
	if geladen.welt == null:
		return
	welt = geladen.welt
	welt.beende_tag()
	h = await _neuer_einsatz(welt, _energie(welt), _werte())
	await _gehe_durch(h, HINTEN)
	pruefe(h.phase == HoellenEinsatz.Phase.FREI and h.gegner.is_empty() and h.funde.is_empty()
			and h.beute() == 0.0 and h.geraeumt == 0 and _tore_offen(h, true), "Der leere Wächterraum gibt nichts erneut")
	await _gehe_durch(h, HINTEN)
	pruefe(welt.hoelle.stockwerk == 2 and welt.held.rucksack.size() == 1, "Am Folgetag geht es ohne Kampf hinab")


func _teste_heilung_auf_augenhoehe() -> void:
	for nummer: int in [1, 3]:
		for rang: int in [0, 2]:
			var welt: Welt = _neue_welt()
			welt.hoelle.stockwerk = nummer
			welt.hoelle.tiefstes_stockwerk = nummer
			welt.hoelle.waechter_bis = nummer - 1
			if nummer == 3:
				welt.held.kraft = 14
				welt.held.attribute = {"staerke": 10, "zaehigkeit": 9, "macht": 9}
				for platz: String in welt.held.plaetze:
					welt.held.plaetze[platz] = Gegenstand.gewoehnlich(platz, nummer)
			welt.held.talente["bollwerk"] = rang
			var h: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), _werte())
			var maximum: float = h.werte.held_leben
			h.held.leben = maximum * 0.5
			var frei: bool = await _raeume(h, HoellenEinsatz.Phase.KAMPF, 8.0)
			pruefe(frei and absf(welt.held.augenhoehe() - nummer) < 0.2
					and is_equal_approx(h.held.leben / maximum, 0.75 if rang == 2 else 0.65),
					"Heilung auf Augenhöhe in Stockwerk %d mit Bollwerk %d" % [nummer, rang])


func _teste_massstab() -> void:
	var welt: Welt = _neue_welt()
	var werte: KampfWerte = _werte()
	werte.hoelle_erz_chance = 1.0
	werte.hoelle_gefangene_chance = 1.0
	werte.hoelle_gefangene_gross_chance = 0.0
	werte.hoelle_energie_je_staerke = 1.0 / 6.0
	werte.hoelle_faktor_min = 1.0
	werte.hoelle_faktor_max = 1.0
	var h: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var basis: Raumkarte.Raum = _raum(h)
	await _raeume(h, HoellenEinsatz.Phase.KAMPF, 2.0)
	var dauer: float = h.ritual_dauer_jetzt()
	welt.hoelle.stockwerk = 3
	welt.hoelle.tiefstes_stockwerk = 3
	welt.hoelle.waechter_bis = 2
	h = await _im_kampfraum(welt, _energie(welt), werte)
	var raum: Raumkarte.Raum = _raum(h)
	pruefe(raum.staerke == basis.staerke and raum.energie == basis.energie * 2.25 and raum.erz == basis.erz * 1.2
			and raum.gefangene == roundi(basis.gefangene * 1.2), "Stärke, Energie, Erz und Gefangene in Stockwerk 3")
	await _raeume(h, HoellenEinsatz.Phase.KAMPF, 2.0)
	pruefe(h.energie == 2.25 and is_equal_approx(h.erz, 3.6) and is_equal_approx(h.ritual_dauer_jetzt(), dauer)
			and dauer == 4.0, "2,25 Energie und 3,6 Erz zählen im Ritual wie 1 Energie und 3 Erz mit derselben Gruppe")
	for art: Gegner.Art in [Gegner.Art.IMP, Gegner.Art.BRECHER, Gegner.Art.GLUTWAECHTER, Gegner.Art.HEXER]:
		var einer: Gegner = h.gegner_erzeugen(art, Vector3.ZERO, true)
		var grund := Gegner.new(art, werte, h, 1.0)
		pruefe(einer.leben == grund.leben * 2.25 and einer._hieb_schaden == grund._hieb_schaden * 2.25
				and einer._schaden == grund._schaden * 2.25 and einer._zauber_schaden == grund._zauber_schaden * 2.25,
				"Stockwerk 3 skaliert Gegnerart %d einschließlich Zauber" % art)
		grund.free()
		einer.nimm_treffer(einer.leben, Vector3.FORWARD, 0.0, 0)
	h.held.position = Vector3(0, 0, 4)
	var vorher: float = h.held.leben
	h.gegner_erzeugen(Gegner.Art.HEXER, Vector3(0, 0, -4), true)
	var getroffen: bool = await warte_bis(func() -> bool: return h.held.leben < vorher, werte.hexer_wirkzeit + 1.0)
	pruefe(getroffen and is_equal_approx(vorher - h.held.leben, werte.hexer_zauber_schaden * 2.25),
			"Der Treffer des Hexerzaubers zieht den skalierten Schaden ab")


## Ein fehlendes Bauteil und eine fehlende Figur: je eine Meldung mit Pfad, der
## Raum besteht aus Grundformen, und der Einsatz läuft durch beide Räume.
func _teste_fehlende_teile() -> void:
	var welt: Welt = _neue_welt()
	var werte: KampfWerte = _werte()
	var wand: String = "res://assets/bausaetze/gibt_es_nicht.gltf"
	var imp: String = "res://assets/figuren/gibt_es_nicht.fbx"
	werte.raum_teile["wand"] = wand
	werte.imp_figur = imp
	_meldungen.leere()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var grundformen: bool = _waende_aus_grundformen(einsatz)
	await warte_bis(func() -> bool: return not einsatz.gegner.is_empty(), 3.0)
	var ohne_figur: bool = not einsatz.gegner.is_empty()
	for einer in einsatz.gegner:
		ohne_figur = ohne_figur and (einer.art != Gegner.Art.IMP or einer.figur == null)
	await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	var zweiter: Vector2i = _raum(einsatz).nachbarn[HINTEN]
	await _gehe_durch(einsatz, HINTEN)
	grundformen = grundformen and _waende_aus_grundformen(einsatz)
	var geraeumt: bool = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	pruefe(grundformen and ohne_figur, "Mit fehlendem Bauteil und fehlender Figur bestehen Wände und Imps aus Grundformen")
	pruefe(einsatz.platz == zweiter and geraeumt and einsatz.phase == HoellenEinsatz.Phase.FREI and einsatz.geraeumt == 2,
			"Der Einsatz läuft mit Grundformen durch beide Räume")
	pruefe(_meldungen.mit("Raumteil 'wand' nicht ladbar: " + wand) == 1,
			"Das fehlende Bauteil erzeugt eine Meldung mit Pfad, auch über zwei Räume nur eine")
	pruefe(_meldungen.mit("Figur des Imps nicht ladbar: " + imp) == 1, "Die fehlende Figur erzeugt eine Meldung mit Pfad")


func _waende_aus_grundformen(einsatz: HoellenEinsatz) -> bool:
	var waende: Array[StaticBody3D] = _quader(einsatz).slice(0, _wandquader(einsatz))
	for wand in waende:
		if wand.find_children("*", "MeshInstance3D", true, false).size() != 1 \
				or not (wand.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh is BoxMesh:
			return false
	return waende.size() == _wandquader(einsatz)


## Ein Einsatz, den die Welt heute nicht anbietet, beginnt nicht und ändert die Welt nicht.
func _teste_ungueltiger_auftrag() -> void:
	var welt: Welt = _neue_welt()
	var option: Option = _energie(welt)
	welt.held.regeneration = 2
	_meldungen.leere()
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, option, _werte())
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	await warte(1.0)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("heute nicht an") and einsatz.gegner.is_empty()
			and _hinweis(einsatz) == einsatz.fehler and _meldungen.mit(einsatz.fehler) == 1,
			"Während der Regeneration beginnt der Einsatz nicht und meldet den Grund")
	pruefe(gemeldet.is_empty() and einsatz.ausgang == null and welt.tag == 0 and welt.statistik["energie"] == 0,
			"Die Welt bleibt dabei unverändert")
	welt = _neue_welt()
	welt.front.oeffne_durchbruch(welt.front.abschnitte[1])
	einsatz = await _neuer_einsatz(welt, Option.new("verteidigen", 1), _werte())
	pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("Energie und Erz gewinnen"),
			"Eine andere Einsatzart spielt die Höllentiefe nicht")
	welt = Welt.new(SimWerte.fuer_spiel(), 3, "mittel", "gemischt", 0)
	option = _energie(welt)
	var statistik: Dictionary[String, int] = welt.statistik.duplicate()
	var energie: float = welt.held.energie
	einsatz = await _neuer_einsatz(welt, option, _werte())
	pruefe(option != null and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("Bot")
			and einsatz.gegner.is_empty() and einsatz.ausgang == null and _hinweis(einsatz) == einsatz.fehler
			and welt.tag == 0 and welt.statistik == statistik and welt.held.energie == energie,
			"Auch eine gültige Energie-Option startet in einer Welt mit Bot keinen Einsatz")
	welt = _neue_welt()
	var werte: KampfWerte = _werte()
	welt.werte.hoelle_spalten = 0
	einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("hoelle_spalten") and einsatz.fehler.contains("0"),
			"Eine Karte ohne Spalten verhindert den Einsatz mit Meldung")
	welt = _neue_welt()
	for feld: String in ["hoelle_grundstaerke", "hoelle_faktor_min", "hoelle_faktor_wichtig", "hoelle_faktor_max"]:
		werte = _werte()
		werte.set(feld, -1.0)
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains(feld) and einsatz.fehler.contains("-1")
				and welt.tag == 0, "Ungültiger Faktor verhindert den Einsatz: " + feld)
	for staerke: int in [0, -2]:
		werte = _werte()
		werte.hoelle_hexer_staerke = staerke
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty()
				and einsatz.fehler.contains("hoelle_hexer_staerke") and einsatz.fehler.contains(str(staerke))
				and _hinweis(einsatz) == einsatz.fehler and welt.tag == 0,
				"Mit Hexerstärke %d endet der Einsatz vor dem Kampf und nennt den ungültigen Wert" % staerke)
	var ungueltige_chance: bool = true
	for chance: float in [-0.1, 1.5, NAN]:
		werte = _werte()
		werte.hoelle_gegenstand_chance = chance
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		ungueltige_chance = ungueltige_chance and einsatz.phase == HoellenEinsatz.Phase.ENDE \
				and einsatz.fehler.contains("hoelle_gegenstand_chance") and _hinweis(einsatz) == einsatz.fehler
	var ungueltige_erz_chance: bool = true
	for chance: float in [-0.1, 1.5, NAN]:
		werte = _werte()
		werte.hoelle_erz_chance = chance
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		ungueltige_erz_chance = ungueltige_erz_chance and einsatz.phase == HoellenEinsatz.Phase.ENDE \
				and einsatz.fehler.contains("hoelle_erz_chance") and einsatz.fehler.contains(str(chance)) \
				and _hinweis(einsatz) == einsatz.fehler
	pruefe(ungueltige_erz_chance and welt.tag == 0 and welt.statistik["energie"] == 0,
			"Mit einer Chance auf Erz außerhalb von 0 bis 1 beginnt der Einsatz nicht und nennt den Wert")

	for feld: String in ["hoelle_energie_je_staerke", "hoelle_erz_je_staerke"]:
		for menge: float in [0.0, -0.1, NAN, INF]:
			werte = _werte()
			werte.set(feld, menge)
			einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
			pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty()
					and einsatz.fehler.contains(feld) and einsatz.fehler.contains(str(menge))
					and _hinweis(einsatz) == einsatz.fehler,
					"Der Fehlstart meldet %s mit dem ungültigen Wert %s" % [feld, menge])
	werte = _werte()
	werte.hoelle_erz_chance = 0.0
	werte.hoelle_erz_je_staerke = 0.0
	einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.FREI and einsatz.fehler.is_empty(),
			"Bei ausgeschalteten Erzfunden beginnt der Einsatz auch mit Erzmenge 0")

	var ungueltige_zeiten: bool = true
	for name: String in ["hoelle_aufmerksamkeit_alle", "hoelle_verstaerkung_abstand"]:
		for sekunden: float in [0.0, -1.0, NAN]:
			werte = _werte()
			werte.set(name, sekunden)
			einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
			ungueltige_zeiten = ungueltige_zeiten and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty() \
					and einsatz.fehler.contains(name) and einsatz.fehler.contains(str(sekunden)) and _hinweis(einsatz) == einsatz.fehler \
					and not einsatz._info.text.contains("Aufmerksamkeit")
	pruefe(ungueltige_zeiten and welt.tag == 0 and welt.statistik["energie"] == 0,
			"Mit einer Zeitspanne der Aufmerksamkeit oder einem Abstand der Verstärkung von 0 oder weniger beginnt der Einsatz nicht und nennt den Wert")
	var ungueltige_gefangene: bool = true
	for name: String in ["ritual_verstaerkung_faktor", "hoelle_gefangene_gross_chance", "hoelle_gefangene_anteil_gross"]:
		for wert: float in [-0.5, NAN, INF]:
			werte = _werte()
			werte.hoelle_gefangene_chance = 1.0
			werte.set(name, wert)
			einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
			pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains(name)
					and einsatz.fehler.contains(str(wert)) and _hinweis(einsatz) == einsatz.fehler,
					"Kein Start mit %s = %s, der Hinweis nennt den Wert" % [name, wert])
	for chance: float in [-0.1, 1.5, NAN]:
		werte = _werte()
		werte.hoelle_gefangene_chance = chance
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		ungueltige_gefangene = ungueltige_gefangene and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty() \
				and einsatz.fehler.contains("hoelle_gefangene_chance") and einsatz.fehler.contains(str(chance)) \
				and _hinweis(einsatz) == einsatz.fehler
	for anteil: float in [0.0, -0.1, 1.5, NAN]:
		werte = _werte()
		werte.hoelle_gefangene_chance = 0.25
		werte.hoelle_gefangene_anteil = anteil
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		ungueltige_gefangene = ungueltige_gefangene and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty() \
				and einsatz.fehler.contains("hoelle_gefangene_anteil") and einsatz.fehler.contains(str(anteil)) \
				and _hinweis(einsatz) == einsatz.fehler
	pruefe(ungueltige_gefangene and welt.tag == 0 and welt.statistik["energie"] == 0 and welt.gefangene == welt.werte.gefangene_start,
			"Mit einer Chance auf Gefangene außerhalb von 0 bis 1 oder einem Anteil außerhalb von über 0 bis 1 beginnt der Einsatz nicht und nennt den Wert")
	var ungueltige_offiziere: bool = true
	for chance: float in [-0.1, 1.5, NAN]:
		werte = _werte()
		werte.hoelle_offizier_chance = chance
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		ungueltige_offiziere = ungueltige_offiziere and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty() \
				and einsatz.fehler.contains("hoelle_offizier_chance") and einsatz.fehler.contains(str(chance)) \
				and _hinweis(einsatz) == einsatz.fehler
	pruefe(ungueltige_offiziere and welt.tag == 0 and welt.statistik["energie"] == 0 and welt.front.offiziere.is_empty(),
			"Mit einer Chance auf Offiziere außerhalb von 0 bis 1 beginnt der Einsatz nicht und nennt den Wert")
	var ungueltige_legenden: bool = true
	for chance: float in [-0.1, 1.5, NAN]:
		werte = _werte()
		werte.hoelle_legenden_chance = chance
		einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		ungueltige_legenden = ungueltige_legenden and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty() \
				and einsatz.fehler.contains("hoelle_legenden_chance") and einsatz.fehler.contains(str(chance)) \
				and _hinweis(einsatz) == einsatz.fehler
	pruefe(ungueltige_legenden and welt.tag == 0 and welt.statistik["energie"] == 0 and welt.front.legendenfunde == 0,
			"Mit einer Chance auf Legenden außerhalb von 0 bis 1 beginnt der Einsatz nicht und nennt den Wert")
	werte = _werte()
	werte.hoelle_gefangene_anteil = 0.0
	einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.FREI and einsatz.fehler.is_empty(),
			"Ohne Gefangene als Fund beginnt der Einsatz auch mit Anteil 0")
	welt.werte.stockwerke = 22
	einsatz = await _neuer_einsatz(welt, _energie(welt), _werte())
	pruefe(ungueltige_chance and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("22")
			and welt.tag == 0 and welt.statistik["energie"] == 0,
			"Ungültige Fundchance oder mehr Stockwerke als Güten verhindern den Einsatz mit Meldung")


## Als eigene Szene gestartet legt der Einsatz eine Welt an, und R startet einen neuen.
func _teste_eigene_welt() -> void:
	var einsatz: HoellenEinsatz = await _neuer_einsatz(null, null, _werte())
	var welt: Welt = einsatz.welt
	pruefe(welt != null and welt.spieler == null and einsatz.option.art == "energie" and einsatz.fehler.is_empty()
			and einsatz.phase == HoellenEinsatz.Phase.FREI, "Ohne übergebene Welt beginnt der Einsatz in einer neuen Welt ohne Bot")
	einsatz.held.nimm_schaden(1000.0, einsatz.held.position + Vector3.RIGHT, 0.0)
	await warte(0.2)
	pruefe(welt.held.tode == 1 and _hinweis(einsatz).contains("R: neuer Einsatz"), "Auch die eigene Welt erhält den Ausgang")
	await _klick("neustart")
	await warte(0.1)
	var neuer := current_scene as HoellenEinsatz
	pruefe(neuer != null and neuer != einsatz and neuer.welt != welt and neuer.phase == HoellenEinsatz.Phase.FREI,
			"R startet einen neuen Einsatz in einer neuen Welt")


## Die Kampfwerte, die HeldWerte aus dem Stand des Helden bildet.
func _heldenwerte(werte: KampfWerte) -> Array:
	return [werte.held_leben, werte.schlag_schaden.duplicate(), werte.schwer_schaden_min, werte.schwer_schaden_max,
			werte.glut_max, werte.stoss_schaden]


## Jedes Attribut, das die Welt kennt, hat eine Wirkung im Kampf.
func _teste_attribute_der_welt() -> void:
	var held: SimHeld = _neue_welt().held
	var grund: Array = _heldenwerte(KampfWerte.new())
	var ohne_wirkung: PackedStringArray = []
	for name_attribut: String in held.attribute:
		var werte := KampfWerte.new()
		var stand: Dictionary[String, int] = {name_attribut: 1}
		var ohne_talente: Dictionary[String, int] = {}
		if not HeldWerte.wende_an(werte, stand, ohne_talente).is_empty() or _heldenwerte(werte) == grund:
			ohne_wirkung.append(name_attribut)
	pruefe(not held.attribute.is_empty() and ohne_wirkung.is_empty(),
			"Jedes Attribut der Welt ändert einen Kampfwert (ohne Wirkung: %s)" % [ohne_wirkung])
	var fehlt: PackedStringArray = []
	for name_attribut: String in HeldWerte.ATTRIBUTE:
		if not held.attribute.has(name_attribut):
			fehlt.append(name_attribut)
	pruefe(fehlt.is_empty(), "Jedes Attribut mit Wirkung im Kampf gibt es in der Welt (fehlt: %s)" % [fehlt])


## Happy Path: Ein Held mit 1, 2 und 3 Punkten in Stärke, Zähigkeit und Macht
## beginnt mit mehr Leben und Glut und trifft stärker. Der Probestand zählt in
## einer Welt nicht.
func _teste_attribute_im_einsatz() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 3
	welt.held.attribute = {"staerke": 1, "zaehigkeit": 2, "macht": 3}
	var werte: KampfWerte = _werte()
	werte.erste_welle_nach = 5.0
	werte.glut_je_sekunde = 0.0
	werte.probe_attribute = {"staerke": 9, "zaehigkeit": 9, "macht": 9}
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var held: Held = einsatz.held
	var leben: float = grund.held_leben * (pow(1.045, 3) * 1.08 + 1.0 / 3.0)
	var glut: float = grund.glut_max + 5.0 * grund.macht_glut_je_punkt
	var schlaege: float = pow(1.045, 3) * 1.06 + 1.0 / 3.0
	pruefe(einsatz.fehler.is_empty() and einsatz.phase == HoellenEinsatz.Phase.KAMPF and is_equal_approx(held.leben, leben)
			and leben > grund.held_leben and is_equal_approx(held.glut, glut) and glut > grund.glut_max,
			"Im Einsatz beginnt der Held mit dem Leben und der Glut seiner Attribute (%.0f und %.0f), der Probestand zählt nicht" % [
			held.leben, held.glut])
	pruefe(is_equal_approx(werte.schwer_schaden_min, grund.schwer_schaden_min * schlaege)
			and is_equal_approx(werte.schwer_schaden_max, grund.schwer_schaden_max * schlaege)
			and is_equal_approx(werte.schlag_schaden[2], grund.schlag_schaden[2] * schlaege) and schlaege > 1.0,
			"Schwerer Schlag und Abschluss der Schlagfolge haben den Schaden der Stärke (%.1f bis %.1f, %.1f)" % [
			werte.schwer_schaden_min, werte.schwer_schaden_max, werte.schlag_schaden[2]])
	var brecher: Gegner = einsatz.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.0, true)
	await _klick("stoss")
	var stoss: float = brecher.max_leben - brecher.leben
	pruefe(is_equal_approx(stoss, grund.stoss_schaden * (pow(1.045, 3) * 1.10 + 1.0 / 3.0)) and stoss > grund.stoss_schaden
			and is_equal_approx(held.glut, glut - werte.stoss_glut), "Der Stoß trifft mit dem Schaden der Macht (%.1f)" % stoss)
	await warte_bis(func() -> bool: return held.zustand == Held.Zustand.FREI, 1.0)
	brecher = einsatz.gegner_erzeugen(Gegner.Art.BRECHER, held.position + held.blick * 2.0, true)
	await _klick("angriff_leicht")
	await warte_bis(func() -> bool: return brecher.leben < brecher.max_leben, 0.4)
	var schlag: float = brecher.max_leben - brecher.leben
	pruefe(is_equal_approx(schlag, grund.schlag_schaden[0] * schlaege) and schlag > grund.schlag_schaden[0],
			"Der erste Schlag der Folge trifft mit dem Schaden der Stärke (%.1f)" % schlag)

	# Regression: ohne verteilte Punkte wie vor den Attributen, Werte des Tests bleiben.
	welt = _neue_welt()
	werte = _werte()
	welt.werte.ausruestung_aktiv = false
	werte.held_leben = 70.0
	werte.probe_attribute = {"staerke": 9, "zaehigkeit": 9, "macht": 9}
	var erwartet: Array = _heldenwerte(werte)
	einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	pruefe(einsatz.fehler.is_empty() and _heldenwerte(einsatz.werte) == erwartet and erwartet.slice(1) == _heldenwerte(grund).slice(1)
			and einsatz.held.leben == 70.0 and einsatz.held.glut == grund.glut_max,
			"Ohne verteilte Punkte bleiben alle Kampfwerte, auch die des Tests, der Probestand zählt nicht")


## Fehlerfall: Kennt HeldWerte ein Attribut der Welt nicht, beginnt der Einsatz
## nicht und nennt es.
func _teste_attribut_ohne_wirkung() -> void:
	var welt: Welt = _neue_welt()
	var option: Option = _energie(welt)
	welt.held.attribute["glueck"] = 1
	_meldungen.leere()
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, option, _werte())
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	await warte(1.0)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("glueck") and einsatz.gegner.is_empty()
			and einsatz._meldung.text == "Der Einsatz beginnt nicht" and _hinweis(einsatz) == einsatz.fehler
			and _meldungen.mit(einsatz.fehler) == 1,
			"Mit einem Attribut ohne Wirkung beginnt der Einsatz nicht, die Meldung im Bild nennt das Attribut")
	pruefe(gemeldet.is_empty() and einsatz.ausgang == null and welt.tag == 0 and welt.statistik["energie"] == 0
			and _heldenwerte(einsatz.werte) == _heldenwerte(KampfWerte.new()), "Welt und Kampfwerte bleiben dabei unverändert")
	welt.held.regeneration = 2
	einsatz = await _neuer_einsatz(welt, option, _werte())
	pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("heute nicht an") and not einsatz.fehler.contains("glueck"),
			"Ein früherer Fehler des Auftrags bleibt stehen")


## Ohne übergebene Welt gilt der Probestand aus den Werten.
func _teste_probestand() -> void:
	var grund := KampfWerte.new()
	var einsatz: HoellenEinsatz = await _neuer_einsatz(null, null, _werte())
	pruefe(grund.probe_attribute.is_empty() and einsatz.fehler.is_empty() and _heldenwerte(einsatz.werte) == _heldenwerte(grund)
			and einsatz.held.leben == grund.held_leben and einsatz.held.glut == grund.glut_max,
			"Ein Einsatz ohne übergebene Welt spielt mit leerem Probestand mit den Grundwerten")
	var werte: KampfWerte = _werte()
	werte.probe_attribute = {"zaehigkeit": 2}
	einsatz = await _neuer_einsatz(null, null, werte)
	pruefe(einsatz.fehler.is_empty() and einsatz.phase == HoellenEinsatz.Phase.FREI
			and is_equal_approx(einsatz.held.leben, grund.held_leben * 1.04)
			and einsatz.held.leben > grund.held_leben and einsatz.welt.held.attribute["zaehigkeit"] == 0,
			"Ohne übergebene Welt gilt der Probestand (Leben %.0f)" % einsatz.held.leben)
	werte = _werte()
	werte.probe_attribute = {"glueck": 1}
	einsatz = await _neuer_einsatz(null, null, werte)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("glueck") and _hinweis(einsatz) == einsatz.fehler,
			"Ein Probestand mit einem Attribut ohne Wirkung lässt den Einsatz nicht beginnen")


## Happy Path: Ein Held mit zwei Talentpunkten wählt zweimal im selben Zweig. Die
## ersten zwei Talente wirken im Einsatz, gleich nach der Wahl und nach Sichern
## und Laden. Der Probestand zählt in einer Welt nicht.
func _teste_talente_im_einsatz() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 2
	welt.abgerechnete_augenhoehe = welt.held.augenhoehe()
	pruefe(welt.waehle_talent("bollwerk").is_empty() and welt.waehle_talent("bollwerk").is_empty()
			and welt.held.talente == {"klinge": 0, "bollwerk": 2, "hoellenmacht": 0} and welt.held.freie_talentpunkte() == 0,
			"Zwei Talentpunkte kaufen die ersten zwei Talente des Bollwerks")
	var pfad: String = "user://test_hoellen_einsatz_%d_talente.spielstand" % OS.get_process_id()
	var gesichert: String = Spielstand.speichere(welt, pfad)
	var geladen: Spielstand.Geladen = Spielstand.lade(pfad, SimWerte.fuer_spiel())
	DirAccess.remove_absolute(pfad)
	pruefe(gesichert.is_empty() and geladen.fehler.is_empty() and geladen.welt != null and geladen.welt.held.talente == welt.held.talente,
			"Die gewählten Talente stehen nach Sichern und Laden in der Welt (%s%s)" % [gesichert, geladen.fehler])
	var welten: Dictionary[String, Welt] = {"nach der Wahl": welt, "nach Sichern und Laden": geladen.welt}
	for wann: String in welten:
		if welten[wann] == null:
			continue
		var werte: KampfWerte = _werte()
		werte.probe_talente = {"klinge": 4, "hoellenmacht": 4}
		var einsatz: HoellenEinsatz = await _im_kampfraum(welten[wann], _energie(welten[wann]), werte)
		var held: Held = einsatz.held
		var faktor: float = pow(1.045, 2) * 1.04 + 1.0 / 3.0
		var leben: float = grund.held_leben * faktor * 1.25
		var heilung: float = grund.hoelle_heilung_nach_raum + grund.bollwerk_heilung
		pruefe(einsatz.fehler.is_empty() and einsatz.phase == HoellenEinsatz.Phase.KAMPF and is_equal_approx(held.leben, leben)
				and leben > grund.held_leben and is_equal_approx(werte.hoelle_heilung_nach_raum, heilung),
				"Im Einsatz %s gelten die ersten zwei Talente des Bollwerks (Leben %.0f, Heilungsanteil %.2f)" % [
				wann, held.leben, werte.hoelle_heilung_nach_raum])
		pruefe(werte.ausweichen_unverwundbar == grund.ausweichen_unverwundbar and werte.held_hieb_schaden_faktor == 1.0
				and werte.schlag_nachlauf == grund.schlag_nachlauf and werte.schwer_ladezeit == grund.schwer_ladezeit
				and werte.glut_max == grund.glut_max + 2 * grund.macht_glut_je_punkt and is_equal_approx(werte.stoss_schaden, grund.stoss_schaden * faktor),
				"Die Talente danach und der Probestand wirken %s nicht" % wann)
		held.nimm_schaden(60.0, held.position + Vector3.RIGHT, 0.0)
		var verletzt: float = held.leben
		var geraeumt: bool = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
		pruefe(geraeumt and is_equal_approx(verletzt, leben - 60.0) and is_equal_approx(held.leben, verletzt + leben * heilung)
				and heilung > grund.hoelle_heilung_nach_raum,
				"Der geräumte Raum heilt %s um die höhere Heilung (%.0f auf %.0f)" % [wann, verletzt, held.leben])


## Regression und Fehlerfall: Ohne Talente bleiben alle Werte des Helden. Ohne
## übergebene Welt gilt der Probestand der Talente. Mit einem Stand der Talente,
## der nicht gilt, beginnt der Einsatz nicht.
func _teste_talente_ohne_geltung() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.werte.ausruestung_aktiv = false
	var werte: KampfWerte = _werte()
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	pruefe(einsatz.fehler.is_empty() and _talentwerte(werte) == _talentwerte(grund) and _heldenwerte(werte) == _heldenwerte(grund)
			and einsatz.held.leben == grund.held_leben, "Ohne Talente gelten im Einsatz die Grundwerte")

	werte = _werte()
	werte.probe_talente = {"hoellenmacht": 1}
	einsatz = await _neuer_einsatz(null, null, werte)
	pruefe(einsatz.fehler.is_empty() and einsatz.phase == HoellenEinsatz.Phase.FREI
			and is_equal_approx(einsatz.held.glut, grund.glut_max + grund.hoellenmacht_glut) and einsatz.held.glut > grund.glut_max
			and einsatz.welt.held.talente["hoellenmacht"] == 0,
			"Ohne übergebene Welt gilt der Probestand der Talente (Glut %.0f)" % einsatz.held.glut)

	welt = _neue_welt()
	var option: Option = _energie(welt)
	welt.held.talente["klinge"] = grund.talente["klinge"].size() + 1
	_meldungen.leere()
	werte = _werte()
	einsatz = await _neuer_einsatz(welt, option, werte)
	var gemeldet: Array[Welt.Ausgang] = []
	einsatz.beendet.connect(func(ausgang: Welt.Ausgang) -> void: gemeldet.append(ausgang))
	await warte(1.0)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.fehler.contains("Zweig klinge") and einsatz.gegner.is_empty()
			and einsatz._meldung.text == "Der Einsatz beginnt nicht" and _hinweis(einsatz) == einsatz.fehler
			and _meldungen.mit(einsatz.fehler) == 1,
			"Mit mehr Talenten, als der Zweig im Kampf hat, beginnt der Einsatz nicht, die Meldung im Bild nennt den Zweig")
	pruefe(gemeldet.is_empty() and einsatz.ausgang == null and welt.tag == 0 and welt.statistik["energie"] == 0
			and _talentwerte(werte) == _talentwerte(grund) and _heldenwerte(werte) == _heldenwerte(grund),
			"Welt und Kampfwerte bleiben dabei unverändert")


## Die Kampfwerte, die nur Talente ändern.
func _talentwerte(werte: KampfWerte) -> Array:
	return [werte.schlag_nachlauf.duplicate(), werte.schlag_reichweite.duplicate(), werte.schwer_reichweite_min,
			werte.schwer_reichweite_max, werte.schwer_ladezeit, werte.hoelle_heilung_nach_raum, werte.heilung_nach_welle,
			werte.verteidigung_heilung_je_welle, werte.ausweichen_unverwundbar, werte.held_hieb_schaden_faktor,
			werte.glut_je_treffer, werte.stoss_radius]


## Der Rundumschlag im Einsatz: Ein Held der Welt mit dem fünften Talent der
## Klinge löst ihn aus. Fehlt die Figur, spielen Held und Fähigkeit aus
## Grundformen, und der Pfad steht in der Ausgabe. Fehlt nur der Clip, bleibt die
## Figur, die Meldung nennt Clip und Rolle, und die Fähigkeit wirkt trotzdem.
func _teste_rundumschlag_im_einsatz() -> void:
	var grund := KampfWerte.new()
	var ohne_pfad: String = "res://assets/figuren/gibt_es_nicht.fbx"
	var ohne_clip: String = "ual2/Gibt_Es_Nicht"
	var figur_da: bool = FileAccess.file_exists(grund.held_figur)
	for fehlt: String in ["Figur", "Clip"]:
		var welt: Welt = _neue_welt()
		welt.held.kraft = 5
		var gewaehlt: bool = true
		for nr: int in 5:
			gewaehlt = gewaehlt and welt.waehle_talent("klinge").is_empty()
		var werte: KampfWerte = _werte()
		werte.glut_je_sekunde = 0.0
		if fehlt == "Figur":
			werte.held_figur = ohne_pfad
		else:
			werte.held_clips["rundumschlag"] = ohne_clip
		_meldungen.leere()
		var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
		var held: Held = einsatz.held
		pruefe(gewaehlt and einsatz.fehler.is_empty() and werte.rundumschlag_frei and held.faehigkeiten.size() == 1
				and einsatz._faehigkeit_texte.size() == 1,
				"Ohne %s: Im Einsatz hat der Held der Welt den Rundumschlag aus dem fünften Talent der Klinge" % fehlt)
		var nah: Gegner = einsatz.gegner_erzeugen(Gegner.Art.BRECHER, held.position + Vector3(2.0, 0.0, 0.0), true)
		await _klick("rundumschlag")
		var getroffen: bool = await warte_bis(func() -> bool: return nah.leben < nah.max_leben, werte.rundumschlag_ausholen + 0.2)
		pruefe(getroffen and is_equal_approx(nah.max_leben - nah.leben, grund.rundumschlag_schaden * (pow(1.045, 5) * 1.04 + 1.0 / 3.0))
				and is_equal_approx(held.glut, werte.glut_max - grund.rundumschlag_glut),
				"Ohne %s: Der Rundumschlag trifft und kostet Glut (Schaden %.1f)" % [fehlt, nah.max_leben - nah.leben])
		if fehlt == "Figur":
			pruefe(held.figur == null and _meldungen.mit("Figur des Helden nicht ladbar: " + ohne_pfad) == 1,
					"Ohne Figur: Der Held besteht aus Grundformen, die Meldung nennt den Pfad")
		elif figur_da:
			pruefe(held.figur != null
					and _meldungen.mit("Clip '%s' für die Rolle 'rundumschlag' des Helden fehlt" % ohne_clip) == 1,
					"Ohne Clip: Die Figur bleibt, die Meldung nennt Clip und Rolle")
		else:
			print("  --      Die Figur des Helden fehlt (%s), die Meldung zum Clip ist nur mit Assets prüfbar" % grund.held_figur)
			pruefe(held.figur == null and _meldungen.mit("Figur des Helden nicht ladbar: " + grund.held_figur) == 1,
					"Ohne Clip und ohne Assets: Der Held besteht aus Grundformen, die Meldung nennt den Pfad")


## Die Glutbastion im Einsatz: Ein Held der Welt wählt alle fünf Talente des
## Bollwerks, löst sie aus und nimmt weniger Schaden.
func _teste_glutbastion_im_einsatz() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 5
	var gewaehlt: bool = true
	for nr: int in 5:
		gewaehlt = gewaehlt and welt.waehle_talent("bollwerk").is_empty()
	var werte: KampfWerte = _werte()
	werte.glut_je_sekunde = 0.0
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	var held: Held = einsatz.held
	pruefe(gewaehlt and welt.held.talente["bollwerk"] == 5 and einsatz.fehler.is_empty() and werte.glutbastion_frei
			and held.faehigkeiten.size() == 1 and held.faehigkeiten[0].name == "Glutbastion" and einsatz._faehigkeit_texte.size() == 1,
			"Im Einsatz hat der Held der Welt die Glutbastion aus dem fünften Talent des Bollwerks")
	await _klick("glutbastion")
	await physics_frame
	var leben: float = held.leben
	var zaehlt: bool = held.nimm_schaden(20.0, held.position + Vector3.RIGHT, 0.0)
	pruefe(held.hat_glutbastion() and zaehlt and is_equal_approx(leben - held.leben, 20.0 * grund.glutbastion_schaden_faktor)
			and grund.glutbastion_schaden_faktor < 1.0 and is_equal_approx(held.glut, werte.glut_max - grund.glutbastion_glut),
			"Die Glutbastion kostet Glut und senkt den Schaden (Schaden %.1f)" % (leben - held.leben))


## Die Geschosse der Feuerlanze, die gerade im Raum fliegen.
func _geschosse(einsatz: HoellenEinsatz) -> Array[Feuerlanze]:
	var liste: Array[Feuerlanze] = []
	for kind: Node in einsatz.get_children():
		if kind is Feuerlanze and not kind.is_queued_for_deletion():
			liste.append(kind as Feuerlanze)
	return liste


## Prüft dasselbe Ziel hinter dem Tor erst im Kampf und dann im geräumten Raum.
func _teste_feuerlanze_am_tor(einsatz: HoellenEinsatz) -> void:
	var held: Held = einsatz.held
	var werte: KampfWerte = einsatz.werte
	_stelle(einsatz, HINTEN, 3.0)
	var tor: Vector2 = _raum(einsatz).vor_wand(HINTEN, 0.0)
	var einschlag := Vector3(tor.x, Feuerlanze.HOEHE, tor.y)
	var zielort: Vector3 = einschlag + Vector3.FORWARD * (KampfProbe.WAND_DICKE + 0.5)
	var ziel := einsatz.gegner_erzeugen(Gegner.Art.BRECHER, zielort, true)
	ziel.set_physics_process(false)
	var tor_zu: bool = einsatz.phase == HoellenEinsatz.Phase.KAMPF and _tore_offen(einsatz, false)
	var geschoss: Feuerlanze = einsatz.starte_feuerlanze(held.position, Vector3.FORWARD)
	var flugende: Array[Vector3] = []
	geschoss.tree_exiting.connect(func() -> void: flugende.append(geschoss.position))
	var beendet: bool = await warte_bis(func() -> bool: return not flugende.is_empty(), 1.0)
	pruefe(tor_zu and einsatz.phase == HoellenEinsatz.Phase.KAMPF and beendet
			and flugende[0].is_equal_approx(einschlag) and ziel.leben == ziel.max_leben,
			"Die Feuerlanze endet am geschlossenen Tor und verschont den Gegner dahinter")
	einsatz.gegner.erase(ziel)
	ziel.queue_free()
	var geraeumt: bool = await _raeume(einsatz, HoellenEinsatz.Phase.KAMPF, 8.0)
	_stelle(einsatz, HINTEN, 3.0)
	ziel = einsatz.gegner_erzeugen(Gegner.Art.BRECHER, zielort, true)
	ziel.set_physics_process(false)
	einsatz.starte_feuerlanze(held.position, Vector3.FORWARD)
	beendet = await warte_bis(func() -> bool: return _geschosse(einsatz).is_empty(), 1.0)
	pruefe(geraeumt and beendet and einsatz.phase == HoellenEinsatz.Phase.FREI and _tore_offen(einsatz, true)
			and is_equal_approx(ziel.max_leben - ziel.leben, werte.feuerlanze_schaden),
			"Durch das offene Tor trifft die Feuerlanze den Gegner an derselben Stelle")
	einsatz.gegner.erase(ziel)
	ziel.queue_free()


## Die Feuerlanze im Einsatz: Ein Held der Welt wählt alle fünf Talente der
## Höllenmacht und löst sie aus. Regression: Ein Geschoss, das beim Raumwechsel
## noch fliegt, verschwindet mit dem Raum. Fehlerfall: Mit einem Tempo von 0
## bekommt der Held die Fähigkeit nicht, und die Meldung nennt den Wert.
func _teste_feuerlanze_im_einsatz() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 5
	var gewaehlt: bool = true
	for nr: int in 5:
		gewaehlt = gewaehlt and welt.waehle_talent("hoellenmacht").is_empty()
	var werte: KampfWerte = _werte()
	werte.glut_je_sekunde = 0.0
	_meldungen.leere()
	var einsatz: HoellenEinsatz = await _im_kampfraum(welt, _energie(welt), werte)
	var held: Held = einsatz.held
	pruefe(gewaehlt and welt.held.talente["hoellenmacht"] == 5 and einsatz.fehler.is_empty() and werte.feuerlanze_frei
			and held.faehigkeiten.size() == 1 and held.faehigkeiten[0].name == "Feuerlanze" and einsatz._faehigkeit_texte.size() == 1
			and _meldungen.mit("Feuerlanze") == 0,
			"Im Einsatz hat der Held der Welt die Feuerlanze aus dem fünften Talent der Höllenmacht")
	await _teste_feuerlanze_am_tor(einsatz)
	# Langsam und weit: Das nächste Geschoss fliegt beim Raumwechsel noch.
	werte.feuerlanze_tempo = 1.0
	werte.feuerlanze_reichweite = 40.0
	var start: Vector2i = einsatz.platz
	var glut: float = held.glut
	await _klick("feuerlanze")
	var fliegt: bool = await warte_bis(func() -> bool: return _geschosse(einsatz).size() == 1, werte.feuerlanze_ausholen + 0.3)
	pruefe(einsatz.phase == HoellenEinsatz.Phase.FREI and fliegt and is_equal_approx(held.glut, glut - grund.feuerlanze_glut),
			"Die Feuerlanze kostet im Einsatz Glut, ihr Geschoss fliegt (Glut %.1f)" % held.glut)
	var geschoss: Feuerlanze = _geschosse(einsatz)[0] if fliegt else null
	await _gehe_durch(einsatz, HINTEN)
	pruefe(fliegt and einsatz.platz != start and _geschosse(einsatz).is_empty() and not is_instance_valid(geschoss),
			"Nach dem Raumwechsel fliegt kein Geschoss weiter")

	welt = _neue_welt()
	welt.held.kraft = 5
	for nr: int in 5:
		welt.waehle_talent("hoellenmacht")
	werte = _werte()
	werte.feuerlanze_tempo = 0.0
	_meldungen.leere()
	einsatz = await _neuer_einsatz(welt, _energie(welt), werte)
	held = einsatz.held
	glut = held.glut
	await _klick("feuerlanze")
	await warte(werte.feuerlanze_ausholen + 0.2)
	pruefe(werte.feuerlanze_frei and held.faehigkeiten.is_empty() and einsatz._faehigkeit_texte.is_empty()
			and held.zustand == Held.Zustand.FREI and held.glut >= glut and _geschosse(einsatz).is_empty()
			and _meldungen.mit("Die Feuerlanze fehlt dem Helden: KampfWerte.feuerlanze_tempo (0.0)") == 1,
			"Mit einem Tempo von 0 bekommt der Held die Feuerlanze nicht, die Taste bewirkt nichts, die Meldung nennt den Wert")


## Ausrüstung im Einsatz. Regression: Mit Attributen und ohne angelegte Gegenstände
## sind die Kampfwerte wie zuvor. Happy Path: Eine angelegte Rüstung mit Bonus auf
## Zähigkeit hebt das Leben beim Start um Bonus mal Wirkung je Punkt. Ein Tausch
## nimmt die Boni des alten Gegenstands zurück.
func _teste_ausruestung_im_einsatz() -> void:
	var grund := KampfWerte.new()
	var welt: Welt = _neue_welt()
	welt.held.kraft = 1
	welt.held.attribute = {"staerke": 1, "zaehigkeit": 0, "macht": 1}
	var ruestung: Dictionary = {"platz": "ruestung", "seltenheit": "gewoehnlich", "guete": 2, "boni": [{"attribut": "zaehigkeit", "betrag": 3}]}
	var waffe: Dictionary = {"platz": "waffe", "seltenheit": "selten", "guete": 2,
			"boni": [{"attribut": "staerke", "betrag": 2}, {"attribut": "macht", "betrag": 1}]}
	var schwache: Dictionary = {"platz": "waffe", "seltenheit": "gewoehnlich", "guete": 1, "boni": [{"attribut": "staerke", "betrag": 1}]}
	for gegenstand: Dictionary in [ruestung, waffe, schwache]:
		welt.held.rucksack.append(gegenstand.duplicate(true))
	for platz: String in welt.held.plaetze:
		welt.held.plaetze[platz] = {}
	var nur_punkte: KampfWerte = _werte()
	var gilt: String = HeldWerte.wende_an(nur_punkte, welt.held.attribute, welt.held.talente, welt.held)
	var einsatz: HoellenEinsatz = await _neuer_einsatz(welt, _energie(welt), _werte())
	pruefe(gilt.is_empty() and einsatz.fehler.is_empty() and _heldenwerte(einsatz.werte) == _heldenwerte(nur_punkte)
			and _talentwerte(einsatz.werte) == _talentwerte(grund) and einsatz.held.leben == grund.held_leben * 1.045,
			"Mit Attributen und ohne angelegte Gegenstände sind die Kampfwerte wie zuvor, der Rucksack zählt nicht")

	pruefe(welt.lege_an(0).is_empty() and welt.lege_an(0).is_empty() and welt.held.plaetze["ruestung"] == ruestung
			and welt.held.plaetze["waffe"] == waffe, "Die Welt legt Rüstung und Waffe an")
	einsatz = await _neuer_einsatz(welt, _energie(welt), _werte())
	var leben: float = grund.held_leben * (1.045 * 1.06 + 0.25)
	pruefe(einsatz.fehler.is_empty() and einsatz.phase == HoellenEinsatz.Phase.FREI and is_equal_approx(einsatz.held.leben, leben)
			and leben > grund.held_leben, "Mit der angelegten Rüstung beginnt der Held mit mehr Leben aus Grundwert und Bonus (%.0f)"
			% einsatz.held.leben)
	pruefe(is_equal_approx(einsatz.werte.schlag_schaden[0], grund.schlag_schaden[0] * (1.045 * 1.06 + 0.5))
			and is_equal_approx(einsatz.held.glut, grund.glut_max + 2.0 * grund.macht_glut_je_punkt)
			and is_equal_approx(einsatz.werte.stoss_schaden, grund.stoss_schaden * (1.045 * 1.04))
			and welt.held.attribute == {"staerke": 1, "zaehigkeit": 0, "macht": 1} and welt.held.freie_attributpunkte() == 0,
			"Die Boni der Waffe zählen zu den verteilten Punkten in Stärke und Macht, die verteilten Punkte bleiben")

	pruefe(welt.lege_an(0).is_empty() and welt.held.plaetze["waffe"] == schwache and welt.held.rucksack == [waffe],
			"Die Welt tauscht die Waffe gegen die schwächere")
	einsatz = await _neuer_einsatz(welt, _energie(welt), _werte())
	pruefe(einsatz.fehler.is_empty() and is_equal_approx(einsatz.werte.schlag_schaden[0], grund.schlag_schaden[0] * (1.045 * 1.04 + 1.0 / 3.0))
			and is_equal_approx(einsatz.held.glut, grund.glut_max + grund.macht_glut_je_punkt) and is_equal_approx(einsatz.held.leben, leben),
			"Nach dem Tausch gelten die Boni der alten Waffe nicht mehr, die der Rüstung bleiben")

	# Fehlerfall: Ein Bonus verdeckt keine negativen Punkte. -1 Stärke mit angelegtem Bonus +1 bleibt abgelehnt.
	welt.held.attribute["staerke"] = -1
	einsatz = await _neuer_einsatz(welt, _energie(welt), _werte())
	pruefe(welt.held.plaetze["waffe"] == schwache and einsatz.phase == HoellenEinsatz.Phase.ENDE and einsatz.gegner.is_empty()
			and einsatz.fehler == HeldWerte.wende_an(KampfWerte.new(), welt.held.attribute, welt.held.talente)
			and einsatz.fehler.contains("staerke"),
			"Mit negativen verteilten Punkten beginnt der Einsatz nicht, auch wenn ein Bonus sie ausgleichen würde")


## Sammelt Fehlermeldungen des Spiels (push_error), um Meldungen mit Pfad zu prüfen.
class Meldungen extends Logger:
	var _sperre := Mutex.new()
	var _texte: PackedStringArray = []

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_ERROR:
			return
		_sperre.lock()
		_texte.append(code + " " + rationale)
		_sperre.unlock()

	## Zahl der Meldungen, die den Text enthalten.
	func mit(text: String) -> int:
		_sperre.lock()
		var anzahl: int = 0
		for meldung: String in _texte:
			if meldung.contains(text):
				anzahl += 1
		_sperre.unlock()
		return anzahl

	func leere() -> void:
		_sperre.lock()
		_texte.clear()
		_sperre.unlock()
