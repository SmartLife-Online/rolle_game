class_name HeldAnimation
extends KoerperAnimation
## Die Nachhut führt den Schildarm nach der Überblendung der Körperclips.
## Schwertkontakt und Schrittfrequenz folgen weiterhin dem Kampf.

# Rückwärtsbewegung der belasteten Ballen in Jog_Fwd in m/s.
const LAUFTEMPO: float = 5.75
# Zeitpunkt im jeweiligen Originalclip in Sekunden, gemessen an der
# Nachhut mit „Letzte Wacht“. Bei Regular_C zählt der abschließende Hieb.
const KONTAKT: Dictionary[String, float] = {
	"ual2/Sword_Regular_A": 0.250,
	"ual2/Sword_Regular_B": 0.255,
	"ual2/Sword_Regular_C": 0.694,
	"ual1/Sword_Attack": 0.444,
	"ual2/Sword_Dash": 0.321,
}

var _hand: int
var _spitze: Vector3
var _schulter: int
var _ausgang: Array[Transform3D] = []
var _uebergang: float = 0.0
var _griff: Dictionary[int, Quaternion] = {}
var _oberarm: Basis
var _unterarm: Basis
var _ruhewinkel: float
var _armwinkel := Vector3.ZERO
var _schildwinkel := Vector3.ZERO
var _deckung: float = 0.0
var _aufprall: float = 0.0
var _pariert: bool = false
var _stand: Dictionary[int, Vector3] = {}
var _fusswinkel: Dictionary[int, float] = {}
var _frei: int = 0
var _phase: float = 1.0
var _dauer: float
var _hub: float
var _letztes_tempo := Vector3.ZERO
var _bereit: Transform3D
var _paradeziel: Gegner
var _konterwinkel: float = 0.0
var _breiter_gegner: bool
var _senkung: float = 0.0
var _nachlauf := Vector3.ZERO
var _vor_deckung: Dictionary[int, Transform3D] = {}
var _stich: float = 0.0
var _klingenachse: Vector3
var _rueckholen: float = 0.0
var _arm_vorn: Vector3
var _schild_vorn: Vector3


func einrichten(schwert: MeshInstance3D) -> void:
	_hand = skelett.find_bone("RightHand")
	_schulter = skelett.find_bone("RightUpperArm")
	# Die einfache Ersatzklinge ist ein Quader mit anderer Längsachse.
	if not schwert.mesh is BoxMesh:
		_spitze = schwert.transform * (Vector3.RIGHT * schwert.get_aabb().end.x)
	_klingenachse = schwert.basis.x.normalized() if not schwert.mesh is BoxMesh else -schwert.basis.z.normalized()
	animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


## Der Stand der Modellvorlage gibt Griff und Armachsen vor. Nur einmal
## aus dem eigenen Exemplar lesen, die gemeinsamen Clips bleiben unverändert.
func schildgriff(schild: MeshInstance3D) -> bool:
	if not skelett_passt(skelett) or not _figur.clips.has("stehen"):
		push_error("Glutwacht braucht das Skelett der Nachhut und den Standclip.")
		return false
	animation.play(_figur.clips["stehen"], 0.0)
	animation.advance(0.35)
	_ruhewinkel = _pose(13).basis.x.signed_angle_to(Vector3.RIGHT, Vector3.UP)
	_oberarm = _pose(15).basis
	_unterarm = _pose(16).basis.rotated(Vector3.RIGHT, deg_to_rad(-46.0))
	# Die offene Zauberhand und die Spreizung beim Ausholen durch die Faust ersetzen.
	_griff_merken(skelett.find_bone("LeftHand"))
	var faust := _unterarm * Basis(_griff[17])
	schild.basis = faust.inverse() * Basis.from_euler(Vector3(-18.0, 37.0, -3.0) * PI / 180.0)
	animation.stop(true)
	return true


func _griff_merken(knochen: int) -> void:
	_griff[knochen] = skelett.get_bone_pose_rotation(knochen)
	for kind: int in skelett.get_bone_children(knochen):
		_griff_merken(kind)


