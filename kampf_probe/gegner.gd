class_name Gegner
extends CharacterBody3D
## Imp und Brecher jagen den Helden und kündigen ihren großen Angriff am Boden
## an: der Imp den Ansturm mit einer Linie, der Brecher den Bodenschlag mit
## einem Kreis. Die Anzeige füllt sich, bis der Angriff kommt. Aus der Nähe
## schlagen beide Hiebe, ohne Marke am Boden. Der Glutwächter ist ein
## Elitegegner mit den Angriffen des Brechers.
##
## Der Hexer hält Abstand und wirkt aus der Ferne einen Zauber: Eine Linie am
## Boden wächst vom Hexer zum Helden, an ihrem Ende trifft der Zauber. Jeder
## Treffer am Hexer bricht ihn ab. Erreicht ihn der Held, schlägt er Hiebe.
## Er beginnt den Zauber nur mit freier Sicht zum Helden. Beim Wirken wächst
## eine Feuerkugel an seiner Hand. Ein Strahl zeigt am Ende, wo der Zauber
## einschlägt: am Helden oder an einem Hindernis. Ein abgebrochener verpufft.
##
## Stehen Säulen im Weg, laufen alle Gegner über die freien Ecken des Raums.
##
## Aussehen: die Figur der Art aus KampfWerte mit einem Clip je Rolle, sonst
## Grundformen. Welcher Clip spielt, folgt aus dem Zustand (rolle()).

signal besiegt(gegner: Gegner)

## BRECHER heißt im Spiel Höllengolem, der Name im Code ist der alte.
enum Art { IMP, BRECHER, HEXER, GLUTWAECHTER }
enum Zustand { ERSCHEINEN, JAGEN, ANKUENDIGEN, ANGRIFF, ZAUBERN, HIEB, ERHOLEN, TAUMELN, TOT }
enum HexerLaufmodus { RUHEN, FLUCHT, ANNAEHERUNG, PLATZSUCHE }

const ENTFERNEN_NACH: float = 0.3
## So weit innerhalb der Hiebreichweite halten Imp und Glutwächter.
const HIEB_NAEHER: float = 0.1
## Grundformen: So weit weicht der Körper im Ausholen zurück und stößt im
## Treffermoment vor.
const HIEB_BEWEGUNG: float = 0.3
## Shader der Glutrisse des Imps. Seine Instanz-Uniform imp_glut setzt _imp_glut().
const IMP_GLUT: String = "res://kampf_probe/imp_glut.gdshader"
## Helligkeit der Hände und Unterarme beim Bodenschlag relativ zur Ruhe.
const ARMGLUT_FAKTOR: float = 7.0
## Namen der Materialien am Basaltpanzer, die beim Bodenschlag aufglühen.
const ARMGLUT_MATERIALIEN: Array[String] = ["Armglut", "Faustglut"]
## Höhe über dem Boden, in der der Zauber des Hexers fliegt, unter der
## Oberkante der Wände (KampfProbe.WAND_HOEHE): Wände und Säulen halten ihn auf.
const ZAUBER_HOEHE: float = 1.0
const ZAUBER_FARBE := Color(1.0, 0.25, 0.035)
const FEUERKUGEL: Shader = preload("res://kampf_probe/feuerkugel.gdshader")
const GLUTLINIE: Shader = preload("res://kampf_probe/glutlinie.gdshader")
## Breite der Linie am Boden, die den Zauber ankündigt.
const ZAUBER_BREITE: float = 0.3
## Wirken des Zaubers: So groß ist die Kugel an der Hand am Ende der Wirkzeit,
## so weit vor dem Handgelenk sitzt sie, und aus diesem Umkreis stürzen Funken
## in dieser Zeit in sie hinein.
const KUGEL_RADIUS: float = 0.2
const KUGEL_VOR_DER_HAND: float = 0.2
const SOG_RADIUS: float = 0.55
const SOG_DAUER: float = 0.35
## Der Anstieg lässt die Stimme tief und verbraucht über zwei Sekunden
## genau zwei Sekunden der Aufnahme. Danach bleibt Reserve für Trefferstopps.
const WIRKEN_TON_VON: float = 0.94
const WIRKEN_TON_BIS: float = 1.06
const GRUPPE_WIRKEN: StringName = &"hexer_wirken"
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
const AUSWEICHWINKEL: Array[int] = [30, -30, 60, -60, 90, -90, 120, -120, 150, -150, 180]
var art: Art
static var _balkentafeln: Dictionary[Vector2, QuadMesh] = {}
static var _kugelflaeche: QuadMesh
var werte: KampfWerte
var probe: KampfProbe
var zustand: Zustand = Zustand.ERSCHEINEN
var leben: float
var max_leben: float
var radius: float
var weggruppe: int = 0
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
var _zauber_schaden: float
var _hieb_rueckstoss: float
var _hieb_abklingzeit: float

