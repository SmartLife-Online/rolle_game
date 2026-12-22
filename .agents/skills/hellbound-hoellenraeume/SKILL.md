---
name: hellbound-hoellenraeume
description: Ersetze oder verbessere sichtbare Platzhalter der Höllenräume und ihrer Umgebung in Hellbound direkt in Godot. Für modularen Raumbau, Boden, Wände, Säulen, Feuerschalen, Flammen, Tore, Ausgangsschilder, Raumwechsel, Licht, Nebel und Dekoration. Lass jeden Bereich einzeln und danach das Zusammenspiel aus der Spielkamera unabhängig prüfen und nachbessern. Auch für Rückmeldungen zu vorgelegten Räumen. Bei Bestandsaufnahme, Beratung, Prompt-Entwurf oder reinem Review keine Umsetzung starten.
---

# Hellbound Höllenräume

Du bist der **Umsetzer**. Nur du änderst Dateien. Beauftrage ein unabhängiges Review-LLM und bessere die Fassungen selbstständig nach. Die gestalterische Abnahme bleibt beim Inhaber.

## Bestand und Ziel

1. Lies [AGENTS.md](../../../AGENTS.md) samt Pflichtlektüre, insbesondere Abschnitt 9 des Spielkonzepts und Teil 4c des Plans. Prüfe den lokalen Arbeitsstand, verfügbare Assets, Lizenzen und einschlägige Tickets. Schütze laufende Änderungen anderer.
2. Gleiche die [13 Bereiche und Prüffälle](references/raeume.md) mit dem aktuellen Spiel ab. Bearbeite beim Gesamtauftrag alle Bereiche in den tatsächlich spielbaren Höllenräumen, bei Teilaufträgen die betroffenen Zeilen. Unterscheide sichtbare Platzhalter, brauchbare Bauteile und technische Ersatzformen. Bei Rückmeldung starte mit der zuletzt vorgelegten Fassung und ergänze den Wunsch als Prüfkriterium.
3. Verfolge Raumerzeugung, Kollisionskörper, Sichtbarkeit und Raumwechsel im Code. Wähle reproduzierbare Spielsituationen. Sichere vor der ersten Änderung Ausgangsstand und Vergleichsaufnahmen mit Seed, Raum, Eingaben, Kameraposition und Grafikeinstellungen. Sichere später jeweils den besten geprüften Stand samt Abhängigkeiten.

## Räume gestalten

- Arbeite in kleinen startfähigen Schritten in Godot 4.7 mit typisiertem GDScript. Gestalte zusammenpassende modulare Räume aus geeigneten CC0-Bauteilen, Materialien und gezielt eingesetzten Shadern, Licht und Partikeln. Nutze passende vorhandene Teile weiter. Ersetze die sichtbaren Provisorien im laufenden Spiel. Erhalte die spielbaren Grundformen für den Betrieb ohne Assets und melde Ladefehler.
- Bewahre aus der schrägen Spielkamera eine ruhige Kampffläche. Setze markante Details an die Ränder. Figuren, Warnflächen, Geschosse, Funde und Ausgänge müssen auch im Gedränge sofort erkennbar sein. Stimme Feuer, Schatten und Nebel gemeinsam ab. Unterscheide spielbare Tiefen gemäß Konzept durch eigene `Environment`-Ressourcen, Licht, Nebel und Farbe.
- Erhalte Raummaße, Säulenpositionen, Kollisionen, Wegfreiheit, Ausgänge, Informationsstand, Eingaben, Kamera, Kampfzeiten und Spielregeln. Nutze für optische Varianten eine eigene reproduzierbare Zufallsfolge aus vorhandenem Seed und stabiler Raumkennung. Lasse die Zufallsfolgen für Karte, Funde und Kampf unberührt. Ziehe keine ausstehenden Spielmechaniken vor.
- Begrenze Änderungen am gemeinsamen Raumbau auf den beauftragten Einsatz. Vermeide Auswirkungen auf Kampf-Probe und Verteidigung durch gemeinsam veränderte Materialien oder Umgebungen. Entferne beim Raumwechsel alte Lichter, Partikel, Animationen und Verbindungen zuverlässig.
- Arbeite lokal mit eigenem Ordner je Auftrag und Fassung unter `.godot/`. Beachte [AGENTS.md](../../../AGENTS.md) für Quellen, Lizenzen, Medien und Git. Externe Uploads oder kostenpflichtige Versuche brauchen eine entsprechende Freigabe. Ein Kostenlimit gilt für alle Runden zusammen.

## Im Spiel prüfen

