class_name Thronkehr
extends Node3D
## Das Ende eines Einsatzes in der Hölle. Nach einem gehaltenen Ritual trägt
## die Lichtsäule den Helden in die Thronhalle, und dort kommt an, was die Welt
## verbucht hat: Energie in den Flammen, Erz und Fundstücke auf den Altären,
## Befreite an den Stufen. Nach dem Tod verstreut sich die getragene Beute.
## Ergebnis und Weiter warten auf nichts davon. Die Halle steht weit abseits des Raums in derselben Welt.

const ORT := Vector3(0, 0, 600)
const WECHSEL: float = 0.86
const VIOLETT := Color(0.56, 0.26, 1.0)
const HELL := Color(0.86, 0.72, 1.0)
const GOLD := Color(1.0, 0.72, 0.34)
const GLUT := Color(1.0, 0.3, 0.08)
const FACKELN: Array[Vector3] = [Vector3(-3.35, 1.32, -2.9), Vector3(3.35, 1.32, -2.9)]
const KRONSTEIN := Vector3(0, 2.85, -4.4)
const ERZALTAR := Vector3(-3.05, 0.62, 0.3)
const STUECKALTAR := Vector3(3.05, 0.62, 0.3)
const MAX_STUECKE: int = 5
## So lange nach dem Tod sinkt der Held, dann erst löst sich die Beute von ihm.
const STURZ: float = 0.86
## Die geborstene Lehne: was stehen bleibt und was herabgestürzt ist
const STUMPF: Array[Vector2] = [Vector2(-0.72, 0), Vector2(0.72, 0), Vector2(0.77, 0.62), Vector2(0.52, 0.86), Vector2(0.3, 0.62), Vector2(0.05, 1.06), Vector2(-0.22, 0.86), Vector2(-0.46, 1.42), Vector2(-0.8, 1.12)]
const KRONE: Array[Vector2] = [Vector2(-0.84, 1.3), Vector2(-0.46, 1.55), Vector2(-0.22, 1.0), Vector2(0.05, 1.2), Vector2(0.3, 0.76), Vector2(0.52, 1.0), Vector2(0.79, 0.8), Vector2(0.86, 1.4), Vector2(1.12, 2.2), Vector2(0.62, 1.9), Vector2(0.5, 2.55), Vector2(0.22, 2.15), Vector2(0, 2.9), Vector2(-0.22, 2.15), Vector2(-0.5, 2.55), Vector2(-0.62, 1.9), Vector2(-1.12, 2.2)]

enum Ablauf { KEINER, HEIMKEHR, WELTENDE, TOD }

## Stein und Schmuck der Halle
static var _hallennetze: Array[ArrayMesh] = []
## Dieselbe Halle, nachdem der Thron gefallen ist
static var _truemmernetze: Array[ArrayMesh] = []


class Rest:
	var knoten: Gegner
	var ort: Vector3
	var alter: float = -1.0


class Gabe:
	var teil: MeshInstance3D
	var von: Vector3
	var ziel: Vector3
	var beginn: float
	var farbe: Color
	var rang: int = -1
	var gross: float = 1.0
	## Was am Thron ankommt. Alles andere behält die Hölle.
	var bleibt: bool = true
	var schein: Color


var _einsatz: HoellenEinsatz
var _ablauf := Ablauf.KEINER
var _t: float = 0.0
var _in_halle: bool = false
var _selbst_bewegt: bool = false
var _halle: Node3D
var _bauten: Array[MeshInstance3D] = []
## Was noch zu bauen ist
var _bauplan: Array[Callable] = []
var _bereit: bool = false
var _gefallen: bool = false
var _boden: ShaderMaterial
var _licht := Fundlicht.new()
var _lampen: Array[OmniLight3D] = []
var _schleier: ColorRect
var _reste: Array[Rest] = []
var _gaben: Array[Gabe] = []
var _heimkehrer: Array[Befreiung] = []
var _vorrat: Dictionary[String, Array] = {}
var _saat := PackedFloat32Array()
var _mitte: Vector3
var _energie: float = 0.0
var _energie_anteil: float = 0.0
var _seelen: int = 0
var _geister: int = 0


func _init(einsatz: HoellenEinsatz) -> void:
	_einsatz = einsatz
	name = "Thronkehr"
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 4021
	for i: int in 96:
		_saat.append(zufall.randf())
	add_child(_licht)
	# Beim Laden des Einsatzes, im Ritual stockte sonst das Bild.
	if _hallennetze.is_empty():
		_hallennetze = _baue_halle(false)
	Erzbrocken.ganz(3)
	Erzbrocken.stuecke(5)
	_baue_raum()


## Stellt die Heimkehrer während des Rituals bereit, je Bild einen, damit weder
## das Ritual noch die Rückkehr stockt.
func bereite_vor() -> void:
	if _bereit:
		return
	_bereit = true
	# Nur wen der Held mitführt, kann er heimbringen.
	if _einsatz.befreite > 0:
		for ort: Vector3 in [Vector3(-4.35, 0, -0.55), Vector3(-5.05, 0, 0.35), Vector3(-5.3, 0, -0.95)]:
			_bauplan.append(_stelle_bereit.bind("gefangene", ort, 0.95 + 0.08 * _saat[roundi(absf(ort.x))]))
	for i in _einsatz.offiziere:
		var ort := Vector3(2.15 + 1.25 * (i % 4), 0, -1.55 - 1.25 * floori(i / 4.0))
		_bauplan.append(_stelle_bereit.bind("offizier", ort, 1.0))
	if not _einsatz.legende.is_empty():
		_bauplan.append(_stelle_bereit.bind("legende", Vector3(-2.15, 0, -1.55), 1.04))


func _baue_weiter() -> void:
	var schritt: Callable = _bauplan.pop_front()
	schritt.call()


func _baue_raum() -> void:
	_halle = Node3D.new()
	_halle.position = ORT
	_halle.visible = false
	add_child(_halle)
	var boden := MeshInstance3D.new()
	var flaeche := PlaneMesh.new()
	flaeche.size = Vector2(34, 26)
	boden.mesh = flaeche
	_boden = ShaderMaterial.new()
	_boden.shader = preload("res://spiel/funde/thronboden.gdshader")
	boden.material_override = _boden
	_halle.add_child(boden)
	var stein := ShaderMaterial.new()
	stein.shader = preload("res://spiel/funde/thronstein.gdshader")
	if Steinwerk.lade(_einsatz.werte.hoelle_stoffe):
		var fels := Steinwerk.stoff(&"mauer", _einsatz.werte.hoelle_stoffe)
		for name_des_bilds: StringName in [&"farbe", &"relief", &"arm"]:
			stein.set_shader_parameter(name_des_bilds, fels.get_shader_parameter(name_des_bilds))
		_boden.set_shader_parameter(&"bild", fels.get_shader_parameter(&"farbe"))
		_boden.set_shader_parameter(&"relief", fels.get_shader_parameter(&"relief"))
		stein.set_shader_parameter(&"textur", 1.0)
		_boden.set_shader_parameter(&"textur", 1.0)
	for i: int in 2:
		var bau := MeshInstance3D.new()
		bau.mesh = _hallennetze[i]
		bau.material_override = stein if i == 0 else Fundmodelle.material(Color(0.3, 0.26, 0.4), Color(0.004, 0.004, 0.008), 0.012)
		_halle.add_child(bau)
		_bauten.append(bau)
	for i: int in 4:
		var lampe := OmniLight3D.new()
		lampe.position = [FACKELN[0] + Vector3(0.3, 1.1, 0.7), FACKELN[1] + Vector3(-0.3, 1.1, 0.7), Vector3(0, 4.3, -1.6), Vector3(0, 1.6, 0.6)][i]
		lampe.omni_range = [8.0, 8.0, 13.0, 6.0][i]
		lampe.omni_attenuation = 1.2
		lampe.light_specular = 0.35
		lampe.light_energy = 0.0
		_lampen.append(lampe)
		_halle.add_child(lampe)
	# Wer sich in der Halle noch bewegt, bleibt zwischen Altären und Stufen.
	for wand: Rect2 in [Rect2(-6, -2.9, 12, 0.6), Rect2(-6, 3.0, 12, 0.6), Rect2(-2.6, -3, 0.5, 7), Rect2(2.1, -3, 0.5, 7)]:
		var koerper := StaticBody3D.new()
		koerper.collision_layer = Held.EBENE_WELT
		var form := CollisionShape3D.new()
		var quader := BoxShape3D.new()
		quader.size = Vector3(wand.size.x, 3, wand.size.y)
		form.shape = quader
		form.position = Vector3(wand.get_center().x, 1.5, wand.get_center().y)
		koerper.add_child(form)
		_halle.add_child(koerper)
	_schleier = ColorRect.new()
	# Dunkles Violett: Das Ergebnis darüber bleibt auch im Wechsel lesbar.
	_schleier.color = Color(0.13, 0.05, 0.26, 0.0)
	_schleier.visible = false
	_schleier.set_anchors_preset(Control.PRESET_FULL_RECT)
	_schleier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ebene := CanvasLayer.new()
	ebene.layer = 0
	ebene.add_child(_schleier)
	add_child(ebene)


