class_name Bot
extends Entscheider
## Spielt den Spieler. Er wählt die Einsätze des Helden nach Profil und
## Strategie. Unabhängig davon legt die Frontvariante seine Befehle fest.
## Für die Befehle an der Front rechnet er nur mit dem, was die Menschen sehen
## (Front.sicht). Die Einsätze des Helden wählt er nach der tatsächlichen Lage.
##
## Bewertet wird in Linienpunkten: wie viel Zustand der Front ein Einsatz
## voraussichtlich bewahrt, umgerechnet auf einen Tag.

## Die drei Strategien des Umsetzungsplans. "untaetig" schickt den Helden nie
## los und zeigt, wie lange die Front ohne ihn hält.
const STRATEGIEN: Array[String] = ["verteidigen", "hoelle", "gemischt"]
const ERLAUBT: Dictionary = {
	"verteidigen": ["verteidigen", "warten"],
	"hoelle": ["energie", "nachschub", "portal", "fuerst", "warten"],
	"gemischt": ["verteidigen", "energie", "nachschub", "portal", "fuerst", "warten"],
	"untaetig": ["warten"],
}

const WIE_HEUTE: String = "wie_heute"
const FAUL: String = "faul"
const KONTERT: String = "kontert"
const FRONTEN: Array[String] = [WIE_HEUTE, FAUL, KONTERT]

var strategie: String
var frontvariante: String
## Anteil der Beute aus der Hölle, den der Bot als Erz sammelt (SimWerte.bot_anteil_front).
var anteil_front: float
var _werte: SimWerte

var _prognose: Array[float] = []
var _wichtigkeit: Array[float] = []
var _knappste_letzte_linie: float = INF
var _grunddruck: float = 0.0
var _faktor: float = 1.0


func _init(welt_rng: RandomNumberGenerator, werte: SimWerte, bot_strategie: String,
		variante: String = WIE_HEUTE) -> void:
	assert(ERLAUBT.has(bot_strategie), "Unbekannte Strategie: %s" % bot_strategie)
	assert(variante in FRONTEN, "Unbekannte Frontvariante: %s" % variante)
	frontvariante = variante
	rng = welt_rng
	_werte = werte
	strategie = bot_strategie
	schaerfe = werte.bot_schaerfe
	anteil_front = werte.bot_anteil_front


func erlaubt(art: String) -> bool:
	return art in ERLAUBT[strategie]


func waehle(welt: Welt, optionen: Array[Option]) -> Option:
	_lage_erfassen(welt, true)
	return super.waehle(welt, optionen)


func bewerte(welt: Welt, option: Option) -> float:
	var held: SimHeld = welt.held
	var werte: SimWerte = welt.werte
	if option.art == "warten":
		return 0.0
	if option.art == "verteidigen":
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
		var kampf: Front.Tageskampf = welt.front.tageskampf(abschnitt)
		var staerke: float = kampf.staerke
		var druck: float = welt.front.druck(abschnitt, _grunddruck, _faktor) * (1.0 + kampf.zuwachs)
		var entlastung: float = welt.front.verlust(druck, staerke) - welt.front.verlust(druck, staerke + held.verteidigungsstaerke())
		# Ein geschlossener Durchbruch erspart dessen restlichen Zusatzverlust.
		var schutz: int = welt.front.legende.schutztage if welt.front.legende.steht_in(abschnitt.ort) else 0
		var rest: int = maxi(0, abschnitt.durchbruch_tage - maxi(1, schutz))
		var geschlossen: float = werte.verteidigung_reparatur + welt.front.zusatzverlust(abschnitt, kampf.mischung) * rest
		# Dazu die erwartete Energie des Helden aus dem Einsatz.
		var gewinn: float = (entlastung + _erfolg(held, 0) * geschlossen) * _wichtigkeit[option.ziel] \
				+ werte.verteidigung_energie * _beuteanteil(held, 0) * _energiewert()
		return _je_tag(welt, gewinn, 1, 0)
	# Einsätze in der Hölle: Wirkung und Befreite bei Erfolg, dazu die erwartete Beute, abzüglich Übergang.
	var tiefe: int = option.tiefe
	var dauer: int = tiefe
	var wirkung: float = 0.0
	var erfolg: float = _erfolg(held, tiefe)
	match option.art:
		"nachschub":
			var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
			wirkung = abschnitt.aufmarsch * werte.nachschub_wirkung[tiefe] * werte.sturm_wirkung \
					* werte.sturm_dauer * _verlust_je_druck(welt, abschnitt) * _wichtigkeit[option.ziel]
		"portal":
			var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
			dauer = werte.portal_tage
			wirkung = werte.portal_druck * _verlust_je_druck(welt, abschnitt) * werte.bot_portal_resttage \
					* _wichtigkeit[option.ziel] + werte.bot_tatwert
		"fuerst":
			dauer = werte.fuerst_tage
			wirkung = werte.bot_siegwert
			erfolg = (1.0 - held.todeschance(tiefe)) * held.fuerst_chance()
	var beute: float = werte.beute[tiefe] * werte.beute_anteil[option.art] * _beuteanteil(held, tiefe)
	var kosten: float = 0.0 if option.art == "portal" else welt.uebergangskosten(tiefe)
	# Befreite bringen Versorgung für neue Trupps, ohne Versorgung Erz. Ohne
	# Produktionsort verstärkt ihre Versorgung die Front nicht.
	var befreit: float = erfolg * welt.gefangene * werte.befreiung_anteil[tiefe] * werte.bot_staerkewert
	if werte.gefangene_aktiv:
		var nutzbar: bool = werte.befreite_aktiv and (not werte.versorgung_aktiv or welt.hat_produktion())
		befreit = welt.staerke_aus_befreiten(befreit) if nutzbar else 0.0
	var gewinn: float = erfolg * wirkung + (beute - kosten) * _energiewert() + befreit
	# Wer geht, während eine letzte Linie zu fallen droht, riskiert die Welt.
	if _knappste_letzte_linie <= dauer:
		gewinn *= 0.1
	elif _knappste_letzte_linie <= dauer + 2:
		gewinn *= 0.5
	return _je_tag(welt, gewinn, dauer, tiefe)


