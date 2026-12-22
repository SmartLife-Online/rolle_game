class_name Hoellentor
extends Node3D
## Das sichtbare Tor eines Ausgangs: zwei Pfosten mit Zahnrädern, eine Schwelle
## mit Schacht und ein Gitter unter einem breiten Sperrbalken, das darin versinkt.
## Versenkt schließt der Balken den Schacht bündig ab. Kollision und
## Zustand gehören dem Einsatz (HoellenEinsatz._setze_tore()), das Tor zeigt sie nur.
## Der Weg ist sofort begehbar. Das Gitter fällt deshalb in einer Fünftelsekunde,
## nur Räder, Staub und Schwellenlicht klingen länger aus.
##
## Eigene Achsen: x längs der Mauer, y nach oben, z vom Raum nach außen.

## Höhe des Sperrbalkens je Seite. Vorn liegt er tief, damit er den Helden nicht verdeckt.
const HOCH: Array[float] = [1.60, 0.90, 1.30, 1.30]
## Mitte und Tiefe des Schachts, von der Innenseite der Mauer nach außen.
const SCHACHT := Vector2(0.67, 0.78)
const FALL: float = 0.18
const STOSS: float = 0.13
const NACHLAUF: float = 1.3

var offen: bool = false

## Je Seite ein Rahmen, für alle Räume gemeinsam.
static var _rahmen: Dictionary[int, Rahmen] = {}
static var _gitternetze: Dictionary[int, ArrayMesh] = {}
static var _radnetz: ArrayMesh
static var _scheibe: ArrayMesh
static var _tafel: ArrayMesh

var _gitter: Node3D
var _siegel: MeshInstance3D
var _schild: MeshInstance3D
var _seite: int
var _halter: MeshInstance3D
var _raeder: Array[MeshInstance3D] = []
var _licht: MeshInstance3D
var _schein: OmniLight3D
var _staub: CPUParticles3D
## Zeit seit dem letzten Wechsel in echten Sekunden, danach ruht das Tor.
var _uhr: float = INF
var _drall: float = 0.0


class Rahmen:
	var netze: Array[ArrayMesh] = []
	var raeder: Array[Vector3] = []


## `seite` bestimmt Höhe und Sturz, die Stoffe kommen von der Kulisse.
func _init(seite: int, stein: ShaderMaterial, eisen: ShaderMaterial, licht: Tiefenlicht, breite: float, schildeisen: ShaderMaterial) -> void:
	_seite = seite
	rotation.y = [PI, 0.0, -PI * 0.5, PI * 0.5][seite]
	if not _rahmen.has(seite):
		_rahmen[seite] = _mauere_rahmen(seite, breite)
	var stoffe: Array[ShaderMaterial] = [stein, eisen]
	for i: int in 2:
		var teil := MeshInstance3D.new()
		teil.mesh = _rahmen[seite].netze[i]
		teil.material_override = stoffe[i]
		add_child(teil)
	if _radnetz == null:
		_radnetz = _schmiede_rad()
	for ort: Vector3 in _rahmen[seite].raeder:
		var rad := MeshInstance3D.new()
		rad.mesh = _radnetz
		rad.material_override = eisen
		rad.position = ort
		add_child(rad)
		_raeder.append(rad)
	_gitter = Node3D.new()
	add_child(_gitter)
	_gitter.position.z = SCHACHT.x
	if not _gitternetze.has(seite):
		_gitternetze[seite] = _schmiede_gitter(breite, HOCH[seite])
	var stahl := MeshInstance3D.new()
	stahl.mesh = _gitternetze[seite]
	stahl.material_override = eisen
	_gitter.add_child(stahl)
	_siegel = MeshInstance3D.new()
	if _scheibe == null:
		_scheibe = Steinwerk._prisma([Vector2(0.355, 0.0), Vector2(0.37, 0.02), Vector2(0.37, 0.05), Vector2(0.35, 0.07)], 14, 0.0, 5, true)
	_siegel.mesh = _scheibe
	var rune := ShaderMaterial.new()
	rune.shader = preload("res://spiel/raeume/torsiegel.gdshader")
	_siegel.material_override = rune
	_gitter.add_child(_siegel)
	_siegel.position = Vector3(0.0, HOCH[seite] - 0.03, 0.0)
	if _tafel == null:
		_tafel = _schmiede_tafel()
	_schild = MeshInstance3D.new()
	_schild.mesh = _tafel
	_schild.material_override = schildeisen
	add_child(_schild)
	_halter = MeshInstance3D.new()
	_halter.mesh = _schmiede_halter(seite, schildort(seite).y)
	_halter.material_override = schildeisen
	add_child(_halter)
	_licht = MeshInstance3D.new()
	var teppich := PlaneMesh.new()
	teppich.size = Vector2(3.4, 5.2)
	_licht.mesh = teppich
	var schwelle := ShaderMaterial.new()
	schwelle.shader = preload("res://spiel/raeume/schwellenlicht.gdshader")
	schwelle.set_shader_parameter(&"licht", licht.schwelle)
	_licht.material_override = schwelle
	_licht.position = Vector3(0.0, 0.035, 0.2)
	_licht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_licht.visible = false
	add_child(_licht)
	_schein = OmniLight3D.new()
	_schein.position = Vector3(0.0, HOCH[seite] + 0.65, 0.35)
	_schein.omni_range = 4.2
	_schein.light_color = Color(1.0, 0.10, 0.05)
	_schein.light_energy = 0.8
	_schein.light_specular = 0.2
	add_child(_schein)
	_staub = _neuer_staub()
	add_child(_staub)
	_stelle(0.0)


