class_name Gegner
extends CharacterBody3D
## Kriecher und Brecher. Beide jagen den Helden und kündigen jeden Angriff
## am Boden an: der Kriecher mit einer Linie, der Brecher mit einem Kreis.
## Die Anzeige füllt sich, bis der Angriff kommt.

signal besiegt(gegner: Gegner)

enum Art { KRIECHER, BRECHER }
enum Zustand { ERSCHEINEN, JAGEN, ANKUENDIGEN, ANGRIFF, ERHOLEN, TAUMELN, TOT }

const ENTFERNEN_NACH: float = 0.3

var art: Art
var werte: KampfWerte
var probe: KampfProbe
var zustand: Zustand = Zustand.ERSCHEINEN
var leben: float
var max_leben: float
var radius: float

# Werte der Art, beim Erzeugen aus KampfWerte übernommen.
var _tempo: float
var _ankuendigung: float
var _schaden: float
var _rueckstoss_auf_held: float
var _erholung: float
var _angriffsabstand: float
var _abklingzeit_nach_angriff: float
var _standfestigkeit: int
var _masse: float
var _taumeln: float
var _hoehe: float

var _zeit: float = 0.0
var _abklingzeit: float = 0.0
var _angriffs_richtung: Vector3 = Vector3.FORWARD
var _gesprungen: float = 0.0
var _held_getroffen: bool = false
var _rueckstoss: Vector3 = Vector3.ZERO
var _blitz: float = 0.0
var _seite: float = 1.0
var _figur: Node3D
var _material: StandardMaterial3D
var _grundfarbe: Color
var _anzeige: MeshInstance3D
var _anzeige_fuellung: MeshInstance3D
var _arme: Array[MeshInstance3D] = []
var _erscheinen_marke: MeshInstance3D
var _balken: Node3D
var _balken_fuellung: MeshInstance3D


func _init(gegner_art: Art, kampf_werte: KampfWerte, kampf_probe: KampfProbe, seite: float) -> void:
	art = gegner_art
	werte = kampf_werte
	probe = kampf_probe
	_seite = seite
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	if art == Art.KRIECHER:
		name = "Kriecher"
		max_leben = werte.kriecher_leben
		radius = werte.kriecher_radius
		_tempo = werte.kriecher_tempo
		_ankuendigung = werte.kriecher_ankuendigung
		_schaden = werte.kriecher_schaden
		_rueckstoss_auf_held = werte.kriecher_rueckstoss
		_erholung = werte.kriecher_erholung
		_angriffsabstand = werte.kriecher_angriffsabstand
		_abklingzeit_nach_angriff = werte.kriecher_abklingzeit
		_standfestigkeit = werte.kriecher_standfestigkeit
		_masse = werte.kriecher_masse
		_taumeln = werte.kriecher_taumeln
		_hoehe = 1.0
	else:
		name = "Brecher"
		max_leben = werte.brecher_leben
		radius = werte.brecher_radius
		_tempo = werte.brecher_tempo
		_ankuendigung = werte.brecher_ankuendigung
		_schaden = werte.brecher_schaden
		_rueckstoss_auf_held = werte.brecher_rueckstoss
		_erholung = werte.brecher_erholung
		_angriffsabstand = werte.brecher_angriffsabstand
		_abklingzeit_nach_angriff = werte.brecher_abklingzeit
		_standfestigkeit = werte.brecher_standfestigkeit
		_masse = werte.brecher_masse
		_taumeln = werte.brecher_taumeln
		_hoehe = 2.0
	leben = max_leben
	_baue_figur()
	_setze_kollision(false)


func _ready() -> void:
	_baue_lebensbalken()


func ist_aktiv() -> bool:
	return zustand != Zustand.ERSCHEINEN and zustand != Zustand.TOT


func greift_an() -> bool:
	return zustand == Zustand.ANKUENDIGEN or zustand == Zustand.ANGRIFF


## Überspringt die Ankündigung des Erscheinens, etwa für Tests.
func sofort_erscheinen() -> void:
	_erscheinen()


func nimm_treffer(schaden: float, richtung: Vector3, rueckstoss: float, wucht: int) -> void:
	if not ist_aktiv():
		return
	leben -= schaden
	_blitz = werte.blitz_dauer
	_rueckstoss = richtung * rueckstoss / _masse
	_figur.scale = Vector3(1.25, 0.8, 1.25)
	if leben <= 0.0:
		_sterben()
		return
	if wucht >= _standfestigkeit:
		_anzeige_aus()
		zustand = Zustand.TAUMELN
		_zeit = 0.0


