class_name Hoelle
extends RefCounted
## Fortschritt einer Welt. Die Lage der beiden Tore braucht keine gespeicherte Karte.

var stockwerk: int = 1
## Der tiefste Punkt besteht aus tiefstem Stockwerk und Reihe (ab 0).
var tiefstes_stockwerk: int = 1
var tiefste_reihe: int = 0
## Kein Stockwerk lässt sich überspringen. Alle Wächter bis hier sind besiegt.
var waechter_bis: int = 0


func kopie() -> Hoelle:
	var stand := Hoelle.new()
	stand.stockwerk = stockwerk
	stand.tiefstes_stockwerk = tiefstes_stockwerk
	stand.tiefste_reihe = tiefste_reihe
	stand.waechter_bis = waechter_bis
	return stand


func pruefe(werte: SimWerte) -> String:
	if stockwerk < 1 or stockwerk > werte.stockwerke or tiefstes_stockwerk != stockwerk:
		return "Ungültiges Stockwerk %d (tiefstes %d, möglich 1 bis %d)." % [stockwerk, tiefstes_stockwerk, werte.stockwerke]
	if tiefste_reihe < 0 or tiefste_reihe >= werte.hoelle_reihen:
		return "Ungültige tiefste Reihe %d in Stockwerk %d." % [tiefste_reihe, stockwerk]
	if waechter_bis < stockwerk - 1 or waechter_bis > stockwerk or waechter_bis >= werte.stockwerke \
			or (waechter_bis == stockwerk and tiefste_reihe != werte.hoelle_reihen - 1):
		return "Ungültiger Wächterstand %d in Stockwerk %d, Reihe %d." % [waechter_bis, stockwerk, tiefste_reihe]
	return ""


static func eingang(werte: SimWerte) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(werte.hoelle_spalten / 2, 0)


static func abstieg(werte: SimWerte, welt_seed: int, nummer: int) -> Vector2i:
	if nummer == werte.stockwerke:
		return Vector2i(-1, -1)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([welt_seed, nummer, "abstieg"])
	return Vector2i(rng.randi_range(0, werte.hoelle_spalten - 1), werte.hoelle_reihen - 1)
