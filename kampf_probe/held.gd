class_name Held
extends CharacterBody3D
## Der Held der Kampf-Probe: Bewegung, Schlagfolge, schwerer Schlag,
## dämonischer Stoß und Ausweichen.
##
## Aussehen: die Figur aus KampfWerte.held_figur mit Clips aus den
## Animationsbibliotheken, sonst Grundformen. Der Zustandsautomat unten bleibt
## der einzige Besitzer des Kampfzustands. Welcher Clip spielt, folgt aus ihm
## (rolle()), die Clips ändern nichts am Kampf.

signal leben_geaendert(leben: float, maximum: float)
signal gestorben

enum Zustand { FREI, SCHLAG, LADEN, SCHWER, STOSS, AUSWEICHEN, TOT }

const EBENE_WELT: int = 1
const EBENE_HELD: int = 2
const EBENE_GEGNER: int = 4

## Ruhelage der Waffe rechts neben dem Helden, in Grad. Nur für die Grundformen.
const WAFFE_RUHE: float = 50.0
const FARBE_KAPSEL := Color(0.32, 0.36, 0.45)
## Deckkraft der Färbung, die bei Treffer, Ausweichen und Unverwundbarkeit über
## der Figur liegt. Die Kapsel wird stattdessen ganz umgefärbt.
const DECKKRAFT_FIGUR: float = 0.55
## Lage der Klinge im Handknochen RightHand der Figur. Die Klinge zeigt in
## Richtung des Daumens (X-Achse des Knochens im Humanoid-Profil) und beginnt in
## der Faust.
const KLINGE_IN_DER_HAND := Vector3(0.78, 0.08, 0.03)

var werte: KampfWerte
var probe: KampfProbe
var leben: float
var zustand: Zustand = Zustand.FREI
## Blickrichtung auf dem Boden, normiert. Folgt der Maus.
var blick: Vector3 = Vector3.FORWARD
## Bereitschaft des Stoßes, 0 bis 1, für die Anzeige.
var stoss_bereitschaft: float = 1.0
## Die Figur aus KampfWerte.held_figur. null bedeutet Grundformen.
var figur: Node3D
## Spielt die Clips der Figur. null ohne Figur.
var animation: AnimationPlayer

var _zeit: float = 0.0
var _schlag_nr: int = 0
var _getroffen: bool = false
var _naechster_vorgemerkt: bool = false
var _kette_offen: float = 0.0
var _ladung: float = 0.0
var _stoss_wartet: float = 0.0
var _ausweichen_wartet: float = 0.0
var _unverwundbar: float = 0.0
var _ausweich_richtung: Vector3 = Vector3.FORWARD
var _rueckstoss: Vector3 = Vector3.ZERO
var _blitz: float = 0.0
var _material: StandardMaterial3D
var _waffe: Node3D
var _ladering: MeshInstance3D
var _ladering_material: StandardMaterial3D
## Restzeit der Trefferreaktion. Sie beginnt nur bei einem Treffer im Zustand
## FREI, und jede Aktion beendet sie.
var _treffer_rest: float = 0.0
## Richtung, in die der Spieler den Helden bewegt, normiert. Null ohne Eingabe.
var _laufrichtung: Vector3 = Vector3.ZERO
## Drehung der Figur um die Hochachse, in der Welt.
var _figur_winkel: float = 0.0
## Clip je Rolle, nur geprüfte Einträge (_pruefe_clips()).
var _clips: Dictionary[String, String] = {}
var _gespielte_rolle: String = ""


func _init(kampf_werte: KampfWerte, kampf_probe: KampfProbe) -> void:
	werte = kampf_werte
	probe = kampf_probe
	leben = werte.held_leben
	name = "Held"
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = EBENE_HELD
	collision_mask = EBENE_WELT | EBENE_GEGNER
	_baue_figur()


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


