class_name Gegner
extends CharacterBody3D
## Imp, Brecher und Hexer. Imp und Brecher jagen den Helden und kündigen ihren
## großen Angriff am Boden an: der Imp den Ansturm mit einer Linie, der Brecher
## den Bodenschlag mit einem Kreis. Die Anzeige füllt sich, bis der Angriff
## kommt. Aus der Nähe schlagen beide Hiebe, ohne Marke am Boden.
##
## Der Hexer hält Abstand und wirkt aus der Ferne einen Zauber: Eine Linie am
## Boden wächst vom Hexer zum Helden, an ihrem Ende trifft der Zauber. Jeder
## Treffer am Hexer bricht ihn ab. Erreicht ihn der Held, schlägt er Hiebe.
## Er beginnt den Zauber nur mit freier Sicht zum Helden. Beim Wirken wächst
## eine Kugel an seiner Hand. Ein Strahl zeigt am Ende, wo der Zauber
## einschlägt: am Helden oder an einem Hindernis. Ein abgebrochener verpufft.
##
## Steht eine Säule im Weg, laufen alle drei um sie herum (wegpunkt()).
##
## Aussehen: die Figur der Art aus KampfWerte mit einem Clip je Rolle, sonst
## Grundformen. Welcher Clip spielt, folgt aus dem Zustand (rolle()).

signal besiegt(gegner: Gegner)

enum Art { IMP, BRECHER, HEXER }
enum Zustand { ERSCHEINEN, JAGEN, ANKUENDIGEN, ANGRIFF, ZAUBERN, HIEB, ERHOLEN, TAUMELN, TOT }

const ENTFERNEN_NACH: float = 0.3
## So weit innerhalb der Reichweite seines Hiebs bleibt ein Gegner stehen.
const HIEB_NAEHER: float = 0.1
## Grundformen: So weit weicht der Körper im Ausholen zurück und stößt im
## Treffermoment vor.
const HIEB_BEWEGUNG: float = 0.3
## Höhe über dem Boden, in der der Zauber des Hexers fliegt, unter der
## Oberkante der Wände (KampfProbe.WAND_HOEHE): Wände und Säulen halten ihn auf.
const ZAUBER_HOEHE: float = 1.0
const ZAUBER_FARBE := Color(0.4, 1.0, 0.4)
## Breite der Linie am Boden, die den Zauber ankündigt.
const ZAUBER_BREITE: float = 0.3
## Wirken des Zaubers: So groß ist die Kugel an der Hand am Ende der Wirkzeit,
## so weit vor dem Handgelenk sitzt sie, und aus diesem Umkreis stürzen Funken
## in dieser Zeit in sie hinein.
const KUGEL_RADIUS: float = 0.2
const KUGEL_VOR_DER_HAND: float = 0.2
const SOG_RADIUS: float = 0.55
const SOG_DAUER: float = 0.35
## Tonhöhe des Klangs zu Beginn und am Ende der Wirkzeit: Man hört, wie weit
## der Zauber ist.
const WIRKEN_TON_VON: float = 0.8
const WIRKEN_TON_BIS: float = 1.5
## So lange zeigt ein stehender Hexer nach einem gewirkten Zauber die Rolle
## entladen. Nur Anzeige, wie ENTFERNEN_NACH.
const ENTLADEN_DAUER: float = 0.5
## Mindesttempo in m/s für die Laufanimation, damit Wandkontakt nicht als Schritt zählt.
const LAUFANIMATION_MIN_TEMPO: float = 0.2
## So weit vor dem Fluchtabstand hört ein Hexer auf, sich dem Helden zu nähern,
## während er einen Platz mit freier Sicht sucht.
const SICHT_PUFFER: float = 0.5
## So weit voraus liegt das Ziel eines Gegners, der keinem festen Ort zuläuft:
## beim kreisenden Imp und, hinter dem Fluchtabstand, beim weichenden Hexer.
const VORAUS: float = 1.0
## Um so viel schrumpft ein Quader für _schneidet(): Ein Weg, der ihn nur
## berührt, gilt als frei.
const QUADER_RAND: float = 0.001
## Eine bereits erreichte Ecke scheidet als nächster Wegpunkt aus.
const ECKE_ERREICHT: float = 0.05

var art: Art
var werte: KampfWerte
var probe: KampfProbe
var zustand: Zustand = Zustand.ERSCHEINEN
var leben: float
var max_leben: float
var radius: float
## Die Figur aus KampfWerte, etwa imp_figur. null bedeutet Grundformen.
var figur: Figur.Exemplar
## Eigene Abklingzeit des großen Angriffs, also von Ansturm, Bodenschlag oder
## Zauber. Solange sie läuft, schlägt der Gegner nur Hiebe.
var gross_wartet: float = 0.0

# Werte der Art, beim Erzeugen aus KampfWerte übernommen.
var _tempo: float
var _ankuendigung: float
var _schaden: float
var _rueckstoss_auf_held: float
var _erholung: float
var _angriffsabstand: float
var _gross_abklingzeit: float
var _standfestigkeit: int
var _masse: float
var _taumeln: float
var _hoehe: float
var _hieb_ausholen: float
var _hieb_nachlauf: float
var _hieb_reichweite: float
var _hieb_winkel: float
var _hieb_schaden: float
var _hieb_rueckstoss: float
var _hieb_abklingzeit: float

var _zeit: float = 0.0
var _abklingzeit: float = 0.0
var _angriffs_richtung: Vector3 = Vector3.FORWARD
var _gesprungen: float = 0.0
var _held_getroffen: bool = false
var _hieb_geprueft: bool = false
## Rest von ENTLADEN_DAUER nach einem gewirkten Zauber des Hexers.
var _entladen: float = 0.0
var _rueckstoss: Vector3 = Vector3.ZERO
var _blitz: float = 0.0
var _seite: float = 1.0
## Umlaufrichtung bei der Platzsuche des Hexers, 0 zu Beginn der Suche.
var _suchseite: float = 0.0
var _sperre_gemeldet: bool = false
var _laeuft: bool = false
## Trägt die Grundformen oder die Figur. Sein Maßstab staucht beide.
var _figur: Node3D
var _material: StandardMaterial3D
var _grundfarbe: Color
var _anzeige: MeshInstance3D
var _anzeige_fuellung: MeshInstance3D
var _arme: Array[MeshInstance3D] = []
## Wirken des Zaubers, nur beim Hexer: Kugel und Funken in einer Hülle, die in
## der Welt der Zauberhand folgt, und der Klang dazu.
var _zauber_effekt: Node3D
var _zauberkugel: MeshInstance3D
var _zauber_sog: CPUParticles3D
var _wirken_klang: AudioStreamPlayer
## Knochen der Zauberhand im Skelett der Figur, -1 ohne Figur oder Knochen.
var _zauberhand: int = -1
var _erscheinen_marke: MeshInstance3D
var _balken: Node3D
var _balken_fuellung: MeshInstance3D