var _zeit: float = 0.0
var _abklingzeit: float = 0.0
var _angriffs_richtung: Vector3 = Vector3.FORWARD
var _gesprungen: float = 0.0
var _held_getroffen: bool = false
var _gefaucht: bool = false
var _hieb_geprueft: bool = false
## Rest von ENTLADEN_DAUER nach einem gewirkten Zauber des Hexers.
var _entladen: float = 0.0
var _rueckstoss: Vector3 = Vector3.ZERO
var _reaktion: Schadenspose
var _haut: Daemonenhaut
var _zerfallen: bool = false
var _warnstufe: int = 0
var _eintritt: bool = false
var _ritual: bool = false
var _seite: float = 1.0
var _hexer_laufmodus: HexerLaufmodus = HexerLaufmodus.RUHEN
var _routenmodus: HexerLaufmodus = HexerLaufmodus.RUHEN
## Umlaufrichtung bei der Platzsuche des Hexers, 0 zu Beginn der Suche.
var _suchseite: float = 0.0
var _wegrunde: int = -1
var _wegenetz: Saeulenweg
var _route := PackedVector2Array()
var _wegindex: int = 0
var _weg_zum_helden: bool = false
var _sperre_gemeldet: bool = false
var _vorausschau := KinematicCollision3D.new()
## Erst zur Seite ausweichen, dann am blockierenden Gegner vorbeilaufen.
var _ausweichziel: Vector3 = Vector3.INF
var _vorbeilaufziel: Vector3 = Vector3.INF
var _ausweichrunde: int = -1
var _laeuft: bool = false
## Trägt die Grundformen oder das Modell mit konstantem Maßstab.
var _figur: Node3D
## Beide Materialien des Imps teilen den Shader, jede Instanz hat ihre eigene Glut.
var _imp_haut: MeshInstance3D
var _imp_glutzeit: float = 0.0
var _material: StandardMaterial3D
var _grundfarbe: Color
var _anzeige: MeshInstance3D
var _anzeige_fuellung: MeshInstance3D
var _arme: Array[MeshInstance3D] = []
## Eigene Materialien je Brecher mit ihrer Leuchtstärke in Ruhe.
var _armglut: Dictionary[StandardMaterial3D, float] = {}
## Wirken des Zaubers, nur beim Hexer: Kugel und Funken in einer Hülle, die in
## der Welt der Zauberhand folgt, und der Klang dazu.
var _zauber_effekt: Node3D
var _zauberkugel: MeshInstance3D
var _feuerschein: OmniLight3D
var _zauber_sog: CPUParticles3D
var _wirken_klang: AudioStreamPlayer3D
## Knochen der Zauberhand im Skelett der Figur, -1 ohne Figur oder Knochen.
var _zauberhand: int = -1
var _erscheinen_marke: MeshInstance3D
var _balken: MeshInstance3D
var _balken_versatz: float = 0.0
var _vorher: float = 1.0
var _nachlauf: float = 0.0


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
	elif art == Art.BRECHER or art == Art.GLUTWAECHTER:
		var elite: bool = art == Art.GLUTWAECHTER
		name = "Glutwächter" if elite else "Höllengolem"
		max_leben = werte.glutwaechter_leben if elite else werte.brecher_leben
		radius = werte.brecher_radius
		_tempo = werte.brecher_tempo
		_ankuendigung = werte.brecher_ankuendigung
		_schaden = werte.glutwaechter_schaden if elite else werte.brecher_schaden
		_rueckstoss_auf_held = werte.brecher_rueckstoss
		_erholung = werte.brecher_erholung
		_angriffsabstand = werte.brecher_angriffsabstand
		_gross_abklingzeit = werte.brecher_bodenschlag_abklingzeit
		_standfestigkeit = werte.brecher_standfestigkeit
		_masse = werte.brecher_masse
		_taumeln = werte.brecher_taumeln
		_hoehe = werte.glutwaechter_hoehe if elite else 2.0
		_hieb_ausholen = werte.brecher_hieb_ausholen
		_hieb_nachlauf = werte.brecher_hieb_nachlauf
		_hieb_reichweite = werte.brecher_hieb_reichweite
		_hieb_winkel = werte.brecher_hieb_winkel
		_hieb_schaden = werte.glutwaechter_hieb_schaden if elite else werte.brecher_hieb_schaden
		_hieb_rueckstoss = werte.brecher_hieb_rueckstoss
		_hieb_abklingzeit = werte.brecher_hieb_abklingzeit
	else:
		# Der Hexer hat weder Ansturm noch Bodenschlag: Sein großer Angriff ist
		# der Zauber, die Ankündigung dessen Wirkzeit.
		name = "Hexer"
		max_leben = werte.hexer_leben
		_zauber_schaden = werte.hexer_zauber_schaden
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
	if figur is BrecherAnimation:
		(figur as BrecherAnimation).richte_ein(self)
	if figur is GlutwaechterAnimation:
		(figur as GlutwaechterAnimation).richte_ein(self)
	if _imp_haut != null:
		(figur as ImpAnimation).richte_ein()
		# Versatz nach Startort, ohne den Zufall des Kampfes zu verbrauchen.
		_imp_glutzeit = position.x * 0.73 + position.z * 1.17
	if art == Art.HEXER:
		if figur is HexerAnimation:
			(figur as HexerAnimation).richte_ein(self)
		# Der Startort steht erst nach der Erzeugung fest.
		_zauber_sog.seed = hash(position)
		_wirken_klang = AudioStreamPlayer3D.new()
		# Ein Klang, der kürzer ist als die Wirkzeit, beginnt von vorn.
		# stop() löst das nicht aus.
		_wirken_klang.finished.connect(_wirken_klang.play)
		add_child(_wirken_klang)
	_haut = Daemonenhaut.new(self)
	if figur != null:
		_reaktion = Schadenspose.new(self)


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
		var bibliotheken: Dictionary[String, String] = kampf_werte.held_bibliotheken.duplicate()
		if not kampf_werte.imp_bibliothek.is_empty():
			bibliotheken["imp"] = kampf_werte.imp_bibliothek
		var imp: Figur = Figur.laden(kampf_werte.imp_figur, kampf_werte.imp_figur_groesse, rollen,
				kampf_werte.imp_clips, kampf_werte.imp_clip_tempo, bibliotheken,
				kampf_werte.gegner_ueberblenden, kampf_werte.imp_rollen_ueberblenden, kampf_werte.imp_rollen_weiterspielen,
				true, "des Imps", "Jeder Imp bleibt aus Grundformen.", "imp")
		if imp != null:
			var exemplar: Figur.Exemplar = imp.erzeuge()
			if _imp_glutnetz(exemplar.skelett) == null:
				push_error("Figur des Imps ohne Netz 'Aschehaut' mit dem Shader %s: %s. Nur Grundclips ohne Glut und eigene Übergänge." % [
						IMP_GLUT, kampf_werte.imp_figur])
			elif not ImpAnimation.passt(exemplar, imp.clips["hieb"]):
				push_error("Skelett oder Hieb in %s passt nicht zu den Übergängen des Imps. Jeder Imp bleibt aus Grundformen." % kampf_werte.imp_figur)
				exemplar.knoten.free()
				return null
			exemplar.knoten.free()
		return imp
	if gegner_art == Art.HEXER:
		var bibliotheken := kampf_werte.held_bibliotheken.duplicate()
		bibliotheken["hexen"] = kampf_werte.hexer_bibliothek
		var hexer: Figur = Figur.laden(kampf_werte.hexer_figur, kampf_werte.hexer_figur_groesse, rollen,
				kampf_werte.hexer_clips, kampf_werte.hexer_clip_tempo, bibliotheken,
				kampf_werte.gegner_ueberblenden, kampf_werte.hexer_rollen_ueberblenden, kampf_werte.hexer_rollen_weiterspielen,
				true, "des Hexers", "Jeder Hexer bleibt aus Grundformen.", "hexer")
		if hexer != null:
			var exemplar: Figur.Exemplar = hexer.erzeuge()
			if not HexerAnimation.passt(exemplar):
				push_error("Skelett oder Zaubergeste in %s passt nicht zu den Übergängen des Hexers. Jeder Hexer bleibt aus Grundformen." % kampf_werte.hexer_figur)
				exemplar.knoten.free()
				return null
			if exemplar.skelett.find_bone(kampf_werte.hexer_zauber_hand) < 0:
				push_error("Knochen '%s' aus KampfWerte.hexer_zauber_hand fehlt der Figur des Hexers: %s. Der Zauber sammelt sich vor dem Hexer statt an der Hand." % [
						kampf_werte.hexer_zauber_hand, kampf_werte.hexer_figur])
			exemplar.knoten.free()
		return hexer
	var elite: bool = gegner_art == Art.GLUTWAECHTER
	var pfad: String = kampf_werte.glutwaechter_figur if elite else kampf_werte.brecher_figur
	var groesse: float = kampf_werte.glutwaechter_figur_groesse if elite else kampf_werte.brecher_figur_groesse
	var clips := kampf_werte.glutwaechter_clips if elite else kampf_werte.brecher_clips
	var tempo := kampf_werte.glutwaechter_clip_tempo if elite else kampf_werte.brecher_clip_tempo
	var blenden := kampf_werte.glutwaechter_rollen_ueberblenden if elite else kampf_werte.brecher_rollen_ueberblenden
	var sammlungen := kampf_werte.held_bibliotheken.duplicate()
	if elite:
		sammlungen["glut"] = kampf_werte.glutwaechter_bibliothek
	else:
		sammlungen["brecher"] = kampf_werte.brecher_bibliothek
		sammlungen["wechsel"] = kampf_werte.brecher_wechsel_bibliothek
		sammlungen["basalt"] = kampf_werte.brecher_schlag_bibliothek
	var brecher: Figur = Figur.laden(pfad, groesse, rollen,
			clips, tempo, sammlungen,
			kampf_werte.gegner_ueberblenden, blenden, kampf_werte.brecher_rollen_weiterspielen,
			true, "des Glutwächters" if elite else "des Höllengolems",
			"Jeder Glutwächter bleibt aus Grundformen." if elite else "Jeder Höllengolem bleibt aus Grundformen.",
			"glutwaechter" if elite else "brecher")
	if brecher != null and elite:
		var exemplar: Figur.Exemplar = brecher.erzeuge()
		var passt := GlutwaechterAnimation.passt(exemplar, clips)
		exemplar.knoten.free()
		if not passt:
			push_error("Skelett, Schwingen oder Schlagclips in %s passen nicht zu den Übergängen des Glutwächters. Jeder Glutwächter bleibt aus Grundformen." % pfad)
			return null
	elif brecher != null:
		if not BrecherAnimation.taumeln_einrichten(brecher):
			return null
		var exemplar: Figur.Exemplar = brecher.erzeuge()
		if not BrecherAnimation.skelett_passt(exemplar.skelett):
			push_error("Skelett in %s passt nicht zu den Übergängen des Höllengolems. Jeder Höllengolem bleibt aus Grundformen." % pfad)
			exemplar.knoten.free()
			return null
		var panzer := exemplar.skelett.get_node_or_null("Basaltpanzer") as MeshInstance3D
		if panzer != null and panzer.mesh == null:
			push_error("Dem Basaltpanzer fehlt das Netz in %s. Die Arme glühen vor dem Bodenschlag nicht auf." %
					kampf_werte.brecher_figur)
		elif panzer != null:
			# Ein Material darf mehrere Flächen tragen, nur fehlen darf keines.
			var gefunden: Array[String] = []
			for i: int in _armglut_flaechen(panzer):
				gefunden.append(panzer.get_active_material(i).resource_name)
			for name_glut: String in ARMGLUT_MATERIALIEN:
				if not name_glut in gefunden:
					push_error("Dem Basaltpanzer fehlt das Material '%s' in %s. Diese Glut steigt vor dem Bodenschlag nicht an." % [
							name_glut, kampf_werte.brecher_figur])
		exemplar.knoten.free()
	return brecher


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
	if gegner_art == Art.BRECHER:
		return ["stehen", "laufen", "ankuendigen", "hieb", "folgehieb", "deckung", "erholen", "treffer", "tod"]
	return ["stehen", "laufen", "ankuendigen", "hieb", "erholen", "treffer", "tod"]


