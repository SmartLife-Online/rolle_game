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
var _rueckstoss: Vector3 = Vector3.ZERO
var _blitz: float = 0.0
var _seite: float = 1.0
## Bewegung aus dem letzten Physikbild, ohne Rückstoß.
var _bewegung: Vector3 = Vector3.ZERO
## Trägt die Grundformen oder die Figur. Sein Maßstab staucht beide.
var _figur: Node3D
var _material: StandardMaterial3D
var _grundfarbe: Color
var _anzeige: MeshInstance3D
var _anzeige_fuellung: MeshInstance3D
var _arme: Array[MeshInstance3D] = []
## Grundformen des Hexers: die Kugel vor ihm, die mit dem Zauber wächst.
var _zauberkugel: MeshInstance3D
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
		return Figur.laden(kampf_werte.hexer_figur, kampf_werte.hexer_figur_groesse, rollen,
				kampf_werte.hexer_clips, kampf_werte.hexer_clip_tempo, kampf_werte.held_bibliotheken,
				kampf_werte.gegner_ueberblenden, kampf_werte.hexer_rollen_ueberblenden, kampf_werte.hexer_rollen_weiterspielen,
				true, "des Hexers", "Jeder Hexer bleibt aus Grundformen.", "hexer")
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
static func rollen_der_art(gegner_art: Art) -> Array[String]:
	if gegner_art == Art.IMP:
		return ["stehen", "laufen", "ankuendigen", "angriff", "hieb", "erholen", "treffer", "tod"]
	if gegner_art == Art.HEXER:
		return ["stehen", "laufen", "zaubern", "hieb", "treffer", "tod"]
	return ["stehen", "laufen", "ankuendigen", "hieb", "erholen", "treffer", "tod"]


## Die Rolle der Animation, allein aus dem Zustand und, beim Jagen, ob sich
## der Gegner bewegt. Gilt auch ohne Figur.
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
	return "laufen" if _bewegung.length() > 0.1 else "stehen"


## Überspringt die Ankündigung des Erscheinens, etwa für Tests.
func sofort_erscheinen() -> void:
	_erscheinen()


func nimm_treffer(schaden: float, richtung: Vector3, rueckstoss: float, wucht: int) -> void:
	if not ist_aktiv():
		return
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

	_bewegung = bewegung
	velocity = bewegung + _rueckstoss
	_rueckstoss = _rueckstoss.lerp(Vector3.ZERO, minf(1.0, 8.0 * delta))
	move_and_slide()
	position.y = 0.0
	_spiele_rolle()


func _spiele_rolle() -> void:
	if figur != null:
		figur.spiele(rolle())


func _jagen(richtung: Vector3, abstand: float, held: Held) -> Vector3:
	if held.zustand == Held.Zustand.TOT:
		return Vector3.ZERO
	_drehe_zu(richtung)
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
	if abstand > wunschabstand:
		bewegung = richtung * _tempo
	elif ansturm_zone:
		# Kreisen, bis ein Angriff frei ist. Das verteilt die Imps um den Helden.
		# In Hiebnähe bleibt der Imp stehen.
		bewegung = Vector3(-richtung.z, 0.0, richtung.x) * _seite * _tempo * 0.5
	bewegung += _abstand_zu_anderen() * _tempo
	return bewegung.limit_length(_tempo)


## Der Hexer jagt nicht: Näher als hexer_fluchtabstand weicht er vor dem Helden
## zurück, weiter als hexer_zauber_reichweite rückt er nach, dazwischen zaubert
## er. Erreicht ihn der Held trotzdem, schlägt er einen Hieb.
func _halte_abstand(richtung: Vector3, abstand: float, held: Held) -> Vector3:
	if held.zustand == Held.Zustand.TOT:
		return Vector3.ZERO
	if abstand <= _hieb_reichweite + werte.held_radius and _abklingzeit <= 0.0 and probe.angriff_frei():
		_hieb_beginnen(richtung)
		return Vector3.ZERO
	var bewegung := Vector3.ZERO
	if abstand < werte.hexer_fluchtabstand:
		bewegung = -richtung * _tempo
	elif abstand > werte.hexer_zauber_reichweite:
		bewegung = richtung * _tempo
	elif gross_wartet <= 0.0 and probe.hexer_zaubert:
		_zauber_beginnen(richtung, abstand, held)
		return Vector3.ZERO
	# Auf der Flucht blickt er dorthin, wohin er läuft, sonst zum Helden.
	_drehe_zu(-richtung if abstand < werte.hexer_fluchtabstand else richtung)
	bewegung += _abstand_zu_anderen() * _tempo
	return bewegung.limit_length(_tempo)


