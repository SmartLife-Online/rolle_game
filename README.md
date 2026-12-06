# Hellbound (Arbeitstitel)

Ein Spiel am Beginn der Umsetzung: Ein Soldat, an einen gestohlenen dämonischen Thron gebunden, kämpft in der Hölle und an der Front, damit die Menschheit so lange wie möglich überlebt.

- [Spielkonzept](docs/spielkonzept.md): aktueller Stand von Spielaufbau, Mechaniken und Technik
- [Umsetzungsplan](docs/umsetzungsplan.md): Reihenfolge, Abnahmekriterien und Startwerte für die ersten Schritte
- [Story](docs/story.md): Prämisse, Figuren, Fraktionen und offene Story-Fragen
- [Review-Prompt](docs/review-prompt.md): Prompt, mit dem andere LLMs das Konzept analysieren
- [Ergebnisse des Zahlenmodells](docs/ergebnisse-zahlenmodell.md) und [Notizen zur Kampf-Probe](docs/notizen-kampf-probe.md)
- [Tickets](tickets/README.md): die nächsten Arbeitspakete, im Format von Smart Tickets
- [Technik und Assets für Hellbound](<reports/Technik und Assets für Hellbound.md>): Recherche vom Dezember 2026 mit Empfehlungen zu Engine, Arbeitsablauf mit KI und Erstellung der Assets

Das Repo enthält auch den Code, gebaut mit Godot 4.7.2 und GDScript. Stand: Schritt 1a (Kampf-Probe) und Schritt 1b (Zahlenmodell) aus dem Umsetzungsplan. Regeln für die Arbeit mit KI stehen in [AGENTS.md](AGENTS.md).

## Einrichten unter Windows

