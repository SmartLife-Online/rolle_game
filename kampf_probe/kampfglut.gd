class_name Kampfglut
extends Node3D
## Sicht der Nachhut auf die abgeschlossene Kampfbewegung. Die Knoten
## bleiben am Helden, alle abgelösten Effekte in Weltkoordinaten.

const FEUER := Color(1.0, 0.13, 0.008)
const BLUT := Color(1.0, 0.015, 0.006)
const ASCHE := Color(0.39, 0.35, 0.32, 0.23)

var huelle := MeshInstance3D.new()
var _held: Held
var _klinge: Klingenschweif
var _spur := Glutspur.new()
var _staub := Glutpartikel.new()
var _wellen: Array[Glutwelle] = []
var _schutz := ShaderMaterial.new()
var _bastion := ShaderMaterial.new()
var _brand := OmniLight3D.new()
var _puls := OmniLight3D.new()
var _aufprall: float = 0.0
var _vorher := Vector3.INF
var _rollt: bool = false
var _skelett: Skeleton3D
var _brust: int = -1


func _init(held: Held, schwert: MeshInstance3D, material: StandardMaterial3D) -> void:
	name = "Kampfglut"
	_held = held
	_klinge = Klingenschweif.new(schwert)
	top_level = true
	process_priority = 10
	add_child(_spur)
	for licht: OmniLight3D in [_brand, _puls]:
		licht.light_energy = 0.0
		licht.omni_range = 3.6
		licht.visible = false
		add_child(licht)
	_schutz.shader = preload("res://kampf_probe/schutzsaum.gdshader")
	# Die vorhandene Trefferfärbung ist pro Figur isoliert, auch an den Waffen.
	material.next_pass = _schutz
	if held._exemplar != null:
		_skelett = held._exemplar.skelett
		_brust = _skelett.find_bone("Chest")
	_bastion.shader = preload("res://kampf_probe/glutbastion.gdshader")
	# Schmale Rippen über den durchsichtigen Bodenwarnungen (Priorität 1 und 2).
	_bastion.render_priority = 3
	var schale := SphereMesh.new()
	schale.radius = held.werte.held_radius + 0.64
	schale.height = 2.45
	huelle.mesh = schale
	huelle.material_override = _bastion
	huelle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	huelle.visible = false
	add_child(huelle)


func leeren() -> void:
	_spur.zeichnen()
	_staub.teile.clear()
	_klinge.trennen()
	_wellen.clear()
	_aufprall = 0.0
	_rollt = false
	_schutz.set_shader_parameter("schutz", 0.0)
	huelle.visible = false
	for licht: OmniLight3D in [_brand, _puls]:
		licht.visible = false
		licht.light_energy = 0.0


func _kern() -> Vector3:
	if _brust >= 0:
		return _skelett.global_transform * _skelett.get_bone_global_pose(_brust) * Vector3(0, 0.08, 0.14)
	return _held.global_position + Vector3.UP*1.16 + _held.blick*0.22


func _licht(licht: OmniLight3D, ort: Vector3, farbe: Color, energie: float) -> void:
	licht.position = ort
	licht.light_color = farbe
	licht.light_energy = energie
	licht.visible = true


func ausloesen(radius: float, grad: float) -> void:
	var w := Glutwelle.new(_held, radius, grad)
	_wellen.append(w)
	if w.art == "stoss":
		var kern: Vector3 = _kern()
		_staub.aufblitzen(kern, w.farbe, 1.22, 0.2)
		_licht(_puls, kern, w.farbe, 3.2)
	elif w.art != "konter":
		_licht(_puls, w.ort + w.richtung*1.45 + Vector3.UP*0.96, w.farbe, 0.46+1.9*w.kraft)
	if grad < 360.0 and w.art != "schwer":
		return
	var zufall: RandomNumberGenerator = _staub.zufall
	for i: int in (46 if grad >= 360.0 else 17):
		var winkel: float = zufall.randf_range(-0.49, 0.49)*w.winkel
		var radial: Vector3 = w.richtung.rotated(Vector3.UP, winkel)
		var ort: Vector3 = w.ort + radial * radius * zufall.randf_range(0.38, 0.98) + Vector3.UP*0.17
		if w.art == "stoss":
			_staub.spruehen(ort, radial + Vector3.UP*0.53, ASCHE if i%2 else w.farbe, 1, 6.4, 0.56, 6.0)
		else:
			var drift: Vector3 = radial.cross(Vector3.UP) if w.art == "rundumschlag" else radial
			_staub.spruehen(ort, drift+Vector3.UP*0.5, Color(w.farbe, w.kraft), 1, 5.3, 0.48)


