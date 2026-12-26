class_name HoellenEinsatz
extends Einsatz
## Der Einsatz „Energie und Erz gewinnen“. Sobald alle Gegner besiegt sind,
## öffnen sich die Tore eines Raums. Jeder Sieg bringt Energie für den Helden.
## In manchen liegt ein Fund: Erz für die Basis, ein Gegenstand oder Gefangene
## in Ketten, die der Held als Befreite mitnimmt, ein Offizier oder Alvar.
## Schilder und Karte zeigen Gefahr und Funde der Nachbarräume.
## Die Gegner eines Raums stehen schon darin, wenn der Held
## ihn betritt. Je länger er in der Hölle ist, desto aufmerksamer wird sie:
## In gewöhnlichen Kämpfen und im Ritual schickt sie Verstärkung nach.
## In jedem geräumten Raum kann er zurückkehren. Dafür hält er einen Kreis gegen
## Wellen, umso länger, je mehr Beute, Funde, Befreite und Geister er trägt. Der Tod ist der
## Notrückruf.
##
## Die Anbindung an die Welt und das Halten des Kreises kommen aus einsatz.gd,
## Kampf, Figuren, Raumbau und Anzeige aus der Kampf-Probe. Die Räume würfelt
## Raumkarte aus dem Weltseed und dem Stockwerk. Der Einsatz setzt je Raum arena_breite, arena_tiefe und
## saeulen seiner Werte. Er spielt die Option „energie“ aus
## Welt.optionen_held().

## KAMPF: Gegner im Raum, die Ausgänge sind zu, Verstärkung kann kommen. FREI:
## Der Raum ist geräumt, die Ausgänge sind offen.
enum Phase { KAMPF, FREI, RITUAL, ENDE }

## Obergrenzen des sichtbaren Ausschnitts.
const KARTEN_SPALTEN: int = 3
const KARTEN_REIHEN: int = 3
## Namen der Plätze und Seltenheiten aus SimWerte für die Meldung eines Gegenstands.
const PLATZ_TEXTE: Dictionary[String, String] = {
	"waffe": "Waffe", "ruestung": "Rüstung", "helm": "Helm", "amulett": "Amulett",
}
const SELTENHEIT_TEXTE: Dictionary[String, String] = {
	"gewoehnlich": "gewöhnlich", "selten": "selten", "aussergewoehnlich": "außergewöhnlich",
}

var karte: Raumkarte
var hoellenkarte := preload("res://spiel/hud/hoellenkarte.gd").new()
## Gilt nur für den ersten Einstieg. Ein Abstieg führt immer zum Eingang.
var durch_pforte: bool = false
## Nur das eingebettete Spiel hat einen Spielstand.
var sichere_abstieg: Callable
var _fortschritt: Hoelle
var _stockwerk_seit: float = 0.0
var _umgebung: WorldEnvironment
var _himmel: DirectionalLight3D
var phase: Phase = Phase.KAMPF
## Platz des Raums auf der Karte, in dem der Held steht: Spalte und Reihe.
var platz: Vector2i
## Zahl der geräumten Räume.
var geraeumt: int = 0
var einstieg: int
var _raum_seit: float
var _raeumzeit: float = 0.0
var _ritual_seit: float = -1.0
var _aufmerksamkeit_ritual: int
var _verstaerkungen_ritual: int = 0
var _zurueckgelassen: int = 0
var _waechter_kaempfe: int = 0
var _waechter_siege: int = 0
## Beute, die der Held trägt: Energie für ihn selbst aus jedem geräumten Raum
## und Erz für die Basis aus seinen Erzfunden. Erz zählt als Menge, nicht als
## Gegenstand.
var energie: float = 0.0
var erz: float = 0.0
## Energie und Erz in Einheiten von Stockwerk 1, auch nach einem Abstieg.
var _ritual_beute: float = 0.0
## Gegenstände, die der Held trägt, aus den geräumten Räumen.
var funde: Array[Dictionary] = []
## Freier Vorrat vor der Zuteilung neuer Gruppen, beim Abstieg ergänzt.
var gefangene_zu_beginn: int = 0
## Befreite, die der Held trägt, und die Zahl ihrer Gruppen.
var befreite: int = 0
var gruppen: int = 0
var _gruppen: Dictionary[Vector3i, int] = {}
var _offiziersraeume: Array[Vector3i] = []
var _legendenraum: Vector3i
var offiziere: int = 0
## Name der befreiten Legende, die der Held trägt. Leer ohne.
var legende: String = ""
## So oft hat die Hölle in diesem Einsatz Verstärkung geschickt.
var verstaerkungen: int = 0
## Die Tore in den Ausgängen des Raums, Seite (KampfProbe.Seite) → Tor. Ein
## geschlossenes Tor ist sichtbar und versperrt den Ausgang.
var tore: Dictionary[int, StaticBody3D] = {}
## Das Aussehen des Raums. null heißt: Grundformen aus der Kampf-Probe.
var kulisse: Hoellenkulisse
## Die Anzeige im Bild. Sie legt die Teile an, die Kampf-Probe und Einsatz
## unter ihren eigenen Namen ansprechen.
var hud: HoellenHud

var _tiefenlicht: Tiefenlicht
var _raumwechsel: Raumwechsel
var _mit_kulisse: bool = false
var _planvorrat: Planvorrat

var _karten_felder: Array[Label] = []
var _torschilder: Dictionary[int, Label3D] = {}
var _beute_einblenden: float = 0.0
var _fundnotiz: Label
var _fundnotiz_rest: float = 0.0
## Sekunden bis zur nächsten Verstärkung im laufenden Kampf.
var _naechste_verstaerkung: float = 0.0
## Menschen, die schon einer Gruppe in einem betretenen Raum gehören.
var _vergeben: int = 0
## Die Szene bleibt für weitere Fundräume desselben Einsatzes geladen.
var _gefangenen_szene: PackedScene
## Die Darstellung der Gruppe im Raum, bis der Held sie mitnimmt.
var _gefangene_im_raum: Node3D
## Der Geisteroffizier im Raum, bis der Held ihn mitnimmt.
var _offizier_im_raum: Node3D
## Die Legende in Ketten im Raum, bis der Held sie mitnimmt.
var _legende_im_raum: Node3D
## Zeigt, wie die Funde hervortreten und auf den Helden übergehen.
var beutezug: Beutezug
## Der Kreis des Rückkehr-Rituals und die Heimkehr danach.
var ritualkreis: Ritualkreis
var thronkehr: Thronkehr
## Geladene Figuren in Ketten je Art. Die Thronhalle zeigt sie als Heimkehrer.
var kettenszenen: Dictionary[String, PackedScene] = {}
## Die Figuren in Ketten dieses Raums, bereit für ihre Befreiung.
var _befreiungen: Array[Befreiung] = []
## Dort fiel der letzte Gegner, dort treten die Funde des Raums hervor.
var _fundort: Vector3


func _ready() -> void:
	_lege_welt_an()
	if _eigene_welt:
		option = Option.new("energie", -1, Welt.OHNE_BOT_TIEFE)
	fehler = _pruefe_auftrag()
	if fehler.is_empty():
		_betrete_stockwerk(durch_pforte)
	super()
	add_child(hoellenkarte)
	_baue_haltekreis(werte.ritual_radius)
	beutezug = Beutezug.new(self)
	add_child(beutezug)
	beutezug.angekommen.connect(hud.fund_angekommen)
	if not fehler.is_empty():
		phase = Phase.ENDE
		_melde_fehlstart()
		return
	if welt.werte.befreite_aktiv and (werte.hoelle_gefangene_chance > 0.0 or not _fortschritt.gruppen.is_empty()):
		_gefangenen_szene = _lade_kettenszene(werte.hoelle_gefangene_figur)
	geraeusche.tiefe = Hoellenklang.new(self)
	geraeusche.add_child(geraeusche.tiefe)
	_stelle_held(Seite.VORN)
	_bereite_gegner_vor([Gegner.Art.IMP, Gegner.Art.BRECHER, Gegner.Art.HEXER, Gegner.Art.GLUTWAECHTER])
	_beginne_raum()


