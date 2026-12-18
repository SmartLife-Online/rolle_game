# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Entwurf vom 18. Dezember 2026. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md). Die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4 und 6. Die Tickets entstehen, sobald die offenen Fragen entschieden sind.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wählt damit, wohin und wie tief er geht. Die Räume werden mit der Tiefe schwerer, ohne sich mit Gegnern zu füllen.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen.
- Die Aufklärung kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf Leben und Heilung, Macht auf die Zauber und die Höllensicht.
- Zähigkeit hebt die Heilung nach jedem Raum und nach jeder Welle der Verteidigung.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe des Einsatzes, nicht an der Reihe.
- Gebaut wird in Stufen. Nach jeder ist das Spiel spielbar.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Je tiefer der Held kommt, desto schwerer werden die Räume. Damit sie nicht überfüllen, braucht es Stufen derselben Gegner und später neue Gegner.
- Alle Zahlen sind Startwerte und ändern sich nach dem Spielen.

**Vorschläge des Inhabers zur Prüfung:** Geräumte Räume bleiben geräumt, und beim Abstieg wählt der Held den Raum (Paket 5). Die Räume entstehen vielleicht schon beim Start der Welt (Abschnitt „Wann die Räume entstehen“).

**Vorschläge:** alles Übrige, also alle Zahlen, die Rechenregeln, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Nachbarräume derselben Reihe unterscheiden sich also um höchstens 1.
- Die Höllentiefe ändert nur die Gegenstände, nicht die Gegner. Im Zahlenmodell bringt Tiefe 2 viermal, Tiefe 3 fast neunmal so viel Beute wie Tiefe 1 (8 / 32 / 70).
- Jeder Punkt Stärke ist ein Gegner oder ein Teil davon. In Reihe 10 stehen bis zu 22 Gegner im Raum.
- Offizier, Legende und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Alle Gruppen sind gleich groß, 12 % der Gefangenen zu Einsatzbeginn. Ein Offizier liegt in 1,5 % der Räume, eine Legende in 0,15 %. Die nächste Legende liegt damit im Mittel über 200 Reihen tief.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden. Die Karte zeigt drei Reihen.
- Stärke hebt nur den Schaden der Schläge, Zähigkeit nur das Leben, Macht Glut und Zauber. Je Stufe gibt es 2 Punkte, in einer Welt etwa 20. Gegenstände bringen Boni auf dieselben Attribute.
- Eine Welt hat etwa 11 Einsätze in der Hölle mit je 6 bis 7 Räumen, zusammen rund 70 Räume.
- Das Zahlenmodell würfelt Einsätze je Tiefe mit Quoten aus und kennt keine Räume.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (klein oder groß), Offizier, Legende und Gegenstand mit Platz und Seltenheit.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch. Gemessen wird die Stärke des Raums am Mittel seiner Reihe, unter 90 % ist sie gering, über 110 % hoch. Die Mischung der Gegner bleibt verborgen.
- Damit die Gefahr etwas aussagt, streut die Stärke mehr: das Mittel der Reihe mal 0,75 bis 1,25 statt 0 oder 1 Punkt mehr. Räume mit Offizier, Legende oder großer Gruppe sind um ein Viertel stärker bewacht.
- Gefangenengruppen gibt es in zwei Größen: Drei von vier sind klein (8 %), jede vierte ist groß (24 %). Das Mittel bleibt bei 12 %.
- Die Karte zeigt so viele Reihen voraus, wie die Sicht reicht (Paket 3), höchstens vier.

### Paket 2: Funde stehen beim Würfeln fest

- Was die Karte zeigt, muss stimmen. Offizier, Legende und Größe der Gruppe legt deshalb die Raumkarte beim Würfeln fest, nicht der Einsatz beim Betreten. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat zu Einsatzbeginn.
- Ohne dauerhafte Hölle bleibt die Regel „je Einsatz höchstens einer“. Es gilt der erste Fund in der Reihenfolge der Reihen und Spalten. Mit dauerhafter Hölle legt die Welt Offiziere und Legenden in feste Räume (Paket 5).

### Paket 3: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung, Startwert |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Den Teil des Rückkehr-Rituals, der von Beute und Funden kommt, kürzt jeder Punkt um 1 %, höchstens um 20 %. |
| Zähigkeit | Leben | Heilung: Jeder Punkt heilt 1 Lebenspunkt mehr nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt. |
| Macht | Glut und Schaden der Zauber | Höllensicht (unten) |

