# Hellbound – Umsetzungsplan

> **Status:** Stand Dezember 2026, erster Plan für den Beginn der Umsetzung. Kampf-Probe (1a) und Zahlenmodell (1b) sind als erste Fassung gebaut. Schritt 1a ist am 7. Dezember 2026 abgenommen, Entscheidung: weiter mit Schritt 2 ([Notizen](notizen-kampf-probe.md)). Schritt 1b ist am 7. Dezember 2026 abgenommen. Die drei offenen Entscheidungen stehen im Spielkonzept (Abschnitte 4, 7 und 10), die Überschlagsrechnung ist an das Modell angepasst. Schritt 2 ist nach einer Recherche zu Technik und Assets genauer gefasst. Teil 2a von Schritt 2 ist am 8. Dezember 2026 abgenommen, alle drei Kriterien sind erfüllt. Entscheidung des Inhabers: Teil 2b beginnt. Der Vergleich von Meshy und Tripo ist am 8. Dezember 2026 entschieden (Ticket T15): Tripo ist das Werkzeug für Teil 2b, Meshy wird nicht gebucht, der bezahlte Monat bei Tripo läuft. Die Charakterblätter für Held, Kriecher und Höllengolem kommen aus der Higgsfield-API. Bodenschlag und Sprungangriff als Bewegung aus Text aus Tripo sind verworfen (Ticket T18), bis zum Ersatz aus Mixamo (Tickets T20, T21) bleibt der Behelf aus T17 ([Notizen zum technischen Test](technischer-test.md), Tickets T14 bis T19). Teil 2b und damit Schritt 2 sind am 8. Dezember 2026 abgenommen, alle sechs Kriterien sind erfüllt (Ticket T19). Entscheidung des Inhabers: KI-Figuren statt Plan B, 3D, Kamera von schräg oben und Godot sind bestätigt, weiter mit Schritt 3 ohne Testspieler (Tickets T22 bis T29). Das Abo bei Tripo läuft auf Entscheidung des Inhabers weiter. Schritt 3 ist am 9. Dezember 2026 als Prototyp abgeschlossen (Ticket T29). Entscheidung des Inhabers: weiter mit Schritt 4, der den Prototyp in Teilen zum Spiel ausbaut, zuerst den Helden (Teil 4a, Tickets T32 bis T43). Teil 4d beginnt auf Wunsch des Inhabers vom 10. Dezember 2026 mit getrennten Währungen für Basis und Held und mit Energie aus Verteidigungseinsätzen (Tickets T44, T45). Auf Wunsch des Inhabers vom selben Tag verbergen die Räume der Hölle ihren Inhalt, Erz wird ein Fund, und im Kampf kommt Verstärkung nach Zeit (Tickets T46 bis T48). Teil 4b beginnt auf Wunsch des Inhabers vom 10. Dezember 2026 mit dem Hexer, dem ersten Fernkampfgegner (Ticket T49). Am 11. Dezember 2026 legt der Inhaber den Umfang von Teil 4d fest: eine Karte, Einheitenarten mit Kontern und Befestigungen. Die Ergebnisse von Schritt 1 stehen in den [Ergebnissen des Zahlenmodells](ergebnisse-zahlenmodell.md) und den [Notizen zur Kampf-Probe](notizen-kampf-probe.md). Was das Spiel sein soll, steht im [Spielkonzept](spielkonzept.md). Hier steht, in welcher Reihenfolge es entsteht, was jeder Schritt klären soll und woran man erkennt, dass er fertig ist. Alle Zahlen sind Startwerte, die die Schritte selbst überprüfen.

## Überblick

| Schritt | Klärt die Frage | Zeitrahmen | Aufteilung |
|---|---|---|---|
| 1a Kampf-Probe | Fühlt sich der Kampf gut an? | 1–2 Wochen | KI baut, du spielst und urteilst |
| 1b Zahlenmodell | Trägt die Strategie? | parallel zu 1a | KI baut und wertet aus, du entscheidest |
| 2 Technischer Test | Kommen KI-erzeugte Modelle mit Animationen ins Spiel? | etwa 1 Woche | du erzeugst Modelle, KI übernimmt den Einbau |
| 3 Erste spielbare Schleife | Trägt die zentrale Entscheidung eine ganze Welt? | nach Schritt 1 schätzen | gemeinsam |
| 4 Ausbau zu Version 1 | Wie wird aus dem Prototyp das Spiel? | je Teil schätzen | gemeinsam |

Nach jedem Schritt wird entschieden, ob es wie geplant weitergeht. Ergebnisse und Entscheidungen fließen ins Spielkonzept zurück.

Die Schritte 1 bis 3 sind der Prototyp und seit dem 9. Dezember 2026 abgeschlossen. Schritt 4 baut ihn Teil für Teil zum Spiel aus.

## Vorbereitung am PC

1. Dieses Repo klonen, etwa nach `C:\Projekte\rolle_game`. Es enthält Konzept, Plan und Code des Spiels. Die `AGENTS.md` im Wurzelordner legt die Arbeitsweise der KI fest (siehe unten).
2. Im Repo `einrichten.ps1` ausführen (Anleitung in der [README](../README.md)). Das Skript installiert **Godot 4.7.2**, die neueste stabile Version im Dezember 2026, in der Standard-Version, nicht .NET. Es legt den Befehl `godot` für die Konsolenfassung an, die Ausgaben im Terminal zeigt. Damit kann die KI das Projekt selbst laden, Skriptfehler finden, die Tests ausführen und die Simulation starten.
3. Assets stehen nicht im Git (Spielkonzept, Abschnitt 1), sondern nur im Ordner `assets/` auf dem PC. Er braucht deshalb eine regelmäßige Datensicherung, etwa mit dem Windows-Dateiversionsverlauf auf eine externe Platte.
4. Ein möglicher erster Auftrag an die KI im Repo:

   ```text
   Lies AGENTS.md, README.md, docs/spielkonzept.md und docs/umsetzungsplan.md.
   Führe die Tests aus der AGENTS.md aus und berichte das Ergebnis. Sag mir dann, was ich in der
   Kampf-Probe als Erstes ausprobieren soll und welche Werte in kampf_werte.gd dazu gehören.
   ```