## Die getragene Beute, Energie und Erz zusammen.
func beute() -> float:
	return energie + erz


## Dauer des Rituals mit der Beute, den Funden, den Gruppen Befreiter, dem Offizier und der Legende, die der Held jetzt trägt.
func ritual_dauer_jetzt() -> float:
	return werte.ritual_grunddauer + werte.ritual_dauer_je_beute * _ritual_beute \
			+ werte.ritual_dauer_je_fund * (funde.size() + gruppen + offiziere + (0 if legende.is_empty() else 1))


## Wie aufmerksam die Hölle auf den Helden ist: 1 mehr je
## hoelle_aufmerksamkeit_alle Sekunden im Stockwerk.
func aufmerksamkeit() -> int:
	return floori((_spielzeit - _stockwerk_seit) / werte.hoelle_aufmerksamkeit_alle)


## Platz und Seltenheit eines geprüften Gegenstands, etwa „Helm, selten“.
static func gegenstand_text(gegenstand: Dictionary) -> String:
	return "%s, %s" % [PLATZ_TEXTE[gegenstand["platz"]], SELTENHEIT_TEXTE[gegenstand["seltenheit"]]]


func _starte_zufall() -> void:
	if karte == null:
		return
	rng.seed = karte.seed_wert
	print("Einsatz in der Hölle gestartet, Welt mit Seed %d, Tag %d, Raumkarte mit Seed %d" % [
			welt.seed_wert, welt.tag + 1, karte.seed_wert])


## Leer, wenn die Welt den Einsatz heute anbietet und die Karte spielbar ist.
## Räume entstehen erst, wenn Angebot und Werte der Gegenstände gelten.
func _pruefe_auftrag() -> String:
	if option != null and option.art != "energie":
		return "Die Höllentiefe spielt nur den Einsatz „Energie und Erz gewinnen“, nicht %s." % option
	var grund: String = welt.werte.pruefe_stockwerke()
	if not grund.is_empty():
		return grund
	if welt.hoelle == null:
		return "Der Zustand der Hölle fehlt."
	grund = welt.hoelle.pruefe(welt.werte)
	if not grund.is_empty():
		return grund
	if durch_pforte and welt.hoelle.pforte == Vector3i.ZERO:
		return "In Stockwerk %d steht keine Pforte." % welt.hoelle.stockwerk
	for name_wert: String in ["hoelle_grundstaerke", "hoelle_faktor_min", "hoelle_faktor_wichtig", "hoelle_faktor_max"]:
		var wert: float = werte.get(name_wert)
		if not is_finite(wert) or wert <= 0.0:
			return "KampfWerte.%s muss endlich und positiv sein, nicht %s." % [name_wert, wert]
	if werte.hoelle_faktor_min > werte.hoelle_faktor_wichtig or werte.hoelle_faktor_wichtig > werte.hoelle_faktor_max \
			or werte.hoelle_grundstaerke * werte.hoelle_faktor_min < 0.5:
		return "Ungültige Raumstärke %s mit Faktoren %s, %s, %s." % [werte.hoelle_grundstaerke,
				werte.hoelle_faktor_min, werte.hoelle_faktor_wichtig, werte.hoelle_faktor_max]
	if werte.hoelle_brecher_staerke < 1:
		return "Ungültige hoelle_brecher_staerke %d." % werte.hoelle_brecher_staerke
	if werte.hoelle_hexer_staerke < 1:
		return "KampfWerte.hoelle_hexer_staerke muss mindestens 1 sein, nicht %d." % werte.hoelle_hexer_staerke
	var chance: float = werte.hoelle_gegenstand_chance
	if not (chance >= 0.0 and chance <= 1.0):
		return "KampfWerte.hoelle_gegenstand_chance muss zwischen 0 und 1 liegen, nicht %s." % chance
	var erz_chance: float = werte.hoelle_erz_chance
	if not (erz_chance >= 0.0 and erz_chance <= 1.0):
		return "KampfWerte.hoelle_erz_chance muss zwischen 0 und 1 liegen, nicht %s." % erz_chance
	var energie_menge: float = werte.hoelle_energie_je_staerke
	if not is_finite(energie_menge) or energie_menge <= 0.0:
		return "KampfWerte.hoelle_energie_je_staerke muss endlich und größer als 0 sein, nicht %s." % energie_menge
	var erz_menge: float = werte.hoelle_erz_je_staerke
	if erz_chance > 0.0 and (not is_finite(erz_menge) or erz_menge <= 0.0):
		return "KampfWerte.hoelle_erz_je_staerke muss endlich und größer als 0 sein, nicht %s." % erz_menge
	var gefangene_chance: float = werte.hoelle_gefangene_chance
	if not (gefangene_chance >= 0.0 and gefangene_chance <= 1.0):
		return "KampfWerte.hoelle_gefangene_chance muss zwischen 0 und 1 liegen, nicht %s." % gefangene_chance
	var gross: float = werte.hoelle_gefangene_gross_chance
	if not (gross >= 0.0 and gross <= 1.0):
		return "KampfWerte.hoelle_gefangene_gross_chance muss zwischen 0 und 1 liegen, nicht %s." % gross
	if gefangene_chance > 0.0:
		for name: String in ["hoelle_gefangene_anteil", "hoelle_gefangene_anteil_gross"]:
			var anteil: float = werte.get(name)
			if not (anteil > 0.0 and anteil <= 1.0):
				return "KampfWerte.%s muss größer als 0 und höchstens 1 sein, nicht %s." % [name, anteil]
		if werte.hoelle_gefangene_anteil_gross <= werte.hoelle_gefangene_anteil:
			return "hoelle_gefangene_anteil_gross (%s) muss größer als hoelle_gefangene_anteil (%s) sein." % [
					werte.hoelle_gefangene_anteil_gross, werte.hoelle_gefangene_anteil]
	for name: String in ["hoelle_aufmerksamkeit_alle", "hoelle_verstaerkung_abstand"]:
		var sekunden: float = werte.get(name)
		if not is_finite(sekunden) or sekunden <= 0.0:
			return "KampfWerte.%s muss endlich und größer als 0 sein, nicht %s." % [name, sekunden]
	var faktor: float = werte.ritual_verstaerkung_faktor
	if not is_finite(faktor) or faktor < 0.0:
		return "KampfWerte.ritual_verstaerkung_faktor muss endlich und mindestens 0 sein, nicht %s." % faktor
	var angebot: String = _pruefe_angebot()
	if not angebot.is_empty():
		return angebot
	return ""


func _spiel_laeuft() -> bool:
	return phase != Phase.ENDE and super()


func _spielablauf(delta: float) -> void:
	match phase:
		Phase.KAMPF:
			if _warteschlange.is_empty() and gegner.is_empty():
				_raum_geraeumt()
				return
			if not _raum().am_abstieg:
				_verstaerke()
			_lasse_erscheinen(delta)
		Phase.FREI:
			if Input.is_action_just_pressed("rueckkehr"):
				_beginne_ritual()
				return
			var raum: Raumkarte.Raum = _raum()
			if raum.am_abstieg and _durchschritten(Seite.HINTEN):
				_steige_ab()
				return
			for seite: int in raum.nachbarn:
				if _durchschritten(seite):
					geraeusche.akzent("schwelle")
					_beende_raumhinweis()
					platz = raum.nachbarn[seite]
					beutezug.raumwechsel()
					_uebernimm_masse()
					# Die Kamera behält ihren Abstand zum Helden, damit er im Bild stehen bleibt.
					var abstand: Vector3 = _kamera_ziel - held.position
					if kulisse != null:
						_raumwechsel.beginne()
					baue_raum_neu()
					_stelle_held(Raumkarte.GEGENUEBER[seite])
					_kamera_ziel = held.position + abstand
					if kulisse != null and not _raum().geraeumt:
						kulisse.schliesse_hinter(Raumkarte.GEGENUEBER[seite])
						geraeusche.tiefe.spaeter("tor_zu", 0.16, held.position)
					_beginne_raum()
					return
		Phase.RITUAL:
			_ritual(delta)