func bewege(held: Held, delta: float) -> void:
	# Idle setzt unbewegte Knochen wie Spine nicht bei jedem Schritt zurück.
	# Die Korrektur immer auf den unveränderten Clip anwenden.
	for k: int in _vor_deckung:
		skelett.set_bone_pose(k, _vor_deckung[k])
	_vor_deckung.clear()
	_koerper(held, delta)
	if not _griff.is_empty():
		var rolle: String = held.rolle()
		_stich = 0.0
		var nachsetzen: bool = rolle == "stehen" and not _stand.is_empty() and _frei != 0
		if rolle in ["blocken", "konter"] or nachsetzen or (_deckung > 0.0 and rolle in ["stehen", "laufen"]):
			_blocken(held, delta)
		else:
			_deckung = 0.0
			_stand.clear()
		_schildarm(rolle, delta)
		_aufprall = maxf(0.0, _aufprall - delta)


func schildtreffer(parade: bool, angreifer: Gegner) -> void:
	if parade:
		_paradeziel = angreifer
	_pariert = parade
	_aufprall = 0.24


## Erst nachgeben, bei der Parade die Kante nach außen schlagen und zurückführen.
func _ablenken() -> float:
	var t: float = 0.24 - _aufprall
	return smoothstep(0.0, 0.064, t) * (1.0 - smoothstep(0.064, 0.24, t))


## Im Schildstand bleibt die Brust zum Ziel gedreht. Die Füße setzen
## entlang der tatsächlichen Bewegung um, auch seitwärts und rückwärts.
func _blocken(held: Held, delta: float) -> void:
	for k: int in [0, 1, 2, 3, 6, 7, 8, 11, 39, 42, 43, 44]:
		_vor_deckung[k] = skelett.get_bone_pose(k)
	var konter: bool = held.zustand == Held.Zustand.KONTER
	var block: bool = held.zustand == Held.Zustand.BLOCKEN
	_deckung = move_toward(_deckung, 1.0 if block or konter else 0.0, delta * 10.0)
	var last: float = smoothstep(0.0, 1.0, _deckung)
	var prall: float = _ablenken() if block or konter else 0.0
	if konter:
		var kontakt: float = held.werte.konter_ausholen
		if held._zeit <= kontakt:
			_konter_ausrichten(held)
		_stich = smoothstep(kontakt * 0.22, kontakt, held._zeit) * (1.0 - smoothstep(
				kontakt + 0.04, kontakt + held.werte.konter_nachlauf, held._zeit))
	# Die Figur dreht sich nach der Pose. Die Stützpunkte brauchen
	# denselben Winkel schon jetzt, damit sie am Boden stehen bleiben.
	var winkel: float = held.figurwinkel(delta)
	var wende: float = winkel - held._figur_winkel if block and not _stand.is_empty() else 0.0
	_nachlauf = _nachlauf.rotated(Vector3.UP, -wende)
	var tempo: Vector3 = _schritttempo(held, konter, winkel, delta)
	_schildschritt(tempo, wende, held, delta)
	var stuetze: float = _standbein(held, last, prall, delta)
	var drehung: float = (-0.32 + prall * 0.23 + _stich * (0.92 + _konterwinkel) + 0.046 * stuetze) * last
	_kippe(11, (0.08 - prall * 0.14 + _stich * 0.23) * last, drehung, -0.033 * stuetze * last)
	_kippe(39, -0.07 * last - _stich * 0.16, -drehung * 0.72, 0.0)
	_kippe(42, -0.48 * last, 0.15 * last, -0.08 * last)
	if konter:
		_konterstich(held._zeit, held.werte.konter_ausholen)


func _schritttempo(held: Held, konter: bool, winkel: float, delta: float) -> Vector3:
	var tempo := held.get_real_velocity().rotated(Vector3.UP, -winkel)
	tempo.y = 0.0
	# Beim Abbremsen folgen Hüfte und Stiefel der letzten Bewegung noch kurz.
	if _stand.is_empty():
		_nachlauf = Vector3.ZERO
	var rest: Vector3 = _nachlauf
	if delta > 0.0:
		if not konter:
			tempo = tempo.limit_length(3.5)
		_nachlauf = (rest + tempo * delta) * exp(-delta / 0.03)
		tempo += (rest - _nachlauf) / delta
	return tempo


