# Soundeffekte und Musik im Hölleneinsatz

## Einstieg in den Spielstand

- [Kampfwerte](../../../../kampf_probe/kampf_werte.gd) ordnen in `geraeusch_dateien` Namen und Dateien zu. [Geraeusche](../../../../kampf_probe/geraeusche.gd) erzeugt Ersatzklänge, variiert Tonhöhen, begrenzt Stimmen und fasst bestimmte gleichzeitige Effekte zusammen. Prüfe, welcher Stream tatsächlich läuft. Der Eintrag für `schild` fehlt im ursprünglichen Dateiverzeichnis der Kampfwerte. Prüfe den aktuellen Stand. Die fünf Kenney-Dateien sind echte Aufnahmen oder Effekte mit mehreren Anwendungen. Beurteile jede Anwendung im Spiel.
- Verfolge die Auslöser in [Held](../../../../kampf_probe/held.gd), [Feuerlanze](../../../../kampf_probe/feuerlanze.gd), [Gegner](../../../../kampf_probe/gegner.gd), [Hölleneinsatz](../../../../spiel/hoellen_einsatz.gd) und [Einsatz](../../../../spiel/einsatz.gd). Die [Kampftests](../../../../tests/test_kampf_probe.gd) prüfen unter anderem laufende Streams, Unterbrechungen, Tonhöhe und Pegel.
- Achtung bei `spiele`. Einige vorhandene Klänge ziehen für die Tonhöhe aus `_rng`, andere aus `_klang_rng`. Erhalte Zahl und Reihenfolge der bisherigen spielrelevanten Zufallsziehungen. Verwende für neue Variationen ausschließlich eine separate reproduzierbare Zufallsfolge. Vergleiche bei gleichem Seed und gleichen Aktionen Gegner, Wellen und Funde vor und nach dem Einbau.
- Musik und Raumklang brauchen eine vom kurzen Effektvorrat unabhängige Wiedergabe. Nutze bestehende Busse oder trenne Musik, Umgebung und Effekte bei Bedarf. Prüfe, dass weder ein voller Stimmenvorrat noch ein Raumwechsel eine Warnung oder Musik ungewollt abschneidet. Halte andere Einsätze frei von Höllenmusik.

## Klangbereiche

Die Zeilen helfen beim Auffinden der Ereignisse. Erfasse und beurteile die eigenständigen Klänge innerhalb jeder Zeile separat. Ergänze hörbare Lücken gezielt. Bewahre bewusst stille Momente und die Entscheidungen des Inhabers.

