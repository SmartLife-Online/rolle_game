# Notizen zur Kampf-Probe

Nach jeder Spielsitzung zwei, drei Sätze: was sich gut anfühlt, was nicht und welche Werte sich geändert haben. Die Werte stehen in `kampf_probe/kampf_werte.gd`. Abnahme und Vorgehen stehen im Umsetzungsplan unter Schritt 1a.

Vorlage:

```text
## <Datum>, <Dauer>, erreichte Welle
Gut:
Nicht gut:
Geänderte Werte: name alt → neu, Grund
```

## 6. Dezember 2026, Ausgangsstand (KI, ohne Spielen)

Gebaut und im Kopfmodus geprüft: Schlagfolge, schwerer Schlag, Stoß, Ausweichen, Kriecher, Brecher, Wellen, Tod und Neustart (26 Prüfungen in `tests/test_kampf_probe.gd`). Bildschirmfotos zeigten, dass rote Ankündigungen auf rötlichem Boden schlecht lesbar waren. Boden und Licht sind deshalb grau und kühl, der Brecher kündigt in Orange an.

Noch nicht beurteilt, weil das nur beim Spielen geht:
- Fühlen sich Treffer wuchtig an? Trefferstopp, Kamerawackeln und Aufblitzen stehen in den Werten unter „Treffergefühl“, der Rückstoß bei den Angriffen.
- Sind die Ankündigungen lang genug, um auszuweichen, und kurz genug, um Druck zu machen? Kriecher 0,5 Sekunden, Brecher 1,1 Sekunden.
- Lohnt sich der schwere Schlag gegenüber der Schlagfolge?
- Wird es ab Welle 4 oder 5 zu voll? Höchstens zwei Gegner greifen gleichzeitig an (`max_gleichzeitige_angriffe`).

## 7. Dezember 2026, Dauer nicht angegeben, Welle 5 (Inhaber)

Gut: Der Kampf funktioniert, beim Spielen fiel nichts Negatives auf. Ohne vorher den Code gelesen zu haben, war klar, was Kriecher und Brecher ankündigen und wie man ausweicht. Nach dem Tod sofort neu gestartet.
Nicht gut: nichts aufgefallen.
Geänderte Werte: keine.
Ohne Angabe: Wucht der Treffer, Nutzen des schweren Schlags, Gedränge ab Welle 4 oder 5. Das Gedränge war bis Welle 5 offenbar kein Hindernis.

Hinweis des Inhabers: Das spätere Spiel soll vor allem daraus bestehen, sich zu Zielen durchzukämpfen, etwa zu Portalen, Artefakten oder Anführern. Die Probe prüft die Grundlage, die dafür gleich bleibt: Angriffe, Ausweichen und die Ankündigungen der Gegner.

### Abnahme von Schritt 1a (7. Dezember 2026)

Der Inhaber entwickelt bis Schritt 3 allein und ohne Rückmeldung anderer Spieler. Der Freundestest entfällt deshalb (Umsetzungsplan, Schritt 1a).

- **Den Raum immer wieder spielen wollen:** erfüllt. Nach dem Tod in Welle 5 sofort neu gestartet. Belegt ist eine Sitzung, nicht zwanzig Runden.
- **Freundestest:** entfällt, Entscheidung des Inhabers.
- **Ankündigungen erkennbar, Angriffen lässt sich ausweichen:** erfüllt. Der Inhaber hat beide Gegner ohne Blick in den Code erkannt und ist ausgewichen. Er kannte die Ankündigungen, Linie und Kreis, aber aus dem Konzept.

Entscheidung: weiter mit Schritt 2.

### Nachtrag vom 7. Dezember 2026: Urteile des Inhabers nach dem Review

Die Wertung „erfüllt“ beim Kriterium „Den Raum immer wieder spielen wollen“ und der Satz, das Gedränge sei bis Welle 5 offenbar kein Hindernis gewesen, waren Schlüsse der KI aus der Sitzung, keine Urteile des Inhabers. Auf Nachfrage hat der Inhaber selbst geurteilt:

- **Den Raum immer wieder spielen wollen:** erfüllt. Nach dem Tod in Welle 5 wollte er sofort weiterspielen.
- **Wucht der Treffer:** wuchtig genug.
- **Schwerer Schlag gegenüber der Schlagfolge:** lohnt sich.
- **Gedränge ab Welle 4 oder 5:** nicht zu voll.
- **Länge der Ankündigungen:** lang genug zum Ausweichen (siehe oben) und kurz genug, um Druck zu machen.

Damit sind die vier offenen Fragen aus dem Ausgangsstand beantwortet.

## 7. Dezember 2026, Geräusche aus T02 (Inhaber)

Die Probe spielt jetzt fünf CC0-Geräusche von Kenney statt der Platzhalter (Herkunft in `assets/QUELLEN.md`). Wie lange gespielt wurde und welche Welle erreicht wurde, ist nicht angegeben.
Urteil des Inhabers: Die Geräusche sind okay für die erste Version.
Nicht gut: nichts genannt.
Geänderte Werte: `geraeusch_dateien` → Pfade der fünf Dateien (T02). `lautstaerke_db` unverändert.

### Nachtrag vom 7. Dezember 2026: Wertänderungen aus T02 im Einzelnen

Grund für alle fünf: Die ausgewählten CC0-Geräusche von Kenney ersetzen die Platzhalter, die `kampf_probe/geraeusche.gd` beim Start erzeugt. Ein leerer Pfad bedeutete Platzhalter.

- `geraeusch_dateien["schlag"]`: `""` → `res://assets/geraeusche/knifeSlice.ogg`
- `geraeusch_dateien["treffer"]`: `""` → `res://assets/geraeusche/impactPunch_medium_000.ogg`
- `geraeusch_dateien["schwer"]`: `""` → `res://assets/geraeusche/impactPunch_heavy_000.ogg`
- `geraeusch_dateien["ausweichen"]`: `""` → `res://assets/geraeusche/dropLeather.ogg`
- `geraeusch_dateien["ankuendigung"]`: `""` → `res://assets/geraeusche/lowFrequency_explosion_001.ogg`

## 7. Dezember 2026, Held als Figur aus T08 (Inhaber)

Der Held ist jetzt die CC0-Figur aus T08 mit Animationen aus der Universal Animation Library. Wie lange gespielt wurde und welche Welle erreicht wurde, ist nicht angegeben. Die Sätze fasst die KI aus dem Chat zusammen.
Gut: Die Ankündigungen am Boden waren alle gut. Die Figur in Unterhose ist für den Helden vorerst relativ okay, später bekommt er eine Rüstung.
Nicht gut: Die Bewegung sah komisch aus. In jede Richtung rannte die Figur, als liefe sie nach vorn, etwa beim Laufen zur Seite.
Geänderte Werte: keine bestehenden. Neu aus T08 sind `held_figur`, `held_bibliotheken`, `held_clips`, `held_clip_tempo` und `held_ueberblenden`, Einzelheiten in `docs/technischer-test.md`. Nach dieser Runde dreht sich die Figur beim Laufen und Ausweichen in die Bewegungsrichtung, dazu der neue Wert `held_figur_drehen` = 20. Diesen Stand hat der Inhaber noch nicht gespielt.
Nachtrag: Nach der Drehung in die Laufrichtung sieht es laut Inhaber gut aus („Ja jetzt sieht es gut aus.“), auch die Silhouette.
Nachtrag, Entscheidung des Inhabers zu Laden und Tod: `held_clip_tempo["ual2/Sword_Block"]` neu 0,7, damit die Blockhaltung beim Laden bis zur vollen Ladung (0,9 s) hält. `held_clips["tod"]` bleibt `ual1/Death01`. Einzelheiten in `docs/technischer-test.md`. Noch nicht gespielt.

