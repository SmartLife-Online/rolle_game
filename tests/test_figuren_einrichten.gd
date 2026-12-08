extends "res://tests/test_basis.gd"
## Tests des Skripts werkzeuge/figuren_einrichten.gd, ohne echte Assets: Die
## Prüfung meldet die Fehlerfälle, die gespeicherte BoneMap liefert die
## erwarteten Knochennamen, und die .import-Datei nennt Importer, Skelettpfad,
## BoneMap, "Fix Silhouette" mit Filter, das Entfernen von Spuren ohne Zuordnung
## und für FBX Godots eigenen Leser. Der Vergleich mit der Quelldatei läuft an
## winzigen glTF- und FBX-Dateien, die der Test selbst schreibt. Erfundene
## Einträge liegen unter user://, nicht im Projekt.
## Den Import selbst prüft der Prüfmodus des Skripts mit den Assets.
##
## Aufruf: godot --headless --path . --script res://tests/test_figuren_einrichten.gd

const Einrichten := preload("res://werkzeuge/figuren_einrichten.gd")
const SKELETT: String = "Armature/Skeleton3D"
const BONE_MAP: String = "retarget/bone_map"
const FIX_SILHOUETTE: String = "retarget/rest_fixer/fix_silhouette/enable"
const FIX_SILHOUETTE_FILTER: String = "retarget/rest_fixer/fix_silhouette/filter"
const FBX_LESER: String = "fbx/importer"
const OHNE_ZUORDNUNG: String = "retarget/remove_tracks/unmapped_bones"
## Steht für eine .import-Datei, wie Godot sie beim Sichten anlegt.
const ALTE_IMPORT_DATEI: String = "[remap]\n\nimporter=\"scene\"\nuid=\"uid://alt\"\n\n[params]\n\nnodes/root_scale=2.0\n_subresources={}\n"

## Eigener Ordner je Lauf. user:// hängt am Projektnamen und ist für alle
## Sitzungen und Arbeitskopien des Projekts derselbe Ordner. Mit festem Namen
## löschte ein paralleler Lauf die Dateien dieses Tests.
var _ordner: String = "user://test_figuren_einrichten_%d" % OS.get_process_id()


func _lauf() -> void:
	_raeume_auf()
	DirAccess.make_dir_recursive_absolute(_ordner)
	_teste_liste()
	_teste_schreiben_figur()
	_teste_schreiben_bibliothek()
	_teste_schreiben_fbx()
	_teste_ersetzt_vorhandene_import_datei()
	_teste_fehlende_datei()
	_teste_unbekannter_profilknochen()
	_teste_fehlender_pflichtknochen()
	_teste_doppelter_knochen()
	_teste_quelldatei()
	_teste_quelldatei_fbx()
	_teste_pruefung_der_bibliothek()
	_raeume_auf()


## Die echte Liste ist bis auf die Dateien selbst gültig, auch ohne Assets, und
## alles, was das Skript erzeugt, landet unter assets/ und damit nicht im Git.
func _teste_liste() -> void:
	var liste: Array[Einrichten.Eintrag] = Einrichten.eintraege()
	var gueltig: bool = not liste.is_empty()
	var unter_assets: bool = true
	for eintrag: Einrichten.Eintrag in liste:
		var kopie := _eintrag("liste.glb", eintrag.art, eintrag.knochen, eintrag.fix_silhouette)
		kopie.skelett = eintrag.skelett
		gueltig = gueltig and Einrichten.fehler_im_eintrag(kopie).is_empty()
		unter_assets = unter_assets and eintrag.pfad.begins_with("res://assets/")
	pruefe(gueltig, "Die Knochentabellen der echten Liste sind gültig")
	pruefe(unter_assets, "Jede Datei der echten Liste liegt unter res://assets/")


