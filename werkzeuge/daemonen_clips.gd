extends SceneTree
## Backt die Körperbewegungen am jeweiligen Spielmodell. Nur dieser Export
## braucht die früheren Kalibrierposen. Das Spiel lädt die fertigen Spuren.
## Nach dem Figurenimport mit --headless --path . --script res://werkzeuge/daemonen_clips.gd
## ausführen. Ersetzt die drei lokalen Bibliotheken. Quellen in assets/QUELLEN.md.

const ZIEL := "res://assets/animationen/hoellenkoerper/"
const STUETZE := "res://assets/animationen/mixamo/bodenschlag_brecher_mixamo.fbx"
const ARME: Array[int] = [15, 42]
var werte := KampfWerte.new()
var modell: Node3D
var sk: Skeleton3D
var player: AnimationPlayer
var sammlung: AnimationLibrary
var mass: float
var basis: Array[Transform3D]
var ruhe: Array[Transform3D]
var tief: Array[Transform3D]
var fehler: bool


func _initialize() -> void:
	_bauen.call_deferred()


func _bauen() -> void:
	for pfad: String in [werte.brecher_figur, werte.glutwaechter_figur, werte.hexer_figur,
			werte.brecher_wechsel_bibliothek, werte.brecher_bibliothek, werte.held_bibliotheken["ual1"], STUETZE]:
		if not ResourceLoader.exists(pfad):
			push_error("Import fehlt für %s" % pfad)
			quit(1)
			return
	var err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ZIEL))
	if err != OK:
		push_error("%s: %s" % [ZIEL, error_string(err)])
		quit(1)
		return
	_laden(werte.brecher_figur, werte.brecher_figur_groesse)
	_pose_laden(werte.brecher_wechsel_bibliothek, "Aufrichten")
	tief = _lesen()
	_pose_laden(werte.brecher_bibliothek, "Atmen")
	_grundstellung()
	_clip("Basaltschlag", 1.15, 69, false, _basalt)
	_speichern("brecher")

	_laden(werte.glutwaechter_figur, werte.glutwaechter_figur_groesse)
	# Die bisherige statische Gelenkstellung im Stütz und beim Tod G12.
	_pose_laden(STUETZE, "mixamo_com", 83.0 / 60.0)
	tief = _lesen()
	_pose_laden(werte.held_bibliotheken["ual1"], "Idle")
	_grundstellung()
	_clip("Grundstellung", 0.1, 1, false, func(_t: float) -> void: pass)
	_clip("Stuetzpose", 0.1, 1, false, func(_t: float) -> void: _setzen(tief))
	_clip("Glutwacht", 4.0, 120, true, _wache)
	_clip("Schreiten", 1.12, 56, true, _schreiten)
	_clip("Fluegelschlag", 1.1, 66, false, _fluegelschlag)
	_clip("Sichelhieb", 0.95, 57, false, _sichel)
	_speichern("glutwaechter")

	_laden(werte.hexer_figur, werte.hexer_figur_groesse)
	_pose_laden(werte.held_bibliotheken["ual1"], "Idle")
	_grundstellung()
	_clip("Grundstellung", 0.1, 1, false, func(_t: float) -> void: pass)
	_clip("Beschwoerer", 4.0, 120, true, _lauschen)
	_clip("Pirsch", 0.638, 40, true, _pirsch)
	_clip("Abwehr", 0.85, 51, false, _abwehr)
	_speichern("hexer")
	quit(1 if fehler else 0)


func _laden(pfad: String, groesse: float) -> void:
	modell = (load(pfad) as PackedScene).instantiate() as Node3D
	root.add_child(modell)
	sk = modell.get_node("%GeneralSkeleton") as Skeleton3D
	assert(KoerperAnimation.skelett_passt(sk))
	mass = groesse
	player = AnimationPlayer.new()
	modell.add_child(player)
	sammlung = AnimationLibrary.new()


func _pose_laden(pfad: String, name_clip: String, zeit: float = 0.0) -> void:
	var name_lib := "pose%d" % player.get_animation_library_list().size()
	player.add_animation_library(name_lib, load(pfad) as AnimationLibrary)
	player.play(name_lib + "/" + name_clip, 0.0)
	player.seek(zeit, true)


func _grundstellung() -> void:
	ruhe = _lesen()
	basis.clear()
	for k: int in sk.get_bone_count():
		var tr := sk.get_bone_global_pose(k)
		tr.origin *= mass
		basis.append(tr)


