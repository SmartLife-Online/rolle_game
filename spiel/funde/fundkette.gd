class_name Fundkette
extends Node3D
## Eine Kette aus den Gliedern der abgenommenen Fessel. Bis zum Riss liegt
## jedes Glied genau an seinem Platz, danach schwingt und fällt die Kette vor
## dem Pfeiler. Punkt 0 ist der Ring am Pfeiler, die übrigen sind die Glieder
## bis zur Hand.

## Vor dieser Ebene bleiben die Glieder, dahinter stehen Pfeiler und Wand.
const VORN: float = -0.455

var punkte := PackedVector3Array()
## Je Punkt. Schmelzende Glieder werden kleiner.
var groesse := PackedFloat32Array()
var frei: bool = false
## Kein Zug zwischen Punkt i und i + 1.
var gerissen: Dictionary[int, bool] = {}
## Fallbeschleunigung. Gefrorene Ketten steigen auf.
var fall: float = -13.0
var _ruhe := PackedVector3Array()
var _alt := PackedVector3Array()
var _laengen := PackedFloat32Array()
var _dreh: Array[Quaternion] = []
var _achse := PackedVector3Array()
var _wurzel: int = 0
var _glieder: Array[MeshInstance3D] = []


## `netze` und `mitten` nennen die Glieder vom Ring zur Hand.
func _init(ring: Vector3, netze: Array[ArrayMesh], mitten: PackedVector3Array, eisen: Material) -> void:
	punkte.append(ring)
	punkte.append_array(mitten)
	_ruhe = punkte.duplicate()
	_alt = punkte.duplicate()
	groesse.resize(punkte.size())
	groesse.fill(1.0)
	for i: int in punkte.size():
		_dreh.append(Quaternion.IDENTITY)
		_achse.append(Vector3(sin(i * 2.3), cos(i * 1.7), sin(i * 4.1)).normalized())
		if i > 0:
			_laengen.append(punkte[i - 1].distance_to(punkte[i]))
	for netz: ArrayMesh in netze:
		var glied := MeshInstance3D.new()
		glied.mesh = netz
		glied.material_override = eisen
		_glieder.append(glied)
		add_child(glied)


## Trennt die Kette zwischen Punkt `stelle` und dem nächsten und stößt die
## Enden mit `schwung` auseinander.
func reisse(stelle: int, schwung: Vector3, wurzel_fest: bool = true) -> void:
	frei = true
	gerissen[stelle] = true
	_wurzel = 0 if wurzel_fest else -1
	for i: int in range(1, punkte.size()):
		var nah: float = exp(-0.5 * absf(i - stelle - 0.5))
		_alt[i] = _alt[i] - schwung * nah * (1.0 if i > stelle else -0.35) / 120.0


## Die Kette lange nach dem Riss bei `stelle`: Ihr Rest hängt am Pfeiler, die
## übrigen Glieder liegen davor.
func haenge(stelle: int) -> void:
	frei = true
	gerissen[stelle] = true
	for i: int in range(1, punkte.size()):
		if i <= stelle:
			punkte[i] = punkte[i - 1] - Vector3(0, _laengen[i - 1], 0)
			punkte[i].z = maxf(punkte[i].z, minf(VORN, _ruhe[i].z))
		else:
			punkte[i] = Vector3(_ruhe[i].x + signf(_ruhe[i].x) * 0.55 + 0.03 * sin(i * 2.7), 0.045, _ruhe[i].z + 0.45)
	zeichne()


## Ein Überzug für alle Glieder, etwa Eis.
func ueberziehe(stoff: Material) -> void:
	for glied: MeshInstance3D in _glieder:
		glied.material_overlay = stoff


func schritt(delta: float) -> void:
	if not frei or delta <= 0.0:
		return
	var schritte: int = clampi(ceili(delta * 120.0), 1, 4)
	var h: float = delta / schritte
	for s: int in schritte:
		for i: int in range(1, punkte.size()):
			var neu: Vector3 = punkte[i] + (punkte[i] - _alt[i]) * 0.988 + Vector3(0, fall, 0) * h * h
			if neu.y < 0.045:
				neu.y = 0.045
				# Liegende Glieder reiben sich aus.
				neu.x = lerpf(punkte[i].x, neu.x, 0.55)
				neu.z = lerpf(punkte[i].z, neu.z, 0.55)
			neu.z = maxf(neu.z, minf(VORN, _ruhe[i].z))
			_alt[i] = punkte[i]
			punkte[i] = neu
			if _einzeln(i) and neu.y > 0.05:
				_dreh[i] = (Quaternion(_achse[i], h * 7.0) * _dreh[i]).normalized()
		for lauf: int in 7:
			for i: int in punkte.size() - 1:
				if gerissen.has(i):
					continue
				var weg: Vector3 = punkte[i + 1] - punkte[i]
				var zug: Vector3 = weg * (1.0 - _laengen[i] / maxf(0.0001, weg.length()))
				if i == 0 and _wurzel == 0:
					punkte[1] -= zug
				else:
					punkte[i] += zug * 0.5
					punkte[i + 1] -= zug * 0.5


func _einzeln(i: int) -> bool:
	return gerissen.has(i - 1) and (gerissen.has(i) or i == punkte.size() - 1)


func zeichne() -> void:
	for i: int in range(1, punkte.size()):
		var a: int = i - 1 if not gerissen.has(i - 1) else i
		var b: int = i + 1 if i + 1 < punkte.size() and not gerissen.has(i) else i
		if a != b:
			_dreh[i] = Quaternion((_ruhe[b] - _ruhe[a]).normalized(), (punkte[b] - punkte[a]).normalized())
		var basis_jetzt := Basis(_dreh[i]).scaled(Vector3.ONE * maxf(0.001, groesse[i]))
		_glieder[i - 1].transform = Transform3D(basis_jetzt, punkte[i] - basis_jetzt * _ruhe[i])
