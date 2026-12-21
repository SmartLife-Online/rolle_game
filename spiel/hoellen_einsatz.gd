class_name HoellenEinsatz
extends Einsatz
## Der Einsatz „Energie und Erz gewinnen“: die Räume einer Höllentiefe als Karte ohne
## Ende. Jeder Raum hat mehrere Ausgänge. Sie öffnen sich, sobald der Raum
## geräumt ist, und der Held läuft frei hindurch: Je nach Weg trifft er andere
## Gegner und findet andere Beute. Jeder Raum bringt Energie für den Helden.
## In manchen liegt ein Fund: Erz für die Basis, ein Gegenstand oder Gefangene
## in Ketten, die der Held als Befreite mitnimmt, sehr selten ein Offizier oder
## eine Legende in Ketten, je Einsatz höchstens einer und höchstens eine. Was in
## einem Raum wartet, sieht der Held erst darin: Schilder und Karte nennen nur
## geräumte Räume. Die Gegner eines Raums stehen schon darin, wenn der Held
## ihn betritt. Je länger er in der Hölle ist, desto aufmerksamer wird sie:
## Solange er in einem Raum kämpft, schickt sie Verstärkung nach. Nach hinten
## werden die Räume immer stärker, bis der Held fällt. In jedem geräumten Raum kann er vorher
## zurückkehren. Die Rückkehr ist ein Ritual: Der Held hält einen Kreis gegen
## Wellen, umso länger, je mehr Beute, Funde, Befreite und Geister er trägt. Der Tod ist der
## Notrückruf.
##
## Die Anbindung an die Welt und das Halten des Kreises kommen aus einsatz.gd,
## Kampf, Figuren, Raumbau und Anzeige aus der Kampf-Probe. Die Räume würfelt
## Raumkarte aus einem Seed, alle Werte stehen im Abschnitt „Höllentiefe“ von
## kampf_werte.gd. Der Einsatz setzt je Raum arena_breite, arena_tiefe und
## saeulen seiner Werte. Er spielt die Option „energie“ aus
## Welt.optionen_held().

## KAMPF: Gegner im Raum, die Ausgänge sind zu, Verstärkung kann kommen. FREI:
## Der Raum ist geräumt, die Ausgänge sind offen.
enum Phase { KAMPF, FREI, RITUAL, ENDE }

## So viele Reihen zeigt die Karte im Bild.
const KARTEN_REIHEN: int = 3
## Namen der Plätze und Seltenheiten aus SimWerte für die Meldung eines Gegenstands.
const PLATZ_TEXTE: Dictionary[String, String] = {
	"waffe": "Waffe", "ruestung": "Rüstung", "helm": "Helm", "amulett": "Amulett",
}
const SELTENHEIT_TEXTE: Dictionary[String, String] = {
	"gewoehnlich": "gewöhnlich", "selten": "selten", "aussergewoehnlich": "außergewöhnlich",
}

var karte: Raumkarte
var phase: Phase = Phase.KAMPF
## Platz des Raums auf der Karte, in dem der Held steht: Spalte und Reihe.
var platz: Vector2i
## Zahl der geräumten Räume.
var geraeumt: int = 0
## Beute, die der Held trägt: Energie für ihn selbst aus jedem geräumten Raum
## und Erz für die Basis aus seinen Erzfunden. Erz zählt als Menge, nicht als
## Gegenstand.
var energie: float = 0.0
var erz: float = 0.0
## Gegenstände, die der Held trägt, aus den geräumten Räumen.
var funde: Array[Dictionary] = []
## Ganze Menschen, die zu Einsatzbeginn in Ketten liegen (Welt.befreibare()).
## Mehr kann der Einsatz nicht befreien.
var gefangene_zu_beginn: int = 0
## Befreite, die der Held trägt, und die Zahl ihrer Gruppen.
var befreite: int = 0
var gruppen: int = 0
## Befreite Offiziere, die der Held trägt: 0 oder 1.
var offiziere: int = 0
## Name der befreiten Legende, die der Held trägt. Leer ohne.
var legende: String = ""
## So oft hat die Hölle in diesem Einsatz Verstärkung geschickt.
var verstaerkungen: int = 0
## Die Tore in den Ausgängen des Raums, Seite (KampfProbe.Seite) → Tor. Ein
## geschlossenes Tor ist sichtbar und versperrt den Ausgang.
var tore: Dictionary[int, StaticBody3D] = {}

