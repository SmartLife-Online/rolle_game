class_name VerteidigungsEinsatz
extends Einsatz
## Der Verteidigungseinsatz am Durchbruch: Der Held hält an der Front einen
## Kreis gegen Wellen aus Imps, Brechern und Hexern. Die Zeit läuft nur, solange
## er im Kreis steht. Hält er ihn lange genug, meldet der Einsatz Erfolg an die
## Welt. Fällt er, meldet der Einsatz den Tod des Helden. Mit der gehaltenen
## Zeit gewinnt der Held Energie, weniger als in der Hölle (energie()).
##
## Die Wellen folgen der Mischung des Heers am Durchbruch: Die Art jeder Rolle
## kommt mit ihrem Anteil gewichtet (Einsatz._halte()), der Hinweis nennt die
## verstärkte Art.
##
## Die Anbindung an die Welt und das Halten des Kreises kommen aus einsatz.gd,
## Kampf, Figuren und Raum aus der Kampf-Probe. Alle Werte stehen im Abschnitt
## „Verteidigung am Durchbruch“ von kampf_werte.gd. Der Einsatz spielt eine
## Option „verteidigen“ aus Welt.optionen_held(). Auf den Seitenmauern stehen
## die Wachen und die Bogenschützen der Trupps vor Ort.
##
## Ohne gesetzte Welt beginnt eine neue mit einem offenen Durchbruch im ersten
## Abschnitt.

## „Mehr Brecher als sonst“: die Art, von der mehr kommt als aus einem
## ausgewogenen Heer. Leer, wenn keine Rolle das Heer führt.
var _verstaerkt: String = ""
var _salve: Mauersalve


func _ready() -> void:
	_lege_welt_an()
	if _eigene_welt:
		welt.front.oeffne_durchbruch(welt.front.abschnitte[0])
		option = Option.new("verteidigen", 0)
	fehler = _pruefe_auftrag()
	super()
	_baue_haltekreis(werte.verteidigung_radius)
	if not fehler.is_empty():
		_melde_fehlstart()
		return
	_besetze_mauer(welt.front.abschnitte[option.ziel].ort)
	# Erst die Ersatzarten zusammenfassen. Hinweis und Rest je Welle
	# beziehen sich beide auf diese drei Summen.
	var anteile: Dictionary[String, float] = welt.front.sicht(welt.front.abschnitte[option.ziel], true).anteile
	for rolle in SimWerte.KERNROLLEN:
		halte_mischung[rolle] = anteile[rolle]
	if anteile.has("belagerung"):
		halte_mischung["fussvolk"] += anteile["belagerung"]
	if anteile.has("unterstuetzung"):
		halte_mischung["fernkampf"] += anteile["unterstuetzung"]
	if anteile.has("flieger"):
		halte_mischung["schnelle"] += anteile["flieger"]
	var leit: String = Front.leitrolle(halte_mischung)
	if halte_mischung[leit] * SimWerte.KERNROLLEN.size() > 1.0 + STUECK_TOLERANZ:
		_verstaerkt = "Mehr %s als sonst" % StrategieTeil.DAEMONEN_NAMEN[leit]
	_beginne_halten(werte.verteidigung_dauer)
	zeige_meldung("Durchbruch in Abschnitt %d" % (option.ziel + 1), 1.5)


## Je Trupp ein Paar, höchstens zwei Paare je Art. Für die Salve zählt
## die ganze Stärke vor Ort, von der Reserve nur die beim Durchbruch berechtigte.
func _besetze_mauer(ort: String) -> void:
	var wachen: int = 0
	var schuetzen: int = 0
	var staerke: float = 0.0
	for trupp in welt.front.trupps:
		if not trupp.steht_in(ort) or trupp.staerke <= 0.0:
			continue
		if welt.front.in_reserve(trupp) and trupp not in welt.front.mauern[ort].berechtigt:
			continue
		if trupp.art == SimWerte.SOLDATEN:
			wachen += 1
		elif trupp.art == "bogenschuetzen":
			schuetzen += 1
			staerke += trupp.staerke
	_stelle_soldaten_auf(mini(2, wachen), mini(2, schuetzen))
	if schuetzen > 0:
		_salve = Mauersalve.new(self, mini(2, schuetzen), staerke)