## 7. Dezember 2026, Raum aus dem Bausatz aus T09 (Inhaber)

Boden, Wände und Säulen der Arena zeigen jetzt Teile des KayKit Dungeon Pack statt der Grundformen. Ob der Inhaber dafür gespielt oder die Standbilder aus der Spielkamera beurteilt hat, ist nicht angegeben. Die Sätze fasst die KI aus dem Chat zusammen.
Gut: Lesbarkeit der Ankündigungen auf dem helleren Boden, Fugen und Übergänge, gestauchte Wand und Säulen reichen für den jetzigen Stand.
Nicht gut: nichts genannt. Alle diese Punkte sollen später noch deutlich besser werden.
Geänderte Werte: keine bestehenden. Neu aus T09 sind `raum_teile` und `raum_teil_masse`, Einzelheiten in `docs/technischer-test.md`.

## 8. Dezember 2026, Figur, Raum und Geräusche zusammen, Abnahme von Teil 2a aus T10 (Inhaber)

Gespielt wurde der Stand nach T09: Held als Figur, Raum aus dem Bausatz, fünf Geräusche.
Gut: Raum, Figur und Geräusche wirken zusammen stimmig. Die Silhouette des Helden ist auch auf dem helleren Boden gut zu erkennen. Die drei Schläge, der schwere Schlag und die Trefferreaktion sehen richtig aus, ohne verdrehte Glieder oder verzerrtes Netz.
Nicht gut: nichts genannt.
Geänderte Werte: keine.
Die Abnahme mit Belegen und die Entscheidung über Teil 2b stehen in `docs/technischer-test.md`.

## 8. Dezember 2026, Held, Imp und Brecher als KI-Figuren aus T17 (Inhaber)

Nicht gut: Der Übergang des Brechers vom Schlag in die Pause danach war zu abrupt.
Geänderte Werte: keine bestehenden. Neu aus T17 sind die Figuren der Gegner mit Größe, Clips und Tempi, Einzelheiten in `docs/technischer-test.md`. Nach der Rückmeldung blendet der Brecher beim Wechsel in die Pause 0,4 s über (`brecher_rollen_ueberblenden`). Noch nicht gesehen.

## 9. Dezember 2026, Hiebe von Imp und Brecher aus T30 (Inhaber)

Nicht gut: Die Hiebe sahen nach Faustschlägen aus statt nach einer Kreatur mit Klauen. Die Imps liefen nach dem Ansturm um den Helden herum, statt stehenzubleiben und anzugreifen.
Geänderte Werte: Die Rolle `hieb` nutzt für beide Arten `ual2/Zombie_Scratch` mit Tempo 2,0 (Imp) und 1,2 (Brecher). In Hiebnähe bleibt der Imp stehen. Neu aus T30 sind die Werte `imp_hieb_*`, `brecher_hieb_*`, `imp_ansturm_ab` und `brecher_bodenschlag_abklingzeit`.

## 9. Dezember 2026, Klauenhieb aus T30 (Inhaber)

Gut: Der Klauenhieb sieht gut aus.
Nicht gut: Nach dem Ansturm dauerte es zu lange bis zum ersten Hieb.
Geänderte Werte: keine. `imp_abklingzeit` sperrt jetzt nur noch den nächsten Ansturm, ein Hieb folgt gleich nach der Erholung. Noch nicht gesehen.

## 9. Dezember 2026, Tempo der Hiebe aus T30 (Inhaber)

Nicht gut: Die Gegner schlugen insgesamt zu langsam zu, auch nach dem großen Angriff.
Geänderte Werte: `imp_hieb_abklingzeit` 1,0 → 0,6 s, `brecher_hieb_abklingzeit` 1,6 → 1,0 s. `brecher_abklingzeit` (2,0 s) entfällt: Auch der Brecher schlägt gleich nach der Erholung vom Bodenschlag einen Hieb, der nächste Bodenschlag folgt weiter nach `brecher_bodenschlag_abklingzeit`. Noch nicht gesehen.

## 9. Dezember 2026, Kreis in Verteidigung und Rückkehr-Ritual aus T25 (Inhaber)

Mit 4,5 m bietet der Kreis genug Platz zum Ausweichen, mit 3,0 m war er zu klein.
Geänderte Werte: `ritual_radius` und `verteidigung_radius` 3,0 → 4,5 m.

## 10. Dezember 2026, Glut für den Stoß aus T34 (KI, ohne Spielen)

Geänderte Werte: `stoss_abklingzeit` 6,0 → 1,0 s, die Glut begrenzt jetzt den Stoß. Neu sind `glut_max` (100), `glut_je_treffer` (3 je getroffenem Gegner), `glut_je_sekunde` (2, nur mit Gegnern im Raum) und `stoss_glut` (40). Die volle Glut reicht für zwei Stöße, ohne Treffer füllt die Zeit die Kosten eines Stoßes in 20 Sekunden. Noch nicht gesehen.

## 10. Dezember 2026, Rundumschlag aus T37 (KI, ohne Spielen)

Neue Werte: `rundumschlag_radius` (3,2 m), `rundumschlag_schaden` (25, wächst mit der Stärke), `rundumschlag_rueckstoss` (9), `rundumschlag_wucht` (2), `rundumschlag_glut` (30), `rundumschlag_abklingzeit` (4 s), `rundumschlag_ausholen` (0,18 s), `rundumschlag_nachlauf` (0,35 s), `trefferstopp_rundumschlag` (0,09 s) und `wackeln_rundumschlag` (0,3). Ein Imp überlebt den Rundumschlag ohne Stärke mit 5 Leben, ab zwei Punkten Stärke fällt er. Clip `ual2/Sword_Dash` mit Tempo 1,78. Noch nicht gesehen.

## 10. Dezember 2026, Glutbastion aus T42 (KI, ohne Spielen)

Neue Werte: `glutbastion_dauer` (5 s), `glutbastion_schaden_faktor` (0,5, gilt für jeden Schaden am Helden, bei Hieben zusätzlich zu `held_hieb_schaden_faktor`), `glutbastion_glut` (30), `glutbastion_abklingzeit` (12 s ab dem Auslösen), `glutbastion_ausholen` (0 s) und `glutbastion_nachlauf` (0,3 s). Der Bodenschlag des Brechers kostet mit ihr 14 statt 28 Leben und wirft den Helden nicht zurück. Clip `ual2/Idle_Shield_Break`, Geräusch `ausweichen` tiefer gespielt, dazu ein Ring am Boden und eine helle Hülle um den Helden, die in der letzten Sekunde blinkt. Noch nicht gesehen.

## 10. Dezember 2026, Feuerlanze aus T43 (KI, ohne Spielen)

Neue Werte: `feuerlanze_schaden` (28, wächst mit der Macht), `feuerlanze_tempo` (30 m/s), `feuerlanze_reichweite` (18 m), `feuerlanze_radius` (0,3 m), `feuerlanze_rueckstoss` (4), `feuerlanze_wucht` (1), `feuerlanze_glut` (25), `feuerlanze_abklingzeit` (2,5 s), `feuerlanze_ausholen` (0,2 s), `feuerlanze_nachlauf` (0,25 s), `trefferstopp_feuerlanze` (0,05 s) und `wackeln_feuerlanze` (0,15). Ein Imp überlebt die Feuerlanze ohne Macht mit 2 Leben, ab einem Punkt Macht fällt er. Clip `ual1/Spell_Simple_Enter` mit Tempo 2, Geräusch `ankuendigung` höher gespielt beim Abschuss und `treffer` bei jedem Treffer, dazu ein leuchtender Schaft mit Licht als Geschoss und Splitter an seinem Ende. Noch nicht gesehen.

