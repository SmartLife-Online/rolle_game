# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Ideenphase. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind Platzhalter, Abstimmung und Zielkurve folgen deutlich später. Tickets entstehen erst nach der Ideenphase. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4 und 6.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wählt damit, wohin er geht und wie viel er wagt. Die Hölle bleibt über eine Welt bestehen, hat Stockwerke und wird mit der Zeit stärker. Wie tief der Held kommt, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe des Einsatzes.
- Die Hölle bleibt je Welt bestehen. Sie ist größer als heute, aber begrenzt, damit die Wege kurz bleiben. Sie wird nicht beim Start der Welt berechnet. Eine gemeinsame Karte für alle Tiefen braucht es nicht.
- Der Held steigt nur am Eingang oder an einem Portal ein, das er mit einem Rückkehr-Ritual geschaffen hat. Es gibt mehrere Portale. Je tiefer, desto schwerer ist ein Portal zu schaffen.
- Durch geräumte Räume reist der Held über die Karte. Damit das nicht zu schnell geht, besetzt die Hölle geräumte Räume nach einiger Zeit neu. Sie bringen dann die gewöhnliche Beute, also Energie.
- Wie schwer ein Raum ist, hängt nicht an seiner Reihe, sondern ist zufällig.
- Alle Räume werden mit der Zeit fließend schwerer, auch die ersten, mit derselben Uhr wie die Front. Irgendwann sind sie zu schwer. Das ist gewollt: In der ersten Welt kommt der Held nicht weit, mit jeder neuen Welt kommt er weiter.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Erst wird das Konzept geklärt. Werte, Balance und die Zielkurve der Fähigkeiten kommen deutlich später.

**Vorschlag des Inhabers zur Ausarbeitung:** Die Hölle hat Stockwerke (Paket 2).

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon. Energie und Erz wachsen mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Die drei Höllentiefen sind getrennte Karten. Die Tiefe ändert dort nur die Gegenstände, nicht die Gegner. Im Zahlenmodell kostet eine tiefere Tiefe mehr Tage und Energie und bringt mehr Beute (8 / 32 / 70). Der Bot wählt jede Tiefe, sobald er die Energie hat.
- Das Rückkehr-Ritual ist der einzige Heimweg. Es dauert umso länger, je mehr Beute der Held trägt.
- Die Front wird in Schüben stärker: Ihr Grunddruck wächst alle 8 Spieltage um 12 %.
- Offizier, Legende und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Alle Gruppen sind gleich groß.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden, die Karte drei Reihen.
- Eine Welt hat heute etwa 11 Einsätze in der Hölle mit je 6 bis 7 Räumen, zusammen rund 70 Räume.
- Das Zahlenmodell würfelt Einsätze je Tiefe mit Quoten aus und kennt keine Räume.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Legende, Gegenstand mit Platz und Seltenheit und den Abstieg ins nächste Stockwerk.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch, gemessen am Mittel des Stockwerks. Die Mischung der Gegner bleibt verborgen.
- Weil die Schwierigkeit zufällig ist (Paket 3), sagt die Gefahr viel. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Stockwerke und Portale