## Liefert die seitliche Gewichtsverlagerung für die Gegenbewegung der Brust.
func _standbein(held: Held, last: float, prall: float, delta: float) -> float:
	var konter: bool = held.zustand == Held.Zustand.KONTER
	# Die Hüfte folgt dem Standbein seitlich. Beim Abfangen nachgeben,
	# beim Konter über dem vorderen Fuß aus der Deckung herausdrücken.
	var schub: float = sin(PI * _phase)
	var druck: float = smoothstep(0.34, 0.58, -_stand[8].z) if konter else 0.0
	var stuetze: float = (-1.0 if _frei == 3 else 1.0) * schub
	# Der letzte Schritt darf auslaufen, wenn der Schild schon unten ist.
	var fusslast: float = 1.0 if _frei != 0 and held.rolle() == "stehen" else last
	# Die Hüfte dreht verzögert mit den Füßen, die Brust bleibt zum Ziel.
	var huefte: float = clampf((_fusswinkel[3] + _fusswinkel[8]) * 0.32, -0.42, 0.42) * last
	if not is_zero_approx(huefte):
		_kippe(0, 0.0, huefte, 0.0)
		_kippe(11, 0.0, -huefte, 0.0)
	var mitte: Vector3 = (_stand[3] + _stand[8]) * 0.5
	var lastwechsel := Vector3(mitte.x * 0.24 + 0.028 * stuetze, 0.0, (mitte.z + 0.11) * 0.25)
	lastwechsel.z += 0.021 * _stich - 0.027 * prall - 0.037 * druck
	lastwechsel.y = -0.024 - 0.031 * prall - 0.017 * _stich + 0.009 * schub - 0.02 * druck
	# Genug Spielraum im Knie lassen, bevor das Standbein durchstreckt.
	for fuss: int in BEINE:
		var abstand: Vector3 = _stand[fuss] - _pose(fuss - 2).origin - lastwechsel
		abstand.y += 0.112 + (0.075 * druck if fuss == 8 else 0.0)
		# Schon vor dem Aufsetzen nachgeben, wenn das belastete Bein
		# mit dem nächsten Schritt an seine Streckgrenze kommt.
		var laenge: float = abstand.length()
		if fuss != _frei and _phase < 1.0:
			var vorlauf: float = minf(0.037, (1.0 - _phase) * _dauer)
			laenge = maxf(laenge, (abstand - _letztes_tempo * vorlauf).length() - 0.014)
		lastwechsel.y -= maxf(0.0, laenge - 0.831) * 1.15
	_senkung = move_toward(_senkung, lastwechsel.y, delta * (1.02 if lastwechsel.y < _senkung else 0.64))
	lastwechsel.y = _senkung
	var versatz: Vector3 = (lastwechsel - _nachlauf) * last
	_becken(versatz)
	for fuss: int in BEINE:
		var ziel := _pose(fuss)
		ziel.origin -= versatz
		var ort: Vector3 = _stand[fuss] - _nachlauf
		ort.y += 0.112
		ziel.origin = ziel.origin.lerp(ort, fusslast)
		var rollen: float = 0.105 * schub * sin(TAU * _phase) * minf(1.0, _hub / 0.065) if fuss == _frei else 0.0
		if fuss == 8 and druck > 0.0:
			# Die hintere Ferse hebt ab, der Ballen bleibt bis zum Abdruck stehen.
			var ballen: Vector3 = _pose(9).origin - _pose(8).origin
			var achse: Vector3 = Vector3.UP.cross(ballen).normalized()
			var neigung := Basis(achse, 0.43 * druck * last)
			ziel.origin += ballen - neigung * ballen + Vector3.UP * 0.029 * druck * last
			ziel.basis = neigung * ziel.basis
		var drehung := Basis(Vector3.UP, _fusswinkel[fuss] * fusslast - huefte)
		ziel.basis = drehung * Basis(Vector3.RIGHT, rollen * fusslast) * ziel.basis
		# Das Knie über dem Stiefel führen, auch beim schräg stehenden Hinterfuß.
		var pol: Vector3 = _pose(fuss + 1).origin - _pose(fuss).origin
		pol.y = 0.0
		var bein: Vector3 = (_pose(fuss).origin - _pose(fuss - 2).origin).normalized()
		var knie: Vector3 = (_pose(fuss - 1).origin - _pose(fuss - 2).origin).slide(bein)
		pol = knie.normalized().lerp(drehung * pol.normalized(), last)
		_glied_ausrichten(fuss, ziel, pol)
	return stuetze