## Einzelne Wegabfrage ohne Szene. Gegner im Spiel teilen das Netz ihres Raums.
static func wegpunkt(von: Vector2, ziel: Vector2, koerper_radius: float, kampf_werte: KampfWerte,
		bei_sperre: Callable = Callable()) -> Vector2:
	return Saeulenweg.new(kampf_werte, koerper_radius).wegpunkt(von, ziel, bei_sperre)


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


## Einmal beim Erscheinen, auch für Verstärkung und Ritualwellen.
func skaliere(faktor: float) -> void:
	max_leben *= faktor
	leben = max_leben
	_schaden *= faktor
	_hieb_schaden *= faktor
	_zauber_schaden *= faktor


func nimm_treffer(schaden: float, richtung: Vector3, rueckstoss: float, wucht: int) -> void:
	if not ist_aktiv():
		return
	if zustand == Zustand.ZAUBERN:
		Daemonenspur.neu(probe, _zauber_effekt.global_position, 0.49).abbrechen(_zeit / _ankuendigung)
		probe.geraeusche.spiele("zauber_abbruch", 1.0, -3.0 if schaden >= leben else 0.0)
	leben -= schaden
	_rueckstoss = richtung * rueckstoss / _masse
	var taumeln := wucht >= _standfestigkeit or zustand == Zustand.ZAUBERN
	var kraft := clampf(0.35 + 0.14 * wucht + 0.54 * schaden / max_leben + 0.024 * rueckstoss, 0.35, 1.0)
	var stoss := richtung.normalized() if not richtung.is_zero_approx() else global_basis.z
	if _reaktion != null:
		_reaktion.treffen(stoss, kraft, taumeln, leben <= 0.0, zustand == Zustand.ANGRIFF)
	if leben > 0.0:
		if figur is GlutwaechterAnimation:
			(figur as GlutwaechterAnimation).fluegelstoss(stoss, kraft)
		_nachlauf = 0.125
		_haut.aufleuchten(kraft, werte.blitz_dauer)
		var ort := _gelenk("Chest") - stoss * radius * 0.48
		if art == Art.BRECHER:
			var schulter := "LeftUpperArm" if stoss.dot(global_basis.x) > 0 else "RightUpperArm"
			ort = ort.lerp(_gelenk(schulter), 0.81) + Vector3.UP * 0.21 - stoss * 0.12
		Daemonenspur.neu(probe, ort, 0.58).treffer(art, kraft, -stoss)
	if leben <= 0.0:
		_sterben()
		return
	if art == Art.HEXER and zustand != Zustand.ZAUBERN:
		probe.geraeusche.spiele("hexer_schmerz")
	# Den Zauber des Hexers bricht jeder Treffer ab, gleich mit welcher Wucht.
	if taumeln:
		_taumeln_beginnen()


## Ein abgewehrter Angriff versetzt auch standfeste Gegner ohne Schaden ins Taumeln.
func pariert() -> void:
	if zustand == Zustand.ANGRIFF:
		gross_wartet = _gross_abklingzeit
	_taumeln_beginnen()


func _taumeln_beginnen() -> void:
	if zustand == Zustand.ERHOLEN:
		gross_wartet = _gross_abklingzeit
	elif zustand == Zustand.HIEB and _hieb_geprueft:
		_abklingzeit = _hieb_abklingzeit
	zustand = Zustand.TAUMELN
	_anzeige_aus()
	_zeit = 0.0


func _physics_process(delta: float) -> void:
	_zeit += delta
	if _reaktion != null:
		_reaktion.vor_dem_mischer(delta)
	_abklingzeit = maxf(0.0, _abklingzeit - delta)
	gross_wartet = maxf(0.0, gross_wartet - delta)
	_entladen = maxf(0.0, _entladen - delta)
	_aktualisiere_aussehen(delta)
	if zustand == Zustand.ERSCHEINEN:
		var anteil := clampf(_zeit / werte.erscheinen_ankuendigung, 0.0, 1.0)
		_erscheinen_marke.set_instance_shader_parameter(&"fortschritt", anteil)
		if not _eintritt and anteil > 0.41:
			_eintritt = true
			probe.geraeusche.akzent("eintritt", position)
			Daemonenspur.neu(probe, position + Vector3.UP * 0.08, 0.57).eintritt(_ritual)
		if _zeit >= werte.erscheinen_ankuendigung:
			_erscheinen()
		_spiele_rolle()
		return
	if zustand == Zustand.TOT:
		_fallen()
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
			if not _armglut.is_empty():
				_setze_armglut(0.0 if _zeit >= _erholung else 1.0 - _zeit / _erholung)
			if _zeit >= _erholung:
				zustand = Zustand.JAGEN
				# Die Pause sperrt nur den nächsten großen Angriff, ein Hieb folgt sofort.
				gross_wartet = _gross_abklingzeit
		Zustand.TAUMELN:
			if _zeit >= _taumeln:
				zustand = Zustand.JAGEN

	if zustand != Zustand.JAGEN:
		_ausweichziel = Vector3.INF
		_vorbeilaufziel = Vector3.INF
	velocity = bewegung + _rueckstoss
	_rueckstoss = _rueckstoss.lerp(Vector3.ZERO, minf(1.0, 8.0 * delta))
	var vorher := position.x
	move_and_slide()
	probe.nach_bewegung(vorher, position.x)
	var tempo: Vector3 = get_real_velocity()
	_laeuft = Vector2(tempo.x, tempo.z).length() > LAUFANIMATION_MIN_TEMPO
	# Ein zurückgeschobener Brecher macht dabei keinen Schritt zum Helden.
	if art == Art.BRECHER and bewegung.is_zero_approx():
		_laeuft = false
	# Das Entladen endet, sobald der Hexer läuft, getroffen wird oder zuschlägt.
	# So beginnt der Clip nie ein zweites Mal ohne Zauber.
	if zustand != Zustand.JAGEN or _laeuft:
		_entladen = 0.0
	position.y = 0.0
	_spiele_rolle()


func _spiele_rolle() -> void:
	if figur != null:
		# Ein beendeter Clip war zu Taktbeginn nicht in der Verarbeitung.
		# Auch in der späteren Gruppe beginnt sein Nachfolger erst im Folgetakt.
		if figur.knoten.process_thread_group == Node.PROCESS_THREAD_GROUP_SUB_THREAD:
			if not figur.animation.is_playing():
				figur.animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			elif figur.animation.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL:
				figur.animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
		figur.spiele(rolle())
		_reaktion.ausklingen()


