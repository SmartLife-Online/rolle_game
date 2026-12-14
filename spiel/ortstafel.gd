class_name Ortstafel
extends PanelContainer
## Die Ansicht einer Linie der Frontkarte: Mauer mit Stufe, Zustand und Bau,
## Plätze mit Besatzung, Trupps ohne Platz, Reparatur, das Heer davor nach der
## Sicht, der Offizier, der die Linie führt oder zu ihr zieht, und je Haltung
## die Prognose mit dem Zusatzverlust am Durchbruch. Prognose und Zusatzverlust
## rechnen mit dem Offizier, der hier steht.
##
## Die Ansicht kennt keine Regel. Sie liest die Welt und meldet die Wahl des
## Spielers als Signal. Der Strategie-Teil legt sie an, führt den Befehl in der
## Welt aus und ruft danach `aktualisiere()` auf, wie beim Heldenbogen. Wer die
## Tafel einbettet, setzt `welt`, `bilder` und `prognose` vor add_child().

## Der Spieler will an diesem Ort die nächste Stufe der Mauer bauen. Die Welt ist noch unverändert.
signal bau_gewaehlt(ort: String)
signal reparatur_gewaehlt(ort: String, aktiv: bool)
## Die Haltung ist ein Schlüssel aus HALTUNGEN.
signal haltung_gewaehlt(ort: String, haltung: String)
## Der Trupp soll den besetzten Platz mit dieser Nummer übernehmen (Welt.tausche_platz).
signal tausch_gewaehlt(ort: String, platz: int, trupp: Trupp)

const HALTUNGEN: Dictionary[String, String] = {SimWerte.FELD: "Feld", SimWerte.RESERVE: "Reserve"}

var welt: Welt
## Bildmarke je Art, wie auf der Karte (Frontkarte.bilder).
var bilder: Dictionary[String, Texture2D] = {}
## Liefert den Prognosetext eines Abschnitts (StrategieTeil.prognose).
var prognose: Callable
## Die gezeigte Linie, ein Schlüssel aus Front.mauern. Leer heißt die aktive eigene Linie.
var ort: String = ""

## Der gewählte Platz der Mauer als Index der Besatzung, sonst -1.
var _platz: int = -1
var _titel: Label
var _bauen: Button
var _reparatur: CheckButton
var _heer: Label
var _offizier: Label
var _mauer: Label
var _trupps: HFlowContainer
var _haltungen: Dictionary[String, Button] = {}
var _wirkungen: Dictionary[String, Label] = {}


func _ready() -> void:
	if ort.is_empty():
		ort = welt.front.abschnitte[0].ort
	_baue()


## Zeigt diese Linie. Die Welt bleibt unverändert.
func zeige(neuer_ort: String) -> void:
	ort = neuer_ort
	aktualisiere()


## Zeigt den Stand der Welt. Fällt die gezeigte Linie, folgt die Tafel den Trupps zur nächsten.
func aktualisiere() -> void:
	_platz = -1
	var abschnitt: Front.Abschnitt = _abschnitt()
	if not welt.front.gehalten(ort) and not abschnitt.gefallen:
		ort = abschnitt.ort
	_zeige()


func _abschnitt() -> Front.Abschnitt:
	for abschnitt in welt.front.abschnitte:
		if ort in SimWerte.LINIEN[abschnitt.nummer]:
			return abschnitt
	push_error("Die Ortstafel kennt die Linie %s nicht." % ort)
	return null


func _zeige() -> void:
	var abschnitt: Front.Abschnitt = _abschnitt()
	var mauer: Front.Mauer = welt.front.mauern[ort]
	var gehalten: bool = welt.front.gehalten(ort)
	var aktiv: bool = gehalten and abschnitt.ort == ort
	var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
	_titel.text = "%s · Abschnitt %d · Linie %d · %s" % [ort, abschnitt.nummer + 1, linien.find(ort) + 1,
			"aktive Linie" if aktiv else "dahinter" if gehalten else "gefallen"]
	_bauen.text = "Mauer bauen" if mauer.stufe == 0 else "Mauer ausbauen"
	_reparatur.set_pressed_no_signal(mauer.reparatur)
	_heer.text = _heer_text(abschnitt, mauer, aktiv)
	_offizier.text = _offizier_text(gehalten)
	_offizier.visible = not _offizier.text.is_empty()
	_mauer.text = _mauer_text(mauer, gehalten)
	_zeige_trupps(mauer, gehalten)
	for haltung in HALTUNGEN:
		_haltungen[haltung].set_pressed_no_signal(mauer.haltung == haltung)
		_wirkungen[haltung].text = _wirkung(abschnitt, haltung) if aktiv else ""


