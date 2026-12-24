class_name Einsatz
extends KampfProbe
## Gemeinsame Grundlage der Einsätze des Helden: die Anbindung an die Welt und
## der Spielmodus „Halten gegen Wellen“. Der Held hält darin einen Kreis in der
## Raummitte, während Wellen kommen. Der Modus trägt das Rückkehr-Ritual der
## Höllentiefe und den Verteidigungseinsatz am Durchbruch.
##
## Kampf, Figuren, Raumbau und Anzeige kommen aus der Kampf-Probe, von der
## jeder Einsatz erbt. Alle Werte stehen in kampf_werte.gd.
##
## Wer einen Einsatz einbettet, setzt `welt` und `option` vor add_child() und
## verbindet `beendet`. Der Einsatz meldet seinen Ausgang selbst der Welt
## (Welt.fuehre_aus()) und sendet danach `beendet`. Ohne gesetzte Welt beginnt
## eine neue, und R startet einen neuen Einsatz.
##
## Der Held kämpft mit den Attributen, Talenten und angelegten Gegenständen aus
## der Welt (_bilde_heldenwerte()).

## Die Welt hat den gemeldeten Ausgang verarbeitet. Bei einem Abbruch entscheidet
## der Zustand der Welt über die Folgen. Eine Ablehnung steht in `fehler`.
signal beendet(ausgang: Welt.Ausgang)

var welt: Welt
## Die Option aus Welt.optionen_held(), die der Einsatz spielt.
var option: Option
## Der gemeldete Ausgang. null, solange der Einsatz läuft.
var ausgang: Welt.Ausgang
## Leer, solange alles gilt. Sonst der Grund, aus dem der Einsatz nicht beginnt
## oder die Welt seinen Ausgang ablehnt.
var fehler: String = ""
## Das Ergebnis steht nicht im Spielstand, weil das Sichern scheiterte. Setzt Spiel.
var ungesichert: bool = false
var gegner_max: int = 0
## Halten gegen Wellen: So viele Sekunden muss der Held den Kreis halten, und
## so viele hält er ihn schon.
var halte_dauer: float = 0.0
var gehalten: float = 0.0
## Nummer der letzten Welle, die beim Halten kam.
var halte_welle: int = 0
## Anteil je Kernrolle nach Zusammenfassen der Ersatzarten.
## Leer: Die Wellen kommen ungewichtet.
var halte_mischung: Dictionary[String, float] = {}

const Pausentafel = preload("res://spiel/hud/pausentafel.gd")

## So weit darf eine Stückzahl unter einer ganzen Zahl liegen und zählt doch
## voll. Fängt die Rechengenauigkeit beim Aufsummieren der Reste ab.
const STUECK_TOLERANZ: float = 1e-6

var _eigene_welt: bool = false
## Bruchteile von Gegnern je Rolle, die zur nächsten Welle zählen.
var _halte_rest: Dictionary[String, float] = {}
var _halte_radius: float = 0.0
var _welle_rest: float = 0.0
var _anzeige: CanvasLayer
var _hinweis: Label
var _kreis: MeshInstance3D
var _kreis_fuellung: MeshInstance3D
## Halten die Shader für Funken und Ziellinie des Hexers. Godot verwirft sie sonst
## mit dem letzten Material ihrer Bauart und übersetzt sie beim nächsten neu.
var _effektstoffe: Array[StandardMaterial3D] = []


func _ready() -> void:
	super()
	add_child(Pausentafel.new(self))


## Erst erzeugte Gegner zählen, die Warteschlange bleibt außen vor.
func gegner_erzeugen(art: Gegner.Art, ort: Vector3, sofort: bool = false) -> Gegner:
	var einer: Gegner = super(art, ort, sofort)
	gegner_max = maxi(gegner_max, gegner.size())
	return einer


func messwerte() -> Dictionary:
	var daten: Dictionary = {"augenhoehe": welt.held.augenhoehe(), "gegner_max": gegner_max,
			"energie": ausgang.energie_angekommen}
	if ausgang.art == "tod" and not held.todesursache.is_empty():
		daten["todesursache"] = held.todesursache
	return daten


## Esc öffnet die Pause, sie liest die Taste selbst.
func _beenden() -> void:
	pass


