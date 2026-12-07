# Notizen zum technischen Test

Notizen zu Schritt 2 aus dem Umsetzungsplan: geladene Pakete, Befunde zu Animationen und Skeletten, Zeiten und Urteile
des Inhabers. Jeder Eintrag trägt ein Datum. Die Notizen werden nur ergänzt, alte Einträge bleiben stehen. Herkunft
und Lizenz der Dateien stehen in `assets/QUELLEN.md`.

## 7. Dezember 2026, freie Assets für Teil 2a gesichtet (KI, Ticket T06)

### Geladene Pakete

Die KI hat die vier Pakete nach Freigabe des Inhabers über den freien Download von itch.io geladen („Name your own
price“, 0 $, ohne Konto), zuerst in einen Ordner außerhalb des Repos. Dort hat sie die Lizenzdatei jedes Pakets
gelesen und erst danach nach `assets/` entpackt.

| Paket | Ordner | Datei auf itch.io | SHA-256 der ZIP-Datei |
|---|---|---|---|
| Universal Animation Library, Standard (Quaternius) | `assets/animationen/ual1_standard/` | `Universal Animation Library[Standard].zip`, 15,9 MB, vom 16. Juni 2026 | `cc73fc4e…a537724` |
| Universal Animation Library 2, Standard (Quaternius) | `assets/animationen/ual2_standard/` | `Universal Animation Library 2[Standard].zip`, 18,7 MB, vom 16. Juni 2026 | `4008ea20…8f2a68` |
| Universal Base Characters, Standard (Quaternius) | `assets/figuren/universal_base_characters_standard/` | `Universal Base Characters[Standard].zip`, 129 MB, vom 16. Dezember 2025 | `fdbf1804…455f40` |
| KayKit Dungeon Pack 1.1, Free (Kay Lousberg) | `assets/bausaetze/kaykit_dungeon_pack_1_1_free/` | `Free 1.1`, 32,9 MB, vom 16. Juli 2026 | `6acb859d…93d6a1c` |

- **Figur:** Universal Base Characters, weil die Seite sie „Compatible with the Universal Animation Library“ nennt
  und das Skelett der Bibliothek tatsächlich gleich ist (Skelett-Befund unten). Für den Helden passt
  `Superhero_Male_FullBody.gltf`, gut 1,8 m groß (Netz von −0,01 bis 1,81 m). Das Paket enthält dazu `Superhero_Female_FullBody.gltf` und acht Frisuren
  und Augenbrauen als eigene Modelle.
- **Bausatz:** KayKit Dungeon Remastered heißt seit dem 16. Juli 2026 „KayKit Dungeon Pack“. Die freie Fassung 1.1
  ersetzt die Fassung 1.0 aus dem Bericht und bringt laut Seite acht Teile mehr sowie getrennte `.gltf`/`.bin`-Dateien.
- **Abgelegt** sind nur die Formate, die Godot braucht: `.glb`, `.gltf` und `.bin` mit ihren Texturen, dazu
  Lizenz- und Lesedateien. Mit abgelegt sind vier Bilder aus den Paketen: `Godot_Setup.png` in beiden
  Animationspaketen mit den Import-Einstellungen für Godot, `Preview.png` bei den Figuren und `contents.png` beim
  Bausatz als Übersicht. Weggelassen sind die Kopien für Unity und Unreal
  (`.fbx`), `.obj` und eine `.blend`-Datei. Die `.blend` würde Godot beim Import an Blender geben. Die vollständigen
  ZIP-Dateien lassen sich jederzeit neu laden.
- `godot --headless --path . --import` mit allen neuen Dateien dauerte 26 Sekunden.

### Lizenzen

- Alle vier Pakete stehen eindeutig unter CC0 1.0: auf der Paketseite bei quaternius.com beziehungsweise auf der
  Seite bei itch.io und in der Lizenzdatei im Paket (`License.txt`, bei den Figuren `License_Standard.txt`). Kein
  Paket wurde verworfen.
