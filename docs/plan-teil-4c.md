# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Ideenphase. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind Platzhalter, Abstimmung und Zielkurve folgen deutlich später. Tickets entstehen erst nach der Ideenphase. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4 und 6.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wählt damit, wohin er geht und wie viel er wagt. Die Hölle bleibt über eine Welt bestehen und wird mit der Zeit stärker. Wie weit der Held in ihr kommt, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe des Einsatzes.
- Die Hölle bleibt je Welt bestehen. Sie ist eine Karte, und die drei Höllentiefen sind aufeinanderfolgende Abschnitte davon. Die Karte ist größer als heute, aber begrenzt, damit die Wege kurz bleiben.
- Der Held steigt nur am Eingang ein oder in einem Raum, in dem ihm ein Rückkehr-Ritual gelungen ist. Durch geräumte Räume reist er über die Karte.
- Die Karte wird nicht beim Start der Welt berechnet.
- Wie schwer ein Raum ist, hängt nicht an seiner Reihe, sondern ist zufällig.
- Alle Räume werden mit der Zeit schwerer, auch die ersten. Irgendwann sind sie zu schwer. Das ist gewollt: In der ersten Welt kommt der Held nicht weit, mit jeder neuen Welt kommt er weiter.
- Damit die Räume nicht überfüllen, braucht es Stufen derselben Gegner und später neue Gegner.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Erst wird das Konzept geklärt. Werte, Balance und die Zielkurve der Fähigkeiten kommen deutlich später.

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Nachbarräume derselben Reihe unterscheiden sich also um höchstens 1. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon. Energie und Erz wachsen mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Die drei Höllentiefen sind getrennte Karten. Die Tiefe ändert dort nur die Gegenstände, nicht die Gegner. Im Zahlenmodell kostet eine tiefere Tiefe mehr Tage und Energie und bringt mehr Beute (8 / 32 / 70). Der Bot wählt jede Tiefe, sobald er die Energie hat.
- Die Front wird mit der Zeit stärker: Ihr Grunddruck wächst alle 8 Spieltage um 12 %.
- Offizier, Legende und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Alle Gruppen sind gleich groß.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden, die Karte drei Reihen.
- Eine Welt hat heute etwa 11 Einsätze in der Hölle mit je 6 bis 7 Räumen, zusammen rund 70 Räume.
- Das Zahlenmodell würfelt Einsätze je Tiefe mit Quoten aus und kennt keine Räume.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Legende und Gegenstand mit Platz und Seltenheit.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch, gemessen am Mittel des Abschnitts. Die Mischung der Gegner bleibt verborgen.
- Weil die Schwierigkeit zufällig ist (Paket 3), sagt die Gefahr viel. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Eine bleibende Karte in drei Abschnitten

- **Abschnitte:** Tiefe 1, 2 und 3 liegen hintereinander auf einer Karte, jede mit eigenem Licht, Nebel und später eigenen Gegnern. Platzhalter: je Abschnitt 7 Spalten und 10 Reihen, zusammen 210 Räume.
- **Durchgang:** Am Ende von Tiefe 1 und 2 liegt ein Durchgang zum nächsten Abschnitt, stark bewacht. Wer ihn zum ersten Mal schafft und das Rückkehr-Ritual hält, hat einen Anker in der neuen Tiefe (Frage 3). Tiefe 3 hat am Ende keinen Durchgang. Später lässt sich dort der Fürst anknüpfen (Teil 4e).
- **Anker:** Beim Abstieg wählt der Held den Eingang oder einen Raum, in dem ihm ein Rückkehr-Ritual gelungen ist. Ein Einsatz kostet Tage und Energie der Tiefe seines Ankers. Anker bleiben frei von Gegnern.
- **Reisen:** Durch geräumte Räume reist der Held über die Karte, statt sie abzulaufen. Das kostet nur Zeit, die Aufmerksamkeit der Hölle steigt dabei weiter.
- **Gedächtnis:** Gesehene Räume, Hinweise und Anker bleiben auf der Karte.
- **Neu besetzt (Frage 1):** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu, mit neuen Gegnern und neuen Funden. Platzhalter: 8 Spieltage. So läuft die begrenzte Karte nie leer, und auch die ersten Räume bleiben ein Ziel.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Bricht das Spiel mitten im Einsatz ab, bleibt die Karte wie davor.
- **Tod (Frage 5):** Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.

### Paket 3: Zufällige Schwierigkeit und wachsender Druck

