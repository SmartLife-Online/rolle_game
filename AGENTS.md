# Leitlinien für KI im Spielprojekt Hellbound

Dieses Repo enthält Konzept, Umsetzungsplan und Godot-Code des Spiels. Es ist öffentlich. Assets stehen nicht im Git.

## Regeln

- Wähle die einfachste robuste Lösung, die die Anforderung vollständig erfüllt.
- Halte Doku, Tickets und Berichte knapp und ergebnisorientiert: Ergebnis, Entscheidung, Prüfergebnis. Ein Urteil des Inhabers steht als Ergebnis in einem Satz. Nicht festhalten: wie eine Antwort zustande kam, ihren Wortlaut, Dauer oder Verlauf einer Sitzung, den Verlauf von Nacharbeiten und fehlende Nebenangaben wie ein Datum. Ausgenommen sind Zeiten, die Plan oder Ticket als Messwert verlangen, etwa die gebrauchte Zeit je Figur in Teil 2b.
- Lies vor der Arbeit `docs/spielkonzept.md` und `docs/umsetzungsplan.md`.
- Grundregeln, die über dieses Spiel hinaus gelten, also Welten, Hölle, Magie, Dämonen, Kirche und die Grundregeln der Front, stehen im Ordner `hell_universum` neben dem Hauptordner dieses Repos. Lies vor Arbeit an Story oder Menschenwelt zuerst dessen `README.md`. Eine gemeinsame Regel wird dort geändert, danach werden die Stellen hier angepasst. Der Ordner ist nicht öffentlich: Übernimm daraus nur Regeln, die Hellbound selbst zeigt, nie Handlung oder Enthüllungen anderer Spiele. Fehlt er, etwa in einem frischen Klon, gelten die Dokumente hier.
- Entwickelt wird mit Godot 4.7 und GDScript. Schreibe typisiert, etwa `var leben: int = 100` oder `for einer: Gegner in liste`, damit Fehler früh auffallen. Die `project.godot` wertet fehlende Typen und Methodenaufrufe auf untypisierten Werten als Fehler (`untyped_declaration`, `unsafe_method_access`).
- Die Weltsimulation in `sim/` hängt nicht von Szenen, Nodes oder Grafik ab. Das Spiel nutzt später dieselben Klassen, damit die Regeln nur einmal existieren.
- Zufall läuft immer über einen Seed.
- Spielwerte stehen zentral: der Kampf in `kampf_probe/kampf_werte.gd`, die Weltsimulation in `sim/sim_werte.gd`.
- Arbeite in kleinen Schritten. Jeder Stand lässt sich starten.
- Lege Fehler offen, statt sie durch stille Ersatzwerte zu kaschieren.
- Das Projekt ist in der Findungsphase: Das Spielkonzept entsteht Schritt für Schritt und ändert sich noch stark, auch grundlegend. Hinterfrage Entscheidungen kritisch und schlage grundlegende Änderungen vor, wenn sie das Spiel besser machen. Entscheiden tut der Inhaber. Prüfe deshalb knapp: Vor jedem Commit, der Code oder Szenen ändert, alle Skripte prüfen und das Projekt im Kopfmodus laden (Befehle unten). Ändern sich Regeln oder Werte in `sim/` oder im Kampf, zusätzlich die betroffenen Tests und die Simulation kurz. Skriptfehler werden behoben, nicht übergangen.
- Neue Tests nur, wenn der Inhaber sie verlangt oder ein Ticket sie fordert. Proben, Prototypen und Werkzeuge bekommen keine eigenen Tests.
- Assets kommen nur mit geklärter Lizenz ins Projekt. Herkunft und Lizenz jeder Datei stehen in `assets/QUELLEN.md`. Eine Zeile je Paketordner deckt alle unveränderten Dateien eines Pakets ab. Eine Datei, die verändert, kopiert oder aus einer anderen Quelle ergänzt wird, bekommt eine eigene Zeile.
- Bilder, Grafiken, Videos, Audio und 3D-Modelle kommen nie ins Git, auch nicht außerhalb von `assets/`. Das Repo ist öffentlich, die Dateien werden zu groß, und viele Lizenzen erlauben keine Weitergabe. `.gitignore` schließt sie aus. Umgehe das nie, etwa mit `git add -f`. Gesichert sind die Dateien nur über die Datensicherung des Ordners.
- Für 3D-Modelle mit automatischen Korrekturrunden nutze den Projekt-Skill [`$hellbound-3d`](.agents/skills/hellbound-3d/SKILL.md). Der Umsetzer beauftragt einen unabhängigen Reviewer. Die Abnahme bleibt beim Inhaber.
- Zum Verbessern der Dämonenanimationen nutze den Projekt-Skill [`$hellbound-animationen`](.agents/skills/hellbound-animationen/SKILL.md). Der Umsetzer lässt jede Fassung unabhängig in Bewegung prüfen und bessert sie bis zur Vorlage beim Inhaber nach.
- Für animierte visuelle Kampfeffekte nutze den Projekt-Skill [`$hellbound-kampfeffekte`](.agents/skills/hellbound-kampfeffekte/SKILL.md). Der Umsetzer lässt jede Fassung aus der Spielkamera unabhängig prüfen und bessert sie bis zur Vorlage beim Inhaber nach.
- Für die Gestaltung der Höllenräume und ihrer Umgebung nutze den Projekt-Skill [`$hellbound-hoellenraeume`](.agents/skills/hellbound-hoellenraeume/SKILL.md). Der Umsetzer lässt jeden Bereich einzeln und anschließend das Zusammenspiel aus der Spielkamera unabhängig prüfen und bessert die Fassungen nach.
- Für die Darstellung von Funden, Befreiungen und dem Rückkehr-Ritual im Hölleneinsatz nutze den Projekt-Skill [`$hellbound-funde`](.agents/skills/hellbound-funde/SKILL.md). Der Umsetzer lässt jeden Bereich einzeln und anschließend das Zusammenspiel aus der Spielkamera unabhängig prüfen und bessert die Fassungen nach.
- Für die Benutzeroberfläche und das HUD im Hölleneinsatz nutze den Projekt-Skill [`$hellbound-hud`](.agents/skills/hellbound-hud/SKILL.md). Der Umsetzer lässt jede Anzeige einzeln und anschließend das Zusammenspiel im laufenden Spiel unabhängig prüfen und bessert die Fassungen nach.
- Für Soundeffekte und Musik im Hölleneinsatz nutze den Projekt-Skill [`$hellbound-audio`](.agents/skills/hellbound-audio/SKILL.md). Der Umsetzer lässt jeden Klang und jedes Musikstück einzeln und anschließend die gesamte Mischung im Spiel unabhängig anhören und bessert die Fassungen nach.
- Nie einen API-Schlüssel ins Repo. Schlüssel liegen außerhalb, etwa in einer Umgebungsvariable.
- Für Higgsfield die API über `werkzeuge/bild.py` nutzen. Das Skript liest `HF_API_KEY_ID`, `HF_API_KEY_SECRET` und die Kostengrenze `MAX_USD_PER_RUN` aus der lokalen `.env` im Projektordner. Gesetzte Umgebungsvariablen haben Vorrang. Die `.env` bleibt aus Git.
- Entscheidungen, die das Konzept betreffen, gehören in `docs/spielkonzept.md`. Eine geänderte Entscheidung ersetzt dort die alte direkt, mit Datum und ohne Streichung. Der Verlauf steht in Git.
- Hebt eine Änderung `Spielstand.VERSION` in `sim/spielstand.gd`, zieht sie die Versionsangabe in der `README.md` mit.
- Die Diablo-Spiele sind Ideengeber für das Kampfsystem, keine Vorlage zum Nachbauen. Übernommen werden Grundsätze, keine Namen, Figuren, Grafik, Klänge oder Abläufe (Konzept 4).
- Berichte am Ende knapp, was geändert und geprüft wurde und was offenbleibt. Offen ist nur, was noch Arbeit oder eine Entscheidung verlangt.

