class_name Spiel
extends Node
## Die Hauptszene: führt durch eine ganze Welt. Sie beginnt eine Welt mit Seed
## und wechselt zwischen dem Strategie-Teil der Basis und den Einsätzen des
## Helden, bis die Welt endet. Danach lässt sich eine neue Welt beginnen.
##
## Alle Regeln stehen in der Welt (sim/welt.gd). Der Strategie-Teil meldet die
## Wahl eines Einsatzes, der Einsatz meldet seinen Ausgang selbst der Welt. Sein
## Ergebnis bleibt im Bild, bis die Eingabetaste zurück in die Basis führt. Dort
## ist der Tag noch offen, erst „Tag beenden“ lässt die Front rechnen. Auch die
## Regeneration nach einem Tod am Durchbruch vergeht mit „Tag beenden“.
##
## Die Welt hat einen einzigen Spielstand (sim/spielstand.gd). Das Spiel sichert
## ihn nach jeder Handlung in der Basis, bei Beginn eines Einsatzes und gleich
## nach dessen Ausgang, noch auf dem Ergebnisbildschirm. Fensterschluss, Beenden
## aus der Pause und das Anhalten der Anwendung sichern auch die letzte Spielzeit.
## Beim regulären Start lädt das Spiel den Stand.
## Endet das Spiel in einem Einsatz, verarbeitet die Welt ihn beim Laden. Ein
## unlesbarer Spielstand steht mit Pfad im Bild und bleibt erhalten, bis der
## Spieler eine neue Welt beginnt.
##
## Tests können Welt, Kampfwerte und Speicheroptionen vor add_child() setzen.

const STRATEGIE: PackedScene = preload("res://spiel/strategie.tscn")
const THEMA: Theme = preload("res://spiel/thema.tres")
const Weiterzeile = preload("res://spiel/hud/weiterzeile.gd")
const KOPFMODUS_PFAD: String = "user://kopfmodus.spielstand"
const WEITER_TEXT: String = "Eingabetaste: zurück zur Basis"
## Die Szene je Einsatzart aus Welt.optionen_held().
const EINSAETZE: Dictionary[String, PackedScene] = {
	"energie": preload("res://spiel/hoellen_einsatz.tscn"),
	"verteidigen": preload("res://spiel/verteidigungs_einsatz.tscn"),
}
## Ein Satz je Ursache aus Front.Abschnitt.ursachen für den Abschlussbericht.
const URSACHEN_TEXTE: Dictionary[String, String] = {
	"truppenmangel": "Zu wenige Verteidiger: Truppen, Befestigung und Held waren schwächer als zu Beginn der Welt.",
	"schuebe": "Stärkere Dämonen: Mit jedem Schub hat der Feldherr den Druck auf die Front erhöht.",
	"stuerme": "Stürme: Dämonenheere, die sich vor dem Abschnitt gesammelt hatten, haben ihn gestürmt.",
	"portale": "Offene Portale: Durch Portale kamen zusätzliche Dämonen an den Abschnitt.",
	"durchbrueche": "Durchbrüche: Solange ein Durchbruch offen war, hat er die Linie jeden Tag zusätzlich geschwächt.",
	"konter": "Konter: Die Arten der eigenen Trupps waren den Dämonen vor dem Abschnitt unterlegen.",
}

var welt: Welt
## Die Datei des Spielstands. Tests setzen einen eigenen Pfad.
var spielstand_pfad: String = KOPFMODUS_PFAD if DisplayServer.get_name() == "headless" else Spielstand.PFAD
## Unterordner von user:// für die Weltberichte. Tests verwenden einen eigenen Namen.
var messordner_name: String = "spielzeiten_kopfmodus" if DisplayServer.get_name() == "headless" else "spielzeiten"
## Im Kopfmodus beginnt eine frische Welt. Neustarttests aktivieren das Laden.
var lade_spielstand_beim_start: bool = DisplayServer.get_name() != "headless"
## Liefert die Kampfwerte für einen Einsatz. Ohne sie legt jeder Einsatz seine
## eigenen an. Jeder braucht eigene, weil die Höllentiefe die Maße ihrer Räume
## hineinschreibt.
var neue_kampf_werte: Callable
## Die Darstellung des Strategie-Teils. Ohne sie gelten seine eigenen Werte.
## Tests setzen leere Bildpfade, damit sie nicht von lokalen Bilddateien abhängen.
var strategie_werte: StrategieWerte
## Der Strategie-Teil der laufenden Welt.
var schirm: StrategieTeil
## Der Einsatz, den der Held gerade spielt. null in der Basis.
var einsatz: Einsatz

