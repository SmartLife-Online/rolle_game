class_name Geraeusche
extends Node
## Geräusche der Kampf-Probe und ihrer Einsätze.
##
## Ohne eigene Dateien werden die Geräusche beim Start im Code erzeugt.
## So gibt es keine Lizenzfrage, bis echte Geräusche (etwa CC0 von Kenney)
## über KampfWerte.geraeusch_dateien eingebunden sind.

const ABTASTRATE: int = 22050
const SPIELER_ANZAHL: int = 12
const WIRKEN: Array[String] = ["zauber_wirken", "zauber_wirken_2", "zauber_wirken_3"]

var tiefe: Hoellenklang
var _klaenge: Dictionary[String, AudioStream] = {}
var _spieler: Array[AudioStreamPlayer] = []
var _naechster: int = 0
var _werte: KampfWerte
var _rng: RandomNumberGenerator
var _klang_rng := RandomNumberGenerator.new()
var _naechste_stimme: int = 0
var _klang_schritt: int = -1
var _spieler_im_schritt: Dictionary[String, AudioStreamPlayer] = {}


func _init(werte: KampfWerte, rng: RandomNumberGenerator) -> void:
	_werte = werte
	_rng = rng
	_klang_rng.seed = rng.seed
	_naechste_stimme = _klang_rng.randi_range(0, WIRKEN.size() - 1)
	name = "Geraeusche"


func _ready() -> void:
	# Platzhalter dürfen dieselben Proben verwenden. Jeder Klang bekommt
	# einen eigenen Stream, damit er auch ohne Dateien eindeutig bleibt.
	var proben: Dictionary[String, PackedFloat32Array] = {
		"schlag": _erzeuge_schlag(),
		"treffer": _erzeuge_treffer(),
		"schwer": _erzeuge_schwer(),
		"schild": _erzeuge_schild(),
		"ausweichen": _erzeuge_ausweichen(),
		"ankuendigung": _erzeuge_ankuendigung(),
		"zauber_entladen": _erzeuge_zauber_entladen(),
		"zauber_abbruch": _erzeuge_zauber_abbruch(),
	}
	var wirken := _erzeuge_zauber_wirken(maxf(0.1, _werte.hexer_wirkzeit) * Gegner.WIRKEN_TON_BIS)
	for stimme: String in WIRKEN:
		proben[stimme] = wirken
	proben["zauber_einschlag"] = proben["schwer"]
	proben["imp_hieb"] = proben["schlag"]
	proben["imp_tod"] = proben["schwer"]
	proben["hexer_abprall"] = proben["treffer"]
	proben["hexer_hieb"] = proben["schlag"]
	proben["hexer_schmerz"] = proben["ankuendigung"]
	proben["hexer_tod"] = proben["schwer"]
	for name_klang: String in proben:
		var pfad: String = _werte.geraeusch_dateien.get(name_klang, "")
		if not pfad.is_empty():
			var datei: AudioStream = load(pfad) as AudioStream
			if datei != null:
				_klaenge[name_klang] = datei
				continue
			push_error("Geräusch '%s' nicht ladbar: %s. Es bleibt der Platzhalter." % [name_klang, pfad])
		_klaenge[name_klang] = _als_wav(proben[name_klang])
	for unbekannt: String in _werte.geraeusch_dateien:
		if not proben.has(unbekannt):
			push_error("Unbekanntes Geräusch in KampfWerte.geraeusch_dateien: %s" % unbekannt)
	for i in SPIELER_ANZAHL:
		var spieler := AudioStreamPlayer.new()
		add_child(spieler)
		_spieler.append(spieler)


