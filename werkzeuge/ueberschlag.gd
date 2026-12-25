extends SceneTree
## Überschlagsrechnung für Teil 4c (T112): prüft die Verhältnisse von Stockwerk,
## Ertrag, Thronkraft, Account-Stufe und Front mit den Spielzeiten aus dem Spiel.
##
##   godot --headless --path . --script res://werkzeuge/ueberschlag.gd -- welt.csv bleiben.csv absteigen.csv
##
## Sie rechnet mit Mittelwerten und ohne Zufall, zeigt also Verhältnisse und keine
## Streuung. Die Front rechnet sie nicht nach: Wie lange eine Welt hält, ist ein
## Messwert. Spielwerte kommen aus SimWerte und KampfWerte, Regeln aus deren Klassen.
## Alles, was noch nicht gebaut oder entschieden ist, steht unten als Annahme.
##
## Exit-Code 1, wenn eine CSV, eine Spalte oder ein nötiger Messwert fehlt oder ein
## Wert ungültig ist, 2 bei falschen Argumenten.

# --- Annahmen -----------------------------------------------------------
# Vorläufige Werte: [Wert, Bedeutung und Herkunft]. Bestätigt sind sie erst, wenn
# der Inhaber sie bestätigt hat.

const ANNAHMEN: Dictionary[String, Array] = {
	"abstieg_ab": [1.0, "so viele Stockwerke über dem eigenen liegt die Augenhöhe, ab der der Held absteigt (Plan 4c, Balance)"],
	"anteil_hoelle": [1.0, "Einsätze in der Hölle je Tag bei „vor allem Hölle“"],
	"anteil_verteidigung": [0.25, "Einsätze in der Hölle je Tag bei „vor allem Verteidigung“"],
	"ansparen": [0.5, "Anteil der gemessenen Weltlänge, in dem „Ansparen“ nur verteidigt"],
	"neu_besetzt_nach": [8.0, "Einsätze, nach denen ein geräumter Raum wieder Energie bringt (Plan 4c, Platzhalter)"],
	"kraft_je_tag": [1.0, "Thronkraft je Tag (Plan 4c, Platzhalter)"],
	"kraft_frei_bis": [2.0, "bis zu diesem Stockwerk kostet ein Einsatz 1 Kraft (Plan 4c, Platzhalter)"],
	"kraft_je_stockwerk": [0.25, "Kraft mehr je weiterem Stockwerk, so viel senkt auch eine Thronstufe (Plan 4c, Platzhalter)"],
	"thronstufe_vielfaches": [4.0, "Preis einer Thronstufe in Heldenstufen ihres Stockwerks (Plan 4c, Platzhalter)"],
	"anker_raeume": [2.0, "Räume, die ein Anker samt Weg kostet (Schätzung, seine Bewachung ist halb so stark wie ein Raum)"],
	"anker_zerstoeren": [1.0, "1: Der Held zerstört jeden Anker seines Stockwerks, sobald der Einsatz für „anker_raeume“ reicht, 0: keinen"],
	"siegel_je_stockwerk": [2.0, "Siegel je Stockwerk (Plan 4c, Platzhalter)"],
	"siegel_wirkung": [0.05, "Anteil vom Rest, um den ein Siegel den Zuwachs des Budgets senkt (Plan 4c, Platzhalter)"],
	"verschleppte_je_tag": [725.0, "Verschleppte je Tag (Lauf ohne Helden vom 24. Dezember 2026, drei Seeds: 717 bis 739)"],
	"start_energie": [5.0, "Startenergie ab Account-Stufe 1, je weitere Stufe 1 mehr (Plan 4e, Paket 2)"],
	"start_energie_max": [10.0, "höchste Startenergie (Plan 4e, Paket 2)"],
	"punkte_stockwerk_1": [3.0, "Punkte für das ganze Stockwerk 1 (Plan 4e, Paket 2)"],
	"punkte_stockwerk": [10.0, "Punkte je weiterem Stockwerk, dazu seine Nummer (Plan 4e, Paket 2)"],
	"punkte_portal": [15.0, "Punkte je geschlossenem Portal (Plan 4e, Paket 2)"],
	"punkte_kamerad": [15.0, "Punkte je Kamerad (Plan 4e, Paket 2)"],
	"punkte_gerettete": [15.0, "Punkte für Gerettete in der gemessenen Welt (Plan 4e, Paket 2)"],
	"punkte_tag": [0.5, "Punkte je Tag, der zählt (Plan 4e, Paket 2)"],
	"punkte_tag_raeume": [3.0, "geräumte Räume ohne Anker, ab denen ein Tag in der Hölle samt seinen Geretteten zählt, sonst zählt nur ein ganz gehaltener Durchbruch (Plan 4e, Paket 2)"],
	"punkte_tag_max": [15.0, "höchstens so viele Punkte für Tage (Plan 4e, Paket 2)"],
	"kamerad_1_bis": [3.0, "der erste Kamerad liegt in den Stockwerken 1 bis zu diesem, die übrigen je Tiefe (Plan 4c, Paket 4)"],
}
## Anteil jedes Dämonenkerns ohne Account-Stufe in Prozent. Mit ihm gelten die Energiewerte des Spiels.
const ANTEIL_START: float = 1.0
const ANTEIL_MAX: float = 100.0
## Prozentpunkte je Account-Stufe, Punkte für die erste Stufe und Anteil, um den jede
## weitere teurer ist (Plan 4e, Paket 2). Entschieden sind die Prozentpunkte, die Preise sind Platzhalter.
const KURVEN: Dictionary[String, Array] = {
	"entschieden": [0.25, 60.0, 0.08],
	"Vergleich": [1.0, 100.0, 0.40],
}
## Chance je Welt, den erreichten Fürsten zu besiegen. Eine Regel gibt es noch nicht.
const SIEGCHANCEN: Array[float] = [0.01, 0.1]
## Länge jeder Welt ab Account-Stufe 1 als Vielfaches der gemessenen.
const LAENGEN: Array[float] = [1.0, 1.5, 2.0]
## So viele Stockwerke hinken die Gegenstände der Augenhöhe hinterher.
const RUECKSTAENDE: Array[int] = [0, 2, 4]

# --- Entschiedene Ziele und Messwerte aus dem Zahlenmodell ----------------

const ZIEL_WELTEN: int = 45
const ZIEL_STUNDEN_SPAET: float = 6.0
const ZIEL_TAGE := Vector2(20.0, 25.0)
## Zielwerte aus Schritt 1b: Abstand zu den einseitigen Strategien und zur schlechtesten, Tode.
const ZIEL_ABSTAND: float = 0.2
const ZIEL_SPANNE: float = 0.3
const ZIEL_TODE := Vector2(4.0, 6.0)
## T110, Mittel der Seeds 1, 7001 und 20001 (Ergebnisse, 24. Dezember 2026).
const TAGE_OHNE_HELD: float = 13.9
const PORTALE_OHNE_HELD: float = 2.35
## Mit diesen Werten hat T110 gemessen. Weichen sie ab, ist die Messung veraltet.
const T110_WERTE: Dictionary[String, float] = {
	"kern_haltetage": 6.5, "kern_durchbruch_chance": 0.14, "kern_fuerst_budget_je_tag": 1.4,
}
## Alte Regeln: Tage der ersten Welt mit gemischtem Bot und ohne Helden (Umsetzungsplan 1b, T110).
const TAGE_ALT: float = 39.3
const TAGE_ALT_OHNE_HELD: float = 23.8

# --- Aufbau der Rechnung --------------------------------------------------

const WELTEN_MAX: int = 100
const STUFEN_MAX: int = 600
const KARTEN: int = 40
const EPS: float = 1e-9
## So nah an einer Grenze ist das Verhältnis der Räume je Einsatz unklar.
const UNKLAR: float = 0.1
## Die Grenzen neben Energie und Tagen: Weg durch die Räume, Stärke nur vom Thron, Thronkraft.
const ALLE_GRENZEN: Array[String] = ["weg", "staerke", "kraft"]
const AUSGAENGE: Array[String] = ["erfolg", "misserfolg", "tod", "weltende", "abgelehnt"]


## Eine Datei: eine Welt, soweit sie gespielt ist.
class Datei:
	var name: String
	var tage: int = 0
	var hoelle: int = 0
	var verteidigungen: int = 0
	var tode: int = 0
	var tiefstes: int = 0
	## -1 ohne Weltzeile.
	var stunden: float = -1.0
	## Einsätze an Tagen, die für die Account-Erfahrung zählen: genug geräumte Räume
	## oder ein ganz gehaltener Durchbruch.
	var hoelle_zaehlt: int = 0
	var gehalten: int = 0
	## Bis zu diesem Spieltag steckt der Verlauf schon in einer früheren Datei.
	var gemeinsam_bis: int = 0
	## Stockwerk nach der letzten Höllenzeile, 0 vor der ersten.
	var stockwerk: int = 0
	## Energie der Verteidigungen seit der letzten Höllenzeile. Ihr Stockwerk nennt
	## erst die nächste, die CSV führt es bei einer Verteidigung nicht.
	var offene_verteidigungen: Array[float] = []


## Ein Einsatz in der Hölle, ohne abgebrochene.
class Gang:
	var stockwerk: int
	var abstiege: int
	var geraeumt: int
	var abstand: float
	var energie: float
	var erz: float
	var befreite: float
	var dauer: float
	var ritual: float = -1.0
	var verstaerkungen: int
	var tod: bool


class Spielweise:
	var name: String
	## Einsätze in der Hölle je Tag, solange die Thronkraft reicht.
	var hoelle: float
	var steigt_ab: bool = true
	var spart: bool = false
	## Zerstört er die Anker in seinem Stockwerk?
	var schliesst: bool = ANNAHMEN["anker_zerstoeren"][0] > 0.0
	## puenktlich, spaet oder nie
	var thronkauf: String = "puenktlich"

	func _init(neuer_name: String, anteil: float) -> void:
		name = neuer_name
		hoelle = anteil


