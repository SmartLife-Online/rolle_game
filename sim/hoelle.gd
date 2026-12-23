class_name Hoelle
extends RefCounted
## Fortschritt einer Welt. Die Lage der beiden Tore braucht keine gespeicherte Karte.

enum Zustand { GESEHEN, BETRETEN, GERAEUMT, NEU_BEWACHT }

## x und y sind der Platz, z ist das Stockwerk. Unbekannte Räume fehlen.
var raeume: Dictionary[Vector3i, int] = {}
## Raum der letzten gelungenen Rückkehr außerhalb des Eingangs, ZERO ohne Pforte.
var pforte: Vector3i
var gruppen: Dictionary[Vector3i, int] = {}
var wartende: float = 0.0
## Erst nach der ersten Befreiung weicht der Ort vom Seed ab. Schlüssel ist
## das ursprüngliche Stockwerk, ZERO heißt an der Front oder am Thron.
var offiziersorte: Dictionary[int, Vector3i] = {}
var legendenraum: Vector3i
var stockwerk: int = 1
## Der tiefste Punkt besteht aus tiefstem Stockwerk und Reihe (ab 0).
var tiefstes_stockwerk: int = 1
var tiefste_reihe: int = 0
## Kein Stockwerk lässt sich überspringen. Alle Wächter bis hier sind besiegt.
var waechter_bis: int = 0


func kopie() -> Hoelle:
	var stand := Hoelle.new()
	stand.raeume = raeume.duplicate()
	stand.pforte = pforte
	stand.gruppen = gruppen.duplicate()
	stand.wartende = wartende
	stand.offiziersorte = offiziersorte.duplicate()
	stand.legendenraum = legendenraum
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
	if pforte != Vector3i.ZERO and (pforte.z != stockwerk or not enthaelt(werte, pforte)
			or Vector2i(pforte.x, pforte.y) == eingang(werte) or raeume.get(pforte, -1) != Zustand.GERAEUMT):
		return "Ungültige Pforte %s in Stockwerk %d. Sie braucht einen geräumten Raum außerhalb des Eingangs." % [pforte, stockwerk]
	for ort: Vector3i in raeume:
		if not enthaelt(werte, ort) or ort.z > tiefstes_stockwerk or not Zustand.values().has(raeume[ort]):
			return "Ungültiger Raum %s mit Zustand %d." % [ort, raeume[ort]]
		if ort.z == tiefstes_stockwerk and ort.y > tiefste_reihe and raeume[ort] != Zustand.GESEHEN:
			return "Raum %s liegt hinter der tiefsten Reihe %d." % [ort, tiefste_reihe]
	return ""


func pruefe_tore(werte: SimWerte, welt_seed: int) -> String:
	for ort: Vector3i in raeume:
		var platz := Vector2i(ort.x, ort.y)
		if platz == eingang(werte):
			if gruppen.has(ort) or raeume[ort] != Zustand.GERAEUMT:
				return "Ungültiger Eingang %s." % ort
		elif platz == abstieg(werte, welt_seed, ort.z):
			if gruppen.has(ort) or raeume[ort] == Zustand.NEU_BEWACHT or (ort.z > waechter_bis and raeume[ort] == Zustand.GERAEUMT):
				return "Ungültiger Wächterraum %s." % ort
	return ""


static func enthaelt(werte: SimWerte, ort: Vector3i) -> bool:
	return ort.z >= 1 and ort.z <= werte.stockwerke and ort.x >= 0 and ort.x < werte.hoelle_spalten \
			and ort.y >= 0 and ort.y < werte.hoelle_reihen


static func eingang(werte: SimWerte) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(werte.hoelle_spalten / 2, 0)


static func abstieg(werte: SimWerte, welt_seed: int, nummer: int) -> Vector2i:
	if nummer == werte.stockwerke:
		return Vector2i(-1, -1)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([welt_seed, nummer, "abstieg"])
	return Vector2i(rng.randi_range(0, werte.hoelle_spalten - 1), werte.hoelle_reihen - 1)


## Die Spalten zwischen den Toren einschließlich beider Tore fallen weg.
## Im letzten Stockwerk gibt es nur die Eingangsspalte.
static func _seiten(werte: SimWerte, welt_seed: int, nummer: int) -> Vector2i:
	var start: int = eingang(werte).x
	var ende: int = start if nummer == werte.stockwerke else abstieg(werte, welt_seed, nummer).x
	return Vector2i(mini(start, ende), maxi(start, ende))


static func abseits(werte: SimWerte, welt_seed: int, ort: Vector3i) -> bool:
	if not enthaelt(werte, ort):
		return false
	var weg: Vector2i = _seiten(werte, welt_seed, ort.z)
	return ort.x < weg.x or ort.x > weg.y


static func _seitenraum(werte: SimWerte, welt_seed: int, nummer: int, rng: RandomNumberGenerator,
		belegt: Array[Vector3i] = []) -> Vector3i:
	var weg: Vector2i = _seiten(werte, welt_seed, nummer)
	var breite: int = werte.hoelle_spalten - (weg.y - weg.x + 1)
	var anzahl: int = breite * werte.hoelle_reihen
	if anzahl <= 0:
		push_error("Keine Seitenräume bei %d Spalten." % werte.hoelle_spalten)
		return Vector3i.ZERO
	var start: int = rng.randi() % anzahl
	for i in mini(anzahl, belegt.size() + 1):
		var index: int = (start + i) % anzahl
		var x: int = index % breite
		@warning_ignore("integer_division")
		var ort := Vector3i(x if x < weg.x else x + weg.y - weg.x + 1, index / breite, nummer)
		if ort not in belegt:
			return ort
	push_error("Kein freier Seitenraum in Stockwerk %d." % nummer)
	return Vector3i.ZERO


static func ursprung(werte: SimWerte, welt_seed: int, nummer: int) -> Vector3i:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([welt_seed, nummer, "offizier"])
	return _seitenraum(werte, welt_seed, nummer, rng)


static func alvar(werte: SimWerte, welt_seed: int) -> Vector3i:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([welt_seed, "alvar"])
	return _seitenraum(werte, welt_seed, rng.randi_range(1, mini(3, werte.stockwerke)), rng)


## Ort → ursprüngliches Stockwerk. Gefallene kommen zusätzlich hinzu.
func offiziere_in(werte: SimWerte, welt_seed: int, nummer: int) -> Dictionary[Vector3i, int]:
	var orte: Dictionary[Vector3i, int] = {}
	if werte.geister:
		if not offiziersorte.has(nummer):
			orte[ursprung(werte, welt_seed, nummer)] = nummer
		for herkunft: int in offiziersorte:
			var ort: Vector3i = offiziersorte[herkunft]
			if ort.z == nummer:
				orte[ort] = herkunft
	return orte


func fessle(werte: SimWerte, welt_seed: int, rng: RandomNumberGenerator, herkunft: int = 0) -> void:
	var nummer: int = mini(werte.stockwerke, tiefstes_stockwerk + rng.randi_range(1, 2))
	var belegt: Array[Vector3i] = []
	if herkunft > 0:
		belegt = offiziere_in(werte, welt_seed, nummer).keys()
	# Im letzten Stockwerk können Gefallene wieder im Stockwerk des Helden landen.
	if pforte.z == nummer:
		belegt.append(pforte)
	var ort: Vector3i = _seitenraum(werte, welt_seed, nummer, rng, belegt)
	if herkunft > 0:
		offiziersorte[herkunft] = ort
	else:
		legendenraum = ort
	if raeume.get(ort, -1) == Zustand.GERAEUMT:
		raeume[ort] = Zustand.NEU_BEWACHT
