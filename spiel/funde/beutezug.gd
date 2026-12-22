class_name Beutezug
extends Node3D
## Die Funde eines geräumten Raums in der Spielwelt: Sie treten am Ort des
## letzten Gegners hervor, zeigen sich kurz und gehen von selbst auf den Helden
## über, auch wenn er weiterläuft. Gebucht sind sie schon, diese Szene ändert
## nichts am Spielstand und nutzt einen eigenen Zufall.

## Ein Fund ist am Helden angekommen. Art: energie, erz, gegenstand, gefangene,
## offizier oder legende. Rang 0 bis 2 eines Gegenstands, sonst 0.
signal angekommen(art: String, rang: int)

const ENERGIE := Color(0.62, 0.2, 1.0)
const GEHAEUSE: Dictionary[String, float] = {"waffe": 0.98, "ruestung": 1.05, "helm": 1.15, "amulett": 1.3}
const ANKUNFT: float = 0.55
const RUCK: float = 1.70158
## Eigene Ebene der Fundstücke. Die Fundlampen färben nur Raum und Figuren,
## aus der Nähe nähmen sie den Stücken jede Zeichnung.
const STUECKEBENE: int = 1 << 9


class Fund:
	var art: String
	var rang: int = 0
	var platz: String = ""
	var menge: float = 0.0
	var ort: Vector3
	var alter: float = 0.0
	var zeigen: float = 0.0
	var flug: float = 0.0
	var gross: float = 1.0
	var koerper: Array[MeshInstance3D] = []
	## Nur beim Erz: die Teile des Brockens. `koerper` hält davor die Schollen.
	var stuecke: Array[Erzbrocken.Stueck] = []
	var schweif := PackedVector3Array()
	var von: Vector3
	var gemeldet: int = 0
	## Am Helden angekommen und gemeldet. Nur der Nachlauf ist noch zu sehen.
	var da: bool = false
	var saat: float = 0.0
	var farbe: Color
	## Bildseite, an der ein Stück beim Helden ankommt, 0 vor dem Flug
	var seite: float = 0.0
	## Wo jedes Erzstück auf dem Boden aufsetzt
	var tritte := PackedVector3Array()
	## Abstand zum Helden beim Entstehen
	var abstand: float = 0.0
	## Nur beim Erz: Alter, ab dem sich kein weiteres Stück mehr löst
	var halt: float = INF


class Ankunft:
	var art: String
	var rang: int
	var alter: float = 0.0
	var gross: float = 1.0
	var farbe: Color
	## Boden unter dem Helden im Augenblick der Ankunft
	var ort: Vector3
	## Seite der Hüfte, an der ein Fundstück verschwindet
	var seite: float = 0.0


var _einsatz: HoellenEinsatz
var _licht := Fundlicht.new()
var _lampen: Array[OmniLight3D] = []
var _funde: Array[Fund] = []
var _ankuenfte: Array[Ankunft] = []
var _zufall := RandomNumberGenerator.new()
var _zeit: float = 0.0
## Fällt nach dem Tod des Helden auf 0, sonst 1.
var _rest: float = 1.0
## Erz und Gegenstand haben noch keinen Platz.
var _ohne_platz: Array[Fund] = []
var _fundort: Vector3


func _init(einsatz: HoellenEinsatz) -> void:
	_einsatz = einsatz
	name = "Beutezug"
	add_child(_licht)
	for i: int in 3:
		var lampe := OmniLight3D.new()
		lampe.omni_range = 4.5
		lampe.omni_attenuation = 1.6
		lampe.light_specular = 0.0
		lampe.light_cull_mask = 0xFFFFF & ~STUECKEBENE
		lampe.visible = false
		_lampen.append(lampe)
		add_child(lampe)


## Baut die Netze beim Betreten des Raums, damit die Räumung nicht stockt.
static func bereite_vor(raum: Raumkarte.Raum) -> void:
	if raum.erz > 0.0:
		Erzbrocken.stuecke(_erzzahl(raum.erz))
		Erzbrocken.schollen()
	if not raum.gegenstand.is_empty():
		Fundmodelle.gegenstand(raum.gegenstand["platz"], Fundmodelle.RAENGE[raum.gegenstand["seltenheit"]])


## Zeigt die Funde des Raums. `ort` ist der Boden, an dem der letzte Gegner fiel.
func zeige(raum: Raumkarte.Raum, ort: Vector3) -> void:
	_zufall.seed = hash([raum.platz, 5077])
	_fundort = Vector3(ort.x, 0, ort.z)
	_ohne_platz.clear()
	var energie := _neu("energie", _fundort, 0.08, 0.42, 0.62)
	energie.menge = raum.energie
	if raum.erz > 0.0:
		var erz := _neu("erz", _fundort, 0.28, 0.98, 0.55)
		_ohne_platz.append(erz)
		erz.menge = raum.erz
		erz.gross = 1.18 + 0.07 * minf(raum.erz, 6.0)
		erz.stuecke = Erzbrocken.stuecke(_erzzahl(raum.erz))
		_koerper(erz, Erzbrocken.schollen(), Erzbrocken.stoff())
		for stueck: Erzbrocken.Stueck in erz.stuecke:
			_koerper(erz, stueck.netz, Erzbrocken.stoff())
	if not raum.gegenstand.is_empty():
		var rang: int = Fundmodelle.RAENGE[raum.gegenstand["seltenheit"]]
		var platz: String = raum.gegenstand["platz"]
		var stueck := _neu("gegenstand", _fundort, 0.42, 1.2 + 0.2 * rang, 0.52)
		# Das schwebende Stück wählt zuerst, das Erz liegt dann daneben oder davor.
		_ohne_platz.push_front(stueck)
		stueck.rang = rang
		stueck.platz = platz
		stueck.gross = GEHAEUSE[platz] * (1.0 + 0.07 * rang)
		var rand: Color = [Color(0.012, 0.012, 0.016), Color(0.01, 0.09, 0.03), Color(0.2, 0.08, 0.01)][rang]
		_koerper(stueck, Fundmodelle.gegenstand(platz, rang), Fundmodelle.material(Fundmodelle.RANGFARBEN[rang] * [0.25, 0.55, 0.45][rang], rand, 0.022))


## Meldet Befreite an. Sie ziehen als Licht zum Helden, sobald die Befreiung
## ihren Ort setzt und `zeigen` auf jetzt stellt (befreiung.gd).
func geleit(art: String, ort: Vector3, farbe: Color) -> Fund:
	var fund := _neu(art, ort, 0.0, INF, 1.15 if art == "legende" else 0.85)
	fund.farbe = farbe
	fund.von = ort
	return fund


## Das Ritual beginnt: Die Beute geht sofort auf den Helden über.
func eile() -> void:
	for fund: Fund in _funde:
		if not fund.art in ["energie", "erz", "gegenstand"]:
			continue
		# Was noch entsteht, wird erst fertig.
		var frueh: float = {"energie": 0.0, "erz": 0.45 + VORBRUCH, "gegenstand": 0.5}[fund.art]
		fund.zeigen = minf(fund.zeigen, maxf(fund.alter + (VORBRUCH if fund.art == "erz" else 0.0), frueh))