var _ende: ColorRect
var _ende_titel: Label
var _ende_text: Label
var _weiter: Weiterzeile
var _blende: ColorRect
## Der Fehler des Spielstands, der nicht zu laden war. Solange er gilt, sichert
## das Spiel nicht, damit die Datei erhalten bleibt.
var _ladefehler: String = ""
## Der Fehler beim letzten Sichern, sonst leer.
var _speicherfehler: String = ""
var _zeiten := Spielzeiten.new()
var _im_hintergrund: bool = false
var _anwendung_pausiert: bool = false
var _csv_geschrieben: bool = false
var _welt_ohne_messdaten: bool = false
var _csv_fehler: String = ""


func _ready() -> void:
	_lege_taste_an()
	_baue_anzeige()
	if welt != null:
		_beginne_messung()
		_baue_basis()
	elif lade_spielstand_beim_start:
		_lade()
	else:
		neue_welt()


func _process(_delta: float) -> void:
	if einsatz != null and einsatz.ausgang != null and Input.is_action_just_pressed("weiter"):
		_zur_basis()


func _messpause() -> bool:
	var karte_offen: bool = (einsatz is HoellenEinsatz and (einsatz as HoellenEinsatz).hoellenkarte.visible) \
			or (schirm != null and schirm.hoellenkarte.visible)
	return _im_hintergrund or _anwendung_pausiert or (get_tree().paused and not karte_offen)


func _notification(was: int) -> void:
	match was:
		NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_im_hintergrund = true
		NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_APPLICATION_FOCUS_IN:
			_im_hintergrund = false
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_RESUMED:
			_anwendung_pausiert = was == NOTIFICATION_APPLICATION_PAUSED
		NOTIFICATION_PAUSED, NOTIFICATION_UNPAUSED:
			pass
		NOTIFICATION_WM_CLOSE_REQUEST:
			_sichere_spielzeit()
			return
		_:
			return
	if is_inside_tree():
		_zeiten.pausiere(_messpause())
		if was == NOTIFICATION_APPLICATION_PAUSED:
			_sichere_spielzeit()


## Vor dem Beenden oder Suspend auch die Zeit seit der letzten Handlung sichern.
func _sichere_spielzeit() -> void:
	if schirm != null and welt.ende.is_empty() and _speicherfehler.is_empty():
		_speichere(einsatz.option if einsatz != null and einsatz.ausgang == null else null)


func _beginne_messung() -> void:
	_zeiten = Spielzeiten.new()
	_zeiten.ab_spieltag = welt.tag + 1
	_setze_strategietag()
	_zeiten.pausiere(_messpause())
	_csv_geschrieben = false
	_welt_ohne_messdaten = false
	_csv_fehler = ""


## Beginnt eine neue Welt mit gewürfeltem Seed. Sie ersetzt den Spielstand. Der
## Knopf dafür steht erst nach dem Ende einer Welt oder bei einem unlesbaren
## Spielstand im Bild.
func neue_welt() -> void:
	var seed_wert: int = randi()
	print("Neue Welt mit Seed %d" % seed_wert)
	_ladefehler = ""
	welt = Welt.new(SimWerte.fuer_spiel(), seed_wert, StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)
	_beginne_messung()
	_baue_basis()


