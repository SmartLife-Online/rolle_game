# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Ideenphase. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind Platzhalter, Abstimmung und Zielkurve folgen deutlich später. Tickets entstehen erst nach der Ideenphase. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4 und 6.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wählt damit, wohin er geht und wie viel er wagt. Die Hölle bleibt über eine Welt bestehen und wird mit der Zeit stärker. Wie lange und wie tief der Held in ihr mithält, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe des Einsatzes.
- Die Hölle bleibt je Welt bestehen. Sie ist eine Karte, und die drei Höllentiefen sind Abschnitte davon. Die Karte ist größer als heute, aber begrenzt, damit die Wege kurz bleiben. Sie wird nicht beim Start der Welt berechnet.
- Beim Abstieg landet der Held in einem zufälligen Raum, oder er geht durch das Portal seines Rückkehr-Rituals zurück. Durch geräumte Räume reist er über die Karte.
- Geräumte Räume besetzt die Hölle nach einiger Zeit neu.
- Wie schwer ein Raum ist, hängt nicht an seiner Reihe, sondern ist zufällig.
- Alle Räume werden mit der Zeit fließend schwerer, auch die ersten, mit derselben Uhr wie die Front. Irgendwann sind sie zu schwer. Das ist gewollt: In der ersten Welt kommt der Held nicht weit, mit jeder neuen Welt kommt er weiter.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Erst wird das Konzept geklärt. Werte, Balance und die Zielkurve der Fähigkeiten kommen deutlich später.

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon. Energie und Erz wachsen mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Die drei Höllentiefen sind getrennte Karten. Die Tiefe ändert dort nur die Gegenstände, nicht die Gegner. Im Zahlenmodell kostet eine tiefere Tiefe mehr Tage und Energie und bringt mehr Beute (8 / 32 / 70). Der Bot wählt jede Tiefe, sobald er die Energie hat.
- Die Front wird in Schüben stärker: Ihr Grunddruck wächst alle 8 Spieltage um 12 %.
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

- **Abschnitte:** Die Karte am Thron zeigt Tiefe 1, 2 und 3 nebeneinander, jede mit eigenem Licht, Nebel und später eigenen Gegnern. Platzhalter: je Abschnitt 7 × 10 Räume, zusammen 210. Über die Grenze eines Abschnitts führt kein Weg (Frage 3).
- **Abstieg:** Der Held wählt eine Tiefe. Ein Einsatz kostet wie bisher Tage und Energie dieser Tiefe. Er landet dort auf einem von zwei Wegen:
  - **Zufall:** in einem zufälligen ungeräumten Raum der Tiefe. Platzhalter: nur in einem Raum mit geringer Gefahr, damit kein Beginn verbaut ist.
  - **Portal:** im Raum seines letzten gelungenen Rückkehr-Rituals in dieser Tiefe. Das Portal bleibt, bis dort ein neues Ritual gelingt (Frage 1).
- **Reisen:** Durch geräumte Räume reist der Held über die Karte, statt sie abzulaufen. Das kostet nur Zeit, die Aufmerksamkeit der Hölle steigt dabei weiter.
- **Neu besetzt:** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu, mit neuen Gegnern und neuen Funden. Platzhalter: 8 Spieltage. Der Raum mit dem Portal bleibt frei. Was der Held dort gesehen hatte, verfällt mit der neuen Besetzung.
- **Gedächtnis:** Gesehene Räume, Hinweise und Portale bleiben auf der Karte, bis der Raum neu besetzt oder geräumt ist.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Bricht das Spiel mitten im Einsatz ab, bleibt die Karte wie davor.
- **Tod:** Getragene Gefangene, Offizier oder Legende liegen wieder in Ketten in ihrem Raum, der Raum wird neu bewacht. Das Portal des letzten Rituals bleibt.

### Paket 3: Zufällige Schwierigkeit und wachsender Druck