func _teste_schreiben_figur() -> void:
	var eintrag := _eintrag("figur.glb", Einrichten.Art.FIGUR, _knochen_mixamo(), true)
	pruefe(Einrichten.schreibe_eintrag(eintrag).is_empty(), "Ein gültiger Eintrag mit Mixamo-Namen wird ohne Fehler geschrieben")
	var karten_pfad: String = Einrichten.pfad_der_knochenkarte(eintrag.pfad)
	var karte := ResourceLoader.load(karten_pfad, "", ResourceLoader.CACHE_MODE_IGNORE) as BoneMap
	pruefe(karte != null and karte.profile is SkeletonProfileHumanoid, "Die gespeicherte BoneMap lädt und nutzt das Humanoid-Profil")
	if karte != null:
		pruefe(karte.get_skeleton_bone_name("Hips") == &"mixamorig_Hips",
				"Die BoneMap nennt für Hips mixamorig_Hips statt mixamorig:Hips")
		pruefe(karte.get_skeleton_bone_name("LeftUpperArm") == &"mixamorig_LeftArm"
				and karte.get_skeleton_bone_name("RightFoot") == &"mixamorig_RightFoot",
				"Die BoneMap nennt die Knochen aus der Tabelle")
		pruefe(karte.get_skeleton_bone_name("Jaw") == &"", "Ein Profilknochen ohne Eintrag bleibt ohne Zuordnung")
	var einstellungen: Dictionary = _einstellungen(eintrag, "scene", "Figur")
	var karte_im_import := einstellungen.get(BONE_MAP) as BoneMap
	pruefe(karte_im_import != null and karte_im_import.resource_path == karten_pfad,
			"Die .import-Datei verweist auf die gespeicherte BoneMap")
	pruefe(einstellungen.get(FIX_SILHOUETTE) == true, "Die .import-Datei schaltet Fix Silhouette ein")
	var filter: Array = einstellungen.get(FIX_SILHOUETTE_FILTER, [])
	pruefe(filter.size() == 4 and &"LeftFoot" in filter and &"RightFoot" in filter and &"LeftToes" in filter
			and &"RightToes" in filter, "Fix Silhouette lässt Füße und Zehen aus")
	pruefe(einstellungen.get(OHNE_ZUORDNUNG) == true, "Die .import-Datei der Figur entfernt Spuren auf Knochen ohne Zuordnung")
	pruefe(not _import_datei(eintrag).has_section_key("params", FBX_LESER),
			"Die .import-Datei einer glTF-Datei nennt keinen Leser für FBX")


func _teste_schreiben_bibliothek() -> void:
	var eintrag := _eintrag("bibliothek.glb", Einrichten.Art.BIBLIOTHEK, _knochen_mixamo(), false)
	pruefe(Einrichten.schreibe_eintrag(eintrag).is_empty(), "Eine Bibliothek wird ohne Fehler geschrieben")
	var einstellungen: Dictionary = _einstellungen(eintrag, "animation_library", "Bibliothek")
	pruefe(einstellungen.get(BONE_MAP) is BoneMap and einstellungen.get(FIX_SILHOUETTE) == false,
			"Die .import-Datei der Bibliothek nennt die BoneMap und lässt Fix Silhouette aus")
	pruefe(einstellungen.get(OHNE_ZUORDNUNG) == true,
			"Die .import-Datei der Bibliothek entfernt Spuren auf Knochen ohne Zuordnung")
	pruefe(not einstellungen.has(FIX_SILHOUETTE_FILTER), "Ohne Fix Silhouette steht kein Filter in der .import-Datei")


