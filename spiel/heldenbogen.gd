class_name Heldenbogen
extends ScrollContainer
## Der Heldenbogen der Basis: Stufe, eigene Energie, Kosten der nächsten Stufe,
## freie Punkte und die Attribute des Helden. Je Attribut steht, was der nächste
## Punkt bewirkt, daneben die Kampfwerte, mit denen der Held in den Einsatz geht.
## Beides bildet HeldWerte, wie im Einsatz. Darunter stehen die Zweige der
## Talente: je Talent, ob es gewählt, wählbar oder gesperrt ist, und was es bewirkt.
## Dazwischen steht die Ausrüstung: je Platz der angelegte Gegenstand und darunter
## die Gegenstände des Rucksacks für diesen Platz, mit dem Unterschied zum angelegten.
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
## Der Spieler will den Gegenstand an dieser Stelle von SimHeld.rucksack anlegen.
signal anlegen_gewaehlt(index: int)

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
## Die Endung des Eigenschaftsworts vor dem Platz, etwa „Seltener Helm“, je Platz
## aus SimWerte.GEGENSTAND_PLAETZE.
const PLATZ_ENDUNGEN: Dictionary[String, String] = {"waffe": "e", "ruestung": "e", "helm": "er", "amulett": "es"}
## Die Variante des Themes mit der Farbe je Seltenheit aus SimWerte.GEGENSTAND_SELTENHEITEN.
const SELTENHEIT_VARIANTEN: Dictionary[String, StringName] = {
	"gewoehnlich": &"Gewoehnlich",
	"selten": &"Selten",
	"aussergewoehnlich": &"Aussergewoehnlich",
}

var welt: Welt

var _stufe: Label
var _augenhoehe: Label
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
var _rucksack_stand: Label
var _rucksack_fehler: Label
## Je Platz der angelegte Gegenstand, seine Boni und das Fach für die Gegenstände
## des Rucksacks, die auf diesen Platz gehören.
var _angelegt: Dictionary[String, Label] = {}
var _angelegt_boni: Dictionary[String, Label] = {}
var _faecher: Dictionary[String, VBoxContainer] = {}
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
	var kosten: float = held.aufstiegskosten()
	_kosten.text = "Nächste Stufe: %s Energie" % ("%.2f" % kosten).replace(".", ",")
	if held.hat_aufstiegsenergie(kosten):
		_kosten.text += " (verfügbar)"
	_rueckhalt.text = "Erst über Augenhöhe %s sinkt der Rückhalt der Kirche wieder. Jedes weitere Stockwerk kostet %s Rückhalt, auch anteilig. Aktuell %s, mindestens 0." % [
			_zahl(welt.abgerechnete_augenhoehe), str(welt.werte.kraft_rueckhalt * welt.werte.front_stufen_je_stockwerk).replace(".", ","),
			_zahl(welt.rueckhalt)]
	_frei.text = "Freie Attributpunkte: %d" % held.freie_attributpunkte()
	var wirksam: Dictionary[String, int] = held.wirksame_attribute()
	var jetzt: Dictionary[String, String] = _kampfwerte(wirksam)
	var zeilen: PackedStringArray = []
	for kampfwert: String in jetzt:
		zeilen.append("%s: %s" % [kampfwert, jetzt[kampfwert]])
	# Die Vorschau fragt HeldWerte erneut und überschreibt _kampf_fehler.
	var fehler_jetzt: String = _kampf_fehler
	_augenhoehe.text = "" if jetzt.is_empty() else "Augenhöhe: %s" % _zahl(held.augenhoehe())
	_kampfwerte_text.text = fehler_jetzt if jetzt.is_empty() else "\n".join(zeilen)
	for schluessel: String in _attribute:
		var bonus: int = wirksam[schluessel] - held.attribute[schluessel]
		_attribute[schluessel].text = "%s: %d%s" % [_namen[schluessel], held.attribute[schluessel],
				"" if bonus == 0 else " %+d Ausrüstung" % bonus]
		_naechster[schluessel].text = fehler_jetzt if jetzt.is_empty() else _naechster_punkt(wirksam, schluessel, jetzt)
	_zeige_ausruestung()
	_frei_talente.text = "Freie Talentpunkte: %d" % held.freie_talentpunkte()
	var talentstufe: int = held.naechste_talentstufe()
	if talentstufe > 0:
		_frei_talente.text += ", den nächsten bringt Heldenstufe %d" % talentstufe
	for zweig: String in _talente:
		var gewaehlt: int = held.talente[zweig]
		var waehlbar: bool = welt.pruefe_talent(zweig).is_empty()
		for nr: int in _talente[zweig].size():
			var stand: String = "Gewählt" if nr < gewaehlt else ("Wählbar" if nr == gewaehlt and waehlbar else "Gesperrt")
			(_talente[zweig][nr] as Label).text = "%s: %s" % [stand, _talent_namen[zweig][nr]]


