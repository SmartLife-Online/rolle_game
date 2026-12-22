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

## 7. Dezember 2026, Import von Figur und Bibliotheken per Skript (KI, Ticket T07)

### Ablauf

`werkzeuge/figuren_einrichten.gd` richtet drei Dateien ein, die Liste steht am Anfang des Skripts:

| Datei | Art | Importer | Skelettpfad | „Fix Silhouette“ |
|---|---|---|---|---|
| `assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf` | Figur | `scene` | `Armature/Skeleton3D` | aus |
| `assets/animationen/ual1_standard/Unreal-Godot/UAL1_Standard.glb` | Bibliothek | `animation_library` | `Armature/Skeleton3D` | aus |
| `assets/animationen/ual2_standard/Unreal-Godot/UAL2_Standard.glb` | Bibliothek | `animation_library` | `Armature/Skeleton3D` | aus |

Das sind die Figur für den Helden und die beiden Dateien, aus denen die Rollentabelle oben Clips nennt. Die Dateien mit `_RM`, die zweite Figur, die Puppe und die Frisuren bleiben, wie Godot sie beim Sichten importiert hat.

```text
godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd
godot --headless --path . --import
godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd -- --pruefen
```

Je Datei entstehen `<datei>.knochen.tres` (die `BoneMap` mit `SkeletonProfileHumanoid`) und `<datei>.import`. Beide liegen unter `assets/` und stehen nicht im Git.

### Ausgabe des Prüfmodus auf dem PC

Stand vor der Nacharbeit nach dem Review. Die gültige Ausgabe steht unten unter „Nacharbeit nach dem Review“.

Mit Godot 4.7.2, nach Einrichten und Import, Exit-Code 0:

```text
  ok      Figur res://assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf: Skelett GeneralSkeleton mit 65 Knochen, davon 53 Profilknochen, alle 17 Pflichtknochen zugeordnet
  ok      Bibliothek res://assets/animationen/ual1_standard/Unreal-Godot/UAL1_Standard.glb: 43 Animationen, 2494 Spuren, alle auf %GeneralSkeleton, davon 2236 auf Profilknochen, die übrigen auf Knochen ohne Zuordnung: thumb_04_leaf_l, index_04_leaf_r, middle_04_leaf_r, pinky_04_leaf_r, ring_04_leaf_r, thumb_04_leaf_r
  ok      Bibliothek res://assets/animationen/ual2_standard/Unreal-Godot/UAL2_Standard.glb: 43 Animationen, 2494 Spuren, alle auf %GeneralSkeleton, davon 2236 auf Profilknochen, die übrigen auf Knochen ohne Zuordnung: thumb_04_leaf_l, index_04_leaf_r, middle_04_leaf_r, pinky_04_leaf_r, ring_04_leaf_r, thumb_04_leaf_r
3 Dateien, 0 mit Fehlern (Prüfung)
Dauer: 0.3 s
```

### Gebrauchte Zeit

- Einrichten: unter 1 Sekunde (0,5 s samt Start von Godot).
- Import der drei neu eingerichteten Dateien: 7 bis 9 Sekunden, gemessen in drei Durchgängen.
- Prüfmodus: unter 1 Sekunde (0,7 s samt Start von Godot).
- Arbeit der KI an Skript, Test und Dokumenten: nach der Uhr des PCs rund eine Viertelstunde, gerechnet ab dem letzten Commit um 17:32 Uhr. Handarbeit im Editor gab es keine.

### Befunde

- **Knochentabelle:** Der Vorschlag aus dem Skelett-Befund oben stimmt und steht jetzt als `knochen_quaternius()` im Skript, für Figur und beide Bibliotheken dieselbe. 53 der 56 Profilknochen sind zugeordnet, es fehlen nur Augen und Kiefer, die das Skelett nicht hat. Die zwölf `_leaf`-Knochen bleiben ohne Zuordnung und behalten ihren Namen.
- **Nach dem Import** heißt das Skelett der Figur `Armature/GeneralSkeleton` und ist als `%GeneralSkeleton` erreichbar. Die Knochen heißen wie im Profil, etwa `Hips`, `Spine` und `LeftUpperArm`.
- **„Fix Silhouette“ bleibt aus.** Alle drei Dateien stehen in T-Pose wie das Profil, und die Sichtprobe unten zeigt keine verschobene Haltung. Mit eingeschalteter Option wurde nicht verglichen. Für Figuren in A-Pose aus Teil 2b schaltet der Eintrag in der Liste sie ein.
- **Spuren auf Endknochen:** Je Bibliothek zeigen 2236 der 2494 Spuren auf Profilknochen. Die übrigen 258 gehören zu sechs Endknochen der Finger, die Godot als Knochen ohne Zuordnung erhält. Die Figur hat dieselben Knochen. Bei einem Skelett ohne sie lässt der `AnimationPlayer` die Spur aus, ohne Meldung und ohne den Skelettknoten zu bewegen (geprüft mit einem Wegwerf-Skript außerhalb des Repos an einem Skelett, das nur `Hips` hat). Die Import-Option `retarget/remove_tracks/unmapped_bones` würde diese Spuren entfernen. Sie ist nicht gesetzt, das Ticket nennt nur `BoneMap` und „Fix Silhouette“. Überholt: Seit der Nacharbeit unten ist die Option gesetzt.
- **Clips:** Je Bibliothek 43 Animationen, wie beim Sichten gezählt. Die Endung `_Loop` fehlt, `Idle` ist als Schleife markiert.
- **Sichtprobe der KI, kein Urteil über den Look:** Ein Wegwerf-Skript außerhalb des Repos hat acht Kopien der Figur nebeneinander gerendert, eine in Ruhepose und je eine in einem Bild aus `Idle`, `Jog_Fwd`, `Sword_Regular_A`, `Sword_Attack`, `Hit_Chest`, `Roll` und `Death01`, die Bibliotheken unter den Namen `ual1` und `ual2` an einem `AnimationPlayer` der Figur. Die Ruhepose ist eine T-Pose, die sieben Posen zeigen erkennbar Stehen, Laufen, zwei Hiebe, Treffer, Rolle und Liegen. Verdrehte Glieder oder ein verzerrtes Netz waren in dieser Größe nicht zu sehen. Hände, Finger und der Bewegungsablauf sind damit nicht beurteilt. Das Urteil aus der Spielkamera fällt der Inhaber in T08.
- **UIDs wechseln:** Das Skript ersetzt die `.import`-Datei vollständig, also auch die UID darin. Godot vergab beim Import danach jedes Mal eine andere UID als im Durchgang davor, in vier Durchgängen abwechselnd zwei Werte je Datei. Verweise auf Figur und Bibliotheken nennen deshalb den Pfad, nicht die UID. T08 trägt Pfade in `kampf_werte.gd` ein.
- **Fehlerfälle mit echten Dateien,** einmal von Hand ausgelöst: Der Prüfmodus direkt nach dem Einrichten, ohne Import, meldet je Datei „nicht als Szene importiert“ beziehungsweise „nicht als AnimationLibrary importiert“ und endet mit Exit-Code 1. Ein falscher Knochenname in der Tabelle (`neck_99` für `Neck`) erscheint nach dem Import als „Der Profilknochen Neck fehlt im importierten Skelett“. Ein falscher Skelettpfad bei einer Bibliothek erscheint als „2408 von 2408 Spuren zeigen nicht auf %GeneralSkeleton“. Ein falscher Knochenname bei einer Bibliothek blieb in diesem Stand ohne Meldung (Nacharbeit unten).
- **Meldungen des Imports:** unverändert nur die zwei fehlenden Normal-Maps der Figur (Weitere Funde oben), Exit-Code 0.

### Nacharbeit nach dem Review (7. Dezember 2026)

Das Review fand zwei Lücken. Beide sind geschlossen, die Einträge oben bleiben als Verlauf stehen.

**Spuren auf Knochen ohne Zuordnung.** Die `.import`-Datei jedes Eintrags enthält jetzt zusätzlich `"retarget/remove_tracks/unmapped_bones": true`. Der Import entfernt damit die 258 Spuren je Bibliothek, die auf Endknochen der Finger zeigten. Im Prüfmodus ist jede Spur, die nicht auf `%GeneralSkeleton:<Profilknochen>` zeigt, ein Fehler mit Datei, Clip und Pfad. Einzeln genannt werden je Datei höchstens fünf solche Spuren, dazu immer die Gesamtzahl. Eine Bibliothek ohne eine einzige Spur ist ebenfalls ein Fehler. Das Skelett der Figur behält alle 65 Knochen, die Option entfernt nur Spuren.

Ausgabe des Prüfmodus auf dem PC, mit Godot 4.7.2, nach Einrichten und Import, Exit-Code 0. Davor stehen die vier Zeilen zu den zwei fehlenden Normal-Maps der Figur (Weitere Funde oben), weil das Skript die Quelldatei jetzt liest (überholt, siehe „Zweites Review“ unten: Die Zeilen erscheinen nicht mehr):

```text
  ok      Figur res://assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf: Skelett GeneralSkeleton mit 65 Knochen, davon 53 Profilknochen, alle 17 Pflichtknochen zugeordnet
  ok      Bibliothek res://assets/animationen/ual1_standard/Unreal-Godot/UAL1_Standard.glb: 43 Animationen, 2236 Spuren, alle auf %GeneralSkeleton:<Profilknochen>
  ok      Bibliothek res://assets/animationen/ual2_standard/Unreal-Godot/UAL2_Standard.glb: 43 Animationen, 2236 Spuren, alle auf %GeneralSkeleton:<Profilknochen>
3 Dateien, 0 mit Fehlern (Prüfung)
Dauer: 1.1 s
```

**Knochennamen, die es in der Datei nicht gibt.** Godot meldet beim Import nicht, wenn die `BoneMap` einen Knochen nennt, den die Datei nicht hat. Bei einer Figur fiel das im Prüfmodus auf, bei einer Bibliothek nicht: Mit `LeftUpperArm → upperarm_x` meldete er „ok“ (Messung des Reviews: 2193 statt 2236 Spuren mit der Option oben, der Oberarm ohne Spur). Jetzt lesen Einrichten und Prüfmodus zuerst die Knochen der Quelldatei über `GLTFDocument` und vergleichen sie mit der Tabelle, auch wenn schon ein gültiger Import vorliegt.

Befunde dazu:

- **Tippfehler mit den echten Dateien ausgelöst:** In der Tabelle stand vorübergehend `upperarmx` statt `upperarm`. Das Einrichten meldete je Datei zwei Fehler, etwa „…/UAL1_Standard.glb: Der Knochen upperarmx_l für den Profilknochen LeftUpperArm kommt in der Datei nicht vor.“, und endete mit Exit-Code 1. Die drei `.import`-Dateien und die `BoneMap`-Dateien blieben unverändert (Prüfsummen vorher und nachher gleich). Der Prüfmodus meldete dieselben sechs Fehler und endete mit Exit-Code 1, obwohl der gültige Import aus dem Lauf davor noch vorlag. Danach stand die Tabelle wieder richtig, der Prüfmodus endete mit Exit-Code 0.
- **Knochennamen der Quelldatei:** `GLTFDocument.append_from_file` liefert die Namen, wie sie in der Datei stehen, auch mit Doppelpunkt. Tabelle und Datei laufen deshalb beide durch `knochenname()`, bevor sie verglichen werden. Geprüft im Test an einer erfundenen glTF-Datei mit Mixamo-Namen.
- **Zeiten:** Das Lesen einer Quelldatei dauert 0,2 bis 0,4 Sekunden. Einrichten 0,9 Sekunden, Prüfmodus 1,1 Sekunden, Import der drei Dateien 6 Sekunden. Neuere Zeiten unter „Zweites Review“ unten.
- **Sichtprobe wiederholt:** Dieselben acht Standbilder wie oben, nach dem neuen Import, ohne sichtbaren Unterschied. Es gelten dieselben Grenzen.
- **Nur glTF:** Die Prüfung der Quelldatei liest `.glb` und `.gltf`. Eine Datei in einem anderen Format, etwa `.fbx`, meldete sie als nicht lesbar. Kommt in Teil 2b ein solches Format dazu, braucht das Skript dafür einen eigenen Leser.

**Zweites Review, ebenfalls am 7. Dezember 2026.** Fünf kleinere Punkte, alle umgesetzt:

- **Quelldatei ohne Netze und Materialien lesen:** `fehler_in_der_quelldatei()` ruft `append_from_file()` jetzt mit `GLTFDocument.IMPORT_FLAG_DISCARD_MESHES_AND_MATERIALS` auf. Godot lädt dabei keine Texturen. Die Meldungen `Can't open file` zu den zwei fehlenden Normal-Maps der Figur erscheinen bei Einrichten und Prüfmodus nicht mehr, nur noch beim Import selbst. Das Lesen der Figur dauert rund 10 Millisekunden statt 0,4 Sekunden, das einer Bibliothek weiter rund 0,25 Sekunden, weil ihre Animationen bleiben. Einrichten 0,6 Sekunden, Prüfmodus 0,9 Sekunden.
- **Skelettpfad gegen die Quelldatei:** Nach dem Lesen erzeugt `GLTFDocument.generate_scene()` die Szene, wie der Import sie aufbaut, und der Skelettpfad des Eintrags wird darin aufgelöst. Bei Figur und beiden Bibliotheken liegt unter `Armature/Skeleton3D` ein `Skeleton3D` mit 65 Knochen. Die Knochennamen für den Vergleich mit der Tabelle kommen nur noch aus diesem Skelett. Sie tragen dort schon den Unterstrich statt des Doppelpunkts. Vorher schrieb das Einrichten bei falschem Skelettpfad mit Exit-Code 0 eine `.import`-Datei, und erst der Prüfmodus nach dem Import meldete den Fehler.
- **Falscher Skelettpfad mit den echten Dateien ausgelöst:** Für `UAL2_Standard.glb` stand vorübergehend `Armature/Skelett` in der Liste. Das Einrichten meldete „…/UAL2_Standard.glb: Unter dem Skelettpfad Armature/Skelett liegt in der Datei kein Skelett.“, schrieb die beiden anderen Dateien und endete mit Exit-Code 1. Die `.import`-Datei von UAL2 blieb die vollständige aus dem Import davor. Der Prüfmodus meldete denselben Fehler mit Exit-Code 1. Danach stand die Liste wieder richtig, Einrichten, Import und Prüfmodus endeten mit Exit-Code 0.
- **Szene, die sich nicht instanziieren lässt:** Liefert `instantiate()` für eine Figur `null`, brach die Prüfung bisher mit einem Skriptfehler ab, und die Figur galt als in Ordnung. Jetzt meldet sie „Die importierte Szene lässt sich nicht instanziieren.“ Nachgestellt mit einer leeren `PackedScene` über ein Wegwerf-Skript außerhalb des Repos, mit echten Dateien trat der Fall nicht auf.
- **Absolute Spuren:** Eine Spur `/%GeneralSkeleton:Hips` gilt im Prüfmodus jetzt als falsch. Godots Import erzeugt solche Pfade nicht, in den Bibliotheken kommt keine vor.

Die Ausgabe des Prüfmodus mit den Assets ist dieselbe wie oben unter „Nacharbeit nach dem Review“ (je Bibliothek 43 Animationen und 2236 Spuren, Exit-Code 0), ohne die Zeilen zu den Normal-Maps davor und mit `Dauer: 0.9 s`.

**Drittes Review, ebenfalls am 7. Dezember 2026.** Ein Punkt, umgesetzt:

- **Skelettpfad in Godots Schreibweise:** `get_node_or_null()` findet das Skelett auch über `./Armature/Skeleton3D`, `Armature//Skeleton3D`, `Armature/Skeleton3D/` oder `Armature/Skeleton3D:root`. Solche Pfade bestanden deshalb die Prüfung vor dem Schreiben. Die `.import`-Datei bekam dann etwa den Schlüssel `PATH:./Armature/Skeleton3D`, den der Import nicht erkennt: Die BoneMap blieb ohne Wirkung, das Einrichten endete trotzdem mit Exit-Code 0, und erst der Prüfmodus meldete „2408 von 2408 Spuren …“ (Messung des Reviews). Jetzt vergleicht `fehler_in_der_quelldatei()` den Pfad mit `get_path_to()` des gefundenen Skeletts und meldet eine abweichende Schreibweise mit dem richtigen Pfad. Der Pfad wird nicht still umgeschrieben, die Liste bleibt die einzige Quelle.
- **Mit Kopien der echten Dateien ausgelöst,** in einem Wegwerf-Projekt außerhalb des Repos: `./Armature/Skeleton3D` für `UAL1_Standard.glb`. Das Einrichten meldete „…/UAL1_Standard.glb: Der Skelettpfad ./Armature/Skeleton3D ist nicht in Godots Schreibweise, richtig ist Armature/Skeleton3D.“ und endete mit Exit-Code 1. `.import`-Datei und `BoneMap` dieser Datei blieben unverändert (Prüfsummen gleich). Der Prüfmodus meldete denselben Fehler mit Exit-Code 1. Mit der echten Liste im Repo endet der Prüfmodus mit Exit-Code 0, Ausgabe wie oben, `Dauer: 0.9 s`.

## 7. Dezember 2026, Held als Figur in der Kampf-Probe (KI, Ticket T08)

### Einbau

- **Figur:** `Superhero_Male_FullBody.gltf` aus T07 ersetzt Kapsel, glimmenden Kern und die Klinge, die der Code schwang. Die Kollisionsform bleibt die Kapsel aus `held_radius`. Die Figur blickt nach +Z, der Held nach −Z, der Code dreht sie deshalb um 180°.
- **Bibliotheken:** `UAL1_Standard.glb` als `ual1` und `UAL2_Standard.glb` als `ual2` hängen getrennt an einem `AnimationPlayer` der Figur. Die Spuren auf `%GeneralSkeleton` greifen ohne Umbau.
- **Rollen:** Welcher Clip spielt, berechnet `Held.rolle()` aus dem Kampfzustand: Zustand, Nummer des Schlags, Bewegung und ein Treffer im Zustand `FREI`. Wechselt die Rolle, startet ihr Clip mit `play(clip, held_ueberblenden, tempo)`. `Held.Zustand` ist unverändert. Die Zuordnung steht in `kampf_werte.gd` unter `held_clips`, nach der Tabelle aus T06 oben:

  | Rolle | Clip | Tempo |
  |---|---|---|
  | `stehen` | `ual1/Idle` | 1 |
  | `laufen` | `ual1/Jog_Fwd` | 1 |
  | `schlag_1` | `ual2/Sword_Regular_A` | 3,6 |
  | `schlag_2` | `ual2/Sword_Regular_B` | 3,7 |
  | `schlag_3` | `ual2/Sword_Regular_C` | 5,8 |
  | `laden` | `ual2/Sword_Block` | 1 → 0,7 (Nachtrag unten) |
  | `schwer` | `ual1/Sword_Attack` | 7,3 |
  | `stoss` | `ual1/Spell_Simple_Shoot` | 1 |
  | `ausweichen` | `ual1/Roll` | 7,3 |
  | `treffer` | `ual1/Hit_Chest` | 1 |
  | `tod` | `ual1/Death01` | 1 |

  Für Laden und Tod gilt der Vorschlag aus T06. Die Entscheidung des Inhabers dazu steht aus, ein anderer Clip ist nur ein anderer Eintrag in den Werten. *Nachtrag:* Seit der Entscheidung des Inhabers vom 7. Dezember 2026 läuft `ual2/Sword_Block` mit Tempo 0,7, und der Block hält bis zur vollen Ladung, siehe „Entscheidung des Inhabers zu Laden und Tod“.
- **Klinge:** Sie hängt an einem `BoneAttachment3D` am Knochen `RightHand` und zeigt in Richtung des Daumens, der X-Achse des Knochens im Humanoid-Profil. Maße und Material wie bisher, 1,5 m lang. In den Standbildern zeigt sie im Stehen nach vorn oben und im Block senkrecht nach oben.
- **Färbung:** Aufblitzen bei Treffern, Ausweichen und Unverwundbarkeit färben die Kapsel weiter ganz um. Über der Figur liegen sie als halbdurchsichtiger Überzug (`material_overlay`, Deckkraft 0,55). Ladering, Licht des Helden und die Anzeigen am Boden sind unverändert.
- **Tod:** Mit Figur kippt der Code den Helden nicht mehr, den Sturz zeigt `Death01`. Mit Grundformen kippt er wie bisher.

### Treffermoment in den Clips

Gemessen mit einem Wegwerf-Skript außerhalb des Repos an der Figur mit den Bibliotheken: Lage der Klingenspitze, 1,53 m entlang der Daumenachse der rechten Hand, in 60 Proben je Clip. Als Treffermoment im Clip gilt der Zeitpunkt, zu dem die Spitze im schnellsten Schwung genau vor dem Körper vorbeikommt. Ohne Tempo käme der sichtbare Schwung 0,18 bis 0,57 Sekunden nach dem Treffer im Spiel.

| Rolle | Clip | Länge | Klinge vorn bei | Treffermoment in den Werten | Tempo | Klinge vorn dann bei |
|---|---|---|---|---|---|---|
| `schlag_1` | `Sword_Regular_A` | 0,43 s | 0,25 s | `schlag_ausholen[0]` = 0,07 s | 3,6 | 0,069 s |
| `schlag_2` | `Sword_Regular_B` | 0,53 s | 0,26 s | `schlag_ausholen[1]` = 0,07 s | 3,7 | 0,070 s |
| `schlag_3` | `Sword_Regular_C` | 2,00 s | 0,69 s | `schlag_ausholen[2]` = 0,12 s | 5,8 | 0,119 s |
| `schwer` | `Sword_Attack` | 1,53 s | 0,44 s | `schwer_ausholen` = 0,06 s | 7,3 | 0,060 s |

