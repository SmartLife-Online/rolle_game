extends SceneTree
## Start im gewünschten Stockwerk und optional mit abweichender Augenhöhe.
## godot --path . --script res://werkzeuge/stockwerk_probe.gd -- --stockwerk 3 --augenhoehe 2 --spielen

const PFAD: String = "user://stockwerk_probe.spielstand"
const MESSORDNER: String = "spielzeiten_stockwerk_probe"
const SEED: int = 4104


func _initialize() -> void:
	var werte := SimWerte.fuer_spiel()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var zahlen: Dictionary[String, int] = {}
	var spielen: bool = false
	var i: int = 0
	while i < args.size():
		var name_arg: String = args[i]
		i += 1
		if name_arg == "--spielen" and not spielen:
			spielen = true
			continue
		if name_arg not in ["--stockwerk", "--augenhoehe"] or zahlen.has(name_arg) or i == args.size():
			printerr("Ungültiges oder doppeltes Argument %s. Aufruf: --stockwerk N [--augenhoehe N] [--spielen]" % name_arg)
			quit(2)
			return
		var eingabe: String = args[i]
		i += 1
		if not eingabe.is_valid_int() or eingabe.length() > 18 or eingabe.to_int() < 1 or eingabe.to_int() > werte.stockwerke:
			printerr("%s erwartet ein Stockwerk von 1 bis %d, erhalten: %s." % [name_arg, werte.stockwerke, eingabe])
			quit(2)
			return
		zahlen[name_arg] = eingabe.to_int()
	if not zahlen.has("--stockwerk"):
		printerr("Es fehlt --stockwerk N.")
		quit(2)
		return
	var stockwerk: int = zahlen["--stockwerk"]
	var ziel: int = zahlen.get("--augenhoehe", stockwerk)
	var welt := Welt.new(werte, SEED, StrategieTeil.PROFIL, Welt.OHNE_BOT, 0)
	if not welt.ende.is_empty() or not werte.ausruestung_aktiv:
		printerr("Keine Probe ohne gültige Welt und aktive Ausrüstung. %s" % welt.ursache)
		quit(1)
		return
	welt.hoelle.stockwerk = stockwerk
	welt.hoelle.tiefstes_stockwerk = stockwerk
	welt.hoelle.waechter_bis = stockwerk - 1
	var held: SimHeld = welt.held
	for platz: String in held.plaetze:
		held.plaetze[platz] = Gegenstand.gewoehnlich(platz, ziel)
	# Die nächstgelegene ganze Stufe wählen, ohne Käufe oder Zeit an der Front.
	var abstand: float = absf(held.augenhoehe() - ziel)
	while held.augenhoehe() < ziel:
		_setze_stufe(held, held.kraft + 1)
		var neu: float = absf(held.augenhoehe() - ziel)
		if neu >= abstand:
			_setze_stufe(held, held.kraft - 1)
			break
		abstand = neu
	welt.abgerechnete_augenhoehe = held.augenhoehe()
	var fehler: String = Spielstand.speichere(welt, PFAD)
	if not fehler.is_empty():
		printerr(fehler)
		quit(1)
		return
	print("Stockwerk %d, Augenhöhe %.2f (Ziel %d), Heldenstufe %d, %s" % [
			stockwerk, held.augenhoehe(), ziel, held.kraft, ProjectSettings.globalize_path(PFAD)])
	if not spielen:
		quit(0)
		return
	var spiel: Spiel = (load("res://spiel/spiel.tscn") as PackedScene).instantiate() as Spiel
	spiel.spielstand_pfad = PFAD
	spiel.messordner_name = MESSORDNER
	spiel.lade_spielstand_beim_start = true
	spiel.ready.connect(_pruefe_start.bind(spiel))
	root.add_child(spiel)


func _pruefe_start(spiel: Spiel) -> void:
	if spiel.welt == null:
		quit(1)
		return
	print("Geladen in Stockwerk %d mit Augenhöhe %.2f." % [spiel.welt.hoelle.stockwerk, spiel.welt.held.augenhoehe()])


func _setze_stufe(held: SimHeld, stufe: int) -> void:
	held.kraft = stufe
	var punkte: int = stufe * SimWerte.HELD_ATTRIBUTPUNKTE_JE_STUFE
	var anzahl: int = held.attribute.size()
	for art: String in held.attribute:
		@warning_ignore("integer_division")
		held.attribute[art] = (punkte + anzahl - 1) / anzahl
		punkte -= held.attribute[art]
		anzahl -= 1
