# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Findungsphase des Projekts. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind einfache Platzhalter, Abstimmung, Zielkurve und Zahlenmodell folgen deutlich später. Tickets entstehen erst, wenn das Konzept steht. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4, 6 und 7.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wägt ab, ob er schnell absteigt oder ein Stockwerk länger ausräumt. Die Hölle bleibt über eine Welt bestehen, führt Stockwerk für Stockwerk nach unten und wird schwerer, je tiefer der Held kommt und je länger er bleibt. Wie tief er kommt, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Welt ist ein Roguelike: Wer sie verliert, beginnt neu, durch die Account-Stufe stärker. Die Welt zu besiegen ist fast unmöglich, frühestens nach mehreren Dutzend Welten. Es geht vor allem darum, mit jeder Welt weiterzukommen und länger durchzuhalten.
- Die Hölle ist eher ein Soulslike: Ein Tod kostet, aber der Fortschritt im Stockwerk bleibt.
- Das Spiel ist sehr schwer. Entscheidungen dürfen schwer wiegen, bis zur verlorenen Welt. Der Spieler lernt mit jeder Welt, welche Taktik trägt.
- In den ersten Welten bleibt nur die Verteidigung: Eigene Truppen machen kaum einen Unterschied, ein Angriff hat praktisch keine Chance. Fortschritt zeigt sich dort vor allem in der Dauer.
- Am Ende jeder Welt zeigt das Spiel ihre Rekorde, etwa das tiefste Stockwerk, und die gewonnene Account-Erfahrung. Zeigt die Prognose, dass der Thron fällt, bietet das Spiel das Aufgeben an.
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe.
- Die Hölle bleibt je Welt bestehen. Sie wird nicht beim Start der Welt berechnet.
- Die Hölle hat Stockwerke, breiter als tief, etwa 12 × 8 Räume. Der Held kämpft sich von Süden nach Norden durch. Der Abstieg liegt am anderen Ende, die Karte zeigt ihn. Ein schneller Durchgang ist möglich.
- Die zentrale Abwägung im Stockwerk: schnell absteigen oder länger bleiben. Wer zu lange bleibt, bringt zu langsam Ressourcen und Gefangene nach oben, und die Front fällt.
- Jedes Stockwerk ist deutlich schwerer als das darüber.
- Je länger der Held in der Hölle ist, je Tag und je Einsatz, desto schwerer werden die Räume: Zu den Dämonen eines Raums kommen weitere durch Portale, weil die Dämonen ihn bemerken und ihren Fokus auf das Gebiet richten.
- Zurück nach oben führt kein Weg. Ein Abstieg zählt sofort, auch wenn der Held danach stirbt.
- Der Held steigt am Eingang seines Stockwerks ein oder an der Pforte, dem Raum, in dem ihm zuletzt die Rückkehr gelang. Die Pforte darf mitten in schweren Räumen liegen, denn der Eingang bleibt. Mit dem Abstieg schließt sich die Pforte. „Portal“ bleibt das Wort für die Portale der Dämonen.
- Der Held darf in Räume zurück, in denen er schon war. Dort drohen Überraschungsangriffe.
- Geräumte Räume besetzt die Hölle nach einiger Zeit neu. Sie bringen dann die gewöhnliche Beute, also Energie.
- Wie schwer ein Raum ist, hängt nicht an seiner Lage, sondern ist zufällig.
- Die freie Wahl der Tiefe entfällt. Abschnitt 4 des Spielkonzepts darf sich dafür ändern.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Die Platzhalter sollen sinnvoll und einfach sein. Balance, Zielkurve und Zahlenmodell kommen deutlich später.

