class_name Raumkarte
extends RefCounted
## Ein Stockwerk. Die festen Raumdaten folgen nur aus Weltseed, Stockwerk
## und Platz. Die Karte übernimmt die bisherigen Räumungen der Welt.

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
	var am_abstieg: bool = false

	## Stärke der Gegner: ein Imp zählt 1, ein Brecher
	## KampfWerte.hoelle_brecher_staerke, ein Hexer hoelle_hexer_staerke.
	var staerke: int
	var zufallsfaktor: float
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
	var viele_gefangene: bool = false
	## Menschen der Gruppe, die der Einsatz beim Betreten zuteilt. 0 ohne.
	var gefangene: int = 0
	## Fundorte aus der Hölle, einschließlich gefallener Geister.
	var offizier: bool = false
	var legende: String = ""
	## Der Einsatz setzt das, sobald alle Gegner des Raums besiegt sind.
	var geraeumt: bool = false

	func hat_tor(seite: int) -> bool:
		return nachbarn.has(seite) or (am_abstieg and seite == KampfProbe.Seite.HINTEN)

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
var abstieg: Vector2i
var stockwerk: int
var seed_wert: int

var _werte: KampfWerte
var _sim_werte: SimWerte
var offiziere: Dictionary[Vector3i, int]
var _ursprung: Vector3i
var _alvar: Vector3i
var _stand: Hoelle
var _raeume: Dictionary[Vector2i, Raum] = {}


func _init(werte: KampfWerte, sim_werte: SimWerte, nummer: int, welt_seed: int, stand: Hoelle = null) -> void:
	_werte = werte
	_stand = stand if stand != null else Hoelle.new()
	offiziere = _stand.offiziere_in(sim_werte, welt_seed, nummer)
	if sim_werte.geister:
		_ursprung = Hoelle.ursprung(sim_werte, welt_seed, nummer)
	if sim_werte.legenden:
		_alvar = Hoelle.alvar(sim_werte, welt_seed)
		if stand == null:
			_stand.legendenraum = _alvar
	_sim_werte = sim_werte
	stockwerk = nummer
	seed_wert = hash([welt_seed, nummer])
	start = Hoelle.eingang(sim_werte)
	abstieg = Hoelle.abstieg(sim_werte, welt_seed, nummer)


func gibt_es(platz: Vector2i) -> bool:
	return platz.x >= 0 and platz.x < _sim_werte.hoelle_spalten and platz.y >= 0 and platz.y < _sim_werte.hoelle_reihen


## Der Raum an einem Platz, für den gibt_es() gilt.
func raum(platz: Vector2i) -> Raum:
	if not gibt_es(platz):
		push_error("Raum %s liegt außerhalb von Stockwerk %d (%d × %d)." % [
				platz, stockwerk, _sim_werte.hoelle_spalten, _sim_werte.hoelle_reihen])
		return null
	if not _raeume.has(platz):
		_raeume[platz] = _wuerfle(platz)
	return _raeume[platz]


func ist_pforte(platz: Vector2i) -> bool:
	return _stand.pforte == Vector3i(platz.x, platz.y, stockwerk)


func bekannt(platz: Vector2i) -> bool:
	return platz == start or _stand.raeume.has(Vector3i(platz.x, platz.y, stockwerk)) \
			or (platz == abstieg and _stand.waechter_bis >= stockwerk)