var _karten_felder: Array[Label] = []
## Sekunden bis zur nächsten Verstärkung im laufenden Kampf.
var _naechste_verstaerkung: float = 0.0
## Menschen, die schon einer Gruppe in einem betretenen Raum gehören.
var _vergeben: int = 0
## Die Szene bleibt für weitere Fundräume desselben Einsatzes geladen.
var _gefangenen_szene: PackedScene
## Die Darstellung der Gruppe im Raum, bis der Held sie mitnimmt.
var _gefangene_im_raum: Node3D
## Zeigt sich ein Offizier? Nur mit Geistern in der Welt (SimWerte.geister).
var _offizier_moeglich: bool = false
## Hat sich in diesem Einsatz schon ein Offizier gezeigt? Dann zeigt sich keiner mehr.
var _offizier_vergeben: bool = false
## Der Geisteroffizier im Raum, bis der Held ihn mitnimmt.
var _offizier_im_raum: Node3D
## Hat der erste Raum mit Legendenfund die verfügbare Legende schon bestimmt?
## Dann zeigt sich keine mehr, auch wenn die Welt keine verfügbar hatte.
var _legende_vergeben: bool = false
## Die Legende in Ketten im Raum, bis der Held sie mitnimmt.
var _legende_im_raum: Node3D


func _ready() -> void:
	_lege_welt_an()
	if _eigene_welt:
		option = Option.new("energie", -1, Welt.OHNE_BOT_TIEFE)
	# Je Welt und Tag eine eigene Karte, die sich nachstellen lässt. Ohne Option
	# beginnt der Einsatz nicht, und kein Raum entsteht.
	karte = Raumkarte.new(werte, welt.werte, option.tiefe if option != null else 0, hash([welt.seed_wert, welt.tag]))
	fehler = _pruefe_auftrag()
	if fehler.is_empty():
		platz = karte.start
		gefangene_zu_beginn = welt.befreibare()
		_offizier_moeglich = welt.werte.geister
		_uebernimm_masse()
	super()
	_baue_haltekreis(werte.ritual_radius)
	if not fehler.is_empty():
		phase = Phase.ENDE
		_melde_fehlstart()
		return
	if gefangene_zu_beginn > 0 and werte.hoelle_gefangene_chance > 0.0:
		_gefangenen_szene = _lade_kettenszene(werte.hoelle_gefangene_figur)
	_stelle_held(Seite.VORN)
	_beginne_raum()


## Die getragene Beute, Energie und Erz zusammen.
func beute() -> float:
	return energie + erz


## Dauer des Rituals mit der Beute, den Funden, den Gruppen Befreiter, dem Offizier und der Legende, die der Held jetzt trägt.
func ritual_dauer_jetzt() -> float:
	return werte.ritual_grunddauer + werte.ritual_dauer_je_beute * beute() \
			+ werte.ritual_dauer_je_fund * (funde.size() + gruppen + offiziere + (0 if legende.is_empty() else 1))


## Wie aufmerksam die Hölle auf den Helden ist: 1 mehr je
## hoelle_aufmerksamkeit_alle Sekunden im Einsatz. So stark ist jede Verstärkung.
func aufmerksamkeit() -> int:
	return floori(_spielzeit / werte.hoelle_aufmerksamkeit_alle)


## Platz und Seltenheit eines geprüften Gegenstands, etwa „Helm, selten“.
static func gegenstand_text(gegenstand: Dictionary) -> String:
	return "%s, %s" % [PLATZ_TEXTE[gegenstand["platz"]], SELTENHEIT_TEXTE[gegenstand["seltenheit"]]]


func _starte_zufall() -> void:
	rng.seed = karte.seed_wert
	print("Einsatz in der Hölle gestartet, Welt mit Seed %d, Tag %d, Raumkarte mit Seed %d" % [
			welt.seed_wert, welt.tag + 1, karte.seed_wert])


