# Hellbound – Umsetzungsplan

> **Status:** Stand Dezember 2026, erster Plan für den Beginn der Umsetzung. Kampf-Probe (1a) und Zahlenmodell (1b) sind als erste Fassung gebaut, ihre Ergebnisse stehen im Spielprojekt. Was das Spiel sein soll, steht im [Spielkonzept](spielkonzept.md). Hier steht, in welcher Reihenfolge es entsteht, was jeder Schritt klären soll und woran man erkennt, dass er fertig ist. Alle Zahlen sind Startwerte, die die Schritte selbst überprüfen.

## Überblick

| Schritt | Klärt die Frage | Zeitrahmen | Aufteilung |
|---|---|---|---|
| 1a Kampf-Probe | Fühlt sich der Kampf gut an? | 1–2 Wochen | KI baut, du spielst und urteilst |
| 1b Zahlenmodell | Trägt die Strategie? | parallel zu 1a | KI baut und wertet aus, du entscheidest |
| 2 Technischer Test | Kommen KI-erzeugte Modelle mit Animationen ins Spiel? | etwa 1 Woche | du erzeugst Modelle, KI hilft beim Einbau |
| 3 Erste spielbare Schleife | Trägt die zentrale Entscheidung eine ganze Welt? | nach Schritt 1 schätzen | gemeinsam |
| 4 Ausbau zu Version 1 | Welche Inhalte braucht die Schleife? | nach Schritt 3 schätzen | gemeinsam |

Nach jedem Schritt wird entschieden, ob es wie geplant weitergeht. Ergebnisse und Entscheidungen fließen ins Spielkonzept zurück.

## Vorbereitung am PC

1. **Godot 4.7.2** herunterladen (neueste stabile Version im Dezember 2026), die Standard-Version, nicht .NET. Godot braucht keine Installation: entpacken und starten. Unter Windows liegt neben `Godot_v4.7.2-stable_win64.exe` die Konsolenfassung `Godot_v4.7.2-stable_win64_console.exe`. Sie zeigt Ausgaben im Terminal und eignet sich für Läufe im Kopfmodus.
2. Godot über die Kommandozeile erreichbar machen, etwa mit einer Datei `godot.cmd` in einem Ordner im `PATH`, die die Konsolenfassung aufruft (Anleitung in der README des Spielprojekts). Dann kann die KI das Projekt selbst laden, Skriptfehler finden und die Simulation starten.
3. Code und Assets liegen im lokalen Projektordner `hellbound` (Spielkonzept, Abschnitt 1). Der Code steht in einem lokalen Git ohne Remote. Die Assets stehen nicht im Git, weil sie zu groß werden. Deshalb braucht der ganze Ordner samt `.git` eine regelmäßige Datensicherung, etwa mit dem Windows-Dateiversionsverlauf auf eine externe Platte. Im Ordner legt eine `AGENTS.md` die Arbeitsweise fest (siehe unten).
4. Dieses Repo neben den Projektordner klonen, damit die KI im Spielprojekt auch Konzept und Plan lesen kann:

   ```text
   C:\Projekte\hellbound      Spielprojekt, lokaler Ordner
   C:\Projekte\rolle_game     git clone https://github.com/SmartLife-Online/rolle_game.git
   ```

