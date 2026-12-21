# Kampfeffekte der Nachhut

Bei einem vollständigen Heldenauftrag erhält jede der 13 nummerierten Zeilen ein eigenes Review mit eigenem Urteil und bis zu sechs Korrekturrunden. Bei Nr. 1 prüfe beide Hiebrichtungen. Flug und Kontakt der Feuerlanze sind zwei getrennte Prüfaufträge. Die Gestaltung ist ein Vorschlag für die dunkle Hölle. Konkrete Wünsche des Inhabers haben Vorrang.

## 1. Klinge und Aufladen

Nutze die tatsächlich gespielte Nachhut mit „Letzte Wacht“ und „Glutwacht“. Verfolge die Auslöser in `kampf_probe/held.gd` und die fertige Pose nach `HeldAnimation.bewege()` in `kampf_probe/held_animation.gd`. Die Klinge hängt rechts und zeigt im Modell entlang +X. Kontrolliere Ansatz und Spitze direkt an der geladenen Waffe. Nutze für einen Schweif aufeinanderfolgende Positionen beider Punkte in der Spielwelt. Trenne bei Unterbrechung, Richtungswechsel zwischen Schlägen oder Versetzen des Helden die Spuren.

| Nr. | Effekt | Gestaltung und Gegenprobe |
|---|---|---|
| 1 | Erste zwei Hiebe | Schmaler Lichtsaum an der Schneide, kurze auslaufende Spur. Beide Schwungrichtungen, Einzelhieb, schnelle Folge und Leerschlag prüfen. Nur bestätigte Treffer erzeugen Kontaktfunken. |
| 2 | Abschlussschlag | Mehr Gewicht durch einen breiteren, kurz glühenden Nachlauf. Den Akzent auf den dritten Treffer legen. Kein zweiter Einschlag beim Zurückführen. |
| 3 | Konter | Kurze goldene Spur an der vorstoßenden Spitze. Parade mit und ohne Nachsetzen sowie einen Konter ins Leere zeigen. Weiße Blockfunken und goldene Parade bleiben unterscheidbar. |
| 4 | Schwerer Schlag | Wucht und Ausdehnung folgen der tatsächlichen Ladung. Kurzes Antippen, Teilladung und volle Ladung am Rand der Reichweite vergleichen. |
| 5 | Aufladen | Glut sammelt sich an der Waffe. Schwelle für volle Wucht und vollständig geladenen Zustand unterscheiden. Bei Abbruch durch Rollen erlischt die Ladung ohne Schlag. |
| 6 | Rundumschlag | Der Schwung löst eine umlaufende Glutspur aus. Die Wirkung rundum bleibt auch hinter dem Helden lesbar. Ziele vorn und hinten im selben Durchlauf prüfen. |

Nimm die wirksamen Werte nach Talentboni aus `Held.werte`. Die Trefferprüfung kann weiter reichen als die physische Klinge. Zeige zusätzliche Reichweite durch eine abgelöste Druck- oder Glutspur. Streck dafür weder Arm noch Schwert. Bei gleichzeitigen Flächentreffern muss die Wirkung alle real getroffenen Ziele zum richtigen Zeitpunkt erreichen. Der Nachlauf darf danach weiterziehen.

## 2. Magie

| Nr. | Effekt | Gestaltung und Gegenprobe |
|---|---|---|
| 7 | Dämonischer Stoß | Kurzer Impuls aus der Thronglut mit violetter Druckwelle und aufgewirbelter Asche. Der Rückstoß wirkt sofort. Zeige normale und durch Talente vergrößerte Reichweite. |
| 8 | Glutbastion | Bewegte, durchscheinende Schutzstruktur mit hellen Kanten. Aktivierung, Treffer unter Schutz, letzte Sekunde und Erlöschen zeigen. Bei vorzeitigem Tod endet die Darstellung. Gesicht, Schildrelief und Bodenwarnungen bleiben sichtbar. |
| 9 | Feuerlanze im Flug | Aus dem Kern von „Glutwacht“ löst sich eine gerichtete Flammenspitze mit kurzem Schweif. Der sichtbare Ansatz folgt anfangs dem bewegten Schild, die Flugbahn bleibt fest. |
| 10 | Feuerlanze bei Kontakt und Ende | Kurze Glutstöße an getroffenen Gegnern. Die Lanze durchdringt mehrere Ziele. An Wand, Säule oder geschlossenem Tor treffen Funken auf die Fläche. Bei freiem Reichweitenende verglimmt die Spitze ohne vorgetäuschten Aufprall. Offenes Tor und Raumwechsel prüfen. |