- **Stärke eines Raums** = Grundstärke seiner Tiefe × Druck der Hölle am heutigen Tag × Zufallsfaktor des Raums.
- **Zufallsfaktor:** Er folgt aus Seed, Platz und Belegung und ist begrenzt. Platzhalter: 0,5 bis 1,5. Räume mit Offizier, Legende oder vielen Gefangenen würfeln höher. Ein Raum behält seinen Faktor, bis er neu besetzt wird.
- **Tiefe:** Tiefe 2 ist im Mittel schwerer als Tiefe 1, Tiefe 3 schwerer als Tiefe 2. Innerhalb einer Tiefe spielt die Reihe keine Rolle.
- **Druck der Hölle:** Er wächst täglich und fließend, für alle Räume zugleich, im Mittel so schnell wie der Grunddruck der Front. Die Front behält ihre Schübe.
- **Kein Durchgang:** Jede Tiefe ist wie heute wählbar, sobald der Held die Energie hat. Was Tiefe 3 früh verbietet, ist ihre Stärke, kein Tor.
- **Beute folgt der Gefahr:** Energie und Erz wachsen weiter mit der Stärke. Die Güte der Gegenstände richtet sich nach Tiefe und Stärke statt nach der Reihe.
- **Fortschritt über Welten:** Der Druck wächst in jeder Welt gleich, der Held beginnt mit der Account-Stufe stärker. So hält er mit jeder Welt länger und tiefer mit.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Karte wird nicht beim Start der Welt berechnet. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe | aus Weltseed, Platz und Belegung, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten | von der Welt bei Ereignissen platziert | ja |
| Zustand | Belegung, geräumt seit, gesehen, Hinweis, Portal | durch den Helden und die Zeit | ja |

- Die absolute Stärke rechnet das Spiel aus dem Zufallsfaktor und dem Druck des Tages. Gespeichert wird sie nicht.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Offiziere und Legenden würfelt nicht jeder Raum. Die Welt legt sie in einen Raum, sobald sie in Ketten kommen.
- Verschleppte kommen als neue Gruppe in einen Raum von Tiefe 1. So wird die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ auf der Karte sichtbar.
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
- Jede Höllentiefe nach der ersten kostet eine Stufe.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht je Tiefe und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung. Platzhalter: 10 beim Betreten, 14 mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach, ist stärker und größer und wahlweise anders gefärbt. Neues Verhalten hat sie nicht. Dieselbe Regel gilt für die Verstärkung.
- Jede Stufe ist aus der Spielkamera zu unterscheiden.
- Weil der Druck wächst, sieht der Spieler höhere Stufen mit der Zeit auch in leichten Räumen. Daran merkt er, dass die Hölle stärker wird.
- Neue Gegnerarten je Tiefe und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Ein Hinweis markiert einen Raum auf der Karte und bleibt, bis der Raum geräumt oder neu besetzt ist. Platzhalter: höchstens drei offene Hinweise.
- **Landung am Hinweis (Frage 2):** Beim Abstieg darf der Held statt Zufall oder Portal neben einem Hinweis landen. Sonst läge ein Hinweis nach zufälliger Landung oft unerreichbar weit weg.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

### Paket 8: Ansicht der Höllenkarte

- **Am Thron:** die drei Tiefen mit Portalen, Hinweisen, gesehenen Funden und neu besetzten Räumen. Dort wählt der Held Tiefe und Landung.
- **Im Einsatz:** ein Ausschnitt um den Helden wie heute, so groß, wie die Sicht reicht. Hier wählt der Held auch das Ziel einer Reise.

## Zahlenmodell

- **Druck der Hölle:** Er ist die größte Änderung für das Modell. Heute hängen Erfolg und Tod eines Einsatzes nur an Tiefe und Heldenstufe. Künftig hängen sie am Abstand zwischen Heldenstufe und Druck. Das Modell zeigt, ob die Hölle bis zum Ende einer Welt eine echte Wahl bleibt.
- **Tiefen:** Ohne Durchgang wählt der Bot jede Tiefe wie heute. Die erreichte dritte Tiefe zählt weiter als Tat für den Sieg.
- **Funde:** Höllensicht und Hinweise heben die Funde je Einsatz.
- **Kein Modell nötig:** Sicht auf die Nachbarräume, Gefahrstufe, Obergrenze, Gegnerstufen, Tragkraft und Heilung. Sie wirken nur im Kampf, und das Modell rechnet den Kampf über die Heldenstufe.
- Alles davon kommt ins Modell, sobald es an die Werte geht, und vor dem Spiel.

## Reihenfolge

Grob und erst nach der Ideenphase:
1. Sicht auf die Nachbarräume mit zufälliger Schwierigkeit, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Die bleibende Karte mit Tiefen, Landung, Portal, Reisen, neuer Besetzung, Ansicht und Spielstand.
3. Druck der Hölle, zuerst im Modell. Sinnvoll erst mit der Account-Stufe (Teil 4e, Punkt 3), denn ohne sie bleibt der Fortschritt über Welten aus.
4. Obergrenze und Gegnerstufen.
5. Zweite Wirkung der Attribute und Höllensicht.
6. Hinweise aus Befreiten.