## Schritt 1a: Kampf-Probe

**Ziel:** klären, ob sich der Kampf gut anfühlt, bevor Modelle, Story oder Strategie entstehen. Spielgefühl kann nur ein Mensch beurteilen, deshalb kommt die Probe zuerst.

**Umfang**
- Ein Raum, Kamera von schräg oben, Figuren aus Grundformen wie Kapseln und Quadern.
- Der Held: Bewegung, drei Angriffe und Ausweichen mit kurzer Unverwundbarkeit. Vorschlag für die Angriffe:
  - eine schnelle Schlagfolge aus drei Treffern;
  - ein schwerer Schlag, der sich aufladen lässt;
  - ein dämonischer Stoß mit Abklingzeit, der Gegner im Umkreis zurückwirft.
- Zwei Gegnertypen, die ihre Angriffe erkennbar ankündigen:
  - **Imp:** schnell und schwach. Er springt nach kurzer Ankündigung vor, angezeigt als Linie am Boden.
  - **Höllengolem:** langsam und zäh. Er schlägt nach langer Ankündigung auf den Boden, angezeigt als Kreis, und trifft eine Fläche.
- Spürbare Treffer: kurzer Trefferstopp, Rückstoß, Aufblitzen des Getroffenen, leichtes Kamerawackeln und Ton.
- Fünf Platzhaltergeräusche: Schlag, Treffer, schwerer Treffer, Ausweichen und Ankündigung. Geeignet sind freie Geräusche unter CC0, etwa die Pakete von Kenney. Herkunft und Lizenz jeder Datei werden notiert.
- Ablauf wie im Modus „Halten gegen Wellen“: Gegner kommen in Wellen, mit kurzer Pause dazwischen. Stirbt der Held, startet die Probe mit einer Taste neu.
- Steuerung mit Tastatur und Maus. Ein Gamepad kann später dazukommen.
- Alle Spielwerte wie Tempo, Schaden, Dauer der Ankündigungen und des Trefferstopps stehen an einer Stelle, damit sie sich schnell ändern lassen.

**Nicht enthalten:** echte Modelle und Animationen, Raumketten, Beute, Story, Strategie-Teil und Menüs.

**Abnahme**
- Du willst den Raum zwanzigmal hintereinander spielen.
- Bis Schritt 3 urteilt der Inhaber allein, ohne Testspieler (Spielkonzept, Abschnitt 1).
- Beide Gegnertypen sind nach wenigen Versuchen an ihrer Ankündigung zu erkennen, und ihren Angriffen lässt sich ausweichen.

**Vorgehen**
- Kurze Runden: spielen, eine Sache ändern, wieder spielen.
- Nach jeder Sitzung zwei, drei Sätze in den [Notizen zur Kampf-Probe](notizen-kampf-probe.md): was sich gut anfühlt, was nicht und welche Werte sich geändert haben.
- Am Ende des Zeitrahmens wird entschieden: weiter mit Schritt 2 oder den Kampf grundlegend ändern.

## Schritt 1b: Zahlenmodell

**Ziel:** prüfen, ob die Strategie trägt, bevor ihr Spiel-Teil gebaut wird. Das Modell ist von Anfang an die Weltsimulation des Spiels, damit die Regeln nur einmal existieren (Spielkonzept, Abschnitt 9).

**Überschlagsrechnung**

Sie prüft, ob die Startwerte aus dem Spielkonzept zueinander passen, für die erste Welt und einen mittleren Spieler:

| Größe | Wert | Herleitung |
|---|---|---|
| Spieldauer | 2–4 Stunden | entschieden |
| Anteil der Einsätze an der Spielzeit | etwa 80 % | Annahme, der Rest entfällt auf den Strategie-Teil |
| Einsätze | etwa 20, davon etwa 9 zur Verteidigung | Zahlenmodell. 11 Einsätze in der Hölle zu 10–15 Minuten und 9 Verteidigungseinsätze zu etwa 5 Minuten ergeben 155–210 Minuten, mit dem Strategie-Teil 3,2–4,4 Stunden |
| Spieltage durch Einsätze | etwa 30 | Zahlenmodell: Einsätze in der Hölle 1–3 Tage, Verteidigung 1 Tag |
| Tode | 4–6 | Zielwert |
| Spieltage durch Tode | etwa 9 | 4 bis 5 Tode zu je 2 Tagen Regeneration |
| Spieltage durch Warten und Produktion | 0 im Modell | Der Bot wartet nie. Echte Spieler warten vielleicht und spielen dann weniger Einsätze. |
| **Spieltage der ersten Welt** | **etwa 35–40** | Summe, im Modell 39,3 |

Die erste Fassung rechnete mit etwa 12 Einsätzen zu je 10–15 Minuten und 5–10 Tagen Warten. Angepasst am 7. Dezember 2026 nach dem Zahlenmodell und der Entscheidung für kurze Verteidigungseinsätze (Spielkonzept, Abschnitt 7). Die Spielzeit beträgt so 3,2 bis 4,4 Stunden. Die Schätzung liegt damit teilweise über dem Ziel von zwei bis vier Stunden, um bis zu 0,4 Stunden. Schritt 3 prüft das mit echten Einsatzzeiten (siehe dort).

