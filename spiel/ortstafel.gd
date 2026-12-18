class_name Ortstafel
extends PanelContainer
## Die Ansicht einer Siedlung, der Basis oder einer Linie der Frontkarte. An der Linie: Befestigungen mit Stufe, Zustand und Bau,
## Plätze mit Besatzung, Trupps ohne Platz, Reparatur, das Heer davor nach der
## Sicht, der Offizier, der die Linie führt oder zu ihr zieht, die Legende mit
## Fähigkeit und Wirkung, wenn sie hier steht oder hierher zieht, und je Haltung
## die Prognose mit dem Zusatzverlust am Durchbruch. Prognose und Zusatzverlust
## rechnen mit dem Offizier und der Legende, die hier stehen.
##
## Die Ansicht kennt keine Regel. Sie liest die Welt und meldet die Wahl des
## Spielers als Signal. Der Strategie-Teil legt sie an, führt den Befehl in der
## Welt aus und ruft danach `aktualisiere()` auf, wie beim Heldenbogen. Wer die
## Tafel einbettet, setzt `welt`, `bilder` und `prognose` vor add_child().

## Der Spieler will an diesem Ort die nächste Stufe der Mauer bauen. Die Welt ist noch unverändert.
signal bau_gewaehlt(ort: String)
signal stellung_gewaehlt(ort: String)
signal turm_gewaehlt(ort: String)
signal reparatur_gewaehlt(ort: String, aktiv: bool)
## Die Haltung ist ein Schlüssel aus HALTUNGEN.
signal haltung_gewaehlt(ort: String, haltung: String)
## Der Trupp soll diesen Platz übernehmen (Welt.tausche_platz).
signal tausch_gewaehlt(ort: String, platz: int, trupp: Trupp, stellung: bool, turm: bool)

const HALTUNGEN: Dictionary[String, String] = {SimWerte.FELD: "Feld", SimWerte.RESERVE: "Reserve"}

var welt: Welt
## Bildmarke je Art, wie auf der Karte (Frontkarte.bilder).
var bilder: Dictionary[String, Texture2D] = {}
## Liefert den Prognosetext eines Abschnitts (StrategieTeil.prognose).
var prognose: Callable
## Die gezeigte Linie oder Siedlung. Leer heißt die aktive eigene Linie.
var ort: String = ""

## Der Platzindex gilt nur für das gewählte Gebäude.
var _platz: int = -1
var _gebaeude: Front.Befestigung
var _titel: Label
var _siedlung: Label
var _wartende: ScrollContainer
var _staerken: Label
var _spalten: HBoxContainer
var _bauen: Button
var _stellung_bauen: Button
var _stellung: Label
var _turm_bauen: Button
var _turm: Label
var _reparatur: CheckButton
var _heer: Label
var _offizier: Label
var _legende: Label
var _mauer: Label
var _trupps: HFlowContainer
var _haltungen: Dictionary[String, Button] = {}
var _wirkungen: Dictionary[String, Label] = {}


func _ready() -> void:
	if ort.is_empty():
		ort = welt.front.abschnitte[0].ort
	_baue()


## Zeigt diesen Ort. Die Welt bleibt unverändert.
func zeige(neuer_ort: String) -> void:
	ort = neuer_ort
	aktualisiere()


## Zeigt den Stand der Welt. Fällt die gezeigte Linie, folgt die Tafel den Trupps zur nächsten.
func aktualisiere() -> void:
	_platz = -1
	_gebaeude = null
	var linie: bool = welt.front.mauern.has(ort)
	_siedlung.visible = welt.front.siedlungen.has(ort)
	_stellung_bauen.visible = welt.werte.belagerung and linie
	_turm_bauen.visible = welt.werte.flieger and linie
	_bauen.visible = linie
	_reparatur.visible = linie
	_heer.visible = linie
	_spalten.visible = linie
	_wartende.hide()
	if not linie:
		_offizier.hide()
		_legende.hide()
		if _siedlung.visible:
			_zeige_siedlung()
		else:
			_titel.text = ort
		var trupps: PackedStringArray = []
		for trupp in welt.trupps_in(ort):
			trupps.append("%s %s" % [StrategieTeil.ARTEN_NAMEN[trupp.art], StrategieTeil.staerke_text(trupp.staerke)])
		_wartende.visible = not trupps.is_empty()
		_staerken.text = "Truppstärken · " + " · ".join(trupps)
		return
	var abschnitt: Front.Abschnitt = _abschnitt()
	if not welt.front.gehalten(ort) and not abschnitt.gefallen:
		ort = abschnitt.ort
	_zeige()