**Höllensicht**
- Ab 3 Punkten Macht reicht die Sicht 1 Reihe über die Reihe der Nachbarräume hinaus, ab 8 Punkten 2 Reihen, ab 15 Punkten 3 Reihen.
- Jede Höllentiefe nach der ersten zieht eine Reihe ab, nie unter 0.
- Boni der Ausrüstung zählen mit.
- In Sichtweite zeigt die Karte nur wichtige Funde, ohne Gegner und Gefahr: Legende, Offizier, große Gruppe und Gegenstand ab „selten“.
- Der Heldenbogen nennt die Sicht je Tiefe und die nächste Schwelle.

Bei etwa 20 Punkten je Welt sieht ein Held mit viel Macht in Tiefe 1 zwei bis drei Reihen weit, ein gemischter eine.

### Paket 4: Schwerer mit der Tiefe, ohne Überfüllung

- **Höllentiefe:** Tiefe 2 beginnt mit der Stärke von Reihe 6 der Tiefe 1, Tiefe 3 mit der von Reihe 12. So wächst die Beute mit der Tiefe wie im Zahlenmodell. Die Eichung gleicht sie an 8 / 32 / 70 an.
- **Obergrenze:** Beim Betreten stehen höchstens 10 Gegner im Raum. Mit Verstärkung kämpfen höchstens 14 zugleich.
- **Gegnerstufen:** Was über die Obergrenze geht, steckt in höheren Stufen derselben Art. Stufe II zählt doppelt, Stufe III vierfach. Startwerte: Stufe II hat das 1,6-fache Leben und den 1,25-fachen Schaden, Stufe III das 2,6-fache Leben und den 1,55-fachen Schaden. Leben mal Schaden entspricht damit etwa dem Wert. Dieselbe Regel gilt für die Verstärkung.
- **Aussehen:** Stufen sind größer und umgefärbt, wie die Elitegegner (Konzept, Abschnitt 2). Jede Stufe ist aus der Spielkamera zu unterscheiden.
- **Zielkurve:** Für die Eichung braucht es eine Kurve, welche Reihe ein Held welcher Stufe schafft. Startwert: Der mittlere Spieler räumt in Tiefe 1 mit Heldenstufe 0 etwa fünf Reihen, mit jeder zweiten Stufe eine mehr. Das Spiel zeichnet dafür je Raum Reihe, Heldenstufe, Dauer und verlorenes Leben auf.
- Neue Gegnerarten und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 5: Dauerhafte Hölle (zur Entscheidung, Frage 1)

**Vorschlag**
- Je Welt und Höllentiefe gibt es eine Karte. Geräumte Räume bleiben geräumt, genommene Funde bleiben genommen, Gesehenes bleibt auf der Karte.
- Beim Abstieg wählt der Held einen Anker: den Eingang in Reihe 0 oder einen Raum, in dem ihm ein Rückkehr-Ritual gelungen ist. Tage und Energie kostet der Übergang wie bisher je Tiefe.
- Die Karte wird fünf statt drei Spalten breit, damit jede Schwierigkeit genug Räume hat.
- Verschleppte aus der Front kommen als Gruppe in einen geräumten Raum der vorderen Reihen, mit neuer Wache in der Stärke der Reihe. So füllen sich flache Reihen nach Verlusten, und die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ wird auf der Karte sichtbar.
- Offiziere und Legenden in Ketten liegen in festen Räumen. Die Welt legt sie dorthin, sobald sie in Ketten kommen, beim Start der Welt oder nach einem Fall an der Front. Startwerte: Offiziere in Reihe 3 bis 8, Legenden in Reihe 6 bis 12, die Tiefe gewichtet wie im Zahlenmodell.
- Räume gelten erst mit Ende des Einsatzes als geräumt, auch nach einem Tod. Bricht das Spiel mitten im Einsatz ab, bleibt die Karte wie vor dem Einsatz.
- Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in ihrem Raum in Ketten, und der Raum wird neu bewacht.

**Dafür spricht**
- Der Fortschritt in die Tiefe wird sichtbar. Das stützt die langfristige Zielebene, tief genug vorzudringen (Konzept, Abschnitt 5).
- Aufklärung und Hinweise wirken über den Einsatz hinaus.
- Anker ersparen den Weg durch leere Räume. Das greift den Vorschlag auf, dass der Thron den Helden an verschiedene Orte der Hölle schickt (Konzept, Abschnitt 6).
- Beute am Todesort, ein Vorschlag für nach Version 1, bekommt damit ihren Ort.

**Dagegen spricht:** die Risiken „Verbrauchte Reihen“, „Abwärtsspirale“, „Zahlenmodell“ und „Spielstand“ (unten).

