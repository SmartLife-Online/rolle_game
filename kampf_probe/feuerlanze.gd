class_name Feuerlanze
extends Node3D
## Das Geschoss der Feuerlanze: fliegt geradeaus über den Boden und trifft jeden
## Gegner auf seiner Linie einmal. Es endet an Wand, Säule oder geschlossenem
## Tor, sonst nach seiner Reichweite. Die Probe hängt es in den Raum
## (KampfProbe.starte_feuerlanze()), ein Raumwechsel räumt es mit ihm ab.
## Seine Werte stehen in kampf_werte.gd unter feuerlanze_….

## Flughöhe über dem Boden, unter der Oberkante der Wände (KampfProbe.WAND_HOEHE).
const HOEHE: float = 1.0
const FARBE := Color(1.0, 0.185, 0.012)
## Länge des sichtbaren Geschosses in Metern. Seine Spitze ist der Ort, der trifft.
const LAENGE: float = 2.45

var werte: KampfWerte
var probe: KampfProbe
## Flugrichtung am Boden, normiert.
var richtung: Vector3
## Bisher geflogene Strecke.
var geflogen: float = 0.0
## Die Gegner, die das Geschoss schon getroffen hat, als Instanz-IDs.
var _getroffen: Array[int] = []
var _flamme := Glutspur.new()
var _licht := OmniLight3D.new()
var _schildkern: Marker3D


func _init(kampf_werte: KampfWerte, kampf_probe: KampfProbe, start: Vector3, flugrichtung: Vector3) -> void:
	werte = kampf_werte
	probe = kampf_probe
	richtung = Vector3(flugrichtung.x, 0.0, flugrichtung.z).normalized()
	name = "Feuerlanze"
	position = Vector3(start.x, HOEHE, start.z)
	basis = Basis.looking_at(richtung, Vector3.UP)

	_flamme.top_level = true
	add_child(_flamme)
	_licht.light_color = FARBE
	_licht.light_energy = 1.5
	_licht.omni_range = 4.0
	add_child(_licht)


## Nur der sichtbare Ursprung wandert mit dem Schild. Flug und Treffer
## beginnen weiterhin am Helden und bleiben auf der bisherigen Höhe.
func aus_schildkern(kern: Marker3D) -> void:
	_schildkern = kern
	_licht.global_position = kern.global_position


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
		probe.geraeusche.spiele("treffer", 1.2, 0.0, "brand", nach)
	position = nach
	geflogen += schritt
	_zeige_flamme()
	if schritt >= bis_ende:
		var normale: Vector3 = hindernis["normal"] if bis_hindernis <= rest else Vector3.ZERO
		probe.held.effekte.lanzenende(position, normale, richtung)
		probe.entferne_raum_teil(self)


func _zeige_flamme() -> void:
	# Lokal liegt die Spitze im Ursprung, +Z zeigt zurück zum Schützen.
	var vorn := Vector3.ZERO
	var hinten := Vector3.BACK * minf(geflogen, LAENGE)
	if is_instance_valid(_schildkern):
		var kern := to_local(_schildkern.global_position)
		if kern.z <= 0.0:
			# Bis die Spitze am Schild vorbei ist, leuchtet nur der Kern.
			_flamme.zeichnen()
			_licht.position = kern
			return
		if kern.z < 2.0 * LAENGE:
			# Erst die Spitze, dann das hintere Ende in die Flugbahn führen.
			var versatz := Vector3(kern.x, kern.y, 0.0)
			vorn = versatz * (1.0 - smoothstep(0.0, LAENGE, kern.z))
			hinten = versatz * (1.0 - smoothstep(LAENGE, 2.0 * LAENGE, kern.z))
			hinten.z = minf(kern.z, LAENGE)
		else:
			_schildkern = null
	_licht.position = vorn
	var spitze: Vector3 = to_global(vorn)
	var ende: Vector3 = to_global(hinten)
	var zeit: float = geflogen / werte.feuerlanze_tempo
	var aufbau: float = smoothstep(0.0, 0.96, spitze.distance_to(ende))
	var licht: float = smoothstep(0.0, 1.4, werte.feuerlanze_reichweite-geflogen)
	_licht.light_energy = (0.85+1.24*aufbau)*licht
	_flamme.ansicht = probe.kamera_ausrichtung()
	var achse: Vector3 = (spitze-ende).normalized()
	var seite: Vector3 = achse.cross(_flamme.ansicht.z).normalized()
	var breite: float = 0.18 + 0.24*aufbau
	_flamme.strich(ende, spitze, breite, FARBE, Glutspur.Profil.LANZE, zeit)
	_flamme.strich(ende.lerp(spitze, 0.19), spitze, breite*0.42, Color(1.0, 0.55, 0.06),
			Glutspur.Profil.LANZE, zeit)
	_flamme.schein(spitze.lerp(ende, 0.21), breite*1.35, Color(FARBE, 0.52))
	for i: int in [-1, 1]:
		var rand: Vector3 = seite.rotated(achse, zeit*24.0) * breite*i*0.48
		_flamme.strich(ende+rand, spitze.lerp(ende, 0.16), breite*0.27,
				Color(FARBE, 0.8), Glutspur.Profil.LANZE, zeit+i)
	_flamme.zeichnen()
	probe.held.effekte.flugfunken(ende.lerp(spitze, 0.47), achse)