## Der Held ist gefallen: Was noch zu ihm unterwegs war, verklingt. Was er trug,
## zeigt danach thronkehr.gd.
func verklinge() -> void:
	_rest = minf(_rest, 0.999)
	for fund: Fund in _funde:
		fund.halt = minf(fund.halt, fund.alter)


## Der Held verlässt den Raum. Was noch unterwegs war, trägt er schon. Es
## meldet sich nacheinander, damit jede Art zu erkennen ist.
func raumwechsel() -> void:
	var nach: float = 0.0
	for fund: Fund in _funde.duplicate():
		if not fund.da:
			_komme_an(fund, true)
			_ankuenfte[-1].alter -= nach
			nach += 0.2
		else:
			_entferne(fund)
	# Versetzt wird der Held erst danach.
	for an: Ankunft in _ankuenfte:
		an.ort = Vector3.INF


func leeren() -> void:
	for fund: Fund in _funde:
		for teil: MeshInstance3D in fund.koerper:
			teil.queue_free()
	_funde.clear()
	_ankuenfte.clear()
	_licht.beginne(Basis.IDENTITY)
	_licht.zeichne()
	for lampe: OmniLight3D in _lampen:
		lampe.visible = false


func laeuft() -> bool:
	return not _funde.is_empty() or not _ankuenfte.is_empty()


func _neu(art: String, ort: Vector3, nach: float, zeigen: float, flug: float) -> Fund:
	var fund := Fund.new()
	fund.art = art
	fund.ort = ort
	fund.alter = -nach
	fund.zeigen = zeigen
	fund.flug = flug
	fund.saat = _zufall.randf() * 40.0
	fund.abstand = (ort - _einsatz.held.position).length()
	_funde.append(fund)
	return fund


func _koerper(fund: Fund, netz: ArrayMesh, stoff: ShaderMaterial) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	teil.mesh = netz
	teil.layers = STUECKEBENE
	teil.material_override = stoff
	teil.scale = Vector3.ONE * 0.001
	teil.visible = false
	add_child(teil)
	fund.koerper.append(teil)
	return teil


## Vergibt die Plätze in dem Augenblick, in dem der erste Fund erscheint. Erst
## dann steht fest, wohin der Held läuft.
func _verteile() -> void:
	var belegt: Array[Vector3] = [_fundort]
	for fund: Fund in _ohne_platz:
		fund.ort = _freier_ort(belegt, 1.1 if fund.art == "gegenstand" else 0.4)
		fund.abstand = (fund.ort - _einsatz.held.position).length()
	_ohne_platz.clear()


## Abstand zur Strecke von `a` nach `b` am Boden
func _neben_strecke(p: Vector3, a: Vector3, b: Vector3) -> float:
	var am_boden := Vector3(1, 0, 1)
	return Geometry3D.get_closest_point_to_segment(p, a * am_boden, b * am_boden).distance_to(p)


## Ein Platz neben dem Fundort, frei von Säulen, Wänden, anderen Funden und dem
## Weg des Helden.
## `hoehe` ist die Bildmitte des Fundes über dem Boden, `belegt` hält sie als y.
func _freier_ort(belegt: Array[Vector3], hoehe: float) -> Vector3:
	var werte: KampfWerte = _einsatz.werte
	var halb := Vector2(werte.arena_breite, werte.arena_tiefe) * 0.5 - Vector2(1.6, 1.7)
	var blick: Basis = _einsatz.kamera_ausrichtung()
	var held: Vector3 = _einsatz.held.position
	var lauf: Vector3 = (_einsatz.held.velocity * Vector3(1, 0, 1)).limit_length(werte.held_tempo)
	var bester: Vector3 = belegt[0]
	var bestwert: float = -INF
	for ring: float in [1.9, 2.6, 3.2]:
		for i: int in 14:
			var w: float = TAU * i / 14.0
			var p := belegt[0] + Vector3(sin(w), 0, cos(w)) * ring
			p.x = clampf(p.x, -halb.x, halb.x)
			p.z = clampf(p.z, -halb.y, halb.y)
			var wert: float = -absf(ring - 1.9) - 0.25 * absf(p.z - belegt[0].z)
			var weg: Vector3 = p - held
			wert -= maxf(0.0, 2.4 - weg.length()) * 3.0
			wert -= maxf(0.0, 2.1 - _neben_strecke(p, held, held + lauf)) * 5.0
			# Auf der Schildseite, dann kreuzt der Fund auf seinem Weg nie die Klinge.
			wert += 0.9 * clampf(weg.dot(_links()), -1.3, 1.3)
			for nr: int in belegt.size():
				wert -= maxf(0.0, 1.9 - p.distance_to(belegt[nr] * Vector3(1, 0, 1))) * 3.0
				# Was dem laufenden Helden folgt, fliegt nicht über einen anderen Fund.
				wert -= maxf(0.0, 1.4 - _neben_strecke(p, belegt[nr], held + lauf)) * 2.0
				# Auch im Bild verdeckt kein Fund den anderen.
				if nr > 0:
					var neben: Vector3 = p + Vector3(0, hoehe, 0) - belegt[nr]
					wert -= maxf(0.0, 2.2 - Vector2(neben.dot(blick.x), neben.dot(blick.y)).length()) * 4.0
			for s: Vector2 in werte.saeulen:
				wert -= maxf(0.0, 1.7 - Vector2(p.x, p.z).distance_to(s)) * 6.0
				# Hinter einer Säule verdeckte sie den Fund.
				if absf(p.x - s.x) < 1.3 and p.z < s.y and p.z > s.y - 2.9:
					wert -= 4.0
			if wert > bestwert:
				bestwert = wert
				bester = p
	belegt.append(bester + Vector3(0, hoehe, 0))
	return bester


func _brust() -> Vector3:
	return _einsatz.held.position + Vector3(0, 1.05, 0)


func _process(delta: float) -> void:
	if not laeuft():
		if _licht.visible:
			leeren()
			_licht.visible = false
		return
	_licht.visible = true
	_zeit += delta
	if _rest < 1.0:
		_rest -= delta / 0.35
		if _rest <= 0.0:
			leeren()
			return
		_licht.blende(_rest)
	var blick: Basis = _einsatz.kamera_ausrichtung()
	_licht.beginne(blick)
	for lampe: OmniLight3D in _lampen:
		lampe.visible = false
	for fund: Fund in _funde.duplicate():
		fund.alter += delta
		if fund.alter < 0.0:
			continue
		if fund in _ohne_platz:
			_verteile()
		match fund.art:
			"energie": _energie(fund)
			"erz": _erz(fund)
			"gegenstand":
				# Läuft der Held davon, folgt ihm das Stück, sobald es geformt ist.
				if (fund.ort - _einsatz.held.position).length() > maxf(4.5, fund.abstand + 2.0):
					fund.zeigen = minf(fund.zeigen, maxf(fund.alter, 0.6))
				_gegenstand(fund, blick)
			_: _geleit(fund)
	for an: Ankunft in _ankuenfte.duplicate():
		an.alter += delta
		if an.alter < 0.0 or not an.ort.is_finite():
			an.ort = _einsatz.held.position
		if an.alter < 0.0:
			continue
		if an.alter >= ANKUNFT:
			_ankuenfte.erase(an)
		else:
			_zeige_ankunft(an, blick)
	_licht.zeichne()


