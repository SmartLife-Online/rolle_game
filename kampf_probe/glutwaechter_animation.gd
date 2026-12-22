class_name GlutwaechterAnimation
extends KoerperAnimation
## Der Glutwächter trägt sein Gewicht von Fuß zu Fuß und stützt sich nach dem
## Bodenschlag auf beiden Klauen ab. Die Bewegung in der Welt bleibt bei Gegner.

## Dauer eines Doppelschritts und Zeitpunkt des Abstoßes im Zyklus.
const PERIODE: float = 1.12
const ABSTOSS: float = 0.546
const OBERKOERPER: Array[int] = [0, 11, 12, 13, 14, 15, 16, 17, 38, 39, 41, 42, 43, 44]

var _waechter: Gegner
var _asche: ShaderMaterial
var _flammen: Array[MultiMeshInstance3D] = []
var _raum: Transform3D
var _uhr: float
var _zeit: float
var _takt: float
var _dauer: float
var _phase: float
var _periode: float = PERIODE
var _alt: String
var _start: Array[Transform3D]
var _vor: Array[Transform3D]

# _stand und _ziel im Raum der Figur, Standpunkte und Schwung im Raum der Welt.
var _stand: Array[Transform3D]
var _fuss: Array[Transform3D]
var _ziel: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
var _fuss_davor: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _schwung: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _anker: Array[Transform3D]
var _schritt: int
var _pol: Array[Vector3] = [Vector3(0.61, 0.0, 1.0), Vector3(-0.61, 0.0, 1.0)]
var _nahtritt: bool
var _antritt: Vector3
var _bedraengt: bool
var _nachsetzen: float = 10.0
var _aufgesetzt: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
var _wende: float = 1.0
var _drehfuss: int
var _drehstand: Array[Transform3D]
var _wendepunkt: Transform3D
var _rechts_vorn: bool

var _basis: Array[Transform3D]
var _neutral: Array[Transform3D]
var _tief: Array[Transform3D]
var _hiebziel: Vector3
var _fluegel: Array[Basis]
var _fluegellast: float
var _stosszeit: float = 1.0
var _stosskraft: float
var _stossseite: float
var _spannen: float
var _schwer: float
var _nachschlag: float = 100.0
var _aktiv: bool = false
var _griff: Dictionary[int, Transform3D] = {}
var _stuetzlast: Dictionary[int, float] = {}
var _trefferpose: Array[Transform3D]
var _grundpose: Array[Transform3D] = []
var _grundpose_davor: Array[Transform3D] = []


static func passt(exemplar: Figur.Exemplar, clips: Dictionary[String, String]) -> bool:
	var sk := exemplar.skelett
	if not skelett_passt(sk) or sk.find_bone("WingL") != 65 or sk.find_bone("WingR") != 66:
		return false
	var panzer := sk.get_node_or_null("Glutpanzer") as MeshInstance3D
	if panzer == null or panzer.mesh == null or panzer.mesh.get_surface_count() != 1 \
			or not panzer.get_active_material(0) is StandardMaterial3D:
		return false
	var schwingen := exemplar.knoten.find_child("Schwingen", true, false) as AnimationPlayer
	return schwingen != null and schwingen.has_animation("Glut") and schwingen.autoplay == "Glut" \
			and exemplar.animation.has_animation("glut/Stuetzpose") \
			and exemplar.animation.has_animation("glut/Grundstellung") \
			and exemplar.animation.get_animation(clips["ankuendigen"]).length >= 1.099 \
			and exemplar.animation.get_animation(clips["hieb"]).length >= 0.9


func richte_ein(waechter: Gegner) -> void:
	_waechter = waechter
	_raum = knoten.global_transform.orthonormalized()
	# Dieselben Bezugspunkte für das Abfangen, Hochdrücken und den Fall.
	animation.play("glut/Stuetzpose", 0.0)
	animation.seek(0.0, true)
	_tief = _lesen()
	animation.play("glut/Grundstellung", 0.0)
	animation.seek(0.0, true)
	_neutral = _lesen()
	for k: int in skelett.get_bone_count():
		_basis.append(_pose(k))
	for k: int in BEINE:
		var fuss := _pose(k)
		var links := k == 3
		fuss.origin.y = 0.230 if links else 0.227
		fuss.origin.x = 0.388 if links else -0.382
		fuss.origin.z = 0.254 if links else -0.365
		fuss.basis = Basis(Vector3.UP, 0.126 if links else 0.501) * fuss.basis
		_stand.append(fuss)
	# Vor dem ersten Physiktakt stehen die Sohlen schon am Ansatz des ersten Schritts.
	for i: int in 2:
		_glied_ausrichten(BEINE[i], _abrollen(_stand[i], i, 0.0, true), _pol[i])
	for k: int in [65, 66]:
		_fluegel.append(_pose(k).basis.orthonormalized())
	var schwingen := knoten.find_child("Schwingen", true, false) as AnimationPlayer
	schwingen.mixer_applied.connect(_schwingen)
	_merken()
	animation.mixer_applied.connect(_nach_dem_clip)
	animation.animation_finished.connect(_ausklingen)


func _ausklingen(clip: StringName) -> void:
	# Die Figur kann sich länger erholen als der kurze Trefferclip läuft.
	if _gespielte_rolle == "treffer" and clip == StringName(_figur.clips["treffer"]):
		animation.play(_figur.clips["stehen"], 0.0)


func _lesen() -> Array[Transform3D]:
	var liste: Array[Transform3D] = []
	for k: int in skelett.get_bone_count():
		liste.append(skelett.get_bone_pose(k))
	return liste


func _setzen(pose: Array[Transform3D], gewicht: float = 1.0) -> void:
	if gewicht <= 0.0:
		return
	for k: int in OBERKOERPER:
		if gewicht >= 1.0:
			skelett.set_bone_pose(k, pose[k])
		else:
			skelett.set_bone_pose(k, skelett.get_bone_pose(k).interpolate_with(pose[k], gewicht))