Daraus folgt für die Front: Bei drei Abschnitten mit je zwei Linien fällt beim mittleren Spieler der erste Abschnitt etwa an Tag 35 bis 40 ganz. Ohne Hilfe des Helden sollte eine Linie anfangs also rund zwei Wochen halten und nach jedem Schub der Dämonen weniger.

**Aufbau**
- GDScript-Klassen ohne Grafik und ohne Szenenbaum, damit dieselben Regeln später im Spiel laufen:
  - **Welt:** Spieltag, Frontabschnitte mit Linien, Portale, Energie, Versorgung, Rückhalt und Gerettete.
  - **Front:** berechnet jeden Tag die Schlacht je Abschnitt.
  - **Fürst** und **Kirche:** Entscheider mit Persönlichkeitswerten, gebaut als bewertete Optionen mit gewichteter Zufallswahl (Spielkonzept, Abschnitt 8).
  - **Held:** Einsätze, Tod und Regeneration.
  - **Bot:** spielt den Spieler mit einem Spielerprofil und einer Strategie.
  - **Lauf:** startet viele Welten im Kopfmodus und schreibt die Ergebnisse als CSV.
- Alle Entscheider haben dieselbe Schnittstelle: Sie bekommen den Zustand und die gültigen Optionen und liefern eine Option. So lassen sich später Regeln, JEV oder ein LLM austauschen.
- Einsätze werden nicht gespielt, sondern mit Werten je Spielerprofil ausgewürfelt: Erfolgs- und Todesquote sowie Beute je Tiefe. Sobald der Kampf steht, zeichnet das Spiel echte Werte auf und ersetzt die Schätzungen.
- Jeder Lauf hat einen Seed und lässt sich damit nachstellen.
- Ein Aufruf etwa so: `godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --seed 1`

**Spielerprofile und Strategien**
- Profile: schwach, mittel und stark. Sie unterscheiden sich in den Erfolgs- und Todesquoten der Einsätze.
- Strategien des Bots: „nur verteidigen“, „nur Hölle“ und „gemischt“. Der gemischte Bot entscheidet nach Lage.

**Ausgabe:** je Welt eine Zeile mit Seed, Profil, Strategie, Account-Stufe, Überlebenstagen, Ursache des Endes, Toden, Einsätzen je Art, gefallenen Linien, geschlossenen Portalen, Geretteten, Sieg und dem Stand zur Halbzeit. Dazu eine Zusammenfassung je Kombination.

**Abnahme:** Das Modell ist fertig, wenn diese Zielwerte gelten:

| Kriterium | Zielwert |
|---|---|
| Verteidigen und Angreifen sind je nach Lage die richtige Wahl | Der gemischte Bot überlebt im Mittel mindestens 20 % länger als „nur verteidigen“ und „nur Hölle“. |
| Die Überlebensdauer streut je nach Strategie deutlich | mindestens 30 % Abstand zwischen bester und schlechtester Strategie |
| Dauer der ersten Welt | 35–40 Spieltage beim mittleren Profil auf Stufe 0 |
| Tode je Welt | 4–6 beim mittleren Profil in der ersten Welt |
| Siegchance | auf Stufe 0 praktisch null, beim starken Profil auf der höchsten Stufe etwa 10 % |
| Aufholquote | Etwa jede dritte Welt, die zur Halbzeit zurückliegt, erreicht noch die mittlere Überlebensdauer. Zurück liegt, wer zur Halbzeit mehr Linien verloren hat als der Median. |
| Vorbereitung der Front | Bei mittel/gemischt auf Stufe 0 überlebt „kontert“ im Mittel mindestens 10 % mehr Spieltage je Welt als „faul“. |
| Verluste bei Sturm | Bei mittel/gemischt auf Stufe 0 kosten vorbereitete Stürme bei „kontert“ im Mittel höchstens zwei Drittel der Linienpunkte je Sturm bei „faul“. Vorbereitet ist ein Sturm mit mindestens einem Trupp der Gegenrolle zur Leitrolle in wirksamer Reserve unmittelbar vor dem Sturm. |

Das Modell zeigt außerdem, welche der bremsenden Regeln aus Abschnitt 5 des Spielkonzepts wirken und ob es die Versorgung als eigene Währung braucht.

Entschieden am 11. Dezember 2026: Dauer der ersten Welt und Siegchance sind schon vor Teil 4d verfehlt ([Ergebnisse](ergebnisse-zahlenmodell.md)). Bis zur Zwischenprüfung von Teil 4d galt der Stand nach T45 als Maßstab. Seit der Eichung in T71 gilt wieder die Tabelle. Die bisherigen Ziele gelten für „wie heute“, die beiden Frontziele vergleichen „kontert“ mit „faul“ ([Plan für Teil 4d](plan-teil-4d.md)).

**Danach: Experiment mit JEV**, höchstens zwei Tage, sobald die Regeln stabil sind. Das Modell zeichnet 200 Spielzustände auf, JEV 1.14 bewertet sie, und verglichen wird, wo es von den Regeln abweicht und ob das zur Persönlichkeit passt. Dafür braucht es einen OpenRouter-Schlüssel mit Ausgabenlimit, gespeichert außerhalb des Projektordners.

## Schritt 2: Technischer Test

**Ziel:** klären, ob KI-erzeugte Modelle mit Animationen ins Spiel kommen. Erst danach gilt 3D als bestätigt.

