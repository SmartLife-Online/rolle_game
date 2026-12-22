class_name Schadenspose
extends KoerperAnimation
## Zusatzbewegung nach dem Mixer. Der Treffer verändert nur die sichtbare Pose.
## Beim Tod bleiben Ort und Maßstab unverändert. Alle Ziele in Modellmetern.

var _art: Gegner.Art
var _zeit: float = INF
var _dauer: float
var _kraft: float
var _stolpert: bool
var _richtung: Vector3
var _ausgang: Array[Transform3D] = []
var _ohne_impuls: Dictionary[int, Transform3D] = {}
var _huefte: Vector3
var _kopf: int
var _brust: int
var _haende: Array[int]
var _fuesse: Array[int]
var _stuetzen: Dictionary[int, Transform3D] = {}
var _im_sprung: bool
var _im_sturz: bool
var _sohlen: Array[PackedVector4Array]
var _schwung: Vector3
var _kontakt: Array[PackedVector4Array] = []
var _bodenluft: Array[float] = []
var _weg: float
var _gegner: Gegner
var _brecher: BrecherAnimation
var _waechter: GlutwaechterAnimation
var _griff: Array[Transform3D] = []
var _griffzeit: float = INF
var _vorrolle: String


func _init(gegner: Gegner) -> void:
	var basis: Figur.Exemplar = gegner.figur
	_art = gegner.art
	_gegner = gegner
	_brecher = basis as BrecherAnimation
	_waechter = basis as GlutwaechterAnimation
	_figur = basis._figur
	knoten = basis.knoten
	skelett = basis.skelett
	animation = basis.animation
	_brust = skelett.find_bone("Chest")
	_kopf = skelett.find_bone("Head")
	for seite: String in ["Left", "Right"]:
		_haende.append(skelett.find_bone(seite + "Hand"))
		_fuesse.append(skelett.find_bone(seite + "Foot"))
	# Vor dem ersten Treffer vorbereiten. Alle Exemplare derselben Vorlage
	# teilen sich die Bindungen, die Pose bleibt je Figur unabhängig.
	if _art == Gegner.Art.IMP and gegner._imp_haut != null:
		_sohlen = _figur.sohlen(gegner._imp_haut, skelett, _fuesse)
	elif _art == Gegner.Art.HEXER:
		var netz := skelett.get_node_or_null("Glutkrone") as MeshInstance3D
		if netz == null or netz.skin == null or netz.mesh == null:
			push_error("Dem Hexer fehlt das Glutkrone-Netz mit Skin für die Fallpose.")
		else:
			_sohlen = _figur.sohlen(netz, skelett, _fuesse)
	animation.mixer_applied.connect(_nach_dem_mischer)


func treffen(richtung: Vector3, kraft: float, taumeln: bool, stirbt: bool, sprung: bool) -> void:
	_richtung = knoten.global_basis.inverse() * richtung
	_richtung.y = 0.0
	_richtung = Vector3.FORWARD if _richtung.is_zero_approx() else _richtung.normalized()
	_kraft = kraft
	_stolpert = taumeln
	_im_sprung = sprung
	_zeit = 0.0
	_dauer = [0.24, 0.39, 0.32, 0.45][_art] * (1.0 if taumeln else 0.68)
	if _brecher != null and taumeln:
		_dauer = 0.67
		_vorrolle = _brecher._gespielte_rolle
		_griffzeit = INF
	if (stirbt and _waechter == null and _brecher == null) or (not stirbt and taumeln):
		_ausgang.resize(skelett.get_bone_count())
		for k: int in _ausgang.size():
			_ausgang[k] = skelett.get_bone_pose(k)
	if not stirbt:
		return
	_im_sturz = true
	_ohne_impuls.clear()
	# Die eigenen Fallposen brauchen den laufenden Mischer ab dem Treffer.
	if _art == Gegner.Art.GLUTWAECHTER or _brecher != null:
		return
	_huefte = _pose(0).origin
	if _art == Gegner.Art.IMP:
		if _gegner._imp_haut == null:
			return
		for i: int in 2:
			_kontakt.append(_stuetzpunkte(i))
			_bodenluft.append(_sohlenhoehe(i))
		for k: int in [0, 11, 12, 13, 38, 39]:
			_stuetzen[k] = _pose(k)
		var platz := _gegner.position.distance_to(_gegner.probe.held.position) - _huefte.z - 0.91
		var schwung := 0.535 if sprung else (0.212 if _figur.clips["laufen"] == animation.current_animation else 0.083)
		if sprung:
			schwung -= 0.09 * (1.0 - smoothstep(0.0, 0.1, minf(_bodenluft[0], _bodenluft[1])))
		_weg = clampf(platz, 0.0, schwung)
	elif _art == Gegner.Art.HEXER:
		if _sohlen.is_empty():
			return
		for i: int in 2:
			_kontakt.append(_sohlen[i])
			_bodenluft.append(_sohlenhoehe(i))
		for k: int in [0, 11, 12, 13, 38, 39]:
			_stuetzen[k] = _pose(k)
		_schwung = knoten.global_basis.inverse() * _gegner.get_real_velocity()
		_schwung.y = 0.0
		_vorrolle = animation.current_animation
	for k: int in _fuesse + _haende:
		_stuetzen[k] = _pose(k)


