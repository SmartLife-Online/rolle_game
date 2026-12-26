class_name Frontkarte
extends Control
## Die Wege liegen hinter den Ortsknöpfen. Ein Klick auf eine Art wählt
## einen Trupp vor, ein Klick auf den Ort alle dort stehenden Trupps.
signal gewaehlt(ort: String, trupp: Trupp)
## Ein Klick auf die Marke eines Offiziers, am Ort oder unterwegs.
signal offizier_gewaehlt(offizier: Offizier)
## Ebenso für die Legende.
signal legende_gewaehlt(legende: Front.Legende)

const LAGEN: Dictionary[String, Vector2] = StrategieWerte.LAGEN
const FELD: Vector2 = Vector2(240, 104)
const VORFELD: Vector2 = Vector2(240, 94)
## So viele wartende Offiziere zeigt der Thron einzeln, darüber eine gemeinsame Marke.
const THRON_MARKEN: int = 3
const SIEDLUNG: Vector2 = Vector2(160, 96)
const GOLD: Color = Color("ffc47a")
## Farbe der Grundform eines Offiziers oder einer Legende, eines Geists der Hellbound.
const GEIST: Color = Color("c9d6ff")

var bilder: Dictionary[String, Texture2D] = {}
var fehler: PackedStringArray = []
## Der Ort auf der Ortstafel bekommt einen goldenen Rahmen.
var gewaehlter_ort: String = ""
var _welt: Welt
var _vorschau: Array[String] = []
var _flug: Array[String] = []
var _orte: Dictionary[String, Button] = {}
## Über den deckenden Ortsfeldern, damit Flugstrecken auch zwischen nahen Feldern sichtbar bleiben.
## Ohne eigene Fläche nimmt sie keine Klicks an.
var _strecken: Node2D


func einrichten(welt: Welt, werte: StrategieWerte) -> void:
	_welt = welt
	custom_minimum_size = StrategieWerte.GROESSE
	size_flags_horizontal = SIZE_SHRINK_CENTER
	for art in werte.marken:
		var pfad: String = werte.marken[art]
		var bild: Texture2D
		if not pfad.is_empty():
			if ResourceLoader.exists(pfad, "Texture2D"):
				bild = load(pfad) as Texture2D
			if bild == null:
				fehler.append("Bildmarke %s nicht lesbar: %s" % [art, pfad])
		bilder[art] = bild if bild != null else _grundform(art)


## Dieselbe Form für dieselbe Rolle auf beiden Seiten.
func _grundform(art: String) -> Texture2D:
	var rolle: String = SimWerte.ARTEN.get(art, art)
	var farbe: Color = StrategieWerte.EIGEN
	if art in SimWerte.ROLLEN:
		farbe = StrategieWerte.DAEMONEN
	elif art == "kirche":
		farbe = StrategieWerte.KIRCHE
	elif art in ["mauer", "stellung", "turm"]:
		farbe = Color("dac5ae")
	elif art in ["offizier", "legende"]:
		farbe = GEIST
	var bild := Image.create_empty(22, 22, false, Image.FORMAT_RGBA8)
	for y in 22:
		for x in 22:
			var innen: bool
			match rolle:
				"fussvolk": innen = x >= 2 and x < 20 and y >= 2 and y < 20
				"fernkampf": innen = Vector2(x, y).distance_to(Vector2(10.5, 10.5)) <= 10
				"schnelle": innen = absf(x - 10.5) + absf(y - 10.5) <= 11
				"flieger": innen = absf(x - 10.5) <= 10 and absf(y - 15 + absf(x - 10.5)) < 3
				"unterstuetzung": innen = x in range(8, 14) or y in range(8, 14)
				"belagerung": innen = y >= 2 and y <= 19 and absf(x - 10.5) <= y * 0.5
				"kirche": innen = (x >= 8 and x < 14) or (y >= 7 and y < 13)
				"mauer": innen = y >= 7 or x % 8 < 6
				"turm": innen = (y >= 7 and x in range(5, 17)) or (y < 8 and x in range(2, 20) and (y >= 4 or x % 7 < 5))
				"stellung": innen = y >= 16 or (y >= 4 and absf(x - 10.5) <= (y - 2) * 0.6)
				SimWerte.DORF: innen = y >= absf(x - 10.5) and (y < 11 or x in range(3, 19))
				SimWerte.STADT: innen = y >= 10 or x in range(2, 7) or x in range(15, 20)
				SimWerte.GESTUET: innen = y >= 3 and Vector2(x, y).distance_to(Vector2(10.5, 10.5)) <= 10 \
						and (y >= 15 or x < 6 or x >= 16)
				SimWerte.KLOSTER: innen = (x in range(9, 13) and y < 12) or (y in range(4, 7) and x in range(5, 17)) \
						or (y >= 10 + absf(x - 10.5) * 0.6 and y < 21 and x in range(2, 20))
				SimWerte.MAGIERSCHULE: innen = (y >= absf(x - 10.5) and y < 10) or (x in range(5, 17) and y in range(10, 21))
				SimWerte.GREIFENHORST: innen = absf(y - 17 + absf(x - 10.5)) < 3 or (y in range(17, 21) and x in range(5, 17))
				# Eine Krone mit drei Zacken.
				"offizier": innen = (y >= 13 and y < 19 and x >= 2 and x < 20) or (y >= 3 and y < 13
						and minf(minf(absf(x - 3.5), absf(x - 10.5)), absf(x - 17.5)) * 3.0 <= y - 2)
				# Ein Schwert mit Parierstange.
				"legende": innen = (x in range(9, 13) and y >= 1 and y < 21) or (y in range(14, 17) and x in range(3, 19))
				_:
					push_error("Unbekannte Bildmarke %s." % art)
					return null
			if innen:
				bild.set_pixel(x, y, farbe)
	return ImageTexture.create_from_image(bild)


