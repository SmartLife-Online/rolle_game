# Herkunft und Lizenz der Assets

Jede Datei in `assets/` steht hier mit Quelle und Lizenz, bevor sie im Spiel verwendet wird. Die Dateien selbst stehen nicht im Git (siehe `.gitignore`), diese Liste schon.

| Datei | Quelle | Lizenz | Notiz |
|---|---|---|---|
| `assets/geraeusche/knifeSlice.ogg` | Kenney, Paket „RPG Audio“, https://kenney.nl/assets/rpg-audio | CC0 1.0 | Schlag der Kampf-Probe. Geladen am 7. Dezember 2026. |
| `assets/geraeusche/impactPunch_medium_000.ogg` | Kenney, Paket „Impact Sounds“ 1.0, https://kenney.nl/assets/impact-sounds | CC0 1.0 | Treffer der Kampf-Probe. Geladen am 7. Dezember 2026. |
| `assets/geraeusche/impactPunch_heavy_000.ogg` | Kenney, Paket „Impact Sounds“ 1.0, https://kenney.nl/assets/impact-sounds | CC0 1.0 | Schwerer Treffer der Kampf-Probe. Geladen am 7. Dezember 2026. |
| `assets/geraeusche/dropLeather.ogg` | Kenney, Paket „RPG Audio“, https://kenney.nl/assets/rpg-audio | CC0 1.0 | Ausweichen der Kampf-Probe. Geladen am 7. Dezember 2026. |
| `assets/geraeusche/lowFrequency_explosion_001.ogg` | Kenney, Paket „Sci-Fi Sounds“ 1.0, https://kenney.nl/assets/sci-fi-sounds | CC0 1.0 | Ankündigung der Kampf-Probe. Geladen am 7. Dezember 2026. |
| `assets/geraeusche/dark_magic_01.ogg` | qubodup, „3 dark magic spells“, https://opengameart.org/content/3-dark-magic-spells | CC0 1.0 | Früheres Wirken des Zaubers (T52). Gewandelt aus `fout-01.flac` mit ffmpeg (libvorbis, Qualität 6), weil Godot kein FLAC lädt. Geladen am 11. Dezember 2026. |
| `assets/geraeusche/spell_02.ogg` | rubberduck, „80 CC0 RPG SFX“, https://opengameart.org/content/80-cc0-rpg-sfx | CC0 1.0 | Frühere Entladung (T52), Kopie aus dem Paketordner. Geladen am 11. Dezember 2026. |
| `assets/geraeusche/dark_magic_02.ogg` | qubodup, „3 dark magic spells“, https://opengameart.org/content/3-dark-magic-spells | CC0 1.0 | Früherer Zauberabbruch (T52). Gewandelt aus `fout-02.flac` wie oben. Geladen am 11. Dezember 2026. |
| `assets/geraeusche/zauber_auswahl/rubberduck_80-cc0-rpg-sfx/` | rubberduck, „80 CC0 RPG SFX“, https://opengameart.org/content/80-cc0-rpg-sfx | CC0 1.0 | Das ganze Paket, unverändert, zum Anhören und Auswählen der Klänge des Zaubers (T52). Godot importiert `zauber_auswahl/` nicht (`.gdignore`). Geladen am 11. Dezember 2026. |
| `assets/geraeusche/zauber_auswahl/jaggedstone_magic-spell-sfx/` | JaggedStone, „Magic Spell SFX“, https://opengameart.org/content/magic-spell-sfx | CC0 1.0 | Alle sieben Dateien, unverändert, zum Anhören und Auswählen (T52). Geladen am 11. Dezember 2026. |
| `assets/geraeusche/zauber_auswahl/qubodup_3-dark-magic-spells/` | qubodup, „3 dark magic spells“, https://opengameart.org/content/3-dark-magic-spells | CC0 1.0 | Die drei FLAC-Dateien `fout-01.flac` bis `fout-03.flac`, unverändert, zum Anhören und Auswählen (T52). Geladen am 11. Dezember 2026. |
| `assets/geraeusche/zauber_auswahl/qubodup_3-dark-magic-spells/dark_magic_01.ogg` | qubodup, „3 dark magic spells“, https://opengameart.org/content/3-dark-magic-spells | CC0 1.0 | Gewandelt aus `fout-01.flac` mit ffmpeg (libvorbis, Qualität 6), zum Anhören und Auswählen (T52). |
| `assets/geraeusche/zauber_auswahl/qubodup_3-dark-magic-spells/dark_magic_02.ogg` | qubodup, „3 dark magic spells“, https://opengameart.org/content/3-dark-magic-spells | CC0 1.0 | Gewandelt aus `fout-02.flac` mit ffmpeg (libvorbis, Qualität 6), zum Anhören und Auswählen (T52). |
| `assets/geraeusche/zauber_auswahl/qubodup_3-dark-magic-spells/dark_magic_03.ogg` | qubodup, „3 dark magic spells“, https://opengameart.org/content/3-dark-magic-spells | CC0 1.0 | Gewandelt aus `fout-03.flac` mit ffmpeg (libvorbis, Qualität 6), zum Anhören und Auswählen (T52). |

### Geräusche des Hexers (T72)