func spiele(rolle: String) -> void:
	if rolle == _gespielte_rolle:
		return
	if _gespielte_rolle.is_empty():
		# Die Drehung beim Erscheinen steht erst nach _ready fest. Den Startort
		# vor dem ersten move_and_slide für das belastete Bein behalten.
		_raum.basis = knoten.global_transform.basis.orthonormalized()
		for i: int in 2:
			_fuss.append(_raum * _stand[i])
			_fuss_davor[i] = _fuss[i].origin
	_aktiv = false
	_alt = _gespielte_rolle
	_gespielte_rolle = rolle
	_zeit = 0.0
	_start.assign(_letzte)
	_vor.assign(_vorletzte if not _vorletzte.is_empty() else _letzte)
	# In den Fall geht die letzte sichtbare Pose einschließlich beider Beine ein.
	# Sonst werden Gewichtsverlagerung und Beinführung separat fortgesetzt.
	if rolle != "tod" and not _grundpose.is_empty():
		for i: int in _grundpose.size():
			var j := GLIEDER.find(0 if i == 0 else 11)
			_start[j] = _grundpose[i]
			if not _grundpose_davor.is_empty():
				_vor[j] = _grundpose_davor[i]
	_anker.assign(_fuss)
	for i: int in 2:
		_schwung[i] = (_fuss[i].origin - _fuss_davor[i]).limit_length(0.118) / _takt if _takt > 0.0 else Vector3.ZERO
	_schritt = 1 if _fuss[1].origin.y > _fuss[0].origin.y + 0.03 else 0
	_dauer = _figur.ueberblenden_je_rolle[rolle]
	var clip: String = _figur.clips[rolle]
	var tempo: float = _figur.tempo.get(clip, 1.0)
	if rolle == "laufen":
		_wende = 1.0
		_rechts_vorn = false
		# Auf kurzer Distanz bleibt der schnellere, kürzere Schritt zum Hieb.
		var abstand := _waechter.position.distance_to(_waechter.probe.held.position)
		_periode = lerpf(1.02, PERIODE, smoothstep(4.2, 6.8, abstand))
		tempo = animation.get_animation(clip).length / _periode
		_nahtritt = _nachschlag < 0.95
		_antritt = _raum.origin
		_bedraengt = false
		_nachsetzen = 0.0 if _nahtritt else 10.0
		if _nahtritt:
			_dauer = 0.374
	elif rolle == "hieb":
		_nachschlag = 0.0
		_hiebziel = _waechter.probe.held.global_position
	if rolle != "laufen" and rolle != "stehen":
		_wende = 1.0
	if rolle == "tod":
		_dauer = 0.178
		_zerfall_beginnen()
		# Beim Abbruch des Hochdrückens trägt die rechte Klaue länger als die linke.
		if _alt == "erholen":
			for k: int in [17, 44]:
				_griff[k] = _pose(k)
				var hub := _griff[k].origin.y - _stuetzpunkt(k).origin.y
				_stuetzlast[k] = 1.0 - smoothstep(0.0, 0.19, hub)
		for i: int in 2:
			_fluegel[i] = _pose(65 + i).basis.orthonormalized()
	animation.play(clip, 0.0, tempo)
	_aktiv = true


func _kampfhaltung() -> void:
	var atem := sin(_uhr * 2.126)
	var last := sin(_uhr * 1.384 + 1.7)
	var b := _pose(0).origin
	_becken(Vector3(0.035 + 0.095 * last, 1.462 + 0.018 * atem, -0.032 + 0.052 * last) - b)
	_kippe(11, 0.102 + 0.049 * atem, -0.123 + 0.102 * last, -0.068 * last)
	_kippe(12, 0.034 * last, -0.071, 0.0)
	_kippe(38, -0.077, 0.115, -0.024 * last)
	_kippe(39, 0.022 * last, 0.065, 0.016 * atem)
	_kippe(15, -0.324 + 0.109 * last, 0.08, 0.194)
	_kippe(16, -0.866 - 0.169 * atem, -0.29, -0.19)
	_kippe(17, 0.217 + 0.075 * last, 0.14, 0.0)
	_kippe(42, -0.213 - 0.124 * last, -0.035, -0.235)
	_kippe(43, -1.027 + 0.139 * atem, 0.235, 0.126)
	_kippe(44, 0.182 - 0.087 * last, -0.096, -0.058)


# Jeder Tritt fängt die Last rasch ab. Das Aufrichten dauert länger.
func _last(versatz: float) -> float:
	var p := fposmod(_phase + 0.16 - versatz, 0.5)
	return smoothstep(0.026, 0.221, p) * (1.0 - smoothstep(0.236, 0.495, p))


func _marsch() -> void:
	_phase = fposmod(_zeit / _periode + (0.555 if _rechts_vorn else 0.055), 1.0)
	var takt := _phase * TAU
	var links := sin(takt + 0.22)
	var tragen := links * (1.30 - 0.30 * links * links)
	var tief := _last(0.0)
	var stoss := _last(0.052)
	var wach := 1.0 - smoothstep(2.1, 3.8, _waechter.position.distance_to(_waechter.probe.held.position))
	var b := _pose(0).origin
	_becken(Vector3(0.118 * tragen, 1.515 - 0.113 * tief - 0.009 * wach, -0.084 + 0.017 * tief) - b)
	var dreh := 0.185 * cos(takt + 0.038)
	var rolle := sin(takt + 0.64)
	var zug := cos(takt - 0.35)
	var neigen := 0.045 + 0.115 * stoss
	_kippe(0, 0.0, -dreh, 0.023 * links)
	_kippe(11, neigen, 0.164 * zug + dreh, -0.106 * rolle)
	_kippe(12, 0.023 * stoss, 0.024 * zug, -0.033 * rolle)
	# Die Augen bleiben auf dem Helden. Der Kopf kommt später aus dem Tritt hoch.
	_kippe(38, -neigen + 0.049 * _last(0.095), -0.169 * cos(takt - 0.51), 0.095 * rolle)
	_kippe(39, -0.031, -0.049 * zug, 0.024 * links)

	# Die Last zieht die Schulter hinunter, der Unterarm schwingt frei weiter.
	for i: int in 2:
		var s := 1.0 if i == 0 else -1.0
		var k := 15 if i == 0 else 42
		var pendel := s * cos(takt - 0.49)
		var vorn := maxf(-pendel, 0.0)
		var nach := s * cos(takt - 0.93)
		var aussen := 0.216 + 0.088 * pendel + 0.06 * _last(0.082)
		_kippe(k, -0.169 - 0.107 * wach + 0.142 * pendel, 0.063 * s, s * aussen + 0.073 * rolle)
		_kippe(k + 1, -0.30 - 0.32 * wach - 0.162 * vorn + 0.151 * nach,
				-s * (0.117 + 0.15 * vorn), -0.117 * s)
		_kippe(k + 2, 0.168 + 0.123 * s * cos(takt - 1.31), -0.074 * s, 0.063 * s * stoss)
	_spannen = 0.058 + 0.098 * _last(0.084)
	_fluegellast = 0.171 * sin(takt + 0.18)
	_schwer = 0.55 * stoss


