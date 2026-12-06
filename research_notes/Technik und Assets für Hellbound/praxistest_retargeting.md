# Praxistest: Retargeting in Godot 4.7.2 ohne Editor

Stand 6. Dezember 2026. Selbst ausgeführt in dieser Sitzung, mit der offiziellen Linux-Fassung von Godot 4.7.2 (`4.7.2.stable.official.ed1daf0bf`, Prüfsumme gegen `SHA512-SUMS.txt` geprüft). Alles hier ist ein eigener Befund, keine Quelle aus dem Netz.

## Was geprüft wurde

Die Frage: Kann die KI den Einbau einer Figur mit Skelett und das Übertragen von Animationen selbst erledigen, also nur mit Textdateien und der Kommandozeile, ohne die Import-Dialoge des Editors?

Zwei Testfiguren, von einem Skript als GLB erzeugt (Kastenfiguren, jeder Quader starr an einen Knochen gebunden):

| | Figur A | Figur B |
|---|---|---|
| Knochennamen | wie Mixamo (`mixamorig:Hips`, `mixamorig:LeftArm` …) | wie Unreal (`pelvis`, `upperarm_l` …) |
| Ruhepose | T-Pose | A-Pose, Arme 45° gesenkt, Beine 8° gespreizt |
| Knochenachse | Y entlang des Knochens | X entlang des Knochens, 35° verdreht |
| Größe und Proportionen | Hüfthöhe 1,00 m | 30 % größer, längere Arme, kürzere Beine, Hüfthöhe 1,11 m |
| Zusätzliche Knochen | keine | Wurzelknochen `root`, Schwanzknochen `tail_01` |
| Animation | „Schlag“: 7 Drehspuren, 1 Positionsspur der Hüfte | keine |

Echte Modelle aus Meshy oder Tripo und fertige Figurenpakete standen nicht zur Verfügung: Die Downloads von kenney.nl und von fremden GitHub-Repos sind in dieser Sitzung gesperrt.

## Ablauf, der funktioniert hat

1. Ein GDScript im Kopfmodus legt je Figur eine `BoneMap` mit `SkeletonProfileHumanoid` an und speichert sie als `.tres` (`BoneMap.set_skeleton_bone_name(profil_knochen, knochen_der_figur)`, dann `ResourceSaver.save`). Godot ersetzt beim Import den Doppelpunkt in Knochennamen durch einen Unterstrich, die Zuordnung muss also `mixamorig_Hips` nennen.
2. In der `.import`-Datei der GLB steht unter `[params]`:

   ```text
   _subresources={
   "nodes": {
   "PATH:Armature/Skeleton3D": {
   "retarget/bone_map": Resource("res://karte_b.tres"),
   "retarget/rest_fixer/fix_silhouette/enable": true
   }
   }
   }
   ```

   Der Schlüssel ist der Pfad des Skeletts in der importierten Szene. Eine `.import`-Datei, die nur `[remap]` mit `importer="scene"` und diesen `[params]`-Eintrag enthält, genügt. Godot ergänzt den Rest.
3. `godot --headless --path . --import` importiert die Figur. Danach heißen die Knochen wie im Profil (`Hips`, `Spine`, `LeftUpperArm` …), das Skelett heißt `GeneralSkeleton` und ist über `%GeneralSkeleton` erreichbar. Nicht zugeordnete Knochen (`root`, `tail_01`) bleiben erhalten.
4. Die Spuren der importierten Animation zeigen auf `%GeneralSkeleton:<Profilknochen>`. Eine `AnimationLibrary` mit dieser Animation lässt sich deshalb an den `AnimationPlayer` jeder anderen so importierten Figur hängen.
5. Dieselbe GLB mit `importer="animation_library"` in der `.import`-Datei (und derselben `BoneMap`) ergibt direkt eine `AnimationLibrary` mit den umgeschriebenen Spuren, ebenfalls im Kopfmodus.

## Messung

Figur A spielt ihre eigene Animation, Figur B dieselbe Animation aus der gemeinsamen Bibliothek. Gemessen wurde zu vier Zeitpunkten der Winkel zwischen den Richtungen von zehn Körperabschnitten (Oberarme, Unterarme, Ober- und Unterschenkel, Rumpf, Hals).