func _entferne(fund: Fund) -> void:
	for teil: MeshInstance3D in fund.koerper:
		teil.queue_free()
	fund.koerper.clear()
	_funde.erase(fund)


## `nachlauf`: Der Fund bleibt, bis seine Spur beim Helden ausgelaufen ist.
func _komme_an(fund: Fund, sofort: bool = false, nachlauf: bool = false) -> void:
	fund.da = true
	if not nachlauf:
		_entferne(fund)
	var an := Ankunft.new()
	an.art = fund.art
	an.rang = fund.rang
	an.farbe = fund.farbe
	an.ort = _einsatz.held.position
	an.seite = fund.seite
	an.alter = 0.12 if sofort else 0.0
	an.gross = clampf(0.8 + fund.menge * 0.15, 0.8, 1.4)
	if _rest < 1.0:
		return
	_ankuenfte.append(an)
	angekommen.emit(fund.art, fund.rang)


func _lampe(nr: int, ort: Vector3, farbe: Color, staerke: float) -> void:
	_lampen[nr].visible = staerke > 0.01
	_lampen[nr].position = ort
	_lampen[nr].light_color = farbe
	_lampen[nr].light_energy = staerke * _rest


## Weg von `von` nach `ziel`, mit Anlauf und leichtem Bogen. `quer` lenkt den
## Bogen zur Seite.
func _flugort(von: Vector3, ziel: Vector3, t: float, hoch: float, quer: Vector3) -> Vector3:
	var s: float = t * t * (1.35 - 0.35 * t)
	return von.lerp(ziel, s) + (Vector3.UP * hoch + quer) * sin(PI * minf(1.0, s)) * (1.0 - 0.35 * s)


## Links vom Helden. Rechts führt er das Schwert.
func _links() -> Vector3:
	return Vector3.UP.cross(_einsatz.held.blick).normalized()


# Energie: Unter dem Gefallenen reißt der Boden. Kraftfäden schlagen aus den
# Rissen, ziehen einzeln in weiten Bögen zum Helden und verschwinden in ihm.
# Ein Knoten mit dunkler Mitte reißt sich zuletzt los. Die Risse leeren sich.
func _energie(fund: Fund) -> void:
	var t: float = fund.alter
	var kraft: float = clampf(0.75 + fund.menge * 0.22, 0.75, 1.6)
	var ende_flug: float = fund.zeigen + fund.flug
	var auf: float = 1.0 - pow(1.0 - clampf(t / 0.24, 0.0, 1.0), 3.0)
	var leer: float = smoothstep(0.3, ende_flug * 0.92, t)
	var am_boden: Vector3 = fund.ort + Vector3(0, 0.035, 0)
	_licht.boden(Fundlicht.Art.STAUB, am_boden - Vector3(0, 0.01, 0), 1.15 * kraft, Color(0.03, 0.01, 0.06, 0.75 * auf * (1.0 - leer)), fund.saat)
	_licht.boden(Fundlicht.Art.RISSE, am_boden, 1.7 * kraft, Color(ENERGIE, 1.25 * (1.0 - leer * leer)), floorf(fund.saat) + 0.98 * auf * (1.0 - 0.85 * leer))
	var held: Vector3 = _einsatz.held.position
	var ziel: Vector3 = _brust()
	var hin: Vector3 = Vector3(ziel.x - fund.ort.x, 0, ziel.z - fund.ort.z)
	var weit: float = hin.length()
	hin = hin / weit if weit > 0.3 else Vector3.BACK
	var quer := Vector3(-hin.z, 0, hin.x)
	var faeden: int = clampi(6 + roundi(fund.menge * 1.2), 7, 10)
	var laufzeit: float = 0.62
	for i: int in faeden:
		var los: float = 0.05 + (ende_flug - laufzeit - 0.05) * i / (faeden - 1)
		var kopf: float = (t - los) / laufzeit
		if kopf <= 0.0:
			continue
		# Erst schlägt der Faden hoch, dann reißt ihn der Held an sich.
		var bis: float = clampf(kopf * kopf * 0.55 + kopf * 0.45, 0.0, 1.0)
		var hinten: float = clampf((t - los - 0.3) / laufzeit, 0.0, 1.0)
		var ab: float = hinten * hinten * 0.7 + hinten * 0.3
		if ab >= 0.995:
			continue
		var w: float = TAU * i * 0.382 + fund.saat
		var fuss: Vector3 = fund.ort + Vector3(cos(w), 0, sin(w)) * (0.35 + 0.75 * fposmod(i * 0.618, 1.0)) * kraft
		var seite: float = (1.0 if i % 2 == 0 else -1.0) * (0.55 + 0.5 * fposmod(i * 0.41, 1.0))
		var a: Vector3 = fuss + Vector3(0, 1.9 + 0.5 * fposmod(i * 0.73, 1.0), 0) + (fuss - fund.ort) * 0.5 - hin * 0.3
		var b: Vector3 = ziel - hin * minf(1.5, weit * 0.5) + quer * seite * 1.25 + Vector3(0, 0.55 + 0.5 * fposmod(i * 0.57, 1.0), 0)
		var schluss: Vector3 = held + Vector3(0, 0.75 + 0.55 * fposmod(i * 0.29, 1.0), 0)
		var punkte := PackedVector3Array()
		for j: int in 14:
			var u: float = lerpf(ab, bis, j / 13.0)
			var p: Vector3 = fuss.bezier_interpolate(a, b, schluss, u)
			var zittern: float = sin(u * 17.0 + i * 2.1 - t * 9.0) * 0.07 * sin(PI * u)
			punkte.append(p + quer * zittern + Vector3(0, zittern * 0.6, 0))
		_licht.band(punkte, (0.15 if i % 3 != 0 else 0.23) * kraft, Color(ENERGIE, 1.15), t + i * 1.7, 0.12)
	# Der Knoten: dunkle Mitte, zerrissene Krone, zieht den Fäden nach.
	var steigen: float = smoothstep(0.05, fund.zeigen, t)
	var flug: float = clampf((t - fund.zeigen) / fund.flug, 0.0, 1.0)
	var mitte: Vector3 = fund.ort + Vector3(0, lerpf(0.15, 1.15, steigen), 0)
	if flug <= 0.0:
		fund.von = mitte
	if not fund.da:
		var ort: Vector3 = _flugort(fund.von, ziel, flug, 0.6, -quer * 0.35) if flug > 0.0 else mitte
		var radius: float = 0.42 * kraft * steigen * (1.0 - 0.6 * flug * flug) * (1.0 + 0.09 * sin(t * 23.0))
		_licht.bild(Fundlicht.Art.SCHEIN, ort, radius * 2.2, Color(ENERGIE, 0.4 * steigen), 1.0)
		_licht.bild(Fundlicht.Art.KERN, ort, radius, Color(ENERGIE, steigen), t * 1.6 + fund.saat)
		_lampe(0, ort + Vector3(0, 0.3, 0), ENERGIE, 1.9 * steigen * kraft)
		if flug >= 1.0:
			_komme_an(fund, false, true)
	if t > ende_flug + 0.34:
		_funde.erase(fund)