### Paket 6: Hinweise aus Befreiten

- Eine große Gruppe, die am Thron ankommt, bringt einen Hinweis auf den nächsten Raum mit wichtigem Fund, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Kleine Gruppen bringen keinen, sonst wären Hinweise immer da.
- Hinweise gelten im nächsten Einsatz in der Hölle, höchstens drei, dann verfallen sie.
- Mit dauerhafter Hölle zeigt ein Hinweis einen bestehenden Raum, auch jenseits der Sicht. Ohne sie legt der Hinweis den Fund 3 bis 6 Reihen voraus, denn bei den heutigen Chancen läge er sonst meist unerreichbar tief.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

## Wann die Räume entstehen

| Weg | Was er bedeutet | Urteil |
|---|---|---|
| Beim Betreten oder Anzeigen, wie heute | Ein Raum folgt allein aus Seed und Platz. Er steht damit schon beim Start der Welt fest, ohne dass ihn jemand berechnet oder speichert. | trägt den festen Teil |
| Alles beim Start der Welt berechnen und speichern | Bei einer Karte ohne Ende geht das nur bis zu einer Grenze, etwa 40 Reihen. Der Spielstand wird groß, und Gefangene, Offiziere und Legenden kommen ohnehin erst während der Welt dazu. | verworfen |
| Gemischt | fester Teil aus dem Seed, lebender Teil und Zustand im Spielstand | **Vorschlag** |

**Gemischt im Einzelnen**
- Der feste Teil eines Raums folgt aus Weltseed, Tiefe und Platz: Maße, Säulen, Stärke, Gegner, Energie, Erz und Gegenstand. Er wird berechnet, wenn er gebraucht wird, und nie gespeichert. Inhaltlich steht er damit beim Start der Welt fest.
- Den lebenden Teil platziert die Welt bei Ereignissen und speichert ihn: Gefangenengruppen, Offiziere und Legenden.
- Den Zustand speichert die Welt: geräumt, genommen, gesehen und die Anker.

**Folgen**
- Die Karte hängt nicht mehr am Tag des Einsatzes.
- Der Spielstand wächst je Welt um einige hundert Einträge.
- Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten. Die Versionsnummer des Spielstands fängt das ab.
- Zustand und lebender Teil gehören zur Welt in `sim/` und in den Spielstand. Für das Platzieren genügen Tiefe und Platz, die Welt braucht die Raumkarte dafür nicht. Den festen Teil würfelt weiter die Raumkarte.

## Zahlenmodell zuerst

- **Kein Modell nötig:** Gefahrstufe, Streuung, Gruppengrößen mit gleichem Mittel, Obergrenze, Gegnerstufen, Tragkraft und Heilung. Sie wirken nur im Kampf, und das Modell rechnet den Kampf über die Heldenstufe.
- **Das Spiel holt das Modell ein:** Mit der Stärke je Höllentiefe bringt die Tiefe auch im Spiel mehr Beute. Die Eichung misst sie gegen 8 / 32 / 70.
- **Zuerst ins Modell:** Höllensicht und Hinweise heben die Funde je Einsatz. Startwerte: Jede Reihe Sicht hebt die Chancen auf Offizier, Legende und Gegenstand um ein Zehntel. Ein Hinweis auf eine Legende bringt sie mit der Erfolgsquote des Einsatzes.
- **Dauerhafte Hölle, falls gewählt:** Das Modell bekommt je Tiefe eine Grenze der geräumten Reihen. Sie wächst mit jedem Einsatz und sinkt mit neuen Gruppen aus der Front. Erfolgs- und Todesquote hängen dann am Abstand zwischen Grenze und Heldenstufe. Das ist die größte Änderung des Plans.
- Nach jeder Änderung am Modell: voller Lauf und `--vergleich` mit den Seeds 1, 7001 und 20001. Die Ergebnisse kommen in die [Ergebnisse des Zahlenmodells](ergebnisse-zahlenmodell.md).

## Reihenfolge

1. **Stufe 1, ohne Entscheidung zu Paket 5:** die Pakete 1 und 2 und die Streuung aus Paket 4.
2. **Zwischenprüfung:** Der Inhaber spielt einige Einsätze und urteilt, ob die Sicht auf die Nachbarräume den Weg zur Entscheidung macht und wie viel Fernsicht noch fehlt. Danach entscheidet er die offenen Fragen.
3. **Stufe 2:** Paket 3, die Höllensicht zuerst im Modell.
4. **Stufe 3:** der Rest von Paket 4, also Stärke je Höllentiefe, Obergrenze und Gegnerstufen.
5. **Stufe 4:** Paket 5, falls gewählt, zuerst im Modell.
6. **Stufe 5:** Paket 6, zuerst im Modell. Mit dauerhafter Hölle ist es einfacher, deshalb kommt es zuletzt.