## Der Strategie-Teil: das Erz der Basis verbauen, den Helden aufsteigen lassen,
## bessere Gegenstände anlegen, bei drohendem Fall einer letzten Linie die Kirche um Hilfe bitten.
func verwalte(welt: Welt) -> void:
	for trupp in welt.reserve_trupps():
		var abschnitt: Front.Abschnitt = zuweisung(welt)
		if abschnitt != null:
			var ziel: String = abschnitt.ort
			if trupp.art == SimWerte.GREIFENREITER and frontvariante != FAUL:
				ziel = abschnitt.portalort
				for anderer in welt.front.trupps:
					if anderer.zielort() == ziel:
						ziel = abschnitt.aufmarschraum
						break
			_gilt(welt.ziehe([trupp], ziel))
	if welt.front.legende.steht_in(SimWerte.BASIS):
		var ziel: Front.Abschnitt = zuweisung(welt)
		if ziel != null and not ziel.gefallen:
			_gilt(welt.sende_legende(ziel.ort))
	for offizier in welt.wartende_offiziere():
		var ort: String = _offizier_ziel(welt)
		if ort.is_empty():
			break
		_gilt(welt.sende_offizier(offizier, ort))
	var werte: SimWerte = welt.werte
	if frontvariante == FAUL:
		pruefe_auftrag(welt)
	else:
		_lage_erfassen(welt, false)
		if frontvariante == KONTERT:
			_kontere(welt)
			haltung_setzen(welt)
		else:
			_werkstatt(welt)
			if werte.bot_verlegt:
				_verlege(welt)
	var erz: float = welt.erz - _aufpreis(welt)
	if werte.befestigungen:
		if frontvariante == FAUL:
			bauauftrag(welt)
		else:
			_stellungen(welt, erz)
			if werte.flieger:
				_baue_turm(welt, welt.erz - _aufpreis(welt))
			_baue_mauer(welt, welt.erz - _aufpreis(welt))
	elif erz > 0.0:
		var ziel: Front.Abschnitt = zuweisung(welt)
		if ziel != null:
			_gilt(welt.befestige(ziel.nummer, erz))
	# Wer in die Hölle geht, behält Energie für den teuersten Übergang zurück.
	# Mit den Regeln des Kerns spielt nur "untaetig". Der Übergang kostet dort nichts,
	# also fehlt die Reserve: Der Lauf ohne Helden kauft deshalb keine Stufen.
	var reserve: float = 0.0 if strategie == "verteidigen" else welt.uebergangskosten(3)
	while not werte.kern:
		var kosten: float = welt.held.aufstiegskosten()
		if is_finite(kosten) and kosten > 0.0 and not welt.held.hat_aufstiegsenergie(kosten, reserve):
			break
		if not _gilt(welt.steige_auf(reserve)):
			break
	# Von hinten, denn ein Gegenstand für einen freien Platz verlässt den Rucksack.
	# Ein getauschter bleibt an seiner Stelle und hat den kleineren Wert.
	for index in range(welt.held.rucksack.size() - 1, -1, -1):
		var gegenstand: Dictionary = welt.held.rucksack[index]
		if Gegenstand.wert(gegenstand) > Gegenstand.wert(welt.held.plaetze[gegenstand["platz"]]):
			_gilt(welt.lege_an(index))
	if frontvariante == FAUL:
		return
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen or not welt.front.letzte_linie(abschnitt):
			continue
		if _prognose[abschnitt.nummer] <= werte.bot_bitte_ab_tagen and welt.kirche.bitte(welt, abschnitt):
			break