# Die Schwingen öffnen sich vor dem Scheitelpunkt der Klauen. Erst
# auf dem letzten Stück greift die Abstützung für beide Hände.
func _bogen(t: float) -> void:
	var sinken := smoothstep(0.0, 0.36, t) * (1.0 - smoothstep(0.264, 0.791, t))
	var fall := smoothstep(0.786, 1.1, t)
	var oben := smoothstep(0.236, 0.769, t) * (1.0 - fall)
	_spannen = 0.429 * oben + 0.186 * sinken + 0.08 * fall
	_fluegellast = 0.138 * sinken - 0.064 * oben
	_schwer = smoothstep(0.86, 1.09, t)
	if t > 0.959:
		_abstuetzen(smoothstep(0.959, 1.089, t), maxf(0.0, 1.1 - t))


func _stuetzpunkt(k: int) -> Transform3D:
	var hand := _tief_hand(k)
	hand.origin = Vector3(0.896, 0.624, 0.678) if k == 17 else Vector3(-0.896, 0.620, 0.776)
	return hand


func _abstuetzen(w: float, rest: float, t: float = 0.0) -> void:
	for k: int in [17, 44]:
		var s := 1.0 if k == 17 else -1.0
		var ziel := _pose(k)
		# Beim Hochdrücken bleibt die rechte Klaue noch kurz belastet.
		var frei := maxf(0.0, t - (0.157 if k == 17 else 0.252))
		var druck := w * (1.0 - smoothstep(0.0, 0.289, frei))
		var stutz := _stuetzpunkt(k)
		stutz.origin.y += rest * (11.8 if k == 17 else 10.1)
		stutz.origin.z += rest * 5.2
		ziel = ziel.interpolate_with(stutz, druck)
		ziel.origin.y += 0.124 * smoothstep(0.0, 0.2, frei) * (1.0 - smoothstep(0.21, 0.39, frei))
		var ober := _pose(k - 2).origin
		var n := (_pose(k).origin - ober).normalized()
		var krumm := (_pose(k - 1).origin - ober).slide(n).normalized()
		var pol := krumm.slerp(Vector3(s, -0.11, -0.82).normalized(), smoothstep(0.0, 0.77, druck))
		_glied_ausrichten(k, ziel, pol)


## Ein seitlicher Treffer darf den Rumpf verdrehen. Die belastete
## Klaue hält dabei bis zum normalen Lösen ihren Kontakt.
func stuetzlast(k: int) -> float:
	var t := _zeit - _takt
	if _gespielte_rolle == "ankuendigen":
		return smoothstep(0.959, 1.089, t)
	if _gespielte_rolle != "erholen":
		return 0.0
	var loesen := 0.157 if k == 17 else 0.252
	return 1.0 - smoothstep(loesen, loesen + 0.176, t)


func _tief_hand(k: int) -> Transform3D:
	var tr := _tief[k]
	var v := skelett.get_bone_parent(k)
	while v >= 0:
		tr = _tief[v] * tr
		v = skelett.get_bone_parent(v)
	return tr


func _erheben(t: float) -> void:
	var auf := smoothstep(0.101, 1.113, t)
	var last := (1.0 - pow(1.0 - minf(t / 0.093, 1.0), 2.0)) * (1.0 - smoothstep(0.099, 0.432, t))
	var stuetze := smoothstep(0.073, 0.299, t) * (1.0 - smoothstep(0.304, 0.689, t))
	_setzen(_neutral)
	_kampfhaltung()
	for k: int in OBERKOERPER:
		var gewicht := auf
		if k in [14, 15, 16, 17, 41, 42, 43, 44]:
			gewicht = smoothstep(0.182, 1.26, t)
		if k in [38, 39]:
			gewicht = smoothstep(0.094, 0.922, t)
		skelett.set_bone_pose(k, _tief[k].interpolate_with(skelett.get_bone_pose(k), gewicht))
	_becken(Vector3(0.042 * sin(auf * PI) - 0.081 * stuetze, 0.216 * (1.0 - auf) - 0.083 * last, 0.092 * (1.0 - auf) + 0.041 * last))
	_kippe(11, 0.081 * last, -0.128 * stuetze, 0.093 * stuetze)
	_kippe(38, -0.176 * sin(PI * auf) + 0.046 * last, 0.097 * stuetze, -0.044 * stuetze)
	if t < 0.644:
		_abstuetzen(1.0, 0.0, t)
	_spannen = 0.08 * (1.0 - auf) + 0.285 * smoothstep(0.0, 0.111, t) * (1.0 - smoothstep(0.122, 0.47, t))
	_fluegellast = -0.114 * stuetze
	_schwer = 1.0 - smoothstep(0.05, 0.70, t)


