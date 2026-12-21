class_name Held
extends CharacterBody3D
## Der Held der Kampf-Probe: Bewegung, Schlagfolge, schwerer Schlag,
## dämonischer Stoß, Ausweichen und die Fähigkeiten aus Talenten.
##
## Fähigkeiten gehen alle denselben Weg: Ein Kampfwert schaltet sie frei
## (_sammle_faehigkeiten()), ihre Taste steht in KampfProbe.TASTEN_FAEHIGKEITEN.
## Jede kostet Glut, hat eine Abklingzeit und wirkt nach ihrem Ausholen.
##
## Aussehen: die Figur aus KampfWerte.held_figur mit Clips aus den
## Animationsbibliotheken, sonst Grundformen. Der Zustandsautomat unten bleibt
## der einzige Besitzer des Kampfzustands. Welcher Clip spielt, folgt aus ihm
## (rolle()), die Clips ändern nichts am Kampf.

signal leben_geaendert(leben: float, maximum: float)
signal glut_geaendert(glut: float, maximum: float)
## Der Spieler wollte einen Zauber oder eine Fähigkeit auslösen, aber die Glut
## reicht nicht für die Kosten.
signal glut_fehlt(kosten: float)
signal gestorben

enum Zustand { FREI, SCHLAG, LADEN, SCHWER, STOSS, FAEHIGKEIT, AUSWEICHEN, TOT, BLOCKEN, KONTER }

const EBENE_WELT: int = 1
const EBENE_HELD: int = 2
const EBENE_GEGNER: int = 4

## Ruhelage der Waffe rechts neben dem Helden, in Grad. Nur für die Grundformen.
const WAFFE_RUHE: float = 50.0
const FARBE_KAPSEL := Color(0.32, 0.36, 0.45)
## Mitte des Griffs und Neigung entlang der Finger im Raum von RightHand.
const GRIFF_IN_DER_HAND := Vector3(0.025, 0.1, 0.033)
const SCHWERT_NEIGUNG_GRAD := Vector3(-53.0, 7.0, 24.0)
## Der Ursprung der einfachen Klinge liegt in ihrer Mitte.
const KLINGE_IN_DER_HAND := Vector3(0.78, 0.08, 0.03)
## Farbe der Glutbastion: Hülle um den Helden und Ring am Boden beim Auslösen.
const FARBE_GLUTBASTION := Color(0.8, 0.85, 0.95)
## Radius des Rings am Boden, wenn die Glutbastion beginnt, in Metern.
const GLUTBASTION_RING: float = 1.8
## So lange vor ihrem Ende blinkt die Hülle der Glutbastion, in Sekunden.
const GLUTBASTION_BLINKEN: float = 1.0
## Der Held wechselt jede Rolle mit held_ueberblenden.
const OHNE_UEBERBLENDEN_JE_ROLLE: Dictionary[String, float] = {}
## Beim Helden beginnt jede Rolle ihren Clip von vorn.
const OHNE_WEITERSPIELEN: Array[String] = []

var werte: KampfWerte
var probe: KampfProbe
var leben: float
## Vorrat für Zauber, 0 bis KampfWerte.glut_max. Ändern nur über aendere_glut().
var glut: float
var zustand: Zustand = Zustand.FREI
## Blickrichtung auf dem Boden, normiert. Folgt der Maus.
var blick: Vector3 = Vector3.FORWARD
## Die freigeschalteten Fähigkeiten aus Talenten, in der Reihenfolge der Anzeige.
var faehigkeiten: Array[Faehigkeit] = []
## Hülle der Figur aus KampfWerte.held_figur. null bedeutet Grundformen.
var figur: Node3D
## Spielt die Clips der Figur. null ohne Figur.
var animation: AnimationPlayer
## Die Figur mit Clips und Färbung. null ohne Figur.
var _exemplar: Figur.Exemplar
var _nachhut: HeldAnimation
var _lanzenansatz: Marker3D

var _zeit: float = 0.0
var _schlag_nr: int = 0
var _getroffen: bool = false
var _naechster_vorgemerkt: bool = false
var _kette_offen: float = 0.0
var _ladung: float = 0.0
## Die Fähigkeit, die im Zustand FAEHIGKEIT läuft.
var _faehigkeit: Faehigkeit
var _stoss_wartet: float = 0.0
var _ausweichen_wartet: float = 0.0
var _parade_wartet: float = 0.0
var _parade_offen: bool = false
var _konter_rest: float = 0.0
var _unverwundbar: float = 0.0
var _ausweich_richtung: Vector3 = Vector3.FORWARD
var _rueckstoss: Vector3 = Vector3.ZERO
var _blitz: float = 0.0
var _material: StandardMaterial3D
var _waffe: Node3D
var _ladering: MeshInstance3D
var _ladering_material: StandardMaterial3D
## Restzeit der Glutbastion. Abfragen über hat_glutbastion().
var _glutbastion_rest: float = 0.0
## Hülle um den Helden, sichtbar, solange die Glutbastion wirkt.
var _glutbastion_huelle: MeshInstance3D
## Restzeit der Trefferreaktion. Sie beginnt nur bei einem Treffer im Zustand
## FREI, und jede Aktion beendet sie.
var _treffer_rest: float = 0.0
## Richtung, in die der Spieler den Helden bewegt, normiert. Null ohne Eingabe.
var _laufrichtung: Vector3 = Vector3.ZERO
## Drehung der Figur um die Hochachse, in der Welt.
var _figur_winkel: float = 0.0
## Nur die Montur der Nachhut hat ein frei schwingendes Tuch und einen Glutkern.
var _tuch: MeshInstance3D
var _tuch_hub: float = 0.0
var _tuch_phase: float = 0.0
var _glutkern: StandardMaterial3D
var _grundglut: float
var _glutimpuls: float = 0.0
var _schild: MeshInstance3D
var _schwert: MeshInstance3D
var _schildkern: StandardMaterial3D
var _schildlicht: float


func _init(kampf_werte: KampfWerte, kampf_probe: KampfProbe) -> void:
	werte = kampf_werte
	probe = kampf_probe
	leben = werte.held_leben
	glut = werte.glut_max
	name = "Held"
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = EBENE_HELD
	collision_mask = EBENE_WELT | EBENE_GEGNER
	_sammle_faehigkeiten()
	_baue_figur()


