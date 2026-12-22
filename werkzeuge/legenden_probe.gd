extends SceneTree
## Vorbereiteter Stand für die Abnahme von Teil 4d (T101): derselbe bedrohte Ort
## mit und ohne Legende. Das Werkzeug spielt eine Welt mit festem Seed ohne
## Handlungen des Spielers so lange, bis vor einer Linie ein Sturm am nächsten
## Tag sicher ist, und sichert dann zwei Spielstände. Sie unterscheiden sich nur
## im Ort von Alvar: an der bedrohten Linie oder am Thron. Der Sturm kommt in
## beiden am selben Tag, denn der Fürst entscheidet nach seinem verzögerten
## Lagebild, in dem Alvar noch nicht steht.
##
##   godot --headless --path . --script res://werkzeuge/legenden_probe.gd
##   godot --path . --script res://werkzeuge/legenden_probe.gd -- --spielen mit
##   godot --path . --script res://werkzeuge/legenden_probe.gd -- --spielen ohne
##
## Der erste Aufruf legt beide Stände neu an und ersetzt dabei frühere. Die
## anderen spielen einen davon in der Hauptszene. Der reguläre Spielstand und
## seine Spielzeiten bleiben unberührt: Die Probe sichert in eigene Dateien, ihre
## Weltberichte kommen in einen eigenen Unterordner. Endet mit Code 1, wenn sich
## kein Stand vorbereiten oder sichern lässt, mit 2 bei falschen Argumenten.

const PFADE: Dictionary[String, String] = {
	"mit": "user://legenden_probe_mit.spielstand",
	"ohne": "user://legenden_probe_ohne.spielstand",
}
const ZWISCHENSTAND: String = "user://legenden_probe_zwischen.spielstand"
const MESSORDNER: String = "spielzeiten_legenden_probe"
const SEED: int = 4101
## Frühester und spätester Spieltag, an dem der vorbereitete Stand beginnen darf.
const ERSTER_TAG: int = 4
const LETZTER_TAG: int = 60


## Ergebnis der Vorbereitung. Bei Erfolg ist `fehler` leer, `mit` und `ohne` sind
## die Welten am Abend vor dem Sturm, `tag` ist der erste Spieltag des Stands.
class Probe:
	var fehler: String = ""
	var tag: int = 0
	var ort: String = ""
	var mit: Welt
	var ohne: Welt


func _initialize() -> void:
	var argumente: PackedStringArray = OS.get_cmdline_user_args()
	if argumente.is_empty():
		quit(_bereite_vor())
	elif argumente.size() == 2 and argumente[0] == "--spielen" and PFADE.has(argumente[1]):
		_spiele(argumente[1])
	else:
		printerr("Unbekannte Argumente: %s. Erlaubt: keine oder --spielen mit|ohne." % " ".join(argumente))
		quit(2)


func _bereite_vor() -> int:
	var probe: Probe = erzeuge()
	if probe.fehler.is_empty():
		probe.fehler = sichere(probe)
	if not probe.fehler.is_empty():
		printerr(probe.fehler)
		return 1
	print("Welt mit Seed %d, Spieltag %d: Vor %s sammelt sich ein Heer, der Sturm kommt mit „Tag beenden“." % [
			SEED, probe.tag, probe.ort])
	for variante: String in PFADE:
		print("  %s Legende: %s" % [variante, ProjectSettings.globalize_path(PFADE[variante])])
	return 0


func _spiele(variante: String) -> void:
	var pfad: String = PFADE[variante]
	if not FileAccess.file_exists(pfad):
		printerr("Spielstand %s fehlt. Zuerst ohne Argumente aufrufen." % ProjectSettings.globalize_path(pfad))
		quit(1)
		return
	root.add_child(neues_spiel(pfad))


## Die Hauptszene für einen Stand der Probe, mit eigenen Weltberichten.
static func neues_spiel(pfad: String, messordner: String = MESSORDNER) -> Spiel:
	var spiel: Spiel = (load("res://spiel/spiel.tscn") as PackedScene).instantiate() as Spiel
	spiel.spielstand_pfad = pfad
	spiel.messordner_name = messordner
	spiel.lade_spielstand_beim_start = true
	return spiel


