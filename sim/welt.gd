class_name Welt
extends RefCounted
## Eine Spielwelt als Simulation: Front, Fürst, Kirche, Held, Versorgung,
## Rückhalt und Gerettete. Ohne Grafik und Szenenbaum, damit dieselben Regeln
## später im Spiel laufen. Die Zeit vergeht nur durch Handlungen und Tode.
##
## Eine Welt führt entweder der Bot mit spiele() oder, ohne Bot, das Spiel von außen:
##   optionen_held()               was der Held heute tun kann, leer während der Regeneration
##   fuehre_aus(option, ausgang)   führt einen Einsatz mit seinem gespielten Ausgang aus
##   beende_tag()                  „Tag beenden“: warten oder einen Tag regenerieren
##   baue_mauer(), setze_reparatur(), tausche_platz(), weise_zu(), ziehe(), sende_offizier(), waehle_produktion(), steige_auf(), verteile_attribut(), waehle_talent(), lege_an()   kosten keine Zeit
## Jede dieser Handlungen liefert einen leeren Text, wenn sie gilt. Sonst liefert
## sie die Fehlermeldung und ändert die Welt nicht.

const EINSATZARTEN: Array[String] = ["verteidigen", "energie", "nachschub", "portal", "fuerst", "warten"]
const AUSGAENGE: Array[String] = ["erfolg", "misserfolg", "tod"]
## Strategie für eine Welt ohne Bot. Das Spiel führt sie von außen.
const OHNE_BOT: String = ""
## Ohne Bot gibt es nur die Einsätze aus Schritt 3 des Umsetzungsplans, die Hölle bis zu dieser Tiefe.
const OHNE_BOT_EINSAETZE: Array[String] = ["verteidigen", "energie", "warten"]
const OHNE_BOT_TIEFE: int = 1
## So viele Ursachen nennt der Abschlussbericht höchstens (Konzept 5).
const URSACHEN_IM_BERICHT: int = 3
## Ein Lagebild nennt je Abschnitt Verteidigung und Zustand, ab dieser Stelle
## folgt die Stärke der eigenen Trupps je Rolle (SimWerte.ROLLEN).
const LAGEBILD_ROLLEN: int = 2
const LAGEBILD_WERTE: int = LAGEBILD_ROLLEN + 3


## Ausgang eines gespielten Einsatzes, wie ihn das Spiel meldet.
class Ausgang:
	## "erfolg", "misserfolg" oder "tod".
	var art: String
	## Beute, die der Held bei der Rückkehr oder beim Tod trägt: Energie für ihn
	## selbst und Erz für die Basis. Ein Verteidigungseinsatz bringt nur Energie,
	## höchstens SimWerte.verteidigung_energie.
	var energie: float
	var erz: float
	## Gegenstände, die der Held trägt (sim/gegenstand.gd). Ein Verteidigungseinsatz bringt keine.
	var funde: Array[Dictionary] = []
	## Befreite Menschen, die der Held aus der Hölle mitbringt. Höchstens die
	## Gefangenen zu Einsatzbeginn, ein Verteidigungseinsatz bringt keine.
	var befreite: int = 0
	## Befreite Offiziere, die der Held mitbringt: 0 oder 1. Welcher es ist, legt
	## die Welt bei der Ankunft fest (Front.befreie_offizier). Ein Verteidigungseinsatz bringt keinen.
	var offiziere: int = 0
	## Was von der Beute am Thron angekommen ist. Die Welt trägt es ein, sobald sie den Ausgang verbucht.
	var energie_angekommen: float = 0.0
	var erz_angekommen: float = 0.0
	var befreite_angekommen: int = 0
	## Nummer des Offiziers, der am Thron angekommen ist, sonst 0.
	var offizier_angekommen: int = 0

	func _init(ausgang_art: String, getragene_energie: float = 0.0, getragenes_erz: float = 0.0,
			getragene_funde: Array[Dictionary] = [], getragene_befreite: int = 0, getragene_offiziere: int = 0) -> void:
		art = ausgang_art
		energie = getragene_energie
		erz = getragenes_erz
		funde = getragene_funde
		befreite = getragene_befreite
		offiziere = getragene_offiziere


var werte: SimWerte
var rng := RandomNumberGenerator.new()
var seed_wert: int
var stufe: int
var profil: SimWerte.Profil
var tag: int = 0
var front: Front
var fuerst: Fuerst
var kirche: Kirche
var held: SimHeld
## Der Bot, der diese Welt führt. null in einer Welt, die das Spiel von außen führt.
var spieler: Bot
## Erz der Basis, die Währung der Front: bezahlt Befestigung. Die Währung des
## Helden ist seine eigene Energie (SimHeld.energie).
var erz: float = 0.0
## Erzbilanz der Welt ohne Startvorrat.
var erz_ertrag: float = 0.0
var erz_bau: float = 0.0
var erz_reparatur: float = 0.0
var erz_reiter: float = 0.0
## In Basis und Siedlungen verfügbare Trupps. Der Bot weist neue Trupps sofort zu.
var reserve_einheiten: int:
	set(_wert):
		push_error("reserve_einheiten wird aus front.trupps berechnet und kann nicht gesetzt werden.")
	get:
		return reserve_trupps().size()
var versorgung: float = 0.0
## Die nächste Wahl der Produktion, gesetzt mit waehle_produktion(). Sie gilt ab
## dem nächsten Produktionsstart und wiederholt sich. Ohne Art entstehen alle
## Arten reihum. Ohne Sammelpunkt weist der Bot den fertigen Trupp zu, ohne Bot
## zieht er zur aktiven eigenen Linie.
var produktion_art: String = ""
var produktion_sammelpunkt: String = ""
var produktion_herkunft: String = ""
var abbrueche: Array[String] = []
var rueckhalt: float
var gerettete: float = 0.0
var verlorene: float = 0.0
## Menschen in Ketten in der Hölle. Sie speisen das Budget des Fürsten (budgetzuwachs()).
## Ohne das Gefangenenmodell (T59) gefallene Soldaten in Stärkepunkten.
var gefangene: float = 0.0
## Alle seit Beginn der Welt Verschleppten in Menschen, ohne den Anfangsvorrat.
## Anders als der Bestand sinkt die Zahl durch Befreiungen nicht.
var verschleppte: float = 0.0
## Die am letzten Spieltag Verschleppten.
var verschleppte_heute: float = 0.0
## Alle befreiten Menschen. Ohne das Gefangenenmodell (T59) die Stärke aller
## Befreiten, einschließlich der noch reisenden.
var befreite: float = 0.0
## Leer, solange die Welt läuft, sonst "thron", "sieg" oder "zeitlimit". Mit
## ungültigen Werten beginnt die Welt nicht: "werte", der Grund steht in `ursache`.
var ende: String = ""
## Größte Ursache des Endes, bei einer Niederlage aus den Verlusten des gebrochenen Abschnitts.
var ursache: String = ""
## Die größten Ursachen der Niederlage für den Abschlussbericht, die größte zuerst.
## Höchstens URSACHEN_IM_BERICHT, nur solche mit Mehrverlust. Leer ohne Niederlage.
var ursachen: Array[String] = []
var statistik: Dictionary[String, int] = {}
## Gefallene Linien am Ende jedes Tages, für den Stand zur Halbzeit.
var verlauf_linien := PackedInt32Array()
## Kampfbericht: die Ereignisse seit dem letzten Besuch der Basis, also seit der
## letzten Handlung, die Zeit kostet. Je Ereignis "tag" (wie im Bild gezählt, ab 1),
## "art" aus SimWerte.BERICHT_ARTEN, "ort", "wert", "vorteil" und "nachteil"
## (Front.melde()). Die nächste solche Handlung ersetzt ihn.
var bericht: Array[Dictionary] = []