## Jede Fähigkeit, die ein Kampfwert freischaltet, mit ihren Werten.
func _sammle_faehigkeiten() -> void:
	if werte.rundumschlag_frei:
		var rundumschlag := Faehigkeit.new("rundumschlag", "Rundumschlag", werte.rundumschlag_glut,
				werte.rundumschlag_abklingzeit, werte.rundumschlag_ausholen, werte.rundumschlag_nachlauf, _rundumschlag_treffen)
		rundumschlag.schwung = _rundumschlag_schwingen
		faehigkeiten.append(rundumschlag)
	if werte.glutbastion_frei:
		faehigkeiten.append(Faehigkeit.new("glutbastion", "Glutbastion", werte.glutbastion_glut,
				werte.glutbastion_abklingzeit, werte.glutbastion_ausholen, werte.glutbastion_nachlauf, _glutbastion_beginnen))
	if werte.feuerlanze_frei:
		# Null Tempo ließe das Geschoss stehen. Null oder negative Reichweite
		# ließe es sofort enden, bei negativer Reichweite nach einem Schritt rückwärts.
		if werte.feuerlanze_tempo <= 0.0 or werte.feuerlanze_reichweite <= 0.0:
			push_error("Die Feuerlanze fehlt dem Helden: KampfWerte.feuerlanze_tempo (%s) und feuerlanze_reichweite (%s) müssen über 0 liegen." % [
					werte.feuerlanze_tempo, werte.feuerlanze_reichweite])
		else:
			faehigkeiten.append(Faehigkeit.new("feuerlanze", "Feuerlanze", werte.feuerlanze_glut,
					werte.feuerlanze_abklingzeit, werte.feuerlanze_ausholen, werte.feuerlanze_nachlauf, _feuerlanze_abschiessen))


func _baue_figur() -> void:
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = werte.held_radius
	kapsel.height = 1.8
	form.shape = kapsel
	form.position.y = 0.9
	add_child(form)

	figur = _lade_figur()
	if figur == null:
		_baue_grundformen()

	_ladering = MeshInstance3D.new()
	var ring_netz := TorusMesh.new()
	ring_netz.inner_radius = 0.9
	ring_netz.outer_radius = 1.0
	_ladering.mesh = ring_netz
	_ladering_material = KampfProbe.leuchtmaterial(Color(1.0, 0.5, 0.1), 2.0)
	_ladering.material_override = _ladering_material
	_ladering.position.y = 0.05
	_ladering.visible = false
	add_child(_ladering)

	_glutbastion_huelle = MeshInstance3D.new()
	var huelle_netz := CapsuleMesh.new()
	huelle_netz.radius = werte.held_radius + 0.3
	huelle_netz.height = 2.2
	_glutbastion_huelle.mesh = huelle_netz
	_glutbastion_huelle.material_override = KampfProbe.flaechenmaterial(Color(FARBE_GLUTBASTION, 0.18))
	_glutbastion_huelle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glutbastion_huelle.position.y = 1.0
	_glutbastion_huelle.visible = false
	add_child(_glutbastion_huelle)

	var licht := OmniLight3D.new()
	licht.position = Vector3(0.0, 2.5, 0.0)
	licht.omni_range = 7.0
	licht.light_energy = 1.2
	licht.light_color = Color(1.0, 0.85, 0.7)
	add_child(licht)


## Kapsel, glimmender Kern und eine Klinge, die der Code schwingt.
func _baue_grundformen() -> void:
	_material = StandardMaterial3D.new()
	_material.albedo_color = FARBE_KAPSEL
	_material.roughness = 0.5
	var koerper := MeshInstance3D.new()
	var koerper_netz := CapsuleMesh.new()
	koerper_netz.radius = werte.held_radius
	koerper_netz.height = 1.8
	koerper.mesh = koerper_netz
	koerper.material_override = _material
	koerper.position.y = 0.9
	add_child(koerper)

	# Glimmender Kern als Zeichen der Bindung an den Thron.
	var kern := MeshInstance3D.new()
	var kern_netz := SphereMesh.new()
	kern_netz.radius = 0.12
	kern_netz.height = 0.24
	kern.mesh = kern_netz
	kern.material_override = KampfProbe.leuchtmaterial(Color(1.0, 0.25, 0.1), 3.0)
	kern.position = Vector3(0.0, 1.15, -werte.held_radius + 0.04)
	add_child(kern)

	# Die Waffe dreht sich um einen Punkt in Hüfthöhe.
	_waffe = Node3D.new()
	_waffe.position.y = 1.0
	add_child(_waffe)
	var klinge := _neue_klinge()
	klinge.position.z = -0.95
	_waffe.add_child(klinge)
	_waffe.rotation_degrees.y = WAFFE_RUHE


func _neue_klinge() -> MeshInstance3D:
	var klinge := MeshInstance3D.new()
	var klinge_netz := BoxMesh.new()
	klinge_netz.size = Vector3(0.1, 0.06, 1.5)
	klinge.mesh = klinge_netz
	klinge.material_override = KampfProbe.leuchtmaterial(Color(1.0, 0.75, 0.45), 1.2)
	return klinge


func _schwert_fuer_hand() -> MeshInstance3D:
	var pfad: String = werte.held_schwert
	if not pfad.is_empty():
		var netz := load(pfad) as Mesh if ResourceLoader.exists(pfad) else null
		if netz != null:
			var schwert := MeshInstance3D.new()
			schwert.mesh = netz
			schwert.position = GRIFF_IN_DER_HAND
			schwert.rotation_degrees = SCHWERT_NEIGUNG_GRAD
			return schwert
		push_error("Schwert des Helden nicht ladbar: %s. Die einfache Klinge bleibt." % pfad)
	var klinge := _neue_klinge()
	klinge.rotation_degrees.y = 90.0
	klinge.position = KLINGE_IN_DER_HAND
	return klinge


