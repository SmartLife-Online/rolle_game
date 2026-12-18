# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Findungsphase des Projekts. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind einfache Platzhalter, Abstimmung und Zielkurve folgen deutlich später. Tickets entstehen erst, wenn das Konzept steht. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4, 6 und 7.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wählt damit, wohin er geht, wie viel er wagt und wann er tiefer steigt. Die Hölle bleibt über eine Welt bestehen, führt Stockwerk für Stockwerk nach unten und wird mit der Zeit stärker. Wie tief der Held kommt, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe.
- Die Hölle bleibt je Welt bestehen. Sie wird nicht beim Start der Welt berechnet.
- Die Hölle hat Stockwerke, deutlich größer als die heutige Karte, etwa 10 × 10 oder 16 × 8 Räume. Jedes hat einen Abstieg ins nächste. Der Abstieg ist ein Tor, die Zeit macht die Hölle trotzdem fließend schwerer.
- Zurück nach oben führt kein Weg. Ein Abstieg zählt sofort, auch wenn der Held danach stirbt.
- Jeder Einsatz beginnt an der Pforte, dem Raum, in dem dem Helden zuletzt die Rückkehr gelang. Solange es im Stockwerk keine gibt, beginnt er am Eingang. Weitere Einstiege gibt es vorerst nicht. „Portal“ bleibt das Wort für die Portale der Dämonen.
- Der Held darf in Räume zurück, in denen er schon war. Dort drohen Überraschungsangriffe.
- Geräumte Räume besetzt die Hölle nach einiger Zeit neu, damit der Held nicht zu schnell vorankommt. Sie bringen dann die gewöhnliche Beute, also Energie.
- Wie schwer ein Raum ist, hängt nicht an seiner Lage, sondern ist zufällig.
- Alle Räume werden mit der Zeit fließend schwerer, mit derselben Uhr wie die Front.
- Das Spiel ist sehr schwer, wie typische Roguelikes und Soulslikes. Entscheidungen dürfen schwer wiegen, bis zur verlorenen Welt. Fortschritt entsteht über viele Welten: Der Held beginnt mit jedem Neustart stärker, und der Spieler lernt, welche Taktik trägt. Bis zum ersten Sieg über den Fürsten verliert man mehrere Dutzend Welten.
- Die freie Wahl der Tiefe darf entfallen. Abschnitt 4 des Spielkonzepts darf sich dafür ändern.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Die Platzhalter sollen sinnvoll und einfach sein, Balance und Zielkurve kommen deutlich später.

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon. Energie und Erz wachsen mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Der Held wählt vor jedem Einsatz eine der drei Höllentiefen. Die Tiefe ändert im Spiel nur die Gegenstände, nicht die Gegner. Im Zahlenmodell dauert ein Einsatz so viele Tage wie seine Tiefe, kostet ab Tiefe 2 Energie und bringt mehr Beute (8 / 32 / 70).
- Taten für den Sieg hängen an der Tiefe: Tiefe 3 erreichen, Artefakte aus Tiefe 3. Der Fürst wartet in Tiefe 3. Ein Portal der Dämonen schließt der Held, indem er hindurchgeht, im Modell zu den Kosten von Tiefe 2.
- Das Rückkehr-Ritual ist der einzige Heimweg. Es dauert umso länger, je mehr Beute der Held trägt.
- Die Front wird in Schüben stärker: Ihr Grunddruck wächst alle 8 Spieltage um 12 %.
- Eine Welt dauert im Modell 35 bis 40 Tage mit etwa 20 Einsätzen, davon etwa 11 in der Hölle mit je 6 bis 7 Räumen. Im Spiel dauert die erste Welt zwei bis vier Stunden, spätere bis sechs.
- Das Modell rechnet jede Welt für sich auf einer festen Account-Stufe.
- Offizier, Legende und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Alle Gruppen sind gleich groß.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Legende, Gegenstand mit Platz und Seltenheit und den Abstieg.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch, gemessen am Mittel des Stockwerks. Die Mischung der Gegner bleibt verborgen.
- Weil die Schwierigkeit zufällig ist (Paket 3), sagt die Gefahr viel. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Stockwerke, Abstieg und Pforte