## Lädt die Figur aus KampfWerte.held_figur mit Klinge an der rechten Hand und
## hängt die Animationsbibliotheken an einen AnimationPlayer. Liefert null für
## die Grundformen: bei leerem Pfad still, bei einem Fehler mit Meldung.
func _lade_figur() -> Node3D:
	var pfad: String = werte.held_figur
	if pfad.is_empty():
		return null
	var szene := load(pfad) as PackedScene
	var neue: Node = szene.instantiate() if szene != null else null
	if not neue is Node3D:
		push_error("Figur des Helden nicht ladbar: %s. Der Held bleibt aus Grundformen." % pfad)
		if neue != null:
			neue.free()
		return null
	# Die Bibliotheken sprechen das Skelett als %GeneralSkeleton an. So heißt es
	# nur nach dem Einrichten mit werkzeuge/figuren_einrichten.gd.
	var skelett := neue.get_node_or_null("%GeneralSkeleton") as Skeleton3D
	if skelett == null:
		push_error("Figur des Helden ohne %%GeneralSkeleton: %s. Einrichten mit werkzeuge/figuren_einrichten.gd, dann importieren. Der Held bleibt aus Grundformen." % pfad)
		neue.free()
		return null
	var geladen := neue as Node3D
	# Die Figur blickt nach +Z, der Held nach -Z. Danach dreht _drehe_figur() sie.
	geladen.rotation_degrees.y = 180.0
	_figur_winkel = atan2(blick.x, blick.z)
	add_child(geladen)

	# Die Klinge folgt der Hand. Der Code dreht sie nicht, der Clip führt sie.
	var hand := BoneAttachment3D.new()
	hand.bone_name = "RightHand"
	skelett.add_child(hand)
	var klinge := _neue_klinge()
	klinge.rotation_degrees.y = 90.0
	klinge.position = KLINGE_IN_DER_HAND
	hand.add_child(klinge)

	# Färbung über allen Netzen der Figur, ohne Effekt durchsichtig.
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
	for knoten: Node in geladen.find_children("*", "MeshInstance3D", true, false):
		(knoten as MeshInstance3D).material_overlay = _material

	animation = AnimationPlayer.new()
	# Im Physiktakt wie der Zustandsautomat, der die Clips startet. So bleibt der
	# Schwung bei jeder Bildrate auf den Treffermoment aus den Werten abgestimmt.
	animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	geladen.add_child(animation)
	for name_bibliothek: String in werte.held_bibliotheken:
		var bibliothek_pfad: String = werte.held_bibliotheken[name_bibliothek]
		var bibliothek := load(bibliothek_pfad) as AnimationLibrary
		if bibliothek == null:
			push_error("Animationsbibliothek '%s' nicht ladbar: %s" % [name_bibliothek, bibliothek_pfad])
			continue
		animation.add_animation_library(name_bibliothek, bibliothek)
	_pruefe_clips()
	return geladen


## Prüft einmal beim Laden der Figur, ob jede Rolle einen Clip hat, den der
## AnimationPlayer kennt. Eine Rolle ohne gültigen Clip wird hier gemeldet und
## spielt danach nichts, statt bei jedem Wechsel erneut zu melden.
func _pruefe_clips() -> void:
	var alle: Array[String] = rollen()
	for eine: String in alle:
		var clip: String = werte.held_clips.get(eine, "")
		if clip.is_empty():
			push_error("Rolle '%s' hat keinen Clip in KampfWerte.held_clips." % eine)
		elif not animation.has_animation(clip):
			push_error("Clip '%s' für die Rolle '%s' fehlt in den Animationsbibliotheken." % [clip, eine])
		else:
			_clips[eine] = clip
	for unbekannt: String in werte.held_clips:
		if not unbekannt in alle:
			push_error("Unbekannte Rolle in KampfWerte.held_clips: %s" % unbekannt)
	for clip: String in werte.held_clip_tempo:
		if not clip in werte.held_clips.values():
			push_error("Tempo für einen Clip, den keine Rolle nutzt, in KampfWerte.held_clip_tempo: %s" % clip)


## Alle Rollen der Animation. Jede braucht einen Clip in KampfWerte.held_clips.
func rollen() -> Array[String]:
	var alle: Array[String] = ["stehen", "laufen"]
	for nr: int in werte.schlag_schaden.size():
		alle.append("schlag_%d" % (nr + 1))
	alle.append_array(["laden", "schwer", "stoss", "ausweichen", "treffer", "tod"])
	return alle