func _zeige_siedlung() -> void:
	_titel.text = "%s hinter %s" % [ort, SimWerte.SIEDLUNGEN[ort]]
	if not welt.front.verblieben(ort):
		_siedlung.text = "Endgültig verloren · Keine Versorgung oder Produktion."
		return
	var eigen: bool = welt.front.gehalten(ort)
	var arten: String = StrategieTeil.lieferbare_arten(welt, ort)
	var zeilen: PackedStringArray = [StrategieTeil.besitz_text(welt, ort) + " · " + StrategieTeil.ertrag_text(welt, ort)]
	if welt.werte.gesinnung:
		var abschnitt: Front.Abschnitt = welt.front.siedlungen[ort]
		zeilen.append("Gewinnschwelle %d · Der Besitz bleibt bis zum Fall von %s." % [SimWerte.GEWINNSCHWELLE, SimWerte.SIEDLUNGEN[ort]])
		zeilen.append("Eigene Trupps an %s und zusätzliche Rettungen erhöhen die Gesinnung im Abschnitt. Neue Durchbrüche senken sie." % abschnitt.ort)
	if arten.is_empty():
		zeilen.append("Keine lieferbaren Arten.")
	else:
		zeilen.append(("Lieferbar: " if eigen else "Nach Gewinn lieferbar: ") + arten)
	_siedlung.text = "\n".join(zeilen)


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
	var stellung: Front.Befestigung = welt.front.stellungen[ort]
	_stellung_bauen.text = "Geschützstellung bauen" if stellung.stufe == 0 else "Geschützstellung ausbauen"
	_stellung.visible = welt.werte.belagerung
	_stellung.text = _bauzustand(stellung, "Geschützstellung", "Nur für Katapulte") if gehalten else ""
	var turm: Front.Turm = welt.front.tuerme[ort]
	_turm_bauen.text = "Turm bauen" if turm.stufe == 0 else "Turm ausbauen"
	_turm.visible = welt.werte.flieger
	_turm.text = _bauzustand(turm, "Turm", "Fernkampf ×%s · Greifenreiter" % _zahl(SimWerte.TURM_FAKTOR)) if gehalten else ""
	_reparatur.set_pressed_no_signal(mauer.reparatur)
	_heer.text = _heer_text(abschnitt, mauer, aktiv)
	_offizier.text = _offizier_text(gehalten)
	_offizier.visible = not _offizier.text.is_empty()
	_legende.text = _legenden_text(gehalten)
	_legende.visible = not _legende.text.is_empty()
	_mauer.text = _mauer_text(mauer, gehalten)
	_zeige_trupps(mauer, gehalten)
	for haltung in HALTUNGEN:
		_haltungen[haltung].set_pressed_no_signal(mauer.haltung == haltung)
		_wirkungen[haltung].text = _wirkung(abschnitt, haltung) if aktiv else ""


## Das Heer vor der aktiven Linie, wie es die Menschen sehen, mit Sturm und
## Durchbruch. Eine Linie dahinter hat noch kein Heer vor sich.
func _heer_text(abschnitt: Front.Abschnitt, mauer: Front.Mauer, aktiv: bool) -> String:
	if not welt.front.gehalten(ort):
		return "Die Linie ist gefallen, ihre Befestigungen sind verloren."
	if not aktiv:
		return "Kein Heer davor: Linie %d hält noch. Befestigungen und Haltung lassen sich hier im Voraus vorbereiten." \
				% (abschnitt.linie + 1)
	var bild: Front.Sicht = welt.front.sicht(abschnitt)
	var text: String = "Heer davor: %s, vor allem %s" % [StrategieTeil.heerstaerke(bild),
			StrategieTeil.DAEMONEN_NAMEN[bild.leitrolle]]
	if bild.beschwoerer:
		text += " · Beschwörung " + ("unterbunden" if bild.unterbunden else "droht")
		text += " · " + StrategieTeil.gegenmittel_text(bild)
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


