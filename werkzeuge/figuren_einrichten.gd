extends SceneTree
## Richtet den Import von Figuren und Animationsdateien ein: Je Datei aus der
## Liste unten speichert das Skript die Knochenzuordnung (BoneMap mit Godots
## Humanoid-Profil) als .tres neben die Datei und schreibt die .import-Datei
## mit Importer, BoneMap, "Fix Silhouette" und dem Entfernen von Spuren auf
## Knochen ohne Zuordnung. Beides liegt unter assets/ und damit nicht im Git.
## Dieses Skript ist die einzige Quelle der Einstellungen und erzeugt sie
## jederzeit neu. Eine vorhandene .import-Datei ersetzt es. Es liest glTF
## (.glb, .gltf) und FBX (.fbx).
##
##   godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd
##   godot --headless --path . --import
##   godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd -- --pruefen
##
## Der erste Aufruf schreibt, der zweite importiert, der dritte prüft das
## Ergebnis: Das Skelett jeder Figur heißt GeneralSkeleton und hat alle
## Pflichtknochen des Profils, und jede Spur jeder Bibliothek zeigt auf
## %GeneralSkeleton:<Profilknochen>. Jede Figur mit diesem Profil kann die
## Bibliotheken nutzen.
##
## Beide Modi prüfen zuerst den Eintrag und vergleichen Skelettpfad und
## Knochentabelle mit der Quelldatei. Exit-Code 1, sobald eine Datei einen Fehler
## meldet, etwa in einem Klon ohne Assets. Für eine fehlerhafte Datei schreibt
## das Skript nichts. Exit-Code 2 bei einem unbekannten Schalter.

enum Art { FIGUR, BIBLIOTHEK }

## Unter diesem Namen legt Godot das Skelett an, sobald eine BoneMap mit Profil
## gesetzt ist. Die Spuren der Animationen sprechen es als %GeneralSkeleton an.
const SKELETT_NAME: String = "GeneralSkeleton"
## So viele falsche Spuren nennt der Prüfmodus je Datei einzeln, mit Clip und
## Pfad. Dazu kommt immer die Gesamtzahl. Ein falscher Skelettpfad trifft sonst
## jede Spur und füllte die Ausgabe mit Tausenden Zeilen.
const MELDUNGEN_JE_DATEI: int = 5
## Profilknochen, die "Fix Silhouette" auslässt. Ohne diesen Filter kippen die
## Füße einer Figur in A-Pose in jedem Clip nach unten (docs/technischer-test.md,
## T15).
const FIX_SILHOUETTE_FILTER: Array[StringName] = [&"LeftFoot", &"RightFoot", &"LeftToes", &"RightToes"]


## Die Liste: alle Dateien, die dieses Skript einrichtet. Neue Figuren und
## Animationsdateien kommen hier dazu, mit der Knochentabelle ihres Skeletts.
static func eintraege() -> Array[Eintrag]:
	var quaternius: Dictionary[String, String] = knochen_quaternius()
	var tripo: Dictionary[String, String] = knochen_tripo()
	var liste: Array[Eintrag] = [
		Eintrag.new("res://assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf",
				Art.FIGUR, "Armature/Skeleton3D", quaternius, false),
		Eintrag.new("res://assets/animationen/ual1_standard/Unreal-Godot/UAL1_Standard.glb",
				Art.BIBLIOTHEK, "Armature/Skeleton3D", quaternius, false),
		Eintrag.new("res://assets/animationen/ual2_standard/Unreal-Godot/UAL2_Standard.glb",
				Art.BIBLIOTHEK, "Armature/Skeleton3D", quaternius, false),
		# KI-Figuren aus Tripo, in A-Pose (docs/technischer-test.md, T16).
		Eintrag.new("res://assets/figuren/held_tripo/held_tripo_p2.fbx",
				Art.FIGUR, "Armature/Skeleton3D", tripo, true),
		Eintrag.new("res://assets/figuren/kriecher_tripo/kriecher_tripo_p2.fbx",
				Art.FIGUR, "Armature/Skeleton3D", tripo, true),
		Eintrag.new("res://assets/figuren/brecher_tripo/brecher_tripo_p2.fbx",
				Art.FIGUR, "Armature/Skeleton3D", tripo, true),
		# Hexer, wie die drei darüber (docs/technischer-test.md, T50).
		Eintrag.new("res://assets/figuren/hexer_tripo/hexer_tripo_p2.fbx",
				Art.FIGUR, "Armature/Skeleton3D", tripo, true),
		# Clip aus Mixamo, ohne Netz, in T-Pose. Dieselben Knochennamen wie die
		# Figuren aus Tripo (docs/technischer-test.md, T20).
		Eintrag.new("res://assets/animationen/mixamo/bodenschlag_brecher_mixamo.fbx",
				Art.BIBLIOTHEK, "Skeleton3D", tripo, false),
	]
	return liste


