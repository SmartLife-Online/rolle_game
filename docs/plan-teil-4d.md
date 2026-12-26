# Hellbound – Plan für Teil 4d: Einheiten, Karte und Befestigungen

> **Status:** Entwurf vom 11. Dezember 2026, nach zwei Prüfungen (unten unter „Prüfungen“). Die Tickets für Stufe A sind T54 bis T71, die für Stufe B T90 bis T101 ([Übersicht](../tickets/README.md)). Die Zwischenprüfung ist abgeschlossen, Stufe B folgt wie geplant (T70). Der Plan gehört zu Teil 4d des [Umsetzungsplans](umsetzungsplan.md). Die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 5 und 10.

**Ziel:** Die Front wird eine Karte, auf der der Spieler verschiedene Einheiten baut, bewegt und auf Befestigungen setzt. Konter, Tempo und Befestigungen machen aus dem Strategie-Teil echte Entscheidungen ([Spielkonzept, Abschnitte 3, 5 und 10](spielkonzept.md#5-front-portale-und-ziel)).

## Grundlage

**Entscheidungen des Inhabers vom 11. und 14. Dezember 2026**
- Die Front ist eine Karte aus Orten und Wegen. Wege haben eine Länge in Spieltagen, die Bewegung läuft Tag für Tag. Die erste Karte ist fest, Karten per Seed folgen später.
- Die Schlachten bleiben eine Tagesrechnung je Ort. Einheiten sind Bildmarken, ein Kampfbericht nennt Verluste und Ursachen.
- Rollen im Dreieck: Fußvolk schlägt Schnelle, Schnelle schlagen Fernkampf, Fernkampf schlägt Fußvolk. Soldaten und Höllengolems sind Fußvolk, Reiter und Imps Schnelle, Bogenschützen und Hexer Fernkampf. Im Dreieck wirken härtere Konter (T58).
- Eigene Arten im ersten Ausbau: Soldaten, Bogenschützen, Reiter, Magier, Greifenreiter, Belagerungsgeräte wie Katapulte und Priester, die Verbündete heilen.
- Der Magier ist ein schneller Fernkämpfer, teurer und zerbrechlicher als Bogenschützen, und darf auf Mauer und Turm.
- Der Greifenreiter ist ein Flieger, die vierte Rolle: am schnellsten, in Luftlinie. Nahkämpfer am Boden treffen ihn kaum, Fernkampf voll. Er klärt Heere auf und landet nur auf Türmen.
- Das Katapult ist sehr langsam, steht nur auf einer Geschützstellung und beschießt das Heer im Aufmarsch schon vor dem Sturm. Es ist stark gegen Höllengolems, schwach gegen Imps und im Nahkampf wehrlos.
- Dämonen an der Front sind Imps, Höllengolems und Hexer wie im Action-Teil. Dazu kommen ein fliegender Dämon, der über Mauern auf Fernkämpfer und Katapulte fliegt, mit Greifenreitern und Fernkampf als Konter, ein Belagerungsdämon, der Mauern und Türme aus der Ferne zerstört, mit Reitern und Katapulten als Konter, und ein Beschwörer, der jeden Tag Dämonen dazu beschwört.
- Befestigungen haben eine Stufe, einen Zustand und lassen sich reparieren, nach dem Vorbild Supremacy 1914. Auf Mauern dürfen Nah- und Fernkämpfer, auf Türme nur Fernkämpfer, Reiter auf keine.
- Einheiten ohne Platz kämpfen nach der Haltung, die der Spieler je Ort wählt: im Feld davor oder als Reserve dahinter.
- Sicht: Vor den Linien sind Größe und Mischung eines Heers grob zu sehen, genau erst nach Aufklärung. Hinter den Linien der Dämonen braucht es Aufklärung.
- Normale Einheiten sind Menschen, die der Held in der Menschenwelt für sich gewinnt. Dörfer, Städte und besondere Orte wie Kloster, Gestüt, Magierschule und Greifenhorst stehen als Siedlungen auf der Karte. Fällt die zugehörige Linie, ist die Siedlung verloren.
- Gewonnene Siedlungen ersetzen die Gebäude der Basis: Dörfer und Städte liefern Soldaten und Bogenschützen, Gestüte Reiter, Klöster Priester, Magierschulen Magier und Greifenhorste Greifenreiter. Nur Katapulte baut eine Werkstatt der Basis mit Erz.
- Die Versorgung bleibt eine einzige Größe. Sie kommt nur aus gewonnenen Siedlungen hinter gehaltenen Linien, je nach Gesinnung mehr oder weniger. Jede Einheit kostet Versorgung, besondere Arten zusätzlich Erz.
- Der Held darf auch Siedlungen in Abschnitten der Kirche gewinnen. Weil er ihr die Menschen abwirbt, kostet das einmal je Kirchensiedlung und Welt Rückhalt.
- Geister sind nur besondere Einheiten: Offiziere, die einen Ort führen, und die drei Kameraden des Helden mit eigener Fähigkeit, in diesem Plan und im Code noch Legenden genannt. Alle sind Soldaten der Vorhut, die in der Hölle gefallen sind, die Kameraden im Prolog (geändert am 19. Dezember 2026, Spielkonzept, Abschnitt 4). Der Held befreit sie aus Ketten in der Hölle. Fällt ein Geist, ziehen ihn die Dämonen zurück in Ketten, und der Held kann ihn erneut befreien.
- Die Dämonen nehmen Menschen gefangen und halten sie in der Hölle, um sie auszusaugen. Die Gefangenen altern und sterben dabei nicht und liefern den Dämonen ständig Energie, mit der sie Portale öffnen und offen halten. Das Budget des Fürsten für neue Portale wächst deshalb mit der Zahl der Gefangenen.
- Verschleppt werden Menschen, die beim Fall einer Linie nicht evakuiert sind, Menschen hinter einem offenen Durchbruch und ein Teil der Truppen, die beim Fall einer Linie verloren gehen.
- Gewöhnliche Gefangene kehren lebend zurück und zählen als gewonnene Menschen. Wer an der Front viel verliert, findet unten mehr Gefangene (Spielkonzept, Abschnitt 4).
- Die Truppen der Kirche bleiben vorerst eine Zahl ohne Art.
- Der Held steht nicht auf der Karte, seine Einsätze kosten ihre Tage wie bisher.
- Der Verteidigungseinsatz übernimmt nur die Mischung der Dämonen. Neue Dämonen kommen zuerst an die Front und werden im Einsatz bis zu ihrer Figur durch eine bekannte Art ersetzt.
- Die aktive Linie schützt alle verbliebenen Siedlungen ihres Abschnitts. Eigene Trupps dort und zusätzlich Gerettete bei erfolgreicher Verteidigung heben deren Gesinnung zum Helden. Ein Durchbruch senkt sie. Sinkt die Gesinnung unter 50, sinkt nur der Ertrag. Der Besitz bleibt bis zum Fall der zugehörigen Linie.
- Versorgung liefern nur Dörfer und Städte, besondere Orte nur ihre Art.
- Das Gestüt liegt im Abschnitt des Spielers, Kloster, Magierschule und Greifenhorst liegen in Abschnitten der Kirche.
- Bis zur Zwischenprüfung galt der Stand vor Teil 4d. Seit T71 gelten wieder die Zielwerte aus Schritt 1b.
- Ein vollständiger Sieg soll extrem schwer bleiben (Spielkonzept, Abschnitt 5).

**Vorschläge:** alles Übrige, also alle Zahlen, die Rechenregeln, die Lage der Siedlungen innerhalb eines Abschnitts, die Herkunft der Offiziere, die Konter außerhalb des Dreiecks, die neuen Zielwerte, die Teilung in Kern und Ausbau, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage
- Je Abschnitt rechnet die Front mit Zahlen: eigene Truppen, Truppen der Kirche, Befestigung und das Heer davor (`sim/front.gd`).
- Je Abschnitt und Tag verliert die aktive Linie 100 / 14 × (Druck / Verteidigung) ^ 1,5 Zustandspunkte. Fällt der Zustand auf 0, fällt die Linie. Dabei gehen ein Viertel der eigenen Truppen und die ganze Befestigung verloren. Flüchtlinge stellen danach 15 Stärke eigener Truppen an der nächsten Linie, auch in Abschnitten der Kirche.
- Ein Sturm öffnet sofort einen Durchbruch (`sim/fuerst.gd`). Der kostet 5 Tage lang je 8 Punkte, also 40 der etwa 43 Punkte, die ein Sturm im Mittel kostet (zweite Prüfung). Vorzeitig schließt ihn nur der Held. Mit dem Verhältnis von Druck und Verteidigung wächst zudem die Chance auf einen Durchbruch ohne Sturm.
- Es gibt eine Art Einheit mit Stärke 12. Sie entsteht aus je 40 Versorgung, kommt sofort im Abschnitt an und bleibt dort. Die Versorgung beträgt zu Beginn 12 je Tag, aus allen drei Abschnitten, und sinkt mit jeder verlorenen Linie. Je Welt entstehen so nur etwa 9 neue Einheiten (zweite Prüfung), gegen 100 Starttruppen des Spielers und 200 der Kirche.
- Die Befestigung ist eine Zahl, mit Erz bezahlt (4 je Erz), die täglich um 2 % verfällt. Der Bot verbaut alles Erz im Abschnitt, der es am dringendsten braucht. Nach der zweiten Prüfung bringt eine Welt etwa 145 Erz, ab Tag 10 stammt etwa ein Drittel der Verteidigung aus Erz.
- Die Zielwerte aus Schritt 1b sind schon vor Teil 4d zum Teil verfehlt: Die erste Welt dauert 42,7 bis 43,2 statt 35 bis 40 Spieltage, und das starke Profil siegt zu oft, auf Stufe 0 in 2,9 bis 3,0 % statt höchstens 1 % der Welten, auf Stufe 8 in 21 bis 23 % statt 7 bis 13 % ([Ergebnisse](ergebnisse-zahlenmodell.md), T45).
- Beim Fall jeder Linie kommen pauschal 20 Stärke Gefangene in die Hölle. Menschen, die bis dahin nicht evakuiert sind, gelten nur als verloren. Das Budget des Fürsten für neue Portale wächst fest um 1 je Tag.
- Erledigt: getrennte Währungen für Basis und Held (T44), Energie aus Verteidigungseinsätzen (T45), Erz als Fund in der Hölle (T47).

## Inhalt

Zahlen und Namen sind Startwerte. Teil 4d entsteht in zwei Stufen. Der **Kern** enthält die drei Rollen des Dreiecks, die Mauer, die Haltung, die Siedlungen des eigenen Abschnitts und die Offiziere. Der **Ausbau** bringt die übrigen Arten, Turm und Geschützstellung, die Gesinnung und die Legenden. Was nur zum Ausbau gehört, ist markiert.

- **Karte** – Orte und Wege sind fest. Die Zahlen geben Wegtage an. Die Siedlungen liegen einen Wegtag hinter ihrer Linie. Fällt eine Linie, wird ihr Ort zum Aufmarschraum vor der nächsten. Die Luftlinie für Flieger ergibt sich aus den Ortslagen in Wegtagen im Modell, unabhängig von der Darstellung auf dem Bildschirm.

  ```text
         [Portal]               [Portal]               [Portal]
            |2                     |2                     |2
       (Aufmarsch 1)          (Aufmarsch 2)          (Aufmarsch 3)
            |1                     |1                     |1
        [A1 Linie 1]-----2-----[A2 Linie 1]-----2-----[A3 Linie 1]
             Dorf |1        Kirchendorf |1        Magierschule |1
        [A1 Linie 2]-----2-----[A2 Linie 2]-----2-----[A3 Linie 2]
      Stadt, Gestüt \2         Kloster |2       Greifenhorst /2
                     \---------------[Basis]---------------/
                                 Werkstatt, Thron
  ```

- **Bewegung:** Reisezeit = Länge des ganzen Wegs / Tempo der Art, aufgerundet auf ganze Tage. Von der Basis zur Linie 1 eines Abschnitts sind es 3 Wegtage: Soldaten brauchen 3 Tage, Reiter 2, Katapulte 6. Wer unterwegs ist, kämpft nicht. Ein Befehl kostet keine Spielzeit und kann alle Trupps eines Orts zugleich ziehen lassen. Die Bewegung läuft mit jedem Tag weiter, auch während der Einsätze des Helden. Die Heere der Dämonen ziehen nicht über die Karte, sie sammeln sich wie heute im Aufmarschraum.
- **Rollen und Konter** – Im Dreieck gelten die Faktoren 2 gegen die unterlegene Rolle, 0,5 gegen die überlegene und 1 gegen die eigene. Sind nur die Kernrollen aktiv, werden sie wie in T58 durch ihren exakten Mittelwert 7/6 geteilt. Im Ausbau sind die Tabellenwerte Ausgangswerte. Für jede aktive Rollenmenge ergeben die relativen Faktoren je Zeile und Spalte im Mittel 1. So zählt eine ausgewogene Seite gegen jede einzelne Rolle einfach. Die halbe Grundstärke der Unterstützung bleibt davon unabhängig.

  | Rolle | Menschen | Dämonen | stark gegen | schwach gegen |
  |---|---|---|---|---|
  | Fußvolk | Soldaten | Höllengolems | Schnelle | Fernkampf. Trifft Flieger kaum (0,3-fach) |
  | Schnelle | Reiter | Imps | Fernkampf, Belagerung, Unterstützung | Fußvolk. Trifft Flieger kaum (0,3-fach) |
  | Fernkampf | Bogenschützen, Magier | Hexer | Fußvolk, Flieger | Schnelle |
  | Flieger (Ausbau) | Greifenreiter | Flugdämon | Belagerung, Greifenreiter auch Flugdämonen. Fliegt über Feld und Mauer direkt zu Fernkampf und Belagerung | Fernkampf |
  | Belagerung (Ausbau) | Katapulte | Belagerungsdämon | Befestigungen, Fußvolk, Katapulte auch Belagerungsdämonen | Schnelle |
  | Unterstützung (Ausbau) | Priester | Beschwörer | – | Schnelle |

- **Rechenregel der Konter:** Je Ort zählt jeder eigene Trupp in der Verteidigung mit dem Faktor seiner Rolle gegen die Mischung der Dämonen dort, gemittelt nach ihren Anteilen. Seinen Verschleiß verändert ebenso der Faktor der Dämonen gegen seine Rolle. Truppen der Kirche, Mauer und Held zählen einfach, der Druck bleibt, wie er ist. Ist eine Seite ausgewogen gemischt, zählt die eigene Truppe zusammen einfach, und die Front rechnet wie bisher. Jeder Trupp zählt für sich, damit ein weiterer Trupp die Verteidigung nie senkt, auch ein unterlegener nicht. Die Reserve zählt nicht in der täglichen Verteidigung, sie kämpft am Durchbruch (Haltung). Beispiel gegen ein Heer aus 60 % Höllengolems und je 20 % Imps und Hexern: Bogenschützen zählen 1,29-fach, Soldaten 0,94-fach, Reiter 0,77-fach. 4 Stärke Bogenschützen in Reserve senken den Zusatzverlust von 8 auf rund 5,43.
- **Mischung der Dämonen** – Die Mischung gilt für den ganzen Druck eines Abschnitts aus Grunddruck, Portalen und Sturm. An der Front handelt für den Fürsten in jeder Welt ein anderer Feldherr, die Persönlichkeit ist seine (entschieden am 26. Dezember 2026, Spielkonzept, Abschnitt 5). Mit jedem Schub wählt der Fürst je Abschnitt eine aktive Leitrolle. Etwa jedes zweite Mal folgt er seiner Neigung, sonst wählt er zufällig. Der aggressive Fürst neigt zu Höllengolems, der geduldige zu Hexern. Der listige neigt zu einer der passenden Gegenrollen zur stärksten Rolle des Spielers in seinem zwei Tage alten Lagebild. Die Leitrolle erhält 60 % mit gleichverteilter Streuung um 10 Prozentpunkte, die nächste aktive Rolle ein bis zwei Drittel des Rests. Die übrigen aktiven Rollen teilen den verbleibenden Anteil gleichmäßig.
- **Eigene Arten.** Tempo in Wegtagen je Tag. Neue Trupps haben Stärke 12. Die 100 Stärkepunkte zu Beginn verteilen sich gleichmäßig auf neun Trupps, je drei Soldaten, Bogenschützen und Reiter. Trupps kosten keinen Unterhalt, der Verschleiß begrenzt ihre Zahl wie heute.

  | Art | Rolle | Tempo | Kosten | Herkunft | Plätze | Stufe |
  |---|---|---|---|---|---|---|
  | Soldaten | Fußvolk | 1 | Versorgung | Dorf, Stadt | Mauer | Kern |
  | Bogenschützen | Fernkampf | 1 | Versorgung | Dorf, Stadt | Mauer, Turm | Kern |
  | Reiter | Schnelle | 2 | Versorgung und Erz | Gestüt | keine | Kern |
  | Katapulte | Belagerung | ½ | Versorgung und Erz | Werkstatt der Basis | Geschützstellung | Ausbau |
  | Magier | Fernkampf | 2 | Versorgung und Erz | Magierschule | Mauer, Turm | Ausbau |
  | Greifenreiter | Flieger | 3, Luftlinie | Versorgung und Erz | Greifenhorst | Turm | Ausbau |
  | Priester | Unterstützung | 1 | Versorgung und Erz | Kloster | Mauer | Ausbau |

  Jede Art des Ausbaus hat eine Aufgabe, die keine andere erfüllt:
  - Magier sind der schnelle Konter gegen Fußvolk, wie Reiter der schnelle Konter gegen Fernkampf. Weil sie zerbrechlich sind, verlieren sie beim Fall einer Linie die Hälfte statt ein Viertel.
  - Priester eines Orts heilen nach dem Verschleiß zusammen bis zu 1 Stärke je Tag, höchstens bis zur vollen Truppstärke von 12.
  - Katapulte verteidigen und beschießen den Aufmarsch vor der Sturmwahl nur von einer Geschützstellung an der aktiven Linie aus. Ohne Platz gilt der Verschleiß der Haltung. Am Durchbruch tragen sie als Reserve nichts bei.
  - Greifenreiter klären auf (unten unter „Sicht“).
- **Dämonen.** Flugdämon und Belagerungsdämon sind Arbeitsnamen. Ihre Figuren und ihre Aufgaben in der Hölle plant der [Plan für Animationen und Figuren](plan-animationen.md).

  | Art | Rolle | Besonderheit | Im Verteidigungseinsatz | Stufe |
  |---|---|---|---|---|
  | Imp | Schnelle | – | vorhanden | Kern |
  | Höllengolem | Fußvolk | beschädigt Befestigungen leicht | vorhanden | Kern |
  | Hexer | Fernkampf | trifft Flieger voll | vorhanden | Kern |
  | Flugdämon | Flieger | fliegt über Mauern auf Fernkämpfer und Katapulte | bis zur Figur als Imp | Ausbau |
  | Belagerungsdämon | Belagerung | beschädigt Befestigungen stark aus der Ferne | bis zur Figur als Höllengolem | Ausbau |
  | Beschwörer | Unterstützung | ruft in jedem Kampf fortlaufend Dämonen herbei, auch im gewöhnlichen Tageskampf (Frage 3) | bis zur Figur als Hexer | Ausbau |

- **Befestigungen** an jeder Linie, mit den Stufen 1 bis 3. Sie ersetzen `befestigung`, `befestigung_verfall_je_tag` und den Regler „Befestigen“.

  | Befestigung | Plätze je Stufe | Wirkung | Wer darauf darf | Stufe |
  |---|---|---|---|---|
  | Mauer | 2 / 4 / 6 | Verteidigung 20 / 35 / 50 × Zustand / 100. Trupps auf ihr zählen 1,5-fach, zusätzlich zum Faktor ihrer Rolle. | Soldaten, Bogenschützen, Magier, Priester | Kern |
  | Turm | 1 / 2 / 3 | Nur Fernkämpfer erhalten Verstärkung und Schutz vor dem Zusatzverschleiß durch Flugdämonen | Bogenschützen, Magier, Greifenreiter | Ausbau, mit den Greifenreitern |
  | Geschützstellung | 1 / 2 / 3 | Nur von hier schießen Katapulte | Katapulte | Ausbau, mit den Katapulten |

  - **Bau:** Stufe 1 kostet 10 Erz, Stufe 2 15 Erz und Stufe 3 20 Erz, jede Stufe braucht 2 Bautage. Gebaut werden darf an jeder gehaltenen Linie, auch an Linie 2 im Voraus und an Linien der Kirche, mit eigenem Erz. Die Plätze gehören den Trupps des Spielers, die Verteidigung der Mauer zählt für die ganze Linie. Die Kirche baut selbst nicht.
  - **Erz:** Alle Mauern zusammen müssen etwa so viel Erz binden können, wie eine Welt bringt. Sonst verliert die Hölle ihren Wert für die Front. Nach der zweiten Prüfung senkt schon eine Obergrenze von 50 je Abschnitt den Vorsprung der gemischten Strategie von 32 auf 21 %. Paket 4 prüft deshalb die Dauer und diesen Vorsprung zusammen.
  - **Zustand** – Er läuft von 100 bis 0. Höllengolems und stärker noch Belagerungsdämonen senken ihn nach Druckanteil. In T57 kostet jeder Druckpunkt der Höllengolems 0,1 Zustand. Nach der Schlacht und den Erzaufpreisen für Trupps repariert die Welt in der Reihenfolge der Abschnitte, je Abschnitt von vorn nach hinten, je Ort erst Mauer, dann Geschützstellung, dann Turm. Je volle 5 fehlende Punkte kostet das 1 Erz, solange der Vorrat reicht. Der Spieler kann die Reparatur je Ort abschalten.
  - **Zerstört:** Bei 0 ist die Befestigung zerstört. Ihre Verteidigung entfällt, und ihre Besatzung folgt der Haltung des Orts.
  - **Plätze** – Die Besatzung bleibt, je Trupp höchstens ein Platz. Freie Turmplätze gehen zuerst an Greifenreiter, dann an Fernkämpfer. Auf der Mauer haben Fernkämpfer weiter Vorrang. Katapulte beziehen freie Geschützstellungen. Der Spieler kann Plätze tauschen.
- **Haltung je Ort:** Sie gilt für Trupps ohne Platz, im Kern also für Reiter und für Trupps, für die die Mauer voll ist.
  - **Feld** – Die Trupps verteidigen täglich und tragen den vollen Verschleiß. Katapulte brauchen zum Verteidigen eine Geschützstellung. Flugdämonen erhöhen den Verschleiß kämpfender Fernkämpfer und Katapulte auch auf Mauer und Geschützstellung.
  - **Reserve:** Sie zählt nicht in der Verteidigung und trägt keinen Verschleiß. Öffnet sich an ihrer Linie ein Durchbruch, auch durch einen Sturm, kämpfen die bei seinem Beginn bereits anwesenden Reservisten mit Ausnahme der Katapulte. Je 2 gewichtete Stärkepunkte senken den täglichen Zusatzverlust um 1 Punkt, von 8 auf mindestens 0,5 (T71). Wer erst während des Durchbruchs in die Reserve geht, kämpft an ihm nicht. Wer die Reserve verlässt, verliert seinen Beitrag für diesen Durchbruch. Ohne stehende Mauer gilt die Feldwirkung.
  - Schließen kann einen Durchbruch weiter nur der Held (Spielkonzept, Abschnitt 4). Die Haltung ist so eine Abwägung vor dem Durchbruch: Das Feld hält die Linie täglich, die Reserve fängt einen Durchbruch ab, vor allem, während der Held in der Hölle ist. Sammelt sich ein Heer zum Sturm, lohnt eine Reserve, deren Rolle seine Leitrolle kontert.
- **Vordere Linie fällt** – Die Trupps dort verlieren beim Rückzug an die nächste Linie ein Viertel ihrer Stärke, Magier die Hälfte. Befestigungen und Siedlungen an der Linie sind verloren, ein Geist dort liegt wieder in Ketten. Bodentruppen auf dem Weg dorthin halten am letzten Ort davor. Greifenreiter auf dem Flug zu einem verlorenen eigenen Ziel kehren zum Start zurück, bei dessen Verlust zur Basis. Flüchtlinge stellen wie bisher 15 Stärke an der nächsten Linie als Trupp Soldaten, auch in Abschnitten der Kirche.
- **Letzte Linie fällt** – Gewinnt der Held den Endkampf, steht die Linie wieder. Die Trupps bleiben dort ohne Rückzugsverlust. Befestigungen und Siedlungen bleiben verloren, die Geister dort kommen in Ketten. Mit dem Verlust der eigenen Stadt endet auch die Werkstatt. Gewonnene Siedlungen hinter gehaltenen Linien der Kirche liefern und produzieren weiter.
- **Siedlungen und Versorgung:** Zu Beginn gehören dem Spieler Dorf, Stadt und Gestüt in seinem Abschnitt. Das Dorf liegt hinter Linie 1, Stadt und Gestüt liegen hinter Linie 2. So bleiben nach dem Fall der eigenen Linie 1 die Reiter. Versorgung liefern nur gewonnene Dörfer und Städte hinter gehaltenen Linien, besondere Orte liefern nur ihre Art.
  - **Startwerte** – Bei voller Gesinnung und ohne Kürzung liefern Dorf und Stadt täglich 4 und 8, zusammen 12. Nach dem Fall der eigenen Linie 1 bleiben dann 8. Mit dem Kirchendorf sind insgesamt bis zu 16 möglich.
  - Die Siedlungen ersetzen `versorgung_je_abschnitt` und `gebiet_anteil`. Die Kürzung bei Misstrauen der Kirche bleibt.
- **Gesinnung (Ausbau)** – Die verbliebenen Siedlungen eines Abschnitts teilen einen Wert von 0 bis 100. Im eigenen Abschnitt beginnt er bei 100, in den Abschnitten der Kirche unter 50. Ab 50 gewinnt der Held jede verbliebene Kirchensiedlung und zahlt je Ort einmal Rückhalt. Der erste Gewinntag bleibt je Ort erhalten. Unter 50 sinkt nur der Ertrag. Der Besitz endet mit dem Fall der zugehörigen Linie.
  - Der Anteil eigener Trupps an der täglichen Verteidigung der aktiven Linie und die bei erfolgreicher Verteidigung dieser Linie zusätzlich Geretteten heben die Gesinnung. Jeder neue Durchbruch senkt sie einmal, auch beim Sturm. Nach Linienverlusten die Tagesbilanz einmal je Abschnitt anwenden und begrenzen. Erst nach den Gewinnen und ihren Kosten folgen Versorgung und Produktion. Der Tagesertrag ist Grundwert × Gesinnung / 100 × Kirchenfaktor.
- **Produktion** – Der Spieler wählt Art, Herkunft und Sammelpunkt. Nach drei Tagen steht der Trupp am Herkunftsort und zieht zum Sammelpunkt. Die Wahl wiederholt sich, ohne feste Art entstehen verfügbare Arten reihum. Die automatische Herkunft nimmt den passenden gehaltenen Ort mit dem kürzesten Weg zum Sammelpunkt, ohne Ziel zur aktiven eigenen Linie. Für Befehle und jeden Start gilt das Angebot der Welt. Versorgung und Erzaufpreis fallen je Start an, für Reiter anfangs 5 Erz. Die Werkstatt der Basis kostet einmal Erz.
  - Verliert der Held eine Herkunft, verfallen die dort laufenden Aufträge ohne Erstattung. Eine feste Wahl des Spielers pausiert, der Bot wechselt bei entfallener Art zu Reihum. Die Produktionsanzeige nennt den Grund.
- **Gefangene:** Sie zählen in Menschen, ein Stärkepunkt Truppen entspricht 10 Menschen. Sie bleiben in der Hölle, bis der Held sie befreit. Zu Beginn liegen dort schon Gefangene aus dem bisherigen Krieg, Startwert 5.000 Menschen (T60). Das ersetzt `gefangene_je_linie`. Verschleppt werden:
  - beim Fall einer Linie alle Menschen hinter ihr, die noch nicht evakuiert sind,
  - an jedem Tag, an dem ein offener Durchbruch Schaden anrichtet, vor der Evakuierung 5 % der Menschen hinter der Linie, die noch nicht evakuiert sind,
  - beim Fall einer Linie die Hälfte der Truppen, die dabei verloren gehen.
- **Budget des Fürsten:** Es wächst seit T71 täglich um 0,6 + 0,5 × Gefangene / Gefangene zu Beginn. Anfangs sind das 1,1 Punkte, nach Befreiung aller Gefangenen noch 0,6 (Spielkonzept, Abschnitt 5).
- **Befreien:** Gefangene liegen in manchen Räumen, wie das Erz (T47), umso mehr, je mehr die Dämonen halten. Sie zählen als Beute. Stirbt der Held, fällt ein Teil zurück in Ketten. Bei der Rückkehr kommen sie als gewonnene Menschen in den Vorrat der Versorgung. Sie bringen so viel Versorgung, dass eine Welt im Mittel so viel Stärke bringt wie heute die Befreiten, etwa 40 bis 50. Startwert: 0,02 Versorgung je Mensch (T60). Im Zahlenmodell befreit ein erfolgreicher Einsatz des Bots einen Anteil des Vorrats nach Tiefe. Das ersetzt `befreite` als Stärke, die direkt an der Front ankommt.
- **Geister:** Sie sind Soldaten der Vorhut, die in der Hölle gefallen sind. Sie liegen sehr selten in Ketten und kommen bei der Rückkehr des Helden am Thron an. Von dort ziehen sie mit Tempo 2 über die Karte.
  - Ein **Offizier** war ein Anführer der Vorhut, der Held findet im Mittel etwa einen je Welt. Startwert: Ein erfolgreicher Einsatz des Bots findet ihn in Tiefe 1 / 2 / 3 mit 10 / 17 / 30 % (T61). Er führt einen Ort: Alle eigenen Trupps dort zählen stärker, Startwert 20 %. Er kämpft selbst kaum und braucht keinen Platz. Je Ort führt höchstens ein Offizier. Am Thron dürfen mehrere ohne Bonus auf ihre Zuweisung warten.
  - Eine **Legende** (Ausbau, Arbeitsname) ist ein benannter Hellbound, der selbst kämpft und eine eigene Fähigkeit hat. Zunächst gibt es eine Legende mit fester Verteidigungsstärke ohne Platz, Haltung, Konter, Verschleiß oder Heilung. Sie kann neben einem Offizier stehen, dessen Bonus nur Trupps verstärkt. Sie hält einen Durchbruch an ihrem Ort zwei Tage auf (Frage 4). Startwerte für Alvar sind 8 Stärke und 1 / 2 / 3 % Fundchance je erfolgreichem Hölleneinsatz in Tiefe 1 / 2 / 3.
  - Fällt die Linie eines Geistes, liegt er wieder in Ketten. Gibt es mehrere mögliche Funde derselben Art, haben erneut Gefangene Vorrang. Offizier und Legende können im selben Einsatz gefunden werden.
- **Sicht** – Vor jeder Linie, auch denen der Kirche, sieht der Spieler die Leitrolle und die auf zehn gerundete Stärke des Aufmarschs. Eigene Orte, das Heer am vom Helden verteidigten Durchbruch, laufende Stürme mit ihrem Druck und offene Durchbrüche sieht er genau. Ohne Aufklärung bleiben die Portale verborgen. Für Anzeige, Prognose und Frontbefehle des Bots gilt bei gleicher Heldenaktion dieselbe Sicht. Der Bot wählt den Einsatz des Helden weiter nach der tatsächlichen Lage (T56).
  - **Aufklärung** – Greifenreiter ziehen zum Aufmarschraum oder zum Portalort eines Abschnitts und klären dort ohne Landung oder Linienkampf auf. Vom Eintreffen bis zum Abzug des letzten Aufklärers ist am aktuellen Aufmarschraum das Heer genau sichtbar, am Portalort die Zahl offener Portale. Dort erscheinen auch Zeitpunkt, Leitrolle und Grunddruck des nächsten Schubs, sobald das verzögerte Lagebild feststeht. Der Portalort ist auch bei null offenen Portalen wählbar. Nach Linienfall erfordert der neue Aufmarschraum einen eigenen Anflug.
- **Kirche:** Ihre Truppen bleiben eine Zahl ohne Art und zählen einfach, wie eine ausgewogene Truppe.
- **Strategie-Teil:** Die Karte ersetzt die Felder der Abschnitte. Einheiten und Heere sind Bildmarken. Ein gewählter Ort zeigt Mauer, Besatzung, Haltung, das Heer davor und die Prognose.
  - **Befehle** – Trupps einzeln oder gemeinsam ziehen, Haltung wählen, Befestigungen bauen und ausbauen, Reparatur abschalten, Plätze tauschen, Werkstatt kaufen, Art, Herkunft und Sammelpunkt der Produktion wählen.
  - **Gefangene:** Die Karte zeigt, wie viele Menschen die Dämonen gefangen halten.
  - **Kampfbericht** – Er nennt Änderungen mit Ort, Tag, Ursachen und tatsächlicher Wirkung nach damaliger Sicht. Dazu gehören Linien- und Siedlungsverluste, Durchbrüche, Verschleppungen, Vor- und Nachteile durch Konter mit den betroffenen Trupps und Linienpunkten, Beschuss vor dem Sturm und je Befestigung der gesamte Zustandsverlust vor Reparatur samt beteiligten Arten.
  - Im Ausbau kommen Ansichten der Siedlungen mit Gesinnung und der Geister hinzu. Der Bericht zeigt bei Durchbruch oder zusätzlicher Rettung die Tagesbilanz des Abschnitts und bei Gewinn die gezahlten Rückhaltkosten je Siedlung.
- **Zeitbudget:** Ein gewöhnlicher Tag im Strategie-Teil braucht etwa eine Minute. Ein Tag mit einem neuen Sturm oder Durchbruch braucht höchstens etwa drei. Ein Durchbruch, der schon offen ist, verlangt keinen neuen Handgriff. Deshalb laufen Plätze, Reparatur und Produktion mit ihrem Sammelpunkt von selbst weiter, bis der Spieler eingreift.
- **Verteidigungseinsatz** – Er übernimmt die Mischung am Durchbruch. Die Anteile der Ersatzarten zählen vor Hinweis, Rundung und Restübertrag zu den drei vorhandenen Arten. Für die Wellen gilt weiter der Faktor drei (T62). Eigene Einheiten und Befestigungen erscheinen im Einsatz nicht.

## Zahlenmodell zuerst

Jedes Paket kommt erst in die Weltsimulation, dann ins Spiel. Die Werte, auch der Aufbau der Karte, stehen in `sim/sim_werte.gd`.
- Stufe B misst an der Tabelle in Schritt 1b und vergleicht Dauer und Siegquoten mit T71 bei den Seeds 1, 7001 und 20001 ([Ergebnisse](ergebnisse-zahlenmodell.md)). Für Schalter, Messläufe und Regression gelten die [Prüfungen für Stufe B](../tickets/README.md#prüfungen-für-stufe-b-von-teil-4d).
- **Spielstand:** Jedes Paket, das der Welt Felder hinzufügt, sichert sie im Spielstand und hebt dessen Version. Ältere Stände lehnt das Spiel wie bisher ab (`sim/spielstand.gd`), eine laufende Welt beginnt dann neu.
- **Schalter** – In Stufe A gibt es für `--vergleich` die Schalter `reisezeit`, `konter`, `sicht`, `befestigungen`, `haltung`, `siedlungen`, `gefangene` und `geister`. Für die Rückkehr zum Stand vor T54 gelten die [Referenzeinstellungen und Prüfungen für Stufe A](../tickets/README.md#prüfungen-für-stufe-a-von-teil-4d). In Stufe B kommt je Modellpaket ein Schalter für `--ohne` und `--vergleich` hinzu.
- **Bot:** Er spielt die Front in drei Varianten:
  - **Wie heute** ist der Maßstab. Er baut ausgewogen, schickt neue Trupps dorthin, wo die Prognose am knappsten ist, baut dort die Mauer aus und lässt alle Trupps im Feld. Mit ihm verschiebt ein Paket die Dauer der ersten Welt um höchstens einen Spieltag, sonst nennen die Ergebnisse den Grund. Jedes Paket nennt dazu die Siegquote des starken Profils auf Stufe 0 und 8. Sie soll nicht steigen.
  - **Faul** legt am ersten Tag alles fest: ausgewogene Produktion mit dem Sammelpunkt im eigenen Abschnitt, alle Trupps im Feld, Mauerausbau und Offiziere an der aktiven eigenen Linie. Diese Aufträge laufen ohne spätere taktische Entscheidung weiter.
  - **Kontert** berücksichtigt beim Verteilen auch gewinnbare Siedlungen. Er baut gegen die sichtbare Leitrolle, verlegt bei sichtbarer Sturmgefahr nach geschätzter Haltedauer und stellt bei Gefahr und vor Hölleneinsätzen eine Reserve. Mauern baut er auch an Linie 2. Gegen Belagerungsdämonen bevorzugt er Katapulte. Gegen Höllengolems bevorzugt er bei aktivem Paket 17 Magier, ersatzweise Bogenschützen. Ist Paket 17 inaktiv, gilt die Katapultwahl aus T91.
- Im Ausbau klären „wie heute“ und „kontert“ mit Greifenreitern auf. „Kontert“ nutzt die Vorwarnung zum Verlegen.
- Für die Ursache „Konter“ vergleicht das Modell dieselbe Aufstellung am selben Tag mit neutralen Rollenfaktoren. Grundstärken und Platzboni bleiben gleich.
- **Frontziele** ab Paket 5 in Schritt 1b und in `sim/lauf.gd`, denn erst dann wirken Konter, Verlegen, Mauer und Reserve zusammen:
  - Vorbereitung lohnt sich: Der Bot, der kontert, überlebt im Mittel mindestens 10 % länger als der faule.
  - Ein vorbereiteter Sturm kostet die Linie im Mittel höchstens zwei Drittel der Zustandspunkte, die ein Sturm beim faulen Bot kostet.
- **Messpunkt nach Paket 5**, vor den Paketen 9 bis 12 im Spiel. Paket 8 hängt nur an Paket 2 und kann früher kommen. Verfehlt der Bot dort die neuen Zielwerte, werden zuerst der Anteil der Leitrolle und die Neigungen des Fürsten angepasst. Reicht das nicht, entscheidet der Inhaber (Frage 2).

## Reihenfolge

Aus diesen Paketen entstehen die Tickets. Nach jedem Paket lässt sich das Spiel starten.

**Stufe A: Kern**

Zahlenmodell:
1. Karte aus Orten und Wegen mit Reisezeit. Die bisherige Art zieht über die Wege, neue Trupps beginnen in der Basis, der Bot verlegt Trupps. [T54](../tickets/T54.md) zeigt Ankunftstage in den bisherigen Abschnittsfeldern. Die Kartenansicht folgt in T63.
2. Arten und Konter: Soldaten, Bogenschützen und Reiter gegen Höllengolems, Imps und Hexer. Rechenregel, Mischung des Fürsten, Startaufstellung, Flüchtlinge als Trupp Soldaten, Sicht und die Ursache „Konter“.
3. Die drei Varianten des Bots mit der Sicht des Spielers für die Frontbefehle.
4. Mauer mit Stufe, Zustand, Plätzen, Reparatur und Kosten in Erz. Geprüft werden die Dauer und der Vorsprung der gemischten Strategie zusammen.
5. Haltung mit der Reserve am Durchbruch, dazu die neuen Zielwerte und der Messpunkt.
6. Siedlungen des eigenen Abschnitts als Herkunft der Arten und Quelle der Versorgung. Geprüft werden vor allem der Vorsprung der gemischten Strategie und die Aufholquote aus Schritt 1b. Verlorene Linien der Kirche kosten den Spieler dann keine Versorgung mehr.
7. Gefangene aus den drei Quellen, das Budget des Fürsten aus den Gefangenen, dazu die Offiziere. Geprüft werden die Dauer der ersten Welt und die Aufholquote.

Spiel:

8. Verteidigungseinsatz mit der Mischung des Heers (nach 2).
9. Kartenansicht mit Bildmarken und dem Befehl Ziehen (nach 5).
10. Produktion je Art mit Sammelpunkt, Sicht und Kampfbericht (nach 2).
11. Ansicht eines Orts mit Mauer, Plätzen und Haltung (nach 4 und 5).
12. Siedlungen auf der Karte, Gefangene und Offiziere als Fund in den Räumen der Hölle, Offiziere auf der Karte (nach 6 und 7).
13. **Inhaber:** Bilder für den Kern aus Higgsfield: drei Arten, drei Dämonen, Mauer, Siedlungen und Offizier. Bis dahin Grundformen, als Ersatz für ein schwaches Bild Icons von game-icons.net oder Kenney (Spielkonzept, Abschnitt 9).
14. **Zwischenprüfung** (unten). Danach werden die verfehlten Zielwerte aus Schritt 1b neu geeicht, und der Inhaber entscheidet über Stufe B.

**Stufe B: Ausbau, nach der Zwischenprüfung.** Jede neue Art kommt mit ihrem Gegenspieler, damit sich ihr Wert messen lässt.

Zahlenmodell:

15. Siedlungen der Kirche mit Gesinnung und Rückhalt.
16. Katapulte mit Werkstatt und Geschützstellung, dazu der Belagerungsdämon und die Faktoren aller Rollen.
17. Magier und Priester aus Magierschule und Kloster, dazu der Beschwörer.
18. Greifenreiter aus dem Greifenhorst mit Turm, Flugdämon, Flugregeln und Aufklärung.
19. Legenden.

Spiel:

20. Zu jedem der Pakete 15 bis 19 seine Ansicht und Bildmarken: Siedlungen mit Gesinnung, Turm und Geschützstellung, neue Arten und Dämonen.
21. **Inhaber:** Bilder für den Ausbau aus Higgsfield.
22. Teil 4d abnehmen.

Figur, Animationen und Kampfverhalten der drei neuen Dämonen gehören zu Teil 4b (Umsetzungsplan, Teile 4b und 4c).

## Nicht enthalten

Der Held auf der Karte, Dämonen, die über die Karte ziehen, Arten und Befestigungen der Kirche, eigene Einheiten im Action-Teil, Karten per Seed, Gelände, Ausbau von Siedlungen, Hilfe mit Erz und Einsätze des Helden, um Siedlungen zu gewinnen, Erfahrung und Zusammenlegen von Trupps, Kameraden als Einheiten (Teil 4e, Punkt 7) und die Wirkung von Geistern auf den Rückhalt der Kirche.

## Zwischenprüfung und Abnahme

**Zwischenprüfung nach Stufe A.** Der Inhaber spielt mindestens eine Welt mit dem Kern:
- Eine Aufstellung, die die Mischung der Dämonen kontert, hält spürbar besser als eine ausgewogene, und der Kampfbericht nennt den Grund.
- Trupps dorthin zu verlegen, wo ihre Rolle kontert, ist eine Entscheidung: Schnelle kommen rechtzeitig, langsame müssen vorher dort stehen, und am alten Ort fehlen sie.
- Die Mauer und wer auf ihr steht ändern den Ausgang. Ob die Mauer vorn oder an Linie 2 entsteht, ist eine Abwägung.
- Eine Reserve vor einem Einsatz in der Hölle fängt einen Durchbruch spürbar ab, ersetzt den Helden aber nicht.
- Erz, Gefangene und Offiziere aus der Hölle sind an der Front zu spüren. Die Vergleichsläufe aus T60 zeigen, ob Befreiungen das Öffnen neuer Portale verzögern oder ihre Zahl senken.
- Das Zeitbudget hält, gemessen mit der um Tageszeiten ergänzten Aufzeichnung aus T28 und T64.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.

**Ergebnis der Zwischenprüfung, 14. Dezember 2026 (T70).** Der Inhaber urteilt nach den ersten acht Strategietagen einer Welt. In diesem Stand steht keine Mauer, deshalb verschiebt der Inhaber die Urteile zu Mauer, Reserve, Erz und Offizieren in die Abnahme nach Stufe B (T101). Im Modell bringen die Rollenfaktoren dem kontrierenden Bot dagegen keinen Vorsprung, und die Reserve kostet ihn 4 Tage ([Ergebnisse](ergebnisse-zahlenmodell.md#14-dezember-2026--zwischenprüfung-von-teil-4d-t70)).
- Konter und Kampfbericht: erfüllt.
- Verlegen: erfüllt.
- Mauer und Bauort: verschoben.
- Reserve vor einem Einsatz in der Hölle: verschoben, verlangt einen neuen Durchbruch an der Mauer während eines Einsatzes in der Hölle.
- Erz, Gefangene und Offiziere: für Gefangene erfüllt, für Erz und Offiziere verschoben. Befreiungen senken im Modell die Zahl neuer Portale um 21 bis 23 % und die gleichzeitig offener um 18 bis 25 %.
- Zeitbudget: erfüllt. Die fünf gewöhnlichen Tage brauchten 48,0 / 4,2 / 6,4 / 10,8 / 2,3 s aktive Basiszeit, die zwei abgeschlossenen Tage mit neuem Sturm oder Durchbruch 11,9 / 17,4 s. Der laufende Tag 8, ebenfalls mit neuem Sturm oder Durchbruch, stand bei der Auswertung bei 2,3 s.
- Messläufe: erfüllt. Voller Lauf und `--vergleich` sind auf dem Stand des Kerns gelaufen, die verfehlten Zielwerte stehen in den Ergebnissen.

**Entscheidung des Inhabers über Stufe B (T70).** Stufe B folgt wie geplant mit den Paketen 15 bis 19, keines entfällt oder ändert sich. Die Fragen 3 und 4 sind bis vor ihr Paket verschoben.

**Abnahme nach Stufe B.** Der Inhaber spielt mindestens eine vollständige Welt und beurteilt alle Kriterien der Zwischenprüfung einschließlich der verschobenen. Für den fertigen Ausbau gelten die [Messläufe für Stufe B](../tickets/README.md#prüfungen-für-stufe-b-von-teil-4d). T101 darf die vollständigen Läufe von T94 nur bei nachweislich unveränderten Bedingungen übernehmen. Zusätzlich gelten folgende Kriterien.
- Eine Siedlung zu halten oder zu gewinnen ist ein eigener Grund, Truppen an einen Ort zu stellen.
- Jede Art des Ausbaus wird für ihre Aufgabe gebaut, keine bleibt ungenutzt.
- Turm und Geschützstellung ändern den Ausgang.
- Aufklärung lohnt sich mindestens einmal je Welt.
- Wo eine Legende steht, ändert den Ausgang.

**Stand der Abnahme, 19. Dezember 2026 (T101).** Die Messläufe sind gelaufen. Entscheidung des Inhabers: Teil 4d ist abgenommen, die offenen Spielurteile entfallen, weil sich das Spiel in der Ideenphase noch stark ändert. Modellbefunde nach den [Ergebnissen](ergebnisse-zahlenmodell.md#18-dezember-2026--abnahme-von-teil-4d-t101), Tage für die Seeds 1 / 7001 / 20001:
- Konter und Kampfbericht: Urteil entfällt. Im Modell bringen die Rollenfaktoren „kontert“ weiter keinen Vorsprung (−0,2 / −0,2 / +0,1 Tage).
- Verlegen: Urteil entfällt.
- Mauer und Bauort: Urteil entfällt. Ohne Befestigungen hält „kontert“ 6,8 / 7,7 / 7,7 Tage länger.
- Reserve vor einem Einsatz in der Hölle: Urteil entfällt. Es hätte einen neuen Durchbruch an einer besetzten Mauer während eines Einsatzes in der Hölle verlangt. Im Modell kostet die Reserve „kontert“ 2,0 / 1,9 / 1,8 Tage.
- Erz, Gefangene und Offiziere: für Gefangene erfüllt (T70), für Erz und Offiziere Urteil entfällt.
- Zeitbudget: Urteil entfällt. Es hätte die Tageszeilen einer vollständigen Welt verlangt.
- Messläufe: erfüllt. 16 von 27 Zielprüfungen sind erfüllt, gleich wie in T94, die verfehlten stehen in den Ergebnissen.
- Siedlung halten oder gewinnen: Urteil entfällt.
- Jede Art des Ausbaus wird gebaut: Urteil entfällt. Im Modell entstehen Magier bei keinem Bot nennenswert.
- Turm und Geschützstellung: Urteil entfällt.
- Aufklärung lohnt sich: Urteil entfällt. Im Modell bringt sie in höchstens 28 % der Welten eine Vorwarnung.
- Legende: Urteil entfällt. Im Modell schützt Alvar in 4 bis 8 % der Welten einen Durchbruch. Zwei vorbereitete Stände zeigen denselben Sturm mit und ohne Alvar an der Linie (`werkzeuge/legenden_probe.gd`, README).
- Verteidigungseinsatz: Seit T70 fassen die Wellen die Ersatzarten neuer Dämonen zusammen. Urteil entfällt.

## Risiken

- **Konter tragen wenig:** Nach der zweiten Prüfung verlängert auch perfektes Kontern eine Welt nur um etwa 7 %, perfektes Verlegen um 8 %, beides zusammen um 14 %. Der Durchbruch macht den größten Teil des Schadens eines Sturms aus. Deshalb wirkt der Konter vor allem über die Reserve. Ob das reicht, zeigt der Messpunkt nach Paket 5.
- **Reserve zu stark:** Der Zusatzverlust des Durchbruchs ist ein starker Hebel. Nach der zweiten Prüfung verlängern 6 statt 8 Punkte eine Welt um 9 %, 4 statt 8 um 24 %. Die Reserve verlängert damit Welten, die schon zu lang sind. Paket 5 eicht ihre Stärke und Obergrenze.
- **Erz verliert Wert:** Bindet die Mauer weniger Erz als die heutige Befestigung, verliert die Hölle Wert für die Front, und die Wahl „selbst verteidigen oder Hölle“ kippt. Dagegen stehen die Kosten aus Paket 4 und die Prüfung des Vorsprungs.
- **Spielzeit:** Die Schätzung im Spielkonzept, Abschnitt 7, von 3,2 bis 4,4 Stunden für die erste Welt geht von 35 bis 40 Spieltagen aus, das Modell liegt bei 43. Mit Teil 4d schätzt die zweite Prüfung 3,9 bis 5,0 Stunden, nach einer Eichung auf 37 Tage 3,4 bis 4,3. Dagegen stehen das Zeitbudget und die selbsttätigen Abläufe.
- **Siege werden leichter:** Die Hebel von Teil 4d verlängern Welten, und längere Welten bringen dem Helden mehr Energie und mehr Gelegenheiten zum Sieg. Wer Linien hält und viele Gefangene befreit, schwächt zudem den Fürsten. Schon heute siegt das starke Profil zu oft. Deshalb nennt jedes Paket die Siegquote, und die Eichung nach der Zwischenprüfung hält die Zielwerte für den Sieg streng. Dafür eignen sich zuerst der feste Teil des Budgets und die Taten, die ein Sieg verlangt.
- **Spirale nach verlorenen Linien:** Wer Linien verliert, gibt dem Fürsten mehr Gefangene und damit mehr Portale. Das ist hinnehmbar, weil ein Sieg ohnehin extrem schwer sein soll. Die Aufholquote bleibt aber Zielwert, damit eine Welt nicht schon früh entschieden ist. Paket 7 prüft sie.
- **Wenige Trupps:** Je Welt entstehen nur etwa 9 neue Trupps. Im Ausbau teilen sich sieben Arten diese Zahl, eine besondere Art kommt dann je Welt nur ein- bis dreimal vor. Ob das reicht, zeigt die Zwischenprüfung.
- **Viele Stellschrauben:** Spielt der Bot sie schlecht, sagen die Zielwerte wenig. Deshalb kommt jede Regel einzeln und mit Schalter.
- **Sinnlose Angriffe:** Ein Angriff in der Menschenwelt ist erlaubt, aber lange sinnlos. Ohne Warnung opfert ein neuer Spieler Truppen, ohne es zu ahnen. Dagegen steht die Vorschau der voraussichtlichen Verluste (Spielkonzept, Abschnitt 5).
- **Ein Fehler beendet die Welt:** Stirbt der Held in der Menschenwelt, endet die Welt (Spielkonzept, Abschnitt 6). Ein Verteidigungseinsatz dauert etwa 5 Minuten, eine Welt Stunden. Das passt zu einem Roguelike, verlangt aber einen Rückzug, der immer möglich ist, und eine klare Warnung vor dem ersten Verteidigungseinsatz. Platzhalter für den Rückzug: 3 Sekunden, in denen der Held sich bewegt, aber nicht angreift. Das ist lang genug, dass er nicht erst im letzten Augenblick geht, und kurz genug, dass ein rechtzeitiger Rückzug gelingt.
- **Verteidigung wird gemieden:** Weil ein Tod dort die Welt beendet, verteidigt ein vorsichtiger Spieler vielleicht kaum noch oder zieht sich sofort zurück. Das Halten muss sich dann lohnen, etwa mit mehr Energie für einen ganz gehaltenen Durchbruch.
- **Beenden als Ausweg:** Beenden mitten in der Verteidigung zählt als Rückzug ohne Energie. So entkommt ein Spieler kurz vor dem Tod mit einem Klick. Das ist seine eigene Entscheidung, er nimmt sich damit die Spannung. Der Nachteil ist klein: Er verliert die Energie, und der Durchbruch bleibt offen. Ein härterer träfe vor allem Spieler, deren Spiel abstürzt.
- **Flugdämon:** Er passt nicht auf das gemeinsame menschenähnliche Skelett und braucht eigene Animationen (Spielkonzept, Abschnitt 9).

## Offene Fragen

Entscheidung des Inhabers:
1. Senken Geister den Rückhalt der Kirche? Entschieden wird das mit dem Ausbau der Kirche (Umsetzungsplan, Teil 4e, Punkt 2).
2. **Entschieden (T58).** Der Inhaber wählt härtere Konter nur für das Rollendreieck, das Verlegen bleibt erhalten. Am Messpunkt waren beide Frontziele bei allen drei Seeds verfehlt, seit der Eichung in T71 sind sie bei allen dreien erfüllt ([Ergebnisse](ergebnisse-zahlenmodell.md)).

3. **Entschieden (T92).** Jeder Beschwörer ruft in allen Kämpfen fortlaufend Imps herbei, auch bei leerem Aufmarsch. Pro Tageskampf verstärken sie die Schnellen um 20 % des Drucks der Beschwörer und verschwinden am Tagesende. Ein Reitertrupp im Feld an der aktiven Linie unterbindet die Beschwörung. Aufmarsch, Sturmwahl und Mischung des Schubs bleiben davon unabhängig.
4. **Entschieden (T94).** Steht die Legende beim Öffnen an der Linie, entfallen an den ersten zwei Schadenstagen Zusatzverlust und Verschleppung durch den Durchbruch. Die fünf Tage laufen weiter. Die Reserve wird beim Öffnen bestimmt und mindert danach wie bisher den Zusatzverlust. Spätere Ankunft löst keinen Schutz aus. Abzug, Schließung, Ablauf oder Linienfall beenden ihn. Ein Folgesturm ersetzt ihn und prüft die Anwesenheit neu. Weitere Legenden nach einem Spieltest prüfen.

## Prüfungen

**Erste Prüfung, 11. Dezember 2026.** Eingearbeitet: eine Rechenregel für Konter, die Mischung des Fürsten nach Persönlichkeit, der ausgewogene Bot als Maßstab und die Messung am heutigen Stand, das Zeitbudget mit selbsttätigen Abläufen, die Reisezeit über den ganzen Weg, Sicht vor allen Linien, Kern und Ausbau mit Zwischenprüfung, zuerst nur die Mauer, der Offizier im Kern, die Regeln für den Fall einer Linie und die Widersprüche in der Tabelle der Rollen.

Nicht übernommen:
- Härtere Faktoren (2,0 und 0,5): Der Inhaber hat weiche Konter gewählt. Zuerst wird mit Karte gemessen.
- Ein Konterverhältnis je Ort: Dort senkten weitere unterlegene Trupps die Verteidigung. Deshalb zählt jeder Trupp mit seinem eigenen Faktor.
- Ein erster Versuch ohne Karte: Er misst nur neue Trupps, nicht das Verlegen der vorhandenen.
- Der Beschwörer im Kern: Die Haltung hat schon mit Höllengolems und Hexern einen Zweck.
- Die Reserve senkt die Chance eines Durchbruchs: Der Inhaber hat gewählt, dass sie am offenen Durchbruch kämpft.
- Gesinnung gegen Erz oder Bitten: Der Inhaber hat Schutz und Gerettete gewählt und die Regel dafür geschärft (oben unter „Grundlage“).
- Alte Spielstände umwandeln: bleibt ein Vorschlag (Spielkonzept, Abschnitt 9). Bisher lehnt das Spiel ältere Versionen ab.

**Zweite Prüfung, 11. Dezember 2026.** Am Code bestätigt: Ein Sturm öffnet sofort einen Durchbruch, der Bot verbaut alles Erz als Befestigung, und Flüchtlinge stellen Truppen an der nächsten Linie. Eingearbeitet:
- Die Reserve wirkt nur, wenn sie schon beim Beginn des Durchbruchs steht, mit fester Stärke, Obergrenze und dem Faktor ihrer Rolle. So wirkt der Konter auch am Durchbruch, und das Umschalten bei jedem Durchbruch entfällt.
- Trupps auf der Mauer zählen 1,5-fach statt halbem Verschleiß, der kaum wirkt.
- Kosten der Mauer in Erz, Bau an Linie 2 im Voraus und die Forderung, dass die Mauern das Erz einer Welt binden.
- Die Persönlichkeit des Fürsten ist eine Neigung. Die Mischung gilt für den ganzen Druck eines Abschnitts.
- Die Starttruppen als 9 Trupps, Normierung aller Rollen in Paket 16.
- Ein fauler Bot als Vergleich und neue Zielwerte für Vorbereitung und Sturm, der Messpunkt nach Paket 5 statt erst der Zwischenprüfung. Der Zielwert „Keine Art genügt allein“ entfällt, weil sich ein Bot mit nur einer Art in etwa 9 Trupps vom ausgewogenen unterscheidet. Das liegt im Rauschen.
- Sicht als gerundete Größe und Leitrolle, ohne eigenes Paket. Dämonen ziehen nicht über die Karte, dafür zeigt Aufklärung den nächsten Schub am Portal.
- Gestüt hinter Linie 2, Dorf 4 und Stadt 8, Flüchtlinge als Trupp, Gefangene so viel wert wie heute die Befreiten, Prüfung der Aufholquote.
- Sammelpunkt der Produktion, Zeitbudget nur für neue Stürme und Durchbrüche.
- Eine eigene Aufgabe je Art des Ausbaus: Priester heilen bis zur vollen Stärke, Magier sind zerbrechlich beim Fall einer Linie.
- Der Offizier zählt nicht mehr als eigenes Kriterium der Zwischenprüfung. Die Pakete für Mauer und Haltung sowie für Karte und Produktion sind geteilt, der Verteidigungseinsatz mit Mischung kommt zuerst ins Spiel.

Nicht übernommen:
- Die Mischung im Feld hebt oder senkt den Zusatzverlust des Durchbruchs: Die Reserve bringt den Konter schon dorthin, ein zweiter Weg verdoppelte den Hebel.
- Ein Wechsel der Haltung wirkt erst am nächsten Tag: Die Regel zum Beginn des Durchbruchs löst das Umschalten ganz.
- Verlegen sei fast ein Nullsummenspiel: Der Verlust wächst stärker als das Verhältnis von Druck und Verteidigung. Wer Trupps an die bedrohte Linie bringt, senkt den Verlust insgesamt, die Prüfung selbst misst dafür 8 %.
- Ein Vorversuch ohne Karte: Die Pakete 1 bis 5 laufen ohnehin nur im Zahlenmodell, der Messpunkt nach Paket 5 liegt vor allen Paketen im Spiel.
- Plätze auf der Mauer weglassen: Der Inhaber will Plätze. Sie bekommen mit dem Zählbonus eine Wirkung.
- Priester, Magier, Katapult, Turm und Aufklärung streichen: Der Inhaber hat sie gewählt. Jede Art bekommt eine eigene Aufgabe, und Stufe B beginnt erst nach der Zwischenprüfung.
- Den Beschwörer durch mehr Imps im Verteidigungseinsatz ersetzen: Der Inhaber will einen Beschwörer an der Front.
- Geister kehren in Ketten zurück, Kameraden sterben: Das war gewollt, denn Geister sind schon tot. Seit dem 19. Dezember 2026 sind die Kameraden selbst Geister und kehren ebenso in Ketten zurück (Spielkonzept, Abschnitt 3).
