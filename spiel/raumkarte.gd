class_name Raumkarte
extends RefCounted
## Die Räume einer Höllentiefe für einen Einsatz als Karte ohne Ende, gewürfelt
## aus einem Seed: nebeneinander KampfWerte.hoelle_spalten Räume, nach hinten
## beliebig viele Reihen. Benachbarte Räume verbindet ein Ausgang. So hat jeder
## Raum mehrere Ausgänge, und jeder Weg führt zu anderen Gegnern und anderer
## Beute: Jeder Raum bringt Energie für den Helden. In manchen liegt als Fund
## Erz für die Basis, in manchen ein Gegenstand, weiter hinten häufiger und
## bessere, in manchen Gefangene in Ketten, sehr selten ein Offizier oder eine Legende in Ketten. Jede Reihe ist stärker als die davor, ohne Grenze. Ihre Stärke
## teilt sich auf Imps, Brecher und Hexer auf (teile_auf()). Ein Paar
## Brecher wird im Raum zu einem Glutwächter gleicher Gesamtstärke.
##
## Ein Raum entsteht, sobald er gebraucht wird, allein aus dem Seed der Karte
## und seinem Platz. Derselbe Seed liefert so dieselbe Karte, gleich auf
## welchem Weg. Die Karte nutzt nie den Zufall der Welt. Alle Zahlen kommen aus
## dem Abschnitt „Höllentiefe“ in kampf_werte.gd, die Gegenstände erzeugt
## Gegenstand.erzeuge() mit den Werten der Welt und der Höllentiefe des Einsatzes.

## Versuche, ein Säulenpaar zu setzen. Findet sich kein freier Platz, entfällt das Paar.
const VERSUCHE_JE_PAAR: int = 20
## Schritt auf der Karte je Seite eines Raums: Spalte und Reihe. Hinten liegt
## die nächste Reihe, dort geht es tiefer.
const SCHRITT: Dictionary[int, Vector2i] = {
	KampfProbe.Seite.HINTEN: Vector2i(0, 1),
	KampfProbe.Seite.VORN: Vector2i(0, -1),
	KampfProbe.Seite.LINKS: Vector2i(-1, 0),
	KampfProbe.Seite.RECHTS: Vector2i(1, 0),
}
## Wer einen Raum durch eine Seite verlässt, betritt den nächsten durch diese.
const GEGENUEBER: Dictionary[int, int] = {
	KampfProbe.Seite.HINTEN: KampfProbe.Seite.VORN,
	KampfProbe.Seite.VORN: KampfProbe.Seite.HINTEN,
	KampfProbe.Seite.LINKS: KampfProbe.Seite.RECHTS,
	KampfProbe.Seite.RECHTS: KampfProbe.Seite.LINKS,
}


class Raum:
	## Platz auf der Karte: Spalte und Reihe. Reihe 0 ist die vorderste, jede
	## weitere liegt tiefer.
	var platz: Vector2i
	var breite: float
	var tiefe: float
	## Mittelpunkte der Säulen am Boden, x und z.
	var saeulen: Array[Vector2] = []
	## Ausgänge: Seite (KampfProbe.Seite) → Platz des Raums dahinter.
	var nachbarn: Dictionary[int, Vector2i] = {}
	## Stärke der Gegner: ein Imp zählt 1, ein Brecher
	## KampfWerte.hoelle_brecher_staerke, ein Hexer hoelle_hexer_staerke.
	var staerke: int
	var imps: int
	var brecher: int
	var hexer: int
	var glutwaechter: int = 0
	## Energie für den Helden, die der geräumte Raum bringt.
	var energie: float
	## Erz für die Basis, das als Fund im Raum liegt. 0 ohne Fund.
	var erz: float = 0.0
	## Gegenstand, den der geräumte Raum bringt (sim/gegenstand.gd). Leer ohne.
	var gegenstand: Dictionary = {}
	## Liegen Gefangene in Ketten im Raum? Wie viele, legt der Einsatz erst
	## fest, wenn der Held den Raum betritt.
	var gefangenen_fund: bool = false
	## Menschen der Gruppe, die der Einsatz beim Betreten zuteilt. 0 ohne.
	var gefangene: int = 0
	## Liegt ein Offizier in Ketten im Raum? Ob er sich zeigt, legt der Einsatz
	## beim Betreten fest: je Einsatz höchstens einer.
	var offizier_fund: bool = false
	## Der Offizier, den der Einsatz beim Betreten zuteilt.
	var offizier: bool = false
	## Liegt eine Legende in Ketten im Raum? Welche, legt der Einsatz beim
	## Betreten fest: je Einsatz höchstens eine, nur eine verfügbare der Welt.
	var legenden_fund: bool = false
	## Name der Legende, die der Einsatz beim Betreten zuteilt. Leer ohne.
	var legende: String = ""
	## Der Einsatz setzt das, sobald alle Gegner des Raums besiegt sind.
	var geraeumt: bool = false

	## Der Punkt `abstand` vor der Mitte der Wand einer Seite, x und z. Dort
	## liegt ihr Ausgang.
	func vor_wand(seite: int, abstand: float) -> Vector2:
		match seite:
			KampfProbe.Seite.HINTEN:
				return Vector2(0.0, abstand - tiefe * 0.5)
			KampfProbe.Seite.VORN:
				return Vector2(0.0, tiefe * 0.5 - abstand)
			KampfProbe.Seite.LINKS:
				return Vector2(abstand - breite * 0.5, 0.0)
		return Vector2(breite * 0.5 - abstand, 0.0)