# Erz: Der Boden reißt auf, ein schwerer Brocken wuchtet sich heraus, kippt und
# schlägt auf. An seinen Adern zerbricht er, die Teile springen in ungleichen
# Bögen über den Boden an den Gürtel des Helden.
const AUSWURF: float = 0.22
const AUFSCHLAG: float = 0.33
## So lange hängt das Erz nach der Ankunft sichtbar am Gürtel.
const NACHLAUF: float = 0.42
## So viel früher als der Rest bricht das erste Stück ab.
const VORBRUCH: float = 0.26
## Ankommende Gefangene: seitlich, nach vorn, halbe Größe, gehobener Arm
const SCHAR: Array[Vector4] = [Vector4(-1.5, -0.35, 0.66, 0.0), Vector4(-0.98, 0.42, 0.74, 1.0), Vector4(-1.95, 0.5, 0.56, 0.0), Vector4(1.15, 0.1, 0.72, 0.0), Vector4(1.75, 0.62, 0.6, 0.7)]


static func _erzzahl(menge: float) -> int:
	return clampi(2 + roundi(menge * 0.6), 3, 6)


## Fester Zufall zwischen 0 und 1 je Fund und Nummer
static func _wurf(saat: float, nr: float) -> float:
	return fposmod(sin(saat * 12.99 + nr * 78.23) * 437.585, 1.0)


## Lage des ganzen Brockens
func _erzlage(fund: Fund, t: float) -> Transform3D:
	var ruhe: float = Erzbrocken.SOHLE - 0.05
	var hoehe: float = lerpf(-0.6, ruhe + 0.2, 1.0 - pow(1.0 - clampf((t - 0.05) / (AUSWURF - 0.05), 0.0, 1.0), 2.0))
	var kippen: float = lerpf(0.75, 0.5, clampf(t / AUSWURF, 0.0, 1.0))
	if t > AUSWURF:
		var fall: float = clampf((t - AUSWURF) / (AUFSCHLAG - AUSWURF), 0.0, 1.0)
		hoehe = lerpf(ruhe + 0.2, ruhe, fall * fall)
		kippen = lerpf(0.5, 0.0, fall * fall)
	if t > AUFSCHLAG:
		# Er wankt kurz nach und liegt.
		var nach: float = t - AUFSCHLAG
		kippen = -0.13 * exp(-11.0 * nach) * sin(27.0 * nach)
		hoehe -= 0.05 * exp(-16.0 * nach) * cos(20.0 * nach) - 0.05
	var achse := Vector3(cos(fund.saat), 0.0, sin(fund.saat))
	return Transform3D(Basis(achse, kippen) * Basis(Vector3.UP, fund.saat * 1.7), fund.ort + Vector3(0, hoehe * fund.gross, 0))


## Flacher, ungleicher Staub, der unter einer Last hervorquillt
func _staubstoss(ort: Vector3, saat: float, s: float, zahl: int, weite: float, kraft: float) -> void:
	if s <= 0.0 or s >= 1.0:
		return
	for i: int in zahl:
		var w: float = TAU * (i + 1.4 * _wurf(saat, i)) / zahl
		var lauf: float = _wurf(saat, i + 40.0)
		var weg: float = lerpf(0.55, 0.85 + 0.75 * lauf, 1.0 - pow(1.0 - s, 3.0)) * weite
		var p: Vector3 = ort + Vector3(cos(w) * weg, 0.06 + 0.16 * lauf * s, sin(w) * weg)
		var quer := Vector3(-sin(w), 0, cos(w)) * weite * (0.26 + 0.3 * _wurf(saat, i + 80.0)) * (0.7 + 0.7 * s)
		_licht.strich(Fundlicht.Art.STAUB, p - quer, p + quer, weite * (0.14 + 0.16 * lauf) * (0.6 + s), Color(0.13, 0.135, 0.165, kraft * smoothstep(0.1, 0.55, _wurf(saat, i + 120.0)) * (0.45 + 0.4 * lauf) * pow(1.0 - s, 1.4)), i * 1.7 + saat)


## Splitter, die aus einem Schlag springen und liegen bleiben
func _splitter(ort: Vector3, saat: float, zeit: float, zahl: int, weite: float, dauer: float) -> void:
	if zeit <= 0.0 or zeit >= dauer:
		return
	for i: int in zahl:
		var w: float = TAU * _wurf(saat, i + 3.0)
		var auf: float = lerpf(1.6, 3.6, _wurf(saat, i + 21.0))
		var hin: float = weite * lerpf(0.5, 1.5, _wurf(saat, i + 33.0))
		# Bis zum Boden, dort liegt er still.
		var u: float = minf(zeit, 2.0 * auf / 14.0)
		var p: Vector3 = ort + Vector3(cos(w), 0, sin(w)) * (0.25 * weite + hin * u * 2.2) + Vector3(0, 0.05 + auf * u - 7.0 * u * u, 0)
		var metall: float = _wurf(saat, i + 55.0)
		var ton: Color = Color(0.06, 0.062, 0.08) if metall < 0.62 else (Color(0.25, 0.28, 0.36) if metall < 0.82 else Color(0.64, 0.32, 0.07))
		_licht.bild(Fundlicht.Art.SPLITTER, p, lerpf(0.05, 0.12, pow(_wurf(saat, i + 70.0), 2.0)), Color(ton, 1.0 - smoothstep(dauer * 0.65, dauer, zeit)), i * 2.1 + u * lerpf(-22.0, 22.0, _wurf(saat, i + 90.0)))


