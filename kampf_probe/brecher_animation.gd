class_name BrecherAnimation
extends Figur.Exemplar
## Der Brecher bleibt nach dem Hieb kurz in Deckung. Die Rolle des Gegners
## darf schon wieder wechseln, während die Faust noch zurückschwingt.

const RUMPF: Array[String] = [
	"Hips", "Spine", "Chest", "UpperChest", "LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand",
	"Neck", "Head", "RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand", "Unterkiefer",
]
const FUESSE: Array[String] = ["LeftFoot", "RightFoot"]
## Einstieg im Lauf mit dem linken Fuß am Boden, beim Stoppen mit der Faust
## schon auf dem Rückweg. Alle Zeiten sind Sekunden im jeweiligen Clip.
const LAUF_START: float = 0.14
const DECKUNG_NACH_LAUF: float = 0.19

var _im_kampf: bool = false
var _tempo: float
var _rumpf: Array[int] = []
var _fuesse: Array[int] = []
var _stand: Array[Transform3D] = []
var _anker: Array[Transform3D] = []
var _erster_fuss: int
var _loslaufen: bool = false
var _anhalten: bool = false
var _wechsel_aktiv: bool = false
var _versatz: float = 0.0
var _zeit: float = 0.0

## Die letzten beiden sichtbaren Posen liefern die Bewegung vor dem Wechsel.
var _vorletzte: Array[Transform3D] = []
var _letzte: Array[Transform3D] = []
var _startpose: Array[Transform3D] = []
var _auslauf: Array[Transform3D] = []
var _schildziel := Vector3.INF
var _schildrand := Vector3.INF
var _abstand_spitze: float = INF
var _spitzenhoehe: float
var _kontaktzeit: float
var _ausholen: float
var _kontaktpose: Array[Transform3D] = []
var _enge: float


static func skelett_passt(skelett_der_figur: Skeleton3D) -> bool:
	for knochen: String in RUMPF + FUESSE:
		if skelett_der_figur.find_bone(knochen) < 0:
			return false
	for seite: String in ["Left", "Right"]:
		var fuss: int = skelett_der_figur.find_bone(seite + "Foot")
		var knie: int = skelett_der_figur.get_bone_parent(fuss)
		if knie < 0 or skelett_der_figur.get_bone_name(knie) != seite + "LowerLeg":
			return false
		var schenkel: int = skelett_der_figur.get_bone_parent(knie)
		if schenkel < 0 or skelett_der_figur.get_bone_name(schenkel) != seite + "UpperLeg":
			return false
	return true


## Erst im Szenenbaum kann der AnimationPlayer die Standpose auswerten.
func richte_ein(lauftempo: float) -> void:
	_tempo = lauftempo
	for knochen: String in RUMPF:
		_rumpf.append(skelett.find_bone(knochen))
	animation.play(_figur.clips["stehen"], 0.0)
	animation.advance(0.0)
	for name_fuss: String in FUESSE:
		var fuss: int = skelett.find_bone(name_fuss)
		_fuesse.append(fuss)
		_stand.append(_pose(fuss))
	animation.mixer_applied.connect(_nach_der_blende)
	animation.mixer_applied.connect(_schildkontakt)


func hieb_ausrichten(held: Held) -> void:
	_abstand_spitze = INF
	if held.rolle() != "stehen":
		return
	var spitze: Vector3 = held.schwertspitze()
	if spitze.is_finite():
		var ort: Vector3 = knoten.to_local(spitze)
		# Auf Höhe des ausgestellten Arms liegt die Spitze etwa
		# 90 cm links der Mitte. Seitlicher Abstand entschärft den Hieb.
		if ort.x > 0.0 and ort.z > -0.3:
			_abstand_spitze = ort.z + absf(ort.x - 0.90)


func faust_abfangen(ziel: Vector3, held: Held, zeit: float, ausholen: float) -> void:
	if ziel.is_finite() and _abstand_spitze < 0.81:
		_spitzenhoehe = held.schwertspitze().y - knoten.global_position.y
	_schildziel = ziel
	_schildrand = held.schildrand()
	_kontaktzeit = zeit - ausholen
	_ausholen = ausholen