func _jagen(richtung: Vector3, abstand: float, held: Held) -> Vector3:
	if held.zustand == Held.Zustand.TOT:
		return Vector3.ZERO
	# Der große Angriff hat eine eigene Abklingzeit. Der Imp stürmt zudem nur
	# aus der Ferne an.
	var ansturm_zone: bool = art == Art.IMP and abstand >= werte.imp_ansturm_ab and abstand <= _angriffsabstand \
			and _weg_frei(held.position - richtung * _sprung_trefferabstand())
	var bodenschlag: bool = art == Art.BRECHER or art == Art.GLUTWAECHTER
	var gross: bool = abstand <= _angriffsabstand and gross_wartet <= 0.0 and (ansturm_zone or bodenschlag)
	var hieb: bool = abstand <= _hieb_reichweite + werte.held_radius
	if (gross or hieb) and _abklingzeit <= 0.0 and probe.angriff_frei():
		if gross:
			_ankuendigen_beginnen(richtung)
		else:
			_hieb_beginnen(richtung)
		return Vector3.ZERO
	# In Reichweite wartet der Brecher auf die Freigabe des Angriffs.
	# Auch ein Ausweichschritt um andere Gegner darf ihn jetzt nicht weiterdrücken.
	if art == Art.BRECHER and (gross or hieb):
		_drehe_zu(richtung)
		_ausweichziel = Vector3.INF
		_vorbeilaufziel = Vector3.INF
		return Vector3.ZERO
	# Steht eine Säule im Weg, führt die Laufrichtung um sie herum.
	var lauf: Vector3 = _laufrichtung(held, richtung, abstand)
	var umweg: bool = _wegindex < _route.size() - 1
	_drehe_zu(lauf if umweg else richtung)
	var bewegung := Vector3.ZERO
	# Hiebabstand. Nur der Imp in der Zone des Ansturms hält Abstand.
	var wunschabstand: float = _hieb_reichweite + werte.held_radius - HIEB_NAEHER
	if ansturm_zone:
		wunschabstand = _angriffsabstand * 0.8
	if abstand > wunschabstand or umweg:
		bewegung = lauf * _tempo
	elif ansturm_zone:
		# Kreisen, bis ein Angriff frei ist. Das verteilt die Imps um den Helden.
		# In Hiebnähe bleibt der Imp stehen. Vor einer Säule kreist er andersherum.
		var quer := Vector3(-richtung.z, 0.0, richtung.x)
		if not _weg_frei(position + quer * _seite * VORAUS):
			_seite = -_seite
		if _weg_frei(position + quer * _seite * VORAUS):
			bewegung = quer * _seite * _tempo * 0.5
		else:
			bewegung = lauf * _tempo
	return _laufen_mit_abstand(bewegung)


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
	var deckung: Node3D
	var modus: HexerLaufmodus = HexerLaufmodus.ANNAEHERUNG
	if abstand < werte.hexer_fluchtabstand:
		modus = HexerLaufmodus.FLUCHT
	elif abstand <= werte.hexer_zauber_reichweite:
		deckung = _hindernis_zum(held).get("collider") as Node3D
		if deckung == null:
			modus = HexerLaufmodus.RUHEN
		elif abstand <= werte.hexer_fluchtabstand + SICHT_PUFFER + _hexer_suchschritt():
			modus = HexerLaufmodus.PLATZSUCHE
	if modus != _hexer_laufmodus:
		_hexer_laufmodus = modus
		_suchseite = 0.0
		_ausweichziel = Vector3.INF
		_vorbeilaufziel = Vector3.INF
		_ausweichrunde = -1
	if modus != HexerLaufmodus.RUHEN:
		lauf = _laufrichtung(held, richtung, abstand, deckung)
	elif gross_wartet <= 0.0 and probe.hexer_zaubert:
		_zauber_beginnen(richtung, abstand, held)
		return Vector3.ZERO
	# Er blickt dorthin, wohin er läuft, im Stehen zum Helden.
	_drehe_zu(richtung if lauf == Vector3.ZERO else lauf)
	return _laufen_mit_abstand(lauf * _tempo)


## Zwischen zwei Wegentscheidungen kann der Gegner mehrere Ecken passieren.
func _laufrichtung(held: Held, richtung: Vector3, abstand: float, deckung: Node3D = null) -> Vector3:
	var ort := Vector2(position.x, position.z)
	var heldenort := Vector2(held.position.x, held.position.z)
	var netz: Saeulenweg = probe.saeulenweg(radius)
	var runde: int = probe.wegrunde(weggruppe)
	# Kurzes Ruhen an der Fluchtgrenze lässt die letzte Laufroute gültig.
	if runde != _wegrunde or netz != _wegenetz or _routenmodus != _hexer_laufmodus:
		if netz != _wegenetz:
			_ausweichziel = Vector3.INF
			_vorbeilaufziel = Vector3.INF
			_ausweichrunde = -1
		_wegrunde = runde
		_routenmodus = _hexer_laufmodus
		_wegenetz = netz
		var ziel: Vector2 = heldenort
		if art == Art.HEXER:
			ziel = _hexer_laufziel(ort, ziel, Vector2(richtung.x, richtung.z), abstand, deckung)
		_weg_zum_helden = ziel == heldenort
		_route = netz.route(ort, ziel, _melde_sperre)
		_wegindex = 0
	if _route.is_empty():
		return Vector3.ZERO
	while _wegindex < _route.size() - 1 and ort.distance_to(_route[_wegindex]) < 0.02 \
			and netz.gerade_frei(ort, _route[_wegindex + 1]):
		_wegindex += 1
	var punkt: Vector2 = _route[_wegindex]
	if _weg_zum_helden and _wegindex == _route.size() - 1 and punkt != heldenort \
			and (art != Art.HEXER or abstand >= werte.hexer_fluchtabstand) and netz.gerade_frei(ort, heldenort):
		punkt = heldenort
	var weg := Vector3(punkt.x - position.x, 0.0, punkt.y - position.z)
	var schritt: float = _tempo * get_physics_process_delta_time()
	return weg.limit_length(schritt) / schritt if schritt > 0.0 else Vector3.ZERO


func _hexer_suchschritt() -> float:
	return maxf(VORAUS, _tempo / KampfWerte.WEGPRUEFUNGEN_JE_SEKUNDE)


func _hexer_laufziel(ort: Vector2, held: Vector2, richtung: Vector2, abstand: float, deckung: Node3D) -> Vector2:
	if _hexer_laufmodus == HexerLaufmodus.FLUCHT:
		return _wegenetz.ziel_hinter_saeule(ort, -richtung, werte.hexer_fluchtabstand - abstand + VORAUS)
	if _hexer_laufmodus == HexerLaufmodus.ANNAEHERUNG:
		return held
	# In Deckung nahe am Fluchtabstand sucht der Hexer seitlich freie Sicht.
	var quer := Vector2(-richtung.y, richtung.x)
	if _suchseite == 0.0:
		var mitte := Vector2(deckung.global_position.x, deckung.global_position.z)
		_suchseite = -1.0 if quer.dot(ort - mitte) < 0.0 else 1.0
	# Das nächste Ziel liegt auf dem Kreis um den Helden. Über mehrere
	# Physikschritte würde eine Tangente den Hexer immer weiter hinaustragen.
	var winkel: float = _hexer_suchschritt() / abstand
	var ziel: Vector2 = held - richtung.rotated(-winkel * _suchseite) * abstand
	if ziel != ziel.clamp(-_wegenetz.grenze, _wegenetz.grenze):
		_suchseite = -_suchseite
		ziel = held - richtung.rotated(-winkel * _suchseite) * abstand
	return _wegenetz.ziel_hinter_saeule(ort, ort.direction_to(ziel), ort.distance_to(ziel))


func _melde_sperre(saeule: Vector2) -> void:
	if not _sperre_gemeldet:
		_sperre_gemeldet = true
		push_error("Kein begehbarer Umweg an Säule %s (saeulen_abstand %s, Radius %s)." % [saeule, werte.saeulen_abstand, radius])


## Führt der gerade Weg zum Ziel an allen Säulen vorbei?
func _weg_frei(ziel: Vector3) -> bool:
	return probe.saeulenweg(radius).gerade_frei(Vector2(position.x, position.z), Vector2(ziel.x, ziel.z))


