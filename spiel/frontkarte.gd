class_name Frontkarte
extends Control
## Die Wege liegen hinter den Ortsknöpfen. Ein Klick auf eine Art wählt
## einen Trupp vor, ein Klick auf den Ort alle dort stehenden Trupps.
signal gewaehlt(ort: String, trupp: Trupp)
## Ein Klick auf die Marke eines Offiziers, am Ort oder unterwegs.
signal offizier_gewaehlt(offizier: Offizier)

const LAGEN: Dictionary[String, Vector2] = StrategieWerte.LAGEN
const FELD: Vector2 = Vector2(240, 104)
const SIEDLUNG: Vector2 = Vector2(160, 96)
const GOLD: Color = Color("ffc47a")
## Farbe der Grundform eines Offiziers, eines Geists der Hellbound.
const GEIST: Color = Color("c9d6ff")

var bilder: Dictionary[String, Texture2D] = {}
var fehler: PackedStringArray = []
## Die Linie, die die Ortstafel zeigt. Sie bekommt einen goldenen Rahmen.
var gewaehlter_ort: String = ""
var _welt: Welt
var _vorschau: Array[String] = []
var _orte: Dictionary[String, Button] = {}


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
	elif art == "mauer":
		farbe = Color("dac5ae")
	elif art == "offizier":
		farbe = GEIST
	var bild := Image.create_empty(22, 22, false, Image.FORMAT_RGBA8)
	for y in 22:
		for x in 22:
			var innen: bool
			match rolle:
				"fussvolk": innen = x >= 2 and x < 20 and y >= 2 and y < 20
				"fernkampf": innen = Vector2(x, y).distance_to(Vector2(10.5, 10.5)) <= 10
				"schnelle": innen = absf(x - 10.5) + absf(y - 10.5) <= 11
				"belagerung": innen = y >= 2 and y <= 19 and absf(x - 10.5) <= y * 0.5
				"kirche": innen = (x >= 8 and x < 14) or (y >= 7 and y < 13)
				"mauer": innen = y >= 7 or x % 8 < 6
				SimWerte.DORF: innen = y >= absf(x - 10.5) and (y < 11 or x in range(3, 19))
				SimWerte.STADT: innen = y >= 10 or x in range(2, 7) or x in range(15, 20)
				SimWerte.GESTUET: innen = y >= 3 and Vector2(x, y).distance_to(Vector2(10.5, 10.5)) <= 10 \
						and (y >= 15 or x < 6 or x >= 16)
				# Eine Krone mit drei Zacken.
				"offizier": innen = (y >= 13 and y < 19 and x >= 2 and x < 20) or (y >= 3 and y < 13
						and minf(minf(absf(x - 3.5), absf(x - 10.5)), absf(x - 17.5)) * 3.0 <= y - 2)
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
	for abschnitt in _welt.front.abschnitte:
		var nummer: int = abschnitt.nummer
		var vorfeld: String = "Aufmarsch%d" % (nummer + 1)
		var linien: Array = SimWerte.LINIEN[nummer]
		var aufmarsch: String = vorfeld if abschnitt.linie == 0 else linien[abschnitt.linie - 1]
		if aufmarsch != vorfeld:
			var titel: Label = _label(self, vorfeld, "Abschnitt %d · Aufmarsch vorgerückt" % (nummer + 1))
			titel.position = LAGEN[vorfeld] - Vector2(150, 35)
			titel.size.x = 300
		for ort: String in linien:
			if ort != aufmarsch:
				_ort(ort, abschnitt)
		_heer(aufmarsch, abschnitt)
	_ort(SimWerte.BASIS, null)
	# Oben links, auf der Seite der Portale: Menschen, die die Dämonen gefangen halten.
	if _welt.werte.gefangene_aktiv:
		var gefangene: Label = _label(self, "Gefangene", "Gefangene der Dämonen\n%s" % StrategieTeil.menschen_text(_welt.gefangene))
		gefangene.position = Vector2(10, 2)
		gefangene.size.x = 200
		gefangene.modulate = StrategieWerte.DAEMONEN
	for ort in _welt.front.siedlungen:
		_siedlung(ort)
	_baue_maersche()
	var legende := VBoxContainer.new()
	legende.name = "Konterlegende"
	legende.position = Vector2(6, 60)
	add_child(legende)
	for rolle in SimWerte.KERNROLLEN:
		var art: String = _welt.front.gegenarten[rolle][0]
		var reihe: HBoxContainer = _reihe(legende)
		reihe.alignment = BoxContainer.ALIGNMENT_BEGIN
		_marke(reihe, art, "%s kontern %s" % [StrategieTeil.ARTEN_NAMEN[art],
				StrategieTeil.DAEMONEN_NAMEN[rolle]], 13)