Verfolge `kampf_probe/feuerlanze.gd` von `aus_schildkern()` über die bestehende Flug- und Trefferberechnung bis zum Entfernen. Die Funktionen `treffe_im_bogen()`, `treffe_im_umkreis()` und `treffe_auf_strecke()` in `kampf_probe/kampf_probe.gd` liefern Trefferzahlen. Für einzelne Kontaktstellen nutze die dort bestätigten Ziele im Moment der Prüfung. Vermeide eine zweite Schadens- oder Zielberechnung. `zeige_ring()` und `splitter()` haben auch Aufrufer bei den Gegnern.

## 3. Schaden und Bewegung

| Nr. | Effekt | Gestaltung und Gegenprobe |
|---|---|---|
| 11 | Schaden erhalten | Kurzer lokaler Trefferakzent und dezente rote Rückmeldung am Bildschirmrand. Nahkampf, Strahl, geblockten Restschaden und schadensfreie Parade unterscheiden. Keine Schadensmeldung bei erfolgreichem Ausweichen. |
| 12 | Ausweichen | Kurzer gerichteter Nachlauf oder aufgewirbelte Asche entlang der Rolle. Die Kontur der Figur bleibt lesbar. Aus dem Stand, nach einem Schlag und aus der Deckung prüfen. |
| 13 | Unverwundbarkeit | Dezenter, klar abklingender Lichtsaum im tatsächlichen Schutzfenster. Vergleiche Rolle und Schutz nach einem Treffer sowie den ersten wieder möglichen Treffer. Kein Schutzsignal allein wegen eines laufenden Bewegungsclips. |

Prüfe `Held.nimm_nahkampftreffer()`, `nimm_schaden()`, `_verliere_leben()`, `_aktualisiere_aussehen()` und `KampfProbe.zeige_schaden()`. Block und Parade haben eigene Pfade. `ist_unverwundbar()` gilt auch bei Tod. Ein Gefallener bekommt keinen Schutzsaum.

## Übergänge im Hölleneinsatz

Nutze einen getrennten Spielstand mit den benötigten Talenten. `probe_talente` gilt für die eigenständige Probe, eine eingebettete Partie verwendet den Helden der Welt. Erhalte die Vorgabewerte. Spiele die zum Auftrag passenden Folgen mit echten Eingaben, geltenden Sperren und genügend Glut. Zeige schnelle Wechsel zum frühesten zulässigen Zeitpunkt und zur Gegenprobe bewusst verzögertes Nachsetzen. Lass jede Folge vom Ansatz bis zum vollständigen Ausklang ohne Schnitt laufen.

| Folge | Worauf der Reviewer achten soll |
|---|---|
| Erster Hieb → Rückhand → Abschluss → Rolle nach dem Treffer | Die Spur folgt jedem Richtungswechsel. Keine Lichtbrücke zwischen den Schwüngen. Beim Abrollen bleibt der letzte Nachlauf am Schlagort. |
| Parade → Konter → Deckung oder Folgehieb | Der goldene Akzent wechselt vom Schild zur Spitze. Kein zweiter Einschlag beim Zurückziehen. Prüfe gehaltene und gelöste Deckung. |
| Aufladen → schwerer Schlag → dämonischer Stoß | Die gesammelte Glut geht im Hieb auf. Der Stoß hat einen eigenen, sofort lesbaren Ursprung. Kein alter Ladering. |
| Aufladen → Abbruch durch Rolle → leichter Hieb in neuer Richtung | Die Ladung endet ohne Treffer. Die neue Spur beginnt an der Klinge. Sichtbares Schutzfenster und Ende der Rolle dürfen zeitlich auseinanderliegen. |
| Glutbastion → Rundumschlag → eingehender Treffer bei aktiver Bastion | Schutz, Schwung und Schadensreaktion bleiben getrennt lesbar. Die Bastion läuft weiter und klingt zum tatsächlichen Ende aus. |
| Feuerlanze → Durchschlag → Rolle während des Flugs → Ende an Hindernis oder Reichweitengrenze | Wähle eine lange freie Flugstrecke mit Ziel. Beim Abrollen bleibt das bereits abgelöste Geschoss auf seiner Bahn. Kein Lichtband zurück zum Schild, kein Sprung der Spitze und kein doppelter Einschlag. |
| Großer Treffer → kurzer Schutz → nächster möglicher Treffer | Prüfe gegen einen normalen Hieb ohne nachfolgenden Schutz. Bei einer erfolgreichen Rolle bleibt die Schadensmeldung aus. |

Ergänze weitere kritische Wechsel, wenn etwa zwei Aktionen dieselbe Lichtquelle, dasselbe Material oder denselben Schweif benutzen. Zeige auch ein zusammenhängendes Gefecht mit mehreren Gegnern. Prüfe die rote Sprungbahn des Imps, den orangefarbenen Bodenschlag, die Ziellinie des Hexers und die Grenze des Rückkehr-Rituals auf Lesbarkeit. Wenn sich ein Übergang nach den Spielregeln ausschließt, belege das und prüfe den nächsten tatsächlich spielbaren Wechsel.