**Vorschlag des Inhabers:** Innerhalb eines Stockwerks wächst die Schwierigkeit nicht allgemein mit der Zeit der Welt, sondern nur mit dem Fokus der Dämonen. Die Uhr der Front gilt dann nicht mehr für die Hölle (Frage 1).

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon. Energie und Erz wachsen mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Dazu kommt Verstärkung (T48): Die Aufmerksamkeit der Hölle steigt alle 60 Sekunden im Einsatz um 1. Solange in einem Raum gekämpft wird, erscheinen alle 15 Sekunden Gegner mit der Stärke der Aufmerksamkeit. Sie bringen keine Beute. Wer einen Raum schnell räumt, sieht keine.
- Der Held wählt vor jedem Einsatz eine der drei Höllentiefen. Die Tiefe ändert im Spiel nur die Gegenstände, nicht die Gegner. Im Zahlenmodell dauert ein Einsatz so viele Tage wie seine Tiefe, kostet ab Tiefe 2 Energie und bringt mehr Beute.
- Taten für den Sieg hängen an der Tiefe: Tiefe 3 erreichen, Artefakte aus Tiefe 3. Der Fürst wartet in Tiefe 3.
- Das Rückkehr-Ritual ist der einzige Heimweg. Es dauert umso länger, je mehr Beute der Held trägt.
- Wer stirbt, verliert im Zahlenmodell einen Teil seiner Beute. Beute, die am Todesort liegen bleibt, ist bis nach Version 1 zurückgestellt, weil sie Orte bräuchte, die zwischen Einsätzen bestehen bleiben (Spielkonzept, Abschnitt 2).
- Eine Welt hat im Modell etwa 11 Einsätze in der Hölle mit je 6 bis 7 Räumen. Im Spiel dauert die erste Welt zwei bis vier Stunden, spätere bis sechs.
- Offizier, Legende und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Alle Gruppen sind gleich groß.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Legende und Gegenstand mit Platz und Seltenheit.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch, gemessen am Mittel des Stockwerks. Die Mischung der Gegner bleibt verborgen.
- Weil die Schwierigkeit zufällig ist (Paket 3), sagt die Gefahr viel. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Stockwerke, Abstieg und Pforte

- **Stockwerke:** Die Hölle ist ein Stapel von Stockwerken. Die drei Höllentiefen sind Abschnitte des Stapels, jede mit eigenem Licht, Nebel und später eigenen Gegnern. Tiefe 3 hat kein Ende.
- **Form:** Der Eingang liegt am Südrand, der Abstieg am Nordrand. Die Karte zeigt den Abstieg von Anfang an. Der direkte Weg ist kurz, die Räume links und rechts davon sind das, was ein längerer Aufenthalt bringt.
- **Abstieg:** Ihn bewacht ein Elitegegner, zuerst der große Feuerdämon aus T79. So wird jeder Abstieg ein Kampf, auf den der Held sich vorbereitet, wie vor einem Boss. Sein Schild vergleicht das nächste Stockwerk mit dem jetzigen samt dessen Fokus. Der Abstieg ist endgültig und zählt sofort, auch wenn der Held danach stirbt. Das Stockwerk darüber und seine Pforte sind dann verschlossen.
- **Einstieg:** Vor jedem Einsatz wählt der Held den Eingang oder die Pforte. Gelingt das Rückkehr-Ritual, wird sein Raum die neue Pforte. Ein Tod schließt sie nicht, wie in einem Soulslike setzt der Held dort wieder an. Der Raum der Pforte bleibt frei von Gegnern.
- **Zurück:** Der Held darf in Räume zurück, in denen er schon war. Geräumte Räume durchquert er schnell. In jedem kann aber ein Überfall warten, umso eher, je höher die Aufmerksamkeit.
- **Neu besetzt:** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu. Der Weg vom Eingang schließt sich so wieder, das macht die Pforte wertvoll. Neu besetzte Räume bringen nur Energie, keine neuen Funde.
- **Schnell oder gründlich:** Wer bleibt, holt die Funde abseits des Wegs und wird stärker, während der Fokus das Stockwerk schwerer macht und oben die Front stärker wird. Wer absteigt, trifft auf ein deutlich schwereres Stockwerk, dort aber noch ohne Fokus.
- **Tage und Energie:** Ein Einsatz kostet wie heute Tage und Energie der Tiefe, in der das Stockwerk liegt. Steigt der Held im Einsatz in eine neue Tiefe ab, zahlt er die Energie am Abstieg, und der Einsatz kostet die Tage der neuen Tiefe.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Bricht das Spiel mitten im Einsatz ab, bleibt die Hölle wie davor.
- **Tod:** Getragene Gefangene, Offizier oder Legende liegen wieder in Ketten in ihrem Raum, der Raum wird neu bewacht. Ob auch die Beute am Todesort liegen bleibt, ist Frage 2.

