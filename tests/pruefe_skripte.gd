extends SceneTree
## Prüft jedes Skript des Projekts einzeln und endet mit Exit-Code 1, sobald
## eines einen Fehler meldet.
##
##   godot --headless --path . --script res://tests/pruefe_skripte.gd
##
## Godot liest beim Laden des Projekts nur die Skripte, die eine Szene braucht.
## Ein Fehler in einer anderen Datei fällt dort nicht auf. Deshalb startet diese
## Prüfung Godot je .gd-Datei mit --check-only. Zusammen mit den Warnungen, die
## project.godot zu Fehlern macht (untyped_declaration, unsafe_method_access),
## findet sie auch Aufrufe von Methoden, die es nicht gibt.
##
## Das Skript erbt bewusst nicht von test_basis.gd: Es soll auch dann laufen,
## wenn ein anderes Skript des Projekts kaputt ist.


func _initialize() -> void:
	var projekt: String = ProjectSettings.globalize_path("res://")
	# Ohne Import kennt Godot keine Klasse der Skripte (class_name), und fast
	# jede Datei scheiterte an "Could not find type". Den Ordner .godot legt
	# nur der Import an.
	if not DirAccess.dir_exists_absolute(projekt.path_join(".godot")):
		printerr("Das Projekt ist noch nicht importiert. Zuerst: godot --headless --path . --import")
		quit(1)
		return
	var skripte: PackedStringArray = []
	var fehler: int = 0
	if not _sammle("res://", skripte):
		fehler += 1
	for skript: String in skripte:
		var ausgabe: Array = []
		var code: int = OS.execute(OS.get_executable_path(),
				["--headless", "--path", projekt, "--check-only", "--script", skript], ausgabe, true)
		var meldungen: String = _ohne_kopfzeile("".join(ausgabe))
		# Der Exit-Code allein reicht nicht: Scheitert ein Skript nur, weil ein
		# anderes kaputt ist, von dem es abhängt, endet Godot mit Code 0.
		if code == 0 and not meldungen.contains("SCRIPT ERROR"):
			print("  ok      ", skript)
			continue
		fehler += 1
		printerr("  FEHLER  %s (Exit-Code %d)" % [skript, code])
		if not meldungen.is_empty():
			printerr(meldungen.indent("          "))
	print("%d Skripte, %d Fehler" % [skripte.size(), fehler])
	quit(1 if fehler > 0 else 0)


## Sammelt alle .gd-Dateien unterhalb von `ordner`, sortiert. Ordner mit Punkt
## am Anfang (.godot, .git) gehören nicht zum Projekt. Liefert false, wenn sich
## ein Ordner nicht lesen lässt.
func _sammle(ordner: String, skripte: PackedStringArray) -> bool:
	var verzeichnis := DirAccess.open(ordner)
	if verzeichnis == null:
		printerr("  FEHLER  Ordner nicht lesbar: %s (%s)" % [ordner, error_string(DirAccess.get_open_error())])
		return false
	var vollstaendig: bool = true
	for datei: String in verzeichnis.get_files():
		if datei.get_extension() == "gd":
			skripte.append(ordner.path_join(datei))
	for unterordner: String in verzeichnis.get_directories():
		if not unterordner.begins_with(".") and not _sammle(ordner.path_join(unterordner), skripte):
			vollstaendig = false
	return vollstaendig


## Entfernt die Zeile, mit der sich Godot bei jedem Start meldet, und Leerzeilen.
func _ohne_kopfzeile(text: String) -> String:
	var zeilen: PackedStringArray = []
	for zeile: String in text.split("\n"):
		zeile = zeile.strip_edges(false, true)
		if not zeile.is_empty() and not zeile.begins_with("Godot Engine v"):
			zeilen.append(zeile)
	return "\n".join(zeilen)
