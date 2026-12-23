class_name HoellenHud
extends CanvasLayer
## Die Anzeige des Einsatzes in der Hölle: unten Leben, Fähigkeiten und Glut,
## oben links der Einsatzstand, oben rechts die Karte, dazu Meldungen, Hinweise
## und das Ergebnis. Sie zeigt nur an. Werte, Texte und Dauer kommen aus
## HoellenEinsatz, das die Teile unter den Namen der Kampf-Probe anspricht.

const Platte = preload("res://spiel/hud/platte.gd")
const Vorrat = preload("res://spiel/hud/vorratsbalken.gd")
const Feld = preload("res://spiel/hud/faehigkeitsfeld.gd")
const Schildtafel = preload("res://spiel/hud/schildtafel.gd")
const Status = preload("res://spiel/hud/einsatzstatus.gd")
const Karte = preload("res://spiel/hud/tiefenkarte.gd")
const Meldung = preload("res://spiel/hud/meldungsband.gd")
const Hinweis = preload("res://spiel/hud/hinweistafel.gd")
const Hilfe = preload("res://spiel/hud/tastenhilfe.gd")
const Fundnotiz = preload("res://spiel/hud/fundnotiz.gd")
const Konterring = preload("res://spiel/hud/konterring.gd")

const THEMA: Theme = preload("res://spiel/hud/hud_thema.tres")

## Aktion → Symbol in faehigkeit.gdshader.
const SYMBOLE: Dictionary[String, int] = {"stoss": 0, "rundumschlag": 1, "glutbastion": 2, "feuerlanze": 3}
## Fund aus Beutezug.angekommen → Eintrag der Statustafel.
const EINTRAEGE: Dictionary[String, String] = {
	"energie": "Energie", "erz": "Erz", "gegenstand": "Funde", "gefangene": "Befreite", "offizier": "Offizier",
}
## Die Schilder über den Toren. Unter einer Tafel blenden sie aus.
const TORSCHILDER: StringName = &"torschilder"
const RAND: float = 20.0
const KLINGE := Vector2(286.0, 46.0)
const LEISTE_HOEHE: float = 122.0
const ZAHL_BREITE: float = 104.0
## Tempo, mit dem die Bedienung am Einsatzende ausblendet.
const LEISTE_GEHT: float = 2.5
## Sekunden vom Ende des Einsatzes bis zum Ergebnis: bis die Thronhalle offen
## steht oder die Beute des Gefallenen zerfallen ist.
const SZENE_HALLE: float = 1.5
const SZENE_TOD: float = 3.0
const SZENE_TOD_OHNE_BEUTE: float = 1.3
const NACHWEIS_BREITE: float = 330.0
## Unter diesem Anteil des Lebens warnt die Anzeige.
const LEBENSGEFAHR: float = 0.3
## Stärke des Bildrands in Lebensgefahr, deutlich unter der eines Treffers.
const GEFAHR_RAND: float = 0.31
## Der Trefferrand wächst mit dem Schaden. Ab diesem Anteil des Lebens ist er voll.
const TREFFER_RAND := Vector2(0.22, 0.68)
const TREFFER_VOLL: float = 0.18
const TREFFER_GEHT: float = 1.5

var schadensrand := ColorRect.new()
## Der ruhige Puls am Bildrand, solange Lebensgefahr besteht.
var gefahrenrand := ColorRect.new()
var leben: Vorrat
var glut: Vorrat
var glut_text := Label.new()
var faehigkeit_texte: Array[Label] = []
var schild := Schildtafel.new()
var status := Status.new()
## null, wenn der Einsatz nicht beginnt.
var karte: Karte
var meldung := Meldung.new()
var hinweis := Hinweis.new()
var fundnotiz := Fundnotiz.new()

var _einsatz: HoellenEinsatz
var _flaeche := Control.new()
var _abdunklung := ColorRect.new()
var _leiste := Control.new()
var _hilfe_links: Hilfe
var _hilfe_rechts: Hilfe
var _leben_text := Label.new()
var _leben_zahl := Label.new()
var _glut_zahl := Label.new()
## Das erste Feld ist der Stoß, danach folgen Held.faehigkeiten.
var _felder: Array[Feld] = []
var _konterring := Konterring.new()
var _leben_zuvor: float = 0.0
var _rand_zuvor: float = 0.0
## Nachweise zum Ergebnis, etwa zur Musik.
var _nachweis := Label.new()
var _ergebnis: bool = false
## Der Einsatz endet in der Thronhalle.
var _zur_halle: bool = false
## Sekunden seit dem Ende des Einsatzes.
var _seit_ende: float = 0.0


