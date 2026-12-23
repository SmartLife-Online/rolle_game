extends Label
## Einsatzstand und getragene Beute oben links. Der Text ist die Statuszeile
## aus HoellenEinsatz._info_text(), Einträge durch drei Leerzeichen getrennt.
## Diese Tafel setzt jeden Eintrag mit seinem Zeichen in Zeilen. Der Text des
## Labels selbst wird deshalb nicht noch einmal gezeichnet.

const Platte = preload("res://spiel/hud/platte.gd")
const Zeichen = preload("res://spiel/hud/hudzeichen.gd")

## Eintrag mit Wert → Zeile. Der Kamerad steht mit seinem Namen allein. Was in der
## zweiten Zeile nicht mehr neben die Beute passt, beginnt die dritte.
const ZEILEN: Dictionary[String, int] = {
	"Reihe": 0, "Geräumt": 0, "Zeit": 0, "Aufmerksamkeit": 0, "Energie": 1, "Erz": 1, "Funde": 1, "Befreite": 1, "Offizier": 1,
}
const ZEICHEN: Dictionary[String, String] = {
	"Reihe": "reihe", "Geräumt": "geraeumt", "Zeit": "zeit", "Aufmerksamkeit": "aufmerksamkeit",
	"Energie": "energie", "Erz": "erz", "Funde": "funde", "Befreite": "gefangene", "Offizier": "offizier",
}
const ZEILENHOEHE: float = 29.0
const RAND := Vector2(28.0, 14.0)
## Höhe der Tafel mit zwei Zeilen. Die dritte hängt als eigenes, kurzes Schild
## darunter, damit daneben der Raum frei bleibt.
const HAUPTTAFEL: float = 82.0
const ANHANG: float = 15.0
const AUFLEUCHTEN: float = 1.1
const WACHSEN: float = 0.2
const ZEILE_VOLL: float = 490.0
## Diese Einträge ändern sich mit jedem Raum und leuchten nicht auf.
const STILL: Array[String] = ["Reihe", "Geräumt", "Zeit"]

var _platte := Platte.new(0.12, 0.88)
var _anhang := Platte.new(0.12, 0.88, 0.0)
var _gezeigt: String = ""
var _eintraege: Array[PackedStringArray] = []
var _frisch: Dictionary[String, float] = {}
var _schein := GradientTexture2D.new()
## Die Größe, zu der die Tafel gerade wächst.
var _ziel := Vector2.ZERO
var _deckung: float = 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible_characters = 0
	# Der ungezeichnete Text soll die Tafel nicht verbreitern.
	add_theme_font_size_override("font_size", 1)
	add_child(_anhang)
	add_child(_platte)
	resized.connect(_ordne_platten)
	var verlauf := Gradient.new()
	verlauf.set_color(0, Color.WHITE)
	verlauf.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	_schein.gradient = verlauf
	_schein.fill = GradientTexture2D.FILL_RADIAL
	_schein.fill_from = Vector2(0.5, 0.5)
	_schein.fill_to = Vector2(1.0, 0.5)


func aktualisiere(echt: float) -> void:
	if text != _gezeigt:
		_lies()
	if size != _ziel:
		size = size.move_toward(_ziel, ZEILENHOEHE * echt / WACHSEN)
		queue_redraw()
	if not _frisch.is_empty():
		for name_wert: String in _frisch.keys():
			_frisch[name_wert] -= echt / AUFLEUCHTEN
			if _frisch[name_wert] <= 0.0:
				_frisch.erase(name_wert)
		queue_redraw()


## Der Fund ist beim Helden angekommen: Sein Eintrag leuchtet auf.
func leuchte(name_wert: String) -> void:
	_frisch[name_wert] = 1.0