func _lesen() -> Array[Transform3D]:
	var posen: Array[Transform3D] = []
	for k: int in sk.get_bone_count():
		posen.append(sk.get_bone_pose(k))
	return posen


func _setzen(posen: Array[Transform3D]) -> void:
	for k: int in posen.size():
		sk.set_bone_pose(k, posen[k])


func _speichern(name_datei: String) -> void:
	var pfad := ZIEL + name_datei + ".res"
	var err := ResourceSaver.save(sammlung, pfad, ResourceSaver.FLAG_COMPRESS)
	if err != OK:
		push_error("%s: %s" % [pfad, error_string(err)])
		fehler = true
	else:
		print(pfad, " ", sammlung.get_animation_list())
	modell.free()


func _clip(name_clip: String, dauer: float, schritte: int, schleife: bool, pose: Callable) -> void:
	var clip := Animation.new()
	clip.length = dauer
	if schleife:
		clip.loop_mode = Animation.LOOP_LINEAR
	# Zehenenden, Schwingen und Kiefer haben eigene Steuerungen.
	var spuren: Dictionary[int, int] = {}
	for k: int in range(65):
		if k in [5, 10, 21, 25, 29, 33, 37, 40, 48, 52, 56, 60, 64]:
			continue
		var spur := clip.add_track(Animation.TYPE_ROTATION_3D)
		clip.track_set_path(spur, NodePath("%GeneralSkeleton:" + sk.get_bone_name(k)))
		spuren[k] = spur
	var wurzel := clip.add_track(Animation.TYPE_POSITION_3D)
	clip.track_set_path(wurzel, ^"%GeneralSkeleton:Hips")
	for bild: int in schritte + 1:
		var t := dauer * bild / schritte
		_setzen(ruhe)
		pose.call(0.0 if schleife and bild == schritte else t)
		for k: int in spuren:
			var q := sk.get_bone_pose_rotation(k).normalized()
			clip.rotation_track_insert_key(spuren[k], t, q)
		clip.position_track_insert_key(wurzel, t, sk.get_bone_pose_position(0) / sk.motion_scale)
	sammlung.add_animation(name_clip, clip)


func _drehen(k: int, b: Basis) -> void:
	var eltern := sk.get_bone_parent(k)
	var lokal := sk.get_bone_global_pose(eltern).basis.inverse() * b if eltern >= 0 else b
	sk.set_bone_pose_rotation(k, lokal.orthonormalized().get_rotation_quaternion())


func _kippen(k: int, x: float, y: float, z: float) -> void:
	_drehen(k, Basis.from_euler(Vector3(x, y, z)) * sk.get_bone_global_pose(k).basis)


func _huefte(p: Vector3) -> void:
	sk.set_bone_pose_position(0, p / mass)


# Die Oberarme führen den Bogen, Unterarme und Hände folgen verzögert.
func _arm(k: int, winkel: float, breite: float, beuge: float, hand: float, quer: float = 0.0) -> void:
	var seite := 1.0 if k == 15 else -1.0
	for j: int in 3:
		var achse := basis[k + j].basis
		var ebene := Basis(Vector3.UP, quer) * Basis(Vector3.RIGHT, -winkel - (beuge if j > 0 else 0.0) + (hand if j == 2 else 0.0))
		var aus := Basis(Vector3.BACK, seite * breite * (1.0 if j == 0 else 0.12))
		_drehen(k + j, ebene * aus * Basis(Quaternion(achse.y.normalized(), Vector3.DOWN)) * achse)


