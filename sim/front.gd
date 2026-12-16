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
var stellungen: Dictionary[String, Befestigung] = {}
var rollen: Array[String]
var arten: Array[String] = []
## Gegenrollen folgen den vorgesehenen Paarungen vor der Normierung.
var gegenarten: Dictionary[String, Array] = {}
var gegenrollen: Dictionary[String, Array] = {}
var _eigene: Array[PackedFloat64Array] = []
var _daemonen: Array[PackedFloat64Array] = []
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
	rollen = werte.aktive_rollen()
	var menschen: Array = SimWerte.ausgangsfaktoren(false)
	var daemonen: Array = SimWerte.ausgangsfaktoren(true)
	for art: String in SimWerte.ARTEN:
		if SimWerte.ARTEN[art] in rollen:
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
	_besetze(ort, mauern[ort])
	if _werte.belagerung:
		_besetze(ort, stellungen[ort])


func _besetze(ort: String, bau: Befestigung) -> void:
	if bau.besatzung.size() >= bau.plaetze():
		return
	for art in bau.arten():
		for trupp in trupps:
			if trupp.art == art and trupp.steht_in(ort) and not trupp in bau.besatzung:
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


func marschiere() -> void:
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
	for trupp in trupps:
		if trupp.unterwegs():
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


## Ein befreiter Offizier kommt am Thron an: zuerst einer, der wieder in Ketten
## liegt, mit seiner Identität, sonst ein neuer.
func befreie_offizier() -> Offizier:
	for offizier in offiziere:
		if offizier.in_ketten:
			offizier.befreie()
			return offizier
	var neu := Offizier.new(offiziere.size() + 1, _werte.offizier_tempo)
	offiziere.append(neu)
	return neu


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
## um SimWerte.offizier_bonus höher. Je Ort wirkt höchstens einer.
func fuehrung(ort: String) -> float:
	return 1.0 + _werte.offizier_bonus if offizier_in(ort) != null else 1.0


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
func _verluste(ort: String, anteil: float, faktoren: Dictionary[String, float] = {}) -> void:
	for i in range(trupps.size() - 1, -1, -1):
		var trupp: Trupp = trupps[i]
		if trupp.steht_in(ort):
			if not faktoren.is_empty() and in_reserve(trupp):
				continue
			var faktor: float = 1.0 if faktoren.is_empty() else faktoren[trupp.art]
			trupp.staerke *= maxf(0.0, 1.0 - anteil * faktor)
			if trupp.staerke <= 0.0:
				mauern[ort].besatzung.erase(trupp)
				stellungen[ort].besatzung.erase(trupp)
				trupps.remove_at(i)


func in_reserve(trupp: Trupp) -> bool:
	if not mauern.has(trupp.ort):
		return false
	var mauer: Mauer = mauern[trupp.ort]
	return _werte.haltung and _werte.befestigungen and mauer.haltung == SimWerte.RESERVE \
			and mauer.stufe > 0 and not trupp.unterwegs() and trupp not in mauer.besatzung \
			and trupp not in stellungen[trupp.ort].besatzung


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
		summe += trupp.staerke if neutral else trupp.staerke * faktoren[trupp.art]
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


## Was die Menschen vor der Linie sehen: die Leitrolle und die Größe des Heers,
## gerundet. Die Anteile sind aus Leitrolle und mittlerem Anteil geschätzt,
## Portale bleiben verborgen. Genau gelten die tatsächlichen Werte: an dem
## Durchbruch, den der Held verteidigt, und ohne die Regel überall.
func sicht(abschnitt: Abschnitt, genau: bool = false) -> Sicht:
	var bild := Sicht.new()
	bild.leitrolle = leitrolle(abschnitt.mischung)
	if genau or not _werte.sicht:
		bild.heer = abschnitt.aufmarsch
		bild.portale = abschnitt.portale
		bild.anteile = abschnitt.mischung
		return bild
	bild.heer = roundf(abschnitt.aufmarsch / SimWerte.SICHT_RUNDUNG) * SimWerte.SICHT_RUNDUNG
	var rest: float = (1.0 - _werte.leitrolle_anteil) / (rollen.size() - 1)
	for rolle in rollen:
		bild.anteile[rolle] = _werte.leitrolle_anteil if rolle == bild.leitrolle else rest
	return bild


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
			staerken[SimWerte.ROLLEN.find(SimWerte.ARTEN[trupp.art])] += trupp.staerke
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
			eigene += trupp.staerke * faktoren[trupp.art] * _platzfaktor(trupp)
	return _verteidigung_mit(abschnitt, eigene, schlachttag)


func _platzfaktor(trupp: Trupp) -> float:
	return SimWerte.MAUER_FAKTOR if _werte.befestigungen and trupp in mauern[trupp.ort].besatzung else 1.0


