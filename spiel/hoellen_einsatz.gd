class_name HoellenEinsatz
extends KampfProbe
## Der Einsatz „Energie gewinnen“: die Räume einer Höllentiefe als Karte ohne
## Ende. Jeder Raum hat mehrere Ausgänge. Sie öffnen sich, sobald der Raum
## geräumt ist, und der Held läuft frei hindurch: Je nach Weg trifft er andere
## Gegner und findet andere Beute. Nach hinten werden die Räume immer stärker,
## bis der Held fällt. In jedem geräumten Raum kann er vorher zurückkehren. Die
## Rückkehr ist ein Ritual: Der Held hält einen Kreis gegen Wellen, umso
## länger, je mehr Beute er trägt. Der Tod ist der Notrückruf.
##
## Kampf, Figuren, Raumbau und Anzeige kommen aus der Kampf-Probe, von der die
## Szene erbt. Die Räume würfelt Raumkarte aus einem Seed, alle Werte stehen im
## Abschnitt „Höllentiefe“ von kampf_werte.gd. Der Einsatz setzt je Raum
## arena_breite, arena_tiefe und saeulen seiner Werte.
##
## Wer den Einsatz einbettet, setzt `welt` und `option` vor add_child() und
## verbindet `beendet`. Der Einsatz meldet seinen Ausgang selbst der Welt
## (Welt.fuehre_aus()) und sendet danach `beendet`. Ohne gesetzte Welt beginnt
## eine neue, und R startet einen neuen Einsatz.

## Die Welt hat den gemeldeten Ausgang verarbeitet. Bei einem Abbruch entscheidet
## der Zustand der Welt über die Folgen. Eine Ablehnung steht in `fehler`.
signal beendet(ausgang: Welt.Ausgang)

## KAMPF: Gegner im Raum, die Ausgänge sind zu. FREI: Der Raum ist geräumt, die
## Ausgänge sind offen.
enum Phase { KAMPF, FREI, RITUAL, ENDE }

## So viele Reihen zeigt die Karte im Bild.
const KARTEN_REIHEN: int = 3

var welt: Welt
## Die Option „energie“ aus Welt.optionen_held(), die der Einsatz spielt.
var option: Option
var karte: Raumkarte
var phase: Phase = Phase.KAMPF
## Platz des Raums auf der Karte, in dem der Held steht: Spalte und Reihe.
var platz: Vector2i
## Zahl der geräumten Räume.
var geraeumt: int = 0
## Energie, die der Held trägt.
var beute: float = 0.0
## So viele Sekunden muss der Held den Kreis halten, und so viele hält er ihn schon.
var ritual_dauer: float = 0.0
var ritual_gehalten: float = 0.0
## Der gemeldete Ausgang. null, solange der Einsatz läuft.
var ausgang: Welt.Ausgang
## Leer, solange alles gilt. Sonst der Grund, aus dem der Einsatz nicht beginnt
## oder die Welt seinen Ausgang ablehnt.
var fehler: String = ""
## Die Tore in den Ausgängen des Raums, Seite (KampfProbe.Seite) → Tor. Ein
## geschlossenes Tor ist sichtbar und versperrt den Ausgang.
var tore: Dictionary[int, StaticBody3D] = {}

var _eigene_welt: bool = false
var _ritual_welle: int = 0
var _welle_rest: float = 0.0
var _hinweis: Label
var _karten_felder: Array[Label] = []
var _kreis: MeshInstance3D
var _kreis_fuellung: MeshInstance3D


func _ready() -> void:
	# Tests setzen eigene Werte vor add_child().
	if werte == null:
		werte = KampfWerte.new()
	_eigene_welt = welt == null
	if _eigene_welt:
		welt = Welt.new(SimWerte.new(), randi(), StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)
		option = Option.new("energie", -1, Welt.OHNE_BOT_TIEFE)
	# Je Welt und Tag eine eigene Karte, die sich nachstellen lässt.
	karte = Raumkarte.new(werte, hash([welt.seed_wert, welt.tag]))
	fehler = _pruefe_auftrag()
	if fehler.is_empty():
		platz = karte.start
		_uebernimm_masse()
	super()
	_baue_ritualkreis()
	if not fehler.is_empty():
		push_error("Der Einsatz in der Hölle beginnt nicht: %s" % fehler)
		phase = Phase.ENDE
		zeige_meldung("Der Einsatz beginnt nicht", INF)
		_zeige_hinweis(fehler)
		return
	_stelle_held(Seite.VORN)
	_beginne_raum()