## Eine gerechnete Welt.
class Verlauf:
	var tage: int
	## Energie auf dem Konto und gekaufte Heldenstufen.
	var konto: float = 0.0
	var heldenstufe: int = 0
	var stockwerk: int = 1
	## Geräumte Räume im Stockwerk des Helden und Anteil des direkten Wegs darin.
	var geraeumt: float = 0.0
	var weganteil: float = 0.0
	var hoelle: int = 0
	var verteidigt: int = 0
	var energie: float = 0.0
	var erz: float = 0.0
	var befreite: float = 0.0
	var portale_auf: int = 0
	var portale_zu: int = 0
	var thronstufen: int = 0
	var kameraden: float = 0.0
	var account: int = 0
	## Punkte und Stunden am Ende jedes Tages.
	var punkte: Array[float] = []
	var stunden: Array[float] = []
	var stockwerke: Array[int] = []
	## Bis zum Tag, an dem der Held den Fürsten erreicht: Einsätze in der Hölle, Räume
	## und davon die bei einem Abstand zur Augenhöhe ohne Messwerte.
	var einsaetze: int = 0
	var raeume: float = 0.0
	var ungemessen: float = 0.0
	## Tag, an dem der Held den Raum des Fürsten erreicht. 0, wenn nie.
	var fuerst_tag: int = 0

	## Tiefster Punkt als Stockwerk/Reihe, wie im Weltbericht ab Reihe 1.
	func tiefe(reihen: int) -> String:
		return "%d/%d" % [stockwerk, mini(reihen, 1 + floori(weganteil * reihen))]


var _fehler: PackedStringArray = []
var _werte: SimWerte
var _kampf: KampfWerte
var _welt: Welt

# Messwerte
var _dateien: Array[Datei] = []
var _einsaetze: Array[Gang] = []
var _verteidigung_dauern: Array[float] = []
var _verteidigung_erfolge: int = 0
## Je Verteidigung mit bekanntem Stockwerk: heimgebrachte Energie als Anteil der vollen.
var _verteidigung_anteile: Array[float] = []
var _tageszeiten: Array[float] = []
var _doppelte: int = 0
var _abbrueche: int = 0
var _gemessen: Datei
## Je Abstand zur Augenhöhe: [mittlerer Abstand, Räume je Einsatz, Einsätze, Tode], nach Abstand sortiert.
var _stufen_raeume: Array[Array] = []
## Kleinster und größter gemessener Abstand der Einsätze ohne Abstieg.
var _abstand_min: float = INF
var _abstand_max: float = -INF
var _ankunft_gemessen: float
## Höchstens 1, sonst vermehrte die Rechnung Erz und Befreite.
var _ankunft: float
var _sek_je_raum: float
var _ritual: float
## Anteil der Einsätze in der Hölle mit Ritual.
var _ritual_anteil: float
var _verteidigung_dauer: float
var _strategie: float
var _verteidigung_quote: float
## Mittlerer Anteil der vollen Energie, den eine Verteidigung heimbringt, auch eine nicht gehaltene.
var _verteidigung_anteil: float = 0.0

# Aus den Spielwerten abgeleitet
var _energie_je_raum: float = 0.0
var _erz_je_raum: float = 0.0
## Mittlerer Anteil des freien Vorrats, den ein Raum in Stockwerk 1 bringt.
var _gefangene_je_raum: float = 0.0
var _weg: float
var _wegspanne: Vector2i
var _raeume_je_stockwerk: int
## Heldenstufen auf Augenhöhe mit dem Stockwerk (Index), dazu Augenhöhe und Kosten je Heldenstufe.
var _stufe_fuer: Array[float] = []
var _augenhoehe: PackedFloat64Array = []
var _stufenkosten: PackedFloat64Array = []


func _initialize() -> void:
	var argumente: PackedStringArray = OS.get_cmdline_user_args()
	if argumente.is_empty():
		_ende(2, "Es fehlen die CSV-Dateien der Spielzeiten. Aufruf: -- welt.csv [weitere.csv …]")
		return
	for argument: String in argumente:
		if argument.begins_with("--"):
			_ende(2, "Unbekannter Schalter %s. Erwartet werden nur CSV-Dateien." % argument)
			return
	_werte = SimWerte.fuer_spiel()
	_kampf = KampfWerte.new()
	_welt = Welt.new(_werte, 1, "mittel", Welt.OHNE_BOT, 0)
	if not _welt.ende.is_empty() or not _werte.ausruestung_aktiv or not _werte.gefangene_aktiv:
		_ende(1, "Mit diesen Spielwerten beginnt keine Welt des Kerns. %s" % _welt.ursache)
		return
	_lies(argumente)
	if _fehler.is_empty():
		_leite_spielwerte_ab()
	if _fehler.is_empty():
		_werte_messung_aus()
	if not _fehler.is_empty():
		_ende(1, "\n".join(_fehler))
		return
	_drucke_grundlagen()
	_drucke_raeume()
	var folgen: Dictionary[String, Array] = _drucke_grenzen()
	_drucke_spielweisen(folgen)
	_drucke_thronkraft()
	_drucke_portale()
	_drucke_fuerst(folgen)
	_drucke_account(folgen)
	_drucke_gegenstaende()
	_drucke_gefangene()
	_drucke_ziele(folgen)
	if not _fehler.is_empty():
		_ende(1, "\n".join(_fehler))
		return
	quit(0)


func _ende(code: int, meldung: String) -> void:
	printerr(meldung)
	quit(code)


static func _a(name_wert: String) -> float:
	return ANNAHMEN[name_wert][0]


# --- Messwerte lesen ------------------------------------------------------

func _lies(pfade: PackedStringArray) -> void:
	# Gleiche Zeilen aus mehreren Dateien zählen einmal, denn beide Wege einer Kopie
	# enthalten den Verlauf davor. Innerhalb einer Datei ist jede Zeile ein eigener Einsatz.
	var gesehen: Dictionary[String, int] = {}
	for i in pfade.size():
		var datei_name: String = pfade[i].get_file()
		var datei := FileAccess.open(pfade[i], FileAccess.READ)
		if datei == null:
			_fehler.append("%s: nicht lesbar (%s)." % [datei_name, error_string(FileAccess.get_open_error())])
			continue
		var zeilen: PackedStringArray = datei.get_as_text().replace("\r", "").split("\n", false)
		var spalten: PackedStringArray = zeilen[0].split(",") if not zeilen.is_empty() else PackedStringArray()
		var fehlend: PackedStringArray = []
		for spalte: String in Spielzeiten.SPALTEN.split(","):
			if spalte not in spalten:
				fehlend.append(spalte)
		if not fehlend.is_empty():
			_fehler.append("%s: Es fehlt die Spalte %s." % [datei_name, ", ".join(fehlend)])
			continue
		var stand := Datei.new()
		stand.name = datei_name
		for nummer in range(1, zeilen.size()):
			var felder: PackedStringArray = zeilen[nummer].split(",")
			var ort: String = "%s, Zeile %d" % [datei_name, nummer + 1]
			if felder.size() != spalten.size():
				_fehler.append("%s: %d Felder statt %d." % [ort, felder.size(), spalten.size()])
				continue
			var zeile: Dictionary[String, String] = {}
			for j in spalten.size():
				zeile[spalten[j]] = felder[j]
			var doppelt: bool = gesehen.get(zeilen[nummer], i) != i
			gesehen.get_or_add(zeilen[nummer], i)
			_lies_zeile(zeile, ort, stand, doppelt)
		# Nach der letzten Höllenzeile gilt das Stockwerk, in dem sie endete.
		if stand.stockwerk > 0:
			_werte_verteidigungen_aus(stand, stand.stockwerk)
		if stand.stunden < 0.0:
			_fehler.append("%s: Es fehlt die Weltzeile mit der Spielzeit." % datei_name)
		_dateien.append(stand)


func _lies_zeile(zeile: Dictionary[String, String], ort: String, stand: Datei, doppelt: bool) -> void:
	match zeile["zeile"]:
		"welt":
			stand.stunden = _zahl(zeile, "aktiv_s", ort) / 3600.0
		"tag":
			var spieltag: int = roundi(_zahl(zeile, "spieltag", ort))
			stand.tage = maxi(stand.tage, spieltag)
			var strategie: float = _zahl(zeile, "strategie_s", ort)
			# Nach einem gemeinsamen Tag oder Einsatz fällt die Kopie in den laufenden Tag.
			# Seine Zeit vor der Kopie steht schon in der früheren Datei, er zählt nur dort.
			# Seed und Spieltag allein genügen nicht, die Stockwerk-Probe nutzt immer denselben Seed.
			if doppelt:
				stand.gemeinsam_bis = maxi(stand.gemeinsam_bis, spieltag + 1)
			elif spieltag > stand.gemeinsam_bis:
				_tageszeiten.append(strategie)
		"einsatz":
			_lies_einsatz(zeile, ort, stand, doppelt)
		_:
			_fehler.append("%s: Unbekannte Art der Zeile „%s“." % [ort, zeile["zeile"]])