## Knochentabelle für die Figuren und Bibliotheken von Quaternius. Sie nutzen
## die Namen des Unreal-Mannequins (docs/technischer-test.md, Skelett-Befund).
## Schlüssel ist der Knochen des Humanoid-Profils, Wert der Knochen der Datei.
## Die Endknochen (_leaf) bleiben ohne Zuordnung.
static func knochen_quaternius() -> Dictionary[String, String]:
	var knochen: Dictionary[String, String] = {
		"Root": "root",
		"Hips": "pelvis",
		"Spine": "spine_01",
		"Chest": "spine_02",
		"UpperChest": "spine_03",
		"Neck": "neck_01",
		"Head": "Head",
	}
	var je_seite: Dictionary[String, String] = {
		"Shoulder": "clavicle",
		"UpperArm": "upperarm",
		"LowerArm": "lowerarm",
		"Hand": "hand",
		"ThumbMetacarpal": "thumb_01",
		"ThumbProximal": "thumb_02",
		"ThumbDistal": "thumb_03",
		"IndexProximal": "index_01",
		"IndexIntermediate": "index_02",
		"IndexDistal": "index_03",
		"MiddleProximal": "middle_01",
		"MiddleIntermediate": "middle_02",
		"MiddleDistal": "middle_03",
		"RingProximal": "ring_01",
		"RingIntermediate": "ring_02",
		"RingDistal": "ring_03",
		"LittleProximal": "pinky_01",
		"LittleIntermediate": "pinky_02",
		"LittleDistal": "pinky_03",
		"UpperLeg": "thigh",
		"LowerLeg": "calf",
		"Foot": "foot",
		"Toes": "ball",
	}
	for teil: String in je_seite:
		knochen["Left" + teil] = je_seite[teil] + "_l"
		knochen["Right" + teil] = je_seite[teil] + "_r"
	return knochen


## Knochentabelle für die Figuren aus Tripo, erzeugt mit der Voreinstellung
## Mixamo (docs/technischer-test.md, T15 und T16). Die Namen tragen den Vorsatz
## mixamorig. Einen Wurzelknochen, Kiefer und Augen hat das Skelett nicht, die
## Endknochen (…4 und …_End) bleiben ohne Zuordnung.
static func knochen_tripo() -> Dictionary[String, String]:
	var knochen: Dictionary[String, String] = {
		"Hips": "Hips",
		"Spine": "Spine",
		"Chest": "Spine1",
		"UpperChest": "Spine2",
		"Neck": "Neck",
		"Head": "Head",
	}
	var je_seite: Dictionary[String, String] = {
		"Shoulder": "Shoulder",
		"UpperArm": "Arm",
		"LowerArm": "ForeArm",
		"Hand": "Hand",
		"ThumbMetacarpal": "HandThumb1",
		"ThumbProximal": "HandThumb2",
		"ThumbDistal": "HandThumb3",
		"IndexProximal": "HandIndex1",
		"IndexIntermediate": "HandIndex2",
		"IndexDistal": "HandIndex3",
		"MiddleProximal": "HandMiddle1",
		"MiddleIntermediate": "HandMiddle2",
		"MiddleDistal": "HandMiddle3",
		"RingProximal": "HandRing1",
		"RingIntermediate": "HandRing2",
		"RingDistal": "HandRing3",
		"LittleProximal": "HandPinky1",
		"LittleIntermediate": "HandPinky2",
		"LittleDistal": "HandPinky3",
		"UpperLeg": "UpLeg",
		"LowerLeg": "Leg",
		"Foot": "Foot",
		"Toes": "ToeBase",
	}
	for teil: String in je_seite:
		knochen["Left" + teil] = "Left" + je_seite[teil]
		knochen["Right" + teil] = "Right" + je_seite[teil]
	for profilknochen: String in knochen:
		knochen[profilknochen] = "mixamorig_" + knochen[profilknochen]
	return knochen


