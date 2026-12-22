---
name: hellbound-hud
description: Ersetze oder überarbeite Platzhalter der Benutzeroberfläche und des HUD im Hölleneinsatz von Hellbound in Godot. Für Lebens- und Glutanzeigen, Fähigkeiten, Schild, Gegnerbalken, Einsatzstatus, Minikarte, Meldungen, Bedienhinweise, Ritualfortschritt und Ergebnisanzeige. Lass jede Anzeige einzeln und anschließend das Zusammenspiel in Bewegung unabhängig prüfen und nachbessern. Auch für Rückmeldungen zu vorgelegten Fassungen. Bei Bestandsaufnahme, Prompt-Entwurf, Beratung oder reinem Review keine Umsetzung starten.
---

# Hellbound Benutzeroberfläche und HUD

Du bist der **Umsetzer**. Nur du änderst Dateien. Beauftrage ein unabhängiges Review-LLM und bessere die Fassungen selbstständig nach. Die Abnahme bleibt beim Inhaber.

## Bestand und Umfang

1. Lies [AGENTS.md](../../../AGENTS.md) samt Pflichtlektüre. Prüfe Arbeitsstand, einschlägige Tickets, lokale Schriften, Symbole, Themes und Lizenzen. Schütze laufende Änderungen anderer. Sichere Ausgangsstand und später den besten geprüften Stand samt Abhängigkeiten.
2. Gleiche die [Anzeigen und Prüffälle](references/hud.md) mit der aktuellen Spielfassung ab. Prüfe beim Gesamtauftrag alle Zeilen, bei Teilaufträgen die betroffenen. Unterscheide sichtbare Provisorien von bereits ausgearbeiteten Elementen. Behalte stimmige Lösungen bei und begründe Änderungen an ihnen mit belegten Mängeln. Bei Rückmeldung starte mit der zuletzt vorgelegten Fassung und ergänze den Änderungswunsch als Prüfkriterium.
3. Verfolge für jede Anzeige Datenquelle, Auslöser, Sichtbarkeit, Dauer und Ende. Nimm die tatsächlichen Abläufe vor der Änderung mit festem Seed, Spielstand, Eingaben, Fenstermaßen und Grafikeinstellungen auf. Prüfe den eigenständigen und den in die Hauptszene eingebetteten Hölleneinsatz.

## Im Spiel gestalten

- Ersetze die Platzhalter direkt im laufenden Spiel. Nutze Godot 4.7 mit typisiertem GDScript. Arbeite in kleinen startfähigen Schritten. Verwende passende bestehende Controls, Theme-Varianten, Container und Anker. Begrenze neue Stile auf den beauftragten Bereich. Erzeuge dauerhafte Anzeigen einmal und aktualisiere sie aus den bestehenden Zuständen.
- Mache Leben, Ressourcen und zeitkritische Aktionen auf einen Blick lesbar. Ordne dauerhaft sichtbare Informationen an den Rändern an. Halte die Sicht auf Held, Gegner, Bodenwarnungen und Ausgänge frei. Gestalte zusammengehörige Elemente mit gemeinsamer Typografie, Symbolsprache und Abständen. Nutze Kontrast, Form, Text und Farbe gemeinsam.
- Zeige den gültigen Zustand sofort. Animiere ergänzende Akzente kurz und ruhig. Zahlen, Füllstand, Abklingzeit und Eingabefenster müssen zum selben Spielzustand gehören. Unterscheide Spielzeit und Echtzeit beim Trefferstopp. Ersetze überholte Hinweise sofort und räume laufende Animationen beim Wechsel auf.
- Erhalte Texte, Zahlenformate, Informationsfreigaben, Tasten, Mausziel, Fokus, Spielregeln und Zufallsfolgen. Rein visuelle Controls dürfen keine Eingaben abfangen. Zeige nur vorhandene Funktionen. Bewahre die Darstellung anderer Spielmodi bei gemeinsamem Code. Beschränke Änderungen bei Funden, Ritual und Kampfeffekten auf deren HUD. Verändere die Darstellung in der Spielwelt nur im beauftragten Umfang.
- Arbeite lokal, pro Auftrag und Fassung unter `.godot/`. Beachte die Projektregeln für bleibende Assets, Lizenzen und Git. Externe Uploads und kostenpflichtige Versuche brauchen eine entsprechende Freigabe. Ein Kostenlimit gilt für alle Runden zusammen.

## Pro Fassung prüfen

