class_name Saeulenweg
extends RefCounted
## Begehbare Verbindungen zwischen den Säulenecken eines Raums für einen Körperradius.
## Start und Ziel kommen nur für die jeweilige Wegsuche dazu.

const START: int = 0
const ZIEL: int = 1
# Eine Strecke entlang der Kante gilt trotz Rundung als frei.
const RAND: float = 0.001

var grenze: Vector2
var _saeule_halb: float
var _halb: float
var _saeulen_abstand: float
var _saeulen: Array[Vector2]
var _ecken := PackedVector2Array()
var _netz := AStar2D.new()
## Die Gegner dieses Radius teilen die vom selben Ziel sichtbaren Ecken.
## Auch individuelle Fluchtziele eines Hexers können im selben Schritt vorkommen.
var _zielverbindungen: Dictionary[Vector2, PackedInt64Array] = {}
var _physikbild: int = -1


func _init(werte: KampfWerte, radius: float) -> void:
	grenze = Vector2(werte.arena_breite, werte.arena_tiefe) * 0.5 - Vector2.ONE * radius
	_saeulen = werte.saeulen.duplicate()
	_saeule_halb = werte.saeulen_groesse * 0.5
	_saeulen_abstand = werte.saeulen_abstand
	_halb = _saeule_halb + radius + werte.saeulen_abstand * 0.5
	var aussen: float = _halb + werte.saeulen_abstand * 0.5
	for i: int in _saeulen.size():
		var mitte: Vector2 = _saeulen[i]
		# Bei nahen Säulen kann der zusätzliche Eckabstand die freie Spur
		# verlassen, selbst wenn die Ecke vor der Sperre noch frei ist.
		var eckabstand: float = aussen
		for j: int in _saeulen.size():
			var abstand: Vector2 = (mitte - _saeulen[j]).abs()
			if i != j and maxf(abstand.x, abstand.y) < 2.0 * aussen:
				eckabstand = _halb
				break
		for seite: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var ecke: Vector2 = mitte + seite * eckabstand
			# Auch an der Wand kann nur Platz für den Mindestabstand bleiben.
			if not _punkt_frei(ecke):
				ecke = mitte + seite * _halb
				if not _punkt_frei(ecke):
					continue
			var id: int = _ecken.size() + 2
			_netz.add_point(id, ecke)
			_verbinde_ecken(id, ecke)
			_ecken.append(ecke)


func _verbinde_ecken(id: int, ort: Vector2) -> void:
	for i: int in _ecken.size():
		if _erste_sperre(ort, _ecken[i]) < 0:
			_netz.connect_points(id, i + 2)


func _sperre_am_punkt(ort: Vector2) -> int:
	for i: int in _saeulen.size():
		var abstand: Vector2 = (ort - _saeulen[i]).abs()
		if maxf(abstand.x, abstand.y) < _halb - RAND:
			return i
	return -1


func _punkt_frei(ort: Vector2) -> bool:
	return ort == ort.clamp(-grenze, grenze) and _sperre_am_punkt(ort) < 0


## Projektionen und Schnittpunkte auf freien Kanten. Bei gleichem Abstand
## bevorzugen wir die Seite in Richtung des anderen Wegendes.
func _randpunkte(ort: Vector2, gegenpunkt: Vector2) -> Array[Vector2]:
	var punkte: Array[Vector2] = []
	# Nur die zusammenhängende Sperre am Ort liefert Ersatzpunkte.
	var gruppe: Array[Vector2] = [_saeulen[_sperre_am_punkt(ort)]]
	var index: int = 0
	while index < gruppe.size():
		for mitte: Vector2 in _saeulen:
			var delta: Vector2 = (gruppe[index] - mitte).abs()
			if maxf(delta.x, delta.y) < 2.0 * _halb and not gruppe.has(mitte):
				gruppe.append(mitte)
		index += 1
	for mitte: Vector2 in gruppe:
		for achse: int in 2:
			var quer: int = 1 - achse
			var werte: Array[float] = [ort[quer]]
			for andere: Vector2 in gruppe:
				werte.append(andere[quer] - _halb)
				werte.append(andere[quer] + _halb)
			for seite: float in [-_halb, _halb]:
				var punkt: Vector2 = mitte
				punkt[achse] += seite
				for wert: float in werte:
					punkt[quer] = wert
					if absf(wert - mitte[quer]) <= _halb + RAND and not punkte.has(punkt) and _punkt_frei(punkt):
						punkte.append(punkt)
	punkte.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		var da: float = ort.distance_squared_to(a)
		var db: float = ort.distance_squared_to(b)
		if da == db:
			return gegenpunkt.distance_squared_to(a) < gegenpunkt.distance_squared_to(b)
		return da < db)
	return punkte


