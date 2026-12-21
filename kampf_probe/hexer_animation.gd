class_name HexerAnimation
extends KoerperAnimation
## Der Hexer bremst in die Zaubergeste, fängt den Strahl mit dem Arm ab
## und weicht mit Blick zum Helden zurück. Die Kollision folgt weiter Gegner.

const ZAUBERGESTE: StringName = &"ual1/Spell_Simple_Enter"
## Sekunden für einen Doppelschritt.
const ZYKLUS: float = 0.638

var _hexer: Gegner
var _stand: Array[Transform3D] = []
var _anker: Array[Transform3D] = []
var _fuss: Array[Transform3D] = []
var _ruhe: Array[Transform3D] = []
var _startpose: Array[Transform3D] = []
var _vor_start: Array[Transform3D] = []
var _raum: Transform3D
var _winkel: float
var _zeit: float = 0.0
var _uhr: float = 0.0
var _takt: float
var _phase: float = 0.0
var _dauer: float
var _vorher: String
## Filtert vereinzelte Korrekturschritte im Stand.
var _laufimpuls: float = 0.0
var _zurueck: bool
var _wechselt: bool
var _ausholen: Animation
var _spuren: Dictionary[int, int] = {}
var _erste_seite: int
var _strahlhand: Transform3D


static func passt(exemplar: Figur.Exemplar) -> bool:
	if not skelett_passt(exemplar.skelett) or not exemplar.animation.has_animation(ZAUBERGESTE):
		return false
	var geste := exemplar.animation.get_animation(ZAUBERGESTE)
	for i: int in geste.get_track_count():
		if geste.track_get_type(i) == Animation.TYPE_ROTATION_3D:
			var pfad := geste.track_get_path(i)
			if pfad.get_subname_count() != 1 or exemplar.skelett.find_bone(pfad.get_subname(0)) < 0:
				return false
	return geste.find_track(^"%GeneralSkeleton:LeftHand", Animation.TYPE_ROTATION_3D) >= 0


func richte_ein(hexer: Gegner) -> void:
	_hexer = hexer
	animation.play(_figur.clips["stehen"], 0.0)
	animation.advance(0.0)
	# Vor dem ersten Schritt steht die Spielfigur oft noch ungedreht im Raum.
	_raum = knoten.global_transform.orthonormalized()
	var zum_helden := _hexer.probe.held.global_position - _raum.origin
	zum_helden.y = 0.0
	if not zum_helden.is_zero_approx():
		_raum.basis = (Basis.looking_at(zum_helden, Vector3.UP) * knoten.basis).orthonormalized()
	_winkel = _raum.basis.get_euler().y
	for k: int in BEINE:
		_stand.append(_pose(k))
		_fuss.append(_raum * _pose(k))
	for k: int in skelett.get_bone_count():
		_ruhe.append(skelett.get_bone_pose(k))
	_ausholen = animation.get_animation(ZAUBERGESTE)
	for i: int in _ausholen.get_track_count():
		if _ausholen.track_get_type(i) == Animation.TYPE_ROTATION_3D:
			var k := skelett.find_bone(_ausholen.track_get_path(i).get_subname(0))
			_spuren[k] = i
	_merken()
	animation.mixer_applied.connect(_nach_dem_clip)


func spiele(rolle: String) -> void:
	if rolle == _gespielte_rolle:
		return
	# Nach einem Strahl auf maximale Entfernung wechseln für ein paar Takte
	# Gehen und Stehen. Die Hand soll sich erst vom verblassten Strahl lösen.
	# Ein Rückzug aus dem Nahbereich hat dagegen sofort Vorrang.
	var flucht := _hexer._hexer_laufmodus == Gegner.HexerLaufmodus.FLUCHT
	if rolle == "laufen":
		if _gespielte_rolle == "entladen" and not flucht and _zeit < KampfProbe.STRAHL_DAUER:
			return
		if _gespielte_rolle == "stehen" and _laufimpuls < 0.083:
			return
	if rolle == "stehen" and _gespielte_rolle == "entladen" and _zeit < 0.48:
		return
	_wechselt = true
	_vorher = _gespielte_rolle
	_gespielte_rolle = rolle
	_zeit = 0.0
	_startpose.assign(_letzte)
	_vor_start.assign(_vorletzte if not _vorletzte.is_empty() else _letzte)
	_anker.assign(_fuss)
	_erste_seite = 1 if _fuss[1].origin.y > _fuss[0].origin.y + 0.04 else 0
	_dauer = _figur.ueberblenden_je_rolle.get(rolle, _figur.ueberblenden)
	if rolle == "laufen":
		_zurueck = flucht
		_phase = 0.5 if _zurueck else 0.0
		if _zurueck:
			_dauer = 0.24
	elif rolle == "entladen":
		_strahlhand = _raum * _pose(17)
	elif rolle == "stehen" and _vorher == "entladen":
		_dauer = 0.39
	var clip: String = _figur.clips[rolle]
	var tempo: float = _figur.tempo.get(clip, 1.0)
	if rolle == "laufen":
		tempo = animation.get_animation(clip).length / ZYKLUS
	animation.play(clip, 0.0, tempo)
	_wechselt = false