func _ready() -> void:
	# Das Siegel liegt im Balken und steht aus jeder Wandrichtung aufrecht im Bild.
	_siegel.global_basis = Basis.IDENTITY
	_schild.global_basis = _neigung()
	_schild.global_position = global_position + Raumplan.hinaus(_seite) * KampfProbe.WAND_DICKE * 0.5 + schildort(_seite) - _neigung().z * 0.09
	_halter.global_basis = Basis.IDENTITY
	_halter.global_position = _schild.global_position
	set_process(_uhr < NACHLAUF)


## Tafeln stehen parallel zum Bild der festen Spielkamera.
static func _neigung() -> Basis:
	return Basis(Vector3.RIGHT, -atan2(15.0, 9.5))


## Mitte der Tafel, gemessen ab der Mitte der Wand am Boden: hinten auf dem Sturz,
## seitlich an der Kante des Pfostens hinter dem Weg, vorn niedrig auf der
## Brüstung neben dem Durchgang. Höher verdeckte sie dort Gegner und Warnlinien,
## seitlich läge sie beim Durchlaufen auf den Hinweiszeilen der Anzeige.
static func schildort(seite: int) -> Vector3:
	match seite:
		KampfProbe.Seite.HINTEN:
			return Vector3(0.0, 3.04, 0.14)
		KampfProbe.Seite.VORN:
			return Vector3(-3.78, 1.15, -0.45)
		KampfProbe.Seite.LINKS:
			return Vector3(-0.25, 2.36, -1.24)
	return Vector3(0.25, 2.36, -1.24)


## Schreibt das Schild auf die Tafel. Sein Knoten bleibt über dem Tor, nur die
## Schrift rückt in der Bildebene an ihren Platz.
static func haenge_schild(schild: Label3D, seite: int, blick: Basis) -> void:
	var ort: Vector3 = schildort(seite)
	schild.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	schild.basis = blick
	schild.position.y = ort.y - ort.z * blick.y.y / blick.y.z
	schild.offset = Vector2(ort.x, ort.z / blick.y.z + 0.045) / schild.pixel_size
	schild.no_depth_test = false
	schild.font_size = 36
	schild.outline_size = 8
	schild.modulate = Color(0.95, 0.80, 0.56)
	schild.outline_modulate = Color(0.03, 0.02, 0.02, 0.9)