## Die Kampfwerte eines Helden mit diesen wirksamen Attributen und den Talenten der Welt,
## Name im Bild → Text, in der Reihenfolge im Bild. Eine Fähigkeit aus Talenten
## steht nur darin, wenn sie freigeschaltet ist. HeldWerte bildet die Werte aus
## frischen Werten, wie sie ein Einsatz im Spiel bekommt. Lehnt HeldWerte den
## Stand ab, bleibt die Liste leer, der Grund steht in `_kampf_fehler` und einmal
## in der Ausgabe.
func _kampfwerte(attribute: Dictionary[String, int]) -> Dictionary[String, String]:
	var werte := KampfWerte.new()
	_kampf_fehler = HeldWerte.wende_an(werte, attribute, welt.held.talente, welt.held)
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
	if werte.feuerlanze_frei:
		liste["Feuerlanze"] = "%s Schaden" % _wert(werte.feuerlanze_schaden)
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


## Zeigt je Platz den angelegten Gegenstand und darunter die Gegenstände des
## Rucksacks für diesen Platz. Einen Gegenstand im Rucksack, der nicht gilt, nennt
## eine Meldung mit seiner Stelle und dem Grund.
func _zeige_ausruestung() -> void:
	var held: SimHeld = welt.held
	_rucksack_stand.text = "Im Rucksack: %s" % (
			"1 Gegenstand" if held.rucksack.size() == 1 else "%d Gegenstände" % held.rucksack.size())
	for platz: String in _faecher:
		var angelegt: Dictionary = held.plaetze[platz]
		_angelegt[platz].text = "Angelegt: %s" % ("nichts" if angelegt.is_empty() else gegenstand_name(angelegt))
		_angelegt[platz].theme_type_variation = &"Hinweis" if angelegt.is_empty() else SELTENHEIT_VARIANTEN[angelegt["seltenheit"]]
		_angelegt_boni[platz].text = "" if angelegt.is_empty() else _gegenstandswerte(angelegt)
		_angelegt_boni[platz].visible = not angelegt.is_empty()
		for knoten: Node in _faecher[platz].get_children():
			_faecher[platz].remove_child(knoten)
			knoten.queue_free()
	var ungueltig: PackedStringArray = []
	for index: int in held.rucksack.size():
		var gegenstand: Dictionary = held.rucksack[index]
		var mangel: String = Gegenstand.pruefe(gegenstand)
		if not mangel.is_empty():
			ungueltig.append("Der Gegenstand an Stelle %d des Rucksacks ist ungültig. %s" % [index, mangel])
			continue
		var fach: VBoxContainer = _faecher[gegenstand["platz"]]
		_text(fach, "Gegenstand_%d" % index, SELTENHEIT_VARIANTEN[gegenstand["seltenheit"]]).text = gegenstand_name(gegenstand)
		_text(fach, "Boni_%d" % index).text = _gegenstandswerte(gegenstand)
		_text(fach, "Unterschied_%d" % index, &"Hinweis").text = _unterschied(gegenstand, held.plaetze[gegenstand["platz"]])
		_knopf(fach, "Anlegen_%d" % index, "Anlegen", func() -> void: anlegen_gewaehlt.emit(index))
	_rucksack_fehler.text = "\n".join(ungueltig)
	_rucksack_fehler.visible = not ungueltig.is_empty()


## Der Name eines geprüften Gegenstands aus Seltenheit, Platz und Güte, etwa
## „Seltener Helm der Güte 3“. Er entsteht nur für die Anzeige, der Gegenstand
## selbst trägt keinen.
static func gegenstand_name(gegenstand: Dictionary) -> String:
	var platz: String = gegenstand["platz"]
	var seltenheit: String = HoellenEinsatz.SELTENHEIT_TEXTE[gegenstand["seltenheit"]]
	return "%s%s%s %s der Güte %d" % [seltenheit.left(1).to_upper(), seltenheit.substr(1), PLATZ_ENDUNGEN[platz],
			HoellenEinsatz.PLATZ_TEXTE[platz], gegenstand["guete"]]


