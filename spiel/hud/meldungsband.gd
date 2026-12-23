extends Label
## Die Meldung oben in der Mitte: Gegner eines Raums, Verstärkung, Räumung,
## Funde mit ihren Zeichen und die Überschrift des Ergebnisses. Funde stehen
## ganz oben zwischen Einsatzstand und Karte, damit sie die Beute und die
## Befreiten im Raum nicht verdecken. Ihre Zeilen zeichnet das Band selbst.

const Zeichen = preload("res://spiel/hud/hudzeichen.gd")
const Band = preload("res://spiel/hud/meldungsband.gd")

enum Art { GEGNER, VERSTAERKUNG, GERAEUMT, FUND, RITUAL, ERGEBNIS }

const FARBEN: Array[Color] = [Color(0.98, 0.86, 0.68), Color(1.0, 0.62, 0.45), Color(0.98, 0.9, 0.74),
		Color(1.0, 0.92, 0.74), Color(0.88, 0.78, 1.0), Color(1.0, 0.88, 0.66)]
const AKZENTE: Array[Color] = [Color(0.9, 0.42, 0.16), Color(1.0, 0.16, 0.06), Color(0.85, 0.7, 0.4),
		Color(1.0, 0.72, 0.28), Color(0.6, 0.36, 1.0), Color(1.0, 0.6, 0.2)]
const FLANKEN: Array[String] = ["gegner", "verstaerkung", "geraeumt", "", "kreis", ""]
const HOEHE: float = 44.0
const OBEN: float = 126.0
const OBEN_FUND: float = 21.0
## Größte und kleinste Schrift. Kleiner wird sie nur, wenn dadurch eine Zeile
## genügt oder die Funde sonst mehr als zwei brauchen.
const FUND_SCHRIFT: Array[int] = [27, 23]
const FUND_ZEILE: float = 34.0
const FUND_ZEICHEN: float = 27.0
## Abstand zwischen zwei Funden und zwischen Text und Rand des Bands.
const FUND_ABSTAND: float = 20.0
const FUND_RAND: float = 32.0
## Zusätzlicher Platz unter Zeichen mit Rangsteinen.
const FUND_STEINE: float = 14.0
const FUND_TRENNER: String = " · "
const FUND_KOPF: String = "Fund: "
## Was mehr zählt als ein Rohstoff, bekommt ein größeres Zeichen, eine eigene
## Farbe und einen kurzen Schein.
const BESONDERE: Dictionary[String, Color] = {"offizier": Color(0.68, 0.93, 1.0), "legende": Color(0.68, 0.93, 1.0)}
const GEGENSTAND := Color(1.0, 0.77, 0.33)
const BESONDERS_GROSS: float = 1.28
const NIEDERLAGE := Color(0.88, 0.45, 0.37)
const EINBLENDEN: float = 0.16
const AUSBLENDEN: float = 0.3
## So lange klingt eine abgelöste Meldung aus. Die neue beginnt, wenn die alte
## kaum noch zu sehen ist.
const ABLOESEN: float = 0.12

var art: Art = Art.GEGNER
## Breiter wird der Text nicht. Lange Funde bekommen eine kleinere Schrift.
var hoechstbreite: float = 920.0
## Der freie Raum für Funde zwischen Einsatzstand und Karte.
var frei_von: float = 0.0
var frei_bis: float = INF
## Hier klingt eine abgelöste Meldung aus.
var nachklang: Band

var _band := ColorRect.new()
var _stoff := ShaderMaterial.new()
## Zeichen und Rang je Fund.
var _funde: Array[Array] = []
## Der Text je Fund und der Platz seiner linken Mitte im Band.
var _fundtexte: PackedStringArray = []
var _fundplaetze: Array[Vector2] = []
var _alter: float = 0.0
var _gezeigt: String = ""


func _init() -> void:
	theme_type_variation = "HudTitel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	offset_top = OBEN
	offset_bottom = OBEN + HOEHE
	_stoff.shader = preload("res://spiel/hud/schleier.gdshader")
	_band.material = _stoff
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band.show_behind_parent = true
	add_child(_band)
	visible = false
	modulate.a = 0.0
	visibility_changed.connect(_loese_ab)


## Nach dem Setzen des Textes.
func beginne(neue_art: Art, funde: Array[Array] = []) -> void:
	_loese_ab()
	_zeige(neue_art, funde)
	if nachklang != null and nachklang.visible:
		_alter = -ABLOESEN * 0.6


## Die sichtbare Meldung klingt an ihrem Platz aus.
func _loese_ab() -> void:
	if nachklang == null or _gezeigt.is_empty() or modulate.a < 0.05:
		return
	nachklang.text = _gezeigt
	nachklang.hoechstbreite = hoechstbreite
	nachklang.frei_von = frei_von
	nachklang.frei_bis = frei_bis
	nachklang.visible = true
	nachklang._zeige(art, _funde)
	nachklang._alter = _alter
	nachklang.modulate.a = modulate.a
	modulate.a = 0.0