- **Fund:** Quaternius hat seit dem 28. August 2026 eine eigene Lizenz, die „Quaternius Asset License (QAL) v1.0“
  (quaternius.com/license.html). Sie ist kein CC0: Sie verbietet, die Assets selbst weiterzugeben oder zu verkaufen,
  auch verändert, und behält die Rechte bei Quaternius. Die FAQ sagt, jedes Paket nutze entweder CC0 oder QAL, und
  die Lizenz stehe auf der Seite des Pakets und als `.txt` im Download. Für die drei geladenen Pakete nennen beide
  Stellen CC0. QAL gilt laut ihrem Abschnitt 7 nicht rückwirkend für bereits bezogene Assets. Für spätere Pakete von
  Quaternius muss die Lizenz deshalb je Paket geprüft werden.
- Die Seite des KayKit-Pakets bittet zusätzlich, unveränderte Kopien nicht weiterzuverkaufen. Das ist eine Bitte, die
  `License.txt` nennt allein CC0.

### Skelett-Befund

Gelesen mit einem Wegwerf-Skript außerhalb des Repos, das die Dateien über `GLTFDocument` lädt.

| Datei | Knochen | Ruhepose | Höhe des Kopfknochens | Abweichung der Ruhelage zur Bibliothek |
|---|---|---|---|---|
| `UAL1_Standard.glb` und `UAL1_Standard_RM.glb` | 65 | T-Pose (Oberarm waagerecht, 0°) | 1,57 m | Bezug |
| `UAL2_Standard.glb` und `UAL2_Standard_RM.glb` | 65 | T-Pose | 1,57 m | keine (0,000 m, 0,1°) |
| `Mannequin_F.glb` (in UAL 2) | 65 | T-Pose | 1,57 m | bis 0,09 m, bis 9° |
| `Superhero_Male_FullBody.gltf` | 65 | T-Pose | 1,60 m | bis 0,06 m, bis 13° |
| `Superhero_Female_FullBody.gltf` | 65 | T-Pose | 1,55 m | bis 0,16 m, bis 14° |

- **Ergebnis:** Beide Teile der Bibliothek und die Figur nutzen dasselbe Skelett. Knochennamen und Hierarchie sind in
  allen Dateien gleich, die Ruhelage der beiden Bibliotheksteile ist identisch. Die Figuren und die Puppe weichen in
  den Proportionen ab und bei einigen Knochen auch in der Drehung der Ruhelage. Über 5° sind es bei
  `Superhero_Male_FullBody.gltf` `spine_03` 11,1°, `neck_01` 6,0° und alle Daumenglieder `thumb_01` bis `thumb_03`
  12,8°, bei `Superhero_Female_FullBody.gltf` `spine_03` 9,5°, `neck_01` 13,8° und `foot_l`/`foot_r` 8,7°, bei
  `Mannequin_F.glb` `clavicle_l`/`clavicle_r` 9,0°. Weicht die Haltung nach dem Retargeting ab, prüfen T07 und T08
  zuerst diese Knochen. Alle stehen in T-Pose. Beide Bibliotheken enthalten dazu den Clip `A_TPose`, die Figuren und die
  Puppe enthalten keine Clips.
- **Knochennamen** folgen dem Schema des Unreal-Mannequins, der Skelettknoten heißt `Armature/Skeleton3D`:
  `root`, `pelvis`, `spine_01` bis `spine_03`, `neck_01`, `Head` (als einziger groß geschrieben), je Seite
  `clavicle_l`, `upperarm_l`, `lowerarm_l`, `hand_l`, `thigh_l`, `calf_l`, `foot_l`, `ball_l`, `ball_leaf_l` und je
  Finger drei Glieder plus Endknochen, etwa `index_01_l` bis `index_03_l` und `index_04_leaf_l`. Keine Augen- und
  Kieferknochen.