## Eine FBX-Datei braucht in der .import-Datei Godots eigenen Leser, als Figur
## und als Bibliothek. Ohne die Zeile sucht der Import das Programm FBX2glTF.
func _teste_schreiben_fbx() -> void:
	var figur := _eintrag("figur.fbx", Einrichten.Art.FIGUR, _knochen_mixamo(), true)
	pruefe(Einrichten.schreibe_eintrag(figur).is_empty(), "Eine Figur als FBX wird ohne Fehler geschrieben")
	var einstellungen: Dictionary = _einstellungen(figur, "scene", "FBX-Figur")
	pruefe(_import_datei(figur).get_value("params", FBX_LESER, -1) == 0,
			"Die .import-Datei der FBX-Figur wählt Godots eigenen Leser")
	pruefe(einstellungen.get(BONE_MAP) is BoneMap and einstellungen.get(FIX_SILHOUETTE) == true,
			"Die .import-Datei der FBX-Figur nennt BoneMap und Fix Silhouette")
	var bibliothek := _eintrag("bewegung.FBX", Einrichten.Art.BIBLIOTHEK, _knochen_mixamo(), false)
	Einrichten.schreibe_eintrag(bibliothek)
	_einstellungen(bibliothek, "animation_library", "FBX-Bibliothek")
	pruefe(_import_datei(bibliothek).get_value("params", FBX_LESER, -1) == 0,
			"Die Endung .FBX in Großbuchstaben wählt denselben Leser")


func _teste_ersetzt_vorhandene_import_datei() -> void:
	var eintrag := _eintrag("gesichtet.glb", Einrichten.Art.BIBLIOTHEK, _knochen_mixamo(), false)
	_schreibe(Einrichten.pfad_der_import_datei(eintrag.pfad), ALTE_IMPORT_DATEI)
	Einrichten.schreibe_eintrag(eintrag)
	var datei := ConfigFile.new()
	var gelesen: bool = datei.load(Einrichten.pfad_der_import_datei(eintrag.pfad)) == OK
	pruefe(gelesen and datei.get_value("remap", "importer", "") == "animation_library"
			and not datei.has_section_key("remap", "uid") and not datei.has_section_key("params", "nodes/root_scale"),
			"Eine vorhandene .import-Datei wird vollständig ersetzt")


func _teste_fehlende_datei() -> void:
	var eintrag := Einrichten.Eintrag.new(_ordner.path_join("gibt_es_nicht.glb"), Einrichten.Art.FIGUR, SKELETT,
			_knochen_mixamo(), false)
	var fehler: PackedStringArray = Einrichten.schreibe_eintrag(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0], "Eine fehlende Datei wird mit ihrem Pfad gemeldet")
	pruefe(_nichts_geschrieben(eintrag), "Für eine fehlende Datei entsteht weder BoneMap noch .import-Datei")


func _teste_unbekannter_profilknochen() -> void:
	var knochen: Dictionary[String, String] = _knochen_mixamo()
	knochen["LeftWing"] = "mixamorig:LeftWing"
	var eintrag := _eintrag("fluegel.glb", Einrichten.Art.FIGUR, knochen, false)
	var fehler: PackedStringArray = Einrichten.schreibe_eintrag(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and "LeftWing" in fehler[0],
			"Ein Profilknochen, den es nicht gibt, wird mit Datei und Knochen gemeldet")
	pruefe(_nichts_geschrieben(eintrag), "Für einen unbekannten Profilknochen entsteht weder BoneMap noch .import-Datei")


func _teste_fehlender_pflichtknochen() -> void:
	var knochen: Dictionary[String, String] = _knochen_mixamo()
	knochen.erase("LeftUpperArm")
	var eintrag := _eintrag("ohne_oberarm.glb", Einrichten.Art.FIGUR, knochen, false)
	var import_pfad: String = Einrichten.pfad_der_import_datei(eintrag.pfad)
	_schreibe(import_pfad, ALTE_IMPORT_DATEI)
	var fehler: PackedStringArray = Einrichten.fehler_im_eintrag(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and "LeftUpperArm" in fehler[0],
			"Ein fehlender Pflichtknochen wird mit Datei und Knochen gemeldet")
	pruefe(Einrichten.schreibe_eintrag(eintrag) == fehler, "Das Schreiben meldet denselben Fehler")
	pruefe(FileAccess.get_file_as_string(import_pfad) == ALTE_IMPORT_DATEI
			and not FileAccess.file_exists(Einrichten.pfad_der_knochenkarte(eintrag.pfad)),
			"Bei einem Fehler bleibt eine vorhandene .import-Datei unverändert, und es entsteht keine BoneMap")
	# Ein freiwilliger Knochen darf fehlen.
	knochen = _knochen_mixamo()
	knochen.erase("Neck")
	pruefe(Einrichten.fehler_im_eintrag(_eintrag("ohne_hals.glb", Einrichten.Art.FIGUR, knochen, false)).is_empty(),
			"Ein fehlender freiwilliger Knochen ist kein Fehler")