func _init(einsatz: HoellenEinsatz) -> void:
	_einsatz = einsatz


func _ready() -> void:
	# Glättet die gezeichneten Zeichen und Ecken der Anzeige.
	get_viewport().msaa_2d = Viewport.MSAA_4X
	_flaeche.theme = THEMA
	_flaeche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_flaeche)

	var rand := ShaderMaterial.new()
	rand.shader = preload("res://kampf_probe/schadensrand.gdshader")
	for rechteck: ColorRect in [gefahrenrand, schadensrand]:
		rechteck.color = Color(1.0, 1.0, 1.0, 0.0)
		rechteck.material = rand
		_flaechendeckend(rechteck)
	_leben_zuvor = _einsatz.held.leben
	add_child(_konterring)
	var dunkel := ShaderMaterial.new()
	dunkel.shader = preload("res://spiel/hud/abdunklung.gdshader")
	_abdunklung.material = dunkel
	_abdunklung.modulate.a = 0.0
	_abdunklung.visible = false
	_flaechendeckend(_abdunklung)

	_hilfe_links = Hilfe.new(false, [["Rechts halten", "schwerer Schlag"], ["Linksklick", "schlagen"], ["Maus", "zielen"], ["WASD", "bewegen"]])
	var rechts: Array[PackedStringArray] = [["Esc", "Pause"], ["Leertaste", "ausweichen"], ["E", "blocken"], ["F", "Rückkehr-Ritual"]]
	if _einsatz.hat_eigene_welt():
		rechts.insert(1, ["R", "neuer Einsatz"])
	_hilfe_rechts = Hilfe.new(true, rechts)
	_flaeche.add_child(_hilfe_links)
	_flaeche.add_child(_hilfe_rechts)
	_baue_leiste()
	_nachweis.add_theme_font_size_override("font_size", 14)
	_nachweis.add_theme_constant_override("outline_size", 5)
	_nachweis.add_theme_color_override("font_color", Color(0.72, 0.66, 0.58))
	_nachweis.autowrap_mode = TextServer.AUTOWRAP_WORD
	_nachweis.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_nachweis.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_nachweis.anchor_top = 1.0
	_nachweis.anchor_bottom = 1.0
	_nachweis.offset_left = RAND
	_nachweis.offset_right = RAND + NACHWEIS_BREITE
	_nachweis.offset_top = -RAND
	_nachweis.offset_bottom = -RAND
	_flaeche.add_child(_nachweis)

	status.position = Vector2(RAND, RAND - 4.0)
	_flaeche.add_child(status)
	_flaeche.add_child(fundnotiz)
	if _einsatz.fehler.is_empty():
		var groesse: Vector2i = _einsatz.kartengroesse()
		karte = Karte.new(groesse.x, groesse.y)
		karte.set_anchors_preset(Control.PRESET_TOP_RIGHT, true)
		karte.position = Vector2(_flaeche.size.x - RAND - karte.size.x, RAND - 4.0)
		_flaeche.add_child(karte)
		karte.anchor_left = 1.0
		karte.anchor_right = 1.0
		karte.offset_left = -RAND - karte.size.x
		karte.offset_right = -RAND

	schild.anchor_left = 0.5
	schild.anchor_right = 0.5
	schild.anchor_top = 1.0
	schild.anchor_bottom = 1.0
	_flaeche.add_child(schild)
	hinweis.unten = RAND * 0.5 + LEISTE_HOEHE + 14.0
	hinweis.oben = RAND - 4.0
	hinweis.ablage = Control.new()
	hinweis.ablage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flaeche.add_child(hinweis.ablage)
	_flaeche.add_child(hinweis)
	meldung.nachklang = Meldung.new()
	_flaeche.add_child(meldung.nachklang)
	_flaeche.add_child(meldung)