func _init(gegner_art: Art, kampf_werte: KampfWerte, kampf_probe: KampfProbe, seite: float) -> void:
	art = gegner_art
	werte = kampf_werte
	probe = kampf_probe
	_seite = seite
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	if art == Art.IMP:
		name = "Imp"
		max_leben = werte.imp_leben
		radius = werte.imp_radius
		_tempo = werte.imp_tempo
		_ankuendigung = werte.imp_ankuendigung
		_schaden = werte.imp_schaden
		_rueckstoss_auf_held = werte.imp_rueckstoss
		_erholung = werte.imp_erholung
		_angriffsabstand = werte.imp_angriffsabstand
		_gross_abklingzeit = werte.imp_abklingzeit
		_standfestigkeit = werte.imp_standfestigkeit
		_masse = werte.imp_masse
		_taumeln = werte.imp_taumeln
		_hoehe = 1.0
		_hieb_ausholen = werte.imp_hieb_ausholen
		_hieb_nachlauf = werte.imp_hieb_nachlauf
		_hieb_reichweite = werte.imp_hieb_reichweite
		_hieb_winkel = werte.imp_hieb_winkel
		_hieb_schaden = werte.imp_hieb_schaden
		_hieb_rueckstoss = werte.imp_hieb_rueckstoss
		_hieb_abklingzeit = werte.imp_hieb_abklingzeit
	elif art == Art.BRECHER:
		name = "Brecher"
		max_leben = werte.brecher_leben
		radius = werte.brecher_radius
		_tempo = werte.brecher_tempo
		_ankuendigung = werte.brecher_ankuendigung
		_schaden = werte.brecher_schaden
		_rueckstoss_auf_held = werte.brecher_rueckstoss
		_erholung = werte.brecher_erholung
		_angriffsabstand = werte.brecher_angriffsabstand
		_gross_abklingzeit = werte.brecher_bodenschlag_abklingzeit
		_standfestigkeit = werte.brecher_standfestigkeit
		_masse = werte.brecher_masse
		_taumeln = werte.brecher_taumeln
		_hoehe = 2.0
		_hieb_ausholen = werte.brecher_hieb_ausholen
		_hieb_nachlauf = werte.brecher_hieb_nachlauf
		_hieb_reichweite = werte.brecher_hieb_reichweite
		_hieb_winkel = werte.brecher_hieb_winkel
		_hieb_schaden = werte.brecher_hieb_schaden
		_hieb_rueckstoss = werte.brecher_hieb_rueckstoss
		_hieb_abklingzeit = werte.brecher_hieb_abklingzeit
	else:
		# Der Hexer hat weder Ansturm noch Bodenschlag: Sein großer Angriff ist
		# der Zauber, die Ankündigung dessen Wirkzeit.
		name = "Hexer"
		max_leben = werte.hexer_leben
		radius = werte.hexer_radius
		_tempo = werte.hexer_tempo
		_ankuendigung = werte.hexer_wirkzeit
		_gross_abklingzeit = werte.hexer_zauber_abklingzeit
		_standfestigkeit = werte.hexer_standfestigkeit
		_masse = werte.hexer_masse
		_taumeln = werte.hexer_taumeln
		_hoehe = 1.7
		_hieb_ausholen = werte.hexer_hieb_ausholen
		_hieb_nachlauf = werte.hexer_hieb_nachlauf
		_hieb_reichweite = werte.hexer_hieb_reichweite
		_hieb_winkel = werte.hexer_hieb_winkel
		_hieb_schaden = werte.hexer_hieb_schaden
		_hieb_rueckstoss = werte.hexer_hieb_rueckstoss
		_hieb_abklingzeit = werte.hexer_hieb_abklingzeit
	leben = max_leben
	_baue_figur()
	_setze_kollision(false)


func _ready() -> void:
	_baue_lebensbalken()
	if art == Art.HEXER:
		_wirken_klang = probe.geraeusche.neuer_spieler("zauber_wirken")
		# Ein Klang, der kürzer ist als die Wirkzeit, beginnt von vorn.
		# stop() löst das nicht aus.
		_wirken_klang.finished.connect(_wirken_klang.play)
		add_child(_wirken_klang)


func ist_aktiv() -> bool:
	return zustand != Zustand.ERSCHEINEN and zustand != Zustand.TOT


## Belegt der Gegner einen Platz der gleichzeitigen Angriffe
## (KampfProbe.angriff_frei())? Der Zauber des Hexers zählt nicht dazu: Er kommt
## aus der Ferne zu den Angriffen der anderen dazu.
func greift_an() -> bool:
	return zustand == Zustand.ANKUENDIGEN or zustand == Zustand.ANGRIFF or zustand == Zustand.HIEB


## Lädt und prüft die Figur einer Art. Liefert null für die Grundformen, bei
## einem Fehler mit Meldung. Die Probe ruft das einmal je Art
## (KampfProbe.figur_der_art()), damit jeder Fehler nur einmal erscheint.
static func lade_figur(gegner_art: Art, kampf_werte: KampfWerte) -> Figur:
	var rollen: Array[String] = rollen_der_art(gegner_art)
	if gegner_art == Art.IMP:
		return Figur.laden(kampf_werte.imp_figur, kampf_werte.imp_figur_groesse, rollen,
				kampf_werte.imp_clips, kampf_werte.imp_clip_tempo, kampf_werte.held_bibliotheken,
				kampf_werte.gegner_ueberblenden, kampf_werte.imp_rollen_ueberblenden, kampf_werte.imp_rollen_weiterspielen,
				true, "des Imps", "Jeder Imp bleibt aus Grundformen.", "imp")
	if gegner_art == Art.HEXER:
		var hexer: Figur = Figur.laden(kampf_werte.hexer_figur, kampf_werte.hexer_figur_groesse, rollen,
				kampf_werte.hexer_clips, kampf_werte.hexer_clip_tempo, kampf_werte.held_bibliotheken,
				kampf_werte.gegner_ueberblenden, kampf_werte.hexer_rollen_ueberblenden, kampf_werte.hexer_rollen_weiterspielen,
				true, "des Hexers", "Jeder Hexer bleibt aus Grundformen.", "hexer")
		if hexer != null:
			var exemplar: Figur.Exemplar = hexer.erzeuge()
			if exemplar.skelett.find_bone(kampf_werte.hexer_zauber_hand) < 0:
				push_error("Knochen '%s' aus KampfWerte.hexer_zauber_hand fehlt der Figur des Hexers: %s. Der Zauber sammelt sich vor dem Hexer statt an der Hand." % [
						kampf_werte.hexer_zauber_hand, kampf_werte.hexer_figur])
			exemplar.knoten.free()
		return hexer
	return Figur.laden(kampf_werte.brecher_figur, kampf_werte.brecher_figur_groesse, rollen,
			kampf_werte.brecher_clips, kampf_werte.brecher_clip_tempo, kampf_werte.held_bibliotheken,
			kampf_werte.gegner_ueberblenden, kampf_werte.brecher_rollen_ueberblenden, kampf_werte.brecher_rollen_weiterspielen,
			true, "des Brechers", "Jeder Brecher bleibt aus Grundformen.", "brecher")