| Nr. | Bereich | Hörziel und Prüffälle |
| --- | --- | --- |
| 1 | Bewegung des Helden | Schritte auf Stein passend zum Fußkontakt, bei Bedarf leise Ausrüstung, Ausweichen und Abrollen. Prüfe Start, Richtungswechsel, Stillstand und schnelle Wiederholung ohne hörbaren Dauertakt. |
| 2 | Schwert und Treffer | Schwung, Kontakte der Schlagfolge, Abschluss, Aufladen, Abbruch und schwerer Schlag. Unterscheide Luftschlag, Einzel- und Mehrfachtreffer. Nur tatsächliche Kontakte erzeugen Aufprall. |
| 3 | Schild und Konter | Prüfe Block, erfolgreiche Parade und Konter einzeln. Der Schild soll Material und Kraft vermitteln. Das kurze Konterfenster muss auch im Gedränge hörbar sein. |
| 4 | Fähigkeiten | Prüfe Stoß, Rundumschlag, Glutbastion und Feuerlanze einzeln. Unterscheide Start, Bewegung, Kontakt und Ende, soweit sie dem Spieler helfen. Fehlende Glut darf keinen erfolgreichen Einsatz vortäuschen. |
| 5 | Zustand des Helden | Prüfe erlittenen Schaden, Heilung und Tod. Unterscheide geblockten Restschaden von einer schadensfreien Parade. Vermeide doppelte Treffer und sich stapelnde Warnungen. |
| 6 | Imp | Prüfe Sprungwarnung, Absprung, Landung und Hieb. Erhalte das Fauchen beim Hieb und die Raubkatze beim Tod. Der Imp bleibt bei überlebten Treffern stumm. Der Aufprall am Helden setzt echten Kontakt voraus. |
| 7 | Höllengolem | Stimme schwere Schritte, Ausholen, Warnung, Bodenschlag, Niederknien und Zerfall auf die sichtbaren Bewegungen ab. Trenne den Einschlag vom späteren Nachrieseln der Basaltplatten. |
| 8 | Glutwächter | Prüfe die vorhandenen Angriffe, das Gewicht, den Glutanteil und den Tod. Bewahre die Verständlichkeit der gemeinsamen Warnsignale mit dem Höllengolem. |
| 9 | Hexer | Erhalte alle drei Rufe mit Seelensog, die kurze Ruhe vor Entladung, Feuerstrahl, Stahlpanzer, Felsbruch, Seelenbruch, Glutklaue, Aufschrei und Seelenklage. Prüfe Beschwörung aus verschiedenen Richtungen, Treffer, Deckung, Fehlschuss, Unterbrechung und Tod gemäß README. |
| 10 | Verstärkung und Wellen | Prüfe Ankündigung und Erscheinen bei laufendem Kampf. Mehrere gleichzeitig erscheinende Gegner dürfen keine Lautstärkespitze erzeugen. Verrate keine verdeckten Gegner vor der vorgesehenen Ankündigung. |
| 11 | Raum und Umgebung | Schaffe eine zurückhaltende räumliche Kulisse, etwa mit Feuer, Luftzügen, fernem Grollen oder vereinzelten Ketten. Prüfe die Richtung, Ruhephasen, Wiederholung und Raumwechsel. Vermeide scheinbare Angriffe und Hinweise auf verborgene Funde. |
| 12 | Tore und Schwellen | Prüfe Freigabe, Öffnen, Schließen und Durchqueren. Synchronisiere Geräusche mit dem sichtbaren Tor und der tatsächlichen Sperre. Vermeide ein mehrfaches lautes Aufschlagen beim gemeinsamen Öffnen. |
| 13 | Beute und Befreiung | Prüfe Energie, Erz, Ausrüstung, Ketten der Gefangenen, Geisteroffizier und Alvar. Unterscheide Aufnahme und Ankunft am Thron. Bündele gleichzeitige Signale und beachte die zeitversetzte Anzeige nach dem letzten Treffer. |
| 14 | Bedienung und Hinweise | Prüfe vorhandene relevante Aktionen, fehlende Ressourcen und wichtige Meldungen. Nutze kurze Signale nur bei erkennbarem Nutzen. Vermeide Töne bei jeder Aktualisierung von Text, Zählern oder Karte. |
| 15 | Ritual und Ergebnis | Prüfe Aktivierung, Kreis betreten, Fortschritt, Verlassen, Fortsetzung, Wellen, erfolgreiche Rückkehr, Tod und Rückruf. Ein Verlassen pausiert den Fortschritt. Kein Erfolgsklang bei gescheitertem Einsatz. |
| 16 | Musik | Gestalte Ruhe, Kampf, gesteigerte Gefahr, Ritual und Ausgang anhand tatsächlich spielbarer Zustände. Wähle zusammenpassende menschliche Kompositionen mit belegter Lizenz. Nutze musikalisch passende Schleifen, Überblendungen oder Abschnitte. Beurteile jedes Stück einzeln. |

## Zusammenspiel

Zeige die folgenden Abläufe ungeschnitten mit synchronem Originalton bei normalem Spieltempo. Ordne jedem beauftragten Eintrag eine klare Zeitstelle zu. Prüfe Stereo und ergänzend eine Monosumme, insbesondere für Warnungen.

1. Beginne mit ruhigem Raumklang und Bewegung. Kämpfe gegen mehrere Gegner. Vergleiche Vorwarnung, Spielerreaktion und Treffer. Zeige Fehlschlag, Block, Parade, Konter und Fähigkeiten auch bei gleichzeitigen Angriffen.
2. Zeige mehrere Hexer zusammen mit Imp und Bodenschlag. Prüfe die Erkennbarkeit der einzelnen Beschwörungen, Unterbrechung einer Stimme und Fortsetzung der übrigen. Prüfe laute Spitzen und verdeckte Warnungen auch bei maximaler praktisch erreichbarer Last.
3. Zeige letzten Treffer, Zerfall, Befreiung, automatische Beuteaufnahme, Tore und sofortigen Raumwechsel. Gehe in einen geräumten Raum zurück. Prüfe fehlende, doppelte und verspätete Auslöser. Musik darf beim schnellen Wechsel nicht ständig neu beginnen.
4. Starte unmittelbar nach dem Kampf das Ritual, verlasse den Kreis und kehre zurück. Vergleiche erfolgreiche Rückkehr und Tod. Prüfe Ergebnis, Rückkehr zur Basis und Neustart auf weiterlaufende Schleifen oder doppelte Musik.
5. Höre bei jeder Schleife mindestens zwei vollständige Wiederholungen einschließlich der Nähte. Prüfe lange Ruhephasen, längere Kämpfe und rasche Zustandswechsel. Vermeide Knackser, auffällige Wiederholungen, abrupten Hallabriss, pumpende Pegel und übermäßige musikalische Daueranspannung. Zeige dem Reviewer die Nähte mit Vor- und Nachlauf.