## Eine Datei der Liste.
class Eintrag:
	## Pfad der Datei, für echte Assets unter res://assets/.
	var pfad: String
	## Figur (Importer scene) oder Animationsbibliothek (Importer animation_library).
	var art: Art
	## Pfad des Skeletts in der importierten Szene, etwa Armature/Skeleton3D. In
	## Godots Schreibweise, also ohne ./ vorn und ohne / am Ende.
	var skelett: String
	## Knochentabelle: Knochen des Humanoid-Profils → Knochen der Datei. Dateien
	## mit demselben Skelett teilen sich eine Tabelle. Ein Doppelpunkt im Namen
	## darf stehen bleiben, etwa mixamorig:Hips (siehe knochenname()).
	var knochen: Dictionary[String, String]
	## "Fix Silhouette" gleicht eine Ruhepose an, die von der T-Pose des Profils
	## abweicht, etwa eine A-Pose, außer an den Knochen aus FIX_SILHOUETTE_FILTER.
	## Für Dateien in T-Pose bleibt es aus.
	var fix_silhouette: bool

	func _init(eintrag_pfad: String, eintrag_art: Art, eintrag_skelett: String,
			eintrag_knochen: Dictionary[String, String], eintrag_fix_silhouette: bool) -> void:
		pfad = eintrag_pfad
		art = eintrag_art
		skelett = eintrag_skelett
		knochen = eintrag_knochen
		fix_silhouette = eintrag_fix_silhouette


func _initialize() -> void:
	var argumente: PackedStringArray = OS.get_cmdline_user_args()
	var pruefen: bool = argumente.size() == 1 and argumente[0] == "--pruefen"
	if not pruefen and not argumente.is_empty():
		printerr("Unbekannte Schalter: %s. Erlaubt ist nur --pruefen." % " ".join(argumente))
		quit(2)
		return
	var start: int = Time.get_ticks_msec()
	var liste: Array[Eintrag] = eintraege()
	var fehlerhaft: int = 0
	for eintrag: Eintrag in liste:
		var fehler: PackedStringArray = fehler_im_eintrag(eintrag)
		# Eine fehlende Datei ist schon gemeldet und lässt sich nicht lesen.
		if FileAccess.file_exists(eintrag.pfad):
			fehler.append_array(fehler_in_der_quelldatei(eintrag))
		# Geschrieben und geladen wird nur, wenn Eintrag und Quelldatei stimmen.
		if fehler.is_empty():
			fehler = fehler_im_import(eintrag) if pruefen else schreibe_eintrag(eintrag)
		if fehler.is_empty():
			if not pruefen:
				print("  ok      %s: %s und %s geschrieben" % [eintrag.pfad,
						pfad_der_knochenkarte(eintrag.pfad).get_file(), pfad_der_import_datei(eintrag.pfad).get_file()])
			continue
		fehlerhaft += 1
		for meldung: String in fehler:
			printerr("  FEHLER  ", meldung)
	print("%d Dateien, %d mit Fehlern (%s)" % [liste.size(), fehlerhaft, "Prüfung" if pruefen else "Einrichten"])
	print("Dauer: %.1f s" % ((Time.get_ticks_msec() - start) / 1000.0))
	if not pruefen and fehlerhaft == 0:
		print("Weiter mit: godot --headless --path . --import, danach dieses Skript mit -- --pruefen")
	quit(1 if fehlerhaft > 0 else 0)