func _physics_process(delta: float) -> void:
	_zeit += delta
	_blitz = maxf(0.0, _blitz - delta)
	_abklingzeit = maxf(0.0, _abklingzeit - delta)
	_aktualisiere_aussehen(delta)
	if zustand == Zustand.ERSCHEINEN:
		_erscheinen_marke.scale = Vector3.ONE * (0.6 + 0.4 * sin(_zeit * 18.0))
		if _zeit >= werte.erscheinen_ankuendigung:
			_erscheinen()
		return
	if zustand == Zustand.TOT:
		_figur.scale = Vector3.ONE * maxf(0.01, 1.0 - _zeit / ENTFERNEN_NACH)
		if _zeit >= ENTFERNEN_NACH:
			queue_free()
		return

	var held: Held = probe.held
	var zum_held: Vector3 = held.position - position
	zum_held.y = 0.0
	var abstand: float = zum_held.length()
	var richtung: Vector3 = zum_held / abstand if abstand > 0.01 else -global_basis.z
	var bewegung := Vector3.ZERO

	match zustand:
		Zustand.JAGEN:
			bewegung = _jagen(richtung, abstand, held)
		Zustand.ANKUENDIGEN:
			_ankuendigen_fortsetzen()
		Zustand.ANGRIFF:
			bewegung = _sprung_fortsetzen(delta, held)
		Zustand.ERHOLEN:
			for arm in _arme:
				arm.position.y = lerpf(arm.position.y, 1.0, 0.08)
			if _zeit >= _erholung:
				zustand = Zustand.JAGEN
				_abklingzeit = _abklingzeit_nach_angriff
		Zustand.TAUMELN:
			if _zeit >= _taumeln:
				zustand = Zustand.JAGEN

	velocity = bewegung + _rueckstoss
	_rueckstoss = _rueckstoss.lerp(Vector3.ZERO, minf(1.0, 8.0 * delta))
	move_and_slide()
	position.y = 0.0


func _jagen(richtung: Vector3, abstand: float, held: Held) -> Vector3:
	if held.zustand == Held.Zustand.TOT:
		return Vector3.ZERO
	_drehe_zu(richtung)
	if abstand <= _angriffsabstand and _abklingzeit <= 0.0 and probe.angriff_frei():
		_ankuendigen_beginnen(richtung)
		return Vector3.ZERO
	var bewegung := Vector3.ZERO
	var wunschabstand: float = _angriffsabstand * (0.8 if art == Art.KRIECHER else 0.7)
	if abstand > wunschabstand:
		bewegung = richtung * _tempo
	elif art == Art.KRIECHER:
		# Kreisen, bis ein Angriff frei ist. Das verteilt die Kriecher um den Helden.
		bewegung = Vector3(-richtung.z, 0.0, richtung.x) * _seite * _tempo * 0.5
	bewegung += _abstand_zu_anderen() * _tempo
	return bewegung.limit_length(_tempo)


func _abstand_zu_anderen() -> Vector3:
	var weg := Vector3.ZERO
	for anderer: Gegner in probe.gegner:
		if anderer == self or not anderer.ist_aktiv():
			continue
		var abstand_vektor: Vector3 = position - anderer.position
		abstand_vektor.y = 0.0
		var abstand: float = abstand_vektor.length()
		var mindestabstand: float = radius + anderer.radius + 0.4
		if abstand > 0.01 and abstand < mindestabstand:
			weg += abstand_vektor / abstand * (1.0 - abstand / mindestabstand)
	return weg


func _ankuendigen_beginnen(richtung: Vector3) -> void:
	zustand = Zustand.ANKUENDIGEN
	_zeit = 0.0
	_angriffs_richtung = richtung
	look_at(position + richtung, Vector3.UP)
	_anzeige.visible = true
	_anzeige_fuellung.visible = true
	_ankuendigen_fortsetzen()
	probe.geraeusche.spiele("ankuendigung", 1.45 if art == Art.KRIECHER else 0.7)


func _ankuendigen_fortsetzen() -> void:
	var fortschritt: float = clampf(_zeit / _ankuendigung, 0.0, 1.0)
	if art == Art.KRIECHER:
		var laenge: float = werte.kriecher_sprung_weite + radius
		_anzeige_fuellung.scale.z = maxf(0.01, fortschritt)
		_anzeige_fuellung.position.z = -laenge * fortschritt * 0.5
		_figur.scale.y = lerpf(1.0, 0.7, fortschritt)
	else:
		_anzeige_fuellung.scale = Vector3(maxf(0.01, fortschritt), 1.0, maxf(0.01, fortschritt))
		for arm in _arme:
			arm.position.y = lerpf(1.0, 2.3, ease(fortschritt, 0.5))
	if fortschritt < 1.0:
		return
	_anzeige_aus()
	_zeit = 0.0
	if art == Art.KRIECHER:
		zustand = Zustand.ANGRIFF
		_gesprungen = 0.0
		_held_getroffen = false
		probe.geraeusche.spiele("schlag", 1.35)
	else:
		_bodenschlag()


