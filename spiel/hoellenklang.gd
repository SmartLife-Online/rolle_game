class_name Hoellenklang
extends Node
## Nur während eines Hölleneinsatzes. Kurze Stimmen klingen unabhängig vom
## Gegner aus. Schleifen und Partitur überleben den Umbau des Raums.

const PFAD: String = "res://assets/geraeusche/tiefen/"
const MUSIK: Array[String] = ["abstieg", "kampf", "gefahr", "ritual"]
const CODA: Array[String] = ["alvar", "heimkehr", "gefallen"]
const UMGEBUNG: Array[String] = ["zug", "feuer"]
const PEGEL: Dictionary[String, float] = {
	"schritt1": -13, "schritt2": -13, "schritt3": -13, "schritt4": -13, "rolle": -5,
	"hieb1": -4, "hieb2": -4, "abschluss": -3, "schwer": -2, "konter": -1,
	"schnitt1": -2, "schnitt2": -2, "wucht": 0, "laden": -10, "geladen": -5, "absetzen": -11,
	"block": -3, "parade": -1, "stoss": -2, "kreis": -4, "kreis_treffer": -2, "bastion": -4,
	"erlischt": -10, "lanze": -3, "brand": -4, "schaden1": -3, "schaden2": -3, "heilung": -10, "tod": -2,
	"sprungwarnung": -4, "absprung": -7, "landung": -11,
	"basalt1": -7, "basalt2": -7, "schwinge": -8, "brecher_hieb": -5, "waechter_hieb": -5,
	"brecher_warnung": -1, "waechter_warnung": -1, "brecher_schlag": -1, "waechter_schlag": -1,
	"kniefall": -4, "zerfall": -2, "waechter_tod": -2, "verstaerkung": -4, "eintritt": -11, "welle": -6,
	"ketten": -16, "rieseln": -17, "grollen": -15, "tor_auf": -7, "tor_zu": -6, "schwelle": -9,
	"energie": -9, "erz": -9, "gewoehnlich": -9, "selten": -7, "aussergewoehnlich": -6,
	"fesseln": -6, "befreit": -7, "offizier": -7, "glut_fehlt": -9,
	"beginn": -4, "im_kreis": -9, "verlassen": -6, "fortschritt": -8, "vollendet": -4, "rueckruf": -3,
	"zug": -24, "feuer": -15, "abstieg": -14, "kampf": -12, "gefahr": -11, "ritual": -10,
	"alvar": -6, "heimkehr": -6, "gefallen": -7,
}
const VARIANTEN: Dictionary[String, int] = {"schritt": 4, "basalt": 2, "schnitt": 2, "schaden": 2}
const FERN: Array[String] = ["ketten", "rieseln", "grollen"]
const PRIORITAET: Array[String] = ["brecher_warnung", "waechter_warnung", "sprungwarnung",
		"parade", "block", "konter", "verstaerkung", "tod", "vollendet", "rueckruf"]
const MAX_STIMMEN: int = 24
const STRAHL_SENKUNG: float = 10.0

var bus: StringName
var _spiel: HoellenEinsatz
var _zufall := RandomNumberGenerator.new()
var _raumzufall := RandomNumberGenerator.new()
var _dateien: Dictionary[String, AudioStream] = {}
var _letzte: Dictionary[String, int] = {}
var _sperre: Dictionary[String, float] = {}
var _stimmen := Node.new()
var _ausklang: Array[AudioStreamPlayer] = []
var _sterberuf_bis: float = -1.0
var _strahl_db: float = 0.0
var _bodenwarnung_bis: float = 0.0
var _laden: AudioStreamPlayer
var _titel: Dictionary[String, AudioStreamPlayer] = {}
var _zug: AudioStreamPlayer
var _feuer: AudioStreamPlayer3D
var _zeit: float = 0.0
var _ferne: float = 0.0
var _gefahr_bis: float = 0.0
var _akzent_bis: float = 0.0
var _warnung_bis: float = 0.0
var _im_kreis: bool = false
var _viertel: int = 0
var _welle: int = 0
var _fuesse: Dictionary[int, int] = {}
var _ende: bool = false