- `Sword_Regular_A` schlägt von rechts unten nach links oben, `Sword_Regular_B` von links nach rechts, `Sword_Regular_C` erst flach von rechts nach vorn (Spitze vorn bei 0,16 s, langsamer) und dann den schnellsten Hieb von rechts oben nach links unten. Gezählt ist dieser zweite Hieb, er passt zum weiten Abschluss der Folge. `Sword_Attack` holt über den Kopf aus und schlägt von rechts oben nach links unten.
- Bei diesem Tempo endet jeder Schlag-Clip vor dem Nachlauf aus den Werten und bleibt im letzten Bild stehen, bis der Held wieder frei ist: Schlag 1 nach 0,12 von 0,23 s, Schlag 2 nach 0,14 von 0,23 s, Schlag 3 nach 0,34 von 0,44 s, schwerer Schlag nach 0,21 von 0,46 s.
- **Ausweichen:** `Roll` dauert 1,47 s, `ausweichen_dauer` 0,2 s. Ohne Tempo zeigte der Held nur die ersten 14 % der Rolle. Mit 7,3 rollt er in 0,2 s ganz ab.
- **Ohne Tempo gelassen:** `Jog_Fwd` entspricht 5,4 m/s, `held_tempo` ist 6,5 m/s. Ein Tempo von 1,2 gliche das Rutschen der Füße aus, betrifft aber keinen Treffermoment. `Sword_Block` hält den Block etwa von 0,12 bis 0,62 s und senkt die Klinge bis 1,2 s wieder. Wer länger lädt, sieht die Klinge sinken. *Nachtrag:* Seit der Entscheidung des Inhabers vom 7. Dezember 2026 läuft `ual2/Sword_Block` mit Tempo 0,7, und der Block hält bis zur vollen Ladung, siehe „Entscheidung des Inhabers zu Laden und Tod“. `Spell_Simple_Shoot` bewegt die rechte Hand kaum, der Stoß trifft sofort. `Hit_Chest` (0,33 s) passt in die 0,5 s der Trefferreaktion.

### Prüfungen der KI

- **Tests:** Der Kampf-Test prüft die Rolle in allen elf Rollen, ohne Figur und mit den Werten der Probe. Mit Figur prüft er zusätzlich, welchen Clip die Figur spielt. Auf dem PC mit Assets 90 Prüfungen, 0 Fehler, davon 17 zum Clip. Im frischen Klon ohne Assets 73 Prüfungen, 0 Fehler.
- **Sichtprobe im Spiel, kein Urteil über Look oder Lesbarkeit:** Ein Wegwerf-Skript außerhalb des Repos hat die Probe mit Fenster gestartet, einen Kriecher und einen Brecher gesetzt, zwei Schläge, Laufen und Stehen ausgelöst und 14 Bilder aus der Spielkamera gespeichert. Die Figur blickt zur Maus, die Klinge liegt in der Hand, und der Schwung kommt vorn vorbei, während der Bogen des Treffers am Boden steht. Die rote Linie des Kriechers und der Kreis des Brechers sind neben der Figur zu sehen. Bewegungsabläufe in voller Geschwindigkeit hat die KI nicht gesehen.
- **Fehlerfälle von Hand,** im Kopfmodus mit Assets und einmal im frischen Klon:
  - Fehlende Figur: „Figur des Helden nicht ladbar: res://assets/figuren/…/Superhero_Male_FullBody.gltf. Der Held bleibt aus Grundformen.“ Ebenso mit einem erfundenen Pfad.
  - Figur ohne Einrichtung (`Superhero_Female_FullBody.gltf`): „Figur des Helden ohne %GeneralSkeleton: … Einrichten mit werkzeuge/figuren_einrichten.gd, dann importieren. Der Held bleibt aus Grundformen.“
  - Fehlender Clip: „Clip 'ual2/Gibt_Es_Nicht' für die Rolle 'schlag_2' fehlt in den Animationsbibliotheken.“, einmal beim Start, bei drei Schlagfolgen danach keine weitere Meldung.
  - Fehlende Bibliothek: „Animationsbibliothek 'ual3' nicht ladbar: res://assets/animationen/fehlt.glb“. Unbekannte Rolle: „Unbekannte Rolle in KampfWerte.held_clips: schlag2“. Tempo für einen Clip, den keine Rolle nutzt: „Tempo für einen Clip, den keine Rolle nutzt, in KampfWerte.held_clip_tempo: ual1/Tippfehler“.
  - Zwei Rollen mit demselben Clip: Schlag 2 startet ihn von vorn (Position 0,217 s vor dem Wechsel, 0,017 s danach).

### Gebrauchte Zeit

- Einbau durch die KI, von den ersten Messungen über Code und Tests bis zu diesen Notizen: nach der Uhr des PCs rund eine halbe Stunde, gerechnet ab dem Commit von T07 um 19:32 Uhr. Handarbeit im Editor gab es keine.
- Laden der Figur samt Bibliotheken beim Start der Probe: nicht eigens gemessen. Der Kampf-Test startet die Probe 12-mal und dauert auf dem PC 4,5 Sekunden, vor T08 waren es 1,0 Sekunden mit 26 statt 90 Prüfungen.

### Urteil des Inhabers aus der Spielkamera

Nach einer Runde mit Figur, am 7. Dezember 2026 im Chat:

- **Ankündigungen am Boden:** lesbar. Laut Inhaber waren sie alle gut.
- **Silhouette:** nicht ausdrücklich beurteilt. Zum Modell: Die Figur in Unterhose ist für den Helden vorerst relativ okay, weil er später eine Rüstung bekommt.
- **Bewegung:** sah komisch aus. Nach vorn passte es, aber in jede Richtung sah es aus, als renne der Held nach vorn, etwa beim Laufen zur Seite. Ursache und Nacharbeit im nächsten Abschnitt.
- **Nachtrag, ebenfalls am 7. Dezember 2026,** nach der Nacharbeit unten, im Chat auf die Frage, ob die Silhouette aus der Spielkamera gut zu erkennen ist: „Ja jetzt sieht es gut aus.“ Damit ist die Silhouette erkennbar, und der Stand mit der Drehung in die Laufrichtung sieht für den Inhaber gut aus.

### Nacharbeit: Die Figur dreht sich in die Laufrichtung

- **Ursache:** Der Held schaut immer zur Maus (`blick`), auch beim Laufen. Die freien Bibliotheken haben nur einen Lauf nach vorn (`Jog_Fwd`), keinen zur Seite und keinen rückwärts (Liste aller Clips oben). Zur Seite rannte die Figur deshalb nach vorn und rutschte dabei seitlich. Beim Ausweichen galt dasselbe für die Rolle.
- **Jetzt** dreht sich nur die Figur: beim Laufen in die Laufrichtung, beim Ausweichen in die Ausweichrichtung, sonst zur Maus (`Held.richtung_der_figur()`). Angriffe zielen weiter zur Maus, die Spielregeln sind unverändert. Wer läuft und dabei zuschlägt, sieht die Figur zur Maus herumschwingen. Die Drehung gleitet, ihr Tempo steht in `held_figur_drehen` (20). Die Grundformen schauen wie bisher immer zur Maus.
- **Sichtprobe der KI:** fünf Bilder aus der Spielkamera, Maus links: Im Stehen schaut die Figur zur Maus, beim Laufen nach rechts, zur Kamera und nach links in die Laufrichtung, danach wieder zur Maus. Ob das beim Spielen gut wirkt, beurteilt der Inhaber.
- **Ohne Drehung ginge es nur mit Clips für jede Richtung,** etwa aus Mixamo oder einer Vollfassung von Quaternius (Vorschläge 2 und 3 unter „Ersatz für die fehlenden Animationen“). Ob die Vollfassungen Läufe zur Seite enthalten, ist nicht geprüft. Die Entscheidung liegt beim Inhaber.
- **Prüfungen:** Kampf-Test auf dem PC 98 Prüfungen, 0 Fehler, im frischen Klon ohne Assets 79 Prüfungen, 0 Fehler. Neu geprüft wird die Richtung der Figur beim Laufen, im Stehen und beim Ausweichen, mit Figur auch, ob sie sich dorthin gedreht hat.

### Entscheidung des Inhabers zu Laden und Tod (7. Dezember 2026)

Offen aus T06, entschieden im Chat nach dem Vorschlag der KI:

- **Laden:** `ual2/Sword_Block` bleibt, jetzt mit Tempo 0,7. Die Blockhaltung steht im Clip von etwa 0,12 bis 0,63 s, danach senkt sich die Klinge (Spitze schneller als 2 m/s ab 0,64 s, gemessen in 120 Proben). Mit Tempo 0,7 hält der Block bis 0,9 s, also bis zur vollen Ladung nach `schwer_ladezeit`. Wer danach weiter lädt, sieht die Klinge sinken. Einen echten Clip zum Aufladen gäbe es erst aus Mixamo oder vielleicht aus einer Vollfassung.
- **Tod:** `ual1/Death01` bleibt. Der Körper fällt 0,46 m nach hinten, das spielt keine Rolle, weil die Runde mit dem Tod endet. `Hit_Knockback` ist verworfen.
- Die übrigen offenen Punkte aus T06 sind nicht entschieden: Bodenschlag und Sprungangriff der Gegner (Teil 2b), eine Zeile je Paketordner in `assets/QUELLEN.md` und die zwei fehlenden Texturen der Figur.
- Geprüft nach der Änderung: Skriptprüfung 21 Skripte, 0 Fehler, `--quit-after 300` ohne Meldung, Kampf-Test 98 Prüfungen, 0 Fehler, Test des Zahlenmodells 25, Test aus T07 47 Prüfungen, je 0 Fehler, Simulation kurz ohne ✗. Gespielt hat der Inhaber diesen Stand noch nicht.

### Entscheidungen des Inhabers zu den übrigen Punkten aus T06 (7. Dezember 2026)

Entschieden im Chat nach den Empfehlungen der KI:

- **Eine Zeile je Paketordner in `assets/QUELLEN.md` reicht.** Sie deckt alle unveränderten Dateien des Pakets ab. Eine Datei, die verändert, kopiert oder aus einer anderen Quelle ergänzt wird, bekommt eine eigene Zeile. Festgehalten in `AGENTS.md` und im Abschnitt „Pakete“ von `assets/QUELLEN.md`.
- **Die zwei fehlenden Normal-Maps der Figur sind ergänzt.** Das Paket enthält `T_Hair_1_BaseColor_png.png` und `T_Hair_2_BaseColor_png.png` als byteweise gleiche Kopien der Dateien ohne `_png`. Die fehlenden `T_Eye_Normal_png.png` und `T_Hair_1_Normal_png.png` sind deshalb als unveränderte Kopien von `T_Eye_Normal.png` und `T_Hair_1_Normal.png` angelegt, mit eigener Zeile unter „Ergänzte Dateien“ in `assets/QUELLEN.md`. Danach Einrichten, Import und Prüfmodus mit Exit-Code 0. Der Import der Figur meldet kein `Can't open file` mehr. `Superhero_Female_FullBody.gltf` ist nicht neu importiert, sie nutzt die Kopie erst beim nächsten Import. Kampf-Test 98 Prüfungen, 0 Fehler, `--quit-after 300` ohne Meldung. Aus der Spielkamera ist kein Unterschied zu erwarten, der Nutzen ist ein Import ohne Fehlermeldung.
- **Bodenschlag und Sprungangriff der Gegner** entscheidet der Inhaber erst in T10, zusammen mit Teil 2b. Vermerkt in den Hinweisen von T10.

## 7. Dezember 2026, Raum der Kampf-Probe aus dem Bausatz (KI, Ticket T09)

### Einbau

- **Teile:** Boden, Wände und Säulen der Arena zeigen drei Teile des KayKit Dungeon Pack 1.1 Free, eingetragen in `kampf_werte.gd` unter `raum_teile`. Die Dateien liegen in `assets/bausaetze/kaykit_dungeon_pack_1_1_free/Assets/gltf/` und sind unverändert, auch ihr Material.
- **Maße der Teile,** gemessen mit einem Wegwerf-Skript außerhalb des Repos an den importierten Szenen (Ausdehnung aller Netze). Sie stehen als `raum_teil_masse` in den Werten, der Code vermisst nichts zur Laufzeit:

  | Teil | Datei | Ausdehnung x / y / z | Ursprung | Eintrag in `raum_teil_masse` |
  |---|---|---|---|---|
  | `boden` | `floor_tile_large.gltf` | 4,00 / 0,15 / 4,00 m, y von −0,10 bis 0,05 | Mitte, 0,05 m unter der Oberseite | `Vector3(4.0, 0.05, 4.0)` |
  | `wand` | `wall.gltf` | 4,00 / 4,00 / 1,00 m | Mitte des Fußes | `Vector3(4.0, 4.0, 1.0)` |
  | `saeule` | `pillar.gltf` | 1,50 / 4,00 / 1,50 m | Mitte des Fußes | `Vector3(1.5, 4.0, 1.5)` |

  x ist die Länge und z die Tiefe, mittig um den Ursprung. y ist die Höhe der Oberseite über dem Ursprung, bei Wand und Säule also die ganze Höhe.
- **Nur die Hülle:** Jeder Quader der Arena behält seinen `StaticBody3D` mit `BoxShape3D` aus `arena_breite`, `arena_tiefe`, `saeulen` und `saeulen_groesse`. Statt des `BoxMesh` hängt eine Reihe gleicher Bausatzteile daran, entlang der längeren Seite, gestreckt auf genau die Maße des Quaders. Die Szenen des Bausatzes enthalten selbst keine Kollision (je Teil ein Netz, kein Körper).
- **Wände:** Quader 28 × 1,6 × 1 m oben und unten, 1 × 1,6 × 18 m links und rechts. Oben und unten je 7 Teile in voller Länge (4 m). Links und rechts je 5 Teile, auf 3,6 m gestaucht (Faktor 0,9), um 90° gedreht. Die Höhe von 4 m ist auf 1,6 m gestaucht (Faktor 0,4), die Tiefe von 1 m passt ohne Streckung. Ein höheres Wandteil würde vor der Kamera den unteren Rand der Arena verdecken, die Wand bleibt deshalb so hoch wie der Quader.
- **Säulen:** je ein Teil auf 1,4 × 3 × 1,4 m (Faktor 0,93 in der Breite, 0,75 in der Höhe).
- **Boden:** Die bisherige Fläche von 38 × 30 m ist mit 10 × 8 = 80 ganzen Teilen gedeckt, also 40 × 32 m, mittig und ohne Streckung. Die Teile liegen 0,05 m tiefer, damit ihre Oberseite auf Höhe 0 liegt: Die Ankündigungen beginnen bei 0,02 m über dem Boden und lägen sonst unter den Steinen.
- **Fuß und Schaft:** Fuß und Kopf der Säule sind 1,5 m breit, der Schaft dazwischen 1,11 m. Der Fuß der Wand (bis 0,4 m Höhe) und ihre Abdeckung sind 1 m tief, das Mauerwerk dazwischen 0,5 bis 0,66 m. Nach der Streckung deckt sich also der Fuß mit der Kollisionsform. Den Schaft der Säule erreicht der Held nicht ganz, es bleiben etwa 0,18 m.
- **Unverändert:** Feuerschalen, Licht, Nebel und Kamera. Das Material des Bodens ist nicht abgedunkelt, darüber entscheidet der Inhaber nach dem Spielen (Ticket T09).

### Prüfungen der KI

- **Tests:** Der Kampf-Test prüft den Raum in drei Läufen: mit leeren Pfaden, mit den Werten der Probe und mit einem falschen Pfad zur Wand. In jedem Lauf stehen dieselben acht Kollisionsquader an denselben Stellen, und der Held prallt an der rechten Wand bei x = 12,60 und an einer Säule bei z = −1,90 ab. Liegt der Bausatz vor, prüft der Test zusätzlich: alle drei Teile geladen, die Hülle jedes Quaders auf einen Millimeter so groß wie seine Kollisionsform, Oberseite des Bodens auf Höhe 0, bisherige Bodenfläche gedeckt. Auf dem PC mit Assets 116 Prüfungen, 0 Fehler. Im frischen Klon ohne Assets 91 Prüfungen, 0 Fehler.
- **Gegenprobe** mit vorübergehend geänderten Werten, danach zurückgesetzt: Höhe der Wand 3 statt 4 m, Oberseite des Bodens 0,15 statt 0,05 m und ein Tippfehler im Pfad der Säule ergaben 4 Fehler und Exit-Code 1.
- **Sichtprobe im Spiel, kein Urteil über Look oder Lesbarkeit:** Ein Wegwerf-Skript außerhalb des Repos hat die Probe mit Fenster gestartet und 17 Bilder aus der Spielkamera gespeichert (1600 × 900): in der Mitte mit Linie und Kreis, an jeder der vier Wände, in zwei Ecken, an einer Säule und im Kampf neben einer Feuerschale. Dazu dieselben Bilder mit Grundformen zum Vergleich.
  - Zwischen den Bodenteilen, zwischen den Wandteilen und in den Ecken ist in keinem Bild der Hintergrund zu sehen. Die Wandteile zeigen an jeder Stoßstelle eine Fuge in der Abdeckung, sie gehört zum Teil.
  - Die rote Linie des Kriechers und der orange Kreis des Brechers sind in den Bildern zu sehen, auch neben der Feuerschale. Der neue Boden ist deutlich heller als der alte (helles Graubeige statt fast schwarz) und wird im Licht der Feuerschalen rötlich. Der Abstand zwischen Ankündigung und Boden ist damit kleiner als vorher. Ob das beim Spielen gut lesbar ist, beurteilt der Inhaber.
  - Das gestauchte Mauerwerk der Wand ist aus der Spielkamera als schmaler Streifen unter der Abdeckung zu sehen.