func _betrete_stockwerk(an_pforte: bool = false) -> void:
	if _fortschritt == null:
		einstieg = welt.hoelle.stockwerk
		_fortschritt = welt.hoelle.kopie()
	else:
		_fortschritt.stockwerk = welt.hoelle.stockwerk
		_fortschritt.tiefstes_stockwerk = welt.hoelle.tiefstes_stockwerk
		_fortschritt.tiefste_reihe = 0
		_fortschritt.pforte = welt.hoelle.pforte
		_fortschritt.wartende = welt.hoelle.wartende
	gefangene_zu_beginn = welt.befreibare()
	var nummer: int = _fortschritt.stockwerk
	karte = Raumkarte.new(werte, welt.werte, nummer, welt.seed_wert, _fortschritt)
	var pforte: Vector3i = _fortschritt.pforte
	platz = Vector2i(pforte.x, pforte.y) if an_pforte else karte.start
	_stockwerk_seit = _spielzeit
	_planvorrat = null
	_uebernimm_masse()


func _steige_ab() -> void:
	var vorher: Hoelle = welt.hoelle
	var grund: String = welt.steige_ab(option, _fortschritt)
	if grund.is_empty() and sichere_abstieg.is_valid() and not sichere_abstieg.call(option):
		welt.hoelle = vorher
		grund = "Speichern fehlgeschlagen. Abstieg erneut versuchen."
	if not grund.is_empty():
		_stelle_held(Seite.HINTEN)
		push_error(grund)
		zeige_meldung(grund, 5.0)
		return
	for ort: Vector3i in _fortschritt.raeume:
		if ort.z == karte.stockwerk and not karte.sichtbare_funde(Vector2i(ort.x, ort.y), gefangene_zu_beginn > _vergeben).is_empty():
			_zurueckgelassen += 1
	_beende_raumhinweis()
	beutezug.raumwechsel()
	if kulisse != null:
		_raumwechsel.beginne()
	_betrete_stockwerk()
	if welt.werte.bildtiefe(vorher.stockwerk) != _bildtiefe():
		_setze_licht(Tiefenlicht.der_tiefe(_bildtiefe()))
	hud.karte.neues_stockwerk()
	baue_raum_neu()
	_stelle_held(Seite.VORN)
	_beginne_raum()


func _ort() -> Vector3i:
	return Vector3i(platz.x, platz.y, karte.stockwerk)


func _raum() -> Raumkarte.Raum:
	return karte.raum(platz)


## Die Maße des Raums in die Werte, aus denen die Kampf-Probe den Raum baut
## und die Gegner erscheinen lässt.
func _uebernimm_masse() -> void:
	var raum: Raumkarte.Raum = _raum()
	werte.arena_breite = raum.breite
	werte.arena_tiefe = raum.tiefe
	werte.saeulen = raum.saeulen


## Hat der Held die Mitte der Wand dieser Seite hinter sich? Das geht nur durch
## ihren offenen Ausgang.
func _durchschritten(seite: int) -> bool:
	var grenze: Vector2 = (Vector2(werte.arena_breite, werte.arena_tiefe) + Vector2.ONE * WAND_DICKE) * 0.5
	match seite:
		Seite.HINTEN:
			return held.position.z < -grenze.y
		Seite.VORN:
			return held.position.z > grenze.y
		Seite.LINKS:
			return held.position.x < -grenze.x
	return held.position.x > grenze.x


## Stellt den Helden in den Raum, vor die Mitte der Wand dieser Seite.
func _stelle_held(seite: int) -> void:
	var ort: Vector2 = _raum().vor_wand(seite, werte.hoelle_durchgang)
	held.position = Vector3(ort.x, 0.0, ort.y)
	_kamera_ziel = held.position + _kamera_versatz


func gegner_erzeugen(art: Gegner.Art, ort: Vector3, sofort: bool = false) -> Gegner:
	var einer: Gegner = super(art, ort, sofort)
	var waechter: bool = phase == Phase.KAMPF and _raum().am_abstieg
	einer.skaliere(welt.werte.massstab(karte.stockwerk + (1 if waechter else 0)))
	return einer


func _beginne_raum() -> void:
	var raum: Raumkarte.Raum = _raum()
	_fortschritt.tiefste_reihe = maxi(_fortschritt.tiefste_reihe, platz.y)
	if _fortschritt.raeume.get(_ort(), -1) != Hoelle.Zustand.NEU_BEWACHT:
		_fortschritt.raeume[_ort()] = Hoelle.Zustand.GERAEUMT if raum.geraeumt else Hoelle.Zustand.BETRETEN
	for nachbar: Vector2i in raum.nachbarn.values():
		_fortschritt.raeume.get_or_add(Vector3i(nachbar.x, nachbar.y, karte.stockwerk), Hoelle.Zustand.GESEHEN)
	_befreiungen.clear()
	if raum.geraeumt:
		_stelle_fesseln(raum)
		_gib_raum_frei()
	else:
		phase = Phase.KAMPF
		_raum_seit = _spielzeit
		if raum.am_abstieg:
			_waechter_kaempfe += 1
		# Die Gegner des Raums stehen schon darin, mit Abstand zum Helden.
		for i in raum.imps:
			gegner_erzeugen(Gegner.Art.IMP, _erscheinungsort(), true)
		for i in raum.brecher:
			gegner_erzeugen(Gegner.Art.BRECHER, _erscheinungsort(), true)
		for i in raum.glutwaechter:
			gegner_erzeugen(Gegner.Art.GLUTWAECHTER, _erscheinungsort(), true)
		for i in raum.hexer:
			gegner_erzeugen(Gegner.Art.HEXER, _erscheinungsort(), true)
		_naechste_verstaerkung = _spielzeit + werte.hoelle_verstaerkung_abstand
		_hinweis.visible = false
		_melde(_gegner_text(raum.imps, raum.brecher, raum.hexer, raum.glutwaechter), 1.5, HoellenHud.Meldung.Art.GEGNER)
		_teile_gefangene_zu(raum)
		_zeige_offizier(raum)
		_zeige_legende(raum)
		_fundort = Vector3.ZERO
		Beutezug.bereite_vor(raum)
	# Erst nach der Zuteilung des Vorrats stehen die sichtbaren Funde fest.
	for seite: int in raum.nachbarn:
		_torschilder[seite].text = _raum_text(karte.raum(raum.nachbarn[seite]))
	_aktualisiere_karte()


## Erst beim Betreten bekommt ein Fund seine Gruppe: der Anteil aus den Werten
## an den Gefangenen zu Einsatzbeginn, mindestens ein Mensch, höchstens die
## noch nicht vergebenen. Schilder und Karte belegen so keinen Vorrat.
func _teile_gefangene_zu(raum: Raumkarte.Raum) -> void:
	if not raum.gefangenen_fund:
		return
	if raum.gefangene == 0:
		raum.gefangene = karte.gruppengroesse(raum, gefangene_zu_beginn, gefangene_zu_beginn - _vergeben)
		if raum.gefangene == 0:
			raum.gefangenen_fund = false
			return
		_vergeben += raum.gefangene
		_fortschritt.gruppen[_ort()] = raum.gefangene
	_gefangene_im_raum = _figur_der_gefangenen()
	_gefangene_im_raum.name = "Gefangene"
	# An der Wand stehen keine Säulen, die Feuerschale steht in der Ecke.
	_gefangene_im_raum.position = Vector3(-raum.breite * 0.25, 0.0, 1.2 - raum.tiefe * 0.5)
	_raum_teil(_gefangene_im_raum)
	_bereite_befreiung_vor(_gefangene_im_raum, _gefangenen_szene, "gefangene")