## Nur ein Fuß setzt um. Die ersten und letzten Schritte sind kürzer
## als der volle Schritt, der jeweils die nächste Stützzeit vorhält.
func _schildschritt(tempo: Vector3, wende: float, held: Held, delta: float) -> void:
	const DAUER: float = 0.116
	var konter: bool = held.zustand == Held.Zustand.KONTER
	var laeuft: bool = not konter and tempo.length() > 0.45
	var absetzen: bool = held.rolle() == "stehen"
	if _stand.is_empty():
		for fuss: int in BEINE:
			_stand[fuss] = _pose(fuss).origin.slide(Vector3.UP)
			_fusswinkel[fuss] = 0.0
		_phase = 1.0
		_frei = 0
		_senkung = 0.0
		_letztes_tempo = Vector3.ZERO
	# Bei starkem Rückstoß kann der Körper weiter fliegen, als das Bein reicht.
	var weg: Vector3 = tempo * delta
	for fuss: int in BEINE:
		var huefte: Vector3 = _pose(fuss - 2).origin.slide(Vector3.UP)
		# Nur bis zu einer bequemen Verdrehung gegenhalten. Bei einem
		# abrupten Blickwechsel darf der ganze Stand mitdrehen.
		var alt: float = _fusswinkel[fuss]
		_fusswinkel[fuss] = clampf(alt - wende, -1.17, 1.17)
		var relativ: Vector3 = _stand[fuss].rotated(Vector3.UP, _fusswinkel[fuss] - alt) - weg - huefte
		var weit: bool = konter and fuss == 8
		_stand[fuss] = huefte + relativ.limit_length(0.6 if weit else 0.445)
	var umkehr: bool = tempo.dot(_letztes_tempo) < 0.0
	_letztes_tempo = tempo
	if umkehr and _phase < 1.0:
		_dauer = minf(_dauer, 0.065)
	if konter and held._zeit == 0.0 and _phase >= 1.0:
		_frei = 3
		_phase = 0.0
		_dauer = held.werte.konter_ausholen
	elif _phase >= 1.0:
		if konter:
			if _frei == 3 and _stand[8].distance_to(Vector3(-0.23, 0.0, -0.35)) > 0.073:
				_frei = 8
				_dauer = 0.10 if tempo.z > 2.5 else 0.15
			elif tempo.length() > 0.9:
				_frei = 8 if _frei == 3 else 3
				_dauer = DAUER
			else:
				return
		elif laeuft:
			if _frei == 0 or umkehr:
				_frei = 3 if tempo.x + tempo.z > 0.0 else 8
				_dauer = DAUER * 0.66
			else:
				_frei = 8 if _frei == 3 else 3
				_dauer = DAUER
		elif maxf(absf(_fusswinkel[3]), absf(_fusswinkel[8])) > 0.24:
			# Beim Drehen öffnet das führende Bein den Stand, dann
			# rückt der weiter verdrehte Stiefel nach.
			if is_equal_approx(_fusswinkel[3], _fusswinkel[8]):
				_frei = 3 if _fusswinkel[3] < 0.0 else 8
			else:
				_frei = 3 if absf(_fusswinkel[3]) > absf(_fusswinkel[8]) else 8
			_dauer = clampf(0.145 - 0.55 * absf(wende), 0.09, 0.145)
		else:
			var links: float = _stand[3].distance_to(Vector3(0.31, 0.0, 0.10))
			var rechts: float = _stand[8].distance_to(Vector3(-0.23, 0.0, -0.35))
			if maxf(links, rechts) < (0.04 if absetzen else 0.12):
				_frei = 0
				return
			_frei = 3 if links > rechts else 8
			_dauer = 0.105 if absetzen else 0.14
		_phase = 0.0
	var ziel := Vector3(0.31, 0.0, 0.10) if _frei == 3 else Vector3(-0.23, 0.0, -0.35)
	var neu: float = minf(1.0, _phase + delta / _dauer)
	if laeuft:
		ziel = Vector3(0.226, 0.0, 0.012) if _frei == 3 else Vector3(-0.226, 0.0, -0.225)
		ziel += tempo * (DAUER * 0.5 + _dauer * (1.0 - neu))
	elif konter and _frei == 3:
		ziel = Vector3(0.24, 0.0, 0.18) + Vector3(tempo.x, 0.0, 0.0) * 0.055
	# Ein laufender Schwenk nimmt den neuen Stand schon bei der
	# Landung vorweg, bis die Drehung abklingt.
	var vorhalt: float = clampf(wende * 3.0, -0.23, 0.23)
	ziel = ziel.rotated(Vector3.UP, vorhalt)
	var ort: Vector3 = _stand[_frei]
	if _phase == 0.0:
		_hub = clampf(ort.distance_to(ziel) * 0.17, 0.026, 0.060)
	var rest: float = 1.0 - smoothstep(0.0, 1.0, _phase)
	var anteil: float = 1.0 - (1.0 - smoothstep(0.0, 1.0, neu)) / maxf(rest, 0.00001)
	_fusswinkel[_frei] = lerpf(_fusswinkel[_frei], vorhalt, anteil)
	var schritt: Vector3 = (ziel - ort).slide(Vector3.UP) * anteil
	var grenze: float = 10.0 * delta * sin(PI * (neu + _phase) * 0.5)
	ort += schritt.limit_length(grenze)
	var schwung: float = sin(PI * neu)
	ort.y = _hub * schwung * (0.35 + 0.65 * schwung)
	_stand[_frei] = ort
	_phase = neu