## Platz des Raums, in dem der Einsatz beginnt: vorn in der Mitte.
var start: Vector2i
var seed_wert: int

var _werte: KampfWerte
var _sim_werte: SimWerte
var _tiefe: int
var _raeume: Dictionary[Vector2i, Raum] = {}


## `sim_werte` sind die Werte der Welt, `tiefe` die Höllentiefe des Einsatzes.
## Beide bestimmen die Gegenstände.
func _init(werte: KampfWerte, sim_werte: SimWerte, tiefe: int, karten_seed: int) -> void:
	_werte = werte
	_sim_werte = sim_werte
	_tiefe = tiefe
	seed_wert = karten_seed
	start = Vector2i(floori(werte.hoelle_spalten / 2.0), 0)


## Liegt an diesem Platz ein Raum? Nach hinten hat die Karte kein Ende.
func gibt_es(platz: Vector2i) -> bool:
	return platz.x >= 0 and platz.x < _werte.hoelle_spalten and platz.y >= 0


## Der Raum an einem Platz, für den gibt_es() gilt.
func raum(platz: Vector2i) -> Raum:
	if not _raeume.has(platz):
		_raeume[platz] = _wuerfle(platz)
	return _raeume[platz]


func _wuerfle(platz: Vector2i) -> Raum:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_wert, platz.x, platz.y])
	var neuer := Raum.new()
	neuer.platz = platz
	neuer.breite = _mass(rng, _werte.hoelle_raum_breite)
	neuer.tiefe = _mass(rng, _werte.hoelle_raum_tiefe)
	for seite: int in SCHRITT:
		if gibt_es(platz + SCHRITT[seite]):
			neuer.nachbarn[seite] = platz + SCHRITT[seite]
	_setze_saeulen(neuer, rng)
	neuer.staerke = _werte.hoelle_staerke_erste_reihe + platz.y * _werte.hoelle_staerke_je_reihe \
			+ rng.randi_range(0, _werte.hoelle_staerke_streuung)
	var trupp: Vector3i = teile_auf(_werte, rng, neuer.staerke, platz.y > 0)
	neuer.imps = trupp.x
	neuer.brecher = trupp.y
	neuer.hexer = trupp.z
	# Ohne weiteren Wurf bleiben Stärke, Beute und Funde für den Seed gleich.
	if neuer.brecher >= 2:
		neuer.brecher -= 2
		neuer.glutwaechter = 1
	neuer.energie = _werte.hoelle_energie_je_staerke * neuer.staerke
	if rng.randf() < _werte.hoelle_erz_chance:
		neuer.erz = _werte.hoelle_erz_je_staerke * neuer.staerke
	# Der Gegenstand kommt nach allen anderen Würfen, so bleibt der Rest des Raums gleich.
	var chance: float = minf(1.0, _werte.hoelle_gegenstand_chance_je_reihe * (platz.y + 1))
	if _sim_werte.ausruestung_aktiv and rng.randf() < chance:
		# Ungültige Werte meldet erzeuge(), der Raum bleibt dann ohne Gegenstand.
		neuer.gegenstand = Gegenstand.erzeuge(_sim_werte, rng, _tiefe, platz.y)
	# Gefangene zuletzt und nur mit einer Chance über 0: So bleiben alle
	# übrigen Würfe der Räume, auch die alter Seeds.
	if _werte.hoelle_gefangene_chance > 0.0:
		neuer.gefangenen_fund = rng.randf() < _werte.hoelle_gefangene_chance
	# Der Offizier nach den Gefangenen, aus demselben Grund.
	if _werte.hoelle_offizier_chance > 0.0:
		neuer.offizier_fund = rng.randf() < _werte.hoelle_offizier_chance
	# Die Legende zuletzt, nur mit Chance über 0 und Legenden in der Welt.
	if _werte.hoelle_legenden_chance > 0.0 and _sim_werte.legenden:
		neuer.legenden_fund = rng.randf() < _werte.hoelle_legenden_chance
	return neuer