## Die freie Faust weicht der Klinge nach außen aus. Beim Rechtshieb
## kommt der Ellbogen weiter vor und braucht auch auf mehr Abstand Platz.
func _klinge_meiden() -> void:
	var t: float = animation.current_animation_position
	var eng: float = 1.0 - smoothstep(0.0, 0.38, _abstand_spitze)
	var beginn: float = smoothstep(-0.05 * eng, 0.083 - 0.067 * eng, t)
	var ausholen: float = beginn * (1.0 - smoothstep(0.39, 0.635, _abstand_spitze))
	var schlagen: float = 1.0 - smoothstep(0.34, 0.81, _abstand_spitze)
	var gewicht: float = lerpf(ausholen, schlagen, smoothstep(0.29, 0.43, t))
	gewicht *= 1.0 - smoothstep(0.50, 0.62, t)
	# Beim Block hebt der Held die Spitze. Die Hand kann schon vor dem
	# Ellbogen in den ursprünglichen Bogen zurückschwingen.
	var hoehe: float = _spitzenhoehe if _schildziel.is_finite() else 0.0
	var oben: float = gewicht * (1.0 - smoothstep(1.34 + 0.10 * eng, 1.72, hoehe))
	var unten: float = gewicht * (1.0 - smoothstep(1.27, 1.72, hoehe))
	if oben <= 0.0 and unten <= 0.0:
		return

	var arm: int = skelett.find_bone("LeftUpperArm")
	var elle: int = skelett.find_bone("LeftLowerArm")
	var schulter := _pose(arm)
	var ellbogen := _pose(elle)
	var hand := _pose(skelett.find_bone("LeftHand"))
	var offen: float = smoothstep(0.09, 0.235, t) * (1.0 - smoothstep(0.33, 0.428, t))
	var aussen: float = 0.27 - 0.16 * eng + (0.27 + 0.12 * eng) * offen - 0.12 * smoothstep(0.43, 0.50, t)
	var ziel := Vector3(aussen, -0.21, -0.32 - 0.085 * eng)
	var richtung: Vector3 = (ellbogen.origin - schulter.origin).normalized()
	_drehen(arm, Basis(Quaternion.IDENTITY.slerp(Quaternion(richtung, ziel.normalized()), oben)) * schulter.basis)
	ziel = Vector3(0.17 + 0.21 * offen + 0.08 * eng, -0.34 + 0.13 * offen, 0.07 - 0.21 * offen - 0.12 * eng)
	richtung = (hand.origin - ellbogen.origin).normalized()
	_drehen(elle, Basis(Quaternion.IDENTITY.slerp(Quaternion(richtung, ziel.normalized()), unten)) * ellbogen.basis)


func _schildkontakt() -> void:
	# Beim Ausholen die freie Faust etwas höher und enger führen,
	# wenn sie an die Kante des noch gesenkten Schilds kommt.
	if _gespielte_rolle == "hieb" and _schildrand.is_finite() and _kontaktzeit < 0.0:
		var links: int = skelett.find_bone("LeftHand")
		var frei := _pose(links)
		var platz: float = 0.59 - frei.origin.distance_to(knoten.to_local(_schildrand))
		if platz > 0.0:
			frei.origin += Vector3(0.55, 0.35, -0.52) * platz * smoothstep(0.0, 0.10, platz)
			_glied_stellen(links, frei)
	if _gespielte_rolle == "hieb" and _abstand_spitze < 0.81:
		_klinge_meiden()
	if not _kontaktpose.is_empty():
		# Aus der gebremsten Faust ins Taumeln, auch wenn Hit_Chest sofort einsetzt.
		var anteil: float = smoothstep(0.0, 0.165, animation.current_animation_position)
		for i: int in _rumpf.size():
			var k: int = _rumpf[i]
			skelett.set_bone_pose(k, _kontaktpose[i].interpolate_with(skelett.get_bone_pose(k), anteil))
		# Die Knöchel federn vor dem restlichen Arm von der Platte ab.
		var dauer: float = lerpf(0.08, 0.115, _enge)
		var abprall: float = sin(PI * smoothstep(0.0, dauer, animation.current_animation_position))
		if abprall > 0.0:
			var hand: int = skelett.find_bone("RightHand")
			var ziel := _pose(hand)
			ziel.origin.z -= lerpf(0.045, 0.12, _enge) * abprall
			_glied_stellen(hand, ziel)
		if anteil >= 1.0:
			_kontaktpose.clear()
	elif _schildziel.is_finite() and _gespielte_rolle == "hieb":
		var gewicht: float = smoothstep(-0.112, -0.034, _kontaktzeit)
		var rueckweg: float = smoothstep(0.0, 0.135, animation.current_animation_position - _ausholen)
		if gewicht > 0.0 and rueckweg < 1.0:
			var hand: int = skelett.find_bone("RightHand")
			var ziel := _pose(hand)
			# Die Knöchel kommen vor der Handwurzel an. Beim Aufrichten
			# der Platte Platz für die noch quer stehende Faust lassen.
			var anflug: float = 0.16 * (1.0 - smoothstep(-0.034, -0.002, _kontaktzeit))
			var halt: Vector3 = knoten.to_local(_schildziel) + Vector3.FORWARD * anflug
			ziel.origin = ziel.origin.lerp(halt, gewicht * (1.0 - rueckweg))
			_glied_stellen(hand, ziel)