func _basalt(t: float) -> void:
	var setzen := smoothstep(0.0, 0.34, t)
	var zug := smoothstep(0.245, 0.818, t)
	var strecken := smoothstep(0.31, 0.902, t)
	var fallen := smoothstep(0.80, 1.154, t)
	var last := setzen * (1.0 - zug)
	var bogen := sin(PI * zug)
	_huefte(Vector3(0.007 - 0.083 * last + 0.024 * bogen,
			1.13 - 0.153 * last + 0.053 * strecken - 0.43 * fallen,
			-0.114 - 0.116 * last - 0.034 * zug + 0.155 * fallen))
	_kippen(0, 0.24 * last + 0.70 * fallen, -0.11 * last + 0.218 * zug, -0.045 * last)
	_kippen(11, 0.127 * last - 0.211 * zug + 0.405 * fallen, 0.13 * setzen - 0.10 * zug, 0.046 * last)
	_kippen(12, -0.075 * zug + 0.136 * fallen, 0.045 * bogen, 0.0)
	_kippen(38, -0.30 * last + 0.252 * zug - 0.391 * fallen, -0.218 * zug, 0.031 * last)
	_kippen(39, -0.105 * last - 0.124 * fallen, -0.044 * bogen, 0.0)
	for k: int in ARME:
		var s := 1.0 if k == 15 else -1.0
		var hoch := smoothstep(0.277 + 0.021 * s, 0.832 + 0.014 * s, t)
		var ab := smoothstep(0.843, 1.127, t)
		var faust := smoothstep(0.889, 1.128, t)
		var drehen := -0.12 - 0.50 * setzen + 3.27 * hoch - 2.96 * ab
		var biegen := 0.66 + 0.38 * setzen - 0.569 * strecken - 0.49 * faust + 2.92 * (ab - faust)
		_kippen(k - 1, -0.173 * strecken + 0.30 * fallen, 0.045 * s * last, 0.32 * s * (strecken - fallen))
		_arm(k, drehen, 0.35 + 0.37 * bogen - 0.148 * hoch + 0.31 * ab, biegen, 0.085 * last, -s * 0.096 * hoch)
	# Beide Schulterplatten müssen trotz unterschiedlicher Armlänge
	# vor dem Abfangen tief genug stehen.
	var stuetze := smoothstep(0.929, 1.132, t)
	for k: int in [0, 11, 12, 13, 14, 38, 39, 41]:
		sk.set_bone_pose(k, sk.get_bone_pose(k).interpolate_with(tief[k], stuetze))
	_huefte(sk.get_bone_pose_position(0) * mass + Vector3.UP * 0.048 * stuetze)


# Ruhige Grundbewegung, darüber laufen Blick, Atmung und Flügelfedern
# unabhängig vom Beginn der Schleife weiter.
func _wache(t: float) -> void:
	var a := TAU * t / 4.0
	var last := sin(a) - 0.21 * sin(2.0 * a)
	var atem := sin(a - 0.63) + sin(0.63) * cos(2.0 * a)
	_kippen(0, -0.024 * atem, 0.069 * last, 0.018 * last)
	_kippen(12, -0.038 * atem, -0.08 * last, -0.041 * last)
	_kippen(14, -0.046 * atem, -0.048 * last, 0.052 * atem)
	_kippen(41, 0.064 * last, -0.018 * atem, -0.041 * atem)
	_kippen(39, 0.043 * last, 0.105 * sin(a) - 0.033 * sin(2.0 * a), 0.0)
	_kippen(16, 0.106 * last, 0.059 * atem, 0.0)
	_kippen(43, -0.079 * atem, 0.0, -0.068 * last)


func _schreiten(t: float) -> void:
	var a := TAU * (t / 1.12 + 0.055)
	var schritt := cos(a - 0.14)
	var last := sin(a + 0.15)
	_kippen(0, 0.006 * cos(a * 2.0), -0.063 * schritt, 0.024 * last)
	_kippen(12, -0.042, 0.104 * schritt, -0.018 * last)
	_kippen(38, -0.016 * cos(2.0 * a - 0.34), -0.045 * schritt, 0.038 * last)
	for k: int in ARME:
		var s := 1.0 if k == 15 else -1.0
		_kippen(k - 1, 0.0, 0.055 * schritt, -0.08 * last)
		_kippen(k, 0.173 * s * cos(a - 0.29), 0.0, s * 0.11)
		_kippen(k + 1, -0.105 + 0.145 * s * cos(a - 0.75), -s * 0.06, 0.0)
		_kippen(k + 2, 0.075 * s * cos(a - 1.09), 0.0, 0.0)