## 10. Dezember 2026, Hexer mit Figur und Animationen aus T50 und T51 (Inhaber)

Gut: Die Bewegungen des Hexers passen so.
Nicht gut: Gegner bleiben manchmal an den Säulen hängen. Der Hexer bereitet seinen Zauber auch vor, wenn er den Helden nicht sieht. Er soll die Sicht prüfen und sonst einen Platz mit Sicht in Reichweite suchen. Beides steht in T53.
Geänderte Werte: `hexer_clip_tempo` mit `ual1/Jog_Fwd` 0,63 und `ual1/Hit_Chest` 0,67, `hexer_rollen_ueberblenden` mit `zaubern` und `stehen` je 0,3 s, neue Rolle `entladen` in `hexer_clips`.

## 10. Dezember 2026, Säulen und Sicht des Hexers aus T53 (Inhaber)

Gut: Die Gegner laufen um die Säulen herum, und der Hexer zaubert nur noch mit Sicht. Beides passt so.
Geänderte Werte: neu `saeulen_abstand` (0,3 m), so weit holen Gegner um eine Säule aus.

## 11. Dezember 2026, Klänge des Zaubers aus T52 (Inhaber)

Nicht gut: Die Klänge für Wirken, Entladen und Abbruch aus den Kenney-Paketen „Sci-Fi Sounds“ und „Digital Audio“ passen nicht. Sie klingen nach Laser und Science-Fiction, nicht nach Zauber.
Geänderte Werte: `geraeusch_dateien` für `zauber_wirken`, `zauber_entladen` und `zauber_abbruch` jetzt mit Zauberklängen von OpenGameArt (`dark_magic_01.ogg`, `spell_02.ogg`, `dark_magic_02.ogg`). Das Urteil dazu steht aus.

## 11. Dezember 2026, Zauber des Hexers aus T52 (Inhaber)

Gut: Die Effekte des Zaubers passen so: Wirken an der Hand, Strahl mit Einschlag, Abprall an der Deckung und Verpuffen beim Abbruch.
Nicht gut: Die Klänge aus „3 dark magic spells“ und „80 CC0 RPG SFX“ sind besser als die von Kenney, passen als Klang aber noch nicht.
Geänderte Werte: `geraeusch_dateien` für `zauber_wirken`, `zauber_entladen` und `zauber_abbruch` jetzt aus „Magic Spell SFX“ von JaggedStone (`magical_1.ogg`, `magical_3.ogg`, `magical_4.ogg`). Das Urteil dazu steht aus.

## 11. Dezember 2026, Klänge aus „Magic Spell SFX“ (Inhaber)

Nicht gut: Die drei Klänge von JaggedStone passen gar nicht.
Geänderte Werte: `geraeusch_dateien` für `zauber_wirken`, `zauber_entladen` und `zauber_abbruch` wieder auf den bisher besten Stand (`dark_magic_01.ogg`, `spell_02.ogg`, `dark_magic_02.ogg`).
Entscheidung: Die Klänge bleiben so. Alle Geräusche werden in einer späteren Phase geprüft und verbessert.

## Gegnerbewegung an Säulen (Inhaber)

Gegner laufen gelegentlich gegen Säulen und bleiben daran hängen (T73).

## 11. Dezember 2026, Hexerklänge aus T72 (Inhaber)

Der Inhaber hat die Hexerklänge einschließlich der drei Beschwörungen mit Kehlrufen, Glocken und Männerchor freigegeben.

**Geänderte Werte**

- In `geraeusch_dateien` liegen die Klänge für `zauber_wirken`, `zauber_wirken_2`, `zauber_wirken_3`, `zauber_entladen` und `zauber_abbruch` sowie für die neuen Schlüssel `hexer_abprall`, `hexer_hieb`, `hexer_schmerz` und `hexer_tod` in `assets/geraeusche/hexer/`.
- `WIRKEN_TON_VON` stieg von 0,8 auf 0,94, `WIRKEN_TON_BIS` sank von 1,5 auf 1,06.

Fünf gleichzeitig zaubernde Hexer erreichten in der Godot-Aufnahme der freigegebenen Fassung −4,4 dBTP.

## 11. Dezember 2026, Montur der Nachhut (T75, Sichtprüfung)

In der Kampf-Probe und beiden Einsätzen sind das rote Tuch und die ungleichen Schulterplatten aus der Spielkamera erkennbar. Nur `held_figur` hat sich geändert, Größe und Kampfwerte bleiben gleich.

## 11. Dezember 2026, Letzte Wacht (T76, Sichtprüfung)

Aus der Spielkamera sind die hellen Kanten und der Glutkern des Schwerts erkennbar. Der gebrochene Ring und die Stoffenden sind vor allem in der Nahaufnahme sichtbar. Reichweite, Schaden und Animationen bleiben gleich.

## 11. Dezember 2026, Imp mit Glutrissen (T77, Sichtprüfung)

In der Spielkamera sind die Glut an Schultern und Rücken und die rote Sprungmarkierung gleichzeitig sichtbar. Die gebogenen Krallen bleiben beim Hieb offen. Maßstab, Kollision und Kampfwerte sind unverändert.

## 12. Dezember 2026, Gesicht des Imps (T77, Sichtprüfung)

In der Nahaufnahme sind die dunklen Pupillen, die gefletschten Fangzähne und der Glutriss über dem Auge erkennbar. Aus der Spielkamera prägen vor allem Hörner und glühende Schultern die Figur. Die Kampfwerte bleiben gleich.

## 12. Dezember 2026, Brecher mit Basaltpanzer (T78, Sichtprüfung)

Aus der Spielkamera heben sich die breiten Schultern und glühenden Unterarme von den schmalen Imps ab. Der orange Warnkreis bleibt beim Ausholen sichtbar, der angehobene Arm reicht dabei zeitweise über den Lebensbalken. Der Maßstab steigt von 2,2 auf 2,35, Kollision und Kampfwerte bleiben gleich.

Der Inhaber fand das erste Gesicht zu wenig bedrohlich. In der Nahaufnahme des neuen Kopfes liegen die Glutaugen tief unter den Stirnplatten. Die langen oberen Fangzähne und der breite Unterkiefer bleiben beim Gehen sichtbar.

## 12. Dezember 2026, Kiefer des Brechers (T78, Sichtprüfung)

Das kantige Kinn mit dem Glutriss geht auf beiden Seiten in den Unterkiefer über. In vier Posen beim Ausholen und zwei beim Sturz überschneidet sich das Maul mit Schulter oder Brust. Aus der Spielkamera fällt das nicht auf.

Der Inhaber hat das Gesicht des Brechers einschließlich Mund und Kinn abgenommen.

## 12. Dezember 2026, Glutwächter in der Hölle (T79, Sichtprüfung)

Beim Ausholen stehen die beiden glühenden Fächer über dem orangefarbenen Warnkreis. Von der Seite verdecken sich die Flügelplatten teilweise. Startwerte sind 300 Leben, 42 Schaden beim Bodenschlag und 22 beim Hieb.

Der Inhaber lehnt das Aussehen des ersten Glutwächters ab.

## 12. Dezember 2026, Hexer mit Seelenlicht (T80, Sichtprüfung)

