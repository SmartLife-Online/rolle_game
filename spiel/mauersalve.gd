class_name Mauersalve
extends RefCounted
## Eine gemeinsame Uhr für beide Seitenmauern. Die Schützen teilen sich
## die Ziele in Erscheinungsreihenfolge. Nach dem Lösen fliegt jeder Pfeil
## auf einer festen Bahn und trifft nur das erste Hindernis oder einen Gegner.

const FARBE := Color(0.55, 1.0, 0.88)
const SCHUSS := &"Salve"
const WACHE := &"Wache"

var _schuetzen: Array[Schuetze] = []
var _pfeile: Array[Pfeil] = []
var _schaden: float
var _zeit: float
var _dauer: float
var _loesen: float
var _spannt: bool = false


func _init(kampf: KampfProbe, paare: int, staerke: float, massstab: float) -> void:
	var werte: KampfWerte = kampf.werte
	_schaden = staerke * werte.verteidigung_salven_schaden * massstab / (2 * paare)
	var pfad: String = werte.verteidigung_bogenschuetze_figur
	var szene := load(pfad) as PackedScene if ResourceLoader.exists(pfad) else null
	if szene == null:
		push_error("Bogenschütze am Durchbruch nicht ladbar: %s" % pfad)
		return
	for i: int in paare * 2:
		var knoten: Node = szene.instantiate()
		if not knoten is Node3D:
			push_error("Keine 3D-Figur in %s." % pfad)
			if knoten != null:
				knoten.free()
			return
		var figur := knoten as Node3D
		var schuetze := Schuetze.new(figur, werte, i)
		if not schuetze.vollstaendig():
			push_error("Bogen, Pfeil oder Salvenbewegung unvollständig in %s." % pfad)
			figur.free()
			return
		var seite: float = -1.0 if i % 2 == 0 else 1.0
		var z: float = -werte.arena_tiefe * 0.5 + 4.0 + floorf(i * 0.5) * 1.65
		figur.position = Vector3(seite * (werte.arena_breite + KampfProbe.WAND_DICKE) * 0.5, KampfProbe.WAND_HOEHE, z)
		# Die Figur steht seitlich. Die Pfeilspitze zeigt beim Auszug nach links vorn.
		figur.rotation.y = atan2(-figur.position.x, -z) - deg_to_rad(63.0)
		kampf._raum_teil(figur)
		_schuetzen.append(schuetze)
		schuetze.spieler.play(WACHE)
	var clip: Animation = _schuetzen[0].spieler.get_animation(SCHUSS)
	_dauer = clip.length
	_loesen = clip.get_marker_time(&"Schuss")
	# Die erste Gruppe soll schon sichtbar sein, wenn die Schützen anlegen.
	_zeit = -(werte.erste_welle_nach + werte.erscheinen_ankuendigung + werte.verteidigung_salven_vorlauf) \
			* _dauer / werte.verteidigung_salven_abstand
	for schuetze in _schuetzen:
		schuetze.wache(fposmod(_zeit, _dauer), _dauer)


func schritt(kampf: KampfProbe, delta: float) -> void:
	if _schuetzen.is_empty():
		return
	for i: int in range(_pfeile.size() - 1, -1, -1):
		var pfeil: Pfeil = _pfeile[i]
		if pfeil.trifft(kampf, delta, _schaden):
			pfeil.netz.queue_free()
			_pfeile.remove_at(i)
	var vorher: float = _zeit
	_zeit += delta * _dauer / kampf.werte.verteidigung_salven_abstand
	# Die Animationsspuren runden auf den Schlüssel. Im selben Bild muss
	# der fliegende Pfeil den ausgeblendeten Pfeil an der Sehne ersetzen.
	if is_zero_approx(_zeit):
		_zeit = 0.0
	elif is_equal_approx(_zeit, _loesen):
		_zeit = _loesen
	elif is_equal_approx(_zeit, _dauer):
		_zeit = _dauer
	if _zeit >= _dauer:
		_zeit -= _dauer
		vorher -= _dauer
	if vorher < 0.0 and _zeit >= 0.0:
		_spannt = kampf.gegner.any(func(g: Gegner) -> bool: return g.ist_aktiv())
		for schuetze in _schuetzen:
			schuetze.spieler.play(SCHUSS if _spannt else WACHE)
	if not _spannt:
		for schuetze in _schuetzen:
			schuetze.wache(fposmod(_zeit, _dauer), _dauer)
		return
	if vorher < _loesen * 0.5 and _zeit >= _loesen * 0.5:
		var ziele: Array[Gegner] = kampf.gegner.filter(func(g: Gegner) -> bool: return g.ist_aktiv())
		for i: int in _schuetzen.size():
			_schuetzen[i].anlegen(ziele, i)
	var loesen: bool = vorher < _loesen and _zeit >= _loesen
	for schuetze in _schuetzen:
		# Beim Überschreiten des Markers immer die genaue Abschusspose nehmen.
		schuetze.pose(_loesen if loesen else _zeit, _loesen)
		if loesen:
			_pfeile.append(Pfeil.new(kampf, schuetze.pfeil, schuetze.zielort))


