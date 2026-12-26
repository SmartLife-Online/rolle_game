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
const DECKUNG_NACH_SCHLAG: float = 0.78
const KNIE: Array[Vector3] = [Vector3(0.52, 0.0, 1.0), Vector3(-0.79, 0.0, 1.0)]

var _fallpose: Array[Transform3D] = []
var _fallstart: Array[Transform3D] = []
var _fauststand: Array[Transform3D] = []
var _sohlen: Array[PackedVector4Array]
var _bodenluft: Array[float] = []
var _kontakt: Array[PackedVector4Array] = []
var _bruch: Array[ShaderMaterial] = []
var _finger: Dictionary[int, Transform3D] = {}
var _im_kampf: bool = false
var _brecher: Gegner
var _bremsschritt: float = 0.0
var _tempo: float
var _rumpf: Array[int] = []
var _fuesse: Array[int] = []
var _stand: Array[Transform3D] = []
var _anker: Array[Transform3D] = []
var _erster_fuss: int
var _loslaufen: bool = false
var _anhalten: bool = false
var _wechsel_aktiv: bool = false
var _aufgerichtet: bool = false
var _stand_behalten: bool = false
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
var _schulter_vorher := Vector3.INF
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
func richte_ein(brecher: Gegner) -> void:
	_brecher = brecher
	_tempo = brecher.werte.brecher_tempo
	for knochen: String in RUMPF:
		_rumpf.append(skelett.find_bone(knochen))
	animation.play(_figur.clips["stehen"], 0.0)
	animation.advance(0.0)
	for name_fuss: String in FUESSE:
		var fuss: int = skelett.find_bone(name_fuss)
		_fuesse.append(fuss)
		_stand.append(_pose(fuss))
	_sohlen = _figur.sohlen(skelett.get_node("Basaltpanzer") as MeshInstance3D, skelett, _fuesse)
	for i: int in 2:
		_drehen(_fuesse[i], _aufsetzen(i, _stand[i], 0.0))
		_kontakt.append(_stuetzpunkte(i))
	bodenkontakt()
	for k: int in [17, 44]:
		var hand := _pose(k)
		hand.basis = Basis(Quaternion(hand.basis.y.normalized(), Vector3.DOWN)) * hand.basis
		_fauststand.append(hand)
		for j: int in range(k + 1, k + 21):
			_finger[j] = skelett.get_bone_pose(j)
	animation.mixer_applied.connect(_nach_der_blende)
	animation.mixer_applied.connect(_schildkontakt)


## Die breite Faust braucht beim Taumeln Platz neben dem linken Knie.
## Nur diesen Clip für den Brecher kopieren. So bleibt der Arm auch in
## der gehaltenen Endpose und beim Ausblenden auf derselben Bahn.
static func taumeln_einrichten(vorlage: Figur) -> bool:
	var clip := vorlage.eigener_clip("treffer")
	var spur: int = clip.find_track(^"%GeneralSkeleton:LeftUpperArm", Animation.TYPE_ROTATION_3D)
	if spur < 0:
		push_error("Dem Höllengolem fehlt die Drehspur des linken Oberarms in " + vorlage.clips["treffer"])
		return false
	# Im Raum des Schulterblatts seitlich öffnen. Sobald die Finger
	# am Knie vorbei sind, den Arm wieder etwas näher herannehmen.
	var achse := Vector3(0.9, 0.25, 0.35).normalized()
	for i: int in clip.track_get_key_count(spur):
		var t: float = clip.track_get_key_time(spur, i)
		var winkel: float = lerpf(7.0, 5.0, smoothstep(0.23, clip.length, t))
		var drehung: Quaternion = clip.track_get_key_value(spur, i)
		clip.track_set_key_value(spur, i, Quaternion(achse, deg_to_rad(winkel)) * drehung)
	return true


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

	# In unmittelbarer Nähe gleitet das linke Schulterblatt beim Ausholen
	# nach hinten. So bleibt der Unterarm zwischen Flanke und Schneide frei.
	var platz: float = 1.0 - smoothstep(0.14, 0.25, _abstand_spitze)
	platz *= smoothstep(0.0, 0.09, t) * (1.0 - smoothstep(0.46, 0.50, t))
	if platz > 0.0:
		var blatt: int = skelett.find_bone("LeftShoulder")
		var brust := _pose(skelett.get_bone_parent(blatt))
		var versatz := Vector3(0.07, 0.0, -0.08) * platz
		_schulter_vorher = skelett.get_bone_pose_position(blatt)
		skelett.set_bone_pose_position(blatt, _schulter_vorher + brust.basis.inverse() * versatz / _figur.groesse)