func _krallenhieb() -> void:
	var laden := smoothstep(0.017, 0.308, _zeit)
	var wenden := smoothstep(0.323, 0.558, _zeit)
	var ab := smoothstep(0.554, 0.932, _zeit)
	_spannen = 0.058 + 0.207 * laden * (1.0 - ab)
	_fluegellast = 0.159 * laden - 0.335 * wenden + 0.176 * ab
	_schwer = 0.54 * smoothstep(0.375, 0.55, _zeit) * (1.0 - ab)
	# Die Schulter kann beim Spannen noch zu einem seitlichen Ziel im
	# angekündigten Bogen öffnen. Ab dem Abschwung bleibt die Bahn fest.
	if _zeit <= 0.347:
		var held := _waechter.probe.held.global_position
		var werte := _waechter.werte
		if KampfProbe.im_bogen(_waechter.global_position, _waechter._angriffs_richtung,
				werte.brecher_hieb_reichweite, werte.brecher_hieb_winkel, held, werte.held_radius):
			_hiebziel = held
	var ziel := _raum.affine_inverse() * _hiebziel
	var mitdrehen := smoothstep(0.23, 0.502, _zeit) * (1.0 - smoothstep(0.544, 0.869, _zeit))
	var seitlich := clampf(atan2(ziel.x, ziel.z), -0.75, 0.75) * mitdrehen
	_kippe(11, 0.0, 0.78 * seitlich, 0.0)
	_kippe(38, 0.0, -0.38 * seitlich, 0.0)
	_zum_ziel(ziel, _zeit - 31.0 / 60.0, true)


# Kurz in Richtung der letzten Bewegung weiterlaufen. Die Hände und der Kopf
# erreichen die neue Haltung etwas später als der Rumpf.
func _uebergang() -> void:
	if _dauer == 0.0 or _zeit > _dauer * 1.58:
		return
	var tau := 0.041 if _gespielte_rolle != "treffer" else 0.019
	var vorlauf := tau * (1.0 - exp(-_zeit / tau)) / _takt
	for j: int in GLIEDER.size():
		var k: int = GLIEDER[j]
		var dauer := _dauer
		if k in [14, 15, 16, 17, 41, 42, 43, 44]:
			dauer *= 1.067 + (k - (14 if k < 38 else 41)) * 0.054
			if _gespielte_rolle == "treffer":
				dauer *= 1.23
		elif k in [38, 39]:
			dauer *= 1.112
		elif k < 11 and k > 0:
			dauer *= 0.72
		var alt: Transform3D = _vor[j]
		var neu: Transform3D = _start[j]
		var sprung := alt.basis.get_rotation_quaternion().angle_to(neu.basis.get_rotation_quaternion())
		var faktor := minf(vorlauf, 0.16 / maxf(0.001, sprung))
		var fort := alt.interpolate_with(neu, 1.0 + faktor)
		fort.origin = neu.origin + (neu.origin - alt.origin).limit_length(0.014) * vorlauf
		skelett.set_bone_pose(k, fort.interpolate_with(skelett.get_bone_pose(k), smoothstep(0.0, dauer, _zeit)))


# Ferse und Ballen in der Ebene, in der der Fuß abrollt.
func _abrollen(fuss: Transform3D, i: int, winkel: float, aus_stand: bool = false) -> Transform3D:
	var rot := Basis(Vector3.RIGHT, winkel)
	var spitze := Vector3(0.0, -0.2294, 0.4826) if i == 0 else Vector3(0.0, -0.226, 0.4641)
	if aus_stand:
		spitze.z = 0.4858 if i == 0 else 0.428
	var ferse := Vector3(0.0, -0.2098, -0.236) if i == 0 else Vector3(0.0, -0.2113, -0.2303)
	var punkt := spitze if winkel >= 0.0 else ferse
	var stand := rot * punkt
	fuss.origin.z += punkt.z - stand.z
	fuss.origin.y = -stand.y + 0.0009
	if winkel < 0.0:
		var kante := Vector3(0.0, -0.2255, -0.0481) if i == 0 else Vector3(0.0, -0.2129, -0.2044)
		fuss.origin.y = maxf(fuss.origin.y, 0.0009 - minf((rot * kante).y, (rot * spitze).y))
		if i == 0:
			fuss.origin.y = maxf(fuss.origin.y, 0.2149 * cos(winkel) - 0.1937 * sin(winkel) + 0.0009)
		else:
			fuss.origin.y = maxf(fuss.origin.y, 0.2256 * cos(winkel) + 0.34 * sin(winkel) + 0.0009)
	if i == 1 and winkel > 0.17:
		fuss.origin.y = maxf(fuss.origin.y, 0.2217 * cos(winkel) + (0.444 if aus_stand else 0.4833) * sin(winkel) + 0.0009)
	fuss.basis = rot * fuss.basis
	return fuss