## Godot ersetzt beim Import den Doppelpunkt in Knochennamen durch einen
## Unterstrich. Die BoneMap muss den Namen nach dem Import nennen.
static func knochenname(name_in_der_datei: String) -> String:
	return name_in_der_datei.replace(":", "_")


static func pfad_der_knochenkarte(pfad: String) -> String:
	return pfad + ".knochen.tres"


static func pfad_der_import_datei(pfad: String) -> String:
	return pfad + ".import"


static func ist_fbx(pfad: String) -> bool:
	return pfad.get_extension().to_lower() == "fbx"


## Prüft einen Eintrag vor dem Schreiben und liefert die Fehler, je mit Datei
## und Knochen. Leer heißt gültig. Gültige Profilknochen und Pflichtknochen
## liefert SkeletonProfileHumanoid selbst.
static func fehler_im_eintrag(eintrag: Eintrag) -> PackedStringArray:
	var fehler: PackedStringArray = []
	if not FileAccess.file_exists(eintrag.pfad):
		fehler.append("%s: Die Datei fehlt." % eintrag.pfad)
	if eintrag.skelett.is_empty():
		fehler.append("%s: Der Pfad des Skeletts ist leer." % eintrag.pfad)
	var profil := SkeletonProfileHumanoid.new()
	# Knochen der Datei → Profilknochen, um doppelte Zuordnungen zu finden.
	var vergeben: Dictionary[String, String] = {}
	for profilknochen: String in eintrag.knochen:
		var knochen: String = knochenname(eintrag.knochen[profilknochen])
		if profil.find_bone(profilknochen) < 0:
			fehler.append("%s: Den Profilknochen %s gibt es im Humanoid-Profil nicht." % [eintrag.pfad, profilknochen])
		elif knochen.is_empty():
			fehler.append("%s: Der Profilknochen %s hat einen leeren Knochennamen." % [eintrag.pfad, profilknochen])
		elif vergeben.has(knochen):
			fehler.append("%s: Der Knochen %s ist den Profilknochen %s und %s zugeordnet." % [
					eintrag.pfad, knochen, vergeben[knochen], profilknochen])
		else:
			vergeben[knochen] = profilknochen
	for i in profil.bone_size:
		var profilknochen: String = profil.get_bone_name(i)
		if profil.is_required(i) and not eintrag.knochen.has(profilknochen):
			fehler.append("%s: Der Pflichtknochen %s ist nicht zugeordnet." % [eintrag.pfad, profilknochen])
	return fehler