## Steht der Held im Kreis des Rituals?
func haelt_kreis() -> bool:
	return Vector2(held.position.x, held.position.z).length() <= werte.ritual_radius


## Dauer des Rituals mit der Beute, die der Held jetzt trägt.
func ritual_dauer_jetzt() -> float:
	return werte.ritual_grunddauer + werte.ritual_dauer_je_beute * beute


## Nur der Einsatz mit eigener Welt startet neu. In einer Welt von außen machte
## ein Neustart den Tod ungeschehen.
func neu_starten() -> void:
	if _eigene_welt:
		super()


func _starte_zufall() -> void:
	rng.seed = karte.seed_wert
	print("Einsatz in der Hölle gestartet, Welt mit Seed %d, Tag %d, Raumkarte mit Seed %d" % [
			welt.seed_wert, welt.tag + 1, karte.seed_wert])


## Leer, wenn die Welt den Einsatz heute anbietet und die Karte spielbar ist.
func _pruefe_auftrag() -> String:
	if option == null:
		return "Es fehlt die Option des Einsatzes."
	if option.art != "energie":
		return "Die Höllentiefe spielt nur den Einsatz „Energie gewinnen“, nicht %s." % option
	if welt.spieler != null:
		return "Die Höllentiefe braucht eine Welt ohne Bot."
	if werte.hoelle_spalten < 1:
		return "Die Raumkarte ist leer (KampfWerte.hoelle_spalten = %d)." % werte.hoelle_spalten
	for spalte in werte.hoelle_spalten:
		var raum: Raumkarte.Raum = karte.raum(Vector2i(spalte, 0))
		if raum.imps < 1:
			return "Ein Raum der ersten Reihe hat keinen Imp (Stärke %d aus KampfWerte.hoelle_staerke_…)." % raum.staerke
	for gueltig in welt.optionen_held():
		if gueltig.art == option.art and gueltig.ziel == option.ziel and gueltig.tiefe == option.tiefe:
			return ""
	return "Die Welt bietet den Einsatz %s heute nicht an." % option


func _spiel_laeuft() -> bool:
	return phase != Phase.ENDE and super()


func _spielablauf(delta: float) -> void:
	match phase:
		Phase.KAMPF:
			_lasse_erscheinen(delta)
			if _warteschlange.is_empty() and gegner.is_empty():
				_raum_geraeumt()
		Phase.FREI:
			if Input.is_action_just_pressed("rueckkehr"):
				_beginne_ritual()
				return
			var raum: Raumkarte.Raum = _raum()
			for seite: int in raum.nachbarn:
				if _durchschritten(seite):
					platz = raum.nachbarn[seite]
					_uebernimm_masse()
					baue_raum_neu()
					_stelle_held(Raumkarte.GEGENUEBER[seite])
					_beginne_raum()
					return
		Phase.RITUAL:
			_ritual(delta)


func _raum() -> Raumkarte.Raum:
	return karte.raum(platz)


## Die Maße des Raums in die Werte, aus denen die Kampf-Probe den Raum baut
## und die Gegner erscheinen lässt.
func _uebernimm_masse() -> void:
	var raum: Raumkarte.Raum = _raum()
	werte.arena_breite = raum.breite
	werte.arena_tiefe = raum.tiefe
	werte.saeulen = raum.saeulen


## Hat der Held die Mitte der Wand dieser Seite hinter sich? Das geht nur durch
## ihren offenen Ausgang.
func _durchschritten(seite: int) -> bool:
	var grenze: Vector2 = (Vector2(werte.arena_breite, werte.arena_tiefe) + Vector2.ONE * WAND_DICKE) * 0.5
	match seite:
		Seite.HINTEN:
			return held.position.z < -grenze.y
		Seite.VORN:
			return held.position.z > grenze.y
		Seite.LINKS:
			return held.position.x < -grenze.x
	return held.position.x > grenze.x


## Stellt den Helden in den Raum, vor die Mitte der Wand dieser Seite.
func _stelle_held(seite: int) -> void:
	var ort: Vector2 = _raum().vor_wand(seite, werte.hoelle_durchgang)
	held.position = Vector3(ort.x, 0.0, ort.y)
	_kamera_ziel = held.position + _kamera_versatz


