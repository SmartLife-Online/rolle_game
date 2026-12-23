class_name Front
extends RefCounted
## Die Frontabschnitte und ihre tägliche Schlacht.
##
## Je Abschnitt und Tag verliert die aktive Linie
##     100 / haltetage_bei_gleichstand × (Druck / Verteidigung) ^ verlust_exponent
## Zustandspunkte. Fällt der Zustand auf 0, fällt die Linie.
##
## Jeder eigene Trupp zählt in der Verteidigung mit dem Faktor seiner Rolle
## gegen die Mischung der Dämonen vor dem Abschnitt. Sein Verschleiß wächst mit
## dem Faktor der Dämonen gegen seine Rolle. Kirche, Befestigung und Held zählen
## einfach (Plan 4d, Rechenregel der Konter).
##
## Führt ein Offizier den Ort, zählen alle eigenen Trupps dort stärker, in der
## Verteidigung und als Reserve am Durchbruch (Plan 4d, Geister).


## Was die Menschen vom Heer vor einer Linie wissen. Prognose, Anzeige und die
## Frontbefehle des Bots rechnen nur damit.
class Sicht:
	## Die Rolle mit dem größten Anteil am Druck.
	var leitrolle: String
	var heer_genau: bool = false
	var portale_sichtbar: bool = false
	## Nur bei feststehendem Lagebild und Aufklärung am Portal.
	var schub_tag: int = 0
	var schub_rolle: String = ""
	var schub_grunddruck: float = 0.0
	var beschwoerer: bool = false
	var gegenmittel: String = ""
	var unterbunden: bool = false
	## Stärke des Heers im Aufmarschraum, grob auf SimWerte.SICHT_RUNDUNG gerundet.
	var heer: float = 0.0
	## Offene Portale. Grob bleiben sie verborgen und zählen als 0.
	var portale: int = 0
	## Anteil je Rolle am Druck, grob aus Leitrolle und mittlerem Anteil geschätzt.
	var anteile: Dictionary[String, float] = {}


class Befestigung:
	var stufe: int = 0
	var zustand: float = 0.0
	var bautage: int = 0
	var besatzung: Array[Trupp] = []

	func plaetze() -> int:
		return SimWerte.STELLUNG_PLAETZE[stufe]

	func arten() -> Array[String]:
		return SimWerte.STELLUNG_ARTEN

	func zerstoere() -> void:
		stufe = 0
		zustand = 0.0
		bautage = 0
		besatzung.clear()

	func bautag() -> void:
		if bautage == 0:
			return
		bautage -= 1
		if bautage == 0:
			if stufe == 0:
				zustand = 100.0
			stufe += 1


class Turm extends Befestigung:
	func arten() -> Array[String]:
		return SimWerte.TURM_ARTEN


class Mauer extends Befestigung:
	## Haltung und Reparatur bleiben auch beim Neubau Einstellungen des Orts.
	var haltung: String = SimWerte.FELD
	var reparatur: bool = true
	var berechtigt: Array[Trupp] = []

	func punkte() -> float:
		return SimWerte.MAUER_PUNKTE[stufe] * zustand / 100.0

	func plaetze() -> int:
		return SimWerte.MAUER_PLAETZE[stufe]

	func arten() -> Array[String]:
		return SimWerte.MAUER_ARTEN

	func zerstoere() -> void:
		super.zerstoere()
		berechtigt.clear()


class Abschnitt:
	var nummer: int
	## Index der aktiven Linie, 0 ist die äußerste.
	var linie: int = 0
	## Zustand der aktiven Linie, 100 bis 0.
	var zustand: float = 100.0
	var ort: String:
		get:
			return SimWerte.LINIEN[nummer][linie]
	var portalort: String:
		get:
			return "Portal%d" % (nummer + 1)
	var aufmarschraum: String:
		get:
			return "Aufmarsch%d" % (nummer + 1) if linie == 0 else SimWerte.LINIEN[nummer][linie - 1]
	var gewarnter_schub: int = 0
	var truppen_eigen: float:
		set(_wert):
			push_error("truppen_eigen wird aus front.trupps berechnet und kann nicht gesetzt werden.")
		get:
			var summe: float = 0.0
			var aktiv: String = ort
			for trupp in _trupps:
				if trupp.ort == aktiv and not trupp.unterwegs():
					summe += trupp.staerke
			return summe
	var _trupps: Array[Trupp]
	## Nach dem ersten Fall der letzten Linie gibt es dort keine weiteren Gefangenen.
	var wiederhergestellt: bool = false
	var gesinnung: float = SimWerte.GESINNUNG_EIGEN
	## Anteil der eigenen Trupps an der heutigen Verteidigung vor dem Verschleiß.
	var schutz: float = 0.0
	var truppen_kirche: float = 0.0
	var befestigung: float = 0.0
	## Anteil je Rolle am gesamten Druck auf den Abschnitt, zusammen 1. Der Fürst
	## wählt die Mischung mit jedem Schub neu (Fuerst.mische), davor ist sie ausgewogen.
	var mischung: Dictionary[String, float] = {}
	## Dämonenheer, das sich vor dem Abschnitt sammelt. Die Menschen sehen es grob (Front.sicht).
	var aufmarsch: float = 0.0
	var sturm_tage: int = 0
	var sturm_druck: float = 0.0
	var portale: int = 0
	## Menschen vor der aktiven Linie, die noch in Sicherheit gebracht werden müssen.
	var bevoelkerung: float = 0.0
	## Alle Linien und der Endkampf um den Thron verloren.
	var gefallen: bool = false
	## Verteidigung durch den Helden, nur am Tag seines Einsatzes.
	var held_heute: float = 0.0
	## Resttage eines offenen Durchbruchs, sonst 0.
	var durchbruch_tage: int = 0
	var sturm_messung: bool = false
	var vorbereitet: bool = false
	## Tage bis zum angekündigten Abzug der Kirche, sonst -1.
	var abzug_in: int = -1
	## Mehrverlust an Linienzustand je Ursache, über die ganze Welt gezählt.
	var ursachen: Dictionary[String, float] = {"schuebe": 0.0, "stuerme": 0.0, "portale": 0.0, "durchbrueche": 0.0,
			"truppenmangel": 0.0, "konter": 0.0}

	func _init(abschnitt_nummer: int, trupps: Array[Trupp], rollen: Array[String]) -> void:
		nummer = abschnitt_nummer
		_trupps = trupps
		for rolle in rollen:
			mischung[rolle] = 1.0 / rollen.size()

	## Alle Ursachen, die größte zuerst. Bei gleichem Gewicht gilt die Reihenfolge in `ursachen`.
	func ursachen_nach_gewicht() -> Array[String]:
		var namen: Array[String] = []
		namen.assign(ursachen.keys())
		var reihenfolge: Array[String] = namen.duplicate()
		namen.sort_custom(func(a: String, b: String) -> bool:
			if ursachen[a] != ursachen[b]:
				return ursachen[a] > ursachen[b]
			return reihenfolge.find(a) < reihenfolge.find(b))
		return namen