- Wiederhole die [Sicht- und Funktionsprüfungen](references/hud.md#darstellung-und-bedienung) im gerenderten Spiel. Zeige aus der Spielkamera vollständige, unbeschnittene Ansichten und Übergänge in normalem Tempo. Verwende Ausschnitte nur ergänzend. Gemeinsame Clips brauchen Zeitstellen für jede Anzeige. Der Kopfmodus liefert keinen Sichtnachweis.
- Vergleiche bei kritischen Wechseln im selben Durchlauf sichtbaren Zustand und Quelldaten mit Bildnummer oder Spielzeit. Prüfe unter Last auch Bildzeiten, unerwartete Neuanordnung und verbleibende Knoten nach mehreren Raumwechseln. Miss die Leistung in Echtzeit.
- Führe gemäß [AGENTS.md](../../../AGENTS.md) Skriptprüfung, Projektstart und bestehende Tests für Kampf und Hölleneinsatz aus. Prüfe bei gemeinsam genutzten Abläufen auch Verteidigung und Hauptszene. Kontrolliere die Ausgabe auch bei Exit-Code 0. Bewahre den Aussagewert der Tests und prüfe die tatsächlich sichtbaren Elemente.

## Unabhängige Prüfung und Korrekturen

Starte über `spawn_agent` mit `fork_turns="none"` einen unabhängigen Reviewer. Erteile für jede Fassung jeder Anzeige einen separaten Auftrag nach [Reviewauftrag](references/review.md). Derselbe Reviewer darf sie nacheinander bearbeiten. Übergib den Pfad zur Reviewdatei, genau einen Prüfgegenstand, Fassung, Zähler, geschützte Merkmale, Prüffälle, Vergleichsstände, Belege mit Zeitstellen und technische Befunde. Lass deine Selbsteinschätzung weg. Halte die Fassung bis zum Urteil unverändert.

### Einzelprüfung

- Führe pro beauftragter Zeile einen eigenen Eintrag im Arbeitsordner mit Nummer, aktueller und bester Fassung, Beleg, Urteil, offenem Befund und Korrekturzahl. Jede Anzeige erhält **eine Erstprüfung bei 0/6 und bis zu sechs eigene Korrekturrunden**. Prüfe jede geänderte Fassung erneut einzeln, auch bei 6/6. Prüfe beibehaltene Elemente im neuen Umfeld. Die Zähler werden weder geteilt noch übertragen oder bei Wiederaufnahme desselben Auftrags zurückgesetzt.
- Bei **NACHBESSERN** behebe den wichtigsten belegten Mangel. Lege die geänderte Fassung mit um eins erhöhtem Zähler erneut vor. Bei Rückschritten setze am besten Stand mit einem anderen Ansatz an. Bei **UNGEPRÜFT** ergänze die Belege. Eine reine Nachaufnahme oder Nachprüfung ohne Änderung kostet keine Runde.
- Bei **VORLAGE** sichere den Stand. Bleibt ein Bereich nach der sechsten Korrektur offen, sichere den besten Stand, nenne den Grund und bearbeite die übrigen Bereiche weiter.

### Zusammenspiel

- Lass anschließend die [Spielabläufe](references/hud.md#zusammenspiel) im eingebauten Stand unabhängig prüfen. Zeige alle Anzeigen im Kontext. Prüfe bei Teilaufträgen den Anschluss an die übrige Oberfläche. Prüfe das mögliche Zusammenspiel auch bei offenen Einzelpunkten.
- Das Zusammenspiel erhält **eine eigene Erstprüfung und bis zu sechs zusätzliche Korrekturrunden insgesamt**. Wende dieselben Urteile an. Behebe störende Übergänge, Überlagerungen und widersprüchliche Signale an der Ursache. Wiederhole die betroffenen Folgen, prüfe die übrigen auf Rückschritte und hole nach jeder Korrektur ein neues Gesamturteil ein.
- Reine Anpassungen des Zusammenspiels belasten nur dessen Zähler. Ändert sich auch eine bereits geprüfte Anzeige für sich, etwa durch ein gemeinsames Theme, verfällt ihr Urteil. Zähle die Änderung bei jeder tatsächlich geänderten Anzeige und lasse sie vor dem Gesamturteil erneut einzeln prüfen. Bei ausgeschöpftem Zähler bewahre den besten Stand der Anzeige. Umgehe die Grenze nicht durch Umbenennung.

## Übergabe

Melde **VORLAGE** nur bei entsprechendem Urteil für alle beauftragten Anzeigen und das Zusammenspiel sowie bestandenen technischen Pflichtprüfungen. Andernfalls melde **offen** mit konkretem Grund. Zeige einen kurzen lokalen Clip aus der Spielkamera mit Vorher-Nachher-Vergleich, Zeitstellen und ungeschnittenen Folgen. Nenne geprüfte Fenstergrößen, Urteil und Korrekturzahl je Anzeige und für das Zusammenspiel.

Die Abnahme und die Ticketstatus `done` und `closed_no_go` bleiben beim Inhaber. Befolge die Aufräumregeln in [AGENTS.md](../../../AGENTS.md) nach jeder Runde und nach ausdrücklicher Abnahme, auch in einer späteren Nachricht. Bewahre bis dahin Ausgangsstand, besten Stand und nötige Belege. Prüfe die finale Vorschau am Zielort.