- **Stockwerke:** Die Hölle ist ein Stapel von Stockwerken. Die drei Höllentiefen sind Abschnitte des Stapels, jede mit eigenem Licht, Nebel und später eigenen Gegnern. Tiefe 3 hat kein Ende.
- **Form:** Ein Stockwerk ist lang und schmal. Der Eingang liegt an einem Ende, der Abstieg im letzten Viertel (Frage 1). So hat der Held eine Richtung, ohne dass die Schwierigkeit an der Lage hängt.
- **Abstieg:** Er liegt in einem zufälligen Raum dieses Viertels und ist stärker bewacht. Sein Schild zeigt, wie viel stärker das nächste Stockwerk ist. Der Abstieg ist endgültig und zählt sofort, auch wenn der Held danach stirbt. Das Stockwerk darüber ist dann verschlossen.
- **Pforte:** Jeder Einsatz beginnt an der Pforte. Gelingt das Rückkehr-Ritual, wird sein Raum die neue Pforte. In einem neuen Stockwerk ist der Eingang die Pforte. Misslingt das Ritual oder stirbt der Held, bleibt die alte. Der Raum der Pforte bleibt frei von Gegnern.
- **Zurück:** Der Held darf in Räume zurück, in denen er schon war. Geräumte Räume durchquert er schnell. In jedem kann aber ein Überfall warten, umso eher, je höher die Aufmerksamkeit der Hölle.
- **Neu besetzt:** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu. Der Weg hinter dem Helden schließt sich so, während er vorankommt. Neu besetzte Räume bringen nur Energie, keine neuen Funde.
- **Tage und Energie:** Ein Einsatz kostet wie heute Tage und Energie der Tiefe, in der das Stockwerk liegt. Steigt der Held im Einsatz in eine neue Tiefe ab, zahlt er die Energie am Abstieg, und der Einsatz kostet die Tage der neuen Tiefe.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Bricht das Spiel mitten im Einsatz ab, bleibt die Hölle wie davor.
- **Tod:** Getragene Gefangene, Offizier oder Legende liegen wieder in Ketten in ihrem Raum, der Raum wird neu bewacht.
- **Wahl statt Tiefe:** Der Held wählt keine Tiefe mehr. Seine Wahl ist, welchen Weg er nimmt, wo er zurückkehrt und wann er absteigt.

### Paket 3: Zufällige Schwierigkeit und wachsender Druck

- **Stärke eines Raums** = Grundstärke seines Stockwerks × Druck der Hölle am heutigen Tag × Zufallsfaktor des Raums.
- **Stockwerk:** Jedes Stockwerk ist im Mittel schwerer als das darüber, der Schritt in eine neue Tiefe ist größer. Innerhalb eines Stockwerks spielt die Lage keine Rolle.
- **Zufallsfaktor:** Er folgt aus Seed, Stockwerk und Platz. Räume mit wichtigem Fund und der Abstieg würfeln höher.
- **Druck der Hölle:** Er wächst täglich und fließend für alle Räume zugleich, im Mittel so schnell wie der Grunddruck der Front.
- **Beute folgt der Gefahr:** Energie und Erz wachsen weiter mit der Stärke. Die Güte der Gegenstände richtet sich nach Stockwerk und Stärke.
- **Fortschritt über Welten:** Der Druck wächst in jeder Welt gleich, der Held beginnt mit der Account-Stufe stärker. So kommt er mit jeder Welt tiefer, gemessen am erreichten Stockwerk.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Hölle wird nicht beim Start der Welt berechnet. Weil kein Weg nach oben führt, zählt nur das Stockwerk, in dem der Held steht. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe, Abstieg | aus Weltseed, Stockwerk und Platz, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten | von der Welt bei Ereignissen platziert | ja |
| Zustand | Pforte, betreten, geräumt seit, gesehen, Hinweis | durch den Helden und die Zeit | ja |