func _stelle_soldaten_auf(paare: int, bogenpaare: int) -> void:
	var pfad: String = werte.verteidigung_soldat_figur
	if paare == 0 or pfad.is_empty():
		return
	var szene := load(pfad) as PackedScene if ResourceLoader.exists(pfad) else null
	if szene == null:
		push_error("Soldat am Durchbruch nicht ladbar: %s" % pfad)
		return
	for i: int in paare * 2:
		var figur: Node = szene.instantiate()
		if not figur is Node3D:
			if figur != null:
				figur.free()
			push_error("Keine 3D-Figur in %s." % pfad)
			return
		var soldat := figur as Node3D
		var bewegung := soldat.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if bewegung == null or not bewegung.has_animation(bewegung.autoplay):
			push_error("Dem Soldaten am Durchbruch fehlt die Wachbewegung in %s." % pfad)
			soldat.free()
			return
		var seite: float = -1.0 if i % 2 == 0 else 1.0
		# Bei gemeinsamer Besetzung bleiben die mittleren Plätze für den Auszug frei.
		var platz: int = i / 2
		if bogenpaare > 0:
			platz = -1 if i < 2 else bogenpaare
		var z: float = -werte.arena_tiefe * 0.5 + 4.0 + platz * 1.65
		soldat.position = Vector3(seite * (werte.arena_breite + WAND_DICKE) * 0.5, WAND_HOEHE, z)
		soldat.rotation.y = -seite * deg_to_rad(54.0)
		_raum_teil(soldat)
		bewegung.seek(bewegung.current_animation_length * i / (paare * 2), true)


## Energie, die der Held bis jetzt gewonnen hat. Sie wächst mit der gehaltenen
## Zeit bis SimWerte.verteidigung_energie für den ganz gehaltenen Kreis.
func energie() -> float:
	if halte_dauer <= 0.0:
		return 0.0
	return welt.werte.verteidigung_energie * clampf(gehalten / halte_dauer, 0.0, 1.0)


func _starte_zufall() -> void:
	rng.seed = hash([welt.seed_wert, welt.tag])
	print("Verteidigungseinsatz gestartet, Welt mit Seed %d, Tag %d" % [welt.seed_wert, welt.tag + 1])


## Leer, wenn die Welt den Einsatz heute anbietet, also der Durchbruch offen
## ist, die Werte spielbar sind und die Mischung des Heers dort gilt.
func _pruefe_auftrag() -> String:
	if option != null and option.art != "verteidigen":
		return "Der Verteidigungseinsatz spielt nur den Einsatz „verteidigen“, nicht %s." % option
	if werte.verteidigung_salven_abstand <= 0.0 or werte.verteidigung_pfeil_tempo <= 0.0 or werte.verteidigung_salven_schaden < 0.0:
		return "Salvenabstand und Pfeiltempo müssen positiv sein, der Salvenschaden darf nicht negativ sein."
	if werte.verteidigung_dauer <= 0.0 or werte.verteidigung_wellen_abstand <= 0.0 or werte.verteidigung_imps_je_welle < 1:
		return "Der Verteidigungseinsatz braucht eine Dauer und einen Wellenabstand über 0 und mindestens einen Imp je Welle " \
				+ "(KampfWerte.verteidigung_dauer = %s, verteidigung_wellen_abstand = %s, verteidigung_imps_je_welle = %d)." % [
				werte.verteidigung_dauer, werte.verteidigung_wellen_abstand, werte.verteidigung_imps_je_welle]
	var grund: String = _pruefe_angebot()
	if not grund.is_empty():
		return grund
	grund = welt.front.pruefe_mischung(welt.front.abschnitte[option.ziel].mischung)
	if not grund.is_empty():
		return "Das Heer am Durchbruch in Abschnitt %d hat keine gültige Mischung. %s" % [option.ziel + 1, grund]
	return ""


func _spiel_laeuft() -> bool:
	return ausgang == null and fehler.is_empty() and super()


func _physics_process(delta: float) -> void:
	super(delta)
	if _salve != null and _spiel_laeuft():
		_salve.schritt(self, delta)


func _spielablauf(delta: float) -> void:
	var gehalten_bis_zum_ende: bool = _halte(delta, werte.verteidigung_wellen_abstand, werte.verteidigung_imps_je_welle,
			werte.verteidigung_brecher_jede_welle, werte.verteidigung_hexer_jede_welle, werte.verteidigung_heilung_je_welle)
	_zeige_hinweis("Durchbruch in Abschnitt %d: %s · Energie %s von %s%s" % [
			option.ziel + 1, _halte_text(), _zahl(energie()), _zahl(welt.werte.verteidigung_energie),
			"" if _verstaerkt.is_empty() else "\n" + _verstaerkt])
	if gehalten_bis_zum_ende:
		_schliesse_ab("erfolg")


