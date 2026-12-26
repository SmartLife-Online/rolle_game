# Hellbound (Arbeitstitel)

Ein Spiel am Beginn der Umsetzung: Ein Soldat, an einen gestohlenen dämonischen Thron gebunden, kämpft in der Hölle und an der Front, damit die Menschheit so lange wie möglich überlebt.

- [Spielkonzept](docs/spielkonzept.md): aktueller Stand von Spielaufbau, Mechaniken und Technik
- [Umsetzungsplan](docs/umsetzungsplan.md): Reihenfolge, Abnahmekriterien und Startwerte für die ersten Schritte
- [Story](docs/story.md): Prämisse, Figuren, Fraktionen und offene Story-Fragen
- [Storyvideo](docs/storyvideo.md): Sprechertext, Bildliste und Schnitt der erzählten Fassung
- [Review-Prompt](docs/review-prompt.md): Prompt, mit dem andere LLMs das Konzept analysieren
- [Ergebnisse des Zahlenmodells](docs/ergebnisse-zahlenmodell.md) und [Notizen zur Kampf-Probe](docs/notizen-kampf-probe.md)
- [Notizen zum technischen Test](docs/technischer-test.md): Schritt 2, geladene Pakete, Animationen und Skelette
- [Notizen zu Bildern mit Higgsfield](docs/notizen-bilder.md): Regeln für Aufträge und eine Vorlage für Charakterblätter
- [Tickets](tickets/README.md): die nächsten Arbeitspakete, im Format von Smart Tickets
- [Technik und Assets für Hellbound](<reports/Technik und Assets für Hellbound.md>): Recherche vom Dezember 2026 mit Empfehlungen zu Engine, Arbeitsablauf mit KI und Erstellung der Assets

Das Repo enthält auch den Code, gebaut mit Godot 4.7.2 und GDScript. Stand: Der Prototyp aus den Schritten 1 bis 3 des Umsetzungsplans ist abgeschlossen, mit der ersten spielbaren Schleife. Schritt 4 baut ihn in Teilen zum Spiel aus, zuerst den Helden. Regeln für die Arbeit mit KI stehen in [AGENTS.md](AGENTS.md).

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

   Es lädt Godot 4.7.2 (Standard-Version, nicht .NET) von der offiziellen Seite auf GitHub, prüft die Prüfsumme und entpackt es nach `%LOCALAPPDATA%\Programs\Godot\4.7.2`. Dann legt es den Befehl `godot` an und nimmt ihn in den `PATH` des Benutzers auf. Außerdem trägt es „Hellbound (Godot)“ ins Startmenü ein, importiert das Projekt und führt die Tests aus. Es braucht keine Administratorrechte und lässt sich gefahrlos wiederholen, etwa nachdem das Repo verschoben wurde.
3. Ein neues Terminal öffnen und prüfen: `godot --version` zeigt `4.7.2.stable.official…`.

`godot` startet die Konsolenfassung von Godot. Sie zeigt Ausgaben im Terminal und liefert den Exit-Code, das brauchen Tests und Simulation. Der Befehl funktioniert in Eingabeaufforderung, PowerShell und Git Bash, also auch für KI-Werkzeuge wie Claude Code.

Den Editor öffnet der Eintrag „Hellbound (Godot)“ im Startmenü.

## Das Spiel: eine Welt von Anfang bis Ende (Schritt 3)

Starten mit F5 im Editor oder mit `godot --path .`. Die Hauptszene `spiel/spiel.tscn` setzt die Welt aus dem Spielstand fort. Ohne Spielstand beginnt sie eine neue Welt mit zufälligem Seed, der oben im Bild und in der Ausgabe steht.

- Das Spiel beginnt im Strategie-Teil der Basis. Am Thron führt der gewählte Einsatzknopf sofort in die Hölle oder zur Verteidigung eines offenen Durchbruchs. Die drei Abschnitte unten beschreiben die Bildschirme.
- Nach dem Einsatz bleibt sein Ergebnis im Bild. Die **Eingabetaste** führt zurück in die Basis.
- Am Tag gibt es höchstens einen Einsatz. Er endet vor dem Tageswechsel: Die Beute ist sofort da und lässt sich noch am selben Tag ausgeben. Erst „Tag beenden“ lässt die Front rechnen.
- Nach einem Tod in der Hölle gibt es am nächsten Tag wieder Einsätze. Nach einem Tod am Durchbruch regeneriert der Held einen Tag, der mit dem Tageswechsel beginnt.
- Endet die Welt, zeigt der Bericht über der Basis den Grund, die Spieltage und den tiefsten Punkt nach Stockwerk und Reihe. „Neue Welt“ beginnt die nächste.
- Jede Welt hat einen einzigen Spielstand, `welt.spielstand` im Datenordner von Godot, unter Windows `%APPDATA%\Godot\app_userdata\Hellbound`. Das Spiel sichert ihn nach jeder Handlung in der Basis, beim Abstieg mit laufendem Einsatz und gleich nach jedem Einsatz, noch auf dem Ergebnisbildschirm. Endet das Spiel mitten in einem Einsatz, zählt er beim nächsten Start einmal als Einsatz des Tages und als gemeldeter Tod ohne Beute und Funde, der Tag ist danach offen. Fehlt der Hauptstand, prüft das Spiel die Nebendatei `welt.spielstand.neu`. Ist der Spielstand unlesbar, zeigt das Spiel den Fehler mit Pfad und wartet auf „Neue Welt“, bevor es ihn ersetzt. Das Spiel lädt nur Spielstände der Version 28.
- **Esc** hält einen Einsatz an und fragt, ob das Spiel enden soll. Noch einmal Esc oder „Weiterspielen“ setzt ihn fort. „Spiel beenden“ zählt einen laufenden Einsatz als Tod, die Tafel sagt das vorher.
- Beim Schließen des Fensters, beim Beenden aus der Pause und beim Anhalten der Anwendung sichert das Spiel auch die zuletzt gemessene Spielzeit. Nach jedem Einsatz und am Ende der Welt aktualisiert das Spiel im Unterordner `spielzeiten\` des Godot-Datenordners die Datei `welt_<seed>_<kennung>.spielzeiten.csv`. Sie enthält je Einsatz eine Zeile mit Spieltag, Art, Tiefe, Dauer und Ausgang, `abgelehnt`, wenn die Welt den Ausgang nicht annimmt, sowie eine Weltzeile mit Einsatzzahlen, Verteidigungserfolgsquote, Strategiezeit und aktiver Gesamtzeit.
- Je besuchtem Strategietag steht dazu eine Zeile `tag` mit der Basiszeit des Tags in `strategie_s`, dem Spieltag und der Tagesart: `sturm_oder_durchbruch` für den Tag, an dem der Spieler erstmals auf einen neuen Sturm oder Durchbruch reagieren kann, sonst `gewoehnlich`. Ein schon offener Durchbruch allein macht einen Tag nicht dazu. Alle Handlungen und Neustarts eines Tags zählen in eine Zeile, Pausen zählen nicht, Tage ohne Besuch der Basis fehlen. Zusammen ergeben die Tageszeilen die Strategiezeit der Weltzeile.
- Im Kopfmodus, etwa mit `godot --headless --path . --quit-after 300`, startet die Hauptszene jedes Mal eine neue Welt und sichert sie in `user://kopfmodus.spielstand`.

### Höllenkarte und Spielzeiten

Am Thron öffnet **Höllenkarte (M)** die Übersicht. Im Hölleneinsatz öffnet **M** die Umgebung des Helden neben der kleinen Karte. Norden ist oben. Ziehe mit der linken Maustaste oder nutze die Pfeiltasten. Mausrad oder **Tab** wechseln zwischen Übersicht und Nahansicht mit ausgeschriebenen Funden. **M** oder **Esc** schließt die Karte. Der Kampf ruht, die Aufmerksamkeit bleibt stehen. Die Kartenzeit zählt zur Einsatzdauer, eine normale Pause oder Zeit im Hintergrund bleibt außen vor.

Die Karte zeigt Eingang, Pforte und Abstieg, soweit vorhanden. Der goldene Rahmen mit „Held“ markiert den aktuellen Raum. Geräumte Räume bleiben erkennbar, bei gesehenen stehen die verfügbaren Funde. Am Thron wählst du den Einstieg weiter mit den Knöpfen für Eingang und Pforte.

Die neuen Spalten folgen auf `tagesart`. Leere Felder bedeuten, dass der Wert entfällt oder unbekannt ist. Eine gemessene Null steht als Zahl in der CSV.

| Spalten | Bedeutung |
|---|---|
| `stockwerk`, `abstiege`, `geraeumt` | Stockwerk beim Einstieg in die Hölle, Zahl der Abstiege und der in diesem Einsatz neu geräumten Räume |
| `energie`, `erz`, `befreite` | Am Thron angekommen, nach Abzug der Verluste. Die Verteidigung bringt nur Energie. |
| `ritual_s`, `augenhoehe`, `raeumzeit_s` | Sekunden vom Ritualbeginn bis zur Rückkehr oder zum Tod, Augenhöhe des Helden und mittlere Kampfzeit je geräumtem Raum. Beide Zeiten laufen in Spielsekunden ohne Karte. |
| `verstaerkungen_raum`, `aufmerksamkeit_ritual`, `verstaerkungen_ritual` | Verstärkungen in Raumkämpfen, Aufmerksamkeit bei Ritualbeginn und Verstärkungen während des Rituals. Eine Verstärkung zählt als ein Trupp. Die regulären Ritualwellen zählen dabei nicht mit. |
| `gegner_max`, `funde_zurueck` | Höchstzahl gleichzeitig lebender Gegner und Summe der beim Abstieg zurückgelassenen Räume mit gesehenen Funden, jeder Raum einmal. Ohne Abstieg leer. |
| `waechter_kaempfe`, `waechter_siege` | Begonnene und gewonnene Kämpfe am Abstieg |
| `todesursache`, `aufmerksamkeit_tod`, `tod_im_ritual` | Gegnerart des letzten Treffers, Aufmerksamkeit beim Tod und Tod im Ritual (1 für ja, 0 für nein) |

Bei einem Abbruch bleiben die bisherigen Angaben einschließlich der gesicherten Dauer erhalten. Hinzu kommen nur Spieltag, bei einem Hölleneinsatz das Einstiegsstockwerk, Augenhöhe und `abbruch` als Ursache.

**Zwei Wege aus demselben Spielstand vergleichen**

1. Nach dem Wächtersieg mit gesicherter Beute am Thron das Spiel schließen. Im Godot-Datenordner `welt.spielstand` unter eigenem Namen in einen Sicherungsordner kopieren. Den Spieltag für die Verzweigung notieren.
2. Den ersten Weg spielen, am Thron schließen und die passende `spielzeiten\welt_<seed>_<kennung>.spielzeiten.csv` als `bleiben.csv` sichern.
3. Bei geschlossenem Spiel die gesicherte Ausgangsdatei als `welt.spielstand` zurückkopieren. Den zweiten Weg mit sofortigem Abstieg spielen, wieder am Thron schließen und die CSV als `absteigen.csv` sichern.
4. Beide Wege verwenden denselben Seed und dieselbe Kennung. Jeder Einsatz und schon das Laden überschreiben deshalb dieselbe CSV. Die Einsätze vor der Verzweigung anhand von `spieltag` nur einmal zählen.

Besiegt der Held in der Welt keinen Wächter, kommt der Ausgangsstand aus der Stockwerk-Probe (unten):