## Lädt die Figur aus KampfWerte.held_figur mit Klinge rechts und bei der Nachhut Schild links.
## Liefert null für die Grundformen: bei leerem Pfad still, bei einem Fehler
## mit Meldung. Ein fehlender Clip lässt nur seine Rolle ohne Clip.
func _lade_figur() -> Node3D:
	var vorlage: Figur = Figur.laden(werte.held_figur, werte.held_figur_groesse, rollen(), werte.held_clips,
			werte.held_clip_tempo, werte.held_bibliotheken, werte.held_ueberblenden, OHNE_UEBERBLENDEN_JE_ROLLE,
			OHNE_WEITERSPIELEN, false, "des Helden", "Der Held bleibt aus Grundformen.", "held")
	if vorlage == null:
		return null
	if werte.held_figur == KampfWerte.HELD_NACHHUT:
		_nachhut = HeldAnimation.new()
		_exemplar = vorlage.erzeuge(_nachhut)
	else:
		_exemplar = vorlage.erzeuge()
	animation = _exemplar.animation
	_material = _exemplar.faerbung
	var geladen: Node3D = _exemplar.knoten
	# Die Figur blickt nach +Z, der Held nach -Z. Danach dreht _drehe_figur() sie.
	geladen.rotation_degrees.y = 180.0
	_figur_winkel = atan2(blick.x, blick.z)
	add_child(geladen)
	if werte.held_figur == KampfWerte.HELD_NACHHUT:
		_montur_einrichten(geladen)

	var klinge := _schwert_fuer_hand()
	klinge.name = "Schwert"
	_an_die_hand(klinge, "RightHand", vorlage.groesse)
	if not klinge.mesh is BoxMesh:
		_schwert = klinge
	if _nachhut != null:
		_nachhut.einrichten(klinge)
		if not werte.held_schild.is_empty():
			_schild_anlegen(vorlage.groesse)
	return geladen


## Beide Griffe folgen dem jeweiligen Handknochen. Die Netze behalten ihre Maße in Metern.
func _an_die_hand(teil: MeshInstance3D, knochen: String, groesse: float) -> void:
	var hand := BoneAttachment3D.new()
	hand.bone_name = knochen
	_exemplar.skelett.add_child(hand)
	teil.position /= groesse
	teil.scale = Vector3.ONE / groesse
	teil.material_overlay = _exemplar.faerbung
	hand.add_child(teil)


func _schild_anlegen(groesse: float) -> void:
	var pfad: String = werte.held_schild
	var netz := load(pfad) as Mesh if ResourceLoader.exists(pfad) else null
	if netz == null:
		push_error("Schild der Nachhut nicht ladbar: %s. Der Held trägt nur das Schwert." % pfad)
		return
	var schild := MeshInstance3D.new()
	schild.name = "Schild"
	schild.mesh = netz
	schild.position = Vector3(-0.025, 0.1, 0.033)
	if not _nachhut.schildgriff(schild):
		schild.free()
		return
	_an_die_hand(schild, "LeftHand", groesse)
	_schild = schild
	if netz is ArrayMesh:
		var kern: int = (netz as ArrayMesh).surface_find_by_name("Kern")
		if kern >= 0 and schild.get_active_material(kern) is StandardMaterial3D:
			_schildkern = schild.get_active_material(kern).duplicate() as StandardMaterial3D
			schild.set_surface_override_material(kern, _schildkern)
			_schildlicht = _schildkern.emission_energy_multiplier
	# Mittelpunkt der Glutklinge auf der Vorderseite, in Metern ab Griff.
	_lanzenansatz = Marker3D.new()
	_lanzenansatz.position = Vector3(0.0, 0.012, 0.173)
	schild.add_child(_lanzenansatz)


func _montur_einrichten(modell: Node3D) -> void:
	var montur := _exemplar.skelett.get_node_or_null("Nachhut") as MeshInstance3D
	var tuch := _exemplar.skelett.get_node_or_null("Nachhuttuch") as MeshInstance3D
	var index: int = -1
	var fehler: String = ""
	if montur == null or not montur.mesh is ArrayMesh:
		fehler = "Es fehlt der Knoten 'Nachhut' mit ArrayMesh"
	elif tuch == null or tuch.mesh == null:
		fehler = "Es fehlt der Knoten 'Nachhuttuch' mit Netz"
	elif tuch.find_blend_shape_by_name("Anheben") != 0 or tuch.find_blend_shape_by_name("Schwingen") != 1:
		fehler = "'Nachhuttuch' braucht die Formen 'Anheben' an Index 0 und 'Schwingen' an Index 1"
	else:
		index = (montur.mesh as ArrayMesh).surface_find_by_name("Thronglut")
		if index < 0 or not montur.get_active_material(index) is StandardMaterial3D:
			fehler = "'Nachhut' braucht die Fläche 'Thronglut' mit StandardMaterial3D"
	if not fehler.is_empty():
		push_error("Montur der Nachhut unvollständig in %s: %s. Der Held bleibt ohne Tuchbewegung, Kantenlicht und Glutimpuls." % [
				werte.held_figur, fehler])
		return
	_tuch = tuch
	# Das Netz ist geteilt. Nur der zaubernde Held darf aufleuchten.
	_glutkern = montur.get_active_material(index).duplicate() as StandardMaterial3D
	montur.set_surface_override_material(index, _glutkern)
	_grundglut = _glutkern.emission_energy_multiplier

	# Fest zur Spielkamera. Die zweite Lichtebene umfasst nur Körper und Montur.
	for knoten: Node in modell.find_children("*", "MeshInstance3D", true, false):
		(knoten as MeshInstance3D).set_layer_mask_value(2, true)
	var kante := DirectionalLight3D.new()
	kante.name = "Kantenlicht"
	kante.top_level = true
	kante.basis = Basis.looking_at(Vector3(5.0, -5.0, 8.0))
	kante.light_cull_mask = 2
	kante.light_color = Color(0.62, 0.81, 1.0)
	kante.light_energy = 1.55
	add_child(kante)