## Der Hieb hat für die Schulter nur eine Drehspur. Vor jeder neuen Pose
## und auch bei einem abgebrochenen Hieb die Verschiebung zurücknehmen.
func _schulter_zuruecksetzen() -> void:
	if _schulter_vorher.is_finite():
		skelett.set_bone_pose_position(skelett.find_bone("LeftShoulder"), _schulter_vorher)
		_schulter_vorher = Vector3.INF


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

	if rolle == "tod":
		_fall_beginnen()
	if rolle == "treffer":
		_stand_behalten = true
		for i: int in 2:
			if _pose(_fuesse[i]).origin.distance_to(_stand[i].origin) > 0.06:
				_stand_behalten = false
	_schulter_zuruecksetzen()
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
	_aufgerichtet = davor == "erholen" and rolle == "stehen"
	if rolle == "laufen" or _anhalten or (davor == "laufen" and rolle == "hieb"):
		_wechsel_beginnen(rolle == "laufen")
	elif rolle == "ankuendigen":
		_wechsel_beginnen(false)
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
			animation.seek(DECKUNG_NACH_SCHLAG if _aufgerichtet else DECKUNG_NACH_LAUF, false)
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
	if loslaufen or _gespielte_rolle != "laufen":
		_bremsschritt = 0.0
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
	if _letzte.is_empty():
		_letzte.resize(_rumpf.size())
	for i: int in _rumpf.size():
		_letzte[i] = skelett.get_bone_pose(_rumpf[i])


func _nach_der_blende() -> void:
	if _gespielte_rolle == "tod":
		_fallen()
		return
	_schulter_zuruecksetzen()
	if _gespielte_rolle in ["ankuendigen", "erholen"] and animation.assigned_animation == _figur.clips[_gespielte_rolle]:
		_bodenschlag()
		_pose_merken()
		return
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


## Erst setzt der freie Fuß um. Nach dem Aufprall tragen beide Fäuste die
## Last, bis die Arme in die vorhandene Aufrichtbewegung übergehen.
func _bodenschlag() -> void:
	var auf := _gespielte_rolle == "erholen"
	var t := animation.current_animation_position
	if auf:
		var feder := smoothstep(0.0, 0.105, t) * (1.0 - smoothstep(0.105, 0.351, t))
		var hub := Vector3(0.0, -0.084 * feder, 0.058 * feder)
		skelett.set_bone_pose_position(0, skelett.get_bone_pose_position(0) + hub / _figur.groesse)
	for i: int in 2:
		var ziel := _stand[i] if auf else _absetzen(i, t)
		_glied_stellen(_fuesse[i], ziel, KNIE[i])
	var druck := stuetzlast()
	if druck <= 0.0:
		return
	for i: int in 2:
		var k := 17 if i == 0 else 44
		var s := 1.0 if i == 0 else -1.0
		var ziel := _fauststand[i]
		ziel.origin = Vector3(s * 0.709, 0.425 if i == 0 else 0.481, 0.723)
		if auf:
			ziel.origin.y += 0.058 * smoothstep(0.145, 0.25, t)
		if not auf:
			var rest := maxf(0.0, 1.1 - t)
			ziel.origin.y += rest * (12.0 - 14.0 * rest)
			ziel.origin.z += rest * 4.12
		var pol := Vector3(0.74 * s, 0.015, -0.86)
		var oben := _pose(k - 2).origin
		var achse := (_pose(k).origin - oben).normalized()
		var bogen := (_pose(k - 1).origin - oben).slide(achse).normalized()
		_glied_stellen(k, _pose(k).interpolate_with(ziel, druck), bogen.slerp(pol.normalized(), druck))