## Leer, wenn die Werte dem Hexer einen Zauber erlauben. Sonst der Grund: Ohne
## Wirkzeit träfe der Zauber ohne Ankündigung, und ohne Platz zwischen
## Fluchtabstand und Reichweite begänne er nie. Die Probe prüft das einmal
## (KampfProbe.hexer_zaubert).
static func pruefe_zauber(kampf_werte: KampfWerte) -> String:
	if not kampf_werte.hexer_wirkzeit > 0.0:
		return "KampfWerte.hexer_wirkzeit muss über 0 liegen, nicht %s." % kampf_werte.hexer_wirkzeit
	if not kampf_werte.hexer_zauber_reichweite > kampf_werte.hexer_fluchtabstand:
		return "KampfWerte.hexer_zauber_reichweite (%s) muss über hexer_fluchtabstand (%s) liegen." % [
				kampf_werte.hexer_zauber_reichweite, kampf_werte.hexer_fluchtabstand]
	return ""


## Alle Rollen der Animation einer Art. Jede braucht einen Clip in den Werten.
## Der Brecher hat keinen Zustand ANGRIFF, sein Schlag fällt am Ende der
## Ankündigung. Der Hexer zaubert, statt anzukündigen, und erholt sich nicht.
## Nach einem gewirkten Zauber zeigt er kurz die Rolle entladen.
static func rollen_der_art(gegner_art: Art) -> Array[String]:
	if gegner_art == Art.IMP:
		return ["stehen", "laufen", "ankuendigen", "angriff", "hieb", "erholen", "treffer", "tod"]
	if gegner_art == Art.HEXER:
		return ["stehen", "laufen", "zaubern", "entladen", "hieb", "treffer", "tod"]
	return ["stehen", "laufen", "ankuendigen", "hieb", "erholen", "treffer", "tod"]


## Der nächste Punkt auf dem Weg von `von` nach `ziel`, Orte am Boden als
## (x, z): `ziel` selbst, wenn keine Säule im geraden Weg steht, sonst die Ecke
## der Säule, über die der Umweg am kürzesten ist. Der Körper hält dabei zur
## Säule seinen Radius und saeulen_abstand. Ecken hinter einer Wand oder in
## einer anderen Säule zählen nicht. Führt an einer Säule keine Ecke vorbei,
## liefert die Suche Vector2.INF und meldet die Säule an den Aufrufer.
static func wegpunkt(von: Vector2, ziel: Vector2, koerper_radius: float, kampf_werte: KampfWerte,
		bei_sperre: Callable = Callable()) -> Vector2:
	var sperre: Vector2 = _sperre(koerper_radius, kampf_werte)
	var punkt: Vector2 = ziel
	# Jede Runde weicht einer weiteren Säule aus, die vor dem Wegpunkt steht.
	for runde in kampf_werte.saeulen.size():
		var im_weg: int = -1
		for nr in kampf_werte.saeulen.size():
			var saeule: Vector2 = kampf_werte.saeulen[nr]
			if _schneidet(_vor_quader(von, saeule, sperre), _vor_quader(punkt, saeule, sperre), saeule, sperre) \
					and (im_weg < 0 or von.distance_squared_to(saeule) < von.distance_squared_to(kampf_werte.saeulen[im_weg])):
				im_weg = nr
		if im_weg < 0:
			break
		var ecke: Vector2 = _ecke_um_saeule(von, punkt, im_weg, koerper_radius, kampf_werte)
		if ecke == Vector2.INF:
			if bei_sperre.is_valid():
				bei_sperre.call(kampf_werte.saeulen[im_weg])
			return Vector2.INF
		punkt = ecke
	return punkt


## Halbe Kantenlänge des Quaders um eine Säule, den die Mitte eines Körpers
## meidet: die Säule, sein Radius und der halbe saeulen_abstand. Die Ecken für
## den Umweg liegen um den ganzen saeulen_abstand außen und damit frei davor.
static func _sperre(koerper_radius: float, kampf_werte: KampfWerte) -> Vector2:
	return Vector2.ONE * (kampf_werte.saeulen_groesse * 0.5 + koerper_radius + kampf_werte.saeulen_abstand * 0.5)


static func _arena_grenze(koerper_radius: float, kampf_werte: KampfWerte) -> Vector2:
	return Vector2(kampf_werte.arena_breite, kampf_werte.arena_tiefe) * 0.5 - Vector2.ONE * koerper_radius


## Die Ecke um die Säule `nr`, über die der Weg von `von` nach `ziel` am
## kürzesten ist. Vector2.INF, wenn keine begehbare Ecke zum Ziel führt.
static func _ecke_um_saeule(von: Vector2, ziel: Vector2, nr: int, koerper_radius: float, kampf_werte: KampfWerte) -> Vector2:
	var saeule: Vector2 = kampf_werte.saeulen[nr]
	var sperre: Vector2 = _sperre(koerper_radius, kampf_werte)
	var aussen: float = sperre.x + kampf_werte.saeulen_abstand * 0.5
	var start: Vector2 = _vor_quader(von, saeule, sperre)
	var ende: Vector2 = _vor_quader(ziel, saeule, sperre)
	var grenze: Vector2 = _arena_grenze(koerper_radius, kampf_werte)
	# Die Ecken im Umlauf: Nachbarn in der Liste sind Nachbarn an der Säule.
	var ecken: Array[Vector2] = []
	var begehbar: Array[bool] = []
	# Der kürzeste Weg von jeder Ecke zum Ziel, INF ohne Weg.
	var rest: Array[float] = []
	for vorzeichen: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]:
		var ecke: Vector2 = saeule + vorzeichen * aussen
		var frei: bool = absf(ecke.x) <= grenze.x and absf(ecke.y) <= grenze.y
		for andere: Vector2 in kampf_werte.saeulen:
			frei = frei and (andere == saeule or _vor_quader(ecke, andere, sperre) == ecke)
		ecken.append(ecke)
		begehbar.append(frei)
		rest.append(ecke.distance_to(ende) if frei and not _schneidet(ecke, ende, saeule, sperre) else INF)
	# Von Ecke zu Ecke an der Säule entlang. Nach drei Runden kennt jede Ecke
	# ihren kürzesten Weg, auch den über drei andere.
	for runde in 3:
		for ecke_nr in 4:
			for nachbar: int in [(ecke_nr + 1) % 4, (ecke_nr + 3) % 4]:
				if begehbar[ecke_nr] and begehbar[nachbar]:
					rest[ecke_nr] = minf(rest[ecke_nr], ecken[ecke_nr].distance_to(ecken[nachbar]) + rest[nachbar])
	var beste := Vector2.INF
	var kuerzester: float = INF
	for ecke_nr in 4:
		if not begehbar[ecke_nr] or von.distance_to(ecken[ecke_nr]) <= ECKE_ERREICHT or _schneidet(start, ecken[ecke_nr], saeule, sperre):
			continue
		var weg: float = start.distance_to(ecken[ecke_nr]) + rest[ecke_nr]
		if weg < kuerzester:
			kuerzester = weg
			beste = ecken[ecke_nr]
	return beste