## Nicht enthalten

- Werte, Balance und die Zielkurve der Fähigkeiten.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Räume mit eigenen Aufgaben, sie bleiben Teil 4c und folgen später.
- Wege über die Grenze einer Tiefe, Beute am Todesort, das Lauschen am Thron als Quelle der Aufklärung und der Fürst in Tiefe 3.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier oder einer Legende.
- Er merkt im Laufe der Welt, dass die Hölle stärker wird, und findet trotzdem bis spät Räume, die sich lohnen.
- Wie lange und wie tief er mithält, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hohem Druck bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Zweite Uhr:** Front und Hölle werden mit der Zeit stärker. Holt der Held nicht mit, lohnt die Hölle spät in einer Welt nicht mehr, und die zentrale Wahl zwischen Verteidigen und Hölle kippt. Dagegen stehen der Zufall, der auch spät leichte Räume bringt, die Sicht, die sie findet, und ein Druck, der langsamer wächst, als ein mittlerer Held aufsteigt. Ob das trägt, zeigt das Modell.
- **Spirale nach Toden:** Wer stirbt, verliert Tage, die Hölle wird in dieser Zeit stärker. Das ist härter als heute. Dagegen steht, dass jede Welt den Fortschritt über die Account-Stufe zählt und der Held sie aufgeben kann.
- **Ohne Account-Stufe nur Strafe:** Der Fortschritt über Welten braucht die Account-Stufe, die es noch nicht gibt. Bis dahin ist jede Welt gleich, und der wachsende Druck verkürzt nur die Zeit, in der die Hölle lohnt.
- **Abschnitte mit offener Grenze:** Könnte der Held zu Fuß in eine tiefere Tiefe gehen, zahlte er Tage von Tiefe 1 für Beute von Tiefe 3. Deshalb führt kein Weg über die Grenze. Damit sind die drei Tiefen spielerisch getrennte Karten, und „eine Karte“ betrifft nur die Ansicht am Thron.
- **Ein Portal bindet:** Nur das letzte Ritual zählt. Wer sein Ritual an einem schlechten Ort hält, verliert den guten Einstieg davor. Das ist eine gewollte Entscheidung, kann aber ärgern. Mehrere Portale wären bequemer, bräuchten aber eine Auswahl.
- **Zufall statt Plan:** Nach einer zufälligen Landung liegen Hinweise und gesehene Funde oft weit weg. Ohne Landung am Hinweis verlieren Höllensicht und Hinweise viel Wert.
- **Veraltetes Wissen:** Neu besetzte Räume haben neue Funde. Zeigt die Karte altes Wissen, führt sie in die Irre. Deshalb verfällt es mit der Besetzung.
- **Wiederholung:** Neu besetzte Räume nahe dem Portal laden zum immer gleichen Weg ein. Dagegen stehen die zufällige Landung, der wachsende Druck, neue Funde mit jeder Belegung und die Tage, die jeder Einsatz kostet.
- **Was „tief“ heißt:** Ohne Schwierigkeit je Reihe und ohne Durchgang bedeutet Tiefe nur noch, welche der drei Tiefen der Held wählt. Innerhalb einer Tiefe zieht ihn nur, was er sieht oder per Hinweis kennt.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, die Verstärkung nach Zeit, neue Besetzungen und die zufällige Landung.
- **Mehr Funde stärken die Front:** Offiziere, Legenden und Befreite verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Umfang:** Die bleibende Karte mit Landung, Portal, Besetzung, Reisen, Ansicht und Spielstand ist der größte Brocken des Plans.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Ein Portal oder mehrere?** Vorschlag: je Tiefe nur das Portal des letzten gelungenen Rituals. Das spart eine Auswahl und macht den Ort des Rituals zur Entscheidung.
2. **Darf der Held neben einem Hinweis landen?** Vorschlag: ja, als dritte Art der Landung. Sonst sind Hinweise nach zufälliger Landung oft wertlos.
3. **Kein Weg über die Grenze einer Tiefe?** Vorschlag: ja. Seit die Schwierigkeit zufällig ist und nicht an der Reihe hängt, braucht es die gemeinsame Karte nicht mehr gegen tiefe Anker. Eine offene Grenze würde die Lücke wieder öffnen, nur die Ansicht zeigt die Tiefen gemeinsam.
4. **Wo landet der Held zufällig?** Vorschlag: nur in einem ungeräumten Raum mit geringer Gefahr in der gewählten Tiefe.