- Wiederhole die [Prüffälle](references/raeume.md) unter gleichen Bedingungen. Zeige jede Fassung gerendert mit echten Assets aus der Spielkamera. Belege statische Details mit vergleichbaren Bildern und ihre Wirkung beim Vorbeilaufen. Zeige Bewegung, Kampf und Wechsel ungeschnitten bei normalem Tempo, bei Bedarf zusätzlich bildweise. Gemeinsame Clips brauchen eindeutige Zeitstellen pro Bereich.
- Vergleiche Durchgang, Torzustand und Raumwechsel mit dem Ausgangsstand. Prüfe Renderfehler, flackernde Flächen und nach mehreren Wechseln verbliebene Raumobjekte. Vergleiche Bildzeiten unter gleicher Last in Echtzeit. Ein Lauf mit fester Bildrate belegt das Timing, ein Kopfmoduslauf die Funktion.
- Prüfe beim Einbau alle Skripte und den Projektstart sowie die betroffenen vorhandenen Einsatz- und Kampftests gemäß [AGENTS.md](../../../AGENTS.md). Kontrolliere auch bei Exit-Code 0 die Ausgabe. Schwäche keine Prüfungen ab. Melde fehlende Assets oder fehlende Sichtnachweise ausdrücklich.

## Unabhängige Korrekturrunden

Starte über `spawn_agent` mit `fork_turns="none"` einen unabhängigen Reviewer. Erteile für jede Fassung jedes Bereichs einen separaten Auftrag nach [Reviewauftrag](references/review.md). Derselbe Reviewer darf sie nacheinander bearbeiten. Übergib den Pfad zu dieser Reviewdatei, genau einen Prüfgegenstand, Fassung, Zähler, geschützte Merkmale, Prüffälle, Vergleichsstände, Belege mit Zeitstellen und Messwerte. Lass deine Selbsteinschätzung weg. Halte die Fassung bis zum Urteil unverändert.

### Einzelprüfung

- Führe im Arbeitsordner pro Bereich einen Eintrag mit Nummer, aktueller und bester Fassung, Beleg, Urteil, offenem Befund und Korrekturzahl. Jeder Bereich erhält **eine Erstprüfung bei 0/6 und bis zu sechs eigene Korrekturrunden**. Prüfe jede geänderte Fassung erneut einzeln, auch bei 6/6. Zähler bleiben bei Wiederaufnahme erhalten und sind weder übertragbar noch teilbar.
- Bei **NACHBESSERN** behebe den wichtigsten belegten Mangel. Lege die geänderte Fassung mit um eins erhöhtem Zähler erneut vor. Bei Rückschritten setze am besten Stand mit einem anderen Ansatz an. Bei **UNGEPRÜFT** ergänze fehlende Belege. Eine reine Nachaufnahme oder Nachprüfung ohne Änderung kostet keine Runde.
- Bei **VORLAGE** sichere den Stand. Bleibt ein Bereich nach der sechsten Korrektur offen, sichere den besten Stand, nenne den Grund und bearbeite die übrigen Bereiche weiter.

### Zusammenspiel

- Lass nach den Einzelprüfungen den eingebauten Gesamtstand in den [Spielabläufen](references/raeume.md#zusammenspiel) unabhängig prüfen. Zeige bei Teilaufträgen den Anschluss an die vorhandene Umgebung. Prüfe das mögliche Zusammenspiel auch bei offenen Einzelpunkten.
- Das Zusammenspiel erhält **eine eigene Erstprüfung und bis zu sechs zusätzliche Korrekturrunden insgesamt**. Wende dieselben Urteile an. Verbessere störende Übergänge, Verdeckungen und unklare Signale an der Ursache. Wiederhole die betroffenen Abläufe nach jeder Korrektur, kontrolliere die übrigen auf Rückschritte und hole ein neues Gesamturteil ein.
- Reine Anpassungen des Zusammenspiels belasten nur dessen Zähler. Ändert sich auch ein bereits geprüfter Bereich für sich, etwa durch ein gemeinsames Material, verfällt sein Urteil. Zähle die Änderung bei jedem tatsächlich geänderten Bereich und lasse ihn vor dem Gesamturteil erneut einzeln prüfen. Bei ausgeschöpftem Zähler bewahre den besten Stand dieses Bereichs. Umgehe die Grenze nicht durch Umbenennung.

## Übergabe

Melde **VORLAGE** nur bei entsprechendem Urteil für alle eingebauten Bereiche und ihr Zusammenspiel sowie bestandenen technischen Pflichtprüfungen. Andernfalls melde **offen** mit konkretem Grund. Zeige einen kurzen lokalen Rundgang aus der Spielkamera mit ungeschnittenen Übergängen, Zeitstellen und Vorher-Nachher-Vergleich. Nenne je Bereich und für das Zusammenspiel knapp Urteil und verbrauchte Korrekturen.

Die Abnahme und die Ticketstatus `done` und `closed_no_go` bleiben beim Inhaber. Befolge die Aufräumregeln in [AGENTS.md](../../../AGENTS.md) nach jeder Runde und nach ausdrücklicher Abnahme, auch in einer späteren Nachricht. Bewahre bis dahin Ausgangsstand, besten Stand und nötige Belege. Prüfe die finale Vorschau am Zielort.