## Zeigt den Zustand des Ausgangs. Ohne `bewegt` steht das Gitter sofort richtig,
## etwa beim Betreten eines geräumten Raums. `verzug` hält die Bewegung kurz zurück.
func setze(auf: bool, bewegt: bool, verzug: float = 0.0) -> void:
	if offen == auf and bewegt:
		return
	offen = auf
	_uhr = -verzug if bewegt else INF
	if bewegt:
		_staub.restart()
		_staub.emitting = true
	else:
		_stelle(1.0 if auf else 0.0)
		_schein.light_color = _farbe(auf)
		_schein.light_energy = 0.55 if auf else 0.8
		_siegel.set_instance_shader_parameter(&"sperre", 0.0 if auf else 1.0)
		_licht.set_instance_shader_parameter(&"offen", 1.0 if auf else 0.0)
		_licht.visible = auf
	set_process(bewegt)


## 0 geschlossen, 1 versenkt.
func _stelle(anteil: float) -> void:
	_gitter.position.y = -(HOCH[_seite] + 0.02) * anteil


func _farbe(auf: bool) -> Color:
	if auf:
		return (_licht.material_override as ShaderMaterial).get_shader_parameter(&"licht")
	return Color(1.0, 0.10, 0.05)


func _process(_delta: float) -> void:
	# Der Trefferstopp des letzten Schlags hält das Tor nicht auf.
	var echt: float = KampfProbe.bildzeit
	_uhr += echt
	if _uhr < 0.0:
		return
	var ruhe: float = clampf(_uhr / NACHLAUF, 0.0, 1.0)
	if offen:
		var fall: float = minf(1.0, _uhr / FALL)
		_stelle(fall * fall)
		_siegel.set_instance_shader_parameter(&"sperre", maxf(0.0, 1.0 - _uhr / 0.07))
		var hell: float = smoothstep(0.08, 0.55, _uhr)
		_licht.visible = true
		_licht.set_instance_shader_parameter(&"offen", hell * (1.0 + 0.7 * exp(-_uhr * 3.0)))
		_schein.light_color = _farbe(false).lerp(_farbe(true), smoothstep(0.03, 0.22, _uhr))
		_schein.light_energy = lerpf(0.25, 0.55, hell) + 0.5 * exp(-pow((_uhr - 0.25) * 6.0, 2.0))
	else:
		var hoch: float = minf(1.0, _uhr / STOSS)
		# Die Zähne schlagen an und federn kurz nach.
		var feder: float = 0.045 * sin(_uhr * 58.0) * exp(-_uhr * 13.0) if hoch >= 1.0 else 0.0
		_stelle(1.0 - hoch * (2.0 - hoch))
		_gitter.position.y += feder
		_licht.set_instance_shader_parameter(&"offen", maxf(0.0, 1.0 - _uhr / 0.16))
		_licht.visible = _uhr < 0.16
		var glimm: float = smoothstep(0.06, 0.22, _uhr)
		_siegel.set_instance_shader_parameter(&"sperre", glimm * (1.0 + 1.6 * exp(-_uhr * 4.0)))
		_schein.light_color = _farbe(false)
		_schein.light_energy = glimm * (0.8 + 1.3 * exp(-_uhr * 4.0))
	# Die Räder drehen mit dem Gitter an und laufen aus.
	_drall = (-1.0 if offen else 1.0) * 17.0 * exp(-_uhr * 4.2) * (1.0 - ruhe)
	for i: int in _raeder.size():
		_raeder[i].rotate_object_local(Vector3.UP, _drall * echt * (1.0 if i == 0 else -1.0))
	if ruhe >= 1.0:
		set_process(false)