func _gehen(i: int) -> Transform3D:
	# Beim kurzen Ausgleichsschritt trägt der rechte Fuß die Last auch
	# gegen den Rückstoß. Danach übernimmt der reguläre Gang den Anker.
	if _bedraengt and i == 1 and _zeit >= 0.377 and _zeit < 0.601:
		if _zeit < 0.377 + _takt:
			_aufgesetzt[i] = _fuss[i]
			_aufgesetzt[i].origin.y = _stand[i].origin.y
			_aufgesetzt[i].basis = _raum.basis * _stand[i].basis
		return _raum.affine_inverse() * _aufgesetzt[i]
	var p := fposmod(_phase + 0.5 * i, 1.0)
	var s := 1.0 if i == 0 else -1.0
	var ziel := _stand[i]
	var q := clampf((p - ABSTOSS) / (1.0 - ABSTOSS), 0.0, 1.0)
	var bogen := sin(PI * q)
	var laenge := _periode * _waechter.werte.brecher_tempo
	# Beim Abdrücken hebt sich die Ferse. Das Knie führt, das Sprunggelenk folgt.
	var ab := smoothstep(0.359, 0.607, p)
	var ferse := 1.0 - smoothstep(0.0, 0.092, p) + smoothstep(0.771, 0.971, p)
	var kippen := 0.458 * ab * (1.0 - smoothstep(0.604, 0.882, p)) - 0.158 * ferse
	var zug := q - 0.032 * bogen
	var schritt := smoothstep(0.0, 1.0, zug)
	ziel.origin.z = -0.088 + (0.225 + 0.12 * (_periode - 1.02) - p + schritt) * laenge
	ziel.origin.x = s * (0.332 + 0.045 * bogen * bogen)
	ziel.basis = Basis(Vector3.UP, 0.023 if i == 0 else 0.223) * ziel.basis
	# Nach dem Aufsetzen bleibt der Ballen in der Welt stehen, auch wenn
	# der Held seitlich ausweicht. Nur das Spielbein übernimmt die Drehung.
	var flach := ziel
	flach.origin.y = _stand[i].origin.y
	var aus_wende := _rechts_vorn and i == 0 and _wende >= 0.436 and _zeit < _periode
	if aus_wende and _wende < 0.436 + _takt:
		_aufgesetzt[i] = _fuss[i]
	elif p < 0.107 and not aus_wende:
		_aufgesetzt[i] = _raum * flach
	# Die Landung der Wende kann knapp vor dem Zykluswechsel liegen.
	if aus_wende and _zeit < (1.107 - 0.555) * _periode:
		return _raum.affine_inverse() * _aufgesetzt[i]
	ziel = _abrollen(ziel, i, kippen)
	if q < 0.391 and (aus_wende or (p >= 0.107 and _zeit >= (0.945 - 0.5 * i) * _periode)):
		var fest := _raum.affine_inverse() * _aufgesetzt[i]
		var drehung := fest.basis * flach.basis.inverse()
		fest.origin += drehung * (ziel.origin - flach.origin)
		fest.basis = drehung * ziel.basis
		ziel = fest.interpolate_with(ziel, smoothstep(0.0, 0.391, q))
	if q > 0.0:
		# Der Absatz steigt vor der Fußspitze. Beim Vorpendeln wird das Bein lang.
		var heben := smoothstep(0.0, 0.405, q)
		var absenken := smoothstep(0.504, 1.044, q)
		var luft := 0.172 * heben * (1.0 - absenken)
		var tragen := smoothstep(0.291, 0.66, q) * (1.0 - smoothstep(0.66, 0.917, q))
		ziel.origin.y += luft + 0.035 * tragen
	return ziel


# Den Schwerpunkt an beiden Stützpunkten ausrichten, bevor die Knie gelöst werden.
func _abfangen() -> void:
	var hub := 0.0
	for i: int in 2:
		var delta := _pose(BEINE[i] - 2).origin - _ziel[i].origin
		var senkrecht := sqrt(maxf(0.02, 1.256 * 1.256 - delta.x * delta.x - delta.z * delta.z))
		var grenze := senkrecht - delta.y
		var weich := maxf(0.031 - absf(hub - grenze), 0.0)
		hub = minf(hub, grenze) - weich * weich / (4.0 * 0.031)
	_becken(Vector3.UP * hub)
	for i: int in 2:
		var k := BEINE[i]
		_glied_ausrichten(k, _ziel[i], _pol[i])
		_fuss_davor[i] = _fuss[i].origin
		_fuss[i] = _raum * _pose(k)


func _umsetzen(i: int, lauf: Transform3D) -> Transform3D:
	# Bei einer Kehrtwende nach dem Hieb setzt der äußere Fuß zuerst um.
	# Der zweite Schritt läuft auch dann aus, wenn der Gegner bereits steht.
	var zuerst := i == _drehfuss
	if _rechts_vorn and not zuerst and _gespielte_rolle == "laufen" and _wende >= 0.436:
		return lauf
	var t := smoothstep(0.0, 0.193 if zuerst else 0.253, _wende - (0.0 if zuerst else 0.183))
	var ort := _stand[i]
	if _rechts_vorn and not zuerst and _gespielte_rolle == "laufen":
		ort.origin.z += 0.138
	if zuerst:
		ort.origin.z += 0.252
		if _wende < 0.193:
			_wendepunkt = _raum * ort
		else:
			ort = _raum.affine_inverse() * _wendepunkt
	var anfang := _raum.affine_inverse() * _drehstand[i]
	if not zuerst:
		var rollen := 0.347 * smoothstep(0.109, 0.221, _wende)
		var achse := anfang.basis * _stand[i].basis.inverse()
		var ferse := _abrollen(_stand[i], i, rollen, true)
		anfang.origin += achse * (ferse.origin - _stand[i].origin)
		anfang.basis = achse * ferse.basis
	var schritt := anfang.interpolate_with(ort, t)
	var bogen := sin(PI * t)
	schritt.origin.x += (0.139 if i == 0 else -0.139) * bogen
	schritt.origin.y += 0.148 * bogen
	var uebergang := smoothstep(0.453, 0.667, _wende)
	schritt = schritt.interpolate_with(lauf, uebergang)
	if zuerst:
		schritt.origin.y += 0.051 * sin(PI * uebergang)
	return schritt