func _zeige(neue_art: Art, funde: Array[Array]) -> void:
	_gezeigt = text
	art = neue_art
	_funde = funde
	_alter = 0.0
	modulate.a = 0.0
	theme_type_variation = "HudFund" if art == Art.FUND else ("HudErgebnis" if art == Art.ERGEBNIS else ("HudTitel" if art == Art.RITUAL else "HudRuf"))
	add_theme_color_override("font_color", FARBEN[art])
	_band.visible = art != Art.ERGEBNIS
	_stoff.set_shader_parameter("akzent", AKZENTE[art])
	_stoff.set_shader_parameter("auslauf", 0.62)
	remove_theme_font_size_override("font_size")
	visible_characters = 0 if art == Art.FUND else -1
	offset_top = OBEN_FUND if art == Art.FUND else OBEN
	offset_bottom = offset_top + HOEHE
	_fundtexte = text.trim_prefix(FUND_KOPF).split(FUND_TRENNER)
	var zu_breit: float = textbreite() / hoechstbreite
	if zu_breit > 1.0 and art != Art.FUND:
		add_theme_font_size_override("font_size", floori(get_theme_font_size("font_size") / zu_breit))
	_ordne()
	queue_redraw()


func textbreite() -> float:
	return _breite(text)


## Der Platz der Meldung samt ihren Zeichen.
func bandflaeche() -> Rect2:
	if art == Art.FUND:
		return Rect2(global_position + _band.position, _band.size)
	var halb: float = textbreite() * 0.5 + 48.0
	return Rect2(global_position + Vector2(size.x * 0.5 - halb, -7.0), Vector2(halb * 2.0, _band.size.y))


## Linkes Ende der sichtbaren Meldung samt Zeichen, ohne Meldung weit rechts.
func linker_rand() -> float:
	return bandflaeche().position.x if visible else INF


func _ordne() -> void:
	if art == Art.FUND:
		_ordne_funde()
	else:
		var breite: float = minf(textbreite() + 300.0, size.x)
		_band.position = Vector2((size.x - breite) * 0.5, -7.0)
		_band.size = Vector2(breite, HOEHE + 14.0)
	_stoff.set_shader_parameter("groesse", _band.size)


## Verteilt die Funde auf möglichst wenige, möglichst gleich lange Zeilen.
func _ordne_funde() -> void:
	var grenze: float = minf(frei_bis, size.x) - frei_von - FUND_RAND * 2.0
	var breiten: Array[float] = []
	var zeilen: Array[PackedInt32Array] = []
	for hoechstens: int in [1, 2]:
		for groesse: int in range(FUND_SCHRIFT[0], FUND_SCHRIFT[1] - 1, -1):
			add_theme_font_size_override("font_size", groesse)
			breiten.clear()
			for i: int in _fundtexte.size():
				breiten.append(_breite(_fundtexte[i]) + _zeichenbreite(i) + 7.0 + (_breite(FUND_KOPF) if i == 0 else 0.0))
			zeilen = _umbrich(breiten, grenze)
			if zeilen.size() <= hoechstens:
				break
		if zeilen.size() <= hoechstens:
			break
	# Bei einem Fund je Zeile kann eine kleinere Breite nichts mehr ändern.
	while zeilen.size() > 1 and zeilen.size() < breiten.size() and _umbrich(breiten, grenze - 10.0).size() == zeilen.size():
		grenze -= 10.0
		zeilen = _umbrich(breiten, grenze)
	var laengste: float = 0.0
	var plaetze: Array[Vector2] = []
	for nr: int in zeilen.size():
		var lang: float = FUND_ABSTAND * (zeilen[nr].size() - 1)
		for i: int in zeilen[nr]:
			lang += breiten[i]
		laengste = maxf(laengste, lang)
		var x: float = -lang * 0.5
		for i: int in zeilen[nr]:
			plaetze.append(Vector2(x, 13.0 + FUND_ZEILE * (nr + 0.5)))
			x += breiten[i] + FUND_ABSTAND
	var breite: float = laengste + FUND_RAND * 2.0
	# In der Mitte des freien Raums, nicht des Bildes: Die Befreiten stehen links
	# an der oberen Wand.
	var mitte: float = (frei_von + minf(frei_bis, size.x)) * 0.5
	var steine: bool = _funde.any(func(fund: Array) -> bool: return not Fundzeichen.FARBEN.has(fund[0]))
	_band.position = Vector2(mitte - breite * 0.5, -7.0)
	_band.size = Vector2(breite, FUND_ZEILE * zeilen.size() + 26.0 + (FUND_STEINE if steine else 0.0))
	_stoff.set_shader_parameter("auslauf", laengste / breite)
	for i: int in plaetze.size():
		plaetze[i] += Vector2(mitte, _band.position.y)
	if plaetze != _fundplaetze:
		_fundplaetze = plaetze
		queue_redraw()