### Paket 3: Schwierigkeit aus Stockwerk, Zufall und Fokus

- **Stärke eines Raums** = Grundstärke seines Stockwerks × Zufallsfaktor des Raums. Dazu kommt die Verstärkung aus dem Fokus.
- **Stockwerk:** Jedes Stockwerk ist deutlich schwerer als das darüber. Innerhalb eines Stockwerks spielt die Lage keine Rolle.
- **Zufallsfaktor:** Er folgt aus Seed, Stockwerk und Platz. Räume mit wichtigem Fund würfeln höher.
- **Fokus der Dämonen:** Er wächst mit jedem Spieltag, den der Held in der Hölle in diesem Stockwerk verbringt. Mit Fokus kommt schon beim Betreten jedes Raums Verstärkung durch Portale, umso mehr, je höher der Fokus. Danach steigt die Aufmerksamkeit im Einsatz wie heute (T48). Dieselbe Verstärkung trifft Überfälle und die Wellen des Rituals.
- **Ohne Beute:** Verstärkung bringt wie heute keine Beute. Der Fokus macht ein Stockwerk also schwerer, aber nicht lohnender, und schiebt den Helden nach unten.
- **Neues Stockwerk:** Es beginnt ohne Fokus. Der Fokus eines Stockwerks sinkt nicht, auch nicht, während der Held an der Front kämpft.
- **Sichtbar:** Karte und Heldenbogen zeigen den Fokus des Stockwerks.
- **Beute folgt der Gefahr:** Energie und Erz wachsen weiter mit der Stärke der Gegner eines Raums. Die Güte der Gegenstände richtet sich nach Stockwerk und Stärke.
- **Fortschritt über Welten:** Der Held beginnt mit der Account-Stufe stärker. So kommt er mit jeder Welt tiefer.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Hölle wird nicht beim Start der Welt berechnet. Weil kein Weg nach oben führt, zählt nur das Stockwerk, in dem der Held steht. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe, Abstieg | aus Weltseed, Stockwerk und Platz, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten | von der Welt bei Ereignissen platziert | ja |
| Zustand | Pforte, betreten, geräumt seit, gesehen, Hinweis | durch den Helden und die Zeit | ja |

- Gespeichert werden die Nummer des Stockwerks, sein Fokus und der Zustand seiner Räume. Der Spielstand bleibt klein.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Offiziere und Legenden legt die Welt ins Stockwerk des Helden oder in eines der beiden nächsten, sobald sie in Ketten kommen, bevorzugt abseits des direkten Wegs.
- Verschleppte kommen als neue Gruppe ins Stockwerk des Helden. So bleibt die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ sichtbar.
- Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.

### Paket 5: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Legende, Offizier, viele Gefangene und guten Gegenstand. Den Abstieg kennt der Held ohnehin.
- Ihre Reichweite in Räumen steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Jede Höllentiefe nach der ersten kostet eine Stufe.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach, ist stärker und größer und wahlweise anders gefärbt. Neues Verhalten hat sie nicht. Dieselbe Regel gilt für Verstärkung, Überfälle und die Wellen des Rituals.
- Jede Stufe ist aus der Spielkamera zu unterscheiden.
- Mit jedem Stockwerk und mit dem Fokus sieht der Spieler höhere Stufen. Daran merkt er, dass die Hölle stärker wird.
- Neue Gegnerarten je Tiefe und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Hinweise zeigen ins Stockwerk des Helden. Ein Hinweis auf eine Legende in einem tieferen Stockwerk erscheint erst nach dem Abstieg auf der Karte, wird aber vorher angekündigt.
- Ein Hinweis bleibt, bis der Raum geräumt ist.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

### Paket 8: Ansicht der Höllenkarte

- **Am Thron:** das Stockwerk des Helden mit Eingang, Pforte, Abstieg, Fokus, Hinweisen und gesehenen Funden. Dort wählt der Held seinen Einstieg.
- **Im Einsatz:** dieselbe Karte mit dem Raum des Helden. Hier wählt er auch das Ziel, wenn er durch bekannte Räume zurückgeht.
- Ein Stockwerk passt nicht ganz auf den Bildschirm. Die Karte lässt sich verschieben und zeigt die Umgebung des Helden größer.