## Auch beim Seitwärtsschritt zum parierten Gegner stoßen, sofern er
## im Angriffsbogen steht. Zielrichtung und Reichweite des Spiels bleiben gleich.
func _konter_ausrichten(held: Held) -> void:
	_konterwinkel = 0.0
	_breiter_gegner = false
	if not is_instance_valid(_paradeziel):
		return
	var nr: int = held._schlag_nr
	if not KampfProbe.im_bogen(held.position, held.blick, held.werte.schlag_reichweite[nr],
			held.werte.schlag_winkel[nr], _paradeziel.position, _paradeziel.radius):
		return
	_breiter_gegner = _paradeziel.art == Gegner.Art.BRECHER
	var zum_ziel: Vector3 = _paradeziel.position - held.position
	_konterwinkel = clampf(held.blick.signed_angle_to(zum_ziel, Vector3.UP), -0.6, 0.6)


func _konterstich(zeit: float, kontakt: float) -> void:
	# Erst tritt das Bein vor. Die Schulter öffnet die Schwertseite,
	# dann beschleunigt die Schneide bis zum Kontakt und läuft noch aus.
	var hand := _pose(_hand)
	if zeit == 0.0:
		_bereit = hand
	var zug: float = smoothstep(0.0, kontakt * 0.70, zeit)
	var ausholen := _bereit
	ausholen.origin += Vector3(-0.063, 0.12, -0.12) * zug
	ausholen = hand.interpolate_with(ausholen, 1.0 - smoothstep(kontakt + 0.04, kontakt + 0.2, zeit))
	var schwenk := Basis(Vector3.UP, _konterwinkel)
	var richtung := schwenk * Vector3(0.07, -0.19, 1.0).normalized()
	var schliff := Basis(Quaternion(hand.basis * _klingenachse, richtung)) * hand.basis
	var ziel := Transform3D(schliff, schwenk * Vector3(-0.09, 1.08, 0.68))
	# Beim Brecher trifft schon die Spitze auf den weit vorstehenden Arm.
	var beginn: float = kontakt - (0.028 if _breiter_gegner else 0.056)
	var stoss: float = smoothstep(beginn, beginn + 0.075, zeit)
	_glied_ausrichten(_hand, ausholen.interpolate_with(ziel, minf(stoss, _stich)), Vector3(-1.0, -0.65, 0.0))