func _lies_einsatz(zeile: Dictionary[String, String], ort: String, stand: Datei, doppelt: bool) -> void:
	var ausgang: String = zeile["ausgang"]
	if zeile["art"] not in ["energie", "verteidigen"] or ausgang not in AUSGAENGE:
		_fehler.append("%s: Unbekannter Einsatz „%s“ mit Ausgang „%s“." % [ort, zeile["art"], ausgang])
		return
	var spieltag: int = roundi(_zahl(zeile, "spieltag", ort))
	stand.tage = maxi(stand.tage, spieltag)
	if doppelt:
		stand.gemeinsam_bis = maxi(stand.gemeinsam_bis, spieltag)
	# Ein abgelehnter Ausgang hat den Tag nicht verbraucht, der Einsatz folgt noch einmal.
	if ausgang == "abgelehnt":
		return
	var hoelle: bool = zeile["art"] == "energie"
	var abbruch: bool = zeile["todesursache"] == "abbruch"
	var geraeumt: int = roundi(_zahl(zeile, "geraeumt", ort)) if hoelle and not abbruch else 0
	stand.tode += int(ausgang == "tod")
	if hoelle:
		stand.hoelle += 1
		stand.hoelle_zaehlt += int(geraeumt >= _a("punkte_tag_raeume"))
		var beginn: int = roundi(_zahl(zeile, "stockwerk", ort))
		_werte_verteidigungen_aus(stand, beginn)
		stand.stockwerk = beginn + (0 if abbruch else roundi(_zahl(zeile, "abstiege", ort)))
		stand.tiefstes = maxi(stand.tiefstes, stand.stockwerk)
	else:
		stand.verteidigungen += 1
		stand.gehalten += int(ausgang == "erfolg")
	if doppelt:
		_doppelte += 1
		return
	if abbruch:
		_abbrueche += 1
		return
	var dauer: float = _zahl(zeile, "dauer_s", ort)
	if not hoelle:
		_verteidigung_dauern.append(dauer)
		_verteidigung_erfolge += int(ausgang == "erfolg")
		stand.offene_verteidigungen.append(_zahl(zeile, "energie", ort))
		return
	var einsatz := Gang.new()
	einsatz.dauer = dauer
	einsatz.stockwerk = roundi(_zahl(zeile, "stockwerk", ort))
	einsatz.abstiege = roundi(_zahl(zeile, "abstiege", ort))
	einsatz.geraeumt = geraeumt
	einsatz.abstand = _zahl(zeile, "augenhoehe", ort) - einsatz.stockwerk
	einsatz.energie = _zahl(zeile, "energie", ort)
	einsatz.erz = _zahl(zeile, "erz", ort)
	einsatz.befreite = _zahl(zeile, "befreite", ort)
	einsatz.verstaerkungen = roundi(_zahl(zeile, "verstaerkungen_raum", ort))
	einsatz.tod = ausgang == "tod"
	# Ohne Ritual bleibt das Feld leer, etwa nach einem Tod in einem Raum.
	if not zeile["ritual_s"].is_empty():
		einsatz.ritual = _zahl(zeile, "ritual_s", ort)
		if einsatz.ritual > dauer:
			_fehler.append("%s: Das Ritual dauert mit %.1f s länger als der Einsatz mit %.1f s." % [ort, einsatz.ritual, dauer])
			return
	if einsatz.stockwerk < 1 or einsatz.stockwerk > _werte.stockwerke:
		_fehler.append("%s: Stockwerk %d gibt es nicht." % [ort, einsatz.stockwerk])
		return
	_einsaetze.append(einsatz)


## Die Verteidigungen vor einer Höllenzeile fanden in deren Stockwerk statt, denn das
## Stockwerk wechselt nur in der Hölle. Die volle Energie wächst mit dem Stockwerk.
func _werte_verteidigungen_aus(stand: Datei, stockwerk: int) -> void:
	var voll: float = _werte.verteidigung_energie * _werte.massstab(stockwerk)
	if voll > 0.0:
		for energie in stand.offene_verteidigungen:
			_verteidigung_anteile.append(energie / voll)
	stand.offene_verteidigungen.clear()


func _zahl(zeile: Dictionary[String, String], spalte: String, ort: String) -> float:
	var text: String = zeile[spalte]
	if not text.is_valid_float() or not is_finite(text.to_float()) or text.to_float() < 0.0:
		_fehler.append("%s: Spalte %s braucht eine Zahl ab 0, nicht „%s“." % [ort, spalte, text])
		return 0.0
	return text.to_float()


func _werte_messung_aus() -> void:
	for datei in _dateien:
		if _gemessen == null or datei.tage > _gemessen.tage:
			_gemessen = datei
	var gruppen: Dictionary[int, Array] = {}
	var energie: float = 0.0
	var erwartet: float = 0.0
	var raeume: float = 0.0
	var dauer: float = 0.0
	var ritual: float = 0.0
	var rituale: int = 0
	for einsatz in _einsaetze:
		if einsatz.ritual >= 0.0:
			ritual += einsatz.ritual
			rituale += 1
		dauer += einsatz.dauer - maxf(einsatz.ritual, 0.0)
		raeume += einsatz.geraeumt
		# Mit einem Abstieg verteilen sich die Räume auf mehrere Stockwerke.
		if einsatz.abstiege > 0:
			continue
		energie += einsatz.energie
		erwartet += einsatz.geraeumt * _energie_je_raum * _werte.massstab(einsatz.stockwerk)
		_abstand_min = minf(_abstand_min, einsatz.abstand)
		_abstand_max = maxf(_abstand_max, einsatz.abstand)
		var gruppe: Array = gruppen.get_or_add(roundi(einsatz.abstand), [0.0, 0.0, 0, 0])
		gruppe[0] += einsatz.abstand
		gruppe[1] += einsatz.geraeumt
		gruppe[2] += 1
		gruppe[3] += int(einsatz.tod)
	var reihenfolge: Array[int] = gruppen.keys()
	reihenfolge.sort()
	for abstand in reihenfolge:
		var gruppe: Array = gruppen[abstand]
		var anzahl: int = gruppe[2]
		_stufen_raeume.append([gruppe[0] / anzahl, gruppe[1] / anzahl, anzahl, gruppe[3]])
	if erwartet <= 0.0 or energie <= 0.0:
		_fehler.append("Messwerte: Kein Einsatz ohne Abstieg hat Räume geräumt und Energie heimgebracht.")
	if rituale == 0:
		_fehler.append("Messwerte: Kein Einsatz mit Rückkehr-Ritual.")
	if _verteidigung_dauern.is_empty():
		_fehler.append("Messwerte: Keine Verteidigung, ihre Dauer und Erfolgsquote fehlen.")
	elif _verteidigung_anteile.is_empty() and _werte.verteidigung_energie > 0.0:
		_fehler.append("Messwerte: Keine Verteidigung in einer Datei mit Einsätzen in der Hölle, ihr Stockwerk und damit ihr Anteil an der vollen Energie fehlen.")
	if _tageszeiten.is_empty():
		_fehler.append("Messwerte: Kein Strategietag, seine Dauer fehlt.")
	if _gemessen == null or _gemessen.hoelle == 0 or _gemessen.verteidigungen == 0:
		_fehler.append("Messwerte: Die längste Welt braucht Einsätze in der Hölle und Verteidigungen.")
	elif _gemessen.hoelle_zaehlt + _gemessen.gehalten == 0:
		_fehler.append("Messwerte: Die längste Welt braucht einen Tag mit mindestens %.0f geräumten Räumen oder ganz gehaltenem Durchbruch." % _a("punkte_tag_raeume"))
	if not _fehler.is_empty():
		return
	_ankunft_gemessen = energie / erwartet
	_ankunft = minf(1.0, _ankunft_gemessen)
	_ritual = ritual / rituale
	_ritual_anteil = float(rituale) / _einsaetze.size()
	_sek_je_raum = dauer / raeume
	_verteidigung_dauer = _mittel(_verteidigung_dauern)
	_verteidigung_quote = float(_verteidigung_erfolge) / _verteidigung_dauern.size()
	if not _verteidigung_anteile.is_empty():
		_verteidigung_anteil = _mittel(_verteidigung_anteile)
	_strategie = _mittel(_tageszeiten)


static func _mittel(liste: Array[float]) -> float:
	var summe: float = 0.0
	for wert in liste:
		summe += wert
	return summe / liste.size()


## Räume je Einsatz bei diesem Abstand der Augenhöhe zum Stockwerk. Zwischen den
## Messwerten geradlinig, außerhalb gilt der äußerste Messwert.
func _raeume_bei(abstand: float) -> float:
	var vorige: Array = _stufen_raeume[0]
	if abstand <= vorige[0]:
		return vorige[1]
	for punkt: Array in _stufen_raeume:
		if abstand <= punkt[0]:
			return remap(abstand, vorige[0], punkt[0], vorige[1], punkt[1])
		vorige = punkt
	return vorige[1]


# --- Spielwerte ableiten --------------------------------------------------

func _leite_spielwerte_ab() -> void:
	_raeume_je_stockwerk = _werte.hoelle_spalten * _werte.hoelle_reihen - 1
	# Der Abstieg liegt in jeder Spalte gleich oft (Hoelle.abstieg()).
	var eingang: Vector2i = Hoelle.eingang(_werte)
	var summe: int = 0
	_wegspanne = Vector2i(1 << 30, 0)
	for spalte in _werte.hoelle_spalten:
		var laenge: int = absi(spalte - eingang.x) + _werte.hoelle_reihen - 1
		summe += laenge
		_wegspanne = Vector2i(mini(_wegspanne.x, laenge), maxi(_wegspanne.y, laenge))
	_weg = float(summe) / _werte.hoelle_spalten
	# Die Räume würfelt das Spiel selbst, hier zählt ihr Mittel in Stockwerk 1.
	var anzahl: int = 0
	var vorrat: int = roundi(_werte.gefangene_start)
	for i in KARTEN:
		var karte := Raumkarte.new(_kampf, _werte, 1, i + 1)
		for spalte in _werte.hoelle_spalten:
			for reihe in _werte.hoelle_reihen:
				var platz := Vector2i(spalte, reihe)
				if platz == karte.start or platz == karte.abstieg:
					continue
				var raum: Raumkarte.Raum = karte.raum(platz)
				anzahl += 1
				_energie_je_raum += raum.energie
				_erz_je_raum += raum.erz
				_gefangene_je_raum += float(karte.gruppengroesse(raum, vorrat, vorrat)) / vorrat
	_energie_je_raum /= anzahl
	_erz_je_raum /= anzahl
	_gefangene_je_raum /= anzahl
	_berechne_stufen(0)


## Ein Held mit gleichmäßig verteilten Punkten und gewöhnlichen Gegenständen dieser Güte.
func _held(stufe: int, guete: int) -> SimHeld:
	var held := SimHeld.new(_werte, _welt.profil)
	held.kraft = stufe
	var punkte: int = stufe * SimWerte.HELD_ATTRIBUTPUNKTE_JE_STUFE
	var anzahl: int = held.attribute.size()
	for art: String in held.attribute:
		held.attribute[art] = ceili(float(punkte) / anzahl)
		punkte -= held.attribute[art]
		anzahl -= 1
	for platz: String in held.plaetze:
		held.plaetze[platz] = Gegenstand.gewoehnlich(platz, guete)
	return held