## Leer, wenn die Welt den Einsatz heute anbietet und die Karte spielbar ist.
## Räume entstehen erst, wenn Angebot und Werte der Gegenstände gelten.
func _pruefe_auftrag() -> String:
	if option != null and option.art != "energie":
		return "Die Höllentiefe spielt nur den Einsatz „Energie und Erz gewinnen“, nicht %s." % option
	if werte.hoelle_spalten < 1:
		return "Die Raumkarte ist leer (KampfWerte.hoelle_spalten = %d)." % werte.hoelle_spalten
	if werte.hoelle_hexer_staerke < 1:
		return "KampfWerte.hoelle_hexer_staerke muss mindestens 1 sein, nicht %d." % werte.hoelle_hexer_staerke
	var chance: float = werte.hoelle_gegenstand_chance_je_reihe
	if not (chance >= 0.0 and chance <= 1.0):
		return "KampfWerte.hoelle_gegenstand_chance_je_reihe muss zwischen 0 und 1 liegen, nicht %s." % chance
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
	var anteil: float = werte.hoelle_gefangene_anteil
	if gefangene_chance > 0.0 and not (anteil > 0.0 and anteil <= 1.0):
		return "KampfWerte.hoelle_gefangene_anteil muss größer als 0 und höchstens 1 sein, nicht %s." % anteil
	var offizier_chance: float = werte.hoelle_offizier_chance
	if not (offizier_chance >= 0.0 and offizier_chance <= 1.0):
		return "KampfWerte.hoelle_offizier_chance muss zwischen 0 und 1 liegen, nicht %s." % offizier_chance
	var legenden_chance: float = werte.hoelle_legenden_chance
	if not (legenden_chance >= 0.0 and legenden_chance <= 1.0):
		return "KampfWerte.hoelle_legenden_chance muss zwischen 0 und 1 liegen, nicht %s." % legenden_chance
	for name: String in ["hoelle_aufmerksamkeit_alle", "hoelle_verstaerkung_abstand"]:
		var sekunden: float = werte.get(name)
		if not sekunden > 0.0:
			return "KampfWerte.%s muss größer als 0 sein, nicht %s." % [name, sekunden]
	var angebot: String = _pruefe_angebot()
	if not angebot.is_empty():
		return angebot
	if Gegenstand.guete(welt.werte, option.tiefe, 0) == 0:
		return "Für die Tiefe %d entsteht kein Gegenstand (SimWerte.gegenstand_…)." % option.tiefe
	for spalte in werte.hoelle_spalten:
		var raum: Raumkarte.Raum = karte.raum(Vector2i(spalte, 0))
		if raum.imps < 1:
			return "Ein Raum der ersten Reihe hat keinen Imp (Stärke %d aus KampfWerte.hoelle_staerke_…)." % raum.staerke
	return ""


func _spiel_laeuft() -> bool:
	return phase != Phase.ENDE and super()


func _spielablauf(delta: float) -> void:
	match phase:
		Phase.KAMPF:
			if _warteschlange.is_empty() and gegner.is_empty():
				_raum_geraeumt()
				return
			_verstaerke()
			_lasse_erscheinen(delta)
		Phase.FREI:
			if Input.is_action_just_pressed("rueckkehr"):
				_beginne_ritual()
				return
			var raum: Raumkarte.Raum = _raum()
			for seite: int in raum.nachbarn:
				if _durchschritten(seite):
					platz = raum.nachbarn[seite]
					_uebernimm_masse()
					baue_raum_neu()
					_stelle_held(Raumkarte.GEGENUEBER[seite])
					_beginne_raum()
					return
		Phase.RITUAL:
			_ritual(delta)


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


func _beginne_raum() -> void:
	var raum: Raumkarte.Raum = _raum()
	if raum.geraeumt:
		_gib_raum_frei()
	else:
		phase = Phase.KAMPF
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
		zeige_meldung(_gegner_text(raum.imps, raum.brecher, raum.hexer, raum.glutwaechter), 1.5)
		_teile_gefangene_zu(raum)
		_zeige_offizier(raum)
		_zeige_legende(raum)
	_aktualisiere_karte()


