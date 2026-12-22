class_name Hoellenkulisse
extends Node3D
## Das Aussehen eines Höllenraums. Sie stellt den Raumplan mit einem Netz je
## Form auf und ergänzt Boden, Tore, Feuerschalen, Abgrund und Dunst.
## Kollision, Ausgänge und Schilder baut weiterhin der Einsatz: Hier liegt
## nichts, was den Kampf ändert.

## Mauern, Brücken und Türme reichen nicht weiter.
const WEITE: float = 34.0
const ABGRUND: float = -13.0
## Färbung des Gesteins je Bauart.
const STEINTON: Array[Color] = [Color(0.92, 0.98, 1.08), Color(1.16, 1.0, 0.90), Color(1.12, 1.06, 0.86), Color(1.02, 0.90, 0.92), Color(1.20, 1.16, 1.08), Color(0.80, 0.92, 1.10)]

## So liegt die Asche im zweiten Ruinenraum: warm und stumpf, nicht wie Schnee.
const ASCHE_HELL := Color(1.10, 1.03, 0.98)

var tore: Dictionary[int, Hoellentor] = {}
## Wahr, sobald ein Bild des Raums gelaufen ist. Bis dahin stellen sich Tore ohne Bewegung ein.
var laeuft: bool = false

var _p: KampfProbe
## Eigene Zufallsfolge, damit ein Raum bei der Rückkehr gleich aussieht.
var _rng := RandomNumberGenerator.new()
var _saeule: ShaderMaterial
var _saeuleneisen: ShaderMaterial
## Stoffe, die vor dem Helden durchscheinen.
var _durchsichtig: Array[ShaderMaterial] = []


func _init(plan: Raumplan, werte: KampfWerte, licht: Tiefenlicht, p: KampfProbe) -> void:
	name = "Hoellenkulisse"
	_p = p
	_rng.seed = plan.saat
	var pfade: Dictionary[String, String] = werte.hoelle_stoffe
	var stein: ShaderMaterial = Steinwerk.stoff(&"mauer", pfade)
	var eisen: ShaderMaterial = Steinwerk.stoff(&"eisen", pfade)
	_saeule = Steinwerk.stoff(&"saeule", pfade)
	_saeuleneisen = Steinwerk.stoff(&"eisensaeule", pfade)
	var knochen: ShaderMaterial = Steinwerk.stoff(&"knochen", pfade)
	var knochensaeule: ShaderMaterial = Steinwerk.stoff(&"knochensaeule", pfade)
	for stoff: ShaderMaterial in [knochen, knochensaeule]:
		stoff.set_shader_parameter(&"ton", licht.stein.lerp(Color(0.80, 0.74, 0.62), 0.78))
		stoff.set_shader_parameter(&"asche", licht.asche)
	# Was jenseits der Brücken steht, liegt schon im Dunst.
	var fern: ShaderMaterial = Steinwerk.stoff(&"fern", pfade)
	fern.set_shader_parameter(&"luft", 0.68)
	for stoff: ShaderMaterial in [stein, _saeule, fern]:
		stoff.set_shader_parameter(&"ton", licht.stein * STEINTON[plan.bauart])
		stoff.set_shader_parameter(&"asche", licht.asche)
		stoff.set_shader_parameter(&"glut", licht.glut)
	# Im zweiten Ruinenraum liegt helle Asche, aus der schwarzer Obsidian ragt.
	var verascht: bool = plan.bauart == Raumplan.Bauart.RUINE and plan.variante == 1
	if verascht:
		for stoff: ShaderMaterial in [stein, _saeule]:
			stoff.set_shader_parameter(&"asche", licht.asche * ASCHE_HELL)
	var obsidian: ShaderMaterial = Steinwerk.stoff(&"obsidian", pfade)
	var obsidiansaeule: ShaderMaterial = Steinwerk.stoff(&"obsidiansaeule", pfade)
	for stoff: ShaderMaterial in [obsidian, obsidiansaeule]:
		stoff.set_shader_parameter(&"ton", licht.stein * Color(0.20, 0.21, 0.27))
		stoff.set_shader_parameter(&"asche", licht.stein * 0.3)
	var schaleneisen: ShaderMaterial = Steinwerk.stoff(&"eisenschale", pfade)
	schaleneisen.set_shader_parameter(&"ton", Color(0.009, 0.009, 0.011))
	schaleneisen.set_shader_parameter(&"rost", 0.0)
	schaleneisen.set_shader_parameter(&"abrieb", 0.03)
	schaleneisen.set_shader_parameter(&"glanz", 0.25)
	var glutsaeule := ShaderMaterial.new()
	glutsaeule.shader = preload("res://spiel/raeume/glutbett.gdshader")
	glutsaeule.set_shader_parameter(&"glut", licht.flamme)
	var schildeisen: ShaderMaterial = Steinwerk.stoff(&"eisenschild", pfade)
	_durchsichtig = [schildeisen, _saeule, _saeuleneisen, knochensaeule, glutsaeule, obsidiansaeule]
	for stoff: ShaderMaterial in _durchsichtig:
		stoff.set_shader_parameter(&"durchsicht", 1.0)
	for stoff: ShaderMaterial in [stein, _saeule, eisen, _saeuleneisen, knochen, knochensaeule, schaleneisen, fern, obsidian, obsidiansaeule]:
		stoff.set_shader_parameter(&"tiefendunst", licht.dunst * 0.66)
	var glut := ShaderMaterial.new()
	glut.shader = preload("res://spiel/raeume/glutbett.gdshader")
	glut.set_shader_parameter(&"glut", licht.flamme)
	glut.set_shader_parameter(&"tiefendunst", licht.dunst * 0.66)
	var rune := ShaderMaterial.new()
	rune.shader = preload("res://spiel/raeume/rune.gdshader")
	rune.render_priority = -3
	rune.set_shader_parameter(&"licht", licht.rune)
	var stoffe: Dictionary[String, ShaderMaterial] = {"mauer": stein, "aussen": stein, "fern": fern, "eisen": eisen, "saeule": _saeule, "eisensaeule": _saeuleneisen, "obsidian": obsidian, "obsidiansaeule": obsidiansaeule, "knochen": knochen, "knochensaeule": knochensaeule, "glut": glut, "glutsaeule": glutsaeule, "rune": rune}
	for name_des_teils: StringName in plan.stapel:
		var teile: PackedStringArray = String(name_des_teils).split("/")
		var netz := MultiMesh.new()
		netz.transform_format = MultiMesh.TRANSFORM_3D
		netz.use_custom_data = true
		netz.mesh = Steinwerk.form(StringName(teile[1]))
		netz.custom_aabb = AABB(Vector3(-WEITE, -16.0, -WEITE), Vector3(2.0 * WEITE, 26.0, 2.0 * WEITE))
		netz.instance_count = plan.stapel[name_des_teils].zahlen.size() / 16
		netz.buffer = plan.stapel[name_des_teils].zahlen
		var ansicht := MultiMeshInstance3D.new()
		ansicht.multimesh = netz
		ansicht.material_override = stoffe[teile[0]]
		if teile[0] in ["fern", "glut", "glutsaeule", "rune"]:
			ansicht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if teile[0] == "aussen":
			ansicht.layers = Feuerschale.EBENE_AUSSEN
		add_child(ansicht)
	_lege_boden(plan, werte, licht, verascht)
	for seite: int in plan.ausgaenge:
		var tor := Hoellentor.new(seite, stein, eisen, licht, werte.hoelle_ausgang_breite, schildeisen)
		tor.position = plan._an(seite, 0.0, 0.0, 0.0)
		tore[seite] = tor
		add_child(tor)
	var saat: int = _rng.randi()
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var schale := Feuerschale.new(absi(hash([saat, x, z])), schaleneisen, licht)
			schale.position = Vector3(x * (plan.b - 0.8), 0.0, z * (plan.t - 0.8))
			add_child(schale)
	_oeffne_abgrund(plan, licht, saat)