func _stelle_bereit(art: String, ort: Vector3, gross: float) -> void:
	var szene: PackedScene = _einsatz.kettenszenen.get(art)
	if szene == null:
		return
	var vorlage := Node3D.new()
	var zur_mitte: Vector3 = Vector3(0, 0, 2.6) - ort
	vorlage.position = ort
	vorlage.basis = Basis(Vector3.UP, atan2(zur_mitte.x, zur_mitte.z)).scaled(Vector3.ONE * gross)
	var figur := Befreiung.new(_einsatz, vorlage, szene, art)
	vorlage.free()
	_halle.add_child(figur)
	figur.stelle_frei()
	if not _vorrat.has(art):
		_vorrat[art] = []
	_vorrat[art].append(figur)


## Ein Gegner bleibt zurück, wenn der Kreis gehalten ist. Die Welle der
## Rückkehr löst ihn auf.
func uebernimm(einer: Gegner) -> void:
	var rest := Rest.new()
	rest.knoten = einer
	rest.ort = einer.position
	einer.process_mode = Node.PROCESS_MODE_DISABLED
	einer.collision_layer = 0
	for kind: Node in einer.get_children():
		# Warnungen und Balken gelten nicht mehr.
		if kind is VisualInstance3D and (kind as Node3D).top_level or kind in [einer._anzeige, einer._anzeige_fuellung, einer._balken, einer._erscheinen_marke]:
			(kind as Node3D).visible = false
	_reste.append(rest)


## Beginnt den Abschluss, nachdem die Welt den Ausgang verbucht hat.
## `weltende` ist der Grund, mit dem die Welt endete, sonst leer.
func beginne(art: String, weltende: String, stuecke_angekommen: int) -> void:
	_t = 0.0
	_mitte = _einsatz.held.position
	var ausgang: Welt.Ausgang = _einsatz.ausgang
	_energie = _einsatz.energie
	_energie_anteil = ausgang.energie_angekommen / _energie if _energie > 0.0 else 0.0
	if art == "tod":
		_ablauf = Ablauf.TOD
		_einsatz.ritualkreis.zerbrich()
		_einsatz.beutezug.verklinge()
		_verstreue(stuecke_angekommen)
		return
	bereite_vor()
	while not _bauplan.is_empty():
		_baue_weiter()
	_gefallen = weltende == "thron"
	_ablauf = Ablauf.WELTENDE if not weltende.is_empty() else Ablauf.HEIMKEHR
	_einsatz.ritualkreis.vollende()
	if _ablauf != Ablauf.HEIMKEHR:
		_verstreue(0)
		return
	if ausgang.befreite_angekommen > 0:
		_heimkehrer.append_array(_vorrat.get("gefangene", []))
		_seelen = mini(9, 3 + floori(ausgang.befreite_angekommen / 120.0))
	if not ausgang.offiziere_angekommen.is_empty():
		var offiziere: Array = _vorrat.get("offizier", [])
		_heimkehrer.append_array(offiziere.slice(0, ausgang.offiziere_angekommen.size()))
		_geister += ausgang.offiziere_angekommen.size()
	if not ausgang.legende_angekommen.is_empty():
		_heimkehrer.append_array(_vorrat.get("legende", []))
		_geister += 1
	var zeit: float = WECHSEL + 0.95
	if ausgang.erz_angekommen > 0.0:
		for i: int in clampi(2 + roundi(ausgang.erz_angekommen * 0.9), 3, 8):
			var w: float = i * 2.4
			var r: float = 0.0 if i == 0 else 0.3 + 0.06 * (i % 3)
			var gabe := _gabe(Erzbrocken.ganz(3) if i == 0 else Erzbrocken.stuecke(5)[i % 5].netz, ERZALTAR + Vector3(cos(w) * r, 0.2 if i < 5 else 0.42, sin(w) * r * 0.8), zeit + 0.09 * i, Color(0.8, 0.86, 1.0), 0.82 if i == 0 else 0.62)
			gabe.teil.material_override = Erzbrocken.stoff()
		zeit += 0.35
	var rucksack: Array[Dictionary] = _einsatz.welt.held.rucksack
	var zahl: int = mini(stuecke_angekommen, MAX_STUECKE)
	for i: int in zahl:
		var stueck: Dictionary = rucksack[rucksack.size() - stuecke_angekommen + i]
		var rang: int = Fundmodelle.RAENGE[stueck["seltenheit"]]
		var ort: Vector3 = STUECKALTAR + Vector3(0, 0.62, 0)
		if zahl > 1:
			ort += Vector3(0.25 * sin(i * PI), 0.18 * (i % 2), lerpf(-1.0, 1.0, float(i) / (zahl - 1)))
		var gabe := _gabe(Fundmodelle.gegenstand(stueck["platz"], rang), ort, zeit + 0.24 * i, Fundmodelle.RANGFARBEN[rang], Beutezug.GEHAEUSE[stueck["platz"]] * (0.92 if zahl < 3 else 0.72))
		gabe.rang = rang
		gabe.teil.material_override = _stueckstoff(rang)


func _stueckstoff(rang: int) -> ShaderMaterial:
	return Fundmodelle.material(Fundmodelle.RANGFARBEN[rang] * [0.25, 0.55, 0.45][rang], [Color(0.012, 0.012, 0.016), Color(0.01, 0.09, 0.03), Color(0.2, 0.08, 0.01)][rang], 0.022)


func _gabe(netz: ArrayMesh, ziel: Vector3, beginn: float, farbe: Color, gross: float) -> Gabe:
	var gabe := Gabe.new()
	gabe.teil = MeshInstance3D.new()
	gabe.teil.mesh = netz
	gabe.teil.visible = false
	gabe.ziel = ziel
	gabe.beginn = beginn
	gabe.farbe = farbe
	gabe.gross = gross
	add_child(gabe.teil)
	_gaben.append(gabe)
	return gabe