func aktualisiere() -> void:
	_orte.clear()
	for kind in get_children():
		remove_child(kind)
		kind.queue_free()
	var flieger: bool = _welt.front.trupps.any(func(t: Trupp) -> bool: return t.art == SimWerte.GREIFENREITER)
	for abschnitt in _welt.front.abschnitte:
		var nummer: int = abschnitt.nummer
		var vorfeld: String = "Aufmarsch%d" % (nummer + 1)
		var linien: Array = SimWerte.LINIEN[nummer]
		var aufmarsch: String = abschnitt.aufmarschraum
		var bild: Front.Sicht = _welt.front.sicht(abschnitt)
		if flieger or bild.portale_sichtbar:
			_portal(abschnitt, bild)
		if aufmarsch != vorfeld:
			var alt: VBoxContainer = _feld(vorfeld, VORFELD)
			_label(alt, vorfeld, "Abschnitt %d · Aufmarsch\nvorgerückt nach %s" % [nummer + 1, aufmarsch])
			if _welt.front.aufgeklaert(vorfeld):
				_truppmarken(alt, vorfeld, _welt.trupps_in(vorfeld))
		for ort: String in linien:
			if ort != aufmarsch:
				_ort(ort, abschnitt)
		_heer(aufmarsch, abschnitt, bild)
	_ort(SimWerte.BASIS, null)
	# Oben links, auf der Seite der Portale: Menschen, die die Dämonen gefangen halten.
	if _welt.werte.gefangene_aktiv:
		var gefangene: Label = _label(self, "Gefangene", "Gefangene der Dämonen\n%s" % StrategieTeil.menschen_text(_welt.gefangene))
		gefangene.position = Vector2(10, 2)
		gefangene.size.x = 200
		gefangene.modulate = StrategieWerte.DAEMONEN
	for ort in _welt.front.siedlungen:
		_siedlung(ort)
	# Nach allen Feldern und vor den Marken: Die Strecke liegt über den Feldern, die Marken darüber.
	_strecken = Node2D.new()
	_strecken.name = "Flugstrecken"
	_strecken.draw.connect(_zeichne_fluege)
	add_child(_strecken)
	_baue_maersche()
	var legende := VBoxContainer.new()
	legende.name = "Konterlegende"
	legende.position = Vector2(6, 60)
	legende.add_theme_constant_override("separation", 4)
	add_child(legende)
	for rolle in SimWerte.KERNROLLEN:
		var art: String = _welt.front.gegenarten[rolle][0]
		var daemon: String = StrategieTeil.DAEMONEN_NAMEN[rolle]
		var reihe: HBoxContainer = _reihe(legende)
		reihe.alignment = BoxContainer.ALIGNMENT_BEGIN
		# Ein langer Name steht in der zweiten Zeile, sonst ragt die Legende in den Aufmarsch.
		_marke(reihe, art, "%s kontern%s%s" % [StrategieTeil.ARTEN_NAMEN[art], "\n" if daemon.length() > 8 else " ", daemon], 13)
		(reihe.get_child(-1) as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT


func vorschau(route: Array[String], flug: Array[String] = []) -> void:
	_vorschau = route
	_flug = flug
	for ort in _orte:
		_orte[ort].set_pressed_no_signal(ort in route or ort in flug)
	queue_redraw()
	if is_instance_valid(_strecken):
		_strecken.queue_redraw()


func markiere(ort: String) -> void:
	gewaehlter_ort = ort
	queue_redraw()


func _feld(ort: String, groesse: Vector2 = FELD) -> VBoxContainer:
	var knopf := Button.new()
	knopf.name = "Ort_" + ort
	knopf.position = LAGEN[ort] - groesse / 2
	knopf.size = groesse
	knopf.toggle_mode = true
	knopf.pressed.connect(gewaehlt.emit.bind(ort, null))
	add_child(knopf)
	_orte[ort] = knopf
	var inhalt := VBoxContainer.new()
	knopf.add_child(inhalt)
	inhalt.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 3)
	inhalt.alignment = BoxContainer.ALIGNMENT_CENTER
	inhalt.add_theme_constant_override("separation", 3)
	inhalt.mouse_filter = MOUSE_FILTER_IGNORE
	return inhalt


