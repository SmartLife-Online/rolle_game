extends Control
## Der gezeichnete Inhalt der Hinweistafel: Platte, Wappen, Zeilen und im
## Ritual der Balken. Wechselt der Anlass, klingt das alte Blatt aus, während
## das neue schon erscheint.

const Platte = preload("res://spiel/hud/platte.gd")
const Zeichen = preload("res://spiel/hud/hudzeichen.gd")
const Vorrat = preload("res://spiel/hud/vorratsbalken.gd")

enum Art { ANGEBOT, RITUAL, WEITER, ERFOLG, TOD, RUECKRUF, WELTENDE, FEHLER }

## So beginnt eine Zeile, die eine Taste nennt.
const TASTEN: Array[String] = ["F – ", "R: ", "Eingabetaste: "]
const AKZENTE: Array[Color] = [Color(0.6, 0.36, 1.0), Color(0.6, 0.36, 1.0), Color(1.0, 0.7, 0.26), Color(1.0, 0.7, 0.26),
		Color(0.85, 0.05, 0.03), Color(1.0, 0.36, 0.08), Color(0.5, 0.42, 0.4), Color(1.0, 0.5, 0.12)]
const RUHT := Color(1.0, 0.45, 0.1)
## Platz über den Zeilen des Ergebnisses für Wappen und Überschrift.
const KOPF: float = 82.0
const ERGEBNIS_RAND := Vector2(46.0, 30.0)
const TEXTBREITE: float = 860.0
const BALKEN := Vector2(372.0, 38.0)
## Ablauf des Ergebnisses in Sekunden: Das Siegel schlägt ein, die Überschrift
## folgt, dann die Zeilen nacheinander.
const SIEGEL: float = 0.2
const TITEL: float = 0.16
const ZEILEN_AB: float = 0.38
const ZEILEN_TAKT: float = 0.18
const ZEILE_DAUER: float = 0.24

var art: Art
## Zeichen je Zeile des Ergebnisses. Weitere Zeilen ohne Taste sind Nachweise.
var zeichen: PackedStringArray
## Nachweise zum Ergebnis, etwa zur Musik. Sie stehen nicht auf dem Blatt.
var nachweis: String = ""
## Abstand der Platte vom Inhalt.
var rand := Vector2(30.0, 16.0)

var _platte := Platte.new(0.5, 0.86)
## Nur im Ergebnis.
var _wappen: ColorRect
## Nur im Ritual.
var _balken: Vorrat
var _zahl: Label
var _zeilen: Array[Zeile] = []
## Zeit seit Beginn des Ergebnisses. Ein Fehler steht sofort ganz da.
var _zeit: float = INF
var _draussen: float = 0.0
var _haelt: float = 0.0
var _klingt: float = 1.0
var _klingt_von: float = 1.0
var _klingt_ab: float = 0.0


class Zeile:
	var text: String
	var taste: String = ""
	var zeichen: String = ""
	var groesse: int = 18
	var farbe := Color(0.95, 0.89, 0.79)
	var y: float = 0.0
	var breite: float = 0.0
	var hoehe: float = 0.0


func _init(neue_art: Art, neue_zeichen: PackedStringArray = []) -> void:
	art = neue_art
	zeichen = neue_zeichen
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_platte)
	_platte.setze("akzent", AKZENTE[art])
	_platte.setze("glut", 0.8 if ist_ergebnis() else 0.5)
	_platte.setze("deckung", 0.93 if ist_ergebnis() else 0.86)
	if ist_ergebnis():
		rand = ERGEBNIS_RAND
		_wappen = ColorRect.new()
		_wappen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_wappen.size = Vector2(132.0, 132.0)
		var stoff := ShaderMaterial.new()
		stoff.shader = preload("res://spiel/hud/wappen.gdshader")
		stoff.set_shader_parameter("art", art - Art.ERFOLG)
		_wappen.material = stoff
		add_child(_wappen)
	if art == Art.RITUAL:
		rand = Vector2(24.0, 11.0)
		_balken = Vorrat.new(Vorrat.Art.RITUAL, 0, BALKEN)
		_balken.value = 0.0
		add_child(_balken)
		_zahl = Label.new()
		_zahl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_zahl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_zahl.add_theme_font_size_override("font_size", 19)
		_zahl.add_theme_constant_override("outline_size", 8)
		_zahl.set_anchors_preset(Control.PRESET_FULL_RECT)
		_balken.add_child(_zahl)