## Einige Spuren wie die Wirbelsäule haben im Grundclip keine Schlüssel.
## Vor dem nächsten Mischen deren unversetzte Haltung wiederherstellen.
func vor_dem_mischer(delta: float) -> void:
	if _im_sturz:
		return
	_zeit += delta
	if _brecher != null and _stolpert and _zeit < _dauer and _brecher._gespielte_rolle != "hieb":
		_griff.clear()
		for k: int in skelett.get_bone_count():
			_griff.append(skelett.get_bone_pose(k))
	for k: int in _ohne_impuls:
		skelett.set_bone_pose(k, _ohne_impuls[k])
	_ohne_impuls.clear()


func _nach_dem_mischer() -> void:
	if _im_sturz:
		return
	if _brecher != null and _stolpert and (_zeit < _dauer or (is_finite(_griffzeit) and _zeit - _griffzeit < 0.17)):
		_felslast()
	if _brecher != null:
		_brecher.bodenkontakt()
	if _zeit >= _dauer:
		return
	var t := _zeit / _dauer
	var frueh := 0.21 if _art == Gegner.Art.IMP else 0.31
	var impuls := _kraft * smoothstep(0.0, frueh, t) * (1.0 - smoothstep(frueh, 0.94, t))
	var folge := _kraft * smoothstep(0.075, frueh + 0.15, t) * (1.0 - smoothstep(frueh + 0.15, 1.0, t))
	var seite := _richtung.x
	var hinten := _richtung.z
	var dreh := 0.73 * seite + 0.27 * hinten
	if _waechter != null or _brecher != null:
		for k: int in _haende:
			if _stuetzlast(k) > 0.0:
				_stuetzen[k] = _pose(k)
	# Beim Taumeln kommt der Rumpf zunächst aus der getroffenen Haltung.
	# Kleinere Treffer lassen den laufenden Schritt und das Ausholen weiterlaufen.
	for k: int in [_brust, _kopf, _haende[0] - 2, _haende[1] - 2]:
		var basis := skelett.get_bone_pose(k)
		if not _ohne_impuls.has(k):
			_ohne_impuls[k] = basis
		if _stolpert and _brecher == null:
			skelett.set_bone_pose(k, _ausgang[k].interpolate_with(basis, smoothstep(0.0, 0.53, t)))
	match _art:
		Gegner.Art.IMP:
			_kippe(_brust, 0.43 * hinten * impuls + 0.21 * folge, -0.38 * dreh * impuls, -0.51 * seite * impuls)
			_kippe(_kopf, -0.21 * impuls + 0.36 * folge, 0.39 * dreh * folge, -0.19 * seite * folge)
		Gegner.Art.BRECHER:
			_kippe(_brust, 0.245 * hinten * impuls + 0.117 * folge, -0.23 * dreh * impuls, -0.26 * seite * impuls)
			_kippe(_kopf, 0.155 * hinten * folge, 0.13 * dreh * folge, -0.096 * seite * folge)
		Gegner.Art.HEXER:
			_kippe(_brust, 0.34 * hinten * impuls, 0.52 * dreh * impuls, -0.46 * seite * impuls)
			_kippe(_kopf, -0.18 * impuls + 0.36 * folge, -0.33 * dreh * folge, -0.21 * seite * folge)
		Gegner.Art.GLUTWAECHTER:
			_kippe(_brust, 0.21 * hinten * impuls, 0.22 * dreh * impuls, -0.23 * seite * impuls)
			_kippe(_kopf, 0.14 * hinten * folge, -0.11 * dreh * folge, -0.16 * seite * folge)
	for i: int in 2:
		var s := 1.0 if i == 0 else -1.0
		var lose: float = [0.41, 0.19, 0.52, 0.21][_art]
		var arm := (folge - 0.61 * impuls) * lose * (1.0 - 0.52 * s * seite)
		_kippe(_haende[i] - 2, arm * hinten, arm * s * 0.62, arm * s)
		var k := _haende[i]
		var last := _stuetzlast(k)
		if last > 0.0:
			var ziel := _pose(k).interpolate_with(_stuetzen[k], last)
			var pol := Vector3(0.74 * s, 0.015, -0.86) if _brecher != null else Vector3(s, -0.11, -0.82)
			_glied_ausrichten(k, ziel, pol)