Die gebrochene Krone umrahmt die Kapuze. Beim Wirken verdeckt die Kugel die Fingerspitzen der linken Hand, die grüne Linie am Boden bleibt sichtbar. Maßstab und Kampfwerte sind unverändert.

Der Inhaber hat Seelenlicht als Grundlage für die glutrote Fassung in T84 gewählt.

## 12. Dezember 2026, Armglut des Brechers (T88, Sichtprüfung)

Beim Ausholen heben sich die glühenden Unterarme und Fäuste von den matten Schulterplatten ab. Aus der Spielkamera bleibt der Warnkreis gut sichtbar, die helleren Hornrippen sind vor allem aus der Nähe zu erkennen. Maßstab und Kampfwerte sind unverändert.

Der Inhaber hat das überarbeitete Erscheinungsbild des Brechers einschließlich der Armglut beim Bodenschlag abgenommen.

## 12. Dezember 2026, lauernder Imp (T83, Sichtprüfung)

Zwischen Brecher und Glutwächter fällt der angreifende Imp durch die tiefe Hocke und die gemeinsam aufleuchtenden Risse auf. Aus der Spielkamera zeigt die rote Linie die Sprungrichtung am deutlichsten, die vorgestreckten Klauen erkennt man vor allem aus der Nähe. Maßstab und Kampfwerte sind unverändert.

Geänderte Werte: `imp_figur` lädt `imp_jagd.scn`. Neu ist `imp_bibliothek` mit `imp_jagd.res`. Die Rollen `stehen`, `ankuendigen`, `angriff` und `erholen` spielen `imp/Lauern`, `imp/Ausholen`, `imp/Anspringen` und `imp/Landen`. Die Tempi für `Jump_Start` und `Jump_Land` entfallen. `imp_rollen_ueberblenden` blendet in diese Rollen über 0,12, 0,16, 0,075 und 0,10 s.

Der Inhaber hat das überarbeitete Erscheinungsbild des Imps mit der lauernden Haltung und den verteilten Glutrissen abgenommen.

## 12. Dezember 2026, Vergleich der Hexer (T82, Sichtprüfung)

Hörner und orange Glutrisse verbinden Aschenglut optisch mit Imp und Brecher. Aus der Spielkamera hebt sich Seelenlicht durch die türkisfarbene Haut stärker von den Imps ab. Die grüne Zauberkugel und die Ziellinie bleiben bei beiden sichtbar, die Kampfwerte sind unverändert.

## 12. Dezember 2026, Montur der Nachhut (T81, Sichtprüfung)

Das breite rote Tuch hebt sich beim Laufen, schwingt beim Halt nach und macht den Helden auch von hinten zwischen den Imps erkennbar. Auf dem orangefarbenen Warnkreis zeichnen sich die dunklen Platten mit den kühlen Lichtkanten ab. Maßstab und Kampfwerte sind unverändert.

Der Inhaber hat das Erscheinungsbild des Helden mit der überarbeiteten Montur der Nachhut abgenommen.

## 12. Dezember 2026, Hexer mit Glutkrone (T84, Sichtprüfung)

Der helle Kern der Ziellinie bleibt neben den roten Sprungflächen der Imps erkennbar. Aus der Spielkamera fallen Kugel und Glutkrone auf, die einzelnen Flammen und Gravuren erkennt man vor allem aus der Nähe. Die Kampfwerte sind unverändert.

## 12. Dezember 2026, Glutwächter mit Lederschwingen (T85, Sichtprüfung)

Das Kantenlicht auf Ebene 5 hebt Hörner und Schulterplatte bei der Sicht von oben hervor. Beim Ausholen bleibt der orange Warnkreis vor den Schwingen sichtbar. Kampfwerte und Raumverteilung sind unverändert.

Geänderte Werte: `glutwaechter_figur` lädt `glutwaechter_schmelze/schmelze.scn` statt `glutwaechter/glutwaechter.scn`. `glutwaechter_figur_groesse` ist 2,95.

## 12. Dezember 2026, Glutrisse an den Schwingen (T89, Sichtprüfung)

Die Glutrisse reichen von der Wirbelsäule bis in beide Flügel. Aus der Spielkamera sind die flackernden Spitzen und die dunklen Lederflächen getrennt erkennbar. Die Funken bleiben beim Bodenschlag außerhalb der Mitte des Warnkreises.

## 12. Dezember 2026, Dämonenmagie der Glutkrone (T86, Hörprüfung)

In der Aufnahme der Kampf-Probe sind die drei Silben der Beschwörung auch in Mono zu hören. Vor dem Strahl wird es für rund 140 Millisekunden still, an der Säule folgt ein Splittern und beim Abbruch verstummt der Ruf mit einem kurzen Kehlgeräusch. Wirkzeit, Schaden und Lautstärkeeinstellungen sind unverändert.

Geänderte Werte: `geraeusch_dateien` lädt `zauber_wirken`, `zauber_wirken_2`, `zauber_wirken_3`, `zauber_entladen`, `zauber_abbruch` und `hexer_abprall` aus `assets/geraeusche/glutkrone/` statt aus `hexer/`.

Dem Inhaber gefällt der Klang der Beschwörung.

## 12. Dezember 2026, Entladung des Feuerstrahls (T87, Hörprüfung)

Beim Abfeuern setzt der scharfe Riss mit dem ersten sichtbaren Bild des Strahls ein. Der tiefe Feuerstoß folgt dem Treffergeräusch, der Hall klingt dahinter ab. Bei fünf gleichzeitigen Strahlen beträgt der Spitzenpegel der Aufnahme `feuerstrahl_fuenf_hexer.wav` −3,6 dBTP.

Geänderte Werte: `geraeusch_dateien` lädt `zauber_entladen` aus `assets/geraeusche/glutkrone/feuerstrahl.wav` statt aus `glutkrone/entladen.wav`.

Der Inhaber ist mit dem Klang der Entladung einverstanden.

## 20. Dezember 2026, Brecher als Steingolem

Der Inhaber hat den Steingolem mit ruhiger Atmung und schwerem Lauf abgenommen. Aus der Spielkamera ist der schwere Schritt gut zu erkennen, die leichte Kieferbewegung dagegen erst aus der Nähe. Die Übergänge in Stand und Lauf dauern 0,2 Sekunden, das Lauftempo bleibt bei 2,2 m/s.

In Schlagreichweite bleibt der Brecher während der Angriffspause stehen. Rückstoß allein löst keinen Laufschritt mehr aus. Die Reichweiten bleiben bei 2,0 m für den Hieb einschließlich Heldenradius und 2,8 m für den Beginn des Bodenschlags.

## 20. Dezember 2026, Feuerstrahl des Hexers mit Mirelo

Im Hörvergleich mit dem Original klingt der Riss allein spröde, der Ofenstoß setzt zu weich ein. Nach dem Schnitt markiert der Riss in der Mischung den Abschuss, der Ofenstoß lässt das Feuer nachklingen. Bei gleicher Beschwörung und rund −19 LUFS trafen alle vier Fassungen für 18 Schaden (Seed 862400), Spielwerte und aktive Klänge blieben unverändert.

## 20. Dezember 2026, Feuersog der Glutkrone

Der Inhaber hat Mischung D für die Entladung gewählt. Hinter den drei Rufen steigt der Feuersog an und verstummt kurz vor dem Riss, beim Abbruch bleibt die Entladung aus. In `geraeusch_dateien` wechseln nur die vier Klangdateien, fünf gleichzeitige Zauber erreichen −2,2 dBTP.

## 20. Dezember 2026, Kampfhaltung des Brechers

