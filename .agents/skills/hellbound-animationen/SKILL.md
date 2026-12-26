---
name: hellbound-animationen
description: Verbessere die Animationen der Dämonen in Hellbound mit einem unabhängigen Reviewer und automatischen Korrekturrunden. Nutze den Skill für natürlichere Bewegungen, mehr Gewicht, klarere Angriffe, Bodenkontakt und flüssige Übergänge sowie für Änderungswünsche nach der Sichtung. Reine Beratung, reine Reviews, Modellbau und einzelne Importfehler lösen keine Überarbeitung aus.
---

# Hellbound Animationen

Du bist der **Umsetzer**. Nur du änderst Dateien. Beauftrage einen zweiten Agenten als unabhängigen **Reviewer**. Führe die Korrekturrunden ohne Zwischenfreigaben durch. Der Inhaber entscheidet über Aussehen und Spielgefühl.

## Ziel und Ausgangsstand

1. Lies die Projektregeln samt Pflichtlektüre und `docs/plan-animationen.md`. Beachte gegebenenfalls das Ticket und `tickets/TICKET_TEMPLATE.md`. Prüfe lokale Assets und laufende Änderungen. Sichere Ausgangsstand und später den besten geprüften Stand samt Abhängigkeiten, auch bei Dateien außerhalb von Git.
2. Benenne je Dämon die beauftragten Bewegungen, die gewünschte Wirkung, bereits bestätigte Merkmale und die zu prüfenden Abläufe. Beziehe die Übergänge vor und nach der Bewegung ein. Bei Rückmeldung des Inhabers starte mit der zuletzt vorgelegten Fassung und mache seinen Wunsch zum Prüfkriterium.
3. Verfolge den Ablauf von `Gegner.rolle()` in `kampf_probe/gegner.gd` über die Zuordnungen in `kampf_probe/kampf_werte.gd` und `kampf_probe/figur.gd` bis zur sichtbaren Pose. Bei Imp und Höllengolem ändern `kampf_probe/imp_animation.gd` und `kampf_probe/brecher_animation.gd` die Pose nach der Überblendung (`mixer_applied`). Prüfe, wer denselben Clip nutzt, etwa der Glutwächter beim Bodenschlag.
4. Nimm den Ausgangsstand vor der ersten Änderung auf. Bestimme am echten Spielmodell, wo die Bewegung unglaubwürdig wird. Lies die passenden Kriterien im [Reviewauftrag](references/review.md). Wähle einen konkreten Schwerpunkt, etwa das Abfangen des Körpergewichts bei der Landung.

## Bewegung verbessern

- Korrigiere die Ursache im Clip, der Überblendung oder der prozeduralen Bewegung. Arbeite mit den Proportionen und dem Skelett der Figur. Gestalte zuerst Stützpunkte, Schwerpunkt und Bewegungsbogen, dann die zeitlich versetzte Bewegung der Glieder. Bewahre die Eigenart des Dämons und die Warnung vor dem Angriff.
- Die Clips spielen auf der Stelle. Die Fortbewegung durch die Welt steuert der Kampfcode. Passe Schrittlänge und Rhythmus dem tatsächlichen Weg an. Lege den sichtbaren Kontakt auf das bestehende Kampfereignis. Nutze das Abspieltempo für Feinschliff. Lass Spieltempo, Reichweiten, Kollision, Schaden, Kampfzeiten und Regeln unverändert.
- Prüfe eigene Godot-Bibliotheken (`.res`) direkt an der geladenen Spielfigur. Für neue Austauschdateien gelten die Vorgaben zum Humanoid-Profil in `docs/plan-animationen.md` und der Importablauf in `README.md`. `figuren_einrichten.gd -- --pruefen` erfasst nur registrierte Dateien. Prüfe zusätzliche Knochen und Spuren am Modell nach dem Import.
- Arbeite lokal. Nutze einen eigenen Ordner unter `.godot/` für Zwischenstände und Aufnahmen. Bleibende Assets gehören mit geklärter Lizenz und Eintrag in `assets/QUELLEN.md` nach `assets/`. Keine Medien oder Animationsassets in Git. Keine externen Uploads oder kostenpflichtigen Versuche ohne entsprechende Freigabe. Ein Kostenlimit gilt für alle Runden zusammen.

## Belege pro Fassung

Wiederhole denselben Ablauf in Godot mit festem Seed, gleichen Eingaben, Abständen, Licht, Kameras und Bildrate. Nutze etwa die Kampf-Probe mit `--fixed-fps 60`. Prüfe, dass die richtigen Figuren, Clips und Skripte laufen. Grundformen und der Kopfmodus taugen nicht zur Sichtprüfung.