## Was der Held trug, fällt am Ort des Einsatzes zu Boden. Die letzten
## `gerettet` Stücke im Rucksack steigen stattdessen zum Thron auf.
func _verstreue(gerettet: int) -> void:
	var stuecke: Array[Dictionary] = _einsatz.funde.duplicate()
	var rucksack: Array[Dictionary] = _einsatz.welt.held.rucksack
	var angekommen: Array[Dictionary] = rucksack.slice(rucksack.size() - gerettet)
	var bleiben: Array[bool] = []
	for stueck: Dictionary in stuecke:
		var stelle: int = angekommen.find(stueck)
		bleiben.append(stelle >= 0)
		if stelle >= 0:
			angekommen.remove_at(stelle)
	# Zu viele Stücke: Der gezeigte Teil hat denselben Anteil Geretteter.
	while stuecke.size() > MAX_STUECKE:
		var weg: int = bleiben.rfind(bleiben.count(true) * 2 > bleiben.size())
		stuecke.remove_at(weg)
		bleiben.remove_at(weg)
	var weite: float = 1.7 if _ablauf == Ablauf.TOD else 2.5
	for i: int in stuecke.size():
		var rang: int = Fundmodelle.RAENGE[stuecke[i]["seltenheit"]]
		var gabe := _streugabe(Fundmodelle.gegenstand(stuecke[i]["platz"], rang), i, weite, Fundmodelle.RANGFARBEN[rang])
		gabe.rang = rang
		gabe.gross = Beutezug.GEHAEUSE[stuecke[i]["platz"]] * 0.8
		gabe.bleibt = bleiben[i]
		gabe.teil.material_override = _stueckstoff(rang)
		gabe.schein = Fundmodelle.RANGFARBEN[rang] * [0.25, 0.55, 0.45][rang]
	if _einsatz.erz > 0.0:
		var anteil: float = _einsatz.ausgang.erz_angekommen / _einsatz.erz
		var zahl: int = clampi(3 + roundi(_einsatz.erz * 0.7), 4, 7)
		for i: int in zahl:
			var gabe := _streugabe(Erzbrocken.stuecke(5)[i % 5].netz, i + 5, weite * 0.7, Color(0.8, 0.86, 1.0))
			gabe.gross = 0.55
			gabe.bleibt = i < roundi(anteil * zahl)
			gabe.teil.material_override = Erzbrocken.stoff()
			gabe.schein = Color(0.2, 0.21, 0.27)


func _streugabe(netz: ArrayMesh, nr: int, weite: float, farbe: Color) -> Gabe:
	var w: float = nr * 2.4 + 0.6
	var ziel: Vector3 = _mitte + Vector3(cos(w) * weite * 1.15, 0.2, sin(w) * weite * 0.85 + 0.2)
	return _gabe(netz, ziel, STURZ + 0.02 * nr if _ablauf == Ablauf.TOD else 0.012 * nr, farbe, 1.0)


func _process(delta: float) -> void:
	if not _bauplan.is_empty():
		_baue_weiter()
	if _ablauf == Ablauf.KEINER:
		return
	_t += delta
	var blick: Basis = _einsatz.kamera_ausrichtung()
	_licht.beginne(blick)
	_loese_gegner(delta)
	if _ablauf == Ablauf.TOD:
		_tod()
	else:
		_heimkehr()
	_licht.zeichne()


# Die Welle der Rückkehr läuft nach außen. Wen sie trifft, der verweht.
func _loese_gegner(delta: float) -> void:
	for rest: Rest in _reste.duplicate():
		var weg: Vector3 = rest.ort - _mitte
		if rest.alter < 0.0:
			if _t * 17.0 > weg.length():
				rest.alter = 0.0
			continue
		rest.alter += delta
		var s: float = rest.alter / 0.42
		if s >= 1.0:
			rest.knoten.queue_free()
			_reste.erase(rest)
			continue
		rest.knoten.position = rest.ort + weg.normalized() * 1.4 * s * s
		rest.knoten.scale = Vector3(1.0 - 0.75 * s * s, 1.0 - 0.9 * s * s, 1.0 - 0.75 * s * s)
		for i: int in 6:
			var w: float = TAU * i / 6.0 + rest.ort.x
			var ort: Vector3 = rest.knoten.position + Vector3(cos(w) * 0.45, 0.35 + 0.6 * _saat[i], sin(w) * 0.45) + weg.normalized() * s * (0.6 + _saat[i + 8])
			_licht.bild(Fundlicht.Art.STAUB, ort, 0.35 + 0.35 * s, Color(0.06, 0.025, 0.1, 0.8 * (1.0 - s)), i + rest.ort.z)
			_licht.bild(Fundlicht.Art.SCHEIN, ort, 0.2, Color(VIOLETT, 0.9 * (1.0 - s)))


func _heimkehr() -> void:
	var held: Held = _einsatz.held
	if not _in_halle:
		_mitte = held.position
		_saeule(_mitte, smoothstep(0.0, 0.5, _t))
		var welle: float = _t * 17.0
		if welle < 15.0:
			var weit: float = maxf(0.6, welle)
			_licht.boden(Fundlicht.Art.WELLE, _mitte + Vector3(0, 0.08, 0), weit / 0.95, Color(VIOLETT.lerp(HELL, 0.3), 1.1 * pow(1.0 - welle / 15.0, 1.3)), lerpf(1.3, 0.5, welle / 15.0) / weit)
		if _ablauf != Ablauf.HEIMKEHR:
			# Alles Getragene bleibt zurück, noch vor dem Schleier.
			_lege_gaben(_t, false)
			_loese_energie(_t * 2.3, 1.6)
			_loese_befreite(_t * 2.3, 1.6)
		_schleier.color.a = smoothstep(0.42, WECHSEL - 0.06, _t)
		_schleier.visible = true
		if _t >= WECHSEL:
			_betrete_halle()
		return
	var t: float = _t - WECHSEL
	if t > 1.2 and (held._laufrichtung != Vector3.ZERO or held.zustand != Held.Zustand.FREI):
		_selbst_bewegt = true
	_schleier.color.a = 1.0 - smoothstep(0.08, 0.62, t)
	_schleier.visible = _schleier.color.a > 0.0
	var gut: bool = _ablauf == Ablauf.HEIMKEHR
	# Die Säule setzt den Helden ab und sinkt in das Siegel.
	var rest: float = 1.0 - smoothstep(0.35, 1.15, t)
	if rest > 0.0:
		_saeule(ORT, rest)
	if t < 0.9:
		var weit: float = lerpf(0.5, 4.2, sqrt(t / 0.9))
		_licht.boden(Fundlicht.Art.WELLE, ORT + Vector3(0, 0.05, 0), weit, Color(VIOLETT.lerp(HELL, 0.3), 0.85 * (1.0 - t / 0.9)), 0.6 / weit)
	_boden.set_shader_parameter(&"siegel", 1.22 * (1.0 - smoothstep(0.4, 2.8, t)) if gut else 0.5 * rest)
	var flamme: float = 0.55
	if gut:
		var kraft: float = clampf(_energie * _energie_anteil * 0.12, 0.25, 1.0)
		var gestroemt: float = _energiestrom(t, kraft)
		flamme = 0.5 + kraft * gestroemt + 0.7 * gestroemt * (1.0 - smoothstep(1.7, 3.0, t))
		_lege_gaben(_t, true)
		_empfange(t)
	else:
		flamme = 0.0
	var farbe: Color = VIOLETT.lerp(GOLD, 0.35) if gut else Color(0.4, 0.42, 0.6)
	for i: int in 2:
		if not (_gefallen and i == 1):
			_flamme(ORT + FACKELN[i], flamme, i, farbe)
		_lampen[i].light_color = farbe
		_lampen[i].light_energy = (2.4 if gut else 6.0) * flamme * (0.93 + 0.07 * sin(t * 17.0 + i * 2.0))
	_lampen[2].light_color = GOLD if gut else Color(0.45, 0.5, 0.75)
	_lampen[2].light_energy = smoothstep(0.0, 0.8, t) * (3.4 if gut else 0.9)
	_lampen[3].light_color = HELL
	_lampen[3].light_energy = 0.7 + 2.5 * rest
	if gut:
		_licht.bild(Fundlicht.Art.STERN, ORT + KRONSTEIN + Vector3(0, 0, 0.3), 0.8 * flamme, Color(HELL, 0.9 * minf(1.0, flamme)))
	elif _ablauf == Ablauf.WELTENDE:
		if _gefallen:
			_trage_truemmer(t)
		for i: int in 24:
			var u: float = fposmod(t * 0.16 + _saat[i], 1.0)
			_licht.bild(Fundlicht.Art.STAUB, ORT + Vector3((_saat[i + 30] - 0.5) * 11.0, 4.0 * (1.0 - u), (_saat[i + 60] - 0.6) * 9.0), 0.07, Color(0.3, 0.28, 0.32, 0.7), i)