- **Fehlerfälle von Hand,** im Kopfmodus mit Assets über ein Wegwerf-Skript außerhalb des Repos. Die Probe lief in jedem Fall weiter:
  - Tippfehler im Pfad der Wand: „Raumteil 'wand' nicht ladbar: res://assets/bausaetze/kaykit_dungeon_pack_1_1_free/Assets/gltf/wal.gltf. Es bleibt die Grundform.“ Boden und Säulen blieben Bausatzteile. Davor steht Godots eigene Meldung „Resource file not found“ mit demselben Pfad.
  - Pfad zu einer Datei, die keine Szene ist (ein Geräusch als Boden): „Raumteil 'boden' nicht ladbar: res://assets/geraeusche/knifeSlice.ogg. Es bleibt die Grundform.“
  - Fehlende Maße: „Raumteil 'saeule' (res://…/pillar.gltf) ohne gültige Maße in KampfWerte.raum_teil_masse: (0.0, 0.0, 0.0). Es bleibt die Grundform.“ Ebenso mit einem Maß von 0.
  - Unbekanntes Teil: „Unbekanntes Raumteil in KampfWerte.raum_teile: decke“.
  - Im frischen Klon meldet die Probe bei jedem Start die drei fehlenden Teile mit Pfad, wie die Geräusche und die Figur.

### Urteil des Inhabers aus der Spielkamera

Steht aus. Der Inhaber prüft beim Spielen, ob Linie und Kreis der Ankündigungen auf dem neuen Boden gut lesbar sind. Bei Bedarf wird der Boden danach per Material abgedunkelt oder entsättigt (Ticket T09).

**Nachtrag, ebenfalls am 7. Dezember 2026.** Die KI hatte vier Punkte als offen genannt: die Lesbarkeit von Linie und Kreis auf dem helleren, neben den Feuerschalen rötlichen Boden, Lücken und Überlappungen, das Aussehen der gestauchten Wand und des schmaleren Säulenschafts und die nicht gemessene Bildrate. Dazu hatte der Inhaber drei Standbilder aus der Spielkamera und den Befehl zum Starten der Probe. Seine Antwort im Chat: „Für mich sehen die 4 Punkte, die du erwähnt hast, als offen zu prüfen, gut aus für den Stand. Natürlich müssen wir die später noch deutlich verbessern, aber für den jetzigen Stand reicht das aus.“

- **Ausgelegt als:** Linie und Kreis sind auf dem neuen Boden gut genug lesbar, der Boden wird jetzt nicht abgedunkelt. Störende Lücken oder Überlappungen hat der Inhaber nicht gesehen. Gestauchte Wand und Säulenschaft reichen für diesen Stand.
- **Nicht gesagt:** ob das Urteil aus einer gespielten Runde stammt oder aus den Standbildern. Zur Bildrate gibt es weiter keine Messung.
- **Für später vorgemerkt, ohne Ticket:** Der Inhaber will alle vier Punkte noch deutlich verbessern.

**Nacharbeit nach Code-Review, ebenfalls am 7. Dezember 2026.** Der Kampf-Test verlangte bei vorhandenem Bausatz immer alle drei Teile. Jetzt leitet er die Erwartung je Teil aus dessen Pfad in den Werten ab: Ein Teil mit Pfad muss geladen sein, ein Teil mit leerem Pfad bleibt Grundform, und Oberseite und Fläche des Bodens prüft er nur bei einem Boden mit Pfad. Gegenprobe mit vorübergehend geändertem `kampf_werte.gd`: leerer Pfad zu Wand oder Säule 116 Prüfungen, 0 Fehler, leerer Pfad zum Boden 115, 0 Fehler, Tippfehler im Pfad der Wand 2 Fehler, im Pfad des Bodens 3 Fehler. Mit den Werten der Probe unverändert 116 Prüfungen mit Assets und 91 im frischen Klon, je 0 Fehler. Der Spielcode ist unverändert.

## 8. Dezember 2026, Abnahme von Teil 2a und Entscheidung über Teil 2b (Inhaber und KI, Ticket T10)

Abgenommen ist der Stand des Commits `c606efd` (T09): der Held als CC0-Figur mit Animationen aus beiden Bibliotheken (T08), der Raum aus dem Bausatz (T09) und die fünf Geräusche (T02). Code, Szenen und Werte sind seitdem unverändert. Die Gegner bestehen weiter aus Grundformen.

### Kriterien aus Plan 2, soweit sie Teil 2a betreffen

| Kriterium | Urteil | Beleg |
|---|---|---|
| Drei Angriffs- und eine Trefferanimation laufen auf einem gemeinsamen menschenähnlichen Skelett, in Godot per Retargeting übertragen. | erfüllt | **Technisch, am 8. Dezember 2026 neu gelaufen:** Der Prüfmodus endet mit Exit-Code 0. Die Figur hat das Skelett `GeneralSkeleton` mit 65 Knochen, davon 53 Profilknochen, alle 17 Pflichtknochen sind zugeordnet. Je Bibliothek zeigen 43 Animationen mit 2236 Spuren auf `%GeneralSkeleton:<Profilknochen>`. Die Figur bringt keine eigenen Clips mit (Skelett-Befund aus T06), jede Bewegung kommt also über das Humanoid-Profil aus den Bibliotheken. Der Kampf-Test prüft mit Figur, dass sie bei Schlag 1 bis 3 `ual2/Sword_Regular_A`, `_B` und `_C`, beim schweren Schlag `ual1/Sword_Attack` und bei einem Treffer im Stehen `ual1/Hit_Chest` spielt (116 Prüfungen, 0 Fehler). Das sind vier Angriffs- und eine Trefferanimation. **Grenze:** Figur und Bibliotheken nutzen dieselbe Skelettfamilie, mit gleichen Knochennamen und gleicher Hierarchie (Skelett-Befund aus T06). Retargeting zwischen verschieden benannten oder gebauten Skeletten ist damit nicht gezeigt, das prüft Teil 2b an den KI-Figuren. **Urteil des Inhabers:** Die Schläge und die Trefferreaktion sehen beim Spielen richtig aus, ohne verdrehte Glieder oder verzerrtes Netz. |
| Die Silhouetten sind aus der Spielkamera gut zu erkennen. | erfüllt, für den Helden | **Urteil des Inhabers:** Die Silhouette des Helden ist auch im neuen Raum mit dem helleren Boden gut zu erkennen. Teil 2a hat nur eine Figur. Die Silhouetten von Kriecher und Brecher als Figuren prüft Teil 2b. |
| Raum, Figuren und die fünf Geräusche wirken zusammen stimmig. | erfüllt, für diesen Stand | **Urteil des Inhabers** nach dem Spielen: Figur, Raum und Geräusche wirken zusammen stimmig. Der Raum soll später noch deutlich besser werden. |

Kein Kriterium ist „nicht erfüllt“, es entsteht deshalb kein Ticket für eine Nacharbeit.

Die übrigen Kriterien aus Plan 2 betreffen die KI-Figuren und sind hier nicht beurteilt. Teil 2b prüft sie: Knochennamen der erzeugten Skelette und „Fix Silhouette“ bei A-Pose, höchstens etwa vier Stunden je neuem Gegner und zwei von drei Figuren ohne Handarbeit an den Gewichten.

### Gebrauchte Zeit aus T07 und T08

Erster Anhaltspunkt für das Ziel von etwa vier Stunden je Gegner. Die Zahlen stammen aus den Abschnitten zu T07 und T08 oben und aus den Zeiten der Commits. Eigens gestoppt wurde nichts.

| Arbeit | Zeit | Quelle |
|---|---|---|
| T07, erster Durchgang: Import-Skript, Test und Dokumente | rund 15 Minuten Arbeit der KI | Abschnitt zu T07, gerechnet ab dem Commit von T06 um 17:32 Uhr |
| T07 bis zum Commit, mit drei Reviews und ihrer Nacharbeit | 2 Stunden nach der Uhr | Commits T06 um 17:32 Uhr und T07 um 19:32 Uhr am 7. Dezember 2026 |
| T08, erster Durchgang: Messungen, Code, Tests und Notizen | rund 30 Minuten Arbeit der KI | Abschnitt zu T08, gerechnet ab dem Commit von T07 |
| T08 bis zum Commit, mit Spielen, der Drehung in die Laufrichtung, den Entscheidungen zu Laden und Tod und den zwei Normal-Maps | 4 Stunden nach der Uhr | Commits T07 um 19:32 Uhr und T08 um 23:32 Uhr am 7. Dezember 2026 |
| Je Lauf: Einrichten, Import der drei Dateien, Prüfmodus | 0,6 Sekunden, 6 bis 9 Sekunden, 0,9 Sekunden | Abschnitt zu T07 |
| Handarbeit im Editor | keine | Abschnitte zu T07 und T08 |

- **Zusammen:** rund 45 Minuten Arbeit der KI im ersten Durchgang, 6 Stunden nach der Uhr von Commit zu Commit. In den 6 Stunden stecken Reviews, Nacharbeit, Spielen und Wartezeiten. Wie viel davon Arbeitszeit des Inhabers war, ist nicht festgehalten.
- **Einmalig waren** das Import-Skript mit Prüfmodus und Test, die Rollen des Helden in `held.gd` und die Messung der Treffermomente. Ein weiterer Gegner auf demselben Skelett braucht davon einen Eintrag in der Liste des Skripts, Pfade und Clips in den Werten und ein Abspieltempo je Clip.
- **Nicht enthalten** ist alles, was Teil 2b erst zeigt: Charakterblatt, Erzeugen des Modells, Skelett und Gewichte aus dem 3D-Werkzeug, Nacharbeit in Blender und die Figuren der Gegner im Code. Die Gegner haben bisher keine Figur und keine Rollen, `gegner.gd` baut sie aus Grundformen.
- **Folgerung der KI, kein Messwert:** Godots Seite braucht für eine Figur mit sauberem Skelett deutlich weniger als vier Stunden. Ob das Ziel hält, entscheidet sich an den Skeletten und Gewichten der KI-Figuren. Teil 2b hält die Zeit deshalb je Figur fest (Plan 2b).

### Entscheidungen des Inhabers über Teil 2b

Die Vorab-Regel vom 7. Dezember 2026 (Plan 2b) ist bestätigt, mit einer Änderung bei den Charakterblättern.

- **Teil 2b beginnt.** Zuerst der Vergleich im Gratis-Tarif, direkt danach ein bezahlter Monat für den Gewinner, Kündigung nach den drei Figuren. Die Preise prüft der Inhaber vorher auf den Originalseiten. Konten und Abo legt der Inhaber selbst an, die KI schließt nichts ab.
- **Werkzeuge:** Meshy und Tripo werden verglichen. Dieselben Charakterblätter gehen durch beide Werkzeuge. Erlaubt ein Gratis-Tarif kein Skelett oder keinen Export, dann je ein Monat für beide.
- **Figuren:** Held, Kriecher und Brecher, wie in der Vorab-Regel.
- **Charakterblätter, geändert:** Higgsfield-API statt des 3D-Werkzeugs. Die Blätter entstehen mit `werkzeuge/bild.py`. Grund ist die Lücke der Vorab-Regel (Hinweise in T10): Meshys Bilderzeugung gibt es laut Recherche-Notizen nicht im Gratis-Tarif, und Blätter aus einem Gratis-Tarif müssten im bezahlten Monat neu entstehen. Blätter aus der API stammen aus einem bezahlten Tarif, gehen unverändert durch beide Werkzeuge und bleiben nach dem Vergleich nutzbar. Für den Kriecher ist `kriecher_probe5_s168406.png` der aktuelle Stand ([Notizen zu Bildern](notizen-bilder.md)). Die Entscheidung vom 7. Dezember 2026 im Spielkonzept (Abschnitte 1, 9 und 12) ist entsprechend geändert.
- **Bodenschlag des Brechers und Sprungangriff des Kriechers** (offen aus T06): Die beiden Clips entstehen im bezahlten Monat mit dem 3D-Werkzeug. Taugt das Ergebnis nicht, ist Mixamo der Rückfall (Vorschlag 2 unter „Ersatz für die fehlenden Animationen“ oben). Ob Meshy oder Tripo Bewegung aus Text in brauchbarer Güte liefern, ist ungeprüft (Bericht, „Animationen kommen aus einer CC0-Bibliothek“).
- **Tickets für Teil 2b:** T14 bis T19, angelegt am 8. Dezember 2026 (`tickets/README.md`).

### Prüfungen auf dem Stand der Abnahme

Am 8. Dezember 2026 auf dem PC des Inhabers mit Assets, Godot 4.7.2:

| Prüfung | Ergebnis |
|---|---|
| Skriptprüfung | 21 Skripte, 0 Fehler, Exit-Code 0 |
| `--quit-after 300` | Exit-Code 0, keine Fehlermeldung in der Ausgabe |
| Test der Kampf-Probe | 116 Prüfungen, 0 Fehler, Exit-Code 0 |
| Test des Import-Skripts (T07) | 47 Prüfungen, 0 Fehler, Exit-Code 0 |
| Test des Zahlenmodells | 25 Prüfungen, 0 Fehler, Exit-Code 0 |
| Prüfmodus des Import-Skripts | 3 Dateien, 0 mit Fehlern, Exit-Code 0 |
| Simulation kurz | Exit-Code 0, kein ✗ |
| Einrichten, `--import`, Prüfmodus | je Exit-Code 0, 3 Dateien, 0 mit Fehlern, keine Fehlermeldung beim Import. Danach `--quit-after 300` ohne Fehlermeldung und Test der Kampf-Probe erneut 116 Prüfungen, 0 Fehler |
| Simulation voll, 1000 Welten | Exit-Code 0, alle sieben Zielwerte ✓, 308 Sekunden |
| `--vergleich`, 1000 Welten | Exit-Code 0, 121 Sekunden. Mit allen Regeln: gemischt 38,7 Tage, Vorsprung 20 %, 4,3 Tode, Aufholquote 31 % |

Die letzten drei Zeilen gehören zum Testfall „Regression“ des Tickets, der alle Befehle aus `AGENTS.md` nennt. Regeln und Werte des Zahlenmodells sind unverändert, die Läufe kommen deshalb nicht nach `docs/ergebnisse-zahlenmodell.md`.

Nicht gelaufen: ein frischer Klon ohne Assets. Seit T09 hat sich kein Code, keine Szene und kein Wert geändert.

## 8. Dezember 2026, Charakterblätter für Held, Kriecher und Brecher (Inhaber und KI, Ticket T14)

Für jede der drei Figuren liegt ein abgenommenes Blatt in `assets/vorlagen/charakterblaetter/`, dazu je drei Ausschnitte mit den Endungen `_vorne`, `_seite` und `_hinten`. Aufträge und Ausschnitte stehen in `assets/QUELLEN.md`, Vorgaben, Urteile und Erfahrungen in den [Notizen zu Bildern](notizen-bilder.md).

| Figur | Blatt | Körperbau | Breite der Ausschnitte vorne / Seite / hinten |
|---|---|---|---|
| Held | `held_blatt1_s168406.png` | Mensch, breitschultrig und muskulös | 672 / 318 / 696 Pixel |
| Kriecher | `kriecher_probe5_s168406.png` | schlank, lange Glieder | 718 / 303 / 707 Pixel |
| Brecher | `brecher_blatt3_s168406.png` | massig | 826 / 397 / 825 Pixel |

Alle Blätter messen 2048 × 1152 Pixel, alle Ausschnitte sind 1152 Pixel hoch. Alle Figuren stehen in A-Pose mit getrennten Beinen und leeren Händen. Der Held trägt eng anliegende Kleidung, die Dämonen keine.

### Arbeitszeit je Figur

Sie zählt zur Zeit je Gegner (Plan 2, Abnahme). Gemessen nach der Uhr des PCs.

| Figur | Versuche | Kosten | Erzeugung des Blatts | Vom Auftrag bis zu den drei Ausschnitten |
|---|---|---|---|---|
| Held | 1 | 0,075 $ | 1,5 Minuten | 16 Minuten |
| Brecher | 3 | 0,225 $ | 1,5 bis 1,9 Minuten je Versuch | 18 Minuten für Blatt 1, dazu 6 Minuten für Blatt 2 und 3 |
| Kriecher | 5, vor diesem Ticket | 0,375 $ | nicht erfasst | nicht erfasst |

- Held und Brecher liefen nebeneinander, die Zeiten überschneiden sich. In beiden stecken das Warten auf das Urteil des Inhabers und eine Nachbesserung am Wegwerf-Skript zum Zuschneiden, weil die Hände des Helden bis an die Trennlinien des Blatts reichen.
- Dazu kommen höchstens 9 Minuten für die Vorgabe zum Aussehen, für beide Figuren zusammen. Insgesamt brauchten Held und Brecher höchstens 33 Minuten, von der Frage nach dem Aussehen bis zu den sechs Ausschnitten, ohne das Warten auf das Urteil zu Blatt 3 des Brechers.
- Für den Kriecher ist die Zeit für sein Blatt nicht erfasst: Es entstand am 7. Dezember 2026 vor diesem Ticket in fünf Versuchen. Das Zuschneiden dauerte am 8. Dezember 2026 unter einer Minute.
- Ein weiteres Blatt braucht nur noch Auftrag, Urteil und einen Lauf des Skripts: je Versuch etwa 1,5 Minuten Erzeugung und 10 Sekunden Zuschneiden.

### Für T15

- Beim Helden fehlt den Ausschnitten vorne und hinten an einer Hand der Rand, in der Rückansicht ist eine Hand um etwa 3 Pixel angeschnitten. Stört das ein 3D-Werkzeug, entsteht ein weiterer Versuch mit demselben Seed.
- Die Ausschnitte sind unterschiedlich breit. Verlangt ein Werkzeug gleich große Bilder, muss das Zuschneiden angepasst werden.

## 8. Dezember 2026, Meshy und Tripo im Gratis-Tarif (Inhaber und KI, Ticket T15)

Stand: Beide Gratis-Tarife sperren den Export. Kriecher und Brecher sind in Tripos bezahltem Tarif mit Skelett entstanden und in Godot geprüft. Tripo ist das Werkzeug für Teil 2b, Meshy wird nicht gebucht.

### Befund aus den Werkzeugen

Gelesen von der KI in den Oberflächen beider Werkzeuge, ohne Credits zu verbrauchen.

| | Meshy | Tripo |
|---|---|---|
| Eingestelltes Modell | Meshy 7.5 Flagship | H3.5 Vorschau |
| Mehrere Ansichten als Eingabe | nur im Abo („Multi-View“ mit Krone) | nur im Abo („Nur für Abonnenten“) |
| Netz des Kriechers | 572.280 Dreiecke | 4.999.600 Dreiecke |
| Skelett | eigener Schritt, nicht geprüft | eigener Schritt „Rig“, Typ Humanoid, Voreinstellung Mixamo, 20 Credits, nicht ausgeführt |
| Export | nur im Abo, vom Inhaber am Knopf „Herunterladen“ festgestellt | nur im Abo, vom Inhaber festgestellt. Der Knopf „Exportieren“ trägt eine Krone, dazu der Hinweis, ein Upgrade schalte 3D-Modellexporte frei. |
| Sichtbarkeit und Lizenz | CC BY 4.0, privat nur im Abo | öffentlich, privat nur im Abo |

- Beide Werkzeuge nehmen im Gratis-Tarif nur ein Bild an. Der Kriecher entstand in beiden aus `kriecher_probe5_s168406_vorne.png` (T14).
- Der Brecher ist nach der Entscheidung des Inhabers unten in keinem Gratis-Tarif erzeugt worden. Meshys Skelett ist für keine Figur geprüft.
- Beide Gratis-Tarife sperren den Export. Nach Plan 2b folgte daraus je ein bezahlter Monat bei beiden Werkzeugen.
- **Entscheidung des Inhabers:** Zuerst nur ein Monat bei Tripo. Meshy wird nur gebucht, wenn Tripos Skelett die Prüfung in Godot nicht besteht. Besteht es, ist Tripo das Werkzeug für Teil 2b, und Meshys Skelett bleibt ungeprüft. Grund: Der Look des Kriechers ist bei Tripo besser, und ein zweites Abo kostet nur dann, wenn es gebraucht wird. Offen bleibt damit, ob Tripo Bewegung aus Text liefert. Sonst füllt Mixamo die Lücke bei Bodenschlag und Sprungangriff (Plan 2b).
- Beide Netze aus den Gratis-Tarifen sind für das Spiel viel zu dicht. Tripo liefert im bezahlten Tarif mit der Grenze von 10.000 Flächen etwa 10.900 Dreiecke (unten). Ob Meshy das Netz vor dem Export verkleinert, bleibt offen.

### Urteil des Inhabers zum Look des Kriechers

- **Meshy:** Die Silhouette ist gut, die Haut sieht komisch aus.
- **Tripo:** Die Haut sieht besser aus als bei Meshy, und die Silhouette ist gut und etwas besser als bei Meshy, vor allem das Gesicht.

### Abo bei Tripo

- Gebucht vom Inhaber am 8. Dezember 2026: Tripo Pro mit 3.000 Credits je Monat, monatliche Abrechnung.
- **Verlängerungstermin: 8. Januar 2027.** Tripo zeigt unter „Mein Plan“ „Ablaufen 2027-01-08“.
- Modelle, die ins Spiel sollen, entstehen ab der Buchung neu. Der Kriecher aus dem Gratis-Tarif bleibt ein Wegwerf-Entwurf.

### Kriecher und Brecher aus Tripos bezahltem Tarif

Erzeugt von der KI über den Tripo-Studio-MCP aus den je drei Ausschnitten vorne, Seite und hinten (T14), abgelegt außerhalb des Repos in `G:\software_projekte\rolle_game_modelle\t15`.

| Schritt | Einstellung | Credits laut Preisseite | Dauer |
|---|---|---|---|
| Modell aus mehreren Ansichten | Smart Mesh P2.0, Dreiecke, Grenze 10.000 Flächen, Textur 2K mit PBR | etwa 115 | 80 Sekunden |
| Skelett | Zweibeiner, Voreinstellung Mixamo | 20 | 12 Sekunden |
| Export | FBX mit eingebetteten Texturen, Ausrichtung `-y` | keine | 10 Sekunden |

Zusammen etwa 270 Credits für beide Figuren. Den Kontostand zeigt der MCP nicht.

Geprüft in einem Wegwerf-Projekt außerhalb des Repos mit Godot 4.7.2 und beiden Animationsbibliotheken, eingerichtet nach dem Muster von `werkzeuge/figuren_einrichten.gd`.

| | Kriecher | Brecher |
|---|---|---|
| Netz | 10.878 Dreiecke, ein Netz, an das Skelett gebunden | 10.842 Dreiecke, ein Netz, an das Skelett gebunden |
| Skelett | `Armature/Skeleton3D`, 65 Knochen | `Armature/Skeleton3D`, 65 Knochen |
| Knochennamen | Mixamo mit Vorsatz, etwa `mixamorig_LeftForeArm` | wie Kriecher |
| Zuordnung zum Humanoid-Profil | alle 17 Pflichtknochen, 52 von 56 Profilknochen, kein falsch zugeordneter Knochen | wie Kriecher |
| Ruhepose in der Datei | A-Pose, Oberarme etwa 60° unter der Waagerechten | A-Pose, Oberarme etwa 60° unter der Waagerechten |
| „Fix Silhouette“ | nötig, danach T-Pose mit waagerechten Armen | nötig, danach T-Pose mit waagerechten Armen |
| `Idle`, `Jog_Fwd`, `Hit_Chest` | keine sichtbare Verformung | keine sichtbare Verformung |
| `Sword_Regular_A` | keine sichtbare Verformung | Am Ende des Schlags zieht sich die Schulterpanzerung des Schlagarms zu einer Fläche |

- Ohne Zuordnung bleiben `Root`, `Jaw` und beide Augen des Profils, die das Skelett nicht hat. Die Bibliotheken bewegen `Root` nicht sichtbar, die Clips laufen am Platz.
- **GLB aus Tripo liest Godot nicht.** Export und Originaldatei nutzen `EXT_meshopt_compression` und `KHR_mesh_quantization`, Godot bricht mit „required extension is not supported“ ab. Der MCP bietet keinen Schalter dagegen. FBX liest Godot mit dem eigenen Import (ufbx); in einer von Hand geschriebenen `.import`-Datei muss dafür `fbx/importer=0` stehen, sonst sucht Godot das fehlende Programm FBX2glTF.
- **Der Export braucht die Ausrichtung `-y`.** In der Standardausrichtung schaut die Figur in Godot nach +X statt +Z. Die Angleichung der Ruhepose legt die Arme dann entlang der Blickrichtung, und das Skelett ist unbrauchbar.
- „Fix Silhouette“ braucht den Filter `LeftFoot`, `RightFoot`, `LeftToes`, `RightToes`. Ohne ihn kippen die Füße in jedem Clip nach unten.
- Beide Figuren sind in der Datei etwa 1 Einheit hoch. Die Größe im Spiel stellt der Einbau ein (T17).
- Der Befund gilt für die beiden abgelegten Dateien `kriecher_tripo_p2.fbx` und `brecher_tripo_p2.fbx`. Sie enthalten keinen Clip. Tripos Nutzungsverlauf zeigt einen weiteren Lauf des Kriechers aus mehreren Ansichten mit Skelett und UV-Abwicklung für 160 Credits. Dieses Modell liegt nur in Tripo und ist nicht in Godot geprüft.
- Nicht geprüft: Bewegung aus Text für Bodenschlag und Sprungangriff. Der MCP bietet dafür `tripo_text_to_motion` und `tripo_retarget_model`.

### Urteil des Inhabers zum Look aus dem bezahlten Tarif

Beurteilt an Standbildern aus Godot: Ruhepose von vier Seiten und je vier Bilder der vier Clips.

- **Kriecher:** gut.
- **Brecher:** gut.

### Entscheidung des Inhabers

Tripo ist das Werkzeug für Teil 2b. Meshy wird nicht gebucht, sein Skelett bleibt ungeprüft, und es gibt kein Abo eines Verlierers zu kündigen.

## 8. Dezember 2026, drei KI-Figuren und zwei Bewegungen aus Tripo (KI, Ticket T16)

Stand: Held, Kriecher und Brecher liegen als FBX mit Skelett in `assets/figuren/` und stehen in der Liste von `werkzeuge/figuren_einrichten.gd`. Alle drei bestehen den Prüfmodus ohne Handarbeit an den Gewichten. Bodenschlag und Sprungangriff liegen in `assets/animationen/tripo_bewegungen/`, treffen die Beschreibung aus dem Ticket aber nur zum Teil. Der Verlängerungstermin des Abos steht oben unter „Abo bei Tripo“: 8. Januar 2027.

### Import-Skript liest FBX

- **Leser für FBX:** Der Vergleich von Skelettpfad und Knochentabelle mit der Quelldatei liest `.fbx` jetzt über `FBXDocument`, Godots eigenen Leser (ufbx). Eine andere Endung als `.glb`, `.gltf` oder `.fbx` meldet das Skript mit Datei und Endung.
- **FBX wird ganz gelesen.** Mit `IMPORT_FLAG_DISCARD_MESHES_AND_MATERIALS` liest Godot ein Modell aus Tripo in 3 statt 135 Millisekunden, `generate_scene()` meldet dann aber je Netz einen Fehler der Engine (`Condition "surfaces.is_empty()" is true`). Für glTF bleibt der Schalter.
- **`.import`-Datei:** Für `.fbx` steht `fbx/importer=0` darin. Mit „Fix Silhouette“ steht zusätzlich der Filter `LeftFoot`, `RightFoot`, `LeftToes`, `RightToes` darin (Befund aus T15), ohne „Fix Silhouette“ kein Filter.
- **Fehlerfall mit Kriecher und Brecher aus T15:** Mit `ArmX` statt `Arm` in der Tabelle meldeten Einrichten und Prüfmodus je Datei zwei Fehler, etwa „…/kriecher_tripo_p2.fbx: Der Knochen mixamorig_LeftArmX für den Profilknochen LeftUpperArm kommt im Skelett Armature/Skeleton3D der Datei nicht vor.“, und endeten mit Exit-Code 1. `.import`-Dateien und `BoneMap` blieben unverändert (Prüfsummen gleich).
- **Knochennamen:** Godots FBX-Leser liefert die Namen schon mit Unterstrich, `mixamorig_Hips`. Die Tabelle darf den Doppelpunkt tragen, `knochenname()` gleicht beides an.
- **Texturen:** Godots Import legt die vier eingebetteten Texturen eines Tripo-Modells als `<name>_0.png` bis `<name>_3.png` neben die FBX-Datei.
- **Test ohne Assets:** Der Test des Import-Skripts schreibt sich ein winziges FBX im Textformat und prüft daran den Leser. 63 Prüfungen, 0 Fehler.

### Erzeugung

Erzeugt von der KI über den Tripo-Studio-MCP im Konto des Inhabers, im Tarif Pro. Herkunft, Aufträge und Bedingungen stehen in `assets/QUELLEN.md` unter „Figuren und Bewegungen aus Tripo“.

- **Kriecher und Brecher** sind die beiden Dateien aus T15, byteweise unverändert nach `assets/figuren/` übernommen.
- **Held:** neu aus den drei Ausschnitten von `held_blatt1_s168406.png`, mit den Einstellungen aus T15. Modell 42 Sekunden, Skelett 4 Minuten 36 Sekunden, Export 8 Sekunden, laut Preisseite etwa 135 Credits.
- **Bewegungen:** `tripo_text_to_motion` nimmt ein bis fünf Abschnitte von je 1 bis 10 Sekunden. Die 0,5 Sekunden Halten des Sprungangriffs sind damit nicht einstellbar, der kürzeste Abschnitt dauert 1 Sekunde. `tripo_retarget_model` überträgt die Bewegung auf das Skelett der Figur, der Export backt sie in ein FBX mit Netz, Skelett und einem Clip. Was Bewegung und Übertragung an Credits kosten, zeigt der MCP nicht.

### Befund je Figur

Geprüft im Repo mit Godot 4.7.2: Einrichten, `--import` und Prüfmodus, dazu Standbilder der Ruhepose von vier Seiten und je vier Bilder der Clips `Idle`, `Jog_Fwd`, `Sword_Regular_A` und `Hit_Chest` aus beiden Bibliotheken.

| | Held | Kriecher | Brecher |
|---|---|---|---|
| Datei | `held_tripo/held_tripo_p2.fbx` | `kriecher_tripo/kriecher_tripo_p2.fbx` | `brecher_tripo/brecher_tripo_p2.fbx` |
| Netz | 10.680 Dreiecke | 10.878 Dreiecke | 10.842 Dreiecke |
| Skelett | `Armature/Skeleton3D`, 65 Knochen, Mixamo-Namen | wie Held | wie Held |
| Falsch zugeordnete Knochen | keiner | keiner | keiner |
| „Fix Silhouette“ | nötig, die Datei steht in A-Pose, Oberarme 62° unter der Waagerechten | nötig, 61° | nötig, 63° |
| Sichtbare Verformungen | keine | keine | In `Sword_Regular_A` zieht sich die Schulterpanzerung des Schlagarms am Ende des Schlags zu einer Fläche, sonst keine |
| Handarbeit an den Gewichten nötig? | nein | nein | nein |
| Gebrauchte Zeit | 8 Minuten vom Hochladen der Ansichten bis zum bestandenen Prüfmodus, davon 5,5 Minuten Rechenzeit in Tripo | Erzeugung in T15 etwa 100 Sekunden Rechenzeit, hier unter 1 Minute für Kopie, Einrichten, Import und Prüfmodus | wie Kriecher |

- Alle drei Figuren nutzen dieselbe Knochentabelle `knochen_tripo()`. Zugeordnet sind 52 von 56 Profilknochen, darunter alle 17 Pflichtknochen. `Root`, `Jaw` und beide Augen hat das Skelett nicht.
- Nach der Angleichung liegen die Oberarme aller drei Figuren waagerecht.
- Einrichten, `--import` und Prüfmodus enden für alle sechs Einträge mit Exit-Code 0. Der vollständige `--import` läuft ohne Fehlermeldung, auch für die beiden Bewegungsdateien.

  ```text
    ok      Figur res://assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf: Skelett GeneralSkeleton mit 65 Knochen, davon 53 Profilknochen, alle 17 Pflichtknochen zugeordnet
    ok      Bibliothek res://assets/animationen/ual1_standard/Unreal-Godot/UAL1_Standard.glb: 43 Animationen, 2236 Spuren, alle auf %GeneralSkeleton:<Profilknochen>
    ok      Bibliothek res://assets/animationen/ual2_standard/Unreal-Godot/UAL2_Standard.glb: 43 Animationen, 2236 Spuren, alle auf %GeneralSkeleton:<Profilknochen>
    ok      Figur res://assets/figuren/held_tripo/held_tripo_p2.fbx: Skelett GeneralSkeleton mit 65 Knochen, davon 52 Profilknochen, alle 17 Pflichtknochen zugeordnet
    ok      Figur res://assets/figuren/kriecher_tripo/kriecher_tripo_p2.fbx: Skelett GeneralSkeleton mit 65 Knochen, davon 52 Profilknochen, alle 17 Pflichtknochen zugeordnet
    ok      Figur res://assets/figuren/brecher_tripo/brecher_tripo_p2.fbx: Skelett GeneralSkeleton mit 65 Knochen, davon 52 Profilknochen, alle 17 Pflichtknochen zugeordnet
  6 Dateien, 0 mit Fehlern (Prüfung)
  ```

### Befund je Bewegung

Geprüft an den importierten Dateien: Standbilder und die Höhe von Becken, Kopf und Händen über die Zeit. Die Figuren sind in der Datei etwa 1 Einheit hoch, der Kopfknochen des Brechers liegt in Ruhe auf 0,85, der des Kriechers auf 0,78.

| | Bodenschlag des Brechers | Sprungangriff des Kriechers |
|---|---|---|
| Datei | `bodenschlag_brecher_tripo.fbx` | `sprungangriff_kriecher_tripo.fbx` |
| Abschnitte im Auftrag | 1 s ausholen, 1,1 s halten, 1 s schlagen | 1 s geduckt halten, 1 s springen und zuschlagen |
| Rechenzeit in Tripo | Bewegung 7 Sekunden, Übertragung 5 Sekunden, Export etwa 12 Sekunden | Bewegung 6 Sekunden, Übertragung 3 Sekunden, Export etwa 12 Sekunden |
| Clip | 3,07 Sekunden, 23 Spuren | 1,97 Sekunden, 23 Spuren |
| Halten | Die Hände stehen vom ersten Bild an auf Kopfhöhe und bleiben dort 2,3 Sekunden. Ein Ausholen aus der Grundhaltung fehlt. | Die geduckte Haltung steht 1,0 Sekunden still. |
| Schlag | Von 2,3 bis 2,6 Sekunden fallen die Hände von 0,84 auf 0,63, also bis vor die Brust. Den Boden erreichen sie nicht. | Von 1,0 bis 1,3 Sekunden richtet sich die Figur leicht auf und hebt die Hände auf 0,72, bis 1,6 Sekunden schlägt sie mit beiden Händen nach unten in eine tiefe Hocke, Becken von 0,52 auf 0,38. |
| Weg | am Platz, Becken höchstens 0,02 | am Platz, Becken höchstens 0,05. Einen Sprung nach vorn gibt es nicht. |

- Für T19 fehlt bei beiden Clips die Gesamtzeit vom Auftrag bis zur geprüften Datei.
- Beide Clips bewegen keine Finger, die Hände bleiben offen.
- Der Clip heißt in der Datei wie der Anfang des Auftragstexts, auf 63 Zeichen gekürzt.
- Die Dateien stehen nicht in der Liste des Skripts. Godot importiert sie mit seiner Voreinstellung, das Skelett heißt darin `Armature/Skeleton3D` mit Mixamo-Namen. Zuordnung zum Humanoid-Profil und Einbau gehören zu T18.
- Nicht genutzt: der Weg aus zwei Punkten, den `tripo_text_to_motion` je Abschnitt annimmt.

### Urteil des Inhabers zum Look

Beurteilt an Standbildern aus Godot wie in T15.

- **Kriecher:** gut (T15, dieselbe Datei).
- **Brecher:** gut (T15, dieselbe Datei). Der Inhaber hält die Verformung der Schulterpanzerung in `Sword_Regular_A` für hinnehmbar.
- **Held:** gut.

## 8. Dezember 2026, Held, Imp und Brecher als KI-Figuren in der Kampf-Probe (KI, Ticket T17)

Alle drei Figuren haben T16 bestanden und kämpfen jetzt in der Kampf-Probe. Laden der Figur, Prüfung der Clips und Abspielen je Rolle stehen in `kampf_probe/figur.gd` und gelten für Held und Gegner.

### Einbau

- **Held:** `held_figur` zeigt auf `held_tripo_p2.fbx`, neu `held_figur_groesse` = 1,8. Rollen, Clips und Tempi sind die aus T08. Die Klinge bleibt 1,5 m lang, ihr Ort in der Hand wird durch den Maßstab geteilt. Wie seit T08 färbt sie sich mit der Figur. Die CC0-Figur bleibt als Plan B, mit `held_figur_groesse` = 1.
- **Größe:** Die Figuren aus Tripo sind in der Datei etwa 1 Einheit hoch (Kopfknochen bei 0,91, 0,89 und 0,89). Der Maßstab ist ungefähr die Höhe im Spiel: Held 1,8 (Kopfknochen dann bei 1,64, die CC0-Figur bei 1,60), Imp 1,2 und Brecher 2,2. Die Kollisionsformen sind unverändert: Imp Kapsel mit Radius 0,4 und Höhe 1,0, Brecher Radius 0,75 und Höhe 2,0. Der Brecher ist in der A-Pose der Datei 0,75 Einheiten breit, im Spiel also 1,66 m bei 1,5 m Durchmesser der Kapsel.
- **Rolle der Gegner:** `Gegner.rolle()` leitet sie aus `Gegner.Zustand` ab, beim Jagen zusätzlich aus der Bewegung. Neue Zustände gibt es nicht.

  | Zustand | Rolle | Imp | Brecher |
  |---|---|---|---|
  | `ERSCHEINEN`, `JAGEN` ohne Bewegung | `stehen` | `ual1/Idle` | `ual1/Idle` |
  | `JAGEN` mit Bewegung | `laufen` | `ual1/Sprint` | `ual1/Walk` |
  | `ANKUENDIGEN` | `ankuendigen` | `ual1/Crouch_Idle` | `ual1/Sword_Attack`, Tempo 0,5 |
  | `ANGRIFF` | `angriff` | `ual1/Jump_Start`, Tempo 2,0 | – (kein solcher Zustand) |
  | `ERHOLEN` | `erholen` | `ual1/Jump_Land`, Tempo 1,8 | `ual1/Crouch_Idle` |
  | `TAUMELN` | `treffer` | `ual1/Hit_Chest` | `ual1/Hit_Chest` |
  | `TOT` | `tod` | `ual2/Hit_Knockback`, Tempo 2,8 | `ual2/Hit_Knockback`, Tempo 2,8 |

- **Behelf bis T18, gemessen an Becken, Hand und Fuß der Figur in 21 Proben je Clip:** `Jump_Start` beginnt in der Hocke (Becken 0,32) und ist ab 0,13 s in der Luft, die Hände oben. Mit Tempo 2,0 zeigen die 0,28 s des Sprungs (`imp_sprung_weite` / `imp_sprung_tempo`) den Absprung bis zur höchsten Haltung. Davor hält `Crouch_Idle` die Hocke (Becken 0,29), danach landet `Jump_Land` in 0,7 s (`imp_erholung`). `Sword_Attack` holt bis 0,31 s hinter den Kopf aus, die Hand ist bei 0,46 s vorn unten und bei 0,54 s am tiefsten, auf Kniehöhe. Mit Tempo 0,5 liegt der tiefste Punkt bei 1,08 s, kurz vor dem Bodenschlag nach `brecher_ankuendigung` (1,1 s). Danach hockt der Brecher in `Crouch_Idle`.
- **Laufen ohne Tempo:** `Sprint` entspricht 8,2 m/s bei 1,8 m Höhe, beim Imp mit 1,2 m also etwa 5,5 m/s (`imp_tempo` 5,0). `Walk` liegt nach der Schrittlänge bei etwa 1,7 m/s auf 1,8 m, beim Brecher mit 2,2 m bei etwa 2,1 m/s (`brecher_tempo` 2,2). Beides ist abgeschätzt, nicht gemessen wie in T06.
- **Tod:** Der Gegner schrumpft wie bisher in 0,3 s (`ENTFERNEN_NACH`) und verschwindet. Mit Tempo 2,8 fällt `Hit_Knockback` in dieser Zeit ganz.
- **Überblenden:** Jeder Wechsel des Clips blendet 0,05 s über (`gegner_ueberblenden`). Beim Wechsel in die Rolle `erholen` blendet der Brecher 0,4 s über (`brecher_rollen_ueberblenden`), damit der Schlag in die Hocke gleitet. `imp_rollen_ueberblenden` ist leer.
- **Was bleibt:** Stauchen bei Treffern, Kauern des Imps in der Ankündigung (Höhe 0,7) und Schrumpfen beim Tod gelten auch für die Figur. Das Aufblitzen bei Treffern liegt als weißer, halbdurchsichtiger Überzug über der Figur. Anzeigen am Boden, Lebensbalken und Splitter sind unverändert. Die Arme der Grundformen des Brechers gibt es mit Figur nicht.
- **Fehler:** Imp und Brecher laden ihre Figur einmal je Probe, beim ersten Gegner der Art (`KampfProbe.figur_der_art()`). Fehlt die Figur, fehlt `%GeneralSkeleton`, ist die Größe nicht über 0 oder fehlt einem Gegner ein Clip, erscheint eine Meldung mit Pfad oder Name, und jeder Gegner dieser Art besteht aus Grundformen. Beim Helden lässt ein fehlender Clip wie in T08 nur die Rolle ohne Clip.

### Prüfungen der KI

- **Sichtprobe aus der Spielkamera und aus einer flacheren Kamera, kein Urteil über Look oder Lesbarkeit:** Wegwerf-Skripte außerhalb des Repos haben die Probe mit Fenster gestartet und je Gegner 30 Bilder im Abstand von 0,1 s gespeichert, dazu Rolle und Clip. Beide Gegner schauen zum Helden. Der Imp rennt, hockt in der Ankündigung, springt mit erhobenen Armen und landet in der Hocke. Der Brecher holt hinter den Kopf aus, schlägt mit der Hand vor sich auf Kniehöhe und hockt danach. Der Held trägt die Klinge in der Hand, so lang wie bisher.
- **Fehlerfälle von Hand,** Wortlaut aus der Ausgabe:
  - Falscher Pfad mit zwei Brechern: einmal „Figur des Brechers nicht ladbar: res://assets/figuren/gibt_es_nicht.fbx. Jeder Brecher bleibt aus Grundformen.“
  - Fehlender Clip: „Clip 'ual1/Gibt_Es_Nicht' für die Rolle 'angriff' des Imps fehlt in den Animationsbibliotheken. Jeder Imp bleibt aus Grundformen.“ Dazu „Tempo für einen Clip, den keine Rolle nutzt, in KampfWerte.imp_clip_tempo: ual1/Jump_Start“, weil `Jump_Start` dann keine Rolle mehr hat.
  - Figur ohne Einrichtung (`Superhero_Female_FullBody.gltf` als Imp): „Figur des Imps ohne %GeneralSkeleton: … Jeder Imp bleibt aus Grundformen.“ Größe 0 beim Brecher: „Größe der Figur des Brechers muss über 0 liegen (KampfWerte.brecher_figur_groesse = 0.0). Jeder Brecher bleibt aus Grundformen.“ Über vier Wellen mit bis zu acht Gegnern erschien jede Meldung einmal.
  - Fehlende Bibliothek: „Animationsbibliothek 'ual3' nicht ladbar: res://assets/animationen/fehlt.glb“. Sie erscheint je Figur, die die Bibliotheken lädt, also bis zu dreimal.
  - Im frischen Klon ohne Assets meldet `--quit-after 300` die fehlenden Figuren von Held und Imp mit Pfad, der Brecher erscheint dort erst in Welle 2.
- **Tests:** Der Kampf-Test prüft die Rolle der Gegner je Zustand, ohne Figur und mit den Werten der Probe, mit Figur auch den Clip. Dazu einen falschen Pfad zum Brecher und einen fehlenden Clip des Imps: Diese Art besteht aus Grundformen, die andere bleibt Figur, und die Probe läuft. Der Bodenschlag des Brechers aus Grundformen ist am Schaden aus `brecher_schaden` erkannt. Mit Figur trägt jedes Netz des Helden samt Klinge die Färbung. Auf dem PC mit Assets 193 Prüfungen, 0 Fehler, im frischen Klon ohne Assets 150 Prüfungen, 0 Fehler.

### Gebrauchte Zeit

- Einbau durch die KI für Held, Imp und Brecher gemeinsam, von den ersten Messungen über Code und Tests bis zu diesen Notizen: nach der Uhr des PCs etwa 22 Minuten, vom Commit von T16 um 14:13 Uhr bis zum ersten vollständigen Stand um 14:35 Uhr. Die Nacharbeit danach ist nicht eingerechnet und nicht gemessen. Handarbeit im Editor gab es keine.
- **Lücke:** Eine Zeit je Gegner ist nicht belegt. Imp und Brecher entstanden gemeinsam über denselben Code, je Gegner kamen nur Werte dazu (Pfad, Größe, sieben oder sechs Clips, Tempi), bestimmt aus denselben Messungen. T19 weist die Summe je Gegner deshalb für T17 nur als gemeinsamen Anteil aus.

### Urteil des Inhabers aus der Spielkamera

Der Übergang des Brechers vom Schlag in die Pause ist zu abrupt.

## 8. Dezember 2026, Bodenschlag und Sprungangriff als Bewegung aus Text (KI, Ticket T18)

Ergebnis: Beide Bewegungen aus T16 sind verworfen. Als Animationsbibliothek bestehen sie den Prüfmodus nicht, und Godot importiert sie so nur mit Fehlermeldungen. Brecher und Imp behalten den Behelf aus T17, `kampf_werte.gd` ist bis auf einen Kommentar unverändert. Für jeden der beiden Angriffe gibt es ein Ticket für Mixamo: T20 für den Bodenschlag, T21 für den Sprungangriff.

### Befund

Beide Dateien standen als Bibliothek in der Liste von `werkzeuge/figuren_einrichten.gd`, mit der Knochentabelle `knochen_tripo()` und „Fix Silhouette“ wie die Figuren. Das Einrichten endete mit Exit-Code 0.

- **Prüfmodus, Exit-Code 1.** Jeder Clip enthält neben den Knochenspuren eine Drehspur auf dem Knoten `Armature`, ein Schlüssel mit −90° um X. Der Import rechnet diese Drehung schon ins Skelett, die Spur bleibt trotzdem stehen. Auf einer Figur gespielt, kippte sie deren `Armature` um 90°.

  ```text
    FEHLER  res://assets/animationen/tripo_bewegungen/bodenschlag_brecher_tripo.fbx: Die Spur Armature in der Animation A heavy brute standing in place raises both fists high above hi zeigt nicht auf %GeneralSkeleton:<Profilknochen>.
    FEHLER  res://assets/animationen/tripo_bewegungen/bodenschlag_brecher_tripo.fbx: 1 von 43 Spuren zeigen nicht auf %GeneralSkeleton:<Profilknochen>. Stimmen der Skelettpfad Armature/Skeleton3D und die Knochentabelle?
    FEHLER  res://assets/animationen/tripo_bewegungen/sprungangriff_kriecher_tripo.fbx: Die Spur Armature in der Animation A lean predator crouches low in a tense ducked pose and holds i zeigt nicht auf %GeneralSkeleton:<Profilknochen>.
    FEHLER  res://assets/animationen/tripo_bewegungen/sprungangriff_kriecher_tripo.fbx: 1 von 41 Spuren zeigen nicht auf %GeneralSkeleton:<Profilknochen>. Stimmen der Skelettpfad Armature/Skeleton3D und die Knochentabelle?
  8 Dateien, 2 mit Fehlern (Prüfung)
  ```

- **`--import` mit Fehlermeldungen, Exit-Code 0.** Mit dem Importer `animation_library` meldet Godot je Datei dreimal einen Fehler der Engine: zweimal `Condition "surfaces.is_empty()" is true. Returning: Ref<ArrayMesh>()` und einmal `Condition "mesh->get_mesh()->get_mesh().is_null()" is true. Continuing.` Es ist dieselbe Meldung wie beim Lesen eines Tripo-FBX ohne Netze (T16, „FBX wird ganz gelesen“). Die Dateien enthalten das Netz der Figur. Mit Godots Voreinstellung (Importer `scene`) importieren sie ohne Meldung.
- **Import-Option `retarget/remove_tracks/except_bone_transform` taugt nicht.** Sie sollte Spuren entfernen, die keinen Knochen bewegen. Zusammen mit `unmapped_bones` entfernte sie in Godot 4.7.2 fast alle Spuren: UAL1 und UAL2 behielten 43 von 2236, die beiden Bewegungen 25 und 26, dazu 4488 Meldungen `Index p_track … is out of bounds`. Die Option ist nicht im Skript.
- **Lücke im Prüfmodus:** Er meldete die beiden Bibliotheken mit nur noch 43 Spuren als „ok“. Fehlende Spuren je Clip erkennt er nicht.
- **Inhalt der Clips** (Befund aus T16): Beim Bodenschlag fehlt das Ausholen, und die Hände enden vor der Brust statt am Boden. Der Sprungangriff hat keinen Sprung nach vorn. Beide verfehlen damit auch ohne die Fehler oben, was T18 von ihnen verlangt.
- **Nicht gebaut:** ein Umweg über den Importer `scene` mit einem Skript, das nach dem Import die Spur auf `Armature` entfernt und den Clip als Bibliothek ablegt. Für zwei Clips, die inhaltlich nicht passen, lohnt er nicht.

### Stand danach

- Beide Dateien sind wieder aus der Liste und wie in T16 mit Godots Voreinstellung importiert. Sie bleiben in `assets/animationen/tripo_bewegungen/`, ihre Zeilen in `assets/QUELLEN.md` gelten weiter.
- Einrichten, `--import` und Prüfmodus enden für die sechs Einträge mit Exit-Code 0, der vollständige `--import` läuft ohne Fehlermeldung.
- Ein Urteil des Inhabers entfällt, weil kein Angriff eingebaut ist.

### Arbeitszeit je Clip

Nach der Uhr des PCs 6 Minuten für beide Clips zusammen, vom Eintrag in die Liste bis zum wiederhergestellten Import, also etwa 3 Minuten je Clip. Getrennt gemessen ist nichts, beide liefen durch dieselben Schritte. Ein Einbau in die Werte fand nicht statt.

### Für T20 und T21

- Die beiden Tripo-FBX mit Netz lösten mit dem Importer `animation_library` die Fehlermeldungen oben aus. Mixamo bietet den Download ohne Netz („Without Skin“). Ob Godot diese Dateien ohne Meldung importiert, ist nicht geprüft.
- Eine Spur auf einem Knoten statt auf einem Knochen lässt den Prüfmodus scheitern.
- Die Import-Option `retarget/remove_tracks/except_bone_transform` ist kein Ausweg für eine solche Spur. Zusammen mit `retarget/remove_tracks/unmapped_bones`, die das Skript immer setzt, entfernte sie in Godot 4.7.2 bei UAL1 und UAL2 fast alle Spuren (43 von 2236), die beiden Tripo-Bewegungen behielten 25 von 43 und 26 von 41 (Befund oben). Ihre Wirkung allein ist ungeprüft.
- Der Prüfmodus meldet eine so ausgedünnte Bibliothek trotzdem als „ok“. Fehlende Spuren je Clip zeigt erst der Blick auf die Spurzahl oder die Probe.
- `Figur.Exemplar.spiele()` beginnt einen Clip von vorn, wenn zwei aufeinanderfolgende Rollen ihn teilen. Ein Clip, der beim Imp über Ankündigung und Sprung läuft, braucht dafür eine Regelung.

## 8. Dezember 2026, Abnahme von Teil 2b und Entscheidung über KI-Figuren oder Plan B (Inhaber und KI, Ticket T19)

Abgenommen ist der Stand des Commits `4293f70` (T18): Held, Imp und Brecher aus Tripo kämpfen mit Animationen aus beiden Bibliotheken in der Kampf-Probe. Bodenschlag und Sprungangriff laufen weiter über den Behelf aus T17, ihr Ersatz aus Mixamo ist offen (T20, T21).

### Kriterien aus Plan 2

| Kriterium | Urteil | Beleg |
|---|---|---|
| Drei Angriffs- und eine Trefferanimation laufen auf einem gemeinsamen menschenähnlichen Skelett, in Godot per Retargeting übertragen. | erfüllt | Die drei Figuren haben Mixamo-Namen, die Bibliotheken das Skelett der Universal Base Characters. Beide laufen über Godots Humanoid-Profil (T16). Der Kampf-Test prüft mit der Figur des Helden die Schläge 1 bis 3, den schweren Schlag und die Trefferreaktion, bei den Gegnern je Rolle den Clip (T17). **Urteil des Inhabers:** Schläge und Trefferreaktion sehen auf den KI-Figuren richtig aus. |
| Die erzeugten Skelette haben Knochennamen, die sich Godots Humanoid-Vorlage zuordnen lassen. A-Pose mit „Fix Silhouette“. | erfüllt | Je Figur 52 von 56 Profilknochen, alle 17 Pflichtknochen, kein falsch zugeordneter Knochen. Alle drei stehen in A-Pose und brauchen „Fix Silhouette“ mit dem Filter für die Füße, Blender war nicht nötig (T16). |
| Die Silhouetten sind aus der Spielkamera gut zu erkennen. | erfüllt | **Urteil des Inhabers** nach dem Spielen, für Held, Imp und Brecher. |
| Raum, Figuren und die fünf Geräusche wirken zusammen stimmig. | erfüllt | **Urteil des Inhabers** nach dem Spielen. |
| Ein neuer Gegner kostet höchstens etwa vier Stunden Arbeit. | erfüllt, knapp, für den Brecher | Vollständige Summe unten: höchstens etwa 4,1 Stunden als obere Schranke nach den Zeiten der Commits, mit einmaliger Arbeit für alle Figuren. Die Zeit für den Bodenschlag aus Mixamo (T20) fehlt darin, sie gehört nicht zu den Posten des Tickets. |
| Bestehen zwei der drei KI-Figuren ohne Handarbeit an den Gewichten, gilt der Ablauf als bestätigt. | erfüllt, alle drei | Keine Figur brauchte Handarbeit an den Gewichten (T16). Die Verformung der Schulterpanzerung des Brechers hält der Inhaber für hinnehmbar. |

Kein Kriterium ist „nicht erfüllt“. Der Mangel aus T17, der zu abrupte Übergang des Brechers vom Schlag in die Pause, gehört zum Bodenschlag. T20 verlangt deshalb ein Urteil des Inhabers dazu, auch wenn der Clip aus Mixamo verworfen wird.

### Zeit je Gegner

Zusammengerechnet aus den Abschnitten zu T14 bis T18. Der Vergleich in T15 zählt nicht mit, wohl aber die Erzeugung im bezahlten Tarif.

| Arbeit | Imp | Brecher |
|---|---|---|
| Charakterblatt (T14) | nicht erfasst | höchstens 33 Minuten, gemeinsam mit dem Blatt des Helden |
| Figur und Import (T15, T16) | etwa 3 Minuten: 100 Sekunden Rechenzeit, Kopie bis Prüfmodus unter 1 Minute. Die Arbeit um die Erzeugung in T15 ist nicht getrennt erfasst | wie Imp |
| Einbau (T17) | höchstens 22 Minuten, gemeinsam für Held, Imp und Brecher | wie Imp |
| Eigener Angriffsclip (T16, T18) | T16 nicht erfasst, Rechenzeit 21 Sekunden. T18 etwa 3 Minuten | T16 nicht erfasst, Rechenzeit 24 Sekunden. T18 etwa 3 Minuten |
| **Teilsumme** | ohne Blatt und ohne die Zeit des Clips in T16: etwa 28 Minuten | ohne die Zeit des Clips in T16: etwa 1 Stunde |

- **Vollständige Summe für den Brecher,** als obere Schranke nach den Zeiten der Commits: Blatt höchstens 33 Minuten, Figur und Import 8 Minuten wie beim Helden, T16 bis zum Commit 68, T17 bis zum Commit 56, T18 bis zum Commit 79. Zusammen 244 Minuten, etwa 4,1 Stunden. Sie enthält jeden Posten des Tickets, auch die nicht erfasste Zeit des Clips in T16 und die Nacharbeit in T17 und T18. Darin steckt auch einmalige Arbeit für alle Figuren: der Leser für FBX, der Held und der Code für Gegnerfiguren. Die Teilsumme oben ist kein Beleg für das Kriterium.
- **Imp:** Eine vollständige Summe gibt es nicht, weil die Zeit für sein Blatt fehlt (T14).
- Ein weiterer Gegner ohne die einmalige Arbeit und mit einem Angriff aus den Bibliotheken braucht deshalb deutlich weniger als vier Stunden. Ein Gegner mit eigenem Angriffsclip kommt nach dem Befund aus T18 nicht ohne Mixamo aus. Dessen Zeit misst T20.
- Der Held brauchte für Figur und Import 8 Minuten, vom Hochladen der Ansichten bis zum bestandenen Prüfmodus (T16).

### Kosten von Teil 2b

| Posten | Kosten |
|---|---|
| Charakterblätter über die Higgsfield-API | 0,675 $ für 9 Bilder: Held 1, Brecher 3, Imp 5. Guthaben nach Verbrauch, kein Abo |
| Tripo Pro, ein Monat | Preis nicht festgehalten, laut Recherche etwa 20 $. Laut Preisseite verbraucht: etwa 565 der 3.000 Credits für die Modelle (Imp und Brecher 270, ein weiterer Lauf des Imps 160, Held 135), dazu die beiden Bewegungen ohne Angabe |
| Meshy | nichts, nicht gebucht |

### Entscheidungen des Inhabers

- **KI-Figuren statt Plan B.** Der Ablauf Charakterblatt → Tripo → Godot gilt für Held und Gegner. Plan B wird nicht gebraucht.
- **3D, die Kamera von schräg oben und Godot sind bestätigt.**
- **Es geht mit Schritt 3 weiter.** Die Tickets T22 bis T29 sind am 8. Dezember 2026 angelegt.
- **Keine Testspieler in Schritt 3.** Der Inhaber beurteilt auch die erste spielbare Schleife allein.
- **Das Abo bei Tripo läuft weiter.** Der Inhaber kündigt Tripo Pro nicht. Damit weicht er von Plan 2b ab, der die Kündigung nach den drei Figuren vorsah. Verlängerungstermin ist der 8. Januar 2027. Andere Abos laufen nicht: Meshy ist nicht gebucht, Higgsfield läuft über Guthaben.

### Prüfungen auf dem Stand der Abnahme

Am 8. Dezember 2026 auf dem PC des Inhabers mit Assets, Godot 4.7.2:

| Prüfung | Ergebnis |
|---|---|
| Skriptprüfung | 22 Skripte, 0 Fehler, Exit-Code 0 |
| `--quit-after 300` | Exit-Code 0, keine Fehlermeldung in der Ausgabe |
| Test der Kampf-Probe | 193 Prüfungen, 0 Fehler, Exit-Code 0 |
| Test der Kampf-Probe mit `held_figur` auf der CC0-Figur aus T08, Größe 1 | 193 Prüfungen, 0 Fehler, Exit-Code 0. Die Werte sind danach wiederhergestellt |
| Test des Import-Skripts | 63 Prüfungen, 0 Fehler, Exit-Code 0 |
| Prüfmodus des Import-Skripts | 6 Dateien, 0 mit Fehlern, Exit-Code 0. Die CC0-Figur und beide Bibliotheken melden „ok“ |
| Test des Zahlenmodells | 33 Prüfungen, 0 Fehler, Exit-Code 0 |
| Simulation kurz | Exit-Code 0. ✗ nur bei der Dauer der ersten Welt, 40,4 Tage, bekannt seit T12 (Ergebnisse) |

## 8. Dezember 2026, Bodenschlag des Brechers aus Mixamo (KI, Ticket T20)

Ergebnis: Der Brecher spielt in der Ankündigung den Clip „Standing 2H Magic Area Attack 01“ aus Mixamo statt des Behelfs aus T17. Die Datei besteht Einrichten, `--import` und Prüfmodus ohne Meldung. Urteil des Inhabers: gut, aber kaum anders als der Behelf. Der Übergang in die Pause ist in Ordnung.

### Datei

- **Clip:** Die Figur dreht sich seitlich ein, hebt beide Hände über den Kopf und schlägt sie in die Hocke nach unten vor den Körper. Gewählt hat ihn die KI auf Wunsch des Inhabers, nach der Vorschau bei Mixamo. Andere Treffer der Suche nach „slam“, „smash“, „ground“ und „pound“ waren Hiebe mit Waffe, Würfe mit Gegner oder Tritte.
- **Export:** FBX Binary, „Without Skin“, 30 Bilder je Sekunde. Den Schalter „In Place“ bietet Mixamo bei diesem Clip nicht an, er spielt am Platz: Das Becken weicht am Brecher waagerecht höchstens etwa 0,35 m aus und endet am Start.
- **Inhalt:** 600 KB, Skelett `Skeleton3D` direkt unter der Wurzel, 65 Knochen mit den Namen `mixamorig_…`, T-Pose, in Metern (Kopfknochen bei 1,60). Ein Clip `mixamo_com`, 2,97 s, keine Schleife.
- **Eintrag in der Liste:** Bibliothek, Skelettpfad `Skeleton3D`, Knochentabelle `knochen_tripo()` unverändert, „Fix Silhouette“ aus.
- **Antwort auf die offene Frage aus T18:** Ein Mixamo-Export ohne Netz importiert als `animation_library` ohne Meldung, und er hat keine Spur auf einem Knoten.

### Ausgabe

Einrichten: 7 Dateien, 0 mit Fehlern, Exit-Code 0. Vollständiger `--import`: Exit-Code 0, keine Zeile mit „error“ in der Ausgabe. Prüfmodus, Exit-Code 0:

```text
  ok      Bibliothek res://assets/animationen/mixamo/bodenschlag_brecher_mixamo.fbx: 1 Animationen, 53 Spuren, alle auf %GeneralSkeleton:<Profilknochen>
7 Dateien, 0 mit Fehlern (Prüfung)
```

Die 53 Spuren sind 52 Drehungen und die Position des Beckens.

### Einbau

- `held_bibliotheken` hat den dritten Eintrag `mixamo`. `brecher_clips["ankuendigen"]` ist `mixamo/mixamo_com`, `brecher_clip_tempo` dafür 1,27. Der Behelf `ual1/Sword_Attack` mit Tempo 0,5 steht als Kommentar in `kampf_werte.gd`. Ankündigungsdauer, Schaden und Reichweite des Brechers sind unverändert.
- **Messung am Skelett des Brechers,** Maßstab 2,2, in 90 Proben: Bis 0,6 s dreht sich die Figur ein, bei 1,00 s sind die Hände am höchsten (Handgelenke bei 3,3 und 3,4 m, der Kopf bei 2,9 m), bei 1,40 s am tiefsten. Mit Tempo 1,27 liegt der tiefste Punkt bei 1,10 s, also am Ende von `brecher_ankuendigung`.
- **Die Hände erreichen den Boden nicht ganz:** Am tiefsten Punkt liegen die Handgelenke 0,78 m und die Fingerspitzen 0,41 bis 0,45 m über dem Boden, das Becken sinkt von 1,95 auf 1,23 m. Die Hände landen etwa 0,65 m links und rechts der Mitte, 0,1 bis 0,3 m vor dem Körper. Ob das als Schlag auf den Boden liest, beurteilt der Inhaber.
- Nach dem Schlag wechselt der Brecher wie bisher in `ual1/Crouch_Idle`, mit 0,4 s Überblendung (`brecher_rollen_ueberblenden`). Der Clip selbst richtet sich ab 1,4 s wieder auf, davon ist im Spiel nichts zu sehen.
- **Fehlerfall, mit einem Wegwerf-Skript außerhalb des Repos ausgelöst:** Mit `mixamo/gibt_es_nicht` für die Rolle `ankuendigen` liefert `Gegner.lade_figur()` die Grundformen und meldet „Clip 'mixamo/gibt_es_nicht' für die Rolle 'ankuendigen' des Brechers fehlt in den Animationsbibliotheken. Jeder Brecher bleibt aus Grundformen.“, dazu „Tempo für einen Clip, den keine Rolle nutzt, in KampfWerte.brecher_clip_tempo: mixamo/mixamo_com“.
- Eine Sichtprobe mit Standbildern aus Godot hat die KI nicht gemacht.

### Prüfungen

Auf dem PC des Inhabers mit Assets, Godot 4.7.2: Skriptprüfung 22 Skripte, 0 Fehler. `--quit-after 300` Exit-Code 0, ohne Fehlermeldung. Test der Kampf-Probe 193 Prüfungen, 0 Fehler. Test des Import-Skripts 63, Test des Zahlenmodells 33, je 0 Fehler. Simulation kurz Exit-Code 0, ✗ nur bei der bekannten Dauer der ersten Welt. In einem frischen Klon ohne Assets mit diesen Änderungen: Skriptprüfung 22 Skripte, 0 Fehler, Test der Kampf-Probe 150 Prüfungen, 0 Fehler, Test des Import-Skripts 63, Test des Zahlenmodells 33.

### Arbeitszeit

Etwa 5 Minuten für den Einbau, von der abgelegten Datei bis zu den bestandenen Prüfungen. Nicht gemessen sind Auswahl und Download bei Mixamo und die Dokumentation. Handarbeit im Editor gab es keine.

### Urteile des Inhabers

- **Angriff:** Sieht aus der Spielkamera gut aus, unterscheidet sich aber kaum vom Behelf aus T17. Der Abstand der Hände zum Boden reicht so. Der Clip bleibt eingebaut.
- **Übergang vom Schlag in die Pause:** in Ordnung, nicht mehr zu abrupt.

## 9. Dezember 2026, Sprungangriff des Imps aus Mixamo (KI, Ticket T21)

Ergebnis: Kein Clip eingebaut. Der Imp behält den Behelf aus T17. Die Suche bei Mixamo liefert fünf Sprungangriffe, bei keinem gibt es den Schalter „In Place“. Vermessen ist „Jump Attack“, dort wandert das Becken. Neu ist die Regelung, mit der ein Clip über zwei Rollen weiterspielt.

### Auswahl

- Gewählt hat die KI auf Wunsch des Inhabers, in dessen Adobe-Konto. Die Suche nach „jump attack“ liefert fünf Clips: „Jump Attack“, „Mutant Jump Attack“, „Great Sword Jump Attack“, „Standing Melee Run Jump Attack“ und „Sword And Shield Attack“. „leap“, „pounce“ und „lunge“ liefern nur Sprünge ohne Angriff, Stürze und einen Biss.
- Den Schalter „In Place“ bietet Mixamo bei keinem der fünf an.
- Geladen und geprüft wurde „Jump Attack“ (Beschreibung: „Mutant Jump Attack To Ready Pose“), der einzige, der geduckt ohne Waffe und ohne Anlauf beginnt. Export wie in T20: FBX Binary, „Without Skin“, 30 Bilder je Sekunde.

### Befund zu „Jump Attack“

- **Technisch in Ordnung:** Als Bibliothek mit Skelettpfad `Skeleton3D` und `knochen_tripo()`, ohne „Fix Silhouette“, endeten Einrichten, `--import` und Prüfmodus für 8 Einträge mit Exit-Code 0, der `--import` ohne Fehlermeldung.

  ```text
    ok      Bibliothek res://assets/animationen/mixamo/sprungangriff_imp_mixamo.fbx: 1 Animationen, 53 Spuren, alle auf %GeneralSkeleton:<Profilknochen>
  8 Dateien, 0 mit Fehlern (Prüfung)
  ```

- **Inhalt:** ein Clip `mixamo_com`, 3,80 s, keine Schleife.
- **Messung am Skelett des Imps,** Maßstab 1,2, 15 Proben je Sekunde: Bis 0,47 s duckt sich die Figur (Becken von 0,59 auf 0,39 m), ab 0,53 s heben die Füße ab, bei 1,00 s ist das Becken am höchsten (1,67 m), bei 1,53 s landen die Füße, bei 1,67 s schlagen beide Hände auf den Boden (0,2 m).
- **Das Becken wandert:** Es liegt bei der Landung 1,07 m vor dem Start und am Ende des Clips 1,47 m. „Auf der Stelle“ heißt seit T06 höchstens 0,10 m. Die Figur liefe ihrer Kollisionsform davon und spränge beim Wechsel in die Erholung zurück. Nach dem Ticket kommt ein solcher Clip nicht in die Werte.
- **Die Zeiten passen nur am Anfang:** Der Absprung bei 0,53 s liegt fast genau am Ende von `imp_ankuendigung` (0,5 s). Der Flug dauert im Clip aber 1,0 s, im Spiel 0,28 s (`imp_sprung_weite` / `imp_sprung_tempo`). Mit einem Tempo je Clip endete der Sprung im Steigen, der Schlag bei 1,67 s wäre nie zu sehen.

### Stand danach

- Die Datei ist wieder aus der Liste von `werkzeuge/figuren_einrichten.gd` und samt `.import` und `.knochen.tres` aus `assets/` entfernt. Sie liegt nur noch im Download-Ordner des Inhabers und hat keine Zeile in `assets/QUELLEN.md`.
- Einrichten, `--import` und Prüfmodus enden für die 7 Einträge mit Exit-Code 0, der vollständige `--import` läuft ohne Fehlermeldung.
- `imp_clips` und `imp_clip_tempo` sind unverändert, ebenso Ankündigungsdauer, Sprungweite und Schaden des Imps.
- Ein Urteil des Inhabers entfällt, weil kein Angriff eingebaut ist.

### Regelung für geteilte Clips

- `imp_rollen_weiterspielen` und `brecher_rollen_weiterspielen` in `kampf_werte.gd`: In einer dort genannten Rolle läuft ein Clip weiter, den schon die Rolle davor spielt. In jeder anderen Rolle beginnt er von vorn, beim Helden immer. Eine unbekannte Rolle in der Liste erscheint als Fehlermeldung.
- Beim Imp steht `angriff`. Mit dem Behelf wirkt das nicht, Ankündigung und Sprung haben eigene Clips.
- Der Kampf-Test prüft die Regelung ohne Assets, mit einer Figur und einer Bibliothek unter `user://`: Held von vorn, Imp im Sprung weiter (Stand 0,53 s nach 0,50 s Ankündigung), Imp in der Erholung von vorn.

### Prüfungen

Auf dem PC des Inhabers mit Assets, Godot 4.7.2: Skriptprüfung 22 Skripte, 0 Fehler. `--quit-after 300` Exit-Code 0, ohne Fehlermeldung. Test der Kampf-Probe 200 Prüfungen, 0 Fehler. Test des Import-Skripts 63, Test des Zahlenmodells 33, je 0 Fehler. Simulation kurz Exit-Code 0, ✗ nur bei der bekannten Dauer der ersten Welt. In einem frischen Klon ohne Assets mit diesen Änderungen: Skriptprüfung 22 Skripte, 0 Fehler, Test der Kampf-Probe 157 Prüfungen, 0 Fehler, Test des Import-Skripts 63, Test des Zahlenmodells 33.

### Arbeitszeit

Etwa 3 Minuten von der abgelegten Datei über Einrichten, Import, Prüfmodus und Messung bis zum wiederhergestellten Stand. Ein Einbau in die Werte fand nicht statt. Nicht gemessen sind Auswahl und Download bei Mixamo, die Regelung für geteilte Clips mit ihrem Test und die Dokumentation. Handarbeit im Editor gab es keine.

## 9. Dezember 2026, Hiebe von Imp und Brecher (KI, Ticket T30)

Ergebnis: Beide Arten spielen in der Rolle `hieb` den Clip `ual2/Zombie_Scratch`, einen Klauenhieb mit der rechten Hand. Die Bibliothek UAL2 liegt schon im Projekt.

### Urteil des Inhabers zu den Faustschlägen

`ual1/Punch_Jab` und `ual1/Punch_Cross` sahen nach Faustschlägen aus und sind verworfen. Die Hiebe sollen nach einer Kreatur mit Klauen aussehen.

### Moment der Klaue im Clip

Gemessen mit einem Wegwerf-Skript außerhalb des Repos am Skelett der Figur jeder Art: Lage der rechten Hand zum Becken, 30 Proben je Sekunde. Der Clip dauert 1,80 s. Bis 0,50 s zieht die Figur die Hand hinter den Körper und über die Schulter, von 0,53 bis 0,67 s schlägt sie von rechts oben nach links unten. Am weitesten vorn ist die Hand bei 0,60 s.

| Art | Ausholen in den Werten | Tempo | Klaue vorn dann bei | Dauer des Clips | Dauer des Hiebs |
|---|---|---|---|---|---|
| Imp | `imp_hieb_ausholen` = 0,3 s | 2,0 | 0,30 s | 0,90 s | 0,6 s |
| Brecher | `brecher_hieb_ausholen` = 0,5 s | 1,2 | 0,50 s | 1,50 s | 0,9 s |

- Das Ausholen füllt die ganze Zeit bis zum Treffermoment und kündigt den Hieb an.
- Der Clip endet nach dem Hieb, die Überblendung zum Jagen führt den Arm zurück.
- Das Becken lehnt sich im Ausholen zurück, beim Imp bis 0,13 m, beim Brecher bis 0,23 m, und steht am Ende wieder am Start. `ual2/Melee_Hook` ist verworfen: Dort bleibt das Becken am Ende 0,22 m vor dem Start.

### Prüfungen

Auf dem PC des Inhabers mit Assets, Godot 4.7.2: Skriptprüfung 27 Skripte, 0 Fehler. `--quit-after 300` Exit-Code 0, ohne Fehlermeldung. Test der Kampf-Probe 258 Prüfungen, 0 Fehler, darunter der Clip der Rolle `hieb` je Art. Test des Einsatzes in der Hölle 55, Test des Zahlenmodells 70, Test des Strategie-Teils 41, Test des Import-Skripts 63, je 0 Fehler. Simulation kurz Exit-Code 0, ✗ nur bei der bekannten Dauer der ersten Welt. In einer Kopie der versionierten Dateien ohne Assets: Skriptprüfung 27 Skripte, 0 Fehler, `--quit-after 300` Exit-Code 0, Test der Kampf-Probe 213 Prüfungen, Test des Einsatzes in der Hölle 55, je 0 Fehler.

### Urteil des Inhabers zum Klauenhieb

Der Hieb sieht gut aus. Der Clip bleibt eingebaut.

## 10. Dezember 2026, Clip des Rundumschlags (KI, Ticket T37)

Die Rolle `rundumschlag` des Helden spielt `ual2/Sword_Dash` (1,57 s, auf der Stelle) mit Tempo 1,78. Gemessen wie unter „Treffermoment in den Clips“ an der Spitze der Klinge, in Schritten von 0,01 s:

- Bis 0,20 s holt der Körper mit einer Drehung aus. Von 0,27 bis 0,37 s fegt die Klinge flach, in 0,6 bis 1,0 m Höhe, in einem Bogen von rund 300° um den Körper, bis 2,2 m weit. Vorn ist die Spitze bei 0,32 s. Danach hält der Clip die Endpose bis etwa 1,0 s.
- Mit Tempo 1,78 liegt dieser Moment bei 0,18 s, dem Treffermoment aus `rundumschlag_ausholen`. Am Ende des Nachlaufs steht der Clip bei 0,94 s, noch in der Endpose.
- Einen Clip mit voller Drehung haben die Bibliotheken nicht. `Sword_Heavy_Combo` (4,33 s) enthält einen ähnlichen Schwung erst ab 1,76 s und ist deshalb verworfen.
- Sichtprobe der KI, kein Urteil über den Look: je vier Bildschirmfotos mit Figur und mit Grundformen zeigen die Zeile der Fähigkeit in der Anzeige, den Kreis am Boden im Treffermoment und die Klinge im Schwung.

## 10. Dezember 2026, Clip der Glutbastion (KI, Ticket T42)

Die Rolle `glutbastion` des Helden spielt `ual2/Idle_Shield_Break` (1,07 s, auf der Stelle) mit Tempo 1. Die Fähigkeit hat keinen Treffermoment, der Clip braucht deshalb kein eigenes Tempo.

- Sichtprobe der KI, kein Urteil über den Look: Bildschirmfotos bei 0,1, 0,2, 0,3 und 0,6 s. Von 0,1 bis 0,3 s, also über den ganzen Nachlauf, steht die Figur breit, mit vorgewölbter Brust und angespannten Armen. Danach löst sich die Haltung.
- Verglichen und verworfen: `ual2/Sword_Block` (schon die Rolle `laden`, mit dem Aufladen zu verwechseln), `ual2/Shield_OneShot` und `ual2/Idle_Shield` (ein Arm vor der Brust wie mit Schild, den der Held nicht trägt) und `ual1/Spell_Simple_Enter` (in dieser Zeit kaum Bewegung).
- Hülle und Ring sind mit Figur und mit Grundformen in der Sicht der Kampf-Probe zu sehen.

## 10. Dezember 2026, Clip der Feuerlanze (KI, Ticket T43)

Die Rolle `feuerlanze` des Helden spielt `ual1/Spell_Simple_Enter` (0,53 s, auf der Stelle) mit Tempo 2. Gemessen an den Handknochen der Heldenfigur:

- Die linke Hand geht bis 0,40 s von der Hüfte (0,95 m hoch) nach vorn, 0,58 m vor den Körper in 1,42 m Höhe. Die rechte Hand mit der Klinge bleibt hinten. Mit Tempo 2 liegt dieser Moment bei 0,20 s, dem Abschuss aus `feuerlanze_ausholen`.
- Verglichen und verworfen: `ual1/Spell_Simple_Shoot` (schon die Rolle `stoss`, das Tempo gilt je Clip), `ual2/OverhandThrow` (wirft mit der Schwerthand), `ual1/Punch_Jab` und `ual1/Punch_Cross` (Faustschläge) und `ual1/Pistol_Shoot` (die Hände bewegen sich kaum).
- Sichtprobe der KI, kein Urteil über den Look: je sieben Bildschirmfotos mit Figur und mit Grundformen zeigen die Zeile der Fähigkeit in der Anzeige, den Schaft, der aus dem Helden heraus wächst, sein Licht am Boden, das Aufblitzen des getroffenen Brechers und die Splitter an der Säule, an der das Geschoss endet.

## 10. Dezember 2026, Figur des Hexers aus Tripo (KI, Ticket T50)

Stand: Der Hexer liegt als `assets/figuren/hexer_tripo/hexer_tripo_p2.fbx` mit Skelett vor, steht in der Liste von `werkzeuge/figuren_einrichten.gd` und besteht den Prüfmodus ohne Handarbeit an den Gewichten. `hexer_figur` nennt die Datei, `hexer_figur_groesse` steht auf 1,9. Urteil des Inhabers aus der Spielkamera: Die Figur passt so, in Silhouette, Unterschied zu Imp und Brecher und Lesbarkeit der Linie des Zaubers.

### Erzeugung

Erzeugt von der KI über den Tripo-Studio-MCP im Konto des Inhabers, im laufenden Tarif Pro, aus den drei Ausschnitten von `hexer_blatt1_s168406.png`. Herkunft, Auftrag und Bedingungen stehen in `assets/QUELLEN.md`.

- Einstellungen wie in T16: Smart Mesh P2.0, Dreiecke, höchstens 10.000 Flächen, Textur 2K mit PBR, Skelett Zweibeiner mit Mixamo-Namen, Export FBX mit eingebetteten Texturen und Ausrichtung `-y`. Die Seitenansicht ging als linke Ansicht ein.
- Modell 51 Sekunden, Skelett 19 Sekunden, Export 18 Sekunden, laut Preisseite etwa 135 Credits. Der MCP zeigt keinen Kontostand.

### Befund

Geprüft mit Godot 4.7.2: Einrichten, `--import` und Prüfmodus, dazu Standbilder der Ruhepose von vier Seiten, je Rolle Bilder des Clips aus `hexer_clips` und drei Bilder aus der Spielkamera der Kampf-Probe.

| | Hexer |
|---|---|
| Netz | 10.084 Dreiecke |
| Skelett | `Armature/Skeleton3D`, 65 Knochen, Mixamo-Namen |
| Falsch zugeordnete Knochen | keiner, Tabelle `knochen_tripo()` wie bei Held, Kriecher und Brecher: 52 Profilknochen, alle 17 Pflichtknochen |
| „Fix Silhouette“ | nötig, die Datei steht in A-Pose, Oberarme 65° unter der Waagerechten, danach waagerecht |
| Hände | Finger einzeln mit Knochen, bewegen sich in den Clips getrennt, in der Ruhepose leicht gekrümmt |
| Sichtbare Verformungen | Das Gewand hängt an den Oberschenkeln: In `laufen` reißt es bei weiten Schritten zwischen den Beinen auf, in `tod` zieht es sich zwischen den Beinen und an der Brust zu Streifen. In `zaubern` steht unter dem erhobenen Arm eine Stoffspitze ab, in `hieb` spannt die Kapuze über den Rücken. `stehen` und `treffer` ohne Verformung |
| Handarbeit an den Gewichten | keine gemacht |
| Gebrauchte Zeit | knapp 10 Minuten von der Vorgabe des Aussehens bis zum bestandenen Prüfmodus, davon etwa 3 Minuten vom Hochladen der Ansichten an und 88 Sekunden Rechenzeit in Tripo |

- Prüfmodus, 8 Dateien, 0 mit Fehlern: `ok      Figur res://assets/figuren/hexer_tripo/hexer_tripo_p2.fbx: Skelett GeneralSkeleton mit 65 Knochen, davon 52 Profilknochen, alle 17 Pflichtknochen zugeordnet`. Der vollständige `--import` läuft ohne Fehlermeldung.
- **Größe 1,9:** Kollisionshöhe des Hexers (1,7 m) plus 0,2 m wie bei Imp (1,0 und 1,2) und Brecher (2,0 und 2,2). Der Kopfknochen liegt damit auf etwa 1,75 m, beim Helden auf 1,64 m.
- **Clips:** Alle sechs Clips aus `hexer_clips` kommen in den Bibliotheken vor, keiner wurde ersetzt. Abgestimmt werden sie in T51.
- **Spielkamera, Sichtprobe der KI, kein Urteil über den Look:** Die Hexer stehen als schmale, dunkle Figuren mit Kapuze im Raum, die grüne Linie des Zaubers läuft sichtbar vom Hexer zum Helden.
- **Ohne Assets:** Beim Start der Kampf-Probe, des Hölleneinsatzes oder des Verteidigungseinsatzes erscheint einmal die Meldung „Figur des Hexers nicht ladbar: res://assets/figuren/hexer_tripo/hexer_tripo_p2.fbx. Jeder Hexer bleibt aus Grundformen.“
- **Tests:** mit Assets Kampf-Probe 477 Prüfungen, ohne Assets 423, je 0 Fehler. Import-Skript 63, Zahlenmodell 245, Strategie 96, Hölle 152, Verteidigung 58, Hauptszene 127, mit und ohne Assets je 0 Fehler.

## 10. Dezember 2026, Animationen des Hexers (KI, Ticket T51)

Stand: Jede Rolle des Hexers spielt einen Clip aus UAL1 oder UAL2, im Takt der Werte. Neu ist die Rolle `entladen` nach einem gewirkten Zauber, ohne neuen Zustand. Ein Clip aus Mixamo war nicht nötig. Wirkzeit, Dauer des Hiebs, Schaden und Reichweiten sind unverändert. Urteil des Inhabers aus der Kampf-Probe: Die Bewegungen passen so.

### Clips und Messwerte

Gemessen mit Wegwerf-Skripten außerhalb des Repos am Skelett des Hexers, Maßstab 1,9: Lage von Händen, Kopf, Becken und Zehen je Clip, danach im laufenden Spiel bei 60 Bildern je Sekunde.

| Rolle | Clip | Länge | Tempo | Messwert |
|---|---|---|---|---|
| `stehen` | `ual1/Idle` | 2,50 s, Schleife | 1 | – |
| `laufen` | `ual1/Jog_Fwd` | 0,93 s, Schleife | 0,63 | Der Fuß am Boden läuft im Clip mit 6,0 m/s (Knöchel) bis 6,6 m/s (Zehen) nach hinten, im Mittel 6,3 m/s. Mit Tempo 0,63 sind das 4,0 m/s, also `hexer_tempo`. Im Spiel bleibt die Zehe am Boden 0,2 s lang auf 3 cm am Ort. |
| `zaubern` | `ual1/Spell_Simple_Idle` | 2,10 s, Schleife | 1 | Die linke Hand ist in 1,52 m Höhe 0,63 m vor den Körper gestreckt und bewegt sich über die ganze Schleife weniger als 1 cm. Als Schleife endet der Clip nicht vor `hexer_wirkzeit` (2,0 s). |
| `entladen` | `ual1/Spell_Simple_Shoot` | 0,50 s | 1 | Die gestreckte Hand zuckt bis 0,15 s um 6 cm zurück und ist bei 0,50 s wieder vorn. |
| `hieb` | `ual2/Zombie_Scratch` | 1,80 s | 1,5 | Die rechte Hand ist im Clip bei 0,60 s am weitesten vorn, im Spiel 0,40 s nach Beginn des Hiebs, also am Ende von `hexer_hieb_ausholen`. |
| `treffer` | `ual1/Hit_Chest` | 0,33 s | 0,67 | Der Clip beginnt mit dem Kopf 0,22 m hinter der Ruhelage und endet im Spiel nach 0,50 s, also mit `hexer_taumeln`. |
| `tod` | `ual2/Hit_Knockback` | 0,83 s | 2,8 | Fällt in 0,30 s (`ENTFERNEN_NACH`), wie bei Imp und Brecher. |

- **Entladen:** `Gegner.rolle()` liefert `entladen` für 0,5 s (`Gegner.ENTLADEN_DAUER`) nach einem gewirkten Zauber, solange der Hexer steht. Läuft er los, wird er getroffen oder schlägt er zu, endet die Rolle und beginnt nicht erneut. Der Rückstoß der Hand ist mit 6 cm klein. Einen deutlicheren Clip für das Entladen haben die Bibliotheken nicht.
- **Abbruch:** In die Rolle `treffer` blendet der Hexer wie alle Gegner 0,05 s über. Die linke Hand fällt in dieser Zeit von 1,51 m auf 1,00 m, der Kopf wird zurückgeworfen.
- **Überblenden:** `hexer_rollen_ueberblenden` nennt `zaubern` und `stehen` mit je 0,3 s. Der Arm hebt sich so zum Zauber und senkt sich nach dem Entladen, statt zu springen.
- **Laufen:** Der Lauf spielt mit 63 % seines Tempos, ein Doppelschritt dauert 1,48 s. `ual1/Walk` entspricht am Hexer 1,1 m/s, bräuchte Tempo 3,6 und ist verworfen. Einen Clip dazwischen haben die Bibliotheken nicht.
- **Sichtprobe der KI, kein Urteil über den Look:** zwölf Standbilder der Posen an der Figur. Im Zaubern streckt sie eine Hand mit gespreizten Fingern nach vorn, im Treffer hängen beide Arme, im Hieb holt die rechte Hand hinter dem Körper aus und schlägt vor ihm durch. Bewegungsabläufe in voller Geschwindigkeit hat die KI nicht gesehen.
- **Fehlerfall:** Mit `ual1/Gibt_Es_Nicht` für die Rolle `zaubern` erscheint bei zwei Hexern einmal „Clip 'ual1/Gibt_Es_Nicht' für die Rolle 'zaubern' des Hexers fehlt in den Animationsbibliotheken. Jeder Hexer bleibt aus Grundformen.“, beide bestehen aus Grundformen und zaubern weiter.

### Prüfungen

- **Kampf-Test:** prüft den Clip jeder der sieben Rollen des Hexers, dass der Clip des Zauberns bis zum Ende der Wirkzeit läuft, den Wechsel in `entladen` und zurück in `stehen`, das Ende des Entladens beim Loslaufen und den falschen Clipnamen. Ohne die Sperre beim Loslaufen schlägt er fehl.
- **Mit Assets:** Skriptprüfung 38 Skripte, `--import`, Hauptszene und Kampf-Probe je 300 Bilder, Prüfmodus 8 Dateien, kurze Simulation, je ohne Fehler. Tests mit 0 Fehlern: Kampf-Probe 507 Prüfungen, Import-Skript 63, Zahlenmodell 245, Strategie 96, Hölle 152, Verteidigung 58, Hauptszene 127.
- **Ohne Assets,** in einer Kopie der versionierten Dateien: dieselben Tests mit 0 Fehlern, Kampf-Probe 446 Prüfungen. Der Hexer besteht dort aus Grundformen.

## 21. Dezember 2026, Nahkampf des Brechers

`wechsel/Hieb` und `wechsel/Folgehieb` erreichen bei Tempo 1 nach 0,50 s dieselbe Trefferpose. Nach 0,90 s geht der Hieb in `wechsel/Nachsetzen` über. Die Clips überlappen sich um 0,20 s. Der Bodenschlag trifft weiter nach 1,10 s.

Bei 60 Bildern pro Sekunde stimmen die Positionen von Hüfte, Kopf, beiden Händen und Füßen auf fünf Nachkommastellen in Metern mit der Freigabe überein. Gemessen wurden 524 Bilder in der Kampf-Probe mit Seed 168406 und 900 Bilder in drei Nahansichten.

## 21. Dezember 2026, Gesicht und Bewegungen des Imps

Bei Seed 168406 und 60 Bildern pro Sekunde stimmen in der Kampf-Probe alle 572 aufgezeichneten Posen der 65 Knochen, Position, Glut und Kampfdaten exakt mit der Freigabe überein. Alle 20 gerenderten Ansichten sind bildgleich. Der erste Hieb beginnt in Bild 130 und trifft in Bild 148 nach 0,30 s.

## 21. Dezember 2026, Ausfallschritt des Imps

Bei 0,90, 1,10, 1,35 und 1,40 m berührt die rechte Klaue nach 0,30 s den Knieschutz des zugewandten Helden. Auch beim Folgehieb fällt der Kontakt mit dem Schaden zusammen. Beim seitlichen Ausweichen bleibt der Held unverletzt. In sechs Abläufen mit Seed 168406 stimmen alle 1 296 Posen und Kampfdaten sowie 250 gerenderte Bilder mit der Freigabe überein.

## 21. Dezember 2026, Geisteroffizier in Ketten

Im Hölleneinsatz mit und ohne Alvar (Welt-Seeds 11177 und 4793) lief `Geisterwacht_loop` zweimal je vier Sekunden. Der Kopf bewegte sich um 2,43 cm, die Handgelenke blieben innerhalb von 0,001 mm am selben Ort. Bei der Befreiung verschwanden Offizier und Ketten, die Animation hielt an und der Held nahm genau einen Offizier mit.

## 21. Dezember 2026, Übergänge des Hexers

Bei 60 Bildern pro Sekunde und Seed 168406 stimmen die Kampfdaten der Spielkamera und der Nahansicht jeweils über 718 Bilder mit der Freigabe H2 überein. Die Positionen aller 65 Knochen weichen um weniger als 0,001 mm ab. Im längeren Anlauf mit 4 m/s bewegt sich der belastete Zehenknochen in sechs gemessenen Stützphasen um höchstens 0,028 mm.

Die Zauberhand hält den Strahl in Bild 159–172 und 607–620 am Ursprung. Der Treffer in Bild 345 bricht den Zauber ab. Beim Gegenhieb ab Bild 376 erreicht die rechte Klaue nach 0,40 s die Trefferpose in Bild 400. Die Trefferprüfung zieht wie in der Freigabe in Bild 401 vier Lebenspunkte ab.

## 21. Dezember 2026, Kampfbewegungen der Nachhut

Bei 60 Bildern pro Sekunde und Seed 168406 stimmen in allen 1 643 Bildern der Spielkamera und der Nahansicht die 14 Rollen, Aktionszeiten, Positionen, Blickrichtungen, Treffer, Lebenspunkte und Glut mit dem Ausgangsstand überein. Gemessen an der Spielfigur nach der Korrektur der Gelenke, ab Bild 0.

| Aktion | Ausholen laut Kampfwerten | Bild der Wirkung | Sichtbarer Kontakt |
|---|---|---|---|
| Hieb 1, 2 und 3 | 0,07 / 0,07 / 0,12 s | 485 / 499 / 516 | Klinge am Brecher nach 5 / 5 / 8 Bildern |
| Schwerer Hieb | 0,06 s ab Loslassen | 684 | Nach 4 Bildern trifft die Spitze in 0,74 m Höhe |
| Rundumschlag | 0,18 s | 777 | Nach 11 Bildern trifft die Klinge den Brecher |
| Feuerlanze | 0,20 s | 865 | Linke Hand ab Bild 864 bis zum Abschuss 0,78 m vor dem Körper |

Der rechte Ballen bleibt bei der Laufumkehr in Bild 399–401 am Ort. In der Bodenebene verschiebt sich der linke Ballen beim Rundumschlag in Bild 777–793 um weniger als 1 mm und bei der Standwende in Bild 1199–1211 um 3,6 mm. Beim Ausweichen aus dem Laden und aus dem ersten Hieb trägt der vordere Fuß die Landung.

## 21. Dezember 2026, Originalclips der Nachhut

Bei 6,5 m/s dauert ein Doppelschritt in `Jog_Fwd` 0,83 s. Auf der 15,8 m langen Geraden beträgt die Spanne der Zehenposition in Laufrichtung je Stützphase 1,7 bis 2,4 cm gegenüber 9,9 bis 10,7 cm im Originaltempo. Gemessen in fünf vollständigen Stützphasen mit einer Zehenhöhe unter 9,5 cm. Der Antritt beginnt wie im Original in Bild 33. Nach dem Hieb geht der Held in Bild 299–307 ohne Gegenruck in den Stand über.

Bei Seed 168406 und 60 Bildern/s stimmen Positionen, Blickrichtungen, Rollen und Wirkungszeiten in den 340 Bildern der Laufprobe und den 1 643 Bildern der Kampfprobe mit dem Original überein. Alle 14 Clips laufen auf der Nachhut. Die Klinge erreicht die Kontaktpose zur Trefferprüfung in den Bildern 485, 499 und 516 der Kette, 684 beim schweren Schlag und 777 beim Rundumschlag. Die Spitze bleibt beim schweren Treffer 41 cm über dem Boden. Die Feuerlanze startet in Bild 865.

## 21. Dezember 2026, Glutwacht

Mit und ohne Schild stimmen bei Seed 168406 und 60 Bildern/s in allen 1 643 Bildern der Kampf-Probe Fußpositionen, Schwertgriff, Klingenspitze und Trefferzeiten überein. Bei den Rollen aus dem Laden, aus dem Hieb und aus dem Lauf bleiben mindestens 9,6 cm zwischen Schild und Boden. Die Prüfung der Netzpunkte ergab keinen Durchtritt von Klinge, Körper, Rüstung oder Tuch durch die Schildplatte.

## 21. Dezember 2026, Soldaten am Durchbruch

Bei 60 Bildern/s dauert `Soldat_Wache_Abwehr` 270 Bilder. In zwei Durchläufen hebt sich die Schildhand um 12 cm, an beiden Übergängen bewegt sie sich um 0,26 mm pro Bild. Fuß- und Zehenknochen bleiben auf weniger als 0,001 mm am Ort.

Mit und ohne die vier Wachen sind bei Seed 168406 und ausgewogener erster Welle die Protokolle von 541 Bildern im Kopfmodus identisch. Verglichen wurden Spielzeit, Welle, Positionen von Held und Gegnern, Leben des Helden und Zustand des Zufallsgenerators.

## 21. Dezember 2026, Übergänge des Glutwächters

Bei 60 Bildern/s und Seed 168406 stimmen die Posen aller 67 Knochen über 624 Bilder mit der Freigabe G9 überein. Die Kampfprotokolle vor und nach dem Einbau sind in Spiel-, Nah- und Seitenansicht identisch. Beim Gehen mit 2,2 m/s hebt sich die Sohle bis zu 19,7 cm. Bis zum tödlichen Treffer bleibt mindestens eine Sohle weniger als 1 mm über dem Boden.

Nach 1,1 s Ankündigung erreichen beide Klauen in Bild 237 den Boden und der Held verliert 42 Leben. Bei 1,967 und 1,890 m Abstand trifft die rechte Klaue den Helden jeweils im ersten Bild nach 0,50 s Ausholen. Sichtbarer Kontakt und Trefferprüfung fallen in Bild 395 und 509 zusammen, jeweils für 22 Schaden.

## 21. Dezember 2026, Schildarm nach Stoß und Feuerlanze

Bei 60 Bildern/s und Seed 168406 sinkt der größte Weg des Schildkerns zwischen zwei Bildern beim Zurücknehmen in den Stand von 36,4 auf 11,7 cm nach dem Stoß und von 43,6 auf 13,3 cm nach der Feuerlanze. In 1 643 Bildern ändern sich nur Schild und linker Arm in den Übergängen 832–838 und 880–886. Die Feuerlanze zündet in Bild 865. Der erste sichtbare Schaft beginnt in Bild 867 im Stand und im Lauf weniger als 1 mm vom Glutkern entfernt. Flugbahn und Trefferzeiten bleiben gleich.

## 21. Dezember 2026, Bogenschützen am Durchbruch

Bei 60 Bildern/s und Seed 168406 lösen alle vier Schützen in Bild 246 und 546. Der freie Pfeil übernimmt im selben Bild die Position der Spitze. Die Bogenhand steigt um 55 cm. Die Fuß- und Zehenknochen bewegen sich um weniger als 0,01 mm. Der nächste Pfeil erscheint zwischen Bild 309 und 324 und erneut zwischen Bild 609 und 624. Beim Wechsel von `Salve` zu `Wache` ohne verbleibende Gegner bewegen sich Hände und Ellbogen um höchstens 1,4 mm von Bild 446 auf 447.

Über beide Salven und vier Schützen sinkt beim Zielen die größte Änderung des Wegvektors der Bogenhand zwischen aufeinanderfolgenden Bildern von 10,6 auf 2,5 mm. Beim Nachladen sinkt der Wert für die Zughand von 7,3 auf 3,8 mm. Die Lebenswerte von Held und Gegnern stimmen in allen 767 Bildern der Spielkamera mit dem Ausgangsstand überein.

Die drei Starttrupps bringen zusammen 20 möglichen Schaden je Salve, je 0,6 pro Punkt Stärke. In Bild 266 fängt eine Säule einen Pfeil ab. Die erste Salve trifft in Bild 275 für 5 Schaden, die zweite in Bild 571, 579 und 581 für insgesamt 20. Beim Einsatzende verschwinden auch Pfeile im Flug.

## 21. Dezember 2026, Block, Parade und Konter

Bei 60 Bildern/s und Seed 168406 stimmen die Messreihen von Spielkamera und Seitenansicht über alle 582 Bilder überein. In Bild 180 trifft die Impklaue die untere Schildkante für 1,8 statt 6 Schaden. Die Paraden gegen Imp, Brecher und Imp-Sprung in Bild 251, 356 und 450 verhindern den Schaden, bringen je 10 Glut und lassen den Gegner taumeln. Beim Konter fallen Kontakt und Trefferprüfung nach 7 Bildern (Soll 0,11 s) in Bild 268, 374 und 464 zusammen. Jeder Stoß trifft für 15 statt 10. Der Bodenschlag in Bild 566 kostet trotz Schild 28 Leben.

Bei den beiden Richtungswechseln und beim Ausfallschritt verschiebt sich der belastete Vorfuß jeweils um weniger als 1 mm. Ein Hieb bei 59° trifft die Deckung, bei 61° den Helden. Der Hexerstrahl wirkt durch den Schild. E und Linksklick lösen die Folge in der Kampf-Probe und beiden Einsätzen aus. Die unabhängige Sichtprüfung empfiehlt die Fassung zur Vorlage.

## 21. Dezember 2026, Gang und Angriffe des Glutwächters

Bei 60 Bildern/s und Seed 168406 stimmen die Posen aller 67 Knochen in Spiel-, Nah- und Seitenansicht über 624 Bilder mit der Freigabe G11 überein. Beim Gehen hebt sich die Sohle bis zu 19,7 cm. Bis zum tödlichen Treffer bleibt mindestens eine Sohle weniger als 1 mm über dem Boden.

Nach 1,1 s treffen beide Klauen in Bild 237 den Boden (42 Schaden). Die rechte stützt bis Bild 252. Beim Hieb sinkt der größte Weg des rechten Handgelenks pro Bild von 53,2 auf 40,1 cm. Bei 1,967 und 1,890 m Abstand fallen Kontakt und Trefferprüfung jeweils im ersten Bild nach 0,50 s zusammen (Bild 395 und 509, je 22 Schaden). Die Kampfprotokolle vor und nach dem Einbau sind identisch.

## 21. Dezember 2026, Stand und Kontakt der Nachhut

Bei 60 Bildern/s und Seed 168406 stimmen die Knochen und Waffen in allen drei Ansichten über 582 Bilder überein. Im ruhigen Block sind die Knie um rund 39° links und 35° rechts gebeugt. In Bild 81 bleibt die linke Sohle 0,8 cm über dem Boden. Beim Richtungswechsel und beim Konter bewegt sich jeweils ein Vorfuß horizontal um höchstens 0,5 mm pro Bild.

Im Hauptlauf berührt die Impklaue den Schild in Bild 179 und 250, die Brecherfaust in 355 und der Impkopf in 449. Die Wirkung folgt jeweils ein Bild später. Die Schlaghand und der Impkopf bleiben vor der Schildrückseite. Auch bei 1,43 m Abstand gleitet die Faust nach der Parade ab, ohne erneut durch die Platte zu stoßen. Der erste Schnitt der Klinge mit dem Gegnernetz fällt bei allen drei Kontern mit der Schadensprüfung zusammen (Bild 268, 374 und 464, je 0,117 s bei 0,11 s Soll). Das gilt auch bei kürzerem und längerem Startabstand sowie aus der Bewegung. Der Vorschritt beträgt zweimal 30,7 cm und nach dem Sprung 0,1 cm.

Die Kampfdaten bleiben gleich. Die beiden Kontrollaufnahmen der übrigen 14 Heldenrollen stimmen bei Knochen und Ausrüstung bitgenau mit dem Ausgangsstand überein. Die unabhängige Sichtprüfung empfiehlt S2 zur Vorlage.

## 21. Dezember 2026, Drehung und Schildführung der Nachhut

Bei 60 Bildern/s und Seed 168406 bewegt sich in den drei Drehungen um 68°, 133° und 65° jeweils ein Vorfuß horizontal um weniger als 0,1 mm pro Bild. Beim ersten Anheben legt der Schildkern höchstens 15,4 cm pro Bild zurück, beim Wechsel von der Sprungparade zum Konter in Bild 457 nur 2,7 cm. Bei 1,43 m Abstand berührt die freie Hand des Brechers den Schildrand bis Bild 349. Ab dem Anheben in Bild 350 bleibt sie frei.

Im Hauptlauf, bei kürzerem und längerem Abstand sowie aus der Bewegung trifft die Klinge erstmals in Bild 268, 374 und 464, jeweils zur Schadensprüfung nach 0,117 s bei 0,11 s Soll. Im Hauptlauf rückt der Held dabei um 30,7, 30,7 und 0,1 cm vor, das linke Fußgelenk um 32,0, 32,1 und 10,5 cm. Die Kampfdaten und beide Kontrollaufnahmen der übrigen 14 Heldenrollen stimmen mit S2 überein. Die unabhängige Sichtprüfung empfiehlt W1 zur Vorlage.

## 21. Dezember 2026, Tod des Glutwächters

Bei 60 Bildern/s und Seed 168406 stimmen die Posen aller 67 Knochen in Spiel-, Nah- und Seitenansicht mit G12 überein. Tödliche Treffer im Lauf, beim Ausholen, nach dem Bodenschlag und beim Hieb fallen auf Bild 65, 221, 240 und 607. Das Spiel entfernt den Glutwächter wie bisher jeweils 17 Bilder später. Alle zwölf Kampfprotokolle stimmen mit G11 überein.

Beim Hieb liegt die linke Sohle in Bild 615 jetzt 0,56 mm über dem Boden. Zuvor sank sie 65,35 mm ein. In den vier Aufnahmen bleibt der belastete Fuß während der Todesanimation höchstens 0,93 mm über dem Boden. Auch bei 21 weiteren Trefferzeitpunkten sinkt keine Sohle ein.

## 21. Dezember 2026, freie Hand des Brechers

Bei 1,43 m Abstand bleibt die linke Faust vor und beim Anheben mindestens 3 cm vom Schild entfernt (Seed 168406, 60 Bilder/s). Auch bei 1,15, 1,28 und 1,55 m sowie bei späterem Block schneidet der linke Arm die Platte nicht. Die Überschneidungen mit der ruhenden Klinge bei 1,43 m liegen in denselben Bildern wie in W1.

Nur der linke Arm ändert sich in Bild 340–350. Die Schlaghand trifft weiter in Bild 355–358, die Parade erfolgt in 356 und der Konter trifft in 374. Im Hauptlauf, aus der Bewegung und auf größere Entfernung stimmen alle Posen und Kampfdaten mit W1 überein. Die unabhängige Sichtprüfung empfiehlt B1 zur Vorlage.

## 21. Dezember 2026, linker Arm des Brechers an der ruhenden Klinge

Bei 1,43 m Startabstand bleiben zwischen linkem Arm und Schwert von Bild 325 bis 355 mindestens 2 cm Platz (Seed 168406, 60 Bilder/s). Nur der linke Arm ändert sich in Bild 325–354. Die Schlaghand berührt den Schild in 355–358, die Parade wirkt in 356 und der Konter trifft in 374.

In allen acht Abläufen von 1,15 bis 1,98 m einschließlich Bewegung und spätem Block bleibt der linke Arm frei von Klinge und Schild. Die Kampfdaten stimmen mit B1 überein. Bei 1,15 und 1,28 m überschneiden sich einzelne Steine am Arm und an der eigenen Hüfte. Die unabhängige Sichtprüfung empfiehlt K1 zur Vorlage.

## 21. Dezember 2026, Bodenkontakt des Glutwächters

Bei 60 Bildern/s und Seed 168406 liegt die rechte Sohle im ersten Bild 0,88 mm über dem Boden. In G12 sank sie 6,17 mm ein. Beim Antritt bleibt der Auflagepunkt stabil. Die Warnung beginnt in Bild 171. Beide Klauen setzen nach 1,10 s in Bild 237 auf und der Bodenschlag verursacht 42 Schaden.

Beim tödlichen Treffer in Bild 240 entfällt der Sprung der linken Klaue um 96 mm. Ihre Spitze bleibt von Bild 237 bis 256 am Aufsetzpunkt, 0,89 mm über dem Boden. Das Spiel entfernt die Figur in Bild 257. In zehn Aufnahmen und 64 weiteren Durchläufen im Kopfmodus stimmen sämtliche Posen und Kampfdaten mit der Freigabe G13 überein. Die Kampfdaten sind auch gegenüber G12 unverändert.

## 21. Dezember 2026, Hüftfreiheit beim Hieb des Brechers

Bei 60 Bildern/s und Seed 168406 bleiben linker Unterarm und Faust in P3 beim Hieb in sechs Abständen von 1,15 bis 1,38 m frei von Flanke, Hüfte, Schild und Klinge. Bei 1,15 und 1,28 m weichen nur linke Schulter und Arm in Bild 326–354 von K1 ab. Bei Abbruch in Bild 339 entfällt der Schulterversatz sofort.

Die Kampfdaten aller acht Vergleichsläufe stimmen mit K1 überein. Die Parade erfolgt in Bild 356, der Konter beginnt in Bild 367 und der Schaden folgt in Bild 374. In den sechs Gegenproben ab 1,43 m sind auch alle Posen identisch. Die unabhängige Sichtprüfung empfiehlt P3 zur Vorlage.

## 21. Dezember 2026, Taumeln des Brechers

Bei 60 Bildern/s und Seed 168406 bleiben die Finger in F2 in zehn Abläufen frei von Oberschenkel und Knie. Mit der Originalspur berührt die Faust nach der Parade das Bein in Bild 365–388, ohne Konter bis Bild 396. Auch beim Abbruch des Hiebs in Bild 339 bleibt der Arm frei vom Bein. Nur die Bewegung des linken Arms weicht beim Taumeln und Ausblenden ab. Die Kampfdaten sind identisch. Es gibt keine zusätzlichen Klingenkontakte.

Bei 1,15 m erfolgt die Parade in Bild 356. Nach Konterbeginn in Bild 367 treffen Klinge und Schadensprüfung in Bild 374 zusammen (0,117 s bei 0,11 s Soll). Ohne Konter beginnt das Nachsetzen in Bild 392.

Der Inhaber hat das Taumeln des Brechers in F2 abgenommen. Alle 73 Skripte und der Projektstart sind fehlerfrei. Im Kampftest bestehen 695 von 699 Prüfungen. Die vier Fehler zur Trefferglut des Imps und zum Todesclip von Imp, Brecher und Hexer treten im Kontrolllauf mit der Originalspur ebenso auf.

## 21. Dezember 2026, Tod des Brechers aus B2

Mit `PLATTENBRUCH = false` stimmen bei Seed 168406 und 60 Bildern/s die Knochenorte in sechs Spielabläufen und 43 von 44 Kopfmodusfällen mit B2 überein. Im Taumeln übernimmt der Brecher die Armhaltung aus F2. Beim Folgehieb erfolgt der tödliche Treffer in Bild 607, der Zerfall in 617–621 und das Entfernen in 624 (0,283 s nach dem Treffer). In den sechs Spielabläufen bleibt der tiefste Punkt ab dem Treffer mindestens 1,07 mm über dem Boden.

Beim Vergleich mit dem Plattenbruch sind Kampfprotokolle und Heldenposen in sieben Abläufen identisch. Nur beim Tod direkt nach dem Bodenschlag in Bild 240 verändert sich auch die Stützpose des Brechers. Die unabhängige Sichtprüfung bestätigt B2. Alle 74 Skripte, der Projektstart über 300 Bilder und 699 Kampfprüfungen bestanden.

## 21. Dezember 2026, Dämoneneffekte im Hölleneinsatz

Bei Seed 168406 und 60 Bildern/s stimmen in 6.032 Bildern alle 11.429 vergleichbaren Figurenzustände bei Position, Lebenspunkten, Kampfzeit, Trefferprüfung und Zufall mit dem Ausgangsstand überein. Beim Raumwechsel entfallen 28 Einträge bereits toter Gegner. G12 behält vor und nach dem Bodenschlag dieselben Knochenposen. Die Tonspur der fünf Zauberabläufe ist bytegleich. Für die Vorlage ist beim Brecher `PLATTENBRUCH = true` aktiv.

Beide Bodenschläge treffen in Bild 101, der Strahl in Bild 121. Bei 16 gleichzeitigen Todesfällen in Bild 145 sind ab Bild 225 keine Reste sichtbar. Auf der RX 5500 XT bei 1600 × 900 lag die mittlere GPU-Zeit der Gefechtsaufnahme bei 9,41 ms pro Bild gegenüber 10,24 ms zuvor. Ohne Aufnahme im bildgleichen Abschnitt mit 16 Gegnern betrug die Bildzeit im Median 11,19 ms und im 95. Perzentil 17,28 ms.

74 Skripte, 300 Bilder Projektstart, 699 Kampfprüfungen, 325 für die Hölle, 74 für die Verteidigung und 139 für das Spiel bestanden. Die Kurzsimulation mit 200 Welten verfehlt zwei Strategieziele. Gemischt überlebt 15 % länger als Verteidigen, der größte Abstand beträgt 25 %. Die Zielwerte liegen bei 20 % und 30 %.

## 21. Dezember 2026, Plattenbruch des Brechers im Spiel

Bei 60 Bildern/s und Seed 168406 stimmen in sieben Abläufen die Posen und Kampfprotokolle mit dem gewählten Plattenbruch überein. Nach dem Bodenschlag in Bild 237 bleiben die Fäuste von Bild 239 bis 256 fest am Boden. Beim Tod in Bild 240 versetzt sich das rechte Knie um rund 31 cm, verdeckt in beiden Ansichten.

Beim Folgehieb beginnt der Tod in Bild 607. Ab Bild 617 lösen sich die Platten. Die Figur verschwindet in Bild 624, die Glut klingt weiter aus. In allen sieben Abläufen ist 86 Bilder nach dem tödlichen Treffer keine Effektspur mehr aktiv. Die unabhängigen Prüfungen bestätigen Stützpose, Zerfall und Übergänge.

Alle 74 Skripte und der Projektstart über 300 Bilder sind fehlerfrei. Bestanden sind 699 Kampfprüfungen, 325 Prüfungen für den Hölleneinsatz und 74 für die Verteidigung.

## 22. Dezember 2026, Kampfeffekte der vier Dämonen

Bei 60 Bildern/s und Seed 168406 stimmen in 12.429 Figurenzuständen die Posen, Treffer, Lebenspunkte und Kampfzeiten mit dem Ausgangsstand überein. Alle vier Tonspuren sind bytegleich. In Bild 101 trifft der Bodenschlag an der Grenze für 28 bzw. 42 Schaden, unmittelbar außerhalb für 0. Nach 16 gleichzeitigen Todesfällen in Bild 145 ist in Bild 225 keine abgelöste Spur mehr aktiv.

Die unabhängige Prüfung bestätigt acht überarbeitete Effekte, 22 Übergänge und den Eintritt in den nächsten Kampfraum. Beim sofortigen Ritualstart bleibt der Fund lesbar. Die lange Meldung bleibt bei 1280 × 720, 1280 × 960, 1600 × 900 und 1920 × 1080 einzeilig.

82 Skripte, 300 Bilder der Hauptszene und alle 1.237 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene sind bestanden.

Mit 1600 × 900 auf der Radeon RX 5500 XT ohne Filmaufnahme lagen die Bildzeiten bei vier Dämonen im Median bei 6,34 ms und im 95. Perzentil bei 12,75 ms (1.080 Bilder). Bei 16 Dämonen waren es 8,25 und 23,59 ms (705 Bilder). Die Abläufe umfassten Angriffe, gleichzeitigen Tod und Ausklang.

## 22. Dezember 2026, Bildrate mit 16 Dämonen

Beim Laden fordert das Spiel die Shader für die Kampfeffekte beim Renderer an. Die Dämonen verwenden ihre vorhandenen Treffermaterialien und behalten zwei Speicher für die letzten Posen. Im direkten Vergleich entfällt eine durchsichtige Farbschicht auf allen 16 Dämonen. Die Zahl der gezeichneten Dreiecke pro Bild sinkt im Median von 6,58 auf 3,80 Millionen.

Im Vergleich bei 60 Bildern/s stimmen alle 4.464 Einträge zu Knochenposen, Positionen, Treffern, Lebenspunkten, Kampfzeiten und Zufall überein. Beide Tonspuren sind bytegleich. Nach dem gemeinsamen Tod in Bild 262 ist in Bild 360 keine Effektspur mehr aktiv.

Die unabhängige Sichtprüfung fand keine sichtbare Verschlechterung. Die 84 geprüften Skripte und der Projektstart über 300 Bilder waren fehlerfrei. Alle 1.237 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene sind bestanden.

Im Hölleneinsatz mit Seed 168406 kämpfen je vier Imps, Brecher, Hexer und Glutwächter. Die Angriffslimits bleiben aktiv. Nur das Messskript erhöht die Lebenspunkte, damit alle 16 Dämonen bis zum Ende kämpfen. Die Messung umfasst je 21 Sekunden ab Kampfbeginn, ohne Raumaufbau und anschließenden Zerfall.

Godot 4.7.2, Forward+, 1600 × 900, vierfaches MSAA, Ryzen 7 2700X, Radeon RX 5500 XT. VSync und Videoaufnahme waren aus.

| Held | Bilder | FPS im Mittel | Wenigste Bilder in einer Sekunde | Bildzeit 95. Perzentil | Längstes Bild |
| --- | ---: | ---: | ---: | ---: | ---: |
| Blockt, weicht aus und greift an | 2.913 | 138,8 | 128 | 11,50 ms | 14,54 ms |
| Verteidigt sich nicht | 2.890 | 137,6 | 122 | 11,64 ms | 53,34 ms |

Jedes gleitende Sekundenfenster lag über 60 FPS. Beim aktiven Helden blieben alle Bilder unter 16,67 ms. Im zweiten Durchgang lagen zwei der 2.890 Bilder darüber (46,15 und 53,34 ms). Zu dieser Zeit lief ein weiterer Godot-Prozess. Bei mehreren parallelen Godot-Aufnahmen kann die Bildrate unter 60 FPS fallen.

## 22. Dezember 2026, Körperanimationen der Dämonen

Die drei lokalen Bibliotheken liefern acht Bewegungen und drei Bezugshaltungen. Beim erneuten Erzeugen stimmen alle 583 Spuren und 31.429 Schlüsselbilder einschließlich Zeiten und Werten überein.

Im Hölleneinsatz mit Seed 168406 und 60 Bildern/s beginnen beide Warnungen in Bild 96. Bodenkontakt, Druckwelle, Klang und Schaden fallen in Bild 162 zusammen. Beim Brecher liegen die Fäuste 2 und 1 mm über dem Boden, beim Glutwächter die Klauen 1 und 0 mm. Das Becken federt noch 84 bzw. 83 mm nach. Der Held verliert 28 bzw. 42 Leben. Beim Übergang in den Fall G12 bleiben beide Klauen im Stütz.

Bei Angriffsbeginn in Bild 30 trifft der Glutwächter in Bild 61 und der Hexer in Bild 55. Am Rand der Reichweite kommt die Klaue der Heldenmitte auf 192 bzw. 204 mm nahe, bei 1.530 bzw. 1.222 mm Höhe. Beim seitlichen Ausweichen bleibt der Schaden aus. An beiden Übergängen der vier Sekunden langen Standclips liegen die Sohlen 1 mm über dem Boden. In 571 Bildern liegt die Feuerkugel weniger als 0,001 mm vom Sollpunkt 20 cm vor der linken Hand entfernt.

Beim seitlichen Gegentreffer vier Bilder nach dem Bodenschlag stützt sich der Brecher weiter auf beide Fäuste. Beim blockierten Nachsetzen des Glutwächters bleibt die rechte Sohle von Bild 399 bis 431 am selben Ort. Der linke Fuß hebt bis zu 130 mm ab. Beim Brecher reichen Teile des rechten Fußes im bisherigen Stand bis 42 mm und beim schweren Taumeln kurz bis 72 mm unter den Boden.

Alle acht Bewegungen erhielten einzeln das unabhängige Urteil **VORLAGE**, ebenso das Zusammenspiel in 23 ungeschnittenen Szenen. Im Kartenraum (1, 8) kämpften sieben Imps und je ein Brecher, Glutwächter und Hexer gegen den Helden. Der Brecher traf in Bild 329 und hielt beim Gegentreffer in Bild 336 beide Fäuste auf 2 und 1 mm Bodenabstand. Der Glutwächter schlug in Bild 395 auf. Alle Treffer in diesem Raum ergaben sich aus dem Kampf.

84 Skripte, Projektstart über 300 Bilder, acht Importe und 1.237 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene bestanden.

## 22. Dezember 2026, Todesanimation des Imps im Spiel

Bei Seed 168406 und 60 Bildern/s stimmen alle 2.639 Einzelbilder und die Bewegungs- und Kampfprotokolle der 45 Abläufe mit der abgenommenen I3 überein. Die unabhängige Sichtprüfung bestätigt den Einbau.

Beim Seitentreffer in Bild 47 setzt die erste Klaue in Bild 53 auf, die zweite in Bild 58. Im Sprung trägt der Schwung das Becken weiter. Die Füße landen in Bild 86 und 89, die Klauen in Bild 88 und 91. Der tiefste Punkt des Imps bleibt während des sichtbaren Falls in allen Abläufen mindestens 0,77 mm über dem Boden.

Beim Hieb treffen Klaue und Trefferprüfung in Bild 54 nach 0,300 s zusammen (Soll 0,300 s, 6 Schaden). Auf den tödlichen Treffer in Bild 55 folgen die ersten Glutkanten in Bild 60, die abgelösten Partikel in Bild 65 und die Entfernung in Bild 72. Beim Sprung aus 4,48 m trifft der Imp in Bild 89, 0,217 s nach dem Absprung, für 10 Schaden.

84 Skripte, Projektstart über 300 Bilder und 699 Kampfprüfungen bestanden.

## 22. Dezember 2026, Bodenkontakt des Brechers und Wenden des Hexers

Der Inhaber hat den Bodenkontakt des Brechers und beide Richtungswechsel des Hexers abgenommen.

Im Hölleneinsatz mit Seed 168406 und 60 Bildern/s erhielten beide Bewegungen unabhängig das Urteil **VORLAGE**. Trefferzeiten, Schaden und Klangereignisse blieben gleich.

Beim Brecher lag der tiefste Sohlenpunkt in acht Abläufen mit 2.597 Posen jeweils 0,59 bis 1,55 mm über dem Boden. Beim Taumeln nach dem Bodenschlag lag die rechte Sohle in Bild 122 zuvor 72,3 mm unter dem Boden und jetzt 1,2 mm darüber. Beim Abbremsen bewegten sich 14 Punkte am rechten Vorfuß von Bild 102 bis zur Landung links in Bild 107 horizontal um weniger als 0,01 mm. Der Hieb traf in Bild 128. Im Kampf mit allen vier Dämonenarten stützten beide Fäuste den Brecher beim Einschlag in Bild 329 und beim Gegentreffer in Bild 336 mit 2 und 1 mm Bodenabstand.

Beim Hexer wuchs der Abstand des linken Fußes zum rechten Bein in der Linkswende in Bild 115 von 2,8 auf 95,4 mm und in der Rechtswende in Bild 110 von 2,2 auf 96,2 mm. Nach dem verfehlten Hieb in Bild 78 begann der Zauber jeweils in Bild 162. In 206 gemessenen Posen der beiden Abläufe lag die Feuerkugel weniger als 0,001 mm vom Sollpunkt 20 cm vor der linken Hand entfernt.

84 Skripte, Projektstart über 300 Bilder, acht Importe und 1.237 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene bestanden.

## 22. Dezember 2026, Todesanimation des Hexers im Spiel

Bei Seed 168406 und 60 Bildern/s stimmen 2.691 Einzelbilder und 92 Messdateien aus 46 Abläufen bytegenau mit der abgenommenen H2 überein. Die unabhängige Sichtprüfung bestätigt den Einbau.

Der Schwerttreffer in Bild 23 leitet den Fall ein. In Bild 30 beginnt der Seelenstrom, in Bild 40 verschwindet die Figur. Seitentreffer in Bild 111 brechen den Zauber ohne Schaden ab. Der ungestörte Strahl trifft in Bild 122 nach 2,017 s (Soll 2,000 s, 18 Schaden). Im Nahkampf und am Reichweitenrand trifft der Hieb in Bild 61 nach 0,417 s (Soll 0,400 s, 4 Schaden).

Die Sohlen bleiben während des Falls mindestens 1,1 mm über dem Boden. Beim weiten Anlaufschritt reicht eine Gewandspitze im Zerfall kurz bis 25 mm unter den Boden. In Bild 27 ist der Saum bereits aufgelöst.

84 Skripte, Projektstart über 300 Bilder und 1.237 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene bestanden.

## 22. Dezember 2026, Höllenräume

Boden, Wände, Säulen, Feuer, Tore, Schilder, Raumwechsel, Licht, Nebel und Dekoration der Höllenräume sind neu gestaltet (`spiel/raeume/`). Sechs Bauarten in je zwei Ausführungen ergeben sich aus dem Seed der Karte. Tiefe 2 und 3 sind in Licht, Farbe und Nebel vorbereitet, aber noch nicht spielbar.

Bei Seed 21808711 und 60 Bildern/s stimmen in sechs Abläufen mit 4.444 Bildern Heldenort, Leben, Gegner, Torzustand, Kollisionsebene und Zufallszustand Bild für Bild mit dem Ausgangsstand überein.

Alle 13 Bereiche und das Zusammenspiel erhielten unabhängig das Urteil **VORLAGE**. Die Abnahme durch den Inhaber steht aus.

| Messung, 1600 × 900, Radeon RX 5500 XT | vorher | neu |
|---|---|---|
| GPU-Zeit bei 16 Gegnern, Median aus vier Läufen | 4,86 bis 7,25 ms | 7,04 bis 7,98 ms |
| Bildzeit bei 16 Gegnern, Median aus vier Läufen | 5,8 bis 16,9 ms | 14,0 bis 17,6 ms |
| Zeichenaufrufe bei 16 Gegnern | 363 | bis 633 |
| Dreiecke bei 16 Gegnern | 3,57 Mio. | 3,98 Mio. |
| Bild des Raumwechsels, Median aus 24 Wechseln | 19,2 ms | 33,4 ms |

Andere Programme belasteten den Rechner während der Messung unterschiedlich stark. Beide ruhigen Momente fielen auf den alten Stand. Eine Vergleichsmessung ohne Fremdlast steht deshalb aus. Vier Einsätze nacheinander belegen jeweils 236 Knoten und 529 MB Grafikspeicher.

Das erste Erzeugen je Einsatz dauert beim Brecher 492 ms, beim Glutwächter 177 ms und beim Hexer 86 ms, danach 5 bis 37 ms. Das gilt vor und nach der Umgestaltung.

84 Skripte, Projektstart über 300 Bilder in drei Szenen und 1.818 Prüfungen für Kampf, Hölleneinsatz, Verteidigung, Strategie und Hauptszene bestanden. Mit der neuen Anzeige (`spiel/hud/`) bestanden 101 Skripte und die 325 Prüfungen des Hölleneinsatzes.

## 22. Dezember 2026, Gewandsaum des Hexers im Spiel

Die eingebaute H4 stimmt bei Seed 168406 und 60 Bildern/s in 93 Abläufen mit der abgenommenen Fassung überein. Alle 2.827 Bilder aus 29 Aufnahmen, 215 Messdateien und der Spielclip mit 1.021 Bildern sind bytegleich. Die unabhängige Sichtprüfung bestätigt den Einbau.

Der geringste berechnete Bodenabstand beträgt am Gewand 4,18 mm und an den Sohlen 1,13 mm. Im vollen Lauf, 133 ms nach dem Treffer, sinkt der stärkste Knick entlang der vier gemessenen Netzkanten von 55,9° in H3 auf 27,5° in H4. Im weiten Schritt bleiben am tiefsten Punkt 5,16 mm Abstand. Die Körperposen und Kampfdaten stimmen in 4.969 Simulationsbildern mit H2 überein.

Der Hieb trifft nah und am Reichweitenrand in Bild 61 nach 0,417 s (Soll 0,400 s, 4 Schaden). Der Treffer in Bild 111 bricht den Zauber ohne Schaden ab. Ohne Unterbrechung trifft der Strahl in Bild 122 nach 2,017 s (Soll 2,000 s, 18 Schaden). Nach dem Schwerttreffer in Bild 23 beginnt der Seelenstrom in Bild 30 und die Figur verschwindet in Bild 40.

101 Skripte, Projektstart über 300 Bilder und 1.237 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene bestanden. Die Vulkan-Meldungen zur Fensterausgabe beeinträchtigten die direkt aus Godot aufgenommenen Bilder nicht.

## 22. Dezember 2026, Ruckler beim ersten Dämon einer Art

Hölleneinsatz und Verteidigungseinsatz bauen beim Start je Dämonenart, die bei ihnen vorkommt, einen Gegner auf und verwerfen ihn (`_bereite_gegner_vor()` in `spiel/einsatz.gd`). Das erste Erzeugen im Kampf dauert damit so lange wie das zweite.

Hölleneinsatz:

| Erzeugen in ms, Median (Spanne), 1600 × 900, Radeon RX 5500 XT | vorher, erstes | vorher, zweites | neu, erstes | neu, zweites |
|---|---|---|---|---|
| Brecher | 377 (284 bis 516) | 37 (23 bis 44) | 5 (3 bis 7) | 5 (4 bis 7) |
| Glutwächter | 137 (107 bis 201) | 4 (2 bis 5) | 4 (2 bis 6) | 4 (2 bis 5) |
| Hexer | 118 (84 bis 197) | 4 (3 bis 7) | 4 (3 bis 6) | 5 (4 bis 6) |

Vorher sechs Einsätze, neu vier. Das ganze Bild mit dem ersten Dämon einer Art dauert neu 9 bis 20 ms, vorher 102 bis 538 ms.

Die Zeit ging beim Brecher und Glutwächter vor allem ins Laden des Modells, beim Brecher und Hexer dazu ins einmalige Einlesen der Sohlen aus dem Netz (38 bis 63 ms) und beim Hexer in die Shader seiner Effekte. Zwei dieser Shader verwirft Godot, sobald das letzte Material ihrer Bauart frei wird. Der Einsatz hält deshalb je ein solches Material.

Der Start des Einsatzes dauert im Median 2,96 s statt 2,23 s (je acht Starts, abwechselnd im selben Prozess, 2,28 bis 3,31 s gegen 1,61 bis 2,50 s). Der erste Start nach dem Programmstart braucht länger, vorher 3,7 bis 4,8 s, neu 3,3 bis 6,2 s. Andere Programme lasteten den Rechner während aller Messungen stark aus, ohne Fremdlast sind die Zeiten kürzer.

Verteidigungseinsatz, dort kommt auch der erste Imp erst mit der ersten Welle:

| Erzeugen in ms, Median (Spanne) aus je drei Einsätzen | vorher, erstes | vorher, zweites | neu, erstes | neu, zweites |
|---|---|---|---|---|
| Imp | 338 (320 bis 393) | 7 (6 bis 7) | 3 (2 bis 4) | 4 (2 bis 4) |
| Brecher | 618 (560 bis 618) | 9 (6 bis 10) | 9 (6 bis 9) | 6 (5 bis 6) |
| Hexer | 81 (58 bis 146) | 7 (5 bis 8) | 5 (5 bis 6) | 4 (4 bis 7) |

Das ganze Bild mit dem ersten Dämon einer Art dauert dort neu 9 bis 21 ms, vorher 76 bis 658 ms. Der Start dauert im Median 3,30 s statt 2,48 s (je vier Starts, 3,23 bis 3,60 s gegen 2,43 bis 2,55 s).

Der Zufallszustand ist in beiden Einsätzen vor und nach der Vorbereitung gleich. 109 Skripte, Projektstart über 300 Bilder in drei Szenen und 1.237 Prüfungen für Kampf-Probe, Hölleneinsatz, Verteidigung und Hauptszene bestanden. Die Tests liefen in Teilen nebeneinander.

## 22. Dezember 2026, Funde, Befreiungen und Rückkehr-Ritual

Energie, Erz, Ausrüstung, Befreiungen, Ritualkreis und die Rückkehr in die Thronhalle sind neu gestaltet (`spiel/funde/`). Alle 14 Bereiche und das Zusammenspiel erhielten unabhängig das Urteil **VORLAGE**, der Inhaber hat sie abgenommen.

| Bildzeit im Median, 1600 × 900, Radeon RX 5500 XT | vorher | neu |
|---|---|---|
| Ritual mit Funden und Befreiten | 5,7 ms | 6,9 ms |
| Alle Funde und Befreiungen zugleich | 5,3 ms | 8,0 bis 8,9 ms |

Andere Programme belasteten den Rechner unterschiedlich stark, unter hoher Last waren es bis zu 16,8 ms.

Beim ersten Bruch der Offiziersketten stockte das Bild 50 bis 54 ms, jetzt sind es 7 bis 12 ms (je drei Läufe mit leerem Shader-Speicher). Das Material der gefrorenen Ketten entsteht dafür schon beim Betreten des Raums.

Rund 1,7 s nach dem Start eines Einsatzes stockt das Bild einmal für 20 bis 40 ms, schon vor der Umgestaltung und unabhängig von Räumung und Funden. Die Ursache ist nicht untersucht.

109 Skripte, Projektstart über 300 Bilder und 1.237 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene bestanden.

## 22. Dezember 2026, Bildrate mit 32 Dämonen

Die Dämonen prüfen ihre Abstände innerhalb benachbarter Streifen. Vier Godot-Arbeitsthreads berechnen die Skelettposen parallel. Sohlenpunkte, Materialien und freie Partikelpuffer werden wiederverwendet. Das Splittermaterial des Brechers wird beim Start vorbereitet.

Im Hölleneinsatz mit Seed 168406 kämpfen je acht Imps, Brecher, Hexer und Glutwächter mit erhöhten Lebenspunkten und ohne Verstärkung. Nur im ersten Szenario hebt das Messskript das Angriffslimit auf. Godot 4.7.2, Forward+ mit Vulkan, 1600 × 900, vierfaches MSAA, Ryzen 7 2700X, Radeon RX 5500 XT. VSync und Aufnahme waren aus.

| Ablauf mit 32 Dämonen | Kampf in s | FPS im Mittel | Minimum in 1 s | Minimum in 1 s einschließlich Zerfall |
| --- | ---: | ---: | ---: | ---: |
| 24 Nahkämpfer und acht Hexer starten gleichzeitig | 22,04 | 91,4 | 84 | 79 |
| Blocken, Ausweichen und Gegenangriffe | 23,06 | 88,7 | 77 | 73 |
| Längerer Kampf mit denselben Manövern | 61,94 | 88,9 | 80 | 76 |
| Verfolgung | 15,30 | 88,7 | 80 | 66 |
| Rundumschläge | 14,50 | 83,1 | 65 | 65 |
| Held ohne Gegenwehr | 15,41 | 87,6 | 78 | 72 |

Die sechs Läufe mit geringer Last erreichten in jeder gleitenden Sekunde mindestens 60 Bilder. Die CPU-Stichproben lagen bei höchstens 35 % Gesamtlast, ohne weitere größere Godot- oder ffmpeg-Prozesse. Bei Rundumschlägen sank die Rate über eine halbe Sekunde auf 52 FPS. Das längste Bild dauerte im Kampf 37,09 ms, beim Zerfall 41,89 ms. Unter höherer Last unterschritten neun von 20 weiteren Läufen während des Kampfs die 60 FPS.

Im Bildvergleich bei festem Zeitschritt sind alle 9.504 Kampfzustände und beide Tonspuren bytegleich. 426 von 452 Bildern stimmen pixelgenau überein. In 26 Bildern weichen einzelne Funken beim Zerfall ab. Die unabhängige Sichtprüfung fand keinen Qualitätsverlust.

110 Skripte, Projektstart über 300 Bilder und 1.250 Prüfungen für Kampf, Hölleneinsatz, Verteidigung und Hauptszene bestanden.