## Die Legende an dieser Linie mit Stärke und Fähigkeit, oder die, die hierher zieht. Leer ohne.
func _legenden_text(gehalten: bool) -> String:
	var legende: Front.Legende = welt.front.legende
	if not gehalten or not welt.werte.legenden or legende.zielort() != ort:
		return ""
	if legende.unterwegs():
		return "%s zieht hierher, Ankunft Tag %d. Erst dann kämpft sie hier." % [
				legende.name, welt.tag + legende.resttage(welt.werte)]
	var text: String = ("Legende %s kämpft hier mit %s Stärke, ohne Platz und Verschleiß. Die Prognose rechnet mit ihr. "
			+ "Fähigkeit: Steht sie beim Öffnen eines Durchbruchs hier, entfallen an seinen ersten %d Schadenstagen "
			+ "Zusatzverlust und Verschleppung.") % [legende.name, String.num(welt.werte.legenden_staerke).trim_suffix(".0").replace(".", ","),
			SimWerte.SCHUTZTAGE]
	if legende.schutztage > 0:
		text += " Sie hält den offenen Durchbruch noch %s auf." % _tage(legende.schutztage)
	return text


func _mauer_text(mauer: Front.Mauer, gehalten: bool) -> String:
	if not gehalten:
		return ""
	var zeilen: PackedStringArray = []
	if mauer.stufe == 0:
		zeilen.append("Keine Mauer, keine Plätze. Es gilt die Feldwirkung, auch bei Reserve.")
	else:
		zeilen.append("Mauer Stufe %d · Zustand %s" % [mauer.stufe, _zahl(mauer.zustand)])
		zeilen.append("Verteidigung %s · Plätze %d/%d" % [_zahl(mauer.punkte()), mauer.besatzung.size(), mauer.plaetze()])
		zeilen.append("Besatzung zählt ×%s" % _zahl(SimWerte.MAUER_FAKTOR))
	zeilen.append(_bau_text(mauer))
	return "\n".join(zeilen)


func _bauzustand(bau: Front.Befestigung, titel: String, arten: String) -> String:
	var zeilen: PackedStringArray = ["Kein Turm" if bau is Front.Turm else "Keine Geschützstellung"]
	if bau.stufe > 0:
		zeilen = ["%s Stufe %d" % [titel, bau.stufe],
				"Zustand %s · Plätze %d/%d" % [_zahl(bau.zustand), bau.besatzung.size(), bau.plaetze()]]
	zeilen.append(arten)
	zeilen.append(_bau_text(bau))
	return "\n".join(zeilen)


## Gleiche Ausbaukosten und Bauzeiten für alle Befestigungen.
func _bau_text(bau: Front.Befestigung) -> String:
	if bau.bautage > 0:
		return "Stufe %d fertig in %s" % [bau.stufe + 1, _in_tagen(bau.bautage)]
	if bau.stufe >= welt.werte.mauer_kosten.size():
		return "Höchste Stufe erreicht"
	return "Bau Stufe %d: %d Erz, %s" % [bau.stufe + 1, welt.werte.mauer_kosten[bau.stufe], _tage(SimWerte.MAUER_TAGE)]


## Die Besatzung je Platz und die Trupps ohne Platz als Marken. Ein Tausch wählt
## erst den Platz, dann den Trupp, der ihn übernimmt. Gold kämpft am offenen Durchbruch.
func _zeige_trupps(mauer: Front.Mauer, gehalten: bool) -> void:
	for kind in _trupps.get_children():
		_trupps.remove_child(kind)
		kind.queue_free()
	if not gehalten:
		return
	_zeige_plaetze(mauer, "", "Mauer")
	if welt.werte.flieger:
		_zeige_plaetze(welt.front.tuerme[ort], "Turm", "Turm")
	if welt.werte.belagerung:
		_zeige_plaetze(welt.front.stellungen[ort], "Stellung", "Geschützstellung")
	var ohne: Array[Trupp] = []
	for trupp in welt.trupps_in(ort):
		if welt.front.platz_von(trupp) == null:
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
		knopf.pressed.connect(_tausche.bind(trupp))


