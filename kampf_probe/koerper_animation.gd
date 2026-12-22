class_name KoerperAnimation
extends Figur.Exemplar
## Gemeinsame Knochen, Posen und Gelenke des Imps und des Hexers.
## Ziele und Abstände liegen im Raum der Figur, in Metern.

# Die Ketten liegen bei Imp und Hexer direkt hintereinander. Die IK geht vom
# Fuß zwei Knochen zurück zum Oberschenkel und zwei weiter zur Zehenspitze.
const KNOCHEN: Dictionary[int, String] = {
	0: "Hips", 1: "LeftUpperLeg", 2: "LeftLowerLeg", 3: "LeftFoot",
	4: "LeftToes", 5: "mixamorig_LeftToe_End", 6: "RightUpperLeg", 7: "RightLowerLeg",
	8: "RightFoot", 9: "RightToes", 10: "mixamorig_RightToe_End",
	11: "Spine", 12: "Chest", 13: "UpperChest", 14: "LeftShoulder",
	15: "LeftUpperArm", 16: "LeftLowerArm", 17: "LeftHand", 38: "Neck", 39: "Head",
	41: "RightShoulder", 42: "RightUpperArm", 43: "RightLowerArm", 44: "RightHand",
}
const BEINE: Array[int] = [3, 8]
const GLIEDER: Array[int] = [0, 1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 38, 39, 41, 42, 43, 44]

var _letzte: Array[Transform3D] = []
var _vorletzte: Array[Transform3D] = []


static func skelett_passt(skelett_der_figur: Skeleton3D) -> bool:
	for k: int in KNOCHEN:
		if skelett_der_figur.find_bone(KNOCHEN[k]) != k:
			return false
	return true


func _merken() -> void:
	# Die zwei Posen bleiben für Übergänge erhalten. Den älteren Puffer
	# überschreiben, sobald die nächste Pose vorliegt.
	var frei := _vorletzte
	_vorletzte = _letzte
	_letzte = frei
	if _letzte.is_empty():
		_letzte.resize(GLIEDER.size())
	for i: int in GLIEDER.size():
		_letzte[i] = skelett.get_bone_pose(GLIEDER[i])


func _pose(k: int) -> Transform3D:
	var tr := skelett.get_bone_global_pose(k)
	tr.origin *= _figur.groesse
	return tr


func _drehe(k: int, b: Basis) -> void:
	var parent := skelett.get_bone_parent(k)
	var lokal: Basis = skelett.get_bone_global_pose(parent).basis.inverse() * b if parent >= 0 else b
	skelett.set_bone_pose_rotation(k, lokal.orthonormalized().get_rotation_quaternion())


func _kippe(k: int, x: float, y: float, z: float) -> void:
	_drehe(k, Basis.from_euler(Vector3(x, y, z)) * skelett.get_bone_global_pose(k).basis)


func _becken(delta: Vector3) -> void:
	skelett.set_bone_pose_position(0, skelett.get_bone_pose_position(0) + delta / _figur.groesse)


# Annäherung zum Ziel ohne Streckung der Glieder, mit dem Gelenk auf der Seite der Ausgangspose.
func _glied_ausrichten(k: int, ziel: Transform3D, pol: Vector3) -> void:
	var a := _pose(k - 2)
	var b := _pose(k - 1)
	var c := _pose(k)
	var u: Vector3 = b.origin - a.origin
	var v: Vector3 = c.origin - b.origin
	var la: float = u.length()
	var lb: float = v.length()
	var z: Vector3 = ziel.origin - a.origin
	var d: float = clampf(z.length(), absf(la - lb) + 0.004, la + lb - 0.002)
	var n: Vector3 = z.normalized()
	if pol.is_zero_approx():
		pol = u.slide((u + v).normalized())
	pol = pol.slide(n).normalized()
	if pol.length_squared() < 0.5:
		return
	var x: float = (la * la + d * d - lb * lb) / (2.0 * d)
	var y: Vector3 = n * x + pol * sqrt(maxf(0.0, la * la - x * x))
	_drehe(k - 2, Basis(Quaternion(u.normalized(), y.normalized())) * a.basis)
	_drehe(k - 1, Basis(Quaternion(v.normalized(), (n * d - y).normalized())) * b.basis)
	_drehe(k, ziel.basis)


## Die rechte Klaue trifft auf der letzten Strecke des Bogens. Das Ziel
## bleibt beim Ausholen stehen, damit ein Ausweichschritt vorbeiführt.
func _zum_ziel(ziel: Vector3, zeit: float, waechter: bool) -> void:
	var dauer := 0.146 if waechter else 0.106
	var u := zeit / dauer
	var auslauf := waechter and zeit > 0.0
	if zeit <= -dauer or zeit >= (0.375 if waechter else dauer):
		return
	var anteil := 1.0 - smoothstep(0.13, 1.0, absf(u))
	if auslauf:
		# Die Klaue schneidet unter der Schulter quer weiter. Erst außen
		# neben dem Rumpf übernimmt die Deckung wieder den Arm.
		anteil = 1.0 - smoothstep(0.193, 0.375, zeit)
		u = 0.674 * (1.0 - exp(-u / 0.674))
	var hoch := 1.384 if waechter else 1.133
	var laenge := 0.565 if waechter else 0.245
	var kreis := 1.28 if waechter else 0.87
	var winkel := u * (1.32 if waechter else 1.51)
	var richtung := Vector3(sin(winkel), -0.46 if waechter else -0.23, cos(winkel)).normalized()
	var versatz := -0.164 if waechter else 0.0
	var punkt := Vector3(ziel.x + versatz + kreis * sin(winkel), hoch - u * (0.826 if waechter else 0.34),
			ziel.z - (0.274 if waechter else 0.145) - kreis * (1.0 - cos(winkel)) - 0.11 * smoothstep(0.0, 0.24, -u))
	var pose := _pose(44)
	var drehung := Basis(Quaternion(pose.basis.y.normalized(), richtung))
	var hand := Transform3D(drehung * pose.basis, punkt - richtung * laenge)
	if auslauf:
		var rueckzug := smoothstep(0.071, 0.304, zeit)
		hand.origin = hand.origin.lerp(Vector3(-0.96, 1.14, 0.245), rueckzug)
		hand.basis = hand.basis.orthonormalized().slerp(pose.basis.orthonormalized(), rueckzug)
	var schulter := _pose(42).origin
	var pol := (_pose(43).origin - schulter).slide((pose.origin - schulter).normalized())
	var aussen := Vector3(-1.0, -0.15 if waechter else -0.61, -0.35)
	_glied_ausrichten(44, pose.interpolate_with(hand, anteil), pol.normalized().slerp(aussen.normalized(), anteil))
