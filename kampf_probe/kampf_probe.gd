class_name KampfProbe
extends Node3D
## Die Kampf-Probe: ein Raum, ein Held, Gegner in Wellen ("Halten gegen Wellen").
## Ab Welle 2 kommen Brecher dazu, mit den Startwerten ab Welle 3 Hexer.
##
## Raum, Licht, Kamera und Anzeige entstehen im Code. So steht der ganze Aufbau
## lesbar an einer Stelle, und alle Spielwerte stehen in kampf_werte.gd.

## Teile des Raums, die ein Bausatzteil aus KampfWerte.raum_teile ersetzen kann.
const RAUM_TEILE: Array[String] = ["boden", "wand", "saeule"]
## Die Steuerung des Helden für die Hilfezeile.
const HILFE_KAMPF: String = "WASD bewegen · Maus zielen · Linksklick schlagen · Rechts halten für schweren Schlag · E blocken · Q Stoß · Leertaste ausweichen"

## Die vier Wände des Raums, in der Reihenfolge, in der sie entstehen. Hinten
## ist von der Kamera aus die ferne Wand, bei -z.
enum Seite { HINTEN, VORN, LINKS, RECHTS }

## So lange zeigt die Anzeige, dass die Glut für einen Zauber fehlte, in Sekunden.
const GLUT_FEHLT_DAUER: float = 0.8
## Die Taste je Fähigkeit aus Talenten, Aktion aus Held.Faehigkeit → Taste. Die
## Anzeige nennt sie bei jeder freigeschalteten Fähigkeit.
const TASTEN_FAEHIGKEITEN: Dictionary[String, Key] = {"rundumschlag": KEY_1, "glutbastion": KEY_2, "feuerlanze": KEY_3}

## Gruppen der Effekte eines Zaubers. Tests erkennen sie daran.
const GRUPPE_STRAHL: StringName = &"effekt_strahl"
const STRAHL_DAUER: float = 0.22
const GRUPPE_EINSCHLAG: StringName = &"effekt_einschlag"
const GRUPPE_ABPRALL: StringName = &"effekt_abprall"
const GRUPPE_VERPUFFEN: StringName = &"effekt_verpuffen"
const WAND_DICKE: float = 1.0
const WAND_HOEHE: float = 1.6

## Bleibt über Neustarts erhalten, solange das Spiel läuft.
static var beste_welle: int = 0

## Tests schalten die Wellen ab und setzen Gegner selbst.
var wellen_aktiv: bool = true

var werte: KampfWerte
var held: Held
var gegner: Array[Gegner] = []
var _streifen: Dictionary[int, Array] = {}
var _streifenbreite: float
var _streifen_gueltig: bool
## Falsch, wenn die Werte dem Hexer keinen Zauber erlauben (Gegner.pruefe_zauber()).
## Hexer weichen dann nur aus und schlagen Hiebe. _ready() meldet den Grund einmal.
var hexer_zaubert: bool = true
var geraeusche: Geraeusche
var spurvorrat := Daemonenspur.Vorrat.new()
## Geladene Bausatzteile, Name → Szene. Ein Teil ohne Eintrag besteht aus der
## Grundform.
var raum_szenen: Dictionary[String, PackedScene] = {}
var rng := RandomNumberGenerator.new()
var welle: int = 0
var besiegt_gesamt: int = 0

var _kamera: Camera3D
var _kamera_ziel: Vector3
var _kamera_versatz := Vector3(0.0, 15.0, 9.5)
var _trauma: float = 0.0
## Echte Dauer des laufenden Bildes, auch im Trefferstopp. Was in echter Zeit
## läuft, rechnet hiermit und nie mit Engine.time_scale: Die Zeitskala kann sich
## im selben Bild schon geändert haben, das Delta nicht.
static var bildzeit: float = 0.0
## Die Zeitskala, mit der das Delta des laufenden Bildes gebildet wurde.
var _zeitskala: float = 1.0
var _stopp_rest: float = 0.0
## Der Trefferstopp begann im Physiktakt dieses Bildes.
var _stopp_frisch: bool = false
var _pause_rest: float = 0.0
var _welle_laeuft: bool = false
var _warteschlange: Array[Gegner.Art] = []
## Figur je Gegnerart. null heißt Grundformen.
var _gegner_figuren: Dictionary[int, Figur] = {}
var _erscheinen_rest: float = 0.0
var _spielzeit: float = 0.0
var _wegzeit: float = 0.0
var _echtzeit: float = 0.0
var _feuer: Array[OmniLight3D] = []
## Alle Knoten des Raums, damit baue_raum_neu() ihn ersetzen kann.
var _raum_knoten: Array[Node] = []
var _saeulenwege: Dictionary[float, Saeulenweg] = {}
## Vier versetzte Gruppen verteilen die Planung über die Spielsekunde.
const WEGGRUPPEN: int = 4
var _naechste_weggruppe: int = 0
var _leben_balken: ProgressBar
var _glut_balken: ProgressBar
var _glut_text: Label
## Restzeit des Hinweises auf fehlende Glut, in echter Zeit.
var _glut_fehlt_rest: float = 0.0
## Die Kosten, für die die Glut zuletzt fehlte.
var _glut_fehlt_kosten: float = 0.0
## Je freigeschalteter Fähigkeit des Helden eine Zeile, in der Reihenfolge von
## Held.faehigkeiten.
var _faehigkeit_texte: Array[Label] = []
var _info: Label
var _schild_text: Label
var _meldung: Label
var _meldung_rest: float = 0.0
var _schaden_blende: ColorRect
var _schaden_frisch: bool = false
## Leer, solange der Probestand gilt. Sonst der Grund, aus dem die Probe nicht
## beginnt.
var _probestand_fehler: String = ""


func _ready() -> void:
	# Tests setzen eigene Werte vor add_child().
	if werte == null:
		werte = KampfWerte.new()
	figur_der_art(Gegner.Art.HEXER)
	# Vor Held.new(): Held._init() liest held_leben und glut_max.
	_bilde_heldenwerte()
	var zauber_fehler: String = Gegner.pruefe_zauber(werte)
	hexer_zaubert = zauber_fehler.is_empty()
	if not hexer_zaubert:
		push_error("Hexer zaubern nicht: %s" % zauber_fehler)
	_starte_zufall()
	_eingaben_anlegen()
	_bereite_kampfshader_vor()
	_baue_umgebung()
	_lade_raum_teile()
	_baue_raum()
	geraeusche = Geraeusche.new(werte, rng)
	add_child(geraeusche)
	held = Held.new(werte, self)
	add_child(held)
	held.gestorben.connect(_held_gestorben)
	_baue_kamera()
	_baue_anzeige()
	held.leben_geaendert.connect(func(leben: float, maximum: float) -> void: _leben_balken.value = leben / maximum * 100.0)
	held.glut_geaendert.connect(_glut_geaendert)
	held.glut_fehlt.connect(_glut_fehlte)
	_pause_rest = werte.erste_welle_nach
	if not _probestand_fehler.is_empty():
		zeige_meldung("Die Kampf-Probe beginnt nicht", INF)