## Karte und Zählung beim Abstieg nutzen dieselbe Sicht, ohne Gruppen zuzuteilen.
func sichtbare_funde(platz: Vector2i, vorrat: bool, kurz: bool = false) -> PackedStringArray:
	var funde: PackedStringArray = []
	if not bekannt(platz):
		return funde
	var r: Raum = raum(platz)
	if r.geraeumt:
		return funde
	if r.erz > 0.0:
		funde.append("E" if kurz else "Erz")
	if r.gefangene > 0 or (r.gefangenen_fund and vorrat):
		funde.append("G" if kurz else ("viele Gefangene" if r.viele_gefangene else "wenige Gefangene"))
	if r.offizier:
		funde.append("O" if kurz else "Offizier")
	if not r.legende.is_empty():
		funde.append("A" if kurz else r.legende)
	if not r.gegenstand.is_empty():
		funde.append("F" if kurz else HoellenEinsatz.gegenstand_text(r.gegenstand).replace(", ", "\n"))
	return funde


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
	neuer.am_abstieg = platz == abstieg
	var ort := Vector3i(platz.x, platz.y, stockwerk)
	var zustand: int = _stand.raeume.get(ort, -1)
	if platz == start or (neuer.am_abstieg and _stand.waechter_bis >= stockwerk) or zustand == Hoelle.Zustand.GERAEUMT:
		neuer.geraeumt = true
		return neuer
	if neuer.am_abstieg:
		neuer.glutwaechter = 1
		neuer.staerke = 2 * _werte.hoelle_brecher_staerke
		neuer.energie = _werte.hoelle_energie_je_staerke * neuer.staerke * _sim_werte.massstab(stockwerk + 1)
		if _sim_werte.ausruestung_aktiv:
			neuer.gegenstand = Gegenstand.erzeuge(_sim_werte, rng, stockwerk, platz.y)
		return neuer
	var minimum: float = _werte.hoelle_faktor_min
	if _sim_werte.ausruestung_aktiv and rng.randf() < _werte.hoelle_gegenstand_chance:
		neuer.gegenstand = Gegenstand.erzeuge(_sim_werte, rng, stockwerk, platz.y)
		if not neuer.gegenstand.is_empty() and neuer.gegenstand["seltenheit"] != "gewoehnlich":
			minimum = _werte.hoelle_faktor_wichtig
	# Eigener Wurf vor der Stärke. Nur große Gruppen ändern deren Untergrenze.
	var gruppen := RandomNumberGenerator.new()
	gruppen.seed = hash([seed_wert, platz, "gefangene"])
	neuer.gefangenen_fund = gruppen.randf() < _werte.hoelle_gefangene_chance
	neuer.viele_gefangene = neuer.gefangenen_fund and gruppen.randf() < _werte.hoelle_gefangene_gross_chance
	if neuer.viele_gefangene or ort == _ursprung or ort == _alvar:
		minimum = _werte.hoelle_faktor_wichtig
	neuer.zufallsfaktor = rng.randf_range(minimum, _werte.hoelle_faktor_max)
	neuer.staerke = roundi(_werte.hoelle_grundstaerke * neuer.zufallsfaktor)
	var trupp: Vector3i = teile_auf(_werte, rng, neuer.staerke, platz.y > 0)
	neuer.imps = trupp.x
	neuer.brecher = trupp.y
	neuer.hexer = trupp.z
	# Ohne weiteren Wurf bleiben Stärke, Beute und Funde für den Seed gleich.
	if neuer.brecher >= 2:
		neuer.brecher -= 2
		neuer.glutwaechter = 1
	neuer.energie = _werte.hoelle_energie_je_staerke * neuer.staerke * _sim_werte.massstab(stockwerk)
	if rng.randf() < _werte.hoelle_erz_chance:
		neuer.erz = _werte.hoelle_erz_je_staerke * neuer.staerke * _sim_werte.front_massstab(stockwerk)
	# Erst nach der Erzeugung aus dem Seed den veränderlichen Zustand anwenden.
	if zustand == Hoelle.Zustand.NEU_BEWACHT:
		neuer.erz = 0.0
		neuer.gegenstand = {}
	if zustand in [Hoelle.Zustand.BETRETEN, Hoelle.Zustand.NEU_BEWACHT]:
		neuer.gefangene = _stand.gruppen.get(ort, 0)
		neuer.gefangenen_fund = neuer.gefangene > 0
	neuer.offizier = offiziere.has(ort)
	if _sim_werte.legenden and _stand.legendenraum == ort:
		neuer.legende = SimWerte.LEGENDE
	return neuer


## Erst beim Betreten wird aus der angekündigten Gruppe eine konkrete Zahl.
func gruppengroesse(raum: Raum, vorrat: int, rest: int) -> int:
	if not raum.gefangenen_fund or rest <= 0:
		return 0
	var anteil: float = _werte.hoelle_gefangene_anteil_gross if raum.viele_gefangene else _werte.hoelle_gefangene_anteil
	return clampi(roundi(anteil * vorrat * _sim_werte.front_massstab(stockwerk)), 1, rest)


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