## So viele Tage rechnet tage_bis_fall() höchstens voraus. Der Wert umfasst auch einen Fall am letzten Tag.
const PROGNOSE_HORIZONT: int = 60
## So weit dürfen zwei gleiche Rechnungen durch Rundung voneinander abweichen.
const RECHEN_TOLERANZ: float = 1e-9
## So weit dürfen die Anteile einer Mischung zusammen von 1 abweichen.
const MISCHUNG_TOLERANZ: float = 1e-9

## Feste Reihenfolge aus LINIEN, auch für die Reparatur.
var mauern: Dictionary[String, Mauer] = {}
var tuerme: Dictionary[String, Turm] = {}
var schubvorschau: Callable
var stellungen: Dictionary[String, Befestigung] = {}
var rollen: Array[String]
var arten: Array[String] = []
## Gegenrollen folgen den vorgesehenen Paarungen vor der Normierung.
var gegenarten: Dictionary[String, Array] = {}
var gegenrollen: Dictionary[String, Array] = {}
var _eigene: Array[PackedFloat64Array] = []
var _daemonen: Array[PackedFloat64Array] = []
var flugschaden: float = 0.0
var geheilt: float = 0.0
var beschworen: float = 0.0
var unterbunden: int = 0
var beschuss: float = 0.0
var abschnitte: Array[Abschnitt] = []
## Orte dieser Karte, auch nach dem Fall. Nur Kirchensiedlungen haben einen Gewinntag (0 bis zum Gewinn).
var siedlungen: Dictionary[String, Abschnitt] = {}
var gewinntag: Dictionary[String, int] = {}
## Erster Fall der zugehörigen Linie, auch nach einem gewonnenen Endkampf.
var verlusttag: Dictionary[String, int] = {}
var trupps: Array[Trupp] = []
## Alle Offiziere der Welt in der Reihenfolge ihrer ersten Befreiung, auch die in Ketten.
var offiziere: Array[Offizier] = []


## Ein einziger gefallener Hellbound. Ohne Ort liegt Alvar in Ketten.
class Legende extends Reisender:
	var name: String = SimWerte.LEGENDE
	var schutztage: int = 0
	var fundstockwerk: int = 1
	var staerke: float

	func _init() -> void:
		tempo = SimWerte.LEGENDEN_TEMPO


var legende := Legende.new()
var legendenfunde: int = 0
var schutzeinsaetze: int = 0
## Alle Durchbrüche der Welt, auch die durch Stürme.
var durchbrueche: int = 0
## Summen über alle Stürme und die Teilmenge mit passender Reserve.
var stuerme: Dictionary[String, float] = {
	"stuerme": 0.0, "sturm_verlust": 0.0, "sturm_fall": 0.0, "sturm_geschlossen": 0.0,
	"vorbereitet_stuerme": 0.0, "vorbereitet_sturm_verlust": 0.0,
	"vorbereitet_sturm_fall": 0.0, "vorbereitet_sturm_geschlossen": 0.0,
}
## Ereignisse des laufenden Tages ohne Tag, wie in Welt.bericht. Die Welt
## übernimmt sie am Ende jedes Tages (Welt.tag_vergeht).
var ereignisse: Array[Dictionary] = []
var _werte: SimWerte


func _init(werte: SimWerte) -> void:
	_werte = werte
	legende.staerke = werte.legenden_staerke
	rollen = werte.aktive_rollen()
	var menschen: Array = SimWerte.ausgangsfaktoren(false)
	var daemonen: Array = SimWerte.ausgangsfaktoren(true)
	for art: String in SimWerte.ARTEN:
		if SimWerte.ARTEN[art] in rollen and (werte.magie or art != SimWerte.MAGIER):
			arten.append(art)
	for ziel in rollen:
		var j: int = SimWerte.ROLLEN.find(ziel)
		gegenarten[ziel] = []
		gegenrollen[ziel] = []
		for art in arten:
			if menschen[SimWerte.ROLLEN.find(SimWerte.ARTEN[art])][j] > 1.0:
				gegenarten[ziel].append(art)
		for rolle in rollen:
			if daemonen[SimWerte.ROLLEN.find(rolle)][j] > 1.0:
				gegenrollen[ziel].append(rolle)
	if rollen.size() > SimWerte.KERNROLLEN.size():
		_eigene = werte.normiere(rollen, false)
		_daemonen = werte.normiere(rollen, true)
	for i in werte.abschnitte:
		for ort: String in SimWerte.LINIEN[i]:
			mauern[ort] = Mauer.new()
			stellungen[ort] = Befestigung.new()
			tuerme[ort] = Turm.new()
		var abschnitt := Abschnitt.new(i, trupps, rollen)
		if i == 0:
			for j in SimWerte.START_TRUPPS:
				stelle_auf(abschnitt.ort, werte.start_truppen / SimWerte.START_TRUPPS, SimWerte.KERNARTEN[j % SimWerte.KERNARTEN.size()])
		else:
			abschnitt.truppen_kirche = werte.start_truppen
			abschnitt.gesinnung = werte.gesinnung_kirche
		if werte.siedlungen and (i == 0 or werte.gesinnung):
			for ort in SimWerte.SIEDLUNGEN:
				if SimWerte.SIEDLUNGEN[ort] in SimWerte.LINIEN[i]:
					siedlungen[ort] = abschnitt
					verlusttag[ort] = 0
					if i != 0:
						gewinntag[ort] = 0
		abschnitt.bevoelkerung = werte.bevoelkerung_je_zone[0]
		abschnitte.append(abschnitt)


## Ein neuer Trupp dieser Art mit ihrem Tempo. Ohne `besetzen` vergibt erst
## ein späterer Aufruf von besetze() die Mauerplätze.
func stelle_auf(ort: String, staerke: float, art: String, besetzen: bool = true) -> Trupp:
	var trupp := Trupp.new(ort, staerke, art)
	trupp.tempo = _werte.tempo(art)
	trupps.append(trupp)
	if besetzen and mauern.has(ort):
		besetze(ort)
	return trupp


## Bestehende Plätze bleiben erhalten, auch nach einem Tausch. Bei gleichzeitiger
## Ankunft gilt erst die Art, dann die Reihenfolge der Trupps.
func besetze(ort: String) -> void:
	if _werte.flieger:
		_besetze(ort, tuerme[ort])
	_besetze(ort, mauern[ort])
	if _werte.belagerung:
		_besetze(ort, stellungen[ort])


func platz_von(trupp: Trupp) -> Befestigung:
	if not mauern.has(trupp.ort):
		return null
	if trupp in mauern[trupp.ort].besatzung:
		return mauern[trupp.ort]
	if trupp in tuerme[trupp.ort].besatzung:
		return tuerme[trupp.ort]
	if trupp in stellungen[trupp.ort].besatzung:
		return stellungen[trupp.ort]
	return null


func in_der_luft(trupp: Trupp) -> bool:
	return trupp.art == SimWerte.GREIFENREITER and (trupp.unterwegs() or
			(trupp.ort not in [SimWerte.BASIS, SimWerte.GREIFENHORST] and platz_von(trupp) == null))