## Wie viele Heldenstufen jedes Stockwerk verlangt, wenn die Gegenstände der
## Augenhöhe um so viele Stockwerke hinterherhinken.
func _berechne_stufen(rueckstand: int) -> void:
	_stufe_fuer = [0.0, 0.0]
	var stufe: int = 0
	for stockwerk in range(2, _werte.stockwerke + 1):
		var guete: int = maxi(1, stockwerk - rueckstand)
		var vorher: float = _held(stufe, guete).augenhoehe()
		while true:
			stufe += 1
			var jetzt: float = _held(stufe, guete).augenhoehe()
			if jetzt >= stockwerk:
				_stufe_fuer.append(stufe - (jetzt - stockwerk) / (jetzt - vorher))
				break
			vorher = jetzt
		stufe -= 1
	_augenhoehe.resize(STUFEN_MAX)
	_stufenkosten.resize(STUFEN_MAX)
	var held: SimHeld = _held(0, 1)
	var unten: int = 1
	for i in STUFEN_MAX:
		while unten < _werte.stockwerke - 1 and i > _stufe_fuer[unten + 1]:
			unten += 1
		_augenhoehe[i] = remap(i, _stufe_fuer[unten], _stufe_fuer[unten + 1], unten, unten + 1)
		held.kraft = i
		_stufenkosten[i] = held.aufstiegskosten()


## Energie für alle Heldenstufen bis zur Augenhöhe mit diesem Stockwerk.
func _energie_bis(stockwerk: int) -> float:
	var summe: float = 0.0
	var ziel: float = _stufe_fuer[stockwerk]
	for i in ceili(ziel):
		summe += _stufenkosten[i] * minf(1.0, ziel - i)
	return summe


## Preis eines Einsatzes in Thronkraft.
func _preis(stockwerk: int, thronstufen: int) -> float:
	return maxf(1.0, 1.0 + _a("kraft_je_stockwerk") * (maxf(0.0, stockwerk - _a("kraft_frei_bis")) - thronstufen))


## Das Stockwerk, das die nächste Thronstufe ausgleicht.
func _ausgeglichen(thronstufen: int) -> int:
	return roundi(_a("kraft_frei_bis")) + thronstufen + 1


func _thronkosten(thronstufen: int) -> float:
	return _a("thronstufe_vielfaches") * _stufenkosten[ceili(_stufe_fuer[_ausgeglichen(thronstufen)])]


## Anteil jedes Dämonenkerns in Prozent, den der Held auf dieser Account-Stufe behält.
static func _anteil(kurve: String, stufe: int) -> float:
	return minf(ANTEIL_START + KURVEN[kurve][0] * stufe, ANTEIL_MAX)


## Account-Stufe, für die so viele Punkte aus allen Welten zusammen reichen.
static func _account_stufe(kurve: String, punkte: float) -> int:
	var stufe: int = 0
	var preis: float = KURVEN[kurve][1]
	while punkte >= preis and _anteil(kurve, stufe) < ANTEIL_MAX:
		punkte -= preis
		preis *= 1.0 + KURVEN[kurve][2]
		stufe += 1
	return stufe


# --- Eine Welt ------------------------------------------------------------

## Kauft mit der Energie auf dem Konto zuerst die fällige Thronstufe, dann Heldenstufen.
func _kaufe(v: Verlauf, weise: Spielweise, mit_kraft: bool) -> void:
	while true:
		if mit_kraft and weise.thronkauf != "nie" and _ausgeglichen(v.thronstufen) <= _werte.stockwerke:
			var preis: float = _thronkosten(v.thronstufen)
			var faellig: bool = _ausgeglichen(v.thronstufen) <= v.stockwerk
			if weise.thronkauf == "spaet":
				faellig = faellig and preis <= _stufenkosten[v.heldenstufe]
			if faellig:
				if v.konto < preis:
					return
				v.konto -= preis
				v.thronstufen += 1
				continue
		if v.konto < _stufenkosten[v.heldenstufe]:
			return
		if v.heldenstufe == STUFEN_MAX - 1:
			if _fehler.is_empty():
				_fehler.append("Rechnung: Mehr als %d Heldenstufen." % v.heldenstufe)
			return
		v.konto -= _stufenkosten[v.heldenstufe]
		v.heldenstufe += 1


## Spielt eine Welt Tag für Tag mit Mittelwerten. `grenzen` nennt, was neben der
## Energie und den Tagen bremst (ALLE_GRENZEN).
func _spiele(weise: Spielweise, account: int, kurve: String, tage: int, grenzen: Array[String]) -> Verlauf:
	var v := Verlauf.new()
	v.tage = tage
	v.account = account
	var faktor: float = _anteil(kurve, account) / ANTEIL_START
	v.konto = minf(_a("start_energie") + account - 1, _a("start_energie_max")) if account > 0 else 0.0
	var thronkraft: float = 0.0
	var geplant: float = 0.0
	var budget: float = _werte.fuerst_budget_start
	var vorrat: float = _werte.gefangene_start
	var wartend: float = 0.0
	var offen: int = 0
	# Anker im Stockwerk des Helden. Die übrigen offenen Portale bleiben zurück.
	var anker: int = 0
	var frisch: float = _raeume_je_stockwerk
	# Geräumte Räume des Stockwerks als [Einsatz, Räume], für die neue Besetzung.
	var besetzt: Array[Array] = []
	var tagespunkte: float = 0.0
	var gerettete: float = 0.0
	var tiefenpunkte: float = 0.0
	var stunden: float = 0.0
	var sparen: float = _a("ansparen") * _gemessen.tage if weise.spart else 0.0
	# Eine Verteidigung verstärkt die Evakuierung in ihrem Abschnitt.
	var gerettete_verteidigung: float = (_werte.abschnitte - 1.0 + _werte.evakuierung_mit_held) / _werte.abschnitte
	var gerettete_je_tag: float = _a("punkte_gerettete") / (_gemessen.hoelle_zaehlt + gerettete_verteidigung * _gemessen.gehalten)
	var mit_weg: bool = "weg" in grenzen
	var mit_staerke: bool = "staerke" in grenzen
	var mit_kraft: bool = "kraft" in grenzen
	var abstieg_ab: float = _a("abstieg_ab")
	var anker_raeume: float = _a("anker_raeume")
	for tag in range(1, tage + 1):
		_kaufe(v, weise, mit_kraft)
		# Der Tag, an dem er den Fürsten erreicht, zählt noch ganz.
		var unterwegs: bool = v.fuerst_tag == 0
		thronkraft += _a("kraft_je_tag")
		if tag > sparen:
			geplant += 1.0 if weise.spart else weise.hoelle
		var kosten: float = _preis(v.stockwerk, v.thronstufen) if mit_kraft else 0.0
		var geht: bool = geplant >= 1.0 - EPS and thronkraft >= kosten - EPS
		var ertrag: float = 0.0
		# Anteil, zu dem der Tag für die Account-Erfahrung zählt.
		var zaehlt: float = 0.0
		if geht:
			geplant -= 1.0
			thronkraft -= kosten
			v.hoelle += 1
			var rest: float = 1.0
			var vorrat_heute: float = vorrat
			# Räume samt Ankern, davon geräumte und solche ohne Messwerte.
			var raeume_heute: float = 0.0
			var geraeumt_heute: float = 0.0
			var ungemessen_heute: float = 0.0
			while rest > EPS:
				var abstand: float = _augenhoehe[v.heldenstufe] - v.stockwerk
				var gemessen: bool = abstand >= _abstand_min and abstand <= _abstand_max
				var raeume: float = _raeume_bei(abstand)
				if raeume <= 0.0:
					break
				if weise.schliesst and anker > 0 and rest * raeume >= anker_raeume:
					rest -= anker_raeume / raeume
					raeume_heute += anker_raeume
					ungemessen_heute += 0.0 if gemessen else anker_raeume
					anker -= 1
					offen -= 1
					v.portale_zu += 1
					continue
				var bereit: bool = weise.steigt_ab and v.stockwerk < _werte.stockwerke and abstand >= abstieg_ab
				# Geräumte Räume zählen zuerst zum direkten Weg, der Wächter bleibt bis zuletzt.
				var bis_abstieg: float = maxf(_weg - v.geraeumt, 1.0) if mit_weg else 0.0
				var menge: float = minf(1.0, rest * raeume)
				if bereit:
					menge = minf(menge, bis_abstieg)
				elif frisch > EPS:
					menge = minf(menge, frisch)
				else:
					# Ohne frische Räume bleiben die neu besetzten, die ältesten zuerst.
					if besetzt.is_empty() or besetzt[0][0] + _a("neu_besetzt_nach") > v.hoelle:
						break
					menge = minf(menge, besetzt[0][1])
					besetzt[0][1] -= menge
					if besetzt[0][1] <= EPS:
						besetzt.pop_front()
				var neu: float = minf(menge, frisch)
				var massstab: float = _werte.massstab(v.stockwerk)
				var front: float = _werte.front_massstab(v.stockwerk)
				var befreit: float = minf(vorrat, neu * _gefangene_je_raum * front * vorrat_heute) * _ankunft
				vorrat -= befreit
				v.befreite += befreit
				v.erz += neu * _erz_je_raum * front * _ankunft
				var energie: float = menge * _energie_je_raum * massstab
				if menge > 0.0:
					besetzt.append([v.hoelle, menge])
				frisch -= neu
				rest -= menge / raeume
				raeume_heute += menge
				geraeumt_heute += menge
				ungemessen_heute += 0.0 if gemessen else menge
				v.geraeumt += menge
				v.kameraden += neu / _raeume_je_stockwerk * _kamerad_je_stockwerk(v.stockwerk)
				v.weganteil = minf(1.0, v.geraeumt / _weg)
				if bereit and bis_abstieg - menge <= EPS:
					if menge > 0.0:
						energie += _energie_je_raum * (_werte.massstab(v.stockwerk + 1) - massstab)
					tiefenpunkte += _punkte_stockwerk(v.stockwerk)
					v.stockwerk += 1
					v.geraeumt = 0.0
					v.weganteil = 0.0
					frisch = _raeume_je_stockwerk
					besetzt.clear()
					# Die Gruppen rechnen je Stockwerk neu mit dem Vorrat samt den Wartenden. Die in
					# diesem Einsatz schon Befreiten zählen darin noch mit (HoellenEinsatz._betrete_stockwerk()).
					vorrat += wartend
					vorrat_heute += wartend
					wartend = 0.0
					anker = 0
				if v.stockwerk == _werte.stockwerke and v.fuerst_tag == 0 and (not mit_weg or v.weganteil >= 1.0):
					v.fuerst_tag = tag
				energie *= _ankunft * faktor
				ertrag += energie
				# Ohne diese Grenze wird der Held schon im Einsatz stärker.
				if not mit_staerke:
					v.konto += energie
					_kaufe(v, weise, mit_kraft)
			if unterwegs:
				v.einsaetze += 1
				v.raeume += raeume_heute
				v.ungemessen += ungemessen_heute
			zaehlt = 1.0 if geraeumt_heute >= _a("punkte_tag_raeume") - EPS else 0.0
			gerettete += gerettete_je_tag * zaehlt
			stunden += (raeume_heute * _sek_je_raum + _ritual * _ritual_anteil) / 3600.0
			if mit_staerke:
				v.konto += ertrag
		else:
			v.verteidigt += 1
			zaehlt = _verteidigung_quote
			gerettete += gerettete_je_tag * gerettete_verteidigung * zaehlt
			# Energie bringt auch eine nicht gehaltene Verteidigung, anteilig nach der gehaltenen Zeit.
			ertrag = _werte.verteidigung_energie * _werte.massstab(v.stockwerk) * _verteidigung_anteil * faktor
			v.konto += ertrag
			stunden += _verteidigung_dauer / 3600.0
		v.energie += ertrag
		stunden += _strategie / 3600.0
		tagespunkte = minf(tagespunkte + _a("punkte_tag") * zaehlt, _a("punkte_tag_max"))
		v.punkte.append(tiefenpunkte + v.weganteil * _punkte_stockwerk(v.stockwerk) + v.portale_zu * _a("punkte_portal")
				+ v.kameraden * _a("punkte_kamerad") + tagespunkte + gerettete)
		v.stunden.append(stunden)
		v.stockwerke.append(v.stockwerk)
		# Tageswechsel wie in Welt.tag_vergeht(): Erst wächst das Budget, dann öffnet der Fürst
		# ein Portal, sobald Budget und Plätze reichen, zuletzt kommen die Verschleppten.
		_welt.gefangene = vorrat + wartend
		budget += _welt.budgetzuwachs()
		if budget >= _werte.portal_kosten and offen < _werte.max_portale:
			budget -= _werte.portal_kosten
			offen += 1
			anker += 1
			v.portale_auf += 1
		wartend += _a("verschleppte_je_tag")
	return v


