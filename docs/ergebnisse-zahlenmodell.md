# Ergebnisse des Zahlenmodells (Schritt 1b)

## 6. Dezember 2026: erste Kalibrierung

Aufrufe, je 1000 Welten pro Kombination, Seed 1:

```text
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --vergleich
```

### Kurzfassung

- Alle Zielwerte aus dem Umsetzungsplan gelten. Der Vorsprung von „gemischt“ vor „nur verteidigen“ erreicht die Grenze von 20 % aber nur knapp.
- Die Strategie trägt, weil Front und Hölle verschiedene Bedrohungen beantworten. Durchbrüche schließt nur ein Verteidigungseinsatz, Portale schließt nur ein Einsatz in der Hölle. Befestigung aus Höllenenergie bleibt nur erhalten, solange die Linie hält.
- Alle drei bremsenden Regeln wirken. Die Versorgung als eigene Währung braucht es für die Balance nicht.
  *Ergänzt am 7. Dezember 2026:* Überholt durch das Ergebnis vom 7. Dezember 2026 unter „Offene Entscheidungen“: Die Versorgung bleibt als automatischer Nachschub, weil der Vorsprung von „gemischt“ ohne sie auf 18 % fiele (Spielkonzept, Abschnitt 10).
- Abweichung vom Überschlag: etwa 20 Einsätze je Welt statt etwa 12, weil der Bot nie wartet.

### Zielwerte

Gemessen beim mittleren Profil auf Stufe 0, soweit nicht anders angegeben.

| Kriterium | Ziel | Ergebnis |
|---|---|---|
| Gemischt gegenüber den reinen Strategien | mindestens +20 % | 38,7 Tage gegenüber 32,2 bei „nur verteidigen“ (+20 %) und 29,5 bei „nur Hölle“ (+31 %), knapp erfüllt |
| Abstand zwischen bester und schlechtester Strategie | mindestens 30 % | 31 % |
| Dauer der ersten Welt | 35–40 Spieltage | 38,7, Median 38. Jede zehnte Welt endet vor Tag 30, jede zehnte nach Tag 49. |
| Tode je Welt | 4–6 | 4,3 |
| Siegchance auf Stufe 0 | praktisch null | schwach 0,0 %, mittel 0,0 %, stark 0,7 % |
| Siegchance stark auf Stufe 8 | etwa 10 % | 9,3 % |
| Aufholquote | etwa jede dritte | 31 % (154 von 497 Welten, die zur Halbzeit zurücklagen) |

Gegenprobe mit den Seeds 7001 und 20001: Der Vorsprung gegenüber „nur verteidigen“ beträgt +21 % und +20 %, die Aufholquote 30 % und 29 %. Die übrigen Werte ändern sich kaum.

### Alle Kombinationen

Tage und Tode sind Mittelwerte. Einsätze sind Mittelwerte, dahinter Minimum und Maximum. Sieg ist der Anteil gewonnener Welten.

| Profil | Strategie | Stufe | Tage | Tode | Einsätze | Sieg | Aufholquote |
|---|---|---|---|---|---|---|---|
| schwach | verteidigen | 0 | 30,6 | 1,2 | 10,5 (2–24) | 0,0 % | 44 % |
| schwach | Hölle | 0 | 27,3 | 4,3 | 10,8 (5–20) | 0,0 % | 32 % |
| schwach | gemischt | 0 | 33,5 | 4,7 | 17,7 (8–30) | 0,0 % | 29 % |
| schwach | gemischt | 4 | 42,7 | 4,8 | 21,2 (8–42) | 0,0 % | 17 % |
| schwach | gemischt | 8 | 50,9 | 4,7 | 24,1 (8–49) | 0,0 % | 22 % |
| mittel | verteidigen | 0 | 32,2 | 0,8 | 10,2 (2–21) | 0,0 % | 41 % |
| mittel | Hölle | 0 | 29,5 | 3,6 | 11,5 (5–25) | 0,0 % | 33 % |
| mittel | gemischt | 0 | 38,7 | 4,3 | 19,7 (8–36) | 0,0 % | 31 % |
| mittel | gemischt | 4 | 50,8 | 4,3 | 24,5 (7–51) | 0,2 % | 23 % |
| mittel | gemischt | 8 | 59,8 | 4,1 | 28,0 (8–50) | 1,6 % | 28 % |
| stark | verteidigen | 0 | 33,6 | 0,5 | 10,0 (3–21) | 0,0 % | 60 % |
| stark | Hölle | 0 | 32,6 | 2,9 | 12,8 (5–29) | 0,0 % | 37 % |
| stark | gemischt | 0 | 46,6 | 3,6 | 23,4 (8–53) | 0,7 % | 22 % |
| stark | gemischt | 4 | 59,1 | 3,5 | 28,4 (7–60) | 3,4 % | 26 % |
| stark | gemischt | 8 | 67,6 | 3,3 | 31,8 (9–64) | 9,3 % | 31 % |

Auf jeder Stufe und bei jedem Profil überlebt „gemischt“ am längsten. Die reinen Strategien auf den Stufen 4 und 8 stehen in der vollständigen Ausgabe des Laufs.

### Was die Strategien unterscheidet

Mittleres Profil, Stufe 0. „Ohne Helden“ ist die Strategie `untaetig`, bei der der Held nur wartet.

| | ohne Helden | nur verteidigen | nur Hölle | gemischt |
|---|---|---|---|---|
| Tage | 23,8 | 32,2 | 29,5 | 38,7 |
| Durchbrüche, davon geschlossen | 6,4 / 0 | 10,2 / 6,8 | 7,5 / 0 | 10,8 / 5,9 |
| Portale geöffnet, davon geschlossen | 2,5 / 0 | 2,9 / 0 | 3,0 / 2,1 | 3,9 / 2,6 |
| Verbesserungen des Helden | 0 | 0 | 1,9 | 1,8 |
| Größte Ursache der Niederlage | Durchbrüche 86 % | Portale 49 %, Durchbrüche 34 % | Durchbrüche 97 % | Durchbrüche 77 %, Schübe 16 % |

- Ohne Helden fällt der erste Abschnitt nach etwa 24 Tagen, also hält jede der zwei Linien etwa 12 Tage. Der Held verlängert die Welt auf etwa 39 Tage.
- „Nur verteidigen“ schließt Durchbrüche, lässt aber jedes Portal offen. Damit werden Portale zur häufigsten Ursache der Niederlage. Der Held bleibt ohne Energie schwach.
- „Nur Hölle“ schließt Portale und befestigt die Front, lässt aber jeden Durchbruch bluten. In 97 % der Welten sind Durchbrüche die größte Ursache.
- „Gemischt“ gewinnt mehr Tage als beide reinen Strategien zusammen (+14,9 gegenüber +8,4 und +5,7). Befestigung aus der Hölle geht verloren, wenn eine Linie fällt. Erst Verteidigungseinsätze lassen sie wirken.
- Mehr Tage bedeuten mehr Durchbrüche und Portale. Deshalb zählt „gemischt“ davon die meisten.
- Der Fürst macht einen Unterschied: Gegen einen aggressiven Fürsten hält eine Welt im Mittel 37,3 Tage, gegen einen listigen 38,7 und gegen einen geduldigen 40,1. Die Persönlichkeit der Kirche ändert fast nichts.

### Bremsende Regeln und Versorgung

| Variante | verteidigen | Hölle | gemischt | Vorsprung gemischt | Tode | Aufholquote |
|---|---|---|---|---|---|---|
| alle Regeln | 32,2 | 29,5 | 38,7 | 20 % | 4,3 | 31 % |
| ohne kürzere Front | 29,6 | 27,4 | 35,3 | 19 % | 3,9 | 23 % |
| ohne Flüchtlinge als Rekruten | 29,6 | 27,8 | 35,6 | 21 % | 4,0 | 26 % |
| ohne Rivalen des Fürsten | 28,8 | 26,8 | 36,1 | 25 % | 4,0 | 19 % |
| ohne Versorgung | 31,0 | 28,5 | 36,6 | 18 % | 4,0 | 28 % |

- Alle drei bremsenden Regeln wirken. Ohne eine von ihnen verliert eine gemischte Welt 2,6 bis 3,4 Tage, und die Aufholquote fällt von 31 % auf 19 bis 26 %.
- Am stärksten wirken die Rivalen des Fürsten, danach die kürzere Front. Die Rivalen helfen aber auch den reinen Strategien und verkleinern so den Vorsprung von „gemischt“.
- **Versorgung:** Ohne eigene Währung kommt gleich viel Nachschub als Befestigung an die Front, unabhängig vom gehaltenen Gebiet. Eine Welt dauert dann 2,1 Tage kürzer, die Aufholquote ändert sich kaum. Ein Teil des Unterschieds entsteht, weil Einheiten bleiben und Befestigung verfällt. Für die Balance braucht es die Versorgung also nicht. Ob verlorenes Gebiet sichtbar Nachschub kosten soll, ist eine Frage des Spielgefühls. Vorschlag: Einheiten in Schritt 3 mit Energie bezahlen. Die Versorgung bleibt im Modell abschaltbar und kann später dazukommen.
  *Ergänzt am 7. Dezember 2026:* Diese Einschätzung gilt nicht mehr. Nach dem Ergebnis vom 7. Dezember 2026 unter „Offene Entscheidungen“ bleibt die Versorgung als automatischer Nachschub, denn ohne sie fiele der Vorsprung von „gemischt“ auf 18 %, unter den Zielwert (Spielkonzept, Abschnitt 10).

### Zeit und Einsätze

| Größe | Überschlag im Plan | Modell (mittel, gemischt, Stufe 0) |
|---|---|---|
| Einsätze | 6–19, im Mittel etwa 12 | 19,7 (8–36), davon 44 % Verteidigung |
| Spieltage durch Einsätze | etwa 20 | 29,9 |
| Spieltage durch Regeneration | etwa 10 | 8,8 |
| Spieltage durch Warten | etwa 5–10 | 0 |

- Der Bot wartet nie, weil jeder Einsatz mehr bringt als ein leerer Tag. Die Tage, die der Überschlag fürs Warten vorsah, füllt er mit Einsätzen. Fast die Hälfte davon sind Verteidigungseinsätze von einem Tag.
- Bei 10 bis 15 Minuten je Einsatz dauert die erste Welt damit 3,3 bis 4,9 Stunden statt der geplanten 2 bis 4. Mögliche Antworten, zu entscheiden spätestens in Schritt 3:
  - Verteidigungseinsätze kürzer machen, etwa 5 Minuten. Sie sind ohnehin ein einzelner Punkt, den der Held hält.
  - Mit einem Einsatz mehrere Tage vergehen lassen.
  - Den Spieltag als Einheit behalten und die längere Spielzeit annehmen.
- Höllentiefen der Einsätze, Tiefe 1/2/3: schwach 7/84/9 %, mittel 6/70/24 %, stark 6/55/39 %. Je besser der Spieler, desto tiefer geht er. Die Tiefe wählt sich also wie im Konzept vorgesehen nach dem Können. Portale zählen als Tiefe 2.

### Was sich gegenüber den Startwerten geändert hat

- **Durchbrüche** sind der Anlass für Verteidigungseinsätze (Spielkonzept, Abschnitt 4: „wenn eine Linie bricht“). Ein Durchbruch entsteht bei jedem Sturm und zufällig, bei gleich starkem Druck und gleich starker Verteidigung mit 7 % je Tag und Abschnitt. Er bleibt 5 Tage offen und kostet 8 Punkte am Tag, wenn der Held ihn nicht schließt. Zuerst waren Verteidigungseinsätze jeden Tag möglich. Dann bestand eine Welt fast nur aus ihnen, mit 51 Einsätzen und 2 Toden.
- **Beute** wächst steiler mit der Tiefe: 8/32/70 statt 14/26/42. Übergänge kosten 3 und 8 statt 6 und 14 Energie, die erste Verbesserung kostet 12 statt 20. Vorher ging der Bot fast nur in Tiefe 1, und der Held kaufte kaum Verbesserungen, weil die Übergänge seinen Anteil der Beute aufzehrten.
- **Befestigung:** Eine Energieeinheit ergibt 4 Punkte statt 1. Erst damit lohnt die Hölle gegenüber der Verteidigung.
- **Portale** drücken mit 25 statt 15. **Verteidigungseinsätze** reparieren 25 statt 15 Punkte.
- **Sieg:** Es braucht 11 Taten statt 8, und jede Account-Stufe bringt 12 statt 8 Startenergie. Vorher siegte das starke Profil auf Stufe 0 in 5,5 % der Welten, auf Stufe 8 in 26 %.
- **Rivalen des Fürsten:** Er zieht 25 % statt 15 % ab. Damit stieg die Aufholquote von 26 % auf 31 %.
- **Bot:** Er bewertet Einsätze als Ertrag je erwartetem Spieltag. Darin stecken die Regeneration nach einem Tod, die Kosten des Übergangs und die Beute, die bei Tod oder Misserfolg noch ankommt.

### Grenzen

- Einsätze werden ausgewürfelt. Die Quoten der Profile sind Schätzungen, bis das Spiel echte Werte aufzeichnet.
- Der Bot entscheidet Tag für Tag nach festen Regeln. Echte Spieler planen weiter voraus, verteilen Energie anders und warten vielleicht doch.
- Durchbrüche sind in fast allen Strategien die größte Ursache der Niederlage. Die Balance hängt deshalb stark daran, wie schwer Verteidigungseinsätze im Spiel wirklich sind.
- Die Zielwerte gelten nur knapp, und es gibt einen Zielkonflikt. Mehr Wirkung der Hölle vergrößert den Vorsprung von „gemischt“, senkt aber die Aufholquote: Mit jeder gefallenen Linie geht Befestigung verloren, ein Rückstand verstärkt sich also. Stärkere Bremsen heben die Aufholquote, helfen aber auch den reinen Strategien. Wer Werte ändert, prüft mehrere Seeds.
- Die Account-Stufen sind Platzhalter: Startenergie, Kraft und günstigere Übergänge.

### Offene Entscheidungen

1. Einsatzzahl und Spielzeit der ersten Welt (siehe „Zeit und Einsätze“).
2. Versorgung als eigene Währung oder Einheiten gegen Energie.
3. Durchbrüche als zentrale Mechanik bestätigen: Sie entscheiden, wann Verteidigen richtig ist.

**Ergebnis vom 7. Dezember 2026**, entschieden vom Inhaber:

1. Verteidigungseinsätze dauern etwa 5 Minuten, Einsätze in der Hölle weiter 10 bis 15. Der Spieltag bleibt die Einheit. Damit dauert die erste Welt 2,6 bis 3,5 Stunden in Einsätzen und mit dem Strategie-Teil 3,2 bis 4,4 Stunden. Die Schätzung liegt damit teilweise über dem Ziel von zwei bis vier Stunden, um bis zu 0,4 Stunden. Schritt 3 prüft das mit echten Zeiten. Regeln und Werte des Modells ändern sich nicht. Spielkonzept, Abschnitt 7.
2. Die Versorgung bleibt, aber als automatischer Nachschub statt als Währung, die der Spieler ausgibt. So rechnet das Modell bereits. Abschalten wurde verworfen, weil der Vorsprung von „gemischt“ dann auf 18 % fällt, unter den Zielwert von 20 %. Die 18 % stammen aus einem einzigen Lauf mit Seed 1 (`--vergleich`, 1000 Welten, Tabelle oben). Andere Seeds sind für diese Variante nicht geprüft. Spielkonzept, Abschnitt 10.
3. Durchbrüche sind als zentrale Mechanik bestätigt. Spielkonzept, Abschnitt 4.

Dazu entschied der Inhaber eine neue Regel: Der Held kann in der Hölle angekettete Gefallene befreien, die an der Front kämpfen. Sie ergänzen den Nachschub aus der Versorgung. Sehr selten ist ein Offizier der Nachhut darunter. Die Regel ist noch nicht im Modell, das prüft Ticket T12. Spielkonzept, Abschnitte 4 und 10.
*Ergänzt am 8. Dezember 2026:* Die Regel ist im Modell, siehe unten.

## 8. Dezember 2026: Befreite Gefallene

Grund: Die Regel aus Konzept 4 und 10 kommt ins Modell, bevor sie ins Spiel kommt (Ticket T12).

Aufrufe, je 1000 Welten pro Kombination:

```text
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --seed 1
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --seed 7001
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --seed 20001
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --vergleich
```

„Ohne Regel“ ist derselbe Lauf mit `--ohne befreite`. Bei allen drei Seeds stimmt seine CSV in allen bisherigen Spalten mit dem Stand vor der Regel überein.

### Kurzfassung

- Mit der Regel gelten alle Zielwerte, bei allen drei Seeds.
- Die Regel kippt die Entscheidung zwischen Front und Hölle nicht. „Nur Hölle“ gewinnt 0,3 bis 0,4 Tage, „gemischt“ 0,6 bis 1,0. Der Vorsprung von „gemischt“ vor „nur verteidigen“ wächst von 20 bis 21 % auf 22 bis 24 %.
- Die Dauer der ersten Welt liegt mit 39,3 bis 39,8 Tagen knapp unter der oberen Grenze von 40. Bei zwei von drei weiteren Seeds liegt sie knapp darüber (siehe „Streuung über weitere Seeds“).
- Als bremsende Regel wirkt sie schwach: Die Aufholquote ändert sich um −1 bis +5 Punkte in denselben Welten.

### Die Regel im Modell

- Fällt eine Linie, wächst der Vorrat Gefangener um 20 Stärkepunkte (`gefangene_je_linie`).
- Ein erfolgreicher Einsatz in der Hölle befreit je nach Tiefe 20, 35 oder 50 % des Vorrats (`befreiung_anteil`), bei jeder Einsatzart. Die Befreiten verstärken sofort die eigenen Truppen des Abschnitts, der Verstärkung am dringendsten braucht.
- Der Bot rechnet die erwartete befreite Stärke mal `bot_staerkewert` zum Wert eines Einsatzes in der Hölle.
- Bewusst vereinfacht: Der Vorrat wächst nur mit gefallenen Linien, nicht mit dem täglichen Verschleiß der Truppen. Der seltene Offizier der Nachhut fehlt im Modell.
- Im Mittel kommen je Welt 37 bis 38 Stärkepunkte Befreite an der Front an, bei „nur Hölle“ 41 (mittel, Stufe 0). Das entspricht etwa drei Einheiten aus der Versorgung.

### Zielwerte mit und ohne Regel

Mittleres Profil auf Stufe 0, soweit nicht anders angegeben. Je Zelle: ohne Regel → mit Regel.

| Kriterium | Ziel | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---|---|---|
| Tage „gemischt“ | 35–40 | 38,7 → 39,3 | 38,9 → 39,8 | 38,7 → 39,7 |
| Tage „nur verteidigen“ | | 32,2 → 32,2 | 32,2 → 32,2 | 32,1 → 32,1 |
| Tage „nur Hölle“ | | 29,5 → 29,9 | 29,8 → 30,1 | 29,5 → 29,8 |
| Vorsprung „gemischt“ vor „nur verteidigen“ | mindestens +20 % | +20 % → +22 % | +21 % → +24 % | +20 % → +23 % |
| Vorsprung „gemischt“ vor „nur Hölle“ | mindestens +20 % | +31 % → +31 % | +31 % → +32 % | +31 % → +33 % |
| Abstand beste zu schlechtester Strategie | mindestens 30 % | 31 % → 31 % | 31 % → 32 % | 31 % → 33 % |
| Tode je Welt | 4–6 | 4,3 → 4,4 | 4,3 → 4,4 | 4,2 → 4,4 |
| Aufholquote | 25–42 % | 31 % (154/497) → 30 % (67/222) | 30 % (149/495) → 28 % (58/209) | 29 % (142/492) → 29 % (69/236) |
| Höchste Siegchance auf Stufe 0 | höchstens 1 % | 0,7 % → 0,7 % | 0,5 % → 0,8 % | 0,5 % → 0,2 % |
| Siegchance stark auf Stufe 8 | 7–13 % | 9,3 % → 10,8 % | 9,5 % → 11,8 % | 10,4 % → 10,8 % |

### Aufholquote

Die Aufholquote aus dem Lauf vergleicht mit und ohne Regel verschiedene Gruppen. Mit der Regel dauert die Welt länger, die Halbzeit rückt von Tag 19 auf Tag 20, und der Median der gefallenen Linien steigt von 1 auf 2. Zurück liegt dann erst, wer drei Linien verloren hat, statt zwei. Deshalb halbiert sich die Zahl der zurückliegenden Welten.

Für dieselben Welten gerechnet, aus den CSV-Dateien (`linien_halbzeit`, `tage`): Gezählt werden die Seeds, die ohne Regel zur Halbzeit mindestens 2 bzw. 3 Linien verloren haben (mittel, gemischt, Stufe 0). Aufgeholt hat in jeder Variante, wer die eigene mittlere Dauer erreicht.

| Ohne Regel zur Halbzeit verloren | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---|---|
| mindestens 2 Linien | 31 % → 31 % | 30 % → 32 % | 29 % → 30 % |
| mindestens 3 Linien | 27 % → 32 % | 27 % → 26 % | 26 % → 29 % |

Die Regel hebt die Aufholquote also meist leicht. Der Sprung der Gruppe zeigt aber, dass das Maß grob ist: Bei Ständen von 0 bis 4 Linien, 4 nur in Einzelfällen, entscheidet ein Tag Verschiebung, welche Welten zählen.

### Bremsende Regeln und Versorgung, mit Befreiten

Seed 1. Die übrigen Zeilen enthalten jetzt die Befreiten und weichen deshalb von der Tabelle vom 6. Dezember ab.

| Variante | verteidigen | Hölle | gemischt | Vorsprung gemischt | Tode | Aufholquote |
|---|---|---|---|---|---|---|
| alle Regeln | 32,2 | 29,9 | 39,3 | 22 % | 4,4 | 30 % |
| ohne kürzere Front | 29,6 | 28,1 | 35,9 | 21 % | 4,0 | 30 % |
| ohne Flüchtlinge als Rekruten | 29,6 | 28,1 | 36,7 | 24 % | 4,1 | 27 % |
| ohne Rivalen des Fürsten | 28,8 | 27,2 | 37,0 | 28 % | 4,1 | 24 % |
| ohne Versorgung | 31,0 | 29,1 | 37,3 | 20 % | 4,1 | 27 % |
| ohne Befreite | 32,2 | 29,5 | 38,7 | 20 % | 4,3 | 31 % |

Ohne Versorgung erreicht der Vorsprung von „gemischt“ mit den Befreiten 20 % statt 18 %.

### Werte

Abgestimmt wurden nur die Werte der Regel. Zuerst mit Seed 1 beim mittleren Profil auf Stufe 0:

| `gefangene_je_linie` | `befreiung_anteil` | Tage gemischt | Vorsprung vor verteidigen | Zielwerte |
|---|---|---|---|---|
| 10 | 10/20/30 % | 38,9 | +21 % | alle ✓ |
| 10 | 20/35/50 % | 39,0 | +21 % | alle ✓ |
| 20 | 20/35/50 % | 39,3 | +22 % | alle ✓, gewählt |
| 30 | 30/50/70 % | 40,5 | +26 % | Dauer ✗ |

Die Regel verlängert die Welt und vergrößert den Vorsprung von „gemischt“. Die obere Grenze der Dauer begrenzt sie: Stärkere Werte als die gewählten verlangen eine Neukalibrierung bestehender Werte.

Der halbe Wert, 10 Stärkepunkte je Linie, besteht die vollen Läufe mit den drei Seeds nicht: Bei Seed 1 siegt das starke Profil auf Stufe 0 in 1,3 % der Welten (Ziel höchstens 1 %), bei Seed 7001 beträgt die Aufholquote 18 % (37 von 210). Bei gleicher Grenze von 3 Linien liegt sie dort ebenfalls niedriger: 18 % gegenüber 27 % ohne Regel und 28 % mit 20 Stärkepunkten. Streuung ist eine mögliche Ursache, weil der größere Wert die Verfehlungen nicht zeigt. Belegt ist das nicht.

### Streuung über weitere Seeds

Gegenprobe mit den Seeds 30001, 40001 und 50001, mittleres Profil auf Stufe 0, je 1000 Welten. Je Zelle: ohne Regel / 10 / 20 Stärkepunkte je Linie.

| Seed | Tage gemischt | Vorsprung vor verteidigen | Aufholquote |
|---|---|---|---|
| 30001 | 38,9 / 39,7 / 40,1 ✗ | +21 % / +23 % / +24 % | 29 % / 29 % / 27 % |
| 40001 | 38,1 / 38,5 / 39,3 | +18 % ✗ / +19 % ✗ / +22 % | 22 % ✗ / 27 % / 26 % |
| 50001 | 38,8 / 39,4 / 40,0 ✗ | +20 % / +22 % / +24 % | 26 % / 27 % / 26 % |

- Über alle sechs Seeds dauert die Welt ohne Regel im Mittel 38,7 Tage, mit dem gewählten Wert 39,7. Bei zwei der drei weiteren Seeds liegt die Dauer knapp über 40.
- Schon ohne die Regel verfehlt Seed 40001 zwei Zielwerte. Über die sechs Seeds schwankt die Dauer ohne Regel um bis zu 0,8 Tage und der Vorsprung um bis zu drei Punkte. Die Zielwerte liegen näher an ihren Grenzen als diese Streuung.
- Der Kurzlauf aus AGENTS.md (200 Welten, Seed 1) zeigt mit der Regel 40,4 Tage und damit ✗ bei der Dauer, ohne Regel 39,1. Maßgeblich sind die vollen Läufe.

### Offene Entscheidungen

1. Ob „Gefangene befreien“ eine eigene Einsatzart wird. Im Modell befreit jeder erfolgreiche Einsatz in der Hölle nebenbei. Der Anteil der Einsatzarten ändert sich dadurch kaum (Verteidigung 45 % statt 44 %).
2. Ob die Dauer der ersten Welt neu kalibriert wird. Die Regel schiebt sie um etwa einen Tag an die obere Grenze. Abhilfe wäre ein kleinerer Wert der Regel oder eine Neukalibrierung bestehender Werte in einem eigenen Ticket.

**Ergebnis vom 8. Dezember 2026**, entschieden vom Inhaber: Zu 1. Befreit wird nebenbei, ohne eigene Einsatzart. So rechnet das Modell bereits. Spielkonzept, Abschnitt 4. Zu 2. Die Dauer der ersten Welt wird jetzt nicht neu kalibriert. Das gehört zur späteren Feinabstimmung, zuerst entsteht die grobe Basis. Regeln und Werte bleiben wie gemessen.

## 9. Dezember 2026: Verbesserungen je Welt

Gemessen für den Heldenausbau (Umsetzungsplan, Teil 4a), ohne Änderung an Regeln oder Werten. Je Profil 300 Welten mit den Seeds 1 bis 300, Strategie „gemischt“, Stufe 0.

| Profil | Verbesserungen je Welt | Eigene Energie am Ende |
|---|---|---|
| schwach | 0,95 | 12,5 |
| mittel | 1,75 | 15,6 |
| stark | 3,24 | 19,4 |

Die erste Verbesserung kostet 12 Energie, jede weitere 6 mehr (`verbesserung_kosten`, `verbesserung_steigerung`). Für ein Stufensystem mit acht bis zehn Stufen je Welt sind die Schritte zu grob. Ticket T32 teilt sie feiner.

## 10. Dezember 2026 – Heldenstufen und Punkte (T32)

Teil 4a teilt die bisherigen Verbesserungen in kleinere Käufe. Der erste Aufstieg kostet 2,3 eigene Energie, jeder weitere 0,4 mehr. Vier Stufen bringen die Wirkung einer bisherigen Verbesserung und kosten zusammen 1,5 Rückhalt. Jede Account-Stufe gibt zwei Startstufen. Pro Heldenstufe stehen zwei Attributpunkte und ein Talentpunkt zur Verfügung.

### Kaufkraft am Thron

