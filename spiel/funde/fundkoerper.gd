class_name Fundkoerper
extends RefCounted
## Führt das Skelett einer befreiten Figur aus ihrer letzten Ruhehaltung durch
## Schlüsselhaltungen. Eine Haltung nennt je Knochen die Richtung zu seinem Kind
## im Raum der Figur: x zu ihrer Linken, y hoch, z nach vorn. Fuß oder Knie
## bleiben am Boden, der Anker hält seinen Ort.

## Knochen und das Kind, das seine Richtung bestimmt, Eltern zuerst.
const KINDER: Dictionary[int, int] = {
	0: 11, 1: 2, 2: 3, 3: 4, 6: 7, 7: 8, 8: 9, 11: 12, 12: 13, 13: 38, 38: 39, 39: 40,
	14: 15, 15: 16, 16: 17, 17: 22, 41: 42, 42: 43, 43: 44, 44: 49,
}
## Höhe über dem Boden, auf der diese Knochen aufliegen.
const SOHLEN: Dictionary[int, float] = {2: 0.086, 3: 0.1, 4: 0.035, 7: 0.086, 8: 0.1, 9: 0.035}
## Verzug je Knochen in Anteilen der Dauer: Die Glieder folgen dem Rumpf.
const VERZUG: Dictionary[int, float] = {
	11: 0.03, 12: 0.06, 13: 0.09, 38: 0.13, 39: 0.17, 14: 0.05, 15: 0.08, 16: 0.16, 17: 0.24, 41: 0.05, 42: 0.08, 43: 0.16, 44: 0.24,
}


class Schluessel:
	var beginn: float
	var dauer: float
	var haltung: Dictionary[int, Vector3]
	var anker: int = -1
	var blick: float = 0.0
	var schweben: float = 0.0
	var begonnen: bool = false


## Ein Fuß bleibt am Boden, bis er ab `halten` (Anteil) in die Haltung tritt.
class Schritt:
	var rechts: bool
	var beginn: float
	var dauer: float
	var halten: float
	var hub: float
	var knoechel: Vector3
	var zehen: Vector3
	var begonnen: bool = false


var skelett: Skeleton3D
var orte: Dictionary[int, Vector3] = {}
var drehung: Dictionary[int, Quaternion] = {}
var _ruhe: Dictionary[int, Vector3] = {}
var _start: Dictionary[int, Quaternion] = {}
var _startort: Vector3
var _schluessel: Array[Schluessel] = []
var _schritte: Array[Schritt] = []
var _anker: int = -1
var _tief: float = 0.0
var _ankerort: Vector2


static func passt(s: Skeleton3D) -> bool:
	return s != null and s.get_bone_count() > 49 and s.find_bone("Hips") == 0 and s.find_bone("RightHand") == 44 and s.find_bone("LeftHand") == 17


func _init(s: Skeleton3D) -> void:
	skelett = s
	for k: int in s.get_bone_count():
		var ort: Transform3D = s.get_bone_rest(k)
		_ruhe[k] = ort.origin + (_ruhe[s.get_bone_parent(k)] if s.get_bone_parent(k) >= 0 else Vector3.ZERO)
	_startort = s.get_bone_pose_position(0)
	for k: int in KINDER:
		_start[k] = s.get_bone_global_pose(k).basis.get_rotation_quaternion()


func schluessel(beginn: float, dauer: float, haltung: Dictionary[int, Vector3], anker: int = -1, blick: float = 0.0, schweben: float = 0.0) -> void:
	var neu := Schluessel.new()
	neu.beginn = beginn
	neu.dauer = dauer
	neu.haltung = haltung
	neu.anker = anker
	neu.blick = blick
	neu.schweben = schweben
	_schluessel.append(neu)


## Führt einen Fuß, während die Haltung wechselt.
func schritt(rechts: bool, beginn: float, dauer: float, halten: float, hub: float) -> void:
	var neu := Schritt.new()
	neu.rechts = rechts
	neu.beginn = beginn
	neu.dauer = dauer
	neu.halten = halten
	neu.hub = hub
	_schritte.append(neu)


func stelle(t: float) -> void:
	for s: Schritt in _schritte:
		if t > s.beginn and not s.begonnen and not orte.is_empty():
			s.begonnen = true
			s.knoechel = orte[8 if s.rechts else 3]
			s.zehen = orte[9 if s.rechts else 4]
	drehung = _start.duplicate()
	var schweben: float = 0.0
	var boden: float = 0.0
	for s: Schluessel in _schluessel:
		if t <= s.beginn:
			continue
		if not s.begonnen:
			s.begonnen = true
			if s.anker >= 0 and orte.has(s.anker):
				_anker = s.anker
				_ankerort = Vector2(orte[s.anker].x, orte[s.anker].z)
		var anteil: float = (t - s.beginn) / s.dauer
		schweben = lerpf(schweben, s.schweben, _sanft(anteil))
		boden = maxf(boden, _sanft(anteil * 2.0))
		for k: int in s.haltung:
			var von: Vector3 = (_ruhe[KINDER[k]] - _ruhe[k]).normalized()
			var ziel := Quaternion(von, s.haltung[k].normalized())
			if k == 39 or k == 38:
				ziel = Quaternion(Vector3.UP, s.blick * (1.0 if k == 39 else 0.4)) * ziel
			drehung[k] = drehung[k].slerp(ziel, _sanft(anteil * 1.24 - VERZUG.get(k, 0.0)))
	var atem: float = sin(t * 2.6) * 0.012
	drehung[12] = Quaternion(Vector3.RIGHT, atem) * drehung[12]
	_rechne(_startort)
	# Der tiefste Auflagepunkt steht auf dem Boden, danach folgt der Anker.
	var tief: float = INF
	for k: int in SOHLEN:
		if _im_schritt(k, t):
			continue
		tief = minf(tief, orte[k].y - SOHLEN[k])
	if is_inf(tief):
		tief = _tief
	_tief = tief
	var huefte: Vector3 = _startort + Vector3(0, -tief * boden + schweben, 0)
	if _anker >= 0:
		huefte.x += _ankerort.x - orte[_anker].x
		huefte.z += _ankerort.y - orte[_anker].z
	var versatz: Vector3 = huefte - _startort
	for k: int in orte:
		orte[k] += versatz
	for s: Schritt in _schritte:
		if s.begonnen and t < s.beginn + s.dauer:
			_fuehre_fuss(s, (t - s.beginn) / s.dauer)
	skelett.set_bone_pose_position(0, huefte)
	for k: int in KINDER:
		var eltern: int = skelett.get_bone_parent(k)
		skelett.set_bone_pose_rotation(k, (_eltern_drehung(eltern).inverse() * drehung[k]).normalized())