func _teste_doppelter_knochen() -> void:
	var knochen: Dictionary[String, String] = _knochen_mixamo()
	knochen["RightHand"] = knochen["LeftHand"]
	var eintrag := _eintrag("doppelt.glb", Einrichten.Art.FIGUR, knochen, false)
	var fehler: PackedStringArray = Einrichten.schreibe_eintrag(eintrag)
	pruefe(fehler.size() == 1 and "LeftHand" in fehler[0] and "RightHand" in fehler[0],
			"Ein Knochen mit zwei Profilknochen wird mit beiden gemeldet")
	pruefe(_nichts_geschrieben(eintrag), "Für eine doppelte Zuordnung entsteht weder BoneMap noch .import-Datei")


## Der Vergleich der Knochentabelle mit den Knochen der Quelldatei.
func _teste_quelldatei() -> void:
	var knochen: Dictionary[String, String] = _knochen_mixamo()
	var eintrag := Einrichten.Eintrag.new(_schreibe_gltf("mixamo.gltf", knochen.values()), Einrichten.Art.FIGUR,
			SKELETT, knochen, false)
	pruefe(Einrichten.fehler_in_der_quelldatei(eintrag).is_empty(),
			"Eine Tabelle, deren Knochen alle in der Datei vorkommen, ist ohne Fehler")

	# Godot ersetzt den Doppelpunkt erst beim Import. Tabelle und Datei dürfen
	# ihn deshalb beide tragen oder beide nicht.
	var mit_unterstrich: Array[String] = []
	for name_in_der_datei: String in knochen.values():
		mit_unterstrich.append(Einrichten.knochenname(name_in_der_datei))
	eintrag.pfad = _schreibe_gltf("unterstrich.gltf", mit_unterstrich)
	pruefe(Einrichten.fehler_in_der_quelldatei(eintrag).is_empty(),
			"Doppelpunkt und Unterstrich im Knochennamen gelten als gleich")

	eintrag.pfad = _schreibe_gltf("tippfehler.gltf", knochen.values())
	knochen["LeftUpperArm"] = "mixamorig:LeftArmX"
	var fehler: PackedStringArray = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and "LeftUpperArm" in fehler[0]
			and "mixamorig_LeftArmX" in fehler[0],
			"Ein Knochen der Tabelle, den die Datei nicht hat, wird mit Datei, Profilknochen und Knochenname gemeldet")

	# Die Knochen stimmen, aber der Skelettpfad zeigt ins Leere.
	knochen = _knochen_mixamo()
	eintrag = Einrichten.Eintrag.new(_schreibe_gltf("skelettpfad.gltf", knochen.values()), Einrichten.Art.BIBLIOTHEK,
			"Armature/Skelett", knochen, false)
	fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and "Armature/Skelett" in fehler[0],
			"Ein falscher Skelettpfad wird mit Datei und Skelettpfad gemeldet")
	eintrag.skelett = "Armature"
	fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0], "Ein Skelettpfad auf einen Knoten, der kein Skelett ist, wird gemeldet")

	# Diese Pfade führen zum Skelett, der Import erkennt sie als Schlüssel aber
	# nicht. Die Meldung nennt neben dem falschen Pfad auch den richtigen, also
	# kommt SKELETT darin öfter vor als im falschen Pfad allein.
	for schreibweise: String in ["./" + SKELETT, "Armature//Skeleton3D", SKELETT + "/", SKELETT + ":Hips"]:
		eintrag.skelett = schreibweise
		fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
		pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and schreibweise in fehler[0]
				and fehler[0].count(SKELETT) > schreibweise.count(SKELETT),
				"Der Skelettpfad %s wird mit der richtigen Schreibweise %s gemeldet" % [schreibweise, SKELETT])
	eintrag.skelett = SKELETT

	var ohne_skelett: Array[String] = []
	eintrag.pfad = _schreibe_gltf("ohne_skelett.gltf", ohne_skelett)
	fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0], "Eine Datei ohne Skelett wird gemeldet")

	# Godot meldet hier selbst einen Fehler der Engine, das gehört zum Fall.
	eintrag = _eintrag("kein_gltf.glb", Einrichten.Art.FIGUR, _knochen_mixamo(), false)
	fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0], "Eine Datei, die sich nicht lesen lässt, wird gemeldet")