## Der Raum der Hölle bleibt zurück, der Held steht auf dem Siegel vor dem Thron.
func _betrete_halle() -> void:
	_in_halle = true
	if _gefallen:
		# Der Schleier deckt gerade alles, ein Stocken fällt nicht auf.
		if _truemmernetze.is_empty():
			_truemmernetze = _baue_halle(true)
		for i: int in 2:
			_bauten[i].mesh = _truemmernetze[i]
	for rest: Rest in _reste:
		rest.knoten.queue_free()
	_reste.clear()
	if _ablauf != Ablauf.HEIMKEHR:
		_leere_gaben()
	_einsatz.ritualkreis.beende()
	_einsatz.beutezug.leeren()
	_halle.visible = true
	_einsatz.held.position = ORT
	# Er steht schon richtig, wenn die Säule ihn freigibt.
	var held: Held = _einsatz.held
	held.blick = Vector3.FORWARD
	held.look_at(ORT + held.blick, Vector3.UP)
	held._figur_winkel = atan2(held.blick.x, held.blick.z)
	if held.figur != null:
		held.figur.global_rotation = Vector3(0.0, held._figur_winkel, 0.0)
	_einsatz.blicke_zum_thron()


## Die Thronhalle steht im Bild.
func in_halle() -> bool:
	return _in_halle


## Blickt der Held noch zum Thron statt zur Maus? Das endet, sobald der Spieler
## ihn in der Halle selbst bewegt oder handeln lässt.
func haelt_blick() -> bool:
	return _in_halle and not _selbst_bewegt


func _leere_gaben() -> void:
	for gabe: Gabe in _gaben:
		gabe.teil.queue_free()
	_gaben.clear()


func _saeule(ort: Vector3, kraft: float) -> void:
	for i: int in 9:
		var punkte := PackedVector3Array()
		for j: int in 12:
			var u: float = j / 11.0
			var w: float = TAU * i / 9.0 + _t * 4.5 + u * 4.2
			var r: float = lerpf(1.45, 0.85, u) * (1.15 - 0.3 * kraft)
			punkte.append(ort + Vector3(cos(w) * r, 0.05 + u * 6.5 * kraft, sin(w) * r))
		_licht.band(punkte, 0.2, Color(VIOLETT.lerp(HELL, 0.12 * (i % 3)), 0.95 * kraft), _t * 2.4 + i * 0.7, 1.0)
	_licht.strich(Fundlicht.Art.SCHEIN, ort - Vector3(0, 0.6, 0), ort + Vector3(0, 7.0 * kraft, 0), 1.5 * kraft, Color(VIOLETT, 0.4 * kraft), 1.0)
	_licht.boden(Fundlicht.Art.SCHEIN, ort + Vector3(0, 0.07, 0), 2.6, Color(VIOLETT, 0.75 * kraft), 1.0)


## Schwelender Bruch in der Rückwand, gerissener Boden und ziehender Staub
func _trage_truemmer(t: float) -> void:
	_boden.set_shader_parameter(&"glanz", 0.3)
	_lampen[1].position = Vector3(0.9, 1.7, -5.7)
	_lampen[1].light_color = GLUT
	_lampen[1].light_energy = 3.2 + 0.7 * sin(t * 2.3) + 0.3 * sin(t * 7.1)
	_lampen[2].light_energy = 1.7 * smoothstep(0.0, 0.8, t)
	_licht.bild(Fundlicht.Art.SCHEIN, ORT + Vector3(0.9, 0.9, -7.6), 3.4, Color(GLUT, 0.5 + 0.08 * sin(t * 2.3)), 1.0)
	_licht.boden(Fundlicht.Art.RISSE, ORT + Vector3(0.4, 0.012, -0.6), 5.2, Color(0.0, 0.0, 0.0, 1.3), 3.92)
	_licht.boden(Fundlicht.Art.RISSE, ORT + Vector3(-3.6, 0.012, -2.2), 2.6, Color(0.0, 0.0, 0.0, 1.2), 7.9)
	for i: int in 7:
		var u: float = fposmod(t * 0.07 + _saat[i + 40], 1.0)
		_licht.bild(Fundlicht.Art.STAUB, ORT + Vector3(lerpf(-5.0, 5.0, _saat[i + 12]) + u, 0.4 + 1.3 * u, -4.4 + 2.4 * _saat[i + 24]), 0.9 + 0.8 * u, Color(0.05, 0.045, 0.06, 0.4 * sin(PI * u)), i * 1.7)


func _flamme(ort: Vector3, staerke: float, nr: int, farbe: Color) -> void:
	if staerke < 0.04:
		# Erloschen: Nur kalter Rauch steigt noch auf.
		for i: int in 5:
			var u: float = fposmod(_t * 0.22 + i / 5.0 + nr * 0.13, 1.0)
			_licht.bild(Fundlicht.Art.STAUB, ort + Vector3(0.22 * sin(u * 4.0 + i), 0.1 + 1.7 * u, 0), 0.16 + 0.34 * u, Color(0.09, 0.09, 0.11, 0.55 * sin(PI * u)), i + u * 0.3)
		return
	for i: int in 7:
		var punkte := PackedVector3Array()
		var phase: float = _t * (5.0 + i) + nr * 2.0 + i * 1.9
		for j: int in 7:
			var u: float = 1.0 - j / 6.0
			punkte.append(ort + Vector3((i - 3) * 0.13 * (1.0 - u * 0.75) + sin(phase + u * 4.0) * 0.13 * u, 1.7 * u * (0.78 + 0.22 * sin(phase * 0.7)) * (1.0 - 0.17 * absf(i - 3)) * (0.45 + staerke * 0.8), 0.08 * (i % 3)))
		_licht.band(punkte, 0.34 * minf(1.2, 0.6 + staerke * 0.4), Color(farbe, 0.95 * minf(1.0, staerke + 0.35)), phase * 0.3, 0.12)
	_licht.bild(Fundlicht.Art.SCHEIN, ort + Vector3(0, 0.45, 0), 1.0 + 0.5 * staerke, Color(farbe, 0.32 * staerke), 1.0)


## Die angekommene Energie fließt vom Helden in Flammen und Kronstein. Liefert,
## wie viel davon schon da ist.
func _energiestrom(t: float, kraft: float) -> float:
	var beginn: float = 0.55
	var ziele: Array[Vector3] = [FACKELN[0] + Vector3(0, 0.3, 0), FACKELN[1] + Vector3(0, 0.3, 0), KRONSTEIN]
	if t < beginn + 1.5:
		for i: int in 3:
			for k: int in 2 + roundi(kraft * 2.0):
				var kopf: float = clampf((t - beginn - 0.13 * k) / 0.8, 0.0, 1.0)
				var ende: float = clampf((t - beginn - 0.13 * k - 0.24) / 0.8, 0.0, 1.0)
				if kopf <= 0.0 or ende >= 1.0:
					continue
				var punkte := PackedVector3Array()
				for j: int in 11:
					var s: float = lerpf(ende, kopf, j / 10.0)
					var bogen := Vector3(sin(s * PI * 2.0 + k * 2.1) * 0.35, 1.5 * sin(PI * s), cos(s * PI * 2.0 + k * 2.1) * 0.25)
					punkte.append(ORT + Vector3(0, 1.1, 0).lerp(ziele[i], s * s * (3.0 - 2.0 * s)) + bogen * (1.0 - s * 0.5))
				_licht.band(punkte, 0.2, Color(Beutezug.ENERGIE, 1.2), _t * 2.0 + k + i * 2.0, 0.08)
				_licht.bild(Fundlicht.Art.SCHEIN, punkte[10], 0.32, Color(Beutezug.ENERGIE, 0.9 * (1.0 - smoothstep(0.9, 1.0, kopf))))
	return smoothstep(beginn + 0.65, beginn + 1.35, t)


