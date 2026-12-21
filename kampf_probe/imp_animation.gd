class_name ImpAnimation
extends KoerperAnimation
## Der Imp behält beim Wechsel die Geschwindigkeit der Glieder bei. Beim Hieb
## reicht er mit einem Ausfallschritt bis zum Helden. Die Kollision bleibt stehen.

## Spitze der längsten Kralle relativ zum rechten Handgelenk, in Metern.
const KRALLENSPITZE: Vector3 = Vector3(-0.050581, 0.202119, 0.061196)

# Winkel relativ zum hängenden Arm. Erst schwingt der Oberarm vor und zurück,
# dann folgt der Unterarm. Die zweite Komponente öffnet den Ellenbogen nach außen.
const HIEB_LINKS: Array[Vector4] = [
	Vector4(0.00, -12.0, 41.0, 42.0),
	Vector4(0.10, 6.0, 51.0, 83.0),
	Vector4(0.18, 30.0, 40.0, 103.0),
	Vector4(0.22, 34.0, 34.0, 101.0),
	Vector4(0.25, 30.0, 35.0, 94.0),
	Vector4(0.29, -7.0, 53.0, 74.0),
	Vector4(0.35, -52.0, 46.0, 26.0),
	Vector4(0.41, -69.0, 31.0, -9.0),
	Vector4(0.46, -68.0, 27.0, -19.0),
	Vector4(0.53, -52.0, 35.0, -12.0),
	Vector4(0.60, -32.0, 43.0, 13.0)
]
const SCHWUNG_LINKS: Array[Vector4] = [
	Vector4(0.00, -32.0, 43.0, 13.0),
	Vector4(0.10, -5.0, 43.0, 39.0),
	Vector4(0.21, 22.0, 36.0, 77.0),
	Vector4(0.31, 31.0, 26.0, 92.0),
	Vector4(0.40, 16.0, 32.0, 83.0),
	Vector4(0.54, -8.0, 43.0, 49.0),
	Vector4(0.63, -7.0, 46.0, 45.0),
	Vector4(0.84, 3.0, 42.0, 62.0),
	Vector4(1.05, 7.0, 36.0, 67.0)
]
const SCHWUNG_RECHTS: Array[Vector4] = [
	Vector4(0.00, 13.0, 33.0, 72.0),
	Vector4(0.16, -20.0, 41.0, 42.0),
	Vector4(0.29, -37.0, 36.0, 19.0),
	Vector4(0.38, -33.0, 35.0, 13.0),
	Vector4(0.55, -4.0, 35.0, 42.0),
	Vector4(0.70, -5.0, 36.0, 52.0),
	Vector4(0.94, -19.0, 40.0, 29.0),
	Vector4(1.05, -17.0, 39.0, 31.0)
]

# Den Bogen des Spielclips um den unveränderten Kontakt herum neu verteilen.
# Zeit, Zeitpunkt im Original (bei Spieltempo), Drehanteil, Reichweite der Schlagseite.
const SCHLAG: Array[Vector4] = [
	Vector4(0.000, 0.000, 0.35, 0.40),
	Vector4(0.085, 0.125, 0.42, 0.53),
	Vector4(0.150, 0.211, 0.49, 0.79),
	Vector4(0.190, 0.245, 0.55, 0.88),
	Vector4(0.222, 0.264, 0.67, 0.95),
	Vector4(0.254, 0.281, 0.85, 0.98),
	Vector4(0.280, 0.293, 0.96, 1.0),
	Vector4(0.300, 0.300, 1.0, 1.0),
	Vector4(0.330, 0.312, 0.94, 1.0),
	Vector4(0.385, 0.344, 0.80, 0.96),
	Vector4(0.448, 0.437, 0.68, 0.87),
	Vector4(0.540, 0.551, 0.52, 0.73),
	Vector4(0.600, 0.617, 0.38, 0.54)
]

# Das Becken leitet den Hieb ein und bleibt beim Nachfedern zwischen den Füßen.
const STAND_HIEB: Array[Vector4] = [
	Vector4(0.000, 0.010, 0.498, -0.090),
	Vector4(0.090, -0.014, 0.465, -0.115),
	Vector4(0.163, -0.038, 0.427, -0.121),
	Vector4(0.213, -0.040, 0.413, -0.109),
	Vector4(0.265, -0.017, 0.431, -0.093),
	Vector4(0.300, 0.00924, 0.44156, -0.08057),
	Vector4(0.350, 0.048, 0.429, -0.054),
	Vector4(0.405, 0.058, 0.408, -0.056),
	Vector4(0.471, 0.046, 0.415, -0.071),
	Vector4(0.552, 0.018, 0.451, -0.095),
	Vector4(0.600, -0.009, 0.466, -0.106)
]