func _ohne_konter(abschnitt: Abschnitt) -> float:
	var eigene: float = 0.0
	var ort: String = abschnitt.ort
	for trupp in trupps:
		if _verteidigt(trupp, ort):
			eigene += trupp.staerke
	if _werte.befestigungen:
		for trupp in mauern[abschnitt.ort].besatzung:
			eigene += trupp.staerke * (SimWerte.MAUER_FAKTOR - 1.0)
	return eigene


func _verteidigung_mit(abschnitt: Abschnitt, eigene: float, schlachttag: bool = false) -> float:
	var bau: float = mauern[abschnitt.ort].punkte() if _werte.befestigungen else abschnitt.befestigung
	var truppen: float = eigene * fuehrung(abschnitt.ort)
	var staerke: float = truppen + abschnitt.truppen_kirche + bau + abschnitt.held_heute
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
	var zusatz: float = zusatzverlust(abschnitt, bild.anteile, neuer_sturm) if durchbruch_tage > 0 else 0.0
	var zustand: float = abschnitt.zustand
	var staerke: float = _verteidigung(abschnitt, bild.anteile)
	var ohne_sturm: float = (grunddruck + bild.portale * _werte.portal_druck) * faktor
	var tage: int = 0
	while zustand > 0.0 and tage < PROGNOSE_HORIZONT:
		var sturm: float = sturm_druck * faktor if tage < sturm_tage else 0.0
		zustand -= verlust(ohne_sturm + sturm, staerke)
		if tage < durchbruch_tage:
			zustand -= zusatz
		tage += 1
	return float(tage)


## Berechnet die Schlacht eines Tages. Liefert die Abschnitte, deren aktive Linie heute fällt.
func schlacht(grunddruck: float, grunddruck_anfang: float, faktor: float, rng: RandomNumberGenerator) -> Array[Abschnitt]:
	var gefallene: Array[Abschnitt] = []
	for abschnitt in abschnitte:
		if abschnitt.gefallen:
			continue
		var staerke: float = _verteidigung(abschnitt, abschnitt.mischung, true)
		var sturm: float = abschnitt.sturm_druck if abschnitt.sturm_tage > 0 else 0.0
		var portale: float = abschnitt.portale * _werte.portal_druck
		var gesamt: float = druck(abschnitt, grunddruck, faktor)
		var heute: float = verlust(gesamt, staerke)
		var vorher: float = abschnitt.zustand
		abschnitt.zustand -= heute
		# Am Durchbruch kämpft die Reserve. Was sie gegen die Mischung gegenüber
		# einer ausgewogenen einspart, nennt der Kampfbericht beim Konter mit.
		var reserve_eingespart: float = 0.0
		var reserve_heute: Array[Trupp] = []
		if abschnitt.durchbruch_tage > 0:
			var zusatz: float = zusatzverlust(abschnitt, abschnitt.mischung)
			reserve_eingespart = zusatzverlust(abschnitt, abschnitt.mischung, false, true) - zusatz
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
		abschnitt.ursachen["stuerme"] += heute - verlust(gesamt - sturm * faktor, staerke)
		abschnitt.ursachen["portale"] += heute - verlust(gesamt - portale * faktor, staerke)
		abschnitt.ursachen["schuebe"] += heute - verlust(gesamt - (grunddruck - grunddruck_anfang) * faktor, staerke)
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
				_melde_konter(abschnitt, eingespart, reserve_heute)
		var verschleiss: float = heute / 100.0 * _werte.verschleiss_truppen
		_verluste(abschnitt.ort, verschleiss, _faktoren_je_art(abschnitt.mischung, true))
		abschnitt.truppen_kirche *= maxf(0.0, 1.0 - verschleiss)
		if _werte.befestigungen:
			_belagerung(abschnitt, maxf(gesamt, 0.0))
		else:
			abschnitt.befestigung *= 1.0 - _werte.befestigung_verfall_je_tag
		if abschnitt.sturm_tage > 0:
			abschnitt.sturm_tage -= 1
		if abschnitt.zustand <= 0.0:
			gefallene.append(abschnitt)
	return gefallene


func _belagerung(abschnitt: Abschnitt, druck_gesamt: float) -> void:
	var ort: String = abschnitt.ort
	if mauern[ort].stufe == 0 and stellungen[ort].stufe == 0:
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
	for bau: Befestigung in [mauern[ort], stellungen[ort]]:
		if bau.stufe == 0:
			continue
		var schaden: float = minf(bau.zustand, brecher + daemon)
		var art: String = "mauer" if bau is Mauer else "stellung"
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
func _melde_konter(abschnitt: Abschnitt, eingespart: float, reserve: Array[Trupp]) -> void:
	var faktoren: Dictionary[String, float] = _faktoren_je_art(abschnitt.mischung)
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