func _im_schritt(k: int, t: float) -> bool:
	for s: Schritt in _schritte:
		if s.begonnen and t < s.beginn + s.dauer and k in ([7, 8, 9] if s.rechts else [2, 3, 4]):
			return true
	return false


# Ober- und Unterschenkel folgen dem geführten Knöchel, das Knie zeigt nach vorn.
func _fuehre_fuss(s: Schritt, u: float) -> void:
	var k: int = 6 if s.rechts else 1
	var gang: float = _sanft((u - s.halten) / (1.0 - s.halten))
	# Erst rollt der Fuß auf die Zehen, dann hebt er ab.
	var rollen: float = _sanft(u / 0.3) if s.halten > 0.0 else 0.0
	var zehen := Vector3(s.zehen.x, lerpf(s.zehen.y, 0.035, rollen), s.zehen.z + 0.06 * rollen)
	var knoechel: Vector3 = s.knoechel.lerp(zehen + Vector3(-0.01, 0.17, -0.06), rollen)
	var bogen := Vector3(0, s.hub * sin(PI * gang), 0)
	zehen = zehen.lerp(orte[k + 3], gang) + bogen * 0.6
	knoechel = knoechel.lerp(orte[k + 2], gang) + bogen
	var oben: float = (_ruhe[k + 1] - _ruhe[k]).length()
	var unten: float = (_ruhe[k + 2] - _ruhe[k + 1]).length()
	var huefte: Vector3 = orte[k]
	# Reicht das Bein nicht mehr hin, schleift der Fuß nach, statt abzuheben.
	var reichweite: float = (oben + unten) * 0.985
	var flach := Vector2(knoechel.x - huefte.x, knoechel.z - huefte.z)
	var hoechstens: float = sqrt(maxf(0.0, reichweite * reichweite - pow(huefte.y - knoechel.y, 2.0)))
	if flach.length() > hoechstens:
		var nach: Vector2 = flach * (hoechstens / flach.length() - 1.0)
		knoechel += Vector3(nach.x, 0, nach.y)
		zehen += Vector3(nach.x, 0, nach.y)
	var weg: Vector3 = (knoechel - huefte).normalized()
	var weite: float = clampf(knoechel.distance_to(huefte), 0.08, (oben + unten) * 0.999)
	var a: float = (oben * oben - unten * unten + weite * weite) / (2.0 * weite)
	var quer: Vector3 = Vector3(-0.12 if s.rechts else 0.12, 0.25, 1.0).slide(weg).normalized()
	var knie: Vector3 = huefte + weg * a + quer * sqrt(maxf(0.0, oben * oben - a * a))
	knoechel = huefte + weg * weite
	drehung[k] = Quaternion((_ruhe[k + 1] - _ruhe[k]).normalized(), (knie - huefte).normalized())
	drehung[k + 1] = Quaternion((_ruhe[k + 2] - _ruhe[k + 1]).normalized(), (knoechel - knie).normalized())
	drehung[k + 2] = Quaternion((_ruhe[k + 3] - _ruhe[k + 2]).normalized(), (zehen - knoechel).normalized())
	orte[k + 1] = knie
	orte[k + 2] = knoechel
	orte[k + 3] = knoechel + drehung[k + 2] * (_ruhe[k + 3] - _ruhe[k + 2])


func hand(rechts: bool) -> Vector3:
	var k: int = 44 if rechts else 17
	return orte[k] + drehung[k] * (_ruhe[KINDER[k]] - _ruhe[k]) * 0.75


func _eltern_drehung(k: int) -> Quaternion:
	while k >= 0 and not drehung.has(k):
		k = skelett.get_bone_parent(k)
	return drehung[k] if k >= 0 else Quaternion.IDENTITY


func _rechne(huefte: Vector3) -> void:
	orte[0] = huefte
	for k: int in [1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 38, 39, 14, 15, 16, 17, 41, 42, 43, 44]:
		var e: int = skelett.get_bone_parent(k)
		orte[k] = orte[e] + _eltern_drehung(e) * (_ruhe[k] - _ruhe[e])


static func _sanft(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)