## Derselbe Vergleich an FBX-Dateien, gelesen mit Godots eigenem Leser.
func _teste_quelldatei_fbx() -> void:
	var knochen: Dictionary[String, String] = _knochen_mixamo()
	var eintrag := Einrichten.Eintrag.new(_schreibe_fbx("mixamo.fbx", knochen.values()), Einrichten.Art.FIGUR,
			SKELETT, knochen, true)
	pruefe(Einrichten.fehler_in_der_quelldatei(eintrag).is_empty(),
			"Eine FBX-Datei, deren Skelett alle Knochen der Tabelle hat, ist ohne Fehler")

	knochen["LeftUpperArm"] = "mixamorig:LeftArmX"
	var fehler: PackedStringArray = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and "LeftUpperArm" in fehler[0]
			and "mixamorig_LeftArmX" in fehler[0],
			"Ein Knochen der Tabelle, den die FBX-Datei nicht hat, wird mit Datei, Profilknochen und Knochenname gemeldet")

	eintrag.knochen = _knochen_mixamo()
	eintrag.skelett = "Armature/Skelett"
	fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and "Armature/Skelett" in fehler[0],
			"Ein falscher Skelettpfad in einer FBX-Datei wird mit Datei und Skelettpfad gemeldet")

	# Godot meldet hier selbst zwei Fehler der Engine, das gehört zum Fall.
	eintrag = _eintrag("kein_fbx.fbx", Einrichten.Art.FIGUR, _knochen_mixamo(), false)
	fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and "FBX" in fehler[0],
			"Eine FBX-Datei, die sich nicht lesen lässt, wird gemeldet")

	eintrag = _eintrag("modell.obj", Einrichten.Art.FIGUR, _knochen_mixamo(), false)
	fehler = Einrichten.fehler_in_der_quelldatei(eintrag)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0] and ".obj" in fehler[0],
			"Eine Datei mit einer anderen Endung wird mit Datei und Endung gemeldet")


## Der Prüfmodus für Bibliotheken, an Bibliotheken aus dem Speicher: Jede Spur
## muss auf einen Profilknochen des gemeinsamen Skeletts zeigen.
func _teste_pruefung_der_bibliothek() -> void:
	var eintrag := _eintrag("pruefmodus.glb", Einrichten.Art.BIBLIOTHEK, _knochen_mixamo(), false)
	pruefe(Einrichten.fehler_in_bibliothek(eintrag, _bibliothek(["%GeneralSkeleton:Hips", "%GeneralSkeleton:LeftUpperArm"])).is_empty(),
			"Eine Bibliothek, deren Spuren alle auf Profilknochen zeigen, ist ohne Fehler")

	# Je falscher Spur eine Meldung, dazu eine mit der Gesamtzahl.
	var fehler: PackedStringArray = Einrichten.fehler_in_bibliothek(eintrag,
			_bibliothek(["%GeneralSkeleton:Hips", "%GeneralSkeleton:thumb_04_leaf_l"]))
	pruefe(fehler.size() == 2 and eintrag.pfad in fehler[0] and "schlag" in fehler[0] and "thumb_04_leaf_l" in fehler[0],
			"Eine Spur auf einen Knochen ohne Profilknochen wird mit Datei, Clip und Pfad gemeldet")
	fehler = Einrichten.fehler_in_bibliothek(eintrag, _bibliothek(["Armature/Skeleton3D:Hips"]))
	pruefe(fehler.size() == 2 and "Armature/Skeleton3D:Hips" in fehler[0],
			"Eine Spur, die nicht auf %GeneralSkeleton zeigt, wird gemeldet")

	fehler = Einrichten.fehler_in_bibliothek(eintrag, _bibliothek(["/%GeneralSkeleton:Hips"]))
	pruefe(fehler.size() == 2 and "/%GeneralSkeleton:Hips" in fehler[0],
			"Eine absolute Spur /%GeneralSkeleton:Hips wird gemeldet")

	var viele: Array[String] = []
	for i in 40:
		viele.append("%%GeneralSkeleton:schwanz_%d" % i)
	pruefe(Einrichten.fehler_in_bibliothek(eintrag, _bibliothek(viele)).size() == Einrichten.MELDUNGEN_JE_DATEI + 1,
			"Viele falsche Spuren füllen die Ausgabe nicht, die Gesamtzahl steht dabei")

	var keine: Array[String] = []
	fehler = Einrichten.fehler_in_bibliothek(eintrag, _bibliothek(keine))
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0], "Eine Bibliothek ohne eine einzige Spur wird gemeldet")
	fehler = Einrichten.fehler_in_bibliothek(eintrag, AnimationLibrary.new())
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0], "Eine Bibliothek ohne Animation wird gemeldet")
	fehler = Einrichten.fehler_in_bibliothek(eintrag, null)
	pruefe(fehler.size() == 1 and eintrag.pfad in fehler[0], "Eine Datei, die keine AnimationLibrary ist, wird gemeldet")


