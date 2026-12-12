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