func _process(_delta: float) -> void:
	laeuft = true
	for stoff: ShaderMaterial in _durchsichtig:
		stoff.set_shader_parameter(&"held", _p.held.global_position)


func setze_tore(offen: bool) -> void:
	for tor: Hoellentor in tore.values():
		tor.setze(offen, laeuft)


## Das Tor, durch das der Held kam, fällt hinter ihm zu.
func schliesse_hinter(seite: int) -> void:
	if tore.has(seite):
		tore[seite].setze(true, false)
		tore[seite].setze(false, true, 0.16)


func _lege_boden(plan: Raumplan, werte: KampfWerte, licht: Tiefenlicht, verascht: bool) -> void:
	var boden := MeshInstance3D.new()
	boden.name = "Boden"
	var netz := PlaneMesh.new()
	netz.size = Vector2(plan.b, plan.t) * 2.0 + Vector2.ONE * 0.5
	boden.mesh = netz
	boden.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://spiel/raeume/hoellenboden.gdshader")
	for teil: String in ["farbe", "relief", "arm"]:
		stoff.set_shader_parameter(teil, Steinwerk.textur(werte.hoelle_stoffe, "fels_" + teil))
	stoff.set_shader_parameter(&"asche_farbe", Steinwerk.textur(werte.hoelle_stoffe, "asche_farbe"))
	stoff.set_shader_parameter(&"ton", licht.boden * STEINTON[plan.bauart])
	stoff.set_shader_parameter(&"asche", licht.asche * (ASCHE_HELL if verascht else Color.WHITE))
	stoff.set_shader_parameter(&"verascht", 1.0 if verascht else 0.0)
	stoff.set_shader_parameter(&"halb", Vector2(plan.b, plan.t))
	var orte := PackedVector2Array(plan.saeulen)
	orte.resize(8)
	stoff.set_shader_parameter(&"saeulen", orte)
	stoff.set_shader_parameter(&"saeulen_zahl", plan.saeulen.size())
	stoff.set_shader_parameter(&"saeule_halb", werte.saeulen_groesse * 0.5)
	stoff.set_shader_parameter(&"ausgang", _offene_seiten(plan))
	stoff.set_shader_parameter(&"saat", _rng.randf() * 50.0)
	stoff.set_shader_parameter(&"zeichen", plan.bauart)
	# Je Bauart ein anderer Verband: Größe, Drehung und Verfall der Platten.
	var zweite: bool = plan.variante == 1
	stoff.set_shader_parameter(&"verband", [1, 0, 2, 3, 0, 0][plan.bauart])
	stoff.set_shader_parameter(&"kachel", ([1.55, 5.2, 1.95, 2.1, 5.0, 5.8] if zweite else [1.25, 4.2, 1.3, 1.6, 5.8, 5.0])[plan.bauart])
	stoff.set_shader_parameter(&"drehung", ([PI * 0.5, 0.0, 0.0, PI * 0.25, -0.55, 0.0] if zweite else [0.0, PI * 0.25, 0.0, 0.0, 0.32, PI * 0.25])[plan.bauart])
	stoff.set_shader_parameter(&"bruch", [0.20, 0.16, 0.24, 0.12, 0.62, 0.30][plan.bauart])
	boden.material_override = stoff
	add_child(boden)