## Beim Gegentreffer trägt die Faust noch denselben Anteil der Last.
func stuetzlast() -> float:
	var t := animation.current_animation_position
	if _gespielte_rolle == "ankuendigen":
		return smoothstep(0.893, 1.012, t)
	if _gespielte_rolle == "erholen":
		return 1.0 - smoothstep(0.145, 0.437, t)
	return 0.0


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


## Beim Ausholen zieht die rechte Hüfte weit zurück. Landet der rechte
## Fuß unmittelbar vor dem Hieb, braucht das Knie dafür noch Spielraum.
## Den Schritt in der Luft kürzen und den Versatz bis zum Abstoß halten.
func _abbremsen() -> void:
	var t := animation.current_animation_position
	if t < 0.395:
		_bremsschritt = 0.0
		return
	if t < 0.615:
		var abstand := _brecher.position.distance_to(_brecher.probe.held.position)
		var reichweite := _brecher.werte.brecher_hieb_reichweite + _brecher.werte.held_radius
		var rest := abstand - reichweite - (0.655 - t) * _tempo
		_bremsschritt = smoothstep(0.395, 0.605, t) * (1.0 - smoothstep(0.04, 0.34, rest))
	if _bremsschritt > 0.0:
		var ziel := _pose(_fuesse[1])
		ziel.origin.z -= 0.214 * _bremsschritt * (1.0 - smoothstep(1.13, 1.33, t))
		_glied_stellen(_fuesse[1], ziel)


## Beim Anhalten setzt der freie Fuß zuerst auf. Der zweite folgt bei Bedarf.
func _absetzen(i: int, t: float) -> Transform3D:
	var start := 0.0 if i == _erster_fuss else 0.151
	var nachziehen := _bremsschritt if i == 1 and _erster_fuss == 0 else 0.0
	start += 0.017 * nachziehen
	var phase := clampf((t - start) / (0.181 - 0.017 * nachziehen), 0.0, 1.0)
	var anteil := smoothstep(0.0, 1.0, phase)
	var hoehe: float = minf(0.123, _anker[i].origin.distance_to(_stand[i].origin) * 0.19)
	var ziel: Transform3D = _anker[i].interpolate_with(_stand[i], anteil)
	ziel.origin.y += sin(PI * anteil) * hoehe
	# Im kurzen Nachstellschritt die Sohle vor dem Umsetzen lösen.
	ziel.origin.y += nachziehen * (0.032 * anteil + 0.035 * sin(PI * phase))
	return ziel


## Zweigliedrige inverse Kinematik. Die Beugeseite kommt aus dem Clip,
## das Knie bleibt auch bei einem weit entfernten Ziel leicht gebeugt.
func _glied_stellen(fuss: int, ziel: Transform3D, beugung: Vector3 = Vector3.ZERO) -> void:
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
	if not beugung.is_zero_approx():
		pol = beugung.slide(richtung).normalized()
	if pol.length_squared() < 0.5:
		return
	var h: float = (la * la + d * d - lb * lb) / (2.0 * d)
	var radius := sqrt(maxf(0.0, la * la - h * h))
	if not beugung.is_zero_approx() and fuss in _fuesse:
		# Auf dem Beugekreis zur Seite ausweichen, bevor der Kniepanzer aufschlägt.
		var hoch := Vector3.UP.slide(richtung)
		var frei := a.y + richtung.y * h
		if hoch.length() * radius > 0.001 and frei + pol.y * radius < 0.261:
			var anteil := clampf((0.261 - frei) / (hoch.length() * radius), -1.0, 1.0)
			hoch = hoch.normalized()
			var seite := pol.slide(hoch).normalized()
			pol = hoch * anteil + seite * sqrt(1.0 - anteil * anteil)
	var zum_knie: Vector3 = richtung * h + pol * radius
	_drehen(oben, Basis(Quaternion((b - a).normalized(), zum_knie.normalized())) * huefte.basis)
	_drehen(knie, Basis(Quaternion((c - b).normalized(), (richtung * d - zum_knie).normalized())) * gelenk.basis)
	_drehen(fuss, ziel.basis)