func _label(elter: Node, knoten: String, text: String) -> Label:
	var label := Label.new()
	label.name = knoten
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	elter.add_child(label)
	return label


func _reihe(feld: VBoxContainer) -> HBoxContainer:
	var reihe := HBoxContainer.new()
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 5)
	reihe.mouse_filter = MOUSE_FILTER_IGNORE
	feld.add_child(reihe)
	return reihe


func _marke(reihe: HBoxContainer, art: String, text: String, schrift: int = 16) -> void:
	var marke := TextureRect.new()
	marke.name = "Marke_" + art
	marke.texture = bilder[SimWerte.DORF if art == SimWerte.KIRCHENDORF else art]
	marke.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marke.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	marke.custom_minimum_size = Vector2(22, 22)
	marke.mouse_filter = MOUSE_FILTER_IGNORE
	reihe.add_child(marke)
	_label(reihe, "Wert_" + art, text).add_theme_font_size_override("font_size", schrift)


func _siedlung(ort: String) -> void:
	var schmal: bool = ort in [SimWerte.KLOSTER, SimWerte.MAGIERSCHULE, SimWerte.GREIFENHORST]
	var feld: VBoxContainer = _feld(ort, Vector2(144, SIEDLUNG.y) if schmal else SIEDLUNG)
	feld.add_theme_constant_override("separation", 1)
	_orte[ort].tooltip_text = "%s hinter %s" % [ort, SimWerte.SIEDLUNGEN[ort]]
	_marke(_reihe(feld), ort, ort, 14 if schmal else 16)
	if not _welt.front.verblieben(ort):
		_orte[ort].tooltip_text += " · endgültig verloren"
		_label(feld, "Ertrag_" + ort, "verloren").modulate = StrategieWerte.DAEMONEN
		return
	var eigen: bool = _welt.front.gehalten(ort)
	var stand: Label = _label(feld, "Besitz_" + ort, StrategieTeil.besitz_text(_welt, ort))
	stand.add_theme_font_size_override("font_size", 12 if schmal else 13)
	stand.modulate = StrategieWerte.EIGEN if eigen else StrategieWerte.KIRCHE
	var beitrag: String = StrategieTeil.ertrag_text(_welt, ort)
	if SimWerte.ERTRAG[ort] == 0.0:
		var arten: String = StrategieTeil.lieferbare_arten(_welt, ort)
		if not arten.is_empty():
			beitrag = arten if eigen else "Ziel: " + arten
	_label(feld, "Ertrag_" + ort, beitrag).add_theme_font_size_override("font_size", 14)
	if not eigen:
		return
	var trupps: Array[Trupp] = _welt.trupps_in(ort)
	if not trupps.is_empty():
		_truppmarken(feld, ort, trupps)