func _erz(fund: Fund) -> void:
	var t: float = fund.alter
	var zahl: int = fund.stuecke.size()
	var blick: Vector3 = _einsatz.kamera_ausrichtung().z
	var boden: Vector3 = fund.ort + Vector3(0, 0.02, 0)
	# Ein Stück nach dem anderen, jedes braucht 0,42 Sekunden.
	var ende: float = fund.zeigen + fund.flug + 0.13
	var einzeln: float = 0.42
	var abstand: float = (fund.flug + 0.13 - einzeln + VORBRUCH) / maxi(1, zahl - 1)
	var rest: float = (1.0 - smoothstep(fund.zeigen + 0.12, ende, t)) * _rest
	# Die Platten springen auf, beben beim Aufschlag und sinken am Ende zurück.
	var schollen: MeshInstance3D = fund.koerper[0]
	schollen.visible = true
	var beben: float = 0.05 * exp(-18.0 * maxf(0.0, t - AUFSCHLAG)) if t > AUFSCHLAG else 0.0
	schollen.position = fund.ort + Vector3(0, lerpf(-0.2, 0.0, smoothstep(0.02, 0.12, t) * rest) - beben, 0)
	schollen.rotation.y = fund.saat
	schollen.scale = Vector3(1, 1.25, 1) * fund.gross
	schollen.set_instance_shader_parameter(&"da", _rest)
	_licht.boden(Fundlicht.Art.STAUB, boden, 0.62 * fund.gross, Color(0.006, 0.006, 0.01, 0.95 * smoothstep(0.0, 0.08, t) * rest), fund.saat)
	_licht.boden(Fundlicht.Art.RISSE, boden + Vector3(0, 0.004, 0), 1.75 * fund.gross, Color(0.0, 0.0, 0.0, 1.3 * rest), floorf(fund.saat) + clampf(0.55 * smoothstep(0.0, 0.1, t) + 0.4 * smoothstep(AUFSCHLAG, AUFSCHLAG + 0.05, t), 0.0, 0.95))
	_staubstoss(fund.ort, fund.saat, (t - 0.03) / 0.4, 9, 0.62 * fund.gross, 0.6)
	_staubstoss(fund.ort, fund.saat + 7.0, (t - AUFSCHLAG) / 0.62, 17, 0.85 * fund.gross, 1.0)
	_splitter(fund.ort, fund.saat, t - 0.04, 8, fund.gross, 0.55)
	_splitter(fund.ort, fund.saat + 5.0, t - AUFSCHLAG, 11, 1.1 * fund.gross, 0.6)
	_splitter(fund.ort + Vector3(0, 0.25, 0), fund.saat + 9.0, t - fund.zeigen + VORBRUCH, 9, 0.8 * fund.gross, 0.5)

	var lage: Transform3D = _erzlage(fund, minf(t, fund.zeigen))
	# Vor dem Bruch arbeiten die Nähte.
	var spannung: float = smoothstep(fund.zeigen - VORBRUCH - 0.16, fund.zeigen - VORBRUCH, t)
	var fertig: int = 0
	for i: int in zahl:
		var teil: MeshInstance3D = fund.koerper[i + 1]
		var mitte: Vector3 = fund.stuecke[i].mitte
		var start: Vector3 = lage * (mitte * (1.0 + 0.3 * spannung * spannung) * fund.gross)
		var loesung: float = fund.zeigen - VORBRUCH + abstand * i
		var u: float = (t - loesung) / einzeln if loesung < fund.halt else 0.0
		teil.visible = true
		teil.set_instance_shader_parameter(&"da", _rest)
		if u <= 0.0:
			teil.position = start + Vector3(sin(t * 83.0 + i), 0, cos(t * 71.0 + i)) * 0.012 * spannung
			teil.basis = lage.basis * Basis.from_scale(Vector3.ONE * fund.gross)
			teil.set_instance_shader_parameter(&"glanz", clampf((t - 0.42 - 0.03 * i) / 0.4, 0.0, 1.0))
			continue
		# Am Gürtel hängen die Stücke kurz beisammen, dann sind sie verstaut.
		var ziel: Vector3 = _einsatz.held.position + Vector3(0, 0.72 + 0.1 * (i % 3), 0) + _links() * (0.4 + 0.07 * (i % 2)) + _einsatz.held.blick * (0.13 * (i % 3) - 0.13)
		if u >= 1.0:
			fertig += 1
			var fort: float = smoothstep(ende + 0.12, ende + NACHLAUF, t)
			teil.position = ziel + Vector3(0, 0.07 * sin(PI * clampf((u - 1.0) * 3.0, 0.0, 1.0)), 0)
			teil.basis = Basis(Vector3.UP, fund.saat + i * 2.1) * Basis.from_scale(Vector3.ONE * fund.gross * 0.36 * maxf(0.001, 1.0 - fort))
			teil.set_instance_shader_parameter(&"glanz", clampf((t - ende) / 0.3, 0.0, 1.0))
			if fund.gemeldet < fertig:
				fund.gemeldet = fertig
				if fertig < zahl:
					var schlag := Ankunft.new()
					schlag.art = "stufe"
					schlag.ort = _einsatz.held.position
					schlag.gross = 1.0 + i
					_ankuenfte.append(schlag)
			continue
		# Erst ein Sprung auf den Boden, dann einer an den Gürtel.
		# Die Trittstelle bleibt am Boden, auch wenn der Held weiterläuft.
		if fund.tritte.size() <= i:
			var hin: Vector3 = (ziel - start) * Vector3(1, 0, 1)
			# Weiter Fächer, abwechselnd links und rechts, damit sie nie auf einer
			# Bahn liegen, auch wenn der Held dicht daneben steht.
			var faecher: float = (0.55 + 0.75 * floorf(i * 0.5) / 2.0) * (1.0 if i % 2 == 0 else -1.0)
			var vor: float = clampf(hin.length() * 0.45, 0.5, 1.9) * (1.0 - 0.18 * floorf(i * 0.5))
			var stelle: Vector3 = (fund.ort + hin.normalized() * vor + hin.cross(Vector3.UP).normalized() * faecher) * Vector3(1, 0, 1)
			# Vor Gesicht und Klinge springt keines vorbei, es weicht zur Schildseite aus.
			var neben: float = (stelle - _einsatz.held.position).dot(_links())
			stelle += _links() * maxf(0.0, 0.75 + 0.12 * i - neben)
			fund.tritte.append(stelle * Vector3(1, 0, 1) + Vector3(0, 0.13, 0))
		var tritt: Vector3 = fund.tritte[i]
		var bis: float = 0.46
		var last: float = 0.0
		if u < bis:
			var v: float = u / bis
			teil.position = start.lerp(tritt, v) + Vector3(0, 0.42 * 4.0 * v * (1.0 - v), 0)
		else:
			# Kurz sitzt es auf, dann springt es weiter.
			var v: float = clampf((u - bis - 0.09) / (0.91 - bis), 0.0, 1.0)
			last = 1.0 - smoothstep(0.0, 0.14, u - bis)
			teil.position = tritt.lerp(ziel, v * lerpf(0.7, 1.0, v)) + Vector3(0, 0.45 * 4.0 * v * (1.0 - v) - 0.05 * last, 0)
		if u >= bis:
			var seit: float = (u - bis) * einzeln
			var grund: Vector3 = tritt * Vector3(1, 0, 1)
			_licht.boden(Fundlicht.Art.RISSE, grund + Vector3(0, 0.024, 0), 0.55, Color(0.0, 0.0, 0.0, 1.2 * (1.0 - smoothstep(0.1, 0.23, seit))), float(i) + 0.8)
			_staubstoss(grund, fund.saat + i, seit / 0.24, 7, 0.42, 1.2)
			_splitter(grund, fund.saat + 13.0 * i, seit, 4, 0.6, 0.24)
		# Es rollt schwer durch die Luft, die Felsseite zur Kamera, am Rand die Ader.
		var rolle: float = u * (4.2 + i % 2) * (1.0 if tritt.x < start.x else -1.0)
		var aussen: Basis = Basis(blick, rolle) * Basis(Quaternion(mitte.normalized(), (blick * 0.85 + _einsatz.kamera_ausrichtung().y * 0.5).normalized()))
		teil.basis = Basis(lage.basis.get_rotation_quaternion().slerp(aussen.get_rotation_quaternion(), smoothstep(0.0, 0.35, u))) * Basis.from_scale(Vector3(1.0 + 0.12 * last, 1.0 - 0.18 * last, 1.0 + 0.12 * last) * fund.gross * lerpf(1.0, 0.7, smoothstep(0.0, 0.3, u)) * lerpf(1.0, 0.52, smoothstep(0.6, 1.0, u)))
		teil.set_instance_shader_parameter(&"glanz", 0.0)
	# Kurzer Glanz auf den Metallspitzen
	if t > 0.45 and t < fund.zeigen:
		var nr: int = 0
		for stueck: Erzbrocken.Stueck in fund.stuecke:
			for spitze: Vector3 in stueck.spitzen:
				nr += 1
				var puls: float = pow(maxf(0.0, sin((t - 0.45) * 7.5 - nr * 1.15)), 8.0)
				if puls > 0.05 and nr % 2 == 1:
					_licht.bild(Fundlicht.Art.STERN, lage * (spitze * fund.gross) + blick * 0.1, 0.24 * puls, Color(0.9, 0.92, 1.0, 0.9 * puls))
	if not _belegt("gegenstand"):
		_lampe(0, fund.ort + Vector3(0, 1.2, 0.4), Color(0.8, 0.86, 1.0), 0.9 * rest * smoothstep(0.1, 0.4, t))
	if fertig == zahl and not fund.da:
		_komme_an(fund, false, true)
	if t > ende + NACHLAUF:
		_entferne(fund)