## Die Trennung von Nachbarn darf den geplanten Schritt nicht in eine Säule lenken.
func _laufen_mit_abstand(lauf: Vector3) -> Vector3:
	var schrittzeit: float = get_physics_process_delta_time()
	if lauf.is_zero_approx():
		_ausweichziel = Vector3.INF
		_vorbeilaufziel = Vector3.INF
	elif _ausweichziel != Vector3.INF:
		var rest: Vector3 = _ausweichziel - position
		if rest.length() < Saeulenweg.RAND:
			_ausweichziel = _vorbeilaufziel
			_vorbeilaufziel = Vector3.INF
			if _ausweichziel != Vector3.INF:
				rest = _ausweichziel - position
		if _ausweichziel != Vector3.INF:
			var schritt: Vector3 = rest.limit_length(_tempo * schrittzeit)
			if _weg_frei(position + schritt) and not test_move(global_transform, schritt):
				return schritt / schrittzeit
		_ausweichziel = Vector3.INF
		_vorbeilaufziel = Vector3.INF
	var eng: bool = probe.saeulenweg(radius).nahe_saeule(Vector2(position.x, position.z), VORAUS + radius)
	var gemeinsam: Vector3 = (lauf + _abstand_zu_anderen(eng) * _tempo).limit_length(_tempo)
	if not _weg_frei(position + gemeinsam * schrittzeit):
		gemeinsam = lauf if _weg_frei(position + lauf * schrittzeit) else Vector3.ZERO
	if not eng or lauf.is_zero_approx():
		return gemeinsam
	# Trifft er einen Nachbarn, kann move_and_slide() ihn seitlich in die
	# Säule lenken. Vor der Engstelle einen körperbreiten Schritt testen.
	var richtung: Vector3 = lauf.normalized()
	var voraus: Vector3 = richtung * radius
	if not test_move(global_transform, voraus, _vorausschau):
		return gemeinsam
	var nachbar: Gegner = _vorausschau.get_collider() as Gegner
	if nachbar == null:
		return gemeinsam
	var runde: int = probe.wegrunde(weggruppe)
	if _ausweichrunde == runde:
		return Vector3.ZERO if test_move(global_transform, gemeinsam * schrittzeit) else gemeinsam
	_ausweichrunde = runde
	# Zuerst auf der vom Nachbarn abgewandten Seite vorbeigehen. Auch schräg
	# zurück ausweichen, wenn Nachbar und Säule den Weg nach vorn schließen.
	var normale: Vector3 = _vorausschau.get_normal()
	var seite: float = signf(voraus.rotated(Vector3.UP, PI * 0.5).dot(normale))
	if is_zero_approx(seite):
		seite = _seite
	var seitenschritt := Vector3.ZERO
	var netz: Saeulenweg = probe.saeulenweg(radius)
	for grad: int in AUSWEICHWINKEL:
		var ausweg: Vector3 = voraus.rotated(Vector3.UP, deg_to_rad(grad) * seite) * 2.0
		if not _weg_frei(position + ausweg) or test_move(global_transform, ausweg):
			continue
		if seitenschritt == Vector3.ZERO:
			seitenschritt = ausweg
		var ecke: Vector3 = position + ausweg
		var laenge: float = (nachbar.position - ecke).dot(richtung) + radius + nachbar.radius
		var vorbei: Vector3 = richtung * laenge
		var ziel: Vector3 = ecke + vorbei
		if laenge > 0.0 and netz.gerade_frei(Vector2(ecke.x, ecke.z), Vector2(ziel.x, ziel.z)) \
				and not test_move(global_transform.translated(ausweg), vorbei):
			seitenschritt = ausweg
			_vorbeilaufziel = ziel
			break
	if seitenschritt != Vector3.ZERO:
		_ausweichziel = position + seitenschritt
	return seitenschritt.normalized() * _tempo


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
	_wirken_klang.add_to_group(GRUPPE_WIRKEN)
	probe.geraeusche.beginne_wirken(_wirken_klang)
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
	_zauberkugel.set_instance_shader_parameter(&"wirkzeit", _zeit)
	_feuerschein.light_energy = lerpf(0.12, 1.05, fortschritt * fortschritt)
	_wirken_klang.pitch_scale = lerpf(WIRKEN_TON_VON, WIRKEN_TON_BIS, fortschritt)
	# Die Stimmen teilen sich den Pegel, damit die Entladung auch bei
	# mehreren Hexern heraussticht. Die kurze Ruhe davor folgt der Bodenlinie
	# auch bei Trefferstopps, denn die Aufnahme selbst läuft in Echtzeit.
	var stimmen: int = get_tree().get_node_count_in_group(GRUPPE_WIRKEN)
	var ruhe_db: float = 18.0 * smoothstep(0.91, 0.96, fortschritt)
	_wirken_klang.volume_db = werte.lautstaerke_db + 2.0 - linear_to_db(sqrt(float(stimmen))) - ruhe_db
	if fortschritt < 1.0:
		return
	_anzeige_aus()
	zustand = Zustand.JAGEN
	gross_wartet = _gross_abklingzeit
	_entladen = ENTLADEN_DAUER
	var ziel: Vector3 = position + hoehe + richtung * weite
	probe.zeige_strahl(_zauber_effekt.global_position, ziel, ZAUBER_FARBE)
	if hindernis.is_empty():
		probe.geraeusche.spiele("zauber_entladen")
		if held.nimm_schaden(_zauber_schaden, position, werte.hexer_zauber_rueckstoss, true, "zauber_einschlag", self):
			Daemonenspur.neu(probe, ziel, 0.46).zaubertreffer()
	else:
		probe.geraeusche.spiele("zauber_entladen", 1.0, -6.0)
		probe.geraeusche.spiele("hexer_abprall")
		var normale: Vector3 = hindernis["normal"]
		var wand := not (hindernis["collider"] as Node).is_in_group(&"saeule")
		Daemonenspur.neu(probe, ziel + normale * 0.03, 0.67).abprall(normale, wand)


func _abstand_zu_anderen(eng: bool) -> Vector3:
	var weg := Vector3.ZERO
	var ort := position
	var abstandswert := werte.gegner_abstand
	for anderer: Gegner in probe.nachbarn(ort.x):
		if anderer == self:
			continue
		var koerperabstand: float = radius + anderer.radius
		var puffer: float = abstandswert
		if eng:
			puffer += anderer.radius
		var mindestabstand: float = koerperabstand + puffer
		var abstand_vektor := ort - anderer.position
		abstand_vektor.y = 0.0
		if abstand_vektor.length_squared() > mindestabstand * mindestabstand or not anderer.ist_aktiv():
			continue
		var abstand := abstand_vektor.length()
		if abstand > 0.01 and abstand < mindestabstand:
			# Vor einer Engstelle machen kleine Gegner dem breiteren Körper
			# früher Platz. An der Körperoberfläche wirkt die volle Trennung.
			var gewicht: float = (mindestabstand - abstand) / puffer * anderer.radius / radius if eng else 1.0 - abstand / mindestabstand
			weg += abstand_vektor / abstand * gewicht
	return weg


func _ankuendigen_beginnen(richtung: Vector3) -> void:
	zustand = Zustand.ANKUENDIGEN
	_zeit = 0.0
	_angriffs_richtung = richtung
	look_at(position + richtung, Vector3.UP)
	_anzeige.visible = true
	_warnstufe = 0
	_ankuendigen_fortsetzen()
	probe.geraeusche.spiele("ankuendigung", 1.45 if art == Art.IMP else 0.7, 0.0,
			"sprungwarnung" if art == Art.IMP else ("brecher_warnung" if art == Art.BRECHER else "waechter_warnung"), position)


func trenne_warnungen() -> bool:
	if art == Art.IMP and zustand == Zustand.ANKUENDIGEN:
		return Daemonenspur.trenne_sprungbahn(_anzeige, werte.brecher_schlag_radius)
	return false


func ordne_ziellinie(ueberlagert: bool) -> void:
	if art == Art.HEXER and zustand == Zustand.ZAUBERN:
		(_anzeige_fuellung.material_override as ShaderMaterial).render_priority = 3 if ueberlagert else 2