1. Die Probe mit `--stockwerk 2 --spielen` starten, den Wächter besiegen, die Beute heimbringen und das Spiel am Thron schließen. Die Probe danach nicht erneut aufrufen, denn jeder Aufruf ersetzt ihren Stand.
2. `stockwerk_probe.spielstand` in den Sicherungsordner kopieren und den Spieltag notieren. Den regulären `welt.spielstand` und, falls vorhanden, `welt.spielstand.neu` dorthin verschieben.
3. Die Kopie der Probe als `welt.spielstand` in den Datenordner legen und das Spiel normal mit `godot --path .` starten. Beide Wege wie oben ab Schritt 2 spielen. Ausgangsdatei ist beide Male die Kopie der Probe, die CSV heißt `spielzeiten\welt_4104_<kennung>.spielzeiten.csv`.
4. Nach dem zweiten Weg bei geschlossenem Spiel den `welt.spielstand` der Probe löschen und die regulären Dateien zurücklegen.

### Stockwerk-Probe (T104)

Der erste Aufruf legt eine Welt in Stockwerk 3 auf Augenhöhe 3 an. Der zweite startet die Hauptszene in Stockwerk 3 mit einem Helden für Stockwerk 2.

```bash
godot --headless --path . --script res://werkzeuge/stockwerk_probe.gd -- --stockwerk 3
godot --path . --script res://werkzeuge/stockwerk_probe.gd -- --stockwerk 3 --augenhoehe 2 --spielen
```

- `--stockwerk` und optional `--augenhoehe` wählen ganze Stockwerke von 1 bis 21. Ohne zweite Angabe gilt das Einstiegsstockwerk. Ungültige Argumente beenden die Probe mit Code 2.
- Der Held erhält die nächstgelegene ganze Stufe, gleichmäßig verteilte Punkte und vier gewöhnliche Gegenstände der Zielgüte. Die tatsächliche Augenhöhe kann deshalb leicht abweichen und gilt für den Rückhalt bereits als abgerechnet. Er hat keine Energie und alle Talentpunkte sind frei. Die Front beginnt an Tag 1, die Wächter vor dem Einstieg gelten als besiegt.
- Jeder Aufruf ersetzt `user://stockwerk_probe.spielstand` mit festem Seed 4104. `--spielen` lädt diesen neuen Stand sofort. Weltberichte liegen unter `user://spielzeiten_stockwerk_probe/`. Der reguläre Stand und seine Spielzeiten bleiben getrennt.

## Kampf-Probe (Schritt 1a)

Starten mit `godot --path . res://kampf_probe/kampf_probe.tscn`, im Editor die Szene öffnen und F6 drücken.

| Taste | Aktion |
|---|---|
| WASD oder Pfeiltasten | bewegen |
| Maus | zielen |
| Linke Maustaste | Schlagfolge aus drei Treffern, der dritte trifft breiter und härter |
| Rechte Maustaste halten und loslassen | schwerer Schlag, länger geladen ist er stärker, ab 60 % Ladung unterbricht er auch den Höllengolem |
| E halten | Schild zur Maus richten, mit halbem Tempo bewegen. In den ersten 0,18 Sekunden pariert der Held den ersten abgewehrten Treffer. |
| Linksklick nach einer Parade | innerhalb von 0,65 Sekunden kontern, auch bei gehaltener Deckung. Der Schwertstoß trifft 50 % stärker als der erste leichte Schlag. |
| Q | dämonischer Stoß, wirft Gegner im Umkreis zurück, kostet 40 Glut |
| 1 | Rundumschlag, erst mit dem zweiten Talent der Klinge: ein Hieb im Kreis, trifft alle Gegner im Umkreis der Klinge, kostet 30 Glut, danach 4 Sekunden Abklingzeit |
| 2 | Glutbastion (zweites Talent des Bollwerks). Kostet 30 Glut. Ab dem Auslösen nimmt der Held 5 Sekunden lang halben Schaden und wird nicht zurückgeworfen. Die 12 Sekunden Abklingzeit beginnen ebenfalls beim Auslösen. |
| 3 | Feuerlanze (zweites Talent der Höllenmacht). Kostet 25 Glut. Ein Geschoss fliegt bis zu 18 m weit in Blickrichtung und trifft jeden Gegner auf seiner Linie einmal. Wände, Säulen und geschlossene Tore halten es auf. Danach 2,5 Sekunden Abklingzeit. |
| Leertaste oder Umschalt | ausweichen mit kurzer Unverwundbarkeit, bricht auch das Aufladen und das Ausschwingen eines Schlags ab |
| R | neu starten |
| Esc | beenden, in den Einsätzen Pause |

Der Schild deckt 120° vor dem Helden ab. Bei Hieben und Imp-Sprüngen fängt er 70 % des Schadens und den gesamten Rückstoß ab. Eine Parade verhindert den Schaden ganz, bringt 10 Glut und lässt den Angreifer taumeln. Für die nächste Parade E frühestens 0,5 Sekunden nach dem letzten Paradeversuch erneut drücken. Aus der Deckung kann der Held jederzeit rollen. Das hilft gegen Angriffe von hinten, Bodenschläge und Hexerstrahlen.

Glut ist der Vorrat für Zauber. Der Balken unter dem Leben zeigt sie, in der Hölle der Balken rechts neben den Fähigkeiten. Der Held beginnt mit 100. Jeder Gegner, den die Schlagfolge oder der schwere Schlag trifft, bringt 3 Glut. Solange Gegner im Raum sind, kommen 2 je Sekunde dazu. Reicht die Glut nicht, löst der Stoß nicht aus, und die Anzeige meldet „Zu wenig Glut“. Die Glut gilt ebenso in den Einsätzen.

Attribute machen den Helden stärker (`kampf_probe/held_werte.gd`): Stärke erhöht den Schlagschaden, Zähigkeit das Leben und Macht den Zauberschaden um je 2 % des durch Stufen erhöhten Grundwerts pro Punkt. Macht gibt außerdem 10 Glut je Punkt. Bollwerk 1 erhöht das Leben um 25 %. Geräumte Räume und Wellen der Kampf-Probe und Verteidigung heilen 15 % des maximalen Lebens, mit Bollwerk 3 insgesamt 25 %. In der Kampf-Probe und in einem Einsatz, der als eigene Szene startet, gilt der Probestand `probe_attribute` in `kampf_werte.gd`, etwa `{"staerke": 2, "macht": 1}`. Als Vorgabe ist er leer. Ein Einsatz aus der Basis spielt mit den Attributen des Helden der Welt. Nennt der Stand ein Attribut ohne Wirkung, beginnt der Kampf nicht und nennt den Grund.

Talente ändern weitere Kampfwerte. Es gibt drei Zweige mit je fünf Talenten: Klinge, Bollwerk und Höllenmacht. Der Held wählt je Zweig das nächste Talent für einen Talentpunkt. Im Spiel bringen die Heldenstufen 2, 5, 8 und jede weitere dritte einen Talentpunkt (`held_talentpunkt_erste_stufe` und `held_talentpunkt_abstand` in `sim/sim_werte.gd`). Namen, Beschreibungen und Zahlen stehen in `kampf_werte.gd` im Abschnitt „Heldenausbau“. Der Probestand `probe_talente` nennt die Zahl der gewählten Talente je Zweig, etwa `{"klinge": 2, "hoellenmacht": 4}`. Er gilt wie `probe_attribute` und ist als Vorgabe leer. Nennt er einen unbekannten Zweig oder mehr Talente, als der Zweig hat, beginnt der Kampf nicht und nennt den Grund.

Das zweite Talent jedes Zweigs schaltet eine Fähigkeit frei: bei der Klinge den Rundumschlag, beim Bollwerk die Glutbastion, bei der Höllenmacht die Feuerlanze. Zum Ausprobieren reicht der Probestand `{"klinge": 2}`, `{"bollwerk": 2}` oder `{"hoellenmacht": 2}`. Jede Fähigkeit hat eine eigene Taste, kostet Glut und braucht nach dem Auslösen ihre Abklingzeit. Unter den Balken, in der Hölle dazwischen, zeigt die Anzeige jede freigeschaltete Fähigkeit mit Taste, Kosten und Bereitschaft. Ohne das Talent, ohne genug Glut oder in der Abklingzeit bewirkt die Taste nichts. Der Schaden des Rundumschlags wächst mit der Stärke, der Schaden der Feuerlanze mit der Macht. Solange die Glutbastion wirkt, umgibt den Helden eine helle Hülle, die in der letzten Sekunde blinkt. Das Geschoss der Feuerlanze verschwindet beim Wechsel des Raums. Die Werte stehen in `kampf_werte.gd` unter `rundumschlag_…`, `glutbastion_…` und `feuerlanze_…`, die Tasten in `KampfProbe.TASTEN_FAEHIGKEITEN`.

Gegner:
- **Imp** (rot) ist schnell und schwach. Vor dem Sprung geht er in die Hocke, seine Glutrisse leuchten auf und eine rote Linie am Boden zeigt die Sprungrichtung.
- **Höllengolems** sind langsam und zäh. Im Code, in den Werten und in Dateinamen heißen sie weiter `brecher`. Vor dem Bodenschlag breiten sich glühende Risse aus. Der feste Außenrand zeigt die Reichweite. Beim Aufprall bricht er in Stein und Staub auseinander.
- **Hexer** (Glutkrone): hält wenig aus, hält Abstand und zaubert aus der Ferne. Kommt der Held näher als `hexer_fluchtabstand`, weicht er zurück. Während der Wirkzeit wächst eine goldene Linie mit rotem Saum am Boden zum Helden hin. An der linken Hand sammelt sich eine Feuerkugel, die Funken anzieht und den Arm beleuchtet. Aus seiner Richtung hört man eine von drei Beschwörungen. Der Sog wird stärker und fällt kurz vor der Entladung ab. Am Ende der Wirkzeit trifft ein Feuerstrahl den Helden oder die Deckung. Ein Lichtball zeigt den Treffer am Helden, ein blasser Ring mit Funken den Abprall. Bei Deckung hört man Stein splittern, beim Ausweichen nur die Entladung. Bricht der Zauber ab, zerfällt die Kugel hörbar zu Dunst. Jeder Treffer am Hexer bricht den Zauber ab, dann beginnt er von vorn. Wände und Säulen halten den Zauber auf, Ausweichen im Augenblick des Treffers schützt. Er beginnt den Zauber nur, wenn er den Helden sieht. Sonst sucht er einen Platz mit freier Sicht. In der Probe steigt die Zahl der Hexer pro Welle standardmäßig alle drei Wellen um eins. Mit `hexer_jede_welle` auf 0 bleiben sie aus. Die Werte stehen unter `hexer_…`.
- Aus der Nähe schlagen alle normale Hiebe, ohne Marke am Boden, der Hexer nur, wenn der Held ihn erreicht. Die Schläge des Helden reichen weiter als jeder Hieb.
- Imp, Höllengolem und Hexer laufen um einzelne Säulen und Säulenreihen. Bei der Wegwahl zählen ihr Körperradius und `saeulen_abstand`. Der Imp beginnt seinen geraden Ansturm erst bei freier Bahn bis zum Helden. Ein Hindernis dahinter verhindert den Ansturm nicht.
- Laufende Gegner planen ihren Weg dreimal pro Spielsekunde. An Säulen lassen kleinere Gegner den Höllengolems mehr Platz. Ist der Durchgang besetzt, weicht der Gegner seitlich oder schräg zurück aus. Bei freier Bahn läuft er danach am Nachbarn vorbei. Er prüft jeden Schritt auf Kollisionen.

