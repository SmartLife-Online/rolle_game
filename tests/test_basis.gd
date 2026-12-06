extends SceneTree
## Gemeinsame Grundlage der Tests: zählt Prüfungen und endet mit Exit-Code 1,
## sobald eine fehlschlägt. Tests erben hiervon und überschreiben _lauf().

var _pruefungen: int = 0
var _fehler: int = 0


func _initialize() -> void:
	_starten.call_deferred()


func _starten() -> void:
	await _lauf()
	print("%d Prüfungen, %d Fehler" % [_pruefungen, _fehler])
	quit(1 if _fehler > 0 else 0)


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