func _ort(ort: String, abschnitt: Front.Abschnitt) -> void:
	var feld: VBoxContainer = _feld(ort)
	var titel: String = ort
	if abschnitt != null:
		var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
		titel = "Linie %d" % (linien.find(ort) + 1)
		if not _welt.front.gehalten(ort):
			_label(feld, "Linie_" + ort, titel + " · gefallen")
			return
		if abschnitt.ort == ort:
			titel += " · %s / 100" % ("%.1f" % abschnitt.zustand).replace(".", ",")
		else:
			titel += " · dahinter"
	var kopf: HBoxContainer = _reihe(feld)
	var linie: Label = _label(kopf, "Linie_" + ort, titel)
	linie.modulate = GOLD
	var trupps: Array[Trupp] = _welt.trupps_in(ort)
	var stand: HBoxContainer = _reihe(feld)
	var mehr_bauten: bool = false
	if abschnitt != null:
		var stellung: Front.Befestigung = _welt.front.stellungen[ort]
		var turm: Front.Turm = _welt.front.tuerme[ort]
		mehr_bauten = stellung.stufe > 0 or stellung.bautage > 0 or turm.stufe > 0 or turm.bautage > 0
		if abschnitt.ort == ort and abschnitt.truppen_kirche > 0:
			var kirche: String = "%d" if mehr_bauten else "Kirche %d"
			_marke(kopf if mehr_bauten else stand, "kirche", kirche % roundi(abschnitt.truppen_kirche), 14)
		var mauer: Front.Mauer = _welt.front.mauern[ort]
		if mauer.stufe > 0 or mauer.bautage > 0:
			_baumarke(stand, "mauer", mauer)
		if stellung.stufe > 0 or stellung.bautage > 0:
			_baumarke(stand, "stellung", stellung)
		if turm.stufe > 0 or turm.bautage > 0:
			_baumarke(stand, "turm", turm)
			stand.add_theme_constant_override("separation", 2)
	# Am Thron stehen wartende Geister statt des Hinweises, damit die Reihe im Feld bleibt.
	var geister_am_thron: bool = ort == SimWerte.BASIS and _geister_in(ort) > 0
	if trupps.is_empty() and stand.get_child_count() == 0 and not geister_am_thron:
		_label(stand, "Leer", "Keine Truppen")
	_offiziersmarken(kopf if mehr_bauten else stand, ort)
	_legendenmarke(kopf if mehr_bauten else stand, ort)
	if kopf.get_combined_minimum_size().x > FELD.x - 6:
		linie.add_theme_font_size_override("font_size", 13)
	# Neben Mauer, Offizier und Legende bleibt die Reihe im Feld: Die Marken der Geister werden schmal.
	for reihe: HBoxContainer in [kopf, stand]:
		if reihe.get_combined_minimum_size().x <= FELD.x - 6:
			continue
		for knopf: Button in reihe.find_children("*", "Button", false, false):
			for zustand: String in ["normal", "hover", "pressed", "focus"]:
				knopf.add_theme_stylebox_override(zustand, StyleBoxEmpty.new())
			knopf.add_theme_font_size_override("font_size", 13)
	if not trupps.is_empty():
		_truppmarken(feld, ort, trupps)


func _baumarke(stand: HBoxContainer, art: String, bau: Front.Befestigung) -> void:
	_marke(stand, art, "%d·%d%%%s" % [bau.stufe, roundi(bau.zustand), "↑" if bau.bautage > 0 else ""], 13)


## Je Offizier, der hier steht, eine Marke mit seiner Nummer. Am Thron dürfen mehrere warten.
func _offiziersmarken(stand: HBoxContainer, ort: String) -> void:
	var hier: Array[Offizier] = []
	for offizier in _welt.front.offiziere:
		if offizier.fuehrt(ort):
			hier.append(offizier)
	# Mehr als THRON_MARKEN Wartende zeigt eine gemeinsame Marke, wählbar bleiben sie unter „Geister“.
	if hier.size() > THRON_MARKEN:
		var alle := Button.new()
		alle.name = "Offiziere_" + ort
		alle.icon = bilder["offizier"]
		alle.text = "×%d" % hier.size()
		alle.add_theme_constant_override("icon_max_width", 22)
		alle.add_theme_font_size_override("font_size", 16)
		alle.tooltip_text = "%d Offiziere warten am Thron auf ihren Befehl · wählbar rechts unter „Geister“" % hier.size()
		stand.add_child(alle)
		return
	for offizier in hier:
		var knopf := Button.new()
		knopf.name = "Offizier_%d" % offizier.nummer
		knopf.icon = bilder["offizier"]
		knopf.text = str(offizier.nummer)
		knopf.add_theme_constant_override("icon_max_width", 22)
		knopf.add_theme_font_size_override("font_size", 16)
		knopf.tooltip_text = "Offizier %d · wartet am Thron auf seinen Befehl" % offizier.nummer \
				if ort == SimWerte.BASIS else "Offizier %d · führt %s: eigene Trupps +%d %%" % [
				offizier.nummer, ort, roundi(offizier.bonus * 100.0)]
		knopf.pressed.connect(offizier_gewaehlt.emit.bind(offizier))
		stand.add_child(knopf)


## Zahl der Geister, die hier stehen: Offiziere und die Legende.
func _geister_in(ort: String) -> int:
	var anzahl: int = 1 if _welt.werte.legenden and _welt.front.legende.steht_in(ort) else 0
	for offizier in _welt.front.offiziere:
		if offizier.fuehrt(ort):
			anzahl += 1
	return anzahl