## Laufende Produktionen: je Art, Sammelpunkt und Resttage, wie sie beim Start galten.
var _produktion: Array[Dictionary] = []
## Stelle der Art in SimWerte.ARTEN, mit der die Produktion reihum weitergeht.
var _produktion_folge: int = 0
var _lagebilder: Array[PackedFloat32Array] = []
var _linien_gefallen: int = 0
var _einsatz_abgebrochen: bool = false
## Die heute Verschleppten je Linie, für den Kampfbericht am Ende des Tags.
var _verschleppt_je_ort: Dictionary[String, float] = {}


func _init(sim_werte: SimWerte, welt_seed: int, profil_name: String, strategie: String, account_stufe: int,
		frontvariante: String = Bot.WIE_HEUTE) -> void:
	assert(sim_werte.profile.has(profil_name), "Unbekanntes Profil: %s" % profil_name)
	werte = sim_werte
	seed_wert = welt_seed
	rng.seed = welt_seed
	stufe = account_stufe
	profil = werte.profile[profil_name]
	front = Front.new(werte)
	held = SimHeld.new(werte, profil)
	var fuersten: Array = Fuerst.PERSOENLICHKEITEN.keys()
	var kirchen: Array = Kirche.PERSOENLICHKEITEN.keys()
	fuerst = Fuerst.new(rng, werte, fuersten[rng.randi_range(0, fuersten.size() - 1)])
	kirche = Kirche.new(rng, werte, kirchen[rng.randi_range(0, kirchen.size() - 1)])
	if strategie != OHNE_BOT:
		spieler = Bot.new(rng, werte, strategie, frontvariante)
	rueckhalt = werte.rueckhalt_start
	held.energie = werte.start_energie_held + stufe * werte.stufe_energie
	held.kraft = floori(stufe * werte.kraft_je_account_stufe)
	erz = stufe * werte.stufe_energie
	# "portal_tage" zählt an jedem Spieltag die offenen Portale, "offiziere" jeden Fund eines Offiziers.
	for schluessel: String in EINSATZARTEN + ["linien_gefallen", "portale_geoeffnet", "portale_geschlossen",
			"endkaempfe", "bitten", "abzuege", "aufstiege", "tage_regeneration", "tage_warten",
			"tiefe_1", "tiefe_2", "tiefe_3", "durchbrueche_geschlossen", "gegenstaende", "portal_tage", "offiziere"]:
		statistik[schluessel] = 0
	var fehler: String = werte.pruefe_gefangene()
	if not fehler.is_empty():
		push_error("Die Welt beginnt nicht: %s" % fehler)
		ende = "werte"
		ursache = fehler
	elif werte.gefangene_aktiv:
		gefangene = werte.gefangene_start
	_lagebild_merken()
	fuerst.mische(self)
	# Die Verteidigung im ersten Lagebild gilt gegen die erste Mischung.
	_lagebilder.clear()
	_lagebild_merken()


## Der Bot spielt die Welt bis zum Ende.
func spiele() -> void:
	if spieler == null:
		push_error("Eine Welt ohne Bot spielt nicht von selbst, das Spiel führt sie von außen.")
		return
	while ende.is_empty():
		if held.regeneration > 0:
			_regenerationstag()
			continue
		spieler.verwalte(self)
		# Der Bot wählt aus den Optionen von heute, eine zweite Prüfung kostet nur Laufzeit.
		_einsatz(spieler.waehle(self, optionen_held()), null)


## Was der Held heute tun kann. Leer, wenn die Welt beendet ist oder der Held regeneriert.
func optionen_held() -> Array[Option]:
	var liste: Array[Option] = []
	if not ende.is_empty() or held.regeneration > 0:
		return liste
	liste.append(Option.new("warten"))
	var tiefen: int = 3 if spieler != null else OHNE_BOT_TIEFE
	for abschnitt in front.abschnitte:
		if abschnitt.gefallen:
			continue
		if _erlaubt("verteidigen") and abschnitt.durchbruch_tage > 0:
			liste.append(Option.new("verteidigen", abschnitt.nummer))
		if _erlaubt("portal") and abschnitt.portale > 0:
			liste.append(Option.new("portal", abschnitt.nummer, werte.portal_tiefe))
		if _erlaubt("nachschub") and abschnitt.aufmarsch >= werte.sturm_minimum:
			for tiefe in range(1, tiefen + 1):
				if held.energie >= uebergangskosten(tiefe):
					liste.append(Option.new("nachschub", abschnitt.nummer, tiefe))
	if _erlaubt("energie"):
		for tiefe in range(1, tiefen + 1):
			if held.energie >= uebergangskosten(tiefe):
				liste.append(Option.new("energie", -1, tiefe))
	if _erlaubt("fuerst") and held.taten >= werte.taten_fuer_sieg and held.energie >= uebergangskosten(3):
		liste.append(Option.new("fuerst", -1, 3))
	return liste


## Führt eine Option aus optionen_held() aus. Einen Einsatz, den das Spiel gespielt hat,
## begleitet sein Ausgang. Ohne Ausgang würfelt die Welt ihn aus, das gilt nur im Bot-Lauf.
func fuehre_aus(option: Option, gespielt: Ausgang = null) -> String:
	var fehler: String = _pruefe_einsatz(option, gespielt)
	if fehler.is_empty():
		_einsatz(option, gespielt)
	return fehler


func _einsatz(option: Option, gespielt: Ausgang) -> void:
	bericht.clear()
	statistik[option.art] += 1
	match option.art:
		"warten":
			statistik["tage_warten"] += 1
			tag_vergeht()
		"verteidigen":
			_verteidigen(front.abschnitte[option.ziel], gespielt)
		_:
			_hoellen_einsatz(option, gespielt)
	if spieler != null and ende.is_empty():
		spieler.haltung_setzen(self)


## „Tag beenden“ ohne Einsatz: Der Held wartet. Regeneriert er, vergeht ein Tag der Regeneration.
func beende_tag() -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if held.regeneration > 0:
		_regenerationstag()
		return ""
	return fuehre_aus(Option.new("warten"))


## Ein Spieltag: Marsch, Entscheidungen von Fürst und Kirche, Schlacht, Versorgung und Evakuierung.
func tag_vergeht() -> void:
	if spieler != null and spieler.frontvariante == Bot.FAUL:
		spieler.bauauftrag(self)
	if spieler != null:
		spieler.haltung_setzen(self)
	front.ereignisse.clear()
	front.marschiere()
	fuerst.handle(self)
	kirche.tag(self)
	verschleppte_heute = 0.0
	_verschleppt_je_ort.clear()
	# Wo jetzt ein Durchbruch offen ist, rechnet die Schlacht heute seinen Schaden
	# ab. Verschleppt wird nur, wo dieser Schaden über 0 liegt.
	var schaden_vorher: Dictionary[Front.Abschnitt, float] = {}
	for abschnitt in front.abschnitte:
		if not abschnitt.gefallen and abschnitt.durchbruch_tage > 0:
			schaden_vorher[abschnitt] = abschnitt.ursachen["durchbrueche"]
	var gefallene: Array[Front.Abschnitt] = front.schlacht(grunddruck(), werte.grunddruck, fuerst.druckfaktor(self), rng)
	if werte.gefangene_aktiv:
		for abschnitt: Front.Abschnitt in schaden_vorher:
			if abschnitt.ursachen["durchbrueche"] <= schaden_vorher[abschnitt]:
				continue
			var menschen: float = abschnitt.bevoelkerung * werte.durchbruch_verschleppt
			abschnitt.bevoelkerung -= menschen
			verlorene += menschen
			_verschleppe(menschen, abschnitt.ort)
	if not gefallene.is_empty():
		_linien_fallen(gefallene)
	if ende.is_empty():
		_versorgen_und_evakuieren()
		if werte.befestigungen:
			_mauern_am_abend()
	_lagebild_merken()
	verlauf_linien.append(_linien_gefallen)
	statistik["portal_tage"] += portale_offen()
	# Je Linie alle heute Verschleppten, auch wenn am selben Tag Befreite heimkehren.
	# Unter einem halben Menschen nennt der Bericht keinen.
	for ort: String in _verschleppt_je_ort:
		if _verschleppt_je_ort[ort] >= 0.5:
			front.melde("verschleppt", ort, _verschleppt_je_ort[ort])
	for ereignis in front.ereignisse:
		ereignis["tag"] = tag + 1
		bericht.append(ereignis)
	front.ereignisse.clear()
	var schub_bisher: int = schub()
	tag += 1
	if ende.is_empty() and tag >= werte.max_tage:
		ende = "zeitlimit"
	if ende.is_empty() and schub() != schub_bisher:
		fuerst.mische(self)
	if not ende.is_empty():
		for abschnitt in front.abschnitte:
			front.messende(abschnitt)