func _belegt(art: String) -> bool:
	for fund: Fund in _funde:
		if fund.art == art and fund.alter > 0.0:
			return true
	return false


# Ausrüstung: Das Stück formt sich über einem Zeichen am Boden. Rangsteine
# darunter, Fassung und Krone aus Licht nennen die Seltenheit auch ohne Farbe.
func _gegenstand(fund: Fund, blick: Basis) -> void:
	var t: float = fund.alter
	var farbe: Color = Fundmodelle.RANGFARBEN[fund.rang]
	var stueck: MeshInstance3D = fund.koerper[0]
	var formen: float = clampf(t / 0.5, 0.0, 1.0)
	var flug: float = clampf((t - fund.zeigen) / fund.flug, 0.0, 1.0)
	var schwung: float = 1.0 + (RUCK + 1.0) * pow(formen - 1.0, 3.0) + RUCK * pow(formen - 1.0, 2.0)
	var stand: Vector3 = fund.ort + Vector3(0, lerpf(0.35, 1.25, schwung) + 0.05 * sin(t * 3.4), 0)
	if flug <= 0.0:
		fund.von = stand
	# Es kommt möglichst fern vom Schwert des Helden ins Gepäck und bleibt bis
	# zuletzt als Gegenstand zu erkennen.
	# Es endet im Bild neben der Hüfte und kreuzt nie den Kopf, sonst sähe es
	# aus, als setzte er es auf.
	var held: Vector3 = _einsatz.held.position
	var waffe: bool = fund.platz == "waffe"
	if flug > 0.0 and fund.seite == 0.0:
		var links: float = _links().dot(blick.x)
		if absf(links) < 0.25:
			links = fund.von.x - held.x
		fund.seite = -1.0 if links < 0.0 else 1.0
		# Von oben im Bild kommt es auf seiner Seite herunter. Eine Waffe nie an
		# der Schwerthand, sonst sähe es aus, als griffe er zu.
		if not waffe and fund.von.z - held.z < -0.1 and absf(fund.von.x - held.x) > 0.05:
			fund.seite = signf(fund.von.x - held.x)
	var kreuzt: bool = (fund.von.x - held.x) * fund.seite < 0.3
	var bogen := Vector3(fund.seite * (0.9 if kreuzt else 1.0), 0, 1.5 if kreuzt and fund.von.z - held.z >= -0.1 else 0.3)
	if waffe and kreuzt and fund.von.z - held.z < -0.1:
		# Hinter dem Helden herum auf die andere Seite
		bogen = Vector3(fund.seite * 1.3, 0, -1.5 * minf(1.0, absf(fund.von.x - held.x) / 2.5))
	var ort: Vector3 = _flugort(fund.von, held + Vector3(0.36 * fund.seite, 0.72, 0.12), flug, 0.3 if kreuzt else 0.7, bogen) if flug > 0.0 else stand
	var gross: float = fund.gross * lerpf(0.55, 1.0, minf(1.0, schwung)) * lerpf(1.0, 0.52, smoothstep(0.0, 0.8, flug)) * lerpf(1.0, 0.35, smoothstep(0.86, 1.0, flug))
	stueck.visible = true
	stueck.position = ort
	# Die Waffe schwebt mit der Spitze nach unten, so gleicht sie keinem Hieb.
	var neigung: float = (PI - 0.42 if waffe else 0.0) + 0.3 * sin(PI * flug)
	stueck.basis = Basis.from_euler(Vector3(-0.78, 0.34 * sin(t * 2.3 + 0.6), 0.0)) * Basis(Vector3.BACK, neigung) * Basis.from_scale(Vector3.ONE * gross)
	stueck.set_instance_shader_parameter(&"da", minf(formen, _rest))
	stueck.set_instance_shader_parameter(&"glanz", clampf((t - 0.55) / 0.55, 0.0, 1.0))
	stueck.set_instance_shader_parameter(&"glut", 0.05 * sin(PI * minf(1.0, flug * 1.1)))

	var zeichen: float = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.0, 0.5, flug))
	var am_boden: Vector3 = fund.ort + Vector3(0, 0.035, 0)
	_licht.boden(Fundlicht.Art.STAUB, am_boden, 1.05, Color(0.01, 0.01, 0.012, 0.6 * zeichen), fund.saat)
	_licht.boden(Fundlicht.Art.RING, am_boden, 0.82, Color(farbe, 0.8 * zeichen), 0.035)
	if fund.rang >= 1:
		_licht.boden(Fundlicht.Art.RING, am_boden, 1.08, Color(farbe, 0.7 * zeichen), 0.022)
		for i: int in 4 * fund.rang:
			var w: float = TAU * i / (4.0 * fund.rang) + t * 0.7
			_licht.boden(Fundlicht.Art.RAUTE, am_boden + Vector3(cos(w), 0.004, sin(w)) * 0.95, 0.1, Color(farbe, zeichen))
	if fund.rang == 2:
		_licht.bild(Fundlicht.Art.KRANZ, ort - blick.z * 0.4, 1.75 * lerpf(0.6, 1.0, formen) * (1.0 - 0.6 * flug), Color(farbe, 0.36 * formen * (1.0 - flug)), t * 0.55)
		_licht.strich(Fundlicht.Art.SCHEIN, am_boden - blick.z * 0.7, am_boden - blick.z * 0.7 + Vector3(0, 4.6, 0), 0.36, Color(farbe, 0.4 * zeichen))
	# Beim Amulett sitzt der Schein hinter dem Anhänger, nicht in der Schlaufe.
	var kern: Vector3 = stueck.basis * Vector3(0, -0.42, 0) if fund.platz == "amulett" else Vector3.ZERO
	_licht.bild(Fundlicht.Art.SCHEIN, ort + kern - blick.z * 0.4, (0.95 if kern == Vector3.ZERO else 0.6 + 0.2 * fund.rang) * lerpf(0.5, 1.0, formen), Color(farbe, [0.16, 0.26, 0.24][fund.rang] * (1.0 - 0.5 * flug)))
	# Alle Rauten zugleich und vor dem frühesten Abflug: Eine Teilzahl stünde für
	# einen anderen Rang.
	var auf: float = smoothstep(0.26, 0.42, t) * (1.0 - smoothstep(0.0, 0.3, flug))
	for i: int in fund.rang + 1:
		if auf > 0.0:
			var x: float = (i - fund.rang * 0.5) * 0.42
			_licht.bild(Fundlicht.Art.RAUTE, stand - blick.y * 1.12 + blick.x * x + blick.z * 0.5, 0.2 * (1.0 + 0.7 * (1.0 - auf)), Color(farbe, auf))
	# Aufsteigende Funken, mehr mit dem Rang
	for i: int in 4 + 5 * fund.rang:
		var u: float = fposmod(t * 0.8 + i * 0.37, 1.0)
		var w: float = i * 2.4 + fund.saat
		_licht.bild(Fundlicht.Art.STERN, fund.ort + Vector3(cos(w) * 0.75, 0.1 + 1.9 * u, sin(w) * 0.75), 0.12, Color(farbe, zeichen * sin(PI * u) * 0.8))
	fund.schweif.append(ort)
	if fund.schweif.size() > 12:
		fund.schweif.remove_at(0)
	# Funken fallen vom Weg ab, eine geschlossene Spur sähe nach einem Hieb aus.
	if flug > 0.0:
		for i: int in fund.schweif.size() - 1:
			var alt: float = 1.0 - float(i) / fund.schweif.size()
			var w: float = i * 2.4 + fund.saat
			var p: Vector3 = fund.schweif[i] + blick.x * cos(w) * 0.22 + blick.y * (sin(w) * 0.2 - 0.55 * alt * alt)
			_licht.bild(Fundlicht.Art.RAUTE if fund.rang > 0 and i % 3 == 0 else Fundlicht.Art.STERN, p, (0.055 if fund.rang > 0 and i % 3 == 0 else 0.13) * (1.0 - 0.6 * alt), Color(farbe, 0.8 * (1.0 - alt)))
	_lampe(1, ort + Vector3(0, 0.6, 0.6), farbe, [0.8, 1.1, 1.1][fund.rang] * formen)
	if flug >= 1.0:
		_komme_an(fund)