## Das Heer vor der aktiven Linie, wie es die Menschen sehen, mit Sturm und
## Durchbruch. Eine Linie dahinter hat noch kein Heer vor sich.
func _heer_text(abschnitt: Front.Abschnitt, mauer: Front.Mauer, aktiv: bool) -> String:
	if not welt.front.gehalten(ort):
		return "Die Linie ist gefallen, ihre Mauer ist verloren."
	if not aktiv:
		return "Kein Heer davor: Linie %d hält noch. Mauer und Haltung lassen sich hier im Voraus vorbereiten." \
				% (abschnitt.linie + 1)
	var bild: Front.Sicht = welt.front.sicht(abschnitt)
	var text: String = "Heer davor: %s%d, vor allem %s" % ["etwa " if welt.werte.sicht else "", roundi(bild.heer),
			StrategieTeil.DAEMONEN_NAMEN[bild.leitrolle]]
	if abschnitt.sturm_tage > 0:
		text += " · Sturm %s, Druck %d" % [_tage(abschnitt.sturm_tage), roundi(abschnitt.sturm_druck)]
	if abschnitt.durchbruch_tage > 0:
		text += " · Durchbruch %s, " % _tage(abschnitt.durchbruch_tage)
		text += "keine Reserve kämpft mit" if mauer.berechtigt.is_empty() \
				else "%d der Reserve kämpfen (gold)" % mauer.berechtigt.size()
	return text


## Der Offizier dieser Linie mit seiner Wirkung auf die Trupps hier, oder der, der zu ihr zieht. Leer ohne.
func _offizier_text(gehalten: bool) -> String:
	var offizier: Offizier = welt.front.belegt_von(ort) if gehalten else null
	if offizier == null:
		return ""
	if offizier.unterwegs():
		return "Offizier %d zieht hierher, Ankunft Tag %d. Erst dann führt er die Linie." % [
				offizier.nummer, welt.tag + offizier.resttage(welt.werte)]
	var staerke: float = 0.0
	for trupp in welt.trupps_in(ort):
		staerke += trupp.staerke
	var fuehrung: float = welt.front.fuehrung(ort)
	return "Offizier %d führt die Linie: Alle eigenen Trupps hier zählen %d %% stärker, Stärke %s → %s. Die Prognose rechnet mit ihm." % [
			offizier.nummer, roundi((fuehrung - 1.0) * 100.0), _zahl(staerke), _zahl(staerke * fuehrung)]


func _mauer_text(mauer: Front.Mauer, gehalten: bool) -> String:
	if not gehalten:
		return ""
	var zeilen: PackedStringArray = []
	if mauer.stufe == 0:
		zeilen.append("Keine Mauer, keine Plätze. Es gilt die Feldwirkung, auch bei Reserve.")
	else:
		zeilen.append("Mauer Stufe %d · Zustand %s von 100" % [mauer.stufe, _zahl(mauer.zustand)])
		zeilen.append("Verteidigung %s · Plätze %d/%d, je ×%s" % [_zahl(mauer.punkte()), mauer.besatzung.size(),
				mauer.plaetze(), _zahl(SimWerte.MAUER_FAKTOR)])
	if mauer.bautage > 0:
		zeilen.append("Stufe %d fertig in %s" % [mauer.stufe + 1, _in_tagen(mauer.bautage)])
	elif mauer.stufe < welt.werte.mauer_kosten.size():
		zeilen.append("Stufe %d kostet %d Erz · Bauzeit %s" % [
				mauer.stufe + 1, welt.werte.mauer_kosten[mauer.stufe], _tage(SimWerte.MAUER_TAGE)])
	else:
		zeilen.append("Höchste Stufe erreicht")
	return "\n".join(zeilen)