func _montur_aktualisieren(delta: float) -> void:
	if _tuch == null:
		return
	# Der Ansatz bleibt am Kragen. Nur das Ende hebt sich und läuft beim Halt nach.
	var ziel: float = 0.0
	if zustand != Zustand.TOT and werte.held_tempo > 0.0:
		ziel = minf(get_real_velocity().length() / werte.held_tempo, 1.0)
	_tuch_hub = move_toward(_tuch_hub, ziel, delta * 4.0)
	if _tuch_hub > 0.0:
		_tuch_phase = fmod(_tuch_phase + delta * 12.0, TAU)
	_tuch.set_blend_shape_value(0, _tuch_hub * (0.84 + 0.16 * sin(_tuch_phase * 2.0)))
	_tuch.set_blend_shape_value(1, _tuch_hub * sin(_tuch_phase))
	if _glutimpuls > 0.0:
		_glutimpuls = maxf(0.0, _glutimpuls - delta * 3.0)
		_glutkern.emission_energy_multiplier = _grundglut * (1.0 + 5.0 * _glutimpuls * _glutimpuls)


## Alle Rollen der Animation. Jede braucht einen Clip in KampfWerte.held_clips,
## auch die Rolle einer Fähigkeit, die der Held noch nicht freigeschaltet hat.
func rollen() -> Array[String]:
	var alle: Array[String] = ["stehen", "laufen", "blocken", "konter"]
	for nr: int in werte.schlag_schaden.size():
		alle.append("schlag_%d" % (nr + 1))
	alle.append_array(["laden", "schwer", "stoss", "rundumschlag", "glutbastion", "feuerlanze", "ausweichen", "treffer", "tod"])
	return alle


## Die Rolle der Animation, allein aus dem Kampfzustand: Zustand, Nummer des
## Schlags, Bewegung in FREI und ein frischer Treffer in FREI. Gilt auch ohne
## Figur. Der Tod verdrängt alles, jede Aktion die Trefferreaktion.
func rolle() -> String:
	match zustand:
		Zustand.TOT:
			return "tod"
		Zustand.BLOCKEN:
			return "blocken"
		Zustand.KONTER:
			return "konter"
		Zustand.SCHLAG:
			return "schlag_%d" % (_schlag_nr + 1)
		Zustand.LADEN:
			return "laden"
		Zustand.SCHWER:
			return "schwer"
		Zustand.STOSS:
			return "stoss"
		Zustand.FAEHIGKEIT:
			return _faehigkeit.aktion
		Zustand.AUSWEICHEN:
			return "ausweichen"
	if _treffer_rest > 0.0:
		return "treffer"
	return "laufen" if _laufrichtung != Vector3.ZERO else "stehen"


## Wohin die Figur schaut: beim Laufen in die Laufrichtung, beim Ausweichen in
## die Ausweichrichtung, sonst nach `blick`. Die Bibliotheken haben nur einen
## Lauf nach vorn und eine Rolle nach vorn. Nur das Aussehen: Angriffe zielen
## weiter nach `blick`. Gilt auch ohne Figur.
func richtung_der_figur() -> Vector3:
	match rolle():
		"laufen":
			return _laufrichtung
		"ausweichen":
			return _ausweich_richtung
	return blick


## Weltpositionen der Knie für die sichtbaren Treffer anderer Figuren.
## Bei einer Figur aus Grundformen gibt es keine Gelenke.
func kniepositionen() -> Array[Vector3]:
	var punkte: Array[Vector3] = []
	if _exemplar != null:
		var skelett: Skeleton3D = _exemplar.skelett
		for name_bein: String in ["LeftLowerLeg", "RightLowerLeg"]:
			var bein: int = skelett.find_bone(name_bein)
			if bein >= 0:
				punkte.append(skelett.global_transform * skelett.get_bone_global_pose(bein).origin)
	return punkte


## Dreht die Figur gleitend zu richtung_der_figur().
func figurwinkel(delta: float) -> float:
	var richtung: Vector3 = richtung_der_figur()
	return lerp_angle(_figur_winkel, atan2(richtung.x, richtung.z), minf(1.0, werte.held_figur_drehen * delta))


func _drehe_figur(delta: float) -> void:
	if figur == null:
		return
	_figur_winkel = figurwinkel(delta)
	figur.global_rotation = Vector3(0.0, _figur_winkel, 0.0)


## Startet den Clip der Rolle, sobald sie wechselt. Jeder Schlag einer Kette hat
## eine eigene Rolle und startet so seinen Clip, auch ohne Wechsel des Zustands.
func _spiele_rolle(delta: float) -> void:
	if _nachhut != null:
		_nachhut.bewege(self, delta)
	elif _exemplar != null:
		_exemplar.spiele(rolle())


func ist_unverwundbar() -> bool:
	return _unverwundbar > 0.0 or zustand == Zustand.TOT


## Wirkt die Glutbastion gerade?
func hat_glutbastion() -> bool:
	return _glutbastion_rest > 0.0


func kann_kontern() -> bool:
	return _konter_rest > 0.0 and zustand in [Zustand.FREI, Zustand.BLOCKEN]


func kann_parieren() -> bool:
	return zustand == Zustand.BLOCKEN and _parade_offen and _zeit < werte.parade_fenster


func deckt_ab(quelle: Vector3) -> bool:
	var zur_quelle: Vector3 = quelle - position
	zur_quelle.y = 0.0
	return zustand == Zustand.BLOCKEN and blick.angle_to(zur_quelle) <= deg_to_rad(werte.block_winkel * 0.5)


func schwertspitze() -> Vector3:
	if _schwert == null:
		return Vector3.INF
	return _schwert.global_transform * (Vector3.RIGHT * _schwert.get_aabb().end.x)


## Obere Außenkante von Glutwacht, auch wenn der Schild noch tief hängt.
func schildrand() -> Vector3:
	return _schild.global_transform * Vector3(-0.20, 0.23, 0.09) if _schild != null else Vector3.INF


## Klaue, Faust und Funken treffen denselben Punkt der bewegten Platte.
func schildkontakt(tief: bool) -> Vector3:
	if _schild == null:
		return global_position + Vector3.UP * (0.85 if tief else 1.2) + blick * 0.55
	var skelett: Skeleton3D = _exemplar.skelett
	var hand: Transform3D = skelett.get_bone_global_pose(skelett.find_bone("LeftHand"))
	var ort := Vector3(0.035, -0.19, 0.108) if tief else Vector3(0.04, 0.08, 0.15)
	return skelett.global_transform * hand * _schild.transform * ort


