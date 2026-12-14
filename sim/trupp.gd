class_name Trupp
extends Reisender
## Eine eigene Einheit auf der Karte. Ort, Weg und Marsch stehen in Reisender.

var staerke: float
## Eine Art aus SimWerte.ARTEN. Aus ihr folgt die Rolle im Dreieck der Konter.
var art: String


func _init(start: String, anzahl: float, trupp_art: String = SimWerte.SOLDATEN) -> void:
	ort = start
	staerke = anzahl
	art = trupp_art


func gueltige_werte() -> bool:
	return SimWerte.ARTEN.has(art) and is_finite(staerke) and staerke > 0.0 and SimWerte.gueltiges_tempo(tempo)