func beenden() -> void:
	for pfeil in _pfeile:
		pfeil.netz.queue_free()
	_pfeile.clear()
	for schuetze in _schuetzen:
		schuetze.spieler.play(WACHE)
		schuetze.spieler.seek(0.0, true)


class Schuetze:
	## Unterschiedlicher Rhythmus je Platz. Der gemeinsame Schuss bleibt fest.
	const RHYTHMUS: Array[float] = [0.75, -0.35, -1.0, 0.3]
	var rhythmus: float
	var blick: float = 0.0
	var werte: KampfWerte
	var spieler: AnimationPlayer
	var skelett: Skeleton3D
	var pfeil: MeshInstance3D
	var ruecken: int
	var ziel: Gegner
	var zielort := Vector3.ZERO

	func _init(figur: Node3D, kampf_werte: KampfWerte, platz: int) -> void:
		rhythmus = RHYTHMUS[platz]
		werte = kampf_werte
		spieler = figur.get_node_or_null("AnimationPlayer") as AnimationPlayer
		skelett = figur.get_node_or_null("GeneralSkeleton") as Skeleton3D
		pfeil = figur.get_node_or_null("Pfeil") as MeshInstance3D
		if skelett != null:
			ruecken = skelett.find_bone("Spine")

	func vollstaendig() -> bool:
		return skelett != null and ruecken >= 0 and pfeil != null and spieler != null \
				and spieler.has_animation(WACHE) and spieler.has_animation(SCHUSS) \
				and spieler.get_animation(SCHUSS).has_marker(&"Schuss")

	## Für nahe Gegner unter der Mauer ist die Gegenseite zuständig.
	## Ohne freies Ziel deckt der Schütze die Kreismitte.
	func anlegen(ziele: Array[Gegner], start: int) -> void:
		blick = 0.0
		ziel = null
		zielort = Vector3.ZERO
		for i: int in ziele.size():
			var gegner: Gegner = ziele[(start + i) % ziele.size()]
			if _im_schussfeld(gegner):
				ziel = gegner
				break

	func _im_schussfeld(gegner: Gegner) -> bool:
		var weg: Vector3 = gegner.position - skelett.global_position
		weg.y = 0.0
		return weg.length() > werte.verteidigung_pfeil_mindestabstand and absf(_winkel(weg)) <= werte.verteidigung_pfeil_halbwinkel

	func _winkel(richtung: Vector3) -> float:
		var mitte: Vector3 = -skelett.global_position
		return Vector2(mitte.z, mitte.x).angle_to(Vector2(richtung.z, richtung.x))

	## An den Clipgrenzen und beim Lösen verschwinden Versatz und Tempounterschied.
	func wache(zeit: float, dauer: float) -> void:
		spieler.seek(zeit + rhythmus * 0.65 * pow(sin(PI * zeit / dauer), 2), true)

	func pose(zeit: float, loesen: float) -> void:
		var heben: float = smoothstep(0.0, 0.72, zeit) * (1.0 - smoothstep(0.72, loesen - 0.2, zeit))
		var nachladen: float = smoothstep(loesen + 0.1, 3.15, zeit) * (1.0 - smoothstep(3.15, 5.0, zeit))
		spieler.seek(zeit + rhythmus * (0.10 * heben - 0.17 * nachladen), true)
		var anteil: float = smoothstep(0.5, 0.9, zeit / loesen) * (1.0 - smoothstep(loesen + 0.2, loesen + 1.0, zeit))
		if anteil <= 0.0:
			return
		if zeit <= loesen and is_instance_valid(ziel) and ziel.ist_aktiv() and _im_schussfeld(ziel):
			zielort = ziel.position
		# Oberkörper und aufgelegter Pfeil drehen gemeinsam über den festen Füßen.
		var richtung: Vector3 = zielort - skelett.global_position
		# Der Bogen folgt schnellen Richtungswechseln weich. Beim Lösen gilt
		# wieder der genaue Zielwinkel, denn die Spitze bestimmt die Flugbahn.
		var winkel: float = _winkel(richtung)
		var folgen: float = 0.15 + 0.85 * smoothstep(loesen - 0.24, loesen, zeit)
		blick = winkel if zeit >= loesen else lerpf(blick, winkel, folgen)
		var drehung := Quaternion(Vector3.UP, blick * anteil)
		var punkt: Vector3 = skelett.get_bone_global_pose(ruecken).origin
		skelett.set_bone_pose_rotation(ruecken, drehung * skelett.get_bone_pose_rotation(ruecken))
		pfeil.position = punkt + drehung * (pfeil.position - punkt)
		pfeil.quaternion = drehung * pfeil.quaternion