## Lädt den Spielstand. Ohne Datei beginnt eine neue Welt. Ist sie nicht zu
## laden, steht der Fehler im Bild, und die Datei bleibt, wie sie ist.
func _lade() -> void:
	if not FileAccess.file_exists(spielstand_pfad) and not FileAccess.file_exists(spielstand_pfad + ".neu"):
		neue_welt()
		return
	var geladen: Spielstand.Geladen = Spielstand.lade(spielstand_pfad, SimWerte.fuer_spiel())
	if geladen.fehler.is_empty():
		welt = geladen.welt
		_beginne_messung()
		if geladen.spielzeiten == null:
			_welt_ohne_messdaten = not welt.ende.is_empty()
		elif not _zeiten.uebernimm(geladen.spielzeiten, welt):
			geladen.fehler = "Ungültige Spielzeiten oder Einsatzfelder in %s." % ProjectSettings.globalize_path(spielstand_pfad)
	if not geladen.fehler.is_empty():
		_ladefehler = geladen.fehler
		push_error(_ladefehler)
		_ende_titel.text = "Spielstand nicht geladen"
		_ende_text.text = "%s\n\nDie Datei bleibt unverändert, bis du eine neue Welt beginnst." % _ladefehler
		if welt != null and not welt.ende.is_empty():
			_ende_titel.text = "Die Welt ist beendet · Ungültige Spielzeiten"
			_ende_text.text = abschlussbericht(welt)
		welt = null
		_ende.visible = true
		return
	if geladen.abgebrochen != null:
		var daten: Dictionary = {"augenhoehe": welt.held.augenhoehe(), "todesursache": "abbruch"}
		if geladen.abgebrochen.art == "energie":
			daten["stockwerk"] = geladen.einstieg
		_zeiten.beende_einsatz(geladen.abgebrochen, "tod", welt.tag + 1, daten)
	print("Spielstand geladen: Welt mit Seed %d, Tag %d" % [welt.seed_wert, welt.tag + 1])
	_baue_basis()
	if geladen.abgebrochen != null:
		schirm.melde("Das Spiel endete im Einsatz, er zählt als Tod.")
	# Holt auch eine CSV nach, die vor dem Neustart nicht zu schreiben war.
	if _zeiten.hat_einsaetze():
		_schreibe_weltbericht(true)


## Sichert die Welt und meldet das Ergebnis. Ein Fehler steht auch in der Ausgabe.
func _speichere(laufend: Option = null) -> bool:
	if not _ladefehler.is_empty():
		return false
	var messdaten: Dictionary = {} if _welt_ohne_messdaten else _zeiten.stand()
	var einstieg: int = (einsatz as HoellenEinsatz).einstieg if laufend != null and einsatz is HoellenEinsatz else 0
	_speicherfehler = Spielstand.speichere(welt, spielstand_pfad, laufend, messdaten, einsatz != null, einstieg)
	_zeige_schreibfehler()
	if not _speicherfehler.is_empty():
		push_error(_speicherfehler)
	return _speicherfehler.is_empty()


## Der Strategie-Teil für die Welt, die jetzt gilt.
func _baue_basis() -> void:
	if schirm != null:
		remove_child(schirm)
		schirm.queue_free()
	schirm = STRATEGIE.instantiate()
	schirm.welt = welt
	schirm.hoellenkarte.neue_kampf_werte = neue_kampf_werte
	if strategie_werte != null:
		schirm.werte = strategie_werte
	schirm.einsatz_gewaehlt.connect(_starte_einsatz)
	schirm.aktualisiert.connect(_neuer_stand)
	add_child(schirm)


## Der Strategie-Teil zeigt einen neuen Stand, etwa nach einer Handlung.
func _neuer_stand() -> void:
	_setze_strategietag()
	_zeiten.wechsle(Spielzeiten.Phase.BASIS if welt.ende.is_empty() else Spielzeiten.Phase.INAKTIV)
	_speichere()
	# Ein gescheiterter Export wird mit jedem neuen Stand erneut versucht.
	_schreibe_weltbericht(not _csv_fehler.is_empty())
	_zeige_ende()


## Nach dem Ende der Welt folgt kein Strategietag mehr.
func _setze_strategietag() -> void:
	if welt.ende.is_empty():
		_zeiten.setze_tag(welt.tag + 1, welt.bericht_mit_sturm_oder_durchbruch())


func _schreibe_weltbericht(nach_einsatz: bool = false) -> void:
	if (welt.ende.is_empty() and not nach_einsatz) or _welt_ohne_messdaten or _csv_geschrieben:
		return
	_csv_fehler = _zeiten.schreibe_csv(messordner_name, welt.seed_wert)
	_csv_geschrieben = not welt.ende.is_empty() and _csv_fehler.is_empty()
	_zeige_schreibfehler()
	if not _csv_fehler.is_empty():
		push_error(_csv_fehler)