func vorschau(route: Array[String]) -> void:
	_vorschau = route
	for ort in _orte:
		_orte[ort].set_pressed_no_signal(ort in route)
	queue_redraw()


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
	var besonders: bool = ort in [SimWerte.KLOSTER, SimWerte.MAGIERSCHULE, SimWerte.GREIFENHORST]
	var feld: VBoxContainer = _feld(ort, Vector2(144, SIEDLUNG.y) if besonders else SIEDLUNG)
	_orte[ort].tooltip_text = "%s hinter %s" % [ort, SimWerte.SIEDLUNGEN[ort]]
	if besonders:
		_label(feld, "Wert_" + ort, ort)
	else:
		_marke(_reihe(feld), ort, ort)
	if not _welt.front.verblieben(ort):
		_label(feld, "Ertrag_" + ort, "verloren").modulate = StrategieWerte.DAEMONEN
		return
	if not _welt.front.gehalten(ort):
		_label(feld, "Ertrag_" + ort, "Kirche").modulate = StrategieWerte.KIRCHE
		return
	var beitrag: String = StrategieTeil.ARTEN_NAMEN[SimWerte.REITER] if _welt.liefert(ort, SimWerte.REITER) \
			else "%s Versorgung/Tag" % ("%.1f" % _welt.ertrag(ort)).trim_suffix(".0").replace(".", ",")
	_label(feld, "Ertrag_" + ort, "gewonnen" if besonders else beitrag)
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
	_label(feld, "Linie_" + ort, titel).modulate = GOLD
	var trupps: Array[Trupp] = _welt.trupps_in(ort)
	var stand: HBoxContainer = _reihe(feld)
	if abschnitt != null:
		if abschnitt.ort == ort and abschnitt.truppen_kirche > 0:
			_marke(stand, "kirche", "Kirche %d" % roundi(abschnitt.truppen_kirche))
		var mauer: Front.Mauer = _welt.front.mauern[ort]
		if mauer.stufe > 0 or mauer.bautage > 0:
			_marke(stand, "mauer", "%d · %d %%%s" % [mauer.stufe, roundi(mauer.zustand),
					" ↑" if mauer.bautage > 0 else ""])
	if trupps.is_empty() and stand.get_child_count() == 0:
		_label(stand, "Leer", "Keine Truppen")
	_offiziersmarken(stand, ort)
	if not trupps.is_empty():
		_truppmarken(feld, ort, trupps)


## Je Offizier, der hier steht, eine Marke mit seiner Nummer. Am Thron dürfen mehrere warten.
func _offiziersmarken(stand: HBoxContainer, ort: String) -> void:
	for offizier in _welt.front.offiziere:
		if not offizier.fuehrt(ort):
			continue
		var knopf := Button.new()
		knopf.name = "Offizier_%d" % offizier.nummer
		knopf.icon = bilder["offizier"]
		knopf.text = str(offizier.nummer)
		knopf.add_theme_constant_override("icon_max_width", 22)
		knopf.add_theme_font_size_override("font_size", 16)
		knopf.tooltip_text = "Offizier %d · wartet am Thron auf seinen Befehl" % offizier.nummer \
				if ort == SimWerte.BASIS else "Offizier %d · führt %s: eigene Trupps +%d %%" % [
				offizier.nummer, ort, roundi(_welt.werte.offizier_bonus * 100.0)]
		knopf.pressed.connect(offizier_gewaehlt.emit.bind(offizier))
		stand.add_child(knopf)


func _truppmarken(feld: VBoxContainer, ort: String, trupps: Array[Trupp]) -> void:
	var arten: HBoxContainer = _reihe(feld)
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
		if SimWerte.SIEDLUNGEN.has(ort):
			knopf.add_theme_font_size_override("font_size", 14)
			knopf.add_theme_constant_override("icon_max_width", 16)
			knopf.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		else:
			knopf.add_theme_constant_override("icon_max_width", 22)
			knopf.add_theme_font_size_override("font_size", 16)
		knopf.text = str(roundi(summe))
		knopf.tooltip_text = "%s · %d %s · Stärke %.1f" % [StrategieTeil.ARTEN_NAMEN[art], zahl,
				"Trupp" if zahl == 1 else "Trupps", summe]
		knopf.pressed.connect(gewaehlt.emit.bind(ort, erster))
		arten.add_child(knopf)