func _lies() -> void:
	var vorher: Dictionary[String, String] = {}
	for eintrag: PackedStringArray in _eintraege:
		vorher[eintrag[0]] = eintrag[1]
	_eintraege.clear()
	for teil: String in text.split("   ", false):
		var worte: PackedStringArray = teil.split(" ", true, 1)
		_eintraege.append(worte if ZEILEN.has(worte[0]) else PackedStringArray([teil, ""]))
	for eintrag: PackedStringArray in _eintraege:
		if not _gezeigt.is_empty() and not eintrag[0] in STILL and vorher.get(eintrag[0], "-") != eintrag[1]:
			leuchte(eintrag[0])
	_gezeigt = text
	var breite: float = 0.0
	var zeilen: int = 0
	for platz: Rect2 in _plaetze():
		breite = maxf(breite, platz.end.x)
		var zeile: int = floori(platz.position.y / ZEILENHOEHE)
		zeilen = maxi(zeilen, zeile + 1)
		if zeile == 2:
			_anhang.size.x = platz.end.x + RAND.x * 2.0
	# Die Tafel wächst mit, wird aber nicht mit jeder Ziffer schmaler.
	_ziel = Vector2(maxf(_ziel.x, ceilf((breite + RAND.x * 2.0) / 12.0) * 12.0), RAND.y * 2.0 + zeilen * ZEILENHOEHE - 4.0 + (ANHANG - 6.0 if zeilen == 3 else 0.0))
	if size.y < ZEILENHOEHE:
		size = _ziel
	queue_redraw()


## Der belegte Platz. Neben dem kurzen Schild ist der Raum frei.
func flaechen() -> Array[Rect2]:
	var belegt: Array[Rect2] = [_platte.get_global_rect()]
	if _anhang.visible:
		belegt.append(_anhang.get_global_rect())
	return belegt


func _ordne_platten() -> void:
	_platte.size = Vector2(size.x, minf(size.y, HAUPTTAFEL))
	_anhang.visible = size.y > HAUPTTAFEL + 4.0
	_anhang.position.y = HAUPTTAFEL - 5.0
	_anhang.size.y = size.y - _anhang.position.y


func _plaetze() -> Array[Rect2]:
	var schrift: Font = get_theme_font("font")
	var x: Dictionary[int, float] = {}
	var plaetze: Array[Rect2] = []
	for eintrag: PackedStringArray in _eintraege:
		var zeile: int = ZEILEN.get(eintrag[0], 1)
		var breite: float = 27.0 + schrift.get_string_size(eintrag[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		if not eintrag[1].is_empty():
			breite += 6.0 + schrift.get_string_size(eintrag[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		if zeile == 1 and (x.has(2) or x.get(1, 0.0) + breite > ZEILE_VOLL):
			zeile = 2
		plaetze.append(Rect2(x.get(zeile, 0.0), zeile * ZEILENHOEHE + (ANHANG if zeile == 2 else 0.0), breite, ZEILENHOEHE))
		x[zeile] = x.get(zeile, 0.0) + breite + 18.0
	return plaetze


func _draw() -> void:
	var schrift: Font = get_theme_font("font")
	var plaetze: Array[Rect2] = _plaetze()
	for i: int in _eintraege.size():
		var eintrag: PackedStringArray = _eintraege[i]
		var frisch: float = clampf(_frisch.get(eintrag[0], 0.0), 0.0, 1.0)
		var ort: Vector2 = RAND + plaetze[i].position + Vector2(0.0, 11.0)
		# Eine neue Zeile erscheint, während die Tafel für sie wächst.
		_deckung = clampf((size.y - plaetze[i].position.y - 38.0) / 7.0, 0.0, 1.0)
		if frisch > 0.0:
			var feld := Rect2(RAND + plaetze[i].position + Vector2(0.0, -3.0), Vector2(plaetze[i].size.x, 28.0))
			draw_texture_rect(_schein, feld, false, Color(1.0, 0.62, 0.24, 0.5 * frisch * _deckung))
		var art: String = ZEICHEN.get(eintrag[0], "legende")
		Zeichen.zeichne(self, art, ort + Vector2(10.0, 0.0), 19.0 + 5.0 * sin(frisch * PI), Color(0.86, 0.72, 0.5, _deckung))
		var leise: bool = not eintrag[1].is_empty()
		var x: float = ort.x + 27.0
		_schreibe(schrift, Vector2(x, ort.y + 6.0), eintrag[0], 16, Color(0.78, 0.71, 0.61) if leise else Color(0.97, 0.91, 0.8))
		if leise:
			x += 6.0 + schrift.get_string_size(eintrag[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			_schreibe(schrift, Vector2(x, ort.y + 7.0), eintrag[1], 19, Color(0.99, 0.94, 0.84).lerp(Color(1.0, 0.8, 0.36), frisch))


func _schreibe(schrift: Font, ort: Vector2, zeile: String, groesse: int, farbe: Color) -> void:
	draw_string_outline(schrift, ort, zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, 4, Color(0.02, 0.012, 0.012, 0.92 * _deckung))
	draw_string(schrift, ort, zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, Color(farbe, farbe.a * _deckung))