## Marke des Kameraden am Standort. Am Thron wartet er auf seinen Befehl.
func _legendenmarke(stand: HBoxContainer, ort: String) -> void:
	var legende: Front.Legende = _welt.front.legende
	if not _welt.werte.legenden or not legende.steht_in(ort):
		return
	var knopf := Button.new()
	knopf.name = "Legende_" + legende.name
	knopf.icon = bilder["legende"]
	knopf.text = legende.name
	knopf.add_theme_constant_override("icon_max_width", 22)
	knopf.add_theme_font_size_override("font_size", 16)
	knopf.tooltip_text = "%s · Legende · %s" % [legende.name, "wartet am Thron auf seinen Befehl" if ort == SimWerte.BASIS
			else "kämpft in %s mit %s Stärke und hält hier einen Durchbruch %d Tage auf" % [
			ort, String.num(_welt.front.legende.staerke).trim_suffix(".0").replace(".", ","), SimWerte.SCHUTZTAGE]]
	knopf.pressed.connect(legende_gewaehlt.emit.bind(legende))
	stand.add_child(knopf)


func _truppmarken(feld: VBoxContainer, ort: String, trupps: Array[Trupp], kopf: HBoxContainer = null) -> void:
	if trupps.is_empty():
		return
	var arten: HBoxContainer = _reihe(feld) if kopf == null else kopf
	for art in SimWerte.ARTEN:
		var erster: Trupp
		var summe: float = 0.0
		var zahl: int = 0
		for trupp in trupps:
			if trupp.art == art:
				if erster == null:
					erster = trupp
				summe += trupp.staerke
				zahl += 1
		if erster == null:
			continue
		var knopf := Button.new()
		knopf.name = "Trupp_%s_%s" % [ort, art]
		knopf.icon = bilder[art]
		if SimWerte.SIEDLUNGEN.has(ort) or kopf != null:
			knopf.add_theme_font_size_override("font_size", 14)
			knopf.add_theme_constant_override("icon_max_width", 16)
			knopf.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		else:
			knopf.add_theme_constant_override("icon_max_width", 22)
			knopf.add_theme_font_size_override("font_size", 16)
		knopf.text = str(roundi(summe))
		knopf.tooltip_text = "%s · %d %s · Stärke %s" % [StrategieTeil.ARTEN_NAMEN[art], zahl,
				"Trupp" if zahl == 1 else "Trupps", StrategieTeil.staerke_text(summe)]
		knopf.pressed.connect(gewaehlt.emit.bind(ort, erster))
		arten.add_child(knopf)
		if kopf != null and kopf.get_combined_minimum_size().x > _orte[ort].size.x - 6:
			knopf.text = ""
	if kopf != null:
		return
	if SimWerte.SIEDLUNGEN.has(ort):
		# Bei vielen Arten bleibt die Stärke im Tooltip und jede Marke anklickbar.
		arten.add_theme_constant_override("separation", 3)
		if arten.get_combined_minimum_size().x > _orte[ort].size.x - 6:
			for knopf: Button in arten.get_children():
				knopf.text = ""
		return
	if arten.get_combined_minimum_size().x > _orte[ort].size.x - 6:
		for knopf: Button in arten.get_children():
			knopf.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			knopf.add_theme_font_size_override("font_size", 14)
		if arten.get_combined_minimum_size().x > _orte[ort].size.x - 6:
			for knopf: Button in arten.get_children():
				knopf.text = ""


## Der feste Zielort ist unabhängig von der Zahl tatsächlich offener Portale.
func _portal(abschnitt: Front.Abschnitt, bild: Front.Sicht) -> void:
	var ort: String = abschnitt.portalort
	var feld: VBoxContainer = _feld(ort, Vector2(FELD.x, 32))
	var kopf: HBoxContainer = _reihe(feld)
	var text: String = "Portalort %d" % (abschnitt.nummer + 1)
	if bild.portale_sichtbar:
		text += " · %d offen" % bild.portale
		if not bild.schub_rolle.is_empty():
			text += " · Schub T. %d" % bild.schub_tag
	var titel: Label = _label(kopf, "Sicht_" + ort, text)
	titel.add_theme_font_size_override("font_size", 14)
	titel.modulate = GOLD if not bild.schub_rolle.is_empty() else StrategieWerte.DAEMONEN
	_truppmarken(feld, ort, _welt.trupps_in(ort), kopf)