var _startpose: Array[Transform3D] = []
var _vor_start: Array[Transform3D] = []
var _stand: Array[Transform3D] = []
var _fuesse_aktuell: Array[Transform3D] = []
var _fuesse_beim_wechsel: Array[Transform3D] = []
var _wechselt_clip: bool = false
var _zeit: float = 0.0
var _seit_angriff: float = 3.0
var _vorher: String = ""
var _dauer: float = 0.0
var _takt: float
var _wirbel: Transform3D
var _erster_fuss: int = 0
var _laufweg: float = 0.0
var _position_alt: Vector3
var _nachlauf: float = 0.0
var _beckenversatz: float = 0.0
var _spielzeit: float = 0.0
var _stand_links: bool = false
var _laufstart: float = 0.0
var _schwungzeit: float = 3.0
var _ruhestellung: Dictionary[int, Transform3D] = {}
var _letzter_hieb: float = -1.0
var _folgehieb: bool = false
var _grundlage: Dictionary[int, Quaternion] = {}
var _spuren: Dictionary[int, int] = {}
var _hieb: Animation
var _hieb_tempo: float
var _treffpunkt: Vector3
var schildziel := Vector3.INF
var _schrittweite: float
var _seitversatz: float
var _ausfallgewicht: float


static func passt(exemplar: Figur.Exemplar, clip: String) -> bool:
	if not skelett_passt(exemplar.skelett):
		return false
	var schlag: Animation = exemplar.animation.get_animation(clip)
	for pfad: NodePath in [^"%GeneralSkeleton:Hips", ^"%GeneralSkeleton:RightHand"]:
		if schlag.find_track(pfad, Animation.TYPE_ROTATION_3D) < 0:
			return false
	return true


## Erst im Szenenbaum kann der AnimationPlayer die Standpose auswerten.
func richte_ein() -> void:
	animation.play(_figur.clips["stehen"], 0.0)
	animation.advance(0.0)
	for k: int in BEINE:
		_stand.append(_pose(k))
	_fuesse_aktuell.assign(_stand)
	for k: int in [15, 16, 17, 42, 43, 44]:
		_ruhestellung[k] = _pose(k)
	_wirbel = skelett.get_bone_pose(11)
	_schlag_vorbereiten()
	_position_alt = knoten.global_position
	_merken()
	animation.mixer_applied.connect(_nach_dem_clip)


func spiele(rolle: String) -> void:
	if _hieb == null:
		super.spiele(rolle)
		return
	if rolle == _gespielte_rolle:
		return
	_wechselt_clip = true
	if _gespielte_rolle == "hieb" or rolle == "erholen" or _gespielte_rolle == "treffer":
		_schwungzeit = 0.0
	if rolle == "hieb":
		_folgehieb = _letzter_hieb >= 0.0 and _spielzeit - _letzter_hieb < 1.6 and not _folgehieb
		_letzter_hieb = _spielzeit
	elif rolle in ["angriff", "treffer"]:
		_letzter_hieb = -1.0
	_vorher = _gespielte_rolle
	_gespielte_rolle = rolle
	_zeit = 0.0
	_nachlauf = _beckenversatz
	_startpose.assign(_letzte)
	_startpose[0].origin.z += _beckenversatz / _figur.groesse
	_vor_start.assign(_vorletzte if not _vorletzte.is_empty() else _letzte)
	_vor_start[0].origin.z += _beckenversatz / _figur.groesse
	_dauer = _figur.ueberblenden_je_rolle.get(rolle, _figur.ueberblenden)
	if _vorher == "" and _gespielte_rolle == "stehen":
		_dauer = 0.0
	if _gespielte_rolle in ["hieb", "angriff", "erholen", "treffer"]:
		_seit_angriff = 0.0
	var clip: String = _figur.clips[rolle]
	animation.play(clip, 0.0, _figur.tempo.get(clip, 1.0))
	if rolle == "laufen":
		_stand_links = _fuesse_aktuell[1].origin.y > 0.128 and _fuesse_aktuell[0].origin.y < 0.122
		# Der erste Kontakt erfolgt mit dem linken Vorfuß.
		animation.seek(34.0 / 60.0, false)
		_laufstart = _laufweg
	if rolle in ["angriff", "erholen", "laufen"]:
		_fuesse_beim_wechsel.assign(_fuesse_aktuell)
	elif (_vorher == "laufen" or rolle in ["ankuendigen", "hieb", "treffer"]
			or (_vorher in ["erholen", "hieb", "treffer"] and rolle == "stehen")):
		_fuesse_beim_wechsel.assign(_fuesse_aktuell)
		var rechts_oben: bool = _fuesse_aktuell[1].origin.y > _fuesse_aktuell[0].origin.y + 0.08
		_erster_fuss = 1 if rechts_oben and rolle != "hieb" else 0

	_wechselt_clip = false


# Bereit zum Nachsetzen. Die vordere Klaue führt, die hintere kommt später nach.
func _lauern(w: float) -> void:
	if w <= 0.0:
		return
	var atem: float = sin(_spielzeit * 5.2)
	var links: float = sin(_spielzeit * 4.2 + 0.65)
	_becken(Vector3(0.039 * links, -0.113 + 0.017 * atem, 0.032 + 0.025 * links) * w)
	_kippe(11, 0.237 * w, (-0.086 + 0.06 * links) * w, 0.048 * links * w)
	_kippe(12, 0.088 * w, -0.044 * w, 0.0)
	_kippe(38, -0.264 * w, 0.081 * w, -0.045 * links * w)
	_kippe(39, -0.096 * w, 0.068 * w, 0.022 * atem * w)
	_klauen(w)