func spiele(rolle: String) -> void:
	var in_deckung: bool = animation.current_animation == _figur.clips["deckung"]
	if rolle == _gespielte_rolle:
		if rolle == "stehen" and in_deckung and animation.current_animation_position >= 2.25:
			animation.play(_figur.clips["stehen"], 0.56)
			_im_kampf = false
		return

	var davor: String = _gespielte_rolle
	_kontaktpose.clear()
	if davor == "hieb" and rolle == "treffer" and _schildziel.is_finite():
		# Auf kurze Distanz führt die Schulter beim Taumeln die Faust
		# wieder nach vorn. Den Ellbogen dann weiter und länger einziehen.
		_enge = 1.0 - smoothstep(0.38, 0.73, knoten.to_local(_schildziel).z)
		for k: int in _rumpf:
			_kontaktpose.append(skelett.get_bone_pose(k))
	_schildziel = Vector3.INF
	_schildrand = Vector3.INF
	_anhalten = davor == "laufen" and rolle == "stehen"
	if rolle == "laufen" or _anhalten or (davor == "laufen" and rolle == "hieb"):
		_wechsel_beginnen(rolle == "laufen")
	elif rolle == "hieb" and davor in ["stehen", "erholen"]:
		if _wechsel_aktiv and not _loslaufen:
			# Ein schon begonnener Schritt endet auch bei einem sofortigen Hieb.
			_versatz = _zeit
		else:
			_wechsel_beginnen(false)
			_anker.assign(_stand)
	else:
		_wechsel_aktiv = false

	if rolle in ["hieb", "erholen", "ankuendigen"]:
		_im_kampf = true
	if rolle == "hieb":
		var aus_deckung: bool = in_deckung and animation.current_animation_position > 0.36
		var hieb: String = _figur.clips["folgehieb" if aus_deckung else "hieb"]
		animation.play(hieb, 0.185 if davor == "laufen" else _figur.ueberblenden_je_rolle["hieb"])
	elif rolle == "stehen" and _im_kampf:
		# Hieb und Nachsetzen teilen die ersten 0,2 s der Erholung.
		var deckung: String = _figur.clips["deckung"]
		if davor == "hieb":
			animation.play(deckung, _figur.ueberblenden_je_rolle["deckung"])
		else:
			animation.play(deckung, 0.0 if _anhalten else 0.235)
			animation.seek(0.78 if davor == "erholen" else DECKUNG_NACH_LAUF, false)
	else:
		super.spiele(rolle)
		if rolle == "laufen":
			animation.seek(LAUF_START, false)
		return
	_gespielte_rolle = rolle


## Gelenke in Metern im Raum der Figur.
func _pose(fuss: int) -> Transform3D:
	var pose: Transform3D = skelett.get_bone_global_pose(fuss)
	pose.origin *= _figur.groesse
	return pose


func _wechsel_beginnen(loslaufen: bool) -> void:
	_loslaufen = loslaufen
	_wechsel_aktiv = true
	_versatz = 0.0
	_zeit = 0.0
	_startpose.clear()
	_auslauf.clear()
	var fortsetzen: bool = not _vorletzte.is_empty() and _gespielte_rolle in ["stehen", "erholen", "hieb", "laufen"]
	for i: int in _rumpf.size():
		var pose: Transform3D = skelett.get_bone_pose(_rumpf[i])
		_startpose.append(pose)
		_auslauf.append(_vorletzte[i] if fortsetzen else pose)
	_anker.clear()
	for fuss: int in _fuesse:
		_anker.append(_pose(fuss))
	_erster_fuss = 0 if _anker[0].origin.y > _anker[1].origin.y + 0.04 else 1


func _pose_merken() -> void:
	var frei: Array[Transform3D] = _vorletzte
	_vorletzte = _letzte
	_letzte = frei
	_letzte.clear()
	for knochen: int in _rumpf:
		_letzte.append(skelett.get_bone_pose(knochen))


