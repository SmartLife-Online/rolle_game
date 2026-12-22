# Höllenräume und Umgebung

## Einstieg in den aktuellen Spielstand

- [Raumkarte](../../../../spiel/raumkarte.gd) und [Kampfwerte](../../../../kampf_probe/kampf_werte.gd) bestimmen Maße, Säulen, freie Wege und Bauteile. Lies die Werte zur Laufzeit aus. Wähle für den Vergleich mindestens einen kleinen und einen großen Raum, unterschiedlich viele Säulen und Wandstücke, die kein ganzes Vielfaches eines Moduls lang sind.
- [Kampf-Probe](../../../../kampf_probe/kampf_probe.gd) baut Umgebung, Boden, Wände, Säulen und Feuer. Prüfe `_baue_umgebung`, `_baue_raum`, `_baue_block` und `baue_raum_neu`. Der [Hölleneinsatz](../../../../spiel/hoellen_einsatz.gd) ergänzt Öffnungen und Schilder und steuert Tore und Wechsel. Beachte den [Verteidigungseinsatz](../../../../spiel/verteidigungs_einsatz.gd) bei gemeinsam genutztem Code.
- Der [Einsatztest](../../../../tests/test_hoellen_einsatz.gd) prüft unter anderem die Kollisionsquader und liest das sichtbare `Label3D` am Tor. Integriere die echte Anzeige ins Bauwerk. Verzichte auf unsichtbare Duplikate für Tests. Respektiere die aktuelle Auskunft von `_raum_text` auch bei Änderungen durch spätere Tickets.

## Einzelbereiche

Jede Nummer erhält ein eigenes Urteil. Die Beispiele beschreiben gestalterische Möglichkeiten. Entscheidend ist das sichtbare Ergebnis im Spiel.

| Nr. | Bereich | Ziel und Prüfung |
| --- | --- | --- |
| 1 | Boden | Brich das wiederkehrende Fliesenraster durch ruhige Plattenvarianten, Fugen und abgenutzte Kanten auf. Prüfe Nähte, Flimmern und den Anschluss unter Wänden und Schwellen. Bodenwarnungen bleiben eindeutig. |
| 2 | Wände | Gliedere Sockel, Mauerwerk, Abschlüsse und Ecken. Prüfe kurze Reststücke neben Toren und die Sicht auf den Helden direkt hinter der Vorderwand. |
| 3 | Säulen | Gib Fuß, Schaft und Abschluss eine klare Silhouette, die zur Kollisionsfläche passt. Laufe beidseitig knapp vorbei. Prüfe Gegner und Angriffe hinter den Säulen. |
| 4 | Feuerschalen | Ersetze die einfachen Zylinder durch glaubwürdig abgestützte, hitzegeschwärzte Becken. Prüfe Bodenhaftung, Blickwinkel und Abstand zu Wänden, Laufwegen und Funden in den Ecken. |
| 5 | Feuer | Ersetze die Leuchtkugeln durch am Brennstoff verankerte, aufsteigende und auslaufende Flammen. Prüfe mehrere Zyklen, Lichtreaktion, voneinander unabhängige Bewegung und den Unterschied zu Kampfzaubern. |
| 6 | Geschlossene Tore | Ersetze die roten Quader durch klar gesperrte, in die Wand eingelassene Tore. Zeige Rahmen, Schwelle und Verschluss aus allen vorkommenden Richtungen. Wände ohne Ausgang müssen sich klar von Toren unterscheiden. |
| 7 | Öffnen und Schließen | Kopple den sichtbaren Zustandswechsel an `_setze_tore`. Ab Freigabe ist der Durchgang sichtbar frei, ab Sperre klar geschlossen. Lasse Bewegung im Rahmen ausklingen. Prüfe sofortiges Durchqueren und Ritualbeginn direkt am Tor. |
| 8 | Ausgangsschilder | Gestalte eine zum Tor gehörende Beschriftung mit gutem Kontrast und klarer Zuordnung. Prüfe unbekannte und geräumte Nachbarräume auch bei offenem Tor. Bewahre Text und Informationsstand. |
| 9 | Raumwechsel | Verbinde Austritt, Schwelle und gegenüberliegenden Eintritt visuell. Prüfe `_durchschritten`, Neuaufbau und `_stelle_held` bildweise. Erhalte Orientierung und Steuermöglichkeit ohne Schwarzbild, zusätzliche Wartezeit oder flackernden Altbestand. |
| 10 | Raumgestaltung | Gib Räumen unterscheidbare architektonische Merkmale, etwa unterschiedliche Wandfelder, Strebepfeiler oder Schmiedespuren. Vergleiche mehrere Räume und den Rückweg bei gleichem Seed. Bewahre Grundriss und freie Wege. |
| 11 | Beleuchtung | Stimme kühles Grundlicht, warme Feuerstellen, Kontakt zum Boden, Schatten und Glühen aufeinander ab. Prüfe die dunkelste Ecke und helle Zauber gleichzeitig, auch beim Wechsel. |
| 12 | Nebel | Schaffe räumliche Tiefe jenseits der Kampffläche. Prüfe Kontrast an naher und ferner Wand, an Toren und im Gefecht. Vermeide grauen Schleier und abrupte Dichtesprünge. |
| 13 | Raumdekoration | Setze sparsame Details wie Eisenbeschläge, Ketten oder Schutt an die Ränder. Keine scheinbaren Beutestücke, falschen Wege oder Hinweise auf verborgene Funde. Prüfe Fundplätze, Ankunft und Gegneraufstellung. |

## Zusammenspiel

Zeige die folgenden Situationen aus der normalen Kamera mit unverändertem Spieltempo. Nutze passende echte Spielstände und ordne alle beauftragten Bereiche den Zeitstellen zu.

1. Durchquere einen engen und einen weiten Raum. Laufe nah an Vorderwand, Säule und Feuerschale vorbei. Prüfe Silhouetten, Bodenkontakt, Fugen, Schatten und ob ein Weg optisch so breit wirkt, wie er begehbar ist.
2. Kämpfe am Rand und in der Mitte. Zeige helle Heldeneffekte zusammen mit gegnerischen Warnflächen, Geschossen und Feuer. Prüfe auch das Erkennen von Funden und befreibaren Figuren.
3. Zeige den letzten Treffer, die Freigabe der Ausgänge, das Schild, den sofortigen Durchgang im Lauf oder per Rolle und die Ankunft im nächsten Raum in einer ungeschnittenen Folge. Prüfe jede erreichbare Wandrichtung und den Rückweg in einen geräumten Raum.
4. Beginne das Rückkehr-Ritual an einem offenen Tor. Prüfe, ob sichtbare Sperre, Heldenposition und Kollisionszustand zusammenpassen und der Kampf lesbar bleibt.
5. Wiederhole Wechsel und Rückkehr. Vergleiche Dekoration und Licht desselben Raums, Bildzeiten, Zahl der aktiven Raumobjekte und laufende Animationen. Prüfe auch den nächsten Einsatz auf Reste. Kennzeichne nicht erreichbare Situationen ausdrücklich.