## Liefert eine Bibliothek mit der Animation "schlag" und je Pfad einer Spur.
func _bibliothek(spuren: Array[String]) -> AnimationLibrary:
	var animation := Animation.new()
	for pfad: String in spuren:
		animation.track_set_path(animation.add_track(Animation.TYPE_ROTATION_3D), NodePath(pfad))
	var bibliothek := AnimationLibrary.new()
	bibliothek.add_animation("schlag", animation)
	return bibliothek


## Schreibt eine glTF-Datei, die nur ein Skelett aus den genannten Knochen
## enthält, als Kette unter dem Knoten Armature, und liefert ihren Pfad.
func _schreibe_gltf(datei: String, knochennamen: Array) -> String:
	var knoten: Array[Dictionary] = [{"name": "Armature"}]
	var gelenke: Array[int] = []
	for knochen: String in knochennamen:
		knoten[-1]["children"] = [knoten.size()]
		gelenke.append(knoten.size())
		knoten.append({"name": knochen})
	var inhalt: Dictionary = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": knoten}
	if not gelenke.is_empty():
		inhalt["skins"] = [{"joints": gelenke}]
	var pfad: String = _ordner.path_join(datei)
	_schreibe(pfad, JSON.stringify(inhalt))
	return pfad


## Schreibt eine FBX-Datei im Textformat, die nur ein Skelett aus den genannten
## Knochen enthält, als Kette unter dem Knoten Armature, und liefert ihren Pfad.
## Erst das NodeAttribute macht aus einem Knoten einen Knochen.
func _schreibe_fbx(datei: String, knochennamen: Array) -> String:
	var objekte: PackedStringArray = ["\tModel: 1000, \"Model::Armature\", \"Null\" {\n\t}"]
	var verbindungen: PackedStringArray = ["\tC: \"OO\",1000,0"]
	var eltern: int = 1000
	for knochen: String in knochennamen:
		var nummer: int = eltern + 1
		objekte.append("\tModel: %d, \"Model::%s\", \"LimbNode\" {\n\t}" % [nummer, knochen])
		objekte.append("\tNodeAttribute: %d, \"NodeAttribute::\", \"LimbNode\" {\n\t\tTypeFlags: \"Skeleton\"\n\t}" % (nummer + 1000))
		verbindungen.append("\tC: \"OO\",%d,%d" % [nummer, eltern])
		verbindungen.append("\tC: \"OO\",%d,%d" % [nummer + 1000, nummer])
		eltern = nummer
	var pfad: String = _ordner.path_join(datei)
	_schreibe(pfad, "; FBX 7.4.0 project file\nFBXHeaderExtension:  {\n\tFBXHeaderVersion: 1003\n\tFBXVersion: 7400\n}\n"
			+ "Objects:  {\n%s\n}\nConnections:  {\n%s\n}\n" % ["\n".join(objekte), "\n".join(verbindungen)])
	return pfad