## preload() lädt den Quelltext. Erst die RID fordert den Shader beim
## Renderer an. Diese Arbeit gehört in den Aufbau, vor den ersten Treffer.
func _bereite_kampfshader_vor() -> void:
	if DisplayServer.get_name() == "headless":
		return
	preload("res://kampf_probe/brecher_splitter.gd").glutmaterial().get_rid()
	for shader: Shader in [
			preload("res://kampf_probe/glutspur.gdshader"),
			preload("res://kampf_probe/daemonstruktur.gdshader"),
			preload("res://kampf_probe/daemonenstaub.gdshader"),
			preload("res://kampf_probe/basaltsplitter.gdshader"),
			preload("res://kampf_probe/druckwelle.gdshader"),
			preload("res://kampf_probe/feuerstrahl.gdshader"),
			preload("res://kampf_probe/seelenstrom.gdshader"),
			preload("res://kampf_probe/aschenhaut.gdshader"),
			preload("res://kampf_probe/brecher_zerfall.gdshader"),
			preload("res://kampf_probe/glutwaechter_zerfall.gdshader")]:
		shader.get_rid()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _process(delta: float) -> void:
	# Trefferstopp, Kamera und Anzeige laufen in echter Zeit weiter.
	bildzeit = delta / _zeitskala
	var echt: float = bildzeit
	_echtzeit += echt
	# Die Zeit bis zum Bild des Treffers verging vor ihm und zählt nicht mit.
	# Der Stopp endet mit dem Bild, das seiner Dauer am nächsten kommt.
	if _stopp_rest > 0.0 and not _stopp_frisch:
		_stopp_rest -= echt
		if _stopp_rest <= echt * 0.5:
			_stopp_rest = 0.0
			Engine.time_scale = 1.0
	_stopp_frisch = false
	_zeitskala = Engine.time_scale
	_kamera_folgen(echt)
	var sicht := _kamera.global_transform.affine_inverse()
	var belegt: Array[Rect2] = []
	var ueberlagert := false
	for einer: Gegner in gegner:
		if einer.trenne_warnungen():
			ueberlagert = true
		einer.platziere_balken(sicht, belegt, echt)
	# Die Ziellinie und der Strahl bleiben auch über einer Sprungbahn
	# sichtbar, die gerade eine auslaufende Druckwelle kreuzt.
	for einer: Gegner in gegner:
		if einer.art == Gegner.Art.HEXER:
			einer.ordne_ziellinie(ueberlagert)
	for kern: Verblassen in get_tree().get_nodes_in_group(GRUPPE_STRAHL):
		kern.strahlsaum.render_priority = 3 if ueberlagert else 0
		kern.material_override.render_priority = 4 if ueberlagert else 1
	_anzeige_aktualisieren(echt)
	if Input.is_action_just_pressed("neustart"):
		neu_starten()
		return
	if Input.is_action_just_pressed("beenden"):
		_beenden()
		return
	if not _spiel_laeuft():
		return
	_spielzeit += delta
	_spielablauf(delta)


func _physics_process(delta: float) -> void:
	_streifen_gueltig = false
	if _spiel_laeuft():
		_wegzeit += delta


## Ein Streifen deckt auch den größten Abstand an einer Engstelle ab.
## Beim Eintragen in die beiden Nachbarstreifen bleibt die Reihenfolge
## der ursprünglichen Liste und damit die Summe der Kräfte erhalten.
func nachbarn(x: float) -> Array[Gegner]:
	if gegner.size() < 16:
		return gegner
	if not _streifen_gueltig:
		_streifen.clear()
		var radius := 0.0
		for einer: Gegner in gegner:
			radius = maxf(radius, einer.radius)
		_streifenbreite = 3.0 * radius + werte.gegner_abstand
		for einer: Gegner in gegner:
			var mitte := floori(einer.position.x / _streifenbreite)
			for i: int in range(mitte - 1, mitte + 2):
				if not _streifen.has(i):
					var liste: Array[Gegner] = []
					_streifen[i] = liste
				_streifen[i].append(einer)
		_streifen_gueltig = true
	return _streifen[floori(x / _streifenbreite)]


func nach_bewegung(von: float, bis: float) -> void:
	if _streifen_gueltig and floori(von / _streifenbreite) != floori(bis / _streifenbreite):
		_streifen_gueltig = false


## Esc in der Probe. Ein Einsatz fragt vorher nach.
func _beenden() -> void:
	get_tree().quit()


## Läuft der Spielablauf samt Spielzeit weiter?
func _spiel_laeuft() -> bool:
	return _probestand_fehler.is_empty() and held.zustand != Held.Zustand.TOT


## Die einzige Stelle, an der der Stand des Helden in die Kampfwerte kommt
## (held_werte.gd). Die Probe nimmt den Probestand aus den Werten. Lehnt
## HeldWerte ihn ab, beginnt sie nicht, und der Grund steht im Bild und in der
## Ausgabe. Ein Einsatz ersetzt das: In einer Welt gilt deren Stand.
func _bilde_heldenwerte() -> void:
	_probestand_fehler = HeldWerte.wende_an(werte, werte.probe_attribute, werte.probe_talente)
	if not _probestand_fehler.is_empty():
		push_error("Die Kampf-Probe beginnt nicht: %s" % _probestand_fehler)


## Der Seed des Zufalls. Die Probe würfelt ihn, ein Einsatz gibt ihn vor.
func _starte_zufall() -> void:
	rng.randomize()
	print("Kampf-Probe gestartet, Seed %d" % rng.seed)


## Was die Szene spielt, solange der Held lebt: in der Probe Gegner in Wellen.
## Ein Einsatz ersetzt das durch seinen eigenen Ablauf.
func _spielablauf(delta: float) -> void:
	if wellen_aktiv:
		_wellen(delta)


func neu_starten() -> void:
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