# Befreite: Lichter ziehen gemeinsam zum Helden und umkreisen ihn, bevor sie
# bei ihm bleiben. Alvar fliegt als geflügeltes Licht voraus.
func _geleit(fund: Fund) -> void:
	var flug: float = (fund.alter - fund.zeigen) / fund.flug
	if flug <= 0.0:
		return
	var zahl: int = {"gefangene": 7, "offizier": 3, "legende": 1}[fund.art]
	var ziel: Vector3 = _brust()
	for i: int in zahl:
		var kopf: float = clampf(flug * 1.12 - 0.06 * i, 0.0, 1.0)
		var punkte := PackedVector3Array()
		for j: int in 12:
			var s: float = clampf(kopf - 0.24 * (1.0 - j / 11.0), 0.0, 1.0)
			punkte.append(_geleitort(fund, ziel, s, i, zahl))
		if punkte[0].is_equal_approx(punkte[11]):
			continue
		var kraft: float = smoothstep(0.0, 0.1, flug) * (1.0 - smoothstep(0.9, 1.0, kopf) * 0.6)
		_licht.band(punkte, 0.2 if fund.art != "gefangene" else 0.12, Color(fund.farbe, 0.8 * kraft), fund.alter * 1.5 + i * 2.1, 0.08)
		_licht.bild(Fundlicht.Art.SCHEIN, punkte[11], 0.24, Color(fund.farbe, 0.8 * kraft))
		if fund.art == "legende":
			_schwingen(punkte[11], (punkte[11] - punkte[9]).normalized(), fund.farbe, 0.95 * (1.0 - 0.4 * flug), sin(fund.alter * 15.0), kraft)
	_lampe(1, ziel.lerp(fund.von, 1.0 - clampf(flug, 0.0, 1.0)) + Vector3(0, 0.6, 0.5), fund.farbe, 1.3)
	if flug >= 1.0 + 0.06 * (zahl - 1) / 1.12:
		_komme_an(fund)


func _geleitort(fund: Fund, ziel: Vector3, s: float, i: int, zahl: int) -> Vector3:
	var w: float = TAU * i / zahl + fund.saat + s * (7.5 if fund.art == "legende" else 5.0)
	var breite: float = (0.75 if fund.art == "gefangene" else 0.35) * (1.0 - s) + (1.15 if fund.art == "legende" else 0.7) * sin(PI * minf(1.0, s * 0.9 + 0.1)) * s
	var hoch: float = (1.5 if fund.art == "legende" else 0.8) * sin(PI * s) * (1.0 - 0.4 * s)
	return fund.von.lerp(ziel, smoothstep(0.0, 0.82, s)) + Vector3(cos(w) * breite, hoch, sin(w) * breite)


## Zwei Vogelschwingen: ein gebogener Arm, von dem fünf Federn nach hinten
## wehen. Sie schlagen quer zur Flugrichtung.
func _schwingen(ort: Vector3, richtung: Vector3, farbe: Color, weite: float, schlag: float, kraft: float) -> void:
	var quer: Vector3 = richtung.cross(Vector3.UP).normalized()
	for seite: float in [-1.0, 1.0]:
		var arm := PackedVector3Array()
		for j: int in 7:
			var u: float = j / 6.0
			arm.append(ort + (quer * seite * u + Vector3.UP * (0.4 * schlag * u * u + 0.3 * u * (1.0 - u)) + richtung * (0.32 * sin(PI * u * 0.8) - 0.3 * u * u)) * weite)
		arm.reverse()
		_licht.band(arm, 0.09, Color(farbe, 0.9 * kraft), schlag * 0.2 + 3.0, 0.3)
		for i: int in 5:
			var u: float = 0.16 + 0.21 * i
			var ansatz: Vector3 = arm[6 - roundi(u * 6.0)]
			var lang: float = lerpf(0.5, 0.78, u) * weite
			var feder := PackedVector3Array()
			for j: int in 6:
				var s: float = j / 5.0
				feder.append(ansatz + (-richtung * (1.0 - 0.45 * u) + quer * seite * (0.15 + 0.6 * u) * s) * lang * s - Vector3.UP * 0.12 * s * s)
			feder.reverse()
			_licht.band(feder, lerpf(0.1, 0.075, u), Color(farbe.lerp(Color(0.12, 0.4, 1.0), 0.35), 0.75 * kraft), i * 1.3 + schlag * 0.2, 0.08)


