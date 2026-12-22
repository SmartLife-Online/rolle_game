class_name Ritualkreis
extends Node3D
## Darstellung des Rückkehr-Rituals: der Kreis im Stein, der Strom zum Helden
## und der Kopf des Fortschritts. Zeit und Regeln kommen aus einsatz.gd, hier
## wird nur gezeigt. Alles liegt flach oder am Rand, unter den Warnflächen.

const FARBE := Color(0.56, 0.26, 1.0)
const FAHL := Color(0.62, 0.58, 0.76)
const HELL := Color(0.86, 0.72, 1.0)
const HOEHE: float = 0.045

var radius: float
var _einsatz: HoellenEinsatz
var _flaeche := MeshInstance3D.new()
var _stoff := ShaderMaterial.new()
var _licht := Fundlicht.new()
var _lampe := OmniLight3D.new()
var _saat := PackedFloat32Array()
var _aktiv: bool = false
var _alter: float = 0.0
var _anteil: float = 0.0
var _drin: bool = false
var _kraft: float = 0.0
var _uhr: float = 0.0
var _welle: float = 9.0
var _wellenort: Vector3
var _blitz: float = 0.0
var _bruch: float = 0.0


func _init(einsatz: HoellenEinsatz, r: float) -> void:
	_einsatz = einsatz
	radius = r
	name = "Ritualkreis"
	visible = false
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 733
	for i: int in 140:
		_saat.append(zufall.randf())
	var netz := PlaneMesh.new()
	netz.size = Vector2.ONE * radius * 2.0 * 1.1
	_flaeche.mesh = netz
	_flaeche.position.y = HOEHE
	_flaeche.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stoff.shader = preload("res://spiel/funde/ritualkreis.gdshader")
	_flaeche.material_override = _stoff
	add_child(_flaeche)
	add_child(_licht)
	_lampe.light_color = FARBE
	_lampe.light_specular = 0.0
	_lampe.omni_range = radius * 1.7
	_lampe.omni_attenuation = 1.3
	_lampe.position.y = 1.7
	add_child(_lampe)


func beginne() -> void:
	_aktiv = true
	visible = true
	_alter = 0.0
	_anteil = 0.0
	_kraft = 0.0
	_bruch = 0.0
	_blitz = 0.0
	_welle = 9.0
	_drin = _einsatz.haelt_kreis()
	_setze()


## Gehaltener Anteil der Ritualzeit, je Bild aus dem Einsatz.
func zeige(anteil: float) -> void:
	var drin: bool = _einsatz.haelt_kreis()
	if drin and not _drin:
		# Fortsetzung: Eine Welle läuft vom Rand zur Mitte.
		_welle = 1.0
		_wellenort = _am_rand(_einsatz.held.position)
	_drin = drin
	_anteil = anteil


## Der Kreis ist gehalten und trägt den Helden heim.
func vollende() -> void:
	_anteil = 1.0
	_blitz = 1.0
	_aktiv = false


## Tod: Der Kreis zerspringt, der Fortschritt ist verloren.
func zerbrich() -> void:
	if _aktiv:
		_bruch = 0.001
	_aktiv = false


func beende() -> void:
	_aktiv = false
	visible = false


func _am_rand(ort: Vector3) -> Vector3:
	var weg := Vector3(ort.x, 0, ort.z)
	return (weg.normalized() if weg.length() > 0.01 else Vector3.BACK) * radius


func _process(delta: float) -> void:
	if not visible:
		return
	_alter += delta
	_kraft = move_toward(_kraft, 1.0 if _drin or _blitz > 0.0 else 0.0, delta * (5.0 if _drin else 3.5))
	_uhr += delta * (0.25 + _kraft * (0.75 + 0.9 * _anteil))
	if _welle < 9.0:
		_welle -= delta * 1.9
		if _welle < -0.2:
			_welle = 9.0
	if _blitz > 0.0:
		_blitz = maxf(0.001, _blitz - delta * 1.1)
	if _bruch > 0.0:
		_bruch += delta / 1.3
		if _bruch >= 1.0:
			beende()
			return
	_setze()
	_zeichne()


func _setze() -> void:
	_stoff.set_shader_parameter(&"auf", clampf(_alter / 0.95, 0.0, 1.0) * 1.1)
	_stoff.set_shader_parameter(&"anteil", _anteil)
	_stoff.set_shader_parameter(&"kraft", _kraft)
	_stoff.set_shader_parameter(&"uhr", _uhr)
	_stoff.set_shader_parameter(&"welle", _welle)
	_stoff.set_shader_parameter(&"bruch", _bruch)
	_stoff.set_shader_parameter(&"blitz", _blitz)
	_lampe.light_energy = (0.35 + (0.5 + 1.1 * _anteil) * _kraft + 1.2 * _blitz) * clampf(_alter / 0.4, 0.0, 1.0) * (1.0 - _bruch)