## Ersetzt den Raum durch einen mit den Maßen, die jetzt in den Werten stehen
## (arena_breite, arena_tiefe, saeulen). Die Bausatzteile bleiben geladen.
func baue_raum_neu() -> void:
	held.effekte.leeren()
	_schaden_blende.color.a = 0.0
	# Besiegte Gegner stehen nicht mehr in der Gegnerliste. Auch ihr
	# noch ausstehender Zerfall gehört in den vorherigen Raum.
	for kind: Node in get_children():
		if kind is Gegner and (kind as Gegner).zustand == Gegner.Zustand.TOT:
			remove_child(kind)
			kind.queue_free()
	for knoten: Node in _raum_knoten:
		remove_child(knoten)
		knoten.queue_free()
	_raum_knoten.clear()
	_feuer.clear()
	_saeulenwege.clear()
	_streifen.clear()
	_streifen_gueltig = false
	_baue_raum()


func saeulenweg(radius: float) -> Saeulenweg:
	if not _saeulenwege.has(radius):
		_saeulenwege[radius] = Saeulenweg.new(werte, radius)
	return _saeulenwege[radius]


func wegrunde(gruppe: int) -> int:
	return floori(_wegzeit * KampfWerte.WEGPRUEFUNGEN_JE_SEKUNDE + float(gruppe) / WEGGRUPPEN)


## Lässt das Geschoss der Feuerlanze von `ort` in `richtung` fliegen. Es gehört
## zum Raum: baue_raum_neu() entfernt es mit ihm.
func starte_feuerlanze(ort: Vector3, richtung: Vector3) -> Feuerlanze:
	var geschoss := Feuerlanze.new(werte, self, ort, richtung)
	_raum_teil(geschoss)
	return geschoss


## Entfernt einen Knoten des Raums vor dem Raum, etwa ein Geschoss am Ende
## seines Flugs.
func entferne_raum_teil(knoten: Node) -> void:
	_raum_knoten.erase(knoten)
	knoten.queue_free()


## Erzeugt einen Gegner. Ohne `sofort` kündigt er sich erst am Boden an.
func gegner_erzeugen(art: Gegner.Art, ort: Vector3, sofort: bool = false) -> Gegner:
	var neuer := Gegner.new(art, werte, self, 1.0 if rng.randf() < 0.5 else -1.0)
	neuer.weggruppe = _naechste_weggruppe
	_naechste_weggruppe = (_naechste_weggruppe + 1) % WEGGRUPPEN
	neuer.position = Vector3(ort.x, 0.0, ort.z)
	add_child(neuer)
	gegner.append(neuer)
	_streifen_gueltig = false
	neuer.besiegt.connect(_gegner_besiegt)
	if sofort:
		neuer.sofort_erscheinen()
	return neuer


## Lädt und prüft jede Figur einmal: den Hexer beim Szenenstart, die anderen
## beim ersten Gegner ihrer Art, ein Einsatz alle seine Arten beim Start. null
## steht für Grundformen.
func figur_der_art(art: Gegner.Art) -> Figur:
	if not _gegner_figuren.has(art):
		_gegner_figuren[art] = Gegner.lade_figur(art, werte)
	return _gegner_figuren[art]


## Begrenzt, wie viele Gegner gleichzeitig ankündigen oder angreifen, Hiebe
## eingeschlossen. Der Zauber des Hexers zählt nicht dazu (Gegner.greift_an()).
func angriff_frei() -> bool:
	var laufend: int = 0
	for einer in gegner:
		if einer.greift_an():
			laufend += 1
			if laufend >= werte.max_gleichzeitige_angriffe:
				return false
	return laufend < werte.max_gleichzeitige_angriffe


## Trifft alle Gegner in einem Bogen vor dem Helden. Liefert die Zahl der Treffer.
func treffe_im_bogen(ursprung: Vector3, richtung: Vector3, reichweite: float, winkel: float,
		schaden: float, rueckstoss: float, wucht: int) -> int:
	var treffer: int = 0
	for einer: Gegner in gegner.duplicate():
		if not einer.ist_aktiv() or not im_bogen(ursprung, richtung, reichweite, winkel, einer.position, einer.radius):
			continue
		var weg: Vector3 = einer.position - ursprung
		weg.y = 0.0
		held.effekte.kontakt(einer, ursprung)
		einer.nimm_treffer(schaden, weg.normalized() if weg.length() > 0.01 else richtung, rueckstoss, wucht)
		treffer += 1
	return treffer


## Steht ein Ziel mit Radius `ziel_radius` im Bogen um `richtung`? Die
## Reichweite zählt vom Ursprung bis zum Rand des Ziels. Für die Schläge des
## Helden und die Hiebe der Gegner.
static func im_bogen(ursprung: Vector3, richtung: Vector3, reichweite: float, winkel: float,
		ziel: Vector3, ziel_radius: float) -> bool:
	var weg: Vector3 = ziel - ursprung
	weg.y = 0.0
	var abstand: float = weg.length()
	if abstand > reichweite + ziel_radius:
		return false
	if abstand <= 0.01:
		return true
	# Der Körper zählt mit: ein Treffer am Rand des Bogens reicht.
	var spielraum: float = asin(minf(1.0, ziel_radius / abstand))
	return richtung.angle_to(weg) <= deg_to_rad(winkel) * 0.5 + spielraum


## Trifft alle Gegner im Umkreis und wirft sie nach außen.
func treffe_im_umkreis(mitte: Vector3, radius: float, schaden: float, rueckstoss: float, wucht: int) -> int:
	var treffer: int = 0
	for einer: Gegner in gegner.duplicate():
		if not einer.ist_aktiv():
			continue
		var weg: Vector3 = einer.position - mitte
		weg.y = 0.0
		if weg.length() > radius + einer.radius:
			continue
		var richtung: Vector3 = weg.normalized() if weg.length() > 0.01 else Vector3.FORWARD
		held.effekte.kontakt(einer, mitte)
		einer.nimm_treffer(schaden, richtung, rueckstoss, wucht)
		treffer += 1
	return treffer


## Trifft jeden Gegner, dessen Rand der Strecke von `von` nach `nach` am Boden
## näher kommt als `radius`, und wirft ihn in Flugrichtung. Die Entfernung
## `bis_hindernis` ab `von` begrenzt die Treffer anhand der Gegnermittelpunkte.
## `schon` sammelt die Instanz-IDs getroffener Gegner, damit sie nur einmal
## zählen. Liefert die Zahl der neuen Treffer.
func treffe_auf_strecke(von: Vector3, nach: Vector3, richtung: Vector3, bis_hindernis: float, radius: float,
		schaden: float, rueckstoss: float, wucht: int, schon: Array[int]) -> int:
	var anfang := Vector2(von.x, von.z)
	var ende := Vector2(nach.x, nach.z)
	var flugrichtung := Vector2(richtung.x, richtung.z)
	var treffer: int = 0
	for einer: Gegner in gegner.duplicate():
		if not einer.ist_aktiv() or einer.get_instance_id() in schon:
			continue
		var ort := Vector2(einer.position.x, einer.position.z)
		if (ort - anfang).dot(flugrichtung) > bis_hindernis:
			continue
		if Geometry2D.get_closest_point_to_segment(ort, anfang, ende).distance_to(ort) > radius + einer.radius:
			continue
		schon.append(einer.get_instance_id())
		held.effekte.kontakt(einer, von, richtung)
		einer.nimm_treffer(schaden, richtung, rueckstoss, wucht)
		treffer += 1
	return treffer