## Wahr, wenn der Kampfbericht einen neuen Sturm oder Durchbruch nennt.
func bericht_mit_sturm_oder_durchbruch() -> bool:
	for ereignis in bericht:
		if ereignis["art"] in ["sturm", "durchbruch"]:
			return true
	return false


## Nummer des laufenden Schubs. Mit jedem wächst der Grunddruck, und der Fürst mischt seine Heere neu.
func schub() -> int:
	return floori(float(tag) / werte.schub_intervall)


func grunddruck() -> float:
	return werte.grunddruck * (1.0 + werte.schub_wachstum * schub())


## So viel wächst das Budget des Fürsten am nächsten Tag: zum festen Anteil und
## mit den Gefangenen, gemessen am Anfangsvorrat (Plan 4d, Budget des Fürsten).
func budgetzuwachs() -> float:
	if not werte.gefangene_aktiv:
		return werte.fuerst_budget_je_tag
	return werte.fuerst_budget_je_tag * (werte.fuerst_budget_fest + werte.fuerst_budget_variabel * gefangene / werte.gefangene_start)


## Ganze Menschen in Ketten, die ein gespielter Einsatz heute höchstens
## befreien kann. 0 ohne Gefangenenmodell oder ohne Befreiung.
func befreibare() -> int:
	if not (werte.gefangene_aktiv and werte.befreite_aktiv):
		return 0
	return floori(gefangene)


## Stärke der Trupps, die aus der Versorgung dieser Zahl befreiter Menschen entstehen können.
func staerke_aus_befreiten(menschen: float) -> float:
	return menschen * werte.versorgung_je_befreitem * werte.einheit_staerke / werte.einheit_kosten


func uebergangskosten(tiefe: int) -> float:
	return werte.uebergang_kosten[tiefe] * maxf(0.0, 1.0 - stufe * werte.stufe_uebergang_rabatt)


func portale_offen() -> int:
	var anzahl: int = 0
	for abschnitt in front.abschnitte:
		anzahl += abschnitt.portale
	return anzahl


func linien_gefallen() -> int:
	return _linien_gefallen


## Verteidigung, Zustand und Stärke der eigenen Rollen je Abschnitt, wie sie vor `tage` Tagen waren.
func lagebild_vor(tage: int) -> PackedFloat32Array:
	return _lagebilder[maxi(0, _lagebilder.size() - 1 - tage)]


## Legt die Mischung der Dämonen vor einem Abschnitt fest, Anteil je Rolle. Sie
## gilt für den ganzen Druck dort, bis der Fürst mit dem nächsten Schub neu mischt.
func setze_mischung(nummer: int, anteile: Dictionary) -> String:
	if nummer < 0 or nummer >= front.abschnitte.size():
		return "Es gibt keinen Abschnitt %d." % nummer
	var fehler: String = Front.pruefe_mischung(anteile)
	if not fehler.is_empty():
		return fehler
	var mischung: Dictionary[String, float] = front.abschnitte[nummer].mischung
	for rolle in SimWerte.ROLLEN:
		mischung[rolle] = anteile[rolle]
	return ""


func reserve_trupps() -> Array[Trupp]:
	var reserve: Array[Trupp] = []
	for trupp in front.trupps:
		if not trupp.unterwegs() and (trupp.ort == SimWerte.BASIS or SimWerte.SIEDLUNGEN.has(trupp.ort)):
			reserve.append(trupp)
	return reserve


func hat_produktion() -> bool:
	return not werte.siedlungen or front.gehalten(SimWerte.STADT)


func liefert(ort: String, art: String) -> bool:
	if not werte.siedlungen:
		return ort == SimWerte.BASIS
	return SimWerte.SIEDLUNGEN.has(ort) and SimWerte.ARTEN.has(art) and (art == SimWerte.REITER) == (ort == SimWerte.GESTUET)


func herkunft_fuer(art: String) -> String:
	if not produktion_herkunft.is_empty():
		return produktion_herkunft if front.gehalten(produktion_herkunft) and liefert(produktion_herkunft, art) else ""
	if not werte.siedlungen:
		return SimWerte.BASIS
	var ziel: String = produktion_sammelpunkt
	if not front.gehalten(ziel):
		ziel = front.abschnitte[0].ort
	var beste: String = ""
	var minimum: int = 0
	for ort in SimWerte.SIEDLUNGEN:
		if not liefert(ort, art) or not front.gehalten(ort):
			continue
		var weg: Array[String] = front.weg(ort, ziel)
		if weg.is_empty() and ort != ziel:
			continue
		var tage: int = 0
		var von: String = ort
		for nach in weg:
			tage += werte.nachbarn[von][nach]
			von = nach
		if beste.is_empty() or tage < minimum:
			beste = ort
			minimum = tage
	return beste


## Wählt Art und Sammelpunkt für die nächsten Produktionsstarts. Eine leere Art
## heißt alle Arten reihum. Ohne Sammelpunkt weist der Bot den fertigen Trupp
## zu, ohne Bot zieht er zur aktiven eigenen Linie.
## Laufende Produktionen behalten, was bei ihrem Start galt.
## Geprüft wird nur, was sich ändert: Ein schon gewählter, inzwischen verlorener
## Sammelpunkt, eine schon gewählte, verlorene Herkunft oder eine schon gewählte,
## zu teure Art blockiert die Änderung der anderen nicht. Eine verlorene Herkunft
## bleibt als pausierte Wahl stehen, bis der Spieler eine andere wählt.
func waehle_produktion(art: String, sammelpunkt: String = "", herkunft: String = "") -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not art.is_empty() and not SimWerte.ARTEN.has(art):
		return "Unbekannte Art: %s." % art
	if sammelpunkt != produktion_sammelpunkt and not sammelpunkt.is_empty() and not front.gehalten(sammelpunkt):
		return "Der Sammelpunkt %s ist unbekannt oder gesperrt." % sammelpunkt
	if not herkunft.is_empty():
		if art.is_empty():
			return "Eine feste Herkunft braucht eine Art."
		if not liefert(herkunft, art):
			return "%s liefert die gewählte Art nicht." % herkunft
		if herkunft != produktion_herkunft and not front.gehalten(herkunft):
			return "Die Herkunft %s ist verloren." % herkunft
	if not hat_produktion():
		return "Keine Produktion möglich. Stadt und Gestüt sind verloren."
	if art != produktion_art and not art.is_empty() and not bezahlbar(art):
		return "Ein Trupp dieser Art kostet %s Erz, die Basis hat nur %s." % [werte.erzkosten(art), erz]
	produktion_herkunft = herkunft
	produktion_art = art
	produktion_sammelpunkt = sammelpunkt
	return ""


## Die Art, mit der die nächste Produktion beginnt: die gewählte oder reihum die
## nächste, die das Erz der Basis bezahlt. Leer, solange die gewählte zu teuer ist.
func naechste_art() -> String:
	if not produktion_art.is_empty():
		return produktion_art if bezahlbar(produktion_art) and not herkunft_fuer(produktion_art).is_empty() else ""
	var arten: Array = SimWerte.ARTEN.keys()
	for i in arten.size():
		var art: String = arten[(_produktion_folge + i) % arten.size()]
		if bezahlbar(art) and not herkunft_fuer(art).is_empty():
			return art
	return ""