func _exit_tree() -> void:
	get_viewport().msaa_2d = Viewport.MSAA_DISABLED


func _flaechendeckend(rechteck: ColorRect) -> void:
	rechteck.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rechteck.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flaeche.add_child(rechteck)


## Leben links, Glut rechts, dazwischen ein Feld je Fähigkeit.
func _baue_leiste() -> void:
	var held: Held = _einsatz.held
	var mitte: float = Feld.BREITE * (1 + held.faehigkeiten.size())
	_leiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_leiste.anchor_left = 0.5
	_leiste.anchor_right = 0.5
	_leiste.anchor_top = 1.0
	_leiste.anchor_bottom = 1.0
	_leiste.offset_top = -LEISTE_HOEHE - RAND * 0.5
	_leiste.offset_bottom = -RAND * 0.5
	_flaeche.add_child(_leiste)

	var bett := Platte.new(0.35, 0.88, 0.0)
	bett.position = Vector2(-mitte * 0.5 - 12.0, 22.0)
	bett.size = Vector2(mitte + 24.0, LEISTE_HOEHE - 20.0)
	leben = Vorrat.new(Vorrat.Art.LEBEN, 1, KLINGE)
	leben.position = Vector2(-mitte * 0.5 - KLINGE.x - 2.0, 48.0)
	leben.setze("marke", LEBENSGEFAHR)
	glut = Vorrat.new(Vorrat.Art.GLUT, -1, KLINGE)
	glut.position = Vector2(mitte * 0.5 + 2.0, 48.0)
	_leiste.add_child(leben)
	_leiste.add_child(glut)
	_leiste.add_child(bett)
	bett.show_behind_parent = false

	_feld("stoss", "Stoß", "Q", _einsatz.werte.stoss_glut)
	for eine: Held.Faehigkeit in held.faehigkeiten:
		_feld(eine.aktion, eine.name, OS.get_keycode_string(KampfProbe.TASTEN_FAEHIGKEITEN[eine.aktion]), eine.glut)
		faehigkeit_texte.append(_felder[-1].schild)

	# Über den Balken, damit der Füllstand frei bleibt. Die Zahl steht innen und
	# rückt nicht, wenn die Beschriftung zur Warnung wird.
	glut.setze("kammern", held.werte.glut_max / 10.0)
	glut.gewinn_ab = 1.0 / held.werte.glut_max
	_beschrifte(_leben_zahl, _leben_text, leben.position.x + KLINGE.x - 18.0, -1.0)
	_beschrifte(_glut_zahl, glut_text, glut.position.x + 18.0, 1.0)


func _feld(aktion: String, name_text: String, taste: String, kosten: float) -> void:
	var feld := Feld.new(SYMBOLE[aktion], taste, name_text, kosten)
	feld.position = Vector2(Feld.BREITE * (_felder.size() - (1 + _einsatz.held.faehigkeiten.size()) * 0.5), 4.0)
	_leiste.add_child(feld)
	_felder.append(feld)


## `seite` zeigt von der Mitte nach außen: -1 links, 1 rechts.
func _beschrifte(zahl: Label, schrift: Label, innen: float, seite: float) -> void:
	zahl.add_theme_font_size_override("font_size", 23)
	schrift.add_theme_font_size_override("font_size", 18)
	var ab: float = innen
	for eine: Label in [zahl, schrift]:
		var breite: float = ZAHL_BREITE if eine == zahl else KLINGE.x - 36.0 - ZAHL_BREITE
		eine.add_theme_constant_override("outline_size", 7)
		eine.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if seite < 0.0 else HORIZONTAL_ALIGNMENT_LEFT
		eine.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		eine.position = Vector2(ab if seite > 0.0 else ab - breite, 16.0 if eine == zahl else 14.0)
		eine.size = Vector2(breite, 32.0)
		ab += breite * seite
		_leiste.add_child(eine)