## Ein leerer Pfad wählt die Grundform. Fehlt eine eingetragene Szene,
## nennt die Meldung ihren Pfad.
func _lade_kettenszene(pfad: String) -> PackedScene:
	if pfad.is_empty():
		return null
	var szene := load(pfad) as PackedScene if ResourceLoader.exists(pfad) else null
	if szene == null:
		push_error("Figur in Ketten nicht ladbar: %s. Es bleiben die Grundformen." % pfad)
	return szene


## Die Animation startet beim Einhängen der Szene in den Raum.
func _figur_in_ketten(szene: PackedScene) -> Node3D:
	if szene == null:
		return null
	var figur: Node = szene.instantiate()
	if figur is Node3D:
		return figur
	if figur != null:
		figur.free()
	push_error("Keine 3D-Figur in %s. Es bleiben die Grundformen." % szene.resource_path)
	return null


func _figur_der_gefangenen() -> Node3D:
	if _gefangenen_szene != null:
		var figur: Node3D = _figur_in_ketten(_gefangenen_szene)
		if figur != null:
			return figur
		_gefangenen_szene = null

	var grundform := Node3D.new()
	var pfahl := MeshInstance3D.new()
	var pfahl_netz := CylinderMesh.new()
	pfahl_netz.top_radius = 0.12
	pfahl_netz.bottom_radius = 0.15
	pfahl_netz.height = 1.6
	pfahl.mesh = pfahl_netz
	# Die Befreiung liest die Materialien direkt vom Netz.
	pfahl_netz.material = leuchtmaterial(Color(0.25, 0.2, 0.18), 0.0)
	pfahl.position.y = 0.8
	grundform.add_child(pfahl)
	for i in 3:
		var mensch := MeshInstance3D.new()
		var netz := CapsuleMesh.new()
		netz.radius = 0.25
		netz.height = 1.0
		mensch.mesh = netz
		netz.material = leuchtmaterial(Color(0.7, 0.65, 0.58), 0.0)
		mensch.position = Vector3((i - 1) * 0.7, 0.5, 0.45)
		grundform.add_child(mensch)
	return grundform


func _zeige_offizier(raum: Raumkarte.Raum) -> void:
	if not raum.offizier:
		return
	var szene: PackedScene = _lade_kettenszene(werte.hoelle_offizier_figur)
	_offizier_im_raum = _figur_in_ketten(szene)
	if _offizier_im_raum == null:
		szene = null
		_offizier_im_raum = _grundform_offizier()
	_offizier_im_raum.name = "Offizier"
	_offizier_im_raum.position = Vector3(raum.breite * 0.25, 0.0, 1.2 - raum.tiefe * 0.5)
	_raum_teil(_offizier_im_raum)
	_bereite_befreiung_vor(_offizier_im_raum, szene, "offizier")


func _grundform_offizier() -> Node3D:
	var grundform := Node3D.new()
	var pfahl := MeshInstance3D.new()
	var pfahl_netz := CylinderMesh.new()
	pfahl_netz.top_radius = 0.12
	pfahl_netz.bottom_radius = 0.15
	pfahl_netz.height = 2.0
	pfahl.mesh = pfahl_netz
	pfahl.material_override = leuchtmaterial(Color(0.25, 0.2, 0.18), 0.0)
	pfahl.position.y = 1.0
	grundform.add_child(pfahl)
	var koerper := MeshInstance3D.new()
	var koerper_netz := CapsuleMesh.new()
	koerper_netz.radius = 0.32
	koerper_netz.height = 1.6
	koerper.mesh = koerper_netz
	koerper.material_override = leuchtmaterial(Color(0.55, 0.6, 0.72), 0.0)
	koerper.position = Vector3(0.0, 0.8, 0.45)
	grundform.add_child(koerper)
	var reif := MeshInstance3D.new()
	var reif_netz := TorusMesh.new()
	reif_netz.inner_radius = 0.16
	reif_netz.outer_radius = 0.26
	reif.mesh = reif_netz
	reif.material_override = leuchtmaterial(Color(0.95, 0.78, 0.3), 1.5)
	reif.position = Vector3(0.0, 1.62, 0.45)
	grundform.add_child(reif)
	return grundform


func _zeige_legende(raum: Raumkarte.Raum) -> void:
	if raum.legende.is_empty():
		return
	var szene: PackedScene = _lade_kettenszene(werte.hoelle_legende_figur)
	_legende_im_raum = _figur_in_ketten(szene)
	if _legende_im_raum == null:
		szene = null
		_legende_im_raum = _grundform_legende()
	_legende_im_raum.name = "Legende"
	_legende_im_raum.position = Vector3(raum.breite * 0.25 + 2.0, 0.0, 1.2 - raum.tiefe * 0.5)
	_raum_teil(_legende_im_raum)
	_bereite_befreiung_vor(_legende_im_raum, szene, "legende")


## Kehrt der Held in einen geräumten Raum zurück, stehen dort noch die Pfeiler
## mit den gerissenen Ketten. Grundformen haben keine.
func _stelle_fesseln(raum: Raumkarte.Raum) -> void:
	var stellen: Dictionary[String, float] = {}
	if raum.gefangene > 0:
		stellen["gefangene"] = -raum.breite * 0.25
	if raum.offizier:
		stellen["offizier"] = raum.breite * 0.25
	if not raum.legende.is_empty():
		stellen["legende"] = raum.breite * 0.25 + 2.0
	for art: String in stellen:
		if not kettenszenen.has(art):
			continue
		var figur: Node3D = _figur_in_ketten(kettenszenen[art])
		figur.position = Vector3(stellen[art], 0.0, 1.2 - raum.tiefe * 0.5)
		var fesseln := Befreiung.new(self, figur, kettenszenen[art], art)
		figur.free()
		_raum_teil(fesseln)
		fesseln.zeige_fesseln()


## Der verborgene Zwilling der Figur steht schon beim Betreten bereit, damit
## die Räumung nicht stockt.
func _bereite_befreiung_vor(figur: Node3D, szene: PackedScene, art: String) -> void:
	if szene != null:
		kettenszenen[art] = szene
	var befreiung := Befreiung.new(self, figur, szene, art)
	_raum_teil(befreiung)
	_befreiungen.append(befreiung)


func _grundform_legende() -> Node3D:
	var grundform := Node3D.new()
	var pfahl := MeshInstance3D.new()
	var pfahl_netz := CylinderMesh.new()
	pfahl_netz.top_radius = 0.12
	pfahl_netz.bottom_radius = 0.15
	pfahl_netz.height = 2.2
	pfahl.mesh = pfahl_netz
	pfahl.material_override = leuchtmaterial(Color(0.25, 0.2, 0.18), 0.0)
	pfahl.position.y = 1.1
	grundform.add_child(pfahl)
	var koerper := MeshInstance3D.new()
	var koerper_netz := CapsuleMesh.new()
	koerper_netz.radius = 0.36
	koerper_netz.height = 1.8
	koerper.mesh = koerper_netz
	koerper.material_override = leuchtmaterial(Color(0.78, 0.84, 1.0), 0.3)
	koerper.position = Vector3(0.0, 0.9, 0.45)
	grundform.add_child(koerper)
	var klinge := MeshInstance3D.new()
	var klinge_netz := BoxMesh.new()
	klinge_netz.size = Vector3(0.08, 1.3, 0.2)
	klinge.mesh = klinge_netz
	klinge.material_override = leuchtmaterial(Color(0.6, 0.85, 1.0), 2.0)
	klinge.position = Vector3(0.5, 0.9, 0.55)
	grundform.add_child(klinge)
	return grundform