func _bogen(keys: Array[Vector4], t: float) -> Vector3:
	var j: int = 0
	while j < keys.size() - 2 and t > keys[j + 1].x:
		j += 1
	var a: Vector4 = keys[maxi(0, j - 1)]
	var b: Vector4 = keys[j]
	var c: Vector4 = keys[j + 1]
	var d: Vector4 = keys[mini(keys.size() - 1, j + 2)]
	var u: float = clampf((t - b.x) / (c.x - b.x), 0.0, 1.0)
	var p: Vector3 = Vector3(b.y, b.z, b.w)
	var q: Vector3 = Vector3(c.y, c.z, c.w)
	var starttangente: Vector3 = (q - Vector3(a.y, a.z, a.w)) * (c.x - b.x) / (c.x - a.x)
	var endtangente: Vector3 = (Vector3(d.y, d.z, d.w) - p) * (c.x - b.x) / (d.x - b.x)
	return p.lerp(q, u * u * (3.0 - 2.0 * u)) + u * (1.0 - u) * ((1.0 - u) * starttangente - u * endtangente)


func _richtung(vor: float, aus: float) -> Vector3:
	var a: float = deg_to_rad(vor)
	var b: float = deg_to_rad(aus)
	return Vector3(sin(b), -cos(a) * cos(b), sin(a) * cos(b))


func _arm(k: int, winkel: Vector3, spaet: Vector3, gewicht: float) -> void:
	if gewicht <= 0.0:
		return
	var seite: float = 1.0 if k == 15 else -1.0
	var schulter: Basis = _pose(k - 1).basis.orthonormalized()
	var ober: Basis = _pose(k).basis.orthonormalized()
	var unter: Basis = _pose(k + 1).basis.orthonormalized()
	var hand: Basis = _pose(k + 2).basis.orthonormalized()
	var a: Vector3 = (_ruhestellung[k + 1].origin - _ruhestellung[k].origin).normalized()
	var b: Vector3 = (_ruhestellung[k + 2].origin - _ruhestellung[k + 1].origin).normalized()
	var vor: float = clampf(winkel.x / 60.0, -1.0, 1.0)
	var schub: Basis = Basis.from_euler(Vector3(0.0, -0.25 * seite * vor, 0.105 * seite * vor))
	var aus: float = lerpf(42.0 if k == 15 else 30.0, -6.0, smoothstep(20.0, 96.0, winkel.z))
	var aus_spaet: float = lerpf(38.0 if k == 15 else 30.0, -6.0, smoothstep(20.0, 96.0, spaet.z))
	if k == 15 and _gespielte_rolle == "hieb":
		var weite: float = 16.0 * (1.0 - smoothstep(0.10, 0.19, _zeit))
		aus += weite
		aus_spaet += weite
	var ob: Basis = Basis(Quaternion(a, _richtung(winkel.x, seite * winkel.y))) * _ruhestellung[k].basis.orthonormalized()
	var un: Basis = Basis(Quaternion(b, _richtung(winkel.z, seite * aus))) * _ruhestellung[k + 1].basis.orthonormalized()
	var klaue: Basis = Basis(Quaternion(b, _richtung(spaet.z, seite * aus_spaet))) * _ruhestellung[k + 2].basis.orthonormalized()
	_drehe(k - 1, schulter.slerp(schub * schulter, gewicht))
	_drehe(k, ober.slerp(ob, gewicht))
	_drehe(k + 1, unter.slerp(un, gewicht))
	_drehe(k + 2, hand.slerp(klaue, gewicht))


func _klauen(w: float) -> void:
	var t: float = _schwungzeit
	var nach: float = smoothstep(0.83, 1.31, t)
	var druck: float = sin((t - 0.75) * 5.5)
	var links: Vector3 = Vector3(1.0 + 6.0 * druck, 44.0 + 2.0 * druck, 59.0 + 8.0 * druck)
	var rechts: Vector3 = Vector3(-10.0 - 6.0 * druck, 38.0 - 2.0 * druck, 39.0 - 9.0 * druck)
	_arm(15, _bogen(SCHWUNG_LINKS, t).lerp(links, nach), _bogen(SCHWUNG_LINKS, t - 0.032).lerp(links, nach), w)
	_arm(42, _bogen(SCHWUNG_RECHTS, t).lerp(rechts, nach), _bogen(SCHWUNG_RECHTS, t - 0.032).lerp(rechts, nach), w)


func _schlag_vorbereiten() -> void:
	_hieb = animation.get_animation(_figur.clips["hieb"])
	_hieb_tempo = _figur.tempo.get(_figur.clips["hieb"], 1.0)
	for i: int in _hieb.get_track_count():
		if _hieb.track_get_type(i) != Animation.TYPE_ROTATION_3D or _hieb.track_get_path(i).get_subname_count() == 0:
			continue
		var k: int = skelett.find_bone(_hieb.track_get_path(i).get_subname(0))
		if k < 0:
			continue
		_spuren[k] = i
		_grundlage[k] = skelett.get_bone_pose_rotation(k)


