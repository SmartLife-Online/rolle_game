# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Ideenphase. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind Platzhalter, Abstimmung und Zielkurve folgen deutlich später. Tickets entstehen erst nach der Ideenphase. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4 und 6.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wählt damit, wohin und wie tief er geht. Die Hölle bleibt über eine Welt bestehen und wird mit der Tiefe schwerer, ohne sich mit Gegnern zu füllen.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe des Einsatzes, nicht an der Reihe.
- Die Hölle bleibt je Welt bestehen, geräumte Räume bleiben geräumt. Die Karte wird sehr groß, mit Tausenden bis irgendwann Millionen Räumen je Tiefe, weil Welten später sehr lang werden können und der Held dann sehr viele Räume räumt.
- Der Held steigt nur am Eingang ein oder in einem Raum, in dem ihm ein Rückkehr-Ritual gelungen ist.
- Die Karte wird nicht beim Start der Welt berechnet.
- Je tiefer der Held kommt, desto schwerer werden die Räume. Damit sie nicht überfüllen, braucht es Stufen derselben Gegner und später neue Gegner.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Erst wird das Konzept geklärt. Werte, Balance und die Zielkurve der Fähigkeiten kommen deutlich später.

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`). Das trägt Karten jeder Größe.
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Nachbarräume derselben Reihe unterscheiden sich also um höchstens 1. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon, in Reihe 10 stehen bis zu 22 Gegner im Raum.
- Die drei Höllentiefen sind getrennte Karten. Die Tiefe ändert dort nur die Gegenstände, nicht die Gegner. Im Zahlenmodell kostet eine tiefere Tiefe mehr Tage und Energie und bringt mehr Beute (8 / 32 / 70).
- Offizier, Legende und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Alle Gruppen sind gleich groß. Ein Offizier liegt in 1,5 % der Räume, eine Legende in 0,15 %.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden, die Karte drei Reihen.
- Stärke hebt nur den Schaden der Schläge, Zähigkeit nur das Leben, Macht Glut und Zauber. Je Stufe gibt es 2 Punkte, in einer Welt etwa 20.
- Eine Welt hat heute etwa 11 Einsätze in der Hölle mit je 6 bis 7 Räumen, zusammen rund 70 Räume.
- Das Zahlenmodell würfelt Einsätze je Tiefe mit Quoten aus und kennt keine Räume.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Legende und Gegenstand mit Platz und Seltenheit.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch, gemessen an Räumen derselben Reihe. Die Mischung der Gegner bleibt verborgen.
- Damit die Gefahr etwas aussagt, streut die Stärke innerhalb einer Reihe deutlich mehr als heute. Räume mit Offizier, Legende oder vielen Gefangenen sind stärker bewacht. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Die Hölle bleibt bestehen

- **Eine Karte ohne seitliches Ende:** Die Reihen gehen nach hinten ohne Ende weiter, die Spalten nach beiden Seiten. Eine feste Größe braucht es nicht: Ein Raum folgt aus dem Seed, gespeichert wird nur, was der Held verändert hat. So ist jede Schwierigkeit immer in Reichweite, und keine Reihe wird je verbraucht.
- **Gedächtnis:** Geräumte Räume bleiben geräumt, genommene Funde bleiben genommen, Gesehenes und Hinweise bleiben auf der Karte.
- **Anker:** Beim Abstieg wählt der Held den Eingang oder einen Raum, in dem ihm ein Rückkehr-Ritual gelungen ist. Wer tief verankert, beginnt tief. Das greift den Vorschlag auf, dass der Thron den Helden an verschiedene Orte der Hölle schickt (Konzept, Abschnitt 6).
- **Höllentiefen als Abschnitte (Frage 1):** Eine Karte je Welt. Tiefe 1, 2 und 3 sind aufeinanderfolgende Abschnitte ihrer Reihen, mit eigenem Licht, Nebel und eigenen Gegnern. Ein Einsatz kostet Tage und Energie der Tiefe seines Ankers, und die Höllensicht richtet sich nach ihr. Grund: Mit Ankern in drei getrennten Karten ohne Ende erreicht der Held in Tiefe 1 Räume, die schwerer und reicher sind als der Anfang von Tiefe 3, zahlt aber nur die Tage von Tiefe 1. Die Grenzen der Abschnitte werden später festgelegt.
- **Wege durch Geräumtes (Frage 3):** Durch geräumte Räume reist der Held über die Karte, statt sie abzulaufen. Das kostet nur Zeit, die Aufmerksamkeit der Hölle steigt dabei weiter.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Bricht das Spiel mitten im Einsatz ab, bleibt die Karte wie davor.
- **Tod (Frage 5):** Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.

### Paket 3: Was in einem Raum liegt und wann es entsteht

Die Karte wird nicht beim Start der Welt berechnet. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Stärke, Gegner, Energie, Erz, Gegenstand, Gefangenengruppe mit Größe | aus Weltseed und Platz, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten | von der Welt bei Ereignissen platziert | ja |
| Zustand | geräumt, genommen, gesehen, Hinweis, Anker | durch den Helden | ja |

- Der feste Teil steht damit schon beim Start der Welt fest, ohne dass ihn jemand berechnet. Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Offiziere und Legenden würfelt nicht mehr jeder Raum. In einer riesigen Karte würde sonst kaum einer je gefunden. Die Welt legt sie, sobald sie in Ketten kommen, einige Reihen hinter die Anker, also in Reichweite eines Einsatzes.
- Verschleppte kommen als neue Gruppe in geräumte Räume nahe den Ankern, mit neuer Wache (Frage 2). So wird die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ auf der Karte sichtbar.
- Gespeichert wird nur, was sich geändert hat. Auch eine lange Welt mit zehntausend berührten Räumen bleibt ein kleiner Spielstand. Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.
- Die Karte hängt nicht mehr am Tag des Einsatzes. Zustand und lebender Teil gehören zur Welt in `sim/` und in den Spielstand. Für das Platzieren genügen Tiefe und Platz. Den festen Teil würfelt weiter die Raumkarte.

### Paket 4: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Legende, Offizier, viele Gefangene und guten Gegenstand.
- Ihre Reichweite steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Platzhalter: 1 Reihe ab 3 Punkten, 2 ab 8, 3 ab 15.
- Jede Höllentiefe nach der ersten kostet eine Reihe. Es zählt die Tiefe des Ankers.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht je Tiefe und die nächste Schwelle.

### Paket 5: Schwerer mit der Tiefe, ohne Überfüllung

- Die Stärke wächst mit der Reihe über alle Abschnitte hinweg.
- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung. Platzhalter: 10 beim Betreten, 14 mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach und hat mehr Leben und Schaden. Dieselbe Regel gilt für die Verstärkung.
- **Aussehen:** Stufen sind größer und umgefärbt wie die Elitegegner (Konzept, Abschnitt 2) und aus der Spielkamera zu unterscheiden.
- Neue Gegnerarten je Abschnitt und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 6: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Ein Hinweis markiert einen bestehenden Raum auf der Karte und bleibt, bis der Raum geräumt ist. Platzhalter: höchstens drei offene Hinweise.
- In einer riesigen Karte sind Hinweise der Hauptweg zu Legenden.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

### Paket 7: Ansicht der Höllenkarte

- **Am Thron:** Die erkundete Karte mit Ankern, Hinweisen und gesehenen Funden, verschiebbar und zoombar. Dort wählt der Held seinen Anker.
- **Im Einsatz:** ein Ausschnitt um den Helden wie heute, so groß, wie die Sicht reicht.
- Das ist ein eigener Teil der Oberfläche, vergleichbar mit der Karte der Front.

## Zahlenmodell

- Ohne seitliches Ende bleibt die Schwierigkeit eine Wahl des Spielers. Die Quoten je Tiefe im Modell behalten damit ihren Sinn, eine Grenze der geräumten Reihen braucht das Modell nicht.
- Mit den Abschnitten entspricht die Tiefe des Ankers der Tiefe im Modell. Tage und Übergangskosten bleiben gleich.
- Höllensicht und Hinweise heben die Funde je Einsatz. Sie kommen ins Modell, sobald es an die Werte geht.
- Sicht auf die Nachbarräume, Gefahrstufe, Obergrenze, Gegnerstufen, Tragkraft und Heilung wirken nur im Kampf. Das Modell rechnet den Kampf über die Heldenstufe und braucht sie nicht.

## Reihenfolge

Grob und erst nach der Ideenphase:
1. Sicht auf die Nachbarräume, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Die bleibende Karte mit Ankern, Abschnitten, Platzierung, Ansicht und Spielstand.
3. Zweite Wirkung der Attribute und Höllensicht.
4. Obergrenze und Gegnerstufen.
5. Hinweise aus Befreiten.

## Nicht enthalten

- Werte, Balance und die Zielkurve der Fähigkeiten.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Räume mit eigenen Aufgaben, sie bleiben Teil 4c und folgen später.
- Beute am Todesort und das Lauschen am Thron als Quelle der Aufklärung.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier oder einer Legende.
- Die Karte zeigt nach einer Welt den Fortschritt, und auch nach Rückschlägen findet der Held Räume, die er schafft.
- Auch in den tiefsten erreichten Räumen bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen und einer Karte, die sich erinnert, kennt der Held spät in einer Welt viel. Dagegen stehen die verborgene Mischung, die Verstärkung nach Zeit, neue Gruppen aus der Front und Räume ohne Ende zur Seite.
- **Lange Wege:** Je größer das Geräumte, desto weiter liegt Neues vom Eingang. Anker und Reisen über die Karte lösen das. Ohne sie würde der Einsatz zum Fußmarsch durch leere Räume.
- **Anker untergraben die Tiefen:** Mit drei getrennten Karten ohne Ende kostet ein tiefer Anker in Tiefe 1 nur einen Tag. Die Abschnitte lösen das, ändern aber die Entscheidung, dass jede Tiefe kein Ende hat (Konzept, Abschnitt 4). Ohne Ende bleibt dann nur die Karte als Ganzes.
- **Funde gehen in der Größe verloren:** Wer Offiziere, Legenden und Verschleppte zufällig über die Karte streut, lässt sie unauffindbar. Deshalb platziert die Welt sie nahe den Ankern.
- **Flach sammeln:** Ohne seitliches Ende kann der Held in leichten Reihen bleiben. Das ist gewollt, solange tiefe Räume mehr bringen. Ob der Abstand reicht, zeigt erst die Balance.
- **Mehr Funde stärken die Front:** Offiziere, Legenden und Befreite verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Jede Stufe braucht ein sichtbares Merkmal, später auch eigenes Verhalten (Teil 4b).
- **Umfang:** Die bleibende Karte ist der größte Brocken des Plans: Platzierung, Spielstand, Reisen und eine eigene Ansicht. Eine Welt ohne sie kostet deutlich weniger. Ein Rekord der tiefsten Reihe mit gelungenem Ritual gäbe den tiefen Einstieg auch mit neuer Karte je Einsatz, aber ohne Gedächtnis, Hinweise auf feste Räume und sichtbaren Fortschritt. Für lange Welten trägt erst die bleibende Karte.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Höllentiefen als Abschnitte einer Karte?** Vorschlag: ja (Paket 2). Dann haben Tiefe 1 und 2 ein Ende, nur die Karte als Ganzes nicht. Wo der Fürst sitzt, lässt sich mit Teil 4e daran knüpfen.
2. **Bleiben geräumte Räume für immer leer?** Vorschlag: ja, nur Verschleppte aus der Front kommen in geräumte Räume nahe den Ankern, mit neuer Wache.
3. **Reisen durch Geräumtes über die Karte?** Vorschlag: ja, es kostet nur Zeit.
4. **Gegnerstufen zuerst ohne neues Verhalten?** Vorschlag: ja, als größere, umgefärbte Fassungen. Eigenes Verhalten kommt mit Teil 4b.
5. **Was geschieht beim Tod mit getragenen Gefangenen, Offizier oder Legende?** Vorschlag: Sie liegen wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