## Schneidet die Strecke von `a` nach `b` das Innere des Quaders um `mitte`
## mit den halben Kantenlängen `halb`? Berühren zählt nicht.
static func _schneidet(a: Vector2, b: Vector2, mitte: Vector2, halb: Vector2) -> bool:
	var ein: float = 0.0
	var aus: float = 1.0
	for achse in 2:
		var unten: float = mitte[achse] - halb[achse] + QUADER_RAND
		var oben: float = mitte[achse] + halb[achse] - QUADER_RAND
		var strecke: float = b[achse] - a[achse]
		if is_zero_approx(strecke):
			if a[achse] <= unten or a[achse] >= oben:
				return false
			continue
		var erster: float = (unten - a[achse]) / strecke
		var zweiter: float = (oben - a[achse]) / strecke
		ein = maxf(ein, minf(erster, zweiter))
		aus = minf(aus, maxf(erster, zweiter))
	return ein < aus


## `punkt`, wenn er außerhalb des Quaders liegt, sonst der nächste Punkt auf
## dessen Rand. So findet auch ein Körper, der an der Säule lehnt, einen Weg.
static func _vor_quader(punkt: Vector2, mitte: Vector2, halb: Vector2) -> Vector2:
	var versatz: Vector2 = punkt - mitte
	var tiefe: Vector2 = halb - versatz.abs()
	if tiefe.x <= 0.0 or tiefe.y <= 0.0:
		return punkt
	if tiefe.x < tiefe.y:
		return Vector2(mitte.x + halb.x * (1.0 if versatz.x >= 0.0 else -1.0), punkt.y)
	return Vector2(punkt.x, mitte.y + halb.y * (1.0 if versatz.y >= 0.0 else -1.0))


## Die Rolle der Animation, allein aus dem Zustand und, beim Jagen, ob sich
## der Gegner bewegt und ob ein Hexer eben gezaubert hat. Gilt auch ohne Figur.
func rolle() -> String:
	match zustand:
		Zustand.ANKUENDIGEN:
			return "ankuendigen"
		Zustand.ANGRIFF:
			return "angriff"
		Zustand.ZAUBERN:
			return "zaubern"
		Zustand.HIEB:
			return "hieb"
		Zustand.ERHOLEN:
			return "erholen"
		Zustand.TAUMELN:
			return "treffer"
		Zustand.TOT:
			return "tod"
	if _laeuft:
		return "laufen"
	return "entladen" if _entladen > 0.0 else "stehen"


## Überspringt die Ankündigung des Erscheinens, etwa für Tests.
func sofort_erscheinen() -> void:
	_erscheinen()


func nimm_treffer(schaden: float, richtung: Vector3, rueckstoss: float, wucht: int) -> void:
	if not ist_aktiv():
		return
	if zustand == Zustand.ZAUBERN:
		probe.zeige_verpuffen(_zauber_effekt.global_position, ZAUBER_FARBE)
		probe.geraeusche.spiele("zauber_abbruch")
	leben -= schaden
	_blitz = werte.blitz_dauer
	_rueckstoss = richtung * rueckstoss / _masse
	_figur.scale = Vector3(1.25, 0.8, 1.25)
	if leben <= 0.0:
		_sterben()
		return
	# Den Zauber des Hexers bricht jeder Treffer ab, gleich mit welcher Wucht.
	if wucht >= _standfestigkeit or zustand == Zustand.ZAUBERN:
		if zustand == Zustand.ERHOLEN:
			gross_wartet = _gross_abklingzeit
		elif zustand == Zustand.HIEB and _hieb_geprueft:
			_abklingzeit = _hieb_abklingzeit
		_anzeige_aus()
		zustand = Zustand.TAUMELN
		_zeit = 0.0


func _physics_process(delta: float) -> void:
	_zeit += delta
	_blitz = maxf(0.0, _blitz - delta)
	_abklingzeit = maxf(0.0, _abklingzeit - delta)
	gross_wartet = maxf(0.0, gross_wartet - delta)
	_entladen = maxf(0.0, _entladen - delta)
	_aktualisiere_aussehen(delta)
	if zustand == Zustand.ERSCHEINEN:
		_erscheinen_marke.scale = Vector3.ONE * (0.6 + 0.4 * sin(_zeit * 18.0))
		if _zeit >= werte.erscheinen_ankuendigung:
			_erscheinen()
		_spiele_rolle()
		return
	if zustand == Zustand.TOT:
		_spiele_rolle()
		_figur.scale = Vector3.ONE * maxf(0.01, 1.0 - _zeit / ENTFERNEN_NACH)
		if _zeit >= ENTFERNEN_NACH:
			queue_free()
		return

	var held: Held = probe.held
	var zum_held: Vector3 = held.position - position
	zum_held.y = 0.0
	var abstand: float = zum_held.length()
	var richtung: Vector3 = zum_held / abstand if abstand > 0.01 else -global_basis.z
	var bewegung := Vector3.ZERO

	match zustand:
		Zustand.JAGEN:
			bewegung = _halte_abstand(richtung, abstand, held) if art == Art.HEXER else _jagen(richtung, abstand, held)
		Zustand.ANKUENDIGEN:
			_ankuendigen_fortsetzen()
		Zustand.ANGRIFF:
			bewegung = _sprung_fortsetzen(delta, held)
		Zustand.ZAUBERN:
			_zaubern_fortsetzen(richtung, abstand, held)
		Zustand.HIEB:
			_hieb_fortsetzen(held)
		Zustand.ERHOLEN:
			for arm in _arme:
				arm.position.y = lerpf(arm.position.y, 1.0, 0.08)
			if _zeit >= _erholung:
				zustand = Zustand.JAGEN
				# Die Pause sperrt nur den nächsten großen Angriff, ein Hieb folgt sofort.
				gross_wartet = _gross_abklingzeit
		Zustand.TAUMELN:
			if _zeit >= _taumeln:
				zustand = Zustand.JAGEN

	velocity = bewegung + _rueckstoss
	_rueckstoss = _rueckstoss.lerp(Vector3.ZERO, minf(1.0, 8.0 * delta))
	move_and_slide()
	var tempo: Vector3 = get_real_velocity()
	_laeuft = Vector2(tempo.x, tempo.z).length() > LAUFANIMATION_MIN_TEMPO
	# Das Entladen endet, sobald der Hexer läuft, getroffen wird oder zuschlägt.
	# So beginnt der Clip nie ein zweites Mal ohne Zauber.
	if zustand != Zustand.JAGEN or _laeuft:
		_entladen = 0.0
	position.y = 0.0
	_spiele_rolle()


func _spiele_rolle() -> void:
	if figur != null:
		figur.spiele(rolle())