func _punkte_stockwerk(stockwerk: int) -> float:
	return _a("punkte_stockwerk_1") if stockwerk == 1 else _a("punkte_stockwerk") + stockwerk


## Mittlere Zahl der Kameraden in einem Stockwerk: einer je Tiefe.
func _kamerad_je_stockwerk(stockwerk: int) -> float:
	if _werte.bildtiefe(stockwerk) > 1:
		return 1.0 / _werte.stockwerke_je_tiefe
	return 1.0 / _a("kamerad_1_bis") if stockwerk <= _a("kamerad_1_bis") else 0.0


## Welten nacheinander, bis der Held den Fürsten erreicht. Jede zahlt ihre Punkte ein.
func _spiele_folge(weise: Spielweise, kurve: String, laenge: float, grenzen: Array[String]) -> Array[Verlauf]:
	var folge: Array[Verlauf] = []
	var punkte: float = 0.0
	while folge.size() < WELTEN_MAX and _fehler.is_empty():
		var account: int = _account_stufe(kurve, punkte)
		var tage: int = roundi(_gemessen.tage * (laenge if account > 0 else 1.0))
		var v: Verlauf = _spiele(weise, account, kurve, tage, grenzen)
		folge.append(v)
		if v.fuerst_tag > 0:
			break
		punkte += v.punkte[-1]
	return folge


## Welt, in der die Folge den Fürsten erreicht, sonst 0.
static func _fuerst_welt(folge: Array[Verlauf]) -> int:
	return folge.size() if folge[-1].fuerst_tag > 0 else 0


func _fuerst_text(folge: Array[Verlauf]) -> String:
	var welt: int = _fuerst_welt(folge)
	return "Welt %d" % welt if welt > 0 else "nicht in %d Welten (bis %s)" % [folge.size(), folge[-1].tiefe(_werte.hoelle_reihen)]


## Dazu die Spielzeit der Welt, in der er den Fürsten erreicht, sonst der letzten gerechneten.
func _fuerst_zelle(folge: Array[Verlauf]) -> String:
	var stunden: float = folge[-1].stunden[-1]
	return "%s, %.1f h%s" % [_fuerst_text(folge), stunden, " !" if stunden > ZIEL_STUNDEN_SPAET else ""]


func _drucke_zellenlegende() -> void:
	print("h: Spielzeit der Welt, in der er den Fürsten erreicht, sonst der letzten gerechneten. !: über dem Ziel von höchstens %.0f Stunden." % ZIEL_STUNDEN_SPAET)


func _gemischt() -> Spielweise:
	return Spielweise.new("gemischt", float(_gemessen.hoelle) / (_gemessen.hoelle + _gemessen.verteidigungen))


# --- Ausgabe --------------------------------------------------------------

func _titel(text: String) -> void:
	print("\n== %s ==" % text)


func _drucke_grundlagen() -> void:
	print("Überschlagsrechnung für Teil 4c, gerechnet mit Mittelwerten und ohne Zufall")
	_titel("Messwerte aus den Spielzeiten")
	print("Datei                             Tage  Hölle  Verteidigung  Tode  tiefstes Stockwerk  Stunden")
	for datei in _dateien:
		print("%-32s  %4d  %5d  %12d  %4d  %18d  %7.2f" % [datei.name, datei.tage, datei.hoelle, datei.verteidigungen,
				datei.tode, datei.tiefstes, datei.stunden])
	print("Als erste Welt zählt die längste Datei: %s mit %d Tagen. Das gilt nur, wenn diese Welt zu Ende gespielt ist." % [
			_gemessen.name, _gemessen.tage])
	var einsaetze_ohne_tag: int = _gemessen.tage - _gemessen.hoelle - _gemessen.verteidigungen
	print("Tage ohne Einsatz darin: %d. Ausgewertete Einsätze: %d in der Hölle, %d Verteidigungen. In mehreren Dateien gleich und einmal gezählt: %d. Ohne Raumwerte, weil abgebrochen: %d." % [
			einsaetze_ohne_tag, _einsaetze.size(), _verteidigung_dauern.size(), _doppelte, _abbrueche])
	print("Zeit: %.0f s je Raum mit Weg, %.0f s je Ritual in %.0f %% der Einsätze in der Hölle, %.0f s je Verteidigung, %.0f s Strategie-Teil je Tag" % [
			_sek_je_raum, _ritual, _ritual_anteil * 100.0, _verteidigung_dauer, _strategie])
	print("Von der Energie geräumter Räume kommen %.0f %% an%s. Gehaltene Verteidigungen: %.0f %%. Eine Verteidigung bringt im Mittel %.0f %% der vollen Energie (%d mit bekanntem Stockwerk)." % [
			_ankunft_gemessen * 100.0, ", gerechnet wird mit höchstens 100 %" if _ankunft_gemessen > 1.0 else "",
			_verteidigung_quote * 100.0, _verteidigung_anteil * 100.0, _verteidigung_anteile.size()])
	print("Aus T110, ohne Helden: %.1f Tage und %.2f geöffnete Portale je Welt" % [TAGE_OHNE_HELD, PORTALE_OHNE_HELD])
	for name_wert: String in T110_WERTE:
		if not is_equal_approx(_werte.get(name_wert), T110_WERTE[name_wert]):
			print("ACHTUNG: %s ist jetzt %s, T110 hat mit %s gemessen. Die Tage ohne Helden sind veraltet." % [
					name_wert, _werte.get(name_wert), T110_WERTE[name_wert]])

	_titel("Gelesene Spielwerte")
	print("Stockwerke: %d zu %d × %d Räumen, Faktor %.2f je Stockwerk, für Erz und Gefangene +%.0f %%" % [
			_werte.stockwerke, _werte.hoelle_spalten, _werte.hoelle_reihen, _werte.stockwerk_faktor, _werte.stockwerk_front_zuwachs * 100.0])
	print("Direkter Weg: %d bis %d Räume, im Mittel %.1f, bis zum Raum des Fürsten zusammen %.0f" % [
			_wegspanne.x, _wegspanne.y, _weg, _weg * _werte.stockwerke])
	print("Mittlerer Raum in Stockwerk 1: %.2f Energie, %.2f Erz, %.1f %% der freien Gefangenen (%d Karten)" % [
			_energie_je_raum, _erz_je_raum, _gefangene_je_raum * 100.0, KARTEN])
	print("Heldenstufe: +%.1f %% Werte, erste Stufe %.1f Energie, jede weitere %.0f %% teurer" % [
			_werte.held_stufenzuwachs * 100.0, _werte.held_erste_kosten, _werte.held_kostenzuwachs * 100.0])
	print("Verteidigung: %.1f Energie in Stockwerk 1. Fürst: Budget %.0f, %.2f je Tag zu Beginn, Portal %.0f, höchstens %d offen" % [
			_werte.verteidigung_energie, _werte.fuerst_budget_start,
			_werte.fuerst_budgettakt() * (_werte.fuerst_budget_fest + _werte.fuerst_budget_variabel), _werte.portal_kosten, _werte.max_portale])

	_titel("Annahmen, vorläufig")
	for name_wert: String in ANNAHMEN:
		print("%-22s %7s  %s" % [name_wert, String.num(_a(name_wert)), ANNAHMEN[name_wert][1]])
	for kurve: String in KURVEN:
		print("Account-Stufe, %s: +%.2f Prozentpunkte je Stufe ab %.0f %%, höchstens %.0f %%, erste Stufe %.0f Punkte, jede weitere %.0f %% teurer" % [
				kurve, KURVEN[kurve][0], ANTEIL_START, ANTEIL_MAX, KURVEN[kurve][1], KURVEN[kurve][2] * 100.0])
	print("Chance auf den Sieg je Welt am Fürsten: %s. Länge späterer Welten: %s-mal die gemessene." % [
			" oder ".join(SIEGCHANCEN.map(func(p: float) -> String: return "%.0f %%" % (p * 100.0))),
			", ".join(LAENGEN.map(func(l: float) -> String: return "%.1f" % l))])
	print("Dazu: Punkte gleichmäßig verteilt, Gegenstände auf Augenhöhe, keine Talente. An jedem Tag ohne Hölle steht ein Durchbruch offen.")
	print("Der Fürst öffnet ein Portal, sobald er kann. Geräumte Räume liegen zuerst auf dem direkten Weg.")