## Aufräumen nach Render- und Modellprüfungen

- Pro Auftrag und Fassung einen eigenen Arbeitsordner unter `.godot/` nutzen. Auch ausgelagerte Aufnahmen dem Auftrag eindeutig zuordnen. Automatisch nur eigene Zwischenstände dieses Auftrags aufräumen. Ältere Bestände nur bei ausdrücklichem Auftrag prüfen.
- Wenn ein Clip als Beleg genügt, möglichst direkt ins Video aufnehmen und nur die benötigten Einzelbilder zusätzlich speichern. Vor großen Aufnahmen den freien Platz prüfen.
- Bis zur ausdrücklichen Abnahme durch den Inhaber Ausgangsstand, besten Stand und benötigte Belege sichern. **VORLAGE** ist noch keine Abnahme. Nach jeder abgeschlossenen Reviewrunde entbehrliche Zwischenstände entfernen. Doppelte Bildfolgen zuvor vollständig und in Reihenfolge bytegenau vergleichen. Beim Ersetzen reproduzierbarer Einzelbilder durch ein Video dieses vollständig dekodieren und Bildzahl, Reihenfolge und Bildinhalt prüfen. Bei Schnitten, Abweichungen oder benötigter Originalqualität die Bilder bis zur Abnahme behalten.
- Nach der Abnahme automatisch aufräumen, auch wenn sie erst in einer späteren Nachricht erfolgt. Neben dem abgenommenen Spielasset samt Abhängigkeiten bleiben pro Auftrag **genau eine finale Vorschau und nur die benötigten Quelldateien**. Für ein statisches Modell genügt ein Übersichtsbild, für eine Animation ein kurzer Clip aus der Spielkamera. Die Vorschau am endgültigen Speicherort öffnen und prüfen.
- Anschließend alle übrigen Prüfaufnahmen des Auftrags entfernen, einschließlich Einzelbildern, Vergleichen und verlustfreien Videoarchiven. Dafür keine Ersatzarchive anlegen. Entbehrliche Modellfassungen, Arbeitskopien, temporäre Messdateien und eigene Caches ebenfalls entfernen. Benötigte Messergebnisse vorher in der Projektdokumentation festhalten. Notizen, dokumentierte Ergebnisse und Lizenznachweise bleiben erhalten.
- Vor dem Löschen Verweise in Skripten, Szenen, Tickets und Dokumentation prüfen. Benötigte Originale und Bearbeitungsquellen, laufende Arbeiten, gemeinsam genutzte Dateien und ausdrücklich aufbewahrte Stände schützen. Bei Kopien die erhaltene Datei auf Erreichbarkeit und identischen Inhalt prüfen. Nur geprüfte Einzeldateien im zugehörigen Arbeitsordner löschen. Nie `.godot/` oder Arbeitsordner pauschal leeren, Verzeichnislinks verfolgen oder `assets/` automatisch bereinigen. Zusätzliche Reviewmedien deshalb von Anfang an im Arbeitsordner lassen. Im Zweifel behalten.
- Anschließend erhaltene Dateien und Verweise prüfen. Am Auftragsende den tatsächlich freigegebenen Platz und gegebenenfalls zurückgestellte Fälle knapp melden.