func _heer(ort: String, abschnitt: Front.Abschnitt, bild: Front.Sicht) -> void:
	var feld: VBoxContainer = _feld(ort, VORFELD if abschnitt.linie == 0 else FELD)
	var nummer: int = abschnitt.nummer
	var titel: String = "Abschnitt %d · Aufmarsch" % (nummer + 1)
	if abschnitt.linie > 0:
		titel = "Linie %d · gefallen" % abschnitt.linie
	var zeile: HBoxContainer = _reihe(feld)
	var kopf: Label = _label(zeile, "Linie_" + ort, titel)
	kopf.modulate = StrategieWerte.DAEMONEN
	if bild.heer_genau:
		kopf.add_theme_font_size_override("font_size", 13)
		_truppmarken(feld, ort, _welt.trupps_in(ort), zeile)
	var reihe: HBoxContainer = _reihe(feld)
	_marke(reihe, bild.leitrolle, "Vor allem %s" % StrategieTeil.DAEMONEN_NAMEN[bild.leitrolle],
			13 if bild.leitrolle == "belagerung" else 16)
	if bild.heer_genau and bild.leitrolle != "flieger" and bild.anteile.get("flieger", 0.0) > 0.0:
		_marke(reihe, "flieger", "")
	if bild.beschwoerer:
		var hinweis: String = StrategieTeil.gegenmittel_text(bild)
		if bild.leitrolle == "unterstuetzung":
			_label(feld, "Gegenmittel%d" % nummer, hinweis).add_theme_font_size_override("font_size", 13)
		else:
			_marke(_reihe(feld), "unterstuetzung", "Beschwörer · " + hinweis, 12)
	var lage: String = "Heer " + StrategieTeil.heerstaerke(bild)
	if abschnitt.sturm_tage > 0:
		lage += " · Sturm %d T. · Druck %d" % [abschnitt.sturm_tage, roundi(abschnitt.sturm_druck)]
	var staerke: Label = _label(feld, "Lage%d" % nummer, lage)
	if abschnitt.sturm_tage > 0:
		staerke.add_theme_font_size_override("font_size", 14)
	if abschnitt.durchbruch_tage > 0:
		var dauer: String = "1 Tag" if abschnitt.durchbruch_tage == 1 else "%d Tage" % abschnitt.durchbruch_tage
		var durchbruch: Label = _label(feld, "Durchbruch%d" % nummer, "Durchbruch offen noch " + dauer)
		durchbruch.modulate = StrategieWerte.DAEMONEN
	if feld.get_combined_minimum_size().y > _orte[ort].size.y - 6:
		# Bei Beschwörung und Durchbruch passen fünf Zeilen ins Aufmarschfeld.
		feld.add_theme_constant_override("separation", 0)
		for label: Label in feld.find_children("*", "Label", true, false):
			label.add_theme_font_size_override("font_size", 12)
		for marke: TextureRect in feld.find_children("*", "TextureRect", true, false):
			marke.custom_minimum_size = Vector2(16, 16)


## Je Weg die Arten und Offiziere auf dem aktuellen Teilstück. Bei einer Umkehr kennt
## die Welt nur noch die Reststrecke bis zum Halt, nicht das Teilstück. Bis dahin
## steht die Marke deshalb in der Ecke des Halts.
func _baue_maersche() -> void:
	var arten: Dictionary[String, Array] = {}
	var reisende: Array[Reisender] = []
	for trupp in _welt.front.trupps:
		reisende.append(trupp)
	for offizier in _welt.front.offiziere:
		reisende.append(offizier)
	if _welt.werte.legenden:
		reisende.append(_welt.front.legende)
	for reisender in reisende:
		if not reisender.unterwegs():
			continue
		var strecke: float = reisender.marsch_tage * reisender.tempo - reisender.rueckweg
		if strecke < 0 or (reisender is Trupp and not (reisender as Trupp).flugziel_verloren.is_empty()):
			var halt: String = reisender.zielort()
			var wartend: Array = arten.get_or_add("Rueckweg_" + halt, [])
			var art: String = _markenart(reisender)
			if LAGEN.has(halt) and art not in wartend:
				wartend.append(art)
				_rueckwegmarke(halt, reisender, wartend.size())
			continue
		var marke: String = _markenart(reisender)
		var von: String = reisender.ort
		if marke == SimWerte.GREIFENREITER:
			# Ein eigener Schlüssel, damit Bodenmarken auf demselben Teilstück Platz 1 und Pfeil behalten.
			var flug: Array = arten.get_or_add("Flug_%s_%s" % [von, reisender.zielort()], [])
			if marke not in flug:
				flug.append(marke)
				_flugmarke(reisender as Trupp)
			continue
		for nach in reisender.weg:
			strecke -= _welt.werte.nachbarn[von][nach]
			if strecke < 0:
				var gruppe: Array = arten.get_or_add(von + nach, [])
				if LAGEN.has(von) and LAGEN.has(nach) and marke not in gruppe:
					gruppe.append(marke)
					_marschmarke(von, nach, reisender, gruppe.size())
				break
			von = nach


## Die Art eines Trupps, für einen Offizier "offizier" mit seiner Nummer, für die Legende "legende".
func _markenart(reisender: Reisender) -> String:
	if reisender is Offizier:
		return "offizier%d" % (reisender as Offizier).nummer
	if reisender is Front.Legende:
		return "legende"
	return (reisender as Trupp).art