- Gespeichert werden nur die Nummer des Stockwerks und der Zustand seiner Räume. Der Spielstand bleibt klein.
- Die absolute Stärke rechnet das Spiel aus dem Zufallsfaktor und dem Druck des Tages.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Offiziere und Legenden legt die Welt ins Stockwerk des Helden oder in eines der beiden nächsten, sobald sie in Ketten kommen.
- Verschleppte kommen als neue Gruppe ins Stockwerk des Helden. So bleibt die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ sichtbar.
- Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.

### Paket 5: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Legende, Offizier, viele Gefangene, guten Gegenstand und den Abstieg.
- Ihre Reichweite in Räumen steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Jede Höllentiefe nach der ersten kostet eine Stufe.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach, ist stärker und größer und wahlweise anders gefärbt. Neues Verhalten hat sie nicht. Dieselbe Regel gilt für Verstärkung, Überfälle und die Wellen des Rituals.
- Jede Stufe ist aus der Spielkamera zu unterscheiden.
- Weil der Druck wächst, sieht der Spieler höhere Stufen mit der Zeit auch im selben Stockwerk. Daran merkt er, dass die Hölle stärker wird.
- Neue Gegnerarten je Tiefe und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund oder auf den Abstieg, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Hinweise zeigen ins Stockwerk des Helden. Ein Hinweis auf eine Legende in einem tieferen Stockwerk erscheint erst nach dem Abstieg auf der Karte, wird aber vorher angekündigt.
- Ein Hinweis bleibt, bis der Raum geräumt ist.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

### Paket 8: Ansicht der Höllenkarte

- **Am Thron:** das Stockwerk des Helden mit Pforte, Hinweisen, gesehenen Funden und, falls bekannt, dem Abstieg. Dort plant der Held seinen Weg.
- **Im Einsatz:** dieselbe Karte mit dem Raum des Helden. Hier wählt er auch das Ziel, wenn er durch bekannte Räume zurückgeht.
- Ein Stockwerk passt nicht mehr ganz auf den Bildschirm. Die Karte lässt sich verschieben und zeigt die Umgebung des Helden größer.

## Platzhalter

Einfache Startwerte für Spiel und Modell. Sie sollen nur die Größenordnung treffen.

| Wert | Platzhalter | Grund |
|---|---|---|
| Größe eines Stockwerks | 16 Räume lang, 8 breit. Der Eingang liegt mitten in der ersten Reihe, der Abstieg in einem zufälligen Raum der letzten vier Reihen. | Der Weg zum Abstieg sind mindestens 12 Räume, also zwei bis drei Einsätze. Die Pforte hält den Fortschritt fest. Ein ganzes Stockwerk räumt kaum jemand. |
| Stockwerke je Tiefe | 2: Tiefe 1 hat die Stockwerke 1 und 2, Tiefe 2 die Stockwerke 3 und 4, Tiefe 3 beginnt mit Stockwerk 5 | Ein Stockwerk dauert jetzt mehrere Einsätze. |
| Grundstärke | Stockwerk 1 im Mittel 6, jedes weitere × 1,2, das erste einer neuen Tiefe zusätzlich × 1,3 | Stockwerk 1 entspricht den ersten drei Reihen von heute. Stockwerk 3 liegt bei 11, Stockwerk 5 bei 21. |
| Zufallsfaktor | 0,5 bis 1,5. Räume mit wichtigem Fund 1,0 bis 1,5, der Abstieg zusätzlich × 1,5 | Leichte Räume gibt es in jedem Stockwerk, wichtige Funde kosten etwas. |
| Gefahr | gering unter 0,8 des Mittels, hoch über 1,2 | Drei klare Stufen |
| Druck der Hölle | × 1,12 je 8 Tage, fließend, also etwa 1,4 % je Tag. Am Tag 40 sind es × 1,76. | dieselbe Uhr wie die Front |
| Neu besetzt | nach 8 Spieltagen | etwa drei Einsätze |
| Überfall | 15 % je Raum, den der Held erneut betritt, mehr mit der Aufmerksamkeit. Ein Überfall ist eine Gruppe, halb so stark wie ein mittlerer Raum des Stockwerks. | Zurückgehen ist möglich, aber nicht sicher. |
| Gefangene | in jedem vierten Raum wie heute. Drei von vier Gruppen sind klein (8 % des Vorrats), jede vierte ist groß (24 %). | Das Mittel bleibt bei 12 %. |
| Gegenstand | in 8 % der Räume | bei rund 70 Räumen je Welt etwa fünf bis sechs wie heute |
| Höllensicht | Reichweite 2 ab 3 Punkten Macht, 3 ab 8, 4 ab 15. Jede Tiefe nach der ersten kostet eine Stufe. | Die Stockwerke sind groß. Die erste Stufe erreicht fast jeder, die dritte nur ein Held, der auf Macht setzt. |
| Obergrenze | 10 Gegner beim Betreten, 14 mit Verstärkung. Stufe 2 zählt 2 Punkte Stärke, Stufe 3 zählt 4, je Stufe 20 % größer. | Hält Räume übersichtlich und die Bildrate stabil |
| Hinweise | höchstens 3 offen | Hinweise bleiben besonders. |

