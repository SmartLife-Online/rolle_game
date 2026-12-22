---
name: hellbound-audio
description: Ersetze oder überarbeite akustische Platzhalter im Hölleneinsatz von Hellbound in Godot. Für Soundeffekte, Kampfgeräusche, Dämonenstimmen, Raumklang, Funde, Rückkehr-Ritual, Musik, Übergänge und Mischung. Lass jeden Klang und jedes Musikstück einzeln sowie die gesamte Mischung im Spiel unabhängig anhören und nachbessern. Auch für Rückmeldungen zu Hörproben. Bei Bestandsaufnahme, Prompt-Entwurf, Beratung oder reinem Review keine Umsetzung starten.
---

# Hellbound Soundeffekte und Musik

Du bist der **Umsetzer**. Nur du änderst Dateien. Beauftrage ein unabhängiges Review-LLM für die Hörprüfung und bessere die Fassungen selbstständig nach. Die Abnahme bleibt beim Inhaber.

## Bestand und Hörziel

1. Lies [AGENTS.md](../../../AGENTS.md) samt Pflichtlektüre, besonders Abschnitt 9 des Spielkonzepts, die Klangbeschreibungen in der [README](../../../README.md) und die [Quellennachweise](../../../assets/QUELLEN.md). Prüfe Arbeitsstand und einschlägige Tickets. Schütze laufende Änderungen anderer. Sichere Ausgangsstand und später den besten geprüften Stand samt Abhängigkeiten.
2. Gleiche die [Klangbereiche und Prüffälle](references/audio.md) mit Code, geladenen Dateien und tatsächlicher Ausgabe ab. Bei Teilaufträgen gelten die betroffenen Bereiche. Bei Rückmeldung starte mit der zuletzt vorgelegten Fassung und ergänze den Änderungswunsch als Prüfkriterium.
3. Erfasse pro Ereignis Auslöser, Zeitpunkt, hörbare Wirkung, Datei und Einsatzkontext. Unterscheide bestätigte Klänge, brauchbare Mehrfachnutzung, hörbare Provisorien, technische Ersatzklänge, fehlende Rückmeldung und gewollte Stille. Markiere je Eintrag, was bleibt, ersetzt, ergänzt oder bewusst still gehalten wird. Eine gemeinsame Datei kann mehrere unterschiedliche Ereignisse bedienen.
4. Nimm vor der Änderung typische Abläufe im Spiel mit festem Seed, definiertem Spielstand, Eingaben, Kamera und Mischpegel auf. Prüfe frühzeitig, ob der Reviewer eine echte Hörprobe empfangen und auswerten kann.

## Quellen und Umsetzung

- Folge dem Spielkonzept. Nutze vorrangig vorhandene geeignete Klänge und freie Geräuschpakete unter CC0. KI-Geräusche kommen nur für echte Lücken nach den Projektregeln infrage. Verwende für Musik ausschließlich von Menschen geschaffene Stücke aus CC0- oder CC-BY-Paketen. Suno und Udio bleiben ausgeschlossen. Bestehende dokumentierte Ausnahmen gelten nur für die dort benannten Dateien.
- Prüfe bei neuen Quellen die konkrete Datei, Urheberschaft und Lizenz am Original. Dokumentiere Quelle, Lizenz, Bearbeitung und gegebenenfalls Werkzeug, Tarif und Datum in [QUELLEN.md](../../../assets/QUELLEN.md). Stelle bei CC BY die erforderliche Namensnennung und Lizenzangabe auch in den Spielcredits sicher. Verwende bei ungeklärten Rechten eine belegte Alternative oder melde den Punkt offen.
- Arbeite lokal, pro Auftrag und Fassung unter `.godot/`. Bleibende Audioassets gehören nach `assets/`. Medien und eingebettete Audiodaten dürfen nicht ins öffentliche Git. Externe Uploads oder kostenpflichtige Versuche brauchen eine entsprechende Freigabe. Ein Kostenlimit gilt für alle Runden zusammen.
- Integriere die Klänge in kleinen startfähigen Schritten mit Godot 4.7 und typisiertem GDScript. Binde sie direkt an bestehende Ereignisse. Halte Eingaben, Kollision, Schaden, Trefferstopp, Zeitfenster und Zufallsfolgen für Kampf, Beute und Karte konstant. Bewahre die spielbare Ersatzlösung ohne Assets und melde fehlerhafte Zuordnungen.
- Stimme Warnungen, Kontakte, Atmosphäre und Musik aufeinander ab. Verwende nur so viele gleichzeitige Stimmen wie hörbar nützlich sind. Trenne dauerhafte Musik und Umgebung von kurzlebigen Effekten. Berücksichtige das gemeinsame Audiosystem der Kampf-Probe und Verteidigung. Begrenze neue Inhalte auf den beauftragten Einsatz.

## Hörbelege pro Fassung

