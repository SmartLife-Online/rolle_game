---
name: hellbound-kampfeffekte
description: Erstelle oder überarbeite animierte visuelle Kampfeffekte in Hellbound direkt in Godot, etwa Klingenschweife, Treffer, Zauber, Ausweichen und Warnflächen. Lass jeden Effekt einzeln und anschließend die Übergänge und Überlagerungen unabhängig in Bewegung prüfen und nachbessern. Auch für Änderungswünsche nach der Sichtung. Bei Bestandsaufnahme, Beratung, Prompt-Entwurf oder reinem Review keine Umsetzung starten. Modellbau, Körperanimationen und Ton sind eigene Aufgaben.
---

# Hellbound Kampfeffekte

Du bist der **Umsetzer**. Nur du änderst Dateien. Beauftrage einen unabhängigen **Reviewer** und führe die Korrekturen ohne Zwischenfreigabe durch. Der Inhaber entscheidet über Aussehen und Spielgefühl.

## Auftrag abgrenzen

1. Lies [AGENTS.md](../../../AGENTS.md) samt Pflichtlektüre. Prüfe den lokalen Arbeitsstand, Assets und gegebenenfalls das Ticket mit `tickets/TICKET_TEMPLATE.md`. Sichere den Ausgangsstand und später die beste geprüfte Fassung samt Abhängigkeiten. Schütze laufende Änderungen anderer.
2. Benenne pro Effekt, was der Spieler erkennen soll, wann es passiert und was unverändert bleibt. Für den Helden gilt die [Effektliste mit Prüffällen](references/held.md). Bei Einzelaufträgen gelten nur die betroffenen Zeilen. Bei Rückmeldung starte mit der zuletzt vorgelegten Fassung und ergänze den Änderungswunsch als Prüfkriterium.
3. Verfolge in der aktuellen Spielfassung die Auslösung vom Kampfzustand über die sichtbare Pose bis zum Ende des Effekts. Unterscheide Bewegung, Trefferprüfung, tatsächlichen Kontakt und Nachklang. Prüfe die Nutzer gemeinsamer Funktionen in `kampf_probe/kampf_probe.gd`, `spiel/hoellen_einsatz.gd` und `spiel/verteidigungs_einsatz.gd`. Nimm vor der Änderung denselben Ablauf auf, den der [Reviewer](references/review.md) später beurteilt.

## Im Spiel umsetzen

- Baue die Effekte am echten Spielmodell in Godot 4.7 mit typisiertem GDScript, passenden Shadern, dynamischen Netzen, Licht oder Partikeln. Nutze das einfachste passende Mittel. Ersetze den sichtbaren Platzhalter vollständig.
- Setze Ursprung und Richtung an der tatsächlich bewegten Waffe, Figur oder am Geschoss an. Bereits abgelöste Funken und Schweife behalten ihre Spur im Raum. Lass die Wirkung bis zur Rückkehr in die Ruhe ausklingen. Achte aus der schrägen Spielkamera besonders auf Silhouette, Kontrast, Tiefe und sich überlagernde Flächen.
- Beziehe Treffer und Ziele aus der vorhandenen Kampfberechnung. Ändere weder Schaden, Zeitfenster, Reichweite, Kollision, Ressourcen, Talentwirkung noch die Zufallsfolge des Kampfes. Nutze für optische Variation einen eigenen reproduzierbaren Seed. Trenne Simulationszeit und Echtzeit beim Trefferstopp. Verändere Körperclips, Ton, Kamera und fremde Effekte nur bei ausdrücklichem Auftrag.
- Prüfe bei mehreren Instanzen geteilte Materialien, begrenze gleichzeitig aktive Partikel und Lichter und räume kurzlebige Effekte zuverlässig ab. Unterbrechung, Tod, Raumwechsel und Neustart dürfen keine alten Spuren oder laufenden Auslöser hinterlassen. Halte die Grundformen ohne Assets spielbar.
- Arbeite lokal, pro Auftrag und Fassung unter `.godot/`. Beachte die Projektregeln für bleibende Assets, Lizenzen und Git. Externe Uploads oder kostenpflichtige Versuche brauchen eine entsprechende Freigabe. Ein Kostenlimit gilt für alle Runden zusammen.