- **Vorschlag für die Knochentabelle in T07**, nicht geprüft: `root` → Root, `pelvis` → Hips, `spine_01` → Spine,
  `spine_02` → Chest, `spine_03` → UpperChest, `neck_01` → Neck, `Head` → Head, `clavicle_l` → LeftShoulder,
  `upperarm_l` → LeftUpperArm, `lowerarm_l` → LeftLowerArm, `hand_l` → LeftHand, `thigh_l` → LeftUpperLeg,
  `calf_l` → LeftLowerLeg, `foot_l` → LeftFoot, `ball_l` → LeftToes, Daumen `thumb_01` bis `_03` → Metacarpal,
  Proximal, Distal, die anderen Finger `_01` bis `_03` → Proximal, Intermediate, Distal. Rechts entsprechend.
  Die `_leaf`-Knochen bleiben ohne Zuordnung. Weil alle Dateien T-Pose haben, ist „Fix Silhouette“ voraussichtlich
  nicht nötig. Das entscheidet T07.

### Gebrauchte Animationen

Jede Bibliothek gibt es in zwei Dateien. In `UAL1_Standard.glb` und `UAL2_Standard.glb` bewegt sich der Knochen
`root` in keinem Clip. In den Dateien mit `_RM` trägt er die Bewegung, `Jog_Fwd_Loop` etwa 5,0 m je Durchlauf.
T08 nutzt deshalb die Dateien ohne `_RM`. Die Tabelle nennt nur Clips aus diesen Dateien.

**Auf der Stelle** heißt hier: Die Wurzel bewegt sich nicht, und das Becken endet waagerecht höchstens 0,10 m vom
Start. Gemessen aus den Animationsspuren mit 60 Proben je Clip. In Klammern stehen Ende und größte Auslenkung des
Beckens. Die Bewegungen selbst hat die KI nicht angesehen. Der Inhaber kann sie im Animation Viewer
(quaternius.com/animviewer.html) prüfen.

Abkürzungen der Dateien: **UAL1** = `assets/animationen/ual1_standard/Unreal-Godot/UAL1_Standard.glb`,
**UAL2** = `assets/animationen/ual2_standard/Unreal-Godot/UAL2_Standard.glb`.

**Namen in Godot:** Godots Import markiert jeden Clip, dessen Name auf `_Loop` endet, als Schleife und entfernt die
Endung aus dem Namen. Das gilt für den Importer `scene` und für `animation_library`, den T07 nutzt. Geprüft mit Godot
4.7.2, für `animation_library` in einem Wegwerf-Projekt außerhalb des Repos. Aus `Idle_Loop` wird `Idle`, betroffen
sind 31 der 86 Clips. Die Tabelle nennt den Namen in Godot, bei diesen Clips steht der Name in der Datei in Klammern.