func _drehen(knochen: int, basis: Basis) -> void:
	var eltern: int = skelett.get_bone_parent(knochen)
	var lokal: Basis = skelett.get_bone_global_pose(eltern).basis.inverse() * basis if eltern >= 0 else basis
	skelett.set_bone_pose_rotation(knochen, lokal.orthonormalized().get_rotation_quaternion())


## Erst nach dem Trefferimpuls steht die Höhe der Ferse fest. Beim
## Anhalten trägt der zweite Fuß die Last, bis der erste aufsetzt.
func bodenkontakt() -> void:
	if _gespielte_rolle == "laufen":
		_abbremsen()
	var halt := 0.0
	var deckung := animation.current_animation_position - DECKUNG_NACH_SCHLAG
	if deckung >= 0.235:
		_aufgerichtet = false
	if _wechsel_aktiv and not _loslaufen:
		var t := animation.current_animation_position if _gespielte_rolle == "ankuendigen" else _zeit
		halt = smoothstep(0.0, 0.082, t) * (1.0 - smoothstep(0.167, 0.263, t))
		if _erster_fuss == 0:
			halt *= 1.0 - _bremsschritt * smoothstep(0.167, 0.200, t)
	for i: int in 2:
		var k := _fuesse[i]
		var ziel := _pose(k)
		if _gespielte_rolle == "treffer" and _stand_behalten:
			ziel = _stand[i]
			_glied_stellen(k, ziel)
		elif _aufgerichtet:
			# Beim kurzen Wechsel in Deckung die Beugeseite vom Schlag mitnehmen.
			var oben := _pose(k - 2).origin
			var achse := (ziel.origin - oben).normalized()
			var pol := (_pose(k - 1).origin - oben).slide(achse).normalized()
			_glied_stellen(k, ziel, KNIE[i].normalized().slerp(pol, smoothstep(0.0, 0.235, deckung)))
		var last := halt if i != _erster_fuss else 0.0
		ziel.basis = _aufsetzen(i, ziel, last)
		_drehen(k, ziel.basis)
		var senken := maxf(last, 1.0 - smoothstep(0.184, 0.209, ziel.origin.y))
		for schritt: int in 3:
			var fehlt := 0.0012 - _sohlenhoehe(i)
			if schritt == 0 and fehlt < 0.0:
				fehlt *= senken
			if absf(fehlt) < 0.00025:
				break
			ziel.origin.y += fehlt
			_glied_stellen(k, ziel)
			if schritt == 0 and fehlt < 0.0 and senken < 1.0:
				break


## Die beiden Basaltsohlen liegen bei unterschiedlichen Knöchelwinkeln
## flach. Am gestreckten Standbein hebt die Ferse über den Ballen ab.
func _aufsetzen(i: int, ziel: Transform3D, last: float) -> Basis:
	var achse := ziel.basis.y.normalized()
	var winkel := -asin(clampf(achse.y, -1.0, 1.0))
	var flach := 0.235 if i == 0 else 0.205
	var abrollen := clampf((ziel.origin.y - 0.172) * 3.65, 0.0, 0.38)
	var boden := (1.0 - smoothstep(0.18, 0.30, ziel.origin.y)) * smoothstep(-0.18, 0.0, winkel)
	var delta := maxf(0.0, flach - winkel) * boden
	delta = lerpf(delta, maxf(0.0, flach + abrollen - winkel), last)
	return Basis(Vector3.UP.cross(achse).normalized(), delta) * ziel.basis