func _besetze(ort: String, bau: Befestigung) -> void:
	if bau.besatzung.size() >= bau.plaetze():
		return
	for art in bau.arten():
		for trupp in trupps:
			if trupp.art == art and trupp.steht_in(ort) and platz_von(trupp) == null:
				mauern[ort].berechtigt.erase(trupp)
				bau.besatzung.append(trupp)
				if bau.besatzung.size() == bau.plaetze():
					return


func verblieben(ort: String) -> bool:
	if not siedlungen.has(ort):
		return false
	var abschnitt: Abschnitt = siedlungen[ort]
	var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
	return verlusttag[ort] == 0 and not abschnitt.wiederhergestellt and not abschnitt.gefallen \
			and linien.find(SimWerte.SIEDLUNGEN[ort]) >= abschnitt.linie


func jemals_eigen(ort: String) -> bool:
	return siedlungen.has(ort) and (siedlungen[ort].nummer == 0 or gewinntag[ort] > 0)


func gewinnbar(abschnitt: Abschnitt) -> bool:
	for ort in gewinntag:
		if siedlungen[ort] == abschnitt and gewinntag[ort] == 0 and verblieben(ort):
			return true
	return false


func gehalten(ort: String) -> bool:
	if ort == SimWerte.BASIS:
		return true
	if SimWerte.SIEDLUNGEN.has(ort):
		return jemals_eigen(ort) and verblieben(ort)
	for abschnitt in abschnitte:
		var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
		if not abschnitt.gefallen and linien.find(ort) >= abschnitt.linie:
			return true
	return false


## Kürzester begehbarer Weg ohne Startort (Dijkstra). Leer, wenn kein Zug möglich ist.
func weg(start: String, ziel: String) -> Array[String]:
	var route: Array[String] = []
	if start == ziel or not gehalten(start) or not gehalten(ziel):
		return route
	var offen: Array[String] = [start]
	var kosten: Dictionary[String, int] = {start: 0}
	var davor: Dictionary[String, String] = {}
	while not offen.is_empty():
		var ort: String = offen[0]
		for kandidat in offen:
			if kosten[kandidat] < kosten[ort]:
				ort = kandidat
		if ort == ziel:
			while ort != start:
				route.push_front(ort)
				ort = davor[ort]
			break
		offen.erase(ort)
		for nach: String in _werte.nachbarn[ort]:
			if nach != ziel and SimWerte.SIEDLUNGEN.has(nach):
				continue
			var tage: int = kosten[ort] + _werte.nachbarn[ort][nach]
			if (kosten.has(nach) and kosten[nach] <= tage) or not gehalten(nach):
				continue
			if not kosten.has(nach):
				offen.append(nach)
			kosten[nach] = tage
			davor[nach] = ort
	return route


## Auch das ehemalige Vorfeld ist ein gültiger Start- und Aufenthaltsort.
func aufklaerungsort(ort: String, bisher: bool = false) -> bool:
	for abschnitt in abschnitte:
		if abschnitt.gefallen and not bisher:
			continue
		if ort == abschnitt.portalort or ort == abschnitt.aufmarschraum:
			return true
		if bisher and ort == "Aufmarsch%d" % (abschnitt.nummer + 1):
			return true
	return false


func flugort(ort: String) -> bool:
	return ort == SimWerte.BASIS or mauern.has(ort) or (ort == SimWerte.GREIFENHORST and jemals_eigen(ort)) \
			or aufklaerungsort(ort, true)


func route_fuer(trupp: Trupp, ziel: String) -> Array[String]:
	if trupp.art != SimWerte.GREIFENREITER:
		return weg(trupp.ort, ziel)
	if not _werte.flieger or trupp.ort == ziel or not flugort(trupp.ort):
		return []
	if aufklaerungsort(ziel) or (gehalten(ziel) and flugort(ziel)):
		return [ziel]
	return []


func marschiere() -> void:
	if legende.unterwegs():
		legende.marsch_tage += 1
		if legende.resttage(_werte) <= 0:
			legende.ankommen(legende.zielort())
	var ankunft: Array[String] = []
	for trupp in trupps:
		if trupp.unterwegs():
			trupp.marsch_tage += 1
			if trupp.resttage(_werte) <= 0:
				trupp.ankommen(trupp.zielort())
				if mauern.has(trupp.ort) and not trupp.ort in ankunft:
					ankunft.append(trupp.ort)
	for ort in ankunft:
		besetze(ort)
	for offizier in offiziere:
		if offizier.unterwegs():
			offizier.marsch_tage += 1
			if offizier.resttage(_werte) <= 0:
				offizier.ankommen(offizier.zielort())


## Erst nach allen Rückzügen des Tages. Auf dem Hinweg entscheidet die
## erste Sperre vor dem Trupp, unabhängig von der Reihenfolge der Fälle.
func sperre(gefallene: Array[String]) -> void:
	if legende.unterwegs():
		_halte(legende, gefallene)
	for trupp in trupps:
		if trupp.unterwegs():
			if trupp.art == SimWerte.GREIFENREITER:
				_flug_umkehren(trupp, gefallene)
			else:
				_halte(trupp, gefallene)
	for offizier in offiziere:
		if not offizier.unterwegs():
			continue
		var ziel: String = offizier.zielort()
		_halte(offizier, gefallene)
		# Ein erzwungener Halt an einem besetzten oder reservierten Ort führt weiter zur Basis.
		if offizier.zielort() != ziel and belegt_von(offizier.zielort(), offizier) != null:
			_zur_basis(offizier)
	for ort in mauern:
		besetze(ort)


func _flug_umkehren(trupp: Trupp, gefallene: Array[String]) -> void:
	if trupp.zielort() not in gefallene:
		return
	if trupp.rueckweg == 0.0:
		trupp.flugziel_verloren = trupp.zielort()
		trupp.weg.clear()
		trupp.rueckweg = trupp.marsch_tage * trupp.tempo
	else:
		trupp.rueckweg -= trupp.marsch_tage * trupp.tempo
	trupp.marsch_tage = 0
	if not gehalten(trupp.ort) and not trupp.vom_vorfeld:
		trupp.weg.append(SimWerte.BASIS)
	if trupp.resttage(_werte) <= 0:
		trupp.ankommen(trupp.zielort())


func _halte(trupp: Reisender, gefallene: Array[String]) -> void:
	if trupp.rueckweg == 0.0:
		_kuerze_marsch(trupp, gefallene)
	# Auch während des Rückmarschs kann der Startort fallen.
	while trupp.rueckweg > 0.0 and not gehalten(trupp.zielort()):
		var nach: String = rueckzugslinie(trupp.zielort())
		if nach.is_empty():
			push_error("Keine Rückzugslinie für %s." % trupp.zielort())
			break
		trupp.weg.append(nach)


## Der Offizier zieht über den Ort seines Halts hinaus mit regulärer Reisezeit
## zur Basis. Unterwegs führt er keinen Ort.
func _zur_basis(offizier: Offizier) -> void:
	var halt: String = offizier.zielort()
	var route: Array[String] = weg(halt, SimWerte.BASIS)
	if route.is_empty():
		push_error("Kein Weg von %s zur Basis für Offizier %d." % [halt, offizier.nummer])
		return
	offizier.weg.append_array(route)