## Tickets

- Arbeitspakete stehen als Tickets in `tickets/`, im Format von Smart Tickets. Format, Status und Befugnisse regelt `tickets/TICKET_TEMPLATE.md`, die Übersicht steht in `tickets/README.md`.
- `done` und `closed_no_go` setzt nur der Inhaber. Bei einem Statuswechsel ändern sich das Feld `status` im Ticket und die Statuszelle in `tickets/README.md` gemeinsam.

## Befehle

`godot` steht für die Konsolenfassung von Godot 4.7.2. Unter Windows legt `einrichten.ps1` den Befehl an, für Eingabeaufforderung, PowerShell und Git Bash (README). Alle Befehle laufen im Wurzelordner des Repos.

| Zweck | Befehl | Dauer |
|---|---|---|
| Klassen registrieren, nach neuen Dateien oder einem frischen Klonen | `godot --headless --path . --import` | wenige Sekunden |
| Skriptfehler finden, in jedem Skript einzeln | `godot --headless --path . --script res://tests/pruefe_skripte.gd` | etwa 5 Sekunden |
| Projekt laden und die Hauptszene `spiel/spiel.tscn` 300 Bilder laufen lassen. Eine andere Szene: ihren Pfad anhängen, etwa `res://kampf_probe/kampf_probe.tscn` | `godot --headless --path . --quit-after 300` | wenige Sekunden |
| Test der Kampf-Probe | `godot --headless --path . --fixed-fps 60 --script res://tests/test_kampf_probe.gd` | etwa 1 Minute |
| Test des Zahlenmodells | `godot --headless --path . --script res://tests/test_sim.gd` | wenige Sekunden |
| Test des Strategie-Teils | `godot --headless --path . --script res://tests/test_strategie.gd` | etwa 1 Sekunde |
| Test des Einsatzes in der Hölle | `godot --headless --path . --fixed-fps 60 --script res://tests/test_hoellen_einsatz.gd` | etwa 5 Sekunden |
| Test des Verteidigungseinsatzes | `godot --headless --path . --fixed-fps 60 --script res://tests/test_verteidigungs_einsatz.gd` | etwa 5 Sekunden |
| Test der Hauptszene: eine Welt bis zum Ende | `godot --headless --path . --fixed-fps 60 --script res://tests/test_spiel.gd` | etwa 10 Sekunden |
| Test des Import-Skripts für Figuren | `godot --headless --path . --script res://tests/test_figuren_einrichten.gd` | etwa 1 Sekunde |
| Import von Figuren und Animationen einrichten, braucht die Assets, danach `--import` (README) | `godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd` | etwa 1 Sekunde |
| Eingerichteten Import prüfen, nach `--import` | `godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd -- --pruefen` | etwa 1 Sekunde |
| Stockwerk-Probe anlegen oder zurücksetzen, optional mit `--augenhoehe 2` und zum Spielen ohne `--headless` mit `--spielen` (README) | `godot --headless --path . --script res://werkzeuge/stockwerk_probe.gd -- --stockwerk 3` | etwa 1 Sekunde |
| Simulation kurz | `godot --headless --path . --script res://sim/lauf.gd -- --welten 200 --profile mittel --stufen 0` | wenige Sekunden |
| Simulation voll | `godot --headless --path . --script res://sim/lauf.gd -- --welten 1000` | etwa 2 Minuten |
| Wirkung der bremsenden Regeln | `godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --vergleich` | knapp 1 Minute |
| Überschlagsrechnung für Teil 4c aus den Spielzeiten einer gespielten Welt und den beiden Wegen ihrer Kopie (T112) | `godot --headless --path . --script res://werkzeuge/ueberschlag.gd -- welt.csv bleiben.csv absteigen.csv` | etwa 7 Sekunden |
| Bild über Higgsfield erzeugen, kostet Guthaben (README) | `python werkzeuge/bild.py "Auftragstext" --ordner umgebungen --name name` | etwa 1 Minute je Bild |