func _stuetzlast(k: int) -> float:
	if _brecher != null:
		return _brecher.stuetzlast()
	if _waechter != null:
		return _waechter.stuetzlast(k)
	return 0.0


## Der alte Trefferclip ist vor Ende des Taumelns aus. Die Masse
## schwingt auch über diese letzten Takte weiter in die Deckung.
func ausklingen() -> void:
	if _brecher != null and _stolpert and not animation.is_playing() and _zeit < _dauer:
		_nach_dem_mischer()


func _felslast() -> void:
	var rolle := _brecher._gespielte_rolle
	if rolle == "hieb" and _vorrolle != rolle and not _griff.is_empty():
		_griffzeit = _zeit
	_vorrolle = rolle
	var weiter := rolle == "hieb" and is_finite(_griffzeit)
	var w := smoothstep(0.0, 0.17, _zeit - _griffzeit) if weiter else smoothstep(0.0, 0.198, _zeit)
	if w < 1.0:
		var vorher := _griff if weiter else _ausgang
		for k: int in vorher.size():
			var neu := skelett.get_bone_pose(k)
			_ohne_impuls[k] = neu
			skelett.set_bone_pose(k, vorher[k].interpolate_with(neu, w))
	if rolle == "treffer":
		if not _ohne_impuls.has(_brust):
			_ohne_impuls[_brust] = skelett.get_bone_pose(_brust)
		var gewicht := smoothstep(0.21, 0.51, _zeit) * (1.0 - smoothstep(0.51, 0.66, _zeit))
		_kippe(_brust, 0.114 * gewicht, 0.06 * gewicht, 0.0)


## Über die ganze sichtbare Restzeit aus derselben Ausgangspose lösen.
func fallen(t: float) -> void:
	# Ohne das Netz zur Bestimmung der Sohle läuft der Grundclip weiter.
	if _kontakt.is_empty():
		return
	for k: int in _ausgang.size():
		skelett.set_bone_pose(k, _ausgang[k])
	if _art == Gegner.Art.IMP:
		_imp_fallen(t)
		return
	_hexer_fallen(t)


## Die Beine geben unter dem Treffer nach. Krone und Zauberarm folgen
## dem absinkenden Brustkorb mit verschieden langer Verzögerung.
func _hexer_fallen(t: float) -> void:
	var quer := _richtung.x
	var seite := quer if absf(quer) > 0.26 else -0.46
	var stoss := sin(PI * smoothstep(0.0, 0.36, t))
	var sinken := smoothstep(0.034, 0.535, t)
	var kippen := smoothstep(0.117, 0.59, t)
	var nach := smoothstep(0.212, 0.62, t)
	var links := _stuetzen[_fuesse[0]].origin
	var rechts := _stuetzen[_fuesse[1]].origin
	var ziel := links.lerp(rechts, 0.5)
	ziel.z -= 0.128 + 0.26 * absf(links.z - rechts.z)
	ziel.x += 0.041 * seite
	ziel.y = 0.561
	var ort := _huefte.lerp(ziel, sinken)
	ort += (_richtung * 0.048 + _schwung * 0.023) * stoss
	ort.y -= 0.027 * smoothstep(0.38, 0.586, t) - 0.018 * smoothstep(0.586, 0.733, t)
	_becken(ort - _huefte)
	_neigen(0, Vector3(0.26, 0.19 * seite, -0.045 * seite), sinken)
	_neigen(11, Vector3(0.66, 0.26 * seite, -0.24 * seite), sinken)
	_neigen(12, Vector3(0.94, 0.41 * seite, -0.38 * seite), kippen)
	_kippe(_brust, -0.204 * stoss, (0.18 + 0.25 * quer) * stoss, -0.29 * quer * stoss)
	_neigen(13, Vector3(1.21, 0.61 * seite, -0.39 * seite), kippen)
	_neigen(38, Vector3(1.39, 0.59 * seite, -0.26 * seite), nach)
	_neigen(39, Vector3(1.65, 0.49 * seite, -0.31 * seite), nach)
	_kippe(_kopf, -0.17 * sin(PI * smoothstep(0.055, 0.41, t)), 0.0, 0.13 * seite * stoss)
	for i: int in 2:
		_hexer_bein(i, t, sinken)
		_hexer_arm(i, t, ziel, seite)