func _zeige_plaetze(bau: Front.Befestigung, praefix: String, titel: String) -> void:
	if bau.stufe == 0:
		return
	var name_bau: Label = _text(_trupps, "Ort" + praefix + "Plaetze")
	name_bau.text = titel + ":"
	name_bau.add_theme_font_size_override("font_size", 14)
	# Die Welt vergibt freie Plätze der Reihe nach.
	for i in mini(bau.plaetze(), bau.besatzung.size() + 1):
		var knoten: String = praefix + "Platz%d" % i
		var platz: Button
		if i == bau.besatzung.size():
			platz = _knopf(_trupps, knoten, "Frei")
			platz.tooltip_text = "Platz %d besetzen" % (i + 1)
		else:
			platz = _marke(_trupps, knoten, bau.besatzung[i])
			platz.tooltip_text = "Platz %d · %s · zum Tauschen wählen" % [i + 1, platz.tooltip_text]
		platz.toggle_mode = true
		platz.set_pressed_no_signal(i == _platz and bau == _gebaeude)
		platz.pressed.connect(_waehle_platz.bind(i, bau))


func _tausche(trupp: Trupp) -> void:
	tausch_gewaehlt.emit(ort, _platz, trupp, _gebaeude == welt.front.stellungen[ort], _gebaeude is Front.Turm)


func _waehle_platz(platz: int, bau: Front.Befestigung) -> void:
	# Zwischen Mauer und Turm ist der erste Platz das Ziel. Bei einem
	# freien zweiten Platz funktioniert der Wechsel auch in umgekehrter Folge.
	if _platz >= 0 and bau != _gebaeude and bau != welt.front.stellungen[ort] and _gebaeude != welt.front.stellungen[ort]:
		if platz < bau.besatzung.size():
			_tausche(bau.besatzung[platz])
			return
		if _platz < _gebaeude.besatzung.size():
			var trupp: Trupp = _gebaeude.besatzung[_platz]
			_gebaeude = bau
			_platz = platz
			_tausche(trupp)
			return
	_platz = -1 if platz == _platz and bau == _gebaeude else platz
	_gebaeude = bau
	_zeige()