**Stand nach der Recherche vom 6. Dezember 2026:** Godots Seite ist geprüft. Animationen lassen sich zwischen verschieden gebauten Skeletten teilen, und die KI kann den Import ohne Editor einrichten (Spielkonzept, Abschnitt 9). Offen ist, ob Skelette und Gewichte aus Meshy oder Tripo ohne Handarbeit taugen. Der Test läuft deshalb in zwei Teilen, der kostenlose zuerst.

**Teil 2a: Godots Seite, ohne KI-Modelle und ohne Kosten**
- Eine freie Animationsbibliothek als gemeinsame Bibliothek importieren. Vorschlag: die Universal Animation Library von Quaternius unter CC0. Zuerst auflisten, welche der gebrauchten Animationen sie enthält: Schlagfolge, schwerer Schlag, Ausweichen, Trefferreaktion, Tod, Sprung und Bodenschlag.
- Eine freie Figur mit Skelett unter CC0, etwa von Quaternius oder KayKit, in die Kampf-Probe setzen.
- Ein Skript im Repo schreibt die Knochenzuordnung und die Import-Einstellungen. Die `.import`-Dateien stehen nicht im Git, das Skript hält die Einstellungen trotzdem fest.
- Dazu ein Raum aus einem fertigen Bausatz. Vorschlag: KayKit Dungeon Remastered unter CC0.
- Dieser Stand ist zugleich die Grundlage von Plan B.
- Abgenommen am 8. Dezember 2026 (Ticket T10): Der Held ist eine CC0-Figur aus den Universal Base Characters mit Animationen aus beiden Teilen der Universal Animation Library, der Raum besteht aus Teilen des KayKit Dungeon Pack. Belege und gebrauchte Zeit stehen in den [Notizen zum technischen Test](technischer-test.md).

**Teil 2b: drei KI-Figuren im ersten bezahlten Monat**
- Entschieden vom Inhaber am 8. Dezember 2026 bei der Abnahme von Teil 2a (Ticket T10). Die Vorab-Regel vom 7. Dezember 2026 ist bestätigt, geändert ist nur die Herkunft der Charakterblätter:
  - Teil 2b beginnt, denn alle Kriterien von Teil 2a sind erfüllt.
  - Meshy und Tripo werden zuerst im Gratis-Tarif mit denselben Charakterblättern verglichen, als Wegwerf-Entwürfe. Bezahlt wird danach ein Monat für den Gewinner. Erlaubt ein Gratis-Tarif kein Skelett oder keinen Export, dann je ein Monat für beide.
  - Die drei Figuren sind der Held, der Imp als Dämon und der Höllengolem als Elitegegner. Sie passen direkt in die Kampf-Probe und decken schlanke bis massige Proportionen ab.
  - Die Charakterblätter entstehen über die Higgsfield-API mit `werkzeuge/bild.py`, nicht im 3D-Werkzeug (Spielkonzept, Abschnitte 1 und 9). Geändert am 8. Dezember 2026, die Vorab-Regel nannte das 3D-Werkzeug. Grund: Meshys Bilderzeugung gibt es laut Recherche-Notizen nicht im Gratis-Tarif, und Blätter aus einem Gratis-Tarif müssten im bezahlten Monat neu entstehen. Blätter aus der API stammen aus einem bezahlten Tarif, gehen unverändert durch beide Werkzeuge und bleiben nutzbar.
  - Geändert am 8. Dezember 2026 (Ticket T15): Beide Gratis-Tarife sperren den Export. Der Inhaber bucht zuerst nur einen Monat bei Tripo, dessen Imp ihm besser gefällt. Meshy folgt nur, wenn Tripos Skelett die Prüfung in Godot nicht besteht ([Notizen zum technischen Test](technischer-test.md)).
  - Entschieden vom Inhaber am 8. Dezember 2026 (Ticket T15): **Tripo ist das Werkzeug für Teil 2b.** Imp und Höllengolem aus dem bezahlten Tarif bestehen die Prüfung in Godot, der Look beider ist gut. Offen für T16: Beim Höllengolem zieht sich in `Sword_Regular_A` die Schulterpanzerung des Schlagarms zu einer Fläche, dort zu prüfen als mögliche Handarbeit an den Gewichten. Meshy wird nicht gebucht. Der Export läuft als FBX mit der Ausrichtung `-y`, denn Tripos GLB liest Godot nicht. Der bezahlte Monat läuft seit dem 8. Dezember 2026, Verlängerungstermin ist der 8. Januar 2027.
  - Der bezahlte Monat beginnt direkt nach dem Vergleich im Gratis-Tarif, in einem Monat mit genug freier Zeit, und wird nach den drei Figuren gekündigt, spätestens vor dem Verlängerungstermin. Preise vorher auf den Originalseiten prüfen. Konten und Abo legt der Inhaber an.
  - Geändert am 8. Dezember 2026 (Ticket T19): Der Inhaber kündigt das Abo bei Tripo nicht, es läuft über den Verlängerungstermin weiter.
  - Die Animationen für den Bodenschlag des Höllengolems und den Sprungangriff des Imps entstehen im bezahlten Monat als Bewegung aus Text im 3D-Werkzeug. Die freien Bibliotheken enthalten keine. Taugt das Ergebnis nicht, füllt Mixamo die Lücke.
  - Geändert am 8. Dezember 2026 (Ticket T18): Beide Bewegungen aus Tripo sind verworfen. Bis zum Ersatz aus Mixamo (T20, T21) bleibt der Behelf aus T17.
