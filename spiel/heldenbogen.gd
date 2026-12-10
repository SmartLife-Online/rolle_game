class_name Heldenbogen
extends ScrollContainer
## Der Heldenbogen der Basis: Stufe, eigene Energie, Kosten der nächsten Stufe,
## freie Punkte und die Attribute des Helden. Je Attribut steht, was der nächste
## Punkt bewirkt, daneben die Kampfwerte, mit denen der Held in den Einsatz geht.
## Beides bildet HeldWerte, wie im Einsatz.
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
## Die Kampfwerte im Bild, in der Reihenfolge von _kampfwerte().
const KAMPFWERTE: Array[String] = ["Leben", "Schlagfolge", "Schwerer Schlag", "Glut", "Dämonischer Stoß"]

var welt: Welt

var _stufe: Label
var _energie: Label
var _kosten: Label
var _rueckhalt: Label
var _frei: Label
var _attribute: Dictionary[String, Label] = {}
var _naechster: Dictionary[String, Label] = {}
var _namen: Dictionary[String, String] = {}
var _kampfwerte_text: Label
## Der Grund, aus dem HeldWerte den zuletzt gefragten Stand ablehnt, sonst leer.
var _kampf_fehler: String = ""
## Die letzte Meldung von HeldWerte in der Ausgabe, damit sie dort einmal steht.
var _gemeldet: String = ""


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
	var jetzt: PackedStringArray = _kampfwerte(held.attribute)
	var zeilen: PackedStringArray = []
	for nr: int in jetzt.size():
		zeilen.append("%s: %s" % [KAMPFWERTE[nr], jetzt[nr]])
	# Die Vorschau fragt HeldWerte erneut und überschreibt _kampf_fehler.
	var fehler_jetzt: String = _kampf_fehler
	_kampfwerte_text.text = fehler_jetzt if jetzt.is_empty() else "\n".join(zeilen)
	for schluessel: String in _attribute:
		_attribute[schluessel].text = "%s: %d" % [_namen[schluessel], held.attribute[schluessel]]
		_naechster[schluessel].text = fehler_jetzt if jetzt.is_empty() else _naechster_punkt(held.attribute, schluessel, jetzt)


## Die Kampfwerte eines Helden mit diesen Attributen, ein Text je Eintrag von
## KAMPFWERTE. HeldWerte bildet sie aus frischen Werten, wie sie ein Einsatz im
## Spiel bekommt. Lehnt HeldWerte den Stand ab, bleibt die Liste leer, der Grund
## steht in `_kampf_fehler` und einmal in der Ausgabe.
func _kampfwerte(attribute: Dictionary[String, int]) -> PackedStringArray:
	var werte := KampfWerte.new()
	_kampf_fehler = HeldWerte.wende_an(werte, attribute)
	if not _kampf_fehler.is_empty():
		if _kampf_fehler != _gemeldet:
			_gemeldet = _kampf_fehler
			push_error("Der Heldenbogen zeigt keine Kampfwerte: %s" % _kampf_fehler)
		return []
	var schlaege: PackedStringArray = []
	for schaden: float in werte.schlag_schaden:
		schlaege.append(_wert(schaden))
	return [
		_wert(werte.held_leben),
		"%s Schaden" % " · ".join(schlaege),
		"%s bis %s Schaden" % [_wert(werte.schwer_schaden_min), _wert(werte.schwer_schaden_max)],
		_wert(werte.glut_max),
		"%s Schaden" % _wert(werte.stoss_schaden),
	]


## Was ein weiterer Punkt auf dem Attribut bewirkt: die Kampfwerte, die sich
## gegenüber `jetzt` ändern, mit ihrem neuen Wert. `jetzt` sind die Kampfwerte
## eines gültigen Stands.
func _naechster_punkt(attribute: Dictionary[String, int], schluessel: String, jetzt: PackedStringArray) -> String:
	var mehr: Dictionary[String, int] = attribute.duplicate()
	mehr[schluessel] += 1
	var dann: PackedStringArray = _kampfwerte(mehr)
	if dann.is_empty():
		return _kampf_fehler
	var aenderungen: PackedStringArray = []
	for nr: int in dann.size():
		if dann[nr] != jetzt[nr]:
			aenderungen.append("%s %s" % [KAMPFWERTE[nr], dann[nr]])
	return "Nächster Punkt: %s" % ("keine Wirkung im Kampf" if aenderungen.is_empty() else ", ".join(aenderungen))


## Basis und Heldenbogen zeigen nur die verfügbaren Zehntel eigener Energie.
static func energie_text(wert: float) -> String:
	return _zahl(floorf((wert + SimWerte.KRAFT_ENERGIE_TOLERANZ) * 10.0) / 10.0)


static func _zahl(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


## Ein Kampfwert: eine ganze Zahl ohne Nachkommastelle, sonst mit einer.
static func _wert(wert: float) -> String:
	return str(roundi(wert)) if is_equal_approx(wert, roundf(wert)) else _zahl(wert)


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
		_naechster[schluessel] = _text(attribute, "Naechster_%s" % schluessel, &"Hinweis")

	var kampf: VBoxContainer = _feld(oben, "Kampfwerte")
	_kampfwerte_text = _text(kampf, "Kampfwerte")
	_text(kampf, "KampfwerteHinweis", &"Hinweis").text = "Mit diesen Werten geht der Held in den Einsatz. " \
			+ "Stärke hebt den Schaden der Schläge, Zähigkeit das Leben, Macht die Glut und den Schaden der Zauber."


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