## Nur aus den drei bestehenden Trefferschleifen aufrufen, vor Rückstoß und Tod.
func kontakt(ziel: Gegner, von: Vector3, flug: Vector3 = Vector3.ZERO) -> void:
	var lanze: bool = flug != Vector3.ZERO
	var richtung: Vector3 = (ziel.global_position - von).slide(Vector3.UP).normalized()
	var punkt: Vector3 = ziel.global_position - richtung * ziel.radius * 0.88
	punkt.y += 0.67 if ziel.art == Gegner.Art.IMP else 1.03
	var farbe: Color = FEUER
	var kraft: float = 0.59
	if lanze:
		richtung = flug
	elif not _wellen.is_empty():
		farbe = _wellen.back().farbe
		kraft = _wellen.back().kraft
		if _wellen.back().art == "konter" and ziel.figur != null:
			# Beim Nachsetzen befindet sich der taumelnde Oberkörper hinter
			# dem vorderen Rand der Kapsel.
			var skelett: Skeleton3D = ziel.figur.skelett
			var brust: int = skelett.find_bone("Chest")
			if brust >= 0:
				punkt = skelett.global_transform * skelett.get_bone_global_pose(brust).origin
				punkt += _held.probe.kamera_ausrichtung().z * ziel.radius
	_staub.aufblitzen(punkt, farbe, 0.45+kraft*0.43)
	_staub.spruehen(punkt, richtung*0.43+Vector3.UP*0.32, farbe, 6+int(9*kraft), 5.2+kraft*3.4, 1.05)


func flugfunken(ort: Vector3, richtung: Vector3) -> void:
	_staub.spruehen(ort, -richtung*0.55, FEUER, 2, 4.2, 0.75, 4.3, 0.023)


func lanzenende(ort: Vector3, normale: Vector3, richtung: Vector3) -> void:
	if normale != Vector3.ZERO:
		var kontaktpunkt: Vector3 = ort + normale*0.065
		_staub.aufblitzen(kontaktpunkt, FEUER, 1.03, 0.19)
		_staub.spruehen(kontaktpunkt, normale+Vector3.UP*0.26, FEUER, 23, 6.7, 0.91)
		_licht(_puls, ort + normale*0.32, FEUER, 1.78)
	else:
		# Ausbrennen statt einer zweiten Explosion am Ende der Reichweite.
		_staub.spruehen(ort-richtung*0.16, richtung*0.44+Vector3.UP*0.13, FEUER, 6, 2.1, 0.27, 0.8)
	_staub.ausbrennen(ort, richtung, FEUER)


func bastion_beginnen() -> void:
	huelle.visible = true
	_staub.aufblitzen(_kern(), Color(1.0, 0.43, 0.06), 0.77, 0.22)
	for i: int in 18:
		var achse: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, TAU*i/18.0)
		_staub.spruehen(_held.global_position + achse*0.89 + Vector3.UP*0.17, Vector3.UP,
				Color(0.29, 0.65, 1.0), 1, 6.4, 0.23, 4.1)


func verletzt(quelle: Vector3, block: bool) -> void:
	var richtung: Vector3 = (quelle-_held.global_position).slide(Vector3.UP).normalized()
	var ort: Vector3 = _kern() + richtung * 0.29
	var kraft: float = 0.39 if block else 1.0
	if _held.hat_glutbastion():
		_aufprall = 1.0
		_bastion.set_shader_parameter("richtung", richtung)
	_staub.aufblitzen(ort, Color(BLUT, kraft), 0.88, 0.17)
	_staub.spruehen(ort, -richtung*0.56+Vector3.UP*0.3, Color(BLUT, kraft), 4 if block else 13, 5.2, 1.15)
	_licht(_puls, ort, BLUT, 1.07*kraft)


