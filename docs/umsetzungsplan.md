# Hellbound – Umsetzungsplan

> **Status:** Stand Dezember 2026, erster Plan für den Beginn der Umsetzung. Kampf-Probe (1a) und Zahlenmodell (1b) sind als erste Fassung gebaut. Schritt 1a ist am 7. Dezember 2026 abgenommen, Entscheidung: weiter mit Schritt 2 ([Notizen](notizen-kampf-probe.md)). Schritt 1b ist am 7. Dezember 2026 abgenommen. Die drei offenen Entscheidungen stehen im Spielkonzept (Abschnitte 4, 7 und 10), die Überschlagsrechnung ist an das Modell angepasst. Schritt 2 ist nach einer Recherche zu Technik und Assets genauer gefasst. Teil 2a von Schritt 2 ist am 8. Dezember 2026 abgenommen, alle drei Kriterien sind erfüllt. Entscheidung des Inhabers: Teil 2b beginnt. Der Vergleich von Meshy und Tripo ist am 8. Dezember 2026 entschieden (Ticket T15): Tripo ist das Werkzeug für Teil 2b, Meshy wird nicht gebucht, der bezahlte Monat bei Tripo läuft. Die Charakterblätter für Held, Kriecher und Brecher kommen aus der Higgsfield-API. Bodenschlag und Sprungangriff als Bewegung aus Text aus Tripo sind verworfen (Ticket T18), bis zum Ersatz aus Mixamo (Tickets T20, T21) bleibt der Behelf aus T17 ([Notizen zum technischen Test](technischer-test.md), Tickets T14 bis T19). Teil 2b und damit Schritt 2 sind am 8. Dezember 2026 abgenommen, alle sechs Kriterien sind erfüllt (Ticket T19). Entscheidung des Inhabers: KI-Figuren statt Plan B, 3D, Kamera von schräg oben und Godot sind bestätigt, weiter mit Schritt 3 ohne Testspieler (Tickets T22 bis T29). Das Abo bei Tripo läuft auf Entscheidung des Inhabers weiter. Schritt 3 ist am 9. Dezember 2026 als Prototyp abgeschlossen (Ticket T29). Entscheidung des Inhabers: weiter mit Schritt 4, der den Prototyp in Teilen zum Spiel ausbaut, zuerst den Helden (Teil 4a, Tickets T32 bis T43). Teil 4d beginnt auf Wunsch des Inhabers vom 10. Dezember 2026 mit getrennten Währungen für Basis und Held und mit Energie aus Verteidigungseinsätzen (Tickets T44, T45). Auf Wunsch des Inhabers vom selben Tag verbergen die Räume der Hölle ihren Inhalt, Erz wird ein Fund, und im Kampf kommt Verstärkung nach Zeit (Tickets T46 bis T48). Teil 4b beginnt auf Wunsch des Inhabers vom 10. Dezember 2026 mit dem Hexer, dem ersten Fernkampfgegner (Ticket T49). Am 11. Dezember 2026 legt der Inhaber den Umfang von Teil 4d fest: eine Karte, Einheitenarten mit Kontern und Befestigungen. Die Ergebnisse von Schritt 1 stehen in den [Ergebnissen des Zahlenmodells](ergebnisse-zahlenmodell.md) und den [Notizen zur Kampf-Probe](notizen-kampf-probe.md). Was das Spiel sein soll, steht im [Spielkonzept](spielkonzept.md). Hier steht, in welcher Reihenfolge es entsteht, was jeder Schritt klären soll und woran man erkennt, dass er fertig ist. Alle Zahlen sind Startwerte, die die Schritte selbst überprüfen.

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
  - **Brecher:** langsam und zäh. Er schlägt nach langer Ankündigung auf den Boden, angezeigt als Kreis, und trifft eine Fläche.
- Spürbare Treffer: kurzer Trefferstopp, Rückstoß, Aufblitzen des Getroffenen, leichtes Kamerawackeln und Ton.
- Fünf Platzhaltergeräusche: Schlag, Treffer, schwerer Treffer, Ausweichen und Ankündigung. Geeignet sind freie Geräusche unter CC0, etwa die Pakete von Kenney. Herkunft und Lizenz jeder Datei werden notiert.
- Ablauf wie im Modus „Halten gegen Wellen“: Gegner kommen in Wellen, mit kurzer Pause dazwischen. Stirbt der Held, startet die Probe mit einer Taste neu.
- Steuerung mit Tastatur und Maus. Ein Gamepad kann später dazukommen.
- Alle Spielwerte wie Tempo, Schaden, Dauer der Ankündigungen und des Trefferstopps stehen an einer Stelle, damit sie sich schnell ändern lassen.