## Spielt ein Geräusch mit leicht zufälliger Tonhöhe, damit Wiederholungen
## nicht mechanisch klingen.
func spiele(name_klang: String, tonhoehe: float = 1.0, lauter_db: float = 0.0,
		in_hoelle: String = "", ort: Vector3 = Vector3.INF) -> void:
	var klang: AudioStream = _klaenge.get(name_klang)
	if klang == null:
		push_error("Unbekanntes Geräusch: %s" % name_klang)
		return
	# Neue Akzente dürfen die Würfe für Gegner und Wellen nicht verschieben.
	var zusatz: bool = name_klang.begins_with("hexer_") or name_klang.begins_with("imp_")
	var zufall: RandomNumberGenerator = _klang_rng if zusatz or name_klang == "schild" else _rng
	var tempo: float = tonhoehe * zufall.randf_range(0.94, 1.06)
	# Die alte Zufallsziehung bleibt auch für eine ersetzte Stimme zwingend.
	if tiefe != null and not in_hoelle.is_empty() and tiefe.spiele(in_hoelle, ort):
		return
	var pegel: float = _werte.lautstaerke_db + lauter_db
	if tiefe != null:
		pegel += tiefe.mischpegel(name_klang)
	var spieler: AudioStreamPlayer = _spieler[_naechster]
	# Gleiche Effekte im selben Schritt nur einmal mit dem höchsten Pegel
	# spielen. Den Zufall oben trotzdem je Ereignis ziehen.
	if zusatz or name_klang.begins_with("zauber_"):
		var schritt: int = Engine.get_physics_frames()
		if schritt != _klang_schritt:
			_spieler_im_schritt.clear()
			_klang_schritt = schritt
		var bisher: AudioStreamPlayer = _spieler_im_schritt.get(name_klang)
		# Bei vielen Treffern kann der Spieler inzwischen neu belegt sein.
		if bisher != null and bisher.stream == klang:
			bisher.volume_db = maxf(bisher.volume_db, pegel)
			return
		_spieler_im_schritt[name_klang] = spieler
	_naechster = (_naechster + 1) % _spieler.size()
	if tiefe != null:
		spieler.bus = tiefe.bus
	spieler.stream = klang
	spieler.pitch_scale = tempo
	spieler.volume_db = pegel
	spieler.play()


## Eine neue Bodenwarnung kann noch in den Ausklang eines Strahls fallen.
## Der nächste Aufruf von spiele() setzt den Pegel jeder Stimme neu.
func strahl_zuruecknehmen() -> void:
	for p: AudioStreamPlayer in _spieler:
		if p.playing and p.stream in [_klaenge["zauber_entladen"],
				_klaenge["zauber_einschlag"], _klaenge["hexer_abprall"]]:
			p.volume_db = minf(p.volume_db, _werte.lautstaerke_db - Hoellenklang.STRAHL_SENKUNG)


## Zusätzliche Rückmeldungen gibt es nur in der Hölle.
func akzent(ton: String, ort: Vector3 = Vector3.INF) -> void:
	if tiefe != null:
		tiefe.spiele(ton, ort)


## Nur der Hexer selbst kann seine laufende Beschwörung abbrechen. Die Kamera
## sitzt hoch über dem Kampf, daher die Richtung nutzen, ohne mit dem Abstand
## die Warnung leiser und dumpfer zu machen.
func beginne_wirken(spieler: AudioStreamPlayer3D) -> void:
	if tiefe != null:
		spieler.bus = tiefe.bus
	spieler.stream = _klaenge[WIRKEN[_naechste_stimme]]
	_naechste_stimme = (_naechste_stimme + 1) % WIRKEN.size()
	spieler.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	spieler.attenuation_filter_cutoff_hz = 20500.0
	spieler.panning_strength = 1.8
	spieler.play()