func _jagen(richtung: Vector3, abstand: float, held: Held) -> Vector3:
	if held.zustand == Held.Zustand.TOT:
		return Vector3.ZERO
	# Steht eine Säule im Weg, führt die Laufrichtung um sie herum.
	var lauf: Vector3 = _richtung_nach(held.position)
	var umweg: bool = not lauf.is_equal_approx(richtung)
	_drehe_zu(lauf if umweg else richtung)
	# Der große Angriff hat eine eigene Abklingzeit. Der Imp stürmt zudem nur
	# aus der Ferne an.
	var ansturm_zone: bool = art == Art.IMP and abstand >= werte.imp_ansturm_ab
	var gross: bool = abstand <= _angriffsabstand and gross_wartet <= 0.0 and (ansturm_zone or art == Art.BRECHER)
	var hieb: bool = abstand <= _hieb_reichweite + werte.held_radius
	if (gross or hieb) and _abklingzeit <= 0.0 and probe.angriff_frei():
		if gross:
			_ankuendigen_beginnen(richtung)
		else:
			_hieb_beginnen(richtung)
		return Vector3.ZERO
	var bewegung := Vector3.ZERO
	# Hiebabstand. Nur der Imp in der Zone des Ansturms hält Abstand.
	var wunschabstand: float = _hieb_reichweite + werte.held_radius - HIEB_NAEHER
	if ansturm_zone:
		wunschabstand = _angriffsabstand * 0.8
	if abstand > wunschabstand or (ansturm_zone and umweg):
		bewegung = lauf * _tempo
	elif ansturm_zone:
		# Kreisen, bis ein Angriff frei ist. Das verteilt die Imps um den Helden.
		# In Hiebnähe bleibt der Imp stehen. Vor einer Säule kreist er andersherum.
		var quer := Vector3(-richtung.z, 0.0, richtung.x)
		if not _weg_frei(position + quer * _seite * VORAUS):
			_seite = -_seite
		bewegung = quer * _seite * _tempo * 0.5
	bewegung += _abstand_zu_anderen() * _tempo
	return bewegung.limit_length(_tempo)


## Der Hexer jagt nicht: Näher als hexer_fluchtabstand weicht er vor dem Helden
## zurück, weiter als hexer_zauber_reichweite rückt er nach, dazwischen zaubert
## er, wenn er den Helden sieht. Sieht er ihn nicht, sucht er einen Platz mit
## freier Sicht. Erreicht ihn der Held trotzdem, schlägt er einen Hieb.
func _halte_abstand(richtung: Vector3, abstand: float, held: Held) -> Vector3:
	if held.zustand == Held.Zustand.TOT:
		return Vector3.ZERO
	if abstand <= _hieb_reichweite + werte.held_radius and _abklingzeit <= 0.0 and probe.angriff_frei():
		_hieb_beginnen(richtung)
		return Vector3.ZERO
	var lauf := Vector3.ZERO
	if abstand < werte.hexer_fluchtabstand:
		_suchseite = 0.0
		lauf = _richtung_nach(_fluchtziel(-richtung, werte.hexer_fluchtabstand - abstand + VORAUS))
	elif abstand > werte.hexer_zauber_reichweite:
		_suchseite = 0.0
		lauf = _richtung_nach(held.position)
	elif not _hindernis_zum(held).is_empty():
		# Platzsuche: um das Hindernis herum, bis er den Helden sieht, aber nicht
		# näher heran als bis kurz vor den Fluchtabstand.
		lauf = _richtung_nach(held.position)
		if abstand < werte.hexer_fluchtabstand + SICHT_PUFFER and lauf != Vector3.ZERO:
			var quer := Vector3(-richtung.z, 0.0, richtung.x)
			if _suchseite == 0.0:
				_suchseite = -1.0 if quer.dot(lauf) < 0.0 else 1.0
			var voraus: Vector3 = position + quer * _suchseite * VORAUS
			var grenze: Vector2 = _arena_grenze(radius, werte)
			if absf(voraus.x) > grenze.x or absf(voraus.z) > grenze.y:
				_suchseite = -_suchseite
			lauf = _richtung_nach(position + quer * _suchseite * VORAUS)
	else:
		_suchseite = 0.0
		if gross_wartet <= 0.0 and probe.hexer_zaubert:
			_zauber_beginnen(richtung, abstand, held)
			return Vector3.ZERO
	# Er blickt dorthin, wohin er läuft, im Stehen zum Helden.
	_drehe_zu(richtung if lauf == Vector3.ZERO else lauf)
	var bewegung: Vector3 = lauf * _tempo + _abstand_zu_anderen() * _tempo
	return bewegung.limit_length(_tempo)


## Liegt das Fluchtziel in einer Säule, führt der Umweg zu ihrer fernen Seite.
func _fluchtziel(flucht: Vector3, weite: float) -> Vector3:
	var ziel: Vector3 = position + flucht * weite
	var sperre: Vector2 = _sperre(radius, werte)
	for saeule: Vector2 in werte.saeulen:
		var versatz := Vector2(ziel.x, ziel.z) - saeule
		if absf(versatz.x) < sperre.x and absf(versatz.y) < sperre.y:
			var bis_x: float = (signf(flucht.x) * sperre.x - versatz.x) / flucht.x if flucht.x != 0.0 else INF
			var bis_z: float = (signf(flucht.z) * sperre.y - versatz.y) / flucht.z if flucht.z != 0.0 else INF
			ziel += flucht * (minf(bis_x, bis_z) + QUADER_RAND)
	return ziel


## Laufrichtung zum Ziel, um Säulen herum (wegpunkt()). Null am Ziel oder bei gesperrtem Weg.
func _richtung_nach(ziel: Vector3) -> Vector3:
	var punkt: Vector2 = wegpunkt(Vector2(position.x, position.z), Vector2(ziel.x, ziel.z), radius, werte, _melde_sperre)
	if punkt == Vector2.INF:
		return Vector3.ZERO
	var weg := Vector3(punkt.x - position.x, 0.0, punkt.y - position.z)
	return weg.normalized() if weg.length() > 0.01 else Vector3.ZERO


func _melde_sperre(saeule: Vector2) -> void:
	if not _sperre_gemeldet:
		_sperre_gemeldet = true
		push_error("Kein begehbarer Umweg an Säule %s (saeulen_abstand %s, Radius %s)." % [saeule, werte.saeulen_abstand, radius])


## Führt der gerade Weg zum Ziel an allen Säulen vorbei?
func _weg_frei(ziel: Vector3) -> bool:
	var ort := Vector2(ziel.x, ziel.z)
	return wegpunkt(Vector2(position.x, position.z), ort, radius, werte) == ort