| Gebrauchte Animation | Paket | Datei | Clip | Länge | Auf der Stelle | Anmerkung |
|---|---|---|---|---|---|---|
| Stehen | Universal Animation Library | UAL1 | `Idle` (`Idle_Loop`) | 2,50 s | ja (0,00 / 0,01 m) | Alternative `Sword_Idle` (1,67 s, ja), Kampfhaltung mit gesenktem Becken, aber nicht als Schleife markiert. |
| Laufen | Universal Animation Library | UAL1 | `Jog_Fwd` (`Jog_Fwd_Loop`) | 0,93 s | ja (0,00 / 0,04 m) | Entspricht 5,4 m/s. `held_tempo` ist 6,5 m/s, ein Abspieltempo um 1,2 gleicht das an. Alternative `Sprint` (`Sprint_Loop`) mit 8,2 m/s. |
| Schlag 1 der Schlagfolge | Universal Animation Library 2 | UAL2 | `Sword_Regular_A` | 0,43 s | ja (0,05 / 0,14 m) | Endet in der Kampfhaltung, aus der `Sword_Regular_B` beginnt. Erholung bei Abbruch: `Sword_Regular_A_Rec` (0,97 s, ja). |
| Schlag 2 der Schlagfolge | Universal Animation Library 2 | UAL2 | `Sword_Regular_B` | 0,53 s | ja (0,03 / 0,09 m) | Erholung: `Sword_Regular_B_Rec` (1,03 s, ja). |
| Schlag 3 der Schlagfolge | Universal Animation Library 2 | UAL2 | `Sword_Regular_C` | 2,00 s | ja (0,05 / 0,19 m) | Enthält den Nachlauf, eine eigene Erholung gibt es in der freien Fassung nicht. |
| Laden | – | – | fehlt | – | – | Kein Clip zum Aufladen. Ersatz siehe unten. |
| Schwerer Schlag | Universal Animation Library | UAL1 | `Sword_Attack` | 1,53 s | ja (0,00 / 0,11 m) | Einzelner Schwerthieb. `Sword_Heavy_Combo` (UAL2, 4,33 s) ist eine ungeteilte Folge aus mehreren Hieben. |
| Stoß | Universal Animation Library | UAL1 | `Spell_Simple_Shoot` | 0,50 s | ja (0,00 / 0,02 m) | Zaubergeste nach vorn. Alternative `Shield_OneShot` (UAL2, 0,83 s, ja). |
| Ausweichen | Universal Animation Library | UAL1 | `Roll` | 1,47 s | ja (0,10 / 0,31 m) | Knapp: Das Becken endet 0,099 m vom Start. `ausweichen_dauer` ist 0,2 s, der Clip bräuchte etwa siebenfaches Tempo. Alternative `Shield_Dash` (UAL2, 1,10 s, ja, 0,07 / 0,27 m). |
| Trefferreaktion | Universal Animation Library | UAL1 | `Hit_Chest` | 0,33 s | ja (0,03 / 0,03 m) | Alternative `Hit_Head` (0,43 s, ja). `Hit_Knockback` (UAL2) wirft die Figur zu Boden und taugt eher für den Tod. |
| Tod | Universal Animation Library | UAL1 | `Death01` | 2,40 s | nein (0,46 / 0,48 m) | Vorschlag. Die Wurzel bleibt fest, der Körper fällt 0,46 m nach hinten. Als letzter Clip springt er nicht zurück, das Becken liegt aber neben der Kollisionsform. Alternative auf der Stelle: `Hit_Knockback` (UAL2, 0,83 s, ja, 0,05 / 0,08 m). Er beginnt in tieferer Haltung, das Becken bei 0,61 m statt 0,88 m, und endet mit dem Becken 0,06 m über dem Boden. Der Inhaber entscheidet zwischen beiden. |
| Sprung (Gegner, Teil 2b) | Universal Animation Library | UAL1 | `Jump_Start`, `Jump` (`Jump_Loop`), `Jump_Land` | 1,33 / 2,50 / 1,27 s | ja (0,08 / 0,13, 0,00 / 0,02, 0,03 / 0,09 m) | Nur teilweise: ein gewöhnlicher Sprung, kein Sprungangriff. Die drei Clips dauern zusammen 5,1 s (die Schleife einmal gespielt), der Sprung des Kriechers 5 m / 18 m/s ≈ 0,28 s (`kampf_werte.gd`). Ersatz siehe unten. Alternative `NinjaJump_Start`, `NinjaJump_Idle` (`NinjaJump_Idle_Loop`), `NinjaJump_Land` (UAL2), dort ist der Start mit 0,13 m knapp nicht auf der Stelle. |
| Bodenschlag (Gegner, Teil 2b) | – | – | fehlt | – | – | Kein Schlag gegen den Boden in den freien Fassungen. Ersatz siehe unten. |

Zusammengefasst:
- **Clip vorhanden:** 11 von 13. Laden und Bodenschlag fehlen.
- **Davon voll passend:** 10. Der Sprung ist nur teilweise abgedeckt, ein gewöhnlicher Sprung statt eines
  Sprungangriffs und viel zu lang.
- **Auf der Stelle:** alle Clips der Hauptzuordnung außer `Death01` beim Tod. Für den Tod gibt es mit `Hit_Knockback`
  eine Alternative auf der Stelle. Unter den Alternativen und im Ersatz unten spielt nur `NinjaJump_Start` nicht auf
  der Stelle (0,13 / 0,14 m).