## Im Kampf und im Ritual schickt die Hölle im Abstand
## hoelle_verstaerkung_abstand Verstärkung nach ihrer Aufmerksamkeit,
## aufgeteilt auf Imps, Brecher und Hexer wie die Gegner eines Raums
## (Raumkarte.teile_auf()). Sie kündigt sich am Boden an und bringt keine Beute.
func _verstaerke() -> void:
	if _spielzeit < _naechste_verstaerkung:
		return
	_naechste_verstaerkung = _spielzeit + werte.hoelle_verstaerkung_abstand
	var staerke: int = aufmerksamkeit()
	if phase == Phase.RITUAL:
		staerke = roundi(staerke * werte.ritual_verstaerkung_faktor)
	if staerke < 1:
		return
	var trupp: Vector3i = Raumkarte.teile_auf(werte, rng, staerke)
	_stelle_gegner_bereit(trupp.x, trupp.y, trupp.z)
	verstaerkungen += 1
	if phase == Phase.RITUAL:
		_verstaerkungen_ritual += 1
	geraeusche.tiefe.verstaerkung()
	_melde("Verstärkung: %s" % _gegner_text(trupp.x, trupp.y, trupp.z), 1.5, HoellenHud.Meldung.Art.VERSTAERKUNG)


func _gegner_besiegt(einer: Gegner) -> void:
	super(einer)
	_fundort = Vector3(einer.position.x, 0.0, einer.position.z)


func _raum_geraeumt() -> void:
	var raum: Raumkarte.Raum = _raum()
	if raum.am_abstieg:
		_waechter_siege += 1
		_fortschritt.waechter_bis = karte.stockwerk
	_raeumzeit += _spielzeit - _raum_seit
	raum.geraeumt = true
	_fortschritt.raeume[_ort()] = Hoelle.Zustand.GERAEUMT
	geraeumt += 1
	energie += raum.energie
	erz += raum.erz
	# Die Energie des Wächters wächst schon wie im nächsten Stockwerk.
	_ritual_beute += raum.energie / welt.werte.massstab(karte.stockwerk + (1 if raum.am_abstieg else 0))
	_ritual_beute += raum.erz / welt.werte.front_massstab(karte.stockwerk)
	held.heilen(werte.held_leben * werte.hoelle_heilung_nach_raum)
	if not raum.gegenstand.is_empty():
		funde.append(raum.gegenstand.duplicate(true))
	# Die Gruppe geht wie das Erz von selbst mit dem Helden.
	if raum.gefangene > 0:
		_gruppen[_ort()] = raum.gefangene
		befreite += raum.gefangene
		gruppen += 1
		if is_instance_valid(_gefangene_im_raum):
			_gefangene_im_raum.visible = false
			_gefangene_im_raum.process_mode = Node.PROCESS_MODE_DISABLED
	# Ebenso der Offizier.
	if raum.offizier:
		_offiziersraeume.append(_ort())
		offiziere += 1
		if is_instance_valid(_offizier_im_raum):
			_offizier_im_raum.visible = false
			_offizier_im_raum.process_mode = Node.PROCESS_MODE_DISABLED
	# Ebenso die Legende.
	if not raum.legende.is_empty():
		_legendenraum = _ort()
		legende = raum.legende
		if is_instance_valid(_legende_im_raum):
			_legende_im_raum.visible = false
			_legende_im_raum.process_mode = Node.PROCESS_MODE_DISABLED
	var fund: String = _fund_text(raum)
	if fund.is_empty():
		_melde("Raum geräumt · Energie +%s" % _zahl(raum.energie), 1.5, HoellenHud.Meldung.Art.GERAEUMT)
	else:
		# Kurz und einzeilig, damit weder der Hinweis darunter noch die Karte oben
		# rechts sie verdeckt. Die getragene Beute nennt der Hinweis.
		_melde("Fund: Energie +%s · %s" % [_zahl(raum.energie), fund], 2.5, HoellenHud.Meldung.Art.FUND, _fund_zeichen(raum))
	beutezug.zeige(raum, _fundort)
	for befreiung: Befreiung in _befreiungen:
		befreiung.beginne()
	_gib_raum_frei()
	_fundnotiz_rest = 0.0
	_fundnotiz.hide()
	_info.text = _info_text()
	# Der letzte Gegner kann direkt unter den Textzeilen zerfallen.
	# Beute, Tore und Ritual sind schon während der Blende verfügbar.
	_beute_einblenden = 0.84
	geraeusche.tiefe.funde(raum)
	_meldung_rest += _beute_einblenden
	_aktualisiere_karte()


## Eine Meldung mit dem Aussehen ihrer Art.
func _melde(text: String, dauer: float, art: HoellenHud.Meldung.Art, zeichen: Array[Array] = []) -> void:
	zeige_meldung(text, dauer)
	hud.meldung.beginne(art, zeichen)


func _anzeige_aktualisieren(echt: float) -> void:
	super(echt)
	if _fundnotiz_rest > 0.0:
		_fundnotiz_rest = maxf(0.0, _fundnotiz_rest - echt)
		_fundnotiz.modulate.a = smoothstep(0.0, 0.24, _fundnotiz_rest)
		_fundnotiz.visible = _fundnotiz_rest > 0.0
	if _beute_einblenden > 0.0:
		_beute_einblenden = maxf(0.0, _beute_einblenden - echt) if phase == Phase.FREI else 0.0
	hud.aktualisiere(echt, _meldung_rest, _beute_einblenden)


func _glut_anzeigen(echt: float) -> void:
	_glut_fehlt_rest = maxf(0.0, _glut_fehlt_rest - echt)
	hud.zeige_glut(_glut_fehlt_rest > 0.0, _glut_fehlt_kosten)


func _glut_fehlte(kosten: float) -> void:
	super(kosten)
	hud.lehne_ab(kosten)


func _faehigkeiten_anzeigen(echt: float) -> void:
	hud.zeige_faehigkeiten(echt)


func _schild_anzeigen(echt: float) -> void:
	hud.zeige_schild(echt)


## Bei sofortiger Weiterreise bleibt der Fund unter dem Einsatzstand lesbar.
## Die neue Anweisung und die geschlossenen Tore gelten im selben Bild.
func _beende_raumhinweis() -> void:
	if _meldung_rest > 1.0 and not _fund_text(_raum()).is_empty():
		_fundnotiz.text = _meldung.text
		_fundnotiz_rest = minf(2.5, _meldung_rest) + HoellenHud.Fundnotiz.BEGINN
		hud.fundnotiz.beginne()
	_beute_einblenden = 0.0
	_meldung_rest = 0.0
	_meldung.hide()


## Der Raum ist geräumt: Die Ausgänge öffnen sich, die Rückkehr ist möglich.
func _gib_raum_frei() -> void:
	phase = Phase.FREI
	_setze_tore(true)
	hud.hinweis.setze_art(HoellenHud.Hinweis.Art.ANGEBOT)
	_zeige_hinweis("Getragene Beute: Energie %s · Erz %s%s%s%s%s%s\nF – Rückkehr-Ritual: den Kreis %d Sekunden gegen Wellen halten" % [
			_zahl(energie), _zahl(erz), "" if befreite == 0 else " · Befreite: %d" % befreite,
			"" if offiziere == 0 else (" · Offizier befreit" if offiziere == 1 else " · %d Offiziere" % offiziere), "" if legende.is_empty() else " · %s befreit" % legende,
			"" if funde.is_empty() else " · Funde: %d" % funde.size(),
			"" if tore.is_empty() else " · Die Ausgänge sind offen", ceili(ritual_dauer_jetzt())])