func _als_wav(proben: PackedFloat32Array) -> AudioStreamWAV:
	var daten := PackedByteArray()
	daten.resize(proben.size() * 2)
	for i in proben.size():
		daten.encode_s16(i * 2, int(clampf(proben[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = ABTASTRATE
	wav.stereo = false
	wav.data = daten
	return wav


# Rauschen mit festem Seed, damit die Geräusche bei jedem Start gleich klingen.
func _rauschen(anzahl: int, seed_wert: int) -> PackedFloat32Array:
	var zufall := RandomNumberGenerator.new()
	zufall.seed = seed_wert
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	for i in anzahl:
		proben[i] = zufall.randf_range(-1.0, 1.0)
	return proben


## Kurzer Anschlag und unterschiedlich schnell ausklingende Teiltöne der Platte.
func _erzeuge_schild() -> PackedFloat32Array:
	var proben := _rauschen(roundi(ABTASTRATE * 0.46), 168406)
	for i: int in proben.size():
		var t: float = float(i) / ABTASTRATE
		var anschlag: float = (0.32 * proben[i] + 0.38 * sin(TAU * 205.0 * t)) * exp(-95.0 * t)
		var klang: float = 0.29 * sin(TAU * 864.0 * t) + 0.17 * sin(TAU * 1397.0 * t)
		var rand: float = 0.19 * sin(TAU * 2461.0 * t) + 0.12 * sin(TAU * 3679.0 * t)
		proben[i] = anschlag + klang * exp(-12.0 * t) + rand * exp(-24.0 * t)
	return proben


## Schwung durch die Luft: Rauschen, dessen Klang von hell nach dunkel fällt.
func _erzeuge_schlag() -> PackedFloat32Array:
	var dauer: float = 0.16
	var anzahl: int = int(dauer * ABTASTRATE)
	var rauschen := _rauschen(anzahl, 11)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var gefiltert: float = 0.0
	for i in anzahl:
		var t: float = float(i) / anzahl
		var filter: float = lerpf(0.55, 0.06, t)
		gefiltert += filter * (rauschen[i] - gefiltert)
		var huelle: float = minf(1.0, t * 12.0) * pow(1.0 - t, 2.0)
		proben[i] = gefiltert * huelle * 0.9
	return proben


## Treffer: kurzer Schlag mit fallendem Ton und einem Klick am Anfang.
func _erzeuge_treffer() -> PackedFloat32Array:
	var dauer: float = 0.14
	var anzahl: int = int(dauer * ABTASTRATE)
	var rauschen := _rauschen(anzahl, 23)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var phase: float = 0.0
	for i in anzahl:
		var sek: float = float(i) / ABTASTRATE
		var frequenz: float = lerpf(190.0, 55.0, minf(1.0, sek / 0.1))
		phase += TAU * frequenz / ABTASTRATE
		var ton: float = sin(phase) * exp(-sek / 0.045)
		var klick: float = rauschen[i] * exp(-sek / 0.008)
		proben[i] = tanh((ton * 0.9 + klick * 0.6) * 1.6) * 0.9
	return proben


## Schwerer Treffer: tiefer, länger und rauer.
func _erzeuge_schwer() -> PackedFloat32Array:
	var dauer: float = 0.38
	var anzahl: int = int(dauer * ABTASTRATE)
	var rauschen := _rauschen(anzahl, 37)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var phase: float = 0.0
	var gefiltert: float = 0.0
	for i in anzahl:
		var sek: float = float(i) / ABTASTRATE
		var frequenz: float = lerpf(130.0, 38.0, minf(1.0, sek / 0.25))
		phase += TAU * frequenz / ABTASTRATE
		gefiltert += 0.12 * (rauschen[i] - gefiltert)
		var ton: float = sin(phase) * exp(-sek / 0.12)
		var knirschen: float = gefiltert * 2.5 * exp(-sek / 0.06)
		proben[i] = tanh((ton + knirschen) * 2.2) * 0.95
	return proben


## Ausweichen: leises Rauschen, das an- und abschwillt.
func _erzeuge_ausweichen() -> PackedFloat32Array:
	var dauer: float = 0.2
	var anzahl: int = int(dauer * ABTASTRATE)
	var rauschen := _rauschen(anzahl, 41)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var hell: float = 0.0
	var dunkel: float = 0.0
	for i in anzahl:
		var t: float = float(i) / anzahl
		hell += 0.35 * (rauschen[i] - hell)
		dunkel += 0.05 * (rauschen[i] - dunkel)
		var band: float = hell - dunkel
		proben[i] = band * sin(PI * t) * 0.8
	return proben


## Ankündigung: steigendes Knurren. Die Gegner spielen es mit eigener Tonhöhe.
func _erzeuge_ankuendigung() -> PackedFloat32Array:
	var dauer: float = 0.4
	var anzahl: int = int(dauer * ABTASTRATE)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var phase: float = 0.0
	for i in anzahl:
		var sek: float = float(i) / ABTASTRATE
		var t: float = sek / dauer
		var frequenz: float = lerpf(95.0, 150.0, t) * (1.0 + 0.04 * sin(TAU * 18.0 * sek))
		phase += frequenz / ABTASTRATE
		var saege: float = 2.0 * (phase - floorf(phase + 0.5))
		var huelle: float = minf(1.0, t * 10.0) * minf(1.0, (1.0 - t) * 6.0)
		proben[i] = tanh(saege * 1.8) * huelle * 0.5
	return proben


## Wirken eines Zaubers: Summen, das über die ganze Dauer steigt, lauter
## wird und schneller bebt.
func _erzeuge_zauber_wirken(dauer: float) -> PackedFloat32Array:
	var anzahl: int = int(dauer * ABTASTRATE)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var phase: float = 0.0
	var beben: float = 0.0
	for i in anzahl:
		var t: float = float(i) / anzahl
		phase += TAU * lerpf(140.0, 420.0, t * t) / ABTASTRATE
		beben += TAU * lerpf(6.0, 22.0, t) / ABTASTRATE
		var ton: float = sin(phase) + 0.4 * sin(phase * 2.01)
		var huelle: float = minf(1.0, t * 20.0) * minf(1.0, (1.0 - t) * 100.0) * lerpf(0.25, 1.0, t)
		proben[i] = ton * huelle * (0.75 + 0.25 * sin(beben)) * 0.35
	return proben


## Entladen eines Zaubers: Knall, dann ein heller Ton, der schnell fällt.
func _erzeuge_zauber_entladen() -> PackedFloat32Array:
	var dauer: float = 0.3
	var anzahl: int = int(dauer * ABTASTRATE)
	var rauschen := _rauschen(anzahl, 53)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var phase: float = 0.0
	for i in anzahl:
		var sek: float = float(i) / ABTASTRATE
		var frequenz: float = lerpf(1500.0, 160.0, minf(1.0, sek / 0.18))
		phase += frequenz / ABTASTRATE
		var saege: float = 2.0 * (phase - floorf(phase + 0.5))
		var ton: float = saege * exp(-sek / 0.09)
		var knall: float = rauschen[i] * exp(-sek / 0.02)
		proben[i] = tanh((ton * 0.8 + knall * 0.7) * 1.5) * 0.8
	return proben


## Abbruch eines Zaubers: Der Ton sackt flatternd ab und zerfällt in Rauschen.
func _erzeuge_zauber_abbruch() -> PackedFloat32Array:
	var dauer: float = 0.4
	var anzahl: int = int(dauer * ABTASTRATE)
	var rauschen := _rauschen(anzahl, 59)
	var proben := PackedFloat32Array()
	proben.resize(anzahl)
	var phase: float = 0.0
	var gefiltert: float = 0.0
	for i in anzahl:
		var sek: float = float(i) / ABTASTRATE
		var t: float = sek / dauer
		phase += TAU * lerpf(420.0, 70.0, t) / ABTASTRATE
		gefiltert += lerpf(0.5, 0.05, t) * (rauschen[i] - gefiltert)
		var ton: float = sin(phase) * (1.0 - t) * (0.6 + 0.4 * sin(TAU * 30.0 * sek))
		proben[i] = (ton * 0.5 + gefiltert * 0.9 * sin(PI * t)) * minf(1.0, t * 40.0)
	return proben