Tests enden mit Exit-Code 1, sobald eine Prüfung fehlschlägt oder ein Skript während des Tests mit einem Laufzeitfehler (`SCRIPT ERROR`) abbricht. `sim/lauf.gd` endet mit Code 2 bei falschen Argumenten und mit 1, wenn die CSV nicht geschrieben werden kann. Alle Schalter der Simulation stehen am Anfang von `sim/lauf.gd`. `werkzeuge/figuren_einrichten.gd` endet mit Code 1, sobald eine Datei einen Fehler meldet, also auch in einem Klon ohne Assets, und mit 2 bei einem unbekannten Schalter. `werkzeuge/ueberschlag.gd` endet mit Code 1, wenn eine CSV, eine Spalte oder ein nötiger Messwert fehlt oder ein Wert ungültig ist, und mit 2 bei falschen Argumenten.

## Zahlenmodell

- Die Zielwerte stehen im Umsetzungsplan unter Schritt 1b. `sim/lauf.gd` prüft sie nach jedem Lauf und markiert sie mit ✓ oder ✗.
- Voller Lauf, `--vergleich` und mehrere Seeds nur, wenn der Inhaber oder ein Ticket sie verlangt. Die Ergebnisse kommen dann nach `docs/ergebnisse-zahlenmodell.md`, mit Datum und Grund der Änderung.
- Werte lassen sich für einen Lauf ausprobieren, ohne die Datei zu ändern: `--setze "grunddruck=90,beute=0/8/32/70"`. Die Anführungszeichen braucht PowerShell, sonst trennt sie am Komma.
- Die Zielwerte gelten nur knapp (siehe Ergebnisse). Werden mehrere Seeds verlangt, dann diese: `--seed 1`, `--seed 7001`, `--seed 20001`.