## `rest` und `wartet` gehören zur Meldung: ihre Restzeit und die Zeit, die sie
## mit dem Hinweis noch verborgen bleibt.
func aktualisiere(echt: float, rest: float, wartet: float) -> void:
	var held: Held = _einsatz.held
	var anteil: float = held.leben / held.werte.held_leben
	var in_gefahr: bool = anteil < LEBENSGEFAHR
	leben.aktualisiere(echt, clampf(1.25 - anteil * 2.5, 0.0, 1.0) if in_gefahr and not _ergebnis else 0.0)
	_zeige_raender(echt)
	glut.aktualisiere(echt)
	# Aufgerundet, damit ein lebender Held nie 0 zeigt. Die Glut abgerundet,
	# damit sie nie für Kosten zu reichen scheint, für die sie nicht reicht.
	_leben_zahl.text = "%d / %d" % [ceili(held.leben), roundi(held.werte.held_leben)]
	_glut_zahl.text = "%d / %d" % [floori(held.glut), roundi(held.werte.glut_max)]
	_leben_text.text = "Lebensgefahr" if in_gefahr else "Leben"
	_leben_text.add_theme_color_override("font_color", Color(1.0, 0.5, 0.4) if in_gefahr else Color(0.93, 0.85, 0.74))
	status.aktualisiere(echt)
	fundnotiz.position = status.position + Vector2(0.0, status.size.y + 8.0)
	fundnotiz.aktualisiere(echt, minf(status.size.x, meldung.linker_rand() - fundnotiz.position.x - 12.0))
	if karte != null:
		karte.aktualisiere(echt)
		halte_kampf_frei(echt)
	hinweis.frei_von = status.position.x + status.size.x + 12.0
	hinweis.frei_bis = karte.position.x - 12.0 if karte != null else _flaeche.size.x
	meldung.frei_von = hinweis.frei_von
	meldung.frei_bis = hinweis.frei_bis
	if _einsatz.ausgang != null:
		hinweis.in_halle = _einsatz.thronkehr.in_halle()
		hinweis.held_hoehe = get_viewport().get_camera_3d().unproject_position(held.global_position).y
	# Die Ritualtafel erscheint dort, wo eben noch die Funde standen.
	var belegt: bool = hinweis.ist_oben() and meldung.nachklang.visible and meldung.nachklang.art == Meldung.Art.FUND
	hinweis.aktualisiere(echt, maxf(wartet, 0.1 if belegt else 0.0), clampf(_einsatz.gehalten / maxf(_einsatz.halte_dauer, 0.01), 0.0, 1.0), _einsatz.haelt_kreis())
	if _ergebnis:
		meldung.offset_top = hinweis.kopf_mitte() - Meldung.HOEHE * 0.5
		meldung.offset_bottom = meldung.offset_top + Meldung.HOEHE
	meldung.aktualisiere(echt, rest, wartet)
	if _ergebnis:
		# Überschrift und Tafel erscheinen zusammen, beim Tod nach dem Sturz.
		meldung.modulate.a = hinweis.titel()
		_nachweis.text = hinweis.nachweis().strip_edges()
		_nachweis.modulate.a = hinweis.modulate.a
	if karte != null:
		meldung.hoechstbreite = _flaeche.size.x - 2.0 * (karte.size.x + RAND * 2.0)
	var schild_unten: float = hinweis.offset_top - 28.0 if hinweis.visible and not hinweis.ist_oben() and not _ergebnis else -hinweis.unten
	var masse: Vector2 = schild.masse()
	schild.offset_top = schild_unten - masse.y
	schild.offset_bottom = schild_unten
	schild.offset_left = -masse.x * 0.5
	schild.offset_right = masse.x * 0.5
	_blende_torschilder(echt)
	_zeige_hilfe(echt)
	_blende(echt)


## Der Bildrand zeigt, wie schwer ein Treffer war, und pulst in Lebensgefahr.
## Den geblockten Treffer setzt die Kampf-Probe schwächer an, dabei bleibt es.
func _zeige_raender(echt: float) -> void:
	var held: Held = _einsatz.held
	var verlust: float = (_leben_zuvor - held.leben) / held.werte.held_leben
	_leben_zuvor = held.leben
	if verlust > 0.0:
		var staerke: float = lerpf(TREFFER_RAND.x, TREFFER_RAND.y, clampf(verlust / TREFFER_VOLL, 0.0, 1.0))
		schadensrand.color.a = minf(schadensrand.color.a, staerke)
	# Bei 0 hat ein neuer Raum den Rand gelöscht.
	if schadensrand.color.a > 0.0:
		schadensrand.color.a = maxf(schadensrand.color.a, _rand_zuvor - echt * TREFFER_GEHT)
	_rand_zuvor = schadensrand.color.a
	gefahrenrand.color.a = GEFAHR_RAND * leben.puls()
	# Ganz durchsichtig kosteten die bildgroßen Flächen trotzdem Zeit.
	for rand: ColorRect in [gefahrenrand, schadensrand]:
		rand.visible = rand.color.a > 0.0