func _ankuendigen_fortsetzen() -> void:
	var fortschritt: float = clampf(_zeit / _ankuendigung, 0.0, 1.0)
	_anzeige.set_instance_shader_parameter(&"fortschritt", fortschritt)
	if art != Art.IMP:
		var stufe := floori(fortschritt * 4.0)
		if stufe > _warnstufe and stufe < 4:
			_warnstufe = stufe
			var ort := _anzeige.global_position + Vector3.UP * 0.035
			Daemonenspur.neu(probe, ort, 0.48).vorbeben(art == Art.GLUTWAECHTER, fortschritt * werte.brecher_schlag_radius)
		_setze_armglut(fortschritt)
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
		probe.geraeusche.spiele("schlag", 1.35, 0.0, "absprung", position)
	else:
		_bodenschlag()


func _sprung_trefferabstand() -> float:
	return radius + werte.held_radius + 0.15


func _sprung_fortsetzen(delta: float, held: Held) -> Vector3:
	if figur is ImpAnimation:
		(figur as ImpAnimation).schildziel = held.schildkontakt(false) if held.deckt_ab(position) else Vector3.INF
	_gesprungen += werte.imp_sprung_tempo * delta
	var abstand: float = Vector2(held.position.x - position.x, held.position.z - position.z).length()
	if not _held_getroffen and abstand <= _sprung_trefferabstand():
		_held_getroffen = held.nimm_nahkampftreffer(self, _schaden, _rueckstoss_auf_held, true)
		if zustand == Zustand.TAUMELN:
			return Vector3.ZERO
	# Ende nach voller Weite oder wenn eine Wand oder ein Körper bremst.
	var gebremst: bool = _zeit > 0.05 and get_real_velocity().length() < werte.imp_sprung_tempo * 0.3
	if _gesprungen >= werte.imp_sprung_weite or gebremst:
		probe.geraeusche.akzent("landung", position)
		zustand = Zustand.ERHOLEN
		_zeit = 0.0
		return Vector3.ZERO
	return _angriffs_richtung * werte.imp_sprung_tempo


## Der Hieb: Die Richtung steht ab dem Beginn fest, der Gegner steht still.
func _hieb_beginnen(richtung: Vector3) -> void:
	zustand = Zustand.HIEB
	_zeit = 0.0
	_gefaucht = false
	_hieb_geprueft = false
	_angriffs_richtung = richtung
	look_at(position + richtung, Vector3.UP)
	if figur is ImpAnimation:
		(figur as ImpAnimation).hieb_ausrichten(probe.held, _hieb_reichweite + werte.held_radius)
	elif figur is BrecherAnimation:
		(figur as BrecherAnimation).hieb_ausrichten(probe.held)


## Nach dem Ausholen eine Prüfung, ob der Held im Bogen steht, dann der Nachlauf.
func _hieb_fortsetzen(held: Held) -> void:
	if art == Art.IMP and not _gefaucht and _zeit >= _hieb_ausholen - werte.imp_fauchen_vorlauf:
		_gefaucht = true
		probe.geraeusche.spiele("imp_hieb")
	var im_bogen: bool = not _hieb_geprueft and KampfProbe.im_bogen(position, _angriffs_richtung,
			_hieb_reichweite, _hieb_winkel, held.position, werte.held_radius)
	if not _hieb_geprueft and (figur is ImpAnimation or figur is BrecherAnimation):
		var gedeckt: bool = im_bogen and held.deckt_ab(position)
		if figur is ImpAnimation:
			(figur as ImpAnimation).schildziel = held.schildkontakt(true) if gedeckt else Vector3.INF
		elif figur is BrecherAnimation:
			var faust: Vector3 = held.schildkontakt(false) + held.blick * 0.398 if gedeckt else Vector3.INF
			(figur as BrecherAnimation).faust_abfangen(faust, held, _zeit, _hieb_ausholen)
	if not _hieb_geprueft and _zeit >= _hieb_ausholen:
		_hieb_geprueft = true
		if art == Art.HEXER:
			probe.geraeusche.spiele("hexer_hieb")
		elif art == Art.BRECHER or art == Art.GLUTWAECHTER:
			probe.geraeusche.akzent("brecher_hieb" if art == Art.BRECHER else "waechter_hieb", position)
		if im_bogen:
			held.nimm_nahkampftreffer(self, _hieb_schaden * werte.held_hieb_schaden_faktor, _hieb_rueckstoss)
			if zustand == Zustand.TAUMELN:
				return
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
		held.nimm_schaden(_schaden, mitte, _rueckstoss_auf_held, true, "schwer", self)
	for arm in _arme:
		arm.position.y = 0.45
	var faeuste: Array[Vector3] = []
	for hand: String in ["LeftHand", "RightHand"]:
		var ort := _gelenk(hand)
		faeuste.append(Vector3(ort.x, 0.09, ort.z) if figur != null else mitte + Vector3.UP * 0.09)
	Daemonenspur.neu(probe, mitte, 0.94).einschlag(art == Art.GLUTWAECHTER,
			werte.brecher_schlag_radius, faeuste, _anzeige.global_basis)
	probe.wackeln(werte.wackeln_bodenschlag)
	probe.geraeusche.spiele("schwer", 0.55, 2.0,
			"brecher_schlag" if art == Art.BRECHER else "waechter_schlag", mitte)
	zustand = Zustand.ERHOLEN


func _erscheinen() -> void:
	zustand = Zustand.JAGEN
	_zeit = 0.0
	_abklingzeit = 0.6
	_figur.visible = true
	_erscheinen_marke.visible = false
	if _eintritt:
		Daemonenspur.neu(probe, position + Vector3.UP * 0.08, 0.59).eintritt(_ritual, _erscheinen_marke)
	_setze_kollision(true)


func _sterben() -> void:
	zustand = Zustand.TOT
	if figur is ImpAnimation or figur is HexerAnimation:
		# Bei Imp und Hexer erzeugt der Mischer selbst die abgelösten
		# Effekte im Raum. Der Rückruf läuft deshalb im Hauptthread.
		figur.knoten.process_thread_group = Node.PROCESS_THREAD_GROUP_INHERIT
		figur.animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	_zeit = 0.0
	_anzeige_aus()
	if art == Art.HEXER:
		probe.geraeusche.spiele("hexer_tod")
	elif art == Art.IMP:
		probe.geraeusche.spiele("imp_tod")
	elif art == Art.BRECHER:
		probe.geraeusche.akzent("kniefall", position)
	elif art == Art.GLUTWAECHTER:
		probe.geraeusche.akzent("waechter_tod", position)
	_balken.visible = false
	_setze_kollision(false)
	if figur is GlutwaechterAnimation:
		(figur as GlutwaechterAnimation).fallpose_merken()
	elif figur is BrecherAnimation:
		# Die Brustsplitter gehen den schweren Platten aus den Gelenken voraus.
		var glut := preload("res://kampf_probe/brecher_splitter.gd").new()
		Daemonenspur.neu(probe, position - global_basis.z * 0.35, 0.74).add_child(glut)
	elif figur != null:
		figur.animation.mixer_applied.connect(_nach_todesclip)
	besiegt.emit(self)


func _gelenk(knochen: String) -> Vector3:
	if figur == null:
		return global_position + Vector3.UP * _hoehe * 0.54
	var s := figur.skelett
	return s.global_transform * s.get_bone_global_pose(s.find_bone(knochen)).origin


func _fallen() -> void:
	var t := minf(1.0, _zeit / ENTFERNEN_NACH)
	if figur == null:
		_figur.position.y = -_hoehe * smoothstep(0.12, 0.94, t)
	else:
		_spiele_rolle()
		if art == Art.IMP or art == Art.HEXER:
			return
	_zerfall_ausloesen(t)


## Die Rolle bestimmt den Takt. Imp und Hexer fallen aus der letzten
## sichtbaren Haltung, auch wenn der gemeinsame Todesclip neu anläuft.
func _nach_todesclip() -> void:
	var t := minf(1.0, _zeit / ENTFERNEN_NACH)
	_reaktion.fallen(t)
	_haut.zerfallen(t)
	_zerfall_ausloesen(t)