- **Stärke eines Raums** = Grundstärke seines Abschnitts × Druck der Hölle am heutigen Tag × Zufallsfaktor des Raums.
- **Zufallsfaktor:** Er folgt aus Seed, Platz und Belegung und ist begrenzt. Platzhalter: 0,5 bis 1,5. Räume mit Offizier, Legende oder vielen Gefangenen würfeln höher. Ein Raum behält seinen Faktor, bis er neu besetzt wird.
- **Abschnitte:** Tiefe 2 ist im Mittel schwerer als Tiefe 1, Tiefe 3 schwerer als Tiefe 2. Innerhalb eines Abschnitts spielt die Reihe keine Rolle.
- **Druck der Hölle:** Er wächst mit der Zeit, für alle Räume zugleich, auch für ungeräumte und die ersten (Frage 2). Vorschlag: dieselbe Uhr wie der Grunddruck der Front. Der Spieler kennt sie schon, und die Hölle ist das Reich desselben Fürsten.
- **Beute folgt der Gefahr:** Energie und Erz wachsen weiter mit der Stärke. Die Güte der Gegenstände richtet sich nach Abschnitt und Stärke statt nach der Reihe.
- **Fortschritt über Welten:** Der Druck ist in jeder Welt gleich, der Held beginnt mit der Account-Stufe stärker. So kommt er mit jeder Welt weiter, gemessen an der erreichten Tiefe.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Karte wird nicht beim Start der Welt berechnet. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe | aus Weltseed, Platz und Belegung, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten | von der Welt bei Ereignissen platziert | ja |
| Zustand | Belegung, geräumt seit, gesehen, Hinweis, Anker | durch den Helden und die Zeit | ja |

- Die absolute Stärke rechnet das Spiel aus dem Zufallsfaktor und dem Druck des Tages. Gespeichert wird sie nicht.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Offiziere und Legenden würfelt nicht jeder Raum. Die Welt legt sie in einen Raum, sobald sie in Ketten kommen.
- Verschleppte kommen als neue Gruppe in einen Raum des ersten Abschnitts. So wird die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ auf der Karte sichtbar.
- Bei 210 Räumen bleibt der Spielstand klein. Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.
- Die Karte hängt nicht mehr am Tag des Einsatzes. Zustand und lebender Teil gehören zur Welt in `sim/` und in den Spielstand. Den festen Teil würfelt weiter die Raumkarte.

### Paket 5: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Legende, Offizier, viele Gefangene und guten Gegenstand.
- Ihre Reichweite in Räumen steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Platzhalter: 1 ab 3 Punkten, 2 ab 8, 3 ab 15.
- Jede Höllentiefe nach der ersten kostet eine Stufe. Es zählt die Tiefe des Ankers.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht je Tiefe und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung. Platzhalter: 10 beim Betreten, 14 mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach und hat mehr Leben und Schaden. Dieselbe Regel gilt für die Verstärkung.
- **Aussehen:** Stufen sind größer und umgefärbt wie die Elitegegner (Konzept, Abschnitt 2) und aus der Spielkamera zu unterscheiden.
- Weil der Druck mit der Zeit wächst, sieht der Spieler höhere Stufen auch in den ersten Räumen. Daran merkt er, dass die Hölle stärker wird.
- Neue Gegnerarten je Abschnitt und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Ein Hinweis markiert einen Raum auf der Karte und bleibt, bis der Raum geräumt ist. Platzhalter: höchstens drei offene Hinweise.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

### Paket 8: Ansicht der Höllenkarte

- **Am Thron:** die Karte mit Abschnitten, Ankern, Hinweisen, gesehenen Funden und neu besetzten Räumen. Dort wählt der Held seinen Anker.
- **Im Einsatz:** ein Ausschnitt um den Helden wie heute, so groß, wie die Sicht reicht. Hier wählt der Held auch das Ziel einer Reise.

## Zahlenmodell

- **Druck der Hölle:** Er ist die größte Änderung für das Modell. Heute hängen Erfolg und Tod eines Einsatzes nur an Tiefe und Heldenstufe. Künftig hängen sie am Abstand zwischen Heldenstufe und Druck. Das Modell zeigt, ob die Hölle bis zum Ende einer Welt eine echte Wahl bleibt.
- **Durchgänge:** Tiefe 2 und 3 sind erst nach einem Durchgang erreichbar. Der Bot darf sie erst danach wählen, die erreichte dritte Tiefe zählt schon heute als Tat für den Sieg.
- **Funde:** Höllensicht und Hinweise heben die Funde je Einsatz.
- **Kein Modell nötig:** Sicht auf die Nachbarräume, Gefahrstufe, Obergrenze, Gegnerstufen, Tragkraft und Heilung. Sie wirken nur im Kampf, und das Modell rechnet den Kampf über die Heldenstufe.
- Alles davon kommt ins Modell, sobald es an die Werte geht, und vor dem Spiel.

