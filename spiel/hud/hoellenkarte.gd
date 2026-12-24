extends CanvasLayer
## Dieselbe Karte am Thron und im Einsatz. Nur der sichtbare Ausschnitt wird
## gezeichnet, ungesehene Räume werden dafür nicht erzeugt.

const Platte = preload("res://spiel/hud/platte.gd")
const FERN := Vector2(90, 84)
const NAH := Vector2(216, 168)
const GOLD := Color("ffdb91")

var neue_kampf_werte: Callable
var _basis: StrategieTeil
var _einsatz: HoellenEinsatz
var _karte: Raumkarte
var _vorrat: bool
var _fokus: Vector2i
var _umfang: Vector2i
var _feld: Vector2
var _versatz: Vector2
var _titel := Label.new()
var _netz := Control.new()


func _ready() -> void:
	_basis = get_parent() as StrategieTeil
	_einsatz = get_parent() as HoellenEinsatz
	name = "Hoellenkarte"
	layer = 4
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var grund := ColorRect.new()
	grund.color = Color(0.01, 0.008, 0.01, 0.28 if _einsatz != null else 0.72)
	if _einsatz != null:
		grund.theme = preload("res://spiel/hud/hud_thema.tres")
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	if _einsatz != null:
		mitte.offset_right = -450.0 # Platz für die kleine Karte
	grund.add_child(mitte)
	var tafel := Control.new()
	tafel.custom_minimum_size = Vector2(1120, 832)
	mitte.add_child(tafel)
	var platte := Platte.new(0.36, 0.99)
	platte.set_anchors_preset(Control.PRESET_FULL_RECT)
	tafel.add_child(platte)
	_titel.theme_type_variation = &"HudErgebnis" if _einsatz != null else &"Ueberschrift"
	if _basis != null:
		_titel.add_theme_font_size_override("font_size", 32)
	_titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titel.position = Vector2(20, 15)
	_titel.size.x = 1080
	tafel.add_child(_titel)
	_netz.position = Vector2(20, 72)
	_netz.size = Vector2(1080, 672)
	_netz.clip_contents = true
	_netz.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_netz.draw.connect(_zeichne)
	_netz.gui_input.connect(_maus)
	tafel.add_child(_netz)
	var hilfe := Label.new()
	hilfe.position = Vector2(20, 752)
	hilfe.size.x = 1080
	hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hilfe.add_theme_font_size_override("font_size", 18)
	hilfe.text = "E  Erz      G  Gefangene      O  Offizier      A  Alvar      F  Ausrüstung      ?  Unbekannt\n" \
			+ "Ziehen oder Pfeiltasten zum Verschieben     ·     Mausrad oder Tab zum Zoomen     ·     M oder Esc zum Schließen"
	tafel.add_child(hilfe)


func oeffne() -> void:
	if get_tree().paused:
		return
	var welt: Welt
	if _einsatz != null:
		if _einsatz.phase == HoellenEinsatz.Phase.ENDE:
			return
		welt = _einsatz.welt
		_karte = _einsatz.karte
		_fokus = _einsatz.platz
		_einsatz.hud.karte.modulate.a = 1.0
		_vorrat = _einsatz.gefangene_zu_beginn > _einsatz._vergeben
	else:
		if not _basis.is_visible_in_tree() or not _basis.welt.ende.is_empty():
			return
		welt = _basis.welt
		var werte: KampfWerte = neue_kampf_werte.call() if neue_kampf_werte.is_valid() else KampfWerte.new()
		_karte = Raumkarte.new(werte, welt.werte, welt.hoelle.stockwerk, welt.seed_wert, welt.hoelle)
		_fokus = _karte.start
		if welt.hoelle.pforte != Vector3i.ZERO:
			_fokus = Vector2i(welt.hoelle.pforte.x, welt.hoelle.pforte.y)
		_vorrat = welt.befreibare() > 0
	_umfang = Vector2i(welt.werte.hoelle_spalten, welt.werte.hoelle_reihen)
	_titel.text = "Höllenkarte   ·   Stockwerk %d" % _karte.stockwerk
	if _einsatz != null:
		_titel.text += "   ·   Pause"
	_zoom(_einsatz != null)
	show()
	get_tree().paused = true


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false