## Erst beim Betreten bekommt ein Fund seine Gruppe: der Anteil aus den Werten
## an den Gefangenen zu Einsatzbeginn, mindestens ein Mensch, höchstens die
## noch nicht vergebenen. Schilder und Karte belegen so keinen Vorrat.
func _teile_gefangene_zu(raum: Raumkarte.Raum) -> void:
	if not raum.gefangenen_fund or raum.gefangene > 0:
		return
	var gruppe: int = maxi(1, roundi(werte.hoelle_gefangene_anteil * gefangene_zu_beginn))
	raum.gefangene = mini(gruppe, gefangene_zu_beginn - _vergeben)
	_vergeben += raum.gefangene
	if raum.gefangene < 1:
		return
	_gefangene_im_raum = _figur_der_gefangenen()
	_gefangene_im_raum.name = "Gefangene"
	# An der Wand stehen keine Säulen, die Feuerschale steht in der Ecke.
	_gefangene_im_raum.position = Vector3(-raum.breite * 0.25, 0.0, 1.2 - raum.tiefe * 0.5)
	_raum_teil(_gefangene_im_raum)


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
	pfahl.material_override = leuchtmaterial(Color(0.25, 0.2, 0.18), 0.0)
	pfahl.position.y = 0.8
	grundform.add_child(pfahl)
	for i in 3:
		var mensch := MeshInstance3D.new()
		var netz := CapsuleMesh.new()
		netz.radius = 0.25
		netz.height = 1.0
		mensch.mesh = netz
		mensch.material_override = leuchtmaterial(Color(0.7, 0.65, 0.58), 0.0)
		mensch.position = Vector3((i - 1) * 0.7, 0.5, 0.45)
		grundform.add_child(mensch)
	return grundform


## Der Offizier erscheint höchstens einmal je Einsatz, rechts vom Ausgang.
## Seine Szene wird erst beim Betreten des ersten Raums mit diesem Fund geladen.
func _zeige_offizier(raum: Raumkarte.Raum) -> void:
	if not raum.offizier_fund or not _offizier_moeglich or _offizier_vergeben:
		return
	_offizier_vergeben = true
	raum.offizier = true
	_offizier_im_raum = _figur_in_ketten(_lade_kettenszene(werte.hoelle_offizier_figur))
	if _offizier_im_raum == null:
		_offizier_im_raum = _grundform_offizier()
	_offizier_im_raum.name = "Offizier"
	_offizier_im_raum.position = Vector3(raum.breite * 0.25, 0.0, 1.2 - raum.tiefe * 0.5)
	_raum_teil(_offizier_im_raum)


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


## Erst beim Betreten des ersten Raums mit Legendenfund bestimmt die Welt, welche
## Legende verfügbar ist (Welt.verfuegbare_legende()). Ist keine verfügbar, zeigt
## sich keine, auch nicht in späteren Räumen. Schilder und Karte zeigen keine.
## Erst bei einem Fund laden wir die Figur für den Platz rechts neben dem Offizier.
func _zeige_legende(raum: Raumkarte.Raum) -> void:
	if not raum.legenden_fund or _legende_vergeben:
		return
	_legende_vergeben = true
	raum.legende = welt.verfuegbare_legende()
	if raum.legende.is_empty():
		return
	_legende_im_raum = _figur_in_ketten(_lade_kettenszene(werte.hoelle_legende_figur))
	if _legende_im_raum == null:
		_legende_im_raum = _grundform_legende()
	_legende_im_raum.name = "Legende"
	_legende_im_raum.position = Vector3(raum.breite * 0.25 + 2.0, 0.0, 1.2 - raum.tiefe * 0.5)
	_raum_teil(_legende_im_raum)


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


## Solange im Raum gekämpft wird, schickt die Hölle im Abstand
## hoelle_verstaerkung_abstand Verstärkung mit der Stärke ihrer Aufmerksamkeit,
## aufgeteilt auf Imps, Brecher und Hexer wie die Gegner eines Raums
## (Raumkarte.teile_auf()). Sie kündigt sich am Boden an und bringt keine Beute.
func _verstaerke() -> void:
	if _spielzeit < _naechste_verstaerkung:
		return
	_naechste_verstaerkung += werte.hoelle_verstaerkung_abstand
	var staerke: int = aufmerksamkeit()
	if staerke < 1:
		return
	var trupp: Vector3i = Raumkarte.teile_auf(werte, rng, staerke)
	_stelle_gegner_bereit(trupp.x, trupp.y, trupp.z)
	verstaerkungen += 1
	zeige_meldung("Verstärkung: %s" % _gegner_text(trupp.x, trupp.y, trupp.z), 1.5)