## Was es kostet, das Spiel jetzt zu beenden. Ein laufender Einsatz zählt beim
## nächsten Laden als Tod ohne Beute (Spielstand).
func folge_beim_beenden() -> String:
	if _eigene_welt:
		return "Dieser Einsatz wird nicht gesichert."
	if ungesichert:
		return "Das Ergebnis ist nicht gesichert und geht verloren. Der Einsatz zählt dann als Tod."
	if ausgang != null:
		return "Das Ergebnis des Einsatzes ist gesichert."
	return "Der laufende Einsatz zählt dann als Tod, und %s verloren." % (
			"seine Energie ist" if option.art == "verteidigen" else "die getragene Beute ist")


## Steht der Held im Kreis?
func haelt_kreis() -> bool:
	return Vector2(held.position.x, held.position.z).length() <= _halte_radius


## Nur der Einsatz mit eigener Welt startet neu. In einer Welt von außen machte
## ein Neustart den Tod ungeschehen.
func neu_starten() -> void:
	if _eigene_welt:
		super()


## Am Anfang von _ready(): Tests setzen eigene Werte vor add_child(). Ohne
## übergebene Welt beginnt eine neue ohne Bot.
func _lege_welt_an() -> void:
	if werte == null:
		werte = KampfWerte.new()
	_eigene_welt = welt == null
	if _eigene_welt:
		welt = Welt.new(SimWerte.fuer_spiel(), randi(), StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)


## Mit übergebener Welt gilt der Stand ihres Helden samt den Boni angelegter
## Gegenstände, mit eigener Welt der Probestand aus den Werten. Lehnt HeldWerte
## den Stand ab, beginnt der Einsatz nicht. Ein früherer Fehler bleibt stehen.
func _bilde_heldenwerte() -> void:
	var grund: String = HeldWerte.wende_an(werte, werte.probe_attribute if _eigene_welt else welt.held.wirksame_attribute(),
			werte.probe_talente if _eigene_welt else welt.held.talente, null if _eigene_welt else welt.held)
	if fehler.is_empty():
		fehler = grund


## Leer, wenn das Spiel die Welt führt und sie den Einsatz heute anbietet.
func _pruefe_angebot() -> String:
	if option == null:
		return "Es fehlt die Option des Einsatzes."
	if welt.spieler != null:
		return "Ein gespielter Einsatz braucht eine Welt ohne Bot."
	for gueltig in welt.optionen_held():
		if gueltig.art == option.art and gueltig.ziel == option.ziel and gueltig.tiefe == option.tiefe:
			return ""
	return "Die Welt bietet den Einsatz %s heute nicht an." % option


## Der Einsatz beginnt nicht: Der Grund steht im Bild und in der Ausgabe.
func _melde_fehlstart() -> void:
	push_error("Der Einsatz beginnt nicht: %s" % fehler)
	zeige_meldung("Der Einsatz beginnt nicht", INF)
	_zeige_hinweis(fehler)


## Baut von jeder genannten Art einen Gegner auf und verwirft ihn. So laden
## Figur, Sohlen und Shader beim Einsatzstart statt mitten im Kampf. Würfelt
## nicht. Die Muster hängen unter einem eigenen Halter, sie zählen nicht zu den
## Gegnern des Raums.
func _bereite_gegner_vor(arten: Array[Gegner.Art]) -> void:
	_effektstoffe = [leuchtmaterial(Color.WHITE, 1.0), flaechenmaterial(Color.WHITE)]
	for stoff: StandardMaterial3D in _effektstoffe:
		stoff.get_rid()
	var halter := Node3D.new()
	add_child(halter)
	for art: Gegner.Art in arten:
		halter.add_child(Gegner.new(art, werte, self, 1.0))
	halter.free()


## Beginnt „Halten gegen Wellen“: Der Kreis erscheint, die erste Welle folgt
## nach erste_welle_nach.
func _beginne_halten(dauer: float) -> void:
	halte_dauer = dauer
	gehalten = 0.0
	halte_welle = 0
	_halte_rest.clear()
	_welle_rest = werte.erste_welle_nach
	_zeige_haltekreis(true)