func _input(ereignis: InputEvent) -> void:
	if not ereignis is InputEventKey:
		return
	var taste := ereignis as InputEventKey
	if not taste.pressed:
		return
	if not visible:
		if taste.keycode == KEY_M and not taste.echo:
			oeffne()
			if visible:
				get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	match taste.keycode:
		KEY_M, KEY_ESCAPE:
			if not taste.echo:
				hide()
				if _einsatz != null:
					_einsatz.hud.halte_kampf_frei(0.0)
				get_tree().paused = false
		KEY_TAB:
			if not taste.echo:
				_zoom(_feld == FERN)
		KEY_LEFT: _verschiebe(Vector2.RIGHT * _feld.x)
		KEY_RIGHT: _verschiebe(Vector2.LEFT * _feld.x)
		KEY_UP: _verschiebe(Vector2.DOWN * _feld.y)
		KEY_DOWN: _verschiebe(Vector2.UP * _feld.y)


func _maus(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion:
		var zug := ereignis as InputEventMouseMotion
		if zug.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_verschiebe(zug.relative)
	elif ereignis is InputEventMouseButton:
		var taste := ereignis as InputEventMouseButton
		if not taste.pressed and taste.button_index == MOUSE_BUTTON_LEFT:
			_verschiebe(_versatz.snapped(_feld) - _versatz)
		if taste.pressed and taste.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_zoom(taste.button_index == MOUSE_BUTTON_WHEEL_UP)


func _zoom(nah: bool) -> void:
	_feld = NAH if nah else FERN
	var mitte := Vector2(_fokus.x + 0.5, _umfang.y - _fokus.y - 0.5)
	_versatz = (_netz.size * 0.5 - mitte * _feld).snapped(_feld)
	_verschiebe(Vector2.ZERO)


func _verschiebe(weg: Vector2) -> void:
	var rand: Vector2 = _netz.size - Vector2(_umfang) * _feld
	var mitte: Vector2 = rand.max(Vector2.ZERO) * 0.5
	_versatz = (_versatz + weg).clamp(rand.min(mitte), mitte)
	_netz.queue_redraw()


func _zeichne() -> void:
	var links := Vector2i(-_versatz / _feld).max(Vector2i.ZERO)
	var ende := Vector2i(((_netz.size - _versatz) / _feld).ceil()).min(_umfang)
	for y in range(links.y, ende.y):
		for x in range(links.x, ende.x):
			var ort := Vector2i(x, _umfang.y - 1 - y)
			var feld := Rect2(_versatz + Vector2(x, y) * _feld, _feld)
			_zeichne_raum(ort, feld.grow(-3))


func _zeichne_raum(ort: Vector2i, feld: Rect2) -> void:
	var held: bool = _einsatz != null and ort == _fokus
	var zeilen: PackedStringArray = []
	if held:
		zeilen.append("Held")
	if ort == _karte.start:
		zeilen.append("Eingang")
	if ort == _karte.abstieg:
		zeilen.append("Abstieg")
	if _karte.ist_pforte(ort):
		zeilen.append("Pforte")
	var bekannt: bool = _karte.bekannt(ort)
	var grund := Color("211e22")
	if bekannt:
		var raum: Raumkarte.Raum = _karte.raum(ort)
		if raum.geraeumt:
			grund = Color("203836")
			zeilen.append("geräumt")
		else:
			grund = Color("492b24")
			zeilen.append("Kampf" if held else "gesehen")
			var funde: PackedStringArray = _karte.sichtbare_funde(ort, _vorrat, _feld == FERN)
			if _feld == NAH:
				zeilen.append_array("\n".join(funde).split("\n", false))
			elif not funde.is_empty():
				zeilen.append(" ".join(funde))
	elif zeilen.is_empty():
		zeilen.append("?")
	_netz.draw_rect(feld, grund)
	var tor: bool = ort in [_karte.start, _karte.abstieg] or _karte.ist_pforte(ort)
	var farbe: Color = GOLD if held or tor else (Color("f4e4cc") if bekannt else Color("908788"))
	_netz.draw_rect(feld, GOLD if held else (Color("bf8450") if tor else grund.lightened(0.17)), false, 4 if held else 1)
	var schrift: Font = _netz.get_theme_default_font()
	var hoehe: int = 19 if _feld == NAH else 17
	var punkt := feld.position + Vector2(0, (feld.size.y - zeilen.size() * hoehe) * 0.5 + hoehe * 0.8)
	for zeile: String in zeilen:
		_netz.draw_string(schrift, punkt, zeile, HORIZONTAL_ALIGNMENT_CENTER, feld.size.x, hoehe - 2, farbe)
		punkt.y += hoehe