## Das Ziel steht beim Ausholen fest. Weicht der Held aus, folgt ihm die Klaue
## nicht. Ohne sichtbare Knie orientiert sich der Imp an der Körpermitte.
func hieb_ausrichten(held: Held, reichweite: float) -> void:
	schildziel = Vector3.INF
	var ort: Vector3 = knoten.to_local(held.global_position)
	var abstand: float = clampf(ort.z, 0.78, reichweite)
	_treffpunkt = Vector3(-0.15, 0.58, abstand - 0.25)
	if absf(ort.x) < 0.38 and held.zustand != Held.Zustand.AUSWEICHEN:
		# Das von der rechten Klaue aus besser erreichbare Knie bevorzugen.
		var kuerzester_weg: float = INF
		for position_knie: Vector3 in held.kniepositionen():
			var knie: Vector3 = knoten.to_local(position_knie)
			var weg: float = knie.z + 0.48 * absf(knie.x + 0.16)
			if weg < kuerzester_weg:
				kuerzester_weg = weg
				_treffpunkt = knie + Vector3(0.026, 0.046, -0.115)
	_treffpunkt.x = clampf(_treffpunkt.x, -0.305, 0.176)
	_treffpunkt.y = clampf(_treffpunkt.y, 0.44, 0.78)
	_treffpunkt.z = clampf(_treffpunkt.z, 0.54, reichweite - 0.138)
	_schrittweite = clampf(_treffpunkt.z - 0.655, 0.0, 0.582)
	_seitversatz = clampf((_treffpunkt.x + 0.113) * 0.76, -0.110, 0.152)
	_ausfallgewicht = clampf(_schrittweite / 0.485, 0.0, 1.0)


func _schlag(t: float) -> void:
	var v: Vector3 = _bogen(SCHLAG, t)
	var ort: Vector3 = _bogen(STAND_HIEB, t)
	var druck: float = smoothstep(0.04, 0.18, t) * (1.0 - smoothstep(0.20, 0.30, t))
	var auslauf: float = smoothstep(0.30, 0.395, t)
	for k: int in _spuren:
		var u: float = v.x
		var w: float = v.y
		if k == 0:
			u += 0.007 * druck
			w = lerpf(v.y, 1.0, 0.34)
		elif k in [12, 13]:
			w -= 0.21 * auslauf
		elif k >= 41:
			w = v.z
		elif k in [38, 39]:
			w *= 0.62
		else:
			w = 1.0
		var q: Quaternion = _hieb.rotation_track_interpolate(_spuren[k], u * _hieb_tempo)
		skelett.set_bone_pose_rotation(k, _grundlage[k].slerp(q, w))
	if not is_equal_approx(t, 0.30):
		_becken(ort - _pose(0).origin)
	_kippe(11, 0.26 * druck + 0.095 * auslauf, 0.085 * auslauf, -0.022 * druck + 0.119 * auslauf)
	var richtung_kopf: Vector3 = _pose(39).basis.z.normalized()
	var blickziel: Vector3 = Vector3(0.0, -0.09, 0.995).normalized()
	var fokus: Quaternion = Quaternion(richtung_kopf, blickziel)
	_drehe(38, Basis(Quaternion.IDENTITY.slerp(fokus, 0.41)) * _pose(38).basis)
	_drehe(39, Basis(Quaternion.IDENTITY.slerp(fokus, 0.32)) * _pose(39).basis)
	# Die Klaue hängt beim Ausholen hinter dem Ellbogen.
	var zug: float = smoothstep(0.08, 0.188, t) * (1.0 - smoothstep(0.221, 0.297, t))
	_kippe(43, -0.082 * zug, 0.0, 0.26 * zug)
	_kippe(44, 0.0, -0.066 * zug, 0.395 * zug)
	# Flacherer zweiter Bogen mit späterem Nachziehen der Klaue.
	if _folgehieb:
		var ziehen: float = smoothstep(0.30, 0.39, t) * (1.0 - smoothstep(0.43, 0.58, t))
		_becken(Vector3(-0.013 * druck, -0.022 * druck + 0.021 * ziehen, 0.011 * ziehen))
		_kippe(42, -0.19 * druck - 0.37 * ziehen, 0.14 * druck, 0.49 * druck + 0.24 * ziehen)
		_kippe(43, -0.11 * ziehen, 0.04 * ziehen, -0.12 * druck)
		_kippe(44, 0.16 * ziehen, 0.10 * druck, -0.105 * druck)
	# Der linke Arm schwingt gegenläufig mit.
	_arm(15, _bogen(HIEB_LINKS, t), _bogen(HIEB_LINKS, t - 0.025), 1.0)
	_ausfall(t)