- **Stockwerke:** Die Hölle ist ein Stapel von Stockwerken. Jedes ist eine kleine, begrenzte Karte. Platzhalter: 5 × 5 Räume. Die drei Höllentiefen sind Abschnitte des Stapels, jede mit eigenem Licht, Nebel und später eigenen Gegnern. Platzhalter: Stockwerke 1 bis 5 bilden Tiefe 1, 6 bis 10 Tiefe 2, ab 11 beginnt Tiefe 3, die kein Ende hat (Frage 1).
- **Abstieg:** In jedem Stockwerk führt ein Abstieg ins nächste. Er liegt in einem zufälligen Raum und ist stärker bewacht. Wer ihn nimmt, kommt im Ankunftsraum des nächsten Stockwerks an. Ein Weg zurück nach oben ist nicht nötig, heim geht es über das Ritual.
- **Tage und Energie:** Ein Einsatz kostet die Tage der tiefsten Tiefe, die der Held darin erreicht. Der Übergang in eine tiefere Tiefe kostet Energie am ersten Abstieg dorthin. So bringt kein Weg die Beute von Tiefe 3 zum Preis von Tiefe 1.
- **Einstieg:** Der Held wählt am Thron den Eingang in Stockwerk 1 oder eines seiner Portale.
- **Portal:** Nach einem gelungenen Rückkehr-Ritual kann der Held den Raum als Portal verankern. Das verlängert das Ritual um zusätzliche Wellen, umso mehr, je tiefer das Stockwerk. Der Heimweg allein bleibt so schwer wie heute (Frage 2). Es gibt mehrere Portale. Ihr Raum bleibt frei von Gegnern.
- **Reisen:** Durch geräumte Räume reist der Held über die Karte, statt sie abzulaufen. Das kostet nur Zeit, die Aufmerksamkeit der Hölle steigt dabei weiter.
- **Neu besetzt:** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu. Platzhalter: 8 Spieltage. Das schließt die Wege wieder, damit der Held nicht zu schnell reist. Neu besetzte Räume bringen nur Energie, keine neuen Funde. Die Funde eines Stockwerks gibt es also nur einmal, wer neue will, muss tiefer.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Bricht das Spiel mitten im Einsatz ab, bleibt die Karte wie davor.
- **Tod:** Getragene Gefangene, Offizier oder Legende liegen wieder in Ketten in ihrem Raum, der Raum wird neu bewacht. Portale bleiben.

### Paket 3: Zufällige Schwierigkeit und wachsender Druck

- **Stärke eines Raums** = Grundstärke seines Stockwerks × Druck der Hölle am heutigen Tag × Zufallsfaktor des Raums.
- **Stockwerk:** Jedes Stockwerk ist im Mittel schwerer als das darüber, der Schritt zwischen zwei Tiefen ist größer. Innerhalb eines Stockwerks spielt die Lage keine Rolle.
- **Zufallsfaktor:** Er folgt aus Seed, Stockwerk, Platz und Belegung und ist begrenzt. Platzhalter: 0,5 bis 1,5. Räume mit Offizier, Legende, vielen Gefangenen oder dem Abstieg würfeln höher.
- **Druck der Hölle:** Er wächst täglich und fließend, für alle Räume zugleich, im Mittel so schnell wie der Grunddruck der Front. Die Front behält ihre Schübe.
- **Beute folgt der Gefahr:** Energie und Erz wachsen weiter mit der Stärke. Die Güte der Gegenstände richtet sich nach Stockwerk und Stärke statt nach der Reihe.
- **Fortschritt über Welten:** Der Druck wächst in jeder Welt gleich, der Held beginnt mit der Account-Stufe stärker. So kommt er mit jeder Welt tiefer, gemessen am tiefsten Stockwerk.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Hölle wird nicht beim Start der Welt berechnet. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe, Abstieg | aus Weltseed, Stockwerk, Platz und Belegung, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten | von der Welt bei Ereignissen platziert | ja |
| Zustand | Belegung, geräumt seit, gesehen, Hinweis, Portal | durch den Helden und die Zeit | ja |

- Die absolute Stärke rechnet das Spiel aus dem Zufallsfaktor und dem Druck des Tages. Gespeichert wird sie nicht.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Offiziere und Legenden würfelt nicht jeder Raum. Die Welt legt sie in ein Stockwerk, sobald sie in Ketten kommen, nicht tiefer als das tiefste Portal und zwei Stockwerke.
- Verschleppte kommen als neue Gruppe in ein Stockwerk von Tiefe 1. So wird die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ auf der Karte sichtbar.
- Gespeichert werden nur berührte Stockwerke. Der Spielstand bleibt klein. Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.
- Die Hölle hängt nicht mehr am Tag des Einsatzes. Zustand und lebender Teil gehören zur Welt in `sim/` und in den Spielstand. Den festen Teil würfelt weiter die Raumkarte.