class Pfeil:
	const SPURLAENGE: float = 1.65
	var netz := MeshInstance3D.new()
	var spur := MeshInstance3D.new()
	var strecke: float = 0.0
	var tempo: Vector3
	var fall: float

	func _init(kampf: KampfProbe, vorlage: MeshInstance3D, ziel: Vector3) -> void:
		netz.mesh = vorlage.mesh
		kampf.add_child(netz)
		netz.global_transform = vorlage.global_transform
		# Der Ursprung des Pfeilnetzes ist seine Spitze. Der Auszug bestimmt
		# die Steigung, die Fallbeschleunigung führt die Spitze auf Brusthöhe.
		var weg: Vector3 = ziel - netz.position
		weg.y = 0.0
		var dauer: float = weg.length() / kampf.werte.verteidigung_pfeil_tempo
		tempo = weg / dauer
		tempo.y = kampf.werte.verteidigung_pfeil_tempo * tan(asin(netz.basis.z.y))
		fall = 2.0 * (netz.position.y - 0.5 + tempo.y * dauer) / (dauer * dauer)
		# Schmale, nach hinten auslaufende Spur für die schräge Spielkamera.
		var kegel := CylinderMesh.new()
		kegel.top_radius = 0.03
		kegel.bottom_radius = 0.0
		kegel.height = SPURLAENGE
		kegel.radial_segments = 6
		spur.mesh = kegel
		spur.material_override = KampfProbe.leuchtflaeche(Color(FARBE, 0.66))
		spur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spur.rotation.x = PI * 0.5
		spur.visible = false
		netz.add_child(spur)

	func trifft(kampf: KampfProbe, delta: float, schaden: float) -> bool:
		var von: Vector3 = netz.position
		var nach: Vector3 = von + tempo * delta - Vector3.UP * (0.5 * fall * delta * delta)
		tempo.y -= fall * delta
		var strahl := PhysicsRayQueryParameters3D.create(von, nach, Held.EBENE_WELT | Held.EBENE_GEGNER)
		var treffer: Dictionary = kampf.get_world_3d().direct_space_state.intersect_ray(strahl)
		if not treffer.is_empty():
			var gegner := treffer["collider"] as Gegner
			if gegner != null:
				gegner.nimm_treffer(schaden, tempo.normalized(), 0.0, 0)
			kampf.zeige_verpuffen(treffer["position"], FARBE)
			return true
		netz.position = nach
		netz.basis = Basis.looking_at(tempo, Vector3.UP, true)
		# Die Spur wächst erst hinter der Spitze und reicht nie bis in die Hand.
		strecke += von.distance_to(nach)
		var laenge: float = minf(strecke, SPURLAENGE)
		spur.scale.y = laenge / SPURLAENGE
		spur.position.z = -0.5 * laenge - 0.18
		spur.visible = true
		return nach.y <= 0.0