| Import von Figur B | Größte Abweichung der Arme | Größte Abweichung der Beine | Hüftbewegung |
|---|---|---|---|
| ohne „Fix Silhouette“ (Vorgabe) | 45° zu jedem Zeitpunkt | 8° | gleich, als Anteil der Hüfthöhe |
| mit „Fix Silhouette“ | unter 1° | 8° | gleich, als Anteil der Hüfthöhe |

- Die Positionsspur der Hüfte wird auf die Körpergröße umgerechnet: A senkt die Hüfte um 12,8 % der Hüfthöhe, B ebenfalls um 12,8 bis 12,9 %.
- Die 8° an den Beinen bleiben, weil die Abweichung unter der Schwelle der Option liegt (`retarget/rest_fixer/fix_silhouette/threshold`). Im Bild fällt das als leicht breiterer Stand auf.
- Mit „Fix Silhouette“ steht Figur B nach dem Import in der Ruhepose in T-Pose, das Netz folgt den Knochen ohne sichtbare Verzerrung. Geprüft an Bildern, gerendert mit `xvfb-run` und dem Treiber `opengl3`.
- Die Import-Option `retarget/rest_fixer/retarget_method` = 2 („Use Retarget Modifier“) legt ein vollständiges Profilskelett mit 56 Knochen und einen `RetargetModifier3D` an. Bei der Figur in A-Pose blieb der Versatz der Arme im Bild bestehen, mit den übrigen Optionen auf ihren Vorgaben. Die Option `retarget/rest_fixer/use_global_pose` wurde nicht geprüft. Der geprüfte Weg für A-Pose-Modelle ist deshalb die Vorgabe „Overwrite Axis“ mit „Fix Silhouette“.

## Weitere Befunde an Godot 4.7.2

- Pflichtknochen des Profils (`SkeletonProfileHumanoid.is_required`): Hips, Spine, Head, je Seite Shoulder, UpperArm, LowerArm, Hand, UpperLeg, LowerLeg, Foot. Finger, Augen, Kiefer, Chest, UpperChest, Neck und Toes sind freiwillig. Das Profil hat 56 Knochen in 4 Gruppen.
- Vorhandene Klassen, unter anderem: `RetargetModifier3D`, `BoneMap`, `SkeletonProfileHumanoid`, `IKModifier3D`, `TwoBoneIK3D`, `FABRIK3D`, `CCDIK3D`, `SplineIK3D`, `JacobianIK3D`, `LookAtModifier3D`, `SpringBoneSimulator3D`, `BoneConstraint3D`, `BoneAttachment3D`, `AudioStreamInteractive`, `AudioStreamSynchronized`, `AudioStreamPlaylist`, `AudioStreamRandomizer`, `AudioStreamPolyphonic`, `FogVolume`, `Decal`, `VoxelGI`, `LightmapGI`, `GridMap`, `CSG*`, `GPUParticles3D`, `EditorSceneFormatImporterUFBX`.
- Rendern im Container geht: `xvfb-run -a godot --rendering-driver opengl3 --path . --script …` mit Mesa-Softwarerenderer liefert Bildschirmfotos über `root.get_texture().get_image().save_png(...)`. Das ist der Compatibility-Renderer, Volumennebel und SDFGI zeigt er nicht.
- In einem Skript, das `SceneTree` erweitert, wirken `AnimationPlayer.advance()` und `seek()` erst, wenn der Baum läuft: nach `await process_frame` in `_initialize()`, nicht in `_init()`.

## Grenzen des Tests

- Die Kastenfiguren haben starre Gewichte. Ob die Gewichte und Skelette von Meshy oder Tripo taugen (Schultern, Hüfte, verschmolzene Finger, Kleidung), zeigt der Test nicht.
- Die Knochenzuordnung stand im Skript. Godots automatische Zuordnung nach Namen läuft im Import-Dialog des Editors und wurde nicht geprüft. Für Skelette mit Mixamo-Namen ist die Zuordnung eine feste Tabelle.
- Nur eine Animation, kein Mischen, kein `AnimationTree`, keine Wurzelbewegung.