# Die Ausrichtung ist rein visuell. Beim Zurücksetzen bleibt der Gegner im Blick.
func _ausrichten() -> void:
	var ort := _hexer.global_position
	var ziel := _hexer.probe.held.global_position - ort
	if ziel.length_squared() > 0.001:
		_winkel = rotate_toward(_winkel, atan2(ziel.x, ziel.z), _takt * 7.5)
	var impuls: Vector3 = ort - _raum.origin
	var neu := ort - impuls.limit_length(0.24) * exp(-_takt / 0.043)
	if _gespielte_rolle == "tod":
		knoten.scale = Vector3.ONE
		return
	_raum = Transform3D(Basis(Vector3.UP, _winkel), neu)
	knoten.global_transform = _raum
	_laufimpuls = move_toward(_laufimpuls, 0.3 if _hexer._laeuft else 0.0, _takt * (3.0 if _hexer._laeuft else 5.0))


func _bereit(w: float) -> void:
	var atem := sin(_uhr * 3.47)
	var last := sin(_uhr * 3.08 + 1.2)
	_becken(Vector3(0.028 * last, -0.062 + 0.012 * atem, 0.035 + 0.015 * last) * w)
	_kippe(11, (0.154 + 0.019 * atem) * w, (-0.139 + 0.043 * last) * w, 0.025 * last * w)
	_kippe(38, -0.124 * w, 0.096 * w, -0.021 * last * w)
	_kippe(39, 0.027 * last * w, 0.016 * w, 0.022 * atem * w)
	_kippe(15, (-0.185 + 0.064 * last) * w, 0.09 * w, 0.16 * w)
	_kippe(16, (-0.84 - 0.106 * atem) * w, -0.28 * w, -0.15 * w)
	_kippe(17, (0.26 + 0.114 * last) * w, 0.12 * w, 0.0)
	_kippe(42, (0.12 - 0.11 * last) * w, 0.04 * w, -0.152 * w)
	_kippe(43, (-0.82 + 0.106 * atem) * w, 0.19 * w, 0.04 * w)
	_kippe(44, (0.22 + 0.102 * atem) * w, -0.07 * w, 0.0)