Alle Spielwerte stehen in `kampf_probe/kampf_werte.gd`, mit Kommentar und Einheit. Nach einer Änderung die Probe neu starten.

Die Probe nutzt fünf Geräusche von Kenney in `assets/geraeusche/`. Der Imp faucht bei jedem Nahkampfhieb kurz vor dem Treffermoment (`imp/fauchen.wav`). Nur bei einem Treffer kommt der Aufprall am Helden dazu. Wird der Imp getroffen, bleibt er bis zum tödlichen Treffer stumm. Dann erklingt die Raubkatze (`imp/raubkatze.wav`).

Beim Hexer steigt hinter drei wechselnden Rufen derselbe metallische Seelensog an. Ein Treffer während der Beschwörung unterbricht den Ruf mit dem fallenden Metallton des Seelenbruchs. Gelingt der Zauber, entlädt sich der Strahl nach einer kurzen Pause mit einem Riss und einem tiefen Feuerstoß. Trifft der Strahl den Helden, erklingt der Stahlpanzer. An einer Wand oder Säule hört man den Felsbruch. Die Rufe (`seelensog1.wav` bis `seelensog3.wav`), die Entladung (`feuerstrahl_mirelo.wav`), der Einschlag (`stahlpanzer.wav`), der Abprall (`felsbruch.wav`) und der Abbruch (`seelenbruch.wav`) liegen unter `glutkrone/`, der Nahkampfhieb (`glutklaue.wav`), der Aufschrei (`aufschrei.wav`) und die Seelenklage (`seelenklage.wav`) unter `hexer/`. Der Aufschrei erklingt nur, wenn der Hexer außerhalb einer Beschwörung getroffen wird und überlebt. Stirbt er, hört man die Seelenklage, während einer Beschwörung zusammen mit dem Seelenbruch. Die Glutklaue erklingt bei jedem Hieb. Nur bei einem Treffer hört man zusätzlich den Aufprall am Helden. In der lokalen Aufnahme `assets/geraeusche/zauber_auswahl/seelensog_hoerprobe.wav` hört man alle drei Beschwörungen mit Entladung und dem früheren schweren Trefferklang. Quellen und Lizenzen stehen in [QUELLEN.md](assets/QUELLEN.md). Die Dateien liegen nicht im Git. Fehlt eine Datei, meldet die Probe den Pfad aus `geraeusch_dateien` und spielt einen erzeugten Platzhalter. Ein leerer Pfad behält den Platzhalter ohne Fehlermeldung.

Ebenso erwartet die Probe für Held, Imp, Höllengolem und Hexer je eine Figur mit Animationen. Fehlt eine, meldet die Probe den Pfad, und diese Figur bleibt aus Grundformen (Abschnitt „Figuren in der Kampf-Probe“ unten). Boden, Wände und Säulen der Arena kommen aus einem Bausatz. Fehlt er, meldet die Probe je Teil den Pfad, und das Teil bleibt Grundform (Abschnitt „Raum der Kampf-Probe aus dem Bausatz“ unten).

Nach jeder Spielsitzung zwei, drei Sätze in `docs/notizen-kampf-probe.md`.

## Zahlenmodell (Schritt 1b)

Die Weltsimulation in `sim/` spielt viele Welten ohne Grafik durch und prüft die Zielwerte aus dem Umsetzungsplan:

```text
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --seed 1
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --front "wie_heute,faul,kontert"
godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --vergleich --front "wie_heute,faul,kontert"
godot --headless --path . --script res://sim/lauf.gd -- --welten 200 --profile mittel --stufen 0 --setze "grunddruck=90"
```

- `--front` wählt eine oder mehrere Varianten der Frontbefehle. Die Strategie für die Einsätze des Helden bleibt unabhängig davon.
  - `wie_heute` (Standard) produziert reihum, weist Trupps nach Prognose zu und verlegt sie von der sichersten zur knappsten Linie. Er baut an der knappsten aktiven Linie, an der er die nächste Stufe bezahlen und starten kann.
  - `faul` produziert reihum für die aktive eigene Linie, schickt Reserven dorthin und baut dort die Mauer aus. Er verlegt keine Trupps und bittet die Kirche nicht um Hilfe.
  - `kontert` baut die Gegenart zur sichtbaren Leitrolle. Bei Erzmangel läuft die automatische Folge. Unter den Orten mit Sturmgefahr hat die kürzeste Haltedauer bei sofortigem Sturm Vorrang, sonst gilt die normale Zuweisung. Je gefährdetem Ort schickt er einen passenden Trupp, wenn bis zum geschätzten Falltag noch keiner anreist, zuerst zum Ort mit der kürzesten Haltedauer. Trupps an gefährdeten Orten bleiben dort. Er baut auch an Linie 2, wenn der Bau vorne zu spät käme oder dort kein Bau möglich ist.
- Jede Variante hat eine eigene Tabelle mit Profil, Strategie, Account-Stufe, Dauer, Sieg- und Aufholquote. Die Ziele aus Schritt 1b gelten für `wie_heute`. Auch `--vergleich` trennt die Varianten und rechnet wie bisher mit dem mittleren Profil auf Stufe 0.
- Je Welt schreibt der Lauf eine Zeile mit der Variante in der Spalte `front` nach `sim/ergebnisse/lauf.csv`: Komma als Trennzeichen, Punkt als Dezimalzeichen, erste Zeile mit Spaltennamen. Für Excel unter „Daten, Aus Text/CSV“ das Trennzeichen Komma wählen.
- Alle Startwerte stehen in `sim/sim_werte.gd`. Die Schalter des Laufs stehen am Anfang von `sim/lauf.gd`.
- Die Regeln des Kerns von Teil 4c stehen hinter dem Schalter `kern`. Das Spiel schaltet ihn mit `SimWerte.fuer_spiel()` ein, die Simulation rechnet ohne ihn. Der Bot kennt diese Regeln nicht: `--setze kern=true` läuft nur mit `--strategien untaetig` und ohne `--vergleich`, sonst endet der Aufruf mit Code 2.
- `--ohne reisezeit` lässt Trupps sofort ankommen. `--setze bot_verlegt=false` schaltet das Verlegen vorhandener Trupps ab. Zusammen mit der Referenz nach T54 bilden beide Schalter die Referenz vor T54 einschließlich der früheren Abrechnung am Thron.
- `--ohne konter` setzt die Faktoren der Rollen auf 1. `--ohne sicht` gibt Frontbefehlen und Prognose die genauen Werte. Die Referenz nach T54 ist `--ohne "befestigungen,konter,sicht,siedlungen,gefangene,geister,gesinnung,belagerung,magie,flieger,legenden" --setze "reiter_tempo=1,reiter_erz=0"`.
- Jede Referenz vor T71 braucht zusätzlich die alten Startwerte: `--setze "grunddruck=85,portal_druck=25,fuerst_budget_fest=0.5,taten_fuer_sieg=11,kraft_tod=0.020629638664440675,reserve_je_punkt=12,reserve_untergrenze=4"`.
- `--ohne befestigungen` stellt die Befestigung mit Verfall und Bot-Regel aus T56 wieder her. Mit `--setze "mauer_kosten=10/15/20,brecher_schaden=0.1"` lassen sich die drei Erzpreise und der Schaden pro Druckpunkt der Höllengolems variieren.
- `erz_ertrag` enthält den Ertrag ohne Startvorrat. `erz_bau`, `erz_reparatur`, `erz_reiter`, `erz_werkstatt`, `erz_katapulte`, `erz_magier`, `erz_priester` und `erz_greifenreiter` zählen Bau, Reparatur, Werkstatt und die Aufpreise der Trupps beim Produktionsstart. `erz_rest` enthält den Restbestand.
- Ohne `legenden` gilt der Stand von T93. `legendenfunde` zählt alle Befreiungen einschließlich erneuter Funde. `schutzeinsaetze` zählt jeden beim Öffnen geschützten Durchbruch einmal. `geister` steuert nur die Offiziere.
- Ohne `flieger,legenden` gilt der Stand von T92. `greifenreiter_fertig` zählt fertige Trupps, `flugschaden` die zusätzliche verlorene Stärke. `vorwarnungen` zählt die erste verfügbare Warnung je Abschnitt und Schub. `vorlauf_tage` ist die Summe ihrer Vorlaufzeiten.
- Ohne `magie,flieger,legenden` gilt der Stand von T91. Die CSV zählt fertige Magier und Priester, geheilte und beschworene Stärke sowie durch Reiter unterbundene Beschwörungen über alle Tage und Abschnitte.
- Je Kirchensiedlung nennt `gewinntag_*` den ersten Gewinntag (0 für nie gewonnen) und `rueckhalt_*` den dafür tatsächlich gezahlten Rückhalt. `versorgung_kirchendorf` summiert die Versorgung aus dem Kirchendorf über die gesamte Welt.
- Ergebnisse und Erklärung stehen in `docs/ergebnisse-zahlenmodell.md`.

## Strategie-Teil der Basis

Starten mit `godot --path . res://spiel/strategie.tscn`. Der Bildschirm führt eine Welt der Weltsimulation ohne Bot, mit zufälligem Seed, der oben im Bild steht.

