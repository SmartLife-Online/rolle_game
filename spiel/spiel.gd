class_name Spiel
extends Node
## Die Hauptszene: führt durch eine ganze Welt. Sie beginnt eine Welt mit Seed
## und wechselt zwischen dem Strategie-Teil der Basis und den Einsätzen des
## Helden, bis die Welt endet. Danach lässt sich eine neue Welt beginnen.
##
## Alle Regeln stehen in der Welt (sim/welt.gd). Der Strategie-Teil meldet die
## Wahl eines Einsatzes, der Einsatz meldet seinen Ausgang selbst der Welt. Sein
## Ergebnis bleibt im Bild, bis die Eingabetaste zurück in die Basis führt. Nach
## einem Tod zeigt der Strategie-Teil die Regeneration, ihre Tage vergehen dort
## mit „Tag beenden“.
##
## Einen Spielstand gibt es noch nicht: Wer das Spiel beendet, verliert die Welt.
##
## Tests setzen `welt` und `neue_kampf_werte` vor add_child(). Ohne gesetzte
## Welt beginnt eine neue.

const STRATEGIE: PackedScene = preload("res://spiel/strategie.tscn")
const THEMA: Theme = preload("res://spiel/thema.tres")
## Die Szene je Einsatzart aus Welt.optionen_held().
const EINSAETZE: Dictionary[String, PackedScene] = {
	"energie": preload("res://spiel/hoellen_einsatz.tscn"),
	"verteidigen": preload("res://spiel/verteidigungs_einsatz.tscn"),
}
## Ein Satz je Ursache aus Front.Abschnitt.ursachen für den Abschlussbericht.
const URSACHEN_TEXTE: Dictionary[String, String] = {
	"truppenmangel": "Zu wenige Verteidiger: Truppen, Befestigung und Held waren schwächer als zu Beginn der Welt.",
	"schuebe": "Stärkere Dämonen: Mit jedem Schub hat der Fürst den Druck auf die Front erhöht.",
	"stuerme": "Stürme: Dämonenheere, die sich vor dem Abschnitt gesammelt hatten, haben ihn gestürmt.",
	"portale": "Offene Portale: Durch Portale kamen zusätzliche Dämonen an den Abschnitt.",
	"durchbrueche": "Durchbrüche: Solange ein Durchbruch offen war, hat er die Linie jeden Tag zusätzlich geschwächt.",
}

var welt: Welt
## Liefert die Kampfwerte für einen Einsatz. Ohne sie legt jeder Einsatz seine
## eigenen an. Jeder braucht eigene, weil die Höllentiefe die Maße ihrer Räume
## hineinschreibt.
var neue_kampf_werte: Callable
## Der Strategie-Teil der laufenden Welt.
var schirm: StrategieTeil
## Der Einsatz, den der Held gerade spielt. null in der Basis.
var einsatz: Einsatz

var _ende: ColorRect
var _ende_text: Label
var _weiter: Label


func _ready() -> void:
	_lege_taste_an()
	_baue_anzeige()
	if welt == null:
		neue_welt()
	else:
		_baue_basis()


func _process(_delta: float) -> void:
	if einsatz != null and einsatz.ausgang != null and Input.is_action_just_pressed("weiter"):
		_zur_basis()


## Beginnt eine neue Welt mit gewürfeltem Seed. Der Knopf dafür steht erst nach
## dem Ende einer Welt im Bild.
func neue_welt() -> void:
	var seed_wert: int = randi()
	print("Neue Welt mit Seed %d" % seed_wert)
	welt = Welt.new(SimWerte.new(), seed_wert, StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)
	_baue_basis()


## Der Strategie-Teil für die Welt, die jetzt gilt.
func _baue_basis() -> void:
	if schirm != null:
		remove_child(schirm)
		schirm.queue_free()
	schirm = STRATEGIE.instantiate()
	schirm.welt = welt
	schirm.einsatz_gewaehlt.connect(_starte_einsatz)
	schirm.aktualisiert.connect(_zeige_ende)
	add_child(schirm)


## Der Spieler hat im Strategie-Teil einen Einsatz gewählt. Beginnt er nicht,
## bleibt die Basis im Bild und nennt den Grund.
func _starte_einsatz(option: Option) -> void:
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
	einsatz = neuer
	schirm.visible = false


func _einsatz_beendet(_ausgang: Welt.Ausgang) -> void:
	_weiter.visible = true


func _zur_basis() -> void:
	remove_child(einsatz)
	einsatz.queue_free()
	einsatz = null
	_weiter.visible = false
	schirm.visible = true
	schirm.aktualisiere()


## Das Ende der Welt steht über der Basis, mit dem Knopf für eine neue Welt.
## Der Strategie-Teil ruft das mit jedem neuen Stand auf.
func _zeige_ende() -> void:
	_ende.visible = einsatz == null and not welt.ende.is_empty()
	if _ende.visible:
		schirm.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
		_ende_text.text = abschlussbericht(welt)


## Der Abschlussbericht einer beendeten Welt: Grund, Tage, Tode, Gerettete und
## nach einer Niederlage ihre größten Ursachen, die größte zuerst.
static func abschlussbericht(beendet: Welt) -> String:
	var zeilen: PackedStringArray = [
		"Grund: %s." % StrategieTeil.ENDE_TEXTE.get(beendet.ende, beendet.ende),
		"Spieltage: %d" % beendet.tag,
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
	var titel := Label.new()
	titel.theme_type_variation = &"Ueberschrift"
	titel.text = "Die Welt ist beendet"
	inhalt.add_child(titel)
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

	_weiter = Label.new()
	_weiter.name = "Weiter"
	_weiter.text = "Eingabetaste: zurück zur Basis"
	_weiter.add_theme_font_size_override("font_size", 26)
	_weiter.add_theme_color_override("font_color", Color(1.0, 0.85, 0.7))
	_weiter.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	_weiter.add_theme_constant_override("outline_size", 4)
	_weiter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_weiter.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_weiter.offset_top = -120.0
	_weiter.offset_bottom = -80.0
	_weiter.visible = false
	ebene.add_child(_weiter)