- Zeige den vollständigen Ablauf im Spieltempo aus der echten Spielkamera und die kritischen Momente zusätzlich nah oder von der Seite. Speichere je Fassung einen kurzen Clip oder eine zeitlich beschriftete Bildfolge. Wenn der Reviewer kein Video öffnen kann, stelle ihm die Bildfolge bereit. Zeige bei Schleifen mindestens zwei Durchläufe samt Naht.
- Zeichne für kritische Ereignisse im selben Durchlauf Bildnummer, Spielzeit, Rolle und Wirkung auf. Miss nach Überblendung und prozeduralen Korrekturen. Vergleiche bei Angriffen Sollzeit, tatsächliche Trefferprüfung und sichtbaren Kontakt in Bildern oder Sekunden. Beim Imp endet die Ankündigung mit dem Absprung. Wann er trifft, hängt vom Abstand ab. Beim Höllengolem fällt der Bodenschlag am Ende der Ankündigung.
- Wähle passende Gegenproben, etwa Hiebe aus der Nähe und am Rand der Reichweite, einen Folgehieb, seitliches Ausweichen oder einen abgebrochenen Hexerzauber. Prüfe bei Laufproblemen den belasteten Fuß in Weltkoordinaten. Bei Treffer und Tod zählt die Zeit, die bis zum nächsten Zustand oder zum Entfernen der Figur tatsächlich sichtbar ist.
- Führe die für die Änderung vorgesehenen Prüfungen aus `AGENTS.md` durch. Beachte Fehlermeldungen auch bei Exit-Code 0.

## Unabhängig prüfen und nachbessern

1. Starte für die erste überarbeitete Fassung einen separaten Reviewer mit eigenem Kontext (`spawn_agent` mit `fork_turns="none"`). Übergib den Pfad zu `.agents/skills/hellbound-animationen/references/review.md`, Ziel, geschützte Merkmale, Prüffälle, Pfade zu Ausgangsstand und neuer Fassung, Aufnahmen samt Zeitbezug und technische Ergebnisse. Lass die Selbsteinschätzung weg. Halte die Fassung bis zum Urteil unverändert.
2. Bei **NACHBESSERN** behebe zuerst den wichtigsten belegten Mangel. Bei **UNGEPRÜFT** ergänze die fehlenden Belege oder repariere die Aufnahme. Lege demselben Reviewer die neuen Belege zusammen mit dem besten Vergleichsstand und den offenen Befunden vor. Lass ihn auch Rückschritte prüfen. Jede weitere Änderung an der Bewegung braucht ein neues Review, auch nach dem Einbau.
3. Übernimm eine Änderung nur bei belegtem Fortschritt ohne Verlust geschützter Merkmale. Arbeite bei Rückschritten vom besten Stand mit einem anderen Ansatz weiter. Halte Prüfkriterien und Aufnahmebedingungen konstant. Verändere nur die beauftragten Bewegungen.
4. Beende die Schleife bei **VORLAGE** für den aktuellen Stand und bestandenen technischen Pflichtprüfungen. Wie beim Modellreview gelten standardmäßig höchstens vier Korrekturrunden nach der ersten Fassung. Stoppe früher nach zwei Korrekturen in Folge ohne Fortschritt, bei ausgeschöpftem Budget für den nächsten Schritt oder einem nicht behebbaren Hindernis. Ohne unabhängiges Urteil oder ausreichende Belege bleibt der Auftrag **offen**. Nenne bei jedem Stopp ohne erfolgreiche Vorlage den besten Stand und den konkreten Grund.

## Aufräumen

Befolge [AGENTS.md](../../../AGENTS.md) unter „Aufräumen nach Render- und Modellprüfungen“. Bis zur Abnahme Ausgangsstand, besten Stand, benötigte Messdaten und Belege sichern. Nach jeder geprüften Runde entbehrliche Aufnahmen entfernen. Vergleiche und zusätzliche Kamerawinkel nur im Arbeitsordner ablegen.

Sobald der Inhaber abnimmt, auch in einer späteren Nachricht, die abgenommene Animation samt Abhängigkeiten prüfen und die geforderten Messwerte dokumentieren. Dazu nur die benötigten Quelldateien und **einen finalen Clip aus der Spielkamera** behalten. Den Clip vollständig abspielen. Alle übrigen Prüfmedien, auch Einzelbilder, Vergleiche und verlustfreie Archive, sowie entbehrliche Arbeitsstände und Rohmessungen des Auftrags nach den Projektregeln löschen. Keine neuen Archive anlegen. Erhaltene Dateien und Links prüfen und den freigegebenen Platz melden.

## Übergabe

Liefere den besten geprüften Stand mit kurzem Video aus der Spielkamera und aussagekräftigen Vergleichsbildern als lokale Links. Nenne knapp die sichtbare Verbesserung, das Prüfergebnis und die verbleibende Entscheidung. Halte beim Einbau die geforderten Messungen in `docs/technischer-test.md` fest. Die Abnahme und die Ticketstatus `done` und `closed_no_go` bleiben beim Inhaber.