## Wie bei der Zuweisung zählen letzte Linien doppelt. Kontert sichert
## die nächste Linie, wenn ein Bau vorne zu spät käme oder dort keiner frei ist.
## Die Haltedauer gilt nach Verlegung und Haltung dieses Tages.
func _baue_mauer(welt: Welt, erz: float) -> void:
	var ziel: String = ""
	var knappste: float = INF
	var grunddruck: float = welt.grunddruck()
	var faktor: float = welt.fuerst.druckfaktor(welt)
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			continue
		var ort: String = abschnitt.ort
		var tage: float = welt.front.tage_bis_fall(abschnitt, grunddruck, faktor)
		if welt.front.letzte_linie(abschnitt):
			tage *= 0.5
		elif frontvariante == KONTERT and (tage <= SimWerte.MAUER_TAGE or not _baubar(welt, ort, erz)):
			ort = Front.rueckzugslinie(ort)
		if tage < knappste and _baubar(welt, ort, erz):
			ziel = ort
			knappste = tage
	if not ziel.is_empty():
		_gilt(welt.baue_mauer(ziel))


## Wo eine Mauer steht, schützt ein Turm die Fernkämpfer vor Flugdämonen.
func _baue_turm(welt: Welt, erz: float) -> void:
	if erz < _werte.mauer_kosten[0] - SimWerte.ERZ_TOLERANZ:
		return
	for abschnitt in welt.front.abschnitte:
		var ort: String = abschnitt.ort
		var turm: Front.Turm = welt.front.tuerme[ort]
		if abschnitt.gefallen or welt.front.mauern[ort].stufe == 0 or turm.stufe > 0 or turm.bautage > 0:
			continue
		for trupp in welt.front.trupps:
			if trupp.art in turm.arten() and trupp.zielort() == ort:
				_gilt(welt.baue_turm(ort))
				return


func _baubar(welt: Welt, ort: String, erz: float) -> bool:
	var mauer: Front.Mauer = welt.front.mauern[ort]
	return mauer.bautage == 0 and mauer.stufe < _werte.mauer_kosten.size() \
			and erz >= _werte.mauer_kosten[mauer.stufe] - SimWerte.ERZ_TOLERANZ


## Fester Bauauftrag für „faul“, auch an Tagen ohne Heldenentscheidung.
func bauauftrag(welt: Welt) -> void:
	var ort: String = welt.front.abschnitte[0].ort
	_werkstatt(welt)
	_stellungen(welt, welt.erz - _aufpreis(welt))
	if _werte.befestigungen and _baubar(welt, ort, welt.erz - _aufpreis(welt)):
		_gilt(welt.baue_mauer(ort))


func _werkstatt(welt: Welt) -> void:
	if not _werte.belagerung or not _werte.befestigungen or not _werte.versorgung_aktiv or welt.werkstatt:
		return
	if _werte.siedlungen and not welt.front.gehalten(SimWerte.STADT):
		return
	if welt.erz >= _werte.werkstatt_erz - SimWerte.ERZ_TOLERANZ:
		_gilt(welt.kaufe_werkstatt())