## Teilt eine Stärke mit dem Zufall aus `rng` auf die Arten auf, für die Gegner
## eines Raums und für die Verstärkung. Liefert die Zahl der Imps als x, der
## Brecher als y und der Hexer als z. Zusammen ergeben sie genau die Stärke.
static func teile_auf(werte: KampfWerte, rng: RandomNumberGenerator, staerke: int, hexer_erlaubt: bool = true) -> Vector3i:
	# Höchstens so viele Brecher, dass je Brecher noch ein Imp bleibt.
	var brecher: int = rng.randi_range(0, floori(float(staerke) / (werte.hoelle_brecher_staerke + 1)))
	var rest: int = staerke - brecher * werte.hoelle_brecher_staerke
	# Höchstens so viele Hexer, dass je Hexer noch zwei weitere Imps bleiben:
	# Sie stehen zwischen ihm und dem Helden.
	var max_hexer: int = floori(float(rest - brecher) / (werte.hoelle_hexer_staerke + 2)) if hexer_erlaubt else 0
	var hexer: int = rng.randi_range(0, max_hexer)
	return Vector3i(rest - hexer * werte.hoelle_hexer_staerke, brecher, hexer)


func _mass(rng: RandomNumberGenerator, spanne: Vector2) -> float:
	return snappedf(rng.randf_range(spanne.x, spanne.y), 2.0)


## Säulenpaare, gespiegelt an der Längsachse. Frei bleiben der Ritualkreis in
## der Mitte, der Weg von jeder Wandmitte in den Raum und zwischen Säulen und
## Wänden je ein Durchgang.
func _setze_saeulen(neuer: Raum, rng: RandomNumberGenerator) -> void:
	var halbe_saeule: float = _werte.saeulen_groesse * 0.5
	var abstand: float = _werte.hoelle_durchgang + _werte.saeulen_groesse
	var grenze_x: float = neuer.breite * 0.5 - _werte.hoelle_durchgang - halbe_saeule
	var grenze_z: float = neuer.tiefe * 0.5 - _werte.hoelle_durchgang - halbe_saeule
	if grenze_x < abstand * 0.5 or grenze_z < 0.0:
		return
	for paar in rng.randi_range(_werte.hoelle_saeulenpaare.x, _werte.hoelle_saeulenpaare.y):
		for versuch in VERSUCHE_JE_PAAR:
			var ort := Vector2(rng.randf_range(abstand * 0.5, grenze_x), rng.randf_range(-grenze_z, grenze_z))
			var frei: bool = ort.length() >= _werte.ritual_radius + _werte.saeulen_groesse
			for seite: int in SCHRITT:
				frei = frei and ort.distance_to(neuer.vor_wand(seite, _werte.hoelle_durchgang)) >= _werte.hoelle_durchgang + halbe_saeule
			# Zwischen quadratischen Säulen muss der Durchgang auf einer Achse frei sein.
			for andere: Vector2 in neuer.saeulen:
				var versatz: Vector2 = (ort - andere).abs()
				frei = frei and maxf(versatz.x, versatz.y) >= abstand
			if frei:
				neuer.saeulen.append(ort)
				neuer.saeulen.append(Vector2(-ort.x, ort.y))
				break