# Der Panzer verliert zuerst den Halt in den Knien. Die rechte Faust fängt das
# Gewicht ab, dann folgen die linke Schulter und der Kopf. Die Figur behält
# bis zum Zerfall ihre Größe und die Ausrichtung beim Treffer.
func _fall_beginnen() -> void:
	var ort := knoten.global_transform.orthonormalized()
	knoten.top_level = true
	knoten.global_transform = ort
	for k: int in skelett.get_bone_count():
		_fallpose.append(skelett.get_bone_pose(k))
		_fallstart.append(_pose(k))
	for i: int in 2:
		_kontakt[i] = _stuetzpunkte(i)
		var luft := _sohlenhoehe(i) - 0.0012
		_bodenluft.append(luft if luft > 0.01 else 0.0)
	var panzer := skelett.get_node("Basaltpanzer") as MeshInstance3D
	for i: int in panzer.mesh.get_surface_count():
		var bisher := panzer.get_active_material(i)
		var stoff := ShaderMaterial.new()
		stoff.shader = preload("res://kampf_probe/brecher_zerfall.gdshader")
		if bisher is StandardMaterial3D:
			var stein := bisher as StandardMaterial3D
			stoff.set_shader_parameter("basalt", stein.albedo_texture)
			stoff.set_shader_parameter("feuer", stein.emission_texture)
			stoff.set_shader_parameter("relief", stein.normal_texture)
			stoff.set_shader_parameter("farbe", stein.albedo_color)
			stoff.set_shader_parameter("kraft", stein.emission_energy_multiplier)
			stoff.set_shader_parameter("art", 1 if stein.vertex_color_use_as_albedo else 0)
		else:
			var alt := bisher as ShaderMaterial
			stoff.set_shader_parameter("basalt", alt.get_shader_parameter("basalt"))
			if alt.resource_name == "Höllenkern":
				stoff.set_shader_parameter("art", 4)
			else:
				stoff.set_shader_parameter("feuer", alt.get_shader_parameter("feuer"))
				stoff.set_shader_parameter("relief", alt.get_shader_parameter("relief"))
				stoff.set_shader_parameter("art", 3 if alt.resource_name == "Basalthorn" else 2)
		panzer.set_surface_override_material(i, stoff)
		_bruch.append(stoff)
	_zeit = 0.0


func _fallen() -> void:
	var t: float = minf(1.0, _zeit / Gegner.ENTFERNEN_NACH)
	_zeit += knoten.get_physics_process_delta_time()
	for stoff: ShaderMaterial in _bruch:
		stoff.set_shader_parameter(&"zerfall", t)
	for k: int in _fallpose.size():
		skelett.set_bone_pose(k, _fallpose[k])

	var last := smoothstep(0.025, 0.54, t)
	var bruch := smoothstep(0.44, 0.765, t)
	var beugen := smoothstep(0.076, 0.625, t)
	var tief := 1.0 - smoothstep(0.69, 1.05, _fallstart[0].origin.y)
	# Nach dem Bodenschlag stützen beide Fäuste bereits. Das Gewicht
	# sackt sofort zwischen die Arme, ohne sich erst aufzurichten.
	var gestuetzt := tief * (1.0 - smoothstep(0.33, 0.52, maxf(_fallstart[17].origin.y, _fallstart[44].origin.y)))
	bruch = lerpf(bruch, smoothstep(0.025, 0.59, t), gestuetzt)
	beugen = lerpf(beugen, smoothstep(0.02, 0.49, t), gestuetzt)
	var stoss := sin(PI * smoothstep(0.0, 0.38, t)) * (1.0 - tief)
	var ziel := (_fallstart[3].origin + _fallstart[8].origin) * 0.5
	ziel += Vector3(-0.109, 0.0, 0.035)
	ziel.y = 0.657
	var becken := _fallstart[0].origin.lerp(ziel, last)
	becken += Vector3(0.018 * stoss, 0.021 * stoss - 0.133 * bruch, -0.069 * stoss + 0.106 * bruch)
	becken.y -= 0.074 * gestuetzt * last
	# Die Hüfte führt, Kopf und Unterkiefer hängen verzögert nach.
	skelett.set_bone_pose_position(0, becken / _figur.groesse)
	_fall_drehung(0, Vector3(-0.23, -0.122, 0.108), last)
	_fall_drehung(11, Vector3(0.79 + 0.40 * bruch, -0.163, 0.16 - 0.26 * bruch), beugen)
	_fall_drehung(12, Vector3(0.916 + 0.45 * bruch, -0.14, 0.11 - 0.29 * bruch), beugen)
	_fall_drehung(13, Vector3(0.998 + 0.421 * bruch, -0.159, 0.147 - 0.255 * bruch), beugen)
	_fall_drehung(39, Vector3(1.117 + 0.61 * bruch, -0.243, -0.135), smoothstep(0.135, 0.67, t))
	_drehen(11, Basis(Vector3.RIGHT, -0.116 * stoss) * _pose(11).basis)
	skelett.set_bone_pose_rotation(65, _fallpose[65].basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, 0.13 * sin(PI * beugen)))
	for i: int in 2:
		_fall_fuss(i, t, last)
		_fall_faust(i, t)