func _setze_tore(offen: bool) -> void:
	for tor: StaticBody3D in tore.values():
		tor.visible = not offen
		tor.collision_layer = 0 if offen else Held.EBENE_WELT
	if kulisse != null:
		kulisse.setze_tore(offen)
		if kulisse.laeuft and not tore.is_empty():
			geraeusche.akzent("tor_auf" if offen else "tor_zu")


func _beginne_ritual() -> void:
	_beende_raumhinweis()
	phase = Phase.RITUAL
	_ritual_seit = _spielzeit
	_aufmerksamkeit_ritual = aufmerksamkeit()
	_naechste_verstaerkung = _spielzeit + werte.hoelle_verstaerkung_abstand
	beutezug.eile()
	for befreiung: Befreiung in _befreiungen:
		befreiung.eile()
	# Wer im Ausgang steht, kommt vor das Tor, das sich schließt.
	var halb: Vector2 = Vector2(werte.arena_breite, werte.arena_tiefe) * 0.5 - Vector2.ONE
	held.position.x = clampf(held.position.x, -halb.x, halb.x)
	held.position.z = clampf(held.position.z, -halb.y, halb.y)
	_setze_tore(false)
	_beginne_halten(ritual_dauer_jetzt())
	geraeusche.akzent("beginn")
	_melde("Rückkehr-Ritual", 1.5, HoellenHud.Meldung.Art.RITUAL)
	hud.hinweis.setze_art(HoellenHud.Hinweis.Art.RITUAL)
	_zeige_hinweis("Rückkehr-Ritual: %s" % _halte_text())


## Der Ritualkreis ersetzt die einfachen Flächen des Haltekreises.
func _baue_haltekreis(radius: float) -> void:
	_halte_radius = radius
	ritualkreis = Ritualkreis.new(self, radius)
	add_child(ritualkreis)
	thronkehr = Thronkehr.new(self)
	add_child(thronkehr)


func _zeige_haltekreis(sichtbar: bool) -> void:
	if sichtbar:
		ritualkreis.beginne()
		thronkehr.bereite_vor()


func _fuelle_haltekreis(anteil: float) -> void:
	ritualkreis.zeige(anteil)


func _verabschiede(einer: Gegner) -> void:
	thronkehr.uebernimm(einer)


## Zurück in der Halle blickt der Held zum Thron, bis der Spieler ihn bewegt.
func maus_bodenpunkt() -> Variant:
	if thronkehr.haelt_blick():
		return held.position + Vector3.FORWARD * 3.0
	return super()


## Nach der Rückkehr blickt die Kamera mit gleicher Neigung auf den Thron. Er
## steht unter dem Ergebnistext.
func blicke_zum_thron() -> void:
	_kamera_versatz = _kamera_versatz * 1.05 + Vector3(0.0, 0.0, -6.5)
	_kamera_ziel = held.position + _kamera_versatz


## Das Ritual ist „Halten gegen Wellen“ (einsatz.gd). Ist der Kreis gehalten,
## bleiben die Gegner in der Hölle zurück.
func _ritual(delta: float) -> void:
	var gehalten_bis_zum_ende: bool = _halte(delta, werte.ritual_wellen_abstand, werte.ritual_imps_je_welle,
			werte.ritual_brecher_jede_welle, werte.ritual_hexer_jede_welle)
	_zeige_hinweis("Rückkehr-Ritual: %s" % _halte_text())
	if not gehalten_bis_zum_ende:
		_verstaerke()
		geraeusche.tiefe.ritual()
	if gehalten_bis_zum_ende:
		_schliesse_ab("erfolg")


func _held_gestorben() -> void:
	_schliesse_ab("tod")


func _melde_fehlstart() -> void:
	super()
	hud.zeige_ergebnis(HoellenHud.Hinweis.Art.FEHLER, ["fehler"])


## Startet R einen neuen Einsatz?
func hat_eigene_welt() -> bool:
	return _eigene_welt


## Spielzeit ruht auf der Karte. Das Ritual zählt bis zum Ausgang, auch
## außerhalb des Kreises. Nur abgeschlossene Kämpfe zählen zur Räumzeit.
func messwerte() -> Dictionary:
	var daten: Dictionary = super()
	daten.merge({
		"stockwerk": einstieg, "abstiege": karte.stockwerk - einstieg, "geraeumt": geraeumt,
		"erz": ausgang.erz_angekommen, "befreite": ausgang.befreite_angekommen,
		"verstaerkungen_raum": verstaerkungen - _verstaerkungen_ritual,
		"waechter_kaempfe": _waechter_kaempfe, "waechter_siege": _waechter_siege,
	})
	if karte.stockwerk > einstieg:
		daten["funde_zurueck"] = _zurueckgelassen
	if geraeumt > 0:
		daten["raeumzeit_s"] = _raeumzeit / geraeumt
	if _ritual_seit >= 0.0:
		daten["ritual_s"] = _spielzeit - _ritual_seit
		daten["aufmerksamkeit_ritual"] = _aufmerksamkeit_ritual
		daten["verstaerkungen_ritual"] = _verstaerkungen_ritual
	if ausgang.art == "tod":
		daten["aufmerksamkeit_tod"] = aufmerksamkeit()
		daten["tod_im_ritual"] = int(_ritual_seit >= 0.0)
	return daten