## Nur Hiebe und der Sprung eines Imps gehen an den Schild. Auch eine
## Parade verbraucht den Treffer, sonst träfe der Sprung im Folgetakt erneut.
func nimm_nahkampftreffer(angreifer: Gegner, schaden: float, rueckstoss: float, sprung: bool = false) -> bool:
	if ist_unverwundbar():
		return false
	if not deckt_ab(angreifer.position):
		return nimm_schaden(schaden, angreifer.position, rueckstoss, sprung)

	var parade: bool = kann_parieren()
	if parade:
		_parade_offen = false
		_konter_rest = werte.konter_fenster
		angreifer.pariert()
		aendere_glut(werte.parade_glut)
		probe.trefferstopp(werte.trefferstopp_parade)
	else:
		# Kein Trefferstopp und keine Unverwundbarkeit durch den Restschaden.
		# Sonst könnte der Schild auch einen folgenden Bodenschlag abfangen.
		_verliere_leben(schaden * werte.block_schaden_faktor)
	if _nachhut != null:
		_nachhut.schildtreffer(parade, angreifer)
	var ort: Vector3 = schildkontakt(angreifer.art == Gegner.Art.IMP and not sprung)
	probe.zeige_schildtreffer(ort, blick, parade)
	probe.geraeusche.spiele("schild", 1.16 if parade else 0.78, 3.0 if parade else -4.0)
	return true


func _verliere_leben(menge: float) -> void:
	if hat_glutbastion():
		menge *= werte.glutbastion_schaden_faktor
	leben = maxf(0.0, leben - menge)
	leben_geaendert.emit(leben, werte.held_leben)
	if leben <= 0.0:
		_sterben()


## Ein Gegner trifft den Helden. Liefert false, wenn der Treffer nicht zählt.
## Ohne `unverwundbar_danach` schützt der Treffer nicht vor dem nächsten.
## Solange die Glutbastion wirkt, sinkt der Schaden um ihren Faktor, und der
## Treffer wirft den Helden nicht zurück.
func nimm_schaden(menge: float, quelle: Vector3, rueckstoss: float, unverwundbar_danach: bool = true,
		trefferklang: String = "schwer") -> bool:
	if ist_unverwundbar():
		return false
	if unverwundbar_danach:
		_unverwundbar = werte.held_unverwundbar_nach_treffer
	# Die Trefferreaktion nur, wenn der Held frei ist. Sonst läuft die Aktion weiter.
	if zustand == Zustand.FREI:
		_treffer_rest = werte.held_unverwundbar_nach_treffer
	_blitz = werte.blitz_dauer
	var weg := position - quelle
	weg.y = 0.0
	if not hat_glutbastion() and weg.length() > 0.01:
		_rueckstoss = weg.normalized() * rueckstoss
	probe.trefferstopp(werte.trefferstopp_held)
	probe.wackeln(werte.wackeln_held)
	probe.geraeusche.spiele(trefferklang, 1.25)
	probe.zeige_schaden()
	_verliere_leben(menge)
	return true


func heilen(menge: float) -> void:
	if zustand == Zustand.TOT:
		return
	leben = minf(werte.held_leben, leben + menge)
	leben_geaendert.emit(leben, werte.held_leben)


## Füllt die Glut bis zum Höchstwert, eine negative Menge verbraucht sie.
func aendere_glut(menge: float) -> void:
	var neu: float = clampf(glut + menge, 0.0, werte.glut_max)
	if neu == glut:
		return
	glut = neu
	glut_geaendert.emit(glut, werte.glut_max)


func _sterben() -> void:
	zustand = Zustand.TOT
	_ladering.visible = false
	_glutbastion_rest = 0.0
	_glutbastion_huelle.visible = false
	if figur == null:
		_material.albedo_color = Color(0.12, 0.12, 0.14)
		rotation_degrees.x = -75.0
	else:
		# Den Sturz zeigt der Clip der Rolle tod.
		_exemplar.faerbe(Color(0.0, 0.0, 0.0, 0.0))
	gestorben.emit()


func _physics_process(delta: float) -> void:
	_zeit += delta
	_unverwundbar = maxf(0.0, _unverwundbar - delta)
	_stoss_wartet = maxf(0.0, _stoss_wartet - delta)
	_glutbastion_rest = maxf(0.0, _glutbastion_rest - delta)
	for eine: Faehigkeit in faehigkeiten:
		eine.wartet = maxf(0.0, eine.wartet - delta)
	_ausweichen_wartet = maxf(0.0, _ausweichen_wartet - delta)
	_parade_wartet = maxf(0.0, _parade_wartet - delta)
	_konter_rest = maxf(0.0, _konter_rest - delta)
	if _schildkern != null:
		var blitz: float = maxf(0.0, 1.0 - (werte.konter_fenster - _konter_rest) * 5.0) if kann_kontern() else 0.0
		_schildkern.emission_energy_multiplier = _schildlicht * (1.0 + 8.0 * blitz)
	_kette_offen = maxf(0.0, _kette_offen - delta)
	_blitz = maxf(0.0, _blitz - delta)
	_treffer_rest = maxf(0.0, _treffer_rest - delta) if zustand == Zustand.FREI else 0.0
	_montur_aktualisieren(delta)
	_aktualisiere_aussehen()
	if zustand == Zustand.TOT:
		_spiele_rolle(delta)
		return
	# Über die Zeit füllt sich die Glut nur im Kampf. Sonst lohnte es sich, vor
	# jedem Raum auf volle Glut zu warten.
	if not probe.gegner.is_empty():
		aendere_glut(werte.glut_je_sekunde * delta)

	var eingabe := Input.get_vector("links", "rechts", "hoch", "runter")
	var richtung := Vector3(eingabe.x, 0.0, eingabe.y)
	_laufrichtung = richtung.normalized() if richtung.length() > 0.1 else Vector3.ZERO
	var tempo: float = werte.held_tempo

	match zustand:
		Zustand.FREI, Zustand.BLOCKEN:
			_ziele()
			_pruefe_neue_aktion(richtung)
			if zustand == Zustand.BLOCKEN:
				tempo *= werte.block_tempo_faktor
			elif zustand != Zustand.FREI:
				_konter_rest = 0.0
		Zustand.SCHLAG, Zustand.KONTER:
			tempo = werte.held_tempo_im_angriff
			_schlag_fortsetzen(richtung)
		Zustand.LADEN:
			tempo = werte.held_tempo_im_angriff
			_ziele()
			_laden_fortsetzen(delta, richtung)
		Zustand.SCHWER:
			tempo = werte.held_tempo_im_angriff
			_schwer_fortsetzen()
		Zustand.STOSS:
			tempo = werte.held_tempo_im_angriff
			if _zeit >= werte.stoss_nachlauf:
				zustand = Zustand.FREI
		Zustand.FAEHIGKEIT:
			tempo = werte.held_tempo_im_angriff
			_faehigkeit_fortsetzen()

	if zustand == Zustand.AUSWEICHEN:
		velocity = _ausweich_richtung * werte.ausweichen_tempo
		if _zeit >= werte.ausweichen_dauer:
			_ausweichen_beenden()
	else:
		velocity = richtung * tempo + _rueckstoss
	_rueckstoss = _rueckstoss.lerp(Vector3.ZERO, minf(1.0, 10.0 * delta))
	move_and_slide()
	position.y = 0.0
	look_at(position + blick, Vector3.UP)
	_spiele_rolle(delta)
	_drehe_figur(delta)