func _drucke_raeume() -> void:
	_titel("Räume je Einsatz nach Abstand der Augenhöhe zum Stockwerk")
	print("Abstand  Einsätze  Räume je Einsatz  Tode")
	for punkt: Array in _stufen_raeume:
		print("%+7.2f  %8d  %16.1f  %4d" % [punkt[0], punkt[2], punkt[1], punkt[3]])
	var auf: Array = _gruppe(0)
	var stark: Array = _gruppe(1)
	if auf.is_empty() or stark.is_empty() or auf[1] <= 0.0:
		print("Ein Stockwerk stärker gegen Augenhöhe: unklar, Messwerte für einen der beiden Abstände fehlen.")
	else:
		var verhaeltnis: float = stark[1] / auf[1]
		# Unten bringt ein Raum so viel mehr Erz und Gefangene und so viel mehr Energie (Plan 4c, Risiken).
		var absteigen: float = 1.0 + _werte.stockwerk_front_zuwachs
		var bleiben: float = _werte.stockwerk_faktor
		var urteil: String = "Bleiben stärkt die Front, Absteigen den Helden"
		if minf(absf(verhaeltnis - absteigen), absf(verhaeltnis - bleiben)) <= UNKLAR:
			urteil = "unklar, nahe an einer Grenze"
		elif verhaeltnis < absteigen:
			urteil = "Absteigen lohnt für Held und Front"
		elif verhaeltnis > bleiben:
			urteil = "Bleiben lohnt für beide"
		print("Bei Abstand %+.2f schafft der Held %.2f-mal so viele Räume wie bei %+.2f: %s (Grenzen %.2f und %.2f)." % [
				stark[0], verhaeltnis, auf[0], urteil, absteigen, bleiben])
	print("Über einem Abstand von %+.2f und unter %+.2f gibt es keine Messwerte, dort gilt der äußerste." % [
			_abstand_max, _abstand_min])
	var verstaerkungen: int = 0
	var raeume: int = 0
	for einsatz in _einsaetze:
		verstaerkungen += einsatz.verstaerkungen
		raeume += einsatz.geraeumt
	print("Verstärkungen je geräumtem Raum: %.2f" % (float(verstaerkungen) / raeume))
	var zeile: PackedStringArray = []
	for stockwerk: int in [1, 2, 5, 10, 20]:
		if stockwerk < _werte.stockwerke:
			var energie: float = _energie_bis(stockwerk + 1) - _energie_bis(stockwerk)
			var je_einsatz: float = _raeume_bei(0.5) * _energie_je_raum * _werte.massstab(stockwerk) * _ankunft
			zeile.append("%d: %.1f" % [stockwerk, energie / je_einsatz])
	print("Einsätze bis zur Augenhöhe mit dem nächsten Stockwerk, ohne Account-Stufe (Richtwert 7 bis 8), je Stockwerk: %s" % ", ".join(zeile))


func _gruppe(abstand: int) -> Array:
	for punkt: Array in _stufen_raeume:
		if roundi(punkt[0]) == abstand:
			return punkt
	return []


## Liefert die gerechneten Folgen von Welten je Zeile der Tabelle.
func _drucke_grenzen() -> Dictionary[String, Array]:
	var folgen: Dictionary[String, Array] = {}
	var weise: Spielweise = _gemischt()
	var keine: Array[String] = []
	var weg: Array[String] = ["weg"]
	var staerke: Array[String] = ["weg", "staerke"]
	var nur_staerke: Array[String] = ["staerke"]
	var kraft: Array[String] = ["kraft"]
	var ohne_portale: Spielweise = _gemischt()
	ohne_portale.schliesst = false
	for kurve: String in KURVEN:
		folgen[kurve + "/energie"] = _spiele_folge(weise, kurve, 1.0, keine)
		folgen[kurve + "/weg"] = _spiele_folge(weise, kurve, 1.0, weg)
		folgen[kurve + "/staerke"] = _spiele_folge(weise, kurve, 1.0, nur_staerke)
		folgen[kurve + "/kraft"] = _spiele_folge(weise, kurve, 1.0, kraft)
		folgen[kurve + "/ohne_portale"] = _spiele_folge(ohne_portale, kurve, 1.0, keine)
		for laenge in LAENGEN:
			folgen["%s/ohne/%.1f" % [kurve, laenge]] = _spiele_folge(weise, kurve, laenge, staerke)
			folgen["%s/alle/%.1f" % [kurve, laenge]] = _spiele_folge(weise, kurve, laenge, ALLE_GRENZEN)

	_titel("Die sechs Grenzen einzeln, für eine späte Welt")
	var account: int = _spaete_stufe(folgen)
	var energie_folge: Array[Verlauf] = folgen["entschieden/energie"]
	var tage: int = _gemessen.tage
	var voll := Spielweise.new("jeden Tag Hölle", 1.0)
	var ohne_kraft: Verlauf = _spiele(voll, account, "entschieden", _werte.max_tage, staerke)
	var mit_kraft: Verlauf = _spiele(voll, account, "entschieden", _werte.max_tage, ALLE_GRENZEN)
	var ohne_stufen := Spielweise.new("jeden Tag Hölle", 1.0)
	ohne_stufen.thronkauf = "nie"
	var ohne_thronstufen: Verlauf = _spiele(ohne_stufen, account, "entschieden", _werte.max_tage, ALLE_GRENZEN)
	var einsaetze: float = tage * weise.hoelle
	var meiste: float = 0.0
	for punkt: Array in _stufen_raeume:
		meiste = maxf(meiste, punkt[1])
	print("Gerechnet mit Account-Stufe %d (Welt %d der Folge mit allen Grenzen, Anteil %.2f %%), %d Tagen und %.0f Einsätzen in der Hölle je Welt." % [
			account, mini(ZIEL_WELTEN, folgen["entschieden/alle/1.0"].size()), _anteil("entschieden", account), tage, einsaetze])
	print("Energie: Augenhöhe mit Stockwerk %d kostet %.0f Energie. Bremst nur sie, erreicht der Held den Fürsten: %s, Anteil dort %.2f %%." % [
			_werte.stockwerke, _energie_bis(_werte.stockwerke), _fuerst_text(energie_folge), _anteil("entschieden", energie_folge[-1].account)])
	var geschafft: int = floori(einsaetze * meiste / _weg)
	print("Räume je Einsatz: Der direkte Weg verlangt %.1f, gemessen sind höchstens %.1f. Sie reichen für den Weg durch %d Stockwerke%s." % [
			_weg * _werte.stockwerke / einsaetze, meiste, mini(geschafft, _werte.stockwerke),
			", ein tieferer Einstieg müsste bei Stockwerk %d liegen" % (_werte.stockwerke - geschafft + 1) if geschafft < _werte.stockwerke else ""])
	var staerke_folge: Array[Verlauf] = folgen["entschieden/staerke"]
	var letzte: Verlauf = staerke_folge[-1]
	var groesster: int = letzte.stockwerke[0] - 1
	for i in range(1, letzte.stockwerke.size()):
		groesster = maxi(groesster, letzte.stockwerke[i] - letzte.stockwerke[i - 1])
	print("Stockwerke je Einsatz: Stärker wird der Held nur am Thron. Bremst neben Energie und Tagen nur das, erreicht er den Fürsten: %s. In der letzten gerechneten Welt steigt er je Einsatz im Mittel %.2f und höchstens %d Stockwerke ab, der Weg zum Fürsten verlangt %.2f." % [
			_fuerst_text(staerke_folge), float(letzte.stockwerk - 1) / letzte.einsaetze, groesster, (_werte.stockwerke - 1) / einsaetze])
	print("Thronkraft: Bis zum Fürsten braucht ein Held, der an jedem möglichen Tag hinuntergeht, %s ohne diese Regel, %s mit ihr und %s ohne gekaufte Thronstufen." % [
			_tage_text(ohne_kraft), _tage_text(mit_kraft), _tage_text(ohne_thronstufen)])
	print("Tage: Nötig sind %s, gemessen sind %d." % [_tage_text(mit_kraft), tage])
	var bis: int = mit_kraft.fuerst_tag if mit_kraft.fuerst_tag > 0 else mit_kraft.tage
	print("Spielzeit: Bis dahin %s%.1f Stunden, Ziel höchstens %.0f. Die gerechnete erste Welt dauert %.1f, gemessen sind %.1f." % [
			"" if mit_kraft.fuerst_tag > 0 else "über ", mit_kraft.stunden[bis - 1], ZIEL_STUNDEN_SPAET,
			folgen["entschieden/alle/1.0"][0].stunden[-1], _gemessen.stunden])
	print("Bis dahin liegen %.0f %% der Räume bei einem Abstand zur Augenhöhe ohne Messwerte." % (mit_kraft.ungemessen / mit_kraft.raeume * 100.0))

	_titel("Die Grenzen zusammen: Wann erreicht der Held den Fürsten?")
	print("Spielweise gemischt mit %.0f %% der Einsätze in der Hölle, wie gemessen. Höchstens %d Welten." % [weise.hoelle * 100.0, WELTEN_MAX])
	_drucke_zellenlegende()
	print("%-46s  %-42s  %s" % ["Es bremsen Energie und Tage, dazu", "Kurve entschieden", "Vergleich"])
	var namen: Dictionary[String, String] = {"energie": "nichts", "staerke": "Stärke nur vom Thron", "kraft": "Thronkraft", "weg": "der Weg", "ohne/1.0": "Weg und Stärke nur vom Thron"}
	for laenge in LAENGEN:
		if laenge != 1.0:
			namen["ohne/%.1f" % laenge] = "Weg und Stärke, Welten %.1f-mal so lang" % laenge
	for laenge in LAENGEN:
		namen["alle/%.1f" % laenge] = "alles mit Thronkraft" + ("" if laenge == 1.0 else ", Welten %.1f-mal so lang" % laenge)
	for schluessel: String in namen:
		print("%-46s  %-42s  %s" % [namen[schluessel], _fuerst_zelle(folgen["entschieden/" + schluessel]),
				_fuerst_zelle(folgen["Vergleich/" + schluessel])])
	return folgen