func _zauber_beginnen(richtung: Vector3, abstand: float, held: Held) -> void:
	zustand = Zustand.ZAUBERN
	_zeit = 0.0
	_anzeige.visible = true
	_anzeige_fuellung.visible = true
	if _zauberkugel != null:
		_zauberkugel.visible = true
	_zaubern_fortsetzen(richtung, abstand, held)
	probe.geraeusche.spiele("ankuendigung", 1.9)


## Der Zauber braucht seine Wirkzeit: Der Hexer steht und blickt zum Helden,
## die Linie am Boden wächst von ihm zum Helden. An ihrem Ende trifft der
## Zauber, wenn kein Hindernis der Welt dazwischen steht. Sonst endet er dort,
## und die Linie reicht schon vorher nur so weit.
func _zaubern_fortsetzen(richtung: Vector3, abstand: float, held: Held) -> void:
	if held.zustand == Held.Zustand.TOT:
		_anzeige_aus()
		zustand = Zustand.JAGEN
		return
	look_at(position + richtung, Vector3.UP)
	var hoehe := Vector3(0.0, ZAUBER_HOEHE, 0.0)
	var abfrage := PhysicsRayQueryParameters3D.create(position + hoehe, held.position + hoehe, Held.EBENE_WELT)
	var hindernis: Dictionary = get_world_3d().direct_space_state.intersect_ray(abfrage)
	var weite: float = abstand
	if not hindernis.is_empty():
		var ort: Vector3 = hindernis["position"]
		weite = Vector2(ort.x - position.x, ort.z - position.z).length()
	var fortschritt: float = clampf(_zeit / _ankuendigung, 0.0, 1.0)
	_anzeige.scale.z = maxf(0.01, weite)
	_anzeige.position.z = -weite * 0.5
	_anzeige_fuellung.scale.z = maxf(0.01, weite * fortschritt)
	_anzeige_fuellung.position.z = -weite * fortschritt * 0.5
	if _zauberkugel != null:
		_zauberkugel.scale = Vector3.ONE * lerpf(0.3, 1.0, fortschritt)
	if fortschritt < 1.0:
		return
	_anzeige_aus()
	zustand = Zustand.JAGEN
	gross_wartet = _gross_abklingzeit
	probe.zeige_strahl(position + hoehe, position + hoehe + richtung * weite, ZAUBER_FARBE)
	probe.geraeusche.spiele("schlag", 0.7)
	if hindernis.is_empty():
		held.nimm_schaden(werte.hexer_zauber_schaden, position, werte.hexer_zauber_rueckstoss)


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


## Nimmt zurück, was einen Angriff zeigt: Marke am Boden, Kauern und die
## Bewegung des Hiebs.
func _anzeige_aus() -> void:
	_anzeige.visible = false
	_anzeige_fuellung.visible = false
	if _zauberkugel != null:
		_zauberkugel.visible = false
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


## Quader mit leuchtenden Augen, beim Brecher mit zwei Armen, die der Code
## hebt, beim Hexer mit einer Kugel, die mit dem Zauber wächst.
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
		_zauberkugel = _kugel(0.25, Vector3(0.0, ZAUBER_HOEHE, -0.6), KampfProbe.leuchtmaterial(ZAUBER_FARBE, 5.0))
		_zauberkugel.visible = false
		_figur.add_child(_zauberkugel)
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