- Held, ein Dämon und ein Elitegegner über den Ablauf Charakterblatt → Tripo → Godot, eingesetzt in die Kampf-Probe. Blender kommt nur dazu, wenn ein Modell Nacharbeit verlangt.
- Versuche aus Gratis-Tarifen bleiben Wegwerf-Entwürfe und kommen nicht nach `assets/`, weil ihre Rechte eingeschränkt sind.
- Je Figur festhalten: falsch zugeordnete Knochen, ob „Fix Silhouette“ nötig war, sichtbare Verformungen in den Animationen und die gebrauchte Zeit.

**Abnahme**

Stand 8. Dezember 2026: Das erste, dritte und vierte Kriterium sind für Teil 2a erfüllt, also für die CC0-Figur des Helden, den Raum und die Geräusche ([Notizen zum technischen Test](technischer-test.md)). Teil 2b prüft alle Kriterien an den KI-Figuren.

Abgenommen am 8. Dezember 2026 (Ticket T19): Alle sechs Kriterien sind für Held, Imp und Höllengolem aus Tripo erfüllt, keine Figur brauchte Handarbeit an den Gewichten. Der Ablauf mit KI-Figuren gilt, Plan B wird nicht gebraucht. Der Höllengolem kostete höchstens etwa 4,1 Stunden, als obere Schranke nach den Zeiten der Commits und mit einmaliger Arbeit für alle Figuren. Das Kriterium von etwa vier Stunden ist damit knapp erfüllt. Die Zeit für einen Angriffsclip aus Mixamo (T20, T21) ist nicht enthalten. Belege, Zeiten und Kosten stehen in den [Notizen zum technischen Test](technischer-test.md).

- Drei Angriffs- und eine Trefferanimation laufen auf einem gemeinsamen menschenähnlichen Skelett, in Godot per Retargeting übertragen.
- Die erzeugten Skelette haben Knochennamen, die sich Godots Humanoid-Vorlage zuordnen lassen. Skelette in A-Pose werden mit der Import-Option „Fix Silhouette“ importiert. Reicht das nicht, hilft Nacharbeit in Blender.
- Die Silhouetten sind aus der Spielkamera gut zu erkennen.
- Raum, Figuren und die fünf Geräusche wirken zusammen stimmig.
- Ein neuer Gegner kostet höchstens etwa vier Stunden Arbeit.
- Bestehen zwei der drei KI-Figuren ohne Handarbeit an den Gewichten, gilt der Ablauf als bestätigt. Sonst gilt Plan B für die Standardgegner.

**Plan B**, vorher festgelegt: eine fertige Animationsbibliothek (Lizenz prüfen), gekaufte oder freie Basismodelle auf einem gemeinsamen Skelett mit KI-Retexturierung und Körperveränderungen als Shader. Animationen und Einrichtung in Godot sind dieselben wie in Teil 2a.

Bausatz, Geräusche und gekaufte Dateien kommen nicht ins Git. Herkunft und Lizenz stehen in `assets/QUELLEN.md`, bei KI-erzeugten Dateien auch Werkzeug, Tarif und Datum.

## Schritt 3: Erste spielbare Schleife

**Ziel:** prüfen, ob die zentrale Entscheidung zwischen Front und Hölle eine ganze Welt trägt.