**Nicht enthalten:** echte Modelle und Animationen, Raumketten, Beute, Story, Strategie-Teil und Menüs.

**Abnahme**
- Du willst den Raum zwanzigmal hintereinander spielen.
- ~~Ein Freund spielt 15 Minuten ohne Erklärung.~~ Entfällt seit dem 7. Dezember 2026: Bis Schritt 3 urteilt der Inhaber allein (Spielkonzept, Abschnitt 1).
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

Das Modell zeigt außerdem, welche der bremsenden Regeln aus Abschnitt 5 des Spielkonzepts wirken und ob es die Versorgung als eigene Währung braucht.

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
  - Die drei Figuren sind der Held, der Imp als Dämon und der Brecher als Elitegegner. Sie passen direkt in die Kampf-Probe und decken schlanke bis massige Proportionen ab.
  - Die Charakterblätter entstehen über die Higgsfield-API mit `werkzeuge/bild.py`, nicht im 3D-Werkzeug (Spielkonzept, Abschnitte 1 und 9). Geändert am 8. Dezember 2026, die Vorab-Regel nannte das 3D-Werkzeug. Grund: Meshys Bilderzeugung gibt es laut Recherche-Notizen nicht im Gratis-Tarif, und Blätter aus einem Gratis-Tarif müssten im bezahlten Monat neu entstehen. Blätter aus der API stammen aus einem bezahlten Tarif, gehen unverändert durch beide Werkzeuge und bleiben nutzbar.
  - Geändert am 8. Dezember 2026 (Ticket T15): Beide Gratis-Tarife sperren den Export. Der Inhaber bucht zuerst nur einen Monat bei Tripo, dessen Imp ihm besser gefällt. Meshy folgt nur, wenn Tripos Skelett die Prüfung in Godot nicht besteht ([Notizen zum technischen Test](technischer-test.md)).
  - Entschieden vom Inhaber am 8. Dezember 2026 (Ticket T15): **Tripo ist das Werkzeug für Teil 2b.** Imp und Brecher aus dem bezahlten Tarif bestehen die Prüfung in Godot, der Look beider ist gut. Offen für T16: Beim Brecher zieht sich in `Sword_Regular_A` die Schulterpanzerung des Schlagarms zu einer Fläche, dort zu prüfen als mögliche Handarbeit an den Gewichten. Meshy wird nicht gebucht. Der Export läuft als FBX mit der Ausrichtung `-y`, denn Tripos GLB liest Godot nicht. Der bezahlte Monat läuft seit dem 8. Dezember 2026, Verlängerungstermin ist der 8. Januar 2027.
  - Der bezahlte Monat beginnt direkt nach dem Vergleich im Gratis-Tarif, in einem Monat mit genug freier Zeit, und wird nach den drei Figuren gekündigt, spätestens vor dem Verlängerungstermin. Preise vorher auf den Originalseiten prüfen. Konten und Abo legt der Inhaber an.
  - Geändert am 8. Dezember 2026 (Ticket T19): Der Inhaber kündigt das Abo bei Tripo nicht, es läuft über den Verlängerungstermin weiter.
  - Die Animationen für den Bodenschlag des Brechers und den Sprungangriff des Imps entstehen im bezahlten Monat als Bewegung aus Text im 3D-Werkzeug. Die freien Bibliotheken enthalten keine. Taugt das Ergebnis nicht, füllt Mixamo die Lücke.
  - Geändert am 8. Dezember 2026 (Ticket T18): Beide Bewegungen aus Tripo sind verworfen. Bis zum Ersatz aus Mixamo (T20, T21) bleibt der Behelf aus T17.
- Held, ein Dämon und ein Elitegegner über den Ablauf Charakterblatt → Tripo → Godot, eingesetzt in die Kampf-Probe. Blender kommt nur dazu, wenn ein Modell Nacharbeit verlangt.
- Versuche aus Gratis-Tarifen bleiben Wegwerf-Entwürfe und kommen nicht nach `assets/`, weil ihre Rechte eingeschränkt sind.
- Je Figur festhalten: falsch zugeordnete Knochen, ob „Fix Silhouette“ nötig war, sichtbare Verformungen in den Animationen und die gebrauchte Zeit.

**Abnahme**

Stand 8. Dezember 2026: Das erste, dritte und vierte Kriterium sind für Teil 2a erfüllt, also für die CC0-Figur des Helden, den Raum und die Geräusche ([Notizen zum technischen Test](technischer-test.md)). Teil 2b prüft alle Kriterien an den KI-Figuren.