## Offene Fehler von Spielstand und CSV stehen neben der Meldung der letzten Handlung.
func _zeige_schreibfehler() -> void:
	schirm.melde_speicherfehler("\n".join([_speicherfehler, _csv_fehler]).strip_edges())


## Der Spieler hat im Strategie-Teil einen Einsatz gewählt. Beginnt er nicht,
## bleibt die Basis im Bild und nennt den Grund.
func _starte_einsatz(option: Option, durch_pforte: bool) -> void:
	if einsatz != null:
		push_error("Der Einsatz %s beginnt nicht: Es läuft schon ein Einsatz." % option)
		return
	var szene: PackedScene = EINSAETZE.get(option.art)
	if szene == null:
		push_error("Für den Einsatz %s gibt es keine Szene." % option)
		schirm.melde("Für den Einsatz %s gibt es keine Szene." % option)
		return
	var neuer := szene.instantiate() as Einsatz
	neuer.welt = welt
	neuer.option = option
	if neuer is HoellenEinsatz:
		(neuer as HoellenEinsatz).sichere_abstieg = _speichere
		(neuer as HoellenEinsatz).durch_pforte = durch_pforte
	if neue_kampf_werte.is_valid():
		neuer.werte = neue_kampf_werte.call()
	neuer.beendet.connect(_einsatz_beendet)
	add_child(neuer)
	if not neuer.fehler.is_empty():
		# Den Grund hat der Einsatz schon in die Ausgabe geschrieben.
		remove_child(neuer)
		neuer.queue_free()
		schirm.melde("Der Einsatz beginnt nicht: %s" % neuer.fehler)
		return
	# Bevor der Held spielen kann, muss der laufende Einsatz gesichert sein.
	if not _speichere(option):
		remove_child(neuer)
		neuer.queue_free()
		return
	einsatz = neuer
	schirm.visible = false
	_zeiten.wechsle(Spielzeiten.Phase.EINSATZ)


## Die Welt hat den Ausgang verbucht oder abgelehnt. Ein Sicherungsfehler steht
## auf dem Ergebnisbildschirm.
func _einsatz_beendet(ausgang: Welt.Ausgang) -> void:
	var art: String = ausgang.art
	if not einsatz.fehler.is_empty():
		art = "abgelehnt"
	elif not welt.ende.is_empty():
		art = "weltende"
	_zeiten.beende_einsatz(einsatz.option, art, welt.tag + 1, einsatz.messwerte())
	_weiter.text = WEITER_TEXT
	einsatz.ungesichert = not _speichere()
	if einsatz.ungesichert:
		_weiter.text = "%s\nEingabetaste: zurück zur Basis und erneut sichern" % _speicherfehler
	_schreibe_weltbericht(true)
	if not _csv_fehler.is_empty():
		_weiter.text += "\n" + _csv_fehler
	# In der Hölle kommt die Zeile nicht vor der Tafel des Ergebnisses.
	var hoelle := einsatz as HoellenEinsatz
	_weiter.verzug = hoelle.hud.hinweis.wartezeit() if hoelle != null else 0.0
	_weiter.visible = true


func _zur_basis() -> void:
	remove_child(einsatz)
	einsatz.queue_free()
	einsatz = null
	_weiter.visible = false
	schirm.visible = true
	schirm.aktualisiere()
	_blende.color.a = 1.0
	create_tween().tween_property(_blende, "color:a", 0.0, 0.45)


## Das Ende der Welt steht über der Basis, mit dem Knopf für eine neue Welt.
## Der Strategie-Teil ruft das mit jedem neuen Stand auf.
func _zeige_ende() -> void:
	_ende.visible = einsatz == null and not welt.ende.is_empty()
	if _ende.visible:
		schirm.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
		_ende_titel.text = "Die Welt ist beendet"
		_ende_text.text = abschlussbericht(welt)
		if not _speicherfehler.is_empty():
			_ende_text.text += "\n\n" + _speicherfehler
		if not _csv_fehler.is_empty():
			_ende_text.text += "\n\n" + _csv_fehler