## Platzhalter

Einfache Startwerte, die nur die Größenordnung treffen sollen.

| Wert | Platzhalter | Grund |
|---|---|---|
| Größe eines Stockwerks | 12 Räume breit, 8 tief. Der Eingang liegt mitten am Südrand, der Abstieg in einem zufälligen Raum am Nordrand. | Der direkte Weg sind 7 bis 13 Räume, also ein bis zwei Einsätze. Wer bleibt, hat 96 Räume. |
| Stockwerke je Tiefe | 2: Tiefe 1 hat die Stockwerke 1 und 2, Tiefe 2 die Stockwerke 3 und 4, Tiefe 3 beginnt mit Stockwerk 5 | |
| Grundstärke | Stockwerk 1 im Mittel 6, jedes weitere × 1,5 | Stockwerk 1 entspricht den ersten drei Reihen von heute. Stockwerk 3 liegt bei 13 bis 14, Stockwerk 5 bei 30. |
| Zufallsfaktor | 0,5 bis 1,5. Räume mit wichtigem Fund 1,0 bis 1,5 | Leichte Räume gibt es in jedem Stockwerk, wichtige Funde kosten etwas. |
| Gefahr | gering unter 0,8 des Mittels, hoch über 1,2 | Drei klare Stufen |
| Fokus | 8 % der Stärke eines Raums je Spieltag im Stockwerk, als Verstärkung beim Betreten | Nach etwa sechs Tagen ist ein Stockwerk so schwer wie das nächste ohne Fokus. |
| Neu besetzt | nach 8 Spieltagen | etwa drei Einsätze |
| Überfall | 15 % je Raum, den der Held erneut betritt, mehr mit der Aufmerksamkeit. Ein Überfall ist eine Gruppe, halb so stark wie ein mittlerer Raum des Stockwerks, dazu der Fokus. | Zurückgehen ist möglich, aber nicht sicher. |
| Gefangene | in jedem vierten Raum wie heute. Drei von vier Gruppen sind klein (8 % des Vorrats), jede vierte ist groß (24 %). | Das Mittel bleibt bei 12 %. |
| Gegenstand | in 8 % der Räume | etwa so viele je Welt wie heute |
| Höllensicht | Reichweite 2 ab 3 Punkten Macht, 3 ab 8, 4 ab 15. Jede Tiefe nach der ersten kostet eine Stufe. | Die erste Stufe erreicht fast jeder, die dritte nur ein Held, der auf Macht setzt. |
| Obergrenze | 10 Gegner beim Betreten, 14 mit Verstärkung. Stufe 2 zählt 2 Punkte Stärke, Stufe 3 zählt 4, je Stufe 20 % größer. | Hält Räume übersichtlich und die Bildrate stabil |
| Hinweise | höchstens 3 offen | Hinweise bleiben besonders. |

**Überschlag, grob geschätzt:** Ein mittlerer Held kommt in der ersten Welt bis Stockwerk 2 oder 3 und erreicht Tiefe 3 etwa ab Account-Stufe 4.

## Zahlenmodell

Vorerst nachrangig, weil sich am Konzept noch viel ändert. Später braucht es zwei Umbauten: Stockwerk und Fokus statt einer gewählten Tiefe und eine Folge von Welten, in der die Account-Erfahrung einer Welt die Stufe der nächsten hebt.

## Reihenfolge

Grob und erst, wenn das Konzept steht:
1. Sicht auf die Nachbarräume mit zufälliger Schwierigkeit, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Stockwerke mit Abstieg, Wächter, Eingang, Pforte, Fokus, Rückweg, Überfällen, neuer Besetzung, Ansicht und Spielstand.
3. Obergrenze und Gegnerstufen.
4. Zweite Wirkung der Attribute und Höllensicht.
5. Hinweise aus Befreiten.

Der Fortschritt über Welten braucht die Account-Stufe (Teil 4e, Punkt 3). Die Hölle selbst hängt nicht mehr an ihr.

## Nicht enthalten