## Gaben fliegen vom Helden auf die Altäre oder fallen verstreut zu Boden.
func _lege_gaben(t: float, auf_altar: bool) -> void:
	for gabe: Gabe in _gaben:
		var dauer: float = 0.62 if auf_altar else (0.5 if _ablauf == Ablauf.TOD else 0.26)
		var s: float = clampf((t - gabe.beginn) / dauer, 0.0, 1.0)
		gabe.teil.visible = s > 0.0
		if s <= 0.0:
			continue
		var herkunft: Vector3 = (ORT if auf_altar else _mitte) + Vector3(0, 1.1 if _ablauf != Ablauf.TOD else 0.5, 0)
		var ziel: Vector3 = (ORT + gabe.ziel) if auf_altar else gabe.ziel
		var bogen: float = sin(PI * s) * (1.1 if auf_altar else 0.9)
		var ist_erz: bool = gabe.rang < 0
		var nach: float = t - gabe.beginn - dauer
		var ort: Vector3 = herkunft.lerp(ziel, s) + Vector3(0, bogen, 0)
		if auf_altar and not ist_erz and nach > 0.0:
			ort.y += 0.05 * sin(nach * 2.2)
		gabe.teil.position = ort
		gabe.teil.scale = Vector3.ONE * gabe.gross * lerpf(0.3, 1.0, sqrt(s))
		if ist_erz:
			gabe.teil.rotation = Vector3((1.0 - s) * 5.0, gabe.beginn * 31.0, (1.0 - s) * 3.0)
		elif auf_altar:
			gabe.teil.rotation = Vector3(-0.78, (1.0 - s) * 5.0 + 0.12 * sin(maxf(0.0, nach) * 1.3), 0)
		else:
			# Es liegt auf der Seite, hingeworfen.
			gabe.teil.rotation = Vector3(-0.35 * s, (1.0 - s) * 4.0 + gabe.beginn * 17.0, 1.35 * s)
		gabe.teil.set_instance_shader_parameter(&"glanz", clampf(nach / 0.5, 0.0, 1.0) if auf_altar or gabe.bleibt else 0.0)
		if s < 1.0:
			_licht.strich(Fundlicht.Art.SCHEIN, herkunft.lerp(ort, 0.45), ort, 0.16, Color(gabe.farbe, 0.8))
		if not auf_altar:
			continue
		var auftreffen: float = 1.0 - clampf(nach / 0.35, 0.0, 1.0) if nach > 0.0 else 0.0
		_licht.boden(Fundlicht.Art.RING, ziel - Vector3(0, 0.12 if ist_erz else 0.56, 0), 0.75 * (1.2 - 0.6 * auftreffen), Color(gabe.farbe, auftreffen), 0.08)
		if not ist_erz and nach > 0.0:
			_licht.boden(Fundlicht.Art.SCHEIN, ziel - Vector3(0, 0.56, 0), 0.62, Color(gabe.farbe, 0.55), 1.0)
			for i: int in gabe.rang + 1:
				_licht.bild(Fundlicht.Art.RAUTE, ziel + Vector3((i - gabe.rang * 0.5) * 0.24, -0.5, 0.52), 0.1 + 0.02 * gabe.rang, Color(gabe.farbe, minf(1.0, nach * 4.0)))


## Befreite treten aus dem Licht. Mehr Lichter stehen für die ganze Gruppe.
func _empfange(t: float) -> void:
	for i: int in _heimkehrer.size():
		var figur: Befreiung = _heimkehrer[i]
		var beginn: float = 0.75 + 0.16 * i
		var kopf: float = clampf((t - beginn) / 0.6, 0.0, 1.0)
		var farbe: Color = Befreiung.GOLD if figur.art == "gefangene" else Befreiung.EIS
		var ziel: Vector3 = figur.position + Vector3(0, 0.9, 0)
		if kopf > 0.0 and kopf < 1.0:
			var punkte := PackedVector3Array()
			for j: int in 10:
				var s: float = clampf(kopf - 0.3 * (1.0 - j / 9.0), 0.0, 1.0)
				punkte.append(ORT + Vector3(0, 1.1, 0).lerp(ziel, s) + Vector3(0, 0.9 * sin(PI * s), 0))
			_licht.band(punkte, 0.24, Color(farbe, 1.2), _t * 2.0 + i, 0.08)
		figur.erscheine(clampf((t - beginn - 0.5) / 0.95, 0.0, 1.0), t)
		var da: float = smoothstep(beginn + 0.4, beginn + 0.9, t)
		_licht.boden(Fundlicht.Art.SCHEIN, ORT + figur.position + Vector3(0, 0.04, 0), 1.0, Color(farbe, da * (0.35 + 0.9 * (1.0 - smoothstep(beginn + 1.0, beginn + 2.2, t)))), 1.0)
	for i: int in _seelen:
		var u: float = clampf((t - 1.0 - 0.07 * i) / 0.9, 0.0, 1.0)
		if u <= 0.0:
			continue
		var platz := Vector3(-5.9 - 0.45 * (i % 3), 0.6, -1.7 + 0.42 * i)
		var ort: Vector3 = ORT + Vector3(0, 1.1, 0).lerp(platz, u * u * (3.0 - 2.0 * u)) + Vector3(0, 0.7 * sin(PI * u) + 0.05 * sin(t * 2.4 + i), 0)
		_licht.strich(Fundlicht.Art.SCHEIN, ort - Vector3(0, 0.45, 0), ort + Vector3(0, 0.3, 0), 0.17, Color(Befreiung.GOLD, 0.75))
		_licht.bild(Fundlicht.Art.SCHEIN, ort + Vector3(0, 0.36, 0), 0.15, Color(1.0, 0.68, 0.28, 0.95))