func _import_datei(eintrag: Einrichten.Eintrag) -> ConfigFile:
	var datei := ConfigFile.new()
	datei.load(Einrichten.pfad_der_import_datei(eintrag.pfad))
	return datei


## Liest die .import-Datei eines Eintrags wie Godot, prüft Importer und
## Skelettpfad und liefert die Einstellungen des Skeletts.
func _einstellungen(eintrag: Einrichten.Eintrag, importer: String, was: String) -> Dictionary:
	var datei := ConfigFile.new()
	var gelesen: bool = datei.load(Einrichten.pfad_der_import_datei(eintrag.pfad)) == OK
	pruefe(gelesen and datei.get_value("remap", "importer", "") == importer,
			"Die .import-Datei der %s lässt sich lesen und nennt den Importer %s" % [was, importer])
	var unter: Dictionary = datei.get_value("params", "_subresources", {})
	var knoten: Dictionary = unter.get("nodes", {})
	pruefe(knoten.size() == 1 and knoten.has("PATH:" + eintrag.skelett),
			"Die .import-Datei der %s nennt genau den Skelettpfad" % was)
	var einstellungen: Dictionary = knoten.get("PATH:" + eintrag.skelett, {})
	return einstellungen


## Legt eine erfundene Datei unter user:// an und liefert ihren Eintrag. Die
## Prüfung liest die Datei nicht, sie muss nur da sein.
func _eintrag(datei: String, art: Einrichten.Art, knochen: Dictionary[String, String],
		fix_silhouette: bool) -> Einrichten.Eintrag:
	var pfad: String = _ordner.path_join(datei)
	_schreibe(pfad, "kein echtes Modell")
	return Einrichten.Eintrag.new(pfad, art, SKELETT, knochen, fix_silhouette)


## Knochentabelle mit den Namen von Mixamo, samt Doppelpunkt wie in der Datei.
func _knochen_mixamo() -> Dictionary[String, String]:
	var knochen: Dictionary[String, String] = {
		"Hips": "mixamorig:Hips",
		"Spine": "mixamorig:Spine",
		"Chest": "mixamorig:Spine1",
		"UpperChest": "mixamorig:Spine2",
		"Neck": "mixamorig:Neck",
		"Head": "mixamorig:Head",
	}
	var je_seite: Dictionary[String, String] = {
		"Shoulder": "Shoulder",
		"UpperArm": "Arm",
		"LowerArm": "ForeArm",
		"Hand": "Hand",
		"UpperLeg": "UpLeg",
		"LowerLeg": "Leg",
		"Foot": "Foot",
		"Toes": "ToeBase",
	}
	for seite: String in ["Left", "Right"]:
		for teil: String in je_seite:
			knochen[seite + teil] = "mixamorig:" + seite + je_seite[teil]
	return knochen


func _nichts_geschrieben(eintrag: Einrichten.Eintrag) -> bool:
	return not FileAccess.file_exists(Einrichten.pfad_der_import_datei(eintrag.pfad)) \
			and not FileAccess.file_exists(Einrichten.pfad_der_knochenkarte(eintrag.pfad))


func _schreibe(pfad: String, text: String) -> void:
	var datei := FileAccess.open(pfad, FileAccess.WRITE)
	if datei == null:
		push_error("Der Test kann %s nicht schreiben: %s" % [pfad, error_string(FileAccess.get_open_error())])
		return
	datei.store_string(text)
	datei.close()


## Entfernt den Ordner dieses Laufs unter user:// samt Inhalt.
func _raeume_auf() -> void:
	var ordner := DirAccess.open(_ordner)
	if ordner == null:
		return
	for datei: String in ordner.get_files():
		ordner.remove(datei)
	DirAccess.remove_absolute(_ordner)