## Im Kern bezeichnet das ursprüngliche Stockwerk genau einen Offizier.
## Das Zahlenmodell nimmt weiter den ersten, der wieder in Ketten liegt.
func befreie_offizier(herkunft: int = 0, stockwerk: int = 1) -> Offizier:
	var gefunden: Offizier
	for offizier in offiziere:
		if offizier.in_ketten and (herkunft == 0 or offizier.herkunft == herkunft):
			gefunden = offizier
			gefunden.befreie()
			break
	if gefunden == null:
		gefunden = Offizier.new(offiziere.size() + 1, _werte.offizier_tempo)
		gefunden.herkunft = herkunft
		offiziere.append(gefunden)
	gefunden.fundstockwerk = stockwerk
	gefunden.bonus = _werte.offizier_bonus * _werte.front_massstab(stockwerk)
	return gefunden


## Fällt die Linie, liegt ihr Offizier wieder in Ketten. Liefert ihn, sonst null.
func kette_offizier(ort: String) -> Offizier:
	var offizier: Offizier = offizier_in(ort)
	if offizier != null:
		offizier.kette()
	return offizier


## Der Offizier, der diesen Frontort führt, sonst null. Am Thron führt keiner.
func offizier_in(ort: String) -> Offizier:
	if ort == SimWerte.BASIS:
		return null
	for offizier in offiziere:
		if offizier.fuehrt(ort):
			return offizier
	return null


## Der Offizier, der an diesem Frontort steht oder dorthin zieht, sonst null.
## Am Thron dürfen mehrere warten.
func belegt_von(ort: String, ausser: Offizier = null) -> Offizier:
	if ort == SimWerte.BASIS:
		return null
	for offizier in offiziere:
		if offizier != ausser and not offizier.in_ketten and offizier.zielort() == ort:
			return offizier
	return null


## Faktor auf die wirksame Stärke aller eigenen Trupps an einem Ort: mit Offizier
## um seinen Bonus höher. Je Ort wirkt höchstens einer.
func fuehrung(ort: String) -> float:
	var offizier: Offizier = offizier_in(ort)
	return 1.0 + offizier.bonus if offizier != null else 1.0


func _kuerze_marsch(trupp: Reisender, gefallene: Array[String]) -> void:
	var geschafft: float = trupp.marsch_tage * trupp.tempo
	var strecke: int = 0
	var von: String = trupp.ort
	var halt: int = 0
	var bis_halt: int = 0
	for i in trupp.weg.size():
		var ort: String = trupp.weg[i]
		strecke += _werte.nachbarn[von][ort]
		if ort in gefallene and strecke > geschafft:
			trupp.weg.resize(halt)
			if geschafft == bis_halt:
				trupp.ankommen(trupp.zielort())
			elif geschafft > bis_halt:
				trupp.ort = trupp.zielort()
				trupp.weg.clear()
				trupp.rueckweg = geschafft - bis_halt
				trupp.marsch_tage = 0
			return
		if gehalten(ort):
			halt = i + 1
			bis_halt = strecke
		von = ort


static func rueckzugslinie(ort: String) -> String:
	if SimWerte.SIEDLUNGEN.has(ort):
		return SimWerte.SIEDLUNGEN[ort]
	for linien: Array in SimWerte.LINIEN:
		var index: int = linien.find(ort)
		if index >= 0:
			return linien[index + 1] if index + 1 < linien.size() else SimWerte.BASIS
	return ""


## Liefert die Stärke, die die eigenen Trupps beim Rückzug verlieren.
func rueckzug(alt: String, neu: String) -> float:
	var vorher: float = 0.0
	for trupp in trupps:
		if trupp.steht_in(alt):
			vorher += trupp.staerke
	_verluste(alt, _werte.rueckzug_verlust)
	var verlust: float = vorher
	for trupp in trupps:
		if trupp.steht_in(alt):
			verlust -= trupp.staerke
			trupp.ort = neu
	# Die Plätze vergibt sperre(), wenn auch die Märsche gekürzt sind.
	if _werte.bremse_fluechtlinge:
		stelle_auf(neu, _werte.fluechtlinge_rekruten, SimWerte.SOLDATEN, false)
	return verlust


## Jeder Trupp am Ort verliert diesen Anteil seiner Stärke, mit `faktoren` mal
## dem Faktor seiner Art. Aufgeriebene Trupps entfallen.
func _verluste(ort: String, anteil: float, faktoren: Dictionary[String, float] = {},
		fluganteil: float = 0.0) -> float:
	var zusatz: float = 0.0
	var magierverlust: float = 0.0
	for i in range(trupps.size() - 1, -1, -1):
		var trupp: Trupp = trupps[i]
		if trupp.steht_in(ort):
			if not faktoren.is_empty() and in_reserve(trupp):
				continue
			var faktor: float = 1.0 if faktoren.is_empty() else faktoren[trupp.art]
			if fluganteil > 0.0 and ((SimWerte.ARTEN[trupp.art] == "fernkampf" and trupp not in tuerme[ort].besatzung)
					or trupp in stellungen[ort].besatzung):
				var normal: float = maxf(0.0, 1.0 - anteil * faktor)
				faktor += fluganteil * _werte.flugverschleiss
				zusatz += trupp.staerke * (normal - maxf(0.0, 1.0 - anteil * faktor))
			if faktoren.is_empty() and trupp.art == SimWerte.MAGIER:
				magierverlust += trupp.staerke * SimWerte.MAGIER_VERLUST
				trupp.staerke *= 1.0 - SimWerte.MAGIER_VERLUST
			else:
				trupp.staerke *= maxf(0.0, 1.0 - anteil * faktor)
			if trupp.staerke <= 0.0:
				mauern[ort].besatzung.erase(trupp)
				stellungen[ort].besatzung.erase(trupp)
				tuerme[ort].besatzung.erase(trupp)
				trupps.remove_at(i)
	if zusatz > 0.0:
		flugschaden += zusatz
	if magierverlust > 0.0:
		melde("magierverlust", ort, magierverlust)
	return zusatz


## Ein Budget je besetztem Ort nach dem Verschleiß aller Linien und vor allen Rückzügen.
func _heile() -> void:
	var budget: Dictionary[String, float] = {}
	for trupp in trupps:
		if trupp.art == SimWerte.PRIESTER and not trupp.unterwegs() and gehalten(trupp.ort):
			budget[trupp.ort] = SimWerte.HEILUNG
	if budget.is_empty():
		return
	for trupp in trupps:
		if not budget.has(trupp.ort) or trupp.unterwegs() or trupp.staerke >= _werte.einheit_staerke:
			continue
		var heilung: float = minf(budget[trupp.ort], _werte.einheit_staerke - trupp.staerke)
		trupp.staerke += heilung
		budget[trupp.ort] -= heilung
	for ort in budget:
		var wirkung: float = SimWerte.HEILUNG - budget[ort]
		if wirkung > 0.0:
			geheilt += wirkung
			melde("heilung", ort, wirkung)


