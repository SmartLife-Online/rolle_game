class_name Feuerlanze
extends Node3D
## Das Geschoss der Feuerlanze: fliegt geradeaus über den Boden und trifft jeden
## Gegner auf seiner Linie einmal. Es endet an Wand, Säule oder geschlossenem
## Tor, sonst nach seiner Reichweite. Die Probe hängt es in den Raum
## (KampfProbe.starte_feuerlanze()), ein Raumwechsel räumt es mit ihm ab.
## Seine Werte stehen in kampf_werte.gd unter feuerlanze_….

## Flughöhe über dem Boden, unter der Oberkante der Wände (KampfProbe.WAND_HOEHE).
const HOEHE: float = 1.0
const FARBE := Color(1.0, 0.45, 0.1)
## Länge des sichtbaren Geschosses in Metern. Seine Spitze ist der Ort, der trifft.
const LAENGE: float = 1.6

var werte: KampfWerte
var probe: KampfProbe
## Flugrichtung am Boden, normiert.
var richtung: Vector3
## Bisher geflogene Strecke.
var geflogen: float = 0.0
## Die Gegner, die das Geschoss schon getroffen hat, als Instanz-IDs.
var _getroffen: Array[int] = []
var _schaft: MeshInstance3D


func _init(kampf_werte: KampfWerte, kampf_probe: KampfProbe, start: Vector3, flugrichtung: Vector3) -> void:
	werte = kampf_werte
	probe = kampf_probe
	richtung = Vector3(flugrichtung.x, 0.0, flugrichtung.z).normalized()
	name = "Feuerlanze"
	position = Vector3(start.x, HOEHE, start.z)
	basis = Basis.looking_at(richtung, Vector3.UP)

	_schaft = MeshInstance3D.new()
	var netz := BoxMesh.new()
	netz.size = Vector3(0.14, 0.14, LAENGE)
	_schaft.mesh = netz
	_schaft.material_override = KampfProbe.leuchtmaterial(FARBE, 4.0)
	_schaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Die Spitze liegt im Ursprung, der Schaft dahinter. Er wächst mit dem Flug.
	_schaft.visible = false
	add_child(_schaft)
	var licht := OmniLight3D.new()
	licht.light_color = FARBE
	licht.light_energy = 1.5
	licht.omni_range = 4.0
	add_child(licht)


func _physics_process(delta: float) -> void:
	var von: Vector3 = position
	var rest: float = werte.feuerlanze_reichweite - geflogen
	# Der Trefferradius reicht schon vor dem Einschlag über den aktuellen Flugschritt hinaus.
	var abfrage := PhysicsRayQueryParameters3D.create(von, von + richtung * rest, Held.EBENE_WELT)
	var hindernis: Dictionary = get_world_3d().direct_space_state.intersect_ray(abfrage)
	var bis_hindernis: float = INF
	if not hindernis.is_empty():
		var einschlag: Vector3 = hindernis["position"]
		bis_hindernis = (einschlag - von).dot(richtung)
	var bis_ende: float = minf(rest, bis_hindernis)
	var schritt: float = minf(werte.feuerlanze_tempo * delta, bis_ende)
	var nach: Vector3 = von + richtung * schritt
	var treffer: int = probe.treffe_auf_strecke(von, nach, richtung, bis_hindernis, werte.feuerlanze_radius, werte.feuerlanze_schaden,
			werte.feuerlanze_rueckstoss, werte.feuerlanze_wucht, _getroffen)
	if treffer > 0:
		probe.trefferstopp(werte.trefferstopp_feuerlanze)
		probe.wackeln(werte.wackeln_feuerlanze)
		probe.geraeusche.spiele("treffer", 1.2)
	position = nach
	geflogen += schritt
	# Der Schaft wächst aus dem Helden heraus, statt hinter ihm zu beginnen.
	var anteil: float = minf(1.0, geflogen / LAENGE)
	_schaft.visible = anteil > 0.0
	_schaft.scale.z = maxf(anteil, 0.01)
	_schaft.position.z = LAENGE * 0.5 * anteil
	if schritt >= bis_ende:
		probe.splitter(position, FARBE)
		probe.entferne_raum_teil(self)