func wegpunkt(von: Vector2, ziel: Vector2, bei_sperre: Callable = Callable()) -> Vector2:
	var weg: PackedVector2Array = route(von, ziel, bei_sperre)
	return Vector2.INF if weg.is_empty() else weg[0]


func route(von: Vector2, ziel: Vector2, bei_sperre: Callable = Callable()) -> PackedVector2Array:
	ziel = ziel.clamp(-grenze, grenze)
	var sperre: int = _sperre_am_punkt(ziel)
	if sperre < 0:
		sperre = _erste_sperre(von, ziel)
		if sperre < 0:
			return PackedVector2Array([ziel])
		var weg: PackedVector2Array = _umweg(von, ziel)
		if not weg.is_empty():
			return weg
	else:
		var punkte: Array[Vector2] = _randpunkte(ziel, von)
		# Nur ähnlich nahe Ränder bevorzugen, sonst endet der Weg
		# womöglich auf der gegenüberliegenden Seite einer ganzen Säule.
		for punkt: Vector2 in punkte:
			if ziel.distance_to(punkt) > ziel.distance_to(punkte[0]) + _saeulen_abstand:
				break
			if gerade_frei(von, punkt):
				return PackedVector2Array([punkt])
		# Danach zählt jeder Rand, auch ein fernerer, den nur die gerade
		# Strecke erreicht, etwa ohne Ecken zwischen Säule und Wand.
		for punkt: Vector2 in punkte:
			if gerade_frei(von, punkt):
				return PackedVector2Array([punkt])
			var weg: PackedVector2Array = _umweg(von, punkt)
			if not weg.is_empty():
				return weg
	if bei_sperre.is_valid():
		bei_sperre.call(_saeulen[sperre])
	return PackedVector2Array()


func _umweg(von: Vector2, ziel: Vector2) -> PackedVector2Array:
	_netz.add_point(START, von)
	_netz.add_point(ZIEL, ziel)
	_verbinde_ecken(START, von)
	_verbinde_ziel(ziel)
	var weg: PackedVector2Array = _netz.get_point_path(START, ZIEL)
	_netz.remove_point(START)
	_netz.remove_point(ZIEL)
	# Bereits erreichbare spätere Ecken überspringen, auch bei gleich langen Wegen.
	for i: int in range(weg.size() - 2, 0, -1):
		if _erste_sperre(von, weg[i]) < 0:
			return weg.slice(i)
	# Zwischen überlappenden Sperren ist manchmal nur ein gerader
	# Ausstieg möglich. Jeder Randpunkt liegt außerhalb aller Sperren.
	if _sperre_am_punkt(von) >= 0:
		for punkt: Vector2 in _randpunkte(von, ziel):
			for ausstieg: Vector2 in _ausstiege(punkt):
				if not _punkt_frei(ausstieg) or not gerade_frei(von, ausstieg):
					continue
				var rest: PackedVector2Array = route(ausstieg, ziel)
				if not rest.is_empty():
					rest.insert(0, ausstieg)
					return rest
	return PackedVector2Array()