## Platz am Ziel der vorhandenen und anrückenden Katapulte. Bei „faul“
## gilt dieser feste Auftrag nur an der eigenen aktiven Linie.
func _stellungen(welt: Welt, erz: float) -> void:
	if not _werte.belagerung or not _werte.befestigungen or erz < _werte.mauer_kosten.min() - SimWerte.ERZ_TOLERANZ:
		return
	var bedarf: Dictionary[String, int] = {}
	for trupp in welt.front.trupps:
		if trupp.art == SimWerte.KATAPULTE:
			var ziel: String = trupp.zielort()
			bedarf[ziel] = bedarf.get(ziel, 0) + 1
	for ort in bedarf:
		if not welt.front.stellungen.has(ort) or (frontvariante == FAUL and ort != welt.front.abschnitte[0].ort):
			continue
		var bau: Front.Befestigung = welt.front.stellungen[ort]
		if bau.bautage == 0 and bau.plaetze() < bedarf[ort] and bau.stufe < _werte.mauer_kosten.size() \
				and erz >= _werte.mauer_kosten[bau.stufe] - SimWerte.ERZ_TOLERANZ:
			_gilt(welt.baue_stellung(ort))
			return


## Feste Aufträge gelten auch zwischen zwei Entscheidungen des Helden.
func pruefe_auftrag(welt: Welt) -> void:
	if frontvariante == FAUL:
		if not welt.hat_produktion():
			return
		var ort: String = welt.front.abschnitte[0].ort
		if welt.produktion_sammelpunkt != ort or not welt.produktion_art.is_empty():
			_gilt(welt.waehle_produktion("", ort))
	elif not welt.produktion_art.is_empty() and not welt.naechstes_angebot().sperrgrund.is_empty():
		var ziel: String = welt.produktion_sammelpunkt
		_gilt(welt.waehle_produktion("", ziel if welt.front.gehalten(ziel) else ""))


func haltung_setzen(welt: Welt) -> void:
	if frontvariante != KONTERT or not _werte.haltung or not _werte.befestigungen:
		return
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			continue
		var ort: String = abschnitt.ort
		var mauer: Front.Mauer = welt.front.mauern[ort]
		var bild: Front.Sicht = welt.front.sicht(abschnitt)
		var gefahr: bool = abschnitt.sturm_tage == 0 and bild.heer >= _werte.sturm_minimum
		if bild.beschwoerer and abschnitt.durchbruch_tage == 0 and _reiter_verfuegbar(welt.front, ort, 0.0):
			_gilt(welt.setze_haltung(ort, SimWerte.FELD))
		elif gefahr or welt.held.im_einsatz:
			_gilt(welt.setze_haltung(ort, SimWerte.RESERVE))
			if gefahr:
				_tausche_konter(welt, ort, mauer, welt.front.gegenarten[bild.leitrolle])
		elif abschnitt.durchbruch_tage == 0 and mauer.haltung != SimWerte.FELD:
			_gilt(welt.setze_haltung(ort, SimWerte.FELD))


func _tausche_konter(welt: Welt, ort: String, mauer: Front.Mauer, passend: Array) -> void:
	for platz in mauer.besatzung.size():
		if mauer.besatzung[platz].art not in passend:
			continue
		for trupp in welt.front.trupps:
			if trupp.art not in passend and trupp.art in SimWerte.MAUER_ARTEN and trupp.steht_in(ort) \
					and welt.front.platz_von(trupp) == null and trupp not in mauer.berechtigt:
				_gilt(welt.tausche_platz(ort, platz, trupp))
				break