## Account-Stufe in der Zielwelt, sonst in der letzten gerechneten Welt.
func _spaete_stufe(folgen: Dictionary[String, Array]) -> int:
	var folge: Array[Verlauf] = folgen["entschieden/alle/1.0"]
	return folge[mini(ZIEL_WELTEN, folge.size()) - 1].account


static func _tage_text(v: Verlauf) -> String:
	return "%d Tage" % v.fuerst_tag if v.fuerst_tag > 0 else "über %d Tage" % v.tage


func _drucke_spielweisen(folgen: Dictionary[String, Array]) -> void:
	var weisen: Array[Spielweise] = [
		Spielweise.new("vor allem Hölle", _a("anteil_hoelle")),
		Spielweise.new("vor allem Verteidigung", _a("anteil_verteidigung")),
		_gemischt(),
		Spielweise.new("nie absteigen", _gemischt().hoelle),
		Spielweise.new("Ansparen", 1.0),
		Spielweise.new("später Nachkauf", _gemischt().hoelle),
		Spielweise.new("Ansparen und Nachkauf", 1.0),
	]
	weisen[3].steigt_ab = false
	weisen[4].spart = true
	weisen[4].thronkauf = "nie"
	weisen[5].thronkauf = "spaet"
	weisen[6].spart = true
	weisen[6].thronkauf = "spaet"
	for account: int in [0, _spaete_stufe(folgen)]:
		_titel("Spielweisen in der %s (Account-Stufe %d), %d Tage" % ["ersten Welt" if account == 0 else "späten Welt", account, _gemessen.tage])
		print("Spielweise              Hölle  Vert.  tiefster Punkt  Punkte  davon Portale  Energie/Tag  Erz/Tag  Befreite/Tag  Portale zu  Thronstufen  Stunden  gleichauf ab")
		var beste: float = 0.0
		var verlaeufe: Array[Verlauf] = []
		for weise in weisen:
			var v: Verlauf = _spiele(weise, account, "entschieden", _gemessen.tage, ALLE_GRENZEN)
			verlaeufe.append(v)
			beste = maxf(beste, v.punkte[-1])
		for i in weisen.size():
			var v: Verlauf = verlaeufe[i]
			# So viele Tage müsste die Welt mit dieser Spielweise halten, um die beste einzuholen.
			var gleichauf: String = "beste"
			if v.punkte[-1] < beste - EPS:
				var lang: Verlauf = _spiele(weisen[i], account, "entschieden", _werte.max_tage, ALLE_GRENZEN)
				gleichauf = "über %d Tagen" % _werte.max_tage
				for tag in lang.punkte.size():
					if lang.punkte[tag] >= beste:
						gleichauf = "%d Tagen" % (tag + 1)
						break
			print("%-22s  %5d  %5d  %14s  %6.0f  %13.0f  %11.1f  %7.1f  %12.0f  %5d von %d  %11d  %7.1f  %s" % [
					weisen[i].name, v.hoelle, v.verteidigt, v.tiefe(_werte.hoelle_reihen), v.punkte[-1],
					v.portale_zu * _a("punkte_portal"), v.energie / v.tage, v.erz / v.tage,
					v.befreite / v.tage, v.portale_zu, v.portale_auf, v.thronstufen, v.stunden[-1], gleichauf])
	print("Alle Spielweisen rechnen mit der gemessenen Länge. „gleichauf ab“ nennt die Länge, ab der eine Spielweise die beste einholt. Der tiefste Punkt steht als Stockwerk/Reihe.")


func _drucke_thronkraft() -> void:
	_titel("Preis der Tiefe gegen Ertrag")
	print("Stockwerk  Kraft  Einsatz alle … Tage  Energie/Tag gegen das Stockwerk darüber  Thronstufe in Einsätzen dort")
	var voriger: float = 0.0
	for stockwerk in range(1, _werte.stockwerke + 1):
		var preis: float = _preis(stockwerk, 0)
		var je_tag: float = _werte.massstab(stockwerk) * _a("kraft_je_tag") / preis
		if stockwerk in [3, 6, 8, 15, _werte.stockwerke]:
			var ertrag: float = _raeume_bei(0.5) * _energie_je_raum * _werte.massstab(stockwerk) * _ankunft
			var stufe: int = stockwerk - _ausgeglichen(0)
			print("%9d  %5.2f  %19.2f  %38.2f  %28.1f" % [stockwerk, preis, preis / _a("kraft_je_tag"), je_tag / voriger,
					_thronkosten(stufe) / ertrag])
		voriger = je_tag
	print("Gerechnet ohne Thronstufen und bei gleich vielen Räumen je Einsatz. Unter 1.00 lohnte die Tiefe nicht mehr.")


## Zuwachs des Budgets am Ende dieses Tages, ohne Befreite. Die Verschleppten des Tages
## kommen erst danach dazu (Welt.tag_vergeht()).
func _zuwachs(tag: int) -> float:
	_welt.gefangene = _werte.gefangene_start + _a("verschleppte_je_tag") * (tag - 1)
	return _welt.budgetzuwachs()


## Offene Portale in der Schlacht jedes Tages, nur aus dem Budget des Fürsten. Der Held
## schließt an Tag `schliesst` so viele, danach handelt der Fürst, zuletzt kommt die
## Schlacht. Varianten des Budgets: "", "deckel", "pause".
func _portaltage(tage: int, schliesst: int, anzahl: int, siegel: Array[float] = [], variante: String = "") -> Array[int]:
	var budget: float = _werte.fuerst_budget_start
	var offen: int = 0
	var verlauf: Array[int] = []
	for tag in range(1, tage + 1):
		if tag == schliesst:
			offen = maxi(0, offen - anzahl)
		var zuwachs: float = _zuwachs(tag)
		if not siegel.is_empty():
			zuwachs *= pow(1.0 - _a("siegel_wirkung"), siegel[tag - 1])
		if variante != "pause" or offen < _werte.max_portale:
			budget += zuwachs
		if variante == "deckel":
			budget = minf(budget, _werte.portal_kosten)
		if budget >= _werte.portal_kosten and offen < _werte.max_portale:
			budget -= _werte.portal_kosten
			offen += 1
		verlauf.append(offen)
	return verlauf


static func _summe(verlauf: Array[int]) -> int:
	var summe: int = 0
	for wert in verlauf:
		summe += wert
	return summe


func _drucke_portale() -> void:
	_titel("Portale, Anker und Siegel")
	var tage: int = _gemessen.tage
	var ohne: Array[int] = _portaltage(tage, 0, 0)
	var voll: int = ohne.find(_werte.max_portale) + 1
	var geoeffnet: int = _portaltage(roundi(TAGE_OHNE_HELD), 0, 0)[-1]
	print("Bis Tag %.0f öffnet der Fürst gerechnet %d Portale, T110 hat %.2f gemessen. %s" % [TAGE_OHNE_HELD, geoeffnet, PORTALE_OHNE_HELD,
			"Alle %d Plätze sind ab Tag %d belegt." % [_werte.max_portale, voll] if voll > 0 else "Die Plätze werden in der Welt nie voll."])
	# Ein Portal kostet seine Linie täglich so viel mehr Zustand, gemessen an einer Linie im Gleichstand.
	var grund: float = _werte.grunddruck
	var ein_portal: float = _welt.front.verlust(grund + _werte.portal_druck, grund) / _welt.front.verlust(grund, grund) - 1.0
	print("Ein Portaltag kostet den Abschnitt %.2f Tage einer Linie im Gleichstand der Kräfte (%.1f Haltetage)." % [ein_portal, _werte.haltetage()])
	print("Zerstörter Anker an Tag  offen davor  Ersatz nach Tagen  gesparte Portaltage  gesparte Tage im Abschnitt")
	for tag in range(5, tage + 1, 5):
		var mit: Array[int] = _portaltage(tage, tag, 1)
		var davor: int = ohne[tag - 2]
		if davor == 0:
			print("%23d  %11d  kein Portal offen" % [tag, 0])
			continue
		var gespart: int = _summe(ohne) - _summe(mit)
		var ersatz: String = "keiner"
		for spaeter in range(tag, tage + 1):
			if mit[spaeter - 1] >= ohne[spaeter - 1]:
				ersatz = str(spaeter - tag)
				break
		print("%23d  %11d  %17s  %19d  %26.1f" % [tag, davor, ersatz, gespart, gespart * ein_portal])
	print("Ersetzt ist ein Portal, sobald wieder so viele offen sind wie ohne die Zerstörung. 0 heißt: noch am selben Tageswechsel, vor der Schlacht.")
	print("Sind alle Plätze belegt, hält ein zurückgelassenes Portal das nächste nur so lange auf, wie der Ersatz bräuchte.")

	var schluss: int = maxi(1, roundi(tage * 2.0 / 3.0))
	print("Schließt der Held an Tag %d alle Portale, spart das bis Tag %d:" % [schluss, tage])
	for variante: String in ["", "deckel", "pause"]:
		var gespart: int = _summe(_portaltage(tage, 0, 0, [], variante)) - _summe(_portaltage(tage, schluss, _werte.max_portale, [], variante))
		var text: String = {"": "Budget ohne Grenze", "deckel": "Budget höchstens ein Portal", "pause": "kein Zuwachs bei vollen Plätzen"}[variante]
		print("  %-33s %3d Portaltage" % [text, gespart])

	# Obergrenze der Wirkung: Alle Siegel eines Stockwerks gelten, sobald der Held es erreicht.
	var siegel: Array[float] = []
	for stockwerk in _spiele(_gemischt(), 0, "entschieden", tage, ALLE_GRENZEN).stockwerke:
		siegel.append(_a("siegel_je_stockwerk") * stockwerk)
	var ohne_budget: float = 0.0
	var mit_budget: float = 0.0
	for tag in range(1, tage + 1):
		ohne_budget += _zuwachs(tag)
		mit_budget += _zuwachs(tag) * pow(1.0 - _a("siegel_wirkung"), siegel[tag - 1])
	print("Siegel in der ersten Welt, höchstens %.0f Stück: Sie sparen %.1f von %.1f Budget, also %.1f Portale, und %d von %d Portaltagen." % [
			siegel[-1], ohne_budget - mit_budget, ohne_budget, (ohne_budget - mit_budget) / _werte.portal_kosten,
			_summe(ohne) - _summe(_portaltage(tage, 0, 0, siegel)), _summe(ohne)])