**Überschlag:** Ein mittlerer Held wird in der ersten Welt mit etwa 10 Stufen, Talenten und Ausrüstung grob zweieinhalbmal so stark. Der Druck wächst bis Tag 40 auf das 1,76-fache. Dem Helden bleibt ein Vorsprung von etwa × 1,4. Das reicht für Stockwerk 2, Tiefe 2 bleibt zu stark. Jede Account-Stufe bringt im Modell zwei Heldenstufen, grob × 1,2. Tiefe 3 erreicht ein mittlerer Held so ab Account-Stufe 5, mit Stufe 8 etwa Stockwerk 8. Dazu kommt der Weg: Bis Stockwerk 5 sind es vier Abstiege, also etwa zehn Einsätze in der Hölle. Steigt die Account-Stufe alle vier bis sechs Welten, liegt der erste Sieg nach mehreren Dutzend Welten. Die Stärke des Helden je Stufe ist geschätzt, das Modell prüft sie.

## Zahlenmodell

- **Einfach halten:** Statt einer gewählten Tiefe führt das Modell je Welt das Stockwerk des Helden und den Weg bis zum Abstieg. Die Tiefe folgt aus dem Stockwerk. Vor jedem Einsatz entscheidet der Bot nur, ob er auf den Abstieg zugeht oder Funde sucht.
- **Erfolg und Tod** hängen am Abstand zwischen der Kraft des Helden und der Grundstärke des Stockwerks mal Druck, nicht mehr an der Tiefe allein.
- **Taten und Sieg:** Tiefe 3 und ihre Artefakte gibt es erst ab Stockwerk 5, den Fürsten ebenso. Das Schließen eines Portals der Dämonen bleibt ein eigener Weg durch dieses Portal, außerhalb des Stapels. Die Störung des Nachschubs wirkt nach der Tiefe des Stockwerks.
- **Folge von Welten:** Der Inhaber will den ersten Sieg nach mehreren Dutzend Welten. Das lässt sich nur prüfen, wenn das Modell Welten nacheinander rechnet und die Account-Erfahrung einer Welt die Stufe der nächsten hebt. Heute rechnet es jede Welt für sich auf einer festen Stufe. Die Siegquoten aus Schritt 1b werden dann je Folge bewertet.
- **Kein Modell nötig:** Sicht auf die Nachbarräume, Gefahrstufe, Obergrenze, Gegnerstufen, Überfälle, Tragkraft und Heilung. Sie wirken nur im Kampf, und das Modell rechnet den Kampf über die Heldenstufe.
- Alles davon kommt ins Modell, sobald es an die Werte geht, und vor dem Spiel.

## Reihenfolge

Grob und erst, wenn das Konzept steht:
1. Sicht auf die Nachbarräume mit zufälliger Schwierigkeit, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Stockwerke mit Abstieg, Pforte, Rückweg, Überfällen, neuer Besetzung, Ansicht und Spielstand, dazu das Modell mit Stockwerk statt Tiefe.
3. Druck der Hölle, zuerst im Modell. Sinnvoll erst mit der Account-Stufe (Teil 4e, Punkt 3) und der Folge von Welten im Modell, denn ohne sie bleibt der Fortschritt über Welten aus.
4. Obergrenze und Gegnerstufen.
5. Zweite Wirkung der Attribute und Höllensicht.
6. Hinweise aus Befreiten.