## Vergleicht den Eintrag mit der Quelldatei und liefert die Fehler: Unter dem
## Skelettpfad liegt ein Skelett, der Pfad steht in Godots Schreibweise, und
## jeder Knochen der Tabelle kommt in genau diesem Skelett vor. Meldungen
## nennen Datei und Skelettpfad oder Datei, Profilknochen und Knochenname.
## Godot meldet beides beim Import nicht: Mit
## falschem Skelettpfad bliebe die BoneMap ohne Wirkung, mit falschem
## Knochennamen der Profilknochen ohne Zuordnung, und seine Spuren fielen als
## Spuren ohne Zuordnung weg. Liest glTF (.glb, .gltf) und FBX (.fbx), FBX mit
## Godots eigenem Leser (ufbx), den auch der Import nutzt (fbx/importer=0).
static func fehler_in_der_quelldatei(eintrag: Eintrag) -> PackedStringArray:
	var endung: String = eintrag.pfad.get_extension().to_lower()
	var fbx: bool = ist_fbx(eintrag.pfad)
	if not fbx and endung not in ["glb", "gltf"]:
		return ["%s: Die Endung .%s liest dieses Skript nicht, nur .glb, .gltf und .fbx." % [eintrag.pfad, endung]]
	var dokument: GLTFDocument = FBXDocument.new() if fbx else GLTFDocument.new()
	var zustand: GLTFState = FBXState.new() if fbx else GLTFState.new()
	# glTF ohne Netze und Materialien: Gebraucht wird nur das Skelett. So lädt
	# Godot keine Texturen, meldet keine fehlende und liest die Datei schneller.
	# FBX wird ganz gelesen: Mit dem Schalter meldete generate_scene() je Netz
	# einen Fehler der Engine (surfaces.is_empty()).
	var schalter: int = 0 if fbx else GLTFDocument.IMPORT_FLAG_DISCARD_MESHES_AND_MATERIALS
	var code: Error = dokument.append_from_file(eintrag.pfad, zustand, schalter)
	if code != OK:
		return ["%s: Die Datei lässt sich nicht als %s lesen (%s)." % [
				eintrag.pfad, "FBX" if fbx else "glTF", error_string(code)]]
	# Dieselbe Szene, wie sie der Import aufbaut. Der Skelettpfad der .import-
	# Datei bezieht sich auf sie.
	var szene: Node = dokument.generate_scene(zustand)
	if szene == null:
		return ["%s: Aus der Datei lässt sich keine Szene erzeugen." % eintrag.pfad]
	var fehler: PackedStringArray = []
	var skelett := szene.get_node_or_null(eintrag.skelett) as Skeleton3D
	if skelett == null:
		fehler.append("%s: Unter dem Skelettpfad %s liegt in der Datei kein Skelett." % [eintrag.pfad, eintrag.skelett])
	elif str(szene.get_path_to(skelett)) != eintrag.skelett:
		# get_node_or_null() findet das Skelett auch über ./Armature/Skeleton3D,
		# Armature//Skeleton3D oder Armature/Skeleton3D/. Der Import sucht den
		# Schlüssel PATH:<Pfad> aber wörtlich, die BoneMap bliebe ohne Wirkung.
		fehler.append("%s: Der Skelettpfad %s ist nicht in Godots Schreibweise, richtig ist %s." % [
				eintrag.pfad, eintrag.skelett, szene.get_path_to(skelett)])
	else:
		var im_skelett: Dictionary[String, bool] = {}
		for i in skelett.get_bone_count():
			im_skelett[knochenname(skelett.get_bone_name(i))] = true
		for profilknochen: String in eintrag.knochen:
			var knochen: String = knochenname(eintrag.knochen[profilknochen])
			if not im_skelett.has(knochen):
				fehler.append("%s: Der Knochen %s für den Profilknochen %s kommt im Skelett %s der Datei nicht vor." % [
						eintrag.pfad, knochen, profilknochen, eintrag.skelett])
	szene.free()
	return fehler