## Der Abschlussbericht einer beendeten Welt: Grund, Tage, Tode, Gerettete und
## nach einer Niederlage ihre größten Ursachen, die größte zuerst.
static func abschlussbericht(beendet: Welt) -> String:
	var zeilen: PackedStringArray = [
		"Grund: %s." % StrategieTeil.ENDE_TEXTE.get(beendet.ende, beendet.ende),
		"Spieltage: %d" % beendet.tag,
		"Tiefster Punkt: Stockwerk %d, Reihe %d" % [beendet.hoelle.tiefstes_stockwerk, beendet.hoelle.tiefste_reihe + 1],
		"Tode des Helden: %d" % beendet.held.tode,
		"Gerettete: %d" % roundi(beendet.gerettete),
	]
	if not beendet.ursachen.is_empty():
		var gefallen: String = ""
		for abschnitt in beendet.front.abschnitte:
			if abschnitt.gefallen:
				gefallen = "Abschnitt %d ist gefallen. " % (abschnitt.nummer + 1)
		zeilen.append("")
		var kopf: String = "Die größte Ursache:" if beendet.ursachen.size() == 1 else "Die größten Ursachen:"
		zeilen.append(gefallen + kopf)
		for i in beendet.ursachen.size():
			var name_ursache: String = beendet.ursachen[i]
			if not URSACHEN_TEXTE.has(name_ursache):
				push_error("Für die Ursache %s fehlt ein Satz in Spiel.URSACHEN_TEXTE." % name_ursache)
			zeilen.append("%d. %s" % [i + 1, URSACHEN_TEXTE.get(name_ursache, name_ursache)])
		zeilen.append("")
	zeilen.append("Seed der Welt: %d" % beendet.seed_wert)
	return "\n".join(zeilen)


func _lege_taste_an() -> void:
	if InputMap.has_action("weiter"):
		return
	InputMap.add_action("weiter")
	for taste: Key in [KEY_ENTER, KEY_KP_ENTER]:
		var ereignis := InputEventKey.new()
		ereignis.physical_keycode = taste
		InputMap.action_add_event("weiter", ereignis)


## Die Anzeige des Spiels liegt über Basis und Einsatz: das Ende der Welt und
## der Hinweis, der nach einem Einsatz zurück in die Basis führt.
func _baue_anzeige() -> void:
	var ebene := CanvasLayer.new()
	ebene.layer = 2
	add_child(ebene)

	# Der Schleier dunkelt die Basis ab und fängt Klicks auf ihre Knöpfe ab.
	_ende = ColorRect.new()
	_ende.name = "Ende"
	_ende.color = Color(0.0, 0.0, 0.0, 0.6)
	_ende.theme = THEMA
	_ende.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ende.visible = false
	ebene.add_child(_ende)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ende.add_child(mitte)
	var feld := PanelContainer.new()
	mitte.add_child(feld)
	var inhalt := VBoxContainer.new()
	feld.add_child(inhalt)
	_ende_titel = Label.new()
	_ende_titel.name = "EndeTitel"
	_ende_titel.theme_type_variation = &"Ueberschrift"
	inhalt.add_child(_ende_titel)
	_ende_text = Label.new()
	_ende_text.name = "EndeText"
	_ende_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ende_text.custom_minimum_size.x = 640.0
	inhalt.add_child(_ende_text)
	var knopf := Button.new()
	knopf.name = "NeueWelt"
	knopf.text = "Neue Welt"
	knopf.pressed.connect(neue_welt)
	inhalt.add_child(knopf)

	_weiter = Weiterzeile.new()
	_weiter.name = "Weiter"
	_weiter.text = WEITER_TEXT
	ebene.add_child(_weiter)

	# Aus dem Dunkel des Ergebnisses zurück zur Basis. Klicks gehen hindurch.
	_blende = ColorRect.new()
	_blende.name = "Blende"
	_blende.color = Color(0.02, 0.012, 0.014, 0.0)
	_blende.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blende.set_anchors_preset(Control.PRESET_FULL_RECT)
	ebene.add_child(_blende)