func _beginne_raum() -> void:
	var raum: Raumkarte.Raum = _raum()
	if raum.geraeumt:
		_gib_raum_frei()
	else:
		phase = Phase.KAMPF
		_stelle_gegner_bereit(raum.imps, raum.brecher, werte.erste_welle_nach)
		_hinweis.visible = false
		zeige_meldung(_gegner_text(raum), 1.5)
	_aktualisiere_karte()


func _raum_geraeumt() -> void:
	var raum: Raumkarte.Raum = _raum()
	raum.geraeumt = true
	geraeumt += 1
	beute += raum.beute
	held.heilen(werte.hoelle_heilung_nach_raum)
	zeige_meldung("Raum geräumt · Beute +%s" % _zahl(raum.beute), 1.5)
	_gib_raum_frei()
	_aktualisiere_karte()


## Der Raum ist geräumt: Die Ausgänge öffnen sich, die Rückkehr ist möglich.
func _gib_raum_frei() -> void:
	phase = Phase.FREI
	_setze_tore(true)
	_zeige_hinweis("Getragene Beute: %s%s\nF – Rückkehr-Ritual: den Kreis %d Sekunden gegen Wellen halten" % [
			_zahl(beute), "" if tore.is_empty() else " · Die Ausgänge sind offen", ceili(ritual_dauer_jetzt())])


func _setze_tore(offen: bool) -> void:
	for tor: StaticBody3D in tore.values():
		tor.visible = not offen
		tor.collision_layer = 0 if offen else Held.EBENE_WELT


func _beginne_ritual() -> void:
	phase = Phase.RITUAL
	# Wer im Ausgang steht, kommt vor das Tor, das sich schließt.
	var halb: Vector2 = Vector2(werte.arena_breite, werte.arena_tiefe) * 0.5 - Vector2.ONE
	held.position.x = clampf(held.position.x, -halb.x, halb.x)
	held.position.z = clampf(held.position.z, -halb.y, halb.y)
	_setze_tore(false)
	ritual_dauer = ritual_dauer_jetzt()
	ritual_gehalten = 0.0
	_ritual_welle = 0
	_welle_rest = werte.erste_welle_nach
	_kreis.visible = true
	_kreis_fuellung.visible = true
	zeige_meldung("Rückkehr-Ritual", 1.5)


## Wellen kommen in festem Abstand, ob der Held im Kreis steht oder nicht. Die
## Zeit des Rituals läuft nur im Kreis.
func _ritual(delta: float) -> void:
	_lasse_erscheinen(delta)
	_welle_rest -= delta
	if _welle_rest <= 0.0:
		_welle_rest += werte.ritual_wellen_abstand
		_ritual_welle += 1
		var mit_brecher: bool = werte.ritual_brecher_jede_welle > 0 and _ritual_welle % werte.ritual_brecher_jede_welle == 0
		_stelle_gegner_bereit(werte.ritual_imps_je_welle, 1 if mit_brecher else 0)
	var im_kreis: bool = haelt_kreis()
	if im_kreis:
		ritual_gehalten += delta
	var anteil: float = clampf(ritual_gehalten / ritual_dauer, 0.01, 1.0)
	_kreis_fuellung.scale = Vector3(anteil, 1.0, anteil)
	_zeige_hinweis("Rückkehr-Ritual: den Kreis halten · %d von %d Sekunden%s" % [
			floori(ritual_gehalten), ceili(ritual_dauer), "" if im_kreis else " · in den Kreis!"])
	if ritual_gehalten >= ritual_dauer:
		# Die Gegner bleiben in der Hölle zurück.
		for einer: Gegner in gegner:
			einer.queue_free()
		gegner.clear()
		_warteschlange.clear()
		_schliesse_ab("erfolg")


func _held_gestorben() -> void:
	_schliesse_ab("tod")