func _umbrich(breiten: Array[float], grenze: float) -> Array[PackedInt32Array]:
	var zeilen: Array[PackedInt32Array] = []
	var lang: float = INF
	for i: int in breiten.size():
		lang += FUND_ABSTAND + breiten[i]
		if lang > grenze:
			zeilen.append(PackedInt32Array())
			lang = breiten[i]
		zeilen[-1].append(i)
	return zeilen


func _breite(zeile: String) -> float:
	return get_theme_font("font").get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size("font_size")).x


## `rest` ist die Restzeit der Meldung, `wartet` die Zeit, die sie noch
## verborgen bleibt.
func aktualisiere(echt: float, rest: float, wartet: float) -> void:
	if nachklang != null and nachklang.visible:
		nachklang.modulate.a = move_toward(nachklang.modulate.a, 0.0, echt / ABLOESEN)
		nachklang.visible = nachklang.modulate.a > 0.0
	if not visible or wartet > 0.0:
		modulate.a = 0.0
		return
	_alter += echt
	modulate.a = smoothstep(0.0, EINBLENDEN, _alter) * smoothstep(0.0, AUSBLENDEN, rest)
	_stoff.set_shader_parameter("frisch", exp(-_alter * 3.2))
	if art != Art.ERGEBNIS:
		_ordne()
		if _alter < 2.2:
			queue_redraw()


func _draw() -> void:
	var mitte := Vector2(size.x * 0.5, HOEHE * 0.5)
	var flanke: String = FLANKEN[art]
	if not flanke.is_empty():
		for seite: float in [-1.0, 1.0]:
			Zeichen.zeichne(self, flanke, mitte + Vector2(seite * (textbreite() * 0.5 + 32.0), -3.0), 25.0, FARBEN[art],
					0, seite if art == Art.VERSTAERKUNG else 1.0)
	for i: int in _funde.size():
		var ort: Vector2 = _fundplaetze[i]
		if i == 0:
			_schreibe(ort, FUND_KOPF)
			ort.x += _breite(FUND_KOPF)
		# Die Zeichen setzen sich nacheinander, der Schein folgt.
		var da: float = clampf((_alter - 0.08 * i) / 0.22, 0.0, 1.0)
		var gross: float = _zeichenbreite(i)
		var schein: float = 0.0 if gross == FUND_ZEICHEN or da < 1.0 else exp(-(_alter - 0.08 * i - 0.22) * 2.6)
		_schreibe(ort + Vector2(gross + 7.0, 0.0), _fundtexte[i], _fundfarbe(i), schein)
		if da > 0.0:
			var art_fund: String = _funde[i][0]
			var rang: int = _funde[i][1]
			Zeichen.zeichne(self, art_fund, ort + Vector2(gross * 0.5, 0.0), gross * (1.0 + 0.6 * (1.0 - da) + 0.12 * schein), Color(1.0, 1.0, 1.0, da), rang)


func _ist_gegenstand(i: int) -> bool:
	return i < _funde.size() and not Fundzeichen.FARBEN.has(_funde[i][0])


func _fundfarbe(i: int) -> Color:
	return GEGENSTAND if _ist_gegenstand(i) else BESONDERE.get(_funde[i][0], FARBEN[Art.FUND])


func _zeichenbreite(i: int) -> float:
	var besonders: bool = _ist_gegenstand(i) or (i < _funde.size() and BESONDERE.has(_funde[i][0]))
	return FUND_ZEICHEN * (BESONDERS_GROSS if besonders else 1.0)


## `schein` legt von 1 bis 0 ein Leuchten um die Schrift.
func _schreibe(ort: Vector2, zeile: String, farbe: Color = FARBEN[Art.FUND], schein: float = 0.0) -> void:
	var schrift: Font = get_theme_font("font")
	var groesse: int = get_theme_font_size("font_size")
	var fuss: Vector2 = ort + Vector2(0.0, (schrift.get_ascent(groesse) - schrift.get_descent(groesse)) * 0.5)
	if schein > 0.01:
		for weit: int in [24, 18, 13]:
			draw_string_outline(schrift, fuss, zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, weit, Color(farbe, 0.13 * schein))
	draw_string_outline(schrift, fuss, zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, get_theme_constant("outline_size"), get_theme_color("font_outline_color"))
	draw_string(schrift, fuss, zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe.lerp(Color.WHITE, 0.75 * schein))