func _ziele() -> void:
	var punkt: Variant = probe.maus_bodenpunkt()
	if punkt == null:
		return
	var weg: Vector3 = (punkt as Vector3) - position
	weg.y = 0.0
	if weg.length() > 0.2:
		blick = weg.normalized()


func _pruefe_neue_aktion(richtung: Vector3) -> void:
	if Input.is_action_just_pressed("ausweichen") and _ausweichen_wartet <= 0.0:
		_ausweichen_beginnen(richtung)
		return
	if kann_kontern() and Input.is_action_just_pressed("angriff_leicht"):
		_schlag_beginnen(0, true)
		return
	if Input.is_action_pressed("blocken"):
		if zustand != Zustand.BLOCKEN:
			zustand = Zustand.BLOCKEN
			_zeit = 0.0
			_kette_offen = 0.0
			_parade_offen = Input.is_action_just_pressed("blocken") and is_zero_approx(_parade_wartet)
			if _parade_offen:
				_parade_wartet = werte.parade_sperre
		return
	zustand = Zustand.FREI
	if Input.is_action_just_pressed("stoss") and _darf_stossen():
		_stoss_ausfuehren()
	elif _beginne_faehigkeit():
		pass
	elif Input.is_action_just_pressed("angriff_leicht"):
		_schlag_beginnen(_schlag_nr if _kette_offen > 0.0 else 0)
	elif Input.is_action_just_pressed("angriff_schwer"):
		zustand = Zustand.LADEN
		_zeit = 0.0
		_ladung = 0.0
		_ladering.visible = true


func _schlag_beginnen(nummer: int, konter: bool = false) -> void:
	zustand = Zustand.KONTER if konter else Zustand.SCHLAG
	_zeit = 0.0
	_schlag_nr = nummer
	_getroffen = false
	_naechster_vorgemerkt = false
	_ziele()
	_rueckstoss = blick * werte.schlag_vorschritt
	probe.geraeusche.spiele("schlag", 1.0 + 0.08 * nummer)


func _schlag_fortsetzen(richtung: Vector3) -> void:
	var konter: bool = zustand == Zustand.KONTER
	var ausholen: float = werte.konter_ausholen if konter else werte.schlag_ausholen[_schlag_nr]
	var nachlauf: float = werte.konter_nachlauf if konter else werte.schlag_nachlauf[_schlag_nr]
	# Abwechselnd von rechts und von links, der Abschluss weit ausholend.
	var halber_winkel: float = werte.schlag_winkel[_schlag_nr] * 0.5
	var von: float = halber_winkel if _schlag_nr != 1 else -halber_winkel
	var fortschritt: float = clampf(_zeit / (ausholen + 0.05), 0.0, 1.0)
	_schwinge(lerpf(von, -von, ease(fortschritt, 0.4)))

	if Input.is_action_just_pressed("angriff_leicht") and not Input.is_action_pressed("blocken"):
		_naechster_vorgemerkt = true
	if not _getroffen and _zeit >= ausholen:
		_getroffen = true
		_schlag_treffen()
	# Ausweichen bricht den Nachlauf ab, aber nicht das Ausholen.
	if _getroffen and Input.is_action_just_pressed("ausweichen") and _ausweichen_wartet <= 0.0:
		_ausweichen_beginnen(richtung)
		return
	if _zeit >= ausholen + nachlauf:
		var naechste: int = (_schlag_nr + 1) % werte.schlag_schaden.size()
		if konter and Input.is_action_pressed("blocken"):
			zustand = Zustand.BLOCKEN
			_zeit = 0.0
			_parade_offen = false
		elif _naechster_vorgemerkt and naechste != 0:
			_schlag_beginnen(naechste)
		else:
			zustand = Zustand.FREI
			_schlag_nr = naechste
			_kette_offen = werte.schlag_kettenfenster if naechste != 0 else 0.0


func _schlag_treffen() -> void:
	var nr: int = _schlag_nr
	var abschluss: bool = nr == werte.schlag_schaden.size() - 1
	var farbe := Color(1.0, 0.85, 0.6, 0.55) if not abschluss else Color(1.0, 0.6, 0.3, 0.7)
	var schaden: float = werte.schlag_schaden[nr]
	if zustand == Zustand.KONTER:
		schaden *= werte.konter_schaden_faktor
		farbe = Color(1.0, 0.68, 0.15, 0.78)
	probe.zeige_bogen(position, blick, werte.schlag_reichweite[nr], werte.schlag_winkel[nr], farbe)
	var treffer: int = probe.treffe_im_bogen(position, blick, werte.schlag_reichweite[nr], werte.schlag_winkel[nr],
			schaden, werte.schlag_rueckstoss[nr], werte.schlag_wucht[nr])
	aendere_glut(werte.glut_je_treffer * treffer)
	if treffer > 0:
		probe.trefferstopp(werte.trefferstopp_abschluss if abschluss else werte.trefferstopp_leicht)
		probe.wackeln(werte.wackeln_abschluss if abschluss else werte.wackeln_leicht)
		probe.geraeusche.spiele("schwer" if abschluss else "treffer")