func _init(spiel: HoellenEinsatz) -> void:
	_spiel = spiel
	_zufall.seed = spiel.rng.seed
	_raumzufall.seed = spiel.rng.seed ^ 85731


func _ready() -> void:
	# Ein eigener Ausgang begrenzt nur diesen Einsatz. Bei gleichzeitig
	# geladenen Szenen darf kein fremder Bus geändert oder entfernt werden.
	bus = StringName("Hoelle_%d" % get_instance_id())
	var index: int = AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(index, bus)
	var begrenzer := AudioEffectHardLimiter.new()
	begrenzer.ceiling_db = -1.6
	AudioServer.add_bus_effect(index, begrenzer)
	add_child(_stimmen)
	var fehlend: PackedStringArray = []
	for ton: String in PEGEL:
		var pfad: String = PFAD + ton + (".ogg" if ton in MUSIK or ton in CODA else ".wav")
		var quelle: AudioStream = load(pfad) as AudioStream if ResourceLoader.exists(pfad) else null
		if quelle == null:
			fehlend.append(pfad)
			continue
		_dateien[ton] = quelle
		if ton in MUSIK:
			(quelle as AudioStreamOggVorbis).loop = true
			_titel[ton] = _spieler(ton)
		if ton in UMGEBUNG:
			var wav := quelle as AudioStreamWAV
			wav.loop_end = roundi(wav.get_length() * wav.mix_rate)
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	if not fehlend.is_empty():
		push_warning("Höllenklang unvollständig, Kampf mit Ersatzklängen. Fehlend: " + ", ".join(fehlend))
	if _dateien.has("zug"):
		_zug = _spieler("zug")
		_zug.play()
	if _dateien.has("feuer"):
		_feuer = _ortsklang(_dateien["feuer"], Vector3.ZERO, self)
		_feuer.volume_db = -80
		_feuer.play()
	_ferne = _raumzufall.randf_range(3.0, 7.0)
	_spiel.held.glut_fehlt.connect(func(_kosten: float) -> void: spiele("glut_fehlt"))


func _exit_tree() -> void:
	# Die Basis reagiert sofort auf Weiter. Der letzte Ton darf seinen
	# Bogen noch beenden, auch wenn der Einsatz bereits entfernt wird.
	for p: AudioStreamPlayer in _ausklang:
		if is_instance_valid(p) and p.is_inside_tree() and p.playing:
			p.bus = &"Master"
			var blende := p.create_tween().set_ignore_time_scale(true)
			blende.tween_property(p, "volume_linear", 0.0, 0.24)
			blende.tween_callback(p.queue_free)
	var index: int = AudioServer.get_bus_index(bus)
	if index > 0:
		AudioServer.remove_bus(index)