func _raum_geraeumt() -> void:
	var raum: Raumkarte.Raum = _raum()
	raum.geraeumt = true
	geraeumt += 1
	energie += raum.energie
	erz += raum.erz
	held.heilen(werte.hoelle_heilung_nach_raum)
	if not raum.gegenstand.is_empty():
		funde.append(raum.gegenstand.duplicate(true))
	# Die Gruppe geht wie das Erz von selbst mit dem Helden.
	if raum.gefangene > 0:
		befreite += raum.gefangene
		gruppen += 1
		if is_instance_valid(_gefangene_im_raum):
			_gefangene_im_raum.visible = false
			_gefangene_im_raum.process_mode = Node.PROCESS_MODE_DISABLED
	# Ebenso der Offizier.
	if raum.offizier:
		offiziere = 1
		if is_instance_valid(_offizier_im_raum):
			_offizier_im_raum.visible = false
			_offizier_im_raum.process_mode = Node.PROCESS_MODE_DISABLED
	# Ebenso die Legende.
	if not raum.legende.is_empty():
		legende = raum.legende
		if is_instance_valid(_legende_im_raum):
			_legende_im_raum.visible = false
			_legende_im_raum.process_mode = Node.PROCESS_MODE_DISABLED
	var fund: String = _fund_text(raum)
	if fund.is_empty():
		zeige_meldung("Raum geräumt · Energie +%s" % _zahl(raum.energie), 1.5)
	else:
		# Kurz und einzeilig, damit weder der Hinweis darunter noch die Karte oben
		# rechts sie verdeckt. Die getragene Beute nennt der Hinweis.
		zeige_meldung("Fund: Energie +%s · %s" % [_zahl(raum.energie), fund], 2.5)
	_gib_raum_frei()
	_aktualisiere_karte()


## Der Raum ist geräumt: Die Ausgänge öffnen sich, die Rückkehr ist möglich.
func _gib_raum_frei() -> void:
	phase = Phase.FREI
	_setze_tore(true)
	_zeige_hinweis("Getragene Beute: Energie %s · Erz %s%s%s%s%s%s\nF – Rückkehr-Ritual: den Kreis %d Sekunden gegen Wellen halten" % [
			_zahl(energie), _zahl(erz), "" if befreite == 0 else " · Befreite: %d" % befreite,
			"" if offiziere == 0 else " · Offizier befreit", "" if legende.is_empty() else " · %s befreit" % legende,
			"" if funde.is_empty() else " · Funde: %d" % funde.size(),
			"" if tore.is_empty() else " · Die Ausgänge sind offen", ceili(ritual_dauer_jetzt())])


func _setze_tore(offen: bool) -> void:
	for tor: StaticBody3D in tore.values():
		tor.visible = not offen
		tor.collision_layer = 0 if offen else Held.EBENE_WELT


func _beginne_ritual() -> void:
	phase = Phase.RITUAL
	# Wer im Ausgang steht, kommt vor das Tor, das sich schließt.
	var halb: Vector2 = Vector2(werte.arena_breite, werte.arena_tiefe) * 0.5 - Vector2.ONE
	held.position.x = clampf(held.position.x, -halb.x, halb.x)
	held.position.z = clampf(held.position.z, -halb.y, halb.y)
	_setze_tore(false)
	_beginne_halten(ritual_dauer_jetzt())
	zeige_meldung("Rückkehr-Ritual", 1.5)


## Das Ritual ist „Halten gegen Wellen“ (einsatz.gd). Ist der Kreis gehalten,
## bleiben die Gegner in der Hölle zurück.
func _ritual(delta: float) -> void:
	var gehalten_bis_zum_ende: bool = _halte(delta, werte.ritual_wellen_abstand, werte.ritual_imps_je_welle,
			werte.ritual_brecher_jede_welle, werte.ritual_hexer_jede_welle)
	_zeige_hinweis("Rückkehr-Ritual: %s" % _halte_text())
	if gehalten_bis_zum_ende:
		_schliesse_ab("erfolg")


func _held_gestorben() -> void:
	_schliesse_ab("tod")