func _ausfall(t: float) -> void:
	# Erst das Becken vorschieben, dann in der Schulter abfangen.
	var stoss: float = smoothstep(0.094, 0.312, t) * (1.0 - smoothstep(0.343, 0.565, t))
	var kippen: float = stoss * _ausfallgewicht * (1.0 - 0.81 * smoothstep(0.315, 0.406, t))
	var knie: float = smoothstep(0.242, 0.347, t) * (1.0 - smoothstep(0.357, 0.502, t))
	var abdruck: float = smoothstep(0.079, 0.16, t) * (1.0 - smoothstep(0.161, 0.26, t))
	_becken(Vector3(_seitversatz * stoss + 0.024 * abdruck, (0.025 * abdruck - 0.033 * knie) * _ausfallgewicht, _schrittweite * stoss))
	_kippe(11, 0.365 * kippen, 0.04 * kippen, -0.08 * kippen)
	_kippe(38, -0.235 * kippen, 0.0, 0.0)
	_kippe(39, -0.094 * kippen, 0.0, 0.0)
	var schwung: float = smoothstep(0.319, 0.396, t) * (1.0 - smoothstep(0.42, 0.548, t))
	_kippe(42, -0.164 * schwung, 0.0, 0.245 * schwung)
	var anteil: float = smoothstep(0.216, 0.30, t) * (1.0 - smoothstep(0.30, 0.396, t))
	if anteil <= 0.0:
		return
	var kontakt: Vector3 = _treffpunkt
	if schildziel.is_finite():
		# Die Klaue streift die untere Kante und federt nach außen.
		kontakt = knoten.to_local(schildziel)
		anteil = smoothstep(0.213, 0.279, t) * (1.0 - smoothstep(0.33, 0.428, t))
		# Kopf unter der Schildspitze halten, die Krallen stehen vor der Hand.
		_becken(Vector3(0.0, -0.024, -0.026) * anteil)
		kontakt.z -= 0.066 + 0.15 * smoothstep(0.30, 0.38, t)
	var arm: Transform3D = _pose(42)
	var hand: Transform3D = _pose(44)
	var nagel: Vector3 = hand.basis * KRALLENSPITZE
	var achse: Vector3 = (kontakt - arm.origin).normalized()
	var ausrichtung := Basis(Quaternion(nagel.normalized(), achse)) * hand.basis
	var ziel := Transform3D(ausrichtung, kontakt - achse * nagel.length())
	var bogen: Vector3 = Vector3(0.74, -0.40, 0.0) * (t - 0.30)
	ziel.origin += bogen
	var ellbogen: Vector3 = (_pose(43).origin - arm.origin).slide((hand.origin - arm.origin).normalized()).normalized()
	var pol: Vector3 = ellbogen.lerp(Vector3(-1.0, -0.43, -0.21), anteil)
	_glied_ausrichten(44, hand.interpolate_with(ziel, anteil), pol)


# Die Knie federn zuerst ein, die Klauen sinken zeitversetzt ab.
func _landen() -> void:
	_lauern(smoothstep(0.225, 0.56, _zeit))
	var stoss: float = smoothstep(0.0, 0.115, _zeit) * (1.0 - smoothstep(0.152, 0.414, _zeit))
	var nach: float = smoothstep(0.045, 0.175, _zeit) * (1.0 - smoothstep(0.21, 0.47, _zeit))
	var ruhe: float = smoothstep(0.105, 0.22, _zeit) * (1.0 - smoothstep(0.25, 0.55, _zeit))
	_becken(Vector3(0.055, -0.030, 0.092) * stoss + Vector3(-0.021, -0.044, 0.021) * ruhe)
	_kippe(11, 0.121 * stoss + 0.06 * nach, -0.095 * stoss, -0.071 * stoss)
	_kippe(38, -0.214 * nach, 0.077 * stoss, 0.043 * stoss)
	_kippe(39, -0.115 * nach, 0.0, 0.032 * nach)
	_kippe(42, -0.27 * nach, -0.048 * nach, 0.12 * nach)
	_kippe(43, -0.19 * nach, 0.0, 0.0)
	var stuetz: float = smoothstep(0.017, 0.117, _zeit) * (1.0 - smoothstep(0.219, 0.473, _zeit))
	var ab: float = smoothstep(0.09, 0.18, _zeit)
	var ziel: Vector3 = Vector3(51.0 - 2.0 * ab, 54.0 + 2.0 * ab, 52.0 - 39.0 * ab)
	_arm(15, ziel, Vector3(ziel.x, ziel.y, ziel.z + 6.0), stuetz)


# Vom Antritt in die tiefe Haltung, beide Arme federn den Stopp mit ab.
func _anlaufen() -> void:
	var phase: float = TAU * animation.current_animation_position / animation.current_animation_length
	var lauf: float = smoothstep(0.0, 0.145, _zeit)
	var feder: float = cos(2.0 * (phase - 2.37))
	_becken(Vector3(-0.019 * cos(phase - 2.06), -0.046 - 0.012 * feder, 0.018) * lauf)
	_kippe(11, 0.188 * lauf, 0.064 * cos(phase - 2.36) * lauf, 0.082 * cos(phase - 2.21) * lauf)
	_kippe(38, -0.146 * lauf, -0.042 * cos(phase - 2.33) * lauf, -0.066 * cos(phase - 2.21) * lauf)
	_kippe(39, -0.13 * lauf, 0.0, 0.0)
	for k: int in [15, 42]:
		var seite: float = 1.0 if k == 15 else -1.0
		var vor: float = cos(phase - 2.19) * seite
		var nach: float = cos(phase - 2.53) * seite
		var klaue: float = cos(phase - 2.83) * seite
		var v: Vector3 = Vector3(-19.0 + 53.0 * vor, 29.0 - 12.0 * vor, 62.0 + 54.0 * nach)
		_arm(k, v, Vector3(v.x, v.y, 62.0 + 54.0 * klaue), 0.75 * lauf)