## Stoß und Fähigkeiten: Abklingzeit, Kosten und Wirkung.
func zeige_faehigkeiten(echt: float) -> void:
	var held: Held = _einsatz.held
	_felder[0].aktualisiere(echt, held.stoss_rest(), held.werte.stoss_abklingzeit, held.glut)
	for i: int in held.faehigkeiten.size():
		var eine: Held.Faehigkeit = held.faehigkeiten[i]
		_felder[i + 1].aktualisiere(echt, eine.wartet, eine.abklingzeit, held.glut, eine.aktion == "glutbastion" and held.hat_glutbastion())


## Solange `fehlt` gilt, zeigt der Balken, wie viel Glut bis zu `kosten` fehlt.
func zeige_glut(fehlt: bool, kosten: float) -> void:
	var held: Held = _einsatz.held
	glut_text.text = "Zu wenig Glut" if fehlt else "Glut"
	glut_text.add_theme_color_override("font_color", Color(1.0, 0.5, 0.4) if fehlt else Color(0.93, 0.85, 0.74))
	glut.setze("marke", (kosten if fehlt else held.werte.stoss_glut) / held.werte.glut_max)
	glut.setze("fehlt", 1.0 if fehlt else 0.0)


## Der gedrückte Zauber hat nicht ausgelöst.
func lehne_ab(kosten: float) -> void:
	for i: int in _felder.size():
		var aktion: String = "stoss" if i == 0 else _einsatz.held.faehigkeiten[i - 1].aktion
		if is_equal_approx(_felder[i].kosten, kosten) and Input.is_action_pressed(aktion):
			_felder[i].lehne_ab()


func zeige_schild(echt: float) -> void:
	var held: Held = _einsatz.held
	var stand := Schildtafel.Stand.AUS
	if _ergebnis:
		pass
	elif held.kann_kontern():
		stand = Schildtafel.Stand.KONTER
	elif held.zustand == Held.Zustand.BLOCKEN:
		stand = Schildtafel.Stand.BEREIT if held.kann_parieren() else Schildtafel.Stand.DECKUNG
	schild.aktualisiere(echt, stand, held.konter_anteil())
	_konterring.aktualisiere(echt, held.global_position, held.konter_anteil() if stand == Schildtafel.Stand.KONTER else 0.0)


## Ein Fund ist beim Helden angekommen (Beutezug.angekommen).
func fund_angekommen(art: String, _rang: int) -> void:
	status.leuchte(_einsatz.legende if art == "legende" else EINTRAEGE[art])


## Der Einsatz ist zu Ende oder beginnt nicht: Überschrift und Hinweis werden
## zur Tafel des Ergebnisses. `zeichen` nennt je Zeile des Hinweises eines.
func zeige_ergebnis(art: Hinweis.Art, zeichen: PackedStringArray) -> void:
	_ergebnis = true
	if art != Hinweis.Art.FEHLER:
		_zur_halle = _einsatz.held.zustand != Held.Zustand.TOT
		hinweis.szene = SZENE_HALLE if _zur_halle else (SZENE_TOD if _traegt_beute() else SZENE_TOD_OHNE_BEUTE)
	hinweis.setze_art(art, zeichen)
	meldung.beginne(Meldung.Art.ERGEBNIS)
	if art == Hinweis.Art.TOD:
		meldung.add_theme_color_override("font_color", Meldung.NIEDERLAGE)
	(_abdunklung.material as ShaderMaterial).set_shader_parameter("akzent", Hinweis.Blatt.AKZENTE[art])
	_abdunklung.visible = true
	if art == Hinweis.Art.FEHLER and _einsatz.ausgang == null:
		status.visible = false


