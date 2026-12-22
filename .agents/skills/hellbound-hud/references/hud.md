# HUD im Hölleneinsatz

## Einstieg in den Spielstand

- [Kampf-Probe](../../../../kampf_probe/kampf_probe.gd) baut und aktualisiert das gemeinsame HUD. Prüfe `_baue_anzeige`, `_anzeige_aktualisieren`, `_glut_anzeigen` und `_faehigkeiten_anzeigen` gegen [Held](../../../../kampf_probe/held.gd) und [Gegner](../../../../kampf_probe/gegner.gd).
- [Einsatz](../../../../spiel/einsatz.gd) ergänzt Hinweis und Haltezeit. [Hölleneinsatz](../../../../spiel/hoellen_einsatz.gd) steuert Karte, Meldungen, Funde und Ergebnis. Die [Hauptszene](../../../../spiel/spiel.gd) legt einen weiteren Hinweis zur Rückkehr in die Basis darüber. Beachte die Reihenfolge der CanvasLayer und das [bestehende Theme](../../../../spiel/thema.tres).
- Prüfe die aktuellen Erwartungen der [Kampftests](../../../../tests/test_kampf_probe.gd) und [Einsatztests](../../../../tests/test_hoellen_einsatz.gd). Sie lesen zum Beispiel Balkenwerte, Texte, Sichtbarkeit, Kartenrahmen, Gitter und die Fläche der Fundmeldung. Erhalte diese Eigenschaften an den echten sichtbaren Controls. Verwende keine versteckten Duplikate für Tests.

## Einzelanzeigen

Jede Nummer erhält ein eigenes Urteil. Prüfe auch beibehaltene Elemente mit dem neuen HUD. Gleiche die Beispiele mit dem jeweils aktiven Spielmodus ab.

| Nr. | Anzeige | Sicht- und Zustandsprüfung |
| --- | --- | --- |
| 1 | Leben des Helden | Voll, verletzt, knapp vor dem Tod, Heilung und Tod. Zeige den echten Anteil sofort, auch bei mehreren schnellen Treffern. |
| 2 | Glut | Leer, teilweise gefüllt, voll, Gewinn und Verbrauch. Eigene Form und klarer Bezug zu den Kosten. Von Leben und erbeuteter Energie unterscheiden. |
| 3 | Stoß und Glutmangel | Prüfe Taste Q, tatsächliche Kosten, zu wenig Glut und erneute Verfügbarkeit. Eine überholte Warnung darf nach dem nächsten Stoß nicht wiederkehren. |
| 4 | Rundumschlag | Eigenes Symbol, Taste, Name und Kosten. Prüfe Freischaltung, Auslösen, Abklingzeit und Bereitschaft. |
| 5 | Glutbastion | Eigene Form und korrekte Taste auch als einzige Fähigkeit. Unterscheide Bereitschaft, Glutmangel und Abklingzeit von der normalen Schildanzeige. |
| 6 | Feuerlanze | Eindeutiges Symbol und richtige Belegung. Prüfe fehlende Glut bei gleichzeitig laufender Abklingzeit und beide Übergänge zurück zur Bereitschaft. |
| 7 | Schild, Parade und Konter | Zeige Paradebereitschaft, Deckung und das tatsächliche Konterfenster samt Eingabe. Prüfe sofortigen Konter und ungenutzten Ablauf. |
| 8 | Schadensrand | Prüfe die vorhandene Darstellung bei Treffer, geblocktem Restschaden, schadensfreier Parade und Ausweichen. Bewahre Kontaktbild und Ausblenden beim Trefferstopp. Kein zweiter Bildschirmblitz. |
| 9 | Gegnerleben und Elite | Prüfe die vorhandenen Balken bei voller und sinkender Gesundheit, Elite, mehreren überlappenden Gegnern und Tod. Zuordnung zum richtigen Gegner, stabile Position, freie Sicht auf die Angriffe. |
| 10 | Einsatzstatus | Zeige die aktuellen Angaben zu Raumlage, geräumten Räumen, Energie, Erz, Befreiten, Offizier, Kamerad, Aufmerksamkeit und Spielzeit. Prüfe lange Zahlen, wechselnde Inhalte und Ende der Zeitmessung. |
| 11 | Minikarte | Erhalte räumliche Orientierung, mitwandernden Ausschnitt und genau eine Markierung des Heldenraums. Unterscheide unbekannt, erreichbar, im Kampf und geräumt gemäß aktiver Sichtregel. Keine verborgenen Funde oder späteren Kartenfunktionen vorwegnehmen. |
| 12 | Kampf- und Raummeldungen | Prüfe Raumeintritt, Gegner, Verstärkung, Räumung und schnell aufeinanderfolgende Meldungen. Bewahre Dauer und Priorität. Vermeide stehen bleibende Texte und übergroße Einblendungen vor dem Helden. |
| 13 | Fundmeldung und Beutestand | Unterscheide gerade erhaltene Funde und mitgeführten Gesamtbestand. Prüfe lange Kombinationen mit Ausrüstung und Befreiungen neben der Karte. Nutze die bestehenden Fundinformationen genau einmal je vorgesehener Anzeige. |
| 14 | Steuerung und Hilfe | Gliedere die bestehenden Hinweise für Bewegung, Maus, Schild, Stoß, Ausweichen und Einsatzaktionen. Zeige nur im jeweiligen Modus gültige Tasten, etwa Neustart im eigenständigen Einsatz. |
| 15 | Rückkehr-Ritual | Zeige Taste, Dauer und Haltefortschritt passend zum tatsächlichen Kreis. Prüfe Start außerhalb, Eintritt, Pause beim Austritt, erneuten Eintritt und Abschluss unter Beschuss. |
| 16 | Einsatzende und Weiter | Unterscheide Erfolg, Tod, Rückruf und Weltende. Zeige die tatsächliche Ausbeute und die gültige Folgeaktion. Prüfe den zusätzlichen Hinweis der Hauptszene und die Rückkehr zur Basis. |
| 17 | Fehlerhinweise | Prüfe längere Hinweise zu Fehlstart, abgelehntem Ergebnis oder Speicherfehler anhand vorhandener, sicher reproduzierbarer Fälle. Erhalte den vollständigen Grund und die angebotene Handlung. Schütze echte Spielstände. |