Dreier-Schlagfolge, schwerer Schlag und Trefferreaktion sind da und spielen auf der Stelle, also alles, was die
Abnahme von Plan 2 an Animationen verlangt.

### Alle Clips der freien Fassungen

Alle 86 Clips aus UAL1 und UAL2, gemessen wie oben, nach derselben Regel für „auf der Stelle“. Die Wurzel bewegt sich
in keinem dieser Clips. „Schleife“ heißt: Godot markiert den Clip beim Laden als Schleife. Die Spalte „Clip“ nennt
den Namen in der Datei. In Godot fehlt bei den Schleifen die Endung `_Loop` (siehe „Namen in Godot“ oben). Gelistet
hat ein Wegwerf-Skript außerhalb des Repos, denn laut Ticket kommt kein Hilfsskript zum Auflisten ins Repo.

| Datei | Clip | Länge | Schleife | Auf der Stelle | Becken Ende / max. |
|---|---|---|---|---|---|
| UAL1 | `A_TPose` | 2,50 s | nein | ja | 0,00 / 0,00 m |
| UAL1 | `Crouch_Fwd_Loop` | 2,00 s | ja | ja | 0,00 / 0,04 m |
| UAL1 | `Crouch_Idle_Loop` | 2,93 s | ja | ja | 0,00 / 0,01 m |
| UAL1 | `Dance_Loop` | 1,00 s | ja | ja | 0,00 / 0,14 m |
| UAL1 | `Death01` | 2,40 s | nein | nein | 0,46 / 0,48 m |
| UAL1 | `Driving_Loop` | 1,67 s | ja | ja | 0,00 / 0,00 m |
| UAL1 | `Fixing_Kneeling` | 5,20 s | nein | ja | 0,00 / 0,17 m |
| UAL1 | `Hit_Chest` | 0,33 s | nein | ja | 0,03 / 0,03 m |
| UAL1 | `Hit_Head` | 0,43 s | nein | ja | 0,00 / 0,03 m |
| UAL1 | `Idle_Loop` | 2,50 s | ja | ja | 0,00 / 0,01 m |
| UAL1 | `Idle_Talking_Loop` | 2,93 s | ja | ja | 0,00 / 0,01 m |
| UAL1 | `Idle_Torch_Loop` | 1,27 s | ja | ja | 0,00 / 0,00 m |
| UAL1 | `Interact` | 2,00 s | nein | ja | 0,00 / 0,01 m |
| UAL1 | `Jog_Fwd_Loop` | 0,93 s | ja | ja | 0,00 / 0,04 m |
| UAL1 | `Jump_Land` | 1,27 s | nein | ja | 0,03 / 0,09 m |
| UAL1 | `Jump_Loop` | 2,50 s | ja | ja | 0,00 / 0,02 m |
| UAL1 | `Jump_Start` | 1,33 s | nein | ja | 0,08 / 0,13 m |
| UAL1 | `PickUp_Table` | 0,83 s | nein | ja | 0,00 / 0,02 m |
| UAL1 | `Pistol_Aim_Down` | 0,17 s | nein | ja | 0,00 / 0,00 m |
| UAL1 | `Pistol_Aim_Neutral` | 0,17 s | nein | ja | 0,00 / 0,00 m |
| UAL1 | `Pistol_Aim_Up` | 0,17 s | nein | ja | 0,00 / 0,00 m |
| UAL1 | `Pistol_Idle_Loop` | 1,67 s | ja | ja | 0,00 / 0,00 m |
| UAL1 | `Pistol_Reload` | 1,67 s | nein | ja | 0,00 / 0,00 m |
| UAL1 | `Pistol_Shoot` | 0,63 s | nein | ja | 0,00 / 0,00 m |
| UAL1 | `Punch_Cross` | 1,00 s | nein | ja | 0,00 / 0,03 m |
| UAL1 | `Punch_Jab` | 0,87 s | nein | ja | 0,00 / 0,06 m |
| UAL1 | `Push_Loop` | 2,67 s | ja | ja | 0,00 / 0,03 m |
| UAL1 | `Roll` | 1,47 s | nein | ja | 0,10 / 0,31 m |
| UAL1 | `Sitting_Enter` | 1,30 s | nein | nein | 0,24 / 0,24 m |
| UAL1 | `Sitting_Exit` | 1,03 s | nein | nein | 0,24 / 0,25 m |
| UAL1 | `Sitting_Idle_Loop` | 1,67 s | ja | ja | 0,00 / 0,00 m |
| UAL1 | `Sitting_Talking_Loop` | 2,93 s | ja | ja | 0,00 / 0,00 m |
| UAL1 | `Spell_Simple_Enter` | 0,53 s | nein | ja | 0,03 / 0,03 m |
| UAL1 | `Spell_Simple_Exit` | 0,43 s | nein | ja | 0,03 / 0,03 m |
| UAL1 | `Spell_Simple_Idle_Loop` | 2,10 s | ja | ja | 0,00 / 0,00 m |
| UAL1 | `Spell_Simple_Shoot` | 0,50 s | nein | ja | 0,00 / 0,02 m |
| UAL1 | `Sprint_Loop` | 0,67 s | ja | ja | 0,00 / 0,04 m |
| UAL1 | `Swim_Fwd_Loop` | 1,33 s | ja | ja | 0,00 / 0,00 m |
| UAL1 | `Swim_Idle_Loop` | 3,33 s | ja | ja | 0,00 / 0,01 m |
| UAL1 | `Sword_Attack` | 1,53 s | nein | ja | 0,00 / 0,11 m |
| UAL1 | `Sword_Idle` | 1,67 s | nein | ja | 0,00 / 0,06 m |
| UAL1 | `Walk_Formal_Loop` | 1,33 s | ja | ja | 0,00 / 0,04 m |
| UAL1 | `Walk_Loop` | 1,33 s | ja | ja | 0,00 / 0,06 m |
| UAL2 | `A_TPose` | 2,50 s | nein | ja | 0,00 / 0,00 m |
| UAL2 | `Chest_Open` | 1,37 s | nein | ja | 0,00 / 0,05 m |
| UAL2 | `ClimbUp_1m` | 0,67 s | nein | ja | 0,00 / 0,14 m |
| UAL2 | `Consume` | 1,33 s | nein | ja | 0,00 / 0,00 m |
| UAL2 | `Farm_Harvest` | 2,50 s | nein | ja | 0,00 / 0,14 m |
| UAL2 | `Farm_PlantSeed` | 2,77 s | nein | ja | 0,00 / 0,05 m |
| UAL2 | `Farm_Watering` | 3,80 s | nein | ja | 0,00 / 0,04 m |
| UAL2 | `Hit_Knockback` | 0,83 s | nein | ja | 0,05 / 0,08 m |
| UAL2 | `Idle_FoldArms_Loop` | 2,50 s | ja | ja | 0,00 / 0,01 m |
| UAL2 | `Idle_Lantern_Loop` | 2,50 s | ja | ja | 0,00 / 0,00 m |
| UAL2 | `Idle_No_Loop` | 2,50 s | ja | ja | 0,00 / 0,01 m |
| UAL2 | `Idle_Rail_Call` | 2,50 s | nein | ja | 0,00 / 0,01 m |
| UAL2 | `Idle_Rail_Loop` | 2,50 s | ja | ja | 0,00 / 0,00 m |
| UAL2 | `Idle_Shield_Break` | 1,07 s | nein | ja | 0,00 / 0,12 m |
| UAL2 | `Idle_Shield_Loop` | 2,50 s | ja | ja | 0,00 / 0,01 m |
| UAL2 | `Idle_TalkingPhone_Loop` | 2,93 s | ja | ja | 0,00 / 0,01 m |
| UAL2 | `LayToIdle` | 1,53 s | nein | nein | 0,15 / 0,15 m |
| UAL2 | `Melee_Hook` | 0,47 s | nein | nein | 0,29 / 0,33 m |
| UAL2 | `Melee_Hook_Rec` | 0,60 s | nein | nein | 0,33 / 0,33 m |
| UAL2 | `NinjaJump_Idle_Loop` | 2,00 s | ja | ja | 0,00 / 0,02 m |
| UAL2 | `NinjaJump_Land` | 1,27 s | nein | ja | 0,06 / 0,14 m |
| UAL2 | `NinjaJump_Start` | 0,97 s | nein | nein | 0,13 / 0,14 m |
| UAL2 | `OverhandThrow` | 1,33 s | nein | ja | 0,00 / 0,32 m |
| UAL2 | `Shield_Dash` | 1,10 s | nein | ja | 0,07 / 0,27 m |
| UAL2 | `Shield_OneShot` | 0,83 s | nein | ja | 0,00 / 0,04 m |
| UAL2 | `Slide_Exit` | 0,50 s | nein | ja | 0,07 / 0,15 m |
| UAL2 | `Slide_Loop` | 2,00 s | ja | ja | 0,00 / 0,03 m |
| UAL2 | `Slide_Start` | 0,83 s | nein | ja | 0,07 / 0,10 m |
| UAL2 | `Sword_Block` | 1,23 s | nein | ja | 0,00 / 0,11 m |
| UAL2 | `Sword_Dash` | 1,57 s | nein | ja | 0,00 / 0,17 m |
| UAL2 | `Sword_Heavy_Combo` | 4,33 s | nein | ja | 0,00 / 0,39 m |
| UAL2 | `Sword_Regular_A` | 0,43 s | nein | ja | 0,05 / 0,14 m |
| UAL2 | `Sword_Regular_A_Rec` | 0,97 s | nein | ja | 0,05 / 0,08 m |
| UAL2 | `Sword_Regular_B` | 0,53 s | nein | ja | 0,03 / 0,09 m |
| UAL2 | `Sword_Regular_B_Rec` | 1,03 s | nein | ja | 0,05 / 0,09 m |
| UAL2 | `Sword_Regular_C` | 2,00 s | nein | ja | 0,05 / 0,19 m |
| UAL2 | `Sword_Regular_Combo` | 3,00 s | nein | ja | 0,00 / 0,20 m |
| UAL2 | `TreeChopping_Loop` | 0,97 s | ja | ja | 0,00 / 0,07 m |
| UAL2 | `Walk_Carry_Loop` | 2,00 s | ja | ja | 0,00 / 0,06 m |
| UAL2 | `Yes` | 2,50 s | nein | ja | 0,00 / 0,01 m |
| UAL2 | `Zombie_Idle_Loop` | 1,33 s | ja | ja | 0,00 / 0,02 m |
| UAL2 | `Zombie_Scratch` | 1,80 s | nein | ja | 0,00 / 0,18 m |
| UAL2 | `Zombie_Walk_Fwd_Loop` | 1,33 s | ja | ja | 0,00 / 0,10 m |