# Auf einen kurzen Abdruck folgt die Streckung mit einem führenden Knie.
func _springen() -> void:
	var ab: float = smoothstep(0.15, 0.295, _zeit)
	var abdruck: float = smoothstep(0.015, 0.083, _zeit) * (1.0 - smoothstep(0.092, 0.17, _zeit))
	_becken(Vector3(-0.007 * abdruck, 0.030 * abdruck - 0.042 * ab, 0.015 * abdruck - 0.01 * ab))
	_kippe(11, 0.132 * abdruck, 0.086 * abdruck, 0.0)
	_kippe(38, -0.15 * abdruck, -0.064 * abdruck, 0.025 * abdruck)
	_kippe(39, -0.15 * smoothstep(0.0, 0.157, _zeit), 0.0, 0.0)
	_kippe(15, -0.18 * abdruck, -0.08 * abdruck, 0.045 * abdruck)
	_kippe(42, 0.134 * abdruck, 0.0, -0.081 * abdruck)


func _bremsen() -> void:
	var auf: float = 1.0 - smoothstep(0.24, 0.50, _zeit)
	var druck: float = smoothstep(0.01, 0.14, _zeit) * (1.0 - smoothstep(0.14, 0.41, _zeit))
	var zug: float = smoothstep(0.28, 0.50, _zeit)
	_becken(Vector3(0.041 * druck, -0.012 * auf - 0.021 * druck, 0.080 * auf + 0.052 * druck + 0.026 * zug))
	_kippe(11, 0.10 * auf + 0.115 * druck - 0.04 * zug, -0.11 * druck, -0.095 * druck)
	_kippe(38, -0.104 * auf - 0.138 * druck, 0.086 * druck, 0.074 * druck)
	_kippe(39, -0.06 * zug, 0.04 * druck, 0.0)
	_kippe(42, 0.075 + 0.13 * zug, 0.0, -0.322 - 0.132 * druck)
	_kippe(15, 0.11 * sin(PI * _zeit / 0.50) + 0.13 * zug, 0.0, 0.068 + 0.26 * druck + 0.115 * zug)


# Die sichtbare Pose und ihre Geschwindigkeit übernehmen, auch wenn eine Blende unterbrochen wird.
func _uebergang() -> void:
	if _dauer == 0.0 or _zeit > _dauer * 1.35:
		return
	var folge: float = 0.037 if _gespielte_rolle != "angriff" and _gespielte_rolle != "erholen" else 0.019
	var vorlauf: float = folge * (1.0 - exp(-_zeit / folge)) / _takt
	for j: int in GLIEDER.size():
		var k: int = GLIEDER[j]
		var blendzeit: float = _dauer
		if k in [14, 15, 16, 17, 41, 42, 43, 44]:
			blendzeit *= 1.08 if k < 38 else 1.18
			if _gespielte_rolle == "erholen":
				blendzeit *= 1.08
		elif k in [38, 39]:
			blendzeit *= 1.09
		elif k in [1, 2, 3, 4, 6, 7, 8, 9] and _gespielte_rolle == "erholen":
			blendzeit *= 0.79
		if _gespielte_rolle == "hieb":
			blendzeit = minf(blendzeit, 0.18)
		var anteil: float = smoothstep(0.0, blendzeit, _zeit)
		var alt: Transform3D = _vor_start[j]
		var sprung: float = alt.basis.get_rotation_quaternion().angle_to(_startpose[j].basis.get_rotation_quaternion())
		var faktor: float = minf(vorlauf, 0.21 / maxf(0.001, sprung))
		var fort := alt.interpolate_with(_startpose[j], 1.0 + faktor)
		fort.origin = _startpose[j].origin + (_startpose[j].origin - alt.origin).limit_length(0.029) * vorlauf
		skelett.set_bone_pose(k, fort.interpolate_with(skelett.get_bone_pose(k), anteil))


func _nach_dem_clip() -> void:
	if _gespielte_rolle.is_empty() or _wechselt_clip:
		return

	# Spine besitzt in dieser Bibliothek keine eigene Spur.
	skelett.set_bone_pose(11, _wirbel)
	# Wie die Clips läuft auch das Nachschwingen im Trefferstopp langsamer.
	_takt = knoten.get_physics_process_delta_time()
	if _takt <= 0.0:
		return
	_zeit += _takt
	_spielzeit += _takt
	_seit_angriff += _takt
	_schwungzeit += _takt
	var v: Vector3 = knoten.global_basis.inverse() * (knoten.global_position - _position_alt)
	_position_alt = knoten.global_position
	var vor: float = clampf(v.z, -0.095, 0.095) if _gespielte_rolle == "laufen" else 0.0
	_laufweg += vor
	# Kurze Korrekturschritte erreichen den Oberkörper verzögert.
	_nachlauf = clampf((_nachlauf + vor) * exp(-_takt / 0.062), -0.12, 0.135)
	if _gespielte_rolle == "angriff":
		_nachlauf = 0.0
	if _gespielte_rolle == "stehen" or _gespielte_rolle == "laufen":
		var bereitschaft: float = (1.0 - smoothstep(1.22, 2.1, _seit_angriff))
		_lauern(bereitschaft * (1.0 - smoothstep(0.0, 0.17, _zeit) if _gespielte_rolle == "laufen" else 1.0))
	elif _gespielte_rolle == "erholen":
		_landen()
	elif _gespielte_rolle == "ankuendigen":
		_bremsen()
	elif _gespielte_rolle == "angriff":
		_springen()
	if _gespielte_rolle == "laufen":
		_anlaufen()
	elif _gespielte_rolle == "hieb":
		_schlag(animation.current_animation_position / _hieb_tempo)
	_uebergang()
	var abbau: float = smoothstep(0.09, 0.20, _zeit) if _gespielte_rolle == "laufen" else smoothstep(0.056, 0.178, _zeit)
	_beckenversatz = _nachlauf * (1.0 - abbau)
	_becken(Vector3(0.0, 0.0, -_beckenversatz))
	_fuesse(vor)
	if _gespielte_rolle == "angriff" and schildziel.is_finite():
		# Die Stirn am Schild abfangen. Die gebremste Flugpose geht
		# mitsamt der Beine in das Taumeln oder Landen über.
		var grenze: float = knoten.to_local(schildziel).z - 0.162
		_becken(Vector3.FORWARD * clampf(_pose(39).origin.z - grenze, 0.0, 0.22))
	_merken()


