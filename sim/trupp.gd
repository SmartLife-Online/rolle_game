class_name Trupp
extends Reisender
## Eine eigene Einheit auf der Karte. Ort, Weg und Marsch stehen in Reisender.

var staerke: float
## Eine Art aus SimWerte.ARTEN. Aus ihr folgt die Rolle im Dreieck der Konter.
var art: String
## Beim Rückflug bleibt der verlorene Zielort erhalten. Aus ihm und der
## geflogenen Strecke folgt der Umkehrpunkt, auch bei Ausweichen zur Basis.
var flugziel_verloren: String = ""
## Eine bereits gefallene Linie kann Start eines Aufklärers sein.
var vom_vorfeld: bool = false


func ankommen(ziel: String) -> void:
	super.ankommen(ziel)
	flugziel_verloren = ""
	vom_vorfeld = false


func flugstrecke(ziel: String) -> float:
	var start: Vector2 = SimWerte.LAGEN[ort]
	if not flugziel_verloren.is_empty():
		if ziel == ort:
			return rueckweg
		start = start.move_toward(SimWerte.LAGEN[flugziel_verloren], rueckweg)
	return start.distance_to(SimWerte.LAGEN[ziel])


func reisetage(werte: SimWerte, route: Array[String]) -> int:
	if art != SimWerte.GREIFENREITER:
		return reisezeit(werte, ort, route, tempo, rueckweg)
	if not werte.reisezeit or (route.is_empty() and rueckweg == 0.0):
		return 0
	return ceili(flugstrecke(ort if route.is_empty() else route[-1]) / tempo)


func resttage(werte: SimWerte) -> int:
	return reisetage(werte, weg) - marsch_tage


func _init(start: String, anzahl: float, trupp_art: String = SimWerte.SOLDATEN) -> void:
	ort = start
	staerke = anzahl
	art = trupp_art


func gueltige_werte() -> bool:
	return SimWerte.ARTEN.has(art) and is_finite(staerke) and staerke > 0.0 and SimWerte.gueltiges_tempo(tempo)