## Die Rolle der Animation, allein aus dem Kampfzustand: Zustand, Nummer des
## Schlags, Bewegung in FREI und ein frischer Treffer in FREI. Gilt auch ohne
## Figur. Der Tod verdrängt alles, jede Aktion die Trefferreaktion.
func rolle() -> String:
	match zustand:
		Zustand.TOT:
			return "tod"
		Zustand.SCHLAG:
			return "schlag_%d" % (_schlag_nr + 1)
		Zustand.LADEN:
			return "laden"
		Zustand.SCHWER:
			return "schwer"
		Zustand.STOSS:
			return "stoss"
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


## Dreht die Figur gleitend zu richtung_der_figur().
func _drehe_figur(delta: float) -> void:
	if figur == null:
		return
	var richtung: Vector3 = richtung_der_figur()
	_figur_winkel = lerp_angle(_figur_winkel, atan2(richtung.x, richtung.z), minf(1.0, werte.held_figur_drehen * delta))
	figur.global_rotation = Vector3(0.0, _figur_winkel, 0.0)


## Startet den Clip der Rolle, sobald sie wechselt. Jeder Schlag einer Kette hat
## eine eigene Rolle und startet so seinen Clip, auch ohne Wechsel des Zustands.
func _spiele_rolle() -> void:
	if animation == null:
		return
	var neue: String = rolle()
	if neue == _gespielte_rolle:
		return
	_gespielte_rolle = neue
	var clip: String = _clips.get(neue, "")
	if clip.is_empty():
		return
	var tempo: float = werte.held_clip_tempo.get(clip, 1.0)
	var derselbe: bool = animation.current_animation == clip
	animation.play(clip, werte.held_ueberblenden, tempo)
	# play() lässt einen laufenden Clip gleichen Namens weiterlaufen. Teilen sich
	# zwei Rollen einen Clip, beginnt er hier von vorn.
	if derselbe:
		animation.seek(0.0, true)


func ist_unverwundbar() -> bool:
	return _unverwundbar > 0.0 or zustand == Zustand.TOT


## Ein Gegner trifft den Helden. Liefert false, wenn der Treffer nicht zählt.
func nimm_schaden(menge: float, quelle: Vector3, rueckstoss: float) -> bool:
	if ist_unverwundbar():
		return false
	leben = maxf(0.0, leben - menge)
	_unverwundbar = werte.held_unverwundbar_nach_treffer
	# Die Trefferreaktion nur, wenn der Held frei ist. Sonst läuft die Aktion weiter.
	if zustand == Zustand.FREI:
		_treffer_rest = werte.held_unverwundbar_nach_treffer
	_blitz = werte.blitz_dauer
	var weg := position - quelle
	weg.y = 0.0
	if weg.length() > 0.01:
		_rueckstoss = weg.normalized() * rueckstoss
	probe.trefferstopp(werte.trefferstopp_held)
	probe.wackeln(werte.wackeln_held)
	probe.geraeusche.spiele("schwer", 1.25)
	probe.zeige_schaden()
	leben_geaendert.emit(leben, werte.held_leben)
	if leben <= 0.0:
		_sterben()
	return true


func heilen(menge: float) -> void:
	if zustand == Zustand.TOT:
		return
	leben = minf(werte.held_leben, leben + menge)
	leben_geaendert.emit(leben, werte.held_leben)


func _sterben() -> void:
	zustand = Zustand.TOT
	_ladering.visible = false
	if figur == null:
		_material.albedo_color = Color(0.12, 0.12, 0.14)
		rotation_degrees.x = -75.0
	else:
		# Den Sturz zeigt der Clip der Rolle tod.
		_material.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
	gestorben.emit()