func _fall_drehung(k: int, winkel: Vector3, anteil: float) -> void:
	var start := _fallstart[k].basis.orthonormalized()
	_drehen(k, start.slerp(Basis.from_euler(winkel), anteil))


# Den Fußwinkel und die Zehen aus dem letzten Kampfbild beibehalten.
# Die Ferse hängt auch am Schienbein. Ihr Abstand zum Boden ändert sich
# beim Einknicken selbst dann, wenn der Knöchel an derselben Stelle bleibt.
func _fall_fuss(i: int, t: float, last: float) -> void:
	var k := _fuesse[i]
	var punkt := _fallstart[k]
	var knie := _fall_pol(k, Vector3(0.87 * (1.0 if i == 0 else -1.0), 0.53, 0.71), last)
	var rest := _bodenluft[i] * (1.0 - smoothstep(0.0, 0.37, t))
	var gewicht := smoothstep(0.0, 0.32, t) if _fallstart[0].origin.y < 0.84 else 1.0
	punkt.origin.y += rest - _bodenluft[i]
	_glied_stellen(k, punkt, knie)
	for r: int in 2:
		var abstand := _sohlenhoehe(i) - rest - 0.0012
		if absf(abstand) < 0.00025:
			break
		punkt.origin.y -= abstand * gewicht
		_glied_stellen(k, punkt, knie)


func _hoehenzeile(k: int) -> Vector4:
	var p := skelett.get_bone_global_pose(k)
	return Vector4(p.basis.x.y, p.basis.y.y, p.basis.z.y, p.origin.y) * _figur.groesse


# Zur verformbaren Ferse kommen der tiefste Punkt und die benachbarte
# Auflagefläche, über die der Fuß beim Antritt abrollt.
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
			if y < 0.015:
				punkte.append_array(werte.slice(j, j + 3))
			if y < tief:
				tief = y
				index = j
	assert(index >= 0)
	if tief >= 0.015:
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


func _fall_pol(k: int, richtung: Vector3, gewicht: float) -> Vector3:
	var oben := _fallstart[k - 2].origin
	var achse := (_fallstart[k].origin - oben).normalized()
	var davor := (_fallstart[k - 1].origin - oben).slide(achse).normalized()
	return davor.slerp(richtung.normalized(), gewicht)


func _fall_faust(i: int, t: float) -> void:
	var k := 17 if i == 0 else 44
	var s := 1.0 if i == 0 else -1.0
	var start := _fallstart[k]
	if start.origin.y < 0.35:
		_glied_stellen(k, start, _fall_pol(k, Vector3(0.74 * s, 0.015, -0.86), smoothstep(0.0, 0.59, t)))
		return
	var ziel := _fauststand[i]
	var last := 1.0 - smoothstep(0.4, 0.785, start.origin.y)
	var ankunft := 0.633 if i == 0 else 0.475
	var senken := smoothstep(0.068 if i == 0 else 0.022, ankunft, t)
	var strecken := smoothstep(0.0, ankunft, t)
	ziel.origin = Vector3(s * 0.795, 0.4245 if i == 0 else 0.4807, 0.663 if i == 0 else 0.835)
	ziel.origin.x = lerpf(ziel.origin.x, start.origin.x, last)
	ziel.origin.z = lerpf(ziel.origin.z, start.origin.z, last)
	var griff := lerpf(strecken, 1.0, last)
	for j: int in range(k + 1, k + 21):
		skelett.set_bone_pose(j, _fallpose[j].interpolate_with(_finger[j], griff))
	var punkt := start.interpolate_with(ziel, griff)
	punkt.origin.y = maxf(ziel.origin.y, lerpf(start.origin.y, ziel.origin.y, senken))
	punkt.origin.x += s * 0.122 * sin(PI * strecken) * (1.0 - last)
	var pol := _fall_pol(k, Vector3(0.74 * s, 0.015, -0.86), strecken)
	_glied_stellen(k, punkt, pol)