## Skriptfehler

- Nur `tests/pruefe_skripte.gd` erfasst jedes Skript. Die Prüfung startet Godot je `.gd`-Datei mit `--check-only` und endet mit Exit-Code 1, sobald eine Datei einen Fehler meldet. Hängt ein Skript von einem kaputten ab, erscheint es ebenfalls als Fehler.
- `--import` und `--quit-after 300` erfassen nicht jedes Skript: Ein Fehler in einer Datei, die keine Szene lädt, bleibt ohne Meldung. Beide enden auch dann mit Exit-Code 0, wenn sie einen Skriptfehler melden (`SCRIPT ERROR` in der Ausgabe).
- `--check-only` findet erfundene Methoden nur wegen der beiden Warnungen in der `project.godot`. Sie bleiben deshalb auf Stufe 2 (Fehler).

## Bekannte Meldungen

- `ObjectDB instances were leaked at exit` und `resources still in use at exit` mit Klängen (`AudioStreamWAV`, `AudioStreamOggVorbis`) am Ende des Kampf-Tests und des Tests des Einsatzes in der Hölle sind harmlos. Godot gibt im Kopfmodus Klänge, die mehrfach abgespielt wurden, beim Beenden nicht frei. Das lässt sich in einem leeren Projekt nachstellen.
- Unter Linux ohne Audiogerät meldet Godot beim Start `ERR_CANT_OPEN` für den Audiotreiber. Auch das ist harmlos.
- Der Test des Import-Skripts gibt vier Fehler der Engine aus: `glTF: Error parsing .gltf JSON data` und `ufbx … error: Unrecognized file format`, je direkt gefolgt von `Condition "err != OK" is true. Returning: err`. Sie sind die erwartete Folge des Falls „unlesbare Datei“, den der Test dort für glTF und für FBX prüft.
- Der Test des Zahlenmodells gibt zweimal `Die Welt beginnt nicht: gefangene_start muss positiv sein` aus. Das ist die erwartete Folge des Falls „ungültiger Startvorrat“, den der Test für 0 und für −1 prüft.
- Der Test des Zahlenmodells gibt einmal `Kein Gegenstand für Tiefe 0 und Reihe 0` aus. Das ist die erwartete Folge des Falls „ungültige Tiefe“, den der Test bei der Erzeugung von Gegenständen prüft.

## Notizen

- Nach jeder Spielsitzung der Kampf-Probe zwei, drei Sätze in `docs/notizen-kampf-probe.md`: was sich gut anfühlt, was nicht und welche Werte sich geändert haben.
- Vor Bildern mit Higgsfield `docs/notizen-bilder.md` lesen. Neue Erfahrungen mit Aufträgen und Urteile des Inhabers zu Bildern kommen mit Datum dorthin.
- Notizen und Ergebnisse sind die Grundlage für die nächste Analyse durch andere LLMs. Sie werden nicht gelöscht, nur ergänzt.