func _drucke_fuerst(folgen: Dictionary[String, Array]) -> void:
	_titel("Fürst: erstes Erreichen und erster Sieg")
	_drucke_zellenlegende()
	print("%-50s  %-42s  %s" % ["Kurve, was bremst und Länge späterer Welten", "ohne Thronkraft", "mit Thronkraft"])
	for kurve: String in KURVEN:
		print("%-50s  %-42s  %s" % [kurve + ", nur Energie, 1.0-mal so lang", _fuerst_zelle(folgen[kurve + "/energie"]), _fuerst_zelle(folgen[kurve + "/kraft"])])
		for laenge in LAENGEN:
			print("%-50s  %-42s  %s" % ["%s, alle Grenzen, %.1f-mal so lang" % [kurve, laenge], _fuerst_zelle(folgen["%s/ohne/%.1f" % [kurve, laenge]]),
					_fuerst_zelle(folgen["%s/alle/%.1f" % [kurve, laenge]])])
	print("Erster Sieg mit einer Chance von 50 %, entschiedene Kurve, gemessene Länge:")
	for chance in SIEGCHANCEN:
		var dazu: int = ceili(log(0.5) / log(1.0 - chance))
		var texte: PackedStringArray = []
		var faelle: Dictionary[String, String] = {"energie": "nur Energie", "kraft": "Energie und Thronkraft", "ohne/1.0": "alle Grenzen ohne Thronkraft", "alle/1.0": "alle Grenzen"}
		for fall: String in faelle:
			var welt: int = _fuerst_welt(folgen["entschieden/" + fall])
			texte.append("%s %s" % [faelle[fall], "bis Welt %d" % (welt + dazu - 1) if welt > 0 else "offen, Fürst nicht erreicht"])
		print("  %.0f %% je Welt am Fürsten, also %d Welten dort: %s" % [chance * 100.0, dazu, ", ".join(texte)])


func _drucke_account(folgen: Dictionary[String, Array]) -> void:
	_titel("Account-Stufe und Account-Erfahrung zusammen")
	for kurve: String in KURVEN:
		var energie: Array[Verlauf] = folgen[kurve + "/energie"]
		var alle: Array[Verlauf] = folgen[kurve + "/alle/1.0"]
		print("Kurve %s:" % kurve)
		print("Bremst nur Energie, erreicht der Held den Fürsten: %s. Schließt er keine Portale: %s, seine erste Welt bringt dann %.0f Punkte (Plan 4e: etwa 60)." % [
				_fuerst_text(energie), _fuerst_text(folgen[kurve + "/ohne_portale"]), folgen[kurve + "/ohne_portale"][0].punkte[-1]])
		print("Welt  nur Energie: Stufe  bis  Punkte  |  alle Grenzen: Stufe  bis  Punkte  Stunden")
		for welt: int in [1, 2, 5, 10, 20, 30, ZIEL_WELTEN]:
			var links: String = "%-37s" % "Fürst schon erreicht"
			if welt <= energie.size():
				var e: Verlauf = energie[welt - 1]
				links = "%18d  %5s  %8.0f  " % [e.account, e.tiefe(_werte.hoelle_reihen), e.punkte[-1]]
			var rechts: String = "Fürst schon erreicht"
			if welt <= alle.size():
				var a: Verlauf = alle[welt - 1]
				rechts = "%19d  %5s  %6.0f  %7.1f" % [a.account, a.tiefe(_werte.hoelle_reihen), a.punkte[-1], a.stunden[-1]]
			print("%4d  %s|  %s" % [welt, links, rechts])


func _drucke_gegenstaende() -> void:
	_titel("Anteil von Stufen und Gegenständen an der Stärke")
	print("Stockwerk  Heldenstufe  Leben aus Gegenständen  Schaden aus Gegenständen")
	for stockwerk: int in [1, 5, 10, 15, _werte.stockwerke]:
		if stockwerk > _werte.stockwerke:
			continue
		var held: SimHeld = _held(roundi(_stufe_fuer[stockwerk]), stockwerk)
		var mit: Dictionary[String, float] = held.faktoren(held.wirksame_attribute())
		var ohne: Dictionary[String, float] = SimHeld.grundfaktoren(_werte, held.kraft, held.attribute)
		var schaden: String = "staerke" if mit["staerke"] >= mit["macht"] else "macht"
		print("%9d  %11.1f  %20.0f %%  %22.0f %%" % [stockwerk, _stufe_fuer[stockwerk],
				(1.0 - ohne["zaehigkeit"] / mit["zaehigkeit"]) * 100.0, (1.0 - ohne[schaden] / mit[schaden]) * 100.0])
	print("Startwert im Plan: ein Viertel aus Gegenständen. Boni der Gegenstände zählen zu den Gegenständen.")
	var keine: Array[String] = []
	var bezug: float = _energie_bis(_werte.stockwerke)
	print("Gegenstände älter um  Energie bis Stockwerk %d  Fürst, wenn nur Energie bremst" % _werte.stockwerke)
	for rueckstand in RUECKSTAENDE:
		_berechne_stufen(rueckstand)
		print("%10d Stockwerke  %18.0f %%  %s" % [rueckstand, _energie_bis(_werte.stockwerke) / bezug * 100.0,
				_fuerst_text(_spiele_folge(_gemischt(), "entschieden", 1.0, keine))])
	_berechne_stufen(0)


func _drucke_gefangene() -> void:
	_titel("Gefangenengruppen und Vorrat")
	print("Stockwerk  kleine Gruppe  große Gruppe  Vorrat nach halbem Stockwerk  Einsätze bis zur Hälfte des Vorrats")
	var raeume: float = _raeume_bei(0.5)
	var ab: int = 0
	for stockwerk in range(1, _werte.stockwerke + 1):
		var front: float = _werte.front_massstab(stockwerk)
		var gross: float = _kampf.hoelle_gefangene_anteil_gross * front
		if ab == 0 and gross > 0.5:
			ab = stockwerk
		if stockwerk not in [1, 5, 8, 12, 15, _werte.stockwerke]:
			continue
		var rest_je_einsatz: float = maxf(0.0, 1.0 - raeume * _gefangene_je_raum * front)
		var rest: float = pow(rest_je_einsatz, _raeume_je_stockwerk / 2.0 / raeume)
		var haelfte: float = log(0.5) / log(rest_je_einsatz) if rest_je_einsatz > 0.0 else 1.0
		print("%9d  %11.0f %%  %10.0f %%  %26.0f %%  %35.1f" % [stockwerk, _kampf.hoelle_gefangene_anteil * front * 100.0,
				minf(1.0, gross) * 100.0, rest * 100.0, haelfte])
	print("Anteile am freien Vorrat zu Beginn des Einsatzes. %s" % (
			"Ab Stockwerk %d nimmt eine große Gruppe mehr als die Hälfte." % ab if ab > 0 else "Keine Gruppe nimmt mehr als die Hälfte."))


func _drucke_ziele(folgen: Dictionary[String, Array]) -> void:
	_titel("Zielwerte aus Schritt 1b in der kürzeren Welt")
	var tage: float = _gemessen.tage
	var erste: Verlauf = folgen["entschieden/alle/1.0"][0]
	print("Dauer der ersten Welt: gemessen %.0f Tage, Ziel %.0f bis %.0f: %s" % [tage, ZIEL_TAGE.x, ZIEL_TAGE.y,
			"passt" if tage >= ZIEL_TAGE.x and tage <= ZIEL_TAGE.y else "passt nicht"])
	print("Abgleich der Rechnung: Die gerechnete erste Welt endet bei %s, die gemessene in Stockwerk %d." % [erste.tiefe(_werte.hoelle_reihen), _gemessen.tiefstes])
	var gewinn: float = tage - TAGE_OHNE_HELD
	print("Der Held verlängert die Welt um %.1f Tage, das %.2f-Fache der Welt ohne ihn (alte Regeln: %.2f)." % [
			gewinn, tage / TAGE_OHNE_HELD, TAGE_ALT / TAGE_ALT_OHNE_HELD])
	for ziel: Array in [[ZIEL_ABSTAND, "Gemischt %.0f %% länger als „nur verteidigen“ und „nur Hölle“"], [ZIEL_SPANNE, "Beste Strategie %.0f %% länger als die schlechteste"]]:
		var anteil: float = ziel[0]
		var name_ziel: String = ziel[1]
		var hoechstens: float = tage / (1.0 + anteil)
		print("%s: Die schwächere hält höchstens %.1f Tage, bringt also höchstens %.0f %% des Gewinns. %s" % [name_ziel % (anteil * 100.0), hoechstens,
				maxf(0.0, hoechstens - TAGE_OHNE_HELD) / gewinn * 100.0 if gewinn > 0.0 else 0.0,
				"Möglich, die Simulation muss es zeigen." if hoechstens >= TAGE_OHNE_HELD else "Unmöglich, solange jede Strategie länger hält als ohne Helden."])
	print("Tode je Welt: gemessen %d, Ziel %.0f bis %.0f aus Regeln, nach denen ein Tod Tage und Energie kostet." % [_gemessen.tode, ZIEL_TODE.x, ZIEL_TODE.y])
	print("Siegchance auf Stufe 0: Die erste Welt endet %d Stockwerke vor dem Fürsten, also praktisch null. Eine höchste Account-Stufe gibt es nicht mehr, das Ziel braucht eine feste." % [
			_werte.stockwerke - erste.stockwerk])
	print("Ohne Simulation nicht ableitbar: Aufholquote, Vorbereitung der Front und Verluste bei Sturm.")