Im zweiten Hiebentwurf wirkt der Brecher während der Angriffspause reglos. In der separaten Vorschau zieht er die Faust in Deckung und verlagert das Gewicht vor dem nächsten Schlag oder Schritt. Bei unveränderten Kampfwerten trifft der Hieb nach 0,5 Sekunden und der Bodenschlag nach 1,1 Sekunden.

## 21. Dezember 2026, Aufladen des Hexers mit Mirelo

Im Hörvergleich mit dem ersten Ruf und Mischung D kündigt der Feuerwirbel (B) den Abschuss mit zwei Luftstößen an, der Seelensog (C) mit einem metallischen Heulen. Bei gleicher Lautheit von −21,4 LUFS bleibt die letzte Silbe beim aktiven Feuersog (A) deutlicher als bei B. Die Spielwerte und Klänge im Spiel bleiben unverändert.

## 21. Dezember 2026, Deckung des Brechers

Wenn beide Fäuste gleichzeitig hochkommen, wirkt die Deckung steif. In der Vorschau schützt die vordere Faust zuerst die Brust, während der Schlagarm noch zurückschwingt. Die Füße bleiben zwischen den Hieben am Platz, die Kampfwerte sind unverändert.

## 21. Dezember 2026, Seelensog der Glutkrone

Der Inhaber hat den Seelensog (C) für alle drei Beschwörungen gewählt. Die drei Stimmen bleiben unterscheidbar, beim Abbruch verstummt der Sog ohne Entladung. In `geraeusch_dateien` wechseln nur die drei Rufe, fünf gleichzeitige Zauber erreichen −2,2 dBTP.

## 21. Dezember 2026, Nahkampf des Brechers im Spiel

Der Inhaber hat Hieb, Deckung und Übergänge des Brechers freigegeben. In der Spielkamera bleibt der Brecher zwischen den Hieben in Bewegung und geht aus der Deckung direkt in den Folgehieb oder die Verfolgung über. Die Kampfwerte bleiben unverändert.

## 21. Dezember 2026, Abbruch der Glutkrone mit Mirelo

Beim ersten Ruf mit Seelensog klingt der bisherige Abbruch (A) wie ein Splittern. Der fallende Metallton des Seelenbruchs (B) kehrt den Anstieg des Sogs hörbar um, beim Erlöschen (C) lässt das kurze Zischen mehr Platz für den nächsten Ruf. Alle drei Abbrüche liegen in der Hörprobe bei −21,6 LUFS, im Spiel bleiben Klang und Kampfwerte unverändert.

## 21. Dezember 2026, Seelenbruch im Spiel

Der Inhaber hat den Seelenbruch (B) für den Abbruch aller drei Beschwörungen gewählt. Bei jedem Treffer verstummt der Seelensog, beim tödlichen Treffer bleibt der Todeslaut über dem um 3 dB leiseren Seelenbruch hörbar. Nur der Dateipfad für `zauber_abbruch` hat sich geändert.

## 21. Dezember 2026, Übergänge des Imps

Zwischen zwei Hieben startet der Imp teils für nur ein bis drei Bilder den Sprint und richtet sich abrupt auf. In der separaten Vorschau federt er die Landung mit versetzten Füßen ab und bleibt beim Nachsetzen tief. Die Kampfwerte bleiben gleich, der Klauenhieb trifft nach 0,30 Sekunden.

## 21. Dezember 2026, Abprall der Glutkrone mit Mirelo

Bei gleicher Lautheit der Einzelklänge (−17,8 LUFS) hebt sich der tiefe Felsbruch (B) mit nachfallenden Steinen deutlicher von der Entladung ab als die bisherigen Steinsplitter (A). Beim Funkenflug (C) dominiert ein helles Zischen. Wand und Säule halten den Strahl in allen sechs Durchläufen auf, Klang und Werte im Spiel bleiben unverändert.

## 21. Dezember 2026, Armschwung des Imps

Zwischen den Hieben wirkt der fast gestreckte linke Arm steif. In der separaten Vorschau schwingt er beim Hieb zurück und beim Nachsetzen mit gebeugtem Ellenbogen wieder vor. Bei allen fünf Hieben bleiben Zeitpunkt und Position der Schlaghand am Treffpunkt gleich.

## 21. Dezember 2026, Felsbruch im Spiel

Der Inhaber hat den Felsbruch (B) für den Abprall an Wänden und Säulen gewählt. Hinter beiden Hindernissen bleibt der Held unverletzt, bei freier Sicht erklingt der schwere Treffer ohne Felsbruch und der Held verliert 18 Leben. Nur der Dateipfad für `hexer_abprall` hat sich geändert.

## 21. Dezember 2026, Einschlag der Glutkrone am Helden mit Mirelo

Der kurze Metallklang des Stahlpanzers (B) hebt sich deutlicher von der Entladung ab als der schwere Treffer (A). Beim Brandstoß (C) verschmilzt das Zischen mit dem Feuerstrahl. Alle drei Szenen liegen zwischen −19,2 und −19,1 LUFS, der Held verliert jeweils 18 Leben. Im Spiel bleibt der gemeinsame schwere Treffer unverändert.

## 21. Dezember 2026, Stahlpanzer im Spiel

Der Inhaber hat den Stahlpanzer (B) für den Einschlag der Glutkrone am Helden gewählt. Der neue Eintrag `zauber_einschlag` erklingt nur bei einem Treffer des Feuerstrahls, beim Ausweichen bleibt die Entladung allein hörbar. Felsbruch, Nahkampfklänge und Kampfwerte bleiben unverändert.

## 21. Dezember 2026, Bewegungsstudie des Imps

In der separaten Vorschau bremst der Imp tiefer ab und federt die Landung mit versetzten Beinen ab. Beim ersten Hieb dreht sich die Schulterachse zwischen zwei Bildern bei 60 Bildern pro Sekunde um höchstens 16° statt 46°, der Blick bleibt beim Gegner. Alle fünf Hiebe erreichen nach 0,30 Sekunden die bisherige Handposition, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Nahkampfhieb des Hexers mit Mirelo

Beim Krallenschnitt (B) ist der Unterschied zwischen Treffer und Fehlschlag deutlicher als beim bisherigen Hieb (A). Die Glutklaue (C) knistert auch dann nach, wenn der Hieb ins Leere geht. Alle drei Schwünge sind gleich laut, der Treffer verursacht jeweils 4 Schaden. Im Spiel bleibt A aktiv.

## 21. Dezember 2026, Glutklaue im Spiel

Der Inhaber hat die Glutklaue (C) für den Nahkampfhieb des Hexers gewählt. Das Knistern ist bei jedem Schwung hörbar, der Aufprall nur beim Treffer. Die Tonspur beider Hiebe stimmt mit Hörprobe C überein, der Schaden bleibt bei 4.

## 21. Dezember 2026, Gesicht des Imps

In der separaten Vorschau wirken die Schlitzpupillen, die kantigen Wangen und die längeren Fangzähne aus der Nähe räuberischer. In der Spielkamera sind die Gesichtszüge kaum einzeln zu erkennen, die Warnfläche bleibt klar sichtbar. Posen und Kampfwerte stimmen in allen 572 Bildern mit der Bewegungsstudie überein.

## 21. Dezember 2026, Schmerzenslaut des Hexers mit Mirelo

Der Schwerttreffer überdeckt den bisherigen Laut (A) teilweise. Das tiefe Grollen (B) passt zur Beschwörungsstimme, der heisere Aufschrei (C) hebt sich am deutlichsten vom Schwert ab. Bei gleicher Lautheit der drei Stimmen verliert der Hexer jeweils 10 von 20 Leben, im Spiel bleibt A aktiv.