func _fuesse() -> void:
	# Läuft der Wächter nach dem Hieb gegen eine andere Figur, kommt
	# der Körper kaum voran. Den zweiten Tritt dann unter den Körper setzen.
	if _gespielte_rolle == "laufen" and _nahtritt and not _rechts_vorn \
			and _zeit >= 0.18 and _zeit < 0.18 + _takt:
		var weg := (_raum.origin - _antritt).dot(_raum.basis.z)
		_bedraengt = weg < 0.45 * _zeit * _waechter.werte.brecher_tempo
	for i: int in 2:
		var k := BEINE[i]
		for j: int in [k - 2, k - 1, k, k + 1]:
			skelett.set_bone_pose(j, _neutral[j])
		var s := 1.0 if i == 0 else -1.0
		var ziel := _stand[i]
		var alt: Transform3D = _raum.affine_inverse() * _anker[i]
		var auslauf := _raum.basis.inverse() * _schwung[i]
		var dauer := 0.253
		var warten := 0.0
		var pol := Vector3(0.38 * s, 0.0, 1.0)
		var bogen := 0.0
		var pendel := 0.0
		if _gespielte_rolle == "laufen":
			ziel = _gehen(i)
			dauer = 0.19 if i == 0 else 0.229
			if _bedraengt and i == 0 and _zeit < 0.92:
				# Erst abheben, dann nach hinten schwingen. Bis zum
				# Lastwechsel bleibt der linke Fuß am alten Ort.
				ziel = _stand[i].interpolate_with(ziel, smoothstep(0.65, 0.92, _zeit))
				warten = 0.372
				dauer = 0.386
				bogen = 0.128
				pendel = 0.108
			elif i == 0 and _zeit < 0.62 and not _rechts_vorn:
				# Der erste Fuß bleibt am Aufsetzpunkt bis die Last gewechselt hat.
				var druck := 0.458 * smoothstep(0.359, 0.607, _phase)
				alt = _abrollen(alt, i, druck, true)
				warten = 0.503
				dauer = 0.117
			if not _nahtritt and i == 1 and _zeit < 0.229:
				# Nach dem Aufrichten steigt die Ferse an Ort und Stelle.
				var winkel := 0.265 * smoothstep(0.0, 0.158, _zeit)
				alt = _abrollen(alt, i, winkel, true)
				warten = 0.082
				dauer = 0.147
			if _nahtritt and i == 1 and _zeit < (0.377 if _bedraengt else 0.52) and not _rechts_vorn:
				# Kurzer Schritt hinter dem zurückweichenden Helden.
				var folgen := _stand[1]
				folgen.origin.z += 0.023
				# Die Überblendung aus der Stütze hebt den Fuß schon an.
				# Bei kurzem Anlauf darf der Vorfuß nicht am Boden nachziehen.
				folgen.origin.y += 0.112 * (1.0 - smoothstep(0.199, 0.377, _zeit))
				folgen.basis = Basis(Vector3.RIGHT, 0.105 * sin(TAU * smoothstep(0.0, 0.377, _zeit))) * folgen.basis
				ziel = folgen if _bedraengt else folgen.interpolate_with(ziel, smoothstep(0.246, 0.52, _zeit))
				dauer = 0.173
			var flug := clampf((fposmod(_phase + 0.5 * i, 1.0) - ABSTOSS) / (1.0 - ABSTOSS), 0.0, 1.0)
			pol = pol.lerp(Vector3((0.225 + 0.101 * pow(sin(flug * PI), 2)) * s, 0.0, 1.0), smoothstep(0.0, 0.26, _zeit))
		elif _gespielte_rolle == "ankuendigen" or _gespielte_rolle == "erholen":
			ziel.origin.x += 0.096 * s
			ziel.origin.z += 0.071 if i == 0 else -0.031
			pol.x += 0.212 * s
			if _gespielte_rolle == "ankuendigen":
				if i == _schritt:
					alt.origin += Vector3(auslauf.x, 0.0, auslauf.z) * (0.045 * (1.0 - exp(-_zeit / 0.045)))
					dauer = 0.242
					bogen = 0.11 * smoothstep(0.45, 1.08, alt.origin.distance_to(ziel.origin))
					pendel = -0.084
				else:
					warten = 0.247
					dauer = 0.225
					bogen = 0.083
		elif _gespielte_rolle == "hieb":
			ziel.origin.x += 0.054 * s
			ziel.origin.z += 0.126 if i == 0 else 0.021
			pol.x += 0.056 * s
			if _alt == "laufen":
				if i == _schritt:
					warten = 0.064
					dauer = 0.263
					bogen = 0.073
					pendel = 0.044
				else:
					# Die vordere Ferse steht bereits. Auf ihr geht der Fuß flach.
					var winkel := (alt.basis * _stand[i].basis.inverse()).get_euler().x
					var flach := alt
					flach.origin.z -= 0.21 * sin(winkel)
					flach.basis = Basis(Vector3.RIGHT, -winkel) * alt.basis
					ziel = _abrollen(flach, i, winkel * (1.0 - smoothstep(0.0, 0.079, _zeit)))
					dauer = 0.001
					alt = ziel
			else:
				warten = 0.18 if i == 1 else 0.0
				dauer = 0.17
				bogen = 0.036 if i == 0 else 0.019
		elif _alt == "laufen":
			warten = 0.0 if i == _schritt else 0.199
			dauer = 0.184 if i == _schritt else 0.283
			if i != _schritt:
				bogen = 0.078
				pendel = 0.081
			else:
				alt.origin += Vector3(auslauf.x, 0.0, auslauf.z) * (0.033 * (1.0 - exp(-_zeit / 0.033)))
		elif _gespielte_rolle == "treffer" and _alt == "stehen":
			alt.origin += Vector3(auslauf.x, 0.0, auslauf.z) * (0.045 * (1.0 - exp(-_zeit / 0.045)))
			dauer = 0.236
			if alt.origin.y > _stand[i].origin.y + 0.012:
				bogen = 0.026
			elif alt.origin.distance_to(ziel.origin) > 0.055:
				bogen = 0.064
				pendel = 0.052
				warten = 0.04 if i != _schritt else 0.0
			else:
				ziel = alt
				ziel.origin.y = _stand[i].origin.y
				ziel.basis = _stand[i].basis
		else:
			warten = 0.17 if i != _schritt else 0.0
			dauer = 0.17
			bogen = clampf((alt.origin.distance_to(ziel.origin) - 0.041) * 0.23, 0.0, 0.068)
		var t := smoothstep(warten, warten + dauer, _zeit)
		if t < 1.0:
			ziel = alt.interpolate_with(ziel, t)
			ziel.origin.y += sin(PI * t) * bogen
			var richtung := 1.0 if _gespielte_rolle == "ankuendigen" else cos(PI * t)
			ziel.basis = Basis(Vector3.RIGHT, pendel * sin(PI * t) * richtung) * ziel.basis
		_pol[i] = _pol[i].lerp(pol, 0.213)
		_ziel[i] = _umsetzen(i, ziel) if _wende < 0.667 else ziel
	_wende += _takt
	_abfangen()