## Abgebrochene Aufträge und Gründe für eine Pause oder wartende Trupps.
func produktion_meldung() -> String:
	var meldungen: PackedStringArray = []
	for ort in abbrueche:
		meldungen.append("Produktion abgebrochen, weil %s verloren ist." % ort)
	if not werte.versorgung_aktiv or not ende.is_empty():
		return " ".join(meldungen)
	if not hat_produktion():
		meldungen.append("Keine Produktion möglich. Stadt und Gestüt sind verloren. Ohne Gestüt gibt es keine Reiter mehr.")
		return " ".join(meldungen)
	if not produktion_herkunft.is_empty() and not front.gehalten(produktion_herkunft):
		meldungen.append("Die Produktion pausiert. %s ist verloren." % produktion_herkunft)
	elif naechste_art().is_empty() and (produktion_art.is_empty() or bezahlbar(produktion_art)):
		meldungen.append("Die Produktion pausiert. Keine geeignete Siedlung erreicht den Sammelpunkt.")
	elif not produktion_art.is_empty() and not bezahlbar(produktion_art):
		meldungen.append("Die Produktion pausiert: Ein Trupp der gewählten Art kostet %s Erz, die Basis hat nur %s." % [
				werte.erzkosten(produktion_art), erz])
	if not produktion_sammelpunkt.is_empty() and not front.gehalten(produktion_sammelpunkt):
		meldungen.append("Der Sammelpunkt %s ist verloren: Neue Trupps warten am Herkunftsort, bis ein neuer gewählt ist." % produktion_sammelpunkt)
	return " ".join(meldungen)


## Laufende Produktionen, die älteste zuerst: je "art", "herkunft", "sammelpunkt" und "tage" bis zum fertigen Trupp.
func laufende_produktion() -> Array[Dictionary]:
	return _produktion.duplicate(true)