# Der Wächter spannt die Klauen seitlich auf und zieht sie von außen
# nach innen. Hüfte und Brust tauchen vor den Armen in den Stütz.
func _fluegelschlag(t: float) -> void:
	var laden := smoothstep(0.0, 0.356, t)
	var heben := smoothstep(0.264, 0.791, t)
	var tiefgang := laden * (1.0 - heben)
	var falten := smoothstep(0.794, 1.125, t)
	_huefte(Vector3(0.009 - 0.141 * tiefgang, 1.448 - 0.158 * tiefgang + 0.077 * heben, -0.122 - 0.099 * tiefgang + 0.07 * heben))
	_kippen(0, -0.071 * heben, 0.115 + 0.224 * tiefgang, 0.035 * tiefgang)
	_kippen(11, 0.158 + 0.201 * tiefgang - 0.513 * heben, 0.202 * tiefgang, -0.093 * tiefgang)
	_kippen(12, -0.097 * heben, 0.082 * tiefgang, 0.0)
	_kippen(38, -0.14 - 0.124 * tiefgang + 0.304 * heben, -0.406 * tiefgang, 0.044 * tiefgang)
	_kippen(39, 0.018 - 0.112 * heben, -0.115 * tiefgang, 0.0)
	for k: int in ARME:
		var s := 1.0 if k == 15 else -1.0
		var b := smoothstep(0.255 + 0.033 * s, 0.829 + 0.018 * s, t)
		var breit := 0.31 + 0.522 * laden + 0.237 * sin(PI * b) - 0.43 * b
		_kippen(k - 1, -0.154 * b, s * 0.074 * tiefgang, s * (0.33 * b + 0.146 * sin(PI * b)))
		_arm(k, 0.135 - 0.64 * laden + 2.95 * b, breit, 0.997 - 0.552 * b, 0.31 + 0.31 * sin(PI * b) - 0.19 * b, -s * 0.107 * b)
	for k: int in GlutwaechterAnimation.OBERKOERPER:
		var w := falten
		if k in [14, 15, 16, 17]:
			w = smoothstep(0.89, 1.119, t)
		elif k in [41, 42, 43, 44]:
			w = smoothstep(0.873, 1.113, t)
		sk.set_bone_pose(k, sk.get_bone_pose(k).interpolate_with(tief[k], w))
	_huefte(sk.get_bone_pose_position(0) * mass + Vector3(0.0, 0.216, 0.092) * falten)


# Die Schulter eröffnet die Drehung. Die Klaue läuft schräg durch,
# der freie Arm fängt das Gegenmoment ab.
func _sichel(t: float) -> void:
	var laden := smoothstep(0.018, 0.319, t)
	var huefte := smoothstep(0.266, 0.55, t)
	var schulter := smoothstep(0.315, 0.571, t)
	var arm := smoothstep(0.372, 0.652, t)
	var nach := smoothstep(0.562, 0.937, t)
	var zug := laden * (1.0 - nach)
	var schwung := schulter * (1.0 - nach)
	_huefte(Vector3(0.033 - 0.145 * zug + 0.211 * huefte * (1.0 - nach),
			1.463 - 0.078 * zug - 0.055 * schwung, -0.04 - 0.108 * zug + 0.235 * schwung))
	_kippen(0, 0.105 * schwung, -0.213 * zug + 0.641 * huefte * (1.0 - nach), -0.062 * schwung)
	_kippen(11, 0.096 - 0.181 * zug + 0.314 * schwung, -0.107 - 0.392 * zug + 0.849 * schwung, 0.105 * zug - 0.199 * schwung)
	_kippen(38, -0.09 + 0.119 * zug - 0.368 * schwung, 0.117 + 0.495 * zug - 1.234 * schwung, 0.0)
	_kippen(39, 0.0, 0.043 + 0.12 * zug - 0.185 * schwung, 0.0)
	_kippen(41, 0.0, -0.25 * smoothstep(0.0, 0.226, t) * (1.0 - schulter) + 0.278 * schwung, -0.293 * zug + 0.295 * schwung)
	_arm(15, 0.07 + 0.585 * zug - 1.092 * schwung, 0.57 + 0.207 * schwung, 1.02 - 0.482 * schwung, 0.23, -0.196)
	_arm(42, 0.078 + 1.467 * zug - 0.71 * arm * (1.0 - nach), 0.465 + 0.593 * zug - 1.132 * schwung,
			1.074 - 0.76 * sin(arm * PI) + 0.097 * zug, 0.227 - 0.218 * zug, -0.095 - 1.438 * zug + 2.33 * arm * (1.0 - nach))