# Erst beim Tod erhält diese eine Figur die glühenden Bruchkanten.
func _zerfall_beginnen() -> void:
	var panzer := skelett.get_node("Glutpanzer") as MeshInstance3D
	var haut := panzer.get_active_material(0) as StandardMaterial3D
	_asche = ShaderMaterial.new()
	_asche.shader = preload("res://kampf_probe/glutwaechter_zerfall.gdshader")
	_asche.set_shader_parameter("panzer", haut.albedo_texture)
	_asche.set_shader_parameter("relief", haut.normal_texture)
	_asche.set_shader_parameter("oberflaeche", haut.roughness_texture)
	_asche.set_shader_parameter("risse", haut.emission_texture)
	panzer.set_surface_override_material(0, _asche)
	for node: Node in knoten.find_children("Flammen", "MultiMeshInstance3D", true, false):
		_flammen.append(node as MultiMeshInstance3D)


func fluegelstoss(richtung: Vector3, kraft: float) -> void:
	_stosszeit = 0.0
	_stosskraft = kraft
	_stossseite = knoten.global_basis.x.dot(richtung)


## Der Mixer merkt die Pose vor der zusätzlichen Trefferbewegung.
## Nur bei einem Folgetreffer braucht der Fall den späteren Stand.
func fallpose_merken() -> void:
	if _stosszeit < 0.45:
		for i: int in GLIEDER.size():
			_letzte[i] = skelett.get_bone_pose(GLIEDER[i])


# Beim tödlichen Treffer geben erst die Beine nach, dann der rechte Arm.
# Die Kontakte beziehen sich auf die letzte Spielpose, auch mitten im Schritt.
func _fallen() -> void:
	var t := minf(1.0, _zeit / Gegner.ENTFERNEN_NACH)
	var knicken := smoothstep(0.048, 0.64, t)
	var aufprall := smoothstep(0.45, 0.672, t)
	var nachgeben := smoothstep(0.469, 0.815, t)
	# Die Standpunkte bleiben am Ort der letzten sichtbaren Pose.
	knoten.global_transform = _raum
	_asche.set_shader_parameter("zerfall", 1.06 * smoothstep(0.337, 0.976, t))
	# Die Pose läuft parallel. Die Sichtbarkeit setzt der Hauptthread
	# noch vor dem Zeichnen dieses Bildes.
	if t >= 0.601 and not _flammen.is_empty():
		for feuer: MultiMeshInstance3D in _flammen:
			feuer.hide.call_deferred()
		_flammen.clear()
	_setzen(_tief)
	# Wenn das linke Knie weit hinten ist, bleibt mehr Platz für den Lendenschurz.
	var schritt := (_raum.basis.inverse() * (_anker[0].origin - _anker[1].origin)).z
	var eng := 1.0 - smoothstep(0.0, 0.69, schritt)
	_becken(Vector3(-0.064, 0.111 + 0.152 * eng, 0.085))
	_uebergang()
	var brust := _pose(11).basis
	_kippe(0, -0.64 * knicken, 0.0, 0.0)
	_drehe(11, brust)
	# Mit belasteten Klauen sinkt die Brust sofort zwischen die Arme.
	var halt: float = _stuetzlast.get(17, 0.0)
	var kippen := lerpf(-0.139 * sin(PI * knicken), 0.158 * knicken * (1.0 - nachgeben), halt)
	_kippe(11, kippen + 0.714 * nachgeben, -0.147 * knicken, (0.209 - 0.135 * halt) * knicken)
	_kippe(38, 0.322 * smoothstep(0.28, 0.759, t), -0.076 * knicken, 0.111 * knicken)
	_kippe(39, 0.103 * nachgeben, 0.0, 0.0)
	_becken(Vector3(-0.139 * knicken, -0.09 * aufprall - 0.028 * nachgeben, 0.148 * knicken))
	# Bei gebeugtem Stand braucht der Schurz anfangs weniger Bodenfreiheit.
	var grenze := 1.065 - 0.265 * knicken - 0.019 * halt * (1.0 - smoothstep(0.0, 0.12, knicken))
	_becken(Vector3.UP * maxf(0.0, grenze - _pose(0).origin.y))
	_stand_im_fall(t, knicken)
	_klauen_im_fall(t)


func _stand_im_fall(t: float, knicken: float) -> void:
	for i: int in 2:
		var k := BEINE[i]
		var alt := _raum.affine_inverse() * _anker[i]
		var ziel := _stand[i]
		ziel.origin.x = alt.origin.x
		ziel.origin.z = alt.origin.z
		var senken := smoothstep(0.0, 0.354, t)
		var winkel := (alt.basis * ziel.basis.inverse()).get_euler().x
		var auflage := _abrollen(ziel, i, winkel, _alt != "laufen")
		var frei := smoothstep(0.002, 0.024, alt.origin.y - auflage.origin.y)
		ziel = alt.interpolate_with(ziel, frei)
		ziel.origin.z += (_raum.basis.inverse() * _schwung[i]).z * 0.033 * frei
		_ziel[i] = alt.interpolate_with(ziel, senken)
		_ziel[i].origin.y += 0.017 * frei * sin(PI * senken)
		for j: int in [k - 2, k - 1, k, k + 1]:
			skelett.set_bone_pose(j, _neutral[j])
		var seite := 1.0 if i == 0 else -1.0
		_pol[i] = _pol[i].lerp(Vector3(seite * 0.67, -0.43, 1.0), knicken)
	_abfangen()


func _klauen_im_fall(t: float) -> void:
	for k: int in [17, 44]:
		var rechts := k == 44
		var ziel := _tief_hand(k)
		ziel.origin = Vector3(-0.958, 0.620, 0.988) if rechts else Vector3(0.881, 0.626, 0.665)
		var last := smoothstep(0.124, 0.501 if rechts else 0.672, t)
		var hand := _pose(k).interpolate_with(ziel, last)
		hand.origin.y = maxf(hand.origin.y, ziel.origin.y + (0.008 if rechts else 0.094) * (1.0 - last))
		var halt: float = _stuetzlast.get(k, 0.0)
		if halt > 0.0:
			# Auch beim gerade beginnenden Abheben an die sichtbare Pose anschließen.
			var kontakt := _griff[k].interpolate_with(_stuetzpunkt(k), smoothstep(0.0, 0.49, t))
			hand = hand.interpolate_with(kontakt, halt)
		var pol := Vector3(-1.0 if rechts else 1.0, 0.12, -0.73)
		var arm := _pose(k - 2).origin
		var bogen := (_pose(k - 1).origin - arm).slide((_pose(k).origin - arm).normalized())
		_glied_ausrichten(k, hand, bogen.normalized().slerp(pol.normalized(), last))