## 21. Dezember 2026, Imp nach der Gesichtsreferenz aus T77

Der Inhaber bevorzugt das Original gegenüber der Variante mit Schlitzpupillen. In der separaten Vorschau nach `imp_gesicht_s168406.png` greifen die Zähne versetzt ineinander, die roten Augen liegen tief unter den Brauen. Der Unterschied ist vor allem aus der Nähe sichtbar, Bewegungen und Kampfwerte bleiben gleich.

## 21. Dezember 2026, Aufschrei im Spiel

Der Inhaber hat den Aufschrei (C) als Schmerzenslaut des Hexers gewählt. Die Tonspur des Schwerttreffers stimmt mit Hörprobe C überein, der Aufschrei bleibt neben dem Aufprall gut hörbar. Bei Zauberabbruch und Tod entfällt der Aufschrei, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Imp im Spiel

Der Inhaber hat das Gesicht nach der Vorlage aus T77 und die flüssigeren Bewegungen freigegeben. Die linke Klaue schwingt mit, die Sprungwarnung bleibt deutlich. Bei 1,35 m Abstand bleibt in der Nahaufnahme beim ersten Treffer eine sichtbare Lücke zwischen Klaue und Held, die Kampfwerte sind unverändert.

## 21. Dezember 2026, Todesschrei des Hexers mit Mirelo

Das Original (A) klingt metallisch nach, beim Letzten Atem (B) sinkt die Stimme in ein tiefes Röcheln. Die Seelenklage (C) unterscheidet sich durch ihr langes Heulen am deutlichsten vom kurzen Aufschrei beim ersten Treffer. In allen drei Aufnahmen fällt der Hexer beim zweiten Schwerttreffer, im Spiel bleibt A aktiv.

## 21. Dezember 2026, Seelenklage im Spiel

Der Inhaber hat die Seelenklage (C) als Todesschrei des Hexers gewählt. Die Tonspur beider Schwerttreffer stimmt mit Hörprobe C überein. Stirbt der Hexer während der Beschwörung, erklingen Seelenbruch und Seelenklage ohne zusätzlichen Aufschrei.

## 21. Dezember 2026, Ausfallschritt des Imps

Bei 1,40 m Abstand schließt der Ausfallschritt in der separaten Vorschau die rund 57 cm große Lücke. Die rechte Krallenspitze berührt nach 0,30 s den Knieschutz, auch beim Folgehieb stimmt der Kontakt mit dem Schaden überein. Der Gegenschwung der linken Klaue bleibt erhalten, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Nahkampfhieb des Imps mit Mirelo

Im Original (A) bleibt ein verfehlter Hieb stumm. Der Luftschnitt (B) macht den schnellen Schwung mit einem kurzen Pfeifen hörbar, das rauere Fauchen (C) klingt tierischer. In allen drei Aufnahmen verursacht ein Treffer 6 Schaden, im Spiel bleibt A aktiv.

## 21. Dezember 2026, Fauchen im Spiel

Der Inhaber hat das Fauchen (C) für den Nahkampfhieb des Imps gewählt. Es setzt kurz vor dem Treffermoment ein und macht auch einen Hieb ins Leere hörbar. Beide Tonspuren stimmen mit Hörprobe C überein, der Treffer verursacht weiterhin 6 Schaden.

## 21. Dezember 2026, Ausfallschritt des Imps im Spiel

Der Inhaber hat den Klauenhieb mit Ausfallschritt freigegeben. Bei 1,40 m erreicht die Klaue den Knieschutz genau beim Treffer, aus der Spielkamera ist vor allem der Vorstoß zu erkennen. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Schmerzenslaut des Imps mit Mirelo

Im Original (A) hört man nur Schwert und Aufprall. Das helle Aufjaulen (B) hebt sich deutlicher vom Schwert ab, das raue Knurren (C) klingt dem Fauchen beim Angriff ähnlicher. In allen drei Aufnahmen sinkt das Leben des Imps von 30 auf 20, im Spiel bleibt A aktiv.

## 21. Dezember 2026, Übergänge des Hexers

In der separaten Vorschau bleibt die linke Hand bis zum Verblassen am Strahl. Nach dem Gegenhieb weicht der Hexer mit Blick zum Helden zurück und hebt die Hand im letzten Schritt zum nächsten Zauber. Die Kampfprotokolle stimmen in beiden Ansichten über alle 718 Bilder mit dem Original überein, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Schmerzenslaut des Imps als Raubtier oder Dämon

Der Inhaber möchte für den Imp einen tierischeren oder dämonischeren Schmerzenslaut als B und C. Beim Schwerttreffer hebt sich das helle Kreischen des Raubtiers (D) deutlicher ab als das tiefe Brüllen des Dämons (E). Beide Mischungen bleiben Hörproben, der Treffer verursacht weiterhin 10 Schaden.

Der Inhaber hat das Original (A) ohne eigenen Schmerzenslaut für den Imp gewählt, damit der Kampf akustisch übersichtlich bleibt.

## 21. Dezember 2026, Todesschrei des Imps mit Mirelo

Im Original (A) endet die Schlagfolge mit dem schweren Aufprall. Das helle Kreischen der Raubkatze (B) bricht schneller ab als das tiefe Todesrasseln (C). Beide Rufe erklingen in der Hörprobe nur beim tödlichen dritten Treffer, im Spiel bleibt A aktiv.

## 21. Dezember 2026, Raubkatze im Spiel

Der Inhaber hat die Raubkatze (B) als Todesschrei des Imps gewählt. Der Schrei hebt den tödlichen dritten Treffer von den beiden Treffern ohne Schmerzenslaut ab. Die Tonspur der Schlagfolge stimmt mit Hörprobe B überein, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Übergänge des Hexers im Spiel

Der Inhaber hat die Übergänge des Hexers in Fassung H2 freigegeben. Im Spiel bleibt die Hand beim Nachsetzen am Strahl und der Hexer weicht nach dem Gegenhieb mit Blick zum Helden zurück. Warnlinie, Kampfzeiten und Schaden bleiben gleich.

## 21. Dezember 2026, Kampfbewegungen der Nachhut

Die tiefe Wache und der bis zum Loslassen gespannte Schwertarm machen den schweren Hieb schon aus der Spielkamera erkennbar. Beim Ausweichen fängt der Veteran den flachen Satz mit einem Bein ab und zieht das andere nach. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Nahkampfhieb des Brechers mit Mirelo

Im Original (A) bleibt der Fehlschlag still. Der Luftstoß (B) lässt den Aufprall deutlicher hervortreten, während die Steinfaust (C) auch beim Fehlschlag kurz knirscht. Beide Schwünge erklingen nur in der Hörprobe, Aufprall und Kampfwerte bleiben gleich.

## 21. Dezember 2026, Lauf der Nachhut

Der Inhaber bevorzugt die 14 ursprünglichen Clips mit behutsamen Korrekturen und hat den berechneten Lauf als unnatürlich verworfen. In `Jog_Fwd` schwingen Oberkörper und Schwertarm wieder mit den Schritten mit. Beim Ausweichen rollt der Veteran ab. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Übergänge des Glutwächters

Im Original springt der Glutwächter nach dem Bodenschlag aus der Hocke in den Lauf. In der Vorschau G2 drückt er sich mit beiden Klauen ab und richtet sich zum ersten Schritt auf, während die Schwingen nachfedern. Bei unveränderten Kampfwerten berührt die Klaue den Helden bei beiden Hieben im Moment der Trefferprüfung.