func _hexer_bein(i: int, t: float, sinken: float) -> void:
	var k := _fuesse[i]
	var s := 1.0 if i == 0 else -1.0
	var fuss := _stuetzen[k]
	var luft := _bodenluft[i]
	var frei := smoothstep(0.012, 0.09, luft)
	var setzen := smoothstep(0.0, clampf(0.14 + luft, 0.08, 0.38), t)
	fuss.origin.z += (_schwung.z * 0.027 - 0.26 * (fuss.origin.z - _huefte.z)) * frei * setzen
	fuss.origin.x += 0.068 * s * frei * setzen
	var auf := Basis(Quaternion(fuss.basis.z.normalized(), Vector3.UP))
	fuss.basis = Basis.IDENTITY.slerp(auf, setzen * frei) * fuss.basis
	var knie := Vector3((0.49 + 0.29 * sinken) * s, 0.99 * sinken, 1.0)
	var pol := _pol(k, knie, smoothstep(0.0, 0.25, t))
	# Bei engem Stand darf das Knie nicht über den hinteren Fuß nach unten
	# durchschlagen. Den Oberschenkel stattdessen nach außen führen.
	var achse := (fuss.origin - _pose(k - 2).origin).normalized()
	var oben := Vector3.UP.slide(achse).normalized()
	pol = pol.slide(achse)
	pol += oben * maxf(0.0, -pol.dot(oben)) * smoothstep(0.0, 0.235, t)
	var rest := maxf(0.0016, lerpf(luft, 0.0016, setzen))
	fuss.origin.y += rest - luft
	_glied_ausrichten(k, fuss, pol)
	var korrektur := rest - _sohlenhoehe(i)
	if absf(korrektur) > 0.00024:
		fuss.origin.y += korrektur
		_glied_ausrichten(k, fuss, pol)


func _hexer_arm(i: int, t: float, ziel: Vector3, seite: float) -> void:
	var k := _haende[i]
	var s := 1.0 if i == 0 else -1.0
	var hand := _stuetzen[k]
	var feuer := i == 0 and hand.origin.y > _huefte.y + 0.29
	var senken := smoothstep(0.166 if feuer else 0.042, 0.655 if feuer else (0.583 if i == 0 else 0.514), t)
	var bogen := sin(PI * senken)
	var ort := ziel + Vector3(0.355 * s + 0.15 * seite, 0.0, 0.61 if i == 0 else 0.45)
	ort.y = 0.223 if i == 0 else 0.267
	hand.origin = hand.origin.lerp(ort, senken)
	hand.origin += Vector3(0.12 * s, 0.044, 0.085) * bogen
	if feuer:
		hand.origin += Vector3(0.034, 0.083, -0.09) * sin(PI * smoothstep(0.0, 0.435, t))
	elif i == 1 and _vorrolle == _figur.clips["hieb"]:
		hand.origin += Vector3(0.119, -0.033, -0.042) * sin(PI * smoothstep(0.0, 0.315, t))
	var los := Basis.from_euler(Vector3(0.80, -0.38 * s, 0.0)) * Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)
	hand.basis = hand.basis.orthonormalized().slerp(los, smoothstep(0.077, 0.56, t))
	_glied_ausrichten(k, hand, _pol(k, Vector3(0.95 * s, -0.43, -0.77), senken))


func _pol(k: int, ziel: Vector3, gewicht: float) -> Vector3:
	var start := _pose(k - 2).origin
	var achse := (_pose(k).origin - start).normalized()
	var bogen := (_pose(k - 1).origin - start).slide(achse)
	return bogen.normalized().lerp(ziel.normalized(), gewicht)