func _lauschen(t: float) -> void:
	var a := TAU * t / 4.0
	var hand := sin(a - 0.47)
	var last := sin(a + 0.25)
	var atem := sin(2.0 * a - 0.18)
	_huefte(basis[0].origin + Vector3(0.041 * last, -0.082 + 0.013 * atem, 0.065 + 0.023 * last))
	_kippen(0, 0.035, -0.105 + 0.054 * last, 0.019 * last)
	_kippen(11, 0.141 - 0.027 * atem, -0.097 - 0.103 * last, -0.042 * last)
	_kippen(12, -0.023 * atem, 0.0, 0.0)
	_kippen(38, -0.121 + 0.04 * hand, 0.105 + 0.056 * last, 0.018 * last)
	_kippen(39, 0.065 * sin(a + 1.3), 0.081 + 0.161 * sin(a) * (0.66 - 0.34 * cos(a)), 0.043 * hand)
	_kippen(14, -0.112, -0.081, 0.084 + 0.037 * atem)
	_kippen(41, 0.0, 0.056, -0.064 - 0.039 * hand)
	_arm(15, 0.276 + 0.061 * atem, 0.43, 1.573 + 0.172 * hand, -0.173 + 0.188 * sin(a - 0.87), -0.263)
	_arm(42, -0.339 + 0.146 * last, 0.623, 1.474 - 0.151 * atem, -0.154 - 0.202 * hand, 0.117)
	for k: int in [18, 22, 26, 30, 45, 49, 53, 57]:
		var druck := 0.59 + 0.165 * sin(2.0 * a - k * 0.129) + 0.108 * hand
		for j: int in 2:
			var q := sk.get_bone_pose_rotation(k + j)
			sk.set_bone_pose_rotation(k + j, q.slerp(sk.get_bone_rest(k + j).basis.get_rotation_quaternion(), druck))


func _pirsch(t: float) -> void:
	var a := TAU * t / 0.638
	var last := cos(a - 0.87)
	var zug := cos(a - 0.229)
	_kippen(0, 0.112, 0.19 - 0.245 * zug, 0.036 * last)
	_kippen(11, 0.16 + 0.038 * cos(2.0 * a), -0.151 + 0.471 * zug, -0.068 * last)
	_kippen(38, -0.168, -0.056 - 0.196 * zug, 0.047 * last)
	_kippen(39, 0.013 * sin(2.0 * a - 0.68), 0.0, 0.0)
	for k: int in ARME:
		var s := 1.0 if k == 15 else -1.0
		_arm(k, 0.021 - 0.633 * s * cos(a - 0.42), 0.31 + 0.054 * s * last,
				1.016 - 0.251 * s * sin(a - 0.79), 0.034 + 0.105 * s * cos(a - 0.92), -0.22 * s)


func _abwehr(t: float) -> void:
	var ab := smoothstep(0.44, 0.788, t)
	var schutz := smoothstep(0.0, 0.213, t) * (1.0 - ab)
	var wenden := smoothstep(0.217, 0.439, t) * (1.0 - ab)
	var kratzen := smoothstep(0.309, 0.497, t) * (1.0 - ab)
	var rueck := sin(ab * PI)
	_huefte(Vector3(-0.082 * schutz + 0.163 * wenden,
			0.96 - 0.115 * schutz + 0.011 * rueck, -0.068 - 0.087 * schutz + 0.398 * wenden - 0.107 * rueck))
	_kippen(0, -0.092 * schutz + 0.232 * wenden, -0.165 * schutz + 0.68 * wenden, 0.0)
	_kippen(11, 0.152 + 0.085 * schutz + 0.087 * wenden - 0.169 * rueck, -0.157 - 0.317 * schutz + 0.782 * wenden, 0.107 * schutz - 0.213 * wenden)
	_kippen(38, -0.14 - 0.222 * wenden + 0.16 * rueck, 0.139 + 0.416 * schutz - 1.172 * wenden, -0.054 * schutz)
	_kippen(39, 0.084 * schutz, 0.096 - 0.193 * wenden, 0.0)
	_kippen(14, -0.092, -0.154 * schutz, 0.142 * schutz)
	_kippen(41, 0.0, 0.382 * wenden, -0.293 * schutz + 0.315 * wenden)
	_arm(15, 0.156 + 0.483 * schutz - 1.12 * wenden, 0.461, 1.459 + 0.456 * schutz - 1.022 * wenden, -0.144, -0.513)
	_arm(42, -0.163 + 1.317 * schutz - 0.545 * kratzen, 0.533 + 0.388 * schutz - 1.095 * kratzen,
			1.165 + 0.093 * schutz - 0.98 * sin(PI * kratzen), 0.039, -0.117 - 1.216 * schutz + 1.94 * kratzen)