### Paket 5: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Legende, Offizier, viele Gefangene, guten Gegenstand und den Abstieg.
- Ihre Reichweite in Räumen steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Platzhalter: 1 ab 3 Punkten, 2 ab 8, 3 ab 15.
- Jede Höllentiefe nach der ersten kostet eine Stufe.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht je Tiefe und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung. Platzhalter: 10 beim Betreten, 14 mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach, ist stärker und größer und wahlweise anders gefärbt. Neues Verhalten hat sie nicht. Dieselbe Regel gilt für die Verstärkung und die Wellen des Rituals.
- Jede Stufe ist aus der Spielkamera zu unterscheiden.
- Weil der Druck wächst, sieht der Spieler höhere Stufen mit der Zeit auch in den ersten Stockwerken. Daran merkt er, dass die Hölle stärker wird.
- Neue Gegnerarten je Tiefe und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund oder einen Abstieg, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Ein Hinweis markiert einen Raum auf der Karte und bleibt, bis der Raum geräumt ist. Platzhalter: höchstens drei offene Hinweise.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

### Paket 8: Ansicht der Höllenkarte

- **Am Thron:** die erreichten Stockwerke mit Portalen, Hinweisen, gesehenen Funden und Abstiegen. Dort wählt der Held seinen Einstieg.
- **Im Einsatz:** das Stockwerk um den Helden, so weit er es kennt. Hier wählt er auch das Ziel einer Reise.

## Zahlenmodell

- **Druck der Hölle:** Er ist die größte Änderung für das Modell. Heute hängen Erfolg und Tod eines Einsatzes nur an Tiefe und Heldenstufe. Künftig hängen sie am Abstand zwischen Heldenstufe einerseits und Stockwerk und Druck andererseits. Das Modell zeigt, ob die Hölle bis zum Ende einer Welt eine echte Wahl bleibt.
- **Stockwerke:** Der Bot wählt keine Tiefe mehr, sondern ein Portal. Das Modell führt dafür je Welt das tiefste Portal. Tiefe 2 und 3 erreicht er erst über die Stockwerke davor. Die erreichte dritte Tiefe zählt weiter als Tat für den Sieg.
- **Funde:** Höllensicht und Hinweise heben die Funde je Einsatz.
- **Kein Modell nötig:** Sicht auf die Nachbarräume, Gefahrstufe, Obergrenze, Gegnerstufen, Tragkraft und Heilung. Sie wirken nur im Kampf, und das Modell rechnet den Kampf über die Heldenstufe.
- Alles davon kommt ins Modell, sobald es an die Werte geht, und vor dem Spiel.

## Reihenfolge

Grob und erst nach der Ideenphase:
1. Sicht auf die Nachbarräume mit zufälliger Schwierigkeit, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Die bleibende Hölle mit Stockwerken, Abstiegen, Portalen, Reisen, neuer Besetzung, Ansicht und Spielstand.
3. Druck der Hölle, zuerst im Modell. Sinnvoll erst mit der Account-Stufe (Teil 4e, Punkt 3), denn ohne sie bleibt der Fortschritt über Welten aus.
4. Obergrenze und Gegnerstufen.
5. Zweite Wirkung der Attribute und Höllensicht.
6. Hinweise aus Befreiten.

## Nicht enthalten