# Tod: Die Beute fällt vom Helden ab. Nur was die Welt verbucht, steigt auf.
func _tod() -> void:
	var t: float = _t - STURZ
	if t < 0.0:
		return
	_lege_gaben(_t, false)
	for gabe: Gabe in _gaben:
		var nach: float = _t - gabe.beginn - 0.5
		if nach < 0.0:
			continue
		# Fertig, bevor die Ergebnistafel erscheint.
		var fort: float = smoothstep(0.5, 1.5, nach)
		if gabe.bleibt:
			# Gerettet: Es hebt ab und zieht als Licht zum Thron.
			gabe.teil.position = gabe.ziel + Vector3(0, 0.35 * smoothstep(0.1, 0.7, nach) + 4.5 * fort * fort, 0)
			gabe.teil.rotation.z = 1.35 * (1.0 - smoothstep(0.1, 0.7, nach))
			gabe.teil.scale = Vector3.ONE * gabe.gross * (1.0 - fort)
			_licht.strich(Fundlicht.Art.SCHEIN, gabe.ziel, gabe.teil.position + Vector3(0, 0.6, 0), 0.22, Color(HELL, sin(PI * fort)))
		else:
			# Verloren: Der Glanz erlischt, der Boden reißt auf und schluckt es.
			(gabe.teil.material_override as ShaderMaterial).set_shader_parameter(&"schein", gabe.schein * (1.0 - smoothstep(0.0, 0.6, nach)))
			gabe.teil.set_instance_shader_parameter(&"glanz", 0.0)
			gabe.teil.position.y = gabe.ziel.y - 0.75 * fort * fort
			gabe.teil.rotation.z += 0.5 * fort
			var offen: float = sin(PI * clampf(nach / 1.65, 0.0, 1.0))
			var grund := Vector3(gabe.ziel.x, 0.03, gabe.ziel.z)
			_licht.boden(Fundlicht.Art.RISSE, grund, 1.15, Color(0.0, 0.0, 0.0, 1.3 * offen), floorf(gabe.beginn * 90.0) + 0.85 * smoothstep(0.3, 1.0, nach))
			_licht.boden(Fundlicht.Art.STAUB, grund + Vector3(0, 0.01, 0), 0.75, Color(0.006, 0.003, 0.006, offen), gabe.beginn * 9.0)
			for i: int in 5:
				var w: float = TAU * i / 5.0 + gabe.beginn * 20.0 + fort * 1.5
				_licht.bild(Fundlicht.Art.STAUB, grund + Vector3(cos(w) * 0.6 * (1.0 - 0.75 * fort), 0.05 + 0.35 * sin(PI * fort), sin(w) * 0.45 * (1.0 - 0.75 * fort)), 0.32, Color(0.03, 0.012, 0.022, 0.8 * sin(PI * fort)), i + gabe.beginn * 7.0)
		gabe.teil.visible = fort < 1.0
	_loese_energie(t, 1.0)
	_loese_befreite(t, 1.0)
	if _t > 4.5:
		_leere_gaben()


## Energie: Ein Teil findet zum Thron, der Rest verlischt am Boden.
func _loese_energie(t: float, weite: float) -> void:
	var faeden: int = clampi(5 + roundi(_energie), 6, 14) if _energie > 0.0 else 0
	for i: int in faeden:
		var u: float = clampf((t - 0.05 * i) / 1.75, 0.0, 1.0)
		if u <= 0.0 or u >= 1.0:
			continue
		var w: float = i * 2.4
		var steigt: bool = float(i) / faeden < _energie_anteil
		var punkte := PackedVector3Array()
		for j: int in 9:
			var s: float = clampf(u * 1.25 - 0.25 * (1.0 - j / 8.0), 0.0, 1.0)
			var r: float = 1.5 * weite * sin(PI * 0.5 * minf(1.0, s * 1.6))
			var hoch: float = 0.4 + 1.1 * sin(PI * minf(1.0, s * 1.25)) if not steigt else 0.4 + 6.5 * s * s
			punkte.append(_mitte + Vector3(cos(w + s * 2.0) * r * (1.0 if not steigt else 1.0 - 0.6 * s), maxf(0.08, hoch * (1.0 - (0.0 if steigt else s))), sin(w + s * 2.0) * r * (1.0 if not steigt else 1.0 - 0.6 * s)))
		if not steigt and _ablauf != Ablauf.TOD:
			# Auf dem hellen Kreis zeichnet sich nur Dunkles ab: Rauch der verlorenen Kraft
			for j: int in 7:
				_licht.strich(Fundlicht.Art.STAUB, punkte[j].lerp(punkte[j + 2], -0.25), punkte[j].lerp(punkte[j + 2], 1.25), 0.15 + 0.02 * j, Color(0.035, 0.008, 0.07, 0.8 * sin(PI * u)), i * 1.0)
		_licht.band(punkte, 0.15, Color(Beutezug.ENERGIE if steigt else Color(0.34, 0.16, 0.45), (1.2 if steigt else 0.8) * sin(PI * u)), _t * 2.0 + i, 0.1)


## Befreite als Lichter: So viele, wie ankommen, ziehen zum Thron. Die übrigen
## holt die Hölle zurück.
func _loese_befreite(t: float, weite: float) -> void:
	var lichter: Array[Color] = []
	# Offizier und Legende kommen nach einem Tod an oder gehen verloren.
	var geister_heim: Array[bool] = []
	var gerettet: int = 0
	if _einsatz.befreite > 0:
		gerettet = roundi(6.0 * _einsatz.ausgang.befreite_angekommen / _einsatz.befreite)
		for i: int in 6:
			lichter.append(Befreiung.GOLD)
	for i in _einsatz.offiziere:
		geister_heim.append(i < _einsatz.ausgang.offiziere_angekommen.size())
	if not _einsatz.legende.is_empty():
		geister_heim.append(not _einsatz.ausgang.legende_angekommen.is_empty())
	var menschen: int = lichter.size()
	for i: int in geister_heim.size():
		lichter.append(Befreiung.EIS)
	for i: int in lichter.size():
		var u: float = clampf((t - 0.1 - 0.05 * i) / 1.95, 0.0, 1.0)
		if u <= 0.0 or u >= 1.0:
			continue
		# Abwechselnd gerettet und verloren. Jedes hat im Bild seine eigene Bahn.
		var heim: bool = floori(i * 0.5) + 3 * (i % 2) < gerettet if i < menschen else geister_heim[i - menschen]
		var x: float = lerpf(-1.0, 1.0, (i + 0.5) / lichter.size())
		var fuss: Vector3 = _mitte + Vector3(1.75 * x, 0.03, (-1.0 if heim or gerettet == 0 and i % 2 == 0 else 1.1) * sqrt(1.15 - x * x)) * weite
		# Abstand zu den Stücken am Boden, sonst schiene das Licht zu einem zu gehören.
		for gabe: Gabe in _gaben:
			var weg: Vector3 = (fuss - gabe.ziel) * Vector3(1, 0, 1)
			if weg.length() < 0.85:
				fuss += (weg.normalized() if weg.length() > 0.05 else Vector3.RIGHT) * (0.85 - weg.length())
		var ort: Vector3 = _mitte.lerp(fuss, smoothstep(0.0, 0.4, u)) + Vector3(0, 0.3 + 1.5 * sin(PI * minf(1.0, u * 1.08)), 0)
		if heim:
			var hoch: float = smoothstep(0.35, 1.0, u)
			ort = _mitte.lerp(fuss, smoothstep(0.0, 0.4, u)) + Vector3(0, 0.3 + 1.4 * sin(PI * 0.5 * minf(1.0, u * 2.5)) + 5.5 * hoch * hoch, 0)
			_licht.strich(Fundlicht.Art.SCHEIN, ort - Vector3(0, 0.35 + 2.2 * hoch, 0), ort + Vector3(0, 0.25, 0), 0.18, Color(lichter[i], 1.3 * minf(1.0, sin(PI * u) * 2.0)))
			_licht.bild(Fundlicht.Art.SCHEIN, ort + Vector3(0, 0.3, 0), 0.2, Color(1.0, 0.68, 0.28, 1.2 * sin(PI * u)))
			continue
		var fahl: Color = lichter[i].lerp(Color(0.35, 0.2, 0.2), smoothstep(0.5, 0.95, u))
		var gross: float = 1.0
		if _ablauf != Ablauf.TOD:
			gross = 1.5 if i < 6 and _einsatz.befreite > 0 else 2.2
			_licht.strich(Fundlicht.Art.STAUB, ort - Vector3(0, 0.75, 0), ort + Vector3(0, 0.75, 0), 0.42, Color(0.03, 0.008, 0.035, 0.95 * sin(PI * u)), i * 1.3)
		_licht.strich(Fundlicht.Art.SCHEIN, ort - Vector3(0, 0.3, 0) * gross, ort + Vector3(0, 0.25, 0) * gross, 0.18 * gross, Color(fahl, 1.1 * sin(PI * u)))
		if u > 0.4:
			_licht.band(PackedVector3Array([fuss, fuss.lerp(ort, 0.33) + Vector3(0.08, 0, 0), fuss.lerp(ort, 0.66) - Vector3(0.08, 0, 0), ort]), 0.07, Color(0.75, 0.1, 0.05, 0.9 * sin(PI * u)), _t * 3.0 + i, 0.9)


