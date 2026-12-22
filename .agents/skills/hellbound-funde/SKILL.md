---
name: hellbound-funde
description: Ersetze oder überarbeite visuelle Platzhalter für Funde und Interaktionen im Hölleneinsatz von Hellbound. Für Energie, Erz, Ausrüstung, automatische Aufnahme, Befreiung aus Ketten, Fundanzeigen und Rückkehr-Ritual in Godot. Lass jeden Bereich einzeln und anschließend die zusammenhängenden Abläufe unabhängig in Bewegung prüfen und nachbessern. Auch für Änderungswünsche nach der Sichtung. Bei Bestandsaufnahme, Beratung, Prompt-Entwurf oder reinem Review keine Umsetzung starten.
---

# Hellbound Funde und Interaktionen

Du bist der **Umsetzer**. Nur du änderst Dateien. Beauftrage ein unabhängiges Review-LLM und bessere die Fassungen selbstständig nach. Die Abnahme bleibt beim Inhaber.

## Auftrag vorbereiten

1. Lies [AGENTS.md](../../../AGENTS.md) samt Pflichtlektüre. Prüfe Arbeitsstand, einschlägige Tickets, vorhandene Szenen und Lizenzen. Schütze laufende Änderungen anderer. Sichere Ausgangsstand und später die beste geprüfte Fassung mit allen Abhängigkeiten.
2. Gleiche die [Einzelbereiche und Prüffälle](references/funde.md) mit dem aktuellen Spiel ab. Beim Gesamtauftrag gelten alle Zeilen, bei Teilaufträgen die betroffenen. Bei Rückmeldung starte mit der zuletzt vorgelegten Fassung und ergänze den Änderungswunsch als Prüfkriterium.
3. Verfolge für jeden Fund, wann er feststeht, wann der Spieler davon erfahren darf, wann er ihn mitführt und was tatsächlich am Thron ankommt. Prüfe die Verwendung im eigenständigen und im eingebetteten Einsatz. Nimm die betroffenen Abläufe vor der ersten Änderung aus der Spielkamera auf.

## In Godot umsetzen

- Arbeite in kleinen startfähigen Schritten mit Godot 4.7 und typisiertem GDScript. Ersetze die sichtbaren Provisorien direkt im spielbaren Einsatz. Nutze passende bestehende Modelle, Szenen, Materialien, Shader und Animationen weiter. Die abgenommenen Figuren in Ketten samt Ruhebewegungen bleiben erhalten. Bewahre die Grundformen für den Betrieb ohne Assets und lege Ladefehler offen.
- Unterscheide Fundarten durch Form, Material und Bewegung, auch bei gedämpftem Licht. Verankere Effekte am tatsächlichen Fundort, an der Kette oder am Helden. Gestalte kurze, gut lesbare Übergänge. Vermeide Verwechslungen mit Geschossen, Angriffsflächen, Heilung oder der Raumdekoration. Prüfe Sichtbarkeit bei mehreren gleichzeitigen Funden.
- Binde die Darstellung an bestehende Ereignisse. Eine Animation darf weder Guthaben buchen noch Eingaben, Raumwechsel, Tore, Wellen, Heilung oder Einsatzende verzögern. Erhalte automatische Aufnahme, Informationsstand, Radius, Kollisionen, Inventar, Fundwahrscheinlichkeiten und Regeln bei Tod und Rückkehr. Füge keine Aufhebetaste, Interaktionspflicht, neuen Gegenstände oder vorgezogenen Ticketfunktionen hinzu.
- Verändere keine Zufallsfolge für Kampf, Beute oder Karte. Nutze für optische Variation einen eigenen reproduzierbaren Seed. Begrenze gleichzeitig aktive Partikel und Lichter. Beende Effekte und Verbindungen beim Raumwechsel, Tod und Neustart sauber. Halte die Verteidigung bei gemeinsamem Code unverändert.
- Arbeite lokal, pro Auftrag und Fassung unter `.godot/`. Beachte die Projektregeln für bleibende Assets, Lizenzen und Git. Externe Uploads und kostenpflichtige Versuche brauchen eine entsprechende Freigabe. Ein Kostenlimit gilt für alle Runden zusammen.

## Pro Fassung prüfen