- Wiederhole die [Prüffälle](references/audio.md) unter gleichen Bedingungen. Nimm den tatsächlichen Spielmix mit Ton auf. Nutze möglichst einen direkten digitalen Mitschnitt der Spielausgabe. Schütze fremdes Systemaudio und ändere weder Systemlautstärke noch Stummschaltung. Bewahre relative Pegel und Stereobild. Vermeide getrennte Normalisierung der Vergleichsstände.
- Zeige pro Klang eine gut hörbare Einzelstelle mit Vorlauf und Ausklang sowie dieselbe Funktion im Spielmix. Belege Timing durch synchrones Bild und Ton oder einen zeitlich zugeordneten Ereignisverlauf mit Audio. Liefere bei Bedarf direkt abspielbare, verlustfreie Audioausschnitte. Gemeinsame Aufnahmen brauchen eindeutige Zeitstellen pro Eintrag.
- Vergleiche unter Last Pegelspitzen, erkennbare Übersteuerung, Lautheit, Schleifennähte und abgebrochene Stimmen. Halte bei zeitkritischen Aktionen Ereigniszeit und hörbaren Einsatz fest. Kopfmodus, Quellcode, Transkript, Wellenform und Pegelmessung allein belegen keinen Höreindruck.
- Führe gemäß [AGENTS.md](../../../AGENTS.md) die Skriptprüfung, den Projektstart sowie die vorhandenen Kampf- und Hölleneinsatztests aus. Prüfe bei betroffenen gemeinsamen Abläufen auch Verteidigung und Hauptszene. Kontrolliere die Ausgabe auch bei Exit-Code 0. Schwäche keine Prüfungen ab.

## Unabhängige Prüfung und Korrekturen

Starte über `spawn_agent` mit `fork_turns="none"` einen unabhängigen Reviewer. Erteile für jede Fassung jedes einzelnen Prüfgegenstands einen eigenen Auftrag nach [Reviewauftrag](references/review.md). Derselbe Reviewer darf sie nacheinander bearbeiten. Übergib den Pfad zur Reviewdatei, genau einen Gegenstand, Fassung, Zähler, geschützte Merkmale, Prüffälle, Vergleichsstände, abspielbare Hörbelege mit Zeitstellen und technische Befunde. Lass deine Selbsteinschätzung weg. Halte die Fassung bis zum Urteil unverändert.

### Einzelprüfung

- Führe im Arbeitsordner je eigenständigem Soundeffekt, jeder Umgebungsschleife und jedem Musikstück einen eigenen Eintrag mit Ereignis, aktueller und bester Fassung, Beleg, Urteil, offenem Befund und Korrekturzahl. Prüfe unterschiedliche Funktionen wie Block und Parade separat, auch bei gemeinsamer Quelldatei. Prüfe alle Varianten eines Ereignisses. Die Bereiche der Prüfliste sind keine Sammelurteile.
- Jeder Eintrag erhält **eine Erstprüfung bei 0/6 und bis zu sechs eigene Korrekturrunden**. Prüfe jede geänderte Fassung erneut einzeln, auch bei 6/6. Kein Zusammenlegen, Übertragen oder Zurücksetzen der Zähler beim Einbau oder bei Wiederaufnahme desselben Auftrags.
- Bei **NACHBESSERN** behebe den wichtigsten belegten Mangel. Lege die geänderte Fassung mit um eins erhöhtem Zähler erneut vor. Bei Rückschritten setze am besten Stand mit einem anderen Ansatz an. Bei **UNGEPRÜFT** ergänze die Belege oder stelle ein unterstütztes Audioformat bereit. Eine reine Nachaufnahme oder Nachprüfung ohne Änderung kostet keine Runde.
- Bei **VORLAGE** sichere den Stand. Bleibt ein Eintrag nach sechs Korrekturen offen oder ist unabhängiges Anhören unmöglich, sichere den besten belegten Stand, nenne den Grund und bearbeite alle übrigen möglichen Aufgaben weiter.

### Zusammenspiel

- Lass anschließend die [Spielabläufe](references/audio.md#zusammenspiel) als ungeschnittenen Gesamtmix unabhängig anhören. Zeige jeden beauftragten Klang im Kontext. Prüfe auch bei offenen Einzelpunkten das mögliche Zusammenspiel.
- Die Mischung erhält **eine eigene Erstprüfung und bis zu sechs zusätzliche Korrekturrunden insgesamt**. Wende dieselben Urteile an. Korrigiere störende Überlagerungen, Übergänge und Lautstärkesprünge. Wiederhole die betroffenen Abläufe, prüfe die übrigen auf Rückschritte und hole nach jeder Korrektur ein neues Gesamturteil ein.
- Reine Änderungen des Zusammenspiels belasten nur dessen Zähler. Ändert sich auch ein Klang für sich, verfällt sein Urteil. Zähle die Änderung bei jedem tatsächlich geänderten Eintrag und lasse ihn vor dem Gesamturteil erneut einzeln prüfen. Bei ausgeschöpftem Zähler bewahre seinen besten Stand. Umgehe die Grenze nicht durch Umbenennung.

## Übergabe

Melde **VORLAGE** nur bei entsprechendem Urteil für alle beauftragten Einzelklänge, Musikstücke und die Gesamtmischung sowie bestandenen technischen Pflichtprüfungen und geklärten Lizenzen. Andernfalls melde **offen** mit konkretem Grund. Zeige einen kurzen lokalen Spielclip mit hörbarem Vorher-Nachher-Vergleich, Zeitstellen und ungeschnittenen Übergängen. Nenne je Eintrag und für den Gesamtmix Urteil und Korrekturzahl.

Die Abnahme und die Ticketstatus `done` und `closed_no_go` bleiben beim Inhaber. Befolge die Aufräumregeln in [AGENTS.md](../../../AGENTS.md) nach jeder Runde und nach ausdrücklicher Abnahme, auch in einer späteren Nachricht. Bewahre bis dahin Ausgangsstand, besten Stand und nötige Belege. Prüfe die finale Vorschau am Zielort einschließlich Ton.