Auf Account-Stufe 0 kaufen die 10 Startenergie an Tag 1 drei Stufen für 8,1 Energie (bisher null). Der gemischte Bot hält 8 Energie für den Übergang in Tiefe 3 zurück und kauft deshalb an Tag 1 keine Stufe.

Mittleres Profil, Account-Stufe 0. Die Erfolgschance gilt bei überlebtem Einsatz. Erfolg und Tod stehen jeweils in Prozent in der Reihenfolge Verteidigung, Höllentiefe 1, 2 und 3.

| Energiebudget | Modell | Stufen bzw. Verbesserungen | Ausgegeben | Erfolg | Tod | Verteidigungsstärke |
|---:|---|---:|---:|---|---|---:|
| 12 | alt | 1 | 12 | 88 / 91 / 81 / 65 | 7,36 / 18,40 / 32,20 / 46,00 | 43,2 |
| 12 | neu | 4 | 11,6 | 88 / 91 / 81 / 65 | 7,36 / 18,40 / 32,20 / 46,00 | 43,2 |
| 30 | alt | 2 | 30 | 91 / 94 / 84 / 68 | 6,77 / 16,93 / 29,62 / 42,32 | 46,4 |
| 30 | neu | 8 | 29,6 | 91 / 94 / 84 / 68 | 6,77 / 16,93 / 29,62 / 42,32 | 46,4 |

### Volle Läufe

Je Seed 1.000 Welten je Kombination aus drei Profilen, drei Strategien und den Account-Stufen 0, 4 und 8. Die Angaben zur ersten Welt gelten für das mittlere Profil mit gemischter Strategie auf Account-Stufe 0.

| Kriterium | Ziel | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---:|---:|---:|
| Mittlere Heldenstufe | 8–10 | 9,578 | 9,977 | 9,811 |
| Spieltage der ersten Welt | 35–40 | 40,015 ✗ | 40,716 ✗ | 40,691 ✗ |
| Vorsprung vor reiner Verteidigung | ≥ 20 % | 23 % | 25 % | 26 % |
| Vorsprung vor reiner Hölle (zugleich Abstand beste zu schlechtester Strategie) | ≥ 20 % bzw. ≥ 30 % | 33 % | 33 % | 34 % |
| Tode je Welt | 4–6 | 4,35 | 4,32 | 4,33 |
| Aufholquote | 25–42 % | 29 % (61/213) | 27 % (54/201) | 29 % (65/228) |
| Höchste Siegquote auf Account-Stufe 0, gemischt | ≤ 1 % | 1,0 % | 0,7 % | 0,5 % |
| Siegquote stark, gemischt, Account-Stufe 8 | 7–13 % | 12,0 % | 13,6 % ✗ | 12,8 % |

Die erste Welt überschreitet bei allen drei Seeds die Obergrenze von 40 Tagen. Bei Seed 7001 überschreitet auch die Siegquote auf Account-Stufe 8 ihr Ziel.

Mit allen Regeln steigt die Dauer der ersten Welt bei Seed 1 von 39,3 Tagen (8. Dezember) auf 40,0 Tage. Für dieselben 300 Welten wie am 9. Dezember entsprechen die 9,51 neuen Heldenstufen im Mittel 2,38 bisherigen Verbesserungen, zuvor waren es 1,75. Der Held behält am Weltende im Mittel 8,96 Energie, zuvor 15,59. Der gemischte Bot reserviert davon beim Kaufen 8 Energie für den Übergang. Die feineren Preise lassen ihn also mehr Energie in Stärke umsetzen, bei annähernd gleicher Wirkung je ausgegebener Energie.

Der Vergleichslauf mit den bisherigen Aufstiegswerten bestätigt den Effekt auch für die überschrittene Siegquote. Bei Seed 7001 (stark, gemischt, Account-Stufe 8, je 1.000 Welten) steigt der Gegenwert am Weltende von 10,31 auf 10,64 Verbesserungen und die Zahl der Siege von 118 auf 136.

Der Kurzlauf mit 200 Welten je Strategie (Seed 1) ergibt 10,11 Heldenstufen und 40,54 Spieltage für die erste Welt.

### Reichweite der 15 Talentpunkte

Höchste Heldenstufe am Weltende über alle drei Strategien, einschließlich Startstufen. Jede Stufe entspricht einem Talentpunkt.

| Profil und Account-Stufe | Seed 1 | Seed 7001 | Seed 20001 |
|---|---:|---:|---:|
| Stark, Account 0 | 37 | 42 | 37 |
| Alle Profile, Account 4 | 50 | 52 | 51 |
| Alle Profile, Account 8 | 60 | 62 | 63 |

Eine Welt kann bereits auf Account-Stufe 0 für alle 15 Talente reichen, bei jedem der drei Profile. Mit gemischter Strategie erreicht das starke Profil die Schwelle dort in 55,8 / 58,1 / 56,3 % der Welten. Auf Account-Stufe 4 erreichen sie alle gemischten Welten, auf Account-Stufe 8 liefern allein die 16 Startstufen genug Punkte. Das Ziel aus Plan 4a ist damit verfehlt.

### Vergleich der bremsenden Regeln

Mittleres Profil, Account-Stufe 0, 1.000 Welten je Strategie und Variante. Jede Zelle enthält die Werte der Seeds 1 / 7001 / 20001. Der Vorsprung bezieht sich auf die bessere der beiden reinen Strategien.

| Variante | Tage gemischt | Vorsprung gemischt | Tode | Aufholquote |
|---|---|---|---|---|
| Alle Regeln | 40,0 / 40,7 / 40,7 | 23 / 25 / 26 % | 4,3 / 4,3 / 4,3 | 29 / 27 / 29 % |
| Ohne kürzere Front | 36,6 / 37,5 / 37,2 | 22 / 25 / 25 % | 3,9 / 4,0 / 4,0 | 29 / 26 / 24 % |
| Ohne Flüchtlinge | 37,2 / 38,0 / 37,9 | 24 / 27 / 27 % | 4,0 / 4,0 / 4,0 | 27 / 24 / 28 % |
| Ohne Rivalen des Fürsten | 37,7 / 38,1 / 38,0 | 29 / 30 / 31 % | 4,1 / 4,1 / 4,0 | 22 / 19 / 20 % |
| Ohne Versorgung | 37,6 / 38,5 / 37,8 | 20 / 23 / 21 % | 4,1 / 4,0 / 4,1 | 29 / 31 / 29 % |
| Ohne Befreite | 39,2 / 39,8 / 39,5 | 21 / 22 / 22 % | 4,2 / 4,2 / 4,2 | 24 / 24 / 30 % |

## 10. Dezember 2026 – Gegenstände und Ausrüstung (T38)

Grund: Die Ausrüstung aus Konzept 6 und Plan 4a kommt ins Modell, bevor sie ins Spiel kommt.

### Die Regel im Modell

- Ein erfolgreicher, gewürfelter Einsatz in der Hölle bringt dem Bot je nach Tiefe mit 30, 45 oder 60 % einen Gegenstand (`gegenstand_chance`), bei jeder Einsatzart. Er stammt aus Reihe 2 seiner Tiefe (`gegenstand_reihe`) und hat damit Güte 2, 4 oder 6.
- Ein Gegenstand gehört auf einen von vier Plätzen und trägt je nach Seltenheit einen, zwei oder drei Boni (60, 30 und 10 %). Jeder Bonus bringt 1 bis 6 Punkte, je nach Güte (`GEGENSTAND_SPANNEN`). Der Wert ist die Summe der Punkte.
- Der Bot legt am Thron je Platz den Gegenstand mit dem höchsten Wert an.
- Jeder angelegte Bonuspunkt zählt als halbe Heldenstufe an wirksamer Kraft (`ausruestung_kraft_je_punkt`), so viel wie ein Attributpunkt. Die wirksame Kraft steht in Erfolg, Tod, Fürstenkampf, Endkampf und Verteidigungsstärke, nicht in den Kosten des Aufstiegs.
- Bewusst vereinfacht: Der Bot verliert beim Tod keinen Fund, denn er findet nur bei Erfolg. Er rechnet die Aussicht auf einen Gegenstand nicht in die Wahl des Einsatzes ein.

### Zielwerte mit und ohne Regel

Je Seed 1.000 Welten je Kombination. Mittleres Profil, gemischt, Account-Stufe 0, soweit nicht anders angegeben. Je Zelle: ohne Regel → mit Regel. „Ohne Regel“ ist der Stand vom selben Tag nach T32.

| Kriterium | Ziel | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---|---|---|
| Spieltage der ersten Welt | 35–40 | 40,0 ✗ → 42,4 ✗ | 40,7 ✗ → 42,6 ✗ | 40,7 ✗ → 41,9 ✗ |
| Vorsprung vor reiner Verteidigung | ≥ 20 % | 23 % → 31 % | 25 % → 31 % | 26 % → 29 % |
| Vorsprung vor reiner Hölle (zugleich Abstand beste zu schlechtester Strategie) | ≥ 20 % bzw. ≥ 30 % | 33 % → 37 % | 33 % → 36 % | 34 % → 36 % |
| Tode je Welt | 4–6 | 4,3 → 4,2 | 4,3 → 4,2 | 4,3 → 4,1 |
| Aufholquote | 25–42 % | 29 % (61/213) → 27 % (70/257) | 27 % (54/201) → 25 % (65/259) | 29 % (65/228) → 25 % (64/253) |
| Höchste Siegquote auf Account-Stufe 0, gemischt | ≤ 1 % | 1,0 % → 2,4 % ✗ | 0,7 % → 2,5 % ✗ | 0,5 % → 2,7 % ✗ |
| Siegquote stark, gemischt, Account-Stufe 8 | 7–13 % | 12,0 % → 17,9 % ✗ | 13,6 % ✗ → 20,6 % ✗ | 12,8 % → 20,4 % ✗ |
| Mittlere Heldenstufe | etwa 8–10 (Plan 4a) | 9,6 → 10,8 | 10,0 → 11,0 | 9,8 → 10,6 |

Mit der Regel sind bei allen drei Seeds verfehlt: die Dauer der ersten Welt, die Siegquote auf Account-Stufe 0 (starkes Profil) und die Siegquote des starken Profils auf Account-Stufe 8. Die Aufholquote liegt bei zwei Seeds an der unteren Grenze. Die mittlere Heldenstufe steigt über die zehn aus Plan 4a, weil längere Welten mehr Energie bringen. Die Werte bleiben unverändert.

### Funde und angelegte Ausrüstung

Strategie gemischt, Mittel je Welt am Weltende. Je Zelle die Seeds 1 / 7001 / 20001.

| Profil und Account-Stufe | Gefundene Gegenstände | Angelegte Bonuspunkte | Als Heldenstufen | Heldenstufe |
|---|---|---|---|---|
| schwach, 0 | 1,8 / 1,8 / 1,8 | 6,4 / 6,7 / 6,6 | 3,2 / 3,3 / 3,3 | 6,4 / 6,5 / 6,5 |
| mittel, 0 | 3,1 / 3,1 / 3,0 | 10,9 / 11,0 / 10,7 | 5,5 / 5,5 / 5,3 | 10,8 / 11,0 / 10,6 |
| stark, 0 | 5,2 / 5,2 / 5,2 | 16,8 / 17,2 / 16,6 | 8,4 / 8,6 / 8,3 | 17,1 / 17,6 / 17,3 |
| stark, 8 | 9,0 / 9,3 / 9,1 | 25,6 / 25,8 / 25,7 | 12,8 / 12,9 / 12,9 | 43,9 / 44,2 / 44,3 |

Auf Account-Stufe 0 bringt die Ausrüstung am Weltende etwa halb so viel Kraft wie die Stufen. Beim mittleren Profil trägt der Held in 90 % der Welten mindestens einen Gegenstand. Wer nur verteidigt, findet keinen.

### Vergleich der Regeln

Mittleres Profil, Account-Stufe 0, 1.000 Welten je Strategie und Variante. Je Zelle die Seeds 1 / 7001 / 20001. Der Vorsprung bezieht sich auf die bessere der beiden reinen Strategien.

| Variante | Tage gemischt | Vorsprung gemischt | Tode | Aufholquote |
|---|---|---|---|---|
| Alle Regeln | 42,4 / 42,6 / 41,9 | 31 / 31 / 29 % | 4,2 / 4,2 / 4,1 | 27 / 25 / 25 % |
| Ohne kürzere Front | 38,4 / 38,5 / 38,1 | 28 / 28 / 28 % | 3,9 / 3,8 / 3,8 | 22 / 25 / 21 % |
| Ohne Flüchtlinge | 39,2 / 39,3 / 39,1 | 31 / 32 / 31 % | 4,0 / 3,9 / 3,9 | 21 / 20 / 21 % |
| Ohne Rivalen des Fürsten | 39,6 / 39,8 / 39,5 | 35 / 36 / 36 % | 3,9 / 4,0 / 3,9 | 15 / 11 / 6 % |
| Ohne Versorgung | 39,4 / 40,4 / 39,5 | 26 / 29 / 27 % | 4,0 / 4,0 / 4,0 | 23 / 29 / 22 % |
| Ohne Befreite | 41,1 / 41,0 / 40,7 | 27 / 26 / 26 % | 4,1 / 4,1 / 4,0 | 22 / 26 / 19 % |
| Ohne Ausrüstung | 40,0 / 40,7 / 40,7 | 23 / 25 / 26 % | 4,3 / 4,3 / 4,3 | 29 / 27 / 29 % |

Die Ausrüstung verlängert die gemischte Welt um 1,2 bis 2,4 Tage und hebt den Vorsprung vor den reinen Strategien um 3 bis 8 Punkte, weil nur Einsätze in der Hölle Gegenstände bringen. „Nur Hölle“ gewinnt 0,5 bis 0,8 Tage.

### Abgeschaltete Regel

Mit `--ohne ausruestung` gleicht die CSV in allen 37 bisherigen Spalten Zeile für Zeile dem Stand vor T38: beim kurzen Lauf mit Seed 1 (600 Welten) und beim vollen Lauf mit Seed 1 (27.000 Welten). Neu sind die Spalten `gegenstaende` und `ausruestung`.

Der kurze Lauf mit Seed 1 ergibt mit der Regel 42,2 Spieltage und 10,4 Heldenstufen für die erste Welt, ohne sie 40,5 und 10,1.

## 10. Dezember 2026 – Fünftes Bollwerk-Talent (T42)

Die Talentgrenze für Bollwerk steigt von vier auf fünf. Der Bot wählt keine Talente. Im kurzen Lauf mit Seed 1, mittlerem Profil und Account-Stufe 0 stimmen alle Ergebniszeilen mit dem Stand vor T42 überein. Die CSV mit 200 Welten je Strategie ist bytegleich.

Voller Lauf und `--vergleich` mit je 1.000 Welten je Kombination bestätigen für die Seeds 1, 7001 und 20001 die Kennzahlen aus T38. Bei allen drei Seeds bleiben dieselben Zielwerte verfehlt. Die erste Welt dauert beim mittleren Profil mit gemischter Strategie auf Stufe 0 im Mittel 41,9 bis 42,6 Spieltage (Ziel 35 bis 40). Mit starkem Profil und gemischter Strategie beträgt die Siegquote 2,4 bis 2,7 % auf Account-Stufe 0 (Ziel höchstens 1 %) und 17,9 bis 20,6 % auf Stufe 8 (Ziel 7 bis 13 %).

## 10. Dezember 2026 – Fünftes Höllenmacht-Talent (T43)

Die Talentgrenze für Höllenmacht steigt von vier auf fünf. Der Bot wählt keine Talente. Kurzer Lauf mit Seed 1, mittlerem Profil und Account-Stufe 0, voller Lauf und `--vergleich` mit je 1.000 Welten für die Seeds 1, 7001 und 20001 stimmen mit dem Stand vor T43 überein: Die CSV-Dateien sind bytegleich, die Tabellen des Vergleichs gleich.

Bei allen drei Seeds bleiben dieselben Zielwerte verfehlt wie nach T42. Die erste Welt dauert beim mittleren Profil mit gemischter Strategie auf Stufe 0 im Mittel 41,9 bis 42,6 Spieltage (Ziel 35 bis 40). Mit starkem Profil und gemischter Strategie beträgt die Siegquote 2,4 bis 2,7 % auf Account-Stufe 0 (Ziel höchstens 1 %) und 17,9 bis 20,6 % auf Stufe 8 (Ziel 7 bis 13 %).

## 10. Dezember 2026 – Getrennte Währungen (T44)

Basis und Held haben getrennte Währungen: Erz bezahlt die Befestigung, Energie die Stufen und Übergänge des Helden. Das Aufteilen der Beute entfällt. Der Bot sammelt den Anteil `bot_anteil_front` seiner gewürfelten Beute als Erz, den Rest als Energie. Die Werte bleiben unverändert.

Für die Seeds 1, 7001 und 20001 sind die CSV-Dateien des kurzen Laufs (200 Welten je Strategie, mittleres Profil, Account-Stufe 0) und des vollen Laufs (1.000 Welten je Kombination) bytegleich mit dem Stand vor T44. Auch die Tabellen von `--vergleich` mit je 1.000 Welten stimmen überein.

Bei allen drei Seeds bleiben dieselben Zielwerte verfehlt wie nach T43. Die erste Welt dauert beim mittleren Profil mit gemischter Strategie auf Stufe 0 im Mittel 41,9 bis 42,6 Spieltage (Ziel 35 bis 40). Mit starkem Profil und gemischter Strategie beträgt die Siegquote 2,4 bis 2,7 % auf Account-Stufe 0 (Ziel höchstens 1 %) und 17,9 bis 20,6 % auf Stufe 8 (Ziel 7 bis 13 %).

## 10. Dezember 2026 – Energie aus Verteidigungseinsätzen (T45)

Grund: Auch ein Verteidigungseinsatz soll dem Helden Energie bringen, weniger als ein Einsatz in der Hölle (Konzept 4).

### Die Regel im Modell

- Ein ganz gehaltener Verteidigungseinsatz bringt dem Helden `verteidigung_energie` = 2 Energie, kein Erz und keinen Gegenstand. Zum Vergleich: Ein Energieeinsatz in Tiefe 1 bringt bei Erfolg im Mittel 8 Beute, davon sammelt der Bot 3,2 als Energie.
- Im Bot-Lauf gibt es sie voll bei Erfolg, nach einem Misserfolg bleiben 40 % des Lohns (`misserfolg_beute` = 0,4). Beim Tod trägt der Held einen zufälligen Teil und verliert davon `tod_beute_verlust`, wie bei der Beute der Hölle.
- Der Bot rechnet die erwartete Energie in seine Wahl des Einsatzes ein.
- Beim Wert 0 würfelt die Welt dafür keine Zahl.

### Zielwerte vor und nach der Regel

Je Seed 1.000 Welten je Kombination. Mittleres Profil, gemischt, Account-Stufe 0, soweit nicht anders angegeben. Je Zelle: Stand nach T44 → mit 2 Energie je Verteidigung.

| Kriterium | Ziel | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---|---|---|
| Spieltage der ersten Welt | 35–40 | 42,4 ✗ → 43,2 ✗ | 42,6 ✗ → 42,9 ✗ | 41,9 ✗ → 42,7 ✗ |
| Vorsprung vor reiner Verteidigung | ≥ 20 % | 31 % → 32 % | 31 % → 31 % | 29 % → 30 % |
| Vorsprung vor reiner Hölle (zugleich Abstand beste zu schlechtester Strategie) | ≥ 20 % bzw. ≥ 30 % | 37 % → 40 % | 36 % → 37 % | 36 % → 39 % |
| Tode je Welt | 4–6 | 4,2 → 4,2 | 4,2 → 4,2 | 4,1 → 4,1 |
| Aufholquote | 25–42 % | 27 % → 26 % | 25 % → 26 % | 25 % → 29 % |
| Höchste Siegquote auf Account-Stufe 0, gemischt | ≤ 1 % | 2,4 % ✗ → 3,0 % ✗ | 2,5 % ✗ → 2,9 % ✗ | 2,7 % ✗ → 2,9 % ✗ |
| Siegquote stark, gemischt, Account-Stufe 8 | 7–13 % | 17,9 % ✗ → 22,0 % ✗ | 20,6 % ✗ → 21,2 % ✗ | 20,4 % ✗ → 23,1 % ✗ |
| Mittlere Heldenstufe | etwa 8–10 (Plan 4a) | 10,8 → 13,5 | 11,0 → 13,5 | 10,6 → 13,5 |

Kein Zielwert kippt. Verfehlt bleiben bei allen drei Seeds dieselben drei wie nach T44, alle etwas weiter vom Ziel: die Dauer der ersten Welt (42,7 bis 43,2 Spieltage), die Siegquote auf Account-Stufe 0 beim starken Profil (2,9 bis 3,0 %) und die Siegquote des starken Profils auf Account-Stufe 8 (21,2 bis 23,1 %).

Am stärksten wirkt die Regel auf die Heldenstufe: Die gemischte Welt hat etwa neun Verteidigungseinsätze (43 % von 21,9 Einsätzen), der Held erreicht damit 13,5 statt 10,6 bis 11,0 Stufen und liegt weiter über den acht bis zehn aus Plan 4a. Wer nur verteidigt, erreicht 6,9 statt 3,0 Stufen und überlebt 0,2 bis 0,5 Tage länger. „Nur Hölle“ bleibt gleich.

### Andere Höhen

Seed 1, 1.000 Welten je Kombination, mit `--setze "verteidigung_energie=…"`. Mittleres Profil, gemischt, Account-Stufe 0, soweit nicht anders angegeben.

| Energie je Verteidigung | 0 | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| Spieltage der ersten Welt | 42,4 | 42,7 | 43,2 | 43,5 | 43,6 |
| Mittlere Heldenstufe | 10,8 | 12,1 | 13,5 | 14,7 | 15,9 |
| Vorsprung vor Verteidigung / Hölle | 31 / 37 % | 31 / 38 % | 32 / 40 % | 32 / 40 % | 32 / 41 % |
| Tode je Welt | 4,2 | 4,2 | 4,2 | 4,1 | 4,1 |
| Aufholquote | 27 % | 27 % | 26 % | 25 % | 30 % |
| Siegquote stark, Account-Stufe 0 | 2,4 % | 2,5 % | 3,0 % | 3,5 % | 3,3 % |
| Siegquote stark, Account-Stufe 8 | 17,9 % | 19,0 % | 22,0 % | 21,2 % | 21,2 % |

Bei Seed 1 bringt jede Energie je Verteidigung etwa 1,3 Heldenstufen und 0,3 Spieltage. Bei diesem Seed kippt bei keiner Höhe ein weiterer Zielwert. Der Wert 1 stört das Modell am wenigsten, der Startwert 2 ist als Lohn deutlicher: Im Spiel bezahlt er fast die erste Stufe (2,3 Energie).

Ergänzung vom 11. Dezember 2026. Vollläufe mit je 1.000 Welten je Kombination prüfen, wie die Wahl der Energiehöhe bei weiteren Seeds wirkt. Die Siegquoten gelten für das starke Profil mit gemischter Strategie. Die Aufholquote steht mit Zähler und Nenner in der Tabelle, weil die Rundung auf ganze Prozent einen verfehlten Zielwert verdecken kann.

| Energie | Seed | Spieltage | Heldenstufe | Vorsprung vor Verteidigung / Hölle (%) | Tode | Aufholquote | Sieg auf Stufe 0 / 8 (%) |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 7001 | 42,7 | 12,2 | 31 / 36 | 4,2 | 26,09 % (66/253) | 2,3 / 20,1 |
| 1 | 20001 | 42,2 | 12,0 | 29 / 37 | 4,2 | 24,10 % (60/249) | 3,3 / 20,7 |
| 3 | 7001 | 43,3 | 14,7 | 31 / 38 | 4,1 | 25,32 % (79/312) | 2,6 / 21,9 |
| 3 | 20001 | 43,2 | 14,8 | 31 / 40 | 4,1 | 24,73 % (70/283) | 3,5 / 22,6 |
| 4 | 7001 | 43,5 | 15,9 | 32 / 39 | 4,1 | 23,76 % (72/303) | 3,6 / 24,0 |
| 4 | 20001 | 43,4 | 15,9 | 31 / 41 | 4,1 | 24,82 % (69/278) | 2,9 / 21,2 |

Alle sechs Vollläufe überschreiten 40 Spieltage und beide Obergrenzen für die Siegquote (1 % auf Stufe 0 und 13 % auf Stufe 8). Bei Seed 20001 bleibt die Aufholquote für alle drei Höhen unter 25 %, bei Seed 7001 für Höhe 4. Die übrigen Zielwerte aus Schritt 1b sind erfüllt. Die mittlere Heldenstufe liegt durchgehend über den etwa acht bis zehn aus Plan 4a. Auch der Ertrag einer Verteidigung mit 3 oder 4 Energie läge über dem mittleren Ertrag eines Energieeinsatzes in Tiefe 1 beim schwachen Profil (2,25).

Regelvergleich mit je 1.000 Welten pro Strategie und Variante. Angegeben sind die mittleren Spieltage der gemischten Strategie, jeweils für Seed 1 / 7001 / 20001 (mittleres Profil, Account-Stufe 0).

| Variante | 1 Energie | 3 Energie | 4 Energie |
|---|---:|---:|---:|
| Alle Regeln | 42,7 / 42,7 / 42,2 | 43,5 / 43,3 / 43,2 | 43,6 / 43,5 / 43,4 |
| Ohne kürzere Front | 38,5 / 38,8 / 38,3 | 39,2 / 39,4 / 39,2 | 39,2 / 39,6 / 39,3 |
| Ohne Flüchtlinge | 39,3 / 39,5 / 39,1 | 39,9 / 40,1 / 39,9 | 40,3 / 40,3 / 40,0 |
| Ohne Rivalen des Fürsten | 39,6 / 39,9 / 39,9 | 40,6 / 40,2 / 40,7 | 40,8 / 40,4 / 40,6 |
| Ohne Versorgung | 39,6 / 40,3 / 39,8 | 40,1 / 40,7 / 40,7 | 40,7 / 40,8 / 40,9 |
| Ohne Befreite | 41,2 / 41,3 / 41,3 | 41,7 / 41,9 / 41,9 | 41,9 / 42,0 / 42,1 |
| Ohne Ausrüstung | 40,5 / 40,7 / 40,5 | 41,4 / 41,4 / 41,5 | 41,5 / 41,7 / 41,6 |

### Vergleich der Regeln

Mittleres Profil, Account-Stufe 0, 1.000 Welten je Strategie und Variante. Je Zelle die Seeds 1 / 7001 / 20001. Der Vorsprung bezieht sich auf die bessere der beiden reinen Strategien.

| Variante | Tage gemischt | Vorsprung gemischt | Tode | Aufholquote |
|---|---|---|---|---|
| Alle Regeln | 43,2 / 42,9 / 42,7 | 32 / 31 / 30 % | 4,2 / 4,2 / 4,1 | 26 / 26 / 29 % |
| Ohne kürzere Front | 38,9 / 38,9 / 38,4 | 29 / 29 / 28 % | 3,8 / 3,8 / 3,8 | 27 / 26 / 26 % |
| Ohne Flüchtlinge | 39,6 / 39,6 / 39,4 | 31 / 32 / 32 % | 3,9 / 3,9 / 3,8 | 23 / 22 / 23 % |
| Ohne Rivalen des Fürsten | 40,2 / 40,0 / 40,3 | 36 / 36 / 37 % | 3,9 / 3,9 / 3,9 | 11 / 11 / 11 % |
| Ohne Versorgung | 39,8 / 40,4 / 40,2 | 26 / 28 / 28 % | 3,9 / 3,9 / 3,9 | 23 / 28 / 19 % |
| Ohne Befreite | 41,4 / 41,4 / 41,5 | 26 / 27 / 26 % | 4,1 / 4,1 / 4,0 | 20 / 22 / 26 % |
| Ohne Ausrüstung | 41,0 / 41,2 / 41,3 | 25 / 26 / 26 % | 4,3 / 4,3 / 4,3 | 26 / 23 / 27 % |