## Pro Fassung belegen

1. Wiederhole die Szene mit festem Seed, denselben Eingaben, Talenten, Positionen, Licht, Kameras und Bildraten. Zeige das Original und jede Fassung aus der Spielkamera bei normalem Tempo, etwa mit `--fixed-fps 60`. Zeige schnelle Kontakte zusätzlich nah oder in Zeitlupe. Prüfe die gerenderte Szene mit echten Assets auf Shaderfehler. Der Kopfmodus liefert keinen Sichtnachweis.
2. Halte im selben Durchlauf Bildnummer und Spielzeit von Auslösung, Trefferprüfung, sichtbarer Wirkung und Ende fest, soweit jeweils relevant. Vergleiche Zeitversatz, Position und tatsächliche Treffer mit dem Ausgangsstand. Prüfe Treffer und Fehlschläge, Überschneidungen mit Gegnerwarnungen und den Abbruch. Vergleiche bei vielen Effekten auch Bildzeiten und verbleibende Effektknoten unter gleichen Bedingungen.
3. Halte pro Effekt einen klar erkennbaren Einzelablauf mit Vorlauf, Wirkung und Ausklang fest. Gemeinsame Aufnahmen sind mit eindeutigen Zeitstellen je Effekt nutzbar. Nimm für die Übergänge zusätzlich ungeschnittene Folgen im beauftragten Einsatz auf.
4. Führe die Prüfungen aus `AGENTS.md` nach Art der Änderung aus. Prüfe bei Einbau alle Skripte und den Projektstart, bei betroffenen Kampfabläufen die bestehenden Kampf- und Einsatztests. Kontrolliere die Ausgabe auch bei Exit-Code 0. Bestehende Prüfungen nicht abschwächen.

## Unabhängiges Review

Starte einen unabhängigen Reviewer als eigenen LLM-Agenten mit `spawn_agent` und `fork_turns="none"`. Erteile ihm für jede Fassung jedes Effekts einen separaten Prüfauftrag, danach einen eigenen Auftrag für das Zusammenspiel. Derselbe Reviewer darf die Aufträge nacheinander bearbeiten.

Übergib jeweils den Pfad zu `.agents/skills/hellbound-kampfeffekte/references/review.md`, Nummer und Name des Effekts oder „Zusammenspiel“, Fassung und zugehörigen Korrekturstand von 0/6 bis 6/6. Gib geschützte Merkmale, Prüffälle, Vergleichsstände, Aufnahmen mit Zeitstellen und technische Befunde mit. Lass die Selbsteinschätzung weg. Halte die Fassung bis zum Urteil unverändert.

### 1. Jeden Effekt einzeln prüfen

- Führe im Arbeitsordner je Effekt einen eigenen Eintrag mit Name, aktueller und bester Fassung, Zahl der Korrekturen, Beleg, Urteil und offenem Befund. Beim vollständigen Heldenauftrag sind es 13 Einträge gemäß [held.md](references/held.md). Die Gruppen dienen nur der Arbeitsreihenfolge. Ein Gruppenurteil ersetzt kein Einzelurteil.
- Pro Effekt gilt **eine Erstfassung und bis zu sechs eigene Korrekturrunden**. Die Erstprüfung beginnt bei 0/6. Jede nachgebesserte Fassung zählt für diesen Effekt einmal und wird erneut einzeln geprüft, auch die sechste Korrektur. Kein Übertragen, Teilen oder Zurücksetzen der Zähler beim Gruppenwechsel, beim Einbau oder bei einer Wiederaufnahme desselben Auftrags.
- Bei **NACHBESSERN** korrigiere zuerst den wichtigsten belegten Mangel und lege die neue Fassung mit den offenen Befunden wieder vor. Bei Rückschritten arbeite vom besten Stand mit einem anderen Ansatz weiter. Bei **UNGEPRÜFT** ergänze die Belege und lass erneut prüfen. Eine reine Nachaufnahme oder Nachprüfung ohne Änderung verbraucht keine Korrektur.
- Bei **VORLAGE** sichere den Stand und gehe zum nächsten Effekt. Bleibt ein Effekt nach sechs Korrekturen offen, dokumentiere den Grund, sichere die beste Fassung und arbeite die übrigen Effekte mit ihren eigenen Zählern weiter ab.