func in_reserve(trupp: Trupp) -> bool:
	if not mauern.has(trupp.ort):
		return false
	var mauer: Mauer = mauern[trupp.ort]
	return _werte.haltung and _werte.befestigungen and mauer.haltung == SimWerte.RESERVE \
			and mauer.stufe > 0 and not trupp.unterwegs() and trupp not in mauer.besatzung \
			and trupp not in stellungen[trupp.ort].besatzung and trupp not in tuerme[trupp.ort].besatzung


func _reserve(ort: String) -> Array[Trupp]:
	var liste: Array[Trupp] = []
	if mauern[ort].haltung == SimWerte.RESERVE:
		for trupp in trupps:
			if trupp.ort == ort and trupp.art != SimWerte.KATAPULTE and in_reserve(trupp):
				liste.append(trupp)
	return liste


func _zaehle(abschnitt: Abschnitt, feld: String, menge: float = 1.0) -> void:
	stuerme[feld] += menge
	if abschnitt.vorbereitet:
		stuerme["vorbereitet_" + feld] += menge


func messende(abschnitt: Abschnitt) -> void:
	abschnitt.sturm_messung = false
	abschnitt.vorbereitet = false


func schliesse_durchbruch(abschnitt: Abschnitt) -> void:
	if legende.steht_in(abschnitt.ort):
		legende.schutztage = 0
	if abschnitt.sturm_messung:
		_zaehle(abschnitt, "sturm_geschlossen")
	messende(abschnitt)
	mauern[abschnitt.ort].berechtigt.clear()
	abschnitt.durchbruch_tage = 0


func oeffne_durchbruch(abschnitt: Abschnitt, sturm: bool = false) -> void:
	# Ein Folgesturm übernimmt den heutigen Tag. Die bisherigen Summen bleiben.
	messende(abschnitt)
	var mauer: Mauer = mauern[abschnitt.ort]
	mauer.berechtigt = _reserve(abschnitt.ort)
	if sturm:
		abschnitt.sturm_messung = true
		var passend: Array = gegenarten[leitrolle(abschnitt.mischung)]
		for trupp in mauer.berechtigt:
			if trupp.art in passend:
				abschnitt.vorbereitet = true
				break
		_zaehle(abschnitt, "stuerme")
	abschnitt.durchbruch_tage = _werte.durchbruch_dauer
	if legende.steht_in(abschnitt.ort):
		legende.schutztage = mini(SimWerte.SCHUTZTAGE, abschnitt.durchbruch_tage)
		schutzeinsaetze += 1
	durchbrueche += 1
	if sturm:
		melde("sturm", abschnitt.ort, abschnitt.sturm_druck)
	melde("durchbruch", abschnitt.ort)


## Ein Ereignis für den Kampfbericht. Bei Kontern ist `wert` die Differenz der
## Linienpunkte zur ausgewogenen Mischung, positiv für eingesparte. `vorteil` und
## `nachteil` nennen die eigenen Arten, die gegen die Mischung mehr oder weniger zählen.
func melde(art: String, ort: String, wert: float = 0.0, vorteil: PackedStringArray = [],
		nachteil: PackedStringArray = []) -> void:
	ereignisse.append({"art": art, "ort": ort, "wert": wert, "vorteil": vorteil, "nachteil": nachteil})


func zusatzverlust(abschnitt: Abschnitt, anteile: Dictionary[String, float], neuer_sturm: bool = false, neutral: bool = false) -> float:
	var reserve: Array[Trupp] = _reserve(abschnitt.ort) if neuer_sturm else mauern[abschnitt.ort].berechtigt
	if reserve.is_empty():
		return _werte.durchbruch_verlust
	var faktoren: Dictionary[String, float] = {}
	if not neutral:
		faktoren = _faktoren_je_art(anteile)
	var summe: float = 0.0
	for trupp in reserve:
		summe += _grundstaerke(trupp) if neutral else _grundstaerke(trupp) * faktoren[trupp.art]
	return maxf(_werte.reserve_untergrenze, _werte.durchbruch_verlust - summe * fuehrung(abschnitt.ort) / _werte.reserve_je_punkt)


func letzte_linie(abschnitt: Abschnitt) -> bool:
	return abschnitt.linie >= _werte.linien_je_abschnitt - 1


## Die Rolle mit dem größten Anteil. Bei gleichen Anteilen gilt die Reihenfolge der Rollen.
static func leitrolle(anteile: Dictionary[String, float]) -> String:
	var leit: String = SimWerte.ROLLEN[0]
	for rolle in SimWerte.ROLLEN:
		if anteile.has(rolle) and anteile[rolle] > anteile[leit]:
			leit = rolle
	return leit


## Leer, wenn die Mischung gilt: genau die aktiven Rollen, jeder Anteil eine
## endliche Zahl von 0 bis 1, alle zusammen 1. Sonst der Grund mit den Werten.
func pruefe_mischung(anteile: Dictionary) -> String:
	for rolle: Variant in anteile:
		if not rolle in rollen:
			return "Die Mischung nennt die unbekannte Rolle %s: %s." % [rolle, anteile]
	var summe: float = 0.0
	for rolle in rollen:
		if typeof(anteile.get(rolle)) != TYPE_FLOAT:
			return "Der Anteil der Rolle %s fehlt oder ist keine Kommazahl: %s." % [rolle, anteile]
		var anteil: float = anteile[rolle]
		if not is_finite(anteil):
			return "Der Anteil der Rolle %s ist keine endliche Zahl: %s." % [rolle, anteile]
		if anteil < 0.0 or anteil > 1.0:
			return "Der Anteil der Rolle %s liegt nicht zwischen 0 und 1: %s." % [rolle, anteile]
		summe += anteil
	if absf(summe - 1.0) > MISCHUNG_TOLERANZ:
		return "Die Anteile der Mischung ergeben zusammen %s statt 1: %s." % [summe, anteile]
	return ""


func aufgeklaert(ort: String) -> bool:
	if _werte.flieger:
		for trupp in trupps:
			if trupp.art == SimWerte.GREIFENREITER and trupp.steht_in(ort):
				return true
	return false


## Aufmarsch und Portal werden getrennt aufgeklärt. Nur das Portal
## liefert eine Vorwarnung, auch bei null offenen Portalen.
func sicht(abschnitt: Abschnitt, genau: bool = false) -> Sicht:
	var bild := Sicht.new()
	bild.leitrolle = leitrolle(abschnitt.mischung)
	bild.heer_genau = genau or not _werte.sicht or aufgeklaert(abschnitt.aufmarschraum)
	var am_portal: bool = aufgeklaert(abschnitt.portalort)
	bild.portale_sichtbar = genau or not _werte.sicht or am_portal
	if bild.portale_sichtbar:
		bild.portale = abschnitt.portale
	if am_portal and schubvorschau.is_valid():
		schubvorschau.call(abschnitt, bild)
	if _werte.magie and not abschnitt.gefallen:
		bild.beschwoerer = (abschnitt.mischung["unterstuetzung"] > 0.0 if bild.heer_genau
				else bild.leitrolle == "unterstuetzung")
		if bild.beschwoerer:
			bild.gegenmittel = SimWerte.REITER
			bild.unterbunden = _reiter_im_feld(abschnitt.ort)
	if bild.heer_genau:
		bild.heer = abschnitt.aufmarsch
		bild.anteile = abschnitt.mischung.duplicate()
		return bild
	bild.heer = roundf(abschnitt.aufmarsch / SimWerte.SICHT_RUNDUNG) * SimWerte.SICHT_RUNDUNG
	var rest: float = (1.0 - _werte.leitrolle_anteil) / (rollen.size() - 1)
	for rolle in rollen:
		bild.anteile[rolle] = _werte.leitrolle_anteil if rolle == bild.leitrolle else rest
	return bild