func ist_ergebnis() -> bool:
	return art >= Art.ERFOLG


## Setzt die Zeilen und die Größe des Blatts.
func lies(text: String) -> void:
	_zeilen.clear()
	nachweis = ""
	var y: float = 0.0
	var breite: float = 460.0 if ist_ergebnis() else 0.0
	if art == Art.RITUAL:
		# „Rückkehr-Ritual: … · 3 von 41 Sekunden · in den Kreis!“: Die Zahl steht im Balken.
		var teile: PackedStringArray = text.split(" · ")
		_zahl.text = teile[1]
		teile.remove_at(1)
		text = " · ".join(teile)
		breite = BALKEN.x
	for inhalt: String in text.split("\n"):
		var zeile: Zeile = _neue_zeile(inhalt, _zeilen.size())
		if ist_ergebnis() and zeile.zeichen.is_empty() and zeile.taste.is_empty():
			nachweis += inhalt + "\n"
			continue
		if not zeile.taste.is_empty() and not _zeilen.is_empty():
			y += 12.0 if ist_ergebnis() else 4.0
		zeile.y = y
		y += zeile.hoehe + (12.0 if ist_ergebnis() else 5.0)
		breite = maxf(breite, zeile.breite)
		_zeilen.append(zeile)
	y -= 12.0 if ist_ergebnis() else 5.0
	if art == Art.RITUAL:
		_balken.position = Vector2((breite - BALKEN.x) * 0.5, y + 1.0)
		y += BALKEN.y
	size = Vector2(breite, y)
	var kopf: float = KOPF if ist_ergebnis() else 0.0
	_platte.position = Vector2(-rand.x, -rand.y - kopf)
	_platte.size = Vector2(breite, y + kopf) + rand * 2.0
	if ist_ergebnis():
		_wappen.position = Vector2((breite - _wappen.size.x) * 0.5, _platte.position.y - _wappen.size.y * 0.62)
	queue_redraw()


func _neue_zeile(inhalt: String, nr: int) -> Zeile:
	var zeile := Zeile.new()
	zeile.text = inhalt
	for anfang: String in TASTEN:
		if inhalt.begins_with(anfang):
			zeile.taste = anfang.trim_suffix(" – ").trim_suffix(": ")
			zeile.text = inhalt.trim_prefix(anfang)
	if ist_ergebnis():
		zeile.zeichen = zeichen[nr] if nr < zeichen.size() else ""
		zeile.groesse = 19
	elif art == Art.ANGEBOT and zeile.taste.is_empty():
		zeile.groesse = 16
		zeile.farbe = Color(0.82, 0.76, 0.67)
	elif art == Art.WEITER and zeile.taste.is_empty():
		# Hier steht nur ein Fehler beim Sichern oder beim Weltbericht.
		zeile.zeichen = "fehler"
		zeile.farbe = Color(1.0, 0.7, 0.42)
	else:
		zeile.groesse = 17 if art == Art.RITUAL else 19
	var mass: Vector2 = get_theme_font("font").get_multiline_string_size(zeile.text, HORIZONTAL_ALIGNMENT_LEFT, TEXTBREITE, zeile.groesse)
	zeile.breite = mass.x + _vorlauf(zeile)
	zeile.hoehe = maxf(mass.y, 24.0)
	return zeile


func zeige_ergebnis(zeit: float) -> void:
	if art == Art.FEHLER or _zeit == zeit:
		return
	_zeit = zeit
	var ein: float = clampf(zeit / SIEGEL, 0.0, 1.0)
	_wappen.pivot_offset = _wappen.size * 0.5
	_wappen.scale = Vector2.ONE * (1.0 + 0.55 * (1.0 - ein * ein * ein))
	_wappen.modulate.a = smoothstep(0.0, 0.6, ein)
	var stoff: ShaderMaterial = _wappen.material
	stoff.set_shader_parameter("schlag", exp(-(zeit - SIEGEL) * 4.5) if ein == 1.0 else 0.0)
	queue_redraw()


func titel() -> float:
	return smoothstep(TITEL, TITEL + 0.2, _zeit)