func _laden_fortsetzen(delta: float, richtung: Vector3) -> void:
	var vorher: float = _ladung
	_ladung = minf(1.0, _ladung + delta / werte.schwer_ladezeit)
	if vorher < 1.0 and _ladung >= 1.0:
		probe.geraeusche.spiele("ankuendigung", 2.2, -6.0)
	# Waffe hinter die Schulter ziehen, je voller, desto weiter.
	_schwinge(lerpf(WAFFE_RUHE, 110.0, _ladung))
	var groesse: float = lerpf(werte.schwer_reichweite_min, werte.schwer_reichweite_max, _ladung)
	_ladering.scale = Vector3.ONE * groesse
	var voll: bool = _ladung >= werte.schwer_volle_wucht_ab
	_ladering_material.albedo_color = Color(1.0, 0.95, 0.8) if _ladung >= 1.0 else (Color(1.0, 0.55, 0.15) if voll else Color(0.7, 0.3, 0.1))
	if Input.is_action_just_pressed("ausweichen") and _ausweichen_wartet <= 0.0:
		_ladering.visible = false
		_ausweichen_beginnen(richtung)
	elif not Input.is_action_pressed("angriff_schwer"):
		zustand = Zustand.SCHWER
		_zeit = 0.0
		_getroffen = false
		_ladering.visible = false
		probe.geraeusche.spiele("schlag", 0.75)


func _schwer_fortsetzen() -> void:
	var fortschritt: float = clampf(_zeit / (werte.schwer_ausholen + 0.06), 0.0, 1.0)
	_schwinge(lerpf(110.0, -80.0, ease(fortschritt, 0.3)))
	if not _getroffen and _zeit >= werte.schwer_ausholen:
		_getroffen = true
		var reichweite: float = lerpf(werte.schwer_reichweite_min, werte.schwer_reichweite_max, _ladung)
		var schaden: float = lerpf(werte.schwer_schaden_min, werte.schwer_schaden_max, _ladung)
		var wucht: int = 3 if _ladung >= werte.schwer_volle_wucht_ab else 2
		probe.zeige_bogen(position, blick, reichweite, werte.schwer_winkel, Color(1.0, 0.35, 0.15, 0.75))
		var treffer: int = probe.treffe_im_bogen(position, blick, reichweite, werte.schwer_winkel,
				schaden, werte.schwer_rueckstoss * (0.5 + 0.5 * _ladung), wucht)
		aendere_glut(werte.glut_je_treffer * treffer)
		if treffer > 0:
			probe.trefferstopp(lerpf(werte.trefferstopp_schwer_min, werte.trefferstopp_schwer_max, _ladung))
			probe.wackeln(werte.wackeln_schwer * (0.5 + 0.5 * _ladung))
			probe.geraeusche.spiele("schwer", 0.85)
	if _zeit >= werte.schwer_ausholen + werte.schwer_nachlauf:
		zustand = Zustand.FREI
		_schlag_nr = 0


## Reicht die Glut, und ist die Abklingzeit vorbei? Fehlt die Glut, meldet der
## Held das der Anzeige, auch in der Abklingzeit.
func _darf_stossen() -> bool:
	if glut < werte.stoss_glut:
		glut_fehlt.emit(werte.stoss_glut)
		return false
	return _stoss_wartet <= 0.0


func _stoss_ausfuehren() -> void:
	zustand = Zustand.STOSS
	_zeit = 0.0
	_stoss_wartet = werte.stoss_abklingzeit
	aendere_glut(-werte.stoss_glut)
	_glutimpuls = 1.0
	probe.zeige_ring(position, werte.stoss_radius, Color(0.75, 0.2, 1.0, 0.8))
	probe.treffe_im_umkreis(position, werte.stoss_radius, werte.stoss_schaden, werte.stoss_rueckstoss, werte.stoss_wucht)
	probe.trefferstopp(werte.trefferstopp_stoss)
	probe.wackeln(werte.wackeln_stoss)
	probe.geraeusche.spiele("schwer", 0.6, 2.0)


## Reicht die Glut, und ist die Abklingzeit der Fähigkeit vorbei?
func ist_bereit(eine: Faehigkeit) -> bool:
	return glut >= eine.glut and eine.wartet <= 0.0


## Beginnt die freigeschaltete Fähigkeit, deren Taste gerade gedrückt wurde, wenn
## sie bereit ist. Sie kostet sofort Glut und wirkt mit Ausholen erst danach.
## Fehlt die Glut, meldet der Held das der Anzeige, auch in der Abklingzeit,
## wie beim Stoß. Liefert, ob eine begann.
func _beginne_faehigkeit() -> bool:
	for eine: Faehigkeit in faehigkeiten:
		if not Input.is_action_just_pressed(eine.aktion):
			continue
		if glut < eine.glut:
			glut_fehlt.emit(eine.glut)
		elif eine.wartet <= 0.0:
			_faehigkeit = eine
			zustand = Zustand.FAEHIGKEIT
			_zeit = 0.0
			_getroffen = false
			_kette_offen = 0.0
			eine.wartet = eine.abklingzeit
			aendere_glut(-eine.glut)
			if eine.ausholen <= 0.0:
				_faehigkeit_fortsetzen()
			return true
	return false


func _faehigkeit_fortsetzen() -> void:
	if _faehigkeit.schwung.is_valid():
		_faehigkeit.schwung.call()
	if not _getroffen and _zeit >= _faehigkeit.ausholen:
		_getroffen = true
		_glutimpuls = 1.0
		_faehigkeit.wirkung.call()
	if _zeit >= _faehigkeit.ausholen + _faehigkeit.nachlauf:
		zustand = Zustand.FREI
		_schlag_nr = 0