Abgenommen am 8. Dezember 2026 (Ticket T19): Alle sechs Kriterien sind für Held, Imp und Brecher aus Tripo erfüllt, keine Figur brauchte Handarbeit an den Gewichten. Der Ablauf mit KI-Figuren gilt, Plan B wird nicht gebraucht. Der Brecher kostete höchstens etwa 4,1 Stunden, als obere Schranke nach den Zeiten der Commits und mit einmaliger Arbeit für alle Figuren. Das Kriterium von etwa vier Stunden ist damit knapp erfüllt. Die Zeit für einen Angriffsclip aus Mixamo (T20, T21) ist nicht enthalten. Belege, Zeiten und Kosten stehen in den [Notizen zum technischen Test](technischer-test.md).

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
- Mal ist Verteidigen richtig, mal ein Einsatz in der Hölle, und ~~Testspieler~~ der Inhaber kann erklären, warum. Geändert am 8. Dezember 2026: Schritt 3 prüft der Inhaber allein, ohne Testspieler (Spielkonzept, Abschnitt 1).
- Nach einer Niederlage kann der Spieler sagen, was er anders machen würde.
- Mit den gemessenen Werten ist die gesamte aktive Spielzeit der ersten Welt neu beurteilt, gegen das Ziel von zwei bis vier Stunden (Spielkonzept, Abschnitt 7). Dabei ist die Annahme aus Plan 1b geprüft, dass Einsätze etwa 80 % der Spielzeit ausmachen und der Rest auf den Strategie-Teil entfällt.

Der Inhaber hält eine aussagekräftige Abnahme des spielbaren Prototyps erst nach deutlicher Überarbeitung der Einheiten, des Ressourcensystems, des Kampfsystems und der Höllenräume für sinnvoll.

Abgeschlossen am 9. Dezember 2026 (Ticket T29), Entscheidung des Inhabers: Der Prototyp zeigt die Richtung, ist vom fertigen Spiel aber weit entfernt. Die vier Kriterien sind nicht beurteilt, Messdateien aus abgeschlossenen Welten liegen nicht vor. Beurteilt wird die Schleife nach der Überarbeitung in Schritt 4 (dort „Abnahme der Schleife“). Weiter mit Schritt 4.

## Schritt 4: Ausbau zu Version 1

**Ziel:** aus dem Prototyp das Spiel machen. Schritt 4 läuft in Teilen, jeder verbessert einen Bereich deutlich. Vor jedem Teil legt der Inhaber fest, was er umfasst. Dann entstehen seine Tickets.

| Teil | Bereich | Stand |
|---|---|---|
| 4a | Heldenausbau: Stufen, Attribute, Talente und Ausrüstung | Tickets T32 bis T43 |
| 4b | Kampfsystem | Umfang offen |
| 4c | Höllenräume | Umfang offen |
| 4d | Einheiten, Karte, Befestigungen und Ressourcensystem | Umfang festgelegt, Tickets T44, T45 und T47, weitere folgen |
| 4e | Inhalte von Version 1 | Reihenfolge unten |

Die Reihenfolge der Teile 4b bis 4d ist ein Vorschlag.

Jeder Inhalt kommt einzeln dazu. Was Front, Energie oder die Stärke des Helden ändert, kommt zuerst ins Zahlenmodell, dann ins Spiel. Nach jedem wird geprüft, ob die Schleife noch trägt und die Zielwerte noch stimmen.

### Teil 4a: Heldenausbau