### Ersatz für die fehlenden Animationen

Gilt für Laden und Bodenschlag, die fehlen, und für den Sprungangriff, den der gewöhnliche Sprung nur teilweise
abdeckt.

Der Inhaber entscheidet. Die Vorschläge, der billigste zuerst:

1. **Behelf aus den freien Clips, kostet nichts.** Laden: `Sword_Block` (UAL2, 1,23 s, auf der Stelle ja,
   0,00 / 0,11 m) als gehaltene Haltung, oder `Sword_Idle`. Bodenschlag: `Sword_Attack`, langsamer abgespielt.
   Sprungangriff: `Jump_Start` (UAL1, 1,33 s, auf der Stelle ja, 0,08 / 0,13 m) oder `NinjaJump_Start` (UAL2,
   0,97 s, nicht auf der Stelle, 0,13 / 0,14 m) stark beschleunigt, ohne Schleife und Landung. Alle drei zeigen
   vermutlich kein echtes Aufladen, keinen Schlag gegen den Boden und keinen Angriff aus dem Sprung.
2. **Mixamo** (Konzept 9: nutzbar, die Dateien dürfen nicht weitergegeben werden). Kostenlos mit Adobe-Konto, das
   Konto und die Auswahl der Clips liegen beim Inhaber. Mixamo nutzt eigene Knochennamen (`mixamorig:…`) und braucht
   deshalb in T07 eine eigene Knochentabelle, was das Skript dort vorsieht. Herkunft und Lizenz kommen wie bei jeder
   Datei nach `assets/QUELLEN.md`.