## Die Besatzung je Platz und die Trupps ohne Platz als Marken. Ein Tausch wählt
## erst den Platz, dann den Trupp, der ihn übernimmt. Gold kämpft am offenen Durchbruch.
func _zeige_trupps(mauer: Front.Mauer, gehalten: bool) -> void:
	for kind in _trupps.get_children():
		_trupps.remove_child(kind)
		kind.queue_free()
	if not gehalten:
		return
	if mauer.stufe > 0:
		_text(_trupps, "OrtPlaetze").text = "Mauer:"
		for i in mauer.besatzung.size():
			var platz: Button = _marke(_trupps, "Platz%d" % i, mauer.besatzung[i])
			platz.tooltip_text = "Platz %d · %s · zum Tauschen wählen" % [i + 1, platz.tooltip_text]
			platz.toggle_mode = true
			platz.set_pressed_no_signal(i == _platz)
			platz.pressed.connect(_waehle_platz.bind(i))
	var ohne: Array[Trupp] = []
	for trupp in welt.trupps_in(ort):
		if trupp not in mauer.besatzung:
			ohne.append(trupp)
	var stand: Label = _text(_trupps, "OrtOhnePlatz")
	if ohne.is_empty():
		stand.text = "Kein Trupp ohne Platz"
		return
	stand.text = "Tausch mit:" if _platz >= 0 else "In Reserve:" if welt.front.in_reserve(ohne[0]) else "Im Feld:"
	for i in ohne.size():
		var trupp: Trupp = ohne[i]
		var knopf: Button = _marke(_trupps, "OhnePlatz%d" % i, trupp)
		if trupp in mauer.berechtigt:
			knopf.tooltip_text += " · kämpft am offenen Durchbruch"
			for farbe: String in ["font_color", "font_disabled_color", "font_hover_color"]:
				knopf.add_theme_color_override(farbe, Frontkarte.GOLD)
		knopf.disabled = _platz < 0
		knopf.pressed.connect(tausch_gewaehlt.emit.bind(ort, _platz, trupp))


func _waehle_platz(platz: int) -> void:
	_platz = -1 if platz == _platz else platz
	_zeige()


## Prognose und Zusatzverlust je Durchbruchstag, als hätte der Spieler diese
## Haltung eben gewählt: am offenen Durchbruch für diesen, sonst für den nächsten.
## Den Befehl führt die Welt selbst aus, danach gelten wieder Haltung und
## Berechtigte von vorher. So bleibt die Regel in der Welt.
func _wirkung(abschnitt: Front.Abschnitt, haltung: String) -> String:
	var mauer: Front.Mauer = welt.front.mauern[ort]
	var gilt: String = mauer.haltung
	var berechtigt: Array[Trupp] = mauer.berechtigt.duplicate()
	if haltung != gilt:
		var fehler: String = welt.setze_haltung(ort, haltung)
		if not fehler.is_empty():
			return fehler
	var anteile: Dictionary[String, float] = welt.front.sicht(abschnitt).anteile
	var zusatz: float = welt.front.zusatzverlust(abschnitt, anteile, abschnitt.durchbruch_tage == 0)
	var haelt: String = prognose.call(abschnitt)
	mauer.haltung = gilt
	mauer.berechtigt = berechtigt
	return "%s\nZusatzverlust %s je Durchbruchstag" % [haelt, _zahl(zusatz)]