## Der Imp bricht aus dem letzten Schritt zur Seite weg. Im Flug trägt ihn
## sein Schwung weiter, am Schild bleibt nur der Platz bis zum Helden.
func _imp_fallen(t: float) -> void:
	var s := signf(_richtung.x)
	if absf(_richtung.x) < 0.22:
		s = 1.0 if _stuetzen[17].origin.z > _stuetzen[44].origin.z else -1.0
	var quer := absf(_richtung.x)
	var sprung := _im_sprung and _weg > 0.16
	var sturz := smoothstep(0.033, 0.523 if sprung else 0.453, t)
	var stoss := sin(PI * smoothstep(0.0, 0.36, t))
	var vor := 1.0 - pow(1.0 - minf(t / 0.77, 1.0), 2.4)
	# Die erste Klaue fängt den Fall nur kurz ab. Danach knickt der
	# Stützarm ein, die Schulter dreht über ihn hinweg und der Kopf folgt.
	var druck := smoothstep(0.36 if sprung else 0.31, 0.558, t)
	var nach := smoothstep(0.15, 0.545, t)
	var ziel := _huefte + Vector3(s * (0.088 + 0.128 * quer), 0.0, _weg)
	ziel.y = 0.223
	var ort := _huefte.lerp(ziel, sturz)
	ort.z = _huefte.z + _weg * vor - (0.008 if sprung else 0.049) * stoss
	ort.x += 0.036 * _richtung.x * stoss + s * 0.027 * druck
	ort.y += 0.012 * stoss - 0.049 * druck + 0.014 * smoothstep(0.57, 0.75, t)
	_becken(ort - _huefte)
	var rollen := s * (0.47 + 0.35 * quer) * druck
	_neigen(0, Vector3(0.76, s * 0.08, -s * 0.26), smoothstep(0.055, 0.54, t))
	_neigen(11, Vector3(1.35, s * (0.1 + 0.22 * quer), -s * 0.24), smoothstep(0.035, 0.49, t))
	_neigen(12, Vector3(1.78, s * (0.11 + 0.21 * quer), -s * 0.13), smoothstep(0.042, 0.50, t))
	_kippe(_brust, -0.162 * stoss, s * 0.14 * stoss, -s * (0.091 + 0.23 * quer) * stoss - rollen * 0.65)
	_neigen(13, Vector3(2.04, s * (0.135 + 0.28 * quer), -s * 0.12), smoothstep(0.06, 0.523, t))
	_kippe(13, 0.0, 0.0, -rollen)
	_neigen(38, Vector3(1.96, s * (0.18 + 0.26 * quer), -s * 0.15), nach)
	_neigen(39, Vector3(1.83, s * (0.24 + 0.30 * quer), -s * 0.14), nach)
	_kippe(_kopf, -0.142 * sin(PI * smoothstep(0.10, 0.52, t)), 0.0, -rollen * 0.84)
	for i: int in 2:
		var seite := 1.0 if i == 0 else -1.0
		_imp_bein(i, t, sturz)
		_imp_klaue(_haende[i], seite, t, seite == s, ziel, quer)


func _neigen(k: int, winkel: Vector3, anteil: float) -> void:
	var start := _stuetzen[k].basis.orthonormalized()
	_drehe(k, start.slerp(Basis.from_euler(winkel), anteil))