func _schildarm(rolle: String, delta: float) -> void:
	var brust := _pose(13).basis.orthonormalized()
	var zeit: float = animation.current_animation_position
	# Bei den Hieben führt die Schulter den Schild um den Körper mit.
	# Beim Laufen gleicht der Arm einen Teil der Rumpfdrehung aus.
	var drehung: float = atan2(-brust.x.z, brust.x.x) + _ruhewinkel
	var rahmen := Basis(Vector3.UP, drehung)
	var arm := Vector3.ZERO
	var schild := Vector3.ZERO
	match rolle:
		"blocken", "konter":
			rahmen = Basis.IDENTITY
			var reaktion: float = _ablenken()
			arm = Vector3(-66.0, -9.0, -11.0)
			schild = Vector3(4.0, -39.0, 1.0)
			if _pariert:
				arm += Vector3(-20.0, 17.0, 12.0) * reaktion
				schild += Vector3(-12.0, 31.0, -17.0) * reaktion
			else:
				arm += Vector3(27.0, 0.0, 7.0) * reaktion
				schild += Vector3(-13.0, 3.0, 8.0) * reaktion
			# Die Parade läuft beim Gegenstoß aus. Den Schild aus seiner
			# tatsächlichen Lage öffnen, ohne ihn erst in die Mitte zu reißen.
			if rolle == "konter":
				arm = arm.lerp(Vector3(8.0, 0.0, 24.0), _stich)
				schild = schild.lerp(Vector3(-12.0, 24.0, -15.0), _stich)
		"laufen":
			var schritt: float = sin(TAU * zeit / animation.current_animation_length - 0.8)
			rahmen = Basis(Vector3.UP, drehung * 0.28)
			arm = Vector3(3.0 - 16.0 * schritt, 0.0, 6.0)
			schild = Vector3(-19.0 - 7.0 * schritt, 7.0 - 6.0 * schritt, -6.0)
		"laden", "glutbastion", "treffer":
			arm = Vector3(-24.0, 0.0, 1.0)
			schild = Vector3(-25.0, -26.0, 4.0)
		"schlag_1", "schlag_2", "schlag_3", "schwer", "rundumschlag":
			arm = Vector3(34.0, 0.0, 18.0)
			schild = Vector3(-22.0, 19.0, -10.0)
			# Beim Rückhandschwung kreuzt die Klinge vor der linken Schulter.
			var clip: String = _figur.clips.get(rolle, "")
			if clip in ["ual2/Sword_Regular_B", "ual2/Sword_Dash"]:
				var offen: float = 1.0 - smoothstep(KONTAKT[clip], 0.44, zeit)
				arm.z += 28.0 * offen
				schild.y += 32.0 * offen
		"feuerlanze", "stoss":
			# Mit dem Schildkern voraus in Zauberrichtung stoßen.
			rahmen = Basis.IDENTITY
			arm = Vector3(-76.0, 0.0, -15.0)
			schild = Vector3(-23.0, -21.0, 3.0)
		"ausweichen":
			# Vor dem Schulterkontakt an die linke Flanke nehmen.
			# Während der Drehung ist die Hochachse die des Rumpfs.
			var eng: float = smoothstep(0.0, 0.32, zeit) * (1.0 - smoothstep(0.73, 1.25, zeit))
			rahmen = rahmen.slerp(brust, eng)
			arm = Vector3(-12.0, 0.0, 23.0) * eng
			schild = Vector3(-32.0, 36.0, -8.0) * eng
		"tod":
			var fall: float = smoothstep(0.50, 1.26, zeit)
			var oeffnen: float = smoothstep(0.34, 0.70, zeit) * (1.0 - fall)
			rahmen = rahmen.slerp(brust, fall)
			arm = Vector3(-3.0, 0.0, 32.0) * fall + Vector3.BACK * 44.0 * oeffnen
			schild = Vector3(-32.0, -13.0, 0.0) * fall + Vector3.UP * 30.0 * oeffnen
	var schnell: bool = rolle in ["blocken", "konter", "ausweichen"]
	var gewicht: float = 1.0 - exp(-delta * (44.0 if schnell else 23.0))
	# Mit dem Absenken des Schwerpunkts erst Schwung aufnehmen. Bei
	# bestehender Deckung folgt der Arm sofort dem Treffer.
	if rolle == "blocken" and _deckung < 1.0 and _aufprall <= 0.0:
		gewicht = 1.0 - exp(-delta * 69.0 * smoothstep(0.0, 0.96, _deckung))
	elif rolle in ["stehen", "laufen"] and _deckung > 0.0:
		rahmen = rahmen.slerp(Basis.IDENTITY, smoothstep(0.0, 1.0, _deckung))
		gewicht = 1.0 - exp(-delta * 37.0 * (1.0 - _deckung))
	_armwinkel = _armwinkel.lerp(arm, gewicht)
	_schildwinkel = _schildwinkel.lerp(schild, gewicht)
	arm = _armwinkel
	schild = _schildwinkel
	# Die Brust steht beim Wechsel noch quer. Aus der letzten sichtbaren
	# Armhaltung in den Stand oder Lauf blenden, samt Drehung der Brust.
	if rolle in ["feuerlanze", "stoss"]:
		_arm_vorn = arm
		_schild_vorn = schild
		_rueckholen = 1.0
	elif _rueckholen > 0.0 and rolle in ["stehen", "laufen"]:
		_rueckholen = maxf(0.0, _rueckholen - delta / 0.12)
		var anteil: float = smoothstep(0.0, 1.0, _rueckholen)
		rahmen = rahmen.slerp(Basis.IDENTITY, smoothstep(0.0, 0.65, _rueckholen))
		arm = arm.lerp(_arm_vorn, anteil)
		schild = schild.lerp(_schild_vorn, anteil)
	else:
		_rueckholen = 0.0
	_drehe(15, rahmen * Basis.from_euler(arm * PI / 180.0) * _oberarm)
	_drehe(16, rahmen * Basis.from_euler(schild * PI / 180.0) * _unterarm)
	for knochen: int in _griff:
		skelett.set_bone_pose_rotation(knochen, _griff[knochen])