func _zahl(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


func _tage(anzahl: int) -> String:
	return "1 Tag" if anzahl == 1 else "%d Tage" % anzahl


func _in_tagen(anzahl: int) -> String:
	return "1 Tag" if anzahl == 1 else "%d Tagen" % anzahl


# --- Aufbau ---------------------------------------------------------------


func _baue() -> void:
	var alles := VBoxContainer.new()
	add_child(alles)
	var kopf := HBoxContainer.new()
	alles.add_child(kopf)
	_titel = _text(kopf, "OrtTitel", &"Titel")
	_titel.add_theme_font_size_override("font_size", 20)
	_titel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bauen = _knopf(kopf, "MauerBauen", "")
	_bauen.pressed.connect(func() -> void: bau_gewaehlt.emit(ort))
	_reparatur = CheckButton.new()
	_reparatur.name = "Reparatur"
	_reparatur.text = "Reparatur"
	_reparatur.tooltip_text = "Repariert die Mauer jeden Abend mit Erz der Basis."
	_reparatur.add_theme_font_size_override("font_size", 16)
	_reparatur.pressed.connect(func() -> void: reparatur_gewaehlt.emit(ort, not welt.front.mauern[ort].reparatur))
	kopf.add_child(_reparatur)
	_heer = _text(alles, "OrtHeer")
	_offizier = _text(alles, "OrtOffizier")
	_offizier.modulate = Frontkarte.GEIST

	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 16)
	alles.add_child(spalten)
	_mauer = _text(spalten, "OrtMauer")
	_mauer.custom_minimum_size.x = 284
	_mauer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = 100
	spalten.add_child(scroll)
	_trupps = HFlowContainer.new()
	_trupps.name = "Trupps"
	_trupps.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_trupps)
	var haltung := VBoxContainer.new()
	haltung.custom_minimum_size.x = 388
	spalten.add_child(haltung)
	var hinweise: Dictionary[String, String] = {
		SimWerte.FELD: "Feld: Trupps ohne Platz verteidigen täglich und tragen Verschleiß.",
		SimWerte.RESERVE: "Reserve: Trupps ohne Platz kämpfen ohne Verschleiß nur an einem Durchbruch, "
				+ "bei dessen Beginn sie bereitstehen. Ohne stehende Mauer gilt die Feldwirkung.",
	}
	for name_haltung in HALTUNGEN:
		var zeile := HBoxContainer.new()
		haltung.add_child(zeile)
		var knopf: Button = _knopf(zeile, "Haltung" + HALTUNGEN[name_haltung], HALTUNGEN[name_haltung])
		knopf.toggle_mode = true
		knopf.custom_minimum_size.x = 92
		knopf.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		knopf.tooltip_text = hinweise[name_haltung]
		knopf.pressed.connect(func() -> void: haltung_gewaehlt.emit(ort, name_haltung))
		_haltungen[name_haltung] = knopf
		_wirkungen[name_haltung] = _text(zeile, "Wirkung" + HALTUNGEN[name_haltung])
		_wirkungen[name_haltung].size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _text(elter: Node, knoten_name: String, variante: StringName = &"") -> Label:
	var text := Label.new()
	text.name = knoten_name
	text.theme_type_variation = variante
	# In der Reihe der Marken bleibt ein Text einzeilig, sonst bricht er um.
	if elter is not HFlowContainer:
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", 16)
	elter.add_child(text)
	return text


func _knopf(elter: Node, knoten_name: String, beschriftung: String) -> Button:
	var knopf := Button.new()
	knopf.name = knoten_name
	knopf.text = beschriftung
	knopf.add_theme_font_size_override("font_size", 16)
	elter.add_child(knopf)
	return knopf


## Ein Knopf für einen Trupp mit der Bildmarke seiner Art und seiner gerundeten Stärke, wie auf der Karte.
func _marke(elter: Node, knoten_name: String, trupp: Trupp) -> Button:
	var knopf: Button = _knopf(elter, knoten_name, str(roundi(trupp.staerke)))
	knopf.icon = bilder[trupp.art]
	knopf.add_theme_constant_override("icon_max_width", 18)
	knopf.add_theme_font_size_override("font_size", 14)
	knopf.tooltip_text = "%s · Stärke %s" % [StrategieTeil.ARTEN_NAMEN.get(trupp.art, trupp.art), _zahl(trupp.staerke)]
	var fuehrung: float = welt.front.fuehrung(ort)
	if fuehrung > 1.0:
		knopf.tooltip_text += " · mit Offizier %s" % _zahl(trupp.staerke * fuehrung)
	return knopf