## Ein belasteter Fuß bleibt in der Ebene stehen. Das freie Bein
## zieht unter der Hüfte durch und setzt seine Zehen nach dem anderen auf.
func _imp_bein(i: int, t: float, sturz: float) -> void:
	var k := _fuesse[i]
	var s := 1.0 if i == 0 else -1.0
	var fuss := _stuetzen[k]
	var luft := _bodenluft[i]
	var gewicht := smoothstep(0.0, clampf(0.145 + luft * 0.94, 0.065, 0.465), t)
	var frei := smoothstep(0.023, 0.13, luft)
	# Der vorgestreckte Fuß zieht vor dem Aufsetzen unter den Körper.
	# Sonst liegen Oberschenkel und Fuß fast auf derselben Achse.
	var einziehen := smoothstep(0.055, 0.110, luft) * smoothstep(-0.02, 0.082, fuss.origin.z - _huefte.z - _weg)
	fuss.origin.z += (_weg * 0.70 - 0.082 - 0.145 * einziehen) * frei * gewicht
	fuss.origin.x += 0.074 * s * frei * gewicht
	# Steht der Fuß noch vor der Hüfte, weicht das Knie seitlich aus.
	var vorn := smoothstep(-0.112, 0.032, fuss.origin.z - _huefte.z - _weg) * sturz
	var knie := Vector3((0.94 + vorn) * s, 0.13 * vorn, 1.45 - 1.31 * vorn)
	var pol := _pol(k, knie, smoothstep(0.0, 0.35, t))
	var rest := maxf(0.0016, lerpf(luft, 0.0016, gewicht))
	fuss.origin.y += rest - luft
	var achse := (fuss.origin - _pose(k - 2).origin).normalized()
	var oben := Vector3.UP.slide(achse).normalized()
	pol = pol.slide(achse)
	pol += oben * maxf(0.0, -pol.dot(oben)) * smoothstep(0.6, 0.95, sturz)
	_glied_ausrichten(k, fuss, pol)
	var korrektur := rest - _sohlenhoehe(i)
	if absf(korrektur) > 0.00024:
		fuss.origin.y += korrektur
		_glied_ausrichten(k, fuss, pol)


func _imp_klaue(k: int, s: float, t: float, zuerst: bool, ziel: Vector3, quer: float) -> void:
	var hand := _stuetzen[k]
	var greifen := smoothstep(0.024 if zuerst else 0.088, 0.367 if zuerst else 0.56 + 0.082 * quer, t)
	var bogen := sin(PI * greifen)
	var aus := Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)
	var dreh := Basis.from_euler(Vector3(0.17, (0.49 if zuerst else 0.21) * s, 0.0)) * aus
	hand.basis = hand.basis.orthonormalized().slerp(dreh, greifen)
	var ort := ziel + Vector3(0.263 * s, 0.0, 0.34)
	if not zuerst:
		ort = ziel + Vector3(s * (0.21 + 0.10 * quer), 0.0, 0.480 - 0.19 * quer)
	ort.y = 0.117
	hand.origin = hand.origin.lerp(ort, greifen)
	hand.origin += Vector3(0.048 * s, 0.012, 0.028) * bogen
	if not zuerst:
		hand.origin += Vector3(s * (0.065 + 0.075 * quer), 0.073 + 0.082 * quer, -0.05 * quer) * bogen
	var finger := hand.basis * Vector3(-0.011 * s, 0.191, 0.084)
	var spitze := hand.basis * Vector3(0.051 * s, 0.197, 0.078)
	hand.origin.y = maxf(hand.origin.y, 0.003 - minf(finger.y, spitze.y))
	var pol := Vector3(0.92 * s, 0.16, -0.85)
	_glied_ausrichten(k, hand, _pol(k, pol, greifen))


func _hoehenzeile(k: int) -> Vector4:
	var p := skelett.get_bone_global_pose(k)
	return Vector4(p.basis.x.y, p.basis.y.y, p.basis.z.y, p.origin.y) * _figur.groesse


# Zehen und Vorderfuß bewegen sich beim Fallen nur noch gemeinsam.
# Neben dem tiefsten Punkt genügen alle Punkte mit Einfluss vom Schienbein.
func _stuetzpunkte(i: int) -> PackedVector4Array:
	var k := _fuesse[i]
	var fuss := _hoehenzeile(k)
	var zehen := _hoehenzeile(k + 1)
	var werte := _sohlen[i]
	var punkte := PackedVector4Array()
	var tief := INF
	var index := -1
	for j: int in range(0, werte.size(), 3):
		if werte[j].w > 0.0:
			punkte.append_array(werte.slice(j, j + 3))
		else:
			var y := fuss.dot(werte[j + 1]) + zehen.dot(werte[j + 2])
			if y < tief:
				tief = y
				index = j
	assert(index >= 0)
	punkte.append_array(werte.slice(index, index + 3))
	return punkte


func _sohlenhoehe(i: int) -> float:
	var k := _fuesse[i]
	var bein := _hoehenzeile(k - 1)
	var fuss := _hoehenzeile(k)
	var zehen := _hoehenzeile(k + 1)
	var werte := _kontakt[i]
	var tief := INF
	for j: int in range(0, werte.size(), 3):
		tief = minf(tief, bein.dot(werte[j]) + fuss.dot(werte[j + 1]) + zehen.dot(werte[j + 2]))
	return tief