Die bremsenden Regeln wirken wie nach T44: Jede Variante dauert 0 bis 1 Tag länger, der Vorsprung der gemischten Strategie ändert sich um höchstens 2 Punkte.

### Ohne die Regel

Mit `--setze "verteidigung_energie=0"` ist die CSV bytegleich zum Stand nach T44: beim kurzen Lauf mit Seed 1 und beim vollen Lauf mit den Seeds 1, 7001 und 20001.

Der kurze Lauf mit Seed 1 ergibt mit der Regel 43,4 Spieltage und 13,2 Heldenstufen für die erste Welt, ohne sie 42,2 und 10,4.

## 12. Dezember 2026 – Karte und Reisezeit (T54)

Neue Trupps und Befreite starten in der Basis. Wer marschiert, fehlt in der Verteidigung. Der Bot verlegt vor einem Einsatz höchstens einen Trupp, wenn er vor dem erwarteten Fall ankommt. Nach einem gewonnenen Endkampf bleibt die Befestigung verloren. Ein erneuter Fall erzeugt keine weiteren Gefangenen aus derselben Bevölkerung.

### Wirkung auf die erste Welt

Je 1.000 Welten je Kombination und Seed. Die Tabelle zeigt das mittlere Profil mit gemischter Strategie auf Stufe 0 und die Siegquoten des starken Profils mit gemischter Strategie. Der direkte Vorgänger entspricht bei diesen Einstellungen T45. Die Klammern zeigen die Änderung gegenüber beiden Ständen, bei den Siegquoten in Prozentpunkten.

| Kennzahl | Ziel | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---:|---:|---:|
| Spieltage | 35–40 | 41,82 (−1,42) | 41,58 (−1,36) | 41,43 (−1,32) |
| Siegquote Stufe 0 | ≤ 1 % | 1,9 % (−1,1) | 1,1 % (−1,8) | 1,8 % (−1,1) |
| Siegquote Stufe 8 | 7–13 % | 10,0 % (−12,0) | 9,9 % (−11,3) | 12,0 % (−11,1) |

Die Dauer und die Siegquote auf Stufe 0 liegen bei allen Seeds über dem Ziel. Die Siegquote auf Stufe 8 erreicht jetzt das Ziel. Auch die übrigen Ziele gelten mit 4,1 Toden, 30–32 % Aufholquote und 29–31 % Vorsprung vor reiner Verteidigung sowie 36–38 % vor reiner Hölle.

### Vergleich der Regeln

Mittlere Spieltage bei `mittel/gemischt/Stufe 0`. Der Regelvergleich schaltet jeweils eine Regel ab. Die letzte Zeile ist ein zusätzlicher Lauf mit `--setze bot_verlegt=false` und aktiver Reisezeit.

| Variante | Seed 1 | Seed 7001 | Seed 20001 |
|---|---:|---:|---:|
| Alle Regeln | 41,8 | 41,6 | 41,4 |
| Ohne kürzere Front | 37,7 | 37,8 | 37,7 |
| Ohne Flüchtlinge | 38,4 | 38,4 | 38,4 |
| Ohne Rivalen | 38,8 | 38,8 | 38,6 |
| Ohne Versorgung | 38,6 | 38,9 | 38,9 |
| Ohne Befreite | 40,5 | 40,4 | 40,1 |
| Ohne Ausrüstung | 40,0 | 40,2 | 40,0 |
| Ohne Reisezeit | 42,2 | 43,0 | 42,0 |
| Ohne Verlegung | 42,1 | 42,0 | 42,0 |

Die erste Welt verkürzt sich bei allen Seeds um mehr als einen Tag. Verstärkung trifft erst nach zwei bis drei Tagen ein und verlegte Trupps fehlen sofort am Ausgangsort. Ohne Reisezeit hält die Welt je nach Seed 0,4 bis 1,4 Tage länger, ohne Verlegung 0,3 bis 0,6 Tage länger. Die Effekte überschneiden sich. Auch nach einem Sieg am Thron fehlt jetzt die bisher erhaltene Befestigung.

Ohne Reisezeit siegt das starke Profil auf Stufe 0 in 2,1 / 1,0 / 1,4 % und auf Stufe 8 in 12,9 / 12,0 / 12,7 % der Welten. Die Reisezeit allein ändert die Siegquote auf Stufe 0 je nach Seed um −0,2 bis +0,4 Prozentpunkte. Gegenüber T45 sinken beide Siegquoten bei allen Seeds.

### Referenz vor T54

Mit `--ohne reisezeit --setze bot_verlegt=false` gilt im Bot-Lauf auch die frühere Abrechnung am Thron. Die CSV-Dateien stimmen bytegleich mit dem Vorgänger überein, im Kurzlauf mit Seed 1 (600 Welten) und in allen drei Vollläufen (je 27.000 Welten). Im Kurzlauf dauert die erste Welt mit T54 41,1 statt 43,4 Tage.

## 12. Dezember 2026 – Rückmarsch und Truppenzuweisung (T54)

Marschierende Trupps brauchen Zeit für den Rückweg und tragen keinen Rückzugsverlust. Der Bot schickt Rückkehrer wieder los und berücksichtigt bei gleicher Prognose alle möglichen Herkunftsabschnitte.

Je 1.000 Welten pro Kombination und Seed, gemischte Strategie. Die Dauer gilt für das mittlere Profil auf Stufe 0, die Siegquoten für das starke Profil. In Klammern steht die Änderung gegenüber dem Vorgänger von T54 und damit auch T45, bei den Quoten in Prozentpunkten.

| Kennzahl | Ziel | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---:|---:|---:|
| Spieltage | 35–40 | 41,91 (−1,33) | 41,75 (−1,19) | 41,34 (−1,40) |
| Siegquote Stufe 0 | ≤ 1 % | 2,0 % (−1,0) | 1,2 % (−1,7) | 1,7 % (−1,2) |
| Siegquote Stufe 8 | 7–13 % | 10,3 % (−11,7) | 10,5 % (−10,7) | 12,0 % (−11,1) |

Die Dauer und die Siegquote auf Stufe 0 überschreiten bei allen Seeds das Ziel. Alle anderen Ziele sind erreicht. Gegenüber der ersten T54-Messung streut die Änderung der Dauer von −0,09 bis +0,17 Tagen, die der Siegquoten von −0,1 bis +0,1 Prozentpunkten auf Stufe 0 und von 0 bis +0,6 auf Stufe 8.

### Spieltage im Regelvergleich

| Variante | Seed 1 | Seed 7001 | Seed 20001 |
|---|---:|---:|---:|
| Alle Regeln | 41,9 | 41,8 | 41,3 |
| Ohne kürzere Front | 37,8 | 37,9 | 37,7 |
| Ohne Flüchtlinge | 38,4 | 38,5 | 38,5 |
| Ohne Rivalen | 38,9 | 38,8 | 38,6 |
| Ohne Versorgung | 38,5 | 39,0 | 38,9 |
| Ohne Befreite | 40,5 | 40,5 | 40,1 |
| Ohne Ausrüstung | 40,0 | 40,3 | 39,8 |
| Ohne Reisezeit | 42,2 | 42,9 | 41,9 |
| Ohne Verlegung (Zusatzlauf) | 42,2 | 42,1 | 42,0 |

Die erste Welt endet gegenüber T45 mehr als einen Tag früher. Verstärkung braucht zwei bis drei Tage, und verlegte Trupps fehlen während des Marschs an beiden Linien. Ohne Reisezeit dauert die Welt rund 0,3 bis 1,1 Tage länger, ohne Verlegung 0,2 bis 0,7 Tage länger. Die Effekte überschneiden sich. Auch nach einem Sieg am Thron bleibt die Befestigung verloren.

Im Kurzlauf dauert die erste Welt 41,2 statt 43,4 Tage. Mit `--ohne reisezeit --setze bot_verlegt=false` stimmen die CSV-Dateien des Kurzlaufs und der drei Vollläufe bytegleich mit dem Stand vor T54 überein (600 und dreimal 27.000 Welten).

## 12. Dezember 2026 – Arten und Konter (T55)

Soldaten, Bogenschützen und Reiter kämpfen gegen Mischungen aus Brechern, Imps und Hexern. Die Rollen ändern Verteidigung und Verschleiß. Reiter ziehen doppelt so schnell und kosten beim Produktionsstart 5 Erz, das der Bot dafür zurückhält. Frontbefehle und Prognose rechnen nur mit Leitrolle und gerundetem Heer, Portale bleiben verborgen.

Je 1.000 Welten pro Kombination und Seed, gemischte Strategie. Die Dauer gilt für das mittlere Profil auf Stufe 0, die Siegquoten für das starke Profil. In Klammern steht die Änderung gegenüber T54 und gegenüber T45, bei den Quoten in Prozentpunkten.

| Kennzahl | Ziel | Seed 1 | Seed 7001 | Seed 20001 |
|---|---|---:|---:|---:|
| Spieltage | 35–40 | 39,80 (−2,11 / −3,44) | 41,13 (−0,62 / −1,81) | 39,89 (−1,45 / −2,85) |
| Siegquote Stufe 0 | ≤ 1 % | 1,5 % (−0,5 / −1,5) | 0,9 % (−0,3 / −2,0) | 1,6 % (−0,1 / −1,3) |
| Siegquote Stufe 8 | 7–13 % | 11,9 % (+1,6 / −10,1) | 11,5 % (+1,0 / −9,7) | 11,4 % (−0,6 / −11,7) |

Verfehlt sind die Tode mit 3,9 statt 4 bis 6 bei allen Seeds, die Dauer bei Seed 7001 und die Siegquote auf Stufe 0 bei den Seeds 1 und 20001. Erreicht sind der Vorsprung der gemischten Strategie mit 26–30 % vor reiner Verteidigung und 33–38 % vor reiner Hölle, die Aufholquote mit 27–34 % und die Siegquote auf Stufe 8.

### Grund der Verschiebung

Die erste Welt endet bei zwei Seeds mehr als einen Tag früher als nach T54. Die Tabelle zeigt jede neue Regel allein, bei Seed 1 gegen die Referenz nach T54 mit 41,91 Tagen.

| Variante | Spieltage |
|---|---:|
| Nur Reitertempo 2 | 41,41 (−0,50) |
| Nur Reiteraufpreis 5 Erz | 40,17 (−1,74) |
| Nur Konter | 41,62 (−0,29) |
| Nur Sicht | 41,35 (−0,56) |
| Alle zusammen | 39,80 (−2,11) |

Den größten Teil trägt der Reiteraufpreis. Jeder dritte Trupp kostet 5 Erz, und der Bot hält dieses Erz zurück. Es fehlt der Befestigung, der es 20 Punkte brächte. Tempo, Konter und Sicht ändern die Dauer einzeln um 0,3 bis 0,6 Tage.

Die Siegquote auf Stufe 8 steigt bei zwei Seeds um 1,6 und 1,0 Punkte und sinkt beim dritten um 0,6. Sie bleibt im Ziel. Einzeln geprüft hebt nur die Sicht die Quote bei beiden Seeds 1 und 7001, um 1,4 und 2,7 Punkte: Der Bot verteilt Trupps und Befestigung dann nach der sichtbaren Lage ohne Portale. Tempo, Aufpreis und Konter ändern sie einzeln um −1,0 bis +1,5 Punkte ohne gemeinsame Richtung. Bei 1.000 Welten streut eine Quote um 10 % je Lauf um etwa einen Punkt.

### Spieltage im Regelvergleich

| Variante | Seed 1 | Seed 7001 | Seed 20001 |
|---|---:|---:|---:|
| Alle Regeln | 39,8 | 41,1 | 39,9 |
| Ohne kürzere Front | 36,1 | 36,6 | 36,4 |
| Ohne Flüchtlinge | 36,6 | 37,3 | 36,8 |
| Ohne Rivalen | 36,6 | 37,4 | 36,7 |
| Ohne Versorgung | 38,3 | 38,7 | 38,7 |
| Ohne Befreite | 38,8 | 39,3 | 38,5 |
| Ohne Ausrüstung | 38,6 | 37,9 | 38,2 |
| Ohne Reisezeit | 40,0 | 40,7 | 40,2 |
| Ohne Konter | 39,9 | 40,8 | 40,6 |
| Ohne Sicht | 39,9 | 40,1 | 40,3 |

Ohne Konter ändert sich die Dauer je nach Seed um −0,3 bis +0,7 Tage, ohne Sicht um −1,0 bis +0,4 Tage. Mit ausgewogener Produktion tragen die Konter also wenig, wie im Ticket erwartet. Jede bremsende Regel verlängert die Welt weiter um 1 bis 4,5 Tage.

### Referenz nach T54

Mit `--ohne "konter,sicht" --setze "reiter_tempo=1,reiter_erz=0"` stimmen die CSV-Dateien des Kurzlaufs und der drei Vollläufe bytegleich mit dem Stand nach T54 überein (600 und dreimal 27.000 Welten). Zusammen mit `--ohne reisezeit --setze bot_verlegt=false` gleicht der Kurzlauf auch der Referenz vor T54. Im Kurzlauf dauert die erste Welt 39,5 statt 41,2 Tage.

## 12. Dezember 2026 – Glutwächter (T79)

Der Glutwächter ersetzt in Höllenräumen zwei Brecher. Die Simulation bestimmt den Ausgang des gesamten Einsatzes und bildet die einzelnen Kämpfe nicht ab. Bei je 1.000 Welten pro Kombination und den Seeds 1, 7001 und 20001 entsprechen Spieldauer, Siegquoten und alle 30 Dauern im Regelvergleich dem Stand von T55. Die dort genannten Zielabweichungen bleiben bestehen.

## 12. Dezember 2026 – Drei Frontvarianten des Bots (T56)

„Kontert“ hält im Mittel 10,31 bis 10,87 Spieltage länger durch als „faul“ (+35 bis +37 %). Gegenüber „wie heute“ verliert er 0,05 bis 1,19 Tage. Der Vorsprung vor festen Aufträgen misst die gesamte Vorbereitung einschließlich Zuweisung, Befestigung, Verlegung und Bitten an die Kirche.

Je 1.000 Welten pro Kombination, Strategie gemischt. Spieltage und Aufholquote gelten für das mittlere Profil auf Stufe 0, die Siegquoten für das starke Profil.

| Seed | Front | Spieltage | Sieg Stufe 0 | Sieg Stufe 8 | Aufholquote |
|---:|---|---:|---:|---:|---:|
| 1 | wie_heute | 39,80 | 1,5 % | 11,9 % | 29,6 % |
| 1 | faul | 29,41 | 0,0 % | 0,0 % | 41,5 % |
| 1 | kontert | 39,75 | 0,8 % | 10,3 % | 34,2 % |
| 7001 | wie_heute | 41,13 | 0,9 % | 11,5 % | 26,7 % |
| 7001 | faul | 29,07 | 0,0 % | 0,0 % | 35,6 % |
| 7001 | kontert | 39,94 | 1,4 % | 9,0 % | 30,1 % |
| 20001 | wie_heute | 39,89 | 1,6 % | 11,4 % | 33,5 % |
| 20001 | faul | 29,51 | 0,0 % | 0,0 % | 40,5 % |
| 20001 | kontert | 39,82 | 1,5 % | 11,9 % | 30,7 % |

Im Regelvergleich ohne Rollenfaktoren erreicht „kontert“ 40,1 / 40,1 / 40,0 Tage in Seed-Reihenfolge. Die Rollenfaktoren allein bringen damit keinen messbaren Vorsprung. Genaue Sicht ändert die Dauer für „faul“ bei keinem Seed.

„Wie heute“ bleibt gegenüber T55 in allen bisherigen CSV-Spalten bytegleich. Gegenüber T45 sinkt die Dauer um 3,44 / 1,81 / 2,85 Tage, die Siegquote auf Stufe 0 um 1,5 / 2,0 / 1,3 und auf Stufe 8 um 10,1 / 9,7 / 11,7 Prozentpunkte. Wie bei T55 verfehlen die Tode je Welt mit 3,9 bei allen Seeds das Ziel, die Dauer bei Seed 7001 und die Siegquote auf Stufe 0 bei Seed 1 und 20001.

Nachtrag 13. Dezember 2026: „Kontert“ zieht keine Trupps mehr von gefährdeten Orten ab und verstärkt in der Reihenfolge der Haltedauer. Die Werte von „kontert“ in diesem Abschnitt und bis T60 gelten für die frühere Regel, T61 rechnet mit der neuen. „Wie heute“ und „faul“ ändern sich nicht. Gegenüber T60 (Stand nach T61 mit `--ohne geister`, 1.000 Welten, mittel auf Stufe 0, gemischt) ändert der Fix die Dauer von „kontert“ um +0,09 / −0,03 / −0,21 Tage auf 31,82 / 31,67 / 30,97 in Seed-Reihenfolge, innerhalb des Standardfehlers von 0,2 bis 0,3 Tagen. Der Vorsprung vor „faul“ liegt bei 6,85 / 6,78 / 3,89 % statt 6,52 / 6,90 / 4,61 %. Die Aufholquote sinkt auf 52,4 / 48,0 / 46,8 % statt 57,6 / 52,6 / 52,8 %.

## 12. Dezember 2026 – Mauern an den Linien (T57)

Die Mauer ersetzt die sofortige Befestigung mit Verfall. „Wie heute“ erreicht mit 36,36 bis 36,74 Tagen die Zieldauer. Der Vorsprung vor reiner Verteidigung sinkt von 26–30 % auf 16,2–16,5 % und verfehlt damit die geforderten 20 %.

Voll- und Regelvergleich mit je 1.000 Welten pro Kombination. Dauer, Vorsprung und Erz je Welt gelten für das mittlere Profil auf Stufe 0, Siege für das starke Profil. Strategie gemischt, Vorsprung gegenüber reiner Verteidigung und reiner Hölle in dieser Reihenfolge. Klammern zeigen die Änderung gegenüber T56 derselben Variante und gegenüber T45, bei Siegen in Prozentpunkten.

| Seed | Front | Tage | Vorsprung in % | Sieg 0 in % | Sieg 8 in % | Erz für Bau / Reparatur / Reiter von Ertrag |
|---:|---|---:|---:|---:|---:|---:|
| 1 | wie_heute | 36,61 (−3,19 / −6,63) | 16,2 / 34,3 | 0,0 (−1,5 / −3,0) | 2,7 (−9,2 / −19,3) | 68,7 / 21,1 / 10,1 von 109,5 |
| 1 | faul | 29,93 (+0,51 / −13,31) | 1,9 / 21,2 | 0,0 (0 / −3,0) | 0,0 (0 / −22,0) | 40,2 / 11,0 / 9,2 von 84,9 |
| 1 | kontert | 36,94 (−2,81 / −6,30) | 27,3 / 31,7 | 0,2 (−0,6 / −2,8) | 3,2 (−7,1 / −18,8) | 67,0 / 25,3 / 11,0 von 110,1 |
| 7001 | wie_heute | 36,74 (−4,39 / −6,20) | 16,5 / 33,1 | 0,2 (−0,7 / −2,7) | 2,2 (−9,3 / −19,0) | 68,2 / 22,3 / 10,0 von 110,2 |
| 7001 | faul | 29,81 (+0,74 / −13,13) | 2,0 / 21,7 | 0,0 (0 / −2,9) | 0,0 (0 / −21,2) | 41,3 / 11,5 / 9,2 von 86,2 |
| 7001 | kontert | 36,90 (−3,04 / −6,04) | 30,3 / 30,6 | 0,1 (−1,3 / −2,8) | 2,7 (−6,3 / −18,5) | 67,0 / 26,0 / 11,3 von 111,1 |
| 20001 | wie_heute | 36,36 (−3,54 / −6,39) | 16,2 / 33,2 | 0,1 (−1,5 / −2,8) | 2,0 (−9,4 / −21,1) | 66,3 / 21,2 / 9,9 von 107,1 |
| 20001 | faul | 29,94 (+0,43 / −12,80) | 3,4 / 21,7 | 0,0 (0 / −2,9) | 0,0 (0 / −23,1) | 40,2 / 11,7 / 9,0 von 85,2 |
| 20001 | kontert | 36,72 (−3,10 / −6,03) | 28,3 / 31,8 | 0,4 (−1,1 / −2,5) | 3,1 (−8,8 / −20,0) | 65,2 / 25,9 / 10,8 von 108,3 |

**Wirkung.** Reine Verteidigung bringt auf Stufe 0 kein Erz und bleibt bei „wie heute“ mit 31,28 bis 31,55 Tagen unverändert. Die Hölle stellt weiter rund 57 % der gemischten Einsätze. Bau und Reparatur binden rund 82 % des Ertrags, vorher band die Befestigung 86–87 %. Zehn Erz brachten sofort 40 Punkte. Jetzt bringen sie nach zwei Tagen 20 plus Platzbonus, bei frühem Fall gehen sie verloren. Das trifft auch „kontert“. „Faul“ baut nur im eigenen Abschnitt und behält rund 24 Erz übrig. Auf Stufe 8 erreicht „wie heute“ den Fürsten seltener, mit 0,06–0,11 statt 0,32–0,34 Angriffen je Welt bei 51–52 statt 68–69 Spieltagen.

**Startwerte.** Bei 85 Druck und 60 % Brechern kostet der Faktor 0,1 täglich 5,1 Zustand, etwa 1 Erz Reparatur. Ohne Schaden (`--setze brecher_schaden=0`) erreicht „wie heute“ 36,59–37,35 Tage und 17,0–18,6 % vor reiner Verteidigung. Günstigere Stufen (`--setze "mauer_kosten=5/8/10"`) bringen 37,56–37,90 Tage und 19,3 / 19,7 / 21,2 % Vorsprung in Seed-Reihenfolge. Nur der letzte Seed erreicht 20 %. Die Preise 10/15/20 und der Faktor 0,1 bleiben für T58 erhalten. Die Neueichung folgt in T71.

**Weitere Zielabweichungen bei „wie heute“.** 3,6–3,7 Tode je Welt und 2,0–2,7 % Siege auf Stufe 8 liegen unter dem Ziel. Die Aufholquote liegt bei Seed 1 und 20001 mit je 44 % darüber, bei Seed 7001 mit 41 % im Ziel. Mit `--ohne befestigungen` stimmen die bisherigen CSV-Spalten im Kurzlauf und allen drei Vollläufen bytegleich mit T56 überein.