## Die Wege von Linie 1 zur unteren Siedlungsreihe kreuzen die Felder von Linie 2.
func _wegmitte(von: String, nach: String) -> Vector2:
	for ort: String in [SimWerte.KIRCHENDORF, SimWerte.MAGIERSCHULE]:
		if ort == von or ort == nach:
			var oben: float = LAGEN["A1L2"].y + FELD.y / 2
			var unten: float = LAGEN[ort].y - SIEDLUNG.y / 2
			var anteil: float = inverse_lerp(LAGEN[von].y, LAGEN[nach].y, (oben + unten) / 2)
			return LAGEN[von].lerp(LAGEN[nach], anteil)
	return (LAGEN[von] + LAGEN[nach]) / 2


func _draw() -> void:
	if _orte.has(gewaehlter_ort):
		draw_rect(_orte[gewaehlter_ort].get_rect().grow(3), GOLD, false, 3)
	for weg: Array in SimWerte.WEGE:
		var von: String = weg[0]
		var nach: String = weg[1]
		# Ins Vorfeld führt kein begehbarer Weg für eigene Bodentruppen.
		if von.begins_with("Portal") or von.begins_with("Aufmarsch"):
			continue
		if SimWerte.SIEDLUNGEN.has(von) and not _welt.front.siedlungen.has(von):
			continue
		var aktiv: bool = _welt.front.gehalten(von) and _welt.front.gehalten(nach)
		var farbe := Color("92664e") if aktiv else Color("63332b")
		if von in _vorschau and nach in _vorschau and absi(_vorschau.find(von) - _vorschau.find(nach)) == 1:
			farbe = GOLD
		var mitte: Vector2 = _wegmitte(von, nach)
		draw_line(LAGEN[von], LAGEN[nach], farbe, 4, true)
		draw_circle(mitte, 14, farbe, true, -1, true)
		draw_string(get_theme_default_font(), mitte + Vector2(-14, 6), str(weg[2]), HORIZONTAL_ALIGNMENT_CENTER,
				28, 17, Color.BLACK if farbe == GOLD else Color.WHITE)


## Laufende Flüge und die Vorschau eines Flugs als gestrichelte Luftlinie. Ein Rückflug
## hat wie ein Rückweg am Boden keine Strecke, nur die Marke am Halt.
func _zeichne_fluege() -> void:
	for trupp in _welt.front.trupps:
		if trupp.art == SimWerte.GREIFENREITER and trupp.unterwegs() and trupp.flugziel_verloren.is_empty():
			_strecken.draw_dashed_line(LAGEN[trupp.ort], LAGEN[trupp.zielort()], StrategieWerte.EIGEN, 2)
	if not _flug.is_empty():
		_strecken.draw_dashed_line(LAGEN[_flug[0]], LAGEN[_flug[-1]], StrategieWerte.EIGEN, 4)


## Ein Flug kann mehrere Ortsfelder kreuzen. Die Marke steht möglichst
## mittig auf der Luftlinie, bei unmittelbar benachbarten Feldern am Zielrand.
func _flugmarke(trupp: Trupp) -> void:
	var von: String = trupp.ort
	var nach: String = trupp.zielort()
	var marke: TextureButton = _reisemarke("Unterwegs_%s_%s_%s" % [von, nach, trupp.art], trupp,
			"%s → %s · Ankunft Tag %d" % [von, nach, _welt.tag + trupp.resttage(_welt.werte)])
	var mitte: Vector2 = (LAGEN[von] + LAGEN[nach]) / 2
	for schritt in 10:
		for ende: String in [von, nach]:
			var punkt: Vector2 = mitte.lerp(LAGEN[ende], schritt / 10.0)
			if _platz_fuer_flugmarke(punkt):
				marke.position = punkt - marke.size / 2
				return
	marke.position = _orte[nach].position + Vector2(-22, 6)


func _platz_fuer_flugmarke(punkt: Vector2) -> bool:
	for kind in get_children():
		if kind is Control and (kind as Control).get_rect().grow(12).has_point(punkt):
			return false
	return true