func _zerfall_ausloesen(t: float) -> void:
	if not _zerfallen and t >= (0.43 if art == Art.HEXER else 0.56):
		_zerfallen = true
		var quellen: Array[Vector3] = [_gelenk("Chest"), _gelenk("Hips"), _gelenk("LeftHand"),
				_gelenk("RightHand"), _gelenk("Head")]
		if art == Art.BRECHER:
			probe.geraeusche.akzent("zerfall", position)
			quellen.append(_gelenk("LeftUpperArm"))
			quellen.append(_gelenk("RightUpperArm"))
		Daemonenspur.neu(probe, quellen[0], 0.97).zerfallen(art, quellen)


func _setze_kollision(an: bool) -> void:
	collision_layer = Held.EBENE_GEGNER if an else 0
	collision_mask = (Held.EBENE_WELT | Held.EBENE_HELD | Held.EBENE_GEGNER) if an else Held.EBENE_WELT


## Nimmt zurück, was einen Angriff zeigt: Marke am Boden, Kauern, die Bewegung
## des Hiebs und das Wirken des Zaubers.
func _anzeige_aus() -> void:
	_anzeige.visible = false
	if _anzeige_fuellung != null:
		_anzeige_fuellung.visible = false
	if _zauber_effekt != null:
		_zauber_effekt.visible = false
		_zauber_sog.emitting = false
	if _wirken_klang != null:
		_wirken_klang.stop()
		if _wirken_klang.is_in_group(GRUPPE_WIRKEN):
			_wirken_klang.remove_from_group(GRUPPE_WIRKEN)
	_figur.position.z = 0.0
	if zustand == Zustand.TAUMELN or zustand == Zustand.TOT:
		# Die Warnung endet sofort. Die Trefferreaktion beginnt beim nächsten Bild.
		for material: StandardMaterial3D in _armglut:
			material.emission_energy_multiplier = _armglut[material]


func _drehe_zu(richtung: Vector3) -> void:
	var ziel: float = atan2(-richtung.x, -richtung.z)
	rotation.y = lerp_angle(rotation.y, ziel, 0.2)


## Der Rücken glüht mit der Warnlinie auf. Beim Abbruch fällt die Spannung
## sofort weg, beim Absprung klingt sie während des Ansturms ab.
func _imp_glut() -> Vector3:
	var spannung: float = 0.0
	var restglut: float = 1.0
	match zustand:
		Zustand.ANKUENDIGEN:
			spannung = smoothstep(0.0, _ankuendigung, _zeit)
		Zustand.ANGRIFF:
			spannung = 1.0 - smoothstep(0.0, 0.16, _zeit)
		Zustand.TOT:
			restglut = 1.0 - smoothstep(0.0, ENTFERNEN_NACH * 0.65, _zeit)
	return Vector3(_imp_glutzeit, spannung, restglut)


func _aktualisiere_aussehen(delta: float) -> void:
	if _imp_haut != null:
		_imp_glutzeit += delta
		_imp_haut.set_instance_shader_parameter(&"imp_glut", _imp_glut())
	var impuls := _haut.armimpuls
	_haut.fortsetzen(delta)
	if (impuls > 0.0 or _haut.armimpuls > 0.0) and zustand not in [Zustand.ANKUENDIGEN, Zustand.ERHOLEN, Zustand.TOT]:
		_setze_armglut(0.0)
	var anteil := clampf(leben / max_leben, 0.0, 1.0)
	var elite := art == Art.GLUTWAECHTER
	_balken.visible = ist_aktiv() and (anteil < 1.0 or elite)
	if _balken.visible:
		_nachlauf = maxf(0.0, _nachlauf - delta)
		if _nachlauf <= 0.0:
			_vorher = move_toward(_vorher, anteil, 1.8 * delta)
		_balken.set_instance_shader_parameter(&"zustand", Vector3(anteil, _vorher, 1.0 if elite else 0.0))


## Projektion von Körper und Lebensbalken für die Minikarte.
func im_bild(kamera: Camera3D) -> Rect2:
	var fuss: Vector2 = kamera.unproject_position(global_position)
	var kopf: Vector2 = kamera.unproject_position(global_position + Vector3.UP * _hoehe)
	var breite: float = (_balken.mesh as QuadMesh).size.x * 0.6
	var rand: float = fuss.distance_to(kamera.unproject_position(global_position + kamera.global_basis.x * breite))
	var feld := Rect2(fuss, Vector2.ZERO).expand(kopf)
	if _balken.visible:
		feld = feld.expand(kamera.unproject_position(_balken.global_position))
	return feld.grow(rand)


## Das Bildfeld in Kamerakoordinaten ist unabhängig von der Auflösung.
## Nur bei belegtem Platz nach oben rücken, danach weich zurückkehren.
func platziere_balken(sicht: Transform3D, belegt: Array[Rect2], echt: float) -> void:
	if not _balken.visible:
		return
	var oben := _balken.global_basis.y
	var abstand := 0.63 if art == Art.GLUTWAECHTER or art == Art.BRECHER else 0.46
	var anker := global_position + Vector3.UP * _hoehe + oben * abstand
	var ort := sicht * anker
	var tiefe := maxf(-ort.z, 0.01)
	var masse := (_balken.mesh as QuadMesh).size / tiefe
	var feld := Rect2(Vector2(ort.x, ort.y) / tiefe - masse * 0.5, masse)
	var start := feld.position.y
	feld.position.y += move_toward(_balken_versatz, 0.0, echt * 1.95) / tiefe
	var i := 0
	while i < belegt.size():
		if feld.intersects(belegt[i]):
			feld.position.y = belegt[i].end.y + 0.025 / tiefe
			i = 0
		else:
			i += 1
	_balken_versatz = (feld.position.y - start) * tiefe
	_balken.global_position = anker + oben * _balken_versatz
	belegt.append(feld)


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
	# Auch aus Grundformen unterscheiden sich die Arten in der Farbe: Imp rot,
	# Brecher graulila, Glutwächter orange, Hexer purpur.
	_grundfarbe = Color(0.55, 0.12, 0.08)
	if art == Art.BRECHER:
		_grundfarbe = Color(0.3, 0.22, 0.32)
	elif art == Art.GLUTWAECHTER:
		_grundfarbe = Color(0.8, 0.24, 0.04)
	elif art == Art.HEXER:
		_grundfarbe = Color(0.4, 0.05, 0.34)
	var vorlage: Figur = probe.figur_der_art(art)
	if vorlage != null:
		match art:
			Art.BRECHER:
				figur = vorlage.erzeuge(BrecherAnimation.new())
			Art.IMP:
				figur = vorlage.erzeuge(ImpAnimation.new())
			Art.HEXER:
				figur = vorlage.erzeuge(HexerAnimation.new())
			Art.GLUTWAECHTER:
				figur = vorlage.erzeuge(GlutwaechterAnimation.new())
		# Die Figur blickt nach +Z, der Gegner nach -Z.
		figur.knoten.rotation_degrees.y = 180.0
		# Zuerst Bewegung und Treffer aller Gegner im Hauptthread, danach
		# die unabhängigen Skelettposen desselben Physiktakts parallel.
		figur.knoten.process_thread_group_order = 1
		figur.knoten.process_thread_group = Node.PROCESS_THREAD_GROUP_SUB_THREAD
		_figur.add_child(figur.knoten)
		if art == Art.IMP:
			# Ein fehlendes Netz ist schon gemeldet (lade_figur()).
			_imp_haut = _imp_glutnetz(figur.skelett)
		if art == Art.BRECHER:
			_richte_armglut_ein()
	else:
		_baue_grundformen()
	if art == Art.HEXER:
		# Ein fehlender Knochen ist schon gemeldet (lade_figur()).
		_zauberhand = figur.skelett.find_bone(werte.hexer_zauber_hand) if figur != null else -1
		_baue_zauber_effekt()

	_ritual = probe is HoellenEinsatz and (probe as HoellenEinsatz).phase == HoellenEinsatz.Phase.RITUAL
	if art == Art.HEXER:
		# Eine Linie von 1 m, die _zaubern_fortsetzen() bis zum Helden streckt.
		_anzeige = _bodenflaeche(PlaneMesh.new(), Color(1.0, 0.61, 0.16, 0.33))
		(_anzeige.mesh as PlaneMesh).size = Vector2(ZAUBER_BREITE, 1.0)
		_anzeige.position.y = 0.03
		var linie := ShaderMaterial.new()
		linie.shader = GLUTLINIE
		linie.render_priority = 2
		_anzeige_fuellung = MeshInstance3D.new()
		_anzeige_fuellung.mesh = PlaneMesh.new()
		_anzeige_fuellung.material_override = linie
		_anzeige_fuellung.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(_anzeige_fuellung.mesh as PlaneMesh).size = Vector2(ZAUBER_BREITE, 1.0)
		_anzeige_fuellung.position.y = 0.04
		add_child(_anzeige_fuellung)
	elif art == Art.IMP:
		var laenge := werte.imp_sprung_weite + radius
		_anzeige = Daemonenspur.flaeche(Daemonenspur.Form.JAGD,
				Vector2(radius * 2.0 + 0.3, laenge), Vector3(0.0, 0.041, -laenge * 0.5))
	else:
		var form_warnung := Daemonenspur.Form.GLUT if art == Art.GLUTWAECHTER else Daemonenspur.Form.BASALT
		_anzeige = Daemonenspur.flaeche(form_warnung, Vector2.ONE * werte.brecher_schlag_radius * 2.0,
				Vector3(0.0, 0.041, -werte.brecher_schlag_vorne))
	add_child(_anzeige)
	_anzeige_aus()
	var stil := Daemonenspur.Form.RITUAL if _ritual else Daemonenspur.Form.SPALT
	_erscheinen_marke = Daemonenspur.flaeche(stil, Vector2.ONE * (1.66 + radius), Vector3.UP * 0.036)
	add_child(_erscheinen_marke)