## Bei Sturmgefahr hat der Ort mit der kürzesten geschätzten Haltedauer
## Vorrang, bei Produktion und Verstärkung. Gleich knappe Orte kommen in der
## Reihenfolge der Abschnitte. Sonst bestimmt die normale Zuweisung den Produktionsort.
func _kontere(welt: Welt) -> void:
	var gefahr: Array[Front.Abschnitt] = []
	var haltedauer: Dictionary[int, float] = {}
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			continue
		var bild: Front.Sicht = welt.front.sicht(abschnitt)
		if bild.schub_rolle.is_empty() and not bild.beschwoerer and (abschnitt.sturm_tage > 0 or bild.heer < _werte.sturm_minimum):
			continue
		gefahr.append(abschnitt)
		haltedauer[abschnitt.nummer] = welt.front.tage_bis_fall_bei_sturm(abschnitt, _grunddruck, _faktor)
	gefahr.sort_custom(func(a: Front.Abschnitt, b: Front.Abschnitt) -> bool:
		if haltedauer[a.nummer] != haltedauer[b.nummer]:
			return haltedauer[a.nummer] < haltedauer[b.nummer]
		return a.nummer < b.nummer)
	if _werte.bot_verlegt:
		var gefaehrdet: Array[String] = []
		for abschnitt in gefahr:
			gefaehrdet.append(abschnitt.ort)
		for abschnitt in gefahr:
			var bild: Front.Sicht = welt.front.sicht(abschnitt)
			var tage: float = haltedauer[abschnitt.nummer]
			if not bild.schub_rolle.is_empty():
				_verstaerke(welt, abschnitt, welt.front.gegenarten[bild.schub_rolle],
						minf(tage, bild.schub_tag - welt.tag + 1), gefaehrdet, true)
			else:
				_verstaerke(welt, abschnitt, welt.front.gegenarten[bild.leitrolle], tage, gefaehrdet)
	var ziel: Front.Abschnitt = gefahr[0] if not gefahr.is_empty() else zuweisung(welt)
	if ziel != null and _werte.versorgung_aktiv and welt.hat_produktion():
		var sicht: Front.Sicht = welt.front.sicht(ziel)
		if sicht.beschwoerer and not _reiter_verfuegbar(welt.front, ziel.ort, haltedauer[ziel.nummer]) \
				and welt.angebot(sicht.gegenmittel, ziel.ort).sperrgrund.is_empty():
			_gilt(welt.waehle_produktion(sicht.gegenmittel, ziel.ort))
			return
		if _werte.flieger and welt.greifenreiter_fertig == 0 and welt.angebot(SimWerte.GREIFENREITER).sperrgrund.is_empty():
			var bestellt: bool = false
			for auftrag in welt.laufende_produktion():
				if auftrag["art"] == SimWerte.GREIFENREITER:
					bestellt = true
			if not bestellt:
				_gilt(welt.waehle_produktion(SimWerte.GREIFENREITER))
				return
		var passend: Array = welt.front.gegenarten[sicht.leitrolle]
		if _werte.magie and SimWerte.MAGIER in passend and SimWerte.GREIFENREITER not in passend:
			passend = ["bogenschuetzen", SimWerte.MAGIER]
		elif SimWerte.KATAPULTE in passend:
			_werkstatt(welt)
			passend = passend.duplicate()
			passend.erase(SimWerte.GREIFENREITER)
		# Katapulte stehen in der Produktionsfolge hinter den Kernarten.
		for i in range(passend.size() - 1, -1, -1):
			var art: String = passend[i]
			if welt.angebot(art, ziel.ort).sperrgrund.is_empty():
				_gilt(welt.waehle_produktion(art, ziel.ort))
				return
		_gilt(welt.waehle_produktion("", ziel.ort))


## Bei null Tagen zählen nur Trupps vor Ort, sonst auch rechtzeitige Verstärkungen.
func _reiter_verfuegbar(front: Front, ort: String, tage: float) -> bool:
	for trupp in front.trupps:
		if trupp.art == SimWerte.REITER and (trupp.steht_in(ort) or (tage > 0.0 and trupp.unterwegs()
				and trupp.zielort() == ort and trupp.resttage(_werte) <= tage)):
			return true
	return false


## Je gefährdetem Ort eine passende Verstärkung. Der Marsch kommt vor
## der Schlacht, auch am geschätzten Falltag kann ein Trupp noch helfen.
## Trupps an anderen gefährdeten Orten bleiben dort.
func _verstaerke(welt: Welt, ziel: Front.Abschnitt, passend: Array, tage: float, gefaehrdet: Array[String], vorwarnung: bool = false) -> void:
	var bild: Front.Sicht = welt.front.sicht(ziel)
	if bild.beschwoerer and not vorwarnung:
		if not _reiter_verfuegbar(welt.front, ziel.ort, tage):
			passend = [bild.gegenmittel]
		elif bild.leitrolle == "unterstuetzung" or ziel.sturm_tage > 0 or bild.heer < _werte.sturm_minimum:
			return
	var katapultplatz: bool = SimWerte.KATAPULTE in passend and _hat_katapultplatz(welt.front, ziel.ort, tage)
	var bester: Trupp = null
	var kuerzeste: float = INF
	for trupp in welt.front.trupps:
		if trupp.art not in passend or (trupp.art == SimWerte.KATAPULTE and not katapultplatz):
			continue
		if trupp.unterwegs():
			if trupp.zielort() == ziel.ort and trupp.resttage(_werte) <= tage:
				return
			continue
		if trupp.ort in gefaehrdet or (trupp.art == SimWerte.GREIFENREITER and welt.front.aufklaerungsort(trupp.ort, true)):
			continue
		var route: Array[String] = welt.front.route_fuer(trupp, ziel.ort)
		if route.is_empty():
			continue
		var reise: int = trupp.reisetage(_werte, route)
		if reise <= tage and reise < kuerzeste:
			bester = trupp
			kuerzeste = reise
	if bester != null:
		_gilt(welt.ziehe([bester], ziel.ort))