func _reiter_im_feld(ort: String) -> bool:
	for trupp in trupps:
		if trupp.art == SimWerte.REITER and trupp.steht_in(ort) and not in_reserve(trupp):
			return true
	return false


## Anteil am ursprünglichen Tagesdruck. Der Aufmarsch bleibt unberührt.
func _imp_zuwachs(abschnitt: Abschnitt, anteile: Dictionary[String, float]) -> float:
	if not _werte.magie or anteile["unterstuetzung"] == 0.0 or _reiter_im_feld(abschnitt.ort):
		return 0.0
	return anteile["unterstuetzung"] * SimWerte.BESCHWOERUNG


func _kampfmischung(anteile: Dictionary[String, float], zuwachs: float) -> Dictionary[String, float]:
	if zuwachs == 0.0:
		return anteile
	var kampf: Dictionary[String, float] = anteile.duplicate()
	kampf["schnelle"] += zuwachs
	for rolle in kampf:
		kampf[rolle] /= 1.0 + zuwachs
	return kampf


static func _grundstaerke(trupp: Trupp) -> float:
	return trupp.staerke * SimWerte.PRIESTER_FAKTOR if trupp.art == SimWerte.PRIESTER else trupp.staerke


## Faktor jeder eigenen Rolle gegen eine Mischung, gewichtet nach Druckanteilen.
## Mit `verschleiss` der Faktor der Mischung gegen jede eigene Rolle.
func rollenfaktoren(anteile: Dictionary[String, float], verschleiss: bool = false) -> Dictionary[String, float]:
	var faktoren: Dictionary[String, float] = {}
	var anzahl: int = rollen.size()
	var mittel: float = (_werte.konter_stark + _werte.konter_schwach + 1.0) / 3.0
	for i in anzahl:
		if not _werte.konter:
			faktoren[rollen[i]] = 1.0
			continue
		if anzahl > SimWerte.KERNROLLEN.size():
			var summe: float = 0.0
			for j in anzahl:
				var faktor: float = _daemonen[j][i] if verschleiss else _eigene[i][j]
				summe += anteile[rollen[j]] * faktor
			faktoren[rollen[i]] = summe
			continue
		# Exakte Rechenfolge aus T58, auch für die CSV-Referenz.
		var geschlagen: float = anteile[rollen[(i + 1) % anzahl]]
		var ueberlegen: float = anteile[rollen[(i + anzahl - 1) % anzahl]]
		var stark: float = ueberlegen if verschleiss else geschlagen
		var schwach: float = geschlagen if verschleiss else ueberlegen
		faktoren[rollen[i]] = (stark * _werte.konter_stark + schwach * _werte.konter_schwach + anteile[rollen[i]]) / mittel
	return faktoren


## Die Faktoren aus rollenfaktoren() je eigener Art.
func _faktoren_je_art(anteile: Dictionary[String, float], verschleiss: bool = false) -> Dictionary[String, float]:
	var je_rolle: Dictionary[String, float] = rollenfaktoren(anteile, verschleiss)
	var je_art: Dictionary[String, float] = {}
	for art in arten:
		je_art[art] = je_rolle[SimWerte.ARTEN[art]]
	return je_art


## Stärke der anwesenden eigenen Trupps je Rolle, in der Reihenfolge von SimWerte.ROLLEN.
func staerke_je_rolle(abschnitt: Abschnitt) -> Array[float]:
	var staerken: Array[float] = []
	staerken.resize(SimWerte.ROLLEN.size())
	staerken.fill(0.0)
	var ort: String = abschnitt.ort
	for trupp in trupps:
		if trupp.steht_in(ort):
			staerken[SimWerte.ROLLEN.find(SimWerte.ARTEN[trupp.art])] += _grundstaerke(trupp)
	return staerken


func verteidigung(abschnitt: Abschnitt) -> float:
	return _verteidigung(abschnitt, abschnitt.mischung)


## Der tatsächliche Abzug zählt vor der Sturmwahl, auch wenn der Fürst
## danach an derselben Linie neu sammelt oder stürmt.
func beschiesse_aufmarsch() -> void:
	if not _werte.belagerung or not _werte.befestigungen:
		return
	for abschnitt in abschnitte:
		if abschnitt.gefallen or abschnitt.aufmarsch <= 0.0:
			continue
		var stellung: Befestigung = stellungen[abschnitt.ort]
		if stellung.besatzung.is_empty():
			continue
		var staerke: float = 0.0
		for trupp in stellung.besatzung:
			staerke += trupp.staerke
		var faktor: float = rollenfaktoren(abschnitt.mischung)["belagerung"]
		var abzug: float = minf(abschnitt.aufmarsch, staerke * faktor * fuehrung(abschnitt.ort) * _werte.beschuss)
		if abzug > 0.0:
			abschnitt.aufmarsch -= abzug
			beschuss += abzug
			melde("beschuss", abschnitt.ort, abzug)


func _verteidigt(trupp: Trupp, ort: String) -> bool:
	if not trupp.steht_in(ort):
		return false
	if trupp.art == SimWerte.KATAPULTE:
		return _werte.befestigungen and trupp in stellungen[ort].besatzung
	return not in_reserve(trupp)


## Verteidigung gegen ein Heer mit diesen Anteilen: Jeder eigene Trupp zählt
## für sich mit dem Faktor seiner Rolle, damit ein weiterer Trupp sie nie senkt.
func _verteidigung(abschnitt: Abschnitt, anteile: Dictionary[String, float], schlachttag: bool = false) -> float:
	if not _werte.konter:
		return _verteidigung_mit(abschnitt, _ohne_konter(abschnitt), schlachttag)
	var eigene: float = 0.0
	var faktoren: Dictionary[String, float] = {}
	var ort: String = abschnitt.ort
	for trupp in trupps:
		if _verteidigt(trupp, ort):
			# Die Faktoren braucht nur ein Ort mit eigenen Trupps.
			if faktoren.is_empty():
				faktoren = _faktoren_je_art(anteile)
			eigene += _grundstaerke(trupp) * faktoren[trupp.art] * _platzfaktor(trupp)
	return _verteidigung_mit(abschnitt, eigene, schlachttag)


func _platzfaktor(trupp: Trupp) -> float:
	if _werte.befestigungen and trupp in tuerme[trupp.ort].besatzung and SimWerte.ARTEN[trupp.art] == "fernkampf":
		return SimWerte.TURM_FAKTOR
	return SimWerte.MAUER_FAKTOR if _werte.befestigungen and trupp in mauern[trupp.ort].besatzung else 1.0