**Inhalt**
- Die Räume einer Höllentiefe bilden eine Karte ohne Ende und haben jeweils mehrere Ausgänge. In jedem geräumten Raum geht es durch einen Ausgang weiter oder über das Rückkehr-Ritual zurück ([Spielkonzept, Abschnitt 4](spielkonzept.md#4-einsätze-des-helden)).
- Die zwei Gegnertypen aus der Kampf-Probe.
- Zwei Einsatzarten: Energie gewinnen und Verteidigung.
- Drei Frontabschnitte mit je zwei Linien, berechnet von der Weltsimulation aus Schritt 1b.
- Spieltage, Tod und Regeneration.
- Ein einfacher Strategie-Teil: Energie aufteilen, die Einheiten aus der Versorgung zuweisen, Prognose und „Tag beenden“. Ob der Spieler die Art der Einheiten wählt und womit Konter-Einheiten bezahlt werden, wird hier geklärt (Spielkonzept, Abschnitt 10).
- Der Abschlussbericht mit den drei größten Ursachen.
- Ein einziger, automatisch gespeicherter Spielstand je Welt (Spielkonzept, Abschnitt 7).
- Das Spiel zeichnet echte Einsatzzeiten, die Zahl der Einsätze je Welt, die Erfolgsquoten der Verteidigungseinsätze, die Zeit im Strategie-Teil und die gesamte aktive Spielzeit je Welt auf (Spielkonzept, Abschnitte 4 und 7).

**Nicht enthalten:** Portale schließen, Story und Lauschen, Bitten an die Kirche, Account-Stufe und Prolog.

**Abnahme**
- Eine Welt lässt sich von Anfang bis Ende spielen.
- Mal ist Verteidigen richtig, mal ein Einsatz in der Hölle, und der Inhaber kann erklären, warum. Er prüft Schritt 3 allein, ohne Testspieler (Spielkonzept, Abschnitt 1).
- Nach einer Niederlage kann der Spieler sagen, was er anders machen würde.
- Mit den gemessenen Werten ist die gesamte aktive Spielzeit der ersten Welt neu beurteilt, gegen das Ziel von zwei bis vier Stunden (Spielkonzept, Abschnitt 7). Dabei ist die Annahme aus Plan 1b geprüft, dass Einsätze etwa 80 % der Spielzeit ausmachen und der Rest auf den Strategie-Teil entfällt.

Der Inhaber hält eine aussagekräftige Abnahme des spielbaren Prototyps erst nach deutlicher Überarbeitung der Einheiten, des Ressourcensystems, des Kampfsystems und der Höllenräume für sinnvoll.

Abgeschlossen am 9. Dezember 2026 (Ticket T29), Entscheidung des Inhabers: Der Prototyp zeigt die Richtung, ist vom fertigen Spiel aber weit entfernt. Die vier Kriterien sind nicht beurteilt, Messdateien aus abgeschlossenen Welten liegen nicht vor. Beurteilt wird die Schleife nach der Überarbeitung in Schritt 4 (dort „Abnahme der Schleife“). Weiter mit Schritt 4.

## Schritt 4: Ausbau zu Version 1

**Ziel:** aus dem Prototyp das Spiel machen. Schritt 4 läuft in Teilen, jeder verbessert einen Bereich deutlich. Vor jedem Teil legt der Inhaber fest, was er umfasst. Dann entstehen seine Tickets.

| Teil | Bereich | Stand |
|---|---|---|
| 4a | Heldenausbau: Stufen, Attribute, Talente und Ausrüstung | abgeschlossen am 25. Dezember 2026 (T41), drei Spielurteile folgen in T111 |
| 4b | Kampfsystem | Entwurf im [Plan für Teil 4b](plan-teil-4b.md) |
| 4c | Höllenräume | folgt auf Teil 4a: Kern nach dem [Plan für Teil 4c](plan-teil-4c.md) gebaut (T102 bis T110), Abnahme in T111 |
| 4d | Einheiten, Karte, Befestigungen und Ressourcensystem | Umfang festgelegt, Tickets T44, T45 und T47, weitere folgen |
| 4e | Inhalte von Version 1 | Entwurf im [Plan für Teil 4e](plan-teil-4e.md), Reihenfolge unten |

Die Reihenfolge der Teile 4b bis 4d ist ein Vorschlag. Figuren und Animationen entstehen neben den Teilen, nach dem [Plan für Animationen und Figuren](plan-animationen.md).

Jeder Inhalt kommt einzeln dazu. Was Front, Energie oder die Stärke des Helden ändert, kommt zuerst ins Zahlenmodell, dann ins Spiel. Nach jedem wird geprüft, ob die Schleife noch trägt und die Zielwerte noch stimmen.

### Teil 4a: Heldenausbau

**Ziel:** Der Held wird in jeder Welt spürbar stärker, und der Spieler formt ihn nach eigener Wahl ([Spielkonzept, Abschnitt 6](spielkonzept.md#6-held-thron-und-tod)).

**Ausgangslage**
- Im Prototyp kauft der Spieler „Verbesserungen“. Sie wirken nur im Zahlenmodell, im gespielten Kampf ändern sie nichts.
- Im Zahlenmodell reicht die eigene Energie einer Welt für wenige Verbesserungen: im Mittel 1,0 beim schwachen, 1,8 beim mittleren und 3,2 beim starken Profil ([Ergebnisse](ergebnisse-zahlenmodell.md), 9. Dezember 2026). Ein Stufensystem braucht feinere Schritte.

**Inhalt.** Zahlen und Namen sind Startwerte.
- **Stufen:** Am Thron steigt der Held mit eigener Energie auf, mit steigenden Kosten. Stufen ersetzen die Verbesserungen und sind feiner: etwa acht bis zehn Stufen je Welt beim mittleren Profil, bei etwa gleicher Stärke je Energie wie bisher.
- **Attribute:** Jede Stufe bringt zwei Punkte für drei Werte: Stärke (Schaden der Schläge), Zähigkeit (Leben) und Macht (Glut und Schaden der Zauber). Seit dem 18. Dezember 2026 hat jeder Wert eine zweite Wirkung ([Plan für Teil 4c](plan-teil-4c.md), Paket 5).
- **Glut:** der Vorrat für Zauber im Kampf. Er füllt sich im Kampf wieder. Der dämonische Stoß ist der erste Zauber.
- **Talente:** Jede dritte Stufe bringt einen Talentpunkt (geändert am 23. Dezember 2026, [T113](../tickets/T113.md), bis dahin jede Stufe). Drei Zweige mit je fünf Talenten: Klinge (Nahkampf), Bollwerk (Aushalten) und Höllenmacht (Zauber). Ein Talent setzt das davor im Zweig voraus. Vier Talente je Zweig ändern Werte, das zweite schaltet eine neue Fähigkeit frei. Eine Welt reicht nicht für alle Talente.
- **Ausrüstung:** Gegenstände findet der Held in der Hölle. Vier Plätze: Waffe, Rüstung, Helm und Amulett. Jeder Gegenstand hat eine Seltenheit und ein bis drei Boni, erzeugt mit Seed. Weiter hinten liegen bessere. Angelegt wird am Thron.
- **Tod:** Gefundene Gegenstände zählen als getragene Beute, beim Tod geht ein Teil verloren. Stufen, Talente und angelegte Ausrüstung bleiben.
- **Heldenbogen:** eine Ansicht in der Basis für Stufe, Punkte, Talente und Ausrüstung.
- Stufen, Talente und Ausrüstung gelten für eine Welt (Spielkonzept, Abschnitt 7).

**Stand T32.** Das mittlere Profil erreicht mit gemischter Strategie auf Account-Stufe 0 im Mittel 9,58 bis 9,98 Heldenstufen. Eine Welt kann bereits auf Account-Stufe 0 die 15 Punkte für alle geplanten Talente liefern ([Ergebnisse vom 10. Dezember 2026](ergebnisse-zahlenmodell.md#10-dezember-2026--heldenstufen-und-punkte-t32)).

**Nicht enthalten:** Ausrüstung, die an der Figur zu sehen ist, Bilder für Gegenstände, Gegenstände am Boden zum Aufheben, Händler und Herstellen, Umverteilen vergebener Punkte und die Körperveränderungen.

**Abnahme.** Der Inhaber spielt mindestens eine Welt:
- Der Held steigt in einer Welt mehrmals auf, und jede Stufe ist im Kampf zu spüren.
- Zwei Helden mit verschiedenen Talenten spielen sich verschieden.
- Ein angelegter Gegenstand ändert die Werte des Helden sichtbar.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.

Abgeschlossen am 25. Dezember 2026 (Ticket T41). Entscheidung des Inhabers:
- Die ersten drei Kriterien sind noch nicht beurteilt, die Urteile fallen in [T111](../tickets/T111.md).
- Das vierte Kriterium ist erfüllt: Voller Lauf und `--vergleich` liefen für T38, T42 und T43, die verfehlten Zielwerte stehen in den [Ergebnissen](ergebnisse-zahlenmodell.md#10-dezember-2026--gegenstände-und-ausrüstung-t38).
- Die Vorschläge zum Heldenausbau sind bestätigt ([Spielkonzept, Abschnitt 6](spielkonzept.md#6-held-thron-und-tod)). Über Welten hinweg bleibt nichts davon.
- Als Nächstes folgt der Kern von Teil 4c. Er umfasst noch die Abnahme (T111) und danach den Lauf der Überschlagsrechnung mit ihren Messwerten (T112). Was danach kommt, entscheidet der Inhaber in T111.

### Teile 4b und 4c

Beide Teile haben einen eigenen Plan:

- **4b Kampfsystem:** Talente, Gruppen, die zusammen kämpfen, Anführer und Wächter mit eigenem Verhalten und die drei neuen Dämonen aus Teil 4d, einer nach dem anderen. Begonnen mit dem Hexer (T49 bis T52) und dem Glutwächter (T79). Am 23. Dezember 2026 sind vier Punkte entschieden: weniger Talentpunkte mit früherer Fähigkeit (T113), der Beschwörer zuerst als Verhalten in der Kampf-Probe, der Glutwächter nur noch am Abstieg und je Welt eine neue Dämonenart schon ab Stockwerk 2. Inhalt, Reihenfolge und Abnahme stehen im [Plan für Teil 4b](plan-teil-4b.md).
- **4c Höllenräume:** Räume mit eigenen Aufgaben und Belohnungen (Abschnitt 4), die Tiefen 2 und 3 mit eigenem Licht und Nebel (Abschnitt 9). Begonnen: Räume verbergen ihren Inhalt (T46), Verstärkung nach Zeit in der Hölle (T48). Am 18. Dezember 2026 legt der Inhaber Sicht auf die Nachbarräume, Aufklärung, eine zweite Wirkung je Attribut und eine Hölle fest, die je Welt bestehen bleibt und mit jedem Stockwerk und dem Aufenthalt des Helden stärker wird. In ihrer letzten Tiefe wartet der Fürst, Siegel in den Stockwerken schwächen ihn, und die Ziele der Front liegen im Stockwerk des Helden. Die Tiefe kostet keinen Eintritt, sie regelt sich über den Ertrag, und tief unten geht der Held seltener hinunter. Seit dem 19. Dezember 2026 kommt er gegen Tage in Stockwerke zurück, die er schon erreicht hat, und der Thron sammelt für jeden Einsatz Kraft, die tief unten nicht jeden Tag reicht. Gegner, Energie und Gegenstände wachsen mit einem Faktor je Stockwerk, was der Front hilft, nur leicht. Ein Tod kostet nur, was der Held trägt. Ein kleiner spielbarer Kern entsteht, bevor das Konzept ganz steht (entschieden am 19. Dezember 2026). Seine Regeln kommen hinter einen Schalter, sodass das Zahlenmodell bis zur Überschlagsrechnung mit den alten rechnet. Version 1 hat drei Tiefen mit je sieben Stockwerken. Nach fünf Prüfungen des Plans stehen die Tickets bereit. Ein großer Schub arbeitet die neun Tickets des Kerns ab, T102 bis T110, dazu T113 für die Talente und Tickets des Inhabers für Assets. Danach spielt der Inhaber eine Welt (T111), und die Überschlagsrechnung folgt (T112). Inhalt und Reihenfolge stehen im [Plan für Teil 4c](plan-teil-4c.md), Werte und Balance folgen deutlich später.

### Teil 4d: Einheiten, Karte und Befestigungen

**Ziel:** Die Front wird eine Karte, auf der der Spieler verschiedene Einheiten baut, bewegt und auf Befestigungen setzt. Konter, Tempo und Befestigungen machen aus dem Strategie-Teil echte Entscheidungen ([Spielkonzept, Abschnitte 3, 5 und 10](spielkonzept.md#5-front-portale-und-ziel)).

Entscheidungen, Inhalt mit Startwerten, Reihenfolge, Abnahme und offene Fragen stehen im [Plan für Teil 4d](plan-teil-4d.md). Er teilt Teil 4d in einen Kern und einen Ausbau, dazwischen liegt eine Zwischenprüfung durch den Inhaber. Begonnen ist Teil 4d mit getrennten Währungen für Basis und Held (T44), Energie aus Verteidigungseinsätzen (T45) und Erz als Fund in der Hölle (T47). Die Tickets für Stufe A des Plans sind T54 bis T71.

Zwischenprüfung am 14. Dezember 2026 (Ticket T70): Konter, Verlegen, Gefangene, Zeitbudget und Messläufe sind erfüllt, die Urteile zu Mauer, Reserve, Erz und Offizieren verschiebt der Inhaber in die Abnahme nach Stufe B (T101). Entscheidung des Inhabers: Stufe B folgt wie geplant mit den Paketen 15 bis 19 des Plans, ihre Tickets sind T90 bis T101. T71 liefert die Vergleichswerte für Stufe B.

Die Beschwörung ist entschieden ([Frage 3](plan-teil-4d.md#offene-fragen)). Für die Legende gilt der zweitägige Schutz nach Frage 4. Für T101 gelten die [Prüfungen für Stufe B](../tickets/README.md#prüfungen-für-stufe-b-von-teil-4d).

Abnahme am 19. Dezember 2026 (Ticket T101): Die Messläufe sind erfüllt. Entscheidung des Inhabers: Teil 4d ist abgenommen, die offenen Spielurteile entfallen, weil sich das Spiel in der Ideenphase noch stark ändert. Welcher Teil von Schritt 4 folgt, legt der Inhaber in der Ideenphase fest.

### Abnahme der Schleife

Die vier Kriterien aus Schritt 3 gelten weiter. Der Inhaber beurteilt sie nach den Teilen 4a bis 4d, mit den Messwerten aus abgeschlossenen Welten (Ticket T28).

### Teil 4e: Inhalte von Version 1

Vorschlag für die Reihenfolge. Was ein früherer Teil schon liefert, entfällt hier:

1. Portale schließen und das Portal-Budget des Fürsten.
2. Die Kirche: Rückhalt, Bitten und Absichten in der Prognose.
3. Account-Stufe, mit der der Held 1 bis 100 % jedes Dämonenkerns behält, mit den ersten drei Freischaltungen, dazu das Aufgeben, der Rückzug am Durchbruch und das Ende der Welt durch einen Tod in der Menschenwelt (Spielkonzept, Abschnitt 6). Danach kommt die Thronkraft aus Teil 4c ([Plan für Teil 4c](plan-teil-4c.md), Reihenfolge).
4. Story-Phasen I bis V mit dem Lauschen am Thron, mit vorab geschriebenen Texten.
5. Weitere Tiefen. Gegnertypen und Elitegegner stehen im [Plan für Teil 4b](plan-teil-4b.md).
6. Prolog in der Hölle, Endkampf um den Thron und Kampf gegen den Fürsten.
7. Körperveränderungen, die Kameraden neben Alvar (Spielkonzept, Abschnitt 3) und die übrigen Freischaltungen.
8. Gefangene und Geister kommen mit Teil 4d ([Plan für Teil 4d](plan-teil-4d.md), Pakete 7, 12 und 19).
9. Rahmen des Spiels: Hauptmenü, Lautstärke und Auflösung. Die Pause im Einsatz ist gebaut ([Plan für Teil 4e](plan-teil-4e.md), Paket 11).

Die Abnahme von Teil 4e prüft auch, was die Hölle über die Welten bringt: ob der Held mit jeder Welt tiefer kommt und ob sich die Befreiung eines Kameraden auch in späteren Welten besonders anfühlt ([Plan für Teil 4c](plan-teil-4c.md), Abnahme).

## Arbeitsweise mit KI

Die Regeln für die KI und die Befehle für Tests und Simulation stehen in der [AGENTS.md](../AGENTS.md) im Wurzelordner des Repos. Claude Code liest sie über die `CLAUDE.md`, Codex direkt.

Notizen zur Kampf-Probe und Ergebnisse der Simulation werden aufbewahrt. Sie sind die Grundlage für die nächste Analyse durch andere LLMs.

Die Recherche vom 6. Dezember 2026 schlägt drei schärfere Prüfungen vor, weil Godot im Kopfmodus manche Fehler mit Exit-Code 0 meldet. Gemessen wurde mit Godot 4.7.2 unter Linux, die Einzelheiten stehen im [Bericht](<../reports/Technik und Assets für Hellbound.md>). Alle drei sind umgesetzt:

- **Typ-Warnungen als Fehler (umgesetzt):** `untyped_declaration` und `unsafe_method_access` stehen in der `project.godot` auf Stufe 2. Ein erfundener Methodenname scheitert damit schon beim Übersetzen. Ohne die Einstellung endet dieselbe Prüfung mit Exit-Code 0. Alle Skripte erfüllen die Einstellung, fünf wurden dafür angepasst.
- **Jede `.gd`-Datei einzeln prüfen (umgesetzt):** `godot --headless --path . --script res://tests/pruefe_skripte.gd` startet Godot je Datei mit `--check-only` und endet mit Exit-Code 1, sobald eine Datei einen Fehler meldet. Der Befehl mit `--quit-after 300` erfasst nur Skripte, die die Hauptszene lädt. Die Prüfung gehört zu den Schritten vor jedem Commit (AGENTS.md).
- **Laufzeitfehler in Tests als Fehlschlag werten (umgesetzt):** `tests/test_basis.gd` schreibt jeden `SCRIPT ERROR` mit, der während eines Tests auftritt. Am Ende nennt der Test die Stellen und endet mit Exit-Code 1. Vorher endete ein Test, der mitten im Lauf mit einem Skriptfehler abbrach, mit „0 Fehler“ und Exit-Code 0.

Bildschirmfotos kann die KI auch ohne Grafikkarte selbst erzeugen: `xvfb-run -a godot --rendering-driver opengl3 …` rendert im Container. Dieser Weg zeigt weder Volumennebel noch SDFGI. Den Look beurteilt man deshalb auf dem eigenen PC.
