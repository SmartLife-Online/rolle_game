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
var _brecher: BrecherAnimation
var _griff: Array[Transform3D] = []
var _griffzeit: float = INF
var _vorrolle: String


func _init(gegner: Gegner) -> void:
	var basis: Figur.Exemplar = gegner.figur
	_art = gegner.art
	_brecher = basis as BrecherAnimation
	_figur = basis._figur
	knoten = basis.knoten
	skelett = basis.skelett
	animation = basis.animation
	_brust = skelett.find_bone("Chest")
	_kopf = skelett.find_bone("Head")
	for seite: String in ["Left", "Right"]:
		_haende.append(skelett.find_bone(seite + "Hand"))
		_fuesse.append(skelett.find_bone(seite + "Foot"))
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
	_ausgang.clear()
	for k: int in skelett.get_bone_count():
		_ausgang.append(skelett.get_bone_pose(k))
	if not stirbt:
		return
	_im_sturz = true
	_ohne_impuls.clear()
	# Die eigenen Fallposen brauchen den laufenden Mischer ab dem Treffer.
	if _art == Gegner.Art.GLUTWAECHTER or _brecher != null:
		return
	_huefte = _pose(0).origin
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
	if _zeit >= _dauer:
		return
	var t := _zeit / _dauer
	var frueh := 0.21 if _art == Gegner.Art.IMP else 0.31
	var impuls := _kraft * smoothstep(0.0, frueh, t) * (1.0 - smoothstep(frueh, 0.94, t))
	var folge := _kraft * smoothstep(0.075, frueh + 0.15, t) * (1.0 - smoothstep(frueh + 0.15, 1.0, t))
	var seite := _richtung.x
	var hinten := _richtung.z
	var dreh := 0.73 * seite + 0.27 * hinten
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
	for k: int in _ausgang.size():
		skelett.set_bone_pose(k, _ausgang[k])
	var seite := -1.0 if _richtung.x < 0.0 else 1.0
	var last: float
	match _art:
		Gegner.Art.IMP:
			last = smoothstep(0.015, 0.55 if _im_sprung else 0.45, t)
			var nach := smoothstep(0.21, 0.66, t)
			var satz := 0.46 if _im_sprung else 0.125
			_becken(Vector3(0.14 * seite * last, (0.167 - _huefte.y) * last + 0.026 * sin(PI * nach), satz * (1.0 - pow(1.0 - t, 3.0))))
			_kippe(0, 0.39 * last, -0.25 * seite * last, -0.58 * seite * last)
			_kippe(_brust, 0.64 * nach, 0.22 * seite * nach, -0.31 * seite * nach)
			_kippe(_kopf, 0.49 * nach, -0.23 * seite * nach, 0.0)
		Gegner.Art.HEXER:
			var zug := sin(PI * smoothstep(0.0, 0.46, t))
			last = smoothstep(0.23, 0.77, t)
			_becken(Vector3(0.106 * seite * last, (0.31 - _huefte.y) * last + 0.038 * zug, -0.13 * last))
			_kippe(0, 0.44 * last, 0.22 * seite * last, 0.14 * last)
			_kippe(_brust, -0.27 * zug + 0.62 * last, 0.29 * seite * last, 0.31 * last)
			_kippe(_kopf, -0.38 * zug + 0.64 * last, -0.16 * last, 0.21 * last)
	for i: int in 2:
		_absetzen(i, t, last)


func _absetzen(i: int, t: float, last: float) -> void:
	var s := 1.0 if i == 0 else -1.0
	var fuss := _stuetzen[_fuesse[i]]
	var hoehe := 0.106 if _art == Gegner.Art.IMP else 0.124
	var gewicht := smoothstep(0.0, 0.47 + 0.06 * s, t)
	fuss.origin.y = lerpf(fuss.origin.y, hoehe, gewicht)
	if _im_sprung:
		fuss.origin.z += 0.24 * gewicht
	var knie := Vector3(0.72 * s, -0.63 * last, 1.0)
	_glied_ausrichten(_fuesse[i], fuss, Vector3.ZERO if t < 0.002 else _pol(_fuesse[i], knie, gewicht))
	var k := _haende[i]
	var hand := _stuetzen[k]
	var ziel: Vector3
	var senken: float
	match _art:
		Gegner.Art.IMP:
			senken = smoothstep(0.04, 0.43 + 0.095 * s, t)
			ziel = Vector3(s * 0.31, 0.092, (0.94 if _im_sprung else 0.56) + 0.115 * s)
		Gegner.Art.HEXER:
			senken = smoothstep(0.18, 0.73 + s * 0.08, t)
			ziel = Vector3(0.32 * s, 0.105, 0.39 + 0.125 * s)
			hand.origin += Vector3(0.14 * s, 0.17, 0.0) * sin(PI * smoothstep(0.0, 0.58, t))
	hand.origin = hand.origin.lerp(ziel, senken)
	_glied_ausrichten(k, hand, _pol(k, Vector3(s, 0.08, -0.61), senken))


func _pol(k: int, ziel: Vector3, gewicht: float) -> Vector3:
	var start := _pose(k - 2).origin
	var achse := (_pose(k).origin - start).normalized()
	var bogen := (_pose(k - 1).origin - start).slide(achse)
	return bogen.normalized().lerp(ziel.normalized(), gewicht)