func _sprung_fortsetzen(delta: float, held: Held) -> Vector3:
	_gesprungen += werte.kriecher_sprung_tempo * delta
	var abstand: float = Vector2(held.position.x - position.x, held.position.z - position.z).length()
	if not _held_getroffen and abstand <= radius + werte.held_radius + 0.15:
		_held_getroffen = held.nimm_schaden(_schaden, position, _rueckstoss_auf_held)
	# Ende nach voller Weite oder wenn eine Wand oder ein Körper bremst.
	var gebremst: bool = _zeit > 0.05 and get_real_velocity().length() < werte.kriecher_sprung_tempo * 0.3
	if _gesprungen >= werte.kriecher_sprung_weite or gebremst:
		zustand = Zustand.ERHOLEN
		_zeit = 0.0
		return Vector3.ZERO
	return _angriffs_richtung * werte.kriecher_sprung_tempo


func _bodenschlag() -> void:
	var mitte: Vector3 = position - global_basis.z * werte.brecher_schlag_vorne
	mitte.y = 0.0
	var held: Held = probe.held
	var abstand: float = Vector2(held.position.x - mitte.x, held.position.z - mitte.z).length()
	if abstand <= werte.brecher_schlag_radius + werte.held_radius * 0.5:
		held.nimm_schaden(_schaden, mitte, _rueckstoss_auf_held)
	for arm in _arme:
		arm.position.y = 0.45
	probe.zeige_ring(mitte, werte.brecher_schlag_radius, Color(1.0, 0.45, 0.1, 0.8))
	probe.wackeln(werte.wackeln_bodenschlag)
	probe.geraeusche.spiele("schwer", 0.55, 2.0)
	zustand = Zustand.ERHOLEN


func _erscheinen() -> void:
	zustand = Zustand.JAGEN
	_zeit = 0.0
	_abklingzeit = 0.6
	_figur.visible = true
	_erscheinen_marke.visible = false
	_setze_kollision(true)


func _sterben() -> void:
	zustand = Zustand.TOT
	_zeit = 0.0
	_anzeige_aus()
	_balken.visible = false
	_setze_kollision(false)
	probe.splitter(position + Vector3(0.0, _hoehe * 0.5, 0.0), _grundfarbe)
	besiegt.emit(self)


func _setze_kollision(an: bool) -> void:
	collision_layer = Held.EBENE_GEGNER if an else 0
	collision_mask = (Held.EBENE_WELT | Held.EBENE_HELD | Held.EBENE_GEGNER) if an else Held.EBENE_WELT


func _anzeige_aus() -> void:
	_anzeige.visible = false
	_anzeige_fuellung.visible = false
	_figur.scale.y = 1.0


func _drehe_zu(richtung: Vector3) -> void:
	var ziel: float = atan2(-richtung.x, -richtung.z)
	rotation.y = lerp_angle(rotation.y, ziel, 0.2)


func _aktualisiere_aussehen(delta: float) -> void:
	if _blitz > 0.0:
		_material.albedo_color = Color.WHITE
		_material.emission = Color.WHITE
	else:
		_material.albedo_color = _grundfarbe
		_material.emission = Color.BLACK
	var kauert: bool = art == Art.KRIECHER and zustand == Zustand.ANKUENDIGEN
	if zustand != Zustand.TOT and not kauert:
		_figur.scale = _figur.scale.lerp(Vector3.ONE, minf(1.0, 12.0 * delta))
	if _balken != null:
		var anteil: float = clampf(leben / max_leben, 0.0, 1.0)
		_balken.visible = ist_aktiv() and anteil < 1.0
		_balken.global_position = global_position + Vector3(0.0, _hoehe + 0.6, 0.0)
		_balken_fuellung.scale.x = maxf(0.01, anteil)
		_balken_fuellung.position.x = -(1.0 - anteil) * 0.5