static func _mauere_rahmen(seite: int, breite: float) -> Rahmen:
	var fertig := Rahmen.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 60 + seite
	var h: float = [2.75, 1.0, 1.95, 1.95][seite]
	var steine: Array[StringName] = []
	var lagen: Array[Transform3D] = []
	var stahl: Array[StringName] = []
	var stahllagen: Array[Transform3D] = []
	var pfosten: float = Raumplan.PFOSTEN
	for r: int in [-1, 1]:
		var x: float = r * (breite * 0.5 + pfosten * 0.5 - 0.02)
		var y: float = 0.0
		while y < h - 0.05:
			var s: float = minf(rng.randf_range(0.46, 0.66), h - y)
			steine.append(StringName("block%d" % (rng.randi() % 3)))
			lagen.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.02, 0.02)) * Basis.from_scale(Vector3(pfosten, s - 0.015, 1.36)), Vector3(x, y + s * 0.5, 0.56)))
			y += s
		steine.append(StringName("deckstein%d" % (rng.randi() % 3)))
		lagen.append(Transform3D(Basis.from_scale(Vector3(pfosten + 0.16, 0.8, 1.56)), Vector3(x, h + 0.08, 0.56)))
		# Eisenbänder um die Pfosten und Dornen an den Außenkanten.
		for k: float in [0.42, h - 0.32]:
			for z: float in [-0.14, 1.26]:
				stahl.append(&"schiene")
				stahllagen.append(Transform3D(Basis.from_scale(Vector3(pfosten + 0.1, 1.0, 0.6)), Vector3(x, k, z)))
			stahl.append(&"schiene")
			stahllagen.append(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.44, 1.0, 0.6)), Vector3(x - r * (pfosten * 0.5 + 0.015), k, 0.56)))
		for z: float in [-0.08, 1.2]:
			stahl.append(&"dorn")
			stahllagen.append(Transform3D(Basis(Vector3.BACK, -r * 0.22) * Basis.from_scale(Vector3(1.3, 0.62 if seite != KampfProbe.Seite.VORN else 0.4, 1.3)), Vector3(x + r * 0.3, h + 0.16, z)))
		fertig.raeder.append(Vector3(x - r * 0.03, h + 0.2, 0.56))
	if seite == KampfProbe.Seite.HINTEN:
		# Ein Sturz trägt hinten das Schild. An den anderen Seiten stünde er vor dem Helden.
		steine.append(&"block1")
		lagen.append(Transform3D(Basis.from_scale(Vector3(breite + 0.5, 0.42, 0.7)), Vector3(0.0, h - 0.24, 0.82)))
	# Schwelle: zwei Steine, dazwischen der eingefasste Schacht mit dunklem Grund.
	var innen: float = SCHACHT.x - SCHACHT.y * 0.5
	var aussen: float = SCHACHT.x + SCHACHT.y * 0.5
	for z: Vector2 in [Vector2(-0.16, innen), Vector2(aussen, 1.36)]:
		steine.append(&"platte1")
		lagen.append(Transform3D(Basis.from_scale(Vector3(breite + 0.6, 1.0, z.y - z.x)), Vector3(0.0, -0.108, (z.x + z.y) * 0.5)))
	stahl.append(&"block0")
	stahllagen.append(Transform3D(Basis.from_scale(Vector3(breite + 0.6, 0.3, SCHACHT.y + 0.1)), Vector3(0.0, -0.36, SCHACHT.x)))
	for z: float in [innen, aussen]:
		stahl.append(&"schiene")
		stahllagen.append(Transform3D(Basis.from_scale(Vector3(breite, 1.6, 0.6)), Vector3(0.0, -0.08, z)))
	fertig.netze = [Steinwerk.fuege(steine, lagen), Steinwerk.fuege(stahl, stahllagen)]
	return fertig


