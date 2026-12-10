class_name Heldenbogen
extends ScrollContainer
## Der Heldenbogen der Basis: Stufe, eigene Energie, Kosten der nächsten Stufe,
## freie Punkte und die Attribute des Helden. Je Attribut steht, was der nächste
## Punkt bewirkt, daneben die Kampfwerte, mit denen der Held in den Einsatz geht.
## Beides bildet HeldWerte, wie im Einsatz. Darunter stehen die Zweige der
## Talente: je Talent, ob es gewählt, wählbar oder gesperrt ist, und was es bewirkt.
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
## Der Spieler will das nächste Talent des Zweigs wählen, ein Schlüssel aus SimHeld.talente.
signal talent_gewaehlt(zweig: String)

## Der Name im Bild je Attribut aus SimHeld.attribute.
const ATTRIBUT_NAMEN: Dictionary[String, String] = {
	"staerke": "Stärke",
	"zaehigkeit": "Zähigkeit",
	"macht": "Macht",
}
## Der Name im Bild je Zweig aus SimHeld.talente.
const ZWEIG_NAMEN: Dictionary[String, String] = {
	"klinge": "Klinge",
	"bollwerk": "Bollwerk",
	"hoellenmacht": "Höllenmacht",
}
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
var _frei_talente: Label
## Je Zweig die Zeilen seiner Talente in ihrer Reihenfolge (Label) und ihre Namen.
var _talente: Dictionary[String, Array] = {}
var _talent_namen: Dictionary[String, PackedStringArray] = {}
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
	var jetzt: Dictionary[String, String] = _kampfwerte(held.attribute)
	var zeilen: PackedStringArray = []
	for kampfwert: String in jetzt:
		zeilen.append("%s: %s" % [kampfwert, jetzt[kampfwert]])
	# Die Vorschau fragt HeldWerte erneut und überschreibt _kampf_fehler.
	var fehler_jetzt: String = _kampf_fehler
	_kampfwerte_text.text = fehler_jetzt if jetzt.is_empty() else "\n".join(zeilen)
	for schluessel: String in _attribute:
		_attribute[schluessel].text = "%s: %d" % [_namen[schluessel], held.attribute[schluessel]]
		_naechster[schluessel].text = fehler_jetzt if jetzt.is_empty() else _naechster_punkt(held.attribute, schluessel, jetzt)
	_frei_talente.text = "Freie Talentpunkte: %d" % held.freie_talentpunkte()
	for zweig: String in _talente:
		var gewaehlt: int = held.talente[zweig]
		var waehlbar: bool = welt.pruefe_talent(zweig).is_empty()
		for nr: int in _talente[zweig].size():
			var stand: String = "Gewählt" if nr < gewaehlt else ("Wählbar" if nr == gewaehlt and waehlbar else "Gesperrt")
			(_talente[zweig][nr] as Label).text = "%s: %s" % [stand, _talent_namen[zweig][nr]]


## Die Kampfwerte eines Helden mit diesen Attributen und den Talenten der Welt,
## Name im Bild → Text, in der Reihenfolge im Bild. Eine Fähigkeit aus Talenten
## steht nur darin, wenn sie freigeschaltet ist. HeldWerte bildet die Werte aus
## frischen Werten, wie sie ein Einsatz im Spiel bekommt. Lehnt HeldWerte den
## Stand ab, bleibt die Liste leer, der Grund steht in `_kampf_fehler` und einmal
## in der Ausgabe.
func _kampfwerte(attribute: Dictionary[String, int]) -> Dictionary[String, String]:
	var werte := KampfWerte.new()
	_kampf_fehler = HeldWerte.wende_an(werte, attribute, welt.held.talente)
	if not _kampf_fehler.is_empty():
		if _kampf_fehler != _gemeldet:
			_gemeldet = _kampf_fehler
			push_error("Der Heldenbogen zeigt keine Kampfwerte: %s" % _kampf_fehler)
		return {}
	var schlaege: PackedStringArray = []
	for schaden: float in werte.schlag_schaden:
		schlaege.append(_wert(schaden))
	var liste: Dictionary[String, String] = {
		"Leben": _wert(werte.held_leben),
		"Schlagfolge": "%s Schaden" % " · ".join(schlaege),
		"Schwerer Schlag": "%s bis %s Schaden" % [_wert(werte.schwer_schaden_min), _wert(werte.schwer_schaden_max)],
		"Glut": _wert(werte.glut_max),
		"Dämonischer Stoß": "%s Schaden" % _wert(werte.stoss_schaden),
	}
	if werte.rundumschlag_frei:
		liste["Rundumschlag"] = "%s Schaden" % _wert(werte.rundumschlag_schaden)
	return liste