func _heer(ort: String, abschnitt: Front.Abschnitt) -> void:
	var feld: VBoxContainer = _feld(ort)
	var nummer: int = abschnitt.nummer
	var titel: String = "Abschnitt %d · Aufmarsch" % (nummer + 1)
	if abschnitt.linie > 0:
		titel = "Linie %d · gefallen" % abschnitt.linie
	_label(feld, "Linie_" + ort, titel).modulate = StrategieWerte.DAEMONEN
	var bild: Front.Sicht = _welt.front.sicht(abschnitt)
	var reihe: HBoxContainer = _reihe(feld)
	_marke(reihe, bild.leitrolle, "Vor allem %s" % StrategieTeil.DAEMONEN_NAMEN[bild.leitrolle])
	var lage: String = "Heer %s%d" % ["etwa " if _welt.werte.sicht else "", roundi(bild.heer)]
	if abschnitt.sturm_tage > 0:
		lage += " · Sturm %d T. · Druck %d" % [abschnitt.sturm_tage, roundi(abschnitt.sturm_druck)]
	var staerke: Label = _label(feld, "Lage%d" % nummer, lage)
	if abschnitt.sturm_tage > 0:
		staerke.add_theme_font_size_override("font_size", 14)
	if abschnitt.durchbruch_tage > 0:
		var dauer: String = "1 Tag" if abschnitt.durchbruch_tage == 1 else "%d Tage" % abschnitt.durchbruch_tage
		_label(feld, "Durchbruch%d" % nummer, "Durchbruch offen noch " + dauer).modulate = StrategieWerte.DAEMONEN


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
	for reisender in reisende:
		if not reisender.unterwegs():
			continue
		var strecke: float = reisender.marsch_tage * reisender.tempo - reisender.rueckweg
		if strecke < 0:
			var halt: String = reisender.zielort()
			var wartend: Array = arten.get_or_add("Rueckweg_" + halt, [])
			var art: String = _markenart(reisender)
			if LAGEN.has(halt) and art not in wartend:
				wartend.append(art)
				_rueckwegmarke(halt, reisender, wartend.size())
			continue
		var marke: String = _markenart(reisender)
		var von: String = reisender.ort
		for nach in reisender.weg:
			strecke -= _welt.werte.nachbarn[von][nach]
			if strecke < 0:
				var gruppe: Array = arten.get_or_add(von + nach, [])
				if LAGEN.has(von) and LAGEN.has(nach) and marke not in gruppe:
					gruppe.append(marke)
					_marschmarke(von, nach, reisender, gruppe.size())
				break
			von = nach


## Die Art eines Trupps, für einen Offizier "offizier" mit seiner Nummer.
func _markenart(reisender: Reisender) -> String:
	if reisender is Offizier:
		return "offizier%d" % (reisender as Offizier).nummer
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
	if LAGEN.has(gewaehlter_ort):
		draw_rect(Rect2(LAGEN[gewaehlter_ort] - FELD / 2, FELD).grow(5), GOLD, false, 3)
	for weg: Array in SimWerte.WEGE:
		var von: String = weg[0]
		var nach: String = weg[1]
		if not LAGEN.has(von) or not LAGEN.has(nach):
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


func _marschmarke(von: String, nach: String, reisender: Reisender, platz: int) -> void:
	var richtung: Vector2 = (LAGEN[nach] - LAGEN[von]).normalized()
	var quer: Vector2 = richtung.orthogonal()
	# Auch an schrägen Wegen bleibt die Reihe in der Lücke zwischen den Orten.
	var achse: Vector2 = Vector2.UP * signf(richtung.x) if richtung.x != 0 else quer
	var mitte: Vector2 = _wegmitte(von, nach)
	var punkt: Vector2 = mitte + achse * 26
	# Auf den kurzen Siedlungswegen stehen beide Richtungen links der Wegzahl.
	if SimWerte.SIEDLUNGEN.has(von) or SimWerte.SIEDLUNGEN.has(nach):
		achse = Vector2.DOWN
		var siedlung: String = von if SimWerte.SIEDLUNGEN.has(von) else nach
		if siedlung in [SimWerte.KIRCHENDORF, SimWerte.MAGIERSCHULE]:
			achse = Vector2.RIGHT * signf(richtung.x)
			punkt = mitte + achse * 24
		else:
			punkt = Vector2(mitte.x - 37 + 11 * signf(richtung.x), lerpf(mitte.y, LAGEN[siedlung].y, 0.5) - 30)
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
func _rueckwegmarke(halt: String, reisender: Reisender, platz: int) -> void:
	var rest: int = reisender.resttage(_welt.werte)
	var marke: TextureButton = _reisemarke("Rueckweg_%s_%s" % [halt, _markenart(reisender)], reisender,
			"Rückweg → %s · noch %s · Ankunft Tag %d" % [halt, "1 Tag" if rest == 1 else "%d Tage" % rest,
			_welt.tag + rest])
	var feld: Vector2 = SIEDLUNG if SimWerte.SIEDLUNGEN.has(halt) else FELD
	marke.position = LAGEN[halt] + Vector2(feld.x / 2 - 4 - 20 * platz, 4 - feld.y / 2)


## Eine wählbare Marke für einen Trupp oder Offizier unterwegs. Der Tooltip nennt ihn und den Text,
## die Marke eines Offiziers zeigt seine Nummer.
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
	else:
		var trupp: Trupp = reisender as Trupp
		marke.texture_normal = bilder[trupp.art]
		marke.tooltip_text = "%s · %s" % [StrategieTeil.ARTEN_NAMEN[trupp.art], text]
		marke.pressed.connect(gewaehlt.emit.bind(trupp.zielort(), trupp))
	add_child(marke)
	return marke