## Nicht enthalten

- Balance und die Zielkurve der Fähigkeiten.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Räume mit eigenen Aufgaben, sie bleiben Teil 4c und folgen später.
- Weitere Einstiege wie Portalräume, Beute am Todesort, das Lauschen am Thron als Quelle der Aufklärung und der Fürst in Tiefe 3.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Er wägt ab, ob er Funde sucht oder auf den Abstieg zugeht, und wo er zurückkehrt.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier, einer Legende oder einem Abstieg.
- Er merkt im Laufe der Welt, dass die Hölle stärker wird, und findet trotzdem lange Räume, die sich lohnen.
- Wie tief er kommt, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hohem Druck bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Lange Zeit bis zum ersten Sieg:** Mehrere Dutzend Welten zu zwei bis sechs Stunden sind 100 Stunden und mehr. Roguelikes und Soulslikes halten eine Niederlage billig: Ein Lauf dauert Minuten bis eine Stunde. Hier kostet eine verlorene Welt Stunden. Das trägt nur, wenn jede Welt sichtbar Fortschritt bringt und eine entschiedene Welt nicht noch lange weiterläuft (Frage 3).
- **Einbahnstraße:** Ohne Weg nach oben gibt es kein leichteres Stockwerk als Rückzug, und die Pforte liegt dort, wo die letzte Rückkehr gelang, auch mitten in schweren Räumen. Das ist gewollt hart. Dagegen stehen das Schild am Abstieg und der Zufall, der auch spät leichte Räume bringt.
- **Suche nach dem Abstieg:** In einem großen Stockwerk mit dem Abstieg irgendwo würde die Suche zur Hauptarbeit. Deshalb liegt er im letzten Viertel.
- **Zweite Uhr:** Front und Hölle werden mit der Zeit stärker. Holt der Held nicht mit, kippt spät in der Welt die Wahl zwischen Verteidigen und Hölle. Ob das trägt, zeigt das Modell.
- **Spirale nach Toden:** Wer stirbt, verliert Tage, die Hölle wird in dieser Zeit stärker, und ein Abstieg zählt trotzdem. Das ist gewollt hart.
- **Ohne Account-Stufe nur Strafe:** Der Fortschritt über Welten braucht die Account-Stufe, die es noch nicht gibt. Bis dahin ist jede Welt gleich, und der wachsende Druck verkürzt nur die Zeit, in der die Hölle lohnt.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, Verstärkung, Überfälle, neue Besetzungen und jedes neue Stockwerk.
- **Mehr Funde stärken die Front:** Offiziere, Legenden und Befreite verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Umfang:** Stockwerke, Pforte, Rückweg, Überfälle, Besetzung, eine verschiebbare Karte und der Spielstand bleiben der größte Brocken. Kleiner wird er dadurch, dass nur ein Stockwerk gespeichert wird und es nur einen Einstieg gibt.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **16 × 8 mit dem Abstieg im letzten Viertel oder 10 × 10 mit dem Abstieg irgendwo?** Vorschlag: 16 × 8. Der Held hat eine Richtung und muss nicht 100 Räume absuchen. Die Schwierigkeit hängt trotzdem nicht an der Lage.
2. **Zwei Stockwerke je Tiefe?** Vorschlag: ja. Ein Stockwerk dauert jetzt zwei bis drei Einsätze, bei drei je Tiefe läge Tiefe 3 auch auf hoher Account-Stufe sehr weit weg.
3. **Wie bleibt eine verlorene Welt erträglich?** Vorschlag: Jede Welt zeigt am Ende ihre Rekorde, etwa das tiefste Stockwerk, und was sie an Account-Erfahrung bringt. Zeigt die Prognose, dass der Thron fällt, bietet das Spiel das Aufgeben an. Die Länge der Welten bleibt, wie sie ist.