func _ohne_konter(abschnitt: Abschnitt) -> float:
	var eigene: float = 0.0
	var ort: String = abschnitt.ort
	for trupp in trupps:
		if _verteidigt(trupp, ort):
			eigene += _grundstaerke(trupp)
	if _werte.befestigungen:
		for trupp in mauern[abschnitt.ort].besatzung:
			eigene += _grundstaerke(trupp) * (SimWerte.MAUER_FAKTOR - 1.0)
		for trupp in tuerme[ort].besatzung:
			eigene += _grundstaerke(trupp) * (_platzfaktor(trupp) - 1.0)
	return eigene


func _verteidigung_mit(abschnitt: Abschnitt, eigene: float, schlachttag: bool = false) -> float:
	var bau: float = mauern[abschnitt.ort].punkte() if _werte.befestigungen else abschnitt.befestigung
	var truppen: float = eigene * fuehrung(abschnitt.ort)
	var staerke: float = truppen + abschnitt.truppen_kirche + bau + abschnitt.held_heute
	if legende.steht_in(abschnitt.ort):
		staerke += legende.staerke
	if schlachttag:
		abschnitt.schutz = truppen / staerke if staerke > 0.0 else 0.0
	return maxf(staerke * _kurze_front(abschnitt), 1.0)


func druck(abschnitt: Abschnitt, grunddruck: float, faktor: float) -> float:
	var sturm: float = abschnitt.sturm_druck if abschnitt.sturm_tage > 0 else 0.0
	return (grunddruck + abschnitt.portale * _werte.portal_druck + sturm) * faktor


func verlust(druck_wert: float, verteidigung_wert: float) -> float:
	return 100.0 / _werte.haltetage_bei_gleichstand * pow(maxf(druck_wert, 0.0) / verteidigung_wert, _werte.verlust_exponent)


## Tage, bis die aktive Linie fällt, wenn alles bleibt, wie es die Menschen
## sehen (sicht()): ohne künftige Schübe, Stürme und Durchbrüche. Laufende zählen nur
## für ihre Resttage. Mit `genau` rechnet die Prognose mit den tatsächlichen Werten.
func tage_bis_fall(abschnitt: Abschnitt, grunddruck: float, faktor: float, genau: bool = false) -> float:
	return _tage_bis_fall(abschnitt, sicht(abschnitt, genau), grunddruck, faktor,
			abschnitt.sturm_tage, abschnitt.sturm_druck, abschnitt.durchbruch_tage)


## Wie tage_bis_fall(), falls das Heer, das sich sichtbar vor dem Abschnitt sammelt, heute
## stürmt und die Linie bricht (Fuerst.handle). Beide Zahlen zusammen sind die Spanne der
## Prognose. Ohne ein Heer, das stürmen kann, sind sie gleich.
func tage_bis_fall_bei_sturm(abschnitt: Abschnitt, grunddruck: float, faktor: float, genau: bool = false) -> float:
	var bild: Sicht = sicht(abschnitt, genau)
	if abschnitt.sturm_tage > 0 or bild.heer < _werte.sturm_minimum:
		return _tage_bis_fall(abschnitt, bild, grunddruck, faktor,
				abschnitt.sturm_tage, abschnitt.sturm_druck, abschnitt.durchbruch_tage)
	return _tage_bis_fall(abschnitt, bild, grunddruck, faktor, _werte.sturm_dauer,
			bild.heer * _werte.sturm_wirkung, _werte.durchbruch_dauer, true)


func _tage_bis_fall(abschnitt: Abschnitt, bild: Sicht, grunddruck: float, faktor: float,
		sturm_tage: int, sturm_druck: float, durchbruch_tage: int, neuer_sturm: bool = false) -> float:
	var zuwachs: float = _imp_zuwachs(abschnitt, bild.anteile) if bild.beschwoerer else 0.0
	var kampf: Dictionary[String, float] = _kampfmischung(bild.anteile, zuwachs)
	var zusatz: float = zusatzverlust(abschnitt, kampf, neuer_sturm) if durchbruch_tage > 0 else 0.0
	var zustand: float = abschnitt.zustand
	var staerke: float = _verteidigung(abschnitt, kampf)
	var schutz: int = 0
	if legende.steht_in(abschnitt.ort):
		schutz = SimWerte.SCHUTZTAGE if neuer_sturm else legende.schutztage
	var ohne_sturm: float = (grunddruck + bild.portale * _werte.portal_druck) * faktor
	var tage: int = 0
	while zustand > 0.0 and tage < PROGNOSE_HORIZONT:
		var sturm: float = sturm_druck * faktor if tage < sturm_tage else 0.0
		zustand -= verlust((ohne_sturm + sturm) * (1.0 + zuwachs), staerke)
		if schutz <= tage and tage < durchbruch_tage:
			zustand -= zusatz
		tage += 1
	return float(tage)


class Tageskampf:
	var zuwachs: float
	var mischung: Dictionary[String, float]
	var staerke: float


## Tatsächliche Lage für Schlacht und Heldenwahl. Nur die Schlacht schreibt den Schutz.
func tageskampf(abschnitt: Abschnitt, schlachttag: bool = false) -> Tageskampf:
	var kampf := Tageskampf.new()
	kampf.zuwachs = _imp_zuwachs(abschnitt, abschnitt.mischung)
	kampf.mischung = _kampfmischung(abschnitt.mischung, kampf.zuwachs)
	kampf.staerke = _verteidigung(abschnitt, kampf.mischung, schlachttag)
	return kampf