## Neun Eisenzähne tragen den Sperrbalken: eine schwere Platte über die ganze
## Breite mit Rändern, Bändern und Nieten. In ihrer Mitte sitzt das Siegel.
static func _schmiede_gitter(breite: float, hoch: float) -> ArrayMesh:
	var teile: Array[StringName] = []
	var lagen: Array[Transform3D] = []
	var lang: float = breite - 0.05
	for i: int in 9:
		teile.append(&"schiene")
		lagen.append(Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(hoch, 1.1, 1.1)), Vector3((i - 4) * (breite - 0.3) / 8.0, hoch * 0.5 - 0.1, 0.0)))
	teile.append(&"schiene")
	lagen.append(Transform3D(Basis.from_scale(Vector3(lang, 1.3, 1.5)), Vector3(0.0, hoch * 0.42, 0.0)))
	var liegend := Basis(Vector3.RIGHT, PI * 0.5)
	teile.append(&"blech")
	lagen.append(Transform3D(liegend * Basis.from_scale(Vector3(lang, 0.54, 2.4)), Vector3(0.0, hoch - 0.09, 0.0)))
	teile.append(&"blech")
	lagen.append(Transform3D(liegend * Basis.from_scale(Vector3(0.94, SCHACHT.y - 0.03, 2.6)), Vector3(0.0, hoch - 0.08, 0.0)))
	for r: int in [-1, 1]:
		teile.append(&"schiene")
		lagen.append(Transform3D(Basis.from_scale(Vector3(lang, 1.7, 0.8)), Vector3(0.0, hoch - 0.10, r * 0.26)))
		for x: float in [0.60, 1.02, 1.42]:
			teile.append(&"schiene")
			lagen.append(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.62, 1.8, 1.0)), Vector3(r * x, hoch - 0.10, 0.0)))
			for z: float in [-0.2, 0.0, 0.2]:
				teile.append(&"niete")
				lagen.append(Transform3D(Basis.from_scale(Vector3.ONE * 1.1), Vector3(r * x, hoch + 0.005, z)))
	return Steinwerk.fuege(teile, lagen)


## Eiserne Tafel mit genietetem Rahmen, 2,2 m breit.
static func _schmiede_tafel() -> ArrayMesh:
	var teile: Array[StringName] = [&"blech"]
	var lagen: Array[Transform3D] = [Transform3D(Basis.from_scale(Vector3(2.12, 0.56, 1.0)), Vector3.ZERO)]
	for r: int in [-1, 1]:
		teile.append(&"schiene")
		lagen.append(Transform3D(Basis.from_scale(Vector3(2.24, 0.62, 0.8)), Vector3(0.0, r * 0.27, 0.02)))
		teile.append(&"schiene")
		lagen.append(Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(0.56, 0.62, 0.8)), Vector3(r * 1.08, 0.0, 0.02)))
		teile.append(&"dorn")
		lagen.append(Transform3D(Basis(Vector3.BACK, -r * 0.5) * Basis.from_scale(Vector3(0.8, 0.26, 0.8)), Vector3(r * 1.09, 0.28, 0.0)))
		for u: int in [-1, 1]:
			teile.append(&"niete")
			lagen.append(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(r * 1.08, u * 0.27, 0.06)))
	return Steinwerk.fuege(teile, lagen)