func _nach_der_blende() -> void:
	if not _wechsel_aktiv:
		_pose_merken()
		return
	var t: float = animation.current_animation_position
	if _loslaufen:
		t -= LAUF_START
	elif animation.current_animation == _figur.clips["deckung"]:
		t -= DECKUNG_NACH_LAUF
	t = maxf(0.0, t) + _versatz
	if t + 0.001 < _zeit:
		_wechsel_aktiv = false
		return
	_zeit = t
	_wechsel_aktiv = t < (0.49 if _loslaufen else 0.34)

	# Die Fußziele des Clips sichern, bevor sich die Hüfte verschiebt.
	var ziele: Array[Transform3D] = [_pose(_fuesse[0]), _pose(_fuesse[1])]
	if (_loslaufen or _anhalten) and t < 0.29:
		var vorlauf: float = 0.055 * (1.0 - exp(-t / 0.055)) * Engine.physics_ticks_per_second
		var gewicht: float = smoothstep(0.04, 0.29, t)
		for i: int in _rumpf.size():
			var knochen: int = _rumpf[i]
			var basis: Transform3D = _auslauf[i].interpolate_with(_startpose[i], 1.0 + vorlauf)
			skelett.set_bone_pose(knochen, basis.interpolate_with(skelett.get_bone_pose(knochen), gewicht))
	_pose_merken()
	for i: int in _fuesse.size():
		var ziel: Transform3D = _schritt(i, ziele[i], t) if _loslaufen else _absetzen(i, t)
		_glied_stellen(_fuesse[i], ziel)


## Das linke Standbein gleicht die Vorwärtsbewegung aus, das rechte holt aus.
func _schritt(i: int, ziel: Transform3D, t: float) -> Transform3D:
	var start: Transform3D = _anker[i]
	start.origin.z -= _tempo * t
	if i == 1:
		start.origin.y += 0.255 * smoothstep(0.0, 0.19, t)
		start.origin.z += 0.44 * smoothstep(0.04, 0.31, t)
	ziel = start.interpolate_with(ziel, smoothstep(0.02, 0.31 if i == 1 else 0.185, t))
	if i == 0:
		ziel.origin.x = lerpf(start.origin.x, ziel.origin.x, smoothstep(0.23, 0.48, t))
	return ziel


## Beim Anhalten setzt der freie Fuß zuerst auf. Der zweite folgt bei Bedarf.
func _absetzen(i: int, t: float) -> Transform3D:
	var start: float = 0.0 if i == _erster_fuss else 0.151
	var anteil: float = smoothstep(start, start + 0.181, t)
	var hoehe: float = minf(0.123, _anker[i].origin.distance_to(_stand[i].origin) * 0.19)
	var ziel: Transform3D = _anker[i].interpolate_with(_stand[i], anteil)
	ziel.origin.y += sin(PI * anteil) * hoehe
	return ziel


## Zweigliedrige inverse Kinematik. Die Beugeseite kommt aus dem Clip,
## das Knie bleibt auch bei einem weit entfernten Ziel leicht gebeugt.
func _glied_stellen(fuss: int, ziel: Transform3D) -> void:
	var knie: int = skelett.get_bone_parent(fuss)
	var oben: int = skelett.get_bone_parent(knie)
	var huefte: Transform3D = skelett.get_bone_global_pose(oben)
	var gelenk: Transform3D = skelett.get_bone_global_pose(knie)
	var a: Vector3 = huefte.origin * _figur.groesse
	var b: Vector3 = gelenk.origin * _figur.groesse
	var c: Vector3 = _pose(fuss).origin
	var la: float = a.distance_to(b)
	var lb: float = b.distance_to(c)
	var zum_ziel: Vector3 = ziel.origin - a
	var richtung: Vector3 = zum_ziel.normalized()
	var d: float = clampf(zum_ziel.length(), 0.14, la + lb - 0.002)
	var pol: Vector3 = (b - a).slide((c - a).normalized()).slide(richtung).normalized()
	if pol.length_squared() < 0.5:
		return
	var h: float = (la * la + d * d - lb * lb) / (2.0 * d)
	var zum_knie: Vector3 = richtung * h + pol * sqrt(maxf(0.0, la * la - h * h))
	_drehen(oben, Basis(Quaternion((b - a).normalized(), zum_knie.normalized())) * huefte.basis)
	_drehen(knie, Basis(Quaternion((c - b).normalized(), (richtung * d - zum_knie).normalized())) * gelenk.basis)
	_drehen(fuss, ziel.basis)


func _drehen(knochen: int, basis: Basis) -> void:
	var eltern: int = skelett.get_bone_parent(knochen)
	var lokal: Basis = skelett.get_bone_global_pose(eltern).basis.inverse() * basis
	skelett.set_bone_pose_rotation(knochen, lokal.orthonormalized().get_rotation_quaternion())