## Meldet den Ausgang der Welt. Was vom Getragenen ankommt, etwa nach einem
## Tod, rechnet die Welt.
func _schliesse_ab(art: String) -> void:
	if phase == Phase.ENDE:
		return
	var meldung: String = "Zurück am Thron" if art == "erfolg" else (
			"Gefallen im Ritual" if phase == Phase.RITUAL else "Gefallen im Kampf")
	phase = Phase.ENDE
	hud.karte.beende_einsatz()
	_beende_halten()
	ausgang = Welt.Ausgang.new(art, energie, erz, funde, befreite, offiziere, legende)
	if art == "erfolg" and platz != karte.start:
		_fortschritt.pforte = _ort()
	ausgang.hoelle = _fortschritt
	ausgang.gruppen = _gruppen
	ausgang.offiziersraeume = _offiziersraeume
	ausgang.legendenraum = _legendenraum
	var rucksack_vorher: int = welt.held.rucksack.size()
	var zurueck: String = "Die Beute bleibt in der Hölle." if funde.is_empty() else "Beute und Funde bleiben in der Hölle."
	fehler = welt.fuehre_aus(option, ausgang)
	var zeilen: PackedStringArray = []
	# Je Zeile das Zeichen, mit dem die Tafel des Ergebnisses sie zeigt.
	var zeichen: PackedStringArray = []
	var bild := HoellenHud.Hinweis.Art.ERFOLG if art == "erfolg" else HoellenHud.Hinweis.Art.TOD
	if not fehler.is_empty():
		bild = HoellenHud.Hinweis.Art.FEHLER
		zeichen.append("fehler")
		meldung = "Ausgang abgelehnt"
		push_error("Die Welt nimmt den Ausgang des Einsatzes %s nicht an: %s" % [option, fehler])
		zeilen.append("Die Welt nimmt den Ausgang nicht an: %s" % fehler)
	elif not welt.ende.is_empty():
		bild = HoellenHud.Hinweis.Art.WELTENDE
		zeichen.append("front")
		meldung = "Die Welt ist beendet"
		zeilen.append("Weltende: %s. %s" % [StrategieTeil.ENDE_TEXTE.get(welt.ende, welt.ende), zurueck])
	else:
		zeichen.append("energie")
		zeilen.append("Am Thron kommen an: %s von %s Energie für den Helden und %s von %s Erz für die Basis." % [
				_zahl(ausgang.energie_angekommen), _zahl(energie), _zahl(ausgang.erz_angekommen), _zahl(erz)])
		if not funde.is_empty():
			var angekommen: int = welt.held.rucksack.size() - rucksack_vorher
			zeichen.append("funde")
			zeilen.append("Von %s %s %d am Thron an." % ["1 Fund" if funde.size() == 1 else "%d Funden" % funde.size(),
					"kommt" if angekommen == 1 else "kommen", angekommen])
	if fehler.is_empty() and befreite > 0:
		zeichen.append("gefangene")
		zeilen.append("Von %d Befreiten %s %d heim." % [befreite,
				"kehrt" if ausgang.befreite_angekommen == 1 else "kehren", ausgang.befreite_angekommen])
	# Nach einem Tod liegen Offizier und Legende mit halber Chance wieder in Ketten.
	if fehler.is_empty() and offiziere > 0:
		zeichen.append("offizier")
		if offiziere > 1:
			var nummern: PackedStringArray = []
			for nummer: int in ausgang.offiziere_angekommen:
				nummern.append(str(nummer))
			zeilen.append("Offiziere am Thron: %s · In Ketten: %d" % [", ".join(nummern), offiziere - nummern.size()])
		elif ausgang.offizier_angekommen > 0:
			zeilen.append("Offizier %d ist befreit und wartet am Thron auf seinen Befehl." % ausgang.offizier_angekommen)
		else:
			zeilen.append("Der befreite Offizier bleibt in der Hölle in Ketten.")
	if fehler.is_empty() and not legende.is_empty():
		zeichen.append("legende")
		if ausgang.legende_angekommen.is_empty():
			zeilen.append("%s bleibt in der Hölle in Ketten." % legende)
		else:
			zeilen.append("%s ist befreit und wartet am Thron auf seinen Befehl." % ausgang.legende_angekommen)
	geraeusche.tiefe.ergebnis(art == "erfolg" and fehler.is_empty(), not welt.ende.is_empty())
	if _eigene_welt:
		zeilen.append("R: neuer Einsatz")
	_fundnotiz_rest = 0.0
	_fundnotiz.hide()
	zeige_meldung(meldung, INF)
	zeilen.append("Musik von Scott Buckley · www.scottbuckley.com.au · CC BY 4.0 · creativecommons.org/licenses/by/4.0/")
	zeilen.append("Katabasis I · The Summoning · Eyes In The Void · Echoes (Ausschnitte und Überblendungen)")
	_zeige_hinweis("\n".join(zeilen))
	if fehler.is_empty():
		thronkehr.beginne(art, welt.ende, welt.held.rucksack.size() - rucksack_vorher)
	else:
		ritualkreis.beende()
	hud.zeige_ergebnis(bild, zeichen)
	beendet.emit(ausgang)


func _gegner_text(imps: int, brecher: int, hexer: int, glutwaechter: int = 0) -> String:
	if imps == 0 and glutwaechter == 1:
		return "1 Glutwächter"
	var text: String = "1 Imp" if imps == 1 else "%d Imps" % imps
	if brecher > 0:
		text += ", 1 Höllengolem" if brecher == 1 else ", %d Höllengolems" % brecher
	if hexer > 0:
		text += ", %d Hexer" % hexer
	if glutwaechter > 0:
		text += ", %d Glutwächter" % glutwaechter
	return text


## Nur direkte Nachbarn verraten Gefahr und Funde. Die Mischung der Gegner
## nennt erst die Meldung beim Betreten.
func _raum_text(raum: Raumkarte.Raum) -> String:
	if raum.geraeumt:
		return "geräumt"
	if raum.platz == platz:
		return "Kampf"
	if not raum.nachbarn.values().has(platz):
		return "?"
	var gefahr: String = welt.held.gefahr(karte.stockwerk + 1) if raum.am_abstieg \
			else welt.held.gefahr(karte.stockwerk, raum.zufallsfaktor)
	var zeilen: PackedStringArray = [gefahr + (" · Erz" if raum.erz > 0.0 else "")]
	if raum.gefangene > 0 or (raum.gefangenen_fund and _vergeben < gefangene_zu_beginn):
		zeilen.append("viele Gefangene" if raum.viele_gefangene else "wenige Gefangene")
	if raum.offizier:
		zeilen.append("Offizier" if raum.legende.is_empty() else "Offizier · " + raum.legende)
	elif not raum.legende.is_empty():
		zeilen.append(raum.legende)
	if not raum.gegenstand.is_empty():
		zeilen.append(gegenstand_text(raum.gegenstand).replace(", ", "\n"))
	return "\n".join(zeilen)


## Die Funde eines Raums für die Meldung, etwa „Erz +1,5 · Befreite +600 · Offizier · Alvar · Helm, selten“. Leer ohne Fund.
func _fund_text(raum: Raumkarte.Raum) -> String:
	var teile: PackedStringArray = []
	if raum.erz > 0.0:
		teile.append("Erz +%s" % _zahl(raum.erz))
	if raum.gefangene > 0:
		teile.append("Befreite +%d" % raum.gefangene)
	if raum.offizier:
		teile.append("Offizier")
	if not raum.legende.is_empty():
		teile.append(raum.legende)
	if not raum.gegenstand.is_empty():
		teile.append(gegenstand_text(raum.gegenstand))
	return " · ".join(teile)


## Dieselben Funde als Zeichen: Art und Rang wie in Fundzeichen.zeichne().
func _fund_zeichen(raum: Raumkarte.Raum) -> Array[Array]:
	var zeichen: Array[Array] = [["energie", 0]]
	if raum.erz > 0.0:
		zeichen.append(["erz", 0])
	if raum.gefangene > 0:
		zeichen.append(["gefangene", 0])
	if raum.offizier:
		zeichen.append(["offizier", 0])
	if not raum.legende.is_empty():
		zeichen.append(["legende", 0])
	if not raum.gegenstand.is_empty():
		zeichen.append([raum.gegenstand["platz"], SELTENHEIT_TEXTE.keys().find(raum.gegenstand["seltenheit"])])
	return zeichen


func _info_text() -> String:
	var text: String = "Reihe %d   Geräumt %d   Energie %s   Erz %s" % [platz.y + 1, geraeumt, _zahl(energie), _zahl(erz)]
	if not funde.is_empty():
		text += "   Funde %d" % funde.size()
	if befreite > 0:
		text += "   Befreite %d" % befreite
	if offiziere > 0:
		text += "   Offizier %d" % offiziere
	if not legende.is_empty():
		text += "   " + legende
	if fehler.is_empty():
		text += "   Aufmerksamkeit %d" % aufmerksamkeit()
	return text + "   Zeit " + _zeit_text()


func _eingaben_anlegen() -> void:
	super()
	_taste_anlegen("rueckkehr", [KEY_F])


## Licht und Nebel der Tiefe. Fehlt die Datei, gilt die Umgebung der Kampf-Probe.
func _baue_umgebung() -> void:
	_tiefenlicht = Tiefenlicht.der_tiefe(_bildtiefe())
	if _tiefenlicht == null:
		super()
		return
	_umgebung = WorldEnvironment.new()
	_himmel = DirectionalLight3D.new()
	_setze_licht(_tiefenlicht)
	add_child(_umgebung)
	_himmel.shadow_enabled = true
	_himmel.directional_shadow_max_distance = 44.0
	# Im Schatten bleiben Platten und Figuren zu erkennen.
	_himmel.shadow_opacity = 0.62
	_himmel.shadow_blur = 1.8
	_himmel.rotation_degrees = Vector3(-60.0, 28.0, 0.0)
	add_child(_himmel)
	_raumwechsel = Raumwechsel.new()
	add_child(_raumwechsel)