## 21. Dezember 2026, Stand des Glutwächters

Dem Inhaber gefällt das Gewicht von G2, die Knie sind ihm zu stark gebeugt. In G4 rollt der hintere Fuß über die Zehen ab, die Kniebeugung zwischen den Hieben sinkt im Median von 59 auf 31 Grad und die Kampfwerte bleiben gleich. Beim Umsetzen vor dem ersten Hieb liegen beide Sohlen in Bild 373 kurz rund 1,6 cm über dem Boden, aus der Spielkamera ist das nicht erkennbar.

## 21. Dezember 2026, Glutwacht

Im Lauf schwingt der Schild ruhig mit, beim Rückhandschwung bleibt die Klinge frei. Die blaue Ausweichfärbung verdeckt beim Abrollen kurz das Schildrelief. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Schritte des Glutwächters

Dem Inhaber wirken die Schritte in G4 noch unnatürlich, weil die Füße zu dicht über dem Boden bleiben. In der Vorschau G9 führt das Knie den Schritt, die Sohle hebt sich bis zu 19,7 statt 7,8 cm und beim Umsetzen vor dem Hieb bleibt ein Fuß am Boden. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Glutwächter im Spiel

Der Inhaber hat G9 mit dem schweren Gang und den flüssigen Übergängen für das Spiel freigegeben. Der Glutwächter fängt den Bodenschlag mit beiden Klauen ab und setzt zwischen den Hieben sicher nach. Beim Zerfallen sinken die Sohlen wie bisher kurz in den Boden, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Gang des Glutwächters

Aus der Spielkamera wirkt G9 dem Inhaber zu steif. In der Vorschau G10 trägt der Glutwächter sein Gewicht mit längeren Schritten von Bein zu Bein, die Schultern drehen gegen und die Schwingen federn nach. Kampftempo und Trefferzeitpunkte bleiben gleich.

## 21. Dezember 2026, Stoß und Feuerlanze der Nachhut

Nach beiden Aktionen nimmt der Held den Schild ohne den kurzen Schlenker zur Körpermitte zurück. Die Feuerlanze geht sichtbar vom Glutkern aus. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Angriffe des Glutwächters

Dem Inhaber gefällt der schwere Gang aus G10 deutlich besser. In der Vorschau G11 fängt der Glutwächter den Bodenschlag mit beiden Klauen ab und drückt sich über die rechte wieder hoch. Die Krallenhiebe ziehen gleichmäßiger durch und treffen wie bisher im Bild der Schadensberechnung.

## 21. Dezember 2026, Glutwacht im Kampf

Weiße Funken zeigen den Block, goldene Funken und der helle Anschlag die Parade. Der Held hält den Schild mit halbem Tempo zur Maus, fängt im vorderen Bogen 70 % des Schadens ab und kann direkt aus der Deckung rollen. Die Parade hat 0,18 s Zeit und 0,5 s Sperre, für den um 50 % stärkeren Konter bleiben 0,65 s.

## 21. Dezember 2026, Glutwächter im Spiel

Der Inhaber hat G11 mit dem schweren Gang und den wuchtigeren Angriffen fürs Spiel freigegeben. Der Glutwächter fängt den Bodenschlag mit beiden Klauen ab und drückt sich über die rechte hoch. Beim Zerfallen sinken die Sohlen wie bisher kurz in den Boden, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Beinarbeit mit Glutwacht

In der Deckung steht die Nachhut aufrechter und verlagert das Gewicht beim Umsetzen auf das Standbein. Beim Konter hebt sich die hintere Ferse, der vordere Fuß fängt den Stoß ab und die Klinge trifft mit der Schadensprüfung. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Drehen in Deckung

Die Brust dreht sich zum Gegner, die Stiefel setzen nacheinander um und die Hüfte folgt. Der Held beendet den letzten Schritt auch beim Senken des Schilds und führt die Parade fließend in den Konter. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Tod des Glutwächters

In der Vorschau G12 bricht der Glutwächter nach vorn zusammen und zerfällt entlang glühender Risse. In vier Aufnahmen und 21 weiteren Ausgangsposen bleiben die Füße beim Tod über dem Boden. Kampfwerte und Zeitpunkt des Verschwindens bleiben gleich.

## 21. Dezember 2026, G12 im Spiel

Der Inhaber hat die Todesanimation des Glutwächters mit dem glühenden Zerfall aus G12 fürs Spiel freigegeben. Die rechte Klaue fängt das Gewicht ab und die Füße sinken beim Zusammenbrechen nicht mehr ein. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Brecher auf kurze Distanz

Beim Ausholen zieht der Brecher die freie Faust über den Schildrand zurück. Der Rechtshieb bleibt klar erkennbar, die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Bodenkontakt des Glutwächters

In der Vorschau G13 steht der rechte Fuß schon im ersten Bild in Schrittstellung. Bei einem tödlichen Treffer direkt nach dem Bodenschlag bleibt die linke Klaue am Boden, während die Brust zwischen die Arme sinkt. Die Kampfdaten stimmen in 64 Fällen mit G12 überein.

## 21. Dezember 2026, Brecher neben der Schwertspitze

Beim Ausholen führt der Brecher den linken Arm außen an der ruhenden Klinge vorbei. Der Ellbogen schwingt mit der Drehung des Rumpfs zurück, der Rechtshieb und alle Kampfwerte bleiben gleich.

## 21. Dezember 2026, G13 im Spiel

Der Inhaber hat beide Korrekturen am Bodenkontakt des Glutwächters freigegeben. Der rechte Fuß steht beim Antritt stabil und die linke Klaue hält beim Zusammenbrechen nach dem Bodenschlag die Last. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Linker Arm beim Hieb des Brechers

Auf engstem Raum zieht der Brecher die linke Schulter beim Ausholen leicht zurück. Unterarm und Faust schwingen frei an der Hüfte vorbei, der Rechtshieb und die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Faust beim Taumeln des Brechers

Beim Taumeln schwingt die linke Faust am Knie vorbei und nähert sich danach wieder dem Körper. Der schwere Hieb und die Kampfwerte bleiben unverändert.

## 21. Dezember 2026, Todesanimation des Brechers in der Vorschau B2

Der Brecher knickt mit festem Stand ein, stützt sich mit den Fäusten ab und zerfällt in glühende Basaltsplitter. Beim Bodenschlag sinken Fäuste und rechter Fuß schon vor dem Tod in den Boden ein. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Kampfeffekte der Nachhut

Die Klingenspur bleibt beim Abrollen am Schlagort, die Feuerlanze fliegt unabhängig vom Schild weiter und die Glutbastion bleibt vor den Bodenwarnungen lesbar. Bei sieben Gegnern tritt die diagonale Sprungwarnung des Imps kurz hinter Rundumschlag und Hexerlinien zurück. Die Kampfwerte blieben gleich, in 40 Vergleichsszenen stimmten Treffer, Positionen und Kampfzufall in allen 5.789 Bildern überein.

## 21. Dezember 2026, Zerfall des Brechers

Der Inhaber hat die Todesanimation mit feiner Glut aus B2 freigegeben. Der kurze Blitz hebt den Treffer hervor, verdeckt aber die Steinstruktur. Beim Plattenbruch bleiben die glühenden Risse sichtbar und größere Stücke fallen zu Boden. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Zusammenspiel der Dämonen