## Prognose und Zusatzverlust je Durchbruchstag, als hätte der Spieler diese
## Haltung eben gewählt: am offenen Durchbruch für diesen, sonst für den nächsten.
## Den Befehl führt die Welt selbst aus, danach gelten wieder Haltung und
## Berechtigte von vorher. So bleibt die Regel in der Welt. Steht die Legende
## hier, entfällt der Zusatzverlust an ihren Schutztagen: am nächsten Durchbruch
## SimWerte.SCHUTZTAGE, am offenen die verbleibenden.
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
	var legende: Front.Legende = welt.front.legende
	var schutz: int = 0
	if welt.werte.legenden and legende.steht_in(ort):
		schutz = SimWerte.SCHUTZTAGE if abschnitt.durchbruch_tage == 0 else legende.schutztage
	if schutz > 0:
		return "%s\nZusatzverlust 0,0 für %s (%s), danach %s je Durchbruchstag" % [haelt, _tage(schutz), legende.name, _zahl(zusatz)]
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
	alles.add_theme_constant_override("separation", 5)
	add_child(alles)
	var kopf := HBoxContainer.new()
	kopf.add_theme_constant_override("separation", 6)
	alles.add_child(kopf)
	_titel = _text(kopf, "OrtTitel", &"Titel")
	_titel.add_theme_font_size_override("font_size", 16)
	_titel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bauen = _knopf(kopf, "MauerBauen", "")
	_bauen.pressed.connect(func() -> void: bau_gewaehlt.emit(ort))
	_stellung_bauen = _knopf(kopf, "StellungBauen", "")
	_stellung_bauen.icon = bilder["stellung"]
	_stellung_bauen.add_theme_constant_override("icon_max_width", 18)
	_stellung_bauen.pressed.connect(func() -> void: stellung_gewaehlt.emit(ort))
	_turm_bauen = _knopf(kopf, "TurmBauen", "")
	_turm_bauen.icon = bilder["turm"]
	_turm_bauen.add_theme_constant_override("icon_max_width", 18)
	_turm_bauen.tooltip_text = "Bogenschützen und Magier sind hier vor dem Zusatzverschleiß durch Flugdämonen geschützt. Greifenreiter können hier landen."
	_turm_bauen.pressed.connect(func() -> void: turm_gewaehlt.emit(ort))
	for bau: Button in [_bauen, _stellung_bauen, _turm_bauen]:
		bau.add_theme_font_size_override("font_size", 14)
	_reparatur = CheckButton.new()
	_reparatur.name = "Reparatur"
	_reparatur.text = "Reparatur"
	_reparatur.tooltip_text = "Repariert jeden Abend alle Befestigungen hier mit Erz der Basis, zuerst die Mauer."
	_reparatur.add_theme_font_size_override("font_size", 16)
	_reparatur.pressed.connect(func() -> void: reparatur_gewaehlt.emit(ort, not welt.front.mauern[ort].reparatur))
	kopf.add_child(_reparatur)
	_siedlung = _text(alles, "OrtSiedlung")
	# Auch in der Basis und in Siedlungen können Priester wartende Trupps heilen.
	_wartende = ScrollContainer.new()
	_wartende.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	alles.add_child(_wartende)
	_staerken = _text(_wartende, "OrtStaerken")
	_staerken.autowrap_mode = TextServer.AUTOWRAP_OFF
	_heer = _text(alles, "OrtHeer")
	_heer.add_theme_font_size_override("font_size", 14)
	_offizier = _text(alles, "OrtOffizier")
	_offizier.add_theme_font_size_override("font_size", 14)
	_offizier.modulate = Frontkarte.GEIST
	_legende = _text(alles, "OrtLegende")
	_legende.add_theme_font_size_override("font_size", 14)
	_legende.modulate = Frontkarte.GEIST

	_spalten = HBoxContainer.new()
	_spalten.add_theme_constant_override("separation", 6)
	alles.add_child(_spalten)
	# Platz für alle drei Befestigungen und die Besatzung in 1600 × 900.
	_mauer = _text(_spalten, "OrtMauer")
	_stellung = _text(_spalten, "OrtStellung")
	_turm = _text(_spalten, "OrtTurm")
	for bau: Label in [_mauer, _stellung, _turm]:
		bau.custom_minimum_size.x = 196 if bau == _mauer else 178
		bau.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		bau.add_theme_font_size_override("font_size", 13)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = 100
	_spalten.add_child(scroll)
	_trupps = HFlowContainer.new()
	_trupps.name = "Trupps"
	_trupps.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_trupps)
	var haltung := VBoxContainer.new()
	haltung.custom_minimum_size.x = 336
	_spalten.add_child(haltung)
	var hinweise: Dictionary[String, String] = {
		SimWerte.FELD: "Feld: Trupps ohne Platz tragen Verschleiß. Katapulte verteidigen und schießen nur von der aktiven Geschützstellung.",
		SimWerte.RESERVE: "Reserve: Trupps ohne Platz kämpfen ohne Verschleiß nur an einem Durchbruch, "
				+ "bei dessen Beginn sie bereitstehen. Katapulte helfen dort nicht. Ohne stehende Mauer gilt die Feldwirkung.",
	}
	for name_haltung in HALTUNGEN:
		var zeile := HBoxContainer.new()
		zeile.add_theme_constant_override("separation", 6)
		haltung.add_child(zeile)
		var knopf: Button = _knopf(zeile, "Haltung" + HALTUNGEN[name_haltung], HALTUNGEN[name_haltung])
		knopf.toggle_mode = true
		knopf.add_theme_font_size_override("font_size", 14)
		knopf.custom_minimum_size.x = 84
		knopf.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		knopf.tooltip_text = hinweise[name_haltung]
		knopf.pressed.connect(func() -> void: haltung_gewaehlt.emit(ort, name_haltung))
		_haltungen[name_haltung] = knopf
		_wirkungen[name_haltung] = _text(zeile, "Wirkung" + HALTUNGEN[name_haltung])
		_wirkungen[name_haltung].add_theme_font_size_override("font_size", 13)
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


## Die Karte fasst Trupps je Art zusammen, hier steht die aktuelle Stärke jedes Trupps.
func _marke(elter: Node, knoten_name: String, trupp: Trupp) -> Button:
	var staerke: String = StrategieTeil.staerke_text(trupp.staerke)
	var knopf: Button = _knopf(elter, knoten_name, staerke)
	knopf.icon = bilder[trupp.art]
	knopf.add_theme_constant_override("icon_max_width", 18)
	knopf.add_theme_font_size_override("font_size", 14)
	knopf.tooltip_text = "%s · Stärke %s" % [StrategieTeil.ARTEN_NAMEN[trupp.art], staerke]
	var fuehrung: float = welt.front.fuehrung(ort)
	if fuehrung > 1.0:
		knopf.tooltip_text += " · mit Offizier %s" % _zahl(trupp.staerke * fuehrung)
	return knopf