## Der Randpunkt selbst und Punkte, die um den halben saeulen_abstand von
## jeder Säulenfläche weg liegen, auf der er liegt. Die gerade Strecke zur
## Kante führt mitunter auf die andere Säule zu, schräg davon weg nicht.
func _ausstiege(punkt: Vector2) -> Array[Vector2]:
	var punkte: Array[Vector2] = [punkt]
	for mitte: Vector2 in _saeulen:
		var versatz: Vector2 = punkt - mitte
		for achse: int in 2:
			if absf(absf(versatz[achse]) - _halb) <= RAND and absf(versatz[1 - achse]) <= _halb + RAND:
				var aussen: Vector2 = punkt
				aussen[achse] += signf(versatz[achse]) * _saeulen_abstand * 0.5
				punkte.append(aussen)
	return punkte


func _verbinde_ziel(ziel: Vector2) -> void:
	var bild: int = Engine.get_physics_frames()
	if _physikbild != bild:
		_zielverbindungen.clear()
		_physikbild = bild
	if not _zielverbindungen.has(ziel):
		_verbinde_ecken(ZIEL, ziel)
		_zielverbindungen[ziel] = _netz.get_point_connections(ZIEL)
		return
	for ecke: int in _zielverbindungen[ziel]:
		_netz.connect_points(ZIEL, ecke)


func gerade_frei(von: Vector2, nach: Vector2) -> bool:
	var wand: Vector2 = grenze.max(von.abs())
	return nach == nach.clamp(-wand, wand) and _erste_sperre(von, nach) < 0


func nahe_saeule(ort: Vector2, weite: float) -> bool:
	for mitte: Vector2 in _saeulen:
		var abstand: Vector2 = (ort - mitte).abs()
		if maxf(abstand.x, abstand.y) <= _halb + weite:
			return true
	return false


## Liegt das Ziel beim Zurückweichen oder Seitwärtslaufen in einer Säule,
## führt der Umweg bis zu deren ferner Seite.
func ziel_hinter_saeule(von: Vector2, richtung: Vector2, weite: float) -> Vector2:
	var ziel: Vector2 = von + richtung * weite
	for mitte: Vector2 in _saeulen:
		var versatz: Vector2 = ziel - mitte
		if maxf(absf(versatz.x), absf(versatz.y)) < _halb:
			var bis_x: float = (signf(richtung.x) * _halb - versatz.x) / richtung.x if richtung.x != 0.0 else INF
			var bis_y: float = (signf(richtung.y) * _halb - versatz.y) / richtung.y if richtung.y != 0.0 else INF
			ziel += richtung * (minf(bis_x, bis_y) + RAND)
	return ziel


func _erste_sperre(von: Vector2, nach: Vector2) -> int:
	var weg: Vector2 = nach - von
	var halb: float = _halb - RAND
	for i: int in _saeulen.size():
		var start: Vector2 = von - _saeulen[i]
		# Nach Rückstoß kann der Körper schon im Sicherheitsabstand stehen.
		# Von der nächsten Fläche weg oder an ihr entlang darf er weiterlaufen.
		if maxf(absf(start.x), absf(start.y)) < halb:
			var achse: int = start.abs().max_axis_index()
			# Auch an der abgerundeten Ecke darf der Körper der echten Fläche
			# nicht näher kommen, wenn er den Sicherheitsabstand verlässt.
			var abstand: Vector2 = start - start.clampf(-_saeule_halb, _saeule_halb)
			if start[achse] * weg[achse] >= 0.0 and abstand.dot(weg) >= 0.0:
				continue
			return i
		# Eintritt und Austritt der Strecke am erweiterten Säulenquader.
		var ein: float = 0.0
		var aus: float = 1.0
		for achse: int in 2:
			if is_zero_approx(weg[achse]):
				if absf(start[achse]) >= halb:
					aus = 0.0
					break
			else:
				var a: float = (-halb - start[achse]) / weg[achse]
				var b: float = (halb - start[achse]) / weg[achse]
				ein = maxf(ein, minf(a, b))
				aus = minf(aus, maxf(a, b))
		if ein < aus:
			return i
	return -1