### 2. Zusammenspiel prüfen und verbessern

- Prüfe nach den Einzelreviews den eingebauten Stand im laufenden Gefecht. Bei einem Einzelauftrag prüfe den Anschluss an die vorhandenen Nachbareffekte. Zeige jeden beauftragten Effekt in mindestens einer spielbaren Folge oder Überlagerung. Nutze für den Helden die [Übergänge im Hölleneinsatz](references/held.md#übergänge-im-hölleneinsatz).
- Lass den Reviewer die Übergänge im normalen Spieltempo beurteilen. Prüfe besonders die letzte Bewegung des ersten Effekts und den Ansatz des nächsten. Erhalte beabsichtigte Impulse und natürliche Pausen. Verbessere störende Sprünge, Abbrüche, Überstrahlen und veraltete Spuren an der Ursache. Halte Eingaben, Kampfzeiten und Trefferfenster konstant.
- Das Zusammenspiel erhält **eine eigene Erstprüfung und bis zu sechs zusätzliche Korrekturrunden für den Gesamtstand**. Führe dafür einen getrennten Zähler. Bearbeite die Urteile wie beim Einzeleffekt. Nach jeder Korrektur wiederhole die betroffenen Folgen, prüfe die übrigen auf Rückschritte und hole ein neues Urteil zum Zusammenspiel ein. Reine Übergangsänderungen belasten keinen Einzelzähler.
- Ändert sich dabei oder durch eine gemeinsame Funktion auch ein Effekt für sich, wird sein bisheriges Urteil ungültig. Zähle die Änderung bei jedem tatsächlich geänderten Einzeleffekt mit und lass jeden davon vor dem nächsten Gesamturteil separat prüfen. Bei ausgeschöpftem Einzelzähler erhalte dessen besten Stand und suche eine Lösung im Übergang. Umgehe keine Grenze durch Umbenennen einer Änderung. Wiederhole betroffene Übergänge nach jeder Einzelkorrektur.

### Abschluss

Markiere den Gesamtauftrag nur dann als **VORLAGE**, wenn der Reviewer jeden eingebauten Einzeleffekt und das Zusammenspiel jeweils mit **VORLAGE** bewertet hat und alle technischen Pflichtprüfungen bestanden sind. Bei einem offenen Einzelpunkt prüfe das mögliche Zusammenspiel trotzdem. Bleibt nach der letzten Runde oder wegen eines Hindernisses eine Bedingung unerfüllt, melde den Auftrag als **offen**. Nenne den besten belegten Stand und den konkreten Grund.

## Übergabe und Aufräumen

Zeige den besten geprüften Stand als kurzen lokalen Clip aus der Spielkamera mit Zeitstellen, aussagekräftigem Vergleich und ungeschnittenen Übergängen. Nenne je Effekt und für das Zusammenspiel knapp das Urteil, die verbrauchten Korrekturrunden und gegebenenfalls offene Punkte. Die Abnahme und die Ticketstatus `done` und `closed_no_go` bleiben beim Inhaber.

Befolge die Aufräumregeln in [AGENTS.md](../../../AGENTS.md) nach jeder Runde und nach ausdrücklicher Abnahme, auch in einer späteren Nachricht. **VORLAGE** lässt die Abnahme offen. Sichere bis dahin Ausgangsstand, besten Stand und erforderliche Belege. Erhalte die benötigten Quellen und Abhängigkeiten und prüfe die finale Vorschau am Zielort.