## Wo sich der Zauber sammelt und der Strahl beginnt: vor der Zauberhand der
## Figur, sonst vor dem Hexer.
func _zauber_ort() -> Vector3:
	if _zauberhand < 0:
		return global_transform * Vector3(0.0, ZAUBER_HOEHE, -0.6)
	var hand: Transform3D = figur.skelett.global_transform * figur.skelett.get_bone_global_pose(_zauberhand)
	return hand.origin + hand.basis.y.normalized() * KUGEL_VOR_DER_HAND


## Was der Welt zwischen Hexer und Held steht, in der Höhe des Zaubers: Wand,
## Säule oder geschlossenes Tor. Leer bei freier Sicht.
func _hindernis_zum(held: Held) -> Dictionary:
	var hoehe := Vector3(0.0, ZAUBER_HOEHE, 0.0)
	var abfrage := PhysicsRayQueryParameters3D.create(position + hoehe, held.position + hoehe, Held.EBENE_WELT)
	return get_world_3d().direct_space_state.intersect_ray(abfrage)


func _zauber_beginnen(richtung: Vector3, abstand: float, held: Held) -> void:
	zustand = Zustand.ZAUBERN
	_zeit = 0.0
	_anzeige.visible = true
	_anzeige_fuellung.visible = true
	_zauber_effekt.visible = true
	_zauber_sog.restart()
	_wirken_klang.play()
	_zaubern_fortsetzen(richtung, abstand, held)


## Der Zauber braucht seine Wirkzeit: Der Hexer steht und blickt zum Helden,
## die Linie am Boden wächst von ihm zum Helden, an seiner Hand wächst eine
## Kugel. Am Ende der Wirkzeit trifft der Zauber, wenn kein Hindernis der Welt
## dazwischen steht. Sonst endet er dort, und die Linie reicht schon vorher
## nur so weit.
func _zaubern_fortsetzen(richtung: Vector3, abstand: float, held: Held) -> void:
	if held.zustand == Held.Zustand.TOT:
		_anzeige_aus()
		zustand = Zustand.JAGEN
		return
	look_at(position + richtung, Vector3.UP)
	var hoehe := Vector3(0.0, ZAUBER_HOEHE, 0.0)
	var hindernis: Dictionary = _hindernis_zum(held)
	var weite: float = abstand
	if not hindernis.is_empty():
		var ort: Vector3 = hindernis["position"]
		weite = Vector2(ort.x - position.x, ort.z - position.z).length()
	var fortschritt: float = clampf(_zeit / _ankuendigung, 0.0, 1.0)
	_anzeige.scale.z = maxf(0.01, weite)
	_anzeige.position.z = -weite * 0.5
	_anzeige_fuellung.scale.z = maxf(0.01, weite * fortschritt)
	_anzeige_fuellung.position.z = -weite * fortschritt * 0.5
	_zauber_effekt.global_position = _zauber_ort()
	_zauberkugel.scale = Vector3.ONE * lerpf(0.3, 1.0, fortschritt)
	_wirken_klang.pitch_scale = lerpf(WIRKEN_TON_VON, WIRKEN_TON_BIS, fortschritt)
	if fortschritt < 1.0:
		return
	_anzeige_aus()
	zustand = Zustand.JAGEN
	gross_wartet = _gross_abklingzeit
	_entladen = ENTLADEN_DAUER
	var ziel: Vector3 = position + hoehe + richtung * weite
	probe.zeige_strahl(_zauber_effekt.global_position, ziel, ZAUBER_FARBE)
	probe.geraeusche.spiele("zauber_entladen")
	if hindernis.is_empty():
		probe.zeige_einschlag(ziel, ZAUBER_FARBE)
		held.nimm_schaden(werte.hexer_zauber_schaden, position, werte.hexer_zauber_rueckstoss)
	else:
		var normale: Vector3 = hindernis["normal"]
		probe.zeige_abprall(ziel, normale, ZAUBER_FARBE)


func _abstand_zu_anderen() -> Vector3:
	var weg := Vector3.ZERO
	for anderer: Gegner in probe.gegner:
		if anderer == self or not anderer.ist_aktiv():
			continue
		var abstand_vektor: Vector3 = position - anderer.position
		abstand_vektor.y = 0.0
		var abstand: float = abstand_vektor.length()
		var mindestabstand: float = radius + anderer.radius + 0.4
		if abstand > 0.01 and abstand < mindestabstand:
			weg += abstand_vektor / abstand * (1.0 - abstand / mindestabstand)
	return weg


func _ankuendigen_beginnen(richtung: Vector3) -> void:
	zustand = Zustand.ANKUENDIGEN
	_zeit = 0.0
	_angriffs_richtung = richtung
	look_at(position + richtung, Vector3.UP)
	_anzeige.visible = true
	_anzeige_fuellung.visible = true
	_ankuendigen_fortsetzen()
	probe.geraeusche.spiele("ankuendigung", 1.45 if art == Art.IMP else 0.7)


func _ankuendigen_fortsetzen() -> void:
	var fortschritt: float = clampf(_zeit / _ankuendigung, 0.0, 1.0)
	if art == Art.IMP:
		var laenge: float = werte.imp_sprung_weite + radius
		_anzeige_fuellung.scale.z = maxf(0.01, fortschritt)
		_anzeige_fuellung.position.z = -laenge * fortschritt * 0.5
		_figur.scale.y = lerpf(1.0, 0.7, fortschritt)
	else:
		_anzeige_fuellung.scale = Vector3(maxf(0.01, fortschritt), 1.0, maxf(0.01, fortschritt))
		for arm in _arme:
			arm.position.y = lerpf(1.0, 2.3, ease(fortschritt, 0.5))
	if fortschritt < 1.0:
		return
	_anzeige_aus()
	_zeit = 0.0
	if art == Art.IMP:
		zustand = Zustand.ANGRIFF
		_gesprungen = 0.0
		_held_getroffen = false
		probe.geraeusche.spiele("schlag", 1.35)
	else:
		_bodenschlag()


func _sprung_fortsetzen(delta: float, held: Held) -> Vector3:
	_gesprungen += werte.imp_sprung_tempo * delta
	var abstand: float = Vector2(held.position.x - position.x, held.position.z - position.z).length()
	if not _held_getroffen and abstand <= radius + werte.held_radius + 0.15:
		_held_getroffen = held.nimm_schaden(_schaden, position, _rueckstoss_auf_held)
	# Ende nach voller Weite oder wenn eine Wand oder ein Körper bremst.
	var gebremst: bool = _zeit > 0.05 and get_real_velocity().length() < werte.imp_sprung_tempo * 0.3
	if _gesprungen >= werte.imp_sprung_weite or gebremst:
		zustand = Zustand.ERHOLEN
		_zeit = 0.0
		return Vector3.ZERO
	return _angriffs_richtung * werte.imp_sprung_tempo


## Der Hieb: Die Richtung steht ab dem Beginn fest, der Gegner steht still.
func _hieb_beginnen(richtung: Vector3) -> void:
	zustand = Zustand.HIEB
	_zeit = 0.0
	_hieb_geprueft = false
	_angriffs_richtung = richtung
	look_at(position + richtung, Vector3.UP)