# Die Aufnahme am Helden. Sie folgt ihm und bleibt eng am Körper. Auf ihm
# selbst liegt nur gefärbtes Licht, die Rüstung bleibt immer zu erkennen.
func _zeige_ankunft(an: Ankunft, blick: Basis) -> void:
	var s: float = an.alter / ANKUNFT
	var held: Vector3 = _einsatz.held.position
	var fuss: Vector3 = held + Vector3(0, 0.045, 0)
	var puls: float = smoothstep(0.0, 0.12, s) * (1.0 - s) * (1.0 - s)
	var farbe: Color = an.farbe
	# Im Kampf treten die Befreiten zurück: Gegner und Warnflächen gehen vor.
	var kampf: bool = _einsatz.phase == HoellenEinsatz.Phase.KAMPF
	var deckung: float = 0.5 if kampf else 1.0
	# Umhang und Schwingen entfalten sich.
	var auf: float = smoothstep(-0.02, 0.15, an.alter)
	match an.art:
		"energie":
			farbe = ENERGIE
			# Der Rest der Kraft windet sich vom Boden um ihn hoch und schließt sich.
			for i: int in 4:
				var strang := PackedVector3Array()
				for j: int in 11:
					var u: float = clampf(s * 1.5 - 0.45 + 0.45 * j / 10.0 - 0.05 * i, 0.0, 1.0)
					var w: float = u * 5.5 + TAU * i / 4.0
					strang.append(fuss + Vector3(cos(w), 0, sin(w)) * 0.72 * (1.0 - u * u) + Vector3(0, 0.05 + 1.05 * u, 0))
				_licht.band(strang, 0.13 * an.gross, Color(ENERGIE, 1.1 * (1.0 - s)), s * 3.0 + i, 0.1)
			_licht.boden(Fundlicht.Art.SCHEIN, fuss, 1.5 * an.gross, Color(ENERGIE, 0.9 * puls), 1.0)
		"erz", "stufe":
			# Schwer am Gürtel: Splitter fallen, Staub weicht unter den Füßen, beim
			# letzten Stück gibt der Boden nach.
			farbe = Color(0.8, 0.86, 1.0)
			var ganz: bool = an.art == "erz"
			_splitter(an.ort + Vector3(0, 0.55, 0.25), an.gross * 3.1, an.alter, 8 if ganz else 4, 0.75, ANKUNFT)
			_staubstoss(an.ort, an.gross, s * (1.0 if ganz else 1.5), 9 if ganz else 4, 0.6 if ganz else 0.42, 0.9)
			if ganz:
				_licht.boden(Fundlicht.Art.RISSE, an.ort + Vector3(0, 0.022, 0), 1.0, Color(0.0, 0.0, 0.0, 1.2 * (1.0 - s * s)), 5.0 + 0.8 * smoothstep(0.0, 0.1, s))
				# Silber und Gold blitzen am Gürtel auf, ungleich wie eine Druse.
				var guertel: Vector3 = held + Vector3(0, 0.85, 0) + _links() * 0.45 + blick.z * 0.5
				var aussen: float = -1.0 if _links().dot(blick.x) < 0.0 else 1.0
				for i: int in 7:
					var w: float = -0.25 + 0.3 * i + 0.3 * _wurf(an.gross, i + 11.0)
					var weg: Vector3 = blick.x * cos(w) * aussen + blick.y * sin(w)
					# Drei lange Strahlen bei jeder Menge, dazwischen kurze.
					var wucht: float = [0.3, 0.95, 0.15, 0.75, 0.4, 1.0, 0.25][i] + 0.15 * _wurf(an.gross, i + 23.0) - 0.1
					# Jeder Strahl hat seinen eigenen Augenblick.
					var e: float = clampf(s * 1.05 - 0.12 * _wurf(an.gross, i + 37.0), 0.0, 1.0)
					var innen: float = lerpf(0.1, 0.24, _wurf(an.gross, i + 41.0)) + 0.3 * e
					var lang: float = lerpf(0.24, 1.0, wucht * wucht) * smoothstep(0.0, 0.16, e) * (1.0 - e)
					_licht.strich(Fundlicht.Art.SCHEIN, guertel + weg * innen, guertel + weg * (innen + lang), lerpf(0.045, 0.085, wucht), Color(Color(0.72, 0.8, 1.0) if _wurf(an.gross, i + 53.0) < 0.6 else Color(1.0, 0.68, 0.24), 1.4 * (1.0 - e)))
			puls *= 0.35 if ganz else 0.0
		"gegenstand":
			farbe = Fundmodelle.RANGFARBEN[an.rang]
			# Metall rastet ein: gerade Funken springen von der Hüfte.
			var huefte: Vector3 = held + Vector3(0.36 * an.seite, 0.72, 0.12) + blick.z * 0.7
			var funken: int = 6 + 3 * an.rang
			for i: int in funken:
				var w: float = TAU * (i + 0.5) / funken
				var weg: Vector3 = blick.x * cos(w) + blick.y * sin(w)
				var innen: float = lerpf(0.26, 0.8, sqrt(s))
				_licht.strich(Fundlicht.Art.SCHEIN, huefte + weg * innen, huefte + weg * (innen + 0.34 * (1.0 - s)), 0.05, Color(farbe, 1.3 * (1.0 - s)))
			_licht.bild(Fundlicht.Art.STERN, huefte, 0.4, Color(farbe, 0.8 * maxf(0.0, 1.0 - s * 2.5)))
			for i: int in an.rang + 1:
				var x: float = (i - an.rang * 0.5) * 0.36
				_licht.bild(Fundlicht.Art.RAUTE, held + Vector3(0, 2.25 + 0.35 * s, 0) + blick.x * x + blick.z, 0.17, Color(farbe, 1.0 - s * s * s))
		"gefangene":
			# Eine kleine Schar tritt zu beiden Seiten an ihn heran.
			for i: int in SCHAR.size():
				var platz: Vector4 = SCHAR[i]
				# Nur zwei bleiben, dicht hinter ihm.
				if kampf and platz.y > 0.2:
					continue
				var p: Vector3 = fuss + (blick.x * platz.x * 0.6 + Vector3(0, 0, -0.7) if kampf else (blick.x * platz.x + Vector3(0, 0, platz.y)) * (1.12 - 0.3 * s))
				_licht.boden(Fundlicht.Art.SCHEIN, p, 0.45, Color(farbe, 0.5 * deckung * (1.0 - s)), 1.0)
				_licht.bild(Fundlicht.Art.GESTALT, p + blick.y * platz.z, platz.z * 0.5, Color(1.0, 0.6, 0.2, 0.92 * deckung * minf(1.0, 2.6 * (1.0 - s)) * smoothstep(0.0, 0.3, s)), i + 0.98 * platz.w * smoothstep(0.1, 0.5, s), 2.0)
		"offizier":
			# Der Geist legt sich ihm als wehender Umhang um die Schultern.
			var hinten: Vector3 = -_einsatz.held.blick
			var quer: Vector3 = hinten.cross(Vector3.UP).normalized()
			for i: int in 7:
				var x: float = (i - 3) / 3.0
				var bahn := PackedVector3Array()
				for j: int in 8:
					var u: float = (1.0 - j / 7.0) * auf
					bahn.append(held + quer * x * (0.3 + 0.4 * u) + Vector3(0, 1.5 - 1.35 * u * u, 0) + hinten * (0.12 + (1.05 + 0.14 * sin(s * 9.0 + i * 1.3)) * u))
				_licht.band(bahn, 0.15, Color(farbe, 0.95 * deckung * auf * (1.0 - s)), s * 2.0 + i, 0.4)
		"legende":
			_schwingen(held + Vector3(0, 1.7, 0), Vector3(0, -0.35, 1).normalized(), farbe, (0.85 if kampf else 1.2) * lerpf(0.3, 1.0, auf), 1.0 - s, deckung * auf * (1.0 - s))
	_lampe(2, held + Vector3(0, 1.5, 0) + blick.z * 0.9, farbe, 3.2 * puls * an.gross)