func _koerper(held: Held, delta: float) -> void:
	var rolle: String = held.rolle()
	var clip: String = _figur.clips.get(rolle, "")
	var wechsel: bool = rolle != _gespielte_rolle
	if wechsel:
		_wechsel(rolle, clip)
	if not animation.is_playing():
		return
	# Die Überblendung beginnt mit dem Zustandswechsel. Die Zeit im
	# neuen Clip zählt wie die Zeit der Aktion erst ab dem Folgetakt.
	if wechsel and _ausgang.is_empty():
		animation.advance(delta)
		animation.seek(0.0)
		return
	var schritt: float = delta
	if clip == "ual1/Jog_Fwd":
		# Den ganzen Clip gemeinsam beschleunigen. Auch an einer Wand
		# weiter auslaufen und nach einem Rückstoß nicht ins Trippeln geraten.
		schritt *= clampf(held.get_real_velocity().length() / LAUFTEMPO, 0.85, 1.20)
	elif clip == "ual2/Sword_Block" and animation.current_animation_position >= 0.63:
		# Die zweite Hälfte des Clips senkt die Waffe schon wieder.
		return
	elif KONTAKT.has(clip):
		schritt = _hieb(held, clip, schritt)
	animation.advance(schritt)
	if not _ausgang.is_empty():
		_uebergang += delta
		var gewicht: float = smoothstep(0.0, 0.115, _uebergang)
		for i: int in _ausgang.size():
			skelett.set_bone_pose(i, _ausgang[i].interpolate_with(skelett.get_bone_pose(i), gewicht))
		if gewicht >= 1.0:
			_ausgang.clear()
	var sturz: bool = clip == "ual1/Death01"
	if sturz:
		_fallhoehe()
	if KONTAKT.has(clip) or clip == "ual1/Roll" or sturz:
		_klinge_abfangen(sturz)