## Das Netz der Imp-Figur, dessen Glut _imp_glut() steuert. Null, wenn keine
## Fläche der Aschehaut den Shader IMP_GLUT trägt.
static func _imp_glutnetz(skelett: Skeleton3D) -> MeshInstance3D:
	var netz := skelett.get_node_or_null("Aschehaut") as MeshInstance3D
	if netz == null or netz.mesh == null:
		return null
	for i: int in netz.mesh.get_surface_count():
		var material := netz.get_active_material(i) as ShaderMaterial
		if material != null and material.shader != null and material.shader.resource_path == IMP_GLUT:
			return netz
	return null


## Nur der Basaltpanzer hat eigene Flächen für die Glut beim Bodenschlag.
## Netz und Texturen bleiben zwischen allen Exemplaren geteilt. Was dem Panzer
## fehlt, ist schon gemeldet (lade_figur()), hier wird nur das Vorhandene
## eingerichtet. Eine Figur ohne Basaltpanzer bleibt ohne Meldung, denn die
## frühere Figur in brecher_tripo/ hat keine Armglut.
func _richte_armglut_ein() -> void:
	var panzer := figur.skelett.get_node_or_null("Basaltpanzer") as MeshInstance3D
	if panzer == null:
		return
	for i: int in _armglut_flaechen(panzer):
		var eigenes := panzer.get_active_material(i).duplicate() as StandardMaterial3D
		panzer.set_surface_override_material(i, eigenes)
		_armglut[eigenes] = eigenes.emission_energy_multiplier


## Die Flächen des Panzers mit den Materialien aus ARMGLUT_MATERIALIEN. Leer
## ohne Netz.
static func _armglut_flaechen(panzer: MeshInstance3D) -> Array[int]:
	var flaechen: Array[int] = []
	if panzer.mesh == null:
		return flaechen
	for i: int in panzer.mesh.get_surface_count():
		var material := panzer.get_active_material(i) as StandardMaterial3D
		if material != null and material.resource_name in ARMGLUT_MATERIALIEN:
			flaechen.append(i)
	return flaechen


func _setze_armglut(anteil: float) -> void:
	var faktor: float = lerpf(1.0, ARMGLUT_FAKTOR, smoothstep(0.0, 1.0, anteil))
	faktor += 8.5 * _haut.armimpuls
	for material: StandardMaterial3D in _armglut:
		material.emission_energy_multiplier = _armglut[material] * faktor


## Kugel und Funken des Wirkens. _zaubern_fortsetzen() setzt die Hülle an die
## Hand und lässt die Kugel wachsen.
func _baue_zauber_effekt() -> void:
	_zauber_effekt = Node3D.new()
	_zauber_effekt.top_level = true
	# Die Hand führt den Effekt nach dem Mischen in ihrer eigenen Gruppe.
	if figur != null:
		figur.knoten.add_child(_zauber_effekt)
	else:
		add_child(_zauber_effekt)
	# Der Shader zeichnet den Kern mittig und lässt Platz für die Flammen.
	if _kugelflaeche == null:
		var feuer := ShaderMaterial.new()
		feuer.shader = FEUERKUGEL
		_kugelflaeche = QuadMesh.new()
		_kugelflaeche.size = Vector2.ONE * (6.0 * KUGEL_RADIUS)
		_kugelflaeche.material = feuer
	_zauberkugel = MeshInstance3D.new()
	_zauberkugel.mesh = _kugelflaeche
	_zauberkugel.extra_cull_margin = KUGEL_RADIUS * 3.0
	_zauberkugel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_zauber_effekt.add_child(_zauberkugel)
	_feuerschein = OmniLight3D.new()
	_feuerschein.light_color = Color(1.0, 0.32, 0.065)
	_feuerschein.omni_range = 1.85
	_zauber_effekt.add_child(_feuerschein)
	_zauber_sog = CPUParticles3D.new()
	_zauber_sog.use_fixed_seed = true
	var netz := SphereMesh.new()
	netz.radius = 0.0065
	netz.height = 0.043
	netz.radial_segments = 5
	netz.rings = 2
	netz.material = KampfProbe.leuchtmaterial(Color(1.0, 0.53, 0.085), 3.5)
	_zauber_sog.mesh = netz
	_zauber_sog.amount = 32
	_zauber_sog.particle_flag_align_y = true
	_zauber_sog.scale_amount_min = 0.35
	_zauber_sog.scale_amount_max = 1.1
	_zauber_sog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
		var rumpf: float = _hoehe - 0.2
		_figur.add_child(_quader(Vector3(1.3, rumpf, 1.0), Vector3(0.0, rumpf * 0.5, 0.0), _material))
		_figur.add_child(_quader(Vector3(0.6, 0.45, 0.6), Vector3(0.0, _hoehe, -0.1), _material))
		augen_farbe = Color(1.0, 0.4, 0.1)
		for x: float in [-0.14, 0.14]:
			_figur.add_child(_kugel(0.07, Vector3(x, _hoehe + 0.05, -0.42), KampfProbe.leuchtmaterial(augen_farbe, 4.0)))
		for x: float in [-0.9, 0.9]:
			var arm := _quader(Vector3(0.4, 1.2, 0.45), Vector3(x, 1.0, -0.1), _material)
			_figur.add_child(arm)
			_arme.append(arm)
	_material.albedo_color = _grundfarbe


func _baue_lebensbalken() -> void:
	_balken = MeshInstance3D.new()
	# Die Füllung ist ein Instanzparameter. Gleiche Balken teilen sich das Netz.
	var breite := 2.6 if art == Art.GLUTWAECHTER else (1.89 if art == Art.BRECHER else 1.43)
	var groesse := Vector2(breite, 0.31 if art == Art.GLUTWAECHTER else 0.205)
	if not _balkentafeln.has(groesse):
		var tafel := QuadMesh.new()
		tafel.size = groesse
		var anzeige := ShaderMaterial.new()
		anzeige.shader = preload("res://kampf_probe/lebenssaum.gdshader")
		anzeige.render_priority = 4
		tafel.material = anzeige
		_balkentafeln[groesse] = tafel
	_balken.mesh = _balkentafeln[groesse]
	_balken.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_balken.top_level = true
	add_child(_balken)
	_balken.global_basis = probe.kamera_ausrichtung()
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