func _sprungfuss(i: int, ziel: Transform3D) -> Transform3D:
	var los: float = smoothstep(0.008 if i == 0 else 0.024, 0.119 if i == 0 else 0.128, _zeit)
	var hoch: Transform3D = ziel
	hoch.origin.z += 0.066 if i == 0 else -0.19
	hoch.origin.y -= 0.073 if i == 0 else 0.19
	var unten: Transform3D = _stand[i]
	unten.origin.z += 0.092 if i == 0 else -0.066
	unten.origin.y += 0.024 if i == 0 else 0.085
	var senken: float = smoothstep(0.143 if i == 0 else 0.174, 0.283 if i == 0 else 0.314, _zeit)
	return _fuesse_beim_wechsel[i].interpolate_with(hoch, los).interpolate_with(unten, senken)


func _erster_schritt(i: int, ziel: Transform3D) -> Transform3D:
	var startfuss: Transform3D = _fuesse_beim_wechsel[i]
	startfuss.origin.z -= _laufweg - _laufstart
	if i == 0:
		var u: float = smoothstep(0.0, 0.117, _zeit)
		var mitte: Transform3D = _stand[i]
		mitte.origin.z = 0.159
		mitte.origin.y += 0.064 * sin(PI * u)
		if _stand_links:
			startfuss = startfuss.interpolate_with(mitte, smoothstep(0.04, 0.125, _zeit))
		else:
			startfuss.origin.z += minf(_laufweg - _laufstart, 0.46) * (0.65 + 0.35 * u)
			startfuss = startfuss.interpolate_with(mitte, u)
			startfuss.origin.y += 0.036 * sin(PI * minf(1.0, _zeit / 0.083))
		ziel = startfuss.interpolate_with(ziel, smoothstep(0.088, 0.146, _zeit))
	else:
		# Bis zum Abrollen bleibt der hintere Fuß im Raum verankert.
		var u: float = smoothstep(0.053, 0.120, _zeit)
		var schub: float = smoothstep(0.054, 0.121, _zeit)
		startfuss.origin.y += 0.15 * u
		startfuss.origin.z += maxf(0.0, _laufweg - _laufstart - 0.160) * schub
		startfuss.basis = Basis(Vector3.RIGHT, 0.32 * u) * startfuss.basis
		ziel = startfuss.interpolate_with(ziel, smoothstep(0.053, 0.151, _zeit))
	return ziel


func _umsetzen(i: int, ziel: Transform3D) -> Transform3D:
	var in_haltung: float = 1.0 - smoothstep(1.22, 2.1, _seit_angriff)
	var halt := _stand[i]
	if _gespielte_rolle == "ankuendigen":
		halt = ziel
		halt.origin = Vector3(0.18, 0.099, 0.06) if i == 0 else Vector3(-0.16, 0.172, -0.288)
	elif _gespielte_rolle == "hieb":
		halt.origin += Vector3(0.092, 0.0, 0.030) if i == 0 else Vector3(-0.016, 0.0, 0.008)
		if i == 1:
			var abrollen: float = smoothstep(0.20, 0.35, _zeit) * (1.0 - smoothstep(0.42, 0.60, _zeit))
			halt.origin.y += 0.033 * abrollen
			halt.basis = Basis(Vector3.RIGHT, 0.32 * abrollen) * halt.basis
	else:
		halt.origin += (Vector3(0.034, 0.0, 0.042) if i == 0 else Vector3(0.009, 0.0, -0.032)) * in_haltung
	var von: Transform3D = _fuesse_beim_wechsel[i]
	var strecke: float = von.origin.distance_to(halt.origin)
	var pause: float = 0.0
	if i != _erster_fuss and von.origin.y <= 0.145:
		pause = 0.075 if _gespielte_rolle == "hieb" else 0.094
	var kurz: bool = _vorher == "laufen" and _laufweg - _laufstart < 0.33 and _gespielte_rolle in ["stehen", "hieb"]
	var landung: float = 0.121 if von.origin.y > 0.145 or _gespielte_rolle == "hieb" else 0.164
	if kurz:
		if not _stand_links:
			pause = 0.052 if i == 1 else 0.0
		else:
			pause = 0.133 if i == 0 else 0.0
		if i == 0 and not _stand_links:
			landung = 0.065
			strecke = 0.0
		elif i == 1:
			landung = 0.116
	var anteil: float = smoothstep(pause, pause + landung, _zeit)
	ziel = von.interpolate_with(halt, anteil)
	ziel.origin.y += minf(0.072, strecke * 0.32) * sin(PI * anteil)
	if _gespielte_rolle == "hieb" and _schrittweite >= 0.001:
		return _ausfallschritt(i, ziel, animation.current_animation_position / _hieb_tempo)
	return ziel