3. **Vollfassungen von Quaternius**, bezahlt und nur mit Freigabe des Inhabers: UAL 1 Pro ab 9,99 $ oder Source ab
   14,99 $, UAL 2 Source ab 14,99 $ (Preise auf itch.io am 7. Dezember 2026). Ob sie Laden, Bodenschlag oder einen
   Sprungangriff enthalten, ist nicht geprüft. Der Animation Viewer zeigt alle Clips beider Fassungen.
4. **Bewegung aus Text** in Meshy oder Tripo, erst im bezahlten Monat von Teil 2b (Bericht, „Animationen kommen aus
   einer CC0-Bibliothek“).

Empfehlung der KI: Für T08 den Behelf aus Punkt 1 nehmen, denn Teil 2a soll nichts kosten, und das Laden ist am
Ladering schon erkennbar. Bodenschlag und Sprung werden erst in Teil 2b eingebaut. Über Mixamo oder
die Vollfassung lässt sich bei der Abnahme von Teil 2a (T10) entscheiden.

### Weitere Funde

- **Fehlende Texturen in der Figur:** `Superhero_Male_FullBody.gltf` verweist auf `T_Hair_1_Normal_png.png` und
  `T_Eye_Normal_png.png`, `Superhero_Female_FullBody.gltf` auf `T_Eye_Normal_png.png`. Diese Dateien fehlen im Paket.
  Der Import meldet je Datei `ERROR: Can't open file` und lässt die Normal-Map aus, endet aber mit Exit-Code 0.
  Betroffen sind nur Normal-Maps von Augen und Haaren. Die Dateien bleiben unverändert. Ob T07 oder T08 die Lücke
  schließt, etwa mit einer Kopie von `T_Eye_Normal.png` unter dem erwarteten Namen, entscheidet der Inhaber.