## Schreibt BoneMap und .import-Datei eines Eintrags und liefert die Fehler.
## Leer heißt geschrieben. Bei einem Fehler entsteht keine .import-Datei, eine
## vorhandene bleibt, wie sie ist.
static func schreibe_eintrag(eintrag: Eintrag) -> PackedStringArray:
	var fehler: PackedStringArray = fehler_im_eintrag(eintrag)
	if not fehler.is_empty():
		return fehler
	var karte := BoneMap.new()
	karte.profile = SkeletonProfileHumanoid.new()
	for profilknochen: String in eintrag.knochen:
		karte.set_skeleton_bone_name(profilknochen, knochenname(eintrag.knochen[profilknochen]))
	var karten_pfad: String = pfad_der_knochenkarte(eintrag.pfad)
	var code: Error = ResourceSaver.save(karte, karten_pfad)
	if code != OK:
		return ["%s: Die BoneMap lässt sich nicht speichern: %s (%s)" % [eintrag.pfad, karten_pfad, error_string(code)]]

	# Diese wenigen Zeilen genügen, den Rest ergänzt Godot beim Import. Der
	# Schlüssel unter "nodes" ist der Pfad des Skeletts in der importierten Szene.
	# Ohne unmapped_bones blieben Spuren auf Knochen ohne Profilknochen erhalten,
	# etwa auf den Endknochen der Finger. Eine Figur ohne diese Knochen hätte
	# nichts davon.
	var zeilen: PackedStringArray = [
		"[remap]",
		"",
		"importer=%s" % var_to_str("scene" if eintrag.art == Art.FIGUR else "animation_library"),
		"",
		"[params]",
		"",
	]
	if ist_fbx(eintrag.pfad):
		# 0 ist Godots eigener Leser (ufbx). Ohne die Zeile sucht Godot bei einer
		# von Hand geschriebenen .import-Datei das Programm FBX2glTF.
		zeilen.append("fbx/importer=0")
	zeilen.append_array([
		"_subresources={",
		"\"nodes\": {",
		"%s: {" % var_to_str("PATH:" + eintrag.skelett),
		"\"retarget/bone_map\": Resource(%s)," % var_to_str(karten_pfad),
		"\"retarget/rest_fixer/fix_silhouette/enable\": %s," % var_to_str(eintrag.fix_silhouette),
	])
	if eintrag.fix_silhouette:
		zeilen.append("\"retarget/rest_fixer/fix_silhouette/filter\": %s," % var_to_str(FIX_SILHOUETTE_FILTER))
	zeilen.append_array([
		"\"retarget/remove_tracks/unmapped_bones\": true",
		"}",
		"}",
		"}",
		"",
	])
	var text: String = "\n".join(zeilen)
	var import_pfad: String = pfad_der_import_datei(eintrag.pfad)
	var datei := FileAccess.open(import_pfad, FileAccess.WRITE)
	if datei == null:
		return ["%s: Die .import-Datei lässt sich nicht schreiben: %s (%s)" % [
				eintrag.pfad, import_pfad, error_string(FileAccess.get_open_error())]]
	var geschrieben: bool = datei.store_string(text)
	datei.close()
	if not geschrieben:
		# Keine halb geschriebene Datei zurücklassen, Godot läse sie beim Import.
		DirAccess.remove_absolute(import_pfad)
		return ["%s: Die .import-Datei ließ sich nicht vollständig schreiben und wurde entfernt: %s" % [
				eintrag.pfad, import_pfad]]
	return []


## Prüfmodus, nach dem Import: prüft die importierte Datei eines Eintrags, gibt
## den Befund aus und liefert die Fehler. Leer heißt in Ordnung.
static func fehler_im_import(eintrag: Eintrag) -> PackedStringArray:
	if not FileAccess.file_exists(eintrag.pfad):
		return ["%s: Die Datei fehlt." % eintrag.pfad]
	# Ist die Datei noch nicht importiert, meldet load() selbst einen Fehler der
	# Engine und liefert null. Die Meldung mit dem Hinweis folgt unten.
	var inhalt: Resource = load(eintrag.pfad)
	if eintrag.art == Art.FIGUR:
		return fehler_in_figur(eintrag, inhalt as PackedScene)
	return fehler_in_bibliothek(eintrag, inhalt as AnimationLibrary)


## Prüft die importierte Szene einer Figur: Das Skelett heißt GeneralSkeleton
## und hat alle Pflichtknochen und alle zugeordneten Knochen des Profils.
static func fehler_in_figur(eintrag: Eintrag, szene: PackedScene) -> PackedStringArray:
	if szene == null:
		return ["%s: Die Datei ist nicht als Szene importiert. Erst einrichten, dann godot --headless --path . --import." % eintrag.pfad]
	var fehler: PackedStringArray = []
	var wurzel: Node = szene.instantiate()
	# Godot meldet dazu selbst einen Fehler der Engine. Ohne diese Abfrage bräche
	# die Funktion ab, und die Figur gälte als in Ordnung.
	if wurzel == null:
		return ["%s: Die importierte Szene lässt sich nicht instanziieren." % eintrag.pfad]
	var skelett := wurzel.get_node_or_null("%" + SKELETT_NAME) as Skeleton3D
	if skelett == null:
		fehler.append("%s: Die Szene hat kein Skelett namens %s. Stimmt der Skelettpfad %s, und lief der Import nach dem Einrichten?" % [
				eintrag.pfad, SKELETT_NAME, eintrag.skelett])
	else:
		var profil := SkeletonProfileHumanoid.new()
		var profilknochen_da: int = 0
		var pflicht: int = 0
		for i in profil.bone_size:
			var profilknochen: String = profil.get_bone_name(i)
			if profil.is_required(i):
				pflicht += 1
			if skelett.find_bone(profilknochen) >= 0:
				profilknochen_da += 1
			elif profil.is_required(i):
				fehler.append("%s: Der Pflichtknochen %s fehlt im importierten Skelett. Zugeordnet war %s." % [
						eintrag.pfad, profilknochen, _zugeordnet(eintrag, profilknochen)])
			elif eintrag.knochen.has(profilknochen):
				fehler.append("%s: Der Profilknochen %s fehlt im importierten Skelett. Zugeordnet war %s, den Knochen gibt es in der Datei nicht." % [
						eintrag.pfad, profilknochen, _zugeordnet(eintrag, profilknochen)])
		if fehler.is_empty():
			print("  ok      Figur %s: Skelett %s mit %d Knochen, davon %d Profilknochen, alle %d Pflichtknochen zugeordnet" % [
					eintrag.pfad, SKELETT_NAME, skelett.get_bone_count(), profilknochen_da, pflicht])
	wurzel.free()
	return fehler