Nachtrag 14. Dezember 2026: Der Bot wählt den Bauort nach der Haltedauer nach Verlegung und Haltung, ein Linienfall vergibt Mauerplätze erst nach den Marschhalten. Messung im [Nachtrag zu T57](#14-dezember-2026--nachtrag-zu-t57-mauerbau-nach-aktueller-haltedauer).

## 12. Dezember 2026 – Reserve und Messpunkt (T58)

**Beide Frontziele verfehlt.** „Kontert“ überlebt 5,95 / 7,65 / 5,25 % länger als „faul“ (Ziel mindestens 10 %). Vorbereitete Stürme kosten 80,3 / 79,0 / 81,3 % der Linienpunkte je Sturm bei „faul“ (Ziel höchstens zwei Drittel). Der Inhaber hat härtere Konter nur im Rollendreieck gewählt. Die Eichung folgt in T71.

Vollläufe und Regelvergleiche mit 1.000 Welten je Kombination, Seeds 1 / 7001 / 20001, alle drei Frontvarianten. Gemischte Strategie, mittel auf Stufe 0, Siege bei stark auf Stufe 0 und 8. Klammern zeigen die Änderung gegenüber T57 derselben Variante und gegenüber T45, bei Siegen in Prozentpunkten.

| Seed | Front | Tage | Sieg 0 in % | Sieg 8 in % | Aufholquote in % |
|---:|---|---:|---:|---:|---:|
| 1 | wie_heute | 36,23 (−0,39 / −7,02) | 0,0 (0 / −3,0) | 2,3 (−0,4 / −19,7) | 42,3 |
| 1 | faul | 29,85 (−0,08 / −13,39) | 0,0 (0 / −3,0) | 0,0 (0 / −22,0) | 44,4 |
| 1 | kontert | 31,63 (−5,31 / −11,61) | 0,0 (−0,2 / −3,0) | 0,4 (−2,8 / −21,6) | 53,5 |
| 7001 | wie_heute | 36,57 (−0,17 / −6,37) | 0,0 (−0,2 / −2,9) | 1,7 (−0,5 / −19,5) | 42,2 |
| 7001 | faul | 29,51 (−0,30 / −13,43) | 0,0 (0 / −2,9) | 0,0 (0 / −21,2) | 42,0 |
| 7001 | kontert | 31,77 (−5,13 / −11,17) | 0,0 (−0,1 / −2,9) | 0,3 (−2,4 / −20,9) | 49,3 |
| 20001 | wie_heute | 36,45 (+0,10 / −6,29) | 0,0 (−0,1 / −2,9) | 2,6 (+0,6 / −20,5) | 41,4 |
| 20001 | faul | 29,85 (−0,09 / −12,89) | 0,0 (0 / −2,9) | 0,0 (0 / −23,1) | 45,8 |
| 20001 | kontert | 31,42 (−5,30 / −11,33) | 0,0 (−0,4 / −2,9) | 0,5 (−2,6 / −22,6) | 52,1 |

**Stürme.** Jeweils alle / davon mit passender Reserve. Verlust je Sturm ab dem Sturmtag bis Schließung, Ablauf, Fall, Folgesturm oder Weltende, vor Reparatur und auf den Restzustand begrenzt. Ein Folgesturmtag zählt nur beim neuen Sturm. Ein Strich bedeutet keine auswertbare Gruppe.

| Seed | Front | Anzahl | Ø Verlust | Fall in % | Vorzeitig geschlossen |
|---:|---|---:|---:|---:|---:|
| 1 | wie_heute | 5549 / 0 | 31,87 / – | 39,8 / – | 2883 / 0 |
| 1 | faul | 4221 / 0 | 33,03 / – | 40,9 / – | 2126 / 0 |
| 1 | kontert | 4592 / 1350 | 31,05 / 26,51 | 35,9 / 41,8 | 2496 / 658 |
| 7001 | wie_heute | 5711 / 0 | 31,43 / – | 39,8 / – | 2988 / 0 |
| 7001 | faul | 4214 / 0 | 33,34 / – | 40,7 / – | 2131 / 0 |
| 7001 | kontert | 4608 / 1393 | 30,77 / 26,33 | 37,0 / 42,5 | 2429 / 682 |
| 20001 | wie_heute | 5648 / 0 | 31,73 / – | 39,6 / – | 2963 / 0 |
| 20001 | faul | 4279 / 0 | 32,74 / – | 41,6 / – | 2177 / 0 |
| 20001 | kontert | 4546 / 1303 | 31,40 / 26,61 | 35,4 / 41,4 | 2455 / 642 |

**Wirkung.** Bei 28,7–30,2 % der Stürme steht die Gegenrolle bereit. Die Reserve fehlt täglich in der Verteidigung. Ohne Haltung erreicht „kontert“ 36,3 / 36,8 / 36,6 Tage, rund fünf mehr. Die niedrigeren Verluste bei vorbereiteten Stürmen gehen mit einer höheren Fallquote einher. Ein früher Fall begrenzt den messbaren Verlust. Bei „wie heute“ streut die Daueränderung gegenüber T57 von −0,39 bis +0,10 Tagen und die Änderung der Siegquote auf Stufe 8 von −0,5 bis +0,6 Prozentpunkten. Der Vorsprung vor reiner Verteidigung (15–17 %), die Tode (3,6) und die Siegquote auf Stufe 8 verfehlen die bisherigen Ziele, die Aufholquote liegt bei Seed 1 und 7001 knapp über 42 %.

**Wahl der Werte.** Bei den bisherigen Faktoren 1,5 und 0,67 waren 1318 von 4621 / 1446 von 4697 / 1392 von 4652 Stürmen vorbereitet. „Kontert“ erreichte 31,70 / 32,32 / 31,59 Tage und verlor vorbereitet 25,87 / 26,39 / 26,43 Punkte. Die folgenden Einzelversuche mit `--setze` erreichten ebenfalls keines der beiden Ziele.

| Änderung | Tage „kontert“ | Ø Verlust vorbereitet |
|---|---|---|
| `reserve_je_punkt=6` | 31,78 / 32,36 / 31,76 | 25,08 / 25,72 / 25,69 |
| `reserve_untergrenze=2` | 31,75 / 32,45 / 31,77 | 25,24 / 25,31 / 25,55 |
| `leitrolle_anteil=0.8,fuerst_neigung=0.8/0.8/0.8` | 31,54 / 31,74 / 31,29 | 26,19 / 26,97 / 26,59 |

Die stärkere Neigung brachte nur 28,2–29,8 % vorbereitete Stürme. Mischung, Neigungen und Reserve bleiben bei 60 %, 50 %, 12 Stärke und 4 Punkten Untergrenze. Nur die Faktoren im Dreieck steigen bei Vorteil auf 2 und sinken bei Nachteil auf 0,5. Beide Einstellungen wurden vollständig und mit `--vergleich` gemessen. Mit den bisherigen Faktoren und `--ohne haltung` stimmen alle bisherigen CSV-Spalten im Kurzlauf und den drei Vollläufen bytegleich mit T57 überein.

## 13. Dezember 2026 – Siedlungen (T59)

Dorf und Stadt ersetzen die Versorgung aus allen Abschnitten. Der Fall der eigenen ersten Linie kostet 4 der 12 Versorgung je Tag. Nach dem Verlust von Stadt und Gestüt endet die Produktion. Vollläufe und Regelvergleiche mit 1.000 Welten je Kombination. Ohne Siedlungen stimmen Kurzlauf und alle drei vollständigen CSV-Dateien bytegleich mit T58 überein.

Gemischte Strategie, Dauer und Aufholquote bei mittel auf Stufe 0, Siege bei stark. Klammern zeigen die Änderung gegenüber T58 und T45, bei Siegen in Prozentpunkten.

| Seed | Front | Tage | Sieg 0 in % | Sieg 8 in % | Aufholquote in % |
|---:|---|---:|---:|---:|---:|
| 1 | wie_heute | 35,66 (−0,57 / −7,59) | 0,0 (0 / −3,0) | 3,1 (+0,8 / −18,9) | 43,7 |
| 1 | faul | 29,83 (−0,02 / −13,41) | 0,0 (0 / −3,0) | 0,0 (0 / −22,0) | 45,7 |
| 1 | kontert | 31,21 (−0,42 / −12,03) | 0,1 (+0,1 / −2,9) | 0,3 (−0,1 / −21,7) | 54,9 |
| 7001 | wie_heute | 35,77 (−0,80 / −7,17) | 0,1 (+0,1 / −2,8) | 1,9 (+0,2 / −19,3) | 43,0 |
| 7001 | faul | 29,37 (−0,15 / −13,58) | 0,0 (0 / −2,9) | 0,0 (0 / −21,2) | 40,7 |
| 7001 | kontert | 31,23 (−0,54 / −11,71) | 0,0 (0 / −2,9) | 1,1 (+0,8 / −20,1) | 49,7 |
| 20001 | wie_heute | 35,67 (−0,78 / −7,07) | 0,0 (0 / −2,9) | 1,9 (−0,7 / −21,2) | 43,7 |
| 20001 | faul | 29,83 (−0,02 / −12,91) | 0,0 (0 / −2,9) | 0,0 (0 / −23,1) | 43,0 |
| 20001 | kontert | 31,12 (−0,30 / −11,63) | 0,0 (0 / −2,9) | 0,2 (−0,3 / −22,9) | 48,4 |

**Bisherige Ziele.** In Seed-Reihenfolge liegt „wie heute“ 15,8 (+0,3) / 17,6 (+0,8) / 16,0 (−0,4) % vor reiner Verteidigung und 31,8 (−1,3) / 32,2 (+0,1) / 32,5 (−0,5) % vor reiner Hölle, in Klammern die Änderung gegenüber T58 in Prozentpunkten. Dass Linien der Kirche keine Versorgung mehr kosten, schwächt den Vorsprung also kaum: Alle drei Strategien werden um 0,2 bis 0,9 Tage kürzer. Der Abstand von 30 % bleibt erreicht. Der Vorsprung von 20 % vor beiden Strategien, 4–6 Tode (je 3,6) und die Siegquote auf Stufe 8 bleiben verfehlt. Dauer und Siegquote auf Stufe 0 liegen im Ziel.

**Aufholen.** Die mittlere Dauer sinkt bei allen Seeds unter 36 Tage. Damit genügt Tag 36 statt 37 zum Aufholen. Bei Seed 20001 kippt das Ziel von 41,4 auf 43,7 %. Von 350 zurückliegenden Welten erreichen 153 Tag 36, davon 127 Tag 37. Auch die beiden anderen Seeds überschreiten 42 %.

**Siege.** Bei „wie heute“ steigen die Einsätze gegen den Fürsten auf Stufe 8 bei Seed 1 von 83 auf 95 und bei 7001 von 64 auf 77. Daraus werden 31 statt 23 und 19 statt 17 Siege. Bei 20001 sinken die Einsätze von 86 auf 71 und die Siege von 26 auf 19. Bei „kontert“ steigen sie bei 7001 von 25 auf 33 Einsätze und von 3 auf 11 Siege. Der Erfolgsanteil je Einsatz steigt dabei von 12 auf 33 %, mehr Einsätze erklären den Anstieg also nicht allein. Bei 3 gegen 11 Siegen in 1.000 Welten liegt der Unterschied bei etwa zwei Standardfehlern und damit nahe am Zufall. Auf Stufe 0 erklären je ein zusätzlicher Sieg bei drei bzw. zwei Einsätzen die beiden Anstiege. Der Vergleich schaltet Versorgung und Marsch vom Herkunftsort gemeinsam um, ihr Einzelbeitrag bleibt ungetrennt.

**Frontziele.** „Kontert“ überlebt 4,63 / 6,34 / 4,31 % länger als „faul“. Vorbereitete Stürme kosten 27,28 / 26,70 / 26,45 Punkte gegenüber 32,97 / 33,53 / 32,74 bei „faul“. Beide Ziele bleiben verfehlt.

## 13. Dezember 2026 – Gefangene und Budget des Fürsten (T60)

Gefangene zählen in Menschen. Verschleppt werden an jedem Tag mit Durchbruchsschaden 5 % der nicht Evakuierten, beim Linienfall der Rest und die Hälfte des Rückzugsverlusts (10 Menschen je Stärkepunkt). Das Budget des Fürsten wächst je Tag um 0,5 + 0,5 × Gefangene / Anfangsvorrat. Befreite bringen Versorgung statt eines Trupps. Startwerte: 5.000 Gefangene zu Beginn, 0,02 Versorgung je Befreitem. Vollläufe und Regelvergleiche mit 1.000 Welten je Kombination. Mit `--ohne gefangene` stimmen Kurzlauf und alle drei vollständigen CSV-Dateien in den bisherigen Spalten mit T59 überein.

Gemischte Strategie, Dauer und Aufholquote bei mittel auf Stufe 0, Siege bei stark. Klammern zeigen die Änderung gegenüber T59 und T45, bei Siegen in Prozentpunkten.

| Seed | Front | Tage | Sieg 0 in % | Sieg 8 in % | Aufholquote in % |
|---:|---|---:|---:|---:|---:|
| 1 | wie_heute | 36,19 (+0,53 / −7,06) | 0,0 (0 / −3,0) | 0,1 (−3,0 / −21,9) | 39,1 |
| 1 | faul | 29,78 (−0,05 / −13,46) | 0,0 (0 / −3,0) | 0,0 (0 / −22,0) | 42,9 |
| 1 | kontert | 31,73 (+0,52 / −11,52) | 0,0 (−0,1 / −3,0) | 0,0 (−0,3 / −22,0) | 57,6 |
| 7001 | wie_heute | 36,36 (+0,59 / −6,58) | 0,0 (−0,1 / −2,9) | 0,6 (−1,3 / −20,6) | 36,8 |
| 7001 | faul | 29,66 (+0,29 / −13,28) | 0,0 (0 / −2,9) | 0,0 (0 / −21,2) | 43,5 |
| 7001 | kontert | 31,70 (+0,47 / −11,24) | 0,0 (0 / −2,9) | 0,2 (−0,9 / −21,0) | 52,6 |
| 20001 | wie_heute | 36,16 (+0,49 / −6,59) | 0,0 (0 / −2,9) | 0,5 (−1,4 / −22,6) | 41,8 |
| 20001 | faul | 29,81 (−0,02 / −12,93) | 0,0 (0 / −2,9) | 0,0 (0 / −23,1) | 40,3 |
| 20001 | kontert | 31,18 (+0,06 / −11,56) | 0,0 (0 / −2,9) | 0,0 (−0,2 / −23,1) | 52,8 |

**Dauer und Siege.** Die Dauer verschiebt sich bei keiner Variante um mehr als 0,6 Spieltage, keine Siegquote steigt. Auf Stufe 8 sinken die Siege bei „wie heute“, weil der Fürst weniger Portale öffnet (3,11 statt 3,65 je Welt bei mittel auf Stufe 0) und der Held deshalb weniger schließt. Damit fehlen Taten für den Angriff auf den Fürsten: Die Einsätze gegen ihn fallen in Seed-Reihenfolge von 95 / 77 / 71 auf 11 / 28 / 9.

**Bisherige Ziele.** „Wie heute“ liegt 18 / 19 / 18 % vor reiner Verteidigung und 33 % vor reiner Hölle. Die Aufholquote liegt bei „wie heute“ wieder im Ziel (39,1 / 36,8 / 41,8 % nach 43,7 / 43,0 / 43,7 %). Der Vorsprung von 20 %, 4–6 Tode (3,7 / 3,6 / 3,6) und die Siegquote auf Stufe 8 bleiben verfehlt, ebenso beide Frontziele: „Kontert“ überlebt 6,52 / 6,90 / 4,61 % länger als „faul“, vorbereitete Stürme kosten 26,52 / 25,85 / 26,79 Punkte gegenüber 32,93 / 33,55 / 33,28.

**Gefangene je Welt** bei mittel, gemischt, Stufe 0, in Seed-Reihenfolge. Das Stärkeäquivalent ist die Stärke der Trupps, die aus der Versorgung der Befreiten entstehen können.

| Front | Verschleppte | Befreite | Gefangene am Ende | Stärkeäquivalent |
|---|---|---|---|---|
| wie_heute | 5303 / 5276 / 5285 | 7111 / 7173 / 7263 | 3192 / 3103 / 3021 | 42,7 / 43,0 / 43,6 |
| faul | 5124 / 5117 / 5118 | 6395 / 6348 / 6420 | 3729 / 3770 / 3698 | 38,4 / 38,1 / 38,5 |
| kontert | 5473 / 5482 / 5463 | 6909 / 6899 / 6779 | 3565 / 3583 / 3684 | 41,5 / 41,4 / 40,7 |

**Wirkung der Befreiung.** Gleiche Seeds mit und ohne `--ohne befreite`, mittel, gemischt, Stufe 0. Je Zelle mit / ohne Befreiung, Mittel der drei Seeds. Befreiungen senken die Zahl neuer Portale um rund ein Fünftel und die Zahl gleichzeitig offener um rund ein Viertel. Ohne Befreiung öffnet der Fürst mehr Portale als nach T59 (0,71 offen je Spieltag bei „wie heute“), weil der Vorrat nur wächst.

| Front | Tage | Neue Portale je Welt | Offene Portale je Spieltag |
|---|---|---|---|
| wie_heute | 36,24 / 34,12 | 3,11 / 4,02 | 0,616 / 0,813 |
| faul | 29,75 / 29,48 | 2,67 / 3,39 | 0,683 / 0,838 |
| kontert | 31,54 / 30,09 | 2,85 / 3,55 | 0,648 / 0,819 |

**Regelvergleich**, Seed 1, „wie heute“, mittel auf Stufe 0: Ohne Gefangene dauert die gemischte Welt 35,7 statt 36,2 Tage bei 44 statt 39 % Aufholquote. Ohne Befreite sinkt sie auf 34,1 Tage, der Vorsprung der gemischten Strategie von 18 auf 11 %.

## 13. Dezember 2026 – Offiziere (T61)

Ein erfolgreicher Einsatz des Bots in der Hölle findet in Tiefe 1 / 2 / 3 mit 10 / 17 / 30 % einen Offizier. Er zieht mit Tempo 2 vom Thron an einen Frontort und hebt dort die wirksame Stärke aller eigenen Trupps um 20 %, auch in der Reserve. Fällt seine Linie, liegt er wieder in Ketten und kehrt beim nächsten Fund zurück. Vollläufe und Regelvergleiche mit 1.000 Welten je Kombination.

Gemischte Strategie, Dauer, Aufholquote und Funde bei mittel auf Stufe 0, Siege bei stark. Klammern zeigen die Änderung gegenüber demselben Stand mit `--ohne geister` und gegenüber T45, bei Siegen in Prozentpunkten. Für „wie heute“ und „faul“ ist das der Stand nach T60. „Kontert“ rechnet in beiden Läufen mit der korrigierten Verlegung aus dem Nachtrag zu T56.

| Seed | Front | Tage | Sieg 0 in % | Sieg 8 in % | Aufholquote in % | Offiziersfunde je Welt |
|---:|---|---:|---:|---:|---:|---:|
| 1 | wie_heute | 36,58 (+0,39 / −6,67) | 0,0 (0 / −3,0) | 1,1 (+1,0 / −20,9) | 37,6 | 1,04 |
| 1 | faul | 29,78 (0 / −13,46) | 0,0 (0 / −3,0) | 0,0 (0 / −22,0) | 41,5 | 0,84 |
| 1 | kontert | 32,19 (+0,37 / −11,06) | 0,0 (0 / −3,0) | 0,0 (−0,1 / −22,0) | 46,5 | 0,95 |
| 7001 | wie_heute | 36,58 (+0,23 / −6,36) | 0,0 (0 / −2,9) | 0,8 (+0,2 / −20,4) | 35,7 | 1,04 |
| 7001 | faul | 29,52 (−0,14 / −13,42) | 0,0 (0 / −2,9) | 0,0 (0 / −21,2) | 38,8 | 0,84 |
| 7001 | kontert | 32,04 (+0,37 / −10,90) | 0,0 (0 / −2,9) | 0,0 (0 / −21,2) | 45,7 | 0,91 |
| 20001 | wie_heute | 36,32 (+0,17 / −6,42) | 0,0 (0 / −2,9) | 0,5 (0 / −22,6) | 35,9 | 1,00 |
| 20001 | faul | 29,40 (−0,41 / −13,34) | 0,0 (0 / −2,9) | 0,0 (0 / −23,1) | 38,6 | 0,84 |
| 20001 | kontert | 31,38 (+0,41 / −11,36) | 0,0 (0 / −2,9) | 0,1 (−0,1 / −23,0) | 45,6 | 0,84 |

**Dauer.** Keine Variante verschiebt sich um mehr als 0,41 Spieltage. „Wie heute“ und „kontert“ halten bei allen Seeds länger, „faul“ bei zwei Seeds kürzer. Der Fundwurf verschiebt den Zufall der Welt ab dem ersten erfolgreichen Einsatz. Der Standardfehler der mittleren Änderung je Welt beträgt 0,2 bis 0,3 Tage.

**Siege.** Auf Stufe 0 bleibt die Siegquote bei null. Auf Stufe 8 steigt sie bei „wie heute“ bei Seed 1 von 1 auf 11 und bei Seed 7001 von 6 auf 8 Siege je 1.000 Welten, bei Seed 20001 bleibt sie bei 5. Das starke Profil findet dort 2,8 Offiziere je Welt. Die Welt dauert damit 52,5 / 53,3 / 52,7 statt 51,7 / 51,3 / 51,4 Tage, und der Held sammelt 6,5 statt 6,3 bis 6,4 Taten. Den Fürsten greift er in 17 / 13 / 16 statt 9 / 17 / 7 Welten an. „Kontert“ siegt auf Stufe 8 gegenüber T60 mit 0,0 / 0,0 / 0,1 statt 0,0 / 0,2 / 0,0 %. Davon bringt der Nachtrag zu T56 +0,1 / −0,2 / +0,2 Punkte, die Offiziere −0,1 / 0 / −0,1. Der Anstieg bei Seed 20001 ist eine Welt von 1.000 und liegt im Rauschen. Auf Stufe 0 bleibt „kontert“ bei null.

**Bisherige Ziele.** „Wie heute“ liegt 19,1 / 20,0 / 18,8 % vor reiner Verteidigung, auch Seed 7001 knapp unter 20 %, und 33 % vor reiner Hölle. Dauer, Aufholquote und Siegquote auf Stufe 0 liegen im Ziel. Verfehlt bleiben 4–6 Tode (3,7 / 3,6 / 3,7), die Siegquote auf Stufe 8 und beide Frontziele: „Kontert“ überlebt 8,07 / 8,54 / 6,73 % länger als „faul“, vorbereitete Stürme kosten 26,29 / 26,46 / 26,28 Punkte gegenüber 33,32 / 33,55 / 33,12.

**Regelvergleich**, mittel auf Stufe 0, gemischt, alle Regeln / ohne Geister in Seed-Reihenfolge: „wie heute“ 36,6 / 36,2, 36,6 / 36,4 und 36,3 / 36,2 Tage, „kontert“ 32,2 / 31,8, 32,0 / 31,7 und 31,4 / 31,0, „faul“ 29,8 / 29,8, 29,5 / 29,7 und 29,4 / 29,8.

**Regression.** Mit `--ohne geister` stimmen die bisherigen CSV-Spalten mit T60 überein: im Kurzlauf mit allen drei Varianten und in den Vollläufen für „wie heute“ und „faul“ bei allen drei Seeds. Für „kontert“ gilt das mit der Verlegung vor dem Nachtrag zu T56 ebenfalls bei allen drei Seeds. Mit allen neuen Regeln abgeschaltet (`--ohne "befestigungen,konter,sicht,reisezeit,haltung,siedlungen,gefangene,geister" --setze "reiter_tempo=1,reiter_erz=0,bot_verlegt=false"`) gleicht „wie heute“ im Kurzlauf und in allen drei Vollläufen bytegleich dem Stand vor T54.

## 14. Dezember 2026 – Nachtrag zu T57: Mauerbau nach aktueller Haltedauer

**Grund.** Review von T57. „Wie heute“ und „kontert“ wählten den Bauort nach der Haltedauer, die vor Verlegung, Konter und Haltung desselben Tages galt. Jetzt rechnen sie sie danach neu, wie die Zuweisung. Außerdem vergibt ein Linienfall Mauerplätze erst, wenn auch die Märsche gekürzt sind. So behält ein Bogenschütze, der dort hält, Vorrang vor Rückzug und Flüchtlingen.

Stand nach T61, Vollläufe und Regelvergleiche mit 1.000 Welten je Kombination. Gemischte Strategie, Dauer, Vorsprung und Erz bei mittel auf Stufe 0, Siege bei stark. Vorsprung vor reiner Verteidigung und reiner Hölle. Klammern zeigen die Änderung gegenüber T61, bei Siegen in Prozentpunkten.

| Seed | Front | Tage | Vorsprung in % | Sieg 0 in % | Sieg 8 in % | Erz für Bau / Reparatur / Reiter von Ertrag |
|---:|---|---:|---:|---:|---:|---:|
| 1 | wie_heute | 36,58 (0,00) | 19,1 / 32,2 | 0,0 (0) | 0,7 (−0,4) | 68,7 / 21,7 / 15,9 von 115,5 |
| 1 | kontert | 32,18 (0,00) | 14,3 / 28,0 | 0,0 (0) | 0,0 (0) | 57,6 / 16,6 / 13,6 von 94,3 |
| 7001 | wie_heute | 36,79 (+0,20) | 20,6 / 33,4 | 0,1 (+0,1) | 0,6 (−0,2) | 69,1 / 22,5 / 15,8 von 116,4 |
| 7001 | kontert | 31,94 (−0,10) | 14,9 / 27,3 | 0,0 (0) | 0,1 (+0,1) | 57,1 / 17,0 / 13,4 von 93,8 |
| 20001 | wie_heute | 36,42 (+0,10) | 19,2 / 32,9 | 0,0 (0) | 0,7 (+0,2) | 65,9 / 21,3 / 15,7 von 112,1 |
| 20001 | kontert | 31,66 (+0,28) | 14,0 / 26,4 | 0,0 (0) | 0,1 (0) | 54,3 / 16,5 / 13,2 von 90,2 |

**Wirkung.** Die Dauer ändert sich um höchstens 0,28 Tage, der Standardfehler der mittleren Änderung je Welt beträgt 0,08 bis 0,12 Tage. Die Bindung von Erz im Bau steigt bei „wie heute“ um 0,4 bis 1,1 Erz je Welt. „Faul“ baut nach festem Auftrag und bleibt in allen drei Vollläufen bytegleich.

**Ziele.** „Wie heute“ liegt 19,1 / 20,6 / 19,2 % vor reiner Verteidigung, Seed 7001 erreicht jetzt 20 %. Verfehlt bleiben 4–6 Tode (3,67 / 3,65 / 3,71), die Siegquote auf Stufe 8 und beide Frontziele: „Kontert“ überlebt 8,05 / 8,21 / 7,68 % länger als „faul“, vorbereitete Stürme kosten 26,17 / 26,57 / 26,05 Punkte gegenüber 33,32 / 33,55 / 33,12.

**Regelvergleich**, mittel auf Stufe 0, gemischt, alle Regeln in Seed-Reihenfolge: „wie heute“ 36,6 / 36,8 / 36,4 Tage, „kontert“ 32,2 / 31,9 / 31,7, „faul“ unverändert. Ohne Befestigungen bleiben alle Werte wie in T61.

**Regression.** Der Stand vor dem Fix gleicht in allen Vollläufen bytegleich den Läufen zu T61. Mit `--ohne befestigungen` ist der Kurzlauf mit allen drei Varianten bytegleich mit dem Stand vor dem Fix.

## 14. Dezember 2026 – Nachtrag zu T58: Haltung nach einem Regenerationstag

**Grund.** Review von T58. Nach einem Regenerationstag setzte „kontert“ die Haltung erst am nächsten Tagesanfang neu. Lief ein Durchbruch während der Regeneration ab, blieb die Reserve bis dahin stehen und floss in Lagebild, Konter und Bauwahl des Folgetags ein. Jetzt setzt der Bot die Haltung auch nach einem Regenerationstag neu, wie nach jedem Einsatz.

Vollläufe mit „kontert“ und Regelvergleich, je 1.000 Welten pro Kombination. Gemischte Strategie, Dauer und Vorsprung bei mittel auf Stufe 0, Siege bei stark. Klammern zeigen die Änderung gegenüber dem Stand vor dem Fix, bei Siegen in Prozentpunkten.

| Seed | Tage | Vorsprung in % | Sieg 0 in % | Sieg 8 in % | Geänderte Welten |
|---:|---:|---:|---:|---:|---:|
| 1 | 32,20 (+0,02) | 14,4 / 28,1 | 0,0 (0) | 0,0 (0) | 466 von 27.000 |
| 7001 | 31,92 (−0,02) | 14,8 / 27,3 | 0,0 (0) | 0,1 (0) | 395 von 27.000 |
| 20001 | 31,65 (−0,01) | 14,0 / 26,4 | 0,0 (0) | 0,1 (0) | 416 von 27.000 |

**Wirkung.** Die mittlere Änderung je Welt liegt mit +0,022 / −0,017 / −0,010 Tagen innerhalb von etwa einem Standardfehler (0,018 / 0,031 / 0,012). „Wie heute“ und „faul“ setzen keine Haltung und bleiben im Lauf mit 200 Welten je Kombination bytegleich.

**Ziele.** Beide Frontziele bleiben verfehlt: „Kontert“ überlebt 8,13 / 8,15 / 7,64 % länger als „faul“, vorbereitete Stürme kosten 26,16 / 26,64 / 26,04 Punkte gegenüber 33,32 / 33,55 / 33,12.

**Regelvergleich**, „kontert“, Seed 1: Jede Zeile weicht höchstens um 0,1 Tage vom Stand vor dem Fix ab. Ohne Haltung, ohne Befestigungen und ohne Versorgung bleiben die Werte gleich.

**Ursache des verfehlten Dauerziels.** Ohne Haltung überlebt „kontert“ 36,3 / 36,1 / 36,1 Tage, rund 21,8 / 22,4 / 22,8 % länger als „faul“ (29,8 / 29,5 / 29,4), und erfüllt das Ziel. Die Reserve, wie der Bot sie stellt, kostet ihn 4,1 / 4,2 / 4,5 Tage. Der Verlust entsteht bei den Einsätzen in der Hölle: Reine Verteidigung bleibt ohne Haltung gleich, reine Hölle gewinnt 3,2 / 2,9 / 2,6 Tage. Während eines Einsatzes in der Hölle stehen hinter jeder Mauer alle Trupps ohne Platz in der Reserve und fehlen täglich in der Verteidigung. Damit tritt das Gegenteil des Risikos „Reserve zu stark“ aus Plan 4d ein: Die Reserve verkürzt die Welten.

## 14. Dezember 2026 – Zwischenprüfung von Teil 4d (T70)

**Grund.** Prüfungen für Stufe A auf dem Stand des Kerns nach T69. Vollläufe mit `--front "wie_heute,faul,kontert"`, Regelvergleiche je Front und Läufe mit `--ohne befreite` bei mittel, gemischt, Stufe 0. Je 1.000 Welten pro Kombination, Seeds 1 / 7001 / 20001.

**Regression.** T62 bis T69 ändern das Modell nicht. „Wie heute“ und „faul“ sind in allen drei Vollläufen bytegleich mit dem Nachtrag zu T57. „Kontert“ weicht nur in den 466 / 395 / 416 Welten ab, die der Nachtrag zu T58 geändert hat.

Gemischte Strategie, Dauer und Aufholquote bei mittel auf Stufe 0, Siege bei stark. Klammern zeigen die Änderung gegenüber T45, bei Siegen in Prozentpunkten. Gegenüber den Nachträgen zu T57 und T58 ändert sich kein Wert.

| Seed | Front | Tage | Sieg 0 in % | Sieg 8 in % | Aufholquote in % |
|---:|---|---:|---:|---:|---:|
| 1 | wie_heute | 36,58 (−6,67) | 0,0 (−3,0) | 0,7 (−21,3) | 38 |
| 1 | faul | 29,78 (−13,46) | 0,0 (−3,0) | 0,0 (−22,0) | 41 |
| 1 | kontert | 32,20 (−11,04) | 0,0 (−3,0) | 0,0 (−22,0) | 48 |
| 7001 | wie_heute | 36,79 (−6,15) | 0,1 (−2,8) | 0,6 (−20,6) | 35 |
| 7001 | faul | 29,52 (−13,42) | 0,0 (−2,9) | 0,0 (−21,2) | 39 |
| 7001 | kontert | 31,92 (−11,02) | 0,0 (−2,9) | 0,1 (−21,1) | 51 |
| 20001 | wie_heute | 36,42 (−6,32) | 0,0 (−2,9) | 0,7 (−22,4) | 37 |
| 20001 | faul | 29,40 (−13,34) | 0,0 (−2,9) | 0,0 (−23,1) | 39 |
| 20001 | kontert | 31,65 (−11,10) | 0,0 (−2,9) | 0,1 (−23,0) | 46 |

**Verfehlte Zielwerte.** Bei „wie heute“ erfüllt sind Dauer, Abstand von 30 % (32 / 33 / 33 %), Aufholquote und Siegquote auf Stufe 0. Verfehlt sind:
- der Vorsprung von 20 % vor reiner Verteidigung bei Seed 1 und 20001 (19,1 / 20,6 / 19,2 %, vor reiner Hölle 32 / 33 / 33 %),
- 4–6 Tode je Welt (3,67 / 3,65 / 3,71),
- die Siegquote des starken Profils auf Stufe 8 von 7–13 % (0,7 / 0,6 / 0,7 %),
- beide Frontziele: „Kontert“ überlebt 8,13 / 8,15 / 7,64 % länger als „faul“ statt mindestens 10 %. Vorbereitete Stürme kosten 26,16 / 26,64 / 26,04 Punkte gegenüber 33,32 / 33,55 / 33,12 bei „faul“, also 79 % statt höchstens zwei Drittel.

**Wirkung der Befreiung.** Gleiche Seeds mit und ohne `--ohne befreite`, mittel, gemischt, Stufe 0. Je Zelle mit / ohne Befreiung, Mittel der drei Seeds. Der Budgetzuwachs ist der rechnerische Zuwachs je Tag beim Endbestand der Gefangenen, 0,5 + 0,5 × Gefangene / 5.000, zu Beginn 1.

| Front | Tage | Neue Portale je Welt | Offene Portale je Spieltag | Gefangene am Ende | Budgetzuwachs je Tag beim Endbestand |
|---|---|---|---|---|---|
| wie_heute | 36,59 / 34,51 | 3,16 / 4,08 | 0,618 / 0,821 | 3.076 / 10.370 | 0,81 / 1,54 |
| faul | 29,57 / 29,26 | 2,65 / 3,39 | 0,700 / 0,854 | 3.731 / 10.182 | 0,87 / 1,52 |
| kontert | 31,92 / 30,45 | 2,85 / 3,59 | 0,646 / 0,818 | 3.604 / 10.533 | 0,86 / 1,55 |

Befreiungen senken die Zahl neuer Portale um 21 bis 23 % und die Zahl gleichzeitig offener um 18 bis 25 %. Mit Befreiung wächst das Budget am Ende langsamer als zu Beginn, ohne sie rund 1,5-mal so schnell. Portale bleiben auf der Karte verborgen.

**Regelvergleich**, mittel auf Stufe 0, gemischt, Tage in Seed-Reihenfolge.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 36,6 / 36,8 / 36,4 | 29,8 / 29,5 / 29,4 | 32,2 / 31,9 / 31,6 |
| ohne Konter | 36,9 / 37,0 / 36,4 | 30,1 / 29,8 / 29,9 | 32,6 / 32,0 / 32,0 |
| ohne Reisezeit | 38,0 / 37,6 / 37,1 | 29,8 / 29,6 / 29,4 | 31,2 / 31,0 / 31,0 |
| ohne Befestigungen | 41,3 / 41,1 / 40,4 | 29,5 / 29,3 / 29,2 | 40,2 / 40,9 / 40,3 |
| ohne Haltung | 36,6 / 36,8 / 36,4 | 29,8 / 29,5 / 29,4 | 36,3 / 36,1 / 36,1 |
| ohne Siedlungen | 37,5 / 37,9 / 37,5 | 29,8 / 29,9 / 29,9 | 32,4 / 32,1 / 32,1 |
| ohne Gefangene | 35,8 / 36,1 / 35,7 | 29,5 / 29,7 / 29,4 | 31,7 / 31,8 / 31,4 |
| ohne Befreite | 34,5 / 34,6 / 34,4 | 29,3 / 29,3 / 29,2 | 30,4 / 30,6 / 30,3 |
| ohne Geister | 36,2 / 36,2 / 36,1 | 29,8 / 29,7 / 29,8 | 31,8 / 31,6 / 31,0 |

**Befund zu den Kriterien der Zwischenprüfung**, nur im Modell. Das Urteil über das Spiel trifft der Inhaber.
- Konter: Ohne die Rollenfaktoren hält jede Variante gleich lang oder länger, „kontert“ um 0,1 bis 0,4 Tage. Die Faktoren bringen dem Bot keinen Vorsprung.
- Verlegen: Ohne Reisezeit hält „wie heute“ 0,7 bis 1,4 Tage länger, „kontert“ 0,6 bis 1,0 Tage kürzer.
- Mauer: Mit der früheren Befestigung statt der Mauer hält „wie heute“ 4,0 bis 4,7 Tage länger, „kontert“ 8,0 bis 9,0.
- Reserve: Sie kostet „kontert“ 4,1 bis 4,5 Tage (Ursache im Nachtrag zu T58).
- Hölle: Befreiung bringt „wie heute“ 2,1 Tage, Offiziere 0,3 bis 0,6.

## 14. Dezember 2026 – Eichung nach der Zwischenprüfung (T71)

**Ergebnis.** Alle neun Prüfungen aus Plan 1b sind bei jedem Seed erfüllt. Der Kern aus T70 verfehlte den Strategievorsprung, die Todeszahl, die Siegquote auf Stufe 8 und beide Frontziele. Geändert sind nur Werte in `sim/sim_werte.gd`. Der gefangenenabhängige Budgetanteil bleibt bei 0,5.

| Wert | T70 | T71 | Zweck |
|---|---:|---:|---|
| `grunddruck` | 85 | 78 | Mehr Zeit für Einsätze und Taten |
| `portal_druck` | 25 | 28 | Offene Portale kosten mehr, reine Verteidigung verliert Boden |
| `fuerst_budget_fest` | 0,5 | 0,6 | Mehr Gelegenheiten, Portale zu schließen |
| `taten_fuer_sieg` | 11 | 9 | Der Fürst wird auf Stufe 8 häufiger erreichbar |
| `kraft_tod` | `1 − 0,92^0,25` (≈ 0,02063) | 0,012 | Jede Stufe senkt die Todeschance weniger stark |
| `reserve_je_punkt` | 12 | 2 | Weniger gewichtete Stärke je eingespartem Linienpunkt |
| `reserve_untergrenze` | 4 | 0,5 | Größere Entlastung bei vorbereiteten Stürmen |

**Vollläufe.** 1.000 Welten je Kombination mit `--front "wie_heute,faul,kontert"`. Bei „wie heute“ gelten Dauer, Tode und Aufholquote für mittel/gemischt auf Stufe 0. Der Vorsprung vor reiner Hölle ist zugleich der größte Strategieabstand. Siegquoten für stark/gemischt. Auf Stufe 0 siegt „schwach“ nie und „mittel“ höchstens in 0,1 % der Welten.

| Seed | Tage | Tode | Aufholquote | Vor Verteidigung | Vor Hölle | Sieg 0 | Sieg 8 |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 39,131 | 4,153 | 35 % | 23,24 % | 34,55 % | 0,6 % | 8,4 % |
| 7001 | 39,054 | 4,127 | 39 % | 22,44 % | 34,73 % | 0,7 % | 9,0 % |
| 20001 | 38,385 | 4,112 | 38 % | 21,90 % | 31,72 % | 0,4 % | 9,5 % |

Siegquoten der beiden anderen Fronten, stark/gemischt, in der Reihenfolge 1 / 7001 / 20001.

| Front | Sieg 0 | Sieg 8 |
|---|---|---|
| faul | 0,0 / 0,0 / 0,0 % | 0,0 / 0,0 / 0,1 % |
| kontert | 0,5 / 0,7 / 0,2 % | 6,6 / 7,3 / 7,0 % |

**Frontziele.** Mittel/gemischt auf Stufe 0. Linienpunkte je vorbereitetem Sturm bei „kontert“ gegenüber allen Stürmen bei „faul“.

| Seed | Tage kontert | Tage faul | Vorsprung | Punkte kontert | Punkte faul | Anteil |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 35,638 | 31,579 | 12,85 % | 19,356 | 33,398 | 57,95 % |
| 7001 | 35,305 | 31,163 | 13,29 % | 19,581 | 33,411 | 58,61 % |
| 20001 | 35,346 | 31,462 | 12,35 % | 20,181 | 32,957 | 61,23 % |

**Regelvergleich.** `--vergleich` mit denselben Fronten und 1.000 Welten je Kombination. Spieltage bei mittel/gemischt auf Stufe 0 in der Reihenfolge 1 / 7001 / 20001.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 39,1 / 39,1 / 38,4 | 31,6 / 31,2 / 31,5 | 35,6 / 35,3 / 35,3 |
| ohne kurze Front | 35,5 / 35,9 / 35,9 | 29,4 / 28,9 / 28,8 | 32,0 / 31,7 / 31,9 |
| ohne Flüchtlinge | 36,0 / 36,2 / 36,0 | 28,9 / 28,7 / 28,7 | 32,7 / 32,5 / 32,3 |
| ohne Rivalen | 35,9 / 35,8 / 35,6 | 30,1 / 29,8 / 30,1 | 32,5 / 32,1 / 32,2 |
| ohne Versorgung | 35,0 / 34,6 / 34,5 | 31,9 / 31,5 / 31,7 | 33,4 / 33,5 / 33,2 |
| ohne Befreite | 36,3 / 36,5 / 36,0 | 31,0 / 30,7 / 30,8 | 33,5 / 33,0 / 33,2 |
| ohne Ausrüstung | 38,1 / 37,9 / 38,0 | 31,1 / 30,9 / 31,2 | 34,2 / 34,4 / 34,4 |
| ohne Reisezeit | 39,7 / 40,0 / 39,8 | 31,6 / 31,3 / 31,4 | 35,1 / 34,8 / 34,3 |
| ohne Konter | 39,3 / 39,2 / 38,8 | 31,5 / 31,5 / 31,8 | 36,0 / 35,5 / 35,4 |
| ohne Sicht | 39,2 / 39,4 / 38,8 | 31,6 / 31,2 / 31,5 | 35,3 / 35,3 / 35,1 |
| ohne Befestigungen | 43,0 / 43,1 / 42,9 | 31,1 / 31,2 / 31,1 | 43,2 / 43,0 / 42,4 |
| ohne Haltung | 39,1 / 39,1 / 38,4 | 31,6 / 31,2 / 31,5 | 38,7 / 38,6 / 38,2 |
| ohne Siedlungen | 40,1 / 39,6 / 39,6 | 31,9 / 31,5 / 31,7 | 36,5 / 36,1 / 35,7 |
| ohne Gefangene | 38,4 / 38,2 / 38,4 | 31,4 / 31,6 / 31,3 | 35,4 / 35,2 / 35,1 |
| ohne Geister | 38,2 / 38,4 / 38,3 | 31,4 / 31,6 / 31,5 | 34,4 / 35,2 / 34,8 |

„Kontert“ erfüllt beide Frontziele. Ohne Haltung überlebt er trotzdem rund drei Tage länger. Auch ohne Rollenfaktoren hält er bei allen drei Seeds etwas länger.

**Regression.** Mit den sieben alten Werten über `--setze` stimmen der Kurzlauf und alle drei vollständigen CSV-Dateien bytegleich mit T70 überein.

## 15. Dezember 2026 – Siedlungen der Kirche und Gesinnung (T90)

**Ergebnis.** Gegenüber T71 verkürzt sich die mittlere Dauer um höchstens 0,308 Tage. Die Siegquoten ändern sich je nach Seed in beide Richtungen. Von 27 Zielprüfungen verfehlt nur die Aufholquote bei Seed 7001 den Zielbereich.

**Startwerte.** Eigene Gesinnung 100, Kirche 35. Täglich +6 × Verteidigungsanteil eigener Trupps, +0,05 je zusätzlich gerettetem Menschen und −5 je neuem Durchbruch. Ab 50 kostet jeder gewonnene Ort einmal bis zu 5 Rückhalt. „Kontert“ gibt gewinnbaren Abschnitten bei der Zuweisung einen Tag Vorsprung.

**Vollläufe.** Godot 4.7.2, 1.000 Welten je Kombination mit `--front "wie_heute,faul,kontert"`. Alle Dreiergruppen stehen für die Seeds **1 / 7001 / 20001**. Dauer und Frontwerte gelten für mittel/gemischt auf Stufe 0, Siege für stark/gemischt.

| Front | Stand | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | T71 | 39,131 / 39,054 / 38,385 | 0,6 / 0,7 / 0,4 | 8,4 / 9,0 / 9,5 |
| wie heute | T90 | 38,918 / 38,938 / 38,380 | 0,6 / 0,7 / 0,5 | 8,6 / 8,5 / 9,4 |
| faul | T71 | 31,579 / 31,163 / 31,462 | 0,0 / 0,0 / 0,0 | 0,0 / 0,0 / 0,1 |
| faul | T90 | 31,568 / 31,156 / 31,456 | 0,0 / 0,0 / 0,0 | 0,0 / 0,0 / 0,1 |
| kontert | T71 | 35,638 / 35,305 / 35,346 | 0,5 / 0,7 / 0,2 | 6,6 / 7,3 / 7,0 |
| kontert | T90 | 35,459 / 35,220 / 35,038 | 0,2 / 0,5 / 0,5 | 6,9 / 6,1 / 7,7 |

**Ziele aus Plan 1b.** Die ersten sieben gelten für „wie heute“. Auf Stufe 0 siegen „schwach“ und „mittel“ bei keinem Seed. Der größte Strategieabstand ist der Vorsprung vor reiner Hölle.

| Ziel | 1 | 7001 | 20001 |
|---|---:|---:|---:|
| Gemischt mindestens 20 % vor Verteidigung und Hölle | ✓ 22,73 und 33,67 % | ✓ 22,35 und 34,31 % | ✓ 21,37 und 31,68 % |
| Größter Strategieabstand mindestens 30 % | ✓ 33,67 % | ✓ 34,31 % | ✓ 31,68 % |
| 35 bis 40 Tage | ✓ 38,918 | ✓ 38,938 | ✓ 38,380 |
| 4 bis 6 Tode | ✓ 4,173 | ✓ 4,127 | ✓ 4,115 |
| Aufholquote 25 bis 42 % | ✓ 34,91 % | ✗ 44,70 % | ✓ 38,94 % |
| Sieg Stufe 0 höchstens 1 % | ✓ 0,6 % | ✓ 0,7 % | ✓ 0,5 % |
| Sieg Stufe 8 zwischen 7 und 13 % | ✓ 8,6 % | ✓ 8,5 % | ✓ 9,4 % |
| „Kontert“ mindestens 10 % länger als „faul“ | ✓ 12,33 % | ✓ 13,04 % | ✓ 11,39 % |
| Verlust je vorbereitetem Sturm bei „kontert“ höchstens ⅔ des Verlusts je Sturm bei „faul“ | ✓ 58,28 % | ✓ 59,18 % | ✓ 59,44 % |

Bei Seed 7001 sinkt die Dauer von 39,054 auf 38,938 Tage. Damit fällt der Messpunkt für Rückstand von Tag 21 auf Tag 20. Bei gleichem Median von zwei verlorenen Linien liegen 217 statt 287 Welten zurück. Zum Aufholen reichen 39 statt 40 Tage. 14 der 97 Aufholer enden genau an Tag 39. Mit der alten Mindestdauer wären es 83 von 217 (38,25 %).

**Gewinne bei mittel/gemischt auf Stufe 0.** Der erste Gewinntag zählt nur bei Gewinn. Rückhalt und Versorgung sind tatsächliche Summen je Welt einschließlich der Welten ohne Gewinn.

| Front | Ort | Welten mit Gewinn in % | Ø erster Gewinntag | Gezahlter Rückhalt je Welt |
|---|---|---|---|---|
| wie heute | Kirchendorf | 26,3 / 26,2 / 26,6 | 19,82 / 19,75 / 20,02 | 1,315 / 1,310 / 1,330 |
| wie heute | Kloster | 87,2 / 88,3 / 85,3 | 24,15 / 24,02 / 24,07 | 4,356 / 4,403 / 4,242 |
| wie heute | Magierschule | 20,6 / 23,2 / 21,0 | 20,26 / 20,14 / 20,40 | 1,030 / 1,160 / 1,046 |
| wie heute | Greifenhorst | 80,1 / 82,5 / 77,9 | 24,93 / 24,93 / 25,04 | 3,997 / 4,116 / 3,881 |
| faul | Kirchendorf | 0 / 0 / 0 | – | 0 / 0 / 0 |
| faul | Kloster | 7,0 / 5,6 / 6,9 | 29,40 / 29,46 / 30,39 | 0,350 / 0,280 / 0,345 |
| faul | Magierschule | 0 / 0 / 0 | – | 0 / 0 / 0 |
| faul | Greifenhorst | 6,9 / 5,4 / 6,9 | 29,99 / 29,46 / 29,58 | 0,345 / 0,270 / 0,345 |
| kontert | Kirchendorf | 30,0 / 29,3 / 35,1 | 17,09 / 17,69 / 18,00 | 1,500 / 1,460 / 1,744 |
| kontert | Kloster | 82,3 / 79,4 / 81,1 | 22,85 / 22,96 / 22,55 | 4,063 / 3,930 / 4,001 |
| kontert | Magierschule | 19,7 / 20,4 / 17,3 | 18,96 / 18,42 / 19,06 | 0,985 / 1,015 / 0,859 |
| kontert | Greifenhorst | 68,1 / 69,4 / 68,3 | 24,91 / 24,84 / 25,16 | 3,336 / 3,419 / 3,308 |

| Front | Versorgung aus dem Kirchendorf je Welt | Rückhalt für alle Gewinne je Welt |
|---|---|---|
| wie heute | 3,619 / 3,685 / 3,804 | 10,699 / 10,989 / 10,499 |
| faul | 0 / 0 / 0 | 0,695 / 0,550 / 0,690 |
| kontert | 6,353 / 5,212 / 6,750 | 9,884 / 9,824 / 9,912 |

**Wirkung.** Das Kirchendorf liefert im Mittel weniger als 7 der 40 Versorgung für einen Trupp. Kloster und Greifenhorst kosten häufig Rückhalt und liefern noch keine Trupps. Bei weniger als 30 Rückhalt sinkt der Ertrag aller Orte um 30 %. Für eine Bitte braucht der Held 15 Rückhalt. Bei „wie heute“ sinken die erfüllten Bitten je Welt von 2,41–2,48 auf 2,14–2,15. Zusammen mit dem gesinnungsabhängigen Ertrag der eigenen Orte erklärt das den geringen Nutzen für die Dauer.

Auf Stufe 8 liefert das Kirchendorf bei „wie heute“ und „kontert“ im Mittel 13 bis 14 Versorgung je Welt. Die Gewinne kosten zusammen 11,5 bis 15,5 Rückhalt. Die gestiegenen Siegquoten haben unterschiedliche Gründe.

- Bei Seed 1 auf Stufe 8 erreicht der Held den Fürsten in mehr Welten. Bei „wie heute“ sind es 164 statt 151 (+2 Siege), bei „kontert“ 145 statt 130 (+3 Siege).
- Bei Seed 20001 auf Stufe 0 steigt diese Zahl bei „wie heute“ von 19 auf 26 (+1 Sieg), bei „kontert“ von 11 auf 13 (+3 Siege).
- Bei Seed 20001 auf Stufe 8 gewinnt „kontert“ häufiger gegen den Fürsten, 77 von 142 Welten mit Angriff gegenüber 70 von 154. In 19 der 35 neu gewonnenen Welten gehörte das Kirchendorf zeitweise dem Helden. 28 frühere Siege entfallen.

**Regelvergleich.** `--vergleich` mit denselben Seeds, Fronten und 1.000 Welten je Kombination. Spieltage bei mittel/gemischt auf Stufe 0.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 38,9 / 38,9 / 38,4 | 31,6 / 31,2 / 31,5 | 35,5 / 35,2 / 35,0 |
| ohne kurze Front | 35,4 / 35,7 / 36,0 | 29,4 / 28,9 / 28,8 | 31,7 / 31,7 / 31,2 |
| ohne Flüchtlinge | 35,9 / 36,0 / 36,0 | 28,9 / 28,7 / 28,7 | 32,5 / 32,6 / 31,9 |
| ohne Rivalen | 35,8 / 35,9 / 35,6 | 30,1 / 29,8 / 30,1 | 32,5 / 32,1 / 32,1 |
| ohne Versorgung | 34,9 / 34,5 / 34,5 | 31,9 / 31,5 / 31,7 | 33,4 / 33,5 / 33,1 |
| ohne Befreite | 36,2 / 36,4 / 36,1 | 31,0 / 30,7 / 30,8 | 33,6 / 33,1 / 32,7 |
| ohne Ausrüstung | 38,1 / 38,0 / 37,9 | 31,1 / 30,9 / 31,1 | 33,7 / 34,0 / 34,3 |
| ohne Reisezeit | 39,8 / 40,0 / 39,8 | 31,6 / 31,3 / 31,4 | 34,6 / 34,6 / 34,0 |
| ohne Konter | 39,3 / 39,2 / 38,9 | 31,5 / 31,5 / 31,7 | 36,2 / 35,7 / 35,3 |
| ohne Sicht | 39,2 / 39,3 / 38,7 | 31,6 / 31,2 / 31,5 | 35,0 / 35,1 / 35,0 |
| ohne Befestigungen | 42,9 / 43,2 / 42,8 | 31,1 / 31,3 / 31,2 | 42,9 / 42,8 / 42,5 |
| ohne Haltung | 38,9 / 38,9 / 38,4 | 31,6 / 31,2 / 31,5 | 38,8 / 38,7 / 38,0 |
| ohne Siedlungen | 40,1 / 39,6 / 39,6 | 31,9 / 31,5 / 31,7 | 36,5 / 36,1 / 35,7 |
| ohne Gefangene | 38,3 / 38,2 / 38,5 | 31,4 / 31,7 / 31,3 | 35,1 / 34,9 / 35,1 |
| ohne Geister | 38,2 / 38,3 / 38,5 | 31,4 / 31,7 / 31,5 | 34,4 / 35,1 / 34,1 |
| ohne Gesinnung | 39,1 / 39,1 / 38,4 | 31,6 / 31,2 / 31,5 | 35,6 / 35,3 / 35,3 |

Ohne `gesinnung` entfallen die Orte der Kirche samt Gewinnen, Kosten und Vorrang bei „kontert“. Die eigenen Orte liefern wieder unabhängig von der Gesinnung. Ohne `siedlungen` entfallen auch die eigenen Orte. Die Versorgung hängt dann vom gehaltenen Gebiet ab und alle drei Kernarten kommen aus der Basis. Ohne `versorgung` erhält die Basis Erz, die Gewinnkosten bleiben. Ohne `befestigungen` entfallen auch die Mauerplätze. Bei „kontert“ erhöht das die Dauer um 7,4 bis 7,6 Tage.

**Regression.** Mit `--ohne gesinnung` stimmen die bisherigen CSV-Spalten im Kurzlauf und allen drei Vollläufen bytegleich mit T71 überein (600 + 3 × 81.000 Datenzeilen).

## 15. Dezember 2026 – Katapulte, Geschützstellung und Belagerungsdämon (T91)

### Messung vor der Korrektur der Verstärkung

Diese Messung enthält noch Verlegungen von Katapulten ohne rechtzeitig nutzbaren Geschützplatz.

**Ergebnis.** Mit Belagerung sinkt die Dauer gegenüber T90 bei „wie heute“ um 1,69 bis 1,76 Tage und bei „kontert“ um 1,63 bis 1,70 Tage. Bei „faul“ steigt sie um 0,095 bis 0,472 Tage. Vorbereitete Stürme erfüllen bei allen Seeds das Verlustziel. Insgesamt sind 15 von 27 Zielen erreicht.

**Startwerte.** Die Werkstatt kostet 10 Erz, der Start eines Katapulttrupps 5 Erz zusätzlich zur Versorgung. Die Stellung kostet je Stufe 10 / 15 / 20 Erz und bietet 1 / 2 / 3 Plätze. Katapulte marschieren mit Tempo ½. Ihr Beschuss senkt den Aufmarsch vor der Sturmwahl um 0,25 je gewichtetem Stärkepunkt. Je Druckpunkt kosten Belagerungsdämonen jede stehende Befestigung 0,2 Zustand, Brecher 0,1. Die Konterfaktoren beider Seiten sind über die vier aktiven Rollen auf Zeilen- und Spaltenmittel 1 normiert.

**Vollläufe.** Godot 4.7.2, 1.000 Welten je Kombination mit `--front "wie_heute,faul,kontert"`. Dreiergruppen stehen für die Seeds **1 / 7001 / 20001**. Dauer und Frontwerte gelten für mittel/gemischt auf Stufe 0, Siegquoten für stark/gemischt.

| Front | Stand | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | T71 | 39,131 / 39,054 / 38,385 | 0,6 / 0,7 / 0,4 | 8,4 / 9,0 / 9,5 |
| wie heute | T90 | 38,918 / 38,938 / 38,380 | 0,6 / 0,7 / 0,5 | 8,6 / 8,5 / 9,4 |
| wie heute | T91 | 37,226 / 37,183 / 36,628 | 0,2 / 0,3 / 0,2 | 3,9 / 4,2 / 4,0 |
| faul | T71 | 31,579 / 31,163 / 31,462 | 0,0 / 0,0 / 0,0 | 0,0 / 0,0 / 0,1 |
| faul | T90 | 31,568 / 31,156 / 31,456 | 0,0 / 0,0 / 0,0 | 0,0 / 0,0 / 0,1 |
| faul | T91 | 31,872 / 31,628 / 31,551 | 0,0 / 0,0 / 0,0 | 0,0 / 0,0 / 0,1 |
| kontert | T71 | 35,638 / 35,305 / 35,346 | 0,5 / 0,7 / 0,2 | 6,6 / 7,3 / 7,0 |
| kontert | T90 | 35,459 / 35,220 / 35,038 | 0,2 / 0,5 / 0,5 | 6,9 / 6,1 / 7,7 |
| kontert | T91 | 33,770 / 33,592 / 33,341 | 0,0 / 0,0 / 0,0 | 1,7 / 1,6 / 1,5 |

**Ziele aus Plan 1b und T58.** Die ersten sieben Ziele gelten für „wie heute“. Auf Stufe 0 zählt die höchste Siegquote der drei Profile. ✓ bedeutet erreicht, ✗ verfehlt. Alle Ziele sind geprüft.

| Ziel | 1 | 7001 | 20001 |
|---|---|---|---|
| Gemischt je ≥ 20 % vor Verteidigung und Hölle | ✗ 18,63 und 31,07 % | ✗ 16,58 und 31,06 % | ✗ 16,35 und 27,47 % |
| Größter Strategieabstand ≥ 30 % | ✓ 31,07 % | ✓ 31,06 % | ✗ 27,47 % |
| 35 bis 40 Tage | ✓ 37,226 | ✓ 37,183 | ✓ 36,628 |
| 4 bis 6 Tode | ✗ 3,969 | ✓ 4,000 | ✗ 3,998 |
| Aufholquote 25 bis 42 % | ✓ 37,59 % | ✓ 37,59 % | ✓ 38,61 % |
| Sieg Stufe 0 höchstens 1 % | ✓ 0,2 % | ✓ 0,3 % | ✓ 0,2 % |
| Sieg Stufe 8 zwischen 7 und 13 % | ✗ 3,9 % | ✗ 4,2 % | ✗ 4,0 % |
| „Kontert“ ≥ 10 % länger als „faul“ | ✗ 5,96 % | ✗ 6,21 % | ✗ 5,67 % |
| Verlust je vorbereitetem Sturm bei „kontert“ ≤ ⅔ des Verlusts je Sturm bei „faul“ | ✓ 63,87 % | ✓ 64,38 % | ✓ 65,38 % |

**Sturmziel.** Die Fallquote ist der Anteil der verglichenen Stürme, bei denen die Linie während der Messung fällt. Der Verlust ist in Linienpunkten angegeben.

| Verglichene Gruppe | Stürme insgesamt | Verlust je Sturm | Fallquote in % |
|---|---|---|---|
| faul · alle | 4534 / 4506 / 4561 | 33,704 / 33,384 / 33,480 | 37,69 / 39,88 / 38,15 |
| kontert · vorbereitet | 630 / 648 / 587 | 21,527 / 21,491 / 21,888 | 29,68 / 31,79 / 35,78 |

**Beschuss, Produktion und Erz je Welt.** Der Abzug zählt die tatsächlich entfernte Stärke. Der Aufpreis fertiger Katapulte ist ihre Anzahl mal 5. Die Erzbilanz zählt stattdessen jede Abbuchung beim Start einmal, einschließlich abgebrochener und unfertiger Aufträge. Bau und Reparatur enthalten Mauer und Stellung. In allen 243.000 Welten entsprechen Ausgaben und Rest dem Startvorrat plus Ertrag.

| Front | Abzug durch Beschuss | Stürme | Fertige Katapulte | Erz für fertige Katapulte |
|---|---|---|---|---|
| wie heute | 17,091 / 17,051 / 15,874 | 5,722 / 5,699 / 5,622 | 1,443 / 1,446 / 1,377 | 7,215 / 7,230 / 6,885 |
| faul | 9,595 / 10,593 / 8,904 | 4,534 / 4,506 / 4,561 | 1,353 / 1,353 / 1,313 | 6,765 / 6,765 / 6,565 |
| kontert | 12,081 / 12,611 / 12,036 | 4,909 / 4,798 / 4,820 | 2,354 / 2,332 / 2,332 | 11,770 / 11,660 / 11,660 |

| Front | Werkstatt | Bau | Reparatur | Katapultstarts | Reiterstarts |
|---|---|---|---|---|---|
| wie heute | 9,860 / 9,840 / 9,750 | 46,540 / 45,160 / 43,440 | 26,056 / 25,891 / 25,499 | 7,575 / 7,500 / 7,275 | 12,340 / 12,290 / 12,265 |
| faul | 9,860 / 9,820 / 9,820 | 33,520 / 33,390 / 31,760 | 21,301 / 21,432 / 20,048 | 7,230 / 7,165 / 6,990 | 11,950 / 11,830 / 11,660 |
| kontert | 7,770 / 7,750 / 7,670 | 38,570 / 38,195 / 36,385 | 18,176 / 18,145 / 17,044 | 12,365 / 12,200 / 12,260 | 11,810 / 11,710 / 11,775 |

**Wirkung und verfehlte Ziele.**

- Bei „wie heute“ fließen rund 17 Erz in Werkstatt und Katapultstarts. Gegenüber T90 sinkt der Ertrag um 7 bis 9 Erz, die Reparatur kostet 2 bis 4 Erz mehr. Für den Bau beider Befestigungen bleiben 43 bis 47 statt 64 bis 67 Erz für Mauern allein. Nur in 581 bis 623 von 1.000 Welten schießen Katapulte. Die Zahl der Stürme sinkt um rund 0,6 je Welt. Das gleicht den Rückgang beim Bau und den zusätzlichen Gebäudeschaden nicht aus.
- Die Dauer bei reiner Verteidigung ändert sich gegenüber T90 um höchstens 0,33 Tage. Der Vorsprung der gemischten Strategie bleibt damit unter 20 %. Bei Seed 20001 hält die reine Höllenstrategie 28,735 Tage, die gemischte 36,628. Damit bleibt auch der größte Abstand unter 30 %. Mit der kürzeren Dauer sinken die Einsätze bei Seed 1 von 20,249 auf 19,519 und bei Seed 20001 von 20,010 auf 19,222 je Welt. Damit fehlen bei diesen Seeds 31 bzw. 2 Tode in 1.000 Welten bis zum Ziel.
- Auf Stufe 8 bei „wie heute“ und starkem Profil steigen die Reparaturkosten von 83 bis 84 auf 122 bis 124 Erz. Die Dauer sinkt von rund 55 auf 49 bis 50 Tage. Der Held erreicht den Fürsten in 80 / 88 / 84 statt 164 / 161 / 162 Welten. Die Siegquote bleibt bei rund 4 %. Bei stark/gemischt steigt keine Siegquote gegenüber T90 oder T71. Bei mittel auf Stufe 0 und Seed 7001 erreicht der Held den Fürsten einmal und siegt. In T90 scheiterten dort alle vier Welten mit Angriff.
- „Kontert“ baut die meisten Katapulte. Als Reservisten tragen diese nichts zur Sturmvorbereitung bei. Die Bauausgaben sinken von 55 bis 58 auf 36 bis 39 Erz. Pro 1.000 Welten treffen 587 bis 648 statt 1.583 bis 1.657 Stürme auf passende Reserve. „Faul“ kann die zusätzlichen Kosten weitgehend aus dem bisherigen Rest von 24 bis 26 Erz decken. So schrumpft der Vorsprung von „kontert“ auf rund 6 %.

**Regelvergleich.** `--vergleich` mit denselben Seeds, Fronten und 1.000 Welten je Kombination. Spieltage bei mittel/gemischt auf Stufe 0.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 37,2 / 37,2 / 36,6 | 31,9 / 31,6 / 31,6 | 33,8 / 33,6 / 33,3 |
| ohne kurze Front | 34,0 / 34,1 / 33,8 | 29,5 / 28,9 / 29,0 | 30,4 / 30,3 / 30,4 |
| ohne Flüchtlinge | 34,7 / 34,4 / 34,2 | 29,2 / 28,8 / 28,8 | 30,8 / 30,6 / 30,6 |
| ohne Rivalen | 34,0 / 34,1 / 33,5 | 29,9 / 29,7 / 29,7 | 30,9 / 30,5 / 30,6 |
| ohne Versorgung | 34,2 / 33,9 / 34,0 | 31,9 / 31,4 / 31,7 | 32,2 / 32,3 / 32,2 |
| ohne Befreite | 35,1 / 35,4 / 35,0 | 31,2 / 30,9 / 31,2 | 32,0 / 32,0 / 32,0 |
| ohne Ausrüstung | 36,3 / 36,3 / 36,3 | 31,3 / 31,2 / 31,1 | 32,7 / 33,0 / 32,9 |
| ohne Reisezeit | 37,9 / 37,7 / 37,7 | 31,9 / 31,5 / 31,5 | 33,2 / 32,7 / 32,5 |
| ohne Konter | 37,5 / 37,4 / 37,1 | 31,9 / 31,9 / 31,8 | 34,0 / 33,9 / 34,1 |
| ohne Sicht | 36,9 / 37,4 / 36,9 | 31,9 / 31,6 / 31,6 | 33,6 / 33,9 / 33,4 |
| ohne Befestigungen | 43,4 / 43,0 / 42,3 | 31,2 / 31,1 / 31,3 | 42,4 / 42,6 / 42,2 |
| ohne Haltung | 37,2 / 37,2 / 36,6 | 31,9 / 31,6 / 31,6 | 35,2 / 35,8 / 35,0 |
| ohne Siedlungen | 37,9 / 38,0 / 37,6 | 31,9 / 31,7 / 31,7 | 34,6 / 34,1 / 33,7 |
| ohne Gefangene | 37,1 / 37,2 / 36,8 | 31,6 / 31,7 / 31,5 | 34,1 / 33,7 / 33,8 |
| ohne Geister | 36,3 / 37,0 / 36,8 | 31,7 / 32,0 / 31,4 | 32,9 / 33,6 / 32,9 |
| ohne Gesinnung | 37,3 / 37,2 / 36,7 | 31,9 / 31,6 / 31,6 | 33,9 / 33,6 / 33,6 |
| ohne Belagerung | 38,9 / 38,9 / 38,4 | 31,6 / 31,2 / 31,5 | 35,5 / 35,2 / 35,0 |

Ohne `belagerung` entfallen die vierte Rolle, Werkstatt, Katapulte und Stellungen. Ohne `konter` bleiben der Platzbedarf und der Beschuss mit neutralem Gewicht. Ohne `haltung` entfällt die Reserve. Ohne `befestigungen` fehlen alle Plätze und die Bots verzichten auf die Werkstatt. Erz erhöht dann direkt die Verteidigung. Bei „kontert“ steigt die Dauer dadurch um 8,6 bis 9,0 Tage. Ohne `versorgung` gibt es Ersatzerz, keine Truppstarts und keinen Werkstattkauf durch den Bot. Ohne `gesinnung` fehlen die Orte der Kirche und ihre Gewinnkosten. Ohne `siedlungen` kommen die drei Kernarten aus der Basis. Katapulte brauchen weiter die Werkstatt.

**Regression.** Ohne `belagerung` sind die bisherigen CSV-Spalten im Kurzlauf und allen drei Vollläufen bytegleich mit T90 (600 + 3 × 81.000 Datenzeilen).

### Messung mit korrigierter Verstärkung

16. Dezember 2026, Godot 4.7.2. Ein Katapult zählt als Verstärkung, wenn es bis zum geschätzten Falltag einen Geschützplatz beziehen kann. Die Vollläufe verwenden 1.000 Welten je Kombination mit `--front "wie_heute,faul,kontert"`. Die Dreiergruppen stehen für die Seeds **1 / 7001 / 20001**.

**Dauer und Siege.** T71 und T90 stehen in der Vergleichstabelle oben. Die Dauer gilt für mittel/gemischt auf Stufe 0, die Siegquoten für stark/gemischt.

| Front | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|
| wie heute | 37,226 / 37,183 / 36,628 | 0,2 / 0,3 / 0,2 | 3,9 / 4,2 / 4,0 |
| faul | 31,872 / 31,628 / 31,551 | 0,0 / 0,0 / 0,0 | 0,0 / 0,0 / 0,1 |
| kontert | 33,628 / 33,544 / 33,320 | 0,0 / 0,0 / 0,0 | 1,9 / 1,5 / 1,8 |

**Ziele aus Plan 1b und T58.** 15 von 27 Zielprüfungen sind erfüllt. Die ersten sieben Ziele gelten für „wie heute“. Auf Stufe 0 zählt die höchste Siegquote der drei Profile.

| Ziel | 1 | 7001 | 20001 |
|---|---|---|---|
| Gemischt je ≥ 20 % vor Verteidigung und Hölle | ✗ 18,63 und 31,07 % | ✗ 16,58 und 31,06 % | ✗ 16,35 und 27,47 % |
| Größter Strategieabstand ≥ 30 % | ✓ 31,07 % | ✓ 31,06 % | ✗ 27,47 % |
| 35 bis 40 Tage | ✓ 37,226 | ✓ 37,183 | ✓ 36,628 |
| 4 bis 6 Tode | ✗ 3,969 | ✓ 4,000 | ✗ 3,998 |
| Aufholquote 25 bis 42 % | ✓ 37,59 % | ✓ 37,59 % | ✓ 38,61 % |
| Sieg Stufe 0 höchstens 1 % | ✓ 0,2 % | ✓ 0,3 % | ✓ 0,2 % |
| Sieg Stufe 8 zwischen 7 und 13 % | ✗ 3,9 % | ✗ 4,2 % | ✗ 4,0 % |
| „Kontert“ ≥ 10 % länger als „faul“ | ✗ 5,51 % | ✗ 6,06 % | ✗ 5,61 % |
| Verlust je vorbereitetem Sturm bei „kontert“ ≤ ⅔ des Verlusts je Sturm bei „faul“ | ✓ 63,47 % | ✓ 64,57 % | ✓ 65,21 % |

**Sturmziel.** Verlust in Linienpunkten je Sturm. Die Fallquote bezieht sich auf die verglichenen Stürme.

| Verglichene Gruppe | Stürme insgesamt | Verlust je Sturm | Fallquote in % |
|---|---|---|---|
| faul · alle | 4534 / 4506 / 4561 | 33,704 / 33,384 / 33,480 | 37,69 / 39,88 / 38,15 |
| kontert · vorbereitet | 634 / 670 / 600 | 21,391 / 21,556 / 21,832 | 31,23 / 31,94 / 37,50 |

**Beschuss, Produktion und Erz je Welt.** Fertige Katapulte kosten je 5 Erz. Die Erzbilanz zählt die Ausgaben aller Starts einschließlich abgebrochener und unfertiger Aufträge. In allen 243.000 Welten entsprechen Ausgaben und Rest dem Startvorrat plus Ertrag.

| Front | Abzug durch Beschuss | Stürme | Fertige Katapulte | Erz für fertige Katapulte |
|---|---|---|---|---|
| wie heute | 17,091 / 17,051 / 15,874 | 5,722 / 5,699 / 5,622 | 1,443 / 1,446 / 1,377 | 7,215 / 7,230 / 6,885 |
| faul | 9,595 / 10,593 / 8,904 | 4,534 / 4,506 / 4,561 | 1,353 / 1,353 / 1,313 | 6,765 / 6,765 / 6,565 |
| kontert | 12,142 / 12,318 / 11,978 | 4,860 / 4,771 / 4,804 | 2,338 / 2,330 / 2,325 | 11,690 / 11,650 / 11,625 |

| Front | Werkstatt | Bau | Reparatur | Katapultstarts | Reiterstarts |
|---|---|---|---|---|---|
| wie heute | 9,860 / 9,840 / 9,750 | 46,540 / 45,160 / 43,440 | 26,056 / 25,891 / 25,499 | 7,575 / 7,500 / 7,275 | 12,340 / 12,290 / 12,265 |
| faul | 9,860 / 9,820 / 9,820 | 33,520 / 33,390 / 31,760 | 21,301 / 21,432 / 20,048 | 7,230 / 7,165 / 6,990 | 11,950 / 11,830 / 11,660 |
| kontert | 7,770 / 7,750 / 7,670 | 38,240 / 37,665 / 35,865 | 18,309 / 18,083 / 16,652 | 12,230 / 12,180 / 12,205 | 11,740 / 11,705 / 11,715 |

**Wirkung und verfehlte Ziele.** Die CSV-Zeilen für „wie heute“ und „faul“ sind bytegleich mit der vorherigen T91-Messung. Die Gründe für die verfehlten Ziele bei „wie heute“ stehen in deren Auswertung oben.

- „Kontert“ hält 0,021 bis 0,142 Tage kürzer als vor der Korrektur und 1,676 bis 1,831 Tage kürzer als in T90. Werkstatt und Katapultstarts binden rund 20 Erz je Welt. Im Vergleich zu T90 sinken die Bauausgaben von 55 bis 58 auf 36 bis 38 Erz. Statt 1.583 bis 1.657 Stürmen je 1.000 Welten treffen 600 bis 670 auf passende Reserve. Katapulte tragen in Reserve weiterhin nichts zur Vorbereitung bei. Der Vorsprung vor „faul“ bleibt unter dem Ziel von 10 %.
- Die Siegquoten bei „kontert“ bleiben unter T90 und T71. Gegenüber dem bisherigen T91-Stand erreicht der Held den Fürsten auf Stufe 8 in 38 / 32 / 35 statt 37 / 35 / 38 Welten und gewinnt dort 19 / 15 / 18 statt 17 / 16 / 15 Mal.

**Regelvergleich.** `--vergleich` mit denselben Seeds, Fronten und 1.000 Welten je Kombination. Spieltage bei mittel/gemischt auf Stufe 0.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 37,2 / 37,2 / 36,6 | 31,9 / 31,6 / 31,6 | 33,6 / 33,5 / 33,3 |
| ohne kurze Front | 34,0 / 34,1 / 33,8 | 29,5 / 28,9 / 29,0 | 30,3 / 30,1 / 30,2 |
| ohne Flüchtlinge | 34,7 / 34,4 / 34,2 | 29,2 / 28,8 / 28,8 | 30,8 / 30,4 / 30,5 |
| ohne Rivalen | 34,0 / 34,1 / 33,5 | 29,9 / 29,7 / 29,7 | 30,8 / 30,4 / 30,6 |
| ohne Versorgung | 34,2 / 33,9 / 34,0 | 31,9 / 31,4 / 31,7 | 32,2 / 32,3 / 32,2 |
| ohne Befreite | 35,1 / 35,4 / 35,0 | 31,2 / 30,9 / 31,2 | 31,9 / 32,0 / 31,9 |
| ohne Ausrüstung | 36,3 / 36,3 / 36,3 | 31,3 / 31,2 / 31,1 | 32,6 / 32,9 / 32,7 |
| ohne Reisezeit | 37,9 / 37,7 / 37,7 | 31,9 / 31,5 / 31,5 | 33,2 / 32,7 / 32,6 |
| ohne Konter | 37,5 / 37,4 / 37,1 | 31,9 / 31,9 / 31,8 | 34,0 / 34,0 / 33,9 |
| ohne Sicht | 36,9 / 37,4 / 36,9 | 31,9 / 31,6 / 31,6 | 33,4 / 33,8 / 33,3 |
| ohne Befestigungen | 43,4 / 43,0 / 42,3 | 31,2 / 31,1 / 31,3 | 42,4 / 42,6 / 42,2 |
| ohne Haltung | 37,2 / 37,2 / 36,6 | 31,9 / 31,6 / 31,6 | 35,1 / 35,6 / 34,9 |
| ohne Siedlungen | 37,9 / 38,0 / 37,6 | 31,9 / 31,7 / 31,7 | 34,6 / 34,0 / 33,8 |
| ohne Gefangene | 37,1 / 37,2 / 36,8 | 31,6 / 31,7 / 31,5 | 33,9 / 33,6 / 33,7 |
| ohne Geister | 36,3 / 37,0 / 36,8 | 31,7 / 32,0 / 31,4 | 32,8 / 33,3 / 32,7 |
| ohne Gesinnung | 37,3 / 37,2 / 36,7 | 31,9 / 31,6 / 31,6 | 33,7 / 33,6 / 33,4 |
| ohne Belagerung | 38,9 / 38,9 / 38,4 | 31,6 / 31,2 / 31,5 | 35,5 / 35,2 / 35,0 |

Ohne `befestigungen` fehlen die Geschützplätze und der Bot spart den Werkstattkauf. Erz fließt direkt in die Verteidigung. „Kontert“ hält dann rund neun Tage länger. Die Kopplung der übrigen Abschaltungen gilt wie in der Auswertung oben.

**Regression.** Ohne `belagerung` sind alle 67 bisherigen CSV-Spalten im Kurzlauf und in den drei Vollläufen bytegleich mit T90 (600 plus 3 × 81.000 Datenzeilen).

## 16. Dezember 2026 – Magier, Priester und Beschwörer (T92)

**Messung vom 17. Dezember 2026 mit `--ohne flieger`.** Die Heldenwahl berücksichtigt herbeigerufene Imps. „Kontert“ stimmt Haltung, Produktion und Verstärkung auf die verfügbaren Reiter und den offenen Durchbruch ab.

Godot 4.7.2, 1.000 Welten je Kombination, `--front "wie_heute,faul,kontert"`. Alle Dreiergruppen folgen den Seeds **1 / 7001 / 20001**. Gemessen wird das Paket `magie` mit fünf Erz je Magier- oder Priestertrupp und Imps im Wert von 20 % des täglichen Beschwörerdrucks.

**Dauer und Siege.** Tage bei mittel/gemischt auf Stufe 0, Siegquoten bei stark/gemischt. T91 verwendet die korrigierte Verstärkung.

| Front | Stand | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | T71 | 39,131 / 39,054 / 38,385 | 0,6 / 0,7 / 0,4 | 8,4 / 9,0 / 9,5 |
| | T91 | 37,226 / 37,183 / 36,628 | 0,2 / 0,3 / 0,2 | 3,9 / 4,2 / 4,0 |
| | T92 | 36,553 / 36,716 / 36,290 | 0,1 / 0,3 / 0,2 | 4,7 / 3,3 / 3,3 |
| faul | T71 | 31,579 / 31,163 / 31,462 | 0 / 0 / 0 | 0 / 0 / 0,1 |
| | T91 | 31,872 / 31,628 / 31,551 | 0 / 0 / 0 | 0 / 0 / 0,1 |
| | T92 | 30,913 / 30,572 / 30,776 | 0,0 / 0,0 / 0,0 | 0,0 / 0,1 / 0,0 |
| kontert | T71 | 35,638 / 35,305 / 35,346 | 0,5 / 0,7 / 0,2 | 6,6 / 7,3 / 7,0 |
| | T91 | 33,628 / 33,544 / 33,320 | 0 / 0 / 0 | 1,9 / 1,5 / 1,8 |
| | T92 | 34,888 / 34,175 / 34,551 | 0,1 / 0,1 / 0,1 | 3,2 / 4,0 / 3,4 |

**Ziele aus Plan 1b und T58.** 16 von 27 Prüfungen sind erfüllt. Die ersten sieben Ziele gelten für „wie heute“.

| Ziel | 1 | 7001 | 20001 |
|---|---|---|---|
| Gemischt je ≥ 20 % vor Verteidigung und Hölle | ✗ 18,42 und 30,76 % | ✗ 17,84 und 29,79 % | ✗ 17,53 und 28,19 % |
| Abstand beste zu schlechtester Strategie ≥ 30 % | ✓ 30,76 % | ✗ 29,79 % | ✗ 28,19 % |
| 35 bis 40 Tage | ✓ 36,553 | ✓ 36,716 | ✓ 36,290 |
| 4 bis 6 Tode | ✗ 3,958 | ✗ 3,949 | ✗ 3,966 |
| Aufholquote 25 bis 42 % | ✓ 97/270 (36 %) | ✓ 80/221 (36 %) | ✓ 93/229 (41 %) |
| Sieg Stufe 0 höchstens 1 % über alle Profile | ✓ 0,1 % | ✓ 0,3 % | ✓ 0,2 % |
| Sieg stark Stufe 8 zwischen 7 und 13 % | ✗ 4,7 % | ✗ 3,3 % | ✗ 3,3 % |
| „Kontert“ ≥ 10 % länger als „faul“ | ✓ 12,86 % | ✓ 11,79 % | ✓ 12,27 % |
| Verlust je vorbereitetem Sturm ≤ ⅔ des Verlusts bei „faul“ | ✓ 20,428 zu 33,772 | ✓ 20,807 zu 33,599 | ✓ 20,919 zu 33,423 |

**Wirkung je Welt.** Mittel/gemischt, Stufe 0. Die Messung erfasst alle Abschnitte unabhängig von der Sicht.

| Front | Geheilte Stärke | Beschworene Stärke | Durch Reiter unterbundene Beschwörungen |
|---|---|---|---|
| wie heute | 2,077 / 2,482 / 2,542 | 129,600 / 132,230 / 129,529 | 62,602 / 63,174 / 62,052 |
| faul | 0,030 / 0,017 / 0,025 | 175,891 / 180,402 / 175,916 | 30,913 / 30,572 / 30,776 |
| kontert | 0,508 / 0,368 / 0,423 | 118,646 / 114,261 / 115,381 | 47,305 / 46,912 / 47,218 |

| Front | Art | Fertige Trupps | Erz für fertige Trupps | Erz für alle Starts |
|---|---|---|---|---|
| wie heute | Magier | 0,014 / 0,009 / 0,010 | 0,070 / 0,045 / 0,050 | 0,105 / 0,070 / 0,100 |
| wie heute | Priester | 0,265 / 0,323 / 0,322 | 1,325 / 1,615 / 1,610 | 1,630 / 1,830 / 1,870 |
| faul | Magier | 0,000 / 0,000 / 0,000 | 0,000 / 0,000 / 0,000 | 0,000 / 0,000 / 0,000 |
| faul | Priester | 0,008 / 0,010 / 0,007 | 0,040 / 0,050 / 0,035 | 0,080 / 0,070 / 0,070 |
| kontert | Magier | 0,041 / 0,041 / 0,037 | 0,205 / 0,205 / 0,185 | 0,280 / 0,275 / 0,255 |
| kontert | Priester | 0,136 / 0,125 / 0,123 | 0,680 / 0,625 / 0,615 | 0,880 / 0,875 / 0,860 |

Die Erzbilanz stimmt in allen 243.000 Welten des Volllaufs. Abgebrochene und unfertige Aufträge zählen mit ihrer Abbuchung beim Start.

**Einordnung.**

- „Wie heute“ liegt 2,1 bis 2,6 Tage hinter T71. Schon die Belagerung kostet Zeit. Die zusätzliche Heilung gleicht den täglichen Impdruck kaum aus. Die reine Verteidigung hält 30,87 bis 31,16 Tage. Für 20 % Vorsprung wären 37,04 bis 37,39 Tage nötig. Gegen die Höllenstrategie reichen nur bei Seed 1 die 30 % Abstand. Bei 19,1 bis 19,3 Einsätzen fehlen 34 bis 51 Tode je 1.000 Welten.
- Auf Stufe 8 erreicht der starke Held bei „wie heute“ in 79 / 85 / 74 Welten den Fürsten. Für 70 Siege müsste er fast alle Kämpfe gewinnen. Bei Seed 1 gewinnt er 47 von 79 statt 39 von 80. Bei „faul“ trifft der Impdruck auf fast keine Heilung. Bei Seed 7001 kostet das gegenüber T91 gut einen Tag. Einer von drei Fürstenangriffen gelingt statt zuvor keiner.
- „Kontert“ gibt mit Magiern und Bogenschützen gegen Brecher 43 bis 45 statt 36 bis 38 Erz für Bau aus. Bei 1.125 / 1.110 / 1.160 Stürmen steht passende Reserve bereit, in T91 bei 634 / 670 / 600. Die längere Dauer bringt auf Stufe 8 in 65 / 77 / 67 statt 38 / 32 / 35 Welten einen Fürstenangriff. Auf Stufe 0 sind es 7 / 6 / 5 statt 4 / 3 / 0, mit je einem Sieg. Bei Seed 7001 bleibt der Rückstand auf T71 trotz des Zugewinns gegenüber T91 bei gut einem Tag.

**Regelvergleich.** Spieltage bei mittel/gemischt auf Stufe 0 mit `--vergleich`.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 36,6 / 36,7 / 36,3 | 30,9 / 30,6 / 30,8 | 34,9 / 34,2 / 34,6 |
| ohne kurze Front | 33,3 / 33,5 / 33,3 | 28,5 / 28,3 / 28,5 | 31,6 / 30,9 / 31,0 |
| ohne Flüchtlinge | 33,5 / 33,7 / 33,3 | 28,1 / 27,9 / 28,1 | 31,8 / 31,1 / 31,3 |
| ohne Rivalen | 33,1 / 33,4 / 32,9 | 29,0 / 28,7 / 28,9 | 31,6 / 31,2 / 31,4 |
| ohne Versorgung | 33,7 / 33,7 / 33,7 | 31,0 / 30,5 / 30,7 | 32,3 / 32,2 / 32,4 |
| ohne Befreite | 34,6 / 34,3 / 34,7 | 30,6 / 30,2 / 30,3 | 32,6 / 32,3 / 32,1 |
| ohne Ausrüstung | 35,6 / 36,1 / 35,6 | 30,5 / 30,3 / 30,2 | 34,0 / 33,4 / 33,7 |
| ohne Reisezeit | 37,3 / 37,2 / 37,1 | 30,9 / 30,6 / 30,7 | 33,9 / 34,3 / 33,7 |
| ohne Konter | 37,0 / 36,9 / 36,7 | 31,0 / 30,7 / 30,8 | 34,5 / 34,5 / 34,5 |
| ohne Sicht | 36,7 / 36,9 / 36,8 | 30,9 / 30,6 / 30,8 | 37,1 / 37,2 / 36,8 |
| ohne Befestigungen | 42,1 / 42,1 / 41,9 | 30,1 / 30,2 / 30,2 | 41,9 / 41,6 / 41,1 |
| ohne Haltung | 36,6 / 36,7 / 36,3 | 30,9 / 30,6 / 30,8 | 37,2 / 36,9 / 36,7 |
| ohne Siedlungen | 37,5 / 37,4 / 37,2 | 31,0 / 30,6 / 30,8 | 35,1 / 34,6 / 34,9 |
| ohne Gefangene | 36,9 / 36,6 / 36,5 | 30,7 / 30,7 / 30,7 | 34,4 / 34,4 / 33,9 |
| ohne Geister | 35,6 / 36,2 / 36,1 | 31,0 / 30,8 / 30,8 | 33,6 / 33,7 / 33,9 |
| ohne Gesinnung | 36,7 / 36,7 / 36,3 | 30,9 / 30,6 / 30,8 | 34,9 / 34,6 / 34,4 |
| ohne Belagerung | 37,9 / 38,1 / 38,0 | 30,0 / 30,0 / 30,1 | 34,9 / 34,2 / 34,2 |
| ohne Magie | 37,2 / 37,2 / 36,6 | 31,9 / 31,6 / 31,6 | 33,6 / 33,5 / 33,3 |

Ohne `sicht` erkennt „kontert“ auch nicht führende Beschwörer fast immer. Bei anwesenden Reitern und geschlossenem Durchbruch bleiben die Trupps häufiger im Feld. Sie unterbinden 71,0 / 72,2 / 70,7 statt 47,3 / 46,9 / 47,2 Beschwörungen je Welt. Nur 147 / 147 / 145 Stürme treffen auf passende Reserve. Die tägliche Feldverteidigung und das Unterbinden der Imps tragen zum Gewinn von 2,2 bis 3,1 Tagen bei. Ohne `haltung` bleiben die Reiter im Feld. Ohne `siedlungen` oder `gesinnung` fehlen Magierschule und Kloster, die Beschwörer bleiben aktiv. Die Basis ersetzt bei fehlenden Siedlungen nur die drei Kernarten. Ohne `befestigungen` entfallen Mauer- und Geschützplätze und der Bot spart die Werkstatt. Ohne `belagerung` entfallen Katapulte und Belagerungsdämonen. Ohne `geister` fehlen die Offiziere.

**Regression.** Ohne `magie` stimmen die 71 bisherigen CSV-Spalten im Kurzlauf und allen drei Vollläufen bytegenau mit T91 überein (600 plus 3 × 81.000 Datenzeilen).

<details>
<summary>Frühere Messung vor Anpassung des Bots</summary>

Godot 4.7.2, 1.000 Welten je Kombination, `--front "wie_heute,faul,kontert"`. Alle Dreiergruppen folgen den Seeds **1 / 7001 / 20001**. Gemessen wird das Paket `magie` mit fünf Erz je Magier- oder Priestertrupp und Imps im Wert von 20 % des täglichen Beschwörerdrucks.

**Dauer und Siege.** Tage bei mittel/gemischt auf Stufe 0, Siegquoten bei stark/gemischt. T91 verwendet die korrigierte Verstärkung.

| Front | Stand | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | T71 | 39,131 / 39,054 / 38,385 | 0,6 / 0,7 / 0,4 | 8,4 / 9,0 / 9,5 |
| | T91 | 37,226 / 37,183 / 36,628 | 0,2 / 0,3 / 0,2 | 3,9 / 4,2 / 4,0 |
| | T92 | 36,544 / 36,709 / 36,229 | 0,1 / 0,3 / 0,2 | 4,4 / 3,2 / 3,5 |
| faul | T71 | 31,579 / 31,163 / 31,462 | 0 / 0 / 0 | 0 / 0 / 0,1 |
| | T91 | 31,872 / 31,628 / 31,551 | 0 / 0 / 0 | 0 / 0 / 0,1 |
| | T92 | 30,953 / 30,545 / 30,733 | 0 / 0 / 0 | 0 / 0,1 / 0 |
| kontert | T71 | 35,638 / 35,305 / 35,346 | 0,5 / 0,7 / 0,2 | 6,6 / 7,3 / 7,0 |
| | T91 | 33,628 / 33,544 / 33,320 | 0 / 0 / 0 | 1,9 / 1,5 / 1,8 |
| | T92 | 34,736 / 34,260 / 34,574 | 0,1 / 0,1 / 0,1 | 3,6 / 3,8 / 3,6 |

**Ziele aus Plan 1b und T58.** 16 von 27 Prüfungen sind erfüllt. Die ersten sieben Ziele gelten für „wie heute“.

| Ziel | 1 | 7001 | 20001 |
|---|---|---|---|
| Gemischt je ≥ 20 % vor Verteidigung und Hölle | ✗ 18,37 und 30,68 % | ✗ 17,82 und 29,92 % | ✗ 17,34 und 28,13 % |
| Abstand beste zu schlechtester Strategie ≥ 30 % | ✓ 30,68 % | ✗ 29,92 % | ✗ 28,13 % |
| 35 bis 40 Tage | ✓ 36,544 | ✓ 36,709 | ✓ 36,229 |
| 4 bis 6 Tode | ✗ 3,947 | ✗ 3,935 | ✗ 3,963 |
| Aufholquote 25 bis 42 % | ✓ 34 % | ✓ 36 % | ✓ 41 % |
| Sieg Stufe 0 höchstens 1 % über alle Profile | ✓ 0,1 % | ✓ 0,3 % | ✓ 0,2 % |
| Sieg stark Stufe 8 zwischen 7 und 13 % | ✗ 4,4 % | ✗ 3,2 % | ✗ 3,5 % |
| „Kontert“ ≥ 10 % länger als „faul“ | ✓ 12,22 % | ✓ 12,16 % | ✓ 12,50 % |
| Verlust je vorbereitetem Sturm ≤ ⅔ des Verlusts bei „faul“ | ✓ 20,812 zu 33,757 | ✓ 21,185 zu 33,494 | ✓ 20,963 zu 33,486 |

**Wirkung je Welt.** Mittel/gemischt, Stufe 0. Die Messung erfasst alle Abschnitte unabhängig von der Sicht.

| Front | Geheilte Stärke | Beschworene Stärke | Durch Reiter unterbundene Beschwörungen |
|---|---|---|---|
| wie heute | 2,114 / 2,510 / 2,529 | 129,955 / 132,106 / 129,298 | 62,529 / 63,199 / 61,835 |
| faul | 0,033 / 0,017 / 0,025 | 176,530 / 179,979 / 175,822 | 30,953 / 30,545 / 30,733 |
| kontert | 0,443 / 0,418 / 0,480 | 114,159 / 110,054 / 110,815 | 47,428 / 47,319 / 47,571 |

| Front | Art | Fertige Trupps | Erz für fertige Trupps | Erz für alle Starts |
|---|---|---|---|---|
| wie heute | Magier | 0,014 / 0,009 / 0,010 | 0,070 / 0,045 / 0,050 | 0,105 / 0,070 / 0,100 |
| wie heute | Priester | 0,270 / 0,327 / 0,323 | 1,350 / 1,635 / 1,615 | 1,665 / 1,845 / 1,865 |
| faul | Magier | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
| faul | Priester | 0,006 / 0,012 / 0,008 | 0,030 / 0,060 / 0,040 | 0,075 / 0,080 / 0,070 |
| kontert | Magier | 0,042 / 0,040 / 0,040 | 0,210 / 0,200 / 0,200 | 0,280 / 0,265 / 0,270 |
| kontert | Priester | 0,125 / 0,132 / 0,135 | 0,625 / 0,660 / 0,675 | 0,845 / 0,925 / 0,920 |

Die Erzbilanz stimmt in allen 243.000 Welten des Volllaufs. Abgebrochene und unfertige Aufträge zählen mit ihrer Abbuchung beim Start.

**Einordnung.**

- „Wie heute“ verliert gegenüber T71 gut zwei Tage. Zu den Kosten der Belagerung aus T91 kommt der tägliche Druck der Imps. Die seltenen neuen Trupps gleichen ihn nicht aus. Gemischt hat weniger Einsätze als in T91 und bleibt knapp unter vier Toden. Reine Verteidigung hält schon 30,87 bis 31,16 Tage. Für 20 % Vorsprung wären mindestens 37,04 bis 37,39 Tage nötig. Gegen die reine Höllenstrategie mit gut 28 Tagen reichen bei zwei Seeds auch die 30 % Abstand nicht.
- Auf Stufe 8 erreicht der starke Held bei „wie heute“ den Fürsten nur in 75 / 79 / 74 von 1.000 Welten. Für die Untergrenze von 70 Siegen müsste er fast jeden dieser Kämpfe gewinnen. Bei Seed 1 gewinnt er trotz weniger Gelegenheiten 44 von 75 statt 39 von 80.
- „Faul“ schützt täglich nur einen Abschnitt. Bei Seed 7001 kosten die zusätzlichen Imps bei fast ausbleibender Heilung gegenüber T91 gut einen Tag. Auf Stufe 8 gelingt dort bei drei Welten mit Fürstenangriff ein Sieg statt zuvor keiner.
- „Kontert“ bevorzugt gegen Fußvolk Magier oder Bogenschützen. Für Bau stehen 43 bis 45 statt 36 bis 38 Erz zur Verfügung. 1.099 / 1.083 / 1.143 Stürme treffen auf passende Reserve, in T91 waren es 634 / 670 / 600. Die längere Dauer bringt auf Stufe 8 in 69 / 76 / 76 statt 38 / 32 / 35 Welten einen Fürstenangriff. Auf Stufe 0 steigt diese Zahl von 4 / 3 / 0 auf 5 / 6 / 6, mit je einem Sieg. Gegenüber T71 bleibt bei Seed 7001 gut ein Tag Rückstand.

**Regelvergleich.** Spieltage bei mittel/gemischt auf Stufe 0 mit `--vergleich`.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 36,5 / 36,7 / 36,2 | 31,0 / 30,5 / 30,7 | 34,7 / 34,3 / 34,6 |
| ohne kurze Front | 33,3 / 33,5 / 33,2 | 28,5 / 28,3 / 28,5 | 31,5 / 31,0 / 31,1 |
| ohne Flüchtlinge | 33,5 / 33,7 / 33,3 | 28,1 / 27,9 / 28,1 | 31,8 / 31,4 / 31,5 |
| ohne Rivalen | 33,1 / 33,4 / 32,9 | 29,0 / 28,7 / 28,9 | 31,7 / 31,2 / 31,3 |
| ohne Versorgung | 33,7 / 33,7 / 33,6 | 30,9 / 30,5 / 30,7 | 32,4 / 32,4 / 32,4 |
| ohne Befreite | 34,7 / 34,3 / 34,6 | 30,5 / 30,1 / 30,2 | 32,6 / 32,4 / 32,1 |
| ohne Ausrüstung | 35,7 / 36,0 / 35,7 | 30,5 / 30,3 / 30,2 | 34,1 / 33,4 / 33,8 |
| ohne Reisezeit | 37,4 / 37,2 / 37,1 | 30,9 / 30,5 / 30,6 | 34,2 / 34,4 / 33,7 |
| ohne Konter | 37,1 / 36,8 / 36,8 | 30,9 / 30,6 / 30,8 | 34,7 / 34,6 / 34,7 |
| ohne Sicht | 36,6 / 36,9 / 36,8 | 31,0 / 30,5 / 30,7 | 37,4 / 37,1 / 37,3 |
| ohne Befestigungen | 42,1 / 42,1 / 42,0 | 30,2 / 30,2 / 30,1 | 41,9 / 41,6 / 41,0 |
| ohne Haltung | 36,5 / 36,7 / 36,2 | 31,0 / 30,5 / 30,7 | 37,2 / 36,9 / 36,7 |
| ohne Siedlungen | 37,4 / 37,5 / 37,2 | 31,0 / 30,6 / 30,9 | 35,1 / 34,8 / 34,9 |
| ohne Gefangene | 37,0 / 36,6 / 36,5 | 30,6 / 30,7 / 30,7 | 34,5 / 34,5 / 34,0 |
| ohne Geister | 35,6 / 36,3 / 36,1 | 31,0 / 30,8 / 30,8 | 33,8 / 33,9 / 34,0 |
| ohne Gesinnung | 36,6 / 36,8 / 36,2 | 31,0 / 30,5 / 30,7 | 35,0 / 34,7 / 34,5 |
| ohne Belagerung | 38,0 / 38,0 / 37,9 | 30,0 / 30,1 / 30,0 | 34,9 / 34,1 / 34,4 |
| ohne Magie | 37,2 / 37,2 / 36,6 | 31,9 / 31,6 / 31,6 | 33,6 / 33,5 / 33,3 |

Ohne `sicht` erkennt „kontert“ auch nicht führende Beschwörer und kann Reiter gezielt ins Feld schicken. Ohne `haltung` bleiben die Reiter im Feld. Ohne `siedlungen` oder `gesinnung` fehlen Magierschule und Kloster, die Beschwörer bleiben aktiv. Die Basis ersetzt bei fehlenden Siedlungen nur die drei Kernarten. Ohne `befestigungen` entfallen Mauer- und Geschützplätze und der Bot spart die Werkstatt. Ohne `belagerung` entfallen Katapulte und Belagerungsdämonen. Ohne `geister` fehlen die Offiziere.

**Regression.** Ohne `magie` stimmen die 71 bisherigen CSV-Spalten im Kurzlauf und allen drei Vollläufen bytegenau mit T91 überein (600 plus 3 × 81.000 Datenzeilen).

</details>

## 17. Dezember 2026 – Greifenreiter, Türme, Flugdämonen und Aufklärung (T93)

**Messung vom 17. Dezember 2026.** Mit den korrigierten Ortslagen ist die Luftlinie zwischen zwei Orten höchstens so lang wie der kürzeste Bodenweg. Die Vorschau zählt nur Schübe vor dem Zeitlimit. Die Heldenwahl berücksichtigt herbeigerufene Imps. „Kontert“ stimmt Haltung, Produktion und Verstärkung auf die verfügbaren Reiter und den offenen Durchbruch ab.

Godot 4.7.2, 1.000 Welten je Kombination, `--front "wie_heute,faul,kontert"`. Alle Dreiergruppen folgen den Seeds **1 / 7001 / 20001**. Im Paket `flieger` kostet jeder Greifenreitertrupp zusätzlich fünf Erz. Türme verstärken Fernkämpfer um 50 %. Der Zusatzverschleiß entspricht dem Grundverschleiß mal dem Anteil der Flugdämonen im Kampf.

**Dauer und Siege.** Tage bei mittel/gemischt auf Stufe 0, Siegquoten bei stark/gemischt.

| Front | Stand | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | T71 | 39,131 / 39,054 / 38,385 | 0,6 / 0,7 / 0,4 | 8,4 / 9,0 / 9,5 |
| | T92 | 36,553 / 36,716 / 36,290 | 0,1 / 0,3 / 0,2 | 4,7 / 3,3 / 3,3 |
| | T93 | 36,211 / 36,749 / 36,714 | 0,3 / 0,4 / 0,1 | 3,0 / 1,9 / 2,6 |
| faul | T71 | 31,579 / 31,163 / 31,462 | 0 / 0 / 0 | 0 / 0 / 0,1 |
| | T92 | 30,913 / 30,572 / 30,776 | 0,0 / 0,0 / 0,0 | 0,0 / 0,1 / 0,0 |
| | T93 | 30,999 / 30,922 / 30,991 | 0,0 / 0,0 / 0,0 | 0,0 / 0,0 / 0,0 |
| kontert | T71 | 35,638 / 35,305 / 35,346 | 0,5 / 0,7 / 0,2 | 6,6 / 7,3 / 7,0 |
| | T92 | 34,888 / 34,175 / 34,551 | 0,1 / 0,1 / 0,1 | 3,2 / 4,0 / 3,4 |
| | T93 | 34,712 / 34,390 / 34,173 | 0,1 / 0,0 / 0,1 | 1,7 / 2,5 / 2,8 |

**Ziele aus Plan 1b und T58.** 14 von 27 Prüfungen sind erfüllt. Die ersten sieben Ziele gelten für „wie heute“.

| Ziel | 1 | 7001 | 20001 |
|---|---|---|---|
| Gemischt je ≥ 20 % vor Verteidigung und Hölle | ✗ 15,70 und 28,41 % | ✗ 17,12 und 29,09 % | ✗ 18,10 und 29,99 % |
| Abstand beste zu schlechtester Strategie ≥ 30 % | ✗ 28,41 % | ✗ 29,09 % | ✗ 29,99 % |
| 35 bis 40 Tage | ✓ 36,211 | ✓ 36,749 | ✓ 36,714 |
| 4 bis 6 Tode | ✗ 3,978 | ✗ 3,931 | ✗ 3,973 |
| Aufholquote 25 bis 42 % | ✓ 90/243 (37 %) | ✓ 94/238 (39 %) | ✗ 101/226 (45 %) |
| Sieg Stufe 0 höchstens 1 % über alle Profile | ✓ 0,3 % | ✓ 0,4 % | ✓ 0,1 % |
| Sieg stark Stufe 8 zwischen 7 und 13 % | ✗ 3,0 % | ✗ 1,9 % | ✗ 2,6 % |
| „Kontert“ ≥ 10 % länger als „faul“ | ✓ 11,98 % | ✓ 11,22 % | ✓ 10,27 % |
| Verlust je vorbereitetem Sturm ≤ ⅔ des Verlusts bei „faul“ | ✓ 20,371 zu 34,093 | ✓ 20,749 zu 33,615 | ✓ 20,428 zu 32,934 |

**Aufklärung und Verluste.** Mittel/gemischt, Stufe 0. Es zählt die erste verfügbare Warnung je Abschnitt und Schub. Der Vorlauf ist der Mittelwert über diese Warnungen. Der Zusatzverlust an Truppstärke zählt auch außerhalb der Sicht.

| Front | Warnungen je Welt | Vorlauf in Tagen | Welten mit Warnung von 1.000 | Zusatzverlust je Welt |
|---|---|---|---|---|
| wie heute | 0,161 / 0,155 / 0,146 | 1,919 / 1,897 / 1,890 | 108 / 105 / 114 | 1,265 / 1,224 / 1,230 |
| faul | 0,000 / 0,000 / 0,000 | – | 0 / 0 / 0 | 0,804 / 0,750 / 0,767 |
| kontert | 0,405 / 0,424 / 0,379 | 1,911 / 1,903 / 1,889 | 263 / 279 / 258 | 1,170 / 1,116 / 1,119 |

**Greifenreiter je Welt.** Die Erzbilanz stimmt in allen 243.000 Welten des Volllaufs. Jede Abbuchung beim Start zählt einmal, auch bei Abbruch oder laufendem Auftrag am Ende.

| Front | Fertige Trupps | Erz für fertige Trupps | Erz für alle Starts |
|---|---|---|---|
| wie heute | 0,186 / 0,172 / 0,178 | 0,930 / 0,860 / 0,890 | 1,065 / 1,035 / 1,010 |
| faul | 0,009 / 0,004 / 0,009 | 0,045 / 0,020 / 0,045 | 0,070 / 0,060 / 0,080 |
| kontert | 0,513 / 0,501 / 0,461 | 2,565 / 2,505 / 2,305 | 2,970 / 2,830 / 2,750 |

**Einordnung.**

- Bei „wie heute“ ändert sich die Dauer gegenüber T92 um −0,342 bis +0,424 Tage. Warnungen in nur 105 bis 114 Welten gleichen den Rückstand von 1,7 bis 2,9 Tagen auf T71 kaum aus. Ohne Belagerung gewinnt „wie heute“ über einen Tag. Die reine Verteidigung hält 31,09 bis 31,38 Tage, die Höllenstrategie 28,20 bis 28,47. Für beide Abstandsziele müsste gemischt 37,31 bis 37,66 Tage erreichen.
- Mit 18,9 bis 19,4 Einsätzen und rund einem Tod je fünf Einsätze fehlen 22 bis 69 Tode je 1.000 Welten. Bei Seed 20001 erreichen 101 der 226 an Tag 18 zurückliegenden Welten Tag 37. Das sind sieben mehr als die Obergrenze erlaubt. In T92 waren es 93 von 229.
- Auf Stufe 8 kommt „wie heute“ in 63 / 58 / 64 Welten zum Fürsten. Selbst durchgehende Siege reichen damit für die geforderten 70 nicht aus. Auf Stufe 0 gewinnt der starke Held bei den ersten beiden Seeds 3 von 6 statt 1 von 7 und 4 von 11 statt 3 von 12 Welten mit Fürstenangriff.
- „Kontert“ hat bei 982 / 979 / 957 Stürmen eine passende Reserve. In T92 waren es 1.125 / 1.110 / 1.160. Bei Seed 20001 fällt die Linie bei 32,1 % der vorbereiteten Stürme, bei Seed 1 nur bei 26,8 %. Der Abstand zu T71 wächst bei Seed 20001 auf 1,173 Tage. Beide Frontziele gelten bei allen Seeds.

**Regelvergleich.** Spieltage bei mittel/gemischt auf Stufe 0 mit `--vergleich`.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 36,2 / 36,7 / 36,7 | 31,0 / 30,9 / 31,0 | 34,7 / 34,4 / 34,2 |
| ohne kurze Front | 33,3 / 33,9 / 33,7 | 28,6 / 28,5 / 28,5 | 31,5 / 31,2 / 30,7 |
| ohne Flüchtlinge | 33,8 / 33,7 / 33,7 | 28,1 / 28,1 / 28,0 | 31,7 / 31,3 / 31,2 |
| ohne Rivalen | 33,1 / 33,3 / 33,1 | 29,3 / 29,2 / 29,1 | 31,6 / 31,4 / 31,2 |
| ohne Versorgung | 33,5 / 33,6 / 33,3 | 31,2 / 30,9 / 31,0 | 32,3 / 31,9 / 31,9 |
| ohne Befreite | 34,7 / 34,8 / 34,6 | 30,3 / 30,7 / 30,5 | 32,8 / 32,4 / 32,7 |
| ohne Ausrüstung | 35,8 / 36,1 / 36,2 | 30,9 / 30,4 / 30,4 | 33,9 / 33,6 / 33,5 |
| ohne Reisezeit | 37,4 / 37,9 / 37,1 | 31,1 / 31,0 / 30,8 | 33,8 / 33,7 / 33,7 |
| ohne Konter | 36,8 / 36,5 / 36,5 | 31,1 / 31,2 / 31,0 | 34,4 / 34,2 / 34,4 |
| ohne Sicht | 36,8 / 37,3 / 37,0 | 31,0 / 30,9 / 31,0 | 37,0 / 37,3 / 37,0 |
| ohne Befestigungen | 42,0 / 43,2 / 42,0 | 30,6 / 30,6 / 30,6 | 41,4 / 41,9 / 41,9 |
| ohne Haltung | 36,2 / 36,7 / 36,7 | 31,0 / 30,9 / 31,0 | 36,6 / 36,3 / 35,9 |
| ohne Siedlungen | 37,7 / 37,6 / 37,5 | 31,1 / 31,1 / 31,0 | 35,7 / 35,2 / 34,9 |
| ohne Gefangene | 36,8 / 36,6 / 36,5 | 30,7 / 31,2 / 30,8 | 34,6 / 34,3 / 34,4 |
| ohne Geister | 36,0 / 36,5 / 36,5 | 31,1 / 31,1 / 30,9 | 33,9 / 33,9 / 33,8 |
| ohne Gesinnung | 36,4 / 36,7 / 36,8 | 31,0 / 30,9 / 31,0 | 35,0 / 34,5 / 34,1 |
| ohne Belagerung | 37,8 / 38,2 / 37,8 | 30,6 / 30,6 / 30,4 | 34,4 / 34,5 / 34,7 |
| ohne Magie | 37,1 / 37,1 / 37,0 | 32,0 / 31,8 / 31,8 | 33,7 / 33,7 / 33,7 |
| ohne Flieger | 36,6 / 36,7 / 36,3 | 30,9 / 30,6 / 30,8 | 34,9 / 34,2 / 34,6 |

Ohne `sicht` kennt „kontert“ Heer und Portale genau. Beschwörer sind fast immer sichtbar. Wo ein Reiter steht und kein Durchbruch offen ist, kämpfen die Trupps deshalb auch bei Sturmgefahr im Feld. Sie unterbinden 70,9 / 72,0 / 71,9 statt 46,8 / 46,8 / 46,9 Beschwörungen je Welt. Nur 124 / 133 / 119 Stürme treffen auf passende Reserve. Die tägliche Feldverteidigung und weniger Imps erklären einen wesentlichen Teil der 2,3 bis 2,9 zusätzlichen Tage. Der Vergleich trennt diese Wirkungen nicht von der genaueren Prognose. Die Schubwarnung setzt weiterhin einen Aufklärer am Portal voraus. Ohne `reisezeit` beginnt die Aufklärung sofort. Ohne `konter` bleibt der Zusatzverschleiß aktiv. Ohne `haltung` entfällt der Schutz der Reserve. Ohne `befestigungen` fehlen alle Plätze, die Bots sparen die Werkstatt. Ohne `siedlungen` oder `gesinnung` fehlen die Orte der Kirche einschließlich des Horsts, die Flugdämonen bleiben aktiv. Die Basis ersetzt bei fehlenden Siedlungen nur die drei Kernarten. Ohne `belagerung` fehlen Katapulte und Belagerungsdämonen, ohne `magie` Magier, Priester und Beschwörer, ohne `geister` die Offiziere.

**Regression.** Als T92-Referenz dient der gemeinsame Modellstand ohne `flieger`. Die Wiederholung mit diesem Schalter ergibt in allen drei Vollläufen bytegleiche CSV-Dateien (je 81.000 Datenzeilen). Auch der Kurzlauf mit Seed 1 ist bytegleich mit der T92-Referenz (1.800 Datenzeilen).

<details>
<summary>Frühere Messung vor Anpassung des Bots</summary>

Godot 4.7.2, 1.000 Welten je Kombination, `--front "wie_heute,faul,kontert"`. Alle Dreiergruppen folgen den Seeds **1 / 7001 / 20001**. Im Paket `flieger` kostet jeder Greifenreitertrupp zusätzlich fünf Erz. Türme verstärken Fernkämpfer um 50 %. Der Zusatzverschleiß entspricht dem Grundverschleiß mal dem Anteil der Flugdämonen im Kampf.

**Dauer und Siege.** Tage bei mittel/gemischt auf Stufe 0, Siegquoten bei stark/gemischt.

| Front | Stand | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | T71 | 39,131 / 39,054 / 38,385 | 0,6 / 0,7 / 0,4 | 8,4 / 9,0 / 9,5 |
| | T92 | 36,544 / 36,709 / 36,229 | 0,1 / 0,3 / 0,2 | 4,4 / 3,2 / 3,5 |
| | T93 | 36,231 / 36,771 / 36,694 | 0,2 / 0,4 / 0,1 | 3,3 / 2,0 / 2,5 |
| faul | T71 | 31,579 / 31,163 / 31,462 | 0 / 0 / 0 | 0 / 0 / 0,1 |
| | T92 | 30,953 / 30,545 / 30,733 | 0 / 0 / 0 | 0 / 0,1 / 0 |
| | T93 | 31,066 / 30,944 / 30,987 | 0 / 0 / 0 | 0 / 0 / 0 |
| kontert | T71 | 35,638 / 35,305 / 35,346 | 0,5 / 0,7 / 0,2 | 6,6 / 7,3 / 7,0 |
| | T92 | 34,736 / 34,260 / 34,574 | 0,1 / 0,1 / 0,1 | 3,6 / 3,8 / 3,6 |
| | T93 | 34,784 / 34,454 / 34,041 | 0,1 / 0,1 / 0,2 | 2,5 / 3,1 / 2,8 |

**Ziele aus Plan 1b und T58.** 13 von 27 Prüfungen sind erfüllt. Die ersten sieben Ziele gelten für „wie heute“.

| Ziel | 1 | 7001 | 20001 |
|---|---|---|---|
| Gemischt je ≥ 20 % vor Verteidigung und Hölle | ✗ 15,77 und 28,62 % | ✗ 17,16 und 29,22 % | ✗ 18,04 und 29,84 % |
| Abstand beste zu schlechtester Strategie ≥ 30 % | ✗ 28,62 % | ✗ 29,22 % | ✗ 29,84 % |
| 35 bis 40 Tage | ✓ 36,231 | ✓ 36,771 | ✓ 36,694 |
| 4 bis 6 Tode | ✗ 3,969 | ✗ 3,947 | ✗ 3,970 |
| Aufholquote 25 bis 42 % | ✓ 89/242 (37 %) | ✓ 95/239 (40 %) | ✗ 98/224 (44 %) |
| Sieg Stufe 0 höchstens 1 % über alle Profile | ✓ 0,2 % | ✓ 0,4 % | ✓ 0,1 % |
| Sieg stark Stufe 8 zwischen 7 und 13 % | ✗ 3,3 % | ✗ 2,0 % | ✗ 2,5 % |
| „Kontert“ ≥ 10 % länger als „faul“ | ✓ 11,97 % | ✓ 11,34 % | ✗ 9,86 % |
| Verlust je vorbereitetem Sturm ≤ ⅔ des Verlusts bei „faul“ | ✓ 20,526 zu 34,226 | ✓ 20,494 zu 33,605 | ✓ 20,731 zu 32,923 |

**Aufklärung und Verluste.** Mittel/gemischt, Stufe 0. Es zählt die erste verfügbare Warnung je Abschnitt und Schub. Der Vorlauf ist der Mittelwert über diese Warnungen. Der Zusatzverlust an Truppstärke zählt auch außerhalb der Sicht.

| Front | Warnungen je Welt | Vorlauf in Tagen | Welten mit Warnung von 1.000 | Zusatzverlust je Welt |
|---|---|---|---|---|
| wie heute | 0,163 / 0,152 / 0,144 | 1,908 / 1,908 / 1,889 | 110 / 104 / 111 | 1,267 / 1,221 / 1,227 |
| faul | 0 / 0 / 0 | – | 0 / 0 / 0 | 0,805 / 0,750 / 0,765 |
| kontert | 0,412 / 0,429 / 0,375 | 1,903 / 1,900 / 1,883 | 269 / 284 / 255 | 1,173 / 1,123 / 1,113 |

**Greifenreiter je Welt.** Die Erzbilanz stimmt in allen 243.000 Welten des Volllaufs. Jede Abbuchung beim Start zählt einmal, auch bei Abbruch oder laufendem Auftrag am Ende.

| Front | Fertige Trupps | Erz für fertige Trupps | Erz für alle Starts |
|---|---|---|---|
| wie heute | 0,184 / 0,168 / 0,177 | 0,920 / 0,840 / 0,885 | 1,080 / 1,005 / 1,015 |
| faul | 0,010 / 0,005 / 0,008 | 0,050 / 0,025 / 0,040 | 0,080 / 0,065 / 0,075 |
| kontert | 0,524 / 0,501 / 0,456 | 2,620 / 2,505 / 2,280 | 3,035 / 2,910 / 2,715 |

**Einordnung.**

- Gegenüber T92 schwankt die Änderung der Dauer bei „wie heute“ zwischen −0,313 und +0,465 Tagen. Die seltenen Vorwarnungen gleichen den Rückstand von 1,7 bis 2,9 Tagen auf T71 nicht aus. Ohne Belagerung gewinnt „wie heute“ gut einen Tag. Die reine Verteidigung hält bereits 31,09 bis 31,39 Tage, die reine Höllenstrategie 28,17 bis 28,46. Für beide Abstandsziele müsste gemischt mindestens 37,30 bis 37,66 Tage erreichen.
- Mit 18,9 bis 19,4 Einsätzen und rund einem Tod je fünf Einsätze fehlen 30 bis 53 Tode je 1.000 Welten zur Untergrenze. Bei Seed 20001 erreichen von den an Tag 18 zurückliegenden Welten 98 statt 92 den nötigen Tag 37. Davon halten 40 statt 29 bis mindestens Tag 42 durch.
- Auf Stufe 8 kommt „wie heute“ nur in 68 / 62 / 64 Welten zum Fürsten, zu wenig für 70 Siege. In T92 waren es 75 / 79 / 74. Jeder Anstieg auf Stufe 0 entspricht einem zusätzlichen Sieg. Bei „wie heute“ gewinnen 2 von 5 statt 1 von 7 und 4 von 13 statt 3 von 13 Welten mit Fürstenangriff, bei „kontert“ und Seed 20001 sind es 2 von 5 statt 1 von 6.
- Bei „kontert“ steht für 967 / 957 / 948 Stürme eine passende Reserve bereit, in T92 für 1.099 / 1.083 / 1.143. Bei Seed 20001 fällt die Linie bei 32,5 % der vorbereiteten Stürme, gegenüber 27,7 % bei Seed 1. „Kontert“ verliert dort gegenüber T92 0,533 Tage und liegt 1,305 Tage hinter T71. „Faul“ gewinnt zugleich 0,254 Tage.

**Regelvergleich.** Spieltage bei mittel/gemischt auf Stufe 0 mit `--vergleich`.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 36,2 / 36,8 / 36,7 | 31,1 / 30,9 / 31,0 | 34,8 / 34,5 / 34,0 |
| ohne kurze Front | 33,3 / 33,8 / 33,7 | 28,6 / 28,5 / 28,5 | 31,4 / 31,3 / 30,7 |
| ohne Flüchtlinge | 33,8 / 33,6 / 33,7 | 28,1 / 28,0 / 28,0 | 31,7 / 31,4 / 31,3 |
| ohne Rivalen | 33,1 / 33,3 / 33,1 | 29,3 / 29,3 / 29,1 | 31,6 / 31,4 / 31,2 |
| ohne Versorgung | 33,5 / 33,6 / 33,3 | 31,2 / 31,0 / 31,0 | 32,3 / 31,9 / 31,9 |
| ohne Befreite | 34,6 / 34,8 / 34,7 | 30,3 / 30,7 / 30,5 | 32,8 / 32,6 / 32,8 |
| ohne Ausrüstung | 35,8 / 36,0 / 36,2 | 30,8 / 30,3 / 30,4 | 34,0 / 33,7 / 33,4 |
| ohne Reisezeit | 37,4 / 37,8 / 37,2 | 31,1 / 31,1 / 30,9 | 33,9 / 33,7 / 33,8 |
| ohne Konter | 36,8 / 36,5 / 36,4 | 31,0 / 31,1 / 31,0 | 34,4 / 34,3 / 34,3 |
| ohne Sicht | 36,8 / 37,3 / 37,0 | 31,1 / 30,9 / 31,0 | 37,4 / 37,5 / 37,3 |
| ohne Befestigungen | 42,0 / 43,1 / 42,0 | 30,6 / 30,7 / 30,5 | 41,4 / 41,8 / 41,9 |
| ohne Haltung | 36,2 / 36,8 / 36,7 | 31,1 / 30,9 / 31,0 | 36,6 / 36,4 / 35,9 |
| ohne Siedlungen | 37,7 / 37,6 / 37,5 | 31,2 / 31,1 / 31,0 | 35,7 / 35,1 / 35,0 |
| ohne Gefangene | 36,8 / 36,6 / 36,5 | 30,7 / 31,2 / 30,8 | 34,8 / 34,2 / 34,4 |
| ohne Geister | 36,2 / 36,4 / 36,5 | 31,0 / 31,1 / 30,9 | 33,9 / 34,0 / 33,9 |
| ohne Gesinnung | 36,4 / 36,8 / 36,8 | 31,1 / 30,9 / 31,0 | 35,1 / 34,6 / 34,0 |
| ohne Belagerung | 37,8 / 38,3 / 37,7 | 30,6 / 30,5 / 30,4 | 34,6 / 34,5 / 34,8 |
| ohne Magie | 37,1 / 37,1 / 37,0 | 32,0 / 31,8 / 31,8 | 33,7 / 33,7 / 33,7 |
| ohne Flieger | 36,5 / 36,7 / 36,2 | 31,0 / 30,5 / 30,7 | 34,7 / 34,3 / 34,6 |

Ohne `sicht` kennt „kontert“ Heer und Portale genau und gewinnt 2,6 bis 3,3 Tage. Die Schubwarnung setzt weiterhin einen Aufklärer am Portal voraus. Ohne `reisezeit` beginnt die Aufklärung sofort. Ohne `konter` bleibt der Zusatzverschleiß aktiv. Ohne `haltung` entfällt der Schutz der Reserve. Ohne `befestigungen` fehlen alle Plätze, die Bots sparen die Werkstatt. Ohne `siedlungen` oder `gesinnung` fehlen die Orte der Kirche einschließlich des Horsts, die Flugdämonen bleiben aktiv. Die Basis ersetzt bei fehlenden Siedlungen nur die drei Kernarten. Ohne `belagerung` fehlen Katapulte und Belagerungsdämonen, ohne `magie` Magier, Priester und Beschwörer, ohne `geister` die Offiziere.

**Regression.** Ohne `flieger` stimmen die 78 bisherigen CSV-Spalten im Kurzlauf und allen drei Vollläufen bytegenau mit T92 überein (600 plus 3 × 81.000 Datenzeilen).

</details>

## 17. Dezember 2026 – Legenden im Zahlenmodell (T94)

Alva bringt 8 Verteidigungspunkte und verhindert bei rechtzeitiger Ankunft die ersten zwei Tage Durchbruchsschaden. Die Fundchance beträgt je erfolgreichem Hölleneinsatz 1 / 2 / 3 % in Tiefe 1 / 2 / 3. Jeder erneute Fund zählt. Ein geschützter Durchbruch zählt beim Öffnen einmal, auch wenn ihn der Held früh schließt.

**Modellstand für T101.** Godot 4.7.2.stable.official.ed1daf0bf. SHA-256 der nach Dateinamen sortierten, unmittelbar aneinandergehängten Dateien `sim/*.gd` mit LF-Zeilenenden ist `fdb92894306d75472c8fa1a52313fbef3699d49f86f5c5e01bc3fc3fd6e6beb8`.

Alle Aufrufe verwenden `godot --headless --path . --script res://sim/lauf.gd --` mit `--front "wie_heute,faul,kontert"` und getrennten Ausgaben über `--csv`.

- Kurzlauf mit `--welten 200 --seed 1 --profile mittel --stufen 0`.
- Volllauf mit `--welten 1000 --seed S` für S = 1 / 7001 / 20001, je Seed zusätzlich mit `--vergleich`.
- Kurz- und Volllauf je einmal zusätzlich mit `--ohne legenden` für T93 und mit `--ohne gesinnung,belagerung,magie,flieger,legenden` für T71.

**Regression.** Ohne Legenden stimmen die 83 bisherigen CSV-Spalten bytegenau mit T93 überein (1.800 + 3 × 81.000 Zeilen). Ohne alle fünf Ausbaupakete stimmen die ersten 58 Spalten für „wie heute“ bytegenau mit T71 überein (600 + 3 × 27.000 Zeilen).

**Funde und Schutz je Welt.** Gemischte Strategie, Stufe 0, je 1.000 Welten. Alle Dreiergruppen folgen den Seeds 1 / 7001 / 20001.

| Front | Profil | Legendenfunde | Einsätze der Fähigkeit |
|---|---|---|---|
| wie heute | schwach | 0,057 / 0,065 / 0,071 | 0,046 / 0,075 / 0,094 |
| wie heute | mittel | 0,114 / 0,108 / 0,130 | 0,122 / 0,126 / 0,139 |
| wie heute | stark | 0,171 / 0,161 / 0,164 | 0,206 / 0,187 / 0,218 |
| faul | schwach | 0,052 / 0,066 / 0,055 | 0,033 / 0,047 / 0,040 |
| faul | mittel | 0,087 / 0,091 / 0,104 | 0,049 / 0,060 / 0,064 |
| faul | stark | 0,126 / 0,126 / 0,143 | 0,082 / 0,068 / 0,078 |
| kontert | schwach | 0,066 / 0,060 / 0,073 | 0,074 / 0,073 / 0,072 |
| kontert | mittel | 0,099 / 0,098 / 0,105 | 0,091 / 0,123 / 0,107 |
| kontert | stark | 0,160 / 0,165 / 0,172 | 0,183 / 0,195 / 0,195 |

**Dauer und Siege.** Tage bei mittel/gemischt auf Stufe 0, Siege bei stark/gemischt.

| Front | Stand | Tage | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | T71 | 39,131 / 39,054 / 38,385 | 0,6 / 0,7 / 0,4 | 8,4 / 9,0 / 9,5 |
| | T93 | 36,211 / 36,749 / 36,714 | 0,3 / 0,4 / 0,1 | 3,0 / 1,9 / 2,6 |
| | T94 | 36,392 / 36,855 / 36,823 | 0,3 / 0,6 / 0,1 | 3,2 / 2,5 / 3,1 |
| faul | T71 | 31,579 / 31,163 / 31,462 | 0 / 0 / 0 | 0 / 0 / 0,1 |
| | T93 | 30,999 / 30,922 / 30,991 | 0 / 0 / 0 | 0 / 0 / 0 |
| | T94 | 31,006 / 30,931 / 31,014 | 0 / 0 / 0 | 0 / 0 / 0 |
| kontert | T71 | 35,638 / 35,305 / 35,346 | 0,5 / 0,7 / 0,2 | 6,6 / 7,3 / 7,0 |
| | T93 | 34,712 / 34,390 / 34,173 | 0,1 / 0 / 0,1 | 1,7 / 2,5 / 2,8 |
| | T94 | 34,742 / 34,463 / 34,339 | 0,1 / 0 / 0,1 | 1,9 / 2,7 / 2,6 |

**Ziele aus Plan 1b.** 16 von 27 Prüfungen sind erfüllt. Die ersten sieben gelten für „wie heute“.

| Ziel | 1 | 7001 | 20001 |
|---|---|---|---|
| Gemischt ≥ 20 % vor Verteidigung und Hölle | ✗ 16,28 und 29,13 % | ✗ 17,45 und 29,09 % | ✗ 18,45 und 30,08 % |
| Abstand beste zu schlechtester Strategie ≥ 30 % | ✗ 29,13 % | ✗ 29,09 % | ✓ 30,08 % |
| 35 bis 40 Tage | ✓ 36,392 | ✓ 36,855 | ✓ 36,823 |
| 4 bis 6 Tode | ✓ 4,001 | ✗ 3,932 | ✗ 3,985 |
| Aufholquote 25 bis 42 % | ✓ 92/241 (38 %) | ✓ 92/235 (39 %) | ✗ 99/223 (44 %) |
| Sieg Stufe 0 höchstens 1 % über alle Profile | ✓ 0,3 % | ✓ 0,6 % | ✓ 0,1 % |
| Sieg stark Stufe 8 zwischen 7 und 13 % | ✗ 3,2 % | ✗ 2,5 % | ✗ 3,1 % |
| „Kontert“ ≥ 10 % länger als „faul“ | ✓ 12,05 % | ✓ 11,42 % | ✓ 10,72 % |
| Verlust je vorbereitetem Sturm ≤ ⅔ des Verlusts bei „faul“ | ✓ 20,154 zu 34,041 | ✓ 20,804 zu 33,483 | ✓ 20,588 zu 32,808 |

- Die seltenen Einsätze verlängern „wie heute“ gegenüber T93 um 0,106 bis 0,181 Tage. Gegenüber T71 fehlen noch 1,56 bis 2,74 Tage. Ohne Belagerung gewinnt „wie heute“ 1,1 bis 1,5 Tage. Bei „kontert“ bleibt der Rückstand auf T71 bei Seed 20001 mit 1,007 Tagen am größten.
- Reine Verteidigung hält bereits 31,09 bis 31,38 Tage. Für 20 % Vorsprung müsste gemischt 37,31 bis 37,65 Tage erreichen. Gegen die Hölle fehlen bei Seed 1 und 7001 jeweils rund 0,25 Tage zum Abstand von 30 %.
- Bei rund 19 Einsätzen je Welt und etwa einem Tod je fünf Einsätze fehlen bei Seed 7001 und 20001 noch 68 und 15 Tode je 1.000 Welten. Bei Seed 20001 erreichen 99 von 223 zurückliegenden Welten Tag 37, davon 40 sogar Tag 42. Für höchstens 42 % dürften nur 93 aufholen.
- Auf Stufe 8 erreicht „wie heute“ in 72 / 63 / 68 Welten den Fürsten, in T93 waren es 63 / 58 / 64. Von den nötigen 70 Siegen gelingen 32 / 25 / 31. Gegenüber T93 kommen 8 / 9 / 10 Siege in Welten mit Schutz hinzu und 6 / 3 / 5 entfallen. Bei „kontert“ sind es 3 / 4 / 3 neue Siege mit Schutz bei 1 / 2 / 5 entfallenen. Auch die zwei zusätzlichen Siege von „wie heute“ auf Stufe 0 bei Seed 7001 fallen in Welten mit Schutz.

**Regelvergleich.** Tage je Welt bei mittel/gemischt auf Stufe 0 für die Seeds 1 / 7001 / 20001.

| Variante | wie heute | faul | kontert |
|---|---|---|---|
| alle Regeln | 36,4 / 36,9 / 36,8 | 31,0 / 30,9 / 31,0 | 34,7 / 34,5 / 34,3 |
| ohne `kurze_front` | 33,4 / 33,8 / 33,7 | 28,6 / 28,5 / 28,5 | 31,5 / 31,2 / 30,8 |
| ohne `fluechtlinge` | 33,9 / 33,7 / 33,9 | 28,0 / 28,1 / 28,0 | 31,7 / 31,4 / 31,2 |
| ohne `rivalen` | 33,3 / 33,4 / 33,2 | 29,3 / 29,3 / 29,1 | 31,6 / 31,5 / 31,3 |
| ohne `versorgung` | 33,5 / 33,7 / 33,5 | 31,1 / 30,9 / 31,0 | 32,3 / 31,9 / 31,9 |
| ohne `befreite` | 34,8 / 34,9 / 34,7 | 30,3 / 30,7 / 30,5 | 32,9 / 32,6 / 32,8 |
| ohne `ausruestung` | 35,9 / 36,1 / 36,3 | 30,8 / 30,4 / 30,4 | 34,1 / 33,7 / 33,6 |
| ohne `reisezeit` | 37,5 / 37,8 / 37,2 | 31,1 / 31,0 / 30,8 | 33,9 / 33,7 / 33,9 |
| ohne `konter` | 36,9 / 36,6 / 36,7 | 31,1 / 31,2 / 31,0 | 34,5 / 34,3 / 34,4 |
| ohne `sicht` | 36,9 / 37,3 / 37,1 | 31,0 / 30,9 / 31,0 | 37,2 / 37,4 / 37,2 |
| ohne `befestigungen` | 42,2 / 43,4 / 42,3 | 30,5 / 30,6 / 30,6 | 41,5 / 42,2 / 42,0 |
| ohne `haltung` | 36,4 / 36,9 / 36,8 | 31,0 / 30,9 / 31,0 | 36,7 / 36,4 / 36,1 |
| ohne `siedlungen` | 37,8 / 37,6 / 37,5 | 31,1 / 31,1 / 31,0 | 35,8 / 35,1 / 35,2 |
| ohne `gefangene` | 36,8 / 36,8 / 36,6 | 30,8 / 31,2 / 30,8 | 34,6 / 34,3 / 34,5 |
| ohne `geister` | 36,1 / 36,6 / 36,6 | 31,1 / 31,0 / 30,9 | 34,0 / 33,9 / 34,0 |
| ohne `gesinnung` | 36,5 / 36,8 / 36,9 | 31,0 / 30,9 / 31,0 | 35,1 / 34,6 / 34,3 |
| ohne `belagerung` | 37,8 / 38,4 / 37,9 | 30,7 / 30,6 / 30,4 | 34,5 / 34,5 / 34,7 |
| ohne `magie` | 37,2 / 37,2 / 37,1 | 32,0 / 31,7 / 31,8 | 33,7 / 33,9 / 33,7 |
| ohne `flieger` | 36,6 / 36,7 / 36,4 | 30,9 / 30,6 / 30,7 | 35,0 / 34,3 / 34,6 |
| ohne `legenden` | 36,2 / 36,7 / 36,7 | 31,0 / 30,9 / 31,0 | 34,7 / 34,4 / 34,2 |

Ohne `geister` fehlen nur Offiziere, ohne `legenden` nur Alva. Ohne Reisezeit wirken beide sofort am Ziel. Ohne Haltung fällt die Reserve aus, Alvas Schutz bleibt. Alvas Stärke zählt wie die des Helden zur täglichen Verteidigung. An ihrer Linie senkt sie so den Anteil eigener Trupps und damit den Zuwachs der Gesinnung. Ohne Befestigungen fehlen alle Plätze und die Bots sparen die Werkstatt. Ohne Siedlungen oder Gesinnung fehlen die Orte der Kirche, ohne Siedlungen entstehen nur die drei Kernarten in der Basis. Fehlende Spezialorte sperren die zugehörigen Trupps, die Dämonen bleiben. Die Pakete Belagerung, Magie und Flieger schalten jeweils auch die zugehörige Dämonenrolle ab.

## 18. Dezember 2026 – Abnahme von Teil 4d (T101)

**Grund.** Messläufe für die Abnahme nach Stufe B. Die Läufe aus T94 ließen sich nicht übernehmen: Seit T99 hat sich `sim/welt.gd` geändert, der SHA-256 der Dateien `sim/*.gd`, gebildet wie in T94, ist `4c0528523ac49e099bfe98d1d8ce49cc2bb54aa216fd37ffe3899b5de8643d6a`. Deshalb sind Voll- und Vergleichsläufe für die Seeds 1 / 7001 / 20001 neu gemessen, mit `--front "wie_heute,faul,kontert"`, sonst wie in T94, mit Godot 4.7.2.stable.official.ed1daf0bf.

**Übereinstimmung mit T94.** Alle Werte der Tabellen zu T94 sind gleich: Funde und Schutz je Welt, Dauer und Siege auf drei Stellen, die 27 Zielprüfungen und alle 60 Zellen des Regelvergleichs. Die Änderung aus T99 betrifft nur gespielte Ausgänge.

**Dauer und Siege gegenüber T71.** Tage bei mittel/gemischt auf Stufe 0, Siege bei stark/gemischt, je Seed 1 / 7001 / 20001.

| Front | Tage | Änderung gegenüber T71 | Sieg Stufe 0 in % | Sieg Stufe 8 in % |
|---|---|---|---|---|
| wie heute | 36,392 / 36,855 / 36,823 | −2,739 / −2,199 / −1,562 | 0,3 / 0,6 / 0,1 (T71 0,6 / 0,7 / 0,4) | 3,2 / 2,5 / 3,1 (T71 8,4 / 9,0 / 9,5) |
| faul | 31,006 / 30,931 / 31,014 | −0,573 / −0,232 / −0,448 | 0 / 0 / 0 | 0 / 0 / 0 (T71 0 / 0 / 0,1) |
| kontert | 34,742 / 34,463 / 34,339 | −0,896 / −0,842 / −1,007 | 0,1 / 0 / 0,1 (T71 0,5 / 0,7 / 0,2) | 1,9 / 2,7 / 2,6 (T71 6,6 / 7,3 / 7,0) |

- Keine Siegquote ist gegenüber T71 gestiegen.
- „Wie heute“ verliert mehr als einen Tag, vor allem durch das Paket Belagerung: Ohne es hält er 1,4 / 1,5 / 1,1 Tage länger. „Kontert“ liegt nur bei Seed 20001 knapp mehr als einen Tag unter T71.

**Ziele aus Plan 1b.** 16 von 27 Prüfungen sind erfüllt, keine ist ungeprüft. Erfüllt sind bei allen drei Seeds Dauer, Siegquote auf Stufe 0 und beide Frontziele, dazu der Abstand von 30 % bei Seed 20001, die Todeszahl bei Seed 1 und die Aufholquote bei Seed 1 und 7001. Verfehlt sind:
- der Vorsprung von 20 % vor reiner Verteidigung bei allen Seeds (16 / 17 / 18 %),
- der Abstand von 30 % bei Seed 1 und 7001 (je 29 %),
- 4 bis 6 Tode bei Seed 7001 und 20001 (3,932 / 3,985),
- die Aufholquote bei Seed 20001 (44 %),
- die Siegquote des starken Profils auf Stufe 8 bei allen Seeds (3,2 / 2,5 / 3,1 % statt 7 bis 13 %).

Die Gründe stehen bei T94. Eine Eichung braucht ein eigenes Ticket.

**Nutzung des Ausbaus im Modell.** Mittel, gemischt, Stufe 0, Spannen über die drei Seeds. Je Welt fertige Trupps, in Klammern der Anteil der Welten mit mindestens einem.

| Front | Katapulte | Magier | Priester | Greifenreiter | Welten mit Vorwarnung | Welten mit Schutz durch Alva |
|---|---|---|---|---|---|---|
| wie heute | 1,38–1,43 (87–88 %) | 0,01 (1 %) | 0,29–0,31 (27–30 %) | 0,17–0,18 (16–18 %) | 10–12 % | 6–8 % |
| faul | 1,35–1,40 (86 %) | 0 (0 %) | 0,01 (1 %) | 0–0,01 (0–1 %) | 0 % | 4 % |
| kontert | 0,36–0,39 (19–20 %) | 0,01–0,02 (1–2 %) | 0,07–0,09 (7–8 %) | 0,47–0,51 (40–44 %) | 26–28 % | 5–6 % |

Magier entstehen bei keinem Bot nennenswert, Aufklärung bringt in höchstens 28 % der Welten eine Vorwarnung.

**Haltung und Konter gegenüber dem Spielurteil.** Aus dem Regelvergleich bei T94, Tage für die Seeds 1 / 7001 / 20001:
- Konter: Ohne Rollenfaktoren hält „kontert“ −0,2 / −0,2 / +0,1 Tage länger, die Faktoren bringen ihm weiter keinen Vorsprung. Der Inhaber hat Konter und Kampfbericht in T70 im Spiel als erfüllt beurteilt.
- Haltung: Ohne Reserve hält „kontert“ 2,0 / 1,9 / 1,8 Tage länger, in T70 waren es 4,1 bis 4,5. Das Urteil des Inhabers zur Reserve steht aus.

## 24. Dezember 2026 – Front für den Kern (T110)

**Grund.** Mit Schalter soll die Front ohne Helden in der ersten Welt nach etwa 14 Tagen fallen (Plan 4c, Grundlage). Ohne Schalter ändert sich nichts, die CSV der Simulation kurz ist bytegleich.

```text
godot --headless --path . --script res://sim/lauf.gd -- --welten 200 --profile mittel --stufen 0 --strategien untaetig --seed 1 --setze kern=true
```

| Wert | bisher | mit Schalter |
|---|---|---|
| Haltetage bei Gleichstand (`kern_haltetage`) | 14 | 6,5 |
| Durchbruchchance je Tag (`kern_durchbruch_chance`) | 0,07 | 0,14 |
| Budget des Fürsten je Tag (`kern_fuerst_budget_je_tag`) | 1,0 | 1,4 |

Mittel je Welt über 200 Welten, Seeds 1 / 7001 / 20001, mit dem Kampf am Thron:

| Kennzahl | vor der Einstellung | nach der Einstellung | Änderung in % |
|---|---|---|---|
| Tage | 22,95 / 23,29 / 23,34 | 13,85 / 13,83 / 14,04 | −40 / −41 / −40 |
| Durchbrüche | 6,17 / 6,14 / 6,07 | 4,93 / 4,69 / 4,84 | −20 / −24 / −20 |
| Geöffnete Portale | 2,72 / 2,81 / 2,75 | 2,40 / 2,36 / 2,30 | −12 / −16 / −16 |
| Stürme | 3,20 / 3,18 / 3,21 | 1,46 / 1,32 / 1,42 | −54 / −59 / −56 |
| Anteil der Tage mit Bremse der Rivalen in % | 39,9 / 39,5 / 40,4 | 46,7 / 45,9 / 47,6 | |

- Durchbrüche und Portale sinken um weniger als ein Viertel. Bei Seed 7001 bleibt bei den Durchbrüchen nur ein knapper Abstand.
- Kürzere Haltetage allein reichen nicht: Mit 6,5 Tagen und den bisherigen Takten sinken die Durchbrüche um 39 bis 40 % und die Portale um 27 bis 30 %, die Welt dauert 14,7 bis 14,9 Tage.
- Durchbrüche enthalten die Stürme. Diese gehen um mehr als die Hälfte zurück, weil das Heer für einen Sturm gleich lange sammelt. Die übrigen Durchbrüche nehmen dafür zu.
- `rivalen_tage_je_linie` bleibt bei 14: Der Anteil der Tage mit Bremse steigt etwas, je Welt greift sie an weniger Tagen, etwa 6,5 statt 9. Mit 8,5 wäre ihr Anteil in einem Versuch bei Seed 1 nur von 46,7 auf 43,3 % gesunken.
