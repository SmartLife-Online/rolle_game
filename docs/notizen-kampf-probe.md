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