## Fehlt das Licht jetzt oder fehlte es beim Start, bleibt die Umgebung, wie sie
## ist. Den Pfad hat Tiefenlicht.der_tiefe() schon gemeldet.
func _setze_licht(licht: Tiefenlicht) -> void:
	if licht == null or _umgebung == null:
		return
	_tiefenlicht = licht
	_umgebung.environment = licht.umgebung
	_himmel.light_color = licht.himmel_farbe
	_himmel.light_energy = licht.himmel_staerke


## Die Tiefe, deren Licht die Räume zeigen.
func _bildtiefe() -> int:
	return welt.werte.bildtiefe(welt.hoelle.stockwerk) if fehler.is_empty() else Welt.OHNE_BOT_TIEFE


func _baue_raum() -> void:
	tore.clear()
	_torschilder.clear()
	kulisse = null
	_mit_kulisse = fehler.is_empty() and _tiefenlicht != null and raum_szenen.size() == RAUM_TEILE.size() and Steinwerk.lade(werte.hoelle_stoffe)
	super()
	if not _mit_kulisse:
		return
	if _planvorrat == null:
		_planvorrat = Planvorrat.new(karte.seed_wert, werte.hoelle_ausgang_breite)
	kulisse = Hoellenkulisse.new(_planvorrat.hole(_raum()), werte, _tiefenlicht, self)
	_raum_teil(kulisse)
	var nachbarn: Array[Raumkarte.Raum] = []
	for nachbar: Vector2i in _raum().nachbarn.values():
		nachbarn.append(karte.raum(nachbar))
	_planvorrat.bereite_vor(nachbarn)


func _baue_boden(flaeche: Vector2) -> void:
	if not _mit_kulisse:
		super(flaeche)


func _baue_feuerschalen(stein: Material) -> void:
	if not _mit_kulisse:
		super(stein)


func _baue_ansicht(koerper: StaticBody3D, groesse: Vector3, material: Material, teil: String) -> void:
	if not _mit_kulisse:
		super(koerper, groesse, material, teil)


func _zurueckbleibende() -> String:
	var zurueck: PackedStringArray = []
	for ort: Vector3i in karte.offiziere:
		if ort not in _offiziersraeume:
			var name_figur: String = "Offizier"
			for o in welt.front.offiziere:
				if o.herkunft == karte.offiziere[ort]:
					name_figur += " %d" % o.nummer
			zurueck.append(name_figur)
	if welt.werte.legenden and _fortschritt.legendenraum.z == karte.stockwerk and legende.is_empty():
		zurueck.append(SimWerte.LEGENDE)
	return ", ".join(zurueck)


## Eine Wand mit Nachbarraum bekommt in der Mitte einen Ausgang: zwei
## Wandstücke, dazwischen ein Tor und darüber ein Schild, das einen geräumten
## Raum dahinter nennt. Das Tor ist zu, bis der Raum freigegeben wird.
func _baue_wand(seite: Seite, ort: Vector3, groesse: Vector3, material: Material) -> void:
	if not fehler.is_empty() or not _raum().hat_tor(seite):
		super(seite, ort, groesse, material)
		return
	var laengs: Vector3 = Vector3.RIGHT if seite == Seite.HINTEN or seite == Seite.VORN else Vector3.BACK
	var laenge: float = groesse.dot(laengs)
	var stueck: float = (laenge - werte.hoelle_ausgang_breite) * 0.5
	for richtung: float in [-1.0, 1.0]:
		_baue_block(ort + laengs * richtung * (werte.hoelle_ausgang_breite + stueck) * 0.5,
				groesse - laengs * (laenge - stueck), material, "wand")
	tore[seite] = _baue_block(ort, groesse - laengs * (laenge - werte.hoelle_ausgang_breite),
			leuchtmaterial(Color(0.5, 0.06, 0.03), 0.5), "")
	var schild := Label3D.new()
	if _raum().am_abstieg and seite == Seite.HINTEN:
		schild.text = "Abstieg %d · %s\nAugenhöhe %s" % [
				karte.stockwerk + 1, welt.held.gefahr(karte.stockwerk + 1), _zahl(welt.held.augenhoehe())]
		var zurueck: String = _zurueckbleibende()
		if not zurueck.is_empty():
			schild.text += "\nZurück bleiben: " + zurueck
	else:
		_torschilder[seite] = schild
	schild.font = HoellenHud.THEMA.default_font
	schild.font_size = 40
	schild.outline_size = 10
	schild.pixel_size = 0.012
	schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	schild.modulate = Color(1.0, 0.85, 0.6)
	schild.position = Vector3(ort.x, WAND_HOEHE + 1.2, ort.z)
	if _mit_kulisse:
		Hoellentor.haenge_schild(schild, seite, Basis.looking_at(-_kamera_versatz))
		# Die Schrift der Anzeige sitzt höher in ihrer Zeile als die übliche.
		schild.offset.y -= 5.0
	schild.no_depth_test = true
	schild.line_spacing = -4
	# Mehrzeilige Vorschauen wachsen zum Rauminneren hin.
	match seite:
		Seite.HINTEN:
			schild.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		Seite.LINKS:
			schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		Seite.RECHTS:
			schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	schild.add_to_group(HoellenHud.TORSCHILDER)
	_raum_teil(schild)


## Die Anzeige der Hölle ersetzt die der Kampf-Probe. Karte nur mit Räumen.
func _baue_anzeige() -> void:
	hud = HoellenHud.new(self)
	add_child(hud)
	_anzeige = hud
	_schaden_blende = hud.schadensrand
	_leben_balken = hud.leben
	_glut_balken = hud.glut
	_glut_text = hud.glut_text
	_faehigkeit_texte = hud.faehigkeit_texte
	_info = hud.status
	_schild_text = hud.schild
	_meldung = hud.meldung
	_hinweis = hud.hinweis
	_fundnotiz = hud.fundnotiz
	if hud.karte != null:
		_karten_felder = hud.karte.felder


func kartengroesse() -> Vector2i:
	return Vector2i(mini(KARTEN_SPALTEN, welt.werte.hoelle_spalten), mini(KARTEN_REIHEN, welt.werte.hoelle_reihen))


## Der Ausschnitt folgt dem Helden bis zum Rand des Stockwerks.
func karten_raum(feld: int) -> Raumkarte.Raum:
	var groesse: Vector2i = kartengroesse()
	var links: int = clampi(platz.x - 1, 0, welt.werte.hoelle_spalten - groesse.x)
	var unten: int = clampi(platz.y - 1, 0, welt.werte.hoelle_reihen - groesse.y)
	@warning_ignore("integer_division")
	return karte.raum(Vector2i(links + feld % groesse.x, unten + groesse.y - 1 - feld / groesse.x))


## Durchgänge zeigt die Karte nur aus betretenen Räumen.
func _aktualisiere_karte() -> void:
	for i in _karten_felder.size():
		var raum: Raumkarte.Raum = karten_raum(i)
		var beim_helden: bool = raum.platz == platz
		var erreichbar: bool = false
		for nachbar: Vector2i in raum.nachbarn.values():
			erreichbar = erreichbar or karte.raum(nachbar).geraeumt or nachbar == platz
		var zustand := HoellenHud.Karte.Zustand.UNBEKANNT
		if raum.geraeumt:
			zustand = HoellenHud.Karte.Zustand.GERAEUMT
		elif beim_helden:
			zustand = HoellenHud.Karte.Zustand.KAMPF
		elif erreichbar:
			zustand = HoellenHud.Karte.Zustand.ERREICHBAR
		var dahinter: Array[Vector2i] = []
		if raum.geraeumt or beim_helden:
			dahinter.assign(raum.nachbarn.values())
		hud.karte.setze(i, raum.platz, _raum_text(raum), zustand, dahinter)
	hud.karte.setze_held(platz, karte.stockwerk, karte.abstieg)
	hud.halte_kampf_frei(0.0)