func _spieler(ton: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _dateien[ton]
	p.bus = bus
	p.volume_db = -80.0
	add_child(p)
	return p


func _ortsklang(quelle: AudioStream, ort: Vector3, eltern: Node) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.bus = bus
	p.stream = quelle
	p.position = ort
	# Die hohe Spielkamera gibt nur die Richtung vor. Abstand zum Helden
	# bestimmt den Pegel, auch bei einer Kamerafahrt über die Schwelle.
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	p.attenuation_filter_cutoff_hz = 20000.0
	p.panning_strength = 2.15
	eltern.add_child(p)
	return p


func _pegel(ton: String) -> float:
	var db: float = _spiel.werte.lautstaerke_db + PEGEL[ton]
	if _zeit < _sterberuf_bis:
		match ton:
			"tor_auf", "fesseln": return db - 14.0
			"heilung": return db - 6.0
			"befreit": return db - 5.0
			"offizier": return db - 3.0
	return db


## Der letzte Ruf hat Vorrang vor den gleichzeitig frei werdenden Toren.
## Bei überlappenden Warnungen weichen Strahl und Kontakt gemeinsam zurück.
## Der Hexer hat sich vor der Entladung aus der Gruppe der Rufenden entfernt.
func mischpegel(ton: String) -> float:
	if ton in ["imp_tod", "hexer_tod"]:
		_sterberuf_bis = _zeit + 0.85
	if ton == "zauber_entladen":
		var anderer_ruf: bool = get_tree().has_group(Gegner.GRUPPE_WIRKEN)
		_strahl_db = 0.0
		if _zeit < _bodenwarnung_bis:
			_strahl_db = -STRAHL_SENKUNG
		elif _stimmen.get_child_count() >= 5 or (anderer_ruf and _zeit < _warnung_bis):
			_strahl_db = -8.0
		elif anderer_ruf or _zeit < _warnung_bis:
			_strahl_db = -4.5
	if ton in ["zauber_entladen", "zauber_einschlag", "hexer_abprall"]:
		return _strahl_db
	return 0.0


func _variante(ton: String) -> String:
	if not VARIANTEN.has(ton):
		return ton
	var n: int = VARIANTEN[ton]
	var i: int = _zufall.randi_range(1, n)
	if _letzte.has(ton) and _letzte[ton] == i:
		i = i % n + 1
	_letzte[ton] = i
	return ton + str(i)


## true bedeutet auch bewusst gebündelte Stimmen. Nur bei fehlender
## Quelldatei darf das bisherige Kampfgeräusch einspringen.
func spiele(ereignis: String, ort: Vector3 = Vector3.INF) -> bool:
	var ton: String = _variante(ereignis)
	if not PEGEL.has(ton):
		push_error("Unbekannter Höllenklang: " + ton)
		return false
	if not _dateien.has(ton):
		return false
	if _ende and ton not in ["tod", "vollendet", "rueckruf", "heimkehr", "gefallen"]:
		return true
	if _zeit < _sperre.get(ereignis, -1.0):
		return true
	var wichtig: bool = ton in PRIORITAET or ton in CODA
	if _stimmen.get_child_count() >= (MAX_STIMMEN if wichtig else MAX_STIMMEN - 6):
		return true
	var abstand: float = 0.055
	match ereignis:
		"basalt", "schwinge", "eintritt", "landung", "schritt": abstand = 0.115
		"glut_fehlt", "heilung": abstand = 0.38
		"brecher_schlag", "waechter_schlag", "zerfall": abstand = 0.095
		"sprungwarnung", "brecher_warnung", "waechter_warnung": abstand = 0.032
	_sperre[ereignis] = _zeit + abstand
	if wichtig:
		_warnung_bis = _zeit + 0.58
	if ton in ["brecher_warnung", "waechter_warnung", "verstaerkung", "welle"]:
		_bodenwarnung_bis = _zeit + 1.1
		_spiel.geraeusche.strahl_zuruecknehmen()
	var tempo: float = 1.0
	if ton == "laden":
		tempo = 0.9 / maxf(0.1, _spiel.werte.schwer_ladezeit)
	elif ton not in CODA and ton not in ["tor_auf", "tor_zu", "kniefall", "zerfall"]:
		tempo = _zufall.randf_range(0.955, 1.045)
	var pegel: float = _pegel(ton)
	if ort == Vector3.INF:
		var p := AudioStreamPlayer.new()
		p.bus = bus
		p.stream = _dateien[ton]
		p.pitch_scale = tempo
		p.volume_db = pegel
		if _ende:
			get_tree().root.add_child(p)
			_ausklang.append(p)
		else:
			_stimmen.add_child(p)
		p.finished.connect(p.queue_free)
		p.play()
		if ton == "laden":
			_laden = p
	else:
		var p := _ortsklang(_dateien[ton], ort, _stimmen)
		var distanz: float = _spiel.held.position.distance_to(ort)
		p.volume_db = pegel - clampf((distanz - 2.0) * 0.66, 0.0, 2.5 if wichtig else 9.0)
		p.pitch_scale = tempo
		p.finished.connect(p.queue_free)
		p.play()
	return true


func laden_beenden(abbruch: bool) -> void:
	if is_instance_valid(_laden):
		var blende := _laden.create_tween().set_ignore_time_scale(true)
		blende.tween_property(_laden, "volume_db", -72.0, 0.09)
		blende.tween_callback(_laden.queue_free)
		_laden = null
	if abbruch:
		spiele("absetzen")


func spaeter(ton: String, nach: float, ort: Vector3 = Vector3.INF) -> void:
	var warten := create_tween().set_ignore_time_scale(true)
	warten.tween_interval(nach)
	warten.tween_callback(spiele.bind(ton, ort))


func verstaerkung() -> void:
	_gefahr_bis = _zeit + 7.0
	spiele("verstaerkung")


func funde(raum: Raumkarte.Raum) -> void:
	# Die Ketten lösen sich beim Verschwinden der Figuren. Die Funde
	# folgen der Notiz, die erst nach dem Zerfall sichtbar wird.
	var ruf: bool = _zeit < _sterberuf_bis
	if raum.gefangene > 0 or raum.offizier or not raum.legende.is_empty():
		spiele("fesseln")
	if raum.gefangene > 0:
		spaeter("befreit", 0.46 if ruf else 0.18)
	if raum.offizier:
		spaeter("offizier", 0.71 if ruf else 0.38)
	if not raum.legende.is_empty():
		_akzent_bis = _zeit + (11.0 if ruf else 10.6)
		spaeter("alvar", 0.92 if ruf else 0.48)
	spaeter("energie", 0.81 if ruf else 0.68)
	if raum.erz > 0:
		spaeter("erz", 0.98 if ruf else 0.88)
	if not raum.gegenstand.is_empty():
		spaeter(raum.gegenstand["seltenheit"], 1.17 if ruf else 1.09)


func ritual() -> void:
	if _spiel.halte_welle > _welle:
		_welle = _spiel.halte_welle
		spiele("welle")
	var innen: bool = _spiel.haelt_kreis()
	if innen != _im_kreis:
		_im_kreis = innen
		spiele("im_kreis" if innen else "verlassen")
	var viertel := floori(4.0 * _spiel.gehalten / _spiel.halte_dauer)
	if viertel > _viertel and viertel < 4:
		_viertel = viertel
		spiele("fortschritt")


func ergebnis(erfolg: bool, rueckruf: bool) -> void:
	_ende = true
	laden_beenden(false)
	if rueckruf:
		spiele("rueckruf")
	elif erfolg:
		spiele("vollendet")
		spaeter("heimkehr", 0.58)
	elif _spiel.held.zustand == Held.Zustand.TOT:
		spiele("tod")
		spaeter("gefallen", 0.49)


func _musikziel() -> String:
	if _ende:
		return ""
	if _spiel.phase == HoellenEinsatz.Phase.RITUAL:
		return "ritual"
	if _spiel.phase == HoellenEinsatz.Phase.FREI or _zeit < 1.3:
		return "abstieg"
	if _spiel.gegner.size() >= 6 or _spiel.held.leben < _spiel.werte.held_leben * 0.29:
		_gefahr_bis = _zeit + 3.8
	for g: Gegner in _spiel.gegner:
		if g.art == Gegner.Art.GLUTWAECHTER and g.ist_aktiv():
			_gefahr_bis = _zeit + 3.8
	return "gefahr" if _zeit < _gefahr_bis else "kampf"


func _process(_delta: float) -> void:
	var echt: float = KampfProbe.bildzeit
	_zeit += echt
	var ziel: String = _musikziel()
	var senkung: float = -14.0 if _zeit < _akzent_bis else 0.0
	if _zeit < _warnung_bis or get_tree().has_group(Gegner.GRUPPE_WIRKEN):
		senkung -= 3.5
	for titel: String in _titel:
		var p: AudioStreamPlayer = _titel[titel]
		if titel == ziel:
			if p.stream_paused:
				p.stream_paused = false
			elif not p.playing:
				p.play()
		elif not p.playing or p.stream_paused:
			continue
		var laut: float = db_to_linear(_pegel(titel))
		var soll: float = laut * db_to_linear(senkung) if ziel == titel else 0.0
		var dauer: float = 1.7 if not _ende else 0.91
		if soll > 0 and soll < p.volume_linear:
			dauer = 0.59
		p.volume_linear = maxf(0.00001, move_toward(p.volume_linear, soll, echt * laut / dauer))
		if titel != ziel and p.volume_linear <= 0.00002:
			p.stream_paused = true
	_umgebung(echt)


func _umgebung(echt: float) -> void:
	var ort: Vector3 = _spiel.held.position
	var x: float = _spiel.werte.arena_breite * 0.5 - 0.8
	var z: float = _spiel.werte.arena_tiefe * 0.5 - 0.8
	var ecke := Vector3(x if ort.x > 0 else -x, 0, z if ort.z > 0 else -z)
	if _zug != null:
		var wind: float = 0.0 if _ende else db_to_linear(_pegel("zug"))
		_zug.volume_linear = maxf(0.00001, move_toward(_zug.volume_linear, wind, echt * 0.034))
		if _ende and _zug.volume_linear < 0.00002:
			_zug.stop()
	if _feuer != null:
		# Vier Schalen, eine Stimme. In der Raummitte sind beide Seiten gleich laut.
		var richtung := Vector3(clampf(ort.x / x, -1, 1) * x, 0.5, clampf(ort.z / z, -1, 1) * z)
		_feuer.position = _feuer.position.lerp(richtung, minf(1.0, echt * 5.0))
		var staerke: float = db_to_linear(_pegel("feuer") - minf(11.0, ort.distance_to(ecke)))
		_feuer.volume_linear = maxf(0.00001, move_toward(_feuer.volume_linear, 0.0 if _ende else staerke, echt * 0.11))
		if _ende and _feuer.volume_linear < 0.00002:
			_feuer.stop()
	if _ende or _zeit < _ferne:
		return
	_ferne = _zeit + _raumzufall.randf_range(7.5, 16.0)
	var ton: String = FERN[_raumzufall.randi_range(0, FERN.size() - 1)]
	spiele(ton, Vector3(x if _raumzufall.randf() > 0.5 else -x, 1.2, z * _raumzufall.randf_range(-1, 1)))


## Die Fußhöhe am Ende der Schwungphase zählt. Kein eigener Lauftakt,
## auch wenn Cliptempo, Rückstoß oder Trefferstopp die Bewegung verändern.
func _physics_process(_delta: float) -> void:
	if _ende:
		return
	var h: Held = _spiel.held
	if h._exemplar != null and h.rolle() in ["laufen", "blocken"] and h.get_real_velocity().length() > 0.45:
		_schritt(h._exemplar.skelett, "schritt", 0.16, Vector3.INF)
	for g: Gegner in _spiel.gegner:
		if g.art not in [Gegner.Art.BRECHER, Gegner.Art.GLUTWAECHTER] or g.figur == null or g.rolle() != "laufen":
			continue
		if g.art == Gegner.Art.BRECHER:
			_schritt(g.figur.skelett, "basalt", 0.19, g.position)
		else:
			_schritt(g.figur.skelett, "schwinge", 0.25, g.position)


func _schritt(skelett: Skeleton3D, ton: String, boden: float, ort: Vector3) -> void:
	var id := skelett.get_instance_id()
	var oben: int = _fuesse.get(id, 0)
	if not _fuesse.has(id):
		skelett.tree_exiting.connect(func() -> void: _fuesse.erase(id), CONNECT_ONE_SHOT)
	for i: int in 2:
		var k: int = skelett.find_bone("LeftFoot" if i == 0 else "RightFoot")
		if k < 0:
			continue
		var y: float = (skelett.global_transform * skelett.get_bone_global_pose(k)).origin.y
		var bit: int = 1 << i
		if y > boden + 0.038:
			oben |= bit
		elif y <= boden and (oben & bit) != 0:
			oben &= ~bit
			spiele(ton, ort)
	_fuesse[id] = oben