func _baue_figur() -> void:
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = radius
	kapsel.height = maxf(_hoehe, radius * 2.0)
	form.shape = kapsel
	form.position.y = kapsel.height * 0.5
	add_child(form)

	_figur = Node3D.new()
	_figur.visible = false
	add_child(_figur)
	_material = StandardMaterial3D.new()
	_material.emission_enabled = true
	_material.emission_energy_multiplier = 1.2
	_material.roughness = 0.6
	var augen_farbe: Color
	if art == Art.KRIECHER:
		_grundfarbe = Color(0.55, 0.12, 0.08)
		_figur.add_child(_quader(Vector3(0.8, 0.55, 1.0), Vector3(0.0, 0.3, 0.0), _material))
		augen_farbe = Color(1.0, 0.85, 0.2)
		for x: float in [-0.18, 0.18]:
			_figur.add_child(_kugel(0.08, Vector3(x, 0.45, -0.5), KampfProbe.leuchtmaterial(augen_farbe, 4.0)))
	else:
		_grundfarbe = Color(0.3, 0.22, 0.32)
		_figur.add_child(_quader(Vector3(1.3, 1.8, 1.0), Vector3(0.0, 0.9, 0.0), _material))
		_figur.add_child(_quader(Vector3(0.6, 0.45, 0.6), Vector3(0.0, 2.0, -0.1), _material))
		augen_farbe = Color(1.0, 0.4, 0.1)
		for x: float in [-0.14, 0.14]:
			_figur.add_child(_kugel(0.07, Vector3(x, 2.05, -0.42), KampfProbe.leuchtmaterial(augen_farbe, 4.0)))
		for x: float in [-0.9, 0.9]:
			var arm := _quader(Vector3(0.4, 1.2, 0.45), Vector3(x, 1.0, -0.1), _material)
			_figur.add_child(arm)
			_arme.append(arm)
	_material.albedo_color = _grundfarbe

	# Kriecher rot, Brecher orange: Beide heben sich vom grauen Boden ab.
	var anzeige_farbe := Color(1.0, 0.12, 0.05, 0.28) if art == Art.KRIECHER else Color(1.0, 0.45, 0.0, 0.25)
	var fuellung_farbe := Color(1.0, 0.25, 0.1, 0.6) if art == Art.KRIECHER else Color(1.0, 0.6, 0.1, 0.55)
	if art == Art.KRIECHER:
		var laenge: float = werte.kriecher_sprung_weite + radius
		var breite: float = radius * 2.0 + 0.3
		_anzeige = _bodenflaeche(PlaneMesh.new(), anzeige_farbe)
		(_anzeige.mesh as PlaneMesh).size = Vector2(breite, laenge)
		_anzeige.position = Vector3(0.0, 0.03, -laenge * 0.5)
		_anzeige_fuellung = _bodenflaeche(PlaneMesh.new(), fuellung_farbe)
		(_anzeige_fuellung.mesh as PlaneMesh).size = Vector2(breite, laenge)
		_anzeige_fuellung.position = Vector3(0.0, 0.04, 0.0)
	else:
		var kreis := CylinderMesh.new()
		kreis.top_radius = werte.brecher_schlag_radius
		kreis.bottom_radius = werte.brecher_schlag_radius
		kreis.height = 0.02
		kreis.radial_segments = 48
		_anzeige = _bodenflaeche(kreis, anzeige_farbe)
		_anzeige.position = Vector3(0.0, 0.03, -werte.brecher_schlag_vorne)
		_anzeige_fuellung = _bodenflaeche(kreis, fuellung_farbe)
		_anzeige_fuellung.position = Vector3(0.0, 0.04, -werte.brecher_schlag_vorne)
	add_child(_anzeige)
	add_child(_anzeige_fuellung)
	_anzeige_aus()

	var marke := CylinderMesh.new()
	marke.top_radius = radius + 0.3
	marke.bottom_radius = radius + 0.3
	marke.height = 0.02
	_erscheinen_marke = _bodenflaeche(marke, Color(0.5, 0.0, 0.0, 0.5))
	_erscheinen_marke.position.y = 0.03
	add_child(_erscheinen_marke)


func _baue_lebensbalken() -> void:
	_balken = Node3D.new()
	_balken.top_level = true
	add_child(_balken)
	_balken.global_basis = probe.kamera_ausrichtung()
	var breite: float = 1.0 if art == Art.KRIECHER else 1.6
	_balken.scale = Vector3(breite, 1.0, 1.0)
	_balken.add_child(_quader(Vector3(1.0, 0.1, 0.02), Vector3.ZERO, KampfProbe.leuchtmaterial(Color(0.1, 0.05, 0.05), 0.0)))
	_balken_fuellung = _quader(Vector3(1.0, 0.1, 0.02), Vector3(0.0, 0.0, 0.01), KampfProbe.leuchtmaterial(Color(0.9, 0.15, 0.1), 1.0))
	_balken.add_child(_balken_fuellung)
	_balken.visible = false


func _quader(groesse: Vector3, ort: Vector3, material: Material) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	var netz := BoxMesh.new()
	netz.size = groesse
	teil.mesh = netz
	teil.material_override = material
	teil.position = ort
	return teil


func _kugel(kugel_radius: float, ort: Vector3, material: Material) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	var netz := SphereMesh.new()
	netz.radius = kugel_radius
	netz.height = kugel_radius * 2.0
	teil.mesh = netz
	teil.material_override = material
	teil.position = ort
	return teil


func _bodenflaeche(netz: Mesh, farbe: Color) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	teil.mesh = netz
	teil.material_override = KampfProbe.flaechenmaterial(farbe)
	teil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return teil