## Glut und Dunst unter der Festung, dazu treibende Asche rings um die Mauern.
static func _offene_seiten(plan: Raumplan) -> Vector4:
	var offen := Vector4.ZERO
	for seite: int in plan.ausgaenge:
		offen[seite] = 1.0
	return offen


func _oeffne_abgrund(plan: Raumplan, licht: Tiefenlicht, saat: int) -> void:
	var grund: ShaderMaterial = _flaeche(ABGRUND, preload("res://spiel/raeume/schlund.gdshader"))
	grund.set_shader_parameter(&"dunst", licht.dunst * 0.62)
	grund.set_shader_parameter(&"glut", licht.glut)
	grund.set_shader_parameter(&"glutmenge", licht.glutmenge)
	grund.set_shader_parameter(&"saat", (saat % 1000) * 0.01)
	var hoehen: Array[float] = [-6.5, -3.4, -1.3]
	for i: int in hoehen.size():
		var bank: ShaderMaterial = _flaeche(hoehen[i], preload("res://spiel/raeume/nebelbank.gdshader"))
		bank.render_priority = i - 6
		bank.set_shader_parameter(&"dunst", licht.dunst * (0.8 + 0.15 * i))
		bank.set_shader_parameter(&"dichte", [0.66, 0.60, 0.52][i])
		bank.set_shader_parameter(&"zug", [Vector2(0.015, 0.006), Vector2(-0.012, 0.018), Vector2(0.028, -0.010)][i])
		bank.set_shader_parameter(&"saat", (saat % 1000) * 0.01 + i * 2.3)
		bank.set_shader_parameter(&"halb", Vector2(plan.b, plan.t))
	var blende: ShaderMaterial = _flaeche(1.0, preload("res://spiel/raeume/randblende.gdshader"))
	blende.render_priority = -2
	blende.set_shader_parameter(&"halb", Vector2(plan.b, plan.t))
	blende.set_shader_parameter(&"ausgang", _offene_seiten(plan))
	var asche := MultiMesh.new()
	asche.transform_format = MultiMesh.TRANSFORM_3D
	asche.use_custom_data = true
	asche.mesh = QuadMesh.new()
	asche.instance_count = 90
	for i: int in asche.instance_count:
		var w: float = _rng.randf() * TAU
		var aus := Vector2(cos(w), sin(w))
		var ab: float = _rng.randf_range(2.0, 11.0)
		var ort: Vector2 = aus / maxf(absf(aus.x) / (plan.b + ab), absf(aus.y) / (plan.t + ab))
		asche.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(ort.x, _rng.randf_range(1.0, 4.5), ort.y)))
		asche.set_instance_custom_data(i, Color(_rng.randf(), _rng.randf(), _rng.randf(), _rng.randf()))
	var flug := ShaderMaterial.new()
	flug.shader = preload("res://spiel/raeume/ascheflug.gdshader")
	flug.render_priority = -3
	flug.set_shader_parameter(&"art", 1)
	flug.set_shader_parameter(&"hoehe", 7.0)
	flug.set_shader_parameter(&"hell", licht.flamme)
	flug.set_shader_parameter(&"dunkel", licht.asche * 0.8)
	var ansicht := MultiMeshInstance3D.new()
	ansicht.multimesh = asche
	ansicht.material_override = flug
	ansicht.custom_aabb = AABB(Vector3(-WEITE, -10.0, -WEITE), Vector3(2.0 * WEITE, 20.0, 2.0 * WEITE))
	ansicht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ansicht)


func _flaeche(hoehe: float, shader: Shader) -> ShaderMaterial:
	var ansicht := MeshInstance3D.new()
	var netz := PlaneMesh.new()
	netz.size = Vector2(90.0, 90.0)
	ansicht.mesh = netz
	ansicht.position.y = hoehe
	ansicht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stoff := ShaderMaterial.new()
	stoff.shader = shader
	ansicht.material_override = stoff
	add_child(ansicht)
	return stoff