Fällt die Entscheidung zu Paket 5 schon vor Stufe 1, legt Paket 2 Offiziere und Legenden gleich wie in Paket 5 fest, und die Zwischenlösung entfällt.

## Nicht enthalten

- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Räume mit eigenen Aufgaben sowie Licht und Nebel der Tiefen 2 und 3. Sie bleiben Teil 4c und folgen später.
- Beute am Todesort und das Lauschen am Thron als Quelle der Aufklärung.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Mindestens einmal je Welt führt ein Hinweis zu einem Offizier oder einer Legende.
- Auch in den tiefsten erreichten Räumen stehen beim Betreten höchstens 10 Gegner, und ihre Stufen sind aus der Spielkamera zu unterscheiden.
- Mit dauerhafter Hölle zeigt die Karte nach einer Welt den Fortschritt, und nach Rückschlägen findet der Held noch Räume, die er schafft.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.

## Risiken

- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen und einer Karte, die sich erinnert, ist der Weg spät in einer Welt fast bekannt. Dagegen stehen die verborgene Mischung, die Verstärkung nach Zeit und neue Gruppen aus der Front.
- **Wenig Wegwahl bei drei Spalten:** Jede Spalte ist in zwei Schritten erreichbar. Fernsicht entscheidet dort vor allem, wie tief der Held geht, kaum wohin. Fünf Spalten helfen, kosten aber Wege zur Seite.
- **Mehr Funde stärken die Front:** Offiziere, Legenden und Befreite verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken). Die Aufschläge im Modell zeigen, wie viel davon trägt.
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben und kann zum sicheren Wert werden. Macht trägt drei Wirkungen. Dagegen stehen kleine zweite Wirkungen und Schwellen bei der Sicht. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam neu abzustimmen.
- **Verbrauchte Reihen (dauerhafte Hölle):** Wer flache Räume räumt, findet dort nichts mehr und muss tiefer. Bei drei Spalten und nur Tiefe 1 ergäben die etwa 70 Räume einer Welt 23 Reihen. Ein Raum dort hätte etwa die Stärke 48, heute hat Reihe 6 höchstens 15. Dagegen stehen fünf Spalten, neue Gruppen in flachen Räumen und die drei Tiefen.
- **Abwärtsspirale (dauerhafte Hölle):** Wer oft stirbt, steigt langsamer auf, findet aber nur noch schwere Räume. Neue Gruppen aus der Front in flachen Räumen wirken dagegen. Ob das reicht, zeigt das Modell.
- **Zahlenmodell (dauerhafte Hölle):** Das Modell kennt heute keine Räume. Eine Grenze der geräumten Reihen ist die einfachste Abbildung, verschiebt aber alle Quoten der Hölle.
- **Spielstand (dauerhafte Hölle):** Er wächst und braucht eine neue Version. Die Tests müssen das Speichern der Karte abdecken.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Jede Stufe braucht ein sichtbares Merkmal, später auch eigenes Verhalten (Teil 4b).
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Dauerhafte Hölle?** Vorschlag: ja, mit fünf Spalten, Ankern und neuen Gruppen aus der Front in flachen Räumen (Paket 5).
2. **Wo darf der Held einsteigen?** Vorschlag: am Eingang und in Räumen mit gelungenem Rückkehr-Ritual. So wird das Ritual auch ein Ziel. Dürfte er in jedem geräumten Raum beginnen, wären tiefe Starts zu leicht.
3. **Drei Karten oder eine?** Vorschlag: je Höllentiefe eine Karte wie heute. Eine Karte mit drei Abschnitten, in die der Held nacheinander vordringt, passt zum Kampf gegen den Fürsten, ändert aber, wann Tiefe 2 und 3 erreichbar sind. Sie ist mit Teil 4e zu prüfen.
4. **Gegnerstufen zuerst ohne neues Verhalten?** Vorschlag: ja, als größere, umgefärbte Fassungen. Eigenes Verhalten je Stufe kommt mit Teil 4b.
5. **Was geschieht beim Tod mit getragenen Gefangenen, Offizier oder Legende?** Vorschlag: Was nicht ankommt, liegt wieder in Ketten in seinem Raum, neu bewacht.
