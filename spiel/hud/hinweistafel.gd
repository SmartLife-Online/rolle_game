extends Label
## Die Tafel für Hinweise: das Angebot im geräumten Raum, der Stand des
## Rituals, das Ergebnis, der Weg zurück zur Basis und Fehler. Dieses Label
## trägt Text, Platz und Anlass. Das Aussehen zeichnet das Tafelblatt, der Text
## selbst wird deshalb nicht noch einmal gezeichnet.

const Blatt = preload("res://spiel/hud/tafelblatt.gd")
const Art = Blatt.Art

## Die Tafel des Ergebnisses liegt über dem Helden und deckt ihn ganz ab. Ihre
## Mitte bleibt in diesem Teil des Bildes.
const ERGEBNIS_VON: float = 0.42
const ERGEBNIS_BIS: float = 0.62
## Platz für Wappen und Überschrift über den Zeilen.
const OBEN_IN_HALLE: float = 200.0
## Der Weg zur Basis wartet, bis die Fähigkeitenleiste verschwunden ist.
const WEITER_SPAETER: float = 0.45

## Abstand der Tafel vom unteren Rand beim Angebot.
var unten: float = 150.0
## Oberkante der Ritualtafel und der freie Raum links und rechts von ihr.
var oben: float = 16.0
var frei_von: float = 0.0
var frei_bis: float = INF
## Höhe des Helden im Bild. Ohne Helden liegt das Ergebnis in der Bildmitte.
var held_hoehe: float = -1.0
## So viele Sekunden gehört das Bild der Szene am Ende, bevor das Ergebnis
## erscheint.
var szene: float = 0.0
## In der Thronhalle liegt das Ergebnis am oberen Rand, über dem Thron.
var in_halle: bool = false
## Kommt zur Wartezeit des Blatts hinzu.
var verzug: float = 0.0
## Hier klingen abgelöste Blätter aus. Ohne Ablage verschwinden sie sofort.
var ablage: Control

var _blatt := Blatt.new(Art.ANGEBOT)
var _gezeigt: String = ""
var _alter: float = 0.0
var _mitte: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible_characters = 0
	# Der ungezeichnete Text soll die Tafel nicht verbreitern.
	add_theme_font_size_override("font_size", 1)
	add_child(_blatt)
	visible = false
	modulate.a = 0.0
	visibility_changed.connect(_bei_wechsel)


func ist_ergebnis() -> bool:
	return _blatt.ist_ergebnis()


func ist_oben() -> bool:
	return visible and _blatt.art == Art.RITUAL


## So lange bleibt die Tafel nach ihrem Beginn verborgen.
func wartezeit() -> float:
	if _blatt.art == Art.WEITER:
		return WEITER_SPAETER
	return szene if ist_ergebnis() else 0.0


func nachweis() -> String:
	return _blatt.nachweis


func setze_art(art: Art, zeichen: PackedStringArray = []) -> void:
	if art != _blatt.art or zeichen != _blatt.zeichen:
		_loese_ab(Blatt.new(art, zeichen))


func _bei_wechsel() -> void:
	if not visible:
		_loese_ab(Blatt.new(_blatt.art, _blatt.zeichen))


## Das alte Blatt klingt an seinem Platz aus, falls es zu sehen war.
func _loese_ab(neues: Blatt) -> void:
	remove_child(_blatt)
	if modulate.a > 0.0 and not _gezeigt.is_empty() and ablage != null:
		ablage.add_child(_blatt)
		_blatt.position = position
		_blatt.modulate.a = modulate.a
		_blatt.klinge_aus(neues.art == Art.ERFOLG and _blatt.art == Art.RITUAL)
	else:
		_blatt.queue_free()
	_blatt = neues
	add_child(_blatt)
	_gezeigt = ""
	_alter = 0.0
	modulate.a = 0.0


## `wartet` hält die Tafel verborgen. `anteil` und `im_kreis` gelten im Ritual.
func aktualisiere(echt: float, wartet: float, anteil: float, im_kreis: bool) -> void:
	if ablage != null:
		for altes: Blatt in ablage.get_children():
			if not altes.laufe_aus(echt):
				altes.queue_free()
	if not visible:
		return
	if text != _gezeigt:
		_gezeigt = text
		_blatt.lies(text)
	_ordne()
	if wartet > 0.0:
		modulate.a = 0.0
	else:
		_alter += echt
		modulate.a = smoothstep(0.0, 0.22, _alter - wartezeit() - verzug)
	if ist_ergebnis():
		_blatt.zeige_ergebnis(_alter - wartezeit() - verzug)
	if _blatt.art == Art.RITUAL:
		_blatt.zeige_ritual(echt, anteil, im_kreis)


func _ordne() -> void:
	var masse: Vector2 = _blatt.size
	var rand: Vector2 = _blatt.rand
	var am_boden: bool = _blatt.art == Art.ANGEBOT or _blatt.art == Art.WEITER
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0 if am_boden else 0.0
	anchor_bottom = anchor_top
	offset_left = -masse.x * 0.5
	if _blatt.art == Art.RITUAL:
		# Mittig, solange Einsatzstand und Karte den Platz dafür lassen.
		var mitte: float = get_parent_area_size().x * 0.5
		var halb: float = masse.x * 0.5 + rand.x
		offset_left += clampf(mitte, frei_von + halb, frei_bis - halb) - mitte
		offset_top = oben + rand.y
	elif am_boden:
		offset_top = -unten - rand.y - masse.y
	else:
		var hoehe: float = get_parent_area_size().y
		if modulate.a == 0.0:
			_mitte = hoehe * 0.5 if held_hoehe < 0.0 else clampf(held_hoehe, hoehe * ERGEBNIS_VON, hoehe * ERGEBNIS_BIS)
		offset_top = OBEN_IN_HALLE if in_halle else _mitte + (Blatt.KOPF - masse.y) * 0.5
	offset_right = offset_left + masse.x
	offset_bottom = offset_top + masse.y


## Deckung der Überschrift. Sie folgt dem Einschlag des Siegels.
func titel() -> float:
	return modulate.a * _blatt.titel()


## Die Mitte der Überschrift des Ergebnisses.
func kopf_mitte() -> float:
	return offset_top - 40.0