func _wechsel(rolle: String, clip: String) -> void:
	# Hieb, ein kurzer Schritt und gleich wieder Stand. Godot mischt sonst
	# noch einmal die alte Schlagpose ein. Nur aus der sichtbaren Pose in
	# den nächsten Clip blenden, auch wenn der Lauf sofort wieder endet.
	var nach_hieb: bool = KONTAKT.has(_figur.clips.get(_gespielte_rolle, ""))
	var auslaufen: bool = nach_hieb or not _ausgang.is_empty()
	_ausgang.clear()
	if auslaufen and rolle in ["laufen", "stehen", "blocken"] and not clip.is_empty():
		for i: int in skelett.get_bone_count():
			_ausgang.append(skelett.get_bone_pose(i))
		_uebergang = 0.0
		animation.stop(true)
		_gespielte_rolle = rolle
		animation.play(clip, 0.0, _figur.tempo.get(clip, 1.0))
	else:
		spiele(rolle)


func _hieb(held: Held, clip: String, delta: float) -> float:
	var ausholen: float
	var nachlauf: float
	match held.zustand:
		Held.Zustand.SCHLAG:
			ausholen = held.werte.schlag_ausholen[held._schlag_nr]
			nachlauf = held.werte.schlag_nachlauf[held._schlag_nr]
		Held.Zustand.SCHWER:
			ausholen = held.werte.schwer_ausholen
			nachlauf = held.werte.schwer_nachlauf
		Held.Zustand.FAEHIGKEIT:
			ausholen = held.werte.rundumschlag_ausholen
			nachlauf = held.werte.rundumschlag_nachlauf
		_:
			return delta
	# Beim ersten Physikschritt mit Wirkung genau den Kontakt zeigen.
	# Den Rest des Clips auf die Erholung verteilen, damit der Arm ausläuft.
	var kontakt: float = KONTAKT[clip]
	var ziel: float = kontakt
	if not held._getroffen and ausholen > 0.0:
		ziel *= held._zeit / ausholen
	elif held._zeit - delta >= ausholen and nachlauf > 0.0:
		ziel = lerpf(kontakt, animation.current_animation_length, (held._zeit - ausholen) / nachlauf)
	var tempo: float = animation.get_playing_speed()
	return maxf(0.0, ziel - animation.current_animation_position) / tempo if tempo > 0.0 else delta


func _fallhoehe() -> void:
	# Im Clip sinkt die breitere Nachhut in den Stein. Beim Aufprall
	# erst die Hüfte und dann die gepanzerte Schulter abstützen.
	var schulter: float = skelett.get_bone_global_pose(_schulter).origin.y * _figur.groesse
	var huefte: float = 0.076 * smoothstep(0.76, 0.91, animation.current_animation_position)
	var hub: float = maxf(huefte, 0.184 - schulter)
	_becken(Vector3.UP * hub)


func _klinge_abfangen(sturz: bool) -> void:
	# Wo die lange Klinge unter den Boden schwingen würde, das Handgelenk
	# gerade so weit anheben, dass die Spitze den Stein streift.
	if _spitze.is_zero_approx() or _hand < 0:
		return
	var hand := skelett.get_bone_global_pose(_hand)
	var arm: Vector3 = hand.basis * _spitze
	var hoehe: float = (0.008 if sturz else 0.045) / _figur.groesse - hand.origin.y
	if arm.y >= hoehe:
		return
	var achse := arm.cross(Vector3.UP).normalized()
	if achse.is_zero_approx():
		return
	var winkel: float = asin(clampf(hoehe / arm.length(), -1.0, 1.0)) - asin(arm.normalized().y)
	var eltern := skelett.get_bone_global_pose(skelett.get_bone_parent(_hand))
	# Im Liegen auch die Parierstange flach aufsetzen.
	var kippen: float = 0.43 * smoothstep(1.04, 1.21, animation.current_animation_position) if sturz else 0.0
	var lokal: Basis = eltern.basis.inverse() * hand.basis.rotated(arm.normalized(), kippen).rotated(achse, winkel)
	skelett.set_bone_pose_rotation(_hand, lokal.orthonormalized().get_rotation_quaternion())