- Auf der Frontkarte steht jede Spalte für einen Abschnitt. A2L1 bedeutet Abschnitt 2, Linie 1. Türkis sind eigene Trupps, Gold ist die Kirche und Rot sind Dämonen. Die Zahlen an den Truppen zeigen ihre Stärke, die Zahlen auf den Wegen die Wegtage. Oben links steht, wie viele Menschen die Dämonen gefangen halten.
- `godot --path . res://spiel/marken_probe.tscn` zeigt alle 24 Bildmarken in Spielgröße. Neben „Heldenbogen“ wechselt „Lage 1 → Lage 2“ von Höllengolems, Imps und Hexern zu Belagerungsdämonen, Beschwörern und Flugdämonen. Jeder Wechsel setzt die Probe zurück. Dorf und Kirchendorf tragen dasselbe Bild und lassen sich einzeln anklicken. Leere Pfade in `spiel/strategie_werte.gd` ergeben Grundformen. Fehlt ein Bild, erscheint zusätzlich sein Pfad oben in der Meldung.
- Die Karte zeigt vor jeder Linie, auch vor denen der Kirche, die häufigste Art der Dämonen und die auf zehn gerundete Größe des Heers. Das genaue Heer sieht der Held am Durchbruch im Verteidigungseinsatz. Bogenschützen kontern Höllengolems, Soldaten kontern Imps und Reiter kontern Hexer. Die Prognose nennt die aktive Linie und schätzt ihre Haltedauer aus sichtbaren Kräften. Die kürzere Zahl rechnet einen sofortigen Sturm des sichtbaren Heers samt seinem Durchbruch ein. Künftige Schübe, neue Portale und neue Durchbrüche ohne Sturm bleiben außen vor.
- Klicke für einen Trupp auf seine Marke, für alle auf den Ortsnamen. Ein weiterer Klick am selben Ort oder die Liste rechts ändert die Auswahl. Klicke auf den Zielort, prüfe den markierten Weg und die Ankunft je Tempo und bestätige mit „Ziehen“. Der Befehl kostet keine Spielzeit. Drei Wegtage dauern für Soldaten drei Tage, für Reiter zwei.
- Greifenreiter fliegen mit Tempo 3 in Luftlinie. Die gestrichelte Strecke und die Ankunft stehen auch bei einem gemeinsamen Zug getrennt vom Bodenweg in der Vorschau. Fällt ein eigenes Flugziel, kehren die Greifenreiter zum Startort zurück. Ist auch er verloren, fliegen sie zur Basis.
- Wähle zur Aufklärung einen Greifenreiter und dann den Aufmarsch oder den Portalort eines Abschnitts. Der Portalort ist auch bei null offenen Portalen wählbar. Erst ab Ankunft zeigt die Karte die Zahl offener Portale. Sobald die Vorwarnung verfügbar ist, stehen rechts unter „Aufklärung“ Tag, Leitrolle und Grunddruck des nächsten Schubs. Am Aufmarsch erfährst du dort die genaue Stärke und die Anteile aller Dämonenarten.
- Ziehe den letzten Greifenreiter von einem Ziel ab, um nur dort die Aufklärung zu beenden. Nach einem Linienfall bleibt die Marke am alten Aufmarsch wählbar. Schicke sie zur gefallenen Linie, um das vorgerückte Heer wieder genau zu sehen.
- Pfeile zeigen die Marschrichtung. Kehrt ein Trupp um, weil ein Ort auf seinem Weg fällt, steht seine Marke bis zur Ankunft oben rechts an seinem Halt. Der Tooltip nennt Restzeit und Ankunft. Rechts stehen Fortschritt, Ziel, Restzeit und Ankunftstag. Unterwegs nimmt ein Trupp keine Befehle an. Erst am Ankunftstag zählt er in der Schlacht und für die Prognose.
- Offiziere: Die Krone mit Nummer ist ein befreiter Offizier. Am Thron dürfen mehrere warten, ohne Wirkung. Warten mehr als drei, zeigt der Thron eine gemeinsame Marke, wählbar bleiben sie unter „Geister“. An einer gehaltenen Linie führt er den Ort, sein Bonus auf eigene Trupps beträgt 20 % aus Stockwerk 1 und steigt je weiterem Fundstockwerk um 2 Prozentpunkte. Je Linie führt höchstens einer, das Ziel ist ab dem Abmarsch für ihn reserviert. Klicke auf seine Krone, dann auf das Ziel, und bestätige mit „Ziehen“. Er zieht mit Tempo 2 und nimmt unterwegs keine Befehle an. Ein besetztes oder reserviertes Ziel lehnt die Welt mit Meldung ab. Fällt seine Linie, liegt er wieder in Ketten, auch nach einem gewonnenen Endkampf. Seine Marke verschwindet, und der Kampfbericht nennt ihn. Bei erneuter Befreiung behält er seine Nummer.
- Das geflügelte Schwert mit Namen zeigt Alvar, den befreiten Kameraden. Er wartet am Thron auf seinen Befehl und zieht wie ein Offizier mit Tempo 2. Klicke auf seine Marke, dann auf das Ziel und bestätige mit „Ziehen“. An einer gehaltenen Linie kämpft er ohne Platz und Verschleiß mit Stärke 8 aus Stockwerk 1 und zusätzlich 0,8 je weiterem Fundstockwerk, auch neben einem Offizier. Steht er beim Öffnen eines Durchbruchs dort, entfallen an den ersten zwei Schadenstagen Zusatzverlust und Verschleppung. Fällt seine Linie, liegt er wieder in Ketten und der Kampfbericht nennt ihn.
- Geister: Rechts unter „Geister“ stehen alle befreiten Offiziere und Kameraden mit ihrem Ort, ihrem Reiseziel samt Ankunft oder „in Ketten“. Ein Klick wählt einen freien Geist zum Verlegen.
- Das Erz der Basis bezahlt Befestigungen, Reparaturen, die Werkstatt und Aufpreise für Trupps. Die eigene Energie des Helden bezahlt seine Stufen. Beide bringt der Held aus der Hölle mit.
- Ortstafel: Ein Klick auf eine gehaltene Linie füllt die Tafel unter der Karte (`spiel/ortstafel.gd`), ein goldener Rahmen markiert die Linie. Zu Beginn zeigt sie die aktive eigene Linie. Fällt die gezeigte Linie, folgt die Tafel zur nächsten. Sie nennt die Mauer mit Stufe, Zustand, Verteidigung, Bau und Kosten der nächsten Stufe, die Besatzung der Plätze, die Trupps ohne Platz, das Heer davor nach der Sicht, den Offizier, der die Linie führt oder zu ihr zieht, mit der Stärke der Trupps ohne und mit ihm, den Kameraden, der dort steht oder hinzieht, mit Stärke und Fähigkeit, und je Haltung die Prognose. Prognose und Zusatzverlust rechnen mit Offizier und Kamerad, die dort stehen.
- „Mauer bauen“ startet an der gezeigten Linie die nächste Stufe, auch an Linie 2 im Voraus und bei der Kirche. Jede Stufe dauert zwei Tage und kostet beim Start 10, 15 oder 20 Erz. Bis zur Fertigstellung gilt die bisherige Stufe. Die Mauer liefert bei vollem Zustand 20, 35 oder 50 Verteidigungspunkte. Ihre 2, 4 oder 6 Plätze besetzen zuerst Bogenschützen, dann Soldaten. Sie zählen dort 1,5-fach. Der Schalter „Reparatur“ stellt die Reparatur dieser Linie ab und an.
- „Geschützstellung bauen“ startet unabhängig von der Mauer einen Bau mit denselben Kosten und Bauzeiten. Die Stellung hat je nach Stufe 1, 2 oder 3 Plätze für Katapulte. Nur auf der Stellung an der aktiven Linie verteidigen sie und beschießen vor der Sturmwahl den Aufmarsch. In Reserve helfen sie am Durchbruch nicht.
- „Turm bauen“ hat dieselben Kosten und Bauzeiten wie die Mauer. Auf seine 1, 2 oder 3 Plätze dürfen Greifenreiter, Bogenschützen und Magier. Nur auf dem Turm landen Greifenreiter. Bogenschützen und Magier zählen dort 1,5-fach und sind vor dem zusätzlichen Verschleiß durch Flugdämonen geschützt.
- Klicke zuerst auf den gewünschten Platz, dann auf den Trupp ohne Platz. Zwischen Mauer und Turm kannst du auch zwei besetzte Plätze tauschen oder einen Trupp auf einen freien Platz versetzen. Auf die Geschützstellung dürfen nur Katapulte.
- Haltung: „Feld“ oder „Reserve“ gilt für die Trupps ohne Platz. Im Feld verteidigen sie täglich und tragen Verschleiß. Die Reserve kämpft ohne Verschleiß nur an einem Durchbruch, bei dessen Beginn sie bereitsteht. Neben jedem Knopf steht, wie lange die Linie mit dieser Haltung hält und wie viele Linienpunkte ein Durchbruchstag zusätzlich kostet: am offenen Durchbruch für diesen, sonst für den nächsten. Die Trupps, die am offenen Durchbruch kämpfen, sind golden markiert. Ein später Wechsel in die Reserve mindert ihn nicht, ein Wechsel ins Feld beendet die Minderung. Ohne stehende Mauer gilt die Feldwirkung.
- Höllengolems und besonders Belagerungsdämonen beschädigen die Befestigungen. „Reparatur“ gilt für den ganzen Ort. Je volle 5 fehlende Punkte kostet die Reparatur 1 Erz, zuerst für die Mauer, dann für die Geschützstellung und zuletzt für den Turm. Ein Ausbau erhält den Zustand. Bei Zerstörung oder Linienfall gehen Gebäude und laufender Bau verloren.
- Der Kampfbericht zeigt den tatsächlichen Abzug durch Beschuss auch bei einem anschließenden Sturm. Für jede beschädigte Befestigung nennt er den Zustandsverlust vor der Reparatur und die beteiligten Dämonenarten. Er nennt auch Turmverluste, sichtbaren Zusatzverschleiß durch Flugdämonen und bereits erhaltene Vorwarnungen. Diese Meldungen behalten den Stand des Ereignistags.
- Beschwörer rufen für den Tageskampf Imps herbei. Sobald du die Gefahr erkennst, zeigen Karte und Ortstafel das Gegenmittel. Stelle an der aktiven Linie einen Reitertrupp ins Feld. In Reserve verhindert er die Beschwörung nicht. Waren die Beschwörer an einem Tag erkennbar, weil sie führten oder das Heer genau sichtbar war, nennt der Bericht für diese Linie, ob die Beschwörung gelang oder die Reiter sie unterbanden. Sonst meldet er nichts dazu. Die Stärke der Imps steht nur dabei, wenn das Heer an diesem Tag genau sichtbar war. Spätere Aufklärung ändert frühere Meldungen nicht.
- Wird der Weg vor einem Trupp gesperrt, hält er am letzten gehaltenen Ort davor. Liegt der Halt hinter ihm, braucht er die Zeit für den Rückweg. Ist der Startort gefallen, geht er weiter zur nächsten Linie.
- Klicke auf eine Siedlung für Besitz, Gesinnung, Gewinnschwelle, Tagesertrag und Truppenarten. Dorf, Stadt und Gestüt gehören dir von Anfang an. In Abschnitt 2 kannst du Kirchendorf und Kloster gewinnen, in Abschnitt 3 Magierschule und Greifenhorst. Beide Dörfer tragen dieselbe Marke und sind einzeln wählbar.
- Eigene Trupps an der aktiven Linie und zusätzlich Gerettete bei erfolgreicher Verteidigung heben die Gesinnung aller verbliebenen Siedlungen im Abschnitt. Jeder neue Durchbruch senkt sie. Ab 50 gewinnst du die Orte. Der Kampfbericht nennt den einmalig gezahlten Rückhalt je Gewinn und bei Durchbruch oder zusätzlicher Rettung die Ursachen und die Tagesbilanz.
- Unter 50 bleibt der Besitz erhalten. Der Ertrag sinkt mit der Gesinnung und bei Misstrauen der Kirche. Bei voller Gesinnung und ohne Kürzung liefern die Dörfer je 4 Versorgung pro Tag und die Stadt 8. Alle drei stellen Soldaten und Bogenschützen auf. Das Gestüt liefert Reiter, das Kloster Priester, die Magierschule Magier und der Greifenhorst Greifenreiter.
- Wähle für die Produktion Art, Sammelpunkt und Herkunft. Als Sammelpunkt dienen die aktive eigene Linie, eine andere Linie oder die Basis. „Automatisch“ zeigt die passende Herkunft mit dem kürzesten Weg dorthin. Bei einer festen Art kannst du die Herkunft selbst festlegen. „Reihum“ wählt vor jedem Start automatisch und überspringt gesperrte oder zu teure Arten.
- Kaufe in der Basis einmalig die Werkstatt für 10 Erz. Ein Katapult kostet 40 Versorgung und 5 Erz und braucht drei Produktionstage. Von der Basis nach A1L1 dauert der Marsch sechs Tage. Fällt die eigene Stadt, gehen die Werkstatt und laufende Katapultaufträge ohne Erstattung verloren.
- Magier und Priester kosten je 40 Versorgung und 5 Erz. Die Produktion zeigt, was zur Freigabe fehlt. Magier ziehen mit Tempo 2 und kontern Höllengolems. Beim Rückzug an die nächste Linie verlieren sie die Hälfte ihrer Stärke. Nach einem gewonnenen Endkampf bleiben sie vor Ort.
- Alle Priester an einem Ort heilen nach dem täglichen Verschleiß zusammen bis zu 1 Stärke, höchstens bis zur regulären Truppstärke. Die Ortstafel zeigt die aktuelle Stärke jedes Trupps. Im Kampfbericht stehen die tatsächliche Heilung und der Rückzugsverlust der Magier je Ort und Tag.
- Die Wahl gilt ab dem nächsten Start und wiederholt sich. Laufende Aufträge behalten ihre Herkunft und ihr Ziel. Nach drei Produktionstagen zieht der Trupp von selbst zum Sammelpunkt. Greifenreiter kosten 40 Versorgung und 5 Erz. Ohne festes Ziel warten sie am Greifenhorst. Die Reisezeit hängt von Herkunft, Weg und Tempo ab.
- Fällt eine Linie, nennt der Kampfbericht die endgültig verlorenen Siedlungen. Dortige Aufträge brechen ohne Erstattung ab. Bei fester Herkunft pausiert die Wiederholung. Geht auch der Sammelpunkt verloren, setzt „Automatisch zur aktiven Linie“ beide Orte neu. Ein gewonnener Endkampf stellt nur die Linie wieder her. Gewonnene Siedlungen hinter gehaltenen Linien der Kirche liefern und produzieren weiter.
- Reiter sind doppelt so schnell und kosten beim Start zusätzlich Erz. Reiter ohne genug Erz oder ein verlorener Sammelpunkt lehnt die Welt als neue Wahl ab, ihre Meldung steht im Bild, und die letzte Wahl bleibt. Sind schon gewählte Reiter zu teuer und ist der Sammelpunkt verloren, lässt sich trotzdem jedes von beiden einzeln ändern. Das Bild nennt Vorräte, Kosten, Wahl, nächste Art, den Grund einer Pause und die laufende Produktion mit Herkunft, Sammelpunkt und Resttagen.
- Fällt der Sammelpunkt während des Baus, wartet der fertige Trupp an seinem Herkunftsort. Er steht unter der Reserve und lässt sich von dort wie auf der Karte verlegen.
- Der Kampfbericht nennt mit Tag und Linie, was beim letzten Tageswechsel geschehen ist: Sturm mit seinem Druck, Durchbruch, Linienfall, zerstörte Mauer, Offiziere und Kameraden, die wieder in Ketten liegen, den Schutz eines Kameraden am Durchbruch, Konter und je Linie und Tag die Verschleppten, auch wenn am selben Tag Befreite heimkehren. Bei Kontern stehen die eigenen Arten im Vorteil oder Nachteil gegen die Mischung und die Linienpunkte, die die Linie dadurch gegenüber einer ausgewogenen Mischung eingespart oder zusätzlich verloren hat. An einem offenen Durchbruch zählen die Reserve, die dort kämpft, und ihre Wirkung auf den Zusatzverlust mit. Unterschiede unter 0,05 Punkten fehlen. Der nächste Tageswechsel ersetzt den Bericht, ein ruhiger Tag leert ihn. Der Spielstand sichert ihn.
- Spielstände sichern auch Werkstatt, Mauern, Geschützstellungen, Türme, Flüge, Bauaufträge, Besatzung und Reparatureinstellungen. Bei einem älteren Stand meldet das Spiel die Version und wartet auf „Neue Welt“.
- Der Held beginnt ohne Energie mit vier gewöhnlichen Gegenständen der Güte 1. Die erste Stufe kostet 4,6 Energie, jede weitere 5 % mehr. Jede Stufe erhöht die Grundwerte von Leben und Schaden um 4,5 %. Die Augenhöhe schätzt aus Stufe, Attributen und Ausrüstung, für welches Stockwerk der Held stark genug ist. Talente zählen dabei nicht.
- Für jedes Stockwerk Augenhöhe über 1 gewinnt der Held 10 % seiner Grundstärke beim Verteidigen und 3,75 Prozentpunkte Chance am Thron. Bruchteile zählen mit. Die Chance ist auf 95 % begrenzt, danach kostet jeder frühere Thronkampf 15 Prozentpunkte. Nur der Zuwachs über die bisher höchste Augenhöhe kostet Rückhalt der Kirche, 1,875 je Stockwerk. Erneutes Anlegen derselben Ausrüstung kostet so nichts.
- Heldenbogen: Der Knopf oben rechts wechselt zwischen Basis und Heldenbogen (`spiel/heldenbogen.gd`). Er zeigt Heldenstufe, Augenhöhe, eigene Energie, Kosten der nächsten Stufe, freie Attributpunkte und die Attribute Stärke, Zähigkeit und Macht. Dort steigt der Held mit eigener Energie auf und verteilt die Punkte. Je Attribut steht, was der nächste Punkt bewirkt, daneben stehen die Kampfwerte, mit denen der Held in den Einsatz geht: Leben, Schaden und Glut, mit freigeschaltetem Rundumschlag und freigeschalteter Feuerlanze auch deren Schaden. Darunter stehen die drei Zweige der Talente: je Talent, ob es gewählt, wählbar oder gesperrt ist, und was es bewirkt. Darüber stehen die freien Talentpunkte und die Heldenstufe, die den nächsten bringt, solange noch ein Talent offen ist. „Nächstes Talent wählen“ nimmt für einen Talentpunkt das nächste Talent des Zweigs. Dazwischen steht die Ausrüstung mit den vier Plätzen Waffe, Rüstung, Helm und Amulett: je Platz der angelegte Gegenstand und darunter die Gegenstände des Rucksacks für diesen Platz. Jeder Gegenstand zeigt Name, Seltenheit als Farbe, Grundwert und Boni, im Rucksack dazu den Unterschied zum angelegten. „Anlegen“ tauscht ihn mit dem angelegten. Die Boni zählen im Kampf wie verteilte Attributpunkte und stehen in den Kampfwerten.
- Was nicht gilt, etwa Zuweisen ohne Einheit in der Reserve, lehnt die Welt ab. Ihre Meldung steht oben neben Tag und Seed, in Basis und Heldenbogen. Sie bleibt so hoch wie die Kopfzeile, weitere Zeilen wie die Pfade fehlender Bilder zeigt das Mausrad.
- Einsätze spielt der Bildschirm nicht selbst. Er meldet die Wahl über das Signal `einsatz_gewaehlt`, im Spiel startet die Hauptszene dann den Einsatz. Als eigene Szene gestartet zeigt er dafür eine Meldung. Ohne Einsatz entsteht keine Beute.
- Das gemeinsame Theme steht in `spiel/thema.tres`, die Lage der Orte und die Farben der Seiten in `spiel/strategie_werte.gd`.