## Darstellung und Bedienung

- Prüfe die [Projekteinstellungen](../../../../project.godot). Ausgangspunkt sind 1600 × 900 mit `canvas_items` und `expand`. Vergleiche zusätzlich 1280 × 720, 1920 × 1080 sowie ein abweichendes Seitenverhältnis, etwa 1280 × 960 oder 2560 × 1080. Ändere das Fenster während des Einsatzes. Unterscheide physische Fenstergröße und logische Fläche.
- Prüfe Abstände, Schriftgröße, Umlaute, Dezimalkomma, Iconkonturen, abgeschnittene Texte, Kontrast vor Glut und Schatten sowie Bewegung bei wechselnder Ziffernzahl. Vergleiche die belegten Flächen von Text und Symbolen im gerenderten Bild. Prüfe die im Einsatztest geforderte einzeilige Fundmeldung bei 1600 Pixeln ohne Überschneidung mit Karte oder Hinweis.
- Prüfe jede freigeschaltete Fähigkeit für sich und gemeinsam mit den übrigen erreichbaren Belegungen. Prüfe auch einen Helden ohne Zusatzfähigkeiten. Verwende die echte Aktionszuordnung, keine Nummerierung nach sichtbarer Reihenfolge.
- Ziele durch die Ränder der sichtbaren Anzeigen und löse dort die zulässigen Mausaktionen aus. Prüfe Tastatur, Fokus und Wechsel zurück zur Basis. Kontrolliere, dass dekorative Ebenen keine Eingaben abfangen und bestehende Bedienelemente erreichbar bleiben.

## Zusammenspiel

Zeige die folgenden Abläufe ungeschnitten bei normalem Tempo. Ordne jeder beauftragten Anzeige die zugehörigen Zeitstellen zu. Kennzeichne nicht erreichbare Zustände und fehlende Belege.

1. Kämpfe gegen mehrere Gegner. Zeige Schaden, Glutgewinn, Fähigkeit, Glutmangel, Abklingzeit, Parade und Konter. Prüfe die Lesbarkeit bei Kamerabewegung, Trefferstopp und überlagerten Gegnerbalken.
2. Zeige Verstärkung, letzten Treffer, Heilung, Fundmeldung, offene Ausgänge und schnellen Raumwechsel. Vergleiche Karte, Raumstatus und getragene Beute beim Rückweg. Achte auf veraltete Hinweise, Textsprünge und verdeckte Gegner.
3. Starte unmittelbar nach der Räumung das Ritual. Zeige Eintritt und Austritt aus dem Kreis unter Angriffen. Prüfe gleichzeitig Zeit, Warnflächen, Schild und Ressourcen.
4. Vergleiche Erfolg und Tod mit Rückkehr zur Basis im eingebetteten Einsatz und Neustart im eigenständigen Einsatz. Prüfe den Wechsel zwischen Ergebnis, Fehlermeldung und gültiger Handlung soweit erreichbar. Nutze für Fehlerfälle sichere Testdaten, keine absichtlich beschädigten Nutzerdaten.