Die Sprungbahn des Imps hebt sich von beiden Druckwellen ab, die Ladefront und der Strahl des Hexers bleiben an der Kreuzung durchgehend sichtbar. Beim Ritual ist der blasse Teil der Ziellinie kurz schwer zu sehen, wenn er genau auf der Sprungbahn liegt. Die Kampfwerte blieben gleich.

## 21. Dezember 2026, Plattenbruch des Brechers

Der Inhaber hat den Plattenbruch ohne Trefferblitz für das Spiel gewählt. Die glühenden Risse bleiben beim Abstützen sichtbar, die schweren Platten fallen zu Boden und die Höllenenergie steigt auf. Die Kampfwerte bleiben gleich.

## 21. Dezember 2026, Sprungwarnung des Imps

Die roten Bahnränder und die helle Spitze bleiben beim Rundumschlag zwischen zwei Hexerlinien erkennbar. Ein Brecher verdeckt kurz einen Abschnitt, die Sprungrichtung bleibt lesbar. Warnzeit, Treffer und Kampfwerte sind unverändert.

## 22. Dezember 2026, Abnahme der Kampfeffekte

Der Inhaber hat alle 13 Kampfeffekte des Helden und die verbesserte Sprungwarnung des Imps abgenommen.

Die Kampfeffekte sind für den aktuellen Entwicklungsstand gut und sollen später erweitert werden.

Bei sieben Gegnern stieg die GPU-Zeit je Bild mit den neuen Heldeneffekten auf der Radeon RX 5500 XT im Median von 3,54 auf 3,63 ms und im 95. Perzentil von 7,27 auf 7,67 ms. Gemessen wurden je 420 Bilder ohne Filmaufnahme. Bei der Impwarnung blieb der Kampfablauf in allen 2.198 Bildern gleich. Nur die 392 Bilder mit aktiver Warnung änderten sich. Der Ton blieb bytegleich.

## 22. Dezember 2026, Bodenschläge und Kampfende

Der feste Warnrand bricht beim Aufprall auf. So bleiben die auslaufende Staubfront des Brechers und die Flammen des Glutwächters auch neben einer neuen Sprungwarnung unterscheidbar. Beim sofortigen Wechsel durch ein Tor oder ins Ritual bleibt der Fund über der Bedienhilfe lesbar. Kampfwerte und Trefferzeiten sind unverändert.

## 22. Dezember 2026, Todesanimation des Imps in der Vorschau I2

Im Sprung trägt der Schwung den Imp weiter, eine Klaue setzt zuerst auf und die Brust sinkt nach. Beim Spurt und beim Abdruck bleiben die Zehen über dem Boden. In 39 Aufzeichnungen stimmen Kampfablauf und Zeitpunkt des Zerfalls mit dem Spiel überein.

## 22. Dezember 2026, Todesanimation des Imps in der Vorschau I3

Bei Seitentreffern kippt der Imp über die Schulter auf der Fallseite. Eine Klaue fängt ihn kurz ab, dann geben Arm und Schulter nach und der Kopf sinkt tiefer als in I2. In 45 Aufzeichnungen blieb der Körper beim Fallen über dem Boden, Kampfablauf und Zerfallszeiten stimmten mit I2 überein.

## 22. Dezember 2026, 16 Dämonen im Hölleneinsatz

Bei 16 gleichzeitig kämpfenden Dämonen bleiben Warnungen, Trefferreaktionen und Zerfall im Vergleich unverändert erkennbar. Wenn alle vier Glutwächter dicht am Helden stehen, verdecken sie ihn in beiden Fassungen teilweise. Die Kampfwerte bleiben gleich.

## 22. Dezember 2026, Todesanimation des Imps im Spiel

Die abgenommene Fassung I3 ist im Spiel. Beim Abbruch des Sprungs trägt der Schwung den Imp weiter, nach einem Seitentreffer geben Stützarm und Schulter nacheinander nach. Trefferzeiten, Schaden und Zerfall bleiben unverändert.

## 22. Dezember 2026, Ton der Höllentiefen

Der Inhaber hat die gesamte Audiogestaltung der Höllentiefen einschließlich Musik und Mischung abgenommen. Die unabhängige Hörprüfung umfasste 87 Einzelklänge und Musikstücke in 16 Bereichen sowie zwölf Spielabläufe. Die höchste Signalspitze lag bei −1,5 dBTP, kein Signal übersteuerte. In den sieben Vergleichsläufen stimmten alle 5.850 geprüften Spielzustände mit dem Ausgangsstand überein.

## 22. Dezember 2026, Todesanimation des Hexers

In der Vorschau H2 knicken die Beine früher ein, die Zauberhand bleibt kurz ausgestreckt und die Krone kippt nach vorn. Bei einem weiten Anlaufschritt reicht eine Gewandspitze im Zerfall bis zu 25 mm unter den Boden, in der Nahaufnahme ohne sichtbaren Sprung. Treffer, Zauberabbruch und Zeitpunkt des Zerfalls stimmen mit dem Spiel überein.

## 22. Dezember 2026, Hexer im Spiel

Die abgenommene Todesanimation H2 ist im Spiel. Beim Zauberabbruch knicken zuerst die Beine ein, dann kippt die Krone und die linke Hand sinkt im Bogen ab. Kampfwerte und Dauer des Zerfalls sind unverändert.

## 22. Dezember 2026, Gewandsaum des Hexers

In der Vorschau H3 biegt sich der Saum beim Fallen kurz vor dem Boden nach vorn und außen. Beim weiten Anlaufschritt bleiben die Gewandspitzen rechnerisch mindestens 7 mm über dem Boden. Körperhaltung, Treffer und Zerfallszeiten stimmen in 93 Abläufen mit H2 überein.

## 22. Dezember 2026, weicherer Gewandsaum des Hexers

In H4 legt sich der Saum im Bogen über den Boden. Im vollen Lauf sinkt der stärkste Knick an der untersuchten Gewandkante 133 ms nach dem Treffer von 55,9° in H3 auf 27,5° in H4. In 93 Abläufen bleibt der Saum rechnerisch mindestens 4,18 mm über dem Boden, während Körperbewegung, Treffer und Zerfall mit H2 übereinstimmen.

## 22. Dezember 2026, Gewandsaum des Hexers im Spiel

Der Inhaber hat H4 abgenommen. Beim Fallen biegt sich der Saum in Bodennähe gleichmäßig nach vorn und außen. Auch im vollen Lauf bleiben die Gewandspitzen über dem Boden, Kniefall und Zerfall setzen wie bisher ein.

## 22. Dezember 2026, Funde, Befreiungen und Rückkehr-Ritual

Der Inhaber hat die Darstellung aller Funde, die drei Befreiungen und das Rückkehr-Ritual abgenommen. Spielregeln, Ritualzeiten und Belohnungen sind unverändert.

Beim Lauf nach oben verdeckt das Hinweisfeld der Anzeige kurz den unteren Teil eines Fundes.

## 22. Dezember 2026, Anzeige im Hölleneinsatz

Die neue Anzeige ist im Spiel, der Inhaber findet sie gut. Alle 17 Bereiche und ihr Zusammenspiel haben die unabhängige Prüfung bestanden. Unter 30 % Leben pulst der Bildrand, nach einer Parade läuft die Konterfrist als Ring um den Helden ab. Der Lebensbalken des Glutwächters ist breiter und höher, auch in der Kampf-Probe. Kampfwerte, Tasten und Abklingzeiten sind unverändert.

Im Format 1280 × 960 kann der Einsatzstand einen Befreiten verdecken, wenn der Held weit unten steht. Der Konterring ähnelt der Bodenwarnung des Brechers, zugleich waren beide in den Aufnahmen nicht zu sehen.