# Stufen, Altäre, Pfeiler und Rückwand aus Stein (s), alles andere in n.
# `gefallen` baut sie nach dem Sturm: Lehne geborsten, Krone, Banner, eine Schale
# und ein Pfeiler gestürzt, die Wand durchbrochen.
static func _baue_halle(gefallen: bool) -> Array[ArrayMesh]:
	var n := Fundnetz.new()
	var s := Fundnetz.new()
	var stein := Color(0.062, 0.055, 0.08)
	var hell := Color(0.115, 0.1, 0.135)
	var gold := Color(0.78, 0.5, 0.18)
	for i: int in 3:
		_quader(s.stoff(stein.lerp(hell, 0.3 * i), 0.0, 0.6), Vector3(0, 0.11 + 0.22 * i, -4.6), Vector3(6.4 - 1.1 * i, 0.22, 3.6 - 0.75 * i), 0.05)
		_quader(n.stoff(gold, 1.0, 0.35), Vector3(0, 0.205 + 0.22 * i, -4.6 + 1.8 - 0.375 * i), Vector3(6.3 - 1.1 * i, 0.03, 0.05), 0.01)
	# Läufer über die Stufen
	n.stoff(Color(0.17, 0.045, 0.2), 0.0, 0.95)
	for i: int in 3:
		_quader(n, Vector3(0, 0.12 + 0.22 * i, -4.6 + 1.62 - 0.375 * i), Vector3(1.7, 0.22, 0.42), 0.02)
	# Thron: Sitz, Lehne mit Kronenzacken, Armlehnen
	var b := Vector3(0, 0.66, -4.35)
	if gefallen:
		_stuerze(n, s, gold)
		n.lage = Transform3D(Basis.from_euler(Vector3(0.05, 0.16, -0.13)), Vector3(-0.1, -0.16, 0.05))
	var stand: Transform3D = n.lage
	_quader(n.stoff(Color(0.075, 0.07, 0.1), 0.25, 0.4), b + Vector3(0, 0.32, 0), Vector3(1.5, 0.64, 1.15), 0.06)
	_quader(n.stoff(Color(0.24, 0.06, 0.3), 0.0, 0.9), b + Vector3(0, 0.68, 0.04), Vector3(1.0, 0.12, 0.95), 0.05)
	n.lage = stand * Transform3D(Basis.IDENTITY, b + Vector3(0, 0.4, -0.55))
	var lehne: PackedVector2Array = PackedVector2Array(STUMPF) if gefallen else PackedVector2Array([Vector2(-0.72, 0), Vector2(0.72, 0), Vector2(0.86, 1.4), Vector2(1.12, 2.2), Vector2(0.62, 1.9), Vector2(0.5, 2.55), Vector2(0.22, 2.15), Vector2(0, 2.9), Vector2(-0.22, 2.15), Vector2(-0.5, 2.55), Vector2(-0.62, 1.9), Vector2(-1.12, 2.2), Vector2(-0.86, 1.4)])
	var herz := Vector2(0, 0.45 if gefallen else 1.6)
	n.stoff(gold, 1.0, 0.32).platte(lehne, 0.2, 0.07, herz)
	n.stoff(Color(0.075, 0.07, 0.1), 0.25, 0.4)
	var kern := PackedVector2Array()
	for p: Vector2 in lehne:
		kern.append(p.lerp(herz, 0.13))
	n.platte(kern, 0.3, 0.05, herz)
	if not gefallen:
		n.stoff(Color(0.24, 0.06, 0.3), 0.0, 0.9).platte(PackedVector2Array([Vector2(-0.45, 0.35), Vector2(0.45, 0.35), Vector2(0.52, 1.5), Vector2(0, 1.95), Vector2(-0.52, 1.5)]), 0.42, 0.06, Vector2(0, 1.0))
	n.lage = stand
	if not gefallen:
		n.stoff(Color(0.5, 0.2, 1.0), 0.2, 0.1, 0.55).edelstein(KRONSTEIN + Vector3(0, 0, -0.2), Vector2(0.2, 0.28), 0.16)
	for x: float in [-0.72] if gefallen else [-0.72, 0.72]:
		_quader(n.stoff(Color(0.075, 0.07, 0.1), 0.25, 0.4), b + Vector3(x, 0.72, 0.05), Vector3(0.24, 0.5, 1.1), 0.04)
		_quader(n.stoff(gold, 1.0, 0.32), b + Vector3(x, 1.0, 0.08), Vector3(0.3, 0.08, 1.2), 0.03)
		n.dorn(b + Vector3(x, 1.0, 0.62), b + Vector3(x * 1.1, 1.42, 0.72), 0.09, 6)
	# Feuerschalen auf Dreifüßen
	for ort: Vector3 in FACKELN:
		n.lage = Transform3D(Basis.IDENTITY, Vector3(ort.x, 0, ort.z))
		if gefallen and ort.x > 0.0:
			n.lage = Transform3D(Basis.from_euler(Vector3(0.35, -0.5, -1.42)), Vector3(ort.x - 0.1, 0.42, ort.z + 0.5))
		n.stoff(Color(0.1, 0.09, 0.12), 0.8, 0.45).drehkoerper(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.42, 0.0), Vector2(0.4, 0.1), Vector2(0.13, 0.2), Vector2(0.1, 0.8), Vector2(0.2, 0.92), Vector2(0.0, 0.92)]), 12)
		n.stoff(gold, 1.0, 0.35).drehkoerper(PackedVector2Array([Vector2(0.0, 0.9), Vector2(0.3, 0.92), Vector2(0.55, 1.12), Vector2(0.6, 1.32), Vector2(0.52, 1.32), Vector2(0.5, 1.28)]), 16)
		n.stoff(Color(0.012, 0.01, 0.014), 0.0, 1.0).drehkoerper(PackedVector2Array([Vector2(0.52, 1.3), Vector2(0.42, 1.16), Vector2(0.0, 1.12)]), 16)
	n.lage = Transform3D.IDENTITY
	# Altäre für Erz und Fundstücke
	for ort: Vector3 in [ERZALTAR, STUECKALTAR]:
		var lang: float = 1.5 if ort.x < 0.0 else 2.9
		_quader(s.stoff(stein, 0.0, 0.6), Vector3(ort.x, 0.09, ort.z), Vector3(1.55, 0.18, lang + 0.3), 0.05)
		_quader(s.stoff(hell, 0.0, 0.55), Vector3(ort.x, 0.35, ort.z), Vector3(1.15, 0.36, lang - 0.1), 0.06)
		_quader(s.stoff(Color(0.1, 0.088, 0.12), 0.0, 0.4), Vector3(ort.x, 0.56, ort.z), Vector3(1.4, 0.1, lang + 0.14), 0.03)
		_quader(n.stoff(gold, 1.0, 0.35), Vector3(ort.x, 0.52, ort.z), Vector3(1.44, 0.04, lang + 0.18), 0.01)
	# Pfeiler und Rückwand
	for x: float in [-1.0, 1.0]:
		for z: float in [-5.4, -1.2]:
			n.lage = Transform3D(Basis.IDENTITY, Vector3(x * (5.3 if z < -2.0 else 7.3), 0, z))
			s.lage = n.lage
			if gefallen and x * z in [-5.4, 1.2]:
				var hoch: float = 1.0 if x > 0.0 else 1.9
				s.stoff(stein, 0.0, 0.65).drehkoerper(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.75, 0.0), Vector2(0.72, 0.3), Vector2(0.5, 0.45), Vector2(0.47, hoch), Vector2(0.3, hoch + 0.34), Vector2(0.12, hoch + 0.06), Vector2(0.0, hoch + 0.2)]), 8)
				continue
			s.stoff(stein, 0.0, 0.65).drehkoerper(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.75, 0.0), Vector2(0.72, 0.3), Vector2(0.5, 0.45), Vector2(0.44, 3.2), Vector2(0.62, 3.45), Vector2(0.66, 3.7), Vector2(0.0, 3.7)]), 8)
			n.stoff(gold, 1.0, 0.35).drehkoerper(PackedVector2Array([Vector2(0.49, 0.46), Vector2(0.55, 0.52), Vector2(0.49, 0.58)]), 8)
	n.lage = Transform3D.IDENTITY
	s.lage = Transform3D.IDENTITY
	s.stoff(stein.darkened(0.25), 0.0, 0.8)
	if gefallen:
		# Der Bruch, durch den der Feind kam
		for stueck: Vector3 in [Vector3(-3.4, 3.0, 5.2), Vector3(-0.5, 1.9, 0.62), Vector3(0.1, 1.0, 0.62), Vector3(0.75, 0.55, 0.7), Vector3(1.45, 0.8, 0.7), Vector3(2.1, 1.6, 0.62), Vector3(2.7, 2.4, 0.62), Vector3(4.5, 3.0, 3.0)]:
			_quader(s, Vector3(stueck.x, stueck.y * 0.5, -6.5), Vector3(stueck.z, stueck.y, 0.6), 0.05)
	else:
		_quader(s, Vector3(0, 1.5, -6.5), Vector3(12.0, 3.0, 0.6), 0.05)
	for x: float in [-3.1, 3.1]:
		# Banner mit Krone
		n.lage = Transform3D(Basis.IDENTITY, Vector3(x, 0, -6.1))
		if gefallen:
			# Eines liegt am Boden, das andere hängt an einem Nagel.
			n.lage = Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0.7, 0)), Vector3(-5.6, 0.07, -0.9)) if x < 0.0 else Transform3D(Basis.from_euler(Vector3(0, 0, 0.62)), Vector3(5.2, -0.35, -6.05))
		n.stoff(Color(0.19, 0.05, 0.24), 0.0, 0.95).platte(PackedVector2Array([Vector2(-0.7, 2.85), Vector2(-0.7, 0.75), Vector2(0, 0.35), Vector2(0.7, 0.75), Vector2(0.7, 2.85)]), 0.08, 0.03, Vector2(0, 1.7))
		n.stoff(gold, 1.0, 0.35).platte(PackedVector2Array([Vector2(-0.34, 1.35), Vector2(0.34, 1.35), Vector2(0.46, 2.05), Vector2(0.18, 1.75), Vector2(0, 2.2), Vector2(-0.18, 1.75), Vector2(-0.46, 2.05)]), 0.16, 0.03, Vector2(0, 1.55))
	n.lage = Transform3D.IDENTITY
	return [s.fertig(), n.fertig()]