## Meldet den Ausgang der Welt. Was vom Getragenen ankommt, etwa nach einem
## Tod, rechnet die Welt.
func _schliesse_ab(art: String) -> void:
	if phase == Phase.ENDE:
		return
	var meldung: String = "Zurück am Thron" if art == "erfolg" else (
			"Gefallen im Ritual" if phase == Phase.RITUAL else "Gefallen im Kampf")
	phase = Phase.ENDE
	_kreis.visible = false
	_kreis_fuellung.visible = false
	ausgang = Welt.Ausgang.new(art, beute)
	var beute_vorher: float = welt.beute_unaufgeteilt
	var endkaempfe_vorher: int = welt.statistik["endkaempfe"]
	fehler = welt.fuehre_aus(option, ausgang)
	var zeilen: PackedStringArray = []
	if not fehler.is_empty():
		meldung = "Ausgang abgelehnt"
		push_error("Die Welt nimmt den Ausgang des Einsatzes %s nicht an: %s" % [option, fehler])
		zeilen.append("Die Welt nimmt den Ausgang nicht an: %s" % fehler)
	elif not welt.ende.is_empty():
		meldung = "Die Welt ist beendet"
		zeilen.append("Weltende: %s. Die Beute bleibt in der Hölle." % StrategieTeil.ENDE_TEXTE.get(welt.ende, welt.ende))
	elif welt.statistik["endkaempfe"] > endkaempfe_vorher:
		meldung = "Zum Thron zurückgerufen"
		zeilen.append("Die Front hat die Basis erreicht. Die Beute bleibt in der Hölle.")
	else:
		zeilen.append("Von %s Beute kommen %s am Thron an." % [_zahl(beute), _zahl(welt.beute_unaufgeteilt - beute_vorher)])
		if welt.held.regeneration > 0:
			zeilen.append("Der Held regeneriert %s." % ("1 Tag" if welt.held.regeneration == 1 else "%d Tage" % welt.held.regeneration))
	if _eigene_welt:
		zeilen.append("R: neuer Einsatz")
	zeige_meldung(meldung, INF)
	_zeige_hinweis("\n".join(zeilen))
	beendet.emit(ausgang)


func _zeige_hinweis(text: String) -> void:
	_hinweis.text = text
	_hinweis.visible = true


func _gegner_text(raum: Raumkarte.Raum) -> String:
	var text: String = "1 Imp" if raum.imps == 1 else "%d Imps" % raum.imps
	return text if raum.brecher == 0 else "%s, %d Brecher" % [text, raum.brecher]


## Was in einem Raum wartet, für das Schild über dem Ausgang und die Karte.
func _raum_text(raum: Raumkarte.Raum) -> String:
	return "geräumt" if raum.geraeumt else "%s\nBeute +%s" % [_gegner_text(raum), _zahl(raum.beute)]