func _physics_process(delta: float) -> void:
	_zeit += delta
	_unverwundbar = maxf(0.0, _unverwundbar - delta)
	_stoss_wartet = maxf(0.0, _stoss_wartet - delta)
	_ausweichen_wartet = maxf(0.0, _ausweichen_wartet - delta)
	_kette_offen = maxf(0.0, _kette_offen - delta)
	stoss_bereitschaft = 1.0 - _stoss_wartet / werte.stoss_abklingzeit
	_blitz = maxf(0.0, _blitz - delta)
	_treffer_rest = maxf(0.0, _treffer_rest - delta) if zustand == Zustand.FREI else 0.0
	_aktualisiere_aussehen()
	if zustand == Zustand.TOT:
		_spiele_rolle()
		return

	var eingabe := Input.get_vector("links", "rechts", "hoch", "runter")
	var richtung := Vector3(eingabe.x, 0.0, eingabe.y)
	_laufrichtung = richtung.normalized() if richtung.length() > 0.1 else Vector3.ZERO
	var tempo: float = werte.held_tempo

	match zustand:
		Zustand.FREI:
			_ziele()
			_pruefe_neue_aktion(richtung)
		Zustand.SCHLAG:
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
	_spiele_rolle()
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
	elif Input.is_action_just_pressed("stoss") and _stoss_wartet <= 0.0:
		_stoss_ausfuehren()
	elif Input.is_action_just_pressed("angriff_leicht"):
		_schlag_beginnen(_schlag_nr if _kette_offen > 0.0 else 0)
	elif Input.is_action_just_pressed("angriff_schwer"):
		zustand = Zustand.LADEN
		_zeit = 0.0
		_ladung = 0.0
		_ladering.visible = true


func _schlag_beginnen(nummer: int) -> void:
	zustand = Zustand.SCHLAG
	_zeit = 0.0
	_schlag_nr = nummer
	_getroffen = false
	_naechster_vorgemerkt = false
	_ziele()
	_rueckstoss = blick * werte.schlag_vorschritt
	probe.geraeusche.spiele("schlag", 1.0 + 0.08 * nummer)


func _schlag_fortsetzen(richtung: Vector3) -> void:
	var ausholen: float = werte.schlag_ausholen[_schlag_nr]
	var nachlauf: float = werte.schlag_nachlauf[_schlag_nr]
	# Abwechselnd von rechts und von links, der Abschluss weit ausholend.
	var halber_winkel: float = werte.schlag_winkel[_schlag_nr] * 0.5
	var von: float = halber_winkel if _schlag_nr != 1 else -halber_winkel
	var fortschritt: float = clampf(_zeit / (ausholen + 0.05), 0.0, 1.0)
	_schwinge(lerpf(von, -von, ease(fortschritt, 0.4)))

	if Input.is_action_just_pressed("angriff_leicht"):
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
		if _naechster_vorgemerkt and naechste != 0:
			_schlag_beginnen(naechste)
		else:
			zustand = Zustand.FREI
			_schlag_nr = naechste
			_kette_offen = werte.schlag_kettenfenster if naechste != 0 else 0.0


func _schlag_treffen() -> void:
	var nr: int = _schlag_nr
	var abschluss: bool = nr == werte.schlag_schaden.size() - 1
	var farbe := Color(1.0, 0.85, 0.6, 0.55) if not abschluss else Color(1.0, 0.6, 0.3, 0.7)
	probe.zeige_bogen(position, blick, werte.schlag_reichweite[nr], werte.schlag_winkel[nr], farbe)
	var treffer: int = probe.treffe_im_bogen(position, blick, werte.schlag_reichweite[nr], werte.schlag_winkel[nr],
			werte.schlag_schaden[nr], werte.schlag_rueckstoss[nr], werte.schlag_wucht[nr])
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
		if treffer > 0:
			probe.trefferstopp(lerpf(werte.trefferstopp_schwer_min, werte.trefferstopp_schwer_max, _ladung))
			probe.wackeln(werte.wackeln_schwer * (0.5 + 0.5 * _ladung))
			probe.geraeusche.spiele("schwer", 0.85)
	if _zeit >= werte.schwer_ausholen + werte.schwer_nachlauf:
		zustand = Zustand.FREI
		_schlag_nr = 0


func _stoss_ausfuehren() -> void:
	zustand = Zustand.STOSS
	_zeit = 0.0
	_stoss_wartet = werte.stoss_abklingzeit
	probe.zeige_ring(position, werte.stoss_radius, Color(0.75, 0.2, 1.0, 0.8))
	probe.treffe_im_umkreis(position, werte.stoss_radius, werte.stoss_schaden, werte.stoss_rueckstoss, werte.stoss_wucht)
	probe.trefferstopp(werte.trefferstopp_stoss)
	probe.wackeln(werte.wackeln_stoss)
	probe.geraeusche.spiele("schwer", 0.6, 2.0)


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
		_material.albedo_color = Color(effekt, effekt.a * DECKKRAFT_FIGUR)