## Die Boni eines geprüften Gegenstands je Attribut. Zwei Boni auf dasselbe
## Attribut zählen zusammen. Ein freier Platz hat keine.
static func boni_je_attribut(gegenstand: Dictionary) -> Dictionary[String, int]:
	var summen: Dictionary[String, int] = {}
	for bonus: Dictionary in gegenstand.get("boni", []):
		var name_attribut: String = bonus["attribut"]
		var betrag: int = bonus["betrag"]
		summen[name_attribut] = summen.get(name_attribut, 0) + betrag
	return summen


## Punkte je Attribut als Text in der Reihenfolge im Bild, etwa „Stärke +3, Macht -1“.
## Ein Attribut mit 0 Punkten steht nicht darin.
func _boni_text(punkte: Dictionary[String, int]) -> String:
	var teile: PackedStringArray = []
	for schluessel: String in _namen:
		if punkte.get(schluessel, 0) != 0:
			teile.append("%s %+d" % [_namen[schluessel], punkte[schluessel]])
	return ", ".join(teile)


func _gegenstandswerte(gegenstand: Dictionary) -> String:
	var art: String = SimWerte.GEGENSTAND_ATTRIBUT[gegenstand["platz"]]
	var name_wert: String = {"staerke": "Schlagschaden", "zaehigkeit": "Leben", "macht": "Zauberschaden"}[art]
	return "Grundwert: +%s %% %s\n%s" % [_zahl(100.0 * Gegenstand.grundwert(welt.werte, gegenstand)),
			name_wert, _boni_text(boni_je_attribut(gegenstand))]


## Was sich je Attribut ändert, wenn dieser Gegenstand den angelegten ersetzt.
func _unterschied(gegenstand: Dictionary, angelegt: Dictionary) -> String:
	if angelegt.is_empty():
		return "Der Platz ist frei."
	var neu: Dictionary[String, int] = boni_je_attribut(gegenstand)
	var bisher: Dictionary[String, int] = boni_je_attribut(angelegt)
	var unterschied: Dictionary[String, int] = {}
	for schluessel: String in _namen:
		unterschied[schluessel] = neu.get(schluessel, 0) - bisher.get(schluessel, 0)
	var text: String = _boni_text(unterschied)
	var delta: float = Gegenstand.grundwert(welt.werte, gegenstand) - Gegenstand.grundwert(welt.werte, angelegt)
	if delta != 0.0:
		var vergleich: String = ("Grundwert %+.1f Prozentpunkte" % (100.0 * delta)).replace(".", ",")
		text = vergleich if text.is_empty() else vergleich + ", " + text
	return "Zum angelegten: %s" % ("kein Unterschied" if text.is_empty() else text)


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
	_augenhoehe = _text(stufe, "Augenhoehe")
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
	_text(kampf, "KampfwerteHinweis", &"Hinweis").text = "Mit diesen Werten geht der Held in den Einsatz, Talente und Ausrüstung eingerechnet. " \
			+ "Stärke hebt den Schaden der Schläge, Zähigkeit das Leben, Macht die Glut und den Schaden der Zauber."

	var ausruestung: VBoxContainer = _feld(alles, "Ausrüstung")
	_rucksack_stand = _text(ausruestung, "RucksackStand")
	_text(ausruestung, "AusruestungHinweis", &"Hinweis").text = "Je Platz steht der angelegte Gegenstand, darunter die aus dem Rucksack. " \
			+ "Anlegen tauscht: Der bisherige Gegenstand kommt in den Rucksack."
	_rucksack_fehler = _text(ausruestung, "RucksackFehler", &"Meldung")
	var plaetze := HBoxContainer.new()
	ausruestung.add_child(plaetze)
	for platz: String in welt.held.plaetze:
		if not HoellenEinsatz.PLATZ_TEXTE.has(platz) or not PLATZ_ENDUNGEN.has(platz):
			push_error("Für den Platz %s fehlt ein Eintrag in HoellenEinsatz.PLATZ_TEXTE oder Heldenbogen.PLATZ_ENDUNGEN." % platz)
		var spalte: VBoxContainer = _feld(plaetze, HoellenEinsatz.PLATZ_TEXTE.get(platz, platz))
		_angelegt[platz] = _text(spalte, "Angelegt_%s" % platz)
		_angelegt_boni[platz] = _text(spalte, "AngelegtBoni_%s" % platz)
		_faecher[platz] = VBoxContainer.new()
		_faecher[platz].name = "Fach_%s" % platz
		spalte.add_child(_faecher[platz])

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