func trefferstopp(dauer: float) -> void:
	_stopp_rest = maxf(_stopp_rest, dauer)
	_stopp_frisch = true
	Engine.time_scale = werte.trefferstopp_zeitfaktor


func wackeln(staerke: float) -> void:
	_trauma = minf(1.0, _trauma + staerke)


func zeige_schaden(block: bool = false) -> void:
	_schaden_blende.color.a = maxf(_schaden_blende.color.a, 0.26 if block else 0.68)
	_schaden_frisch = true


func zeige_meldung(text: String, dauer: float) -> void:
	_meldung.text = text
	_meldung_rest = dauer


func kamera_ausrichtung() -> Basis:
	return _kamera.global_basis


## Punkt am Boden unter dem Mauszeiger, oder null.
func maus_bodenpunkt() -> Variant:
	var maus: Vector2 = get_viewport().get_mouse_position()
	var von: Vector3 = _kamera.project_ray_origin(maus)
	var richtung: Vector3 = _kamera.project_ray_normal(maus)
	return Plane(Vector3.UP, 0.0).intersects_ray(von, richtung)


## Kurz aufleuchtender Strahl von `von` nach `nach`, etwa der Zauber des
## Hexers: ein heller Kern in einer breiteren, leuchtenden Hülle.
func zeige_strahl(von: Vector3, nach: Vector3, farbe: Color) -> void:
	var laenge: float = von.distance_to(nach)
	if laenge <= 0.01:
		return
	var kern := _strahl_teil(von, nach, 0.035, flaechenmaterial(farbe.lightened(0.75)), STRAHL_DAUER)
	kern.add_to_group(GRUPPE_STRAHL)
	var saum := MeshInstance3D.new()
	var netz := QuadMesh.new()
	netz.size = Vector2(0.9, laenge)
	saum.mesh = netz
	saum.extra_cull_margin = netz.size.x
	saum.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var feuer := ShaderMaterial.new()
	feuer.shader = preload("res://kampf_probe/feuerstrahl.gdshader")
	kern.strahlsaum = feuer
	saum.material_override = feuer
	kern.add_child(saum)
	saum.create_tween().tween_method(func(t: float) -> void: feuer.set_shader_parameter(&"vergehen", t), 0.0, 1.0, STRAHL_DAUER)
	# Beim Entladen lösen sich kleine Glutpartikel vom Strahl.
	var funken := _teilchen(farbe, 3.0, 0.03, ceili(laenge * 5.0), 0.33)
	funken.use_fixed_seed = true
	funken.seed = hash(von)
	funken.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	funken.emission_box_extents = Vector3(0.045, laenge * 0.5, 0.045)
	funken.quaternion = kern.quaternion
	funken.spread = 180.0
	funken.initial_velocity_min = 0.2
	funken.initial_velocity_max = 1.7
	funken.gravity = Vector3.UP * 1.8
	_wirf(funken, kern.position)


## Aufprall der Pfeile der Mauersalve.
func zeige_verpuffen(ort: Vector3, farbe: Color) -> void:
	var dunst: Color = farbe.lerp(Color(0.55, 0.55, 0.55), 0.6)
	var ball := Verblassen.new(_kugelnetz(0.25), flaechenmaterial(Color(dunst, 0.4)), 0.35)
	ball.wachsen_bis = 2.6
	ball.add_to_group(GRUPPE_VERPUFFEN)
	add_child(ball)
	ball.position = ort
	var funken := _teilchen(farbe.darkened(0.25), 1.5, 0.07, 12, 0.6)
	funken.spread = 180.0
	funken.initial_velocity_min = 0.8
	funken.initial_velocity_max = 2.2
	funken.gravity = Vector3(0.0, -5.0, 0.0)
	_wirf(funken, ort)


func zeige_schildtreffer(ort: Vector3, blick: Vector3, parade: bool) -> void:
	var farbe := Color(1.0, 0.59, 0.12) if parade else Color(0.78, 0.86, 1.0)
	var funken := _teilchen(farbe, 3.5, 0.026 if parade else 0.021, 18 if parade else 6, 0.26)
	funken.particle_flag_align_y = true
	(funken.mesh as BoxMesh).size.y *= 2.4
	funken.use_fixed_seed = true
	funken.seed = hash(ort)
	funken.direction = (blick + Vector3.UP).normalized()
	funken.spread = 70.0
	funken.initial_velocity_min = 1.5
	funken.initial_velocity_max = 5.5 if parade else 2.8
	funken.gravity = Vector3.DOWN * 13.0
	_wirf(funken, ort)


## Leuchtende Würfel, die auf einen Schlag losfliegen. Der Aufrufer stellt
## Richtung, Tempo und Schwerkraft ein und wirft sie mit _wirf().
func _teilchen(farbe: Color, leuchten: float, kante: float, anzahl: int, dauer: float) -> CPUParticles3D:
	var teile := CPUParticles3D.new()
	var netz := BoxMesh.new()
	netz.size = Vector3.ONE * kante
	netz.material = leuchtmaterial(farbe, leuchten)
	teile.mesh = netz
	teile.one_shot = true
	teile.explosiveness = 1.0
	teile.amount = anzahl
	teile.lifetime = dauer
	return teile


func _wirf(teile: CPUParticles3D, ort: Vector3) -> void:
	teile.position = ort
	add_child(teile)
	teile.emitting = true
	teile.finished.connect(teile.queue_free)


## Ein Zylinder von `von` nach `nach`, der verblasst.
func _strahl_teil(von: Vector3, nach: Vector3, radius: float, material: StandardMaterial3D, dauer: float) -> Verblassen:
	var netz := CylinderMesh.new()
	netz.top_radius = radius
	netz.bottom_radius = radius
	netz.height = von.distance_to(nach)
	netz.radial_segments = 8
	netz.rings = 1
	var teil := Verblassen.new(netz, material, dauer)
	teil.quaternion = Quaternion(Vector3.UP, von.direction_to(nach))
	add_child(teil)
	teil.position = (von + nach) * 0.5
	return teil