func _zeichne() -> void:
	_licht.beginne(_einsatz.kamera_ausrichtung())
	var da: float = 1.0 - _bruch
	# Aktivierung: Das Feuer läuft vom Helden aus in beiden Richtungen um den Rand.
	var zuend: float = _alter / 0.6
	if zuend < 1.25:
		var start: float = atan2(_einsatz.held.position.x, -_einsatz.held.position.z)
		for seite: float in [-1.0, 1.0]:
			var kopf: float = minf(zuend, 1.0) * PI
			var punkte := PackedVector3Array()
			for j: int in 12:
				punkte.append(_ring(start + seite * maxf(0.0, kopf - 0.9 * (1.0 - j / 11.0)), 0.985, 0.12))
			var stark: float = 1.0 - smoothstep(1.0, 1.25, zuend)
			_licht.band(punkte, 0.22, Color(FARBE, 1.3 * stark), _alter * 3.0, 0.1)
			_licht.bild(Fundlicht.Art.STERN, punkte[11] + Vector3(0, 0.1, 0), 0.6, Color(HELL, 1.2 * stark))
	# Der Kopf des Fortschritts steht aufrecht am Rand.
	if _anteil > 0.002 and _bruch <= 0.0:
		var ort: Vector3 = _ring(_anteil * TAU, 0.938, 0.0)
		var zuck: float = 1.0 + 0.12 * sin(_uhr * 9.0)
		var farbe: Color = FAHL.lerp(HELL, _kraft)
		_licht.strich(Fundlicht.Art.SCHEIN, ort, ort + Vector3(0, 0.62 * zuck * (0.55 + 0.45 * _kraft), 0), 0.17, Color(farbe, 0.65 + 0.5 * _kraft))
		_licht.bild(Fundlicht.Art.STERN, ort + Vector3(0, 0.16, 0), 0.42, Color(farbe, 0.35 + 0.75 * _kraft))
	# Funken steigen vom Rand, mit dem Fortschritt dichter und höher.
	for i: int in 64:
		if _saat[i] > 0.3 + 0.7 * _anteil:
			continue
		var u: float = fposmod(_uhr * (0.4 + 0.35 * _saat[i + 20]) + _saat[i + 40], 1.0)
		var ort: Vector3 = _ring(TAU * (i + 0.7 * _saat[i + 60]) / 64.0 + 0.05 * sin(u * 5.0 + i), 0.985, 0.05 + u * (0.6 + 0.9 * _anteil))
		_licht.strich(Fundlicht.Art.SCHEIN, ort, ort + Vector3(0, 0.75 * (1.0 - 0.5 * u), 0), 0.24 * (1.0 - 0.6 * u), Color(FARBE, 2.0 * _kraft * da * smoothstep(0.0, 0.15, u) * (1.0 - u)))
	# Halten: Sieben Ströme fließen aus den Sternspitzen zum Helden.
	var held: Vector3 = _einsatz.held.position
	if _kraft > 0.02 and _bruch <= 0.0 and _alter > 0.3:
		for i: int in 7:
			var von: Vector3 = _ring(TAU * i / 7.0, 0.72, 0.07)
			var fluss: float = fposmod(_uhr * 0.6 + _saat[i + 60], 1.0)
			var punkte := PackedVector3Array()
			for j: int in 12:
				var u: float = clampf(fluss * 1.6 - 0.6 * (1.0 - j / 11.0), 0.0, 1.0)
				var ort: Vector3 = von.lerp(Vector3(held.x, 0.07, held.z), u * u * 0.94)
				var quer: Vector3 = (held - von).cross(Vector3.UP).normalized()
				punkte.append(ort + quer * sin(u * PI) * 0.35 * (1.0 if i % 2 == 0 else -1.0))
			if punkte[0].distance_to(punkte[11]) > 0.05:
				_licht.band(punkte, 0.24 + 0.1 * _anteil, Color(FARBE, _kraft * sin(PI * minf(1.0, fluss * 1.05)) * (0.9 + 0.5 * _anteil)), _uhr * 2.0 + i, 0.2)
		_licht.boden(Fundlicht.Art.RING, Vector3(held.x, 0.06, held.z), 0.78 + 0.05 * sin(_uhr * 4.0), Color(HELL, 0.75 * _kraft), 0.07)
	# Unterbrechung: Eine Spur führt vom Helden zum nächsten Punkt des Randes.
	if not _drin and _aktiv:
		var ziel: Vector3 = _am_rand(held)
		var weg: float = Vector2(held.x - ziel.x, held.z - ziel.z).length()
		for i: int in 7:
			var u: float = fposmod(_alter * 0.9 + i / 7.0, 1.0)
			var ort: Vector3 = Vector3(held.x, 0.07, held.z).lerp(ziel, u)
			if weg > 0.9:
				_licht.boden(Fundlicht.Art.SCHEIN, ort, 0.15, Color(HELL, 0.8 * sin(PI * u) * (1.0 - _kraft)))
		_licht.bild(Fundlicht.Art.STERN, ziel + Vector3(0, 0.12, 0), 0.7, Color(HELL, (0.6 + 0.3 * sin(_alter * 6.0)) * (1.0 - _kraft)))
	# Fortsetzung: Der Rand antwortet dort, wo der Held ihn überschreitet.
	if _welle < 9.0:
		_licht.boden(Fundlicht.Art.SCHEIN, _wellenort + Vector3(0, 0.05, 0), 1.0, Color(FARBE, 0.8 * clampf(_welle, 0.0, 1.0)), 1.0)
	if _bruch > 0.0:
		for i: int in 26:
			var w: float = TAU * _saat[i]
			var r: float = (0.25 + 0.75 * _saat[i + 26])
			var ort: Vector3 = _ring(w, r + 0.12 * _bruch, 0.06 + 0.5 * _bruch * _saat[i + 50])
			_licht.bild(Fundlicht.Art.RAUTE, ort, 0.075 * (1.0 - _bruch), Color(FAHL, 0.9 * (1.0 - _bruch)))
	_licht.zeichne()


## Winkel 0 liegt oben im Bild und läuft im Uhrzeigersinn, wie im Shader.
func _ring(winkel: float, r: float, hoehe: float) -> Vector3:
	return Vector3(sin(winkel) * r * radius, hoehe + 0.02, -cos(winkel) * r * radius)