## Wie weit eine Zeile des Ergebnisses schon da ist.
func _da(nr: int) -> float:
	return clampf((_zeit - ZEILEN_AB - ZEILEN_TAKT * nr) / ZEILE_DAUER, 0.0, 1.0)


## Der Stand des Rituals. Außerhalb des Kreises ruht der Balken.
func zeige_ritual(echt: float, anteil: float, im_kreis: bool) -> void:
	_draussen = move_toward(_draussen, 0.0 if im_kreis else 1.0, echt * 5.0)
	_balken.value = anteil * 100.0
	_balken.setze("ruht", _draussen)
	_balken.aktualisiere(echt)
	_platte.setze("akzent", AKZENTE[art].lerp(RUHT, _draussen))
	queue_redraw()


## Das Blatt ist abgelöst und verschwindet. Ein gehaltenes Ritual bleibt noch
## einen Augenblick voll im Bild.
func klinge_aus(geschafft: bool) -> void:
	_klingt_von = modulate.a
	_klingt_ab = position.y
	if geschafft:
		_haelt = 0.22
		_balken.value = 100.0
		_balken.aktualisiere(0.0)
		_zahl.text = "%s von %s" % [_zahl.text.get_slice(" von ", 1).get_slice(" ", 0), _zahl.text.get_slice(" von ", 1)]


## Liefert false, sobald das Blatt verschwunden ist.
func laufe_aus(echt: float) -> bool:
	_haelt -= echt
	if _haelt <= 0.0:
		_klingt = maxf(0.0, _klingt - echt / 0.24)
	modulate.a = _klingt_von * smoothstep(0.0, 1.0, _klingt)
	if art == Art.RITUAL:
		position.y = _klingt_ab - 14.0 * (1.0 - _klingt)
	return _klingt > 0.0


func _vorlauf(zeile: Zeile) -> float:
	if not zeile.taste.is_empty():
		return _kappe(zeile.taste) + 10.0
	return 36.0 if not zeile.zeichen.is_empty() else 0.0


func _kappe(taste: String) -> float:
	return maxf(26.0, get_theme_font("font").get_string_size(taste, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 16.0)


func _draw() -> void:
	var schrift: Font = get_theme_font("font")
	# Die Zeilen des Ergebnisses stehen bündig untereinander.
	var block: float = 0.0
	for zeile: Zeile in _zeilen:
		block = maxf(block, zeile.breite)
	for zeile: Zeile in _zeilen:
		var x: float = (size.x - (block if ist_ergebnis() and zeile.taste.is_empty() else zeile.breite)) * 0.5
		var da: float = _da(_zeilen.find(zeile))
		if da <= 0.0:
			continue
		# Jede Zeile leuchtet kurz auf, während sie erscheint.
		var farbe := Color(zeile.farbe.lerp(Color.WHITE, 0.8 * (1.0 - da)), da)
		if art == Art.RITUAL:
			farbe = Color(0.92, 0.86, 1.0).lerp(Color(1.0, 0.76, 0.42), _draussen)
		if not zeile.taste.is_empty():
			var feld := Rect2(x, zeile.y, _kappe(zeile.taste), 25.0)
			draw_style_box(get_theme_stylebox("normal", "HudTaste"), feld)
			var masse: Vector2 = schrift.get_string_size(zeile.taste, HORIZONTAL_ALIGNMENT_LEFT, -1, 17)
			draw_string(schrift, Vector2(feld.get_center().x - masse.x * 0.5, zeile.y + 17.0), zeile.taste, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1.0, 0.93, 0.79))
		elif not zeile.zeichen.is_empty():
			Zeichen.zeichne(self, zeile.zeichen, Vector2(x + 12.0, zeile.y + 12.0), 23.0 * (1.0 + 0.5 * (1.0 - da)), Color(1.0, 0.8, 0.5, da))
		var ort := Vector2(x + _vorlauf(zeile), zeile.y + zeile.groesse * 0.95)
		draw_multiline_string_outline(schrift, ort, zeile.text, HORIZONTAL_ALIGNMENT_LEFT, TEXTBREITE, zeile.groesse, -1, 4, Color(0.02, 0.012, 0.012, 0.92 * da))
		draw_multiline_string(schrift, ort, zeile.text, HORIZONTAL_ALIGNMENT_LEFT, TEXTBREITE, zeile.groesse, -1, farbe)