## Berechnet die Schlacht eines Tages. Liefert die Abschnitte, deren aktive Linie heute fällt.
func schlacht(grunddruck: float, grunddruck_anfang: float, faktor: float, rng: RandomNumberGenerator) -> Array[Abschnitt]:
	var gefallene: Array[Abschnitt] = []
	for abschnitt in abschnitte:
		if abschnitt.gefallen:
			continue
		var tag: Tageskampf = tageskampf(abschnitt, true)
		var zuwachs: float = tag.zuwachs
		var kampf: Dictionary[String, float] = tag.mischung
		var staerke: float = tag.staerke
		var sturm: float = abschnitt.sturm_druck if abschnitt.sturm_tage > 0 else 0.0
		var portale: float = abschnitt.portale * _werte.portal_druck
		var gesamt: float = druck(abschnitt, grunddruck, faktor)
		if _werte.magie and abschnitt.mischung["unterstuetzung"] > 0.0 and gesamt > 0.0:
			var staerke_imps: float = gesamt * zuwachs
			var genau: bool = not _werte.sicht or abschnitt.held_heute > 0.0 or aufgeklaert(abschnitt.aufmarschraum)
			if zuwachs > 0.0:
				beschworen += staerke_imps
			else:
				unterbunden += 1
			if genau or leitrolle(abschnitt.mischung) == "unterstuetzung":
				melde("beschwoerung" if zuwachs > 0.0 else "unterbunden", abschnitt.ort, staerke_imps if genau else 0.0)
				ereignisse[-1]["genau"] = genau
		var grundlast: float = gesamt
		gesamt *= 1.0 + zuwachs
		var heute: float = verlust(gesamt, staerke)
		var vorher: float = abschnitt.zustand
		abschnitt.zustand -= heute
		# Am Durchbruch kämpft die Reserve. Was sie gegen die Mischung gegenüber
		# einer ausgewogenen einspart, nennt der Kampfbericht beim Konter mit.
		var reserve_eingespart: float = 0.0
		var reserve_heute: Array[Trupp] = []
		if abschnitt.durchbruch_tage > 0:
			var zusatz: float = zusatzverlust(abschnitt, kampf)
			if legende.schutztage > 0 and legende.steht_in(abschnitt.ort):
				legende.schutztage -= 1
				melde("legendenschutz", abschnitt.ort, minf(zusatz, maxf(0.0, abschnitt.zustand)))
				ereignisse[-1]["name"] = legende.name
				zusatz = 0.0
			else:
				reserve_eingespart = zusatzverlust(abschnitt, kampf, false, true) - zusatz
			if absf(reserve_eingespart) > RECHEN_TOLERANZ:
				reserve_heute = mauern[abschnitt.ort].berechtigt.duplicate()
			abschnitt.zustand -= zusatz
			abschnitt.ursachen["durchbrueche"] += zusatz
			abschnitt.durchbruch_tage -= 1
			if abschnitt.sturm_messung:
				_zaehle(abschnitt, "sturm_verlust", vorher - maxf(0.0, abschnitt.zustand))
				if abschnitt.zustand <= 0.0:
					_zaehle(abschnitt, "sturm_fall")
			if abschnitt.durchbruch_tage == 0 or abschnitt.zustand <= 0.0:
				messende(abschnitt)
				mauern[abschnitt.ort].berechtigt.clear()
		elif rng.randf() < _werte.durchbruch_chance * gesamt / staerke:
			oeffne_durchbruch(abschnitt)
		# Ursachen: Mehrverlust gegenüber demselben Tag ohne die jeweilige Ursache.
		var soll: float = _werte.start_truppen * _kurze_front(abschnitt)
		abschnitt.ursachen["stuerme"] += heute - verlust(gesamt - sturm * faktor * (1.0 + zuwachs), staerke)
		abschnitt.ursachen["portale"] += heute - verlust(gesamt - portale * faktor * (1.0 + zuwachs), staerke)
		abschnitt.ursachen["schuebe"] += heute - verlust(gesamt - (grunddruck - grunddruck_anfang) * faktor * (1.0 + zuwachs), staerke)
		abschnitt.ursachen["truppenmangel"] += heute - verlust(gesamt, maxf(staerke, soll))
		if _werte.konter:
			# Gegen eine ausgewogene Mischung zählt jeder Trupp einfach.
			var einfach: float = _verteidigung_mit(abschnitt, _ohne_konter(abschnitt))
			# Rundungsrauschen einer ausgewogenen Aufstellung ist kein Mehrverlust.
			var mehr: float = heute - verlust(gesamt, einfach)
			abschnitt.ursachen["konter"] += mehr if mehr > RECHEN_TOLERANZ else 0.0
			# Die Ursache „Konter“ bleibt ohne den Durchbruch, den zählt „durchbrueche“.
			var eingespart: float = reserve_eingespart - mehr
			if absf(eingespart) >= SimWerte.KONTER_BERICHT_MINIMUM:
				_melde_konter(abschnitt, eingespart, reserve_heute, kampf)
		var verschleiss: float = heute / 100.0 * _werte.verschleiss_truppen
		var flugverlust: float = _verluste(abschnitt.ort, verschleiss, _faktoren_je_art(kampf, true), kampf.get("flieger", 0.0))
		if flugverlust > 0.0 and (not _werte.sicht or abschnitt.held_heute > 0.0 or aufgeklaert(abschnitt.aufmarschraum)
				or leitrolle(abschnitt.mischung) == "flieger"):
			melde("flugschaden", abschnitt.ort, flugverlust)
		abschnitt.truppen_kirche *= maxf(0.0, 1.0 - verschleiss)
		if _werte.befestigungen:
			_belagerung(abschnitt, maxf(grundlast, 0.0))
		else:
			abschnitt.befestigung *= 1.0 - _werte.befestigung_verfall_je_tag
		if abschnitt.sturm_tage > 0:
			abschnitt.sturm_tage -= 1
		if abschnitt.zustand <= 0.0:
			gefallene.append(abschnitt)
	if _werte.magie:
		_heile()
	return gefallene


func _belagerung(abschnitt: Abschnitt, druck_gesamt: float) -> void:
	var ort: String = abschnitt.ort
	if mauern[ort].stufe == 0 and stellungen[ort].stufe == 0 and tuerme[ort].stufe == 0:
		return
	var brecher: float = druck_gesamt * abschnitt.mischung["fussvolk"] * _werte.brecher_schaden
	var daemon: float = 0.0
	if _werte.belagerung:
		daemon = druck_gesamt * abschnitt.mischung["belagerung"] * _werte.belagerungsdaemon_schaden
	var ursachen: PackedStringArray = []
	if brecher > 0.0:
		ursachen.append("fussvolk")
	if daemon > 0.0:
		ursachen.append("belagerung")
	for bau: Befestigung in [mauern[ort], stellungen[ort], tuerme[ort]]:
		if bau.stufe == 0:
			continue
		var schaden: float = minf(bau.zustand, brecher + daemon)
		var art: String = "mauer" if bau is Mauer else ("turm" if bau is Turm else "stellung")
		if schaden > 0.0:
			bau.zustand -= schaden
			melde("schaden", ort, schaden)
			ereignisse[-1]["bau"] = art
			ereignisse[-1]["ursachen"] = ursachen
		if bau.zustand <= 0.0:
			melde(art, ort, bau.stufe)
			bau.zerstoere()
	if abschnitt.zustand > 0.0:
		besetze(ort)


## Die eigenen Arten an der aktiven Linie und die der Reserve, die heute am
## Durchbruch kämpft, die gegen die Mischung mehr oder weniger als einfach
## zählen, mit der Differenz der Linienpunkte des Tages.
func _melde_konter(abschnitt: Abschnitt, eingespart: float, reserve: Array[Trupp], kampf: Dictionary[String, float]) -> void:
	var faktoren: Dictionary[String, float] = _faktoren_je_art(kampf)
	var vorteil: PackedStringArray = []
	var nachteil: PackedStringArray = []
	var beteiligt: Array[Trupp] = []
	for trupp in trupps:
		if _verteidigt(trupp, abschnitt.ort):
			beteiligt.append(trupp)
	beteiligt.append_array(reserve)
	for trupp in beteiligt:
		if faktoren[trupp.art] > 1.0 + RECHEN_TOLERANZ and trupp.art not in vorteil:
			vorteil.append(trupp.art)
		elif faktoren[trupp.art] < 1.0 - RECHEN_TOLERANZ and trupp.art not in nachteil:
			nachteil.append(trupp.art)
	melde("konter", abschnitt.ort, eingespart, vorteil, nachteil)


## Bremsende Regel: Hinter jeder aufgegebenen Linie ist die Front kürzer und hält besser.
func _kurze_front(abschnitt: Abschnitt) -> float:
	if not _werte.bremse_kurze_front:
		return 1.0
	return 1.0 + _werte.kurze_front_bonus * abschnitt.linie