## Sucht den ersten Abend, nach dem an einer Linie ein Sturm sicher ist, mit
## Alvar dort wie ohne ihn, und liefert beide Welten an diesem Abend.
static func erzeuge(seed_wert: int = SEED, zwischen: String = ZWISCHENSTAND) -> Probe:
	var probe := Probe.new()
	var welt := Welt.new(SimWerte.fuer_spiel(), seed_wert, StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)
	if not welt.werte.legenden:
		probe.fehler = "Ohne Legenden (SimWerte.legenden) gibt es nichts vorzubereiten."
		return probe
	while welt.ende.is_empty() and welt.tag + 1 <= LETZTER_TAG:
		if welt.tag + 1 >= ERSTER_TAG:
			for abschnitt in welt.front.abschnitte:
				if abschnitt.gefallen or abschnitt.durchbruch_tage > 0 or abschnitt.sturm_tage > 0:
					continue
				var fehler: String = _pruefe_sturm(welt, abschnitt.nummer, zwischen)
				if fehler == "kein Sturm":
					continue
				if not fehler.is_empty():
					probe.fehler = fehler
					return probe
				probe.mit = _kopie(welt, abschnitt.ort, zwischen)
				probe.ohne = _kopie(welt, SimWerte.BASIS, zwischen)
				if probe.mit == null or probe.ohne == null:
					probe.fehler = "Die Welt lässt sich nicht in %s sichern oder laden." % zwischen
					return probe
				probe.tag = welt.tag + 1
				probe.ort = abschnitt.ort
				_entferne(zwischen)
				return probe
		var fehler: String = welt.beende_tag()
		if not fehler.is_empty():
			probe.fehler = "Tag %d lässt sich nicht beenden: %s" % [welt.tag + 1, fehler]
			return probe
	_entferne(zwischen)
	probe.fehler = "Welt mit Seed %d: bis Spieltag %d kein Sturm, der mit und ohne Alvar gleich kommt." % [seed_wert, LETZTER_TAG]
	return probe


## Sichert beide Welten der Probe und ersetzt dabei frühere Stände der Probe.
static func sichere(probe: Probe, pfade: Dictionary[String, String] = PFADE) -> String:
	for variante: String in pfade:
		_entferne(pfade[variante])
		var fehler: String = Spielstand.speichere(probe.mit if variante == "mit" else probe.ohne, pfade[variante])
		if not fehler.is_empty():
			return fehler
	return ""


## Leer, wenn am nächsten Tag an diesem Abschnitt in beiden Fassungen ein Sturm
## einen Durchbruch öffnet und nur Alvar an der Linie ihn abfängt. "kein Sturm",
## wenn das nicht so kommt, sonst der Fehler.
static func _pruefe_sturm(welt: Welt, nummer: int, zwischen: String) -> String:
	var ort: String = welt.front.abschnitte[nummer].ort
	var mit: Welt = _kopie(welt, ort, zwischen)
	var ohne: Welt = _kopie(welt, SimWerte.BASIS, zwischen)
	if mit == null or ohne == null:
		return "Die Welt lässt sich nicht in %s sichern oder laden." % zwischen
	for probe: Welt in [mit, ohne]:
		var fehler: String = probe.beende_tag()
		if not fehler.is_empty():
			return "Tag %d lässt sich nicht beenden: %s" % [welt.tag + 1, fehler]
		var abschnitt: Front.Abschnitt = probe.front.abschnitte[nummer]
		if abschnitt.gefallen or abschnitt.sturm_tage == 0 or abschnitt.durchbruch_tage == 0:
			return "kein Sturm"
	var geschuetzt: bool = mit.front.legende.schutztage > 0 and _gemeldet(mit, "legendenschutz", ort)
	if not geschuetzt or _gemeldet(ohne, "legendenschutz", ort) or ohne.front.abschnitte[nummer].ursachen["durchbrueche"] <= 0.0:
		return "kein Sturm"
	return ""


## Eine Kopie der Welt über den Spielstand, mit befreitem Alvar an `ort`.
static func _kopie(welt: Welt, ort: String, zwischen: String) -> Welt:
	_entferne(zwischen)
	var fehler: String = Spielstand.speichere(welt, zwischen)
	if not fehler.is_empty():
		push_error(fehler)
		return null
	var geladen: Spielstand.Geladen = Spielstand.lade(zwischen, SimWerte.fuer_spiel())
	if not geladen.fehler.is_empty():
		push_error(geladen.fehler)
		return null
	var kopie: Welt = geladen.welt
	kopie.front.legende.ankommen(ort)
	kopie.front.legendenfunde = 1
	return kopie


static func _gemeldet(welt: Welt, art: String, ort: String) -> bool:
	for ereignis in welt.bericht:
		if ereignis["art"] == art and ereignis["ort"] == ort and ereignis["tag"] == welt.tag:
			return true
	return false


static func _entferne(pfad: String) -> void:
	for datei: String in [pfad, pfad + ".neu"]:
		if FileAccess.file_exists(datei):
			DirAccess.remove_absolute(datei)