## Einsatz in der Hölle: Energie und Erz gewinnen (Schritt 3)

Starten mit `godot --path . res://spiel/hoellen_einsatz.tscn`. Der Einsatz führt durch die Stockwerke der Hölle, mit dem Kampf, den Figuren und dem Bausatz der Kampf-Probe. Fehlt ein Bauteil oder eine Figur, meldet er den Pfad und nutzt Grundformen, wie die Kampf-Probe.

- Jedes der 21 Stockwerke hat 12 × 8 Räume. Der Eingang liegt mitten im Süden und bleibt frei. Im Kampf sind die Tore geschlossen. Nach dem Sieg erhält der Held Energie und kann in alle benachbarten Räume gehen. Mit der Rückkehr oder dem Tod bleiben geräumte Räume leer. Erz und Gegenstände gibt es dort nur einmal. Bei einem Abbruch bleiben die Räume wie vor dem Einsatz.
- Gelingt das Rückkehr-Ritual außerhalb des Eingangs, öffnet sich in diesem Raum eine **Pforte** und ersetzt die bisherige. Ihr Raum bleibt frei von Gegnern. Am Thron wählst du beim nächsten Hölleneinsatz zwischen zwei Knöpfen für Eingang und Pforte. Der zweite nennt die Reihe des Ritualraums. Ein Tod oder ein Ritual im Eingang lässt die Pforte unverändert. Ohne Pforte steht nur der Eingang zur Wahl.
- Oben rechts folgt ein Ausschnitt von 3 × 3 Räumen dem Helden. Darunter stehen das Stockwerk und der Weg zum Abstieg in Räumen nach Norden (N), Osten (O) oder Westen (W). Am Nordrand bewacht ein einzelner Glutwächter das Tor zum nächsten Stockwerk. Er hat dessen Stärke und bringt beim ersten Sieg Energie und einen Gegenstand des aktuellen Stockwerks. In Stockwerk 21 gibt es keinen Abstieg.
- Durch das offene Nordtor im Wächterraum steigt der Held ab, auch mehrmals im selben Einsatz. Die Aufmerksamkeit beginnt bei null. Wer zuerst heimkehrt oder nach dem Sieg fällt, findet den Raum später leer und das Tor offen. Der Abstieg schließt die Pforte sofort. Auch bei einem Spielabbruch bleiben das neue Stockwerk, der Wächtersieg und die Freigabe der wartenden Verschleppten erhalten.
- Die Stärke gewöhnlicher Räume schwankt zwischen dem 0,5- und 1,5-Fachen der Grundstärke 6. Bei großen Gefangenengruppen, seltenen oder besseren Gegenständen und in den ursprünglichen Räumen von Offizieren und Alvar beträgt der Faktor mindestens 1. Je Stockwerk wachsen Gegnerleben, Schaden und Energie auf das 1,5-Fache. Erz und Gruppengröße wachsen je Stockwerk um 10 % des Anfangswerts. Licht und Nebel wechseln alle sieben Stockwerke.
- In einem Raum können Erz, Gefangene, ein Gegenstand und Geister in Ketten liegen. Die Chance auf einen Gegenstand beträgt in jeder Reihe 8 %. Seine Güte entspricht dem Stockwerk, auch beim Wächter.
- An der hinteren Wand kniet ein Gefangener in Ketten für die ganze Gruppe. Die Szene aus `hoelle_gefangene_figur` spielt die Atembewegung in Schleife. Bei leerem Pfad bleiben die Grundformen, bei fehlender Datei meldet das Spiel zusätzlich den Pfad. Der Seed bestimmt die Art der Gruppe. In Stockwerk 1 umfasst eine kleine Gruppe 8 % des freien Vorrats zu Einsatzbeginn, eine große 24 %. Im Mittel ist jede vierte Gruppe groß. Erst beim Betreten wird die Zahl gerundet und auf den Rest des Vorrats begrenzt. Solange jemand übrig ist, kommt mindestens ein Mensch mit. Sobald der Raum geräumt ist, geht die Gruppe von selbst mit dem Helden. Eine einmal zugeteilte Gruppe behält ihre Größe. Ohne freien Vorrat werden keine neuen Gruppen angekündigt oder zugeteilt.
- Für das Budget des Fürsten zählen der freie Vorrat, die Gruppen in Räumen und die Verschleppten zusammen. Verschleppte warten unter dem tiefsten erreichten Stockwerk. Erst beim Abstieg zählen sie zum freien Vorrat.
- Rechts vom Ausgang steht der blauweiße Geist eines Offiziers in Ketten. Die Szene aus `hoelle_offizier_figur` spielt `Geisterwacht_loop` bis zur Befreiung. Bei leerem Pfad bleibt die Grundform mit goldenem Reif, bei fehlender Datei meldet das Spiel zusätzlich den Pfad. In jedem Stockwerk liegt ein Offizier in einem festen Raum abseits des direkten Wegs. In einem Einsatz können mehrere heimkehren. Die erste Befreiung bestimmt die Nummer.
- Rechts neben dem Platz des Offiziers steht Alvar in Ketten mit dem leuchtenden Flügelschwert. Die Szene aus `hoelle_legende_figur` spielt `Seelenwacht_loop` bis zur Befreiung. Bei leerem Pfad bleibt die Grundform mit leuchtender Klinge, bei fehlender Datei meldet das Spiel zusätzlich den Pfad. Sein Raum liegt abseits des direkten Wegs in Stockwerk 1 bis 3 und folgt aus dem Weltseed. Fallen Alvar oder Offiziere an der Front, liegen sie in einem der beiden Stockwerke unter dem tiefsten erreichten, spätestens in Stockwerk 21.
- Die Gegner eines Raums stehen schon darin, wenn der Held ihn betritt. Dazu wird die Hölle auf ihn aufmerksam: Die Aufmerksamkeit in der Kopfzeile steigt mit der Zeit im Stockwerk, auch in geräumten Räumen. Solange in einem gewöhnlichen Raum gekämpft wird, erscheint in festem Abstand Verstärkung mit der Stärke der Aufmerksamkeit. Sie kündigt sich am Boden an und bringt keine Beute. Die Uhr beginnt in jedem Kampfraum und beim Start des Rituals neu. Im Ritual kommt die Verstärkung zusätzlich zu den Wellen, mit der halben Stärke der Aufmerksamkeit (`ritual_verstaerkung_faktor`), auf ganze Stärkepunkte gerundet. Bei Aufmerksamkeit null bleibt sie aus. Die Zeitwerte sind `hoelle_aufmerksamkeit_alle` und `hoelle_verstaerkung_abstand` in `kampf_probe/kampf_werte.gd`.
- Die Stärke eines gewöhnlichen Raums und jeder Verstärkung teilt sich auf Imps, Höllengolems und Hexer auf. Ein Hexer zählt `hoelle_hexer_staerke`. Je Höllengolem bleibt mindestens ein Imp, je Hexer bleiben zwei weitere. Räume der vordersten Reihe enthalten keine Hexer.
- **Glutwächter** erscheinen nur in der Hölle. In gewöhnlichen Räumen ersetzt ein Glutwächter das erste Paar Höllengolems, sofern der Raum eines enthält. In Stockwerk 1 hat er dort 300 Leben. Sein Bodenschlag verursacht 42 Schaden, sein Hieb 22. Vor dem Schlag wächst die Glut bis zum äußeren Rand der Trefferfläche. Die anschließende Feuerwelle verursacht keinen weiteren Schaden.
- Schild und Kartenfeld jedes direkten Nachbarraums zeigen die Gefahr für den Helden (gering, mittel, hoch oder sehr hoch), Erz, wenige oder viele Gefangene, Offizier, Alvar sowie Platz und Seltenheit eines Gegenstands. Erst beim Betreten nennt die Meldung die Gegnerarten. Der helle Rahmen markiert den Raum des Helden. Während des Kampfs steht dort „Kampf“, in freien Räumen „geräumt“ und in weiter entfernten ungeräumten Räumen „?“. Am Abstieg stehen das nächste Stockwerk, die Gefahr eines mittleren Raums dort, die Augenhöhe des Helden und die zurückbleibenden Geister.
- In jedem geräumten Raum beginnt **F** das Rückkehr-Ritual.
- Rückkehr-Ritual: Der Held hält den violetten Kreis in der Raummitte gegen Wellen. Jede dritte bringt einen Hexer (`ritual_hexer_jede_welle`). Die Zeit läuft nur, solange er im Kreis steht, und sie wächst mit der getragenen Beute aus Energie und Erz und mit jedem gefundenen Gegenstand, jeder Gruppe Befreiter, jedem befreiten Offizier und Alvar. Energie und Erz zählen beim Einsammeln jeweils ohne ihren Stockwerkszuwachs. So zählen 2,25 Energie aus Stockwerk 3 wie 1 Energie aus Stockwerk 1. Ein Abstieg ändert die Dauer für bereits getragene Beute nicht. Nach der Rückkehr hat der Held die Energie und die Basis das Erz, die Gegenstände liegen im Rucksack und lassen sich im Heldenbogen anlegen. Die Befreiten fehlen den Gefangenen und kommen als Menschen in die Versorgung. Befreite Geister warten am Thron auf ihren Befehl. Das Ergebnis nennt getragene und heimgekehrte Befreite, die Nummern der heimgekehrten Offiziere und Alvars Namen.
- Der Tod ist der Notrückruf. Er kostet nur Getragenes, keine eigene Energie und keine Regeneration. Von der getragenen Energie und dem getragenen Erz geht jeweils der Anteil `tod_beute_verlust` aus `sim/sim_werte.gd` verloren, also die Hälfte. Dasselbe gilt für Gegenstände, Offiziere, Alvar und jede Gefangenengruppe einzeln. Bei ungerader Zahl entscheidet der Zufall über das letzte Stück oder die letzte Person. Verlorene Menschen und Geister liegen wieder in ihrem Raum in Ketten. Dort stehen erneut die ursprünglichen Gegner. Ein Sieg bringt Energie und nur die zurückgebliebenen Befreiten.
- `sim/hoelle.gd` hält Stockwerk, tiefsten Punkt, Wächtersiege, bekannte Räume und die Verteilung der Gefangenen und Geister fest. Stockwerksmaße und Wachstumsfaktoren stehen in `sim/sim_werte.gd`. `spiel/raumkarte.gd` würfelt jeden Raum aus Weltseed, Stockwerk und Platz. Raumwerte und Fundchancen stehen in `kampf_probe/kampf_werte.gd`, Güte und Boni in `sim/sim_werte.gd`.
- Die Oberfläche der Hölle liegt in `spiel/hud/`, gezeichnet im Code und mit eigenen Shadern, ohne Bilddateien. `hoellen_hud.gd` ordnet die Anzeigen an, `hud_thema.tres` legt Farben und Schriften fest. Die Schriften Palatino Linotype und Candara kommen vom Betriebssystem. Fehlen sie, nimmt Godot die Ersatzschriften aus dem Thema. Die Kampf-Probe und der Verteidigungseinsatz behalten die einfache Anzeige.
- Das Aussehen der Räume baut `spiel/raeume/` aus Stein- und Eisenformen im Code, den Texturen aus `hoelle_stoffe` (`kampf_probe/kampf_werte.gd`) und eigenen Shadern. `raumplan.gd` legt je Raum eine von sechs Bauarten in zwei Ausführungen fest: Kettenhalle, Schmiede, Gruft, Zwinger, Ruine und Runenhof. Sie folgt nur aus Karte und Platz, mit eigenem Zufall, und verrät nichts über den Inhalt. Licht, Farben und Nebel jeder Tiefe stehen in `tiefe_1.tres` bis `tiefe_3.tres`. Kollisionen und Laufwege kommen weiter aus der Raumkarte. Fehlt eine Textur, meldet das Spiel den Pfad und zeigt Grundformen.
- Der Einsatz meldet seinen Ausgang der Welt (`Welt.fuehre_aus()`) und sendet danach das Signal `beendet`. Wer ihn einbettet, setzt vorher `welt` und `option`. Als eigene Szene gestartet legt er eine neue Welt an, zeigt am Ende, was ankommt, und startet mit R einen neuen Einsatz.