- Balance, Zielkurve der Fähigkeiten und das Zahlenmodell.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Rekorde am Ende einer Welt, das Angebot zum Aufgeben und die Account-Erfahrung, sie gehören zur Account-Stufe (Teil 4e).
- Räume mit eigenen Aufgaben, sie bleiben Teil 4c und folgen später.
- Weitere Einstiege, das Lauschen am Thron als Quelle der Aufklärung und der Fürst in Tiefe 3.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Er wägt in jedem Stockwerk ab, ob er absteigt oder Funde abseits des Wegs holt, und merkt dabei den Fokus.
- Er wählt zwischen Eingang und Pforte bewusst.
- Der Wächter am Abstieg fühlt sich wie ein Kampf an, auf den er sich vorbereitet.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier oder einer Legende.
- Wie tief er kommt, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hohem Fokus bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Sackgasse:** Der Fokus sinkt nicht. Ist das nächste Stockwerk zu schwer und das jetzige zu heiß, ist die Hölle für den Rest der Welt zu. Dann bleibt nur die Verteidigung, vielleicht noch lange. Das ist ein klares Zeichen „weiter kommst du in dieser Welt nicht“. Zieht es sich, helfen zwei Hebel: Der Fokus sinkt langsam, während der Held an der Front ist, oder das Spiel bietet das Aufgeben auch an, sobald die Hölle zu ist.
- **Abstieg als Neustart:** Ein neues Stockwerk beginnt ohne Fokus. Ist der Schritt zum nächsten Stockwerk kleiner als der aufgelaufene Fokus, lohnt der Abstieg schon deshalb. Beides muss zusammen abgestimmt werden.
- **Wenig Erfahrung in frühen Welten:** Das Spielkonzept lässt Überlebenstage nur mit abnehmendem Ertrag zählen, damit Einigeln nicht lohnt (Abschnitt 7, Vorschlag). In den ersten Welten bleibt aber nur die Verteidigung. Dann brächten gerade sie kaum Fortschritt (Frage 3).
- **Einbahnstraße:** Ohne Weg nach oben gibt es kein leichteres Stockwerk als Rückzug. Das ist gewollt hart. Dagegen stehen das Schild am Abstieg, der Eingang als Einstieg und der Zufall, der leichte Räume bringt.
- **Spirale nach Toden:** Wer stirbt, verliert Tage, in denen die Front stärker wird, und ein Abstieg zählt trotzdem. Das ist gewollt hart.
- **Ohne Account-Stufe kein Fortschritt:** Bis es sie gibt, ist jede Welt gleich, und der Held kommt immer gleich tief.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen, bekanntem Abstieg und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, Verstärkung, Überfälle, neue Besetzungen und jedes neue Stockwerk.
- **Mehr Funde stärken die Front:** Offiziere, Legenden und Befreite verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Umfang:** Stockwerke, Wächter, Pforte, Fokus, Rückweg, Überfälle, Besetzung, eine verschiebbare Karte und der Spielstand bleiben der größte Brocken. Kleiner wird er dadurch, dass nur ein Stockwerk gespeichert wird und die Verstärkung aus T48 schon besteht.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Gilt die Uhr der Front nicht mehr für die Hölle?** Vorschlag: ja. Der Fokus ersetzt sie. Die Hölle wird dann nur schwerer, wenn der Held tiefer geht oder bleibt. Eine zweite Uhr neben der Front entfällt, und die Hölle ist leichter zu verstehen.
2. **Bleibt die Beute am Todesort liegen?** Vorschlag: ja, als Kern des Soulslikes. Stirbt der Held, liegt seine Beute im Raum, in dem er fiel. Holt er sie im nächsten Einsatz, gehört sie ihm wieder. Stirbt er vorher erneut, ist sie verloren. Zurückgestellt war das nur, weil bleibende Orte fehlten. Die bleibende Hölle schafft sie.
3. **Wie zählt die Dauer einer Welt für die Account-Erfahrung?** Vorschlag: Jede Welt bringt Erfahrung für ihre Dauer, ein neuer Rekord an Tagen oder Tiefe bringt einen Zuschlag. So bringen auch die ersten Welten Fortschritt, und dieselbe Welt noch einmal zu spielen lohnt weniger als eine bessere. Das gehört zu Teil 4e.
