class_name Heldenbogen
extends ScrollContainer
## Der Heldenbogen der Basis: Stufe, eigene Energie, Kosten der nächsten Stufe,
## freie Punkte und die Attribute des Helden.
##
## Die Ansicht kennt keine Regel. Sie liest die Welt und meldet die Wahl des
## Spielers als Signal. Der Strategie-Teil legt sie an, führt die Handlung in der
## Welt aus und ruft danach `aktualisiere()` auf. So stehen Meldungen der Welt
## unten im Bild, und das Spiel sichert nach jeder Handlung. Das Aussehen kommt
## aus dem Theme des Strategie-Teils. Wer den Heldenbogen einbettet, setzt `welt`
## vor add_child().

## Der Spieler will mit eigener Energie aufsteigen. Die Welt ist noch unverändert.
signal aufstieg_gewaehlt
## Der Spieler will einen freien Punkt auf das Attribut setzen, ein Schlüssel aus SimHeld.attribute.
signal attribut_gewaehlt(name_attribut: String)

## Der Name im Bild je Attribut aus SimHeld.attribute.
const ATTRIBUT_NAMEN: Dictionary[String, String] = {
	"staerke": "Stärke",
	"zaehigkeit": "Zähigkeit",
	"macht": "Macht",
}

var welt: Welt

var _stufe: Label
var _energie: Label
var _kosten: Label
var _rueckhalt: Label
var _frei: Label
var _attribute: Dictionary[String, Label] = {}
var _namen: Dictionary[String, String] = {}


func _ready() -> void:
	_baue()
	aktualisiere()


## Zeigt den Stand des Helden aus der Welt.
func aktualisiere() -> void:
	var held: SimHeld = welt.held
	_stufe.text = "Heldenstufe: %d" % held.kraft
	_energie.text = "Eigene Energie: %s" % energie_text(held.energie)
	_kosten.text = "Nächste Stufe: %s Energie" % _zahl(held.aufstiegskosten())
	_rueckhalt.text = "Jeder Aufstieg senkt den Rückhalt der Kirche um %s, höchstens bis 0. Er steht bei %s." % [
			str(welt.werte.kraft_rueckhalt).replace(".", ","), _zahl(welt.rueckhalt)]
	_frei.text = "Freie Attributpunkte: %d" % held.freie_attributpunkte()
	for schluessel: String in _attribute:
		_attribute[schluessel].text = "%s: %d" % [_namen[schluessel], held.attribute[schluessel]]


## Basis und Heldenbogen zeigen nur die verfügbaren Zehntel eigener Energie.
static func energie_text(wert: float) -> String:
	return _zahl(floorf((wert + SimWerte.KRAFT_ENERGIE_TOLERANZ) * 10.0) / 10.0)


static func _zahl(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


# --- Aufbau ---------------------------------------------------------------


func _baue() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var alles := VBoxContainer.new()
	alles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(alles)
	var oben := HBoxContainer.new()
	alles.add_child(oben)

	var stufe: VBoxContainer = _feld(oben, "Stufe")
	_stufe = _text(stufe, "HeldStufe")
	_energie = _text(stufe, "HeldEnergie")
	_kosten = _text(stufe, "HeldKosten")
	_knopf(stufe, "Aufsteigen", "Aufsteigen", func() -> void: aufstieg_gewaehlt.emit())
	_rueckhalt = _text(stufe, "HeldRueckhalt", &"Hinweis")

	var attribute: VBoxContainer = _feld(oben, "Attribute")
	_frei = _text(attribute, "FreiePunkte")
	for schluessel: String in welt.held.attribute:
		if not ATTRIBUT_NAMEN.has(schluessel):
			push_error("Für das Attribut %s fehlt ein Name in Heldenbogen.ATTRIBUT_NAMEN." % schluessel)
		_namen[schluessel] = ATTRIBUT_NAMEN.get(schluessel, schluessel)
		var zeile := HBoxContainer.new()
		attribute.add_child(zeile)
		_attribute[schluessel] = _text(zeile, "Attribut_%s" % schluessel)
		_attribute[schluessel].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_knopf(zeile, "Verteilen_%s" % schluessel, "Punkt auf %s" % _namen[schluessel],
				func() -> void: attribut_gewaehlt.emit(schluessel))
	_text(attribute, "AttributHinweis", &"Hinweis").text = "Stärke: Schaden der Schläge. Zähigkeit: Leben. " \
			+ "Macht: Glut und Schaden der Zauber. Im Kampf wirken die Attribute noch nicht."


## Ein umrandetes Feld mit Titel. Liefert den Behälter für seinen Inhalt.
func _feld(elter: Node, titel: String) -> VBoxContainer:
	var feld := PanelContainer.new()
	feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elter.add_child(feld)
	var inhalt := VBoxContainer.new()
	feld.add_child(inhalt)
	_text(inhalt, "Titel", &"Titel").text = titel
	return inhalt


func _text(elter: Node, knoten_name: String, variante: StringName = &"") -> Label:
	var text := Label.new()
	text.name = knoten_name
	text.theme_type_variation = variante
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elter.add_child(text)
	return text


func _knopf(elter: Node, knoten_name: String, beschriftung: String, aktion: Callable) -> Button:
	var knopf := Button.new()
	knopf.name = knoten_name
	knopf.text = beschriftung
	knopf.pressed.connect(aktion)
	elter.add_child(knopf)
	return knopf