func _pruefe_mauer(ort: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not werte.befestigungen:
		return "Mauern sind abgeschaltet."
	if not front.mauern.has(ort) or not front.gehalten(ort):
		return "%s ist keine gehaltene Linie." % ort
	return ""


func baue_mauer(ort: String) -> String:
	var fehler: String = _pruefe_mauer(ort)
	if not fehler.is_empty():
		return fehler
	var mauer: Front.Mauer = front.mauern[ort]
	if mauer.bautage > 0:
		return "An dieser Linie läuft bereits ein Bau."
	if mauer.stufe == werte.mauer_kosten.size():
		return "Die Mauer hat schon die höchste Stufe."
	var kosten: int = werte.mauer_kosten[mauer.stufe]
	if not is_finite(erz):
		return "Ungültiger Erzvorrat der Basis."
	if erz < kosten - SimWerte.ERZ_TOLERANZ:
		return "Die Mauer kostet %d Erz, die Basis hat nur %s." % [kosten, erz]
	erz = maxf(0.0, erz - kosten)
	erz_bau += kosten
	mauer.bautage = SimWerte.MAUER_TAGE
	return ""


func setze_haltung(ort: String, haltung: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not werte.haltung:
		return "Die Haltung ist abgeschaltet."
	if haltung not in [SimWerte.FELD, SimWerte.RESERVE]:
		return "Unbekannte Haltung: %s." % haltung
	if not front.mauern.has(ort) or not front.gehalten(ort):
		return "%s ist keine gehaltene Linie." % ort
	var mauer: Front.Mauer = front.mauern[ort]
	mauer.haltung = haltung
	if haltung == SimWerte.FELD:
		mauer.berechtigt.clear()
	return ""


func setze_reparatur(ort: String, aktiv: bool) -> String:
	var fehler: String = _pruefe_mauer(ort)
	if not fehler.is_empty():
		return fehler
	front.mauern[ort].reparatur = aktiv
	return ""


func tausche_platz(ort: String, platz: int, trupp: Trupp) -> String:
	var fehler: String = _pruefe_mauer(ort)
	if not fehler.is_empty():
		return fehler
	var mauer: Front.Mauer = front.mauern[ort]
	if platz < 0 or platz >= mauer.besatzung.size():
		return "Kein besetzter Mauerplatz mit Nummer %d." % platz
	if not trupp in front.trupps or not trupp.steht_in(ort) or not trupp.art in SimWerte.MAUER_ARTEN:
		return "Auf die Mauer dürfen nur anwesende Soldaten und Bogenschützen."
	if trupp in mauer.besatzung:
		return "Dieser Trupp besetzt schon einen Mauerplatz."
	mauer.berechtigt.erase(trupp)
	mauer.besatzung[platz] = trupp
	return ""


## Erst zahlt die Produktion ihren Reiteraufpreis. Danach reparieren wir
## in Kartenreihenfolge und schließen den Bautag mit der bisherigen Stufe ab.
func _mauern_am_abend() -> void:
	for ort in front.mauern:
		var mauer: Front.Mauer = front.mauern[ort]
		if mauer.stufe > 0 and mauer.reparatur:
			var fehlend: float = 100.0 - mauer.zustand
			var kosten: float = minf(floorf(erz + SimWerte.ERZ_TOLERANZ), floorf(fehlend / SimWerte.REPARATUR_JE_ERZ))
			erz = maxf(0.0, erz - kosten)
			erz_reparatur += kosten
			mauer.zustand += kosten * SimWerte.REPARATUR_JE_ERZ
		if mauer.bautage > 0:
			mauer.bautag()
			if mauer.bautage == 0:
				front.besetze(ort)


## Nur für die Referenz mit --ohne befestigungen.
func befestige(nummer: int, menge: float) -> String:
	if werte.befestigungen:
		return "An dieser Linie kann nur eine Mauer gebaut werden."
	var fehler: String = _pruefe_abschnitt(nummer)
	if not fehler.is_empty():
		return fehler
	if not _ist_menge(menge) or menge <= 0.0:
		return "Befestigen braucht eine Menge Erz über 0, nicht %s." % menge
	if menge > erz:
		return "Befestigen mit %s Erz geht nicht, die Basis hat nur %s." % [menge, erz]
	front.abschnitte[nummer].befestigung += menge * werte.befestigung_je_erz
	erz -= menge
	erz_bau += menge
	return ""


## Weist eine fertige Einheit aus der Reserve einem Abschnitt zu.
func weise_zu(nummer: int) -> String:
	var fehler: String = _pruefe_abschnitt(nummer)
	if not fehler.is_empty():
		return fehler
	var reserve: Array[Trupp] = reserve_trupps()
	if reserve.is_empty():
		return "In der Reserve wartet keine Einheit."
	return ziehe([reserve[0]], front.abschnitte[nummer].ort)


func trupps_in(ort: String) -> Array[Trupp]:
	var anwesend: Array[Trupp] = []
	for trupp in front.trupps:
		if trupp.steht_in(ort):
			anwesend.append(trupp)
	return anwesend


## Ein Trupp oder alle eines Orts über trupps_in(). Erst nach der letzten
## Prüfung aufbrechen, damit ein ungültiger Befehl niemanden bewegt.
func ziehe(trupps: Array[Trupp], ziel: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if trupps.is_empty():
		return "Es fehlt ein Trupp."
	if not front.gehalten(ziel):
		return "Das Ziel %s ist unbekannt oder gesperrt." % ziel
	var geprueft: Array[Trupp] = []
	for trupp in trupps:
		if trupp == null or not trupp in front.trupps:
			return "Dieser Trupp gehört nicht zur Welt."
		if trupp.unterwegs():
			return "Dieser Trupp ist bereits unterwegs."
		if trupp in geprueft or trupp.ort != trupps[0].ort:
			return "Ein Zug braucht verschiedene Trupps am selben Ort."
		if not trupp.gueltige_werte():
			return "Art, Stärke oder Tempo des Trupps ist ungültig."
		geprueft.append(trupp)
	var route: Array[String] = front.weg(trupps[0].ort, ziel)
	if route.is_empty():
		return "Kein Weg von %s nach %s." % [trupps[0].ort, ziel]
	var start: String = trupps[0].ort
	for trupp in trupps:
		if front.mauern.has(start):
			front.mauern[start].berechtigt.erase(trupp)
			front.mauern[start].besatzung.erase(trupp)
		if werte.reisezeit:
			trupp.weg = route.duplicate()
		else:
			trupp.ankommen(ziel)
	if front.mauern.has(start):
		front.besetze(start)
	if not werte.reisezeit and front.mauern.has(ziel):
		front.besetze(ziel)
	return ""


## Offiziere, die am Thron auf ihre Zuweisung warten.
func wartende_offiziere() -> Array[Offizier]:
	var wartend: Array[Offizier] = []
	for offizier in front.offiziere:
		if offizier.fuehrt(SimWerte.BASIS):
			wartend.append(offizier)
	return wartend


## Schickt einen Offizier an eine gehaltene Linie oder zurück zum Thron. Das Ziel
## ist ab dem Abmarsch für ihn reserviert. Je Frontort führt höchstens einer.
func sende_offizier(offizier: Offizier, ziel: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if offizier == null or not offizier in front.offiziere:
		return "Dieser Offizier gehört nicht zur Welt."
	if offizier.in_ketten:
		return "Offizier %d liegt in Ketten." % offizier.nummer
	if offizier.unterwegs():
		return "Offizier %d ist bereits unterwegs." % offizier.nummer
	if ziel != SimWerte.BASIS and not (front.mauern.has(ziel) and front.gehalten(ziel)):
		return "Das Ziel %s ist weder eine gehaltene Linie noch die Basis." % ziel
	if offizier.ort == ziel:
		return "Offizier %d steht bereits in %s." % [offizier.nummer, ziel]
	var anderer: Offizier = front.belegt_von(ziel, offizier)
	if anderer != null:
		if anderer.fuehrt(ziel):
			return "%s führt bereits Offizier %d." % [ziel, anderer.nummer]
		return "%s ist bereits für Offizier %d reserviert." % [ziel, anderer.nummer]
	var route: Array[String] = front.weg(offizier.ort, ziel)
	if route.is_empty():
		return "Kein Weg von %s nach %s." % [offizier.ort, ziel]
	if werte.reisezeit:
		offizier.weg = route
	else:
		offizier.ankommen(ziel)
	return ""


func steige_auf(reserve: float = 0.0) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not _ist_menge(reserve):
		return "Die Energiereserve muss endlich und mindestens 0 sein (angegeben: %s)." % reserve
	var kosten: float = held.aufstiegskosten()
	if not is_finite(kosten) or kosten <= 0.0:
		return "Aufstiegskosten müssen endlich und größer als 0 sein (berechnet: %s)." % kosten
	if not held.hat_aufstiegsenergie(kosten, reserve):
		return "Ein Aufstieg kostet %s eigene Energie, verfügbar sind %s." % [kosten, maxf(0.0, held.energie - reserve)]
	if not is_finite(held.energie) or held.energie - kosten == held.energie:
		return "Die Aufstiegskosten %s lassen sich von %s Energie nicht abbuchen." % [kosten, held.energie]
	if held.kraft >= SimHeld.MAX_KRAFT:
		return "Die Attributpunkte einer weiteren Heldenstufe sind zu groß."
	held.energie = maxf(reserve, held.energie - kosten)
	held.kraft += 1
	rueckhalt = maxf(0.0, rueckhalt - werte.kraft_rueckhalt)
	statistik["aufstiege"] += 1
	return ""


func verteile_attribut(name_attribut: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not held.attribute.has(name_attribut):
		return "Unbekanntes Attribut: %s." % name_attribut
	if held.freie_attributpunkte() <= 0:
		return "Der Held hat keinen freien Attributpunkt."
	held.attribute[name_attribut] += 1
	return ""


## Nimmt für einen freien Talentpunkt das nächste Talent des Zweigs.
func waehle_talent(zweig: String) -> String:
	var fehler: String = pruefe_talent(zweig)
	if fehler.is_empty():
		held.talente[zweig] += 1
	return fehler


## Leer, wenn der Held jetzt das nächste Talent des Zweigs wählen kann. Sonst der Grund.
func pruefe_talent(zweig: String) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if not held.talente.has(zweig):
		return "Unbekannter Zweig: %s." % zweig
	if held.talente[zweig] >= werte.held_talente_je_zweig[zweig]:
		return "Im Zweig %s sind alle %d Talente gewählt." % [zweig, werte.held_talente_je_zweig[zweig]]
	if held.freie_talentpunkte() <= 0:
		return "Der Held hat keinen freien Talentpunkt."
	return ""


## Legt den Gegenstand an dieser Stelle des Rucksacks auf seinen Platz. Liegt dort
## schon einer, tauschen beide: Der bisherige kommt an dieselbe Stelle des Rucksacks.
func lege_an(index: int) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if index < 0 or index >= held.rucksack.size():
		return "Im Rucksack liegt kein Gegenstand an Stelle %d, er enthält %d." % [index, held.rucksack.size()]
	var gegenstand: Dictionary = held.rucksack[index]
	var fehler: String = Gegenstand.pruefe(gegenstand)
	if not fehler.is_empty():
		return "Der Gegenstand an Stelle %d des Rucksacks lässt sich nicht anlegen. %s" % [index, fehler]
	var platz: String = gegenstand["platz"]
	var bisher: Dictionary = held.plaetze[platz]
	held.plaetze[platz] = gegenstand
	if bisher.is_empty():
		held.rucksack.remove_at(index)
	else:
		held.rucksack[index] = bisher
	return ""


func _erlaubt(art: String) -> bool:
	return spieler.erlaubt(art) if spieler != null else art in OHNE_BOT_EINSAETZE


## Leer, wenn die Option heute gilt und ihr Ausgang zu ihr passt.
func _pruefe_einsatz(option: Option, gespielt: Ausgang) -> String:
	if option == null:
		return "Es fehlt die Option."
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if held.regeneration > 0:
		return "Der Held regeneriert noch %d Tage." % held.regeneration
	var angeboten: bool = false
	for gueltig in optionen_held():
		angeboten = angeboten or (gueltig.art == option.art and gueltig.ziel == option.ziel and gueltig.tiefe == option.tiefe)
	if not angeboten:
		return "Die Option %s ist heute nicht angeboten." % option
	if option.art == "warten":
		return "" if gespielt == null else "Warten hat keinen Ausgang."
	if gespielt == null:
		return "" if spieler != null else "Ohne Bot braucht der Einsatz %s einen gespielten Ausgang." % option
	if not gespielt.art in AUSGAENGE:
		return "Unbekannter Ausgang: %s" % gespielt.art
	if not (_ist_menge(gespielt.energie) and _ist_menge(gespielt.erz)):
		return "Die Beute eines Ausgangs sind Mengen ab 0, nicht %s Energie und %s Erz." % [gespielt.energie, gespielt.erz]
	if option.art == "verteidigen" and gespielt.erz > 0.0:
		return "Ein Verteidigungseinsatz bringt kein Erz."
	if option.art == "verteidigen" and gespielt.energie > werte.verteidigung_energie:
		return "Ein Verteidigungseinsatz bringt höchstens %s Energie, nicht %s." % [werte.verteidigung_energie, gespielt.energie]
	if option.art == "verteidigen" and not gespielt.funde.is_empty():
		return "Ein Verteidigungseinsatz bringt keine Funde."
	if gespielt.befreite < 0:
		return "Befreite eines Ausgangs sind eine Zahl Menschen ab 0, nicht %d." % gespielt.befreite
	if gespielt.befreite > 0 and option.art == "verteidigen":
		return "Ein Verteidigungseinsatz befreit keine Gefangenen."
	if gespielt.befreite > befreibare():
		return "Der Einsatz meldet %d Befreite, befreien lassen sich heute höchstens %d." % [gespielt.befreite, befreibare()]
	if gespielt.offiziere < 0 or gespielt.offiziere > 1:
		return "Ein Einsatz bringt höchstens einen Offizier, gemeldet sind %d." % gespielt.offiziere
	if gespielt.offiziere > 0 and option.art == "verteidigen":
		return "Ein Verteidigungseinsatz befreit keinen Offizier."
	if gespielt.offiziere > 0 and not werte.geister:
		return "Ohne Geister (SimWerte.geister) gibt es keine Offiziere."
	for i in gespielt.funde.size():
		var mangel: String = Gegenstand.pruefe(gespielt.funde[i])
		if not mangel.is_empty():
			return "Fund %d des Ausgangs ist ungültig. %s" % [i + 1, mangel]
	return ""


## Leer, wenn die Welt läuft und der Abschnitt Befestigung und Einheiten annehmen kann.
func _pruefe_abschnitt(nummer: int) -> String:
	if not ende.is_empty():
		return "Die Welt ist beendet."
	if nummer < 0 or nummer >= front.abschnitte.size():
		return "Es gibt keinen Abschnitt %d." % nummer
	if front.abschnitte[nummer].gefallen:
		return "Abschnitt %d ist gefallen." % nummer
	return ""


func _ist_menge(wert: float) -> bool:
	return is_finite(wert) and wert >= 0.0


func bezahlbar(art: String) -> bool:
	return SimWerte.ARTEN.has(art) and erz >= werte.erzkosten(art) - SimWerte.ERZ_TOLERANZ


func _regenerationstag() -> void:
	bericht.clear()
	held.regeneration -= 1
	statistik["tage_regeneration"] += 1
	tag_vergeht()
	# Wie nach einem Einsatz: Ist ein Durchbruch heute abgelaufen, gilt vor der nächsten Entscheidung wieder Feld.
	if spieler != null and ende.is_empty():
		spieler.haltung_setzen(self)


## Ein neuer Trupp steht am Herkunftsort. Mit Sammelpunkt zieht er von selbst
## dorthin. Ist der Sammelpunkt inzwischen gefallen, wartet er dort.
## Ohne Sammelpunkt weist der Bot ihn dem dringendsten Abschnitt zu.
func _neuer_trupp(staerke: float, art: String = SimWerte.SOLDATEN, sammelpunkt: String = "",
		herkunft: String = SimWerte.BASIS) -> void:
	var trupp: Trupp = front.stelle_auf(herkunft, staerke, art)
	var ziel: String = sammelpunkt
	if sammelpunkt.is_empty():
		var abschnitt: Front.Abschnitt = spieler.zuweisung(self) if spieler != null else null
		if abschnitt == null:
			return
		ziel = abschnitt.ort
	elif sammelpunkt == herkunft or not front.gehalten(sammelpunkt):
		return
	var fehler: String = ziehe([trupp], ziel)
	if not fehler.is_empty():
		push_error(fehler)


func _verteidigen(abschnitt: Front.Abschnitt, gespielt: Ausgang) -> void:
	var ausgang: String = gespielt.art if gespielt != null else _wuerfle_ausgang(0)
	abschnitt.held_heute = held.verteidigungsstaerke() * (0.5 if ausgang == "tod" else 1.0)
	held.verteidigt = abschnitt.nummer
	tag_vergeht()
	abschnitt.held_heute = 0.0
	held.verteidigt = -1
	if not ende.is_empty():
		return
	# Was der Held gewonnen hat, meldet das Spiel. Der Bot-Lauf rechnet es aus.
	var energie: float = gespielt.energie if gespielt != null else _verteidigungsenergie(ausgang)
	if ausgang == "tod":
		_held_stirbt(0, gespielt, energie, 0.0)
		return
	_liefere_ab(energie, 0.0, gespielt)
	if ausgang == "erfolg" and not abschnitt.gefallen:
		abschnitt.zustand = minf(100.0, abschnitt.zustand + werte.verteidigung_reparatur)
		if abschnitt.durchbruch_tage > 0:
			statistik["durchbrueche_geschlossen"] += 1
		front.schliesse_durchbruch(abschnitt)


## Energie des Helden aus einem Verteidigungseinsatz im Bot-Lauf: voll bei
## Erfolg, gemindert nach einem Misserfolg, beim Tod ein zufälliger Teil, wie
## bei der Beute der Hölle. Ohne Energie aus der Verteidigung gibt der Zufall
## der Welt dafür keine Zahl her.
func _verteidigungsenergie(ausgang: String) -> float:
	if werte.verteidigung_energie <= 0.0:
		return 0.0
	if ausgang == "tod":
		return werte.verteidigung_energie * rng.randf()
	return werte.verteidigung_energie * (1.0 if ausgang == "erfolg" else werte.misserfolg_beute)


func _hoellen_einsatz(option: Option, gespielt: Ausgang) -> void:
	var tiefe: int = option.tiefe
	var dauer: int = tiefe
	if option.art == "portal":
		dauer = werte.portal_tage
	elif option.art == "fuerst":
		dauer = werte.fuerst_tage
	# Durch ein Portal geht der Held ohne den Thron, alle anderen Wege kosten einen Übergang.
	if option.art != "portal":
		held.energie -= uebergangskosten(tiefe)
	statistik["tiefe_%d" % tiefe] += 1
	var ausgang: String
	if gespielt != null:
		ausgang = gespielt.art
	else:
		ausgang = _wuerfle_ausgang(tiefe) if option.art != "fuerst" else _wuerfle_fuerstenkampf()
	if ausgang == "tod":
		dauer = rng.randi_range(1, dauer)
	held.im_einsatz = true
	_einsatz_abgebrochen = false
	for i in dauer:
		tag_vergeht()
		if not ende.is_empty() or _einsatz_abgebrochen:
			break
	held.im_einsatz = false
	# Ein Endkampf am Thron ruft den Helden zurück, die Beute bleibt in der Hölle.
	if not ende.is_empty() or _einsatz_abgebrochen:
		return
	# Was der Held trägt, meldet das Spiel. Der Bot-Lauf würfelt es aus und
	# sammelt davon seinen festen Anteil als Erz.
	var energie: float
	var getragenes_erz: float
	var funde: Array[Dictionary] = []
	if gespielt != null:
		energie = gespielt.energie
		getragenes_erz = gespielt.erz
		funde = gespielt.funde.duplicate(true)
	else:
		var beute: float = werte.beute[tiefe] * werte.beute_anteil[option.art] \
				* rng.randf_range(1.0 - werte.beute_streuung, 1.0 + werte.beute_streuung)
		if ausgang == "tod":
			beute *= rng.randf()
		elif ausgang == "misserfolg":
			beute *= werte.misserfolg_beute
		getragenes_erz = beute * spieler.anteil_front
		energie = beute * (1.0 - spieler.anteil_front)
	if ausgang == "tod":
		_held_stirbt(tiefe, gespielt, energie, getragenes_erz, funde)
		return
	_liefere_ab(energie, getragenes_erz, gespielt)
	_funde_abliefern(funde)
	if gespielt != null:
		_befreite_abliefern(gespielt.befreite, gespielt)
		_offizier_abliefern(gespielt)
	if ausgang == "misserfolg":
		return
	# Funde und Befreite eines gespielten Einsatzes sind schon verbucht. Der Bot-Lauf würfelt sie aus.
	if gespielt == null:
		_befreie_gefangene(tiefe)
		_finde_gegenstand(tiefe)
		_finde_offizier(tiefe)
	if tiefe == 3 and not held.tiefe_drei_erreicht:
		held.tiefe_drei_erreicht = true
		held.taten += 1
	match option.art:
		"energie":
			if tiefe == 3 and rng.randf() < werte.artefakt_chance:
				held.artefakte += 1
				held.taten += 1
		"nachschub":
			var abschnitt: Front.Abschnitt = front.abschnitte[option.ziel]
			abschnitt.aufmarsch *= 1.0 - werte.nachschub_wirkung[tiefe]
		"portal":
			var abschnitt: Front.Abschnitt = front.abschnitte[option.ziel]
			if abschnitt.portale > 0:
				abschnitt.portale -= 1
				held.taten += 1
				statistik["portale_geschlossen"] += 1
		"fuerst":
			ende = "sieg"
			for abschnitt in front.abschnitte:
				front.messende(abschnitt)
			ursache = "fuerst_besiegt"


func _wuerfle_ausgang(index: int) -> String:
	if rng.randf() < held.todeschance(index):
		return "tod"
	return "erfolg" if rng.randf() < held.erfolgschance(index) else "misserfolg"


func _wuerfle_fuerstenkampf() -> String:
	if rng.randf() < held.todeschance(3):
		return "tod"
	return "erfolg" if rng.randf() < held.fuerst_chance() else "misserfolg"


## Tod: Regeneration je nach Tiefe, ein Teil der eigenen Energie und der
## getragenen Beute geht verloren, Energie wie Erz. Das Erz, das die Basis schon
## hat, bleibt. Von den Funden fehlen danach ihre Zahl mal tod_beute_verlust,
## aufgerundet. Welche, würfelt der Zufall der Welt, ohne Funde gibt er keine
## Zahl her. Von den Befreiten fallen ebenso viele zurück in Ketten, ohne Wurf.
## Heldenstufe, Attribute, Talente, angelegte Ausrüstung und Rucksack bleiben
## erhalten.
func _held_stirbt(index: int, gespielt: Ausgang, energie: float, getragenes_erz: float, funde: Array[Dictionary] = []) -> void:
	held.tode += 1
	held.regeneration = werte.tod_regeneration[index]
	held.energie *= 1.0 - werte.tod_energie_verlust
	var bleibt: float = 1.0 - werte.tod_beute_verlust
	_liefere_ab(energie * bleibt, getragenes_erz * bleibt, gespielt)
	var verlust: int = mini(funde.size(), ceili(funde.size() * werte.tod_beute_verlust))
	for i in verlust:
		funde.remove_at(rng.randi_range(0, funde.size() - 1))
	_funde_abliefern(funde)
	if gespielt != null:
		var befreite_getragen: int = gespielt.befreite
		_befreite_abliefern(befreite_getragen - mini(befreite_getragen, ceili(befreite_getragen * werte.tod_beute_verlust)), gespielt)


## Beute, die am Thron ankommt: Die Energie geht an den Helden, das Erz an die
## Basis. Ein gespielter Ausgang bekommt eingetragen, was angekommen ist.
func _liefere_ab(energie: float, getragenes_erz: float, gespielt: Ausgang) -> void:
	erz += getragenes_erz
	erz_ertrag += getragenes_erz
	held.energie += energie
	if gespielt != null:
		gespielt.energie_angekommen = energie
		gespielt.erz_angekommen = getragenes_erz


## Ein erfolgreicher Einsatz des Bots befreit einen Anteil der Gefangenen nach
## seiner Tiefe. Gespielte Einsätze melden stattdessen ihre Befreiten
## (_befreite_abliefern()). Ohne Bot wird hier niemand befreit.
func _befreie_gefangene(tiefe: int) -> void:
	if spieler == null or not werte.befreite_aktiv:
		return
	_befreie(gefangene * werte.befreiung_anteil[tiefe])


## Die Befreiten eines gespielten Einsatzes, die am Thron ankommen. Die Welt hat
## ihre Zahl vor dem Einsatz gegen die Gefangenen geprüft.
func _befreite_abliefern(menschen: int, gespielt: Ausgang) -> void:
	gespielt.befreite_angekommen = menschen
	_befreie(float(menschen))


## Der Offizier eines gespielten Einsatzes kommt am Thron an, wie ein Fund des
## Bot-Laufs (_finde_offizier). Stirbt der Held, liegt er weiter in Ketten.
func _offizier_abliefern(gespielt: Ausgang) -> void:
	if gespielt.offiziere == 0:
		return
	gespielt.offizier_angekommen = front.befreie_offizier().nummer
	statistik["offiziere"] += 1


## Befreite kommen als gewonnene Menschen in die Versorgung, ohne Versorgung
## wie der übrige Nachschub als Erz. Ohne das Gefangenenmodell (T59) ziehen sie
## als Trupp von der Basis zum dringendsten Abschnitt.
func _befreie(menge: float) -> void:
	if menge <= 0.0:
		return
	gefangene -= menge
	befreite += menge
	if not werte.gefangene_aktiv:
		_neuer_trupp(menge)
	elif werte.versorgung_aktiv:
		versorgung += menge * werte.versorgung_je_befreitem
	else:
		var ersatz: float = staerke_aus_befreiten(menge) / werte.befestigung_je_erz
		erz += ersatz
		erz_ertrag += ersatz


## Menschen geraten an der Linie `ort` in Ketten. Der Kampfbericht nennt sie am
## Ende des Tags je Ort (tag_vergeht()).
func _verschleppe(menschen: float, ort: String) -> void:
	gefangene += menschen
	verschleppte += menschen
	verschleppte_heute += menschen
	_verschleppt_je_ort[ort] = _verschleppt_je_ort.get(ort, 0.0) + menschen


## Gemeldete Funde, die am Thron ankommen, kommen in den Rucksack.
func _funde_abliefern(funde: Array[Dictionary]) -> void:
	held.rucksack.append_array(funde)
	statistik["gegenstaende"] += funde.size()


## Zahlenmodell: Ein erfolgreicher Einsatz in der Hölle bringt mit der Chance
## seiner Tiefe einen Gegenstand in den Rucksack. Ohne die Regel entsteht keiner,
## und der Zufall der Welt gibt dafür keine Zahl her.
func _finde_gegenstand(tiefe: int) -> void:
	if not werte.ausruestung_aktiv or rng.randf() >= werte.gegenstand_chance[tiefe]:
		return
	var gegenstand: Dictionary = Gegenstand.erzeuge(werte, rng, tiefe, werte.gegenstand_reihe[tiefe])
	# Ungültige Werte hat erzeuge() gemeldet, in den Rucksack kommt nur ein gültiger Gegenstand.
	if gegenstand.is_empty():
		return
	held.rucksack.append(gegenstand)
	statistik["gegenstaende"] += 1


## Zahlenmodell: Ein erfolgreicher Einsatz des Bots in der Hölle findet mit der
## Chance seiner Tiefe einen Offizier in Ketten. Ohne die Regel gibt der Zufall
## der Welt dafür keine Zahl her. Gespielte Einsätze melden ab T68 ihren Fund.
func _finde_offizier(tiefe: int) -> void:
	if not werte.geister or rng.randf() >= werte.offizier_chance[tiefe]:
		return
	front.befreie_offizier()
	statistik["offiziere"] += 1


func _linien_fallen(gefallene: Array[Front.Abschnitt]) -> void:
	var orte: Array[String] = []
	# Auch bei mehreren Fällen und einem vorzeitigen Ende am Thron gehen alle Mauern
	# verloren, und der Offizier jeder Linie kommt wieder in Ketten.
	for abschnitt in gefallene:
		front.melde("fall", abschnitt.ort)
		if front.mauern[abschnitt.ort].stufe > 0:
			front.melde("mauer", abschnitt.ort, front.mauern[abschnitt.ort].stufe)
		front.messende(abschnitt)
		front.mauern[abschnitt.ort].haltung = SimWerte.FELD
		front.mauern[abschnitt.ort].zerstoere()
		var gefesselt: Offizier = front.kette_offizier(abschnitt.ort)
		if gefesselt != null:
			front.melde("offizier", abschnitt.ort, gefesselt.nummer)
	for abschnitt in gefallene:
		orte.append(abschnitt.ort)
		if werte.siedlungen and abschnitt.nummer == 0:
			for ort in SimWerte.SIEDLUNGEN:
				if SimWerte.SIEDLUNGEN[ort] != abschnitt.ort:
					continue
				if front.gehalten(ort):
					front.melde("siedlung", ort)
				orte.append(ort)
				# Wartende teilen den Rückzug der Linie, auch am Thron.
				for trupp in front.trupps:
					if trupp.ort == ort and trupp.marsch_tage == 0 and trupp.rueckweg == 0.0:
						trupp.ankommen(abschnitt.ort)
				for i in range(_produktion.size() - 1, -1, -1):
					if _produktion[i]["herkunft"] == ort:
						_produktion.remove_at(i)
						if ort not in abbrueche:
							abbrueche.append(ort)
		_verbuche_fall(abschnitt)
		if not ende.is_empty():
			break
	front.sperre(orte)


func _verbuche_fall(abschnitt: Front.Abschnitt) -> void:
	_linien_gefallen += 1
	statistik["linien_gefallen"] += 1
	# Nur die gemeinsame Referenz vor T54 behält die frühere Abrechnung
	# am Thron (Befestigung bleibt, jeder Fall erzeugt Gefangene).
	var referenz: bool = spieler != null and not werte.reisezeit and not werte.bot_verlegt
	if werte.gefangene_aktiv:
		# Wer bis zum Fall nicht evakuiert ist, gerät in Ketten.
		_verschleppe(abschnitt.bevoelkerung, abschnitt.ort)
	elif werte.befreite_aktiv and (not abschnitt.wiederhergestellt or referenz):
		gefangene += werte.gefangene_je_linie
	verlorene += abschnitt.bevoelkerung
	abschnitt.bevoelkerung = 0.0
	rueckhalt = maxf(0.0, rueckhalt - werte.rueckhalt_linie_faellt)
	var alt: String = abschnitt.ort
	if front.letzte_linie(abschnitt):
		if not referenz:
			abschnitt.befestigung = 0.0
		_endkampf(abschnitt)
		return
	abschnitt.linie += 1
	abschnitt.zustand = 100.0
	var verlust: float = front.rueckzug(alt, abschnitt.ort) + abschnitt.truppen_kirche
	abschnitt.truppen_kirche *= maxf(0.0, 1.0 - werte.rueckzug_verlust)
	verlust -= abschnitt.truppen_kirche
	if werte.gefangene_aktiv:
		_verschleppe(verlust * werte.rueckzug_gefangen * werte.menschen_je_staerke, alt)
	abschnitt.befestigung = 0.0
	abschnitt.durchbruch_tage = 0
	abschnitt.bevoelkerung = werte.bevoelkerung_je_zone[abschnitt.linie]


## Die Front erreicht die Basis: Der Held kämpft um den Thron, auch geschwächt.
func _endkampf(abschnitt: Front.Abschnitt) -> void:
	var chance: float = held.endkampf_chance(statistik["endkaempfe"])
	statistik["endkaempfe"] += 1
	if held.im_einsatz:
		_einsatz_abgebrochen = true
	held.regeneration = 0
	if rng.randf() < chance:
		abschnitt.wiederhergestellt = true
		abschnitt.zustand = werte.endkampf_wiederherstellung
		abschnitt.aufmarsch = 0.0
		abschnitt.sturm_tage = 0
		abschnitt.durchbruch_tage = 0
		return
	abschnitt.gefallen = true
	ende = "thron"
	var sortiert: Array[String] = abschnitt.ursachen_nach_gewicht()
	ursache = sortiert[0]
	for name_ursache: String in sortiert.slice(0, URSACHEN_IM_BERICHT):
		if abschnitt.ursachen[name_ursache] > 0.0:
			ursachen.append(name_ursache)


func ertrag(ort: String) -> float:
	if not SimWerte.ERTRAG.has(ort):
		push_error("Unbekannte Siedlung %s." % ort)
		return 0.0
	if not werte.versorgung_aktiv or not front.gehalten(ort):
		return 0.0
	return SimWerte.ERTRAG[ort] * _kirchenfaktor()


func _kirchenfaktor() -> float:
	return werte.versorgung_bei_misstrauen if rueckhalt < werte.rueckhalt_schwelle else 1.0


func _versorgen_und_evakuieren() -> void:
	var einnahme: float = 0.0
	var gerettet_heute: float = 0.0
	for abschnitt in front.abschnitte:
		if abschnitt.gefallen:
			continue
		if not werte.siedlungen:
			einnahme += werte.versorgung_je_abschnitt * werte.gebiet_anteil[abschnitt.linie]
		var rate: float = werte.evakuierung_je_tag * (werte.evakuierung_mit_held if held.verteidigt == abschnitt.nummer else 1.0)
		var menschen: float = abschnitt.bevoelkerung * minf(1.0, rate)
		abschnitt.bevoelkerung -= menschen
		gerettet_heute += menschen
	gerettete += gerettet_heute
	rueckhalt = clampf(rueckhalt + gerettet_heute / werte.gerettete_je_rueckhalt, 0.0, 100.0)
	if werte.versorgung_aktiv:
		if werte.siedlungen:
			for ort in SimWerte.SIEDLUNGEN:
				versorgung += ertrag(ort)
		else:
			versorgung += einnahme * _kirchenfaktor()
		# Versorgung und Erz gehen einmal beim Start ab. Ist die gewählte Art
		# zu teuer, bleibt die Versorgung liegen (produktion_meldung()).
		while versorgung >= werte.einheit_kosten:
			# Auch während eines mehrtägigen Einsatzes kann die Linie fallen
			# oder der vorige Start das letzte Erz verbrauchen.
			if spieler != null:
				spieler.pruefe_auftrag(self)
			var art: String = naechste_art()
			if art.is_empty():
				break
			versorgung -= werte.einheit_kosten
			erz = maxf(0.0, erz - werte.erzkosten(art))
			erz_reiter += werte.erzkosten(art)
			if produktion_art.is_empty():
				_produktion_folge = (SimWerte.ARTEN.keys().find(art) + 1) % SimWerte.ARTEN.size()
			_produktion.append({"art": art, "herkunft": herkunft_fuer(art), "sammelpunkt": produktion_sammelpunkt, "tage": werte.produktion_tage})
	else:
		# Gleich viel Nachschub wie mit voller Versorgung, aber unabhängig vom
		# gehaltenen Gebiet, als Erz der Basis.
		var voll: float = werte.versorgung_je_abschnitt * werte.abschnitte
		var ersatz: float = voll * _kirchenfaktor() * werte.einheit_staerke / werte.einheit_kosten / werte.befestigung_je_erz
		erz += ersatz
		erz_ertrag += ersatz
	for i in range(_produktion.size() - 1, -1, -1):
		var auftrag: Dictionary = _produktion[i]
		auftrag["tage"] -= 1
		if auftrag["tage"] <= 0:
			_produktion.remove_at(i)
			var sammelpunkt: String = auftrag["sammelpunkt"]
			# Ohne Bot und ohne Sammelpunkt zieht der Trupp zur aktiven eigenen Linie.
			if sammelpunkt.is_empty() and spieler == null:
				sammelpunkt = front.abschnitte[0].ort
			_neuer_trupp(werte.einheit_staerke, auftrag["art"], sammelpunkt, auftrag["herkunft"])


func _lagebild_merken() -> void:
	var bild := PackedFloat32Array()
	for abschnitt in front.abschnitte:
		bild.append(front.verteidigung(abschnitt))
		bild.append(abschnitt.zustand)
		for staerke in front.staerke_je_rolle(abschnitt):
			bild.append(staerke)
	_lagebilder.append(bild)
	if _lagebilder.size() > 10:
		_lagebilder.pop_front()