func _zahl(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


func _info_text() -> String:
	return "Reihe %d   Geräumt %d   Beute %s   Zeit %s" % [platz.y + 1, geraeumt, _zahl(beute), _zeit_text()]


func _hilfe_text() -> String:
	return "%s · F: Rückkehr-Ritual%s · Esc: beenden" % [HILFE_KAMPF, " · R: neuer Einsatz" if _eigene_welt else ""]


func _eingaben_anlegen() -> void:
	super()
	_taste_anlegen("rueckkehr", [KEY_F])


func _baue_raum() -> void:
	tore.clear()
	super()


## Eine Wand mit Nachbarraum bekommt in der Mitte einen Ausgang: zwei
## Wandstücke, dazwischen ein Tor und darüber ein Schild mit dem, was dahinter
## wartet. Das Tor ist zu, bis der Raum freigegeben wird.
func _baue_wand(seite: Seite, ort: Vector3, groesse: Vector3, material: Material) -> void:
	if not fehler.is_empty() or not _raum().nachbarn.has(seite):
		super(seite, ort, groesse, material)
		return
	var laengs: Vector3 = Vector3.RIGHT if seite == Seite.HINTEN or seite == Seite.VORN else Vector3.BACK
	var laenge: float = groesse.dot(laengs)
	var stueck: float = (laenge - werte.hoelle_ausgang_breite) * 0.5
	for richtung: float in [-1.0, 1.0]:
		_baue_block(ort + laengs * richtung * (werte.hoelle_ausgang_breite + stueck) * 0.5,
				groesse - laengs * (laenge - stueck), material, "wand")
	tore[seite] = _baue_block(ort, groesse - laengs * (laenge - werte.hoelle_ausgang_breite),
			leuchtmaterial(Color(0.5, 0.06, 0.03), 0.5), "")
	var schild := Label3D.new()
	schild.text = _raum_text(karte.raum(_raum().nachbarn[seite]))
	schild.font_size = 40
	schild.outline_size = 10
	schild.pixel_size = 0.012
	schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	schild.no_depth_test = true
	schild.modulate = Color(1.0, 0.85, 0.6)
	schild.position = Vector3(ort.x, WAND_HOEHE + 1.2, ort.z)
	_raum_teil(schild)


## Die Zeile unter der Meldung: der Stand nach einem Raum, der Stand des
## Rituals und das Ergebnis des Einsatzes. Oben rechts die Karte.
func _baue_anzeige() -> void:
	super()
	var ebene := CanvasLayer.new()
	add_child(ebene)
	_hinweis = _text(22, Color(0.9, 0.85, 1.0))
	_hinweis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hinweis.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hinweis.offset_top = 190.0
	_hinweis.visible = false
	ebene.add_child(_hinweis)
	if fehler.is_empty():
		_baue_karte(ebene)


## Die Karte der Höllentiefe: ein Feld je Raum, KARTEN_REIHEN Reihen um den
## Helden, die tiefste oben, so wie sie im Raum hinten liegt.
func _baue_karte(ebene: CanvasLayer) -> void:
	var gitter := GridContainer.new()
	gitter.columns = werte.hoelle_spalten
	gitter.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gitter.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	gitter.offset_left = -24.0
	gitter.offset_right = -24.0
	gitter.offset_top = 20.0
	ebene.add_child(gitter)
	for i in KARTEN_REIHEN * werte.hoelle_spalten:
		var feld: Label = _text(13, Color(0.95, 0.9, 0.85))
		feld.custom_minimum_size = Vector2(124.0, 46.0)
		feld.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		feld.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		gitter.add_child(feld)
		_karten_felder.append(feld)


## Der Raum, den ein Feld der Karte jetzt zeigt. Die Karte wandert mit dem
## Helden: Seine Reihe steht in der Mitte, die vorderste nie höher als unten.
func karten_raum(feld: int) -> Raumkarte.Raum:
	@warning_ignore("integer_division")
	var zeile: int = feld / werte.hoelle_spalten
	var unterste: int = maxi(0, platz.y - 1)
	return karte.raum(Vector2i(feld % werte.hoelle_spalten, unterste + KARTEN_REIHEN - 1 - zeile))


## Bekannt sind die Räume, die der Held betreten hat, und ihre Nachbarn. Der
## Raum des Helden ist hell umrandet.
func _aktualisiere_karte() -> void:
	for i in _karten_felder.size():
		var raum: Raumkarte.Raum = karten_raum(i)
		var bekannt: bool = raum.geraeumt or raum.platz == platz
		for nachbar: Vector2i in raum.nachbarn.values():
			bekannt = bekannt or karte.raum(nachbar).geraeumt or nachbar == platz
		var flaeche := StyleBoxFlat.new()
		flaeche.bg_color = Color(0.05, 0.04, 0.04, 0.6)
		if raum.geraeumt:
			flaeche.bg_color = Color(0.16, 0.18, 0.2, 0.85)
		elif bekannt:
			flaeche.bg_color = Color(0.36, 0.08, 0.05, 0.85)
		if raum.platz == platz:
			flaeche.set_border_width_all(3)
			flaeche.border_color = Color(1.0, 0.85, 0.6)
		_karten_felder[i].text = _raum_text(raum) if bekannt else "?"
		_karten_felder[i].add_theme_stylebox_override("normal", flaeche)


## Der Kreis des Rituals in der Raummitte, violett und unter den roten
## Ankündigungen der Gegner. Seine Füllung wächst mit der gehaltenen Zeit.
func _baue_ritualkreis() -> void:
	var netz := CylinderMesh.new()
	netz.top_radius = werte.ritual_radius
	netz.bottom_radius = werte.ritual_radius
	netz.height = 0.01
	netz.radial_segments = 48
	_kreis = _kreisflaeche(netz, Color(0.55, 0.35, 1.0, 0.22), 0.01)
	_kreis_fuellung = _kreisflaeche(netz, Color(0.7, 0.5, 1.0, 0.45), 0.02)


func _kreisflaeche(netz: Mesh, farbe: Color, hoehe: float) -> MeshInstance3D:
	var flaeche := MeshInstance3D.new()
	flaeche.mesh = netz
	flaeche.material_override = flaechenmaterial(farbe)
	flaeche.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flaeche.position.y = hoehe
	flaeche.visible = false
	add_child(flaeche)
	return flaeche