5. Ein möglicher erster Auftrag an die KI im Ordner `hellbound`, nachdem Kampf-Probe und Zahlenmodell vorbereitet sind:

   ```text
   Lies AGENTS.md, README.md, ../rolle_game/docs/spielkonzept.md und ../rolle_game/docs/umsetzungsplan.md.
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
  - **Kriecher:** schnell und schwach. Er springt nach kurzer Ankündigung vor, angezeigt als Linie am Boden.
  - **Brecher:** langsam und zäh. Er schlägt nach langer Ankündigung auf den Boden, angezeigt als Kreis, und trifft eine Fläche.
- Spürbare Treffer: kurzer Trefferstopp, Rückstoß, Aufblitzen des Getroffenen, leichtes Kamerawackeln und Ton.
- Fünf Platzhaltergeräusche: Schlag, Treffer, schwerer Treffer, Ausweichen und Ankündigung. Geeignet sind freie Geräusche unter CC0, etwa die Pakete von Kenney. Herkunft und Lizenz jeder Datei werden notiert.
- Ablauf wie im Modus „Halten gegen Wellen“: Gegner kommen in Wellen, mit kurzer Pause dazwischen. Stirbt der Held, startet die Probe mit einer Taste neu.
- Steuerung mit Tastatur und Maus. Ein Gamepad kann später dazukommen.
- Alle Spielwerte wie Tempo, Schaden, Dauer der Ankündigungen und des Trefferstopps stehen an einer Stelle, damit sie sich schnell ändern lassen.

**Nicht enthalten:** echte Modelle und Animationen, Raumketten, Beute, Story, Strategie-Teil und Menüs.

**Abnahme**
- Du willst den Raum zwanzigmal hintereinander spielen.
- Ein Freund spielt 15 Minuten ohne Erklärung.
- Beide Gegnertypen sind nach wenigen Versuchen an ihrer Ankündigung zu erkennen, und ihren Angriffen lässt sich ausweichen.

**Vorgehen**
- Kurze Runden: spielen, eine Sache ändern, wieder spielen.
- Nach jeder Sitzung zwei, drei Sätze in `docs/notizen-kampf-probe.md` im Spielprojekt: was sich gut anfühlt, was nicht und welche Werte sich geändert haben.
- Am Ende des Zeitrahmens wird entschieden: weiter mit Schritt 2 oder den Kampf grundlegend ändern.

## Schritt 1b: Zahlenmodell

**Ziel:** prüfen, ob die Strategie trägt, bevor ihr Spiel-Teil gebaut wird. Das Modell ist von Anfang an die Weltsimulation des Spiels, damit die Regeln nur einmal existieren (Spielkonzept, Abschnitt 9).

**Überschlagsrechnung**

Sie prüft, ob die Startwerte aus dem Spielkonzept zueinander passen, für die erste Welt und einen mittleren Spieler:

| Größe | Wert | Herleitung |
|---|---|---|
| Spieldauer | 2–4 Stunden | entschieden |
| Anteil der Einsätze an der Spielzeit | etwa 80 % | Annahme, der Rest entfällt auf den Strategie-Teil |
| Einsätze | 6–19, im Mittel etwa 12 | 96–192 Minuten bei 10–15 Minuten je Einsatz |
| Spieltage durch Einsätze | etwa 20 | 12 Einsätze, zwei Drittel in der Hölle zu je 2 Tagen, ein Drittel Verteidigung zu je 1 Tag |
| Tode | 4–6 | Zielwert |
| Spieltage durch Tode | etwa 10 | 5 Tode zu je 2 Tagen Regeneration |
| Spieltage durch Warten und Produktion | etwa 5–10 | Annahme |
| **Spieltage der ersten Welt** | **etwa 35–40** | Summe |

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

**Inhalt:** Held, ein Dämon und ein Elitegegner über den Ablauf Higgsfield → Meshy oder Tripo → Blender → Godot, eingesetzt in die Kampf-Probe. Dazu ein Raum aus einem fertigen Bausatz.

**Abnahme**
- Drei Angriffs- und eine Trefferanimation laufen auf einem gemeinsamen menschenähnlichen Skelett, in Godot per Retargeting übertragen.
- Die erzeugten Skelette haben eine T-Pose als Ruhepose und Knochennamen, die Godots Humanoid-Vorlage zuordnen kann. Sonst helfen die Import-Option „Fix Silhouette“ oder Umbenennen in Blender.
- Die Silhouetten sind aus der Spielkamera gut zu erkennen.
- Raum, Figuren und die fünf Geräusche wirken zusammen stimmig.
- Ein neuer Gegner kostet höchstens etwa vier Stunden Arbeit.

**Plan B**, vorher festgelegt: eine fertige Animationsbibliothek (Lizenz prüfen), gekaufte Basismodelle mit KI-Retexturierung und Körperveränderungen als Shader.

Bausatz, Geräusche und gekaufte Dateien bleiben im lokalen Projektordner, mit notierter Herkunft und Lizenz.

## Schritt 3: Erste spielbare Schleife

**Ziel:** prüfen, ob die zentrale Entscheidung zwischen Front und Hölle eine ganze Welt trägt.

**Inhalt**
- Eine Höllentiefe mit Raumketten: nach jedem Raum „tiefer oder zurück“, Rückkehr über das Ritual.
- Die zwei Gegnertypen aus der Kampf-Probe.
- Zwei Einsatzarten: Energie gewinnen und Verteidigung.
- Drei Frontabschnitte mit je zwei Linien, berechnet von der Weltsimulation aus Schritt 1b.
- Spieltage, Tod und Regeneration.
- Ein einfacher Strategie-Teil: Energie aufteilen, Einheiten produzieren und zuweisen, Prognose und „Tag beenden“.
- Der Abschlussbericht mit den drei größten Ursachen.

**Nicht enthalten:** Portale schließen, Story und Lauschen, Bitten an die Kirche, Account-Stufe und Prolog.

**Abnahme**
- Eine Welt lässt sich von Anfang bis Ende spielen.
- Mal ist Verteidigen richtig, mal ein Einsatz in der Hölle, und Testspieler können erklären, warum.
- Nach einer Niederlage kann der Spieler sagen, was er anders machen würde.

## Schritt 4: Ausbau zu Version 1

Jeder Inhalt kommt einzeln dazu, zuerst ins Zahlenmodell, dann ins Spiel. Nach jedem wird geprüft, ob die Schleife noch trägt und die Zielwerte noch stimmen. Vorschlag für die Reihenfolge:

1. Portale schließen und das Portal-Budget des Fürsten.
2. Die Kirche: Rückhalt, Bitten und Absichten in der Prognose.
3. Account-Stufe mit den ersten drei Freischaltungen, dazu das Aufgeben.
4. Story-Phasen I bis V mit dem Lauschen am Thron, mit vorab geschriebenen Texten.
5. Weitere Tiefen, Gegnertypen und Elitegegner.
6. Prolog, Endkampf um den Thron und Kampf gegen den Fürsten.
7. Körperveränderungen, Kameraden und die übrigen Freischaltungen.

## Arbeitsweise mit KI

Diese Regeln gehören als `AGENTS.md` ins Spielprojekt. Dort ergänzen sie die Befehle für Tests und Simulation:
- Wähle die einfachste robuste Lösung, die die Anforderung vollständig erfüllt.
- Lies vor der Arbeit Spielkonzept und Umsetzungsplan im Repo `rolle_game`.
- Entwickelt wird mit Godot 4.7 und GDScript. Schreibe typisiert, etwa `var leben: int = 100`, damit Fehler früh auffallen.
- Die Weltsimulation hängt nicht von Szenen, Nodes oder Grafik ab.
- Zufall läuft immer über einen Seed.
- Spielwerte stehen zentral in Ressourcen- oder Datendateien, nicht verstreut im Code.
- Arbeite in kleinen Schritten. Jeder Stand lässt sich starten.
- Lade das Projekt vor jedem Commit im Kopfmodus und behebe Skriptfehler, etwa mit `godot --headless --path . --quit-after 300`. Lass die Simulation kurz laufen.
- Assets kommen nur mit geklärter Lizenz ins Projekt. Herkunft und Lizenz jeder Datei stehen in `assets/QUELLEN.md`. Die Dateien selbst stehen nicht im Git, sondern nur im Projektordner und in dessen Datensicherung.
- Nie einen API-Schlüssel ins Projekt oder in ein Repo.
- Spielcode und Assets kommen nicht in das öffentliche Repo `rolle_game`.
- Entscheidungen, die das Konzept betreffen, gehören ins Spielkonzept.
- Berichte am Ende, was geändert und geprüft wurde und was offenbleibt.

Notizen zur Kampf-Probe und Ergebnisse der Simulation werden aufbewahrt. Sie sind die Grundlage für die nächste Analyse durch andere LLMs.