Alle Dateien liegen in `assets/geraeusche/hexer/`. Eigene Synthese von Kehlstimmen, Männerchor, Glocken, Luft, Resonanzen und Hall, gemischt mit Ausschnitten aus rubberducks [80 CC0 RPG SFX](https://opengameart.org/content/80-cc0-rpg-sfx) aus der Tabelle oben. Die Quellnamen lassen die Endung `.ogg` weg. Lokal am 11. Dezember 2026 mit Python, NumPy und FFmpeg berechnet, ohne externen Generator. Das lokale Skript `assets/geraeusche/zauber_auswahl/hexer_werkstatt/hexer.py` schreibt die neun Mischungen in seinen Unterordner `ausgabe/`.

| Datei | Verwendung | Aufnahmen von rubberduck | Lizenz der Aufnahmen |
|---|---|---|---|
| `wirken1.wav` | Beschwörung 1 | `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_03` | CC0 1.0 |
| `wirken2.wav` | Beschwörung 2 | `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_03` | CC0 1.0 |
| `wirken3.wav` | Beschwörung 3 | `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_03` | CC0 1.0 |
| `entladen.wav` | Entladung | `spell_fire_06`, `stones_04`, `spell_fire_07`, `chain_03`, `creature_monster_03`, `spell_fire_03`, `creature_roar_03` | CC0 1.0 |
| `abprall.wav` | Einschlag in Stein | `item_stone_01`, `stones_04`, `stones_02`, `stones_03`, `item_stone_03`, `item_stone_02` | CC0 1.0 |
| `abbruch.wav` | Zauberabbruch | `creature_misc_03`, `chain_01`, `spell_fire_07`, `creature_slime_02`, `stones_04`, `spell_fire_01`, `item_gem_03` | CC0 1.0 |
| `hieb.wav` | Hieb | `spell_fire_07`, `blade_03`, `creature_monster_04` | CC0 1.0 |
| `schmerz.wav` | Schmerzlaut | `creature_hurt_02`, `creature_hurt_01` | CC0 1.0 |
| `tod.wav` | Tod | `creature_hurt_01`, `creature_roar_03`, `creature_die_01`, `spell_fire_05`, `chain_03` | CC0 1.0 |

Lokale Hörproben in `assets/geraeusche/zauber_auswahl/`, aufgenommen mit Godot 4.7.2 am 11. Dezember 2026.

| Datei | Mischung | Lizenz der Aufnahmen |
|---|---|---|
| `hexer_hoerprobe.wav` | Alle neun Hexer-Klänge oben mit Kenneys `knifeSlice`, `impactPunch_medium_000` und `impactPunch_heavy_000` | CC0 1.0 |
| `hexer_vergleich.wav` | Zweite und aktuelle Mischung von `wirken1` und `entladen`, beide mit `impactPunch_heavy_000`. Lautheit mit FFmpeg angeglichen. | CC0 1.0 |

Die erste Mischung liegt in `assets/geraeusche/zauber_auswahl/hexer_werkstatt/erste_mischung/`. Sie nutzt dieselbe eigene Synthesetechnik und die folgenden Quellen. Das zugehörige Skript ist `hexer_v1.py` im übergeordneten Ordner.

| Datei | Mischung | Lizenz der Aufnahmen |
|---|---|---|
| `wirken1.wav` | rubberduck, `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_01` | CC0 1.0 |
| `wirken2.wav` | rubberduck, `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_01` | CC0 1.0 |
| `wirken3.wav` | rubberduck, `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_01` | CC0 1.0 |
| `entladen.wav` | rubberduck, `spell_fire_06`, `creature_slime_04`, `spell_fire_07`, `chain_03`, `creature_monster_03` | CC0 1.0 |
| `hexer_hoerprobe.wav` | Erste Mischung, die fünf unveränderten Hexer-Klänge und Kenneys `knifeSlice`, `impactPunch_medium_000`, `impactPunch_heavy_000` | CC0 1.0 |
| `hexer_vergleich.wav` | `dark_magic_01` und `spell_02` aus T52, danach `wirken1` und `entladen` der ersten Mischung, beide mit `impactPunch_heavy_000` | CC0 1.0 |

Die zweite Mischung liegt in `assets/geraeusche/zauber_auswahl/hexer_werkstatt/zweite_mischung/`. Das Skript `hexer_v2.py` liegt im übergeordneten Ordner. Der Abprall ist unverändert.

| Datei | Mischung | Lizenz der Aufnahmen |
|---|---|---|
| `wirken1.wav` | rubberduck, `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_03` | CC0 1.0 |
| `wirken2.wav` | rubberduck, `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_03` | CC0 1.0 |
| `wirken3.wav` | rubberduck, `spell_fire_07`, `chain_02`, `creature_monster_04`, `spell_fire_03`, `chain_03` | CC0 1.0 |
| `entladen.wav` | rubberduck, `spell_fire_06`, `stones_04`, `spell_fire_07`, `chain_03`, `creature_monster_03`, `spell_fire_03` | CC0 1.0 |
| `abbruch.wav` | rubberduck, `creature_misc_03`, `chain_01`, `spell_fire_07`, `creature_slime_02`, `stones_04`, `spell_fire_01`, `item_gem_03` | CC0 1.0 |
| `hieb.wav` | rubberduck, `spell_fire_07`, `blade_03`, `creature_monster_04` | CC0 1.0 |
| `schmerz.wav` | rubberduck, `creature_hurt_02`, `creature_hurt_01` | CC0 1.0 |
| `tod.wav` | rubberduck, `creature_hurt_01`, `creature_roar_03`, `creature_die_01`, `spell_fire_05`, `chain_03` | CC0 1.0 |
| `hexer_hoerprobe.wav` | Zweite Mischung mit Abprall und Kenneys `knifeSlice`, `impactPunch_medium_000` und `impactPunch_heavy_000` | CC0 1.0 |
| `hexer_vergleich.wav` | Erste und zweite Mischung von `wirken1` und `entladen` mit Kenneys `impactPunch_heavy_000` | CC0 1.0 |

### Stand der Asset-Dateien

- Die Kampf-Probe nutzt die fünf Kenney-Geräusche und die neun Mischungen für den Hexer. Die drei alten Zauberklänge aus T52 bleiben zum Vergleich. Fehlt eine Datei, meldet die Probe den Pfad und spielt einen Platzhalter aus `kampf_probe/geraeusche.gd`.
- Die Kampf-Probe und beide Einsätze verwenden `held_nachhut.scn` (Abschnitt „Held nach der ersten Rückkehr“). Der Imp nutzt `imp_glut.scn` aus T77, der Brecher `brecher_tripo_p2.fbx`. Beide verwenden die Animationsbibliotheken aus dem Abschnitt „Pakete“ unten. Der Bodenschlag des Brechers stammt seit T20 aus Mixamo (Abschnitt „Animationen aus Mixamo“). Der Hexer ist seit T50 die Figur aus Tripo (`hexer_tripo_p2.fbx`), mit Clips aus denselben Bibliotheken. Die CC0-Figur `Superhero_Male_FullBody.gltf` aus T08 bleibt als Plan B. Fehlt eine Figur oder lässt sie sich nicht laden, meldet die Probe den Pfad, und diese Figur besteht aus Grundformen. Fehlt eine Animationsbibliothek, meldet die Probe sie. Beim Helden fehlen dann nur deren Clips, jeder mit eigener Meldung, ein Gegner ohne gültigen Clip besteht aus Grundformen.
- Boden, Wände und Säulen der Kampf-Probe zeigen seit T09 drei Teile des Bausatzes aus dem Abschnitt „Pakete“ unten: `floor_tile_large.gltf`, `wall.gltf` und `pillar.gltf`, unverändert. Fehlt ein Teil oder lässt es sich nicht laden, meldet die Probe den Pfad, und dieses Teil besteht aus der Grundform.

## Pakete

Ein Paket mit vielen Dateien steht hier mit einer Zeile für seinen Ordner. Die Zeile gilt für alle unveränderten Dateien darin, auch in Unterordnern. Im Ordner liegt die Lizenzdatei des Pakets. Eine Datei, die verändert, kopiert oder aus einer anderen Quelle ergänzt wird, bekommt eine eigene Zeile unter „Ergänzte Dateien“ (entschieden vom Inhaber am 7. Dezember 2026). Abgelegt sind nur die Formate, die Godot braucht (`.glb`, `.gltf` mit `.bin` und Texturen), dazu Lizenz- und Lesedateien und vier Bilder aus den Paketen: `Godot_Setup.png` in beiden Animationsordnern mit den Import-Einstellungen für Godot, `Preview.png` bei den Figuren und `contents.png` beim Bausatz als Übersicht. Die Kopien für Unity und Unreal (`.fbx`), `.obj` und `.blend` fehlen. Inhalt und Befunde stehen in `docs/technischer-test.md`.

| Ordner | Quelle | Lizenz | Fassung | Notiz |
|---|---|---|---|---|
| `assets/animationen/ual1_standard/` | Quaternius, „Universal Animation Library“, https://quaternius.com/packs/universalanimationlibrary.html, Download über https://quaternius.itch.io/universal-animation-library | CC0 1.0 (Paketseite und `License.txt`) | Standard, kostenlos, Datei `Universal Animation Library[Standard].zip` vom 16. Juni 2026 (Stand 3.0) | 43 Clips. Geladen am 7. Dezember 2026. |
| `assets/animationen/ual2_standard/` | Quaternius, „Universal Animation Library 2“, https://quaternius.com/packs/universalanimationlibrary2.html, Download über https://quaternius.itch.io/universal-animation-library-2 | CC0 1.0 (Paketseite und `License.txt`) | Standard, kostenlos, Datei `Universal Animation Library 2[Standard].zip` vom 16. Juni 2026 | 43 Clips und die Puppe `Mannequin_F.glb`. Geladen am 7. Dezember 2026. |
| `assets/figuren/universal_base_characters_standard/` | Quaternius, „Universal Base Characters“, https://quaternius.com/packs/universalbasecharacters.html, Download über https://quaternius.itch.io/universal-base-characters | CC0 1.0 (Paketseite und `License_Standard.txt`) | Standard, kostenlos, Datei `Universal Base Characters[Standard].zip` vom 16. Dezember 2025 | Zwei Figuren und acht Frisuren und Augenbrauen. Zwei Normal-Maps fehlen im Paket, sie sind als Kopien ergänzt (unten). Geladen am 7. Dezember 2026. |
| `assets/bausaetze/kaykit_dungeon_pack_1_1_free/` | Kay Lousberg, „KayKit Dungeon Pack“ (früher „Dungeon Remastered“), https://kaylousberg.itch.io/kaykit-dungeon-pack | CC0 1.0 (Seite und `License.txt`) | 1.1 Free, kostenlos, Datei `Free 1.1` vom 16. Juli 2026 | 211 Teile als glTF mit einer Textur. Geladen am 7. Dezember 2026. |

### Ergänzte Dateien

| Datei | Herkunft | Lizenz | Notiz |
|---|---|---|---|
| `assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/T_Eye_Normal_png.png` | Unveränderte Kopie von `T_Eye_Normal.png` im selben Ordner, Paket „Universal Base Characters“ | CC0 1.0, wie das Paket | Beide Figuren verweisen auf diesen Namen, das Paket liefert die Datei nicht mit. Seine Dateien `T_Hair_1_BaseColor_png.png` und `T_Hair_2_BaseColor_png.png` sind ebenfalls byteweise gleiche Kopien. Kopiert am 7. Dezember 2026 von der KI, entschieden vom Inhaber. |
| `assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/T_Hair_1_Normal_png.png` | Unveränderte Kopie von `T_Hair_1_Normal.png` im selben Ordner, Paket „Universal Base Characters“ | CC0 1.0, wie das Paket | `Superhero_Male_FullBody.gltf` verweist auf diesen Namen. Sonst wie die Zeile darüber. |

Neben der Figur und den Animationsdateien, die `werkzeuge/figuren_einrichten.gd` einrichtet, liegt je eine `<datei>.knochen.tres` mit der Knochenzuordnung. Das Skript erzeugt sie jederzeit neu, sie ist kein fremdes Asset.

Quaternius hat seit dem 28. August 2026 auch eine eigene Lizenz (QAL v1.0, kein CC0, verbietet die Weitergabe der Assets). Die drei Pakete oben stehen laut Paketseite und Lizenzdatei unter CC0. Bei jedem weiteren Paket von Quaternius die Lizenz einzeln prüfen.

## KI-erzeugte Dateien

Die Rechte an einer KI-erzeugten Datei hängen am Tarif am Tag der Erzeugung, und die Anbieter ändern ihre Bedingungen mehrmals im Jahr. In der Spalte „Notiz“ stehen deshalb zusätzlich:

- Werkzeug und Modellversion, etwa „Meshy 7.1“
- Tarif am Tag der Erzeugung, etwa „Pro“, und das Datum
- Auftragstext und verwendete Vorlagenbilder
- Adresse der Lizenzbedingungen und ihr Stand
- eigene Nacharbeit, etwa in Blender oder im Bildprogramm
- der Merker „KI-erzeugt“. Steam verlangt diese Angabe bei einer Veröffentlichung.

Versuche aus Gratis-Tarifen kommen nicht nach `assets/`. Ihre Rechte sind oft eingeschränkt: Die Ergebnisse sind etwa öffentlich, nur unter CC BY 4.0 nutzbar oder nicht kommerziell nutzbar. Der Hintergrund steht im Spielkonzept, Abschnitt 9.

### Figuren und Bewegungen aus Tripo

Erzeugt von der KI über den Tripo-Studio-MCP im Konto des Inhabers (Tickets T15, T16 und T50). Befunde stehen in `docs/technischer-test.md`. Für alle Zeilen gilt:

- Werkzeug: Tripo Studio. Modell aus mehreren Ansichten mit Smart Mesh P2.0 (`Nexus-v2.0-20260801`), Dreiecke, Grenze 10.000 Flächen, Textur 2K mit PBR. Skelett: Zweibeiner, Voreinstellung Mixamo (`v3.0-20260909`). Export: FBX mit eingebetteten Texturen, Ausrichtung `-y`.
- Tarif am Tag der Erzeugung: Tripo Pro, gebucht am 8. Dezember 2026. Alle Dateien sind am 8. Dezember 2026 nach der Buchung entstanden, der Hexer am 10. Dezember 2026 im selben, laufenden Tarif.
- Bedingungen: https://www.tripo3d.ai/terms, Stand 13. November 2026, gelesen am 8. Dezember 2026. Laut Abschnitt 5.2.2 gehören Ergebnisse aus einem bezahlten Tarif dem Nutzer, kommerzielle Nutzung ist erlaubt, und das gilt nach Kündigung oder Herabstufung weiter. Laut Abschnitt 5.3 nutzt Tripo Eingaben und Ergebnisse aus bezahlten Tarifen nicht zum Training. Laut Abschnitt 3.2 dürfen KI-Kennzeichen, Wasserzeichen und Metadaten nicht entfernt werden, und Tripo darf unsichtbare Wasserzeichen in exportierte Dateien einbetten. Am 10. Dezember 2026 trägt die Seite weiter den Stand 13. November 2026.
- Vorlagenbilder: die drei Ausschnitte vorne, Seite und hinten des genannten Charakterblatts, siehe „Zugeschnittene Ansichten der Charakterblätter“ unten.
- Eigene Nacharbeit: keine. Die Dateien liegen so in `assets/`, wie Tripo sie exportiert hat.
- KI-erzeugt.
- Godots Import legt die vier eingebetteten Texturen jeder Datei als `<name>_0.png` bis `<name>_3.png` daneben. Sie stammen aus der FBX-Datei und sind kein weiteres Asset.

| Datei | Vorlage oder Auftragstext | Notiz |
|---|---|---|
| `assets/figuren/held_tripo/held_tripo_p2.fbx` | Ausschnitte von `held_blatt1_s168406.png` | Held mit Skelett, ohne Clip. |
| `assets/figuren/kriecher_tripo/kriecher_tripo_p2.fbx` | Ausschnitte von `kriecher_probe5_s168406.png` | Kriecher mit Skelett, ohne Clip. Erzeugt in T15. |
| `assets/figuren/brecher_tripo/brecher_tripo_p2.fbx` | Ausschnitte von `brecher_blatt3_s168406.png` | Brecher mit Skelett, ohne Clip. Erzeugt in T15. |
| `assets/figuren/hexer_tripo/hexer_tripo_p2.fbx` | Ausschnitte von `hexer_blatt1_s168406.png` | Hexer mit Skelett, ohne Clip. Erzeugt am 10. Dezember 2026 in T50. |
| `assets/animationen/tripo_bewegungen/bodenschlag_brecher_tripo.fbx` | Drei Abschnitte, 1 s, 1,1 s und 1 s: „A heavy brute standing in place raises both fists high above his head, winding up for a slam.“ / „He holds both fists raised high above his head, tense and still, standing in place.“ / „He slams both fists down onto the ground in front of his body, standing in place.“ | Bewegung aus Text (`tripo_text_to_motion`), mit `tripo_retarget_model` auf das Skelett des Brechers übertragen. Die Datei enthält Netz und Skelett des Brechers und einen Clip. |
| `assets/animationen/tripo_bewegungen/sprungangriff_kriecher_tripo.fbx` | Zwei Abschnitte, je 1 s: „A lean predator crouches low in a tense ducked pose and holds it, standing in place, ready to pounce.“ / „He leaps forward out of the crouch and strikes with both clawed hands.“ | Wie die Zeile darüber, übertragen auf das Skelett des Kriechers. Die Datei enthält Netz und Skelett des Kriechers und einen Clip. |

### Held nach der ersten Rückkehr

Lokale Variante vom 11. Dezember 2026. Grundlage ist `held_tripo_p2.fbx` aus Tripo Pro mit der oben dokumentierten Lizenz. Montur und Material für den Abrieb sind eigene Modellarbeit mit KI-Unterstützung, Seed 168406. Keine weitere Generation bei Tripo oder Higgsfield. Die Standpose für GLB und Vorschauen stammt aus `Idle` von Quaternius (Universal Animation Library 1, CC0).

| Datei | Herkunft | Lizenz |
|---|---|---|
| `assets/figuren/held_nachhut/held_nachhut.scn` | Godot 4.7.2, Körper und Skelett aus `held_tripo_p2.fbx`, Montur als zweites Netz am selben Skelett. Nutzt die vorhandenen Texturen und Animationsbibliotheken des Projekts. | Tripo Pro und Eigenarbeit |
| `assets/figuren/held_nachhut/held_nachhut.glb` | Eigenständige Fassung mit Skelett, eingebetteten Texturen und Standpose, ohne Clips. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/held_nachhut/held_nachhut.png` | Blender 4.5, Render der GLB vor einem selbst modellierten Torbogen. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/held_nachhut/held_nachhut_ansichten.png` | Blender 4.5, Vorder-, Seiten- und Rückansicht der GLB. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/held_nachhut/held_nachhut_godot.png` | Godot 4.7.2, Szene in drei Posen aus `Idle`, `Jog_Fwd` und `Spell_Simple_Shoot` von Quaternius (Universal Animation Library 1). | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/held_nachhut/held_nachhut_einsatz.png` | Aufnahme aus Godot 4.7.2, Hölleneinsatz mit Welt-Seed 21808711, Held, Imps, KayKit Dungeon Pack und Animationen von Quaternius. | Tripo Pro, Eigenarbeit und CC0 |

### Schwert der Nachhut „Letzte Wacht“

Eigenes Modell mit KI-Unterstützung vom 11. Dezember 2026. Geometrie, Farben und Oberflächen entstanden lokal mit Python, die Spuren auf dem Metall mit Seed 168406.

| Datei | Herkunft | Lizenz |
|---|---|---|
| `assets/waffen/letzte_wacht/letzte_wacht.glb` | Eigenständiges Modell mit eingebetteten Texturen für Farbe, Metall und Rauheit sowie Normalen. | Eigenarbeit |
| `assets/waffen/letzte_wacht/letzte_wacht.res` | Netz aus der GLB mit eingebetteten Materialien, für die Spielkamera in Godot 4.7.2 abgestimmt. | Eigenarbeit |
| `assets/waffen/letzte_wacht/letzte_wacht.png` | Blender 4.5, Render der GLB. | Eigenarbeit |
| `assets/waffen/letzte_wacht/letzte_wacht_held.png` | Blender 4.5, Schwert mit `held_nachhut.glb` aus T75 in der Standpose von Quaternius vor einem eigenen Torbogen. | Eigenarbeit, Tripo Pro und CC0 |
| `assets/waffen/letzte_wacht/letzte_wacht_godot.png` | Godot 4.7.2, Nahaufnahme im Hölleneinsatz mit Seed 21808711, Held aus T75, Quaternius und KayKit Dungeon Pack. | Eigenarbeit, Tripo Pro und CC0 |

### Imp mit Glutrissen

Lokale Überarbeitung vom 11. und 12. Dezember 2026 mit KI-Unterstützung, Seed 168406. Körper, Skelett und Grundtexturen stammen aus `kriecher_tripo_p2.fbx` aus Tripo Pro, siehe Lizenz oben. Neue Geometrie, Knochengewichte und Materialien sind Eigenarbeit. Das Higgsfield-Bild `imp_gesicht_s168406.png` diente als visuelle Vorlage für das Gesicht. Die Haut und die Iris sind prozedural texturiert. Posen von Quaternius aus den Universal Animation Libraries 1 und 2 (CC0).

| Datei | Herkunft | Lizenz |
|---|---|---|
| `assets/figuren/imp_glut/imp_glut.scn` | Spielfigur für Godot 4.7.2 mit eingerichtetem Skelett und eingebetteten Texturen bis 1024 × 1024. | Tripo Pro und Eigenarbeit |
| `assets/figuren/imp_glut/imp_glut.glb` | Austauschmodell mit Skelett, eingebetteten Texturen bis 2048 × 2048 und Standpose aus `Idle`, ohne Clips. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut.png` | Blender 4.5, Render in einer Pose aus `Zombie_Scratch` mit eigener Kulisse. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut_gesicht.png` | Blender 4.5, Porträt in einer Pose aus `Zombie_Scratch` mit eigener Kulisse. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut_kinn.png` | Blender 4.5, Vergleich der Kieferformen in `Idle`, rechts die Spielfassung. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut_profil.png` | Blender 4.5, Kopf von vorn und von der Seite in `Idle`. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut_gesicht_godot.png` | Godot 4.7.2, Gesicht in der Standpose im Hölleneinsatz mit KayKit Dungeon Pack. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut_vergleich.png` | Blender 4.5, Tripo-Original und zwei Ansichten der Überarbeitung in `Idle`. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut_godot.png` | Godot 4.7.2, Nahaufnahme beim Hieb im Hölleneinsatz mit KayKit Dungeon Pack. | Tripo Pro, Eigenarbeit und CC0 |
| `assets/figuren/imp_glut/imp_glut_einsatz.png` | Godot 4.7.2, Spielkamera im Hölleneinsatz mit Seed 21808711, Held aus T75, Schwert aus T76 und KayKit Dungeon Pack. | Tripo Pro, Eigenarbeit und CC0 |

## Animationen aus Mixamo

Geladen von der KI im Adobe-Konto des Inhabers (Ticket T20). Befunde stehen in `docs/technischer-test.md`. Für alle Zeilen gilt:

- Quelle: Mixamo von Adobe, https://www.mixamo.com, kostenlos mit Adobe-Konto.
- Bedingungen: Nutzung im eigenen Spiel ist erlaubt, auch kommerziell. Die Dateien selbst dürfen nicht weitergegeben werden (Konzept 9). Sie stehen wie alle Assets nicht im Git. Der Wortlaut der Bedingungen ist am Tag des Downloads nicht erneut gelesen worden, das ist vor einer Veröffentlichung nachzuholen.
- Export: FBX Binary, „Without Skin“, 30 Bilder je Sekunde, ohne Reduktion der Schlüsselbilder, auf der Figur „X Bot“. Unverändert bis auf den Dateinamen.

| Datei | Clip bei Mixamo | Notiz |
|---|---|---|
| `assets/animationen/mixamo/bodenschlag_brecher_mixamo.fbx` | „Standing 2H Magic Area Attack 01“ (Beschreibung: „Two Handed Casting Spell Towards Ground“) | Bodenschlag des Brechers. Nur Skelett und ein Clip, kein Netz. Geladen am 8. Dezember 2026, bei Mixamo hieß die Datei `Standing 2H Magic Area Attack 01.fbx`. |

## Eigene Geräusche einbinden

1. Eine Datei unter CC0 wählen, etwa aus den Audio-Paketen von Kenney (kenney.nl), und als `.ogg` oder `.wav` nach `assets/geraeusche/` legen.
2. Hier eine Zeile eintragen: Datei, Paket mit Link, Lizenz und Datum des Downloads.
3. In `kampf_probe/kampf_werte.gd` unter `geraeusch_dateien` den Pfad eintragen, etwa `"treffer": "res://assets/geraeusche/treffer.ogg"`. Ein leerer Pfad behält den Platzhalter.
4. Ein falscher Pfad oder Name erscheint als Fehler in der Ausgabe. Das Spiel spielt dann den Platzhalter.

## Bilder aus Higgsfield

`werkzeuge/bild.py` trägt hier jedes Bild ein, das es erzeugt (Aufruf im README). Die Bilder liegen in `assets/vorlagen/`, daneben je eine `.json` mit Auftrag, Seed und Auftragsnummer. Für alle Zeilen gilt:

- Werkzeug: Higgsfield API (api.higgsfield.ai), Modell und Endpunkt je Zeile.
- Tarif: API-Guthaben mit Bezahlung nach Verbrauch, also ein bezahlter Tarif.
- Bedingungen: https://higgsfield.ai/terms, Stand 23. Oktober 2026, gelesen am 7. Dezember 2026. Sie gelten ausdrücklich auch für die API. Laut Abschnitt 4.4 beansprucht Higgsfield kein Eigentum an den Ergebnissen, kommerzielle Nutzung ist erlaubt. Higgsfield darf Aufträge und Ergebnisse aber zum Training eigener Modelle nutzen, andere Nutzer können ähnliche Bilder erhalten, und für Modelle fremder Anbieter gelten zusätzlich deren Nutzungsregeln (Abschnitt 8). Herkunftsmerkmale wie C2PA-Daten dürfen nicht entfernt, verändert oder verdeckt werden (Abschnitte 5.5 und 6.4). Bearbeiten und Zuschneiden der Ergebnisse schränken die Bedingungen nicht ein, eine prüfbare Herkunftskette bei der Weitergabe verlangen sie nicht. Am 10. Dezember 2026 trägt die Seite weiter den Stand 23. Oktober 2026.
- KI-erzeugt, ohne Nacharbeit, solange die Notiz nichts anderes sagt.

| Datei | Modell | Datum | Einstellungen | Auftragstext |
|---|---|---|---|---|
| `assets/vorlagen/umgebungen/tiefe1_kettenhalle_s180462.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-07 | {"aspect_ratio": "16:9", "seed": 180462, "resolution": "2k", "negative_prompt": "text, watermark, logo, signature, photo"} | Game environment concept art, the first depth of hell: a vast cavern of black basalt, fallen human soldiers in rusted chains hang along the walls, thin streams of glowing red life energy flow from them into a demonic obelisk in the center, volumetric fog, drifting embers, dim crimson light with cold teal accents, stylized dark fantasy, high three-quarter top-down view, painterly |
| `assets/vorlagen/charakterblaetter/kriecher_probe_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-07 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart, open empty hands with clearly separated fingers. Character: the Crawler, a lean and wiry humanoid demon, fast predator, long limbs, ash-grey skin with thin glowing ember cracks, small swept-back horns, clawed fingers and clawed bare feet, tattered dark loincloth, no wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/kriecher_probe2_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-07 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, loincloth, skirt, hanging cloth, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Crawler, a lean and wiry humanoid demon, fast predator, long limbs, ash-grey skin with thin glowing ember cracks, small swept-back horns, clawed fingers and clawed bare feet, tight dark cloth wrappings around the hips like short tight shorts, no hanging cloth, no wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/kriecher_probe3_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-07 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, clothing, shorts, underwear, loincloth, cloth, belt, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Crawler, a lean and wiry humanoid demon, fast predator, long limbs, ash-grey skin with thin glowing ember cracks, small swept-back horns, clawed fingers and clawed bare feet. No clothing at all: the demon is a creature, its pelvis is smooth and featureless like a mannequin, covered by the same cracked ash-grey skin, with slightly harder plated skin over the hips. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/kriecher_probe4_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-07 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, clothing, shorts, underwear, loincloth, cloth, belt, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Crawler, a lean and wiry humanoid demon creature, fast predator, long limbs, ash-grey hide with thin glowing ember cracks, clawed fingers and clawed bare feet. Head: gaunt angular demon face with a fierce scowl, brightly glowing red eyes, pointed ears, two curved horns rising from the temples. The hips and pelvis are covered by smooth dark armored hide plates, a featureless shape like a mannequin. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/kriecher_probe5_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-07 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, clothing, shorts, underwear, loincloth, cloth, belt, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Crawler, a lean and wiry humanoid demon, fast predator, long limbs, ash-grey skin with thin glowing ember cracks, small swept-back horns, brightly glowing red eyes, fierce scowl, clawed fingers and clawed bare feet. No clothing at all: the demon is a creature, its pelvis is smooth and featureless like a mannequin, covered by the same cracked ash-grey skin, with slightly harder plated skin over the hips. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/brecher_blatt1_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-08 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, clothing, shorts, underwear, loincloth, cloth, belt, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Crusher, a hulking and massive humanoid demon, slow brute, very broad shoulders, barrel chest, thick arms with oversized hands, short thick neck, ash-grey skin with thin glowing ember cracks, heavy forward-curving horns, brightly glowing red eyes, fierce scowl, hardened plates of the same ash-grey skin on the shoulders and forearms, clawed fingers and clawed bare feet. No clothing at all: the demon is a creature, its pelvis is smooth and featureless like a mannequin, covered by the same cracked ash-grey skin, with slightly harder plated skin over the hips. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/held_blatt1_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-08 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, armor, helmet, cape, cloak, coat, robe, skirt, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Hero, a human warrior about 40 years old, broad-shouldered and muscular, shaved bald head, short full beard, an old burn scar covering the left half of his face, stern weathered expression. He wears only tight plain dark underclothing: a sleeveless dark grey shirt, close-fitting dark trousers and plain dark leather boots, bare arms. No armor, no cape. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/brecher_blatt2_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-08 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, clothing, shorts, underwear, loincloth, cloth, belt, dramatic lighting, cast shadows, cropped feet, perspective, background scenery, fists, curled fingers"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Crusher, a hulking and massive humanoid demon, slow brute, very broad shoulders, barrel chest, thick arms with oversized hands, short thick neck, ash-grey skin with thin glowing ember cracks, heavy forward-curving horns, brightly glowing red eyes, fierce scowl, hardened plates of the same ash-grey skin on the shoulders and forearms, clawed fingers and clawed bare feet, hands open with straight fingers spread wide apart. No clothing at all: the demon is a creature, its pelvis is smooth and featureless like a mannequin, covered by the same cracked ash-grey skin, with slightly harder plated skin over the hips. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/brecher_blatt3_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-08 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, wings, tail, clothing, shorts, underwear, loincloth, cloth, belt, dramatic lighting, cast shadows, cropped feet, perspective, background scenery, fists, curled fingers, bent fingers, long talons"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Crusher, a hulking and massive humanoid demon, slow brute, very broad shoulders, barrel chest, thick arms with oversized hands, short thick neck, ash-grey skin with thin glowing ember cracks, heavy forward-curving horns, brightly glowing red eyes, fierce scowl, hardened plates of the same ash-grey skin on the shoulders and forearms, flat open hands with five straight fingers spread wide apart and short claw tips, clawed bare feet. No clothing at all: the demon is a creature, its pelvis is smooth and featureless like a mannequin, covered by the same cracked ash-grey skin, with slightly harder plated skin over the hips. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/hexer_blatt1_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-10 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "text, labels, watermark, logo, extra characters, weapon, staff, wand, wings, tail, long robe, floor-length robe, cloak, cape, long skirt, loincloth, dramatic lighting, cast shadows, cropped feet, perspective, background scenery, fists, curled fingers, bent fingers, long talons"} | Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: the Warlock, a tall, gaunt and emaciated humanoid demon sorcerer, narrow shoulders, long thin arms and long thin legs, ash-grey skin with thin glowing ember cracks, gaunt angular face in the shadow of a hood, brightly glowing green eyes, flat open hands with five straight fingers spread wide apart and short claw tips, clawed bare feet. He wears a tattered dark sleeveless tunic with a deep hood pulled over the head, close-fitting on the torso and tied with a plain cord at the waist, the ragged hem ends at mid-thigh well above the knees, bare thin arms, bare thin legs clearly separated below the hem. No long robe, no cloak, no cape. No wings, no tail, no weapon, no staff. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic |
| `assets/vorlagen/charakterblaetter/imp_gesicht_s168406.png` | qwen (alibaba/qwen-image-3/text-to-image) | 2026-12-11 | {"aspect_ratio": "16:9", "seed": 168406, "resolution": "2k", "negative_prompt": "letters, text, logo, watermark, duplicate views, helmet, armor, decorative spikes, mask, robot, metal, human, cartoon, anime, cute, smile, grin, open round mouth, tusks, glowing eyebrows, large eyes, hair, beard, blood, cropped horns"} | Dark fantasy AAA action RPG creature head reference sheet for a 3D sculptor. The exact same original Imp demon in TWO equally large close views side by side, directly frontal on the left and a true side profile facing left on the right, matching head scale, aligned eyes and jaw. Both show the entire head, horns and upper neck. A lean vicious ancient predator of volcanic hell. An unsettling, feral, intelligent snarl. One continuous organic charcoal grey hide, weathered leathery skin creasing over prominent high cheekbones, hollow gaunt cheeks, deeply furrowed sloping brow that grows naturally into two ridged dark swept back horns, tiny intense ember red eyes deep in black eye sockets, short flattened bat nose with flared nostrils, pointed tattered ears. Lips pulled up in an asymmetric snarl, exposing interlocking uneven yellowed fangs, jaw nearly clenched. A long tapered lower jaw with a strong pointed chin. Sparse thin ember fissures at the temples. Sculptural realistic anatomy, premium dark fantasy concept design, rich fine skin detail, subdued studio light showing the forms, neutral grey seamless background, orthographic, menacing and bestial |

## Zugeschnittene Ansichten der Charakterblätter

Je abgenommenem Charakterblatt drei Ausschnitte für die 3D-Werkzeuge: vorne, Seite, hinten (Ticket T14, für den Hexer T50). Alle liegen in `assets/vorlagen/charakterblaetter/`. Für alle Zeilen gilt:

- Werkzeug, Modell, Tarif, Bedingungen, Auftragstext und Seed: wie beim Blatt, siehe dessen Zeile unter „Bilder aus Higgsfield“.
- Eigene Nacharbeit: am 8. Dezember 2026 von der KI zugeschnitten, mit einem Wegwerf-Skript außerhalb des Repos, die des Hexers am 10. Dezember 2026 auf demselben Weg. Jeder Ausschnitt hat die volle Höhe des Blatts, 1152 Pixel, und damit denselben Maßstab. Die Pixel sind unverändert, Trennlinien zwischen den Ansichten bleiben draußen.
- Herkunftsmerkmale: Die C2PA-Daten des Blatts (PNG-Chunk `caBX`) und sein `iTXt`-Chunk stehen unverändert in jedem Ausschnitt. Die Signatur darin gehört zum ganzen Blatt, eine C2PA-Prüfung meldet den Ausschnitt deshalb als verändert. Offen: ob eine Signatur, die nicht mehr zum Bild passt, als Veränderung im Sinn von Abschnitt 5.5 gilt. Das ist vor einer Veröffentlichung von Modellen aus diesen Ausschnitten zu klären.
- KI-erzeugt.
- Die Ausschnitte von `brecher_blatt1` gelten nicht mehr, abgenommen ist `brecher_blatt3`.

| Datei | Ausschnitt aus | Spalten des Blatts | Maße |
|---|---|---|---|
| `kriecher_probe5_s168406_vorne.png` | `kriecher_probe5_s168406.png` | 15–732 | 718 × 1152 |
| `kriecher_probe5_s168406_seite.png` | `kriecher_probe5_s168406.png` | 840–1142 | 303 × 1152 |
| `kriecher_probe5_s168406_hinten.png` | `kriecher_probe5_s168406.png` | 1277–1983 | 707 × 1152 |
| `brecher_blatt1_s168406_vorne.png` | `brecher_blatt1_s168406.png` | 0–798 | 799 × 1152 |
| `brecher_blatt1_s168406_seite.png` | `brecher_blatt1_s168406.png` | 833–1238 | 406 × 1152 |
| `brecher_blatt1_s168406_hinten.png` | `brecher_blatt1_s168406.png` | 1236–2040 | 805 × 1152 |
| `brecher_blatt3_s168406_vorne.png` | `brecher_blatt3_s168406.png` | 0–825 | 826 × 1152 |
| `brecher_blatt3_s168406_seite.png` | `brecher_blatt3_s168406.png` | 826–1222 | 397 × 1152 |
| `brecher_blatt3_s168406_hinten.png` | `brecher_blatt3_s168406.png` | 1223–2047 | 825 × 1152 |
| `held_blatt1_s168406_vorne.png` | `held_blatt1_s168406.png` | 10–681 | 672 × 1152 |
| `held_blatt1_s168406_seite.png` | `held_blatt1_s168406.png` | 840–1157 | 318 × 1152 |
| `held_blatt1_s168406_hinten.png` | `held_blatt1_s168406.png` | 1342–2037 | 696 × 1152 |
| `hexer_blatt1_s168406_vorne.png` | `hexer_blatt1_s168406.png` | 25–710 | 686 × 1152 |
| `hexer_blatt1_s168406_seite.png` | `hexer_blatt1_s168406.png` | 881–1129 | 249 × 1152 |
| `hexer_blatt1_s168406_hinten.png` | `hexer_blatt1_s168406.png` | 1313–2000 | 688 × 1152 |