- Wiederhole die [Prüffälle](references/funde.md) mit gleichen Seeds, Spielständen, Eingaben, Kameras und Grafikeinstellungen. Zeige die echte Spielsituation mit Assets bei normalem Tempo und bei Bedarf zusätzlich bildweise. Benenne pro Bereich die Zeitstellen mit Vorlauf, Auslösung und Ende. Der Kopfmodus liefert keinen Sichtnachweis.
- Protokolliere im selben Durchlauf die relevanten Ereignisse mit Bildnummer oder Spielzeit. Vergleiche Fundwerte, Freigabe, Anzeigen, Ritualfortschritt und Ausgang mit dem Ausgangsstand. Prüfe bei mehreren Funden und schnellen Wechseln auch Bildzeiten, Renderfehler und zurückbleibende Objekte. Vergleiche die Leistung in Echtzeit.
- Führe gemäß [AGENTS.md](../../../AGENTS.md) die Skriptprüfung, den Projektstart und den vorhandenen Test des Hölleneinsatzes aus. Prüfe bei betroffenen gemeinsamen Abläufen auch Verteidigung, Kampf und Hauptszene. Kontrolliere die Ausgabe auch bei Exit-Code 0. Schwäche keine Prüfungen ab.

## Unabhängige Prüfung und Korrekturen

Starte über `spawn_agent` mit `fork_turns="none"` einen unabhängigen Reviewer. Erteile für jede Fassung jedes Bereichs einen separaten Auftrag nach [Reviewauftrag](references/review.md). Derselbe Reviewer darf sie nacheinander bearbeiten. Übergib ihm den Pfad zur Reviewdatei, genau einen Prüfgegenstand, Fassung, Zähler, geschützte Merkmale, Prüffälle, Vergleichsstände, Belege mit Zeitstellen und technische Befunde. Lass deine Selbsteinschätzung weg. Halte die Fassung bis zum Urteil unverändert.

### Einzelprüfung

- Führe pro beauftragter Zeile einen eigenen Eintrag im Arbeitsordner mit Nummer, aktueller und bester Fassung, Beleg, Urteil, offenem Befund und Korrekturzahl. Jeder Bereich erhält **eine Erstprüfung bei 0/6 und bis zu sechs eigene Korrekturrunden**. Prüfe jede geänderte Fassung erneut einzeln, auch bei 6/6. Kein Zusammenlegen, Übertragen oder Zurücksetzen von Zählern bei Einbau oder Wiederaufnahme desselben Auftrags.
- Bei **NACHBESSERN** behebe den wichtigsten belegten Mangel. Lege die geänderte Fassung mit um eins erhöhtem Zähler erneut vor. Bei Rückschritten setze am besten Stand mit einem anderen Ansatz an. Bei **UNGEPRÜFT** ergänze die Belege. Eine reine Nachaufnahme oder Nachprüfung ohne Änderung kostet keine Runde.
- Bei **VORLAGE** sichere den Stand. Bleibt ein Bereich nach der sechsten Korrektur offen, sichere den besten Stand, nenne den Grund und bearbeite die übrigen Bereiche weiter.

### Zusammenspiel

- Lass anschließend die [zusammenhängenden Spielabläufe](references/funde.md#zusammenspiel) im eingebauten Stand unabhängig prüfen. Zeige jeden Bereich im Kontext und bei Teilaufträgen den Anschluss an die vorhandenen Abläufe. Prüfe das mögliche Zusammenspiel auch bei offenen Einzelpunkten.
- Das Zusammenspiel erhält **eine eigene Erstprüfung und bis zu sechs zusätzliche Korrekturrunden insgesamt**. Wende dieselben Urteile an. Behebe störende Übergänge, widersprüchliche Signale und Überlagerungen an der Ursache. Wiederhole die betroffenen Folgen, prüfe die übrigen auf Rückschritte und hole nach jeder Korrektur ein neues Gesamturteil ein.
- Reine Anpassungen des Zusammenspiels belasten nur dessen Zähler. Ändert sich auch ein bereits geprüfter Bereich für sich, verfällt sein Urteil. Zähle die Änderung bei jedem tatsächlich geänderten Bereich und lasse ihn vor dem Gesamturteil erneut einzeln prüfen. Bei ausgeschöpftem Zähler bewahre den besten Stand dieses Bereichs. Umgehe die Grenze nicht durch Umbenennung.

## Übergabe

Melde **VORLAGE** nur bei entsprechendem Urteil für alle eingebauten Einzelbereiche und das Zusammenspiel sowie bestandenen technischen Pflichtprüfungen. Andernfalls melde **offen** mit konkretem Grund. Zeige einen kurzen lokalen Clip aus der Spielkamera mit Vorher-Nachher-Vergleich, Zeitstellen und ungeschnittenen Folgen. Nenne je Bereich und für das Zusammenspiel knapp Urteil und Korrekturzahl.

Die Abnahme und die Ticketstatus `done` und `closed_no_go` bleiben beim Inhaber. Befolge die Aufräumregeln in [AGENTS.md](../../../AGENTS.md) nach jeder Runde und nach ausdrücklicher Abnahme, auch in einer späteren Nachricht. Bewahre bis dahin Ausgangsstand, besten Stand und nötige Belege. Prüfe die finale Vorschau am Zielort.