func _laufen() -> void:
	var takt := _phase * TAU
	var links := cos(takt - 0.78)
	var senken := cos(2.0 * (takt - 0.89))
	var huefte := _pose(0).origin
	_becken(Vector3(0.034 * links, 0.956 - 0.046 * senken, -0.086) - huefte)
	if _zurueck:
		for k: int in [0, 12, 13, 14, 15, 16, 17, 38, 39, 41, 42, 43, 44]:
			skelett.set_bone_pose_rotation(k, _ruhe[k].basis.get_rotation_quaternion())
		_kippe(0, 0.0, -0.17 * sin(takt), 0.03 * links)
		_kippe(11, 0.129 + 0.035 * senken, -0.15 + 0.265 * sin(takt), -0.055 * links)
		_kippe(38, -0.068, 0.08 - 0.106 * sin(takt), 0.024 * links)
		_kippe(15, -0.31 + 0.34 * cos(takt), 0.12, 0.29 + 0.09 * links)
		_kippe(16, -1.02 - 0.25 * sin(takt), -0.23, -0.28)
		_kippe(17, 0.30 - 0.16 * cos(takt), 0.07, 0.0)
		_kippe(42, 0.015 - 0.452 * cos(takt), 0.06, -0.325)
		_kippe(43, -0.96 + 0.24 * sin(takt), 0.28, 0.12)
		_kippe(44, 0.23 + 0.20 * cos(takt), 0.0, 0.0)
	else:
		_kippe(38, -0.082, 0.0, 0.0)
		_kippe(16, -0.29, 0.0, 0.0)
		_kippe(43, -0.26, 0.0, 0.0)
		# Kurz vor der Wirkweite den Armschwung auslaufen lassen.
		var abstand := _hexer.global_position.distance_to(_hexer.probe.held.global_position)
		var breit := 1.0 - smoothstep(0.035, 1.29, abstand - _hexer.werte.hexer_zauber_reichweite)
		if breit > 0.0:
			for k: int in [0, 12, 13, 14, 15, 16, 17, 38, 39, 41, 42, 43, 44]:
				var kurve: Quaternion = _ruhe[k].basis.get_rotation_quaternion()
				if k in _spuren:
					kurve = _ausholen.rotation_track_interpolate(_spuren[k], 0.149)
				skelett.set_bone_pose_rotation(k, skelett.get_bone_pose_rotation(k).slerp(kurve, 0.92 * breit))
			_kippe(11, 0.127 * breit, 0.10 * breit, 0.0)
			_kippe(38, -0.095 * breit, -0.08 * breit, 0.0)
			_kippe(15, 0.08 * breit, 0.0, 0.21 * breit)
			_kippe(16, -0.674 * breit, -0.13 * breit, -0.12 * breit)
			_kippe(42, 0.106 * breit, 0.0, -0.32 * breit)
			_kippe(43, -0.65 * breit, 0.17 * breit, 0.0)
	_phase = fposmod(_phase + _takt / ZYKLUS, 1.0)


func _wirken() -> void:
	# Zuerst dreht die Schulter ein, dann öffnet die Hand. Am Ende des
	# Wirkfensters stimmt die Pose des Strahls mit dem Original überein.
	var phase := _zeit / _hexer.werte.hexer_wirkzeit
	var start := 1.0 - smoothstep(0.335, 0.49, _zeit)
	if start > 0.0:
		var t := minf(_ausholen.length, 0.126 + _zeit * 0.821)
		for k: int in _spuren:
			var drehung := _ausholen.rotation_track_interpolate(_spuren[k], t)
			skelett.set_bone_pose_rotation(k, skelett.get_bone_pose_rotation(k).slerp(drehung, start))
	var holen := 1.0 - smoothstep(0.17, 0.49, _zeit)
	var spannen := smoothstep(0.50, 0.902, phase) * (1.0 - smoothstep(0.905, 1.0, phase))
	var ruhe := 1.0 - smoothstep(0.87, 1.0, phase)
	var atem := sin(phase * TAU * 1.31)
	_becken(Vector3(-0.052 * holen + 0.022 * atem, -0.033 - 0.046 * holen - 0.047 * spannen, 0.03 - 0.083 * spannen) * ruhe)
	_kippe(11, (0.074 + 0.042 * holen + 0.029 * atem) * ruhe - 0.104 * spannen, 0.105 * spannen, -0.037 * ruhe)
	_kippe(38, -0.064 * ruhe + 0.078 * spannen, -0.074 * spannen, 0.041 * ruhe)
	_kippe(15, -0.128 * holen + 0.026 * atem * ruhe, 0.12 * holen, 0.12 * holen)
	_kippe(16, -0.48 * holen - 0.132 * spannen, -0.14 * holen, -0.056 * holen)
	_kippe(17, 0.20 * holen + 0.088 * spannen, 0.028 * atem * ruhe, 0.0)
	_freie_hand(0.93 + 0.07 * atem + 0.165 * spannen)


func _freie_hand(w: float) -> void:
	_kippe(42, 0.101 * w, 0.08 * w, -0.428 * w)
	_kippe(43, -0.88 * w, 0.19 * w, -0.04 * w)
	_kippe(44, 0.234 * w, 0.09 * w, -0.12 * w)


func _ausstoss() -> void:
	var stoss := smoothstep(0.0, 0.116, _zeit) * (1.0 - smoothstep(0.116, 0.38, _zeit))
	var ab := smoothstep(0.155, 0.60, _zeit)
	_becken(Vector3(-0.035 * stoss, -0.04 * stoss - 0.04 * ab, -0.024 * stoss + 0.035 * ab))
	_kippe(11, -0.024 * stoss + 0.132 * ab, 0.138 * ab, 0.03 * ab)
	_kippe(38, 0.062 * stoss - 0.119 * ab, -0.122 * ab, 0.0)
	_kippe(15, 0.81 * ab, 0.15 * ab, 0.17 * ab)
	_kippe(16, -0.53 * ab - 0.14 * stoss, 0.15 * ab, 0.0)
	_kippe(17, 0.34 * ab - 0.132 * stoss, 0.0, 0.115 * ab)
	_freie_hand(1.02 - 0.23 * ab)


