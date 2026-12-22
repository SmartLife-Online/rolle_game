class_name Planvorrat
extends RefCounted
## Rechnet die Baupläne der Nachbarräume im Hintergrund voraus, damit der
## Raumwechsel das Bild nicht anhält. Ein Plan hängt nur von Karte und Platz ab
## und sieht deshalb immer gleich aus, ob vorausberechnet oder nicht.

var _karten_seed: int
var _ausgang_breite: float
var _auftraege: Dictionary[Vector2i, Auftrag] = {}


class Auftrag:
	var plan: Raumplan
	var nummer: int


func _init(karten_seed: int, ausgang_breite: float) -> void:
	_karten_seed = karten_seed
	_ausgang_breite = ausgang_breite


func _notification(was: int) -> void:
	if was == NOTIFICATION_PREDELETE:
		for auftrag: Auftrag in _auftraege.values():
			WorkerThreadPool.wait_for_task_completion(auftrag.nummer)


func hole(raum: Raumkarte.Raum) -> Raumplan:
	if not _auftraege.has(raum.platz):
		return Raumplan.new(raum, _karten_seed, _ausgang_breite)
	var auftrag: Auftrag = _auftraege[raum.platz]
	_auftraege.erase(raum.platz)
	WorkerThreadPool.wait_for_task_completion(auftrag.nummer)
	return auftrag.plan


## Beginnt die Pläne dieser Räume. Andere, nicht mehr erreichbare verfallen.
func bereite_vor(raeume: Array[Raumkarte.Raum]) -> void:
	var plaetze: Array[Vector2i] = []
	# Der Auftrag kennt nur Zahlen, nicht den Vorrat selbst.
	var karten_seed: int = _karten_seed
	var ausgang_breite: float = _ausgang_breite
	for raum: Raumkarte.Raum in raeume:
		plaetze.append(raum.platz)
		if _auftraege.has(raum.platz):
			continue
		var auftrag := Auftrag.new()
		auftrag.nummer = WorkerThreadPool.add_task(func() -> void: auftrag.plan = Raumplan.new(raum, karten_seed, ausgang_breite))
		_auftraege[raum.platz] = auftrag
	for platz: Vector2i in _auftraege.keys():
		if not platz in plaetze:
			WorkerThreadPool.wait_for_task_completion(_auftraege[platz].nummer)
			_auftraege.erase(platz)