func _held_gestorben() -> void:
	_schliesse_ab("tod")


## Meldet den Ausgang der Welt mit der gewonnenen Energie. Ob sich der
## Durchbruch schließt, wie viel Energie nach einem Tod ankommt und wie lange
## der Held regeneriert, rechnet die Welt.
func _schliesse_ab(art: String) -> void:
	if ausgang != null:
		return
	if _salve != null:
		_salve.beenden()
	_beende_halten()
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[option.ziel]
	var nummer: int = abschnitt.nummer + 1
	var linie_vorher: int = abschnitt.linie
	var durchbruch_tage_vorher: int = abschnitt.durchbruch_tage
	var endkaempfe_vorher: int = welt.statistik["endkaempfe"]
	var geschlossene_durchbrueche_vorher: int = welt.statistik["durchbrueche_geschlossen"]
	ausgang = Welt.Ausgang.new(art, energie())
	fehler = welt.fuehre_aus(option, ausgang)
	var meldung: String = "Punkt gehalten" if art == "erfolg" else "Gefallen am Durchbruch"
	var zeilen: PackedStringArray = []
	if not fehler.is_empty():
		meldung = "Ausgang abgelehnt"
		push_error("Die Welt nimmt den Ausgang des Einsatzes %s nicht an: %s" % [option, fehler])
		zeilen.append("Die Welt nimmt den Ausgang nicht an: %s" % fehler)
	elif not welt.ende.is_empty():
		meldung = "Die Welt ist beendet"
		zeilen.append("Weltende: %s." % StrategieTeil.ENDE_TEXTE.get(welt.ende, welt.ende))
	else:
		var endkampf_gewonnen: bool = welt.statistik["endkaempfe"] > endkaempfe_vorher
		var durchbruch_geschlossen: bool = welt.statistik["durchbrueche_geschlossen"] > geschlossene_durchbrueche_vorher
		var linie_gefallen: bool = abschnitt.linie != linie_vorher
		if endkampf_gewonnen:
			zeilen.append("Die Front hat die Basis erreicht. Der Thron ist gehalten.")
		elif linie_gefallen and art == "erfolg":
			meldung = "Linie gefallen"
		elif durchbruch_geschlossen:
			meldung = "Durchbruch geschlossen"
		if durchbruch_geschlossen:
			zeilen.append("Der Durchbruch in Abschnitt %d ist geschlossen." % nummer)
		elif abschnitt.durchbruch_tage > 0:
			zeilen.append("Der Durchbruch in Abschnitt %d bleibt offen, noch %s." % [nummer, _tage(abschnitt.durchbruch_tage)])
		elif linie_gefallen and (not endkampf_gewonnen or durchbruch_tage_vorher != 1):
			zeilen.append("Linie %d von Abschnitt %d ist heute gefallen, der Durchbruch mit ihr." % [linie_vorher + 1, nummer])
		elif endkampf_gewonnen and durchbruch_tage_vorher != 1:
			zeilen.append("Die letzte Linie von Abschnitt %d ist heute gefallen, der Durchbruch mit ihr." % nummer)
		else:
			zeilen.append("Der Durchbruch in Abschnitt %d endet heute von selbst." % nummer)
		# Energie, die im Bild als 0,0 stünde, bekommt keine Zeile.
		var nennenswert: bool = _zahl(ausgang.energie) != _zahl(0.0)
		if nennenswert and ausgang.energie_angekommen < ausgang.energie:
			zeilen.append("Der Held gewinnt %s Energie. Beim Tod gehen %d %% der getragenen Energie verloren." % [
					_zahl(ausgang.energie_angekommen), roundi(100.0 * welt.werte.tod_beute_verlust)])
		elif nennenswert:
			zeilen.append("Der Held gewinnt %s Energie." % _zahl(ausgang.energie))
	if welt.ende.is_empty() and welt.held.regeneration > 0:
		zeilen.append("Der Held regeneriert %s." % _tage(welt.held.regeneration))
	if _eigene_welt:
		zeilen.append("R: neuer Einsatz")
	zeige_meldung(meldung, INF)
	_zeige_hinweis("\n".join(zeilen))
	beendet.emit(ausgang)


func _tage(anzahl: int) -> String:
	return "1 Tag" if anzahl == 1 else "%d Tage" % anzahl


func _info_text() -> String:
	return "Welle %d   Besiegt %d   Energie %s   Zeit %s" % [halte_welle, besiegt_gesamt, _zahl(energie()), _zeit_text()]