## Reihenfolge

Grob und erst nach der Ideenphase:
1. Sicht auf die Nachbarräume mit zufälliger Schwierigkeit, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Die bleibende Karte mit Abschnitten, Durchgängen, Ankern, Reisen, neuer Besetzung, Ansicht und Spielstand.
3. Druck der Hölle, zuerst im Modell.
4. Obergrenze und Gegnerstufen.
5. Zweite Wirkung der Attribute und Höllensicht.
6. Hinweise aus Befreiten.

## Nicht enthalten

- Werte, Balance und die Zielkurve der Fähigkeiten.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Räume mit eigenen Aufgaben, sie bleiben Teil 4c und folgen später.
- Beute am Todesort, das Lauschen am Thron als Quelle der Aufklärung und der Fürst am Ende von Tiefe 3.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier oder einer Legende.
- Er merkt im Laufe der Welt, dass die Hölle stärker wird, und findet trotzdem bis spät Räume, die sich lohnen.
- Wie tief er kommt, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hohem Druck bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Zweite Uhr:** Front und Hölle werden mit der Zeit stärker. Holt der Held nicht mit, lohnt die Hölle spät in einer Welt nicht mehr, und die zentrale Wahl zwischen Verteidigen und Hölle kippt. Dagegen stehen der Zufall, der auch spät schwache Räume bringt, die Sicht, die sie findet, und ein Druck, der langsamer wächst, als ein mittlerer Held aufsteigt. Ob das trägt, zeigt das Modell.
- **Spirale nach Toden:** Wer stirbt, verliert Tage, die Hölle wird in dieser Zeit stärker. Das ist härter als heute. Dagegen steht, dass jede Welt den Fortschritt über die Account-Stufe zählt und der Held sie aufgeben kann.
- **Pech beim Zufall:** Liegen um den Eingang nur schwere Räume, ist der Beginn einer Welt verbaut. Dagegen stehen die Grenzen des Zufallsfaktors und mehrere Ausgänge je Raum. Notfalls garantiert die Karte am Eingang einen leichten Nachbarn.
- **Wiederholung:** Neu besetzte Räume nahe einem Anker laden zum immer gleichen Weg ein. Dagegen stehen der wachsende Druck, neue Funde mit jeder Belegung und die Tage, die jeder Einsatz kostet.
- **Was „tief“ heißt:** Ohne Schwierigkeit je Reihe bedeutet Tiefe nur noch der Abschnitt. Innerhalb eines Abschnitts zieht den Helden nur, was er sieht oder per Hinweis kennt, und der Durchgang. Reicht das nicht, kann der Zufallsfaktor zum Durchgang hin leicht steigen.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, die Verstärkung nach Zeit und neue Besetzungen.
- **Mehr Funde stärken die Front:** Offiziere, Legenden und Befreite verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Jede Stufe braucht ein sichtbares Merkmal, später auch eigenes Verhalten (Teil 4b).
- **Umfang:** Die bleibende Karte mit Abschnitten, Besetzung, Reisen, Ansicht und Spielstand ist der größte Brocken des Plans.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Werden geräumte Räume neu besetzt?** Vorschlag: ja, nach einigen Spieltagen, mit neuen Gegnern und Funden. Anker bleiben frei, Offiziere und Legenden kommen nur über die Welt.
2. **Woran hängt der Druck der Hölle?** Vorschlag: an derselben Uhr wie der Grunddruck der Front. Verworfen: an den Gefangenen, denn wer Linien verliert, bekäme dann auch eine stärkere Hölle, eine Abwärtsspirale. Ebenfalls verworfen: an den Taten des Helden, denn dann bestrafte die Hölle das Spielen.
3. **Sind Tiefe 2 und 3 erst nach einem Durchgang erreichbar?** Vorschlag: ja. Das macht die erreichte Tiefe zum sichtbaren Fortschritt einer Welt, ändert aber das Modell, in dem der Bot jede Tiefe sofort wählen darf.
4. **Gegnerstufen zuerst ohne neues Verhalten?** Vorschlag: ja, als größere, umgefärbte Fassungen. Eigenes Verhalten kommt mit Teil 4b.
5. **Was geschieht beim Tod mit getragenen Gefangenen, Offizier oder Legende?** Vorschlag: Sie liegen wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