## Treffermoment des Rundumschlags: Der Hieb trifft alle Gegner im Umkreis der
## Klinge. Er füllt keine Glut.
func _rundumschlag_treffen() -> void:
	probe.zeige_bogen(position, blick, werte.rundumschlag_radius, 360.0, Color(1.0, 0.7, 0.35, 0.7))
	probe.geraeusche.spiele("schlag", 0.6, 2.0)
	var treffer: int = probe.treffe_im_umkreis(position, werte.rundumschlag_radius, werte.rundumschlag_schaden,
			werte.rundumschlag_rueckstoss, werte.rundumschlag_wucht)
	if treffer > 0:
		probe.trefferstopp(werte.trefferstopp_rundumschlag)
		probe.wackeln(werte.wackeln_rundumschlag)
		probe.geraeusche.spiele("schwer", 0.9)


## Die Klinge der Grundformen dreht sich einmal im Kreis und steht kurz nach dem
## Treffermoment wieder in der Ruhelage.
func _rundumschlag_schwingen() -> void:
	var anteil: float = clampf(_zeit / (werte.rundumschlag_ausholen + 0.1), 0.0, 1.0)
	_schwinge(WAFFE_RUHE - 360.0 * anteil if anteil < 1.0 else WAFFE_RUHE)


## Wirkung der Glutbastion: Sie beginnt und hält glutbastion_dauer. Was sie
## bewirkt, steht in nimm_schaden().
func _glutbastion_beginnen() -> void:
	_glutbastion_rest = werte.glutbastion_dauer
	probe.zeige_ring(position, GLUTBASTION_RING, Color(FARBE_GLUTBASTION, 0.8))
	probe.geraeusche.spiele("ausweichen", 0.55, 3.0)


## Wirkung der Feuerlanze: Das Geschoss fliegt vom Helden in Blickrichtung los.
## Was es trifft und wo es endet, steht in feuerlanze.gd.
func _feuerlanze_abschiessen() -> void:
	var lanze := probe.starte_feuerlanze(position, blick)
	if _lanzenansatz != null:
		lanze.aus_schildkern(_lanzenansatz)
	probe.geraeusche.spiele("ankuendigung", 1.9)


func _ausweichen_beginnen(richtung: Vector3) -> void:
	zustand = Zustand.AUSWEICHEN
	_zeit = 0.0
	_ausweich_richtung = richtung.normalized() if richtung.length() > 0.1 else blick
	_unverwundbar = maxf(_unverwundbar, werte.ausweichen_unverwundbar)
	_ausweichen_wartet = werte.ausweichen_abklingzeit
	_schlag_nr = 0
	_kette_offen = 0.0
	# Durch Gegner hindurch, aber nicht durch Wände.
	collision_layer = 0
	collision_mask = EBENE_WELT
	probe.geraeusche.spiele("ausweichen")


func _ausweichen_beenden() -> void:
	zustand = Zustand.FREI
	collision_layer = EBENE_HELD
	collision_mask = EBENE_WELT | EBENE_GEGNER
	_rueckstoss = _ausweich_richtung * werte.held_tempo * 0.5


## Dreht die Klinge der Grundformen. Mit Figur führt der Clip die Klinge.
func _schwinge(winkel: float) -> void:
	if _waffe != null:
		_waffe.rotation_degrees.y = winkel


func _aktualisiere_aussehen() -> void:
	if zustand == Zustand.TOT:
		return
	if zustand == Zustand.FREI and _waffe != null:
		_schwinge(lerpf(_waffe.rotation_degrees.y, WAFFE_RUHE, 0.25))
	_glutbastion_huelle.visible = hat_glutbastion() and (
			_glutbastion_rest > GLUTBASTION_BLINKEN or int(_glutbastion_rest * 8.0) % 2 == 0)
	# Durchsichtig heißt: kein Effekt.
	var effekt := Color(0.0, 0.0, 0.0, 0.0)
	if _blitz > 0.0:
		effekt = Color(1.0, 0.35, 0.3)
	elif zustand == Zustand.AUSWEICHEN:
		effekt = Color(0.55, 0.65, 0.95)
	elif _unverwundbar > 0.0 and int(_unverwundbar * 20.0) % 2 == 0:
		effekt = Color(0.6, 0.6, 0.7)
	if figur == null:
		_material.albedo_color = effekt if effekt.a > 0.0 else FARBE_KAPSEL
	else:
		_exemplar.faerbe(effekt)


## Eine Fähigkeit, die ein Talent freischaltet. Jede hat eine eigene Taste,
## kostet Glut und braucht nach dem Auslösen ihre Abklingzeit. Ihre Werte stehen
## in kampf_werte.gd.
class Faehigkeit:
	extends RefCounted

	## Aktion der Eingabe aus KampfProbe.TASTEN_FAEHIGKEITEN, zugleich die Rolle
	## der Animation.
	var aktion: String
	## Der Name in der Anzeige.
	var name: String
	## Kosten in Glut.
	var glut: float
	## Sperre nach dem Auslösen.
	var abklingzeit: float
	## Zeit von der Taste bis zum Moment, in dem die Fähigkeit wirkt.
	var ausholen: float
	## Zeit danach, bis der Held wieder frei ist.
	var nachlauf: float
	## Was die Fähigkeit bewirkt, aufgerufen einmal nach dem Ausholen.
	var wirkung: Callable
	## Bewegt die Klinge der Grundformen, aufgerufen in jedem Bild der Fähigkeit.
	## Ohne Eintrag bleibt die Klinge stehen.
	var schwung: Callable
	## Restzeit der Abklingzeit.
	var wartet: float = 0.0

	func _init(faehigkeit_aktion: String, faehigkeit_name: String, kosten: float, sperre: float, zeit_ausholen: float,
			zeit_nachlauf: float, faehigkeit_wirkung: Callable) -> void:
		aktion = faehigkeit_aktion
		name = faehigkeit_name
		glut = kosten
		abklingzeit = sperre
		ausholen = zeit_ausholen
		nachlauf = zeit_nachlauf
		wirkung = faehigkeit_wirkung