func _rolle(ort: Vector3) -> void:
	var weg: Vector3 = ort-_vorher if _rollt else Vector3.ZERO
	var achse: Vector3 = _held._ausweich_richtung
	var seite: Vector3 = achse.cross(Vector3.UP)
	for i: int in [-1, 1]:
		var fuss: Vector3 = ort + seite*i*0.23 + Vector3.UP*0.13
		var richtung: Vector3 = seite*i*0.58 - achse + Vector3.UP*0.38
		_staub.spruehen(fuss, richtung, ASCHE, 3, 3.4, 0.51, 2.3, 0.092)
		if _rollt and weg.length_squared() > 0.001:
			_staub.spruehen(fuss-weg, richtung, Color(1.0, 0.19, 0.027, 0.5), 1, 4.2, 0.56, 5.1)
		else:
			_staub.spruehen(fuss, richtung, ASCHE, 5, 3.7, 0.7, 3.3, 0.12)


func _waffenlicht(delta: float) -> void:
	for licht: OmniLight3D in [_puls, _brand]:
		if licht.visible:
			licht.light_energy *= exp(-delta*16.0)
			licht.visible = licht.light_energy > 0.02
	if _held.zustand == Held.Zustand.LADEN and _held._schwert != null:
		_licht(_brand, _held.schwertspitze(), FEUER, 0.19 + 1.21*_held._ladung)
	elif _held.rolle() == "feuerlanze" and _held._lanzenansatz != null:
		var ort: Vector3 = _held._lanzenansatz.global_position
		var t: float = smoothstep(0.0, _held.werte.feuerlanze_ausholen, _held._zeit)
		# Die Flugberechnung beginnt im Helden. Der Schildkern bleibt heiß,
		# bis die Spitze die Vorderseite erreicht hat.
		var seit_start: float = _held._zeit - _held.werte.feuerlanze_ausholen
		t *= 1.0-smoothstep(0.025, 0.067, seit_start)
		_spur.schein(ort, 0.25 + 0.41*t, Color(FEUER, t))
		if t > 0.0:
			_licht(_brand, ort, FEUER, t*0.87)


func _process(delta: float) -> void:
	if _held.zustand == Held.Zustand.TOT:
		return
	var ort: Vector3 = _held.global_position
	if _vorher.is_finite() and ort.distance_squared_to(_vorher) > 4.0:
		leeren()
	_spur.ansicht = _held.probe.kamera_ausrichtung()
	_waffenlicht(delta)
	_klinge.zeichne(_held, _spur, delta)
	for i: int in range(_wellen.size()-1, -1, -1):
		var w: Glutwelle = _wellen[i]
		w.zeichne(_spur)
		w.alter += delta
		if w.alter >= w.dauer:
			_wellen.remove_at(i)
	var rolle: bool = _held.zustand == Held.Zustand.AUSWEICHEN
	if rolle:
		_rolle(ort)
	_rollt = rolle
	_vorher = ort
	huelle.visible = _held.hat_glutbastion()
	if huelle.visible:
		huelle.position = ort + Vector3.UP*1.07
		_bastion.set_shader_parameter("zeit", _held.werte.glutbastion_dauer-_held._glutbastion_rest)
		_bastion.set_shader_parameter("rest", _held._glutbastion_rest)
		_bastion.set_shader_parameter("aufprall", _aufprall)
		_aufprall = maxf(0.0, _aufprall-delta*4.4)
	if _held.ist_unverwundbar():
		_schutz.set_shader_parameter("schutz", 0.19+0.76*smoothstep(0.0, 0.32, _held._unverwundbar))
	else:
		_schutz.set_shader_parameter("schutz", 0.0)
	_staub.zeichne(_spur, delta)
	_spur.zeichnen()