**Ziel:** Der Held wird in jeder Welt spürbar stärker, und der Spieler formt ihn nach eigener Wahl ([Spielkonzept, Abschnitt 6](spielkonzept.md#6-held-thron-und-tod)).

**Ausgangslage**
- Im Prototyp kauft der Spieler „Verbesserungen“. Sie wirken nur im Zahlenmodell, im gespielten Kampf ändern sie nichts.
- Im Zahlenmodell reicht die eigene Energie einer Welt für wenige Verbesserungen: im Mittel 1,0 beim schwachen, 1,8 beim mittleren und 3,2 beim starken Profil ([Ergebnisse](ergebnisse-zahlenmodell.md), 9. Dezember 2026). Ein Stufensystem braucht feinere Schritte.

**Inhalt.** Zahlen und Namen sind Startwerte.
- **Stufen:** Am Thron steigt der Held mit eigener Energie auf, mit steigenden Kosten. Stufen ersetzen die Verbesserungen und sind feiner: etwa acht bis zehn Stufen je Welt beim mittleren Profil, bei etwa gleicher Stärke je Energie wie bisher.
- **Attribute:** Jede Stufe bringt zwei Punkte für drei Werte: Stärke (Schaden der Schläge), Zähigkeit (Leben) und Macht (Glut und Schaden der Zauber).
- **Glut:** der Vorrat für Zauber im Kampf. Er füllt sich im Kampf wieder. Der dämonische Stoß ist der erste Zauber.
- **Talente:** Jede Stufe bringt einen Talentpunkt. Drei Zweige mit je fünf Talenten: Klinge (Nahkampf), Bollwerk (Aushalten) und Höllenmacht (Zauber). Ein Talent setzt das davor im Zweig voraus. Vier Talente je Zweig ändern Werte, das letzte schaltet eine neue Fähigkeit frei. Eine Welt reicht nicht für alle Talente.
- **Ausrüstung:** Gegenstände findet der Held in der Hölle. ~~Die Ausgänge zeigen vorher, welcher Raum einen bringt.~~ Geändert am 10. Dezember 2026: Die Räume verbergen ihren Inhalt (T46). Vier Plätze: Waffe, Rüstung, Helm und Amulett. Jeder Gegenstand hat eine Seltenheit und ein bis drei Boni, erzeugt mit Seed. Weiter hinten liegen bessere. Angelegt wird am Thron.
- **Tod:** Gefundene Gegenstände zählen als getragene Beute, beim Tod geht ein Teil verloren. Stufen, Talente und angelegte Ausrüstung bleiben.
- **Heldenbogen:** eine Ansicht in der Basis für Stufe, Punkte, Talente und Ausrüstung.
- Stufen, Talente und Ausrüstung gelten für eine Welt (Spielkonzept, Abschnitt 7).

**Stand T32.** Das mittlere Profil erreicht mit gemischter Strategie auf Account-Stufe 0 im Mittel 9,58 bis 9,98 Heldenstufen. Eine Welt kann bereits auf Account-Stufe 0 die 15 Punkte für alle geplanten Talente liefern ([Ergebnisse vom 10. Dezember 2026](ergebnisse-zahlenmodell.md#10-dezember-2026--heldenstufen-und-punkte-t32)).

**Nicht enthalten:** Ausrüstung, die an der Figur zu sehen ist, Bilder für Gegenstände, Gegenstände am Boden zum Aufheben, Händler und Herstellen, Umverteilen vergebener Punkte und die Körperveränderungen.

**Abnahme.** Der Inhaber spielt mindestens eine Welt:
- Der Held steigt in einer Welt mehrmals auf, und jede Stufe ist im Kampf zu spüren.
- Zwei Helden mit verschiedenen Talenten spielen sich verschieden.
- Ein angelegter Gegenstand ändert die Werte des Helden sichtbar ~~und die Aussicht auf Gegenstände beeinflusst den Weg durch die Räume~~. Geändert am 10. Dezember 2026: Die Räume verbergen ihren Inhalt (T46).
- ~~Erz für die Front oder Energie für den Helden bleibt eine echte Wahl (getrennte Währungen seit T44).~~ Gestrichen am 10. Dezember 2026: Erz ist ein Fund in manchen Räumen (T47), die Räume verbergen ihren Inhalt (T46). Eine Wahl zwischen beiden gibt es im Einsatz nicht mehr.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.

### Teile 4b und 4c

Der Umfang ist offen. Vorschläge aus dem Spielkonzept als Ausgangspunkt:

- **4b Kampfsystem:** weitere Gegnertypen und Elitegegner (Abschnitt 2), ein Regelkniff je Einsatzart (Abschnitt 4), weitere Zauber über die Talente. Begonnen: der Hexer als erster Fernkampfgegner (T49). Seine Figur, seine Animationen und der Effekt seines Zaubers folgen in T50 bis T52. Aus Teil 4d folgen Figur, Animationen und Kampfverhalten von Flugdämon, Belagerungsdämon und Beschwörer, je Dämon wie T49 bis T52.
- **4c Höllenräume:** Räume mit eigenen Aufgaben und Belohnungen (Abschnitt 4), die Tiefen 2 und 3 mit eigenem Licht und Nebel (Abschnitt 9). Begonnen: Räume verbergen ihren Inhalt (T46), Verstärkung nach Zeit in der Hölle (T48).

### Teil 4d: Einheiten, Karte und Befestigungen

**Ziel:** Die Front wird eine Karte, auf der der Spieler verschiedene Einheiten baut, bewegt und auf Befestigungen setzt. Konter, Tempo und Befestigungen machen aus dem Strategie-Teil echte Entscheidungen ([Spielkonzept, Abschnitte 3, 5 und 10](spielkonzept.md#5-front-portale-und-ziel)).

**Ausgangslage**
- Je Abschnitt rechnet die Front mit Zahlen: eigene Truppen, Truppen der Kirche, Befestigung und das Heer davor (`sim/front.gd`).
- Es gibt eine Art Einheit mit Stärke 12. Sie entsteht aus der Versorgung, kommt sofort im Abschnitt an und bleibt dort.
- Die Befestigung ist eine Zahl, mit Erz bezahlt, die täglich um 2 % verfällt.
- Begonnen: getrennte Währungen für Basis und Held (T44), Energie aus Verteidigungseinsätzen (T45), Erz als Fund in der Hölle (T47).

**Inhalt.** Zahlen und Namen sind Startwerte.

- **Karte:** Orte und Wege, fest. Die Zahlen sind die Länge eines Wegs in Tagen für langsame Einheiten. Fällt eine Linie, wird ihr Ort zum Aufmarschraum vor der nächsten.

  ```text
      [Portal]          [Portal]          [Portal]
         |2                |2                |2
    (Aufmarsch 1)     (Aufmarsch 2)     (Aufmarsch 3)
         |1                |1                |1
     [A1 Linie 1]--2--[A2 Linie 1]--2--[A3 Linie 1]
         |1                |1                |1
     [A1 Linie 2]--2--[A2 Linie 2]--2--[A3 Linie 2]
            \2             |2             2/
             \----------[Basis]----------/
  ```

- **Bewegung:** Reisezeit = Länge des Wegs / Tempo der Art, aufgerundet auf ganze Tage. Wer unterwegs ist, kämpft nicht. Ein Befehl kostet keine Spielzeit. Die Bewegung läuft mit jedem Tag, auch während der Einsätze des Helden.
- **Rollen und Konter:** Eine Rolle macht gegen die Rollen, die sie schlägt, 1,5-fachen Schaden, gegen die, denen sie unterliegt, 0,67-fachen, sonst einfachen. Die Faktoren heben sich im Mittel auf.

  | Rolle | Menschen | Dämonen | stark gegen | schwach gegen |
  |---|---|---|---|---|
  | Fußvolk | Soldaten | Brecher | Schnelle | Fernkampf. Trifft Flieger kaum (0,3-fach) |
  | Schnelle | Reiter | Imps | Fernkampf, Belagerung, Unterstützung | Fußvolk. Trifft Flieger kaum (0,3-fach) |
  | Fernkampf | Bogenschützen, Magier | Hexer | Fußvolk, Flieger | Schnelle |
  | Flieger | Greifenreiter | Flugdämon | Fernkampf, Belagerung. Greifenreiter auch Flugdämonen | – |
  | Belagerung | Katapulte | Belagerungsdämon | Befestigungen, Fußvolk. Katapulte auch Belagerungsdämonen | Schnelle |
  | Unterstützung | Priester | Beschwörer | kämpft kaum (0,5-fach gegen alle) | – |

- **Eigene Arten.** Tempo in Wegtagen je Tag. Ein Trupp hat Stärke 12 wie die bisherige Einheit.

  | Art | Rolle | Tempo | Kosten | Gebäude der Basis | Plätze |
  |---|---|---|---|---|---|
  | Soldaten | Fußvolk | 1 | Versorgung | Kaserne | Mauer |
  | Bogenschützen | Fernkampf | 1 | Versorgung | Kaserne | Mauer, Turm |
  | Reiter | Schnelle | 2 | Versorgung und Erz | Stall | keine |
  | Katapulte | Belagerung | ½ | Versorgung und Erz | Werkstatt | Geschützstellung |
  | Magier | Fernkampf | 2 | ein Gefangener aus der Hölle und Erz | Bindungskreis | Mauer, Turm |
  | Greifenreiter | Flieger | 3, Luftlinie | ein Gefangener aus der Hölle und Erz | Bindungskreis | Turm |
  | Priester | Unterstützung | 1 | ein Gefangener aus der Hölle und Erz | Bindungskreis | Mauer |

  Magier verlieren mehr als Bogenschützen, ihr Wert ist das Tempo. Priester heilen die Trupps an ihrem Ort um einen Teil der Tagesverluste. Katapulte beschießen nur von einer Geschützstellung, dort auch das Heer im Aufmarschraum, schon vor dem Sturm. Greifenreiter klären auf (unten).
- **Dämonen.** Flugdämon und Belagerungsdämon sind Arbeitsnamen. Der Fürst wählt die Mischung seiner Heere nach seiner Persönlichkeit und nach der Aufstellung, die er verzögert kennt (Konzept 5).

  | Art | Rolle | Tempo | Besonderheit | Im Verteidigungseinsatz |
  |---|---|---|---|---|
  | Imp | Schnelle | 2 | – | vorhanden |
  | Brecher | Fußvolk | 1 | beschädigt Befestigungen leicht | vorhanden |
  | Hexer | Fernkampf | 1 | trifft Flieger voll | vorhanden |
  | Flugdämon | Flieger | 2, Luftlinie | fliegt über Mauern auf Fernkämpfer und Katapulte | bis zur Figur als Imp |
  | Belagerungsdämon | Belagerung | ½ | beschädigt Befestigungen stark aus der Ferne | bis zur Figur als Brecher |
  | Beschwörer | Unterstützung | 1 | beschwört jeden Tag Imps in sein Heer | bis zur Figur als Hexer |

- **Befestigungen** an jeder Linie, mit den Stufen 1 bis 3:

  | Befestigung | Plätze je Stufe | Wirkung | Wer darauf darf |
  |---|---|---|---|
  | Mauer | 2 / 4 / 6 | Die Besatzung verliert weniger. Nahkampfdämonen erreichen sie erst nach dem Feld. | Soldaten, Bogenschützen, Magier, Priester |
  | Turm | 1 / 2 / 3 | Fernkampf trifft stärker, auch Flieger | Bogenschützen, Magier, Greifenreiter |
  | Geschützstellung | 1 / 2 / 3 | Nur von hier schießen Katapulte | Katapulte |

  Bau und jede weitere Stufe kosten Erz und Bautage. Der Zustand läuft von 100 bis 0, die Wirkung sinkt mit ihm. Belagerungsdämonen senken ihn stark, Brecher leicht. Reparatur kostet Erz und hebt ihn je Tag um einen festen Wert. Bei 0 ist die Befestigung zerstört, und ihre Besatzung folgt der Haltung des Orts. Fällt die Linie, sind ihre Befestigungen verloren. Die Befestigungen ersetzen `befestigung`, `befestigung_verfall_je_tag` und den Regler „Befestigen“.
- **Haltung je Ort:** Trupps ohne Platz stehen im Feld oder in der Reserve (Konzept 5). Im Feld treffen sie zuerst auf Nahkampfdämonen und erreichen die hinteren Dämonen, etwa Reiter die Hexer und Beschwörer. Die Reserve kämpft erst bei zerstörter Mauer oder am Durchbruch und senkt dort seinen Tagesverlust.
- **Gebäude der Basis:** Kaserne, Stall, Werkstatt und der Bindungskreis am Thron, jedes einmal mit Erz gebaut, ohne Stufen. Die Versorgung füllt den Vorrat wie bisher. Der Spieler wählt je Produktion die Art. Nach drei Tagen steht der Trupp in der Basis und zieht von dort über die Karte.
- **Gefangene aus der Hölle:** Sie liegen in manchen Räumen, wie das Erz (T47), und zählen als Beute. Beim Tod geht ein Teil verloren. Je mehr Linien gefallen sind, desto mehr liegen unten (Konzept 4). Am Bindungskreis bindet der Spieler jeden an eine Art. Das ersetzt `befreite` als Stärke, die direkt an der Front ankommt.
- **Sicht:** Genau sieht der Spieler eigene und aufgeklärte Orte. Grob sieht er Heere an Orten neben eigenen Stellungen: Größe und Mischung als Spanne, etwa „50 bis 70, vor allem Brecher“. Verborgen bleiben ohne Aufklärung die Portale und die Wege dorthin. Ein Greifenreiter klärt einen Ort auf, der danach einige Tage genau bleibt. Die Prognose rechnet mit dem, was der Spieler sieht.
- **Kirche:** Ihre Truppen bleiben eine Zahl ohne Art und zählen gegen jede Rolle einfach.
- **Strategie-Teil:** Die Karte ersetzt die Felder der Abschnitte. Einheiten und Heere sind Bildmarken. Ein gewählter Ort zeigt Befestigungen, Besatzung, Haltung, das Heer davor und die Prognose. Befehle: ziehen, Platz belegen, Haltung wählen, bauen, ausbauen, reparieren. Eine Ansicht der Basis zeigt Gebäude, Produktion und das Binden. Jeden Tag nennt ein Kampfbericht Verluste und Ursachen.
- **Verteidigungseinsatz:** Er übernimmt die Mischung des Heers am Durchbruch. Eigene Einheiten und Befestigungen zeigt er nicht.

**Zahlenmodell zuerst.** Jedes Paket kommt erst in die Weltsimulation, dann ins Spiel. Die Werte, auch der Aufbau der Karte, stehen in `sim/sim_werte.gd`.
- Mit ausgewogener Mischung auf beiden Seiten und ohne die neuen Regeln rechnet die Front wie bisher. So bleibt die Eichung aus Schritt 1b erhalten.
- Der Bot lernt mit jedem Paket dazu: Arten nach der sichtbaren Mischung bauen, Plätze belegen, eine schnelle Reserve halten, Befestigungen bauen und reparieren, aufklären.
- Jede neue Regel bekommt einen Schalter für `--vergleich` (`SimWerte.schalte_ab()`), etwa `konter`, `befestigungen` und `sicht`.
- Die Zielwerte aus Schritt 1b gelten weiter. Zwei neue als Vorschlag, sie kommen mit Paket 2 in die Tabelle von Schritt 1b und in `sim/lauf.gd`:
  - Konter zählen: Ein Bot, der die sichtbare Mischung kontert, überlebt im Mittel mindestens 10 % länger als einer, der nur Soldaten baut.
  - Keine Art genügt allein: Kein Bot, der nur eine Art baut, überlebt so lange wie der, der kontert.

**Reihenfolge.** Aus diesen Paketen entstehen die Tickets. Nach jedem Paket lässt sich das Spiel starten.

Zahlenmodell:
1. Karte aus Orten und Wegen. Die bisherige Art zieht in Tagen über die Wege, neue Trupps beginnen in der Basis.
2. Arten, Rollen und Konter: Soldaten, Bogenschützen und Reiter gegen Imps, Brecher und Hexer. Der Fürst wählt Mischungen, der Bot kontert. Dazu die neuen Zielwerte.
3. Befestigungen mit Stufe, Zustand, Plätzen und Reparatur, dazu die Haltung je Ort.
4. Gebäude der Basis und Produktion je Art.
5. Sicht, grob und verborgen. Die Prognose rechnet mit der Sicht.
6. Katapulte und Geschützstellung, dazu der Belagerungsdämon.
7. Gefangene und Bindungskreis mit Magiern und Priestern, dazu der Beschwörer.
8. Greifenreiter, Flugdämon und ihre Flugregeln, dazu die Aufklärung.

Spiel, jedes Paket nach seinem Gegenstück im Zahlenmodell:

9. Kartenansicht im Strategie-Teil mit Bildmarken und Bewegungsbefehlen (nach 1 und 2). Der Spielstand bekommt eine neue Version. Ältere Versionen lehnt das Spiel ab (`sim/spielstand.gd`), eine laufende Welt beginnt dann neu.
10. Ansicht eines Orts: Befestigungen bauen, ausbauen und reparieren, Plätze belegen, Haltung wählen (nach 3).
11. Ansicht der Basis: Gebäude, Produktion und Binden (nach 4 und 7).
12. Kampfbericht des Tages und Sicht auf der Karte (nach 2 und 5).
13. Verteidigungseinsatz mit der Mischung des Heers (nach 2).
14. Gefangene als Fund in den Räumen der Hölle (nach 7).
15. **Inhaber:** Bilder der Einheiten und Dämonen für die Karte aus Higgsfield. Bis dahin Platzhalter von game-icons.net oder Kenney (Konzept 9).
16. Teil 4d abnehmen.

Figuren und Kampfverhalten der drei neuen Dämonen gehören zu Teil 4b (oben).

**Nicht enthalten:** der Held auf der Karte, Arten und Befestigungen der Kirche, eigene Einheiten im Action-Teil, Karten per Seed, Gelände, Stufen der Gebäude in der Basis, Erfahrung und Zusammenlegen von Trupps, Kameraden und Offiziere als Einheiten (Teil 4e, Punkte 7 und 8) und die Wirkung von Untoten auf den Rückhalt der Kirche.

**Abnahme.** Der Inhaber spielt mindestens eine Welt:
- Eine Aufstellung, die die Mischung der Dämonen kontert, hält spürbar besser als eine, die es nicht tut, und der Kampfbericht nennt den Grund.
- Schnelle Einheiten erreichen einen bedrohten Abschnitt rechtzeitig, langsame müssen vorher dort stehen, und das ist eine Entscheidung.
- Welche Befestigung wo steht und wer auf ihr steht, ändert den Ausgang.
- Aufklärung lohnt sich mindestens einmal je Welt.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.
- Die Zeit im Strategie-Teil ist gemessen (T28) und gegen die Annahme aus Schritt 1b beurteilt, dass auf ihn etwa 20 % der Spielzeit entfallen.

**Risiken**
- Viele neue Stellschrauben im Zahlenmodell. Spielt der Bot sie schlecht, sagen die Zielwerte wenig. Deshalb kommt jede Regel einzeln und mit Schalter.
- Mehr Bedienung kostet Zeit im Strategie-Teil. Die erste Welt liegt nach der Schätzung schon bei bis zu 4,4 Stunden (Konzept 7).
- Der Flugdämon passt nicht auf das gemeinsame menschenähnliche Skelett und braucht eigene Animationen (Konzept 9).

**Offen**
- **Inhaber:** Kämpfen die Gefangenen als Untote oder als Geister (Konzept 12)?
- **Inhaber:** Werden Gefangene nur zu Magiern, Greifenreitern und Priestern gebunden, wie oben vorgeschlagen, oder auch zu anderen Arten?

### Abnahme der Schleife

Die vier Kriterien aus Schritt 3 gelten weiter. Der Inhaber beurteilt sie nach den Teilen 4a bis 4d, mit den Messwerten aus abgeschlossenen Welten (Ticket T28).

### Teil 4e: Inhalte von Version 1

Vorschlag für die Reihenfolge. Was ein früherer Teil schon liefert, entfällt hier:

1. Portale schließen und das Portal-Budget des Fürsten.
2. Die Kirche: Rückhalt, Bitten und Absichten in der Prognose.
3. Account-Stufe mit den ersten drei Freischaltungen, dazu das Aufgeben.
4. Story-Phasen I bis V mit dem Lauschen am Thron, mit vorab geschriebenen Texten.
5. Weitere Tiefen, Gegnertypen und Elitegegner.
6. Prolog, Endkampf um den Thron und Kampf gegen den Fürsten.
7. Körperveränderungen, Kameraden und die übrigen Freischaltungen.
8. Befreiung Gefallener in der Hölle und der seltene Offizier der Nachhut (Spielkonzept, Abschnitt 4). Ins Zahlenmodell kommt sie schon vorher mit Ticket T12, ins Spiel erst hier.

## Arbeitsweise mit KI

Die Regeln für die KI und die Befehle für Tests und Simulation stehen in der [AGENTS.md](../AGENTS.md) im Wurzelordner des Repos. Claude Code liest sie über die `CLAUDE.md`, Codex direkt.

Notizen zur Kampf-Probe und Ergebnisse der Simulation werden aufbewahrt. Sie sind die Grundlage für die nächste Analyse durch andere LLMs.

Die Recherche vom 6. Dezember 2026 schlägt drei schärfere Prüfungen vor, weil Godot im Kopfmodus manche Fehler mit Exit-Code 0 meldet. Gemessen wurde mit Godot 4.7.2 unter Linux, die Einzelheiten stehen im [Bericht](<../reports/Technik und Assets für Hellbound.md>). Alle drei sind umgesetzt:

- **Typ-Warnungen als Fehler (umgesetzt):** `untyped_declaration` und `unsafe_method_access` stehen in der `project.godot` auf Stufe 2. Ein erfundener Methodenname scheitert damit schon beim Übersetzen. Ohne die Einstellung endet dieselbe Prüfung mit Exit-Code 0. Alle Skripte erfüllen die Einstellung, fünf wurden dafür angepasst.
- **Jede `.gd`-Datei einzeln prüfen (umgesetzt):** `godot --headless --path . --script res://tests/pruefe_skripte.gd` startet Godot je Datei mit `--check-only` und endet mit Exit-Code 1, sobald eine Datei einen Fehler meldet. Der Befehl mit `--quit-after 300` erfasst nur Skripte, die die Hauptszene lädt. Die Prüfung gehört zu den Schritten vor jedem Commit (AGENTS.md).
- **Laufzeitfehler in Tests als Fehlschlag werten (umgesetzt):** `tests/test_basis.gd` schreibt jeden `SCRIPT ERROR` mit, der während eines Tests auftritt. Am Ende nennt der Test die Stellen und endet mit Exit-Code 1. Vorher endete ein Test, der mitten im Lauf mit einem Skriptfehler abbrach, mit „0 Fehler“ und Exit-Code 0.

Bildschirmfotos kann die KI auch ohne Grafikkarte selbst erzeugen: `xvfb-run -a godot --rendering-driver opengl3 …` rendert im Container. Dieser Weg zeigt weder Volumennebel noch SDFGI. Den Look beurteilt man deshalb auf dem eigenen PC.