func _marschmarke(von: String, nach: String, reisender: Reisender, platz: int) -> void:
	var richtung: Vector2 = (LAGEN[nach] - LAGEN[von]).normalized()
	var quer: Vector2 = richtung.orthogonal()
	# Auch an schrägen Wegen bleibt die Reihe in der Lücke zwischen den Orten.
	var achse: Vector2 = Vector2.UP * signf(richtung.x) if richtung.x != 0 else quer
	var mitte: Vector2 = _wegmitte(von, nach)
	var punkt: Vector2 = mitte + achse * 26
	if SimWerte.SIEDLUNGEN.has(von) or SimWerte.SIEDLUNGEN.has(nach):
		var siedlung: String = von if SimWerte.SIEDLUNGEN.has(von) else nach
		# Jede Art steht höchstens einmal je Richtung auf einem Weg. Für alle Arten
		# bleiben die Marken außerhalb der Ortsfelder und auf der Karte.
		var reichweite: float = 24 + 20 * SimWerte.ARTEN.size() + 9
		var oben: float = LAGEN["A1L2"].y + FELD.y / 2
		var unten: float = LAGEN[SimWerte.GESTUET].y - SIEDLUNG.y / 2
		if LAGEN[siedlung].y - SIEDLUNG.y / 2 >= oben:
			# Zur unteren Siedlungsreihe: je Richtung eine Reihe in der Lücke über ihr. Reicht
			# eine Seite nicht, teilen sich beide Richtungen die andere in zwei Reihen.
			achse = Vector2.RIGHT * signf(richtung.x)
			punkt = Vector2(mitte.x, (oben + unten) / 2)
			var rechts: bool = mitte.x + reichweite <= StrategieWerte.GROESSE.x
			if not rechts or mitte.x - reichweite < 0:
				achse = Vector2.RIGHT if rechts else Vector2.LEFT
				punkt.y += (unten - oben) / 4 * signf(richtung.y)
			punkt += achse * 24
		else:
			# Zu Dorf und Stadt: je Richtung eine Spalte links der Wegzahl, die über der unteren Reihe endet.
			achse = Vector2.DOWN
			punkt = Vector2(mitte.x - 37 + 11 * signf(richtung.x),
					minf(lerpf(mitte.y, LAGEN[siedlung].y, 0.5) - 30, unten - reichweite + 24))
	if platz == 1:
		var pfeil := Polygon2D.new()
		pfeil.position = punkt
		pfeil.color = StrategieWerte.EIGEN
		pfeil.polygon = [richtung * 8, -richtung * 8 + quer * 7, -richtung * 8 - quer * 7]
		add_child(pfeil)
	var marke: TextureButton = _reisemarke("Unterwegs_%s_%s_%s" % [von, nach, _markenart(reisender)], reisender,
			"%s → %s" % [von, nach])
	marke.position = punkt + achse * (20 * platz) - marke.size / 2


## Ein umkehrender Reisender in der oberen rechten Ecke seines Halts, weitere links daneben.
## Die Ecke kommt vom tatsächlichen Feld, auch am flachen Portalort und am Vorfeld.
func _rueckwegmarke(halt: String, reisender: Reisender, platz: int) -> void:
	var rest: int = reisender.resttage(_welt.werte)
	var marke: TextureButton = _reisemarke("Rueckweg_%s_%s" % [halt, _markenart(reisender)], reisender,
			"Rückweg → %s · noch %s · Ankunft Tag %d" % [halt, "1 Tag" if rest == 1 else "%d Tage" % rest,
			_welt.tag + rest])
	var feld: Rect2 = _orte[halt].get_rect()
	marke.position = Vector2(feld.end.x - 4 - 20 * platz, feld.position.y + 4)


## Eine wählbare Marke für einen Trupp, Offizier oder die Legende unterwegs. Der Tooltip nennt ihn und den Text,
## die Marke eines Offiziers zeigt seine Nummer, der Tooltip der Legende ihren Namen.
func _reisemarke(knoten: String, reisender: Reisender, text: String) -> TextureButton:
	var marke := TextureButton.new()
	marke.name = knoten
	marke.ignore_texture_size = true
	marke.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	marke.size = Vector2(18, 18)
	if reisender is Offizier:
		var offizier: Offizier = reisender as Offizier
		marke.texture_normal = bilder["offizier"]
		marke.tooltip_text = "Offizier %d · %s" % [offizier.nummer, text]
		marke.pressed.connect(offizier_gewaehlt.emit.bind(offizier))
		# Die Nummer steht unten rechts auf der Krone, wie bei der Marke am Ort.
		var nummer: Label = _label(marke, "Nummer", str(offizier.nummer))
		nummer.add_theme_font_size_override("font_size", 12)
		nummer.add_theme_constant_override("outline_size", 4)
		nummer.add_theme_color_override("font_outline_color", Color.BLACK)
		nummer.position = Vector2(11, 5)
	elif reisender is Front.Legende:
		var legende: Front.Legende = reisender as Front.Legende
		marke.texture_normal = bilder["legende"]
		marke.tooltip_text = "%s · Legende · %s" % [legende.name, text]
		marke.pressed.connect(legende_gewaehlt.emit.bind(legende))
	else:
		var trupp: Trupp = reisender as Trupp
		marke.texture_normal = bilder[trupp.art]
		marke.tooltip_text = "%s · %s" % [StrategieTeil.ARTEN_NAMEN[trupp.art], text]
		marke.pressed.connect(gewaehlt.emit.bind(trupp.zielort(), trupp))
	add_child(marke)
	return marke