## Meldet den Ausgang der Welt. Was vom Getragenen ankommt, etwa nach einem
## Tod, rechnet die Welt.
func _schliesse_ab(art: String) -> void:
	if phase == Phase.ENDE:
		return
	var meldung: String = "Zurück am Thron" if art == "erfolg" else (
			"Gefallen im Ritual" if phase == Phase.RITUAL else "Gefallen im Kampf")
	phase = Phase.ENDE
	_beende_halten()
	ausgang = Welt.Ausgang.new(art, energie, erz, funde, befreite, offiziere, legende)
	var rucksack_vorher: int = welt.held.rucksack.size()
	var zurueck: String = "Die Beute bleibt in der Hölle." if funde.is_empty() else "Beute und Funde bleiben in der Hölle."
	var endkaempfe_vorher: int = welt.statistik["endkaempfe"]
	fehler = welt.fuehre_aus(option, ausgang)
	var zeilen: PackedStringArray = []
	if not fehler.is_empty():
		meldung = "Ausgang abgelehnt"
		push_error("Die Welt nimmt den Ausgang des Einsatzes %s nicht an: %s" % [option, fehler])
		zeilen.append("Die Welt nimmt den Ausgang nicht an: %s" % fehler)
	elif not welt.ende.is_empty():
		meldung = "Die Welt ist beendet"
		zeilen.append("Weltende: %s. %s" % [StrategieTeil.ENDE_TEXTE.get(welt.ende, welt.ende), zurueck])
	elif welt.statistik["endkaempfe"] > endkaempfe_vorher:
		meldung = "Zum Thron zurückgerufen"
		zeilen.append("Die Front hat die Basis erreicht. %s" % zurueck)
	else:
		zeilen.append("Am Thron kommen an: %s von %s Energie für den Helden und %s von %s Erz für die Basis." % [
				_zahl(ausgang.energie_angekommen), _zahl(energie), _zahl(ausgang.erz_angekommen), _zahl(erz)])
		if not funde.is_empty():
			var angekommen: int = welt.held.rucksack.size() - rucksack_vorher
			zeilen.append("Von %s %s %d am Thron an." % ["1 Fund" if funde.size() == 1 else "%d Funden" % funde.size(),
					"kommt" if angekommen == 1 else "kommen", angekommen])
		if welt.held.regeneration > 0:
			zeilen.append("Der Held regeneriert %s." % ("1 Tag" if welt.held.regeneration == 1 else "%d Tage" % welt.held.regeneration))
	# Auch nach einem Rückruf: Dann kommt keiner der Befreiten an.
	if fehler.is_empty() and befreite > 0:
		zeilen.append("Von %d Befreiten %s %d heim." % [befreite,
				"kehrt" if ausgang.befreite_angekommen == 1 else "kehren", ausgang.befreite_angekommen])
	# Ebenso der Offizier: Nach Tod, Rückruf und Weltende liegt er weiter in Ketten.
	if fehler.is_empty() and offiziere > 0:
		if ausgang.offizier_angekommen > 0:
			zeilen.append("Offizier %d ist befreit und wartet am Thron auf seinen Befehl." % ausgang.offizier_angekommen)
		else:
			zeilen.append("Der befreite Offizier bleibt in der Hölle in Ketten.")
	# Ebenso die Legende.
	if fehler.is_empty() and not legende.is_empty():
		if ausgang.legende_angekommen.is_empty():
			zeilen.append("%s bleibt in der Hölle in Ketten." % legende)
		else:
			zeilen.append("%s ist befreit und wartet am Thron auf seinen Befehl." % ausgang.legende_angekommen)
	if _eigene_welt:
		zeilen.append("R: neuer Einsatz")
	zeige_meldung(meldung, INF)
	_zeige_hinweis("\n".join(zeilen))
	beendet.emit(ausgang)


func _gegner_text(imps: int, brecher: int, hexer: int, glutwaechter: int = 0) -> String:
	var text: String = "1 Imp" if imps == 1 else "%d Imps" % imps
	if brecher > 0:
		text += ", %d Brecher" % brecher
	if hexer > 0:
		text += ", %d Hexer" % hexer
	if glutwaechter > 0:
		text += ", %d Glutwächter" % glutwaechter
	return text


## Was das Schild über einem Ausgang und die Karte von einem Raum zeigen: nur,
## ob er geräumt ist oder der Held darin kämpft. Gegner, Beute und Gegenstand
## eines Raums sieht der Held erst darin.
func _raum_text(raum: Raumkarte.Raum) -> String:
	if raum.geraeumt:
		return "geräumt"
	return "Kampf" if raum.platz == platz else "?"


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


func _info_text() -> String:
	var text: String = "Reihe %d   Geräumt %d   Energie %s   Erz %s" % [platz.y + 1, geraeumt, _zahl(energie), _zahl(erz)]
	if befreite > 0:
		text += "   Befreite %d" % befreite
	if offiziere > 0:
		text += "   Offizier"
	if not legende.is_empty():
		text += "   " + legende
	if fehler.is_empty():
		text += "   Aufmerksamkeit %d" % aufmerksamkeit()
	return text + "   Zeit " + _zeit_text()