- Werte, Balance und die Zielkurve der Fähigkeiten.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Räume mit eigenen Aufgaben, sie bleiben Teil 4c und folgen später.
- Wege zurück nach oben, Beute am Todesort, das Lauschen am Thron als Quelle der Aufklärung und der Fürst in Tiefe 3.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier, einer Legende oder einem Abstieg.
- Ein Portal in der Tiefe fühlt sich wie ein Erfolg an, für den er etwas gewagt hat.
- Er merkt im Laufe der Welt, dass die Hölle stärker wird, und findet trotzdem bis spät Räume, die sich lohnen.
- Wie tief er kommt, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hohem Druck bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Zweite Uhr:** Front und Hölle werden mit der Zeit stärker. Holt der Held nicht mit, lohnt die Hölle spät in einer Welt nicht mehr, und die zentrale Wahl zwischen Verteidigen und Hölle kippt. Dagegen stehen der Zufall, der auch spät leichte Räume bringt, die Sicht, die sie findet, flache Stockwerke als Rückzug und ein Druck, der langsamer wächst, als ein mittlerer Held aufsteigt. Ob das trägt, zeigt das Modell.
- **Spirale nach Toden:** Wer stirbt, verliert Tage, die Hölle wird in dieser Zeit stärker. Das ist härter als heute. Dagegen steht, dass jede Welt den Fortschritt über die Account-Stufe zählt und der Held sie aufgeben kann.
- **Ohne Account-Stufe nur Strafe:** Der Fortschritt über Welten braucht die Account-Stufe, die es noch nicht gibt. Bis dahin ist jede Welt gleich, und der wachsende Druck verkürzt nur die Zeit, in der die Hölle lohnt.
- **Portal und Heimweg hängen zusammen:** Würde das Ritual selbst in der Tiefe schwerer, wäre nicht nur das Portal teurer, sondern auch jeder Heimweg. Tiefe Einsätze endeten dann öfter mit dem Tod. Deshalb ist das Verankern ein Zusatz zum Ritual, den der Held wählt.
- **Viele Portale:** Flache Portale sind billig, aber kaum nützlich, tiefe sind teuer und wertvoll. In einer langen Welt sammeln sich trotzdem viele an, die Auswahl am Thron muss das tragen.
- **Tore statt Fluss:** Abstiege sind Tore wie der verworfene Durchgang, nur kleiner. Der Druck bleibt fließend, die Tiefe kommt in Stufen. Wer an einem bewachten Abstieg scheitert, steckt fest, bis er stärker ist. Das ist gewollt, darf aber nicht die ganze Welt blockieren, daher ist der Abstieg nur stärker bewacht, nicht unüberwindbar.
- **Funde nur einmal:** Neu besetzte Räume bringen nur Energie. Wer im Stockwerk bleibt, findet keine Gegenstände mehr. Das zieht nach unten und ist gewollt, macht flache Stockwerke spät aber zu reinen Energiequellen.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, die Verstärkung nach Zeit, neue Besetzungen und jedes neue Stockwerk.
- **Mehr Funde stärken die Front:** Offiziere, Legenden und Befreite verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Umfang:** Die bleibende Hölle mit Stockwerken, Portalen, Besetzung, Reisen, Ansicht und Spielstand ist der größte Brocken des Plans.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Ein Stapel durch alle drei Tiefen oder Stockwerke je Tiefe?** Vorschlag: ein Stapel, die Tiefen sind seine Abschnitte, Tage nach der tiefsten erreichten Tiefe. Dann gibt es nur eine Achse für „tief“, und Tiefe 3 ist ein Ziel, das man sich erarbeitet. Die Alternative, je Tiefe ein eigener Stapel mit eigenem Eingang, lässt Tiefe 2 und 3 wie heute sofort wählen und schont das Modell. Dann hätte „tief“ aber zwei Achsen, und das untere Stockwerk von Tiefe 1 müsste leichter bleiben als das erste von Tiefe 2.
2. **Ist das Portal ein Zusatz zum Ritual?** Vorschlag: ja. Der Held hält nach dem Ritual zusätzliche Wellen, um das Portal zu verankern. Je tiefer, desto mehr.
3. **Soll der Abstieg ein stärker bewachter Raum sein?** Vorschlag: ja, zufällig gelegen, von Höllensicht und Hinweisen gezeigt.