func _ausfallschritt(i: int, normal: Transform3D, t: float) -> Transform3D:
	# Die hintere Ferse hebt ab, der Ballen bleibt stehen.
	if i == 0:
		var rolle: float = smoothstep(0.186, 0.301, t) * (1.0 - smoothstep(0.370, 0.515, t)) * _ausfallgewicht
		var neigung := Basis(Vector3.RIGHT, 0.52 * rolle)
		var zehe := Vector3(0.025, -0.068, 0.154)
		normal.origin += zehe - neigung * zehe + Vector3.UP * 0.009 * rolle
		normal.basis = neigung * normal.basis
		return normal
	# Der rechte Fuß fängt die Last vor dem Kontakt ab.
	var schritt: float = smoothstep(0.075, 0.271, t)
	var zurueck: float = smoothstep(0.382, 0.59, t)
	var antritt: float = schritt * (1.0 - zurueck)
	var hoehe: float = 0.118 * sin(PI * schritt) + 0.082 * sin(PI * zurueck)
	var drehung: float = 0.30 * sin(TAU * schritt) - 0.21 * sin(TAU * zurueck)
	var landung: Transform3D = _stand[i]
	landung.origin = Vector3(-0.169 + _seitversatz * 0.35, 0.089, 0.096 + _schrittweite)
	landung.basis = Basis(Vector3.UP, 0.245) * landung.basis
	normal = normal.interpolate_with(landung, antritt * minf(1.0, _schrittweite / 0.173))
	normal.basis = Basis(Vector3.RIGHT, drehung * _ausfallgewicht) * normal.basis
	normal.origin.y += hoehe * _ausfallgewicht
	return normal


func _fuesse(vor: float) -> void:
	for i: int in 2:
		var k: int = BEINE[i]
		var ziel := _pose(k)
		if _gespielte_rolle == "angriff":
			ziel = _sprungfuss(i, ziel)
		elif _gespielte_rolle == "erholen":
			var halt := _stand[i]
			halt.origin += Vector3(0.034, 0.0, 0.042) if i == 0 else Vector3(0.009, 0.0, -0.032)
			var aufsetzen: float = smoothstep(-0.012, 0.081 if i == 0 else 0.108, _zeit)
			ziel = _fuesse_beim_wechsel[i].interpolate_with(halt, aufsetzen)
		elif _gespielte_rolle == "laufen":
			ziel = _erster_schritt(i, ziel)
			# Im Kontakt wandert der Vorfuß mit der tatsächlichen Laufgeschwindigkeit zurück.
			var clipzeit: float = animation.current_animation_position
			var abstand: float = clipzeit - (0.066667 if i == 0 else 0.40)
			var bodenzeit: float = smoothstep(-0.072, -0.037, abstand) * (1.0 - smoothstep(0.078, 0.125, abstand))
			var zeh: Vector3 = ziel * (_pose(k).affine_inverse() * _pose(k + 1).origin)
			var tritt: Vector3 = Vector3(0.137 if i == 0 else -0.125, 0.028, (-0.010 if i == 0 else 0.193) - abstand * vor / _takt)
			ziel.origin += (tritt - zeh).limit_length(0.103) * bodenzeit
			if _zeit > 0.167 and bodenzeit == 0.0 and _pose(k + 1).origin.y > 0.03 and ziel.origin.y > 0.10:
				continue
			ziel.origin.y = maxf(0.098, ziel.origin.y)
		elif _gespielte_rolle == "tod" or _fuesse_beim_wechsel.is_empty():
			continue
		else:
			ziel = _umsetzen(i, ziel)
		var roh := _pose(k)
		var zehe: Vector3 = ziel * (roh.affine_inverse() * _pose(k + 1).origin)
		var spitze: Vector3 = ziel * (roh.affine_inverse() * _pose(k + 2).origin)
		ziel.origin.y += maxf(0.0, 0.028 - minf(zehe.y, spitze.y))
		var pol: Vector3 = Vector3.ZERO
		if _gespielte_rolle not in ["angriff", "laufen", "ankuendigen"]:
			var a: Vector3 = _pose(k - 2).origin
			var b: Vector3 = _pose(k - 1).origin
			var achse: Vector3 = (b - a).slide((roh.origin - a).normalized()).normalized()
			var anteil: float = smoothstep(0.02, 0.13, _zeit)
			pol = achse.lerp(Vector3(0.57 if i == 0 else -0.73, 0.0, 1.0).normalized(), anteil)
		_glied_ausrichten(k, ziel, pol)
	for i: int in 2:
		_fuesse_aktuell[i] = _pose(BEINE[i])