## Was ein weiterer Punkt auf dem Attribut bewirkt: die Kampfwerte, die sich
## gegenüber `jetzt` ändern, mit ihrem neuen Wert. `jetzt` sind die Kampfwerte
## eines gültigen Stands.
func _naechster_punkt(attribute: Dictionary[String, int], schluessel: String, jetzt: Dictionary[String, String]) -> String:
	var mehr: Dictionary[String, int] = attribute.duplicate()
	mehr[schluessel] += 1
	var dann: Dictionary[String, String] = _kampfwerte(mehr)
	if dann.is_empty():
		return _kampf_fehler
	var aenderungen: PackedStringArray = []
	for kampfwert: String in dann:
		if dann[kampfwert] != jetzt[kampfwert]:
			aenderungen.append("%s %s" % [kampfwert, dann[kampfwert]])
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
	_text(kampf, "KampfwerteHinweis", &"Hinweis").text = "Mit diesen Werten geht der Held in den Einsatz, Talente eingerechnet. " \
			+ "Stärke hebt den Schaden der Schläge, Zähigkeit das Leben, Macht die Glut und den Schaden der Zauber."

	var talente: VBoxContainer = _feld(alles, "Talente")
	_frei_talente = _text(talente, "FreieTalentpunkte")
	_text(talente, "TalenteHinweis", &"Hinweis").text = "Jedes Talent kostet einen Talentpunkt. " \
			+ "Ein Zweig wird von oben nach unten gewählt."
	var zweige := HBoxContainer.new()
	talente.add_child(zweige)
	var im_kampf: Dictionary[String, Array] = KampfWerte.new().talente
	for zweig: String in welt.held.talente:
		if not ZWEIG_NAMEN.has(zweig):
			push_error("Für den Zweig %s fehlt ein Name in Heldenbogen.ZWEIG_NAMEN." % zweig)
		var spalte: VBoxContainer = _feld(zweige, ZWEIG_NAMEN.get(zweig, zweig))
		# Der Knopf steht oben, damit er ohne Scrollen erreichbar bleibt.
		_knopf(spalte, "Waehlen_%s" % zweig, "Nächstes Talent wählen", func() -> void: talent_gewaehlt.emit(zweig))
		var eintraege: Array = im_kampf.get(zweig, [])
		var zeilen: Array[Label] = []
		var namen: PackedStringArray = []
		for nr: int in welt.werte.held_talente_je_zweig[zweig]:
			var talent_name: String = "Talent %d" % (nr + 1)
			var beschreibung: String = "Name und Beschreibung fehlen in KampfWerte.talente."
			if nr < eintraege.size():
				var talent := eintraege[nr] as KampfWerte.Talent
				talent_name = talent.name
				beschreibung = talent.beschreibung
			else:
				push_error("Für Talent %d im Zweig %s fehlt der Eintrag in KampfWerte.talente." % [nr + 1, zweig])
			namen.append(talent_name)
			zeilen.append(_text(spalte, "Talent_%s_%d" % [zweig, nr + 1]))
			_text(spalte, "Beschreibung_%s_%d" % [zweig, nr + 1], &"Hinweis").text = beschreibung
		_talente[zweig] = zeilen
		_talent_namen[zweig] = namen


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