static func _zugeordnet(eintrag: Eintrag, profilknochen: String) -> String:
	if not eintrag.knochen.has(profilknochen):
		return "nichts"
	return knochenname(eintrag.knochen[profilknochen])


## Prüft eine importierte Bibliothek: Sie hat Animationen und Spuren, und jede
## Spur zeigt auf %GeneralSkeleton:<Profilknochen>. Alles andere könnte eine
## Figur mit dem Profil nicht nutzen.
static func fehler_in_bibliothek(eintrag: Eintrag, bibliothek: AnimationLibrary) -> PackedStringArray:
	if bibliothek == null:
		return ["%s: Die Datei ist nicht als AnimationLibrary importiert. Erst einrichten, dann godot --headless --path . --import." % eintrag.pfad]
	var namen: Array[StringName] = bibliothek.get_animation_list()
	if namen.is_empty():
		return ["%s: Die Bibliothek enthält keine Animation." % eintrag.pfad]
	var profil := SkeletonProfileHumanoid.new()
	var spuren: int = 0
	# Spuren, die nicht auf einen Profilknochen des gemeinsamen Skeletts zeigen.
	var fremd: PackedStringArray = []
	for animations_name: StringName in namen:
		var animation: Animation = bibliothek.get_animation(animations_name)
		for spur in animation.get_track_count():
			spuren += 1
			var pfad: NodePath = animation.track_get_path(spur)
			# get_concatenated_names() lässt den Schrägstrich eines absoluten
			# Pfads weg, /%GeneralSkeleton:Hips sähe sonst gültig aus.
			if pfad.is_absolute() or pfad.get_concatenated_names() != "%" + SKELETT_NAME \
					or profil.find_bone(pfad.get_concatenated_subnames()) < 0:
				fremd.append("%s in der Animation %s" % [pfad, animations_name])
	if spuren == 0:
		return ["%s: Die %d Animationen der Bibliothek haben keine einzige Spur." % [eintrag.pfad, namen.size()]]
	if not fremd.is_empty():
		var fehler: PackedStringArray = []
		for stelle: String in fremd.slice(0, MELDUNGEN_JE_DATEI):
			fehler.append("%s: Die Spur %s zeigt nicht auf %%%s:<Profilknochen>." % [eintrag.pfad, stelle, SKELETT_NAME])
		fehler.append("%s: %d von %d Spuren zeigen nicht auf %%%s:<Profilknochen>. Stimmen der Skelettpfad %s und die Knochentabelle?" % [
				eintrag.pfad, fremd.size(), spuren, SKELETT_NAME, eintrag.skelett])
		return fehler
	print("  ok      Bibliothek %s: %d Animationen, %d Spuren, alle auf %%%s:<Profilknochen>" % [
			eintrag.pfad, namen.size(), spuren, SKELETT_NAME])
	return []