## Ein Schritt „Halten gegen Wellen“. Wellen kommen im Abstand `abstand`, ob der
## Held im Kreis steht oder nicht: `imps` Imps, in jeder `brecher_jede`-ten
## Welle ein Brecher und in jeder `hexer_jede`-ten ein Hexer, bei 0 nie. Mit
## `halte_mischung` zählt jede Art mit dem Anteil ihrer Rolle mal der Zahl der
## Rollen, bei gleichen Anteilen also einfach. Es kommen ganze Gegner, der Rest
## zählt zur nächsten Welle. Jede Welle nach der ersten heilt den Helden um
## `heilung`. Die Zeit läuft nur im Kreis. Liefert wahr, sobald der Kreis lange
## genug gehalten ist. Die Gegner verschwinden dann.
func _halte(delta: float, abstand: float, imps: int, brecher_jede: int, hexer_jede: int, heilung: float = 0.0) -> bool:
	_lasse_erscheinen(delta)
	_welle_rest -= delta
	if _welle_rest <= 0.0:
		_welle_rest += abstand
		halte_welle += 1
		if halte_welle > 1 and heilung > 0.0:
			held.heilen(heilung)
		var mit_brecher: bool = brecher_jede > 0 and halte_welle % brecher_jede == 0
		var mit_hexer: bool = hexer_jede > 0 and halte_welle % hexer_jede == 0
		var stueck: Dictionary[String, int] = {"schnelle": imps, "fussvolk": 1 if mit_brecher else 0, "fernkampf": 1 if mit_hexer else 0}
		for rolle: String in halte_mischung:
			var rest: float = _halte_rest.get(rolle, 0.0)
			var menge: float = rest + stueck[rolle] * halte_mischung[rolle] * SimWerte.KERNROLLEN.size()
			stueck[rolle] = floori(menge + STUECK_TOLERANZ)
			# Nie unter 0: Hat die Toleranz aufgerundet, bliebe sonst ein
			# negativer Rest, und die nächste Welle bekäme -1 Gegner.
			_halte_rest[rolle] = maxf(0.0, menge - stueck[rolle])
		_stelle_gegner_bereit(stueck["schnelle"], stueck["fussvolk"], stueck["fernkampf"])
	if haelt_kreis():
		gehalten += delta
	_fuelle_haltekreis(clampf(gehalten / halte_dauer, 0.0, 1.0))
	if gehalten < halte_dauer:
		return false
	for einer: Gegner in gegner:
		_verabschiede(einer)
	gegner.clear()
	_warteschlange.clear()
	return true


## Der Stand von „Halten gegen Wellen“ für die Hinweiszeile.
func _halte_text() -> String:
	return "den Kreis halten · %d von %d Sekunden%s" % [
			floori(gehalten), ceili(halte_dauer), "" if haelt_kreis() else " · in den Kreis!"]


func _beende_halten() -> void:
	_zeige_haltekreis(false)


## Der Kreis ist gehalten, dieser Gegner bleibt zurück.
func _verabschiede(einer: Gegner) -> void:
	einer.queue_free()


func _zeige_hinweis(text: String) -> void:
	_hinweis.text = text
	_hinweis.visible = true


func _zahl(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


func _hilfe_text() -> String:
	return "%s%s · Esc: Pause" % [HILFE_KAMPF, " · R: neuer Einsatz" if _eigene_welt else ""]


## Die Zeile unter der Meldung: der Stand und das Ergebnis des Einsatzes.
func _baue_anzeige() -> void:
	super()
	_anzeige = CanvasLayer.new()
	add_child(_anzeige)
	_hinweis = _text(22, Color(0.9, 0.85, 1.0))
	_hinweis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hinweis.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hinweis.offset_top = 190.0
	_hinweis.visible = false
	_anzeige.add_child(_hinweis)


## Der Kreis in der Raummitte, violett und unter den roten Ankündigungen der
## Gegner. Seine Füllung wächst mit der gehaltenen Zeit.
func _baue_haltekreis(radius: float) -> void:
	_halte_radius = radius
	var netz := CylinderMesh.new()
	netz.top_radius = radius
	netz.bottom_radius = radius
	netz.height = 0.01
	netz.radial_segments = 48
	_kreis = _kreisflaeche(netz, Color(0.55, 0.35, 1.0, 0.22), 0.01)
	_kreis_fuellung = _kreisflaeche(netz, Color(0.7, 0.5, 1.0, 0.45), 0.02)


func _zeige_haltekreis(sichtbar: bool) -> void:
	_kreis.visible = sichtbar
	_kreis_fuellung.visible = sichtbar


## Der gehaltene Anteil der Zeit, von 0 bis 1.
func _fuelle_haltekreis(anteil: float) -> void:
	anteil = maxf(0.01, anteil)
	_kreis_fuellung.scale = Vector3(anteil, 1.0, anteil)


func _kreisflaeche(netz: Mesh, farbe: Color, hoehe: float) -> MeshInstance3D:
	var flaeche := MeshInstance3D.new()
	flaeche.mesh = netz
	flaeche.material_override = flaechenmaterial(farbe)
	flaeche.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flaeche.position.y = hoehe
	flaeche.visible = false
	add_child(flaeche)
	return flaeche
