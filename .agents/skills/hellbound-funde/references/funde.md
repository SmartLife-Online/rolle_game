# Funde und Interaktionen im Hölleneinsatz

## Spielzustände

- Die [Raumkarte](../../../../spiel/raumkarte.gd) ermittelt mögliche Funde. Im [Hölleneinsatz](../../../../spiel/hoellen_einsatz.gd) bestimmen erst `_teile_gefangene_zu`, `_zeige_offizier` und `_zeige_legende`, wer tatsächlich in Ketten erscheint. Verlasse dich auf die zugeteilten Figuren. Beachte abgelehnte Zuteilungen und bereits geräumte Räume.
- `_raum_geraeumt` verbucht die mitgeführten Funde automatisch und deaktiviert die gebundenen Figuren sofort. Verankere einen kurzen visuellen Übergang an der letzten sichtbaren Pose, bei Bedarf in einem eigenständigen, kurzlebigen Effekt. Vermeide doppelte Körper und den Eindruck, Befreite sterben. Behalte die Freigabe durch `_gib_raum_frei` im selben Spielschritt bei.
- `_beginne_ritual` startet das Halten. Die [gemeinsame Einsatzlogik](../../../../spiel/einsatz.gd) führt Kreis, Wellen und Fortschritt. `_schliesse_ab` lässt die [Welt](../../../../sim/welt.gd) über das Ergebnis entscheiden. Zeige den tatsächlichen Ausgang auch dann korrekt, wenn die Hauptszene den Einsatz direkt ablöst.
- Prüfe [Kampfwerte](../../../../kampf_probe/kampf_werte.gd) und [bestehende Einsatztests](../../../../tests/test_hoellen_einsatz.gd) für Modelle, Texte, Anzeigegrenzen, Phasen und Übergänge. Bewahre die tatsächlichen sichtbaren Anzeigen und ihre Informationen. Keine versteckten Duplikate für Tests.

## Einzelbereiche

Jede Nummer erhält ein eigenes Urteil. Die Gestaltungsbeispiele sind Vorschläge. Zeige die Fundart erst, sobald der Spielzustand die Information freigibt. Nutze bei Ausrüstung die tatsächlich vorhandenen Seltenheitsstufen und prüfe jede davon je Gegenstandsart.

| Nr. | Bereich | Ziel und Prüfung |
| --- | --- | --- |
| 1 | Energie | Etwa ein kurzer, gerichteter Strom zum Helden. Auch in einem Raum ohne weitere Funde erkennbar. Vom Heilen nach dem Kampf und der Glut im Kampf unterscheiden. |
| 2 | Erz | Erkennbarer schwerer Mineralfund mit Bruchflächen und metallischen Einschlüssen. Bei null Erz kein Signal. Energie und Erz auch gleichzeitig unterscheiden. |
| 3 | Waffe | Klar lesbares Waffensymbol oder Fundmodell. Vermeide Verwechslung mit einem fliegenden Angriff oder sofortigem Waffenwechsel. |
| 4 | Rüstung | Brust- und Schulterform auch in kleiner Darstellung lesbar. Keine Änderung der getragenen Montur vortäuschen. |
| 5 | Helm | Kopfteil durch charakteristische Kontur deutlich von Rüstung und Gegnerköpfen abheben. |
| 6 | Amulett | Anhänger mit klarer Fassung. Auch bei kleinen Abmessungen von Erz und Energie unterscheidbar. |
| 7 | Gefangene | Bewahre kniende Haltung und Atembewegung vor der Befreiung. Lasse die Fessel sichtbar nachgeben. Die Gruppe besteht aus lebenden Menschen. Zeige die echte Anzahl, ohne für jeden Menschen ein Modell zu erzeugen. |
| 8 | Geisteroffizier | Erhalte Rangwinkel, Kragen und Geisterwacht. Löse die Bindung an den Ketten mit eigener, gut lesbarer Geisterbewegung. |
| 9 | Alvar | Erhalte Flügelschwert und Seelenwacht. Gestalte die Befreiung als erkennbaren Moment für den Kameraden. Prüfe den Unterschied zum Offizier auch bei gemeinsamem Auftreten. |
| 10 | Automatische Aufnahme | Verbinde den letzten Treffer mit der Aufnahme aller tatsächlichen Funde. Der Spieler erkennt die Richtung und den Abschluss, auch wenn er schon läuft. Kein Signal für liegen gebliebene, manuell abzuholende Beute. |
| 11 | Fundmeldung und getragene Beute | Unterscheide den Zugewinn dieses Raums vom Gesamtbestand. Prüfe längste Kombination, Platz, Seltenheit und Mengen. Meldung, Karte, Hilfe und Ritualhinweis bleiben lesbar. |
| 12 | Ritualbeginn und Kreis | Gestalte die einfachen Bodenflächen etwa als in den Stein eingelassene Zeichen. Zeige die tatsächliche Haltegrenze ab Aktivierung sofort und eindeutig, auch wenn der Held außerhalb startet. |
| 13 | Halten und Fortschritt | Zeige den Anteil aus `gehalten` und `halte_dauer` getrennt vom festen Radius. Außerhalb pausiert der Fortschritt, Wellen laufen weiter. Zeige Pause und Fortsetzung auch ohne Farbunterschied. |
| 14 | Rückkehr und Ergebnis | Unterscheide erfolgreiche Rückkehr, Tod, Rückruf und Weltende. Zeige nur tatsächlich angekommene Mengen, Personen und Gegenstände als gesichert. Prüfe den Übergang zur Ergebnisanzeige ohne zusätzliche Wartezeit. |

## Zusammenspiel

Nimm mit festen Seeds und geeigneten Spielständen ungeschnittene Folgen bei normalem Spieltempo auf. Vermerke die Zeitstellen für sämtliche beauftragten Bereiche.

1. Zeige den letzten Treffer, die Heilung, den Energiegewinn und offene Tore in einem Raum ohne Zusatzfund. Vergleiche einen Raum mit Erz, Ausrüstung und Befreiung. Prüfe die Reihenfolge bei gleichzeitigen Effekten und die Lesbarkeit vor dunklen Wänden und Feuer.
2. Zeige den Übergang aus der Ruhebewegung jeder Figur zur Befreiung. Prüfe auch das Zusammentreffen mehrerer Fundarten. Die Wache eines Geistes darf weder als Gegner noch als neu erschienene Kampfverstärkung wirken.
3. Nimm sofort einen Ausgang und kehre zurück. Prüfe das Entfernen alter Effekte und dass sich Funde, Gutschrift und Befreiung nicht wiederholen. Zeige auch einen Fall ohne Zuteilung trotz möglichem Fund.
4. Starte das Ritual unmittelbar nach der Räumung am offenen Tor. Zeige Sperre, Weg zum Kreis, Eintritt, Austritt, erneuten Eintritt und Abschluss unter Angriffen. Prüfe die Kreisgrenze bei gegnerischen Warnflächen und hellen Heldeneffekten.
5. Vergleiche erfolgreiche Rückkehr mit Tod im Kampf und im Ritual. Prüfe auch Rückruf, Weltende und Neustart, soweit erreichbar. Vergleiche getragene und eingetroffene Beute mit den Spielwerten. Kennzeichne fehlende Belege und benenne regelbedingt unmögliche Kombinationen.