func _schwingen_fallen() -> void:
	var t := clampf(_zeit / Gegner.ENTFERNEN_NACH, 0.0, 1.0)
	for i: int in 2:
		var k := 65 + i
		var s := 1.0 if i == 0 else -1.0
		var auf := smoothstep(0.0, 0.54 + s * 0.044, t)
		var ab := smoothstep(0.526, 0.90 + s * 0.054, t)
		var winkel := Vector3(1.30 - 0.56 * ab, s * (0.25 - 0.195 * ab), s * (0.437 - 0.347 * ab))
		var ziel := Basis.from_euler(winkel) * _basis[k].basis.orthonormalized()
		_drehe(k, _fluegel[i].slerp(ziel, auf))


func _schwingen() -> void:
	if not _aktiv:
		return
	if _gespielte_rolle == "tod":
		_schwingen_fallen()
		return
	var dt := knoten.get_process_delta_time()
	_stosszeit += dt
	for i: int in 2:
		var k := 65 + i
		var s := 1.0 if i == 0 else -1.0
		var pose := _pose(k)
		var betont := _spannen + s * _fluegellast * 0.54 + 0.028 * sin(_uhr * 2.126 - 0.65)
		if _gespielte_rolle == "stehen":
			betont += 0.047 * sin(_uhr * (1.36 + s * 0.217) + s * 1.26) * smoothstep(0.0, 0.31, _zeit)
		if _stosszeit < 0.55:
			var zeit := maxf(0.0, _stosszeit - 0.024 * (1.0 + s * _stossseite))
			betont += 0.34 * _stosskraft * (1.0 - 0.38 * s * _stossseite) * sin(zeit * 16.0) * exp(-zeit * 5.7)
		var winkel := Vector3(-0.054 + 0.102 * _schwer, s * (0.092 + 0.27 * betont) + _fluegellast, s * betont)
		var b := Basis.from_euler(winkel) * pose.basis.orthonormalized()
		var feder := 1.0 - exp(-dt / 0.083)
		_fluegel[i] = _fluegel[i].slerp(b, feder).orthonormalized()
		var ziel := _fluegel[i].slerp(b, 0.31)
		var unten := Vector3(s * 0.99, -1.85, 0.10)
		var y := pose.origin.y + (ziel * unten).y
		if y < 0.19:
			ziel = Basis(Vector3.BACK, s * clampf((0.19 - y) * 0.83, 0.0, 0.54)) * ziel
		_drehe(k, ziel)


func _nach_dem_clip() -> void:
	if not _aktiv:
		return
	_takt = knoten.get_physics_process_delta_time()
	if _takt <= 0.0:
		return
	_uhr += _takt
	_nachschlag += _takt
	if _gespielte_rolle == "tod":
		_fallen()
		_zeit += _takt
		return
	var ort := _waechter.global_position
	var weich := ort - (ort - _raum.origin).limit_length(0.21) * exp(-_takt / 0.049)
	var blick := _waechter.global_basis * Basis(Vector3.UP, PI)
	var winkel := (_raum.basis.inverse() * blick).get_euler().y
	var laeuft := _gespielte_rolle == "laufen"
	var hieb := _gespielte_rolle == "hieb"
	if ((laeuft and absf(winkel) > 0.25) or (hieb and absf(winkel) > 0.76)) \
			and _zeit < 0.104 and _wende >= 0.667:
		_drehstand.assign(_fuss)
		_drehfuss = 0 if winkel > 0.0 else 1
		_rechts_vorn = laeuft and _drehfuss == 1
		_wende = 0.0
	# Der Kampf dreht die Kollisionsform sofort. Der sichtbare Rumpf
	# kommt auch beim direkten Wechsel vom Aufrichten zum Hieb nach.
	if absf(winkel) > 7.91 * _takt:
		blick = _raum.basis * Basis(Vector3.UP, signf(winkel) * 7.91 * _takt)
	_raum = Transform3D(blick, weich)
	knoten.global_transform = _raum
	_fluegellast = 0.0
	_spannen = 0.0
	_schwer = 0.0
	skelett.set_bone_pose(11, _neutral[11])
	match _gespielte_rolle:
		"laufen":
			_marsch()
		"stehen":
			_kampfhaltung()
		"ankuendigen":
			_bogen(_zeit)
		"erholen":
			_erheben(_zeit)
		"hieb":
			_krallenhieb()
		"treffer":
			var ab := smoothstep(0.03, 0.61, _zeit)
			if animation.current_animation == _figur.clips["treffer"] or _trefferpose.is_empty():
				_trefferpose = _lesen()
			_setzen(_neutral)
			_kampfhaltung()
			_setzen(_trefferpose, 1.0 - ab)
			_kippe(11, -0.086 * (1.0 - ab), 0.098 * (1.0 - ab), 0.036)
			_spannen = 0.12 * (1.0 - ab)
	_uebergang()
	_grundpose_davor = _grundpose
	_grundpose = [skelett.get_bone_pose(0), skelett.get_bone_pose(11)]
	# Vor dem zweiten kurzen Schritt übernimmt das hintere Bein das Gewicht.
	if _nachsetzen < 0.916:
		var stuetze := smoothstep(0.143, 0.462, _nachsetzen) * (1.0 - smoothstep(0.49, 0.916, _nachsetzen))
		var druck := sin(smoothstep(0.15, 0.80, _nachsetzen) * TAU)
		_becken(Vector3(-0.121 * stuetze, -0.023 * stuetze + 0.009 * druck, -0.034 * stuetze))
		_kippe(11, 0.007 * stuetze, 0.0, 0.022 * stuetze)
	_nachsetzen += _takt
	_fuesse()
	_merken()
	_zeit += _takt