### Ton der Höllentiefen

Die zusätzlichen Klänge liegen lokal in `assets/geraeusche/tiefen/`. [Quellen und Lizenzen](assets/QUELLEN.md#höllentiefen--22-dezember-2026). Nach dem Einspielen der Assets einmal `godot --headless --path . --import` ausführen. Fehlt ein Klang, meldet Godot den Pfad. Die bisherigen Kampfsignale bleiben als Ersatz verfügbar.

Der Hölleneinsatz hat einen eigenen Audiobus. Die Musik setzt in bekannten Räumen an der letzten Stelle fort. Hohe Gefahr, Verstärkung und das Ritual haben eigene Übergänge. Beim Tod und bei erfolgreicher Heimkehr gilt das Ergebnis der Welt. Die Ketten lösen sich beim Verschwinden der Befreiten, die Beute folgt mit der Fundmeldung. Die bisherigen Stimmen von Imp und Hexer bleiben erhalten. Pegel und Varianten stehen in [Hoellenklang](spiel/hoellenklang.gd).

Musik von [Scott Buckley](https://www.scottbuckley.com.au/library/) unter [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) · Katabasis I, The Summoning, Eyes In The Void und Echoes, geschnitten und überblendet.

## Verteidigungseinsatz am Durchbruch (Schritt 3)

Starten mit `godot --path . res://spiel/verteidigungs_einsatz.tscn`. Der Held hält an einem Durchbruch der Front einen Punkt gegen Wellen, in der Arena und mit dem Kampf der Kampf-Probe.

- Der Held hält den violetten Kreis in der Raummitte gegen Wellen aus Imps, Höllengolems und Hexern. Die Zeit läuft nur, solange er im Kreis steht. Die Wellen kommen in festem Abstand, jede Welle nach der ersten heilt ihn etwas. Bei gleichen Dritteln bringt jede Welle `verteidigung_imps_je_welle` Imps, jede `verteidigung_brecher_jede_welle`-te einen Höllengolem und jede `verteidigung_hexer_jede_welle`-te einen Hexer, 0 bringt nie einen. Die tatsächliche Stückzahl hängt von der Mischung ab (nächster Punkt).
- Die Wellen folgen der Mischung des Heers am Durchbruch: Die Stückzahl jeder Art zählt mit dem Anteil ihrer Rolle mal 3, bei gleichen Dritteln also wie in den Werten. Es kommen ganze Gegner, der Rest zählt zur nächsten Welle. Führt eine Rolle das Heer, nennt der Hinweis ihre Art, etwa „Mehr Höllengolems als sonst“. Eine ungültige Mischung lässt den Einsatz nicht beginnen, die Meldung nennt die Werte.
- Der Einsatz endet vor dem Tageswechsel, die Energie ist sofort da. Hält der Held den Kreis lange genug, schließt erst „Tag beenden“ den Durchbruch, sofern er dabei nicht von selbst ausläuft oder mit der Linie fällt. Stirbt der Held, bleibt der Durchbruch bestehen, der Held verliert zusätzlich den Anteil `tod_energie_verlust` seiner eigenen Energie, und mit dem Tageswechsel beginnt ein Tag Regeneration.
- Das tiefste erreichte Stockwerk bestimmt Leben und Schaden der Angreifer, den Schaden der Mauersalve und die Energie. Jedes weitere Stockwerk multipliziert sie mit 1,5. Der Einsatzknopf zeigt die Gefahr im Verhältnis zur Augenhöhe des Helden und die volle Energie für den gehaltenen Kreis. In den ersten drei Stockwerken sind das 2, 3 und 4,5 Energie.
- Die Energie wächst anteilig mit der gehaltenen Zeit. Stirbt der Held, geht von ihr der Anteil `tod_beute_verlust` verloren. Erz und Gegenstände bringt der Einsatz nicht.
- Die Welt bietet den Einsatz nur für einen Abschnitt mit offenem Durchbruch an. Ohne ihn beginnt der Einsatz nicht und nennt den Grund.
- Alle Werte stehen in `kampf_probe/kampf_werte.gd`, Abschnitt „Verteidigung am Durchbruch“. Das Halten des Kreises teilt der Einsatz mit dem Rückkehr-Ritual (`spiel/einsatz.gd`).
- Eingebettet wird er wie der Einsatz in der Hölle: `welt` und `option` setzen, `beendet` verbinden. Als eigene Szene gestartet legt er eine neue Welt mit einem offenen Durchbruch im ersten Abschnitt an und startet mit R einen neuen Einsatz in einer neuen Welt, also mit neu gemischtem Heer.

## Figuren und Animationen (Schritt 2)

Die Import-Einstellungen für Figuren und Animationsdateien schreibt ein Skript, weil `.import`-Dateien nicht im Git stehen. Die benötigten Dateien stehen in `assets/QUELLEN.md` unter „Pakete“, „Figuren und Bewegungen aus Tripo“ und „Held nach der ersten Rückkehr“.

```text
godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd
godot --headless --path . --import
godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd -- --pruefen
```

- Der erste Befehl speichert je Datei die Knochenzuordnung als `<datei>.knochen.tres` neben die Datei und schreibt deren `.import`-Datei neu. Der zweite importiert. Der dritte prüft: Das Skelett jeder Figur heißt `GeneralSkeleton` und hat alle Pflichtknochen von Godots Humanoid-Profil, und die Spuren jeder Animationsbibliothek zeigen auf `%GeneralSkeleton:<Profilknochen>`. Spuren auf Knochen ohne Profilknochen entfernt der Import. Jede so importierte Figur kann die Bibliotheken nutzen.
- Welche Dateien eingerichtet werden, steht in der Liste am Anfang von `werkzeuge/figuren_einrichten.gd`: Pfad, Art (Figur oder Bibliothek), Pfad des Skeletts, Knochentabelle und „Fix Silhouette“. Eine neue Figur bekommt dort einen Eintrag. Das Skript liest `.glb`, `.gltf` und `.fbx`. Für FBX wählt es Godots eigenen Leser (`fbx/importer=0`). Bei jedem Eintrag mit „Fix Silhouette“ lässt der Filter Füße und Zehen aus.
- Vor dem Schreiben und vor dem Prüfen vergleicht das Skript Skelettpfad und Knochentabelle jedes Eintrags mit der Datei. Fehlt eine Datei, liegt unter dem Skelettpfad kein Skelett, steht der Skelettpfad nicht in Godots Schreibweise (etwa `./Armature/Skeleton3D` statt `Armature/Skeleton3D`), stimmt eine Knochentabelle nicht oder nennt sie einen Knochen, den das Skelett nicht hat, nennt das Skript Datei und Skelettpfad oder Knochen, schreibt für diese Datei nichts und endet mit Exit-Code 1. In einem frischen Klon ohne Assets meldet es deshalb die fehlenden Dateien.
- Nach jedem Einrichten vergibt Godot beim Import eine andere UID für die Datei. Verweise auf Figuren und Bibliotheken nennen deshalb den Pfad (`res://assets/…`), nicht die UID.

### Figuren in der Kampf-Probe

Der Held kämpft als Figur mit Animationen, sobald Figur und Bibliotheken eingerichtet und importiert sind (Befehle oben). Eingetragen wird alles in `kampf_probe/kampf_werte.gd`, Abschnitt „Figur des Helden“:

- `held_figur` lädt in der Kampf-Probe und beiden Einsätzen `res://assets/figuren/held_nachhut/held_veteran.scn`. Die Szene nutzt die Körpertexturen aus `held_tripo/`. Ihr Skelett ist bereits eingerichtet. Die Bewegung des Rückentuchs, das Kantenlicht und der Glutimpuls laufen im Spiel. `held_veteran.glb` enthält die Standpose für 3D-Programme. Ein leerer Pfad behält die Grundformen.
- `held_schwert` lädt „Letzte Wacht“ aus `res://assets/waffen/letzte_wacht/letzte_wacht.res` an die rechte Hand. Das Aussehen bleibt beim Wechsel von Gegenständen gleich. Bei leerem Pfad bleibt die einfache Klinge, bei einer fehlenden Datei meldet das Spiel zusätzlich den Pfad.
- `held_schild` lädt „Glutwacht“ aus `res://assets/waffen/glutwacht/glutwacht.res` an die linke Hand der Nachhut. Ein leerer Pfad lässt den Schild und die zugehörige Armbewegung weg. Fehlt die Datei, meldet das Spiel den Pfad.
- `held_figur_groesse`: Maßstab gegenüber der Datei. Die Figuren aus Tripo sind in der Datei etwa 1 Einheit hoch, die CC0-Figur braucht 1.
- `held_bibliotheken`: je Animationsbibliothek ein Name und ihr Pfad, etwa `"ual1": "res://assets/animationen/…/UAL1_Standard.glb"`. Jede hängt unter ihrem Namen am `AnimationPlayer` der Figur.
- `held_clips`: je Rolle der Clip als `bibliothek/clip`, etwa `"schlag_1": "ual2/Sword_Regular_A"`. Die Rollen sind `stehen`, `laufen`, `schlag_1` bis `schlag_3`, `laden`, `schwer`, `stoss`, `rundumschlag`, `glutbastion`, `feuerlanze`, `ausweichen`, `treffer` und `tod`. Mehrere Rollen dürfen denselben Clip nutzen. Die Namen der Clips stehen in `docs/technischer-test.md`. Godot entfernt beim Import die Endung `_Loop`, aus `Idle_Loop` wird `Idle`.
- `held_clip_tempo`: Abspieltempo je Clip, nur für Clips, die sonst nicht zu den Zeiten in den Werten passen, etwa ein Schlag, der später trifft als `schlag_ausholen`. Ohne Eintrag gilt 1.
- `held_ueberblenden`: Überblendzeit beim Wechsel des Clips.
- `held_figur_drehen`: wie schnell sich die Figur zur Lauf-, Ausweich- oder Blickrichtung dreht.

Der Kampfzustand des Helden bestimmt den Clip. Die Clips spielen auf der Stelle. Bewegung, Treffermoment und Nachlauf kommen aus dem Kampfcode und den Werten. Beim Laufen und Ausweichen dreht sich die Figur in die Bewegungsrichtung. Sonst schaut sie zur Maus, wohin auch die Angriffe zielen.

Für die Nachhut steuert [HeldAnimation](kampf_probe/held_animation.gd) 16 Rollen im Physiktakt. Beim Lauf folgt das Abspieltempo von `Jog_Fwd` der tatsächlichen Geschwindigkeit. Die Schwertclips erreichen ihre Kontaktpose zur Trefferprüfung. Nach dem Überblenden führt der linke Arm den Schild im Schrittrhythmus, gibt beim Ausholen der Klinge Platz und nimmt ihn beim Abrollen an die Flanke. Blocken und Konter bauen auf `Idle` auf. Die linke Schulter fängt Treffer ab und dreht bei der Parade die Schildkante nach außen.

Fehlt die Figur oder lässt sie sich nicht laden, etwa in einem frischen Klon, meldet die Probe einen Fehler mit dem Pfad, und der Held bleibt aus Grundformen. Einen fehlenden Clip, eine fehlende Bibliothek oder eine unbekannte Rolle meldet sie einmal beim Start, mit Name oder Pfad, und läuft weiter.

In der Kampf-Probe und beiden Einsätzen lädt `imp_figur` die Szene `res://assets/figuren/imp_glut/imp_gesicht.scn` und `brecher_figur` die Szene `res://assets/figuren/brecher_steingolem/brecher_steingolem.scn`. Beide enthalten das eingerichtete Skelett und die Texturen. Das Importwerkzeug richtet weiterhin die ursprünglichen FBX-Dateien in `kriecher_tripo/` und `brecher_tripo/` ein.

Beim Imp verbindet `kampf_probe/imp_animation.gd` Lauf, Sprung, Landung und Hiebe. Beim Wechsel übernimmt es die letzten beiden Posen, führt die linke Klaue im Gegenschwung und setzt die Füße passend zum zurückgelegten Weg auf.

Neben der Szene des Höllengolems liegen zwei Animationsbibliotheken. `brecher_steingolem.res` enthält `Atmen` mit beweglichem Unterkiefer und `Lauf`, `brecher_wechsel.res` enthält `Hieb`, `Folgehieb`, `Nachsetzen` und `Aufrichten`. `kampf_probe/brecher_animation.gd` führt die Fäuste in Deckung und setzt die Füße beim Anlaufen und Anhalten auf.

Die drei lokalen Bibliotheken in `assets/animationen/hoellenkoerper/` liefern die beiden Bodenschläge sowie Stand, Fortbewegung und Nahkampfhieb von Glutwächter und Hexer. Wer sie neu erzeugen möchte, führt nach dem Figurenimport `godot --headless --path . --script res://werkzeuge/daemonen_clips.gd` aus. Das überschreibt die drei Dateien. Benötigt werden die Spielfiguren, beide Bibliotheken des Höllengolems, Quaternius UAL 1 und für die Stützpose des Glutwächters der lokale Mixamo-Import. Die fertigen Bibliotheken bleiben außerhalb von Git.

Beim Höllengolem steuert `kampf_probe/gegner.gd` für jede Figur die Materialien `Armglut` und `Faustglut` am Knoten `Basaltpanzer`. Beim Ausholen steigt die Leuchtstärke bis zum Bodenschlag auf das Siebenfache. In der Erholung klingt sie ab, bei Abbruch des Angriffs fällt sie sofort auf den Ausgangswert zurück.

Imp und Höllengolem stehen im Abschnitt „Figuren der Gegner“: `imp_figur` und `brecher_figur` (leer bedeutet Grundformen), `…_figur_groesse`, `…_clips` mit den Rollen `stehen`, `laufen`, `ankuendigen`, `angriff` (nur der Imp), `hieb`, `erholen`, `treffer` und `tod`, `…_clip_tempo`, `gegner_ueberblenden` und `…_rollen_ueberblenden` (Überblendzeit beim Wechsel in eine bestimmte Rolle). Die gemeinsamen Clips kommen aus `held_bibliotheken`. Beim Imp liefert `imp_bibliothek` aus `imp_jagd.res` zusätzlich `Lauern`, `Ausholen`, `Anspringen` und `Landen`. Der Shader `kampf_probe/imp_glut.gdshader` steuert die Glut für jeden Imp einzeln. Die Rolle folgt aus dem Zustand des Gegners, die Kollision weiter aus `imp_radius` und `brecher_radius`. Fehlt die Figur oder ein Clip, meldet die Probe das einmal mit Pfad oder Name, und diese Art bleibt aus Grundformen.

Der Glutwächter nutzt `glutwaechter_figur` und `glutwaechter_figur_groesse` mit den sieben Rollen und dem Radius des Höllengolems. In `assets/figuren/glutwaechter_schmelze/` enthält die bearbeitbare `schmelze.glb` das Skelett und die Texturen mit Glutrissen auf Rücken und Schwingen. Die Spielszene `schmelze.scn` animiert zusätzlich die Flügel, Flammen und Funken. Sie bringt zwei eigene Richtungslichter mit, `Feuersaum` und `Streiflicht`, die nur Ebene 5 beleuchten. Ebene 5 bleibt deshalb dem Glutwächter vorbehalten, wie Ebene 2 dem Helden. Unter `original/` liegt der HD-Export aus Tripo. Die erste Fassung bleibt unter `assets/figuren/glutwaechter/` zum Vergleich erhalten.

Der Hexer nutzt in der Kampf-Probe und beiden Einsätzen `assets/figuren/hexer_glutkrone/hexer_glutkrone.scn`. Die GLB im selben Ordner enthält das Modell mit Skelett und Texturen zur Bearbeitung. Das Importwerkzeug richtet weiter die ursprüngliche FBX in `hexer_tripo/` ein.

Für den Hexer gelten `hexer_figur`, `hexer_figur_groesse`, `hexer_clips`, `hexer_clip_tempo` und `hexer_rollen_ueberblenden`. Seine Rollen sind `stehen`, `laufen`, `zaubern`, `entladen`, `hieb`, `treffer` und `tod`, die Kollision folgt `hexer_radius`. Die Rolle `entladen` zeigt er kurz nach einem gewirkten Zauber, solange er steht. Clips und Tempo sind an der Figur gemessen (`docs/technischer-test.md`).

### Raum der Kampf-Probe aus dem Bausatz

Boden, Wände und Säulen der Arena zeigen Teile des KayKit Dungeon Pack, sobald der Bausatz in `assets/bausaetze/` liegt und importiert ist (`godot --headless --path . --import`). Woher er kommt, steht in `assets/QUELLEN.md`, Abschnitt „Pakete“. Die Teile sind nur die sichtbare Hülle. Maße und Kollision der Arena kommen weiter aus `arena_breite`, `arena_tiefe`, `saeulen` und `saeulen_groesse`. Eingetragen wird der Bausatz in `kampf_probe/kampf_werte.gd`, Abschnitt „Arena“:

- `raum_teile`: je ein Pfad für `boden`, `wand` und `saeule`, etwa `"wand": "res://assets/bausaetze/…/gltf/wall.gltf"`. Ein leerer Pfad behält die Grundform dieses Teils.
- `raum_teil_masse`: die Maße jedes Teils, wie es in der Datei steht: x die Länge und z die Tiefe, mittig um den Ursprung, y die Höhe der Oberseite über dem Ursprung. Der Code vermisst die Modelle nicht. Wer ein anderes Teil einträgt, trägt hier dessen Maße ein. Die Maße der drei Teile stehen in `docs/technischer-test.md`.

Wände und Säulen: Eine Reihe gleicher Teile ersetzt jeden Quader und wird auf genau dessen Maße gestreckt. Das Wandteil ist 4 m hoch und wird deshalb auf die 1,6 m der Wand gestaucht. Der Boden deckt die bisherige Fläche mit ganzen Teilen, seine Oberseite liegt auf Höhe 0. Lässt sich ein Teil nicht laden oder fehlen seine Maße, meldet die Probe einen Fehler mit dem Pfad, und dieses Teil bleibt Grundform. Die anderen Teile bleiben davon unberührt. Die Feuerschalen bleiben Grundformen.

## Tests

```text
godot --headless --path . --script res://tests/pruefe_skripte.gd
godot --headless --path . --fixed-fps 60 --script res://tests/test_kampf_probe.gd
godot --headless --path . --script res://tests/test_sim.gd
godot --headless --path . --script res://tests/test_strategie.gd
godot --headless --path . --fixed-fps 60 --script res://tests/test_hoellen_einsatz.gd
godot --headless --path . --fixed-fps 60 --script res://tests/test_verteidigungs_einsatz.gd
godot --headless --path . --fixed-fps 60 --script res://tests/test_spiel.gd
godot --headless --path . --script res://tests/test_figuren_einrichten.gd
```

Der erste Befehl prüft jedes Skript einzeln auf Fehler, auch Skripte, die keine Szene lädt. Die anderen sind die Tests von Kampf-Probe, Zahlenmodell, Strategie-Teil, Einsatz in der Hölle, Verteidigungseinsatz, Hauptszene (eine Welt bis zum Ende) und Import-Skript für Figuren. Alle laufen ohne Assets, nennen am Ende die Zahl der Fehler und enden bei einem Fehler mit Exit-Code 1.

## Ordner

| Ordner | Inhalt |
|---|---|
| `docs/` | Konzept, Plan, Story, Notizen zur Kampf-Probe und zu Bildern, Ergebnisse des Zahlenmodells |
| `kampf_probe/` | Kampf-Probe: Held, Gegner, Wellen, Geräusche, Werte |
| `sim/` | Weltsimulation und Lauf des Zahlenmodells |
| `spiel/` | Das Spiel ab Schritt 3: Hauptszene, die durch eine Welt führt, Strategie-Teil der Basis mit Heldenbogen und sein Theme, Einsatz in der Hölle und seine Raumkarte, Verteidigungseinsatz, gemeinsame Grundlage der Einsätze |
| `tests/` | Tests und Skriptprüfung im Kopfmodus |
| `tickets/` | Arbeitspakete im Format von Smart Tickets, mit Vorlage und Übersicht |
| `werkzeuge/` | Hilfsskripte außerhalb des Spiels, etwa für Bilder aus Higgsfield und den Import von Figuren |
| `assets/` | Modelle, Geräusche, Texturen. Nicht im Git, nur `QUELLEN.md` |
| `reports/` | Berichte aus Recherchen |
| `research_notes/` | Notizen und Quellen hinter den Berichten, überwiegend auf Englisch |

## Assets und Sicherung

- Bilder, Grafiken, Videos, Audio und 3D-Modelle stehen nie im Git, auch nicht außerhalb von `assets/`. Das Repo ist öffentlich, die Dateien werden zu groß, und viele Lizenzen erlauben keine Weitergabe. `.gitignore` schließt sie aus. Herkunft und Lizenz jeder Datei stehen trotzdem in `assets/QUELLEN.md`.
- Deshalb gibt es die Asset-Dateien nur auf dem eigenen PC. Der Ordner `assets/` braucht eine regelmäßige Datensicherung, etwa mit dem Windows-Dateiversionsverlauf auf eine externe Platte.
- Der Ordner `.godot` muss nicht gesichert werden. Godot baut ihn beim Öffnen neu auf.

## Bilder mit Higgsfield

Vorlagen für Einheiten, Gegenstände, Umgebungen und Hintergründe und seit dem 8. Dezember 2026 auch die Charakterblätter der 3D-Figuren entstehen über die Higgsfield-API (Spielkonzept, Abschnitt 1). Bezahlt wird nach Verbrauch von einem Guthaben, das in console.higgsfield.ai aufgeladen wird. Die Schlüssel stehen in der Datei `.env` im Wurzelordner. `.gitignore` schließt sie aus:

```
HF_API_KEY_ID=...
HF_API_KEY_SECRET=...
MAX_USD_PER_RUN=5
```

Aufruf im Wurzelordner, braucht Python 3.10 oder neuer:

```powershell
python werkzeuge/bild.py "dark stylized demon hound, game concept art" --ordner gegner --name hoellenhund --anzahl 4
```

- Das Skript schätzt zuerst die Kosten. Liegt die Summe über `MAX_USD_PER_RUN`, erzeugt es nichts. `--nur-schaetzen` zeigt nur den Preis.
- Die Bilder landen in `assets/vorlagen/<ordner>/` als `<name>_s<seed>.png`, daneben je eine `.json` mit dem vollständigen Auftrag. Jedes Bild bekommt eine Zeile in `assets/QUELLEN.md`. Godot importiert den Ordner nicht (`.gdignore`).
- Modelle: `qwen` (Qwen Image 3, Standard, 2K, etwa 0,075 $ je Bild) und `soul2` (Higgsfield Soul V2, 1080p, etwa 0,006 $). Jeder andere Endpunkt aus der [Doku](https://docs.higgsfield.ai/docs/models/image-generation.md) geht direkt, etwa `--modell recraft/v4.1/text-to-image`.
- `--negativ "text, watermark"` schließt Inhalte aus (bei `qwen`). Weitere Felder des Modells kommen als JSON über `--extra`. Windows PowerShell 5.1 entfernt dabei die inneren Anführungszeichen, dort `\"` schreiben: `--extra '{\"enhance_prompt\": true}'`.
- Erfahrungen mit Aufträgen, etwa zum Inhaltsfilter und zu Charakterblättern, stehen in den [Notizen zu Bildern](docs/notizen-bilder.md).
- Weitere Schalter: `--format 16:9`, `--aufloesung 1k`, `--seed 1234`. Ohne `--seed` wählt das Skript einen und schreibt ihn mit, damit sich jedes Bild wiederholen lässt.
- Higgsfield hält die Ergebnisse nur etwa sieben Tage vor. Gesichert sind sie danach nur über die Datensicherung von `assets/`.

### Referenzbilder und Videoentwürfe

Für den [Trailer](docs/plan-trailer.md) übernimmt `--modell qwen-edit` ein bis drei lokale Bilder. Jedes `--referenz` fügt eine Vorlage in der angegebenen Reihenfolge hinzu. Nur eigene oder dafür freigegebene Dateien unter `assets/` verwenden. Bei `--nur-schaetzen` und bei überschrittenem Budget bleiben die Dateien lokal. Sonst lädt das Skript die Vorlagen über [Higgsfield](https://open.higgsfield.ai/quick-start) hoch. In den Auftragsdaten stehen nur die lokalen Pfade.

```powershell
python werkzeuge/bild.py "Keep the hand and key from image 1 in the light of image 2." --modell qwen-edit --ordner trailer --name detail --format 16:9 --seed 168410 --referenz assets/vorlagen/trailer/schluessel_seite_s168411.png --referenz assets/vorlagen/trailer/tafel_fest_s168406.png --nur-schaetzen
python werkzeuge/bild.py "Locked camera. The index finger inside the loop slowly slides the key to the right." --modell seedance --ordner schluessel --name a --referenz assets/vorlagen/trailer/schluessel_seite_s168411.png --referenz assets/vorlagen/trailer/tafel_fest_s168406.png --dauer 5 --restbudget 1.00 --nur-schaetzen
python werkzeuge/bild.py --finalisieren assets/trailer/schluessel/a.json --ordner schluessel --name a_final --nur-schaetzen
```

- Ohne `--nur-schaetzen` wird der Auftrag kostenpflichtig. `--restbudget` begrenzt zusätzlich zu `MAX_USD_PER_RUN` die Summe dieses Aufrufs. Das verbleibende Budget über mehrere Aufrufe selbst nachführen.
- Für Bewegungsstudien verwenden `--modell happy-wan`, `--modell seedance-i2v` und `--modell kling-4.5` genau ein Startbild über `--referenz`. Alle drei erzeugen 480p im Format des Startbildes. Jedes zusätzliche `--variante "Auftragstext"` erzeugt einen weiteren Clip mit diesem Bild und derselben Dauer. Die Preisschätzung umfasst alle Varianten des Aufrufs.
- [Seedance 2.5](https://open.higgsfield.ai/models/bytedance/seedance-2.5/reference-to-video/api-reference) erzeugt stumme MP4-Entwürfe in 480p unter `assets/trailer/<ordner>/`. Standard sind fünf Sekunden in 16:9. Mit `--clip assets/trailer/schluessel/grau.mp4` kommt die Bewegungsvorlage hinzu. Bei `--anzahl 2` entstehen etwa `a_1.mp4` und `a_2.mp4`. Es gibt keinen Video-Seed.
- Die [Ausarbeitung](https://open.higgsfield.ai/models/bytedance/seedance-2.5/finalize-draft/api-reference) braucht die lokale JSON eines abgeschlossenen Entwurfs und einen neuen Namen. Sie wird separat berechnet und übernimmt die Vorgaben des Entwurfs. Standard ist 1080p, alternativ `--aufloesung 4k`. Vor Ablauf des Entwurfs, spätestens binnen sieben Tagen, ausarbeiten.