# Der Strahl steht fest im Raum. Der Ellenbogen beugt sich,
# während der Körper nachrückt. Erst danach löst sich die Klaue.
func _hand_am_strahl() -> void:
	var ziel := _raum.affine_inverse() * _strahlhand
	var loesen := smoothstep(KampfProbe.STRAHL_DAUER, 0.535, _zeit)
	var naeher := clampf((0.63 - ziel.origin.z) / 0.55, 0.0, 1.0)
	var schulter := _pose(15).origin
	var laenge := schulter.distance_to(_pose(16).origin) + _pose(16).origin.distance_to(_pose(17).origin)
	var fehlt := maxf(0.0, ziel.origin.distance_to(schulter) - laenge + 0.002)
	_becken(schulter.direction_to(ziel.origin) * minf(0.146, fehlt) * (1.0 - loesen))
	var rueck := _pose(17)
	rueck.origin = Vector3(0.395, 1.079, 0.257)
	ziel = ziel.interpolate_with(rueck, loesen)
	ziel.origin.x += sin(PI * loesen) * 0.087
	ziel.origin.z += sin(PI * loesen) * (0.028 + 0.078 * naeher)
	_glied_ausrichten(17, ziel, Vector3(0.79, -1.0, -0.30))


func _nahkampf() -> void:
	if _gespielte_rolle == "treffer":
		var wach := smoothstep(0.11, 0.52, _zeit)
		_bereit(0.51 + wach * 0.46)
		_kippe(11, -0.165 * (1.0 - wach), 0.135 * wach, 0.046)
		_kippe(42, 0.53 * wach, 0.0, -0.17 * wach)
		_becken(Vector3(0.021 * wach, -0.068 * wach, -0.013))
	else:
		var rest := smoothstep(0.49, 0.95, _zeit)
		if rest > 0.0:
			for k: int in GLIEDER:
				skelett.set_bone_pose(k, skelett.get_bone_pose(k).interpolate_with(_ruhe[k], rest))
			_bereit(rest)
		_kippe(38, -0.255 * smoothstep(0.40, 0.58, _zeit) * (1.0 - rest), 0.0, 0.0)


# Kurz der bisherigen Bewegung folgen. Die Hände kommen als Letztes an.
func _uebergang() -> void:
	if _zeit > _dauer * 2.45:
		return
	var tau := 0.031 if _gespielte_rolle != "treffer" else 0.019
	var vorlauf := tau * (1.0 - exp(-_zeit / tau)) / _takt
	for j: int in GLIEDER.size():
		var k: int = GLIEDER[j]
		var dauer := _dauer
		if k in [14, 15, 16, 17, 41, 42, 43, 44]:
			dauer *= 1.07 + (k - (14 if k < 38 else 41)) * 0.062
			if _gespielte_rolle == "treffer":
				dauer *= 1.73 if k < 38 else 1.21
		elif k in [38, 39]:
			dauer *= 1.08
		elif k in [1, 2, 3, 4, 6, 7, 8, 9]:
			dauer *= 0.81
		var alt: Transform3D = _vor_start[j]
		var letztes: Transform3D = _startpose[j]
		var sprung := alt.basis.get_rotation_quaternion().angle_to(letztes.basis.get_rotation_quaternion())
		var faktor := minf(vorlauf, 0.148 / maxf(0.001, sprung))
		var fort := alt.interpolate_with(letztes, 1.0 + faktor)
		fort.origin = letztes.origin + (letztes.origin - alt.origin).limit_length(0.016) * vorlauf
		skelett.set_bone_pose(k, fort.interpolate_with(skelett.get_bone_pose(k), smoothstep(0.0, dauer, _zeit)))