## Nach dem Ausholen eine Prüfung, ob der Held im Bogen steht, dann der Nachlauf.
func _hieb_fortsetzen(held: Held) -> void:
	if not _hieb_geprueft and _zeit >= _hieb_ausholen:
		_hieb_geprueft = true
		if KampfProbe.im_bogen(position, _angriffs_richtung, _hieb_reichweite, _hieb_winkel, held.position, werte.held_radius):
			held.nimm_schaden(_hieb_schaden * werte.held_hieb_schaden_faktor, position, _hieb_rueckstoss, false)
	if figur == null:
		# Der Körper weicht im Ausholen zurück und stößt im Treffermoment vor.
		if _hieb_geprueft:
			_figur.position.z = lerpf(-HIEB_BEWEGUNG, 0.0, clampf((_zeit - _hieb_ausholen) / _hieb_nachlauf, 0.0, 1.0))
		else:
			_figur.position.z = lerpf(0.0, HIEB_BEWEGUNG, clampf(_zeit / _hieb_ausholen, 0.0, 1.0))
	if _zeit >= _hieb_ausholen + _hieb_nachlauf:
		_anzeige_aus()
		zustand = Zustand.JAGEN
		_abklingzeit = _hieb_abklingzeit


func _bodenschlag() -> void:
	var mitte: Vector3 = position - global_basis.z * werte.brecher_schlag_vorne
	mitte.y = 0.0
	var held: Held = probe.held
	var abstand: float = Vector2(held.position.x - mitte.x, held.position.z - mitte.z).length()
	if abstand <= werte.brecher_schlag_radius + werte.held_radius * 0.5:
		held.nimm_schaden(_schaden, mitte, _rueckstoss_auf_held)
	for arm in _arme:
		arm.position.y = 0.45
	probe.zeige_ring(mitte, werte.brecher_schlag_radius, Color(1.0, 0.45, 0.1, 0.8))
	probe.wackeln(werte.wackeln_bodenschlag)
	probe.geraeusche.spiele("schwer", 0.55, 2.0)
	zustand = Zustand.ERHOLEN


func _erscheinen() -> void:
	zustand = Zustand.JAGEN
	_zeit = 0.0
	_abklingzeit = 0.6
	_figur.visible = true
	_erscheinen_marke.visible = false
	_setze_kollision(true)


func _sterben() -> void:
	zustand = Zustand.TOT
	_zeit = 0.0
	_anzeige_aus()
	_balken.visible = false
	_setze_kollision(false)
	probe.splitter(position + Vector3(0.0, _hoehe * 0.5, 0.0), _grundfarbe)
	besiegt.emit(self)


func _setze_kollision(an: bool) -> void:
	collision_layer = Held.EBENE_GEGNER if an else 0
	collision_mask = (Held.EBENE_WELT | Held.EBENE_HELD | Held.EBENE_GEGNER) if an else Held.EBENE_WELT


## Nimmt zurück, was einen Angriff zeigt: Marke am Boden, Kauern, die Bewegung
## des Hiebs und das Wirken des Zaubers.
func _anzeige_aus() -> void:
	_anzeige.visible = false
	_anzeige_fuellung.visible = false
	if _zauber_effekt != null:
		_zauber_effekt.visible = false
		_zauber_sog.emitting = false
	if _wirken_klang != null:
		_wirken_klang.stop()
	_figur.scale.y = 1.0
	_figur.position.z = 0.0


func _drehe_zu(richtung: Vector3) -> void:
	var ziel: float = atan2(-richtung.x, -richtung.z)
	rotation.y = lerp_angle(rotation.y, ziel, 0.2)


func _aktualisiere_aussehen(delta: float) -> void:
	if figur != null:
		figur.faerbe(Color.WHITE if _blitz > 0.0 else Color(1.0, 1.0, 1.0, 0.0))
	elif _blitz > 0.0:
		_material.albedo_color = Color.WHITE
		_material.emission = Color.WHITE
	else:
		_material.albedo_color = _grundfarbe
		_material.emission = Color.BLACK
	var kauert: bool = art == Art.IMP and zustand == Zustand.ANKUENDIGEN
	if zustand != Zustand.TOT and not kauert:
		_figur.scale = _figur.scale.lerp(Vector3.ONE, minf(1.0, 12.0 * delta))
	if _balken != null:
		var anteil: float = clampf(leben / max_leben, 0.0, 1.0)
		_balken.visible = ist_aktiv() and anteil < 1.0
		_balken.global_position = global_position + Vector3(0.0, _hoehe + 0.6, 0.0)
		_balken_fuellung.scale.x = maxf(0.01, anteil)
		_balken_fuellung.position.x = -(1.0 - anteil) * 0.5


func _baue_figur() -> void:
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = radius
	kapsel.height = maxf(_hoehe, radius * 2.0)
	form.shape = kapsel
	form.position.y = kapsel.height * 0.5
	add_child(form)

	_figur = Node3D.new()
	_figur.visible = false
	add_child(_figur)
	_grundfarbe = Color(0.55, 0.12, 0.08)
	if art == Art.BRECHER:
		_grundfarbe = Color(0.3, 0.22, 0.32)
	elif art == Art.HEXER:
		_grundfarbe = Color(0.16, 0.45, 0.3)
	var vorlage: Figur = probe.figur_der_art(art)
	if vorlage != null:
		figur = vorlage.erzeuge()
		# Die Figur blickt nach +Z, der Gegner nach -Z.
		figur.knoten.rotation_degrees.y = 180.0
		_figur.add_child(figur.knoten)
	else:
		_baue_grundformen()
	if art == Art.HEXER:
		# Ein fehlender Knochen ist schon gemeldet (lade_figur()).
		_zauberhand = figur.skelett.find_bone(werte.hexer_zauber_hand) if figur != null else -1
		_baue_zauber_effekt()

	# Imp rot, Brecher orange, Hexer grün: Alle heben sich vom grauen Boden ab,
	# der Hexer auch vom violetten Kreis der Einsätze.
	var anzeige_farbe := Color(1.0, 0.12, 0.05, 0.28) if art == Art.IMP else Color(1.0, 0.45, 0.0, 0.25)
	var fuellung_farbe := Color(1.0, 0.25, 0.1, 0.6) if art == Art.IMP else Color(1.0, 0.6, 0.1, 0.55)
	if art == Art.HEXER:
		# Eine Linie von 1 m, die _zaubern_fortsetzen() bis zum Helden streckt.
		_anzeige = _bodenflaeche(PlaneMesh.new(), Color(ZAUBER_FARBE, 0.22))
		(_anzeige.mesh as PlaneMesh).size = Vector2(ZAUBER_BREITE, 1.0)
		_anzeige.position.y = 0.03
		_anzeige_fuellung = _bodenflaeche(PlaneMesh.new(), Color(ZAUBER_FARBE, 0.6))
		(_anzeige_fuellung.mesh as PlaneMesh).size = Vector2(ZAUBER_BREITE, 1.0)
		_anzeige_fuellung.position.y = 0.04
	elif art == Art.IMP:
		var laenge: float = werte.imp_sprung_weite + radius
		var breite: float = radius * 2.0 + 0.3
		_anzeige = _bodenflaeche(PlaneMesh.new(), anzeige_farbe)
		(_anzeige.mesh as PlaneMesh).size = Vector2(breite, laenge)
		_anzeige.position = Vector3(0.0, 0.03, -laenge * 0.5)
		_anzeige_fuellung = _bodenflaeche(PlaneMesh.new(), fuellung_farbe)
		(_anzeige_fuellung.mesh as PlaneMesh).size = Vector2(breite, laenge)
		_anzeige_fuellung.position = Vector3(0.0, 0.04, 0.0)
	else:
		var kreis := CylinderMesh.new()
		kreis.top_radius = werte.brecher_schlag_radius
		kreis.bottom_radius = werte.brecher_schlag_radius
		kreis.height = 0.02
		kreis.radial_segments = 48
		_anzeige = _bodenflaeche(kreis, anzeige_farbe)
		_anzeige.position = Vector3(0.0, 0.03, -werte.brecher_schlag_vorne)
		_anzeige_fuellung = _bodenflaeche(kreis, fuellung_farbe)
		_anzeige_fuellung.position = Vector3(0.0, 0.04, -werte.brecher_schlag_vorne)
	add_child(_anzeige)
	add_child(_anzeige_fuellung)
	_anzeige_aus()

	var marke := CylinderMesh.new()
	marke.top_radius = radius + 0.3
	marke.bottom_radius = radius + 0.3
	marke.height = 0.02
	_erscheinen_marke = _bodenflaeche(marke, Color(0.5, 0.0, 0.0, 0.5))
	_erscheinen_marke.position.y = 0.03
	add_child(_erscheinen_marke)