- **Zahl der Clips:** UAL 1 Standard und UAL 2 Standard enthalten je 43 Clips einschließlich `A_TPose`, also je
  42 Animationen. Der Bericht nannte für UAL 1 „45“ in der kostenlosen Fassung, für UAL 2 „etwa 70 %“ von über 130,
  also rund 90. Das Werbebild auf itch.io nennt für UAL 1 ebenfalls 45, für UAL 2 selbst 42. Die freien Fassungen sind
  damit kleiner als im Bericht angenommen, vor allem UAL 2. Wer mehr Clips braucht, findet sie nur in den
  Vollfassungen (Vorschlag 3 unter „Ersatz für die fehlenden Animationen“).
- Die Universal Animation Library 2 bringt eine weibliche Puppe mit (`Female Mannequin/Unreal-Godot/Mannequin_F.glb`),
  auf demselben Skelett.
- Die beiden Animationspakete enthalten je ein Bild mit den empfohlenen Import-Einstellungen für Godot:
  `assets/animationen/ual1_standard/Godot_Setup.png` und `assets/animationen/ual2_standard/Godot_Setup.png`. T07 kann
  sie heranziehen. Das Figurenpaket enthält kein solches Bild.
- Die Änderungsliste der UAL 2 auf itch.io reicht bis Stand 2.2 vom 28. September 2026. Die ZIP-Datei der freien
  Fassung stammt vom 16. Juni 2026. Die späteren Änderungen betreffen die Clips `Fall` und `Sword_Light_…`, die in der
  freien Fassung nicht vorkommen.