## Anwesende Katapulte beziehen die Plätze zuerst. Bleibt einer frei, genügt
## das erste rechtzeitig anrückende Katapult bereits als Verstärkung.
func _hat_katapultplatz(front: Front, ort: String, tage: float) -> bool:
	if not _werte.befestigungen:
		return false
	var stellung: Front.Befestigung = front.stellungen[ort]
	var plaetze: int = stellung.plaetze()
	# Die Stellung wird nach der Schlacht fertig und wirkt erst am Folgetag.
	if stellung.bautage > 0 and stellung.bautage + 1 <= tage:
		plaetze = SimWerte.STELLUNG_PLAETZE[stellung.stufe + 1]
	if plaetze == 0:
		return false
	for trupp in front.trupps:
		if trupp.art == SimWerte.KATAPULTE and trupp.steht_in(ort):
			plaetze -= 1
			if plaetze == 0:
				return false
	return true


## Bei Reihum bleibt der höchste verfügbare Aufpreis in der Basis.
func _aufpreis(welt: Welt) -> float:
	if not welt.werte.versorgung_aktiv or not welt.hat_produktion():
		return 0.0
	if not welt.produktion_art.is_empty():
		return welt.naechstes_angebot().erz
	var wahl: Welt.Angebot = welt.angebot(SimWerte.REITER, welt.produktion_sammelpunkt)
	var erz: float = 0.0 if wahl.herkunft.is_empty() else wahl.erz
	if _werte.magie or _werte.flieger:
		for art in SimWerte.SPEZIALORTE:
			wahl = welt.angebot(art, welt.produktion_sammelpunkt)
			if not wahl.herkunft.is_empty():
				erz = maxf(erz, wahl.erz)
	if welt.werkstatt:
		erz = maxf(erz, welt.angebot(SimWerte.KATAPULTE, welt.produktion_sammelpunkt).erz)
	return erz


## Anders als bei neuen Trupps zählen hier die Tage bis zum Fall ohne doppeltes Gewicht der letzten Linien.
func _verlege(welt: Welt) -> void:
	var kurz: int = _prognose.find(_prognose.min())
	var laengste: float = _prognose.max()
	var ziel: String = welt.front.abschnitte[kurz].ort
	for quelle in welt.front.abschnitte:
		if quelle.nummer == kurz or quelle.gefallen or _prognose[quelle.nummer] != laengste:
			continue
		var trupps: Array[Trupp] = welt.trupps_in(quelle.ort)
		if trupps.is_empty():
			continue
		for trupp in trupps:
			var route: Array[String] = welt.front.route_fuer(trupp, ziel)
			if not route.is_empty() and trupp.reisetage(_werte, route) < _prognose[kurz]:
				_gilt(welt.ziehe([trupp], ziel))
				return


## Der Abschnitt, der Verstärkung am dringendsten braucht. Letzte Linien zählen doppelt.
func zuweisung(welt: Welt) -> Front.Abschnitt:
	if frontvariante == FAUL:
		return welt.front.abschnitte[0]
	var grunddruck: float = welt.grunddruck()
	var faktor: float = welt.fuerst.druckfaktor(welt)
	var beste: Front.Abschnitt = null
	var beste_tage: float = INF
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			continue
		var tage: float = welt.front.tage_bis_fall(abschnitt, grunddruck, faktor)
		if welt.front.letzte_linie(abschnitt):
			tage *= 0.5
		# Bei ähnlich knappen Linien lohnt ein Marsch zu noch gewinnbaren Orten.
		if frontvariante == KONTERT and welt.front.gewinnbar(abschnitt):
			tage -= SimWerte.BOT_GEWINN_VORSPRUNG
		if tage < beste_tage:
			beste_tage = tage
			beste = abschnitt
	return beste