## Kugel und Funken des Wirkens. _zaubern_fortsetzen() setzt die Hülle an die
## Hand und lässt die Kugel wachsen.
func _baue_zauber_effekt() -> void:
	_zauber_effekt = Node3D.new()
	_zauber_effekt.top_level = true
	add_child(_zauber_effekt)
	_zauberkugel = _kugel(KUGEL_RADIUS, Vector3.ZERO, KampfProbe.leuchtmaterial(ZAUBER_FARBE, 5.0))
	_zauberkugel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_zauber_effekt.add_child(_zauberkugel)
	_zauber_sog = CPUParticles3D.new()
	var netz := BoxMesh.new()
	netz.size = Vector3.ONE * 0.05
	netz.material = KampfProbe.leuchtmaterial(ZAUBER_FARBE, 4.0)
	_zauber_sog.mesh = netz
	_zauber_sog.amount = 10
	_zauber_sog.lifetime = SOG_DAUER
	_zauber_sog.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	_zauber_sog.emission_sphere_radius = SOG_RADIUS
	_zauber_sog.gravity = Vector3.ZERO
	# Aus dem Stand zur Mitte in genau der Lebensdauer: s = a/2 · t².
	_zauber_sog.radial_accel_min = -2.0 * SOG_RADIUS / (SOG_DAUER * SOG_DAUER)
	_zauber_sog.radial_accel_max = _zauber_sog.radial_accel_min
	_zauber_sog.emitting = false
	_zauber_effekt.add_child(_zauber_sog)


## Quader mit leuchtenden Augen, beim Brecher mit zwei Armen, die der Code
## hebt.
func _baue_grundformen() -> void:
	_material = StandardMaterial3D.new()
	_material.emission_enabled = true
	_material.emission_energy_multiplier = 1.2
	_material.roughness = 0.6
	var augen_farbe: Color
	if art == Art.IMP:
		_figur.add_child(_quader(Vector3(0.8, 0.55, 1.0), Vector3(0.0, 0.3, 0.0), _material))
		augen_farbe = Color(1.0, 0.85, 0.2)
		for x: float in [-0.18, 0.18]:
			_figur.add_child(_kugel(0.08, Vector3(x, 0.45, -0.5), KampfProbe.leuchtmaterial(augen_farbe, 4.0)))
	elif art == Art.HEXER:
		_figur.add_child(_quader(Vector3(0.6, 1.3, 0.5), Vector3(0.0, 0.65, 0.0), _material))
		_figur.add_child(_quader(Vector3(0.4, 0.35, 0.4), Vector3(0.0, 1.5, -0.05), _material))
		for x: float in [-0.1, 0.1]:
			_figur.add_child(_kugel(0.05, Vector3(x, 1.55, -0.26), KampfProbe.leuchtmaterial(ZAUBER_FARBE, 4.0)))
	else:
		_figur.add_child(_quader(Vector3(1.3, 1.8, 1.0), Vector3(0.0, 0.9, 0.0), _material))
		_figur.add_child(_quader(Vector3(0.6, 0.45, 0.6), Vector3(0.0, 2.0, -0.1), _material))
		augen_farbe = Color(1.0, 0.4, 0.1)
		for x: float in [-0.14, 0.14]:
			_figur.add_child(_kugel(0.07, Vector3(x, 2.05, -0.42), KampfProbe.leuchtmaterial(augen_farbe, 4.0)))
		for x: float in [-0.9, 0.9]:
			var arm := _quader(Vector3(0.4, 1.2, 0.45), Vector3(x, 1.0, -0.1), _material)
			_figur.add_child(arm)
			_arme.append(arm)
	_material.albedo_color = _grundfarbe


func _baue_lebensbalken() -> void:
	_balken = Node3D.new()
	_balken.top_level = true
	add_child(_balken)
	_balken.global_basis = probe.kamera_ausrichtung()
	var breite: float = 1.6 if art == Art.BRECHER else 1.0
	_balken.scale = Vector3(breite, 1.0, 1.0)
	_balken.add_child(_quader(Vector3(1.0, 0.1, 0.02), Vector3.ZERO, KampfProbe.leuchtmaterial(Color(0.1, 0.05, 0.05), 0.0)))
	_balken_fuellung = _quader(Vector3(1.0, 0.1, 0.02), Vector3(0.0, 0.0, 0.01), KampfProbe.leuchtmaterial(Color(0.9, 0.15, 0.1), 1.0))
	_balken.add_child(_balken_fuellung)
	_balken.visible = false


func _quader(groesse: Vector3, ort: Vector3, material: Material) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	var netz := BoxMesh.new()
	netz.size = groesse
	teil.mesh = netz
	teil.material_override = material
	teil.position = ort
	return teil


func _kugel(kugel_radius: float, ort: Vector3, material: Material) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	var netz := SphereMesh.new()
	netz.radius = kugel_radius
	netz.height = kugel_radius * 2.0
	teil.mesh = netz
	teil.material_override = material
	teil.position = ort
	return teil


func _bodenflaeche(netz: Mesh, farbe: Color) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	teil.mesh = netz
	teil.material_override = KampfProbe.flaechenmaterial(farbe)
	teil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return teil