func _kugelnetz(radius: float) -> SphereMesh:
	var netz := SphereMesh.new()
	netz.radius = radius
	netz.height = radius * 2.0
	return netz


static func leuchtmaterial(farbe: Color, staerke: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = farbe
	material.emission_enabled = staerke > 0.0
	material.emission = farbe
	material.emission_energy_multiplier = staerke
	return material


## Wie flaechenmaterial(), aber Licht, das sich zum Bild addiert: für Strahl
## und Lichtball eines Zaubers.
static func leuchtflaeche(farbe: Color) -> StandardMaterial3D:
	var material := flaechenmaterial(farbe)
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return material


## Unbeleuchtete, durchscheinende Fläche für Anzeigen am Boden.
static func flaechenmaterial(farbe: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = farbe
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.render_priority = 1
	return material


func _wellen(delta: float) -> void:
	if _welle_laeuft:
		_lasse_erscheinen(delta)
		if _warteschlange.is_empty() and gegner.is_empty():
			_welle_laeuft = false
			_pause_rest = werte.wellen_pause
			held.heilen(werte.held_leben * werte.heilung_nach_welle)
			zeige_meldung("Welle %d überstanden" % welle, werte.wellen_pause * 0.6)
		return
	_pause_rest -= delta
	if _pause_rest <= 0.0:
		_welle_starten()


func _welle_starten() -> void:
	welle += 1
	beste_welle = maxi(beste_welle, welle)
	_welle_laeuft = true
	var hexer: int = floori(float(welle) / werte.hexer_jede_welle) if werte.hexer_jede_welle > 0 else 0
	_stelle_gegner_bereit(werte.imp_basis + welle, floori(welle / 2.0), hexer)
	zeige_meldung("Welle %d" % welle, 1.2)


## Stellt Gegner in die Warteschlange. Der erste erscheint nach `nach` Sekunden,
## die übrigen im Abstand erscheinen_abstand (_lasse_erscheinen()).
func _stelle_gegner_bereit(imps: int, brecher: int, hexer: int = 0, nach: float = 0.0) -> void:
	_erscheinen_rest = nach
	for i in imps:
		_warteschlange.append(Gegner.Art.IMP)
	for i in brecher:
		_warteschlange.append(Gegner.Art.BRECHER)
	for i in hexer:
		_warteschlange.append(Gegner.Art.HEXER)
	# Mischen mit dem eigenen Zufallsgenerator, damit der Seed gilt.
	for i in range(_warteschlange.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tausch: Gegner.Art = _warteschlange[i]
		_warteschlange[i] = _warteschlange[j]
		_warteschlange[j] = tausch


## Lässt die Gegner der Warteschlange nacheinander erscheinen.
func _lasse_erscheinen(delta: float) -> void:
	_erscheinen_rest -= delta
	while _erscheinen_rest <= 0.0 and not _warteschlange.is_empty():
		gegner_erzeugen(_warteschlange.pop_back(), _erscheinungsort())
		_erscheinen_rest += werte.erscheinen_abstand


func _erscheinungsort() -> Vector3:
	var halb_x: float = werte.arena_breite * 0.5 - 1.5
	var halb_z: float = werte.arena_tiefe * 0.5 - 1.5
	for versuch in 30:
		var ort := Vector3(rng.randf_range(-halb_x, halb_x), 0.0, rng.randf_range(-halb_z, halb_z))
		if ort.distance_to(held.position) < werte.erscheinen_mindestabstand_zum_held:
			continue
		var frei: bool = true
		for saeule in werte.saeulen:
			if Vector2(ort.x, ort.z).distance_to(saeule) < werte.saeulen_groesse + 0.8:
				frei = false
		if frei:
			return ort
	# Notlösung: die Ecke, die am weitesten vom Helden entfernt ist.
	var beste := Vector3(halb_x, 0.0, halb_z)
	for x: float in [-halb_x, halb_x]:
		for z: float in [-halb_z, halb_z]:
			var ecke := Vector3(x, 0.0, z)
			if ecke.distance_to(held.position) > beste.distance_to(held.position):
				beste = ecke
	return beste


func _gegner_besiegt(einer: Gegner) -> void:
	gegner.erase(einer)
	_streifen_gueltig = false
	besiegt_gesamt += 1


func _held_gestorben() -> void:
	zeige_meldung("Gefallen in Welle %d\nR: neu starten" % welle, INF)


func _kamera_folgen(echt: float) -> void:
	_kamera_ziel = _kamera_ziel.lerp(held.position + _kamera_versatz, minf(1.0, 6.0 * echt))
	_trauma = maxf(0.0, _trauma - werte.wackeln_abklingen * echt)
	var staerke: float = _trauma * _trauma * werte.wackeln_max_versatz
	var versatz := Vector3.ZERO
	if staerke > 0.0:
		var basis: Basis = _kamera.global_basis
		versatz = (basis.x * rng.randf_range(-1.0, 1.0) + basis.y * rng.randf_range(-1.0, 1.0)) * staerke
	_kamera.position = _kamera_ziel + versatz


func _anzeige_aktualisieren(echt: float) -> void:
	_glut_anzeigen(echt)
	_faehigkeiten_anzeigen(echt)
	_info.text = _info_text()
	_schild_anzeigen(echt)
	_meldung_rest -= echt
	_meldung.visible = _meldung_rest > 0.0
	# Der Treffer kann im selben Takt die Zeitskala ändern. Das Kontaktbild
	# immer zeigen und erst im folgenden Bild in Echtzeit ausblenden.
	if not _schaden_frisch:
		_schaden_blende.color.a = maxf(0.0, _schaden_blende.color.a - echt * 2.45)
	_schaden_frisch = false
	for i in _feuer.size():
		_feuer[i].light_energy = 2.2 + 0.35 * sin(_echtzeit * 9.0 + i * 1.7) + 0.2 * sin(_echtzeit * 23.0 + i * 3.1)


## Die Glut reichte nicht für einen Zauber oder eine Fähigkeit mit diesen Kosten.
func _glut_fehlte(kosten: float) -> void:
	_glut_fehlt_rest = GLUT_FEHLT_DAUER
	_glut_fehlt_kosten = kosten


## Reicht die Glut wieder für die Kosten, für die sie fehlte, ist der Hinweis
## auf fehlende Glut überholt. Er endet hier und nicht erst in der Anzeige,
## sonst kehrte er nach einem gelungenen Stoß für seine Restzeit zurück.
func _glut_geaendert(glut: float, maximum: float) -> void:
	_glut_balken.value = glut / maximum * 100.0
	if glut >= _glut_fehlt_kosten:
		_glut_fehlt_rest = 0.0


## Der Text neben dem Balken der Glut: blass, solange die Glut nicht für den
## Stoß reicht, und kurz rot nach einem Zauber oder einer Fähigkeit, die deshalb
## nicht auslöste.
func _glut_anzeigen(echt: float) -> void:
	_glut_fehlt_rest = maxf(0.0, _glut_fehlt_rest - echt)
	var fehlte: bool = _glut_fehlt_rest > 0.0
	_glut_text.text = "Zu wenig Glut" if fehlte else "Glut · Stoß (Q) kostet %d" % roundi(werte.stoss_glut)
	if fehlte:
		_glut_text.modulate = Color(1.0, 0.3, 0.25)
	else:
		_glut_text.modulate = Color.WHITE if held.glut >= werte.stoss_glut else Color(1.0, 1.0, 1.0, 0.45)
	_glut_balken.modulate = Color(1.0, 0.45, 0.4) if fehlte else Color.WHITE


## Je freigeschalteter Fähigkeit des Helden: Taste, Name, Kosten und
## Bereitschaft. „Bereit in“ steht nur da, wenn die Glut für die Kosten reicht.
## Fehlt sie in der Abklingzeit, nennt die Zeile beides. Die Zeile ist blass,
## solange die Abklingzeit läuft oder die Glut fehlt.
func _faehigkeiten_anzeigen(_echt: float) -> void:
	for nr: int in _faehigkeit_texte.size():
		var eine: Held.Faehigkeit = held.faehigkeiten[nr]
		var rest: String = ("%.1f" % (ceilf(eine.wartet * 10.0) / 10.0)).replace(".", ",")
		var stand: String = "bereit"
		if held.glut < eine.glut:
			stand = "zu wenig Glut · Abklingzeit %s s" % rest if eine.wartet > 0.0 else "zu wenig Glut"
		elif eine.wartet > 0.0:
			stand = "bereit in %s s" % rest
		_faehigkeit_texte[nr].text = "%s: %s · kostet %d Glut · %s" % [
				OS.get_keycode_string(TASTEN_FAEHIGKEITEN[eine.aktion]), eine.name, roundi(eine.glut), stand]
		_faehigkeit_texte[nr].modulate = Color.WHITE if held.ist_bereit(eine) else Color(1.0, 1.0, 1.0, 0.45)


func _schild_anzeigen(_echt: float) -> void:
	_schild_text.visible = held.zustand == Held.Zustand.BLOCKEN or held.kann_kontern()
	if held.kann_kontern():
		_schild_text.text = "Parade!   Linksklick zum Kontern"
		_schild_text.modulate = Color(1.0, 0.78, 0.28)
	elif _schild_text.visible:
		_schild_text.text = "Schild bereit zur Parade" if held.kann_parieren() else "Deckung"
		_schild_text.modulate = Color(0.75, 0.89, 1.0)


## Die Zeile unter den Balken.
func _info_text() -> String:
	if not _probestand_fehler.is_empty():
		return _probestand_fehler
	return "Welle %d   Besiegt %d   Beste Welle %d   Zeit %s" % [welle, besiegt_gesamt, beste_welle, _zeit_text()]


## Die Spielzeit als Minuten:Sekunden.
func _zeit_text() -> String:
	return "%d:%02d" % [floori(_spielzeit / 60.0), floori(_spielzeit) % 60]


## Die Hilfezeile am unteren Rand.
func _hilfe_text() -> String:
	return HILFE_KAMPF + " · R: neu starten · Esc: beenden"


func _eingaben_anlegen() -> void:
	# Nur anlegen, was fehlt: Belegungen aus den Projekteinstellungen haben Vorrang.
	var tasten: Dictionary[String, Array] = {
		"hoch": [KEY_W, KEY_UP],
		"runter": [KEY_S, KEY_DOWN],
		"links": [KEY_A, KEY_LEFT],
		"rechts": [KEY_D, KEY_RIGHT],
		"ausweichen": [KEY_SPACE, KEY_SHIFT],
		"blocken": [KEY_E],
		"stoss": [KEY_Q],
		"neustart": [KEY_R],
		"beenden": [KEY_ESCAPE],
	}
	for aktion: String in tasten:
		_taste_anlegen(aktion, tasten[aktion])
	for aktion: String in TASTEN_FAEHIGKEITEN:
		_taste_anlegen(aktion, [TASTEN_FAEHIGKEITEN[aktion]])
	var maustasten: Dictionary[String, MouseButton] = {
		"angriff_leicht": MOUSE_BUTTON_LEFT,
		"angriff_schwer": MOUSE_BUTTON_RIGHT,
	}
	for aktion: String in maustasten:
		if InputMap.has_action(aktion):
			continue
		InputMap.add_action(aktion)
		var klick := InputEventMouseButton.new()
		klick.button_index = maustasten[aktion]
		InputMap.action_add_event(aktion, klick)


func _taste_anlegen(aktion: String, tasten: Array) -> void:
	if InputMap.has_action(aktion):
		return
	InputMap.add_action(aktion)
	for taste: int in tasten:
		var ereignis := InputEventKey.new()
		ereignis.physical_keycode = taste as Key
		InputMap.action_add_event(aktion, ereignis)


func _baue_umgebung() -> void:
	var umgebung := Environment.new()
	umgebung.background_mode = Environment.BG_COLOR
	umgebung.background_color = Color(0.02, 0.008, 0.008)
	umgebung.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	umgebung.ambient_light_color = Color(0.5, 0.45, 0.5)
	umgebung.ambient_light_energy = 0.35
	umgebung.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	umgebung.glow_enabled = true
	umgebung.glow_intensity = 0.9
	umgebung.fog_enabled = true
	umgebung.fog_light_color = Color(0.08, 0.03, 0.03)
	umgebung.fog_density = 0.008
	var welt_umgebung := WorldEnvironment.new()
	welt_umgebung.environment = umgebung
	add_child(welt_umgebung)

	var sonne := DirectionalLight3D.new()
	# Kühles Licht von oben, die Wärme kommt von den Feuerschalen. Der Boden
	# bleibt grau, damit sich die roten Ankündigungen deutlich abheben.
	sonne.light_color = Color(0.65, 0.6, 0.75)
	sonne.light_energy = 0.5
	sonne.shadow_enabled = true
	sonne.rotation_degrees = Vector3(-62.0, 25.0, 0.0)
	add_child(sonne)


func _baue_raum() -> void:
	var breite: float = werte.arena_breite
	var tiefe: float = werte.arena_tiefe
	_baue_boden(Vector2(breite + 12.0, tiefe + 12.0))
	var stein := StandardMaterial3D.new()
	stein.albedo_color = Color(0.18, 0.16, 0.16)
	stein.roughness = 0.9
	var dicke: float = WAND_DICKE
	var hoehe: float = WAND_HOEHE
	_baue_wand(Seite.HINTEN, Vector3(0.0, hoehe * 0.5, -(tiefe + dicke) * 0.5), Vector3(breite + dicke * 2.0, hoehe, dicke), stein)
	_baue_wand(Seite.VORN, Vector3(0.0, hoehe * 0.5, (tiefe + dicke) * 0.5), Vector3(breite + dicke * 2.0, hoehe, dicke), stein)
	_baue_wand(Seite.LINKS, Vector3(-(breite + dicke) * 0.5, hoehe * 0.5, 0.0), Vector3(dicke, hoehe, tiefe), stein)
	_baue_wand(Seite.RECHTS, Vector3((breite + dicke) * 0.5, hoehe * 0.5, 0.0), Vector3(dicke, hoehe, tiefe), stein)
	for saeule in werte.saeulen:
		_baue_block(Vector3(saeule.x, 1.5, saeule.y), Vector3(werte.saeulen_groesse, 3.0, werte.saeulen_groesse), stein, "saeule")
	_baue_feuerschalen(stein)


func _baue_boden(flaeche: Vector2) -> void:
	if raum_szenen.has("boden"):
		_baue_boden_aus_teilen(flaeche)
	else:
		var boden := MeshInstance3D.new()
		boden.name = "Boden"
		var boden_netz := PlaneMesh.new()
		boden_netz.size = flaeche
		boden.mesh = boden_netz
		var boden_material := ShaderMaterial.new()
		boden_material.shader = load("res://kampf_probe/boden.gdshader")
		boden.material_override = boden_material
		_raum_teil(boden)


## Je eine Feuerschale in den Ecken, ohne Kollision.
func _baue_feuerschalen(stein: Material) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var ort := Vector3(x * (werte.arena_breite * 0.5 - 0.8), 0.0, z * (werte.arena_tiefe * 0.5 - 0.8))
			var schale := MeshInstance3D.new()
			var schale_netz := CylinderMesh.new()
			schale_netz.top_radius = 0.45
			schale_netz.bottom_radius = 0.25
			schale_netz.height = 0.9
			schale.mesh = schale_netz
			schale.material_override = stein
			schale.position = ort + Vector3(0.0, 0.45, 0.0)
			_raum_teil(schale)
			var glut := MeshInstance3D.new()
			var glut_netz := SphereMesh.new()
			glut_netz.radius = 0.35
			glut_netz.height = 0.4
			glut.mesh = glut_netz
			glut.material_override = leuchtmaterial(Color(1.0, 0.4, 0.1), 4.0)
			glut.position = ort + Vector3(0.0, 0.95, 0.0)
			_raum_teil(glut)
			var licht := OmniLight3D.new()
			licht.light_color = Color(1.0, 0.45, 0.15)
			licht.omni_range = 9.0
			licht.position = ort + Vector3(0.0, 1.6, 0.0)
			_raum_teil(licht)
			_feuer.append(licht)


## Eine Wand des Raums. Ein Einsatz lässt darin Platz für einen Ausgang.
func _baue_wand(_seite: Seite, ort: Vector3, groesse: Vector3, material: Material) -> void:
	_baue_block(ort, groesse, material, "wand")


## Hängt einen Knoten des Raums ein und merkt ihn für baue_raum_neu().
func _raum_teil(knoten: Node) -> void:
	add_child(knoten)
	_raum_knoten.append(knoten)


## Lädt die Bausatzteile aus KampfWerte.raum_teile. Ein Teil, das sich nicht
## laden lässt oder keine Maße hat, wird gemeldet und bleibt Grundform.
func _lade_raum_teile() -> void:
	for teil: String in RAUM_TEILE:
		var pfad: String = werte.raum_teile.get(teil, "")
		if pfad.is_empty():
			continue
		var szene := load(pfad) as PackedScene
		var muster: Node = szene.instantiate() if szene != null else null
		var ladbar: bool = muster is Node3D
		if muster != null:
			muster.free()
		if not ladbar:
			push_error("Raumteil '%s' nicht ladbar: %s. Es bleibt die Grundform." % [teil, pfad])
			continue
		var masse: Vector3 = werte.raum_teil_masse.get(teil, Vector3.ZERO)
		if masse.x <= 0.0 or masse.y <= 0.0 or masse.z <= 0.0:
			push_error("Raumteil '%s' (%s) ohne gültige Maße in KampfWerte.raum_teil_masse: %s. Es bleibt die Grundform." % [
					teil, pfad, masse])
			continue
		raum_szenen[teil] = szene
	for unbekannt: String in werte.raum_teile:
		if not unbekannt in RAUM_TEILE:
			push_error("Unbekanntes Raumteil in KampfWerte.raum_teile: %s" % unbekannt)


## Deckt die Bodenfläche mittig mit ganzen Bodenteilen. Ihre Oberseite liegt
## auf Höhe 0, damit Figuren darauf stehen und die Ankündigungen darüber liegen.
func _baue_boden_aus_teilen(flaeche: Vector2) -> void:
	var masse: Vector3 = werte.raum_teil_masse["boden"]
	var spalten: int = ceili(flaeche.x / masse.x)
	var reihen: int = ceili(flaeche.y / masse.z)
	var boden := Node3D.new()
	boden.name = "Boden"
	_raum_teil(boden)
	for spalte in spalten:
		for reihe in reihen:
			var teil := raum_szenen["boden"].instantiate() as Node3D
			teil.position = Vector3((spalte - (spalten - 1) * 0.5) * masse.x, -masse.y,
					(reihe - (reihen - 1) * 0.5) * masse.z)
			boden.add_child(teil)


## Ein Quader der Arena mit Kollision. Sichtbar ist er als Bausatzteil `teil`,
## wenn es geladen ist, sonst als Grundform mit `material`.
func _baue_block(ort: Vector3, groesse: Vector3, material: Material, teil: String) -> StaticBody3D:
	var koerper := StaticBody3D.new()
	if teil == "saeule":
		koerper.add_to_group(&"saeule")
	koerper.collision_layer = Held.EBENE_WELT
	koerper.collision_mask = 0
	koerper.position = ort
	var form := CollisionShape3D.new()
	var quader := BoxShape3D.new()
	quader.size = groesse
	form.shape = quader
	koerper.add_child(form)
	_baue_ansicht(koerper, groesse, material, teil)
	_raum_teil(koerper)
	return koerper


## Das Aussehen eines Quaders. Der Einsatz in der Hölle ersetzt es.
func _baue_ansicht(koerper: StaticBody3D, groesse: Vector3, material: Material, teil: String) -> void:
	if raum_szenen.has(teil):
		_baue_huelle_aus_teilen(koerper, groesse, teil)
		return
	var ansicht := MeshInstance3D.new()
	var netz := BoxMesh.new()
	netz.size = groesse
	ansicht.mesh = netz
	ansicht.material_override = material
	koerper.add_child(ansicht)


## Sichtbare Hülle eines Quaders: eine Reihe gleicher Bausatzteile entlang
## seiner längeren Seite, gestreckt auf genau seine Maße. So deckt sich das
## Aussehen mit der Kollisionsform.
func _baue_huelle_aus_teilen(koerper: StaticBody3D, groesse: Vector3, teil: String) -> void:
	var masse: Vector3 = werte.raum_teil_masse[teil]
	var entlang_z: bool = groesse.z > groesse.x
	var laenge: float = groesse.z if entlang_z else groesse.x
	var dicke: float = groesse.x if entlang_z else groesse.z
	var anzahl: int = maxi(1, roundi(laenge / masse.x))
	var stueck: float = laenge / anzahl
	for i in anzahl:
		var eines := raum_szenen[teil].instantiate() as Node3D
		var versatz: float = (i - (anzahl - 1) * 0.5) * stueck
		eines.position = Vector3(0.0, -groesse.y * 0.5, versatz) if entlang_z else Vector3(versatz, -groesse.y * 0.5, 0.0)
		eines.rotation.y = PI * 0.5 if entlang_z else 0.0
		eines.scale = Vector3(stueck / masse.x, groesse.y / masse.y, dicke / masse.z)
		koerper.add_child(eines)


func _baue_kamera() -> void:
	_kamera = Camera3D.new()
	_kamera.fov = 50.0
	add_child(_kamera)
	_kamera.look_at_from_position(_kamera_versatz, Vector3.ZERO, Vector3.UP)
	_kamera_ziel = held.position + _kamera_versatz
	_kamera.position = _kamera_ziel
	_kamera.make_current()


func _baue_anzeige() -> void:
	var ebene := CanvasLayer.new()
	add_child(ebene)

	_schaden_blende = ColorRect.new()
	_schaden_blende.color = Color(1.0, 1.0, 1.0, 0.0)
	var rand := ShaderMaterial.new()
	rand.shader = preload("res://kampf_probe/schadensrand.gdshader")
	_schaden_blende.material = rand
	_schaden_blende.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_schaden_blende.set_anchors_preset(Control.PRESET_FULL_RECT)
	ebene.add_child(_schaden_blende)

	_leben_balken = _balken(Vector2(24.0, 20.0), Vector2(340.0, 22.0), Color(0.75, 0.12, 0.1))
	ebene.add_child(_leben_balken)
	_glut_balken = _balken(Vector2(24.0, 48.0), Vector2(340.0, 12.0), Color(1.0, 0.55, 0.1))
	ebene.add_child(_glut_balken)
	_glut_text = _text(14, Color(1.0, 0.8, 0.6))
	_glut_text.position = Vector2(372.0, 43.0)
	ebene.add_child(_glut_text)

	_info = _text(18, Color(0.95, 0.85, 0.8))
	_info.position = Vector2(24.0, 68.0)
	ebene.add_child(_info)
	for nr: int in held.faehigkeiten.size():
		var zeile: Label = _text(14, Color(1.0, 0.8, 0.6))
		zeile.position = Vector2(24.0, 98.0 + 20.0 * nr)
		ebene.add_child(zeile)
		_faehigkeit_texte.append(zeile)

	_meldung = _text(40, Color(1.0, 0.85, 0.7))
	_meldung.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meldung.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_meldung.offset_top = 120.0
	_meldung.visible = false
	ebene.add_child(_meldung)

	_schild_text = _text(19, Color.WHITE)
	_schild_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_schild_text.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_schild_text.offset_top = -84.0
	_schild_text.offset_bottom = -54.0
	_schild_text.visible = false
	ebene.add_child(_schild_text)

	var hilfe := _text(15, Color(0.85, 0.8, 0.75, 0.75))
	hilfe.text = _hilfe_text()
	hilfe.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hilfe.offset_left = 24.0
	hilfe.offset_top = -36.0
	hilfe.offset_bottom = -12.0
	ebene.add_child(hilfe)


func _balken(ort: Vector2, groesse: Vector2, farbe: Color) -> ProgressBar:
	var balken := ProgressBar.new()
	# Vor der Größe: Mit Prozentzahl wäre der Balken mindestens so hoch wie die Schrift.
	balken.show_percentage = false
	balken.position = ort
	balken.size = groesse
	balken.value = 100.0
	var fuellung := StyleBoxFlat.new()
	fuellung.bg_color = farbe
	var hintergrund := StyleBoxFlat.new()
	hintergrund.bg_color = Color(0.08, 0.04, 0.04, 0.8)
	balken.add_theme_stylebox_override("fill", fuellung)
	balken.add_theme_stylebox_override("background", hintergrund)
	return balken


func _text(groesse: int, farbe: Color) -> Label:
	var text := Label.new()
	text.add_theme_font_size_override("font_size", groesse)
	text.add_theme_color_override("font_color", farbe)
	text.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	text.add_theme_constant_override("outline_size", 4)
	return text


## Ein Effekt, der in kurzer Zeit verblasst und dabei wachsen kann.
class Verblassen extends MeshInstance3D:
	var strahlsaum: ShaderMaterial
	var wachsen_von: float = 1.0
	var wachsen_bis: float = 1.0
	var _dauer: float
	var _rest: float
	var _material: StandardMaterial3D
	var _deckkraft: float

	func _init(netz: Mesh, material: StandardMaterial3D, dauer: float) -> void:
		mesh = netz
		material_override = material
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_material = material
		_deckkraft = material.albedo_color.a
		_dauer = dauer
		_rest = dauer

	func _ready() -> void:
		scale = Vector3.ONE * wachsen_von

	func _process(delta: float) -> void:
		_rest -= delta
		var anteil: float = clampf(_rest / _dauer, 0.0, 1.0)
		_material.albedo_color.a = _deckkraft * anteil
		scale = Vector3.ONE * lerpf(wachsen_bis, wachsen_von, anteil)
		if _rest <= 0.0:
			queue_free()