func _hilfe_text() -> String:
	return "%s · F: Rückkehr-Ritual%s · Esc: beenden" % [HILFE_KAMPF, " · R: neuer Einsatz" if _eigene_welt else ""]


func _eingaben_anlegen() -> void:
	super()
	_taste_anlegen("rueckkehr", [KEY_F])


func _baue_raum() -> void:
	tore.clear()
	super()


## Eine Wand mit Nachbarraum bekommt in der Mitte einen Ausgang: zwei
## Wandstücke, dazwischen ein Tor und darüber ein Schild, das einen geräumten
## Raum dahinter nennt. Das Tor ist zu, bis der Raum freigegeben wird.
func _baue_wand(seite: Seite, ort: Vector3, groesse: Vector3, material: Material) -> void:
	if not fehler.is_empty() or not _raum().nachbarn.has(seite):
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
	schild.text = _raum_text(karte.raum(_raum().nachbarn[seite]))
	schild.font_size = 40
	schild.outline_size = 10
	schild.pixel_size = 0.012
	schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	schild.no_depth_test = true
	schild.modulate = Color(1.0, 0.85, 0.6)
	schild.position = Vector3(ort.x, WAND_HOEHE + 1.2, ort.z)
	_raum_teil(schild)


## Oben rechts die Karte.
func _baue_anzeige() -> void:
	super()
	if fehler.is_empty():
		# Auch Energie, Erz und Gegenstand zusammen passen neben die Karte.
		_meldung.add_theme_font_size_override("font_size", 32)
		_baue_karte(_anzeige)


## Die Karte der Höllentiefe: ein Feld je Raum, KARTEN_REIHEN Reihen um den
## Helden, die tiefste oben, so wie sie im Raum hinten liegt.
func _baue_karte(ebene: CanvasLayer) -> void:
	var gitter := GridContainer.new()
	gitter.columns = werte.hoelle_spalten
	gitter.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gitter.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	gitter.offset_left = -24.0
	gitter.offset_right = -24.0
	gitter.offset_top = 20.0
	ebene.add_child(gitter)
	for i in KARTEN_REIHEN * werte.hoelle_spalten:
		var feld: Label = _text(13, Color(0.95, 0.9, 0.85))
		feld.custom_minimum_size = Vector2(76.0, 32.0)
		feld.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		feld.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		gitter.add_child(feld)
		_karten_felder.append(feld)


## Der Raum, den ein Feld der Karte jetzt zeigt. Die Karte wandert mit dem
## Helden: Seine Reihe steht in der Mitte, die vorderste nie höher als unten.
func karten_raum(feld: int) -> Raumkarte.Raum:
	@warning_ignore("integer_division")
	var zeile: int = feld / werte.hoelle_spalten
	var unterste: int = maxi(0, platz.y - 1)
	return karte.raum(Vector2i(feld % werte.hoelle_spalten, unterste + KARTEN_REIHEN - 1 - zeile))


## Die Karte zeigt die Lage der Räume, nicht ihren Inhalt: grau die geräumten,
## rot die Räume, in die ein Ausgang aus einem betretenen Raum führt, hell
## umrandet den Raum des Helden.
func _aktualisiere_karte() -> void:
	for i in _karten_felder.size():
		var raum: Raumkarte.Raum = karten_raum(i)
		var erreichbar: bool = raum.platz == platz
		for nachbar: Vector2i in raum.nachbarn.values():
			erreichbar = erreichbar or karte.raum(nachbar).geraeumt or nachbar == platz
		var flaeche := StyleBoxFlat.new()
		flaeche.bg_color = Color(0.05, 0.04, 0.04, 0.6)
		if raum.geraeumt:
			flaeche.bg_color = Color(0.16, 0.18, 0.2, 0.85)
		elif erreichbar:
			flaeche.bg_color = Color(0.36, 0.08, 0.05, 0.85)
		if raum.platz == platz:
			flaeche.set_border_width_all(3)
			flaeche.border_color = Color(1.0, 0.85, 0.6)
		_karten_felder[i].text = _raum_text(raum)
		_karten_felder[i].add_theme_stylebox_override("normal", flaeche)
