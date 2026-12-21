---
name: hellbound-3d
description: Erstelle oder überarbeite ein 3D-Modell für Hellbound mit unabhängigem Sichtreview und automatischen Korrekturrunden bis zur Vorlage beim Inhaber. Auch für Änderungswünsche nach der Sichtung. Reine Beratung, reine Reviews und einzelne Importfehler lösen keinen Modellbau aus.
---

# Hellbound 3D

Du bist der **Umsetzer** und steuerst den Lauf. Nur du bearbeitest Dateien. Beauftrage einen eigenen **Reviewer** als Subagenten. Der Inhaber entscheidet am Ende über Look und Spielgefühl. Zeige ihm zwischen den Runden keine Entwürfe zur Auswahl.

## Ein Auftrag pro Modell

- Lies die Projektregeln und die dort verlangten Dokumente. Nutze bei Figuren `docs/plan-animationen.md`, bei einem Ticket dessen Kriterien und `tickets/TICKET_TEMPLATE.md`. Prüfe lokale Dateien und laufende Änderungen, bevor du etwas schreibst.
- Leite aus dem Auftrag ein kurzes, für beide Rollen verbindliches Ziel ab. Benenne Einsatz, Referenz mit Pfad, unverwechselbare Merkmale, geschützte Eigenschaften und notwendige Ansichten oder Messungen. Trenne Vorgaben von freien Details. Kläre nur fehlende Entscheidungen, die den Entwurf wesentlich ändern würden.
- Öffne die Vorlage selbst. Wähle möglichst ein bereits abgenommenes Vergleichsmodell für den Qualitätsmaßstab, etwa den lauernden Imp aus T83 oder den Helden aus T81. Die Vorlage bestimmt **was** zu sehen sein soll, der Vergleich **wie gut** es ausgearbeitet und erkennbar sein muss.
- Bei Rückmeldung des Inhabers beginnt der Lauf mit der zuletzt vorgelegten Fassung. Übernimm den Änderungswunsch als Prüfkriterium und behalte alles bereits Bestätigte bei, soweit es damit vereinbar ist.

## Umsetzen und belegen

1. Arbeite lokal auf einer eigenen Fassung. Bewahre Original und besten geprüften Stand samt Abhängigkeiten. Nutze für flüchtige Zwischenstände einen eigenen Ordner unter `.godot/`, für bleibende Assets die Projektregeln zu `assets/` und `assets/QUELLEN.md`. Keine Assets in Git. Keine externen Uploads oder kostenpflichtigen Versuche ohne entsprechende Freigabe und festes Gesamtlimit. Das Limit gilt über alle Runden.
2. Baue oder ändere das tatsächliche Modell. Öffne den exportierten Stand erneut. Prüfe je nach Auftrag Maßstab, Materialien, Skelett, Clips und Godot-Import. Behebe Importfehler und schließe Ersatzkörper vor der Sichtprüfung aus. Bei bestehenden Kämpfern gelten `kampf_probe/figur.gd` und die Zuordnungen in `kampf_probe/kampf_werte.gd`. Der Befehl `godot --headless --path . --script res://werkzeuge/figuren_einrichten.gd -- --pruefen` prüft nur die dort erfassten Dateien.
3. Erzeuge für jede Fassung eigene, eindeutig zugeordnete Bilder des Modells. Halte Kamera, Licht, Pose, Auflösung und Seed für den Vergleich fest. Liefere die zum Einsatz passenden Belege aus dem [Reviewauftrag](references/review.md). Im Kopfmodus lässt sich die Darstellung nicht beurteilen. Verwende vorhandene Vorschauen nur, wenn sie genau den geprüften Stand zeigen.

## Prüfen und nachbessern

1. Starte für die erste Sichtprüfung einen separaten Reviewer mit eigenem Kontext (bei `spawn_agent` mit `fork_turns="none"`). Übergib ihm den Pfad zu `references/review.md` in diesem Skill, das Ziel, die Pfade zu Referenzen, Modell und Belegen sowie die technischen Prüfergebnisse. Keine Selbsteinschätzung oder Rechtfertigung. Warte auf sein Urteil. Solange er prüft, bleibt die Fassung unverändert.
2. Bei **NACHBESSERN** behebe zuerst den größten belegten Mangel. Bei **UNGEPRÜFT** beschaffe die fehlenden Nachweise oder behebe den Prüfaufbau. Wiederhole die betroffenen Prüfungen und beauftrage denselben Reviewer erneut. Gib ihm die neuen Belege, die beste bisherige Fassung und die offenen Befunde. Lass ihn auch auf neue Fehler achten. Jede Änderung am Modell erfordert ein neues Review, auch die letzte Korrektur.
3. Behalte eine Verbesserung nur, wenn sie dem Ziel näherkommt und geschützte Merkmale erhält. Bei Rückschritt arbeite vom besten Stand mit einem anderen Ansatz weiter. Ändere weder Maßstab des Reviews noch Kamera, Licht oder Spielwerte, um Mängel zu verdecken.
4. Bei **VORLAGE** und bestandenen technischen Pflichtprüfungen beende die Schleife. Andernfalls arbeite ohne Zwischenfreigabe weiter. Standard sind ein Erstentwurf und höchstens vier Korrekturrunden. Stoppe früher bei zwei aufeinanderfolgenden Korrekturen ohne Fortschritt, ausgeschöpftem Budget für den nötigen nächsten Schritt oder einem nicht behebbaren Hindernis. Ein fehlender unabhängiger Reviewer oder unprüfbare Pflichtansichten schließen **VORLAGE** aus. Melde bei einem Stopp ohne **VORLAGE** ausdrücklich **offen**, den besten Stand und den konkreten Hinderungsgrund.

## Aufräumen

Befolge [AGENTS.md](../../../AGENTS.md) unter „Aufräumen nach Render- und Modellprüfungen“. Bis zur Abnahme Ausgangsstand, besten Stand und benötigte Ansichten sichern. Nach jeder geprüften Runde entbehrliche Renderings entfernen. Zusätzliche Ansichten und Vergleiche nur im Arbeitsordner ablegen.

Sobald der Inhaber abnimmt, auch in einer späteren Nachricht, das abgenommene Modell samt Abhängigkeiten prüfen. Dazu nur die benötigten Quelldateien und **eine finale Vorschau** behalten, ein Übersichtsbild oder bei Bewegung einen kurzen Clip. Die Vorschau öffnen. Alle übrigen Prüfmedien, auch verlustfreie Archive, und entbehrliche Arbeitsstände des Auftrags nach den Projektregeln löschen. Keine neuen Archive anlegen. Erhaltene Dateien und Links prüfen und den freigegebenen Platz melden.

## Übergabe

Zeige nur den besten geprüften Stand mit einer aussagekräftigen Übersicht, der Zielansicht und bei Bewegung einem kurzen Clip. Verlinke die lokalen Dateien. Nenne in wenigen Sätzen, was geprüft wurde und was der Inhaber noch beurteilen soll. Bei **VORLAGE** kann er abnehmen oder eine Änderung nennen. Übernimm nur den beauftragten Umfang ins Spiel. Wenn sich beim Einbau die Darstellung ändert, prüfe sie erneut.

Das Review ist eine Vorprüfung. Ein geforderter Nachweis des Inhabers bleibt bis zu seinem Urteil offen. Ticketstatus und Übersicht folgen der Ticketvorlage. Nur der Inhaber setzt `done` oder `closed_no_go`.