## Der freie Frontort für einen wartenden Offizier, leer, wenn keiner passt:
## „Faul“ nimmt nach festem Auftrag die aktive eigene Linie. „Wie heute“ nimmt
## die aktive Linie mit den meisten eigenen Trupps nach Stärke, „kontert“ die
## bedrohteste mit eigenen Trupps, nach der Haltedauer bei einem Sturm.
func _offizier_ziel(welt: Welt) -> String:
	var front: Front = welt.front
	if frontvariante == FAUL:
		var eigene: String = front.abschnitte[0].ort
		return eigene if front.belegt_von(eigene) == null else ""
	var grunddruck: float = welt.grunddruck()
	var faktor: float = welt.fuerst.druckfaktor(welt)
	var ziel: String = ""
	var bester: float = -INF
	for abschnitt in front.abschnitte:
		var truppen: float = abschnitt.truppen_eigen
		if abschnitt.gefallen or truppen <= 0.0 or front.belegt_von(abschnitt.ort) != null:
			continue
		var wert: float = truppen
		if frontvariante == KONTERT:
			wert = -front.tage_bis_fall_bei_sturm(abschnitt, grunddruck, faktor)
		if wert > bester:
			ziel = abschnitt.ort
			bester = wert
	return ziel


## Der Bot wählt nur, was gilt. Eine Meldung der Welt zeigt deshalb einen Programmfehler.
func _gilt(meldung: String) -> bool:
	if not meldung.is_empty():
		push_error("Die Welt lehnt eine Handlung des Bots ab: %s" % meldung)
	return meldung.is_empty()


## Mit `genau` nach der tatsächlichen Lage, sonst nach dem, was die Menschen sehen.
func _lage_erfassen(welt: Welt, genau: bool) -> void:
	_grunddruck = welt.grunddruck()
	_faktor = welt.fuerst.druckfaktor(welt)
	_prognose.clear()
	_wichtigkeit.clear()
	_knappste_letzte_linie = INF
	for abschnitt in welt.front.abschnitte:
		if abschnitt.gefallen:
			_prognose.append(INF)
			_wichtigkeit.append(0.0)
			continue
		var tage: float = welt.front.tage_bis_fall(abschnitt, _grunddruck, _faktor, genau)
		var letzte: bool = welt.front.letzte_linie(abschnitt)
		_prognose.append(tage)
		_wichtigkeit.append((3.0 if letzte else 1.0) * clampf(8.0 / maxf(tage, 1.0), 0.3, 4.0))
		if letzte:
			_knappste_letzte_linie = minf(_knappste_letzte_linie, tage)


## Wert einer Einheit Beute in Linienpunkten, Energie wie Erz.
func _energiewert() -> float:
	return _werte.bot_staerkewert * _werte.befestigung_je_erz


## Chance, den Einsatz zu überleben und sein Ziel zu erreichen.
func _erfolg(held: SimHeld, index: int) -> float:
	return (1.0 - held.todeschance(index)) * held.erfolgschance(index)


## Erwarteter Anteil der Beute, der in der Basis ankommt, wie ihn Welt._hoellen_einsatz
## und Welt._verteidigungsenergie verteilen.
func _beuteanteil(held: SimHeld, index: int) -> float:
	var tod: float = held.todeschance(index)
	var erfolg: float = held.erfolgschance(index)
	var ueberlebt: float = erfolg + (1.0 - erfolg) * _werte.misserfolg_beute
	return (1.0 - tod) * ueberlebt + tod * 0.5 * (1.0 - _werte.tod_beute_verlust)


## Gewinn je erwartetem Spieltag. Ein Tod kostet Energie, verkürzt den Einsatz
## auf einen zufälligen Tag und hängt die Regeneration an.
func _je_tag(welt: Welt, gewinn: float, dauer: int, index: int) -> float:
	var tod: float = welt.held.todeschance(index)
	var energieverlust: float = welt.held.energie * _werte.tod_energie_verlust * _energiewert()
	var tage: float = (1.0 - tod) * dauer + tod * ((dauer + 1) / 2.0 + _werte.tod_regeneration[index])
	return (gewinn - tod * energieverlust) / tage


func _verlust_je_druck(welt: Welt, abschnitt: Front.Abschnitt) -> float:
	var kampf: Front.Tageskampf = welt.front.tageskampf(abschnitt)
	var druck: float = welt.front.druck(abschnitt, _grunddruck, _faktor)
	var faktor: float = 1.0 + kampf.zuwachs
	return welt.front.verlust((druck + 1.0) * faktor, kampf.staerke) - welt.front.verlust(druck * faktor, kampf.staerke)