## Was eine Tafel hält, um deren Mitte und längs der Bildachsen: seitlich zwei
## Winkel am Pfosten, vorn zwei Pfähle auf der Brüstung, hinten zwei Eisenbänder
## am Sturz.
static func _schmiede_halter(seite: int, hoehe: float) -> ArrayMesh:
	var teile: Array[StringName] = []
	var lagen: Array[Transform3D] = []
	var stab := func(von: Vector3, nach: Vector3, dick: float) -> void:
		var x: Vector3 = von.direction_to(nach)
		var z: Vector3 = Vector3.BACK if absf(x.z) < 0.9 else Vector3.UP
		z = (z - x * x.dot(z)).normalized()
		teile.append(&"schiene")
		lagen.append(Transform3D(Basis(x, z.cross(x), z) * Basis.from_scale(Vector3(von.distance_to(nach), dick, dick)), (von + nach) * 0.5))
	if seite == KampfProbe.Seite.HINTEN:
		for r: int in [-1, 1]:
			stab.call(Vector3(r * 1.02, -0.35, -0.02), Vector3(r * 1.02, 0.30, -0.30), 1.4)
			stab.call(Vector3(r * 1.02, 0.28, -0.30), Vector3(r * 1.02, 0.10, 0.02), 1.4)
		return Steinwerk.fuege(teile, lagen)
	if seite == KampfProbe.Seite.VORN:
		var krone: float = Raumplan.HOEHE_VORN - hoehe
		for r: int in [-1, 1]:
			stab.call(Vector3(r * 1.18, krone, 0.16), Vector3(r * 1.18, 0.34, 0.06), 1.4)
			stab.call(Vector3(r * 1.22, 0.02, 0.10), Vector3(r * 0.86, 0.02, 0.06), 1.0)
			teile.append(&"dorn")
			lagen.append(Transform3D(Basis.from_scale(Vector3(1.3, 0.3, 1.3)), Vector3(r * 1.18, 0.32, 0.06)))
			teile.append(&"block0")
			lagen.append(Transform3D(Basis.from_scale(Vector3(0.34, 0.12, 0.34)), Vector3(r * 1.18, krone + 0.2, 0.16)))
		return Steinwerk.fuege(teile, lagen)
	# Zwei Winkel greifen über die Kante des Pfostens.
	for r: int in [-1, 1]:
		stab.call(Vector3(r * 0.42, 2.03 - hoehe, -0.88), Vector3(r * 0.42, 2.03 - hoehe, -0.06), 1.4)
		stab.call(Vector3(r * 0.42, 2.03 - hoehe, -0.62), Vector3(r * 0.42, 0.18, -0.40), 1.2)
		stab.call(Vector3(r * 0.42, 1.45 - hoehe, -0.26), Vector3(r * 0.42, -0.16, 0.12), 1.2)
	return Steinwerk.fuege(teile, lagen)


static func _schmiede_rad() -> ArrayMesh:
	var teile: Array[StringName] = [&"reif", &"reif"]
	var lagen: Array[Transform3D] = [Transform3D(Basis.from_scale(Vector3(0.62, 1.0, 0.62)), Vector3.ZERO), Transform3D(Basis.from_scale(Vector3(0.24, 1.8, 0.24)), Vector3.ZERO)]
	for i: int in 10:
		var w: float = TAU * i / 10.0
		teile.append(&"schiene")
		lagen.append(Transform3D(Basis(Vector3.UP, -w) * Basis.from_scale(Vector3(0.12, 0.9, 0.95)), Vector3(cos(w) * 0.37, 0.06, sin(w) * 0.37)))
	return Steinwerk.fuege(teile, lagen)


func _neuer_staub() -> CPUParticles3D:
	var teile := CPUParticles3D.new()
	var blatt := QuadMesh.new()
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://spiel/raeume/staub.gdshader")
	blatt.material = stoff
	teile.mesh = blatt
	teile.emitting = false
	teile.one_shot = true
	teile.explosiveness = 0.86
	teile.amount = 16
	teile.lifetime = 0.95
	teile.use_fixed_seed = true
	teile.seed = 7
	teile.position = Vector3(0.0, 0.08, SCHACHT.x)
	teile.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	teile.emission_box_extents = Vector3(1.45, 0.02, 0.36)
	teile.direction = Vector3.UP
	teile.spread = 62.0
	teile.initial_velocity_min = 0.5
	teile.initial_velocity_max = 1.5
	teile.damping_min = 1.2
	teile.damping_max = 2.0
	teile.gravity = Vector3(0.0, -0.4, 0.0)
	teile.scale_amount_min = 0.4
	teile.scale_amount_max = 0.95
	var wachsen := Curve.new()
	wachsen.add_point(Vector2(0.0, 0.35))
	wachsen.add_point(Vector2(1.0, 1.0))
	teile.scale_amount_curve = wachsen
	var blende := Gradient.new()
	blende.set_color(0, Color(1.0, 1.0, 1.0, 0.42))
	blende.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	teile.color_ramp = blende
	teile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return teile