func _traegt_beute() -> bool:
	return _einsatz.beute() > 0.0 or not _einsatz.funde.is_empty() or _einsatz.befreite > 0 \
			or _einsatz.offiziere > 0 or not _einsatz.legende.is_empty()


func _zeige_hilfe(echt: float) -> void:
	var gilt: PackedStringArray = ["Esc"]
	if not _ergebnis:
		gilt.append_array(["R", "WASD", "Maus", "Linksklick", "Rechts halten", "E", "Leertaste"])
		if _einsatz.phase == HoellenEinsatz.Phase.FREI:
			gilt.append("F")
	elif _einsatz.ausgang == null:
		# Bei einem Fehlstart nennt die Tafel nur den Grund.
		gilt.append("R")
	# Am Ende gehen die Zeilen mit der Fähigkeitenleiste.
	for hilfe: Hilfe in [_hilfe_links, _hilfe_rechts]:
		hilfe.aktualisiere(echt, gilt, 1.0 / LEISTE_GEHT if _ergebnis else 0.2, _leiste.modulate.a)


## Die Karte bleibt an ihrem Platz. Betritt ein Gegner ihren Bereich, gibt
## sie ihn sofort frei und blendet erst nach seinem Weggang wieder ein.
func halte_kampf_frei(echt: float) -> void:
	if _ergebnis:
		return
	var kamera: Camera3D = get_viewport().get_camera_3d()
	var rand: Rect2 = karte.get_global_rect()
	for einer: Gegner in _einsatz.gegner:
		if einer.im_bild(kamera).intersects(rand):
			karte.modulate.a = 0.0
			return
	karte.modulate.a = move_toward(karte.modulate.a, 1.0, echt * 6.0)


## Ein Schild der Welt, das hinter einer Anzeige liegt, ragt nicht halb hervor.
## Den Zustand des Raums dahinter zeigt weiter die Karte.
func _blende_torschilder(echt: float) -> void:
	var belegt: Array[Rect2] = status.flaechen()
	belegt.append(Rect2(leben.global_position.x, _leiste.global_position.y,
			glut.global_position.x + KLINGE.x - leben.global_position.x, LEISTE_HOEHE))
	for tafel: Control in [karte, hinweis, fundnotiz, schild]:
		if tafel != null and tafel.visible:
			belegt.append(tafel.get_global_rect().grow(16.0))
	if meldung.visible and not _ergebnis:
		belegt.append(meldung.bandflaeche())
	var kamera: Camera3D = get_viewport().get_camera_3d()
	for eines: Label3D in get_tree().get_nodes_in_group(TORSCHILDER):
		var kasten: AABB = eines.get_aabb()
		var flaeche := Rect2(kamera.unproject_position(eines.global_transform * kasten.position), Vector2.ZERO)
		flaeche = flaeche.expand(kamera.unproject_position(eines.global_transform * kasten.end))
		var verdeckt: bool = not get_viewport().get_visible_rect().encloses(flaeche.grow(4.0)) \
				or belegt.any(func(platz: Rect2) -> bool: return platz.intersects(flaeche))
		eines.transparency = move_toward(eines.transparency, 1.0 if verdeckt else 0.0, echt / 0.15)


## Zum Ergebnis tritt alles zurück, was den Kampf bedient.
func _blende(echt: float) -> void:
	if not _ergebnis:
		return
	_seit_ende += echt
	# Vor der Thronhalle bleibt der Raum hell, dann gehört das Bild dem Thron.
	if not _zur_halle and _seit_ende > hinweis.wartezeit() - 0.4:
		_abdunklung.modulate.a = move_toward(_abdunklung.modulate.a, 1.0, echt * 1.1)
	_leiste.modulate.a = move_toward(_leiste.modulate.a, 0.0, echt * LEISTE_GEHT)
	_leiste.visible = _leiste.modulate.a > 0.0
	_hilfe_rechts.modulate = _hilfe_rechts.modulate.lerp(Color(0.6, 0.6, 0.6), minf(1.0, echt * 4.0))
	status.modulate = _hilfe_rechts.modulate
	if _zur_halle:
		status.modulate.a = _leiste.modulate.a
	if karte != null:
		karte.modulate = status.modulate
