extends SceneTree
## Gemeinsame Grundlage der Tests: zählt Prüfungen und endet mit Exit-Code 1,
## sobald eine fehlschlägt oder ein Skript mit einem Laufzeitfehler abbricht.
## Tests erben hiervon und überschreiben _lauf().

var _pruefungen: int = 0
var _fehler: int = 0
var _laufzeitfehler := Laufzeitfehler.new()


func _initialize() -> void:
	OS.add_logger(_laufzeitfehler)
	_starten.call_deferred()


func _starten() -> void:
	await _lauf()
	var stellen: PackedStringArray = _laufzeitfehler.stellen()
	print("%d Prüfungen, %d Fehler" % [_pruefungen, _fehler])
	for stelle: String in stellen:
		printerr("  ABBRUCH ", stelle)
	if not stellen.is_empty():
		printerr("Fehlgeschlagen: Ein Laufzeitfehler (SCRIPT ERROR) hat mindestens eine Funktion ",
				"vorzeitig beendet. Prüfungen können deshalb fehlen.")
	quit(1 if _fehler > 0 or not stellen.is_empty() else 0)


func _lauf() -> void:
	push_error("_lauf() ist nicht überschrieben")


func pruefe(bedingung: bool, beschreibung: String) -> void:
	_pruefungen += 1
	if bedingung:
		print("  ok      ", beschreibung)
	else:
		_fehler += 1
		printerr("  FEHLER  ", beschreibung)


## Wartet Physikbilder ab. Mit --fixed-fps 60 entspricht das Spielzeit,
## nur ein Trefferstopp dehnt sie kurz.
func warte(sekunden: float) -> void:
	for i in ceili(sekunden * 60.0):
		await physics_frame


## Wartet höchstens `sekunden`, bis die Bedingung gilt, und liefert, ob sie eintrat.
func warte_bis(bedingung: Callable, sekunden: float) -> bool:
	for i in ceili(sekunden * 60.0):
		if bedingung.call():
			return true
		await physics_frame
	return bedingung.call()


## Merkt sich, wo Skripte mit einem Laufzeitfehler abbrechen. Godot beendet dabei
## nur die betroffene Funktion und läuft weiter. Ohne diese Liste gälte ein Test
## als bestanden, dessen restliche Prüfungen nie liefen. Sie erfasst jedes Skript
## im Prozess, auch Spielcode und Funktionen, die _lauf() nur aufruft.
class Laufzeitfehler extends Logger:
	# Godot ruft _log_error() aus dem Thread auf, in dem der Fehler entsteht.
	var _sperre := Mutex.new()
	var _stellen: PackedStringArray = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_SCRIPT:
			return
		var meldung: String = code if rationale.is_empty() else rationale
		var stelle: String = "%s:%d in %s(): %s" % [file, line, function, meldung]
		_sperre.lock()
		# Ein Fehler in _physics_process() wiederholt sich in jedem Bild.
		if not stelle in _stellen:
			_stellen.append(stelle)
		_sperre.unlock()

	func stellen() -> PackedStringArray:
		_sperre.lock()
		var kopie: PackedStringArray = _stellen.duplicate()
		_sperre.unlock()
		return kopie