# Der Fuß läuft während der Stützphase genau gegen die Bewegung der Figur.
# Nach dem Abstoß holt er in einem Bogen den ganzen Doppelschritt auf.
func _schritt(i: int) -> Transform3D:
	var p := fposmod(_phase - _takt / ZYKLUS + i * 0.5, 1.0)
	var s := -1.0 if _zurueck else 1.0
	var achse := 1.0 if i == 0 else -1.0
	var q := clampf((p - 0.316) / 0.684, 0.0, 1.0)
	var bogen := sin(PI * q)
	var z := (0.158 - p) * ZYKLUS * _hexer.werte.hexer_tempo
	if p > 0.316:
		z += smoothstep(0.0, 1.0, q) * ZYKLUS * _hexer.werte.hexer_tempo
	var ziel := _stand[i]
	ziel.origin.x = achse * (0.165 + 0.051 * bogen)
	ziel.origin.z = -0.087 + s * z
	ziel.origin.y += bogen * (0.24 if _zurueck else 0.30) * (1.0 + s * 0.32 * sin(q * TAU))
	var rolle := (0.27 + s * 0.55 * sin(q * TAU)) * bogen
	ziel.basis = Basis.from_euler(Vector3(rolle, 0.74 if i == 1 else -0.05, 0.0)) * ziel.basis
	return ziel


func _fuesse() -> void:
	if _gespielte_rolle == "tod":
		return
	for i: int in 2:
		var k := BEINE[i]
		var ziel := _stand[i]
		var alt: Transform3D = _raum.affine_inverse() * _anker[i]
		var dauer := 0.205
		var warten := 0.0
		if _gespielte_rolle == "laufen":
			ziel = _schritt(i)
			dauer = 0.145 if i == (1 if _zurueck else 0) else 0.19
		elif _gespielte_rolle == "hieb":
			ziel = _pose(k)
			var rueckkehr := smoothstep(0.49, 0.81, _zeit)
			if rueckkehr > 0.0:
				var ende := _stand[i]
				ende.origin.x += (0.14 if i == 0 else -0.066) * (1.0 - rueckkehr)
				ende.origin.z += (-0.052 if i == 0 else 0.128) * (1.0 - rueckkehr)
				ende.origin.y += (0.04 if i == 0 else 0.015) * sin(rueckkehr * PI)
				ziel = ziel.interpolate_with(ende, smoothstep(0.49, 0.715, _zeit))
			dauer = 0.193
		elif _gespielte_rolle == "entladen":
			dauer = 0.22
			warten = 0.115 if i == 1 else 0.018
		elif _vorher == "laufen":
			dauer = 0.198
			warten = 0.0 if i == _erste_seite else 0.093
		var t := smoothstep(warten, warten + dauer, _zeit)
		if t < 1.0:
			var strecke: float = alt.origin.distance_to(ziel.origin)
			ziel = alt.interpolate_with(ziel, t)
			ziel.origin.y += sin(PI * t) * clampf((strecke - 0.062) * 0.225, 0.0, 0.113) * (1.0 - smoothstep(0.125, 0.28, alt.origin.y))
		if _gespielte_rolle != "hieb" or _zeit < 0.20 or _zeit > 0.49:
			var pol := Vector3(0.43 if i == 0 else -0.76, 0.0, 1.0)
			if _gespielte_rolle == "laufen":
				pol = pol.lerp(Vector3(0.0, 0.0, 1.0), 0.68 * smoothstep(0.0, 0.20, _zeit))
			if _gespielte_rolle == "hieb":
				var aus := _pose(k - 2).origin
				var v := (_pose(k - 1).origin - aus).slide((_pose(k).origin - aus).normalized())
				pol = pol.lerp(v.normalized(), smoothstep(0.0, 0.19, _zeit) * (1.0 - smoothstep(0.49, 0.81, _zeit)))
			_glied_ausrichten(k, ziel, pol)
		_fuss[i] = _raum * _pose(k)


func _nach_dem_clip() -> void:
	if _gespielte_rolle.is_empty() or _wechselt:
		return
	_takt = knoten.get_physics_process_delta_time()
	if _takt <= 0.0:
		return
	_uhr += _takt
	_ausrichten()
	# Die Bibliothek führt keine Spur für Spine.
	skelett.set_bone_pose(11, _ruhe[11])
	match _gespielte_rolle:
		"stehen": _bereit(1.0)
		"laufen": _laufen()
		"zaubern": _wirken()
		"entladen": _ausstoss()
		"treffer", "hieb": _nahkampf()
	_uebergang()
	if _gespielte_rolle == "entladen":
		_hand_am_strahl()
	_fuesse()
	_merken()
	if _gespielte_rolle == "zaubern" and _hexer._zauber_effekt.visible:
		_hexer._zauber_effekt.global_position = _hexer._zauber_ort()
	_zeit += _takt