## Was beim Fall des Throns herabgestürzt ist: Krone, Kronstein, Armlehne,
## Pfeilertrommeln und Schutt.
static func _stuerze(n: Fundnetz, s: Fundnetz, gold: Color) -> void:
	# Die Krone der Lehne liegt quer über den Stufen.
	n.lage = Transform3D(Basis.from_euler(Vector3(-1.02, -0.34, 0.5)), Vector3(1.25, 0.1, -1.75))
	n.stoff(gold, 1.0, 0.32).platte(PackedVector2Array(KRONE), 0.2, 0.06, Vector2(0, 1.75))
	var kern := PackedVector2Array()
	for p: Vector2 in KRONE:
		kern.append(p.lerp(Vector2(0, 1.75), 0.2))
	n.stoff(Color(0.075, 0.07, 0.1), 0.25, 0.4).platte(kern, 0.28, 0.05, Vector2(0, 1.75))
	n.lage = Transform3D.IDENTITY
	# Der Kronstein ist zersprungen und dunkel.
	n.stoff(Color(0.2, 0.1, 0.34), 0.0, 0.35, 0.09)
	n.dorn(Vector3(-0.75, 0.05, -2.0), Vector3(-0.45, 0.24, -1.8), 0.12, 5, 0.3)
	n.dorn(Vector3(-1.15, 0.05, -1.7), Vector3(-1.32, 0.18, -1.52), 0.09, 4, 0.2)
	n.lage = Transform3D(Basis.from_euler(Vector3(0.2, 1.1, 1.5)), Vector3(-1.7, 0.2, -2.35))
	_quader(n.stoff(Color(0.075, 0.07, 0.1), 0.25, 0.4), Vector3.ZERO, Vector3(0.24, 0.5, 1.1), 0.04)
	_quader(n.stoff(gold, 1.0, 0.32), Vector3(0, 0.28, 0.02), Vector3(0.3, 0.08, 1.2), 0.03)
	n.lage = Transform3D.IDENTITY
	var stein := Color(0.085, 0.076, 0.105)
	for trommel: Array in [[Vector3(4.75, 0.46, -3.7), Vector3(0.0, 0.5, 1.57), 1.7], [Vector3(5.35, 0.45, -2.2), Vector3(0.1, -0.7, 1.57), 1.0], [Vector3(-6.0, 0.45, 0.75), Vector3(0.0, -0.4, 1.5), 1.3]]:
		s.lage = Transform3D(Basis.from_euler(trommel[1] as Vector3), trommel[0] as Vector3)
		var halb: float = (trommel[2] as float) * 0.5
		s.stoff(stein, 0.0, 0.65).drehkoerper(PackedVector2Array([Vector2(0.0, -halb + 0.12), Vector2(0.3, -halb - 0.08), Vector2(0.48, -halb), Vector2(0.45, halb), Vector2(0.22, halb + 0.16), Vector2(0.0, halb)]), 8)
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 811
	for i: int in 46:
		var ort := Vector3(zufall.randf_range(-6.4, 6.4), 0, zufall.randf_range(-6.0, 2.2))
		# Der Held steht frei, und auf den Stufen läge es in der Luft.
		if Vector2(ort.x, ort.z).length() < 1.7 or absf(ort.x) < 3.3 and ort.z < -2.7:
			continue
		var gross: float = lerpf(0.1, 0.46, pow(zufall.randf(), 2.2))
		s.lage = Transform3D(Basis.from_euler(Vector3(zufall.randf_range(-0.5, 0.5), zufall.randf() * TAU, zufall.randf_range(-0.5, 0.5))), ort + Vector3(0, gross * 0.28, 0))
		_quader(s.stoff(stein * zufall.randf_range(0.8, 1.35), 0.0, 0.7), Vector3.ZERO, Vector3(gross * 1.3, gross * 0.8, gross), gross * 0.14)
	s.lage = Transform3D.IDENTITY


static func _quader(n: Fundnetz, mitte: Vector3, masse: Vector3, fase: float) -> void:
	var h: Vector3 = masse * 0.5
	var ringe: Array[PackedVector3Array] = []
	for stufe: Vector2 in [Vector2(-h.y, 0), Vector2(h.y - fase, 0), Vector2(h.y, fase)]:
		var x: float = h.x - stufe.y
		var z: float = h.z - stufe.y
		ringe.append(PackedVector3Array([mitte + Vector3(x, stufe.x, z), mitte + Vector3(x, stufe.x, -z), mitte + Vector3(-x, stufe.x, -z), mitte + Vector3(-x, stufe.x, z)]))
	n.huelle(ringe)
	n.viereck(ringe[2][0], ringe[2][3], ringe[2][2], ringe[2][1])
