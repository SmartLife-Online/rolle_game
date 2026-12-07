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