Voraussetzung ist [Git für Windows](https://git-scm.com/download/win).

1. Das Repo klonen, etwa nach `C:\Projekte`:

   ```text
   cd C:\Projekte
   git clone https://github.com/SmartLife-Online/rolle_game.git
   cd rolle_game
   ```

2. Das Einrichtungsskript ausführen:

   ```text
   powershell -ExecutionPolicy Bypass -File .\einrichten.ps1
   ```

   Es lädt Godot 4.7.2 (Standard-Version, nicht .NET) von der offiziellen Seite auf GitHub, prüft die Prüfsumme und entpackt es nach `%LOCALAPPDATA%\Programs\Godot\4.7.2`. Dann legt es den Befehl `godot` an und nimmt ihn in den `PATH` des Benutzers auf. Außerdem trägt es „Hellbound (Godot)“ ins Startmenü ein, importiert das Projekt und führt beide Tests aus. Es braucht keine Administratorrechte und lässt sich gefahrlos wiederholen, etwa nachdem das Repo verschoben wurde.
3. Ein neues Terminal öffnen und prüfen: `godot --version` zeigt `4.7.2.stable.official…`.

`godot` startet die Konsolenfassung von Godot. Sie zeigt Ausgaben im Terminal und liefert den Exit-Code, das brauchen Tests und Simulation. Der Befehl funktioniert in Eingabeaufforderung, PowerShell und Git Bash, also auch für KI-Werkzeuge wie Claude Code.

Den Editor öffnet der Eintrag „Hellbound (Godot)“ im Startmenü.

## Kampf-Probe (Schritt 1a)

Starten mit F5 im Editor oder mit `godot --path .`.

| Taste | Aktion |
|---|---|
| WASD oder Pfeiltasten | bewegen |
| Maus | zielen |
| Linke Maustaste | Schlagfolge aus drei Treffern, der dritte trifft breiter und härter |
| Rechte Maustaste halten und loslassen | schwerer Schlag, länger geladen ist er stärker, ab 60 % Ladung unterbricht er auch den Brecher |
| Q | dämonischer Stoß, wirft Gegner im Umkreis zurück, Abklingzeit 6 Sekunden |
| Leertaste oder Umschalt | ausweichen mit kurzer Unverwundbarkeit, bricht auch das Aufladen und das Ausschwingen eines Schlags ab |
| R | neu starten |
| Esc | beenden |

Gegner:
- **Kriecher** (rot): schnell und schwach. Eine rote Linie am Boden kündigt seinen Sprung an.
- **Brecher** (orange): langsam und zäh. Ein oranger Kreis kündigt seinen Bodenschlag an.

Alle Spielwerte stehen in `kampf_probe/kampf_werte.gd`, mit Kommentar und Einheit. Nach einer Änderung die Probe neu starten (F5). Die fünf Geräusche erzeugt der Code als Platzhalter. Eigene Dateien werden dort unter `geraeusch_dateien` eingetragen, ihre Herkunft in `assets/QUELLEN.md`.

Nach jeder Spielsitzung zwei, drei Sätze in `docs/notizen-kampf-probe.md`.

## Zahlenmodell (Schritt 1b)

Die Weltsimulation in `sim/` spielt viele Welten ohne Grafik durch und prüft die Zielwerte aus dem Umsetzungsplan:

```text
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --seed 1
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --vergleich
godot --headless --path . --script res://sim/lauf.gd -- --welten 200 --profile mittel --stufen 0 --setze "grunddruck=90"
```

- Ausgabe: eine Tabelle je Kombination aus Profil, Strategie und Account-Stufe, dann die Zielwerte mit ✓ oder ✗.
- Je Welt schreibt der Lauf eine Zeile nach `sim/ergebnisse/lauf.csv`: Komma als Trennzeichen, Punkt als Dezimalzeichen, erste Zeile mit Spaltennamen. Für Excel unter „Daten, Aus Text/CSV“ das Trennzeichen Komma wählen.
- Alle Startwerte stehen in `sim/sim_werte.gd`. Die Schalter des Laufs stehen am Anfang von `sim/lauf.gd`.
- Ergebnisse und Erklärung: `docs/ergebnisse-zahlenmodell.md`.

## Tests

```text
godot --headless --path . --script res://tests/pruefe_skripte.gd
godot --headless --path . --fixed-fps 60 --script res://tests/test_kampf_probe.gd
godot --headless --path . --script res://tests/test_sim.gd
```

Der erste Befehl prüft jedes Skript einzeln auf Fehler, auch Skripte, die keine Szene lädt. Die beiden anderen sind die Tests von Kampf-Probe und Zahlenmodell. Alle drei nennen am Ende die Zahl der Fehler und enden bei einem Fehler mit Exit-Code 1.

## Ordner

| Ordner | Inhalt |
|---|---|
| `docs/` | Konzept, Plan, Story, Notizen zur Kampf-Probe, Ergebnisse des Zahlenmodells |
| `kampf_probe/` | Kampf-Probe: Held, Gegner, Wellen, Geräusche, Werte |
| `sim/` | Weltsimulation und Lauf des Zahlenmodells |
| `tests/` | Tests und Skriptprüfung im Kopfmodus |
| `tickets/` | Arbeitspakete im Format von Smart Tickets, mit Vorlage und Übersicht |
| `assets/` | Modelle, Geräusche, Texturen. Nicht im Git, nur `QUELLEN.md` |
| `reports/` | Berichte aus Recherchen |
| `research_notes/` | Notizen und Quellen hinter den Berichten, überwiegend auf Englisch |

## Assets und Sicherung

- Bilder, Grafiken, Videos, Audio und 3D-Modelle stehen nie im Git, auch nicht außerhalb von `assets/`. Das Repo ist öffentlich, die Dateien werden zu groß, und viele Lizenzen erlauben keine Weitergabe. `.gitignore` schließt sie aus. Herkunft und Lizenz jeder Datei stehen trotzdem in `assets/QUELLEN.md`.
- Deshalb gibt es die Asset-Dateien nur auf dem eigenen PC. Der Ordner `assets/` braucht eine regelmäßige Datensicherung, etwa mit dem Windows-Dateiversionsverlauf auf eine externe Platte.
- Der Ordner `.godot` muss nicht gesichert werden. Godot baut ihn beim Öffnen neu auf.
