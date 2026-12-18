# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Findungsphase des Projekts. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind einfache Platzhalter, Abstimmung, Zielkurve und Zahlenmodell folgen deutlich später. Tickets entstehen erst, wenn das Konzept steht. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 2, 4, 5, 6, 7 und 10.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wägt ab, ob er schnell absteigt oder ein Stockwerk länger ausräumt. Die Hölle bleibt über eine Welt bestehen, führt Stockwerk für Stockwerk nach unten bis zum Fürsten und wird schwerer, je tiefer der Held kommt und je länger er an einem Tag bleibt. Die Tiefe regelt sich über den Ertrag. Wie tief er kommt und wie sehr er den Fürsten schwächt, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. Dezember 2026**
- Die Welt ist ein Roguelike: Wer sie verliert, beginnt neu, durch die Account-Stufe stärker. Die Welt zu besiegen ist fast unmöglich, frühestens nach mehreren Dutzend Welten. Es geht vor allem darum, mit jeder Welt weiterzukommen und länger durchzuhalten.
- Die Hölle ist eher ein Soulslike: Ein Tod kostet, aber der Fortschritt im Stockwerk bleibt.
- Das Spiel ist sehr schwer. Entscheidungen dürfen schwer wiegen, bis zur verlorenen Welt. Der Spieler lernt mit jeder Welt, welche Taktik trägt.
- In den ersten Welten bleibt nur die Verteidigung: Eigene Truppen machen kaum einen Unterschied, zum Angriff ist die Kirche zu schwach, und Verteidiger haben einen starken Bonus. Die Verteidigung der Kirche hält aber viel aus, deshalb dauern auch die ersten Welten einige Tage. Fortschritt zeigt sich dort vor allem in der Dauer.
- Am Ende jeder Welt zeigt das Spiel ihre Rekorde, etwa das tiefste Stockwerk, und die gewonnene Account-Erfahrung. Zeigt die Prognose, dass der Thron fällt, bietet das Spiel das Aufgeben an.
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe.
- Die Hölle bleibt je Welt bestehen. Sie wird nicht beim Start der Welt berechnet.
- Die Hölle hat Stockwerke, breiter als tief, etwa 12 × 8 Räume. Der Held kämpft sich von Süden nach Norden durch. Der Abstieg liegt am anderen Ende, die Karte zeigt ihn. Ein schneller Durchgang ist möglich.
- Die zentrale Abwägung im Stockwerk: schnell absteigen oder länger bleiben. Wer zu lange bleibt, bringt zu langsam Ressourcen und Gefangene nach oben, und die Front fällt. Wer zu schnell absteigt, lässt liegen, was der Front Vorteile bringt. Jeder Abstieg verlangt so eine kritische Entscheidung.
- Jedes Stockwerk ist deutlich schwerer als das darüber: Mit derselben Stärke schafft der Held dort deutlich weniger Räume.
- Die Tiefe kostet nichts extra, also keinen Eintritt und keine zusätzlichen Tage. Ein Einsatz in der Hölle kostet in jeder Tiefe einen Tag.
- Die Tiefe regelt sich über den Ertrag. Wer zu lange in einem Stockwerk bleibt, holt zu wenig heraus. Wer zu früh absteigt, schafft gegen zu starke Gegner zu wenige Räume und holt weniger heraus, als wenn er geblieben wäre.
- Gegner, Energie und Gegenstände wachsen mit demselben Faktor je Stockwerk.
- Was der Front hilft, wächst nur leicht je Stockwerk: Erz, Gefangene und Verstärkung wie Offiziere und Legenden.
- Funde gibt es je Stockwerk nur einmal. Wer zu lange bleibt, befreit keine neuen Gefangenen und findet keine neuen Legenden, und der Oberwelt fehlt Verstärkung.
- Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste. Wer schwächer spielt, räumt mehr, wer gut spielt, steigt früher ab.
- Die Stärke des Helden soll stark steigen, damit er auch mehr Einfluss auf die Welt der Menschen bekommen kann.
- Den Wächter am Abstieg muss der Held besiegen, durchlaufen lässt er sich nicht.
- Der Fürst wartet in der letzten Tiefe. Sie hat sonst Räume wie alle anderen, die Hölle hat also ein Ende. Das fertige Spiel hat deutlich mehr als drei Tiefen, und den Fürsten zu erreichen ist fast unmöglich.
- Je länger der Held an einem Tag in der Hölle ist, gemessen an der Zeit im Einsatz, desto mehr Dämonen kommen zusätzlich durch Portale: Die Dämonen bemerken ihn und richten ihren Fokus auf das Gebiet. Mit dem neuen Tag beginnt der Fokus bei null, ebenso mit jedem Abstieg. Ein Minimum, das mit jedem Tag im Stockwerk steigt, bleibt als Hebel in Reserve.
- Die Front rechnet nur mit Tageswechseln, die Zeit im Einsatz zählt für sie nicht. Die Uhr der Front macht die Hölle nicht schwerer.
- Zurück nach oben führt kein Weg. Ein Abstieg zählt sofort, auch wenn der Held danach stirbt.
- Der Held steigt am Eingang seines Stockwerks ein oder an der Pforte, dem Raum, in dem ihm zuletzt die Rückkehr gelang. Die Pforte öffnet sich nur mit einer gelungenen Rückkehr. Ein Tod öffnet keine, sonst fände der Held beim Einstieg seine Beute direkt wieder. Die Pforte darf mitten in schweren Räumen liegen, denn der Eingang bleibt. Mit dem Abstieg schließt sie sich. „Portal“ bleibt das Wort für die Portale der Dämonen.
- Der Held darf in Räume zurück, in denen er schon war. Dort drohen Überraschungsangriffe.
- Geräumte Räume besetzt die Hölle nach einiger Zeit neu. Sie bringen dann die gewöhnliche Beute, also Energie.
- Wie schwer ein Raum ist, hängt nicht an seiner Lage, sondern ist zufällig.
- Ein Tor öffnet sich auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute.
- In jedem Stockwerk lassen sich Siegel zerstören, so der Arbeitsname. Jedes schwächt den Fürsten im Endkampf und bremst schon vorher das Budget, aus dem er neue Portale öffnet.
- Auch die übrigen Taten schwächen den Fürsten, statt als Mindestzahl den Weg zu ihm zu sperren. So ist ein Durchrushen möglich, aber nur für einen sehr guten Spieler, der den Fürsten auch als deutlich schwächerer Held besiegt.
- Die Ziele der Front liegen im Stockwerk des Helden: die Anker offener Portale und die Lager des Nachschubs der Dämonen. In der Hölle gibt es nur noch eine Art Einsatz, der Held wählt sein Ziel auf der Karte.
- Anker ziehen beim Abstieg nicht mit. Wer zu früh absteigt, lässt offene Portale zurück und hat dadurch Nachteile in der Oberwelt. Das lässt sich nicht rückgängig machen. Gutes Spiel gleicht es zum Teil aus: Wer besser spielt, räumt ein Stockwerk in weniger Tagen, und die Aufklärung führt zu den wichtigen Räumen.
- Stirbt der Held, bleibt der Teil der Beute, den der Tod kostet, im Raum seines Todes liegen. Holt er ihn zurück, zählt er erst mit einer gelungenen Rückkehr. Stirbt der Held, bevor er ihn aufgehoben hat, ist er verloren.
- Die freie Wahl der Tiefe entfällt. Abschnitt 4 des Spielkonzepts darf sich dafür ändern.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Die Platzhalter sollen sinnvoll und einfach sein. Balance, Zielkurve und Zahlenmodell kommen deutlich später. Zu klären ist dann vor allem, wie viel stärker jedes Stockwerk ist und wie viel mehr es bringt.

**Vorschläge des Inhabers**
- In tieferen Tiefen kann der Held seltener in die Hölle, dazwischen endet der Tag ohne Abstieg (Frage 1).
- Ob ein Tod zusätzlich Tage kosten soll, ist offen: Er kostet schon die Hälfte der getragenen Beute und Gefangenen. In einem Soulslike stirbt man oft und holt seine Sachen am Todesort zurück (Frage 2).
- Die Account-Stufe macht den Helden zu Beginn einer Welt nur wenig stärker. Vor allem sammelt er einen Anteil mehr Energie (Frage 3).
- Die Account-Erfahrung hängt an der Energie, die der Held sammelt, vielleicht zusammen mit den überlebten Tagen und den Geretteten (Frage 3).
- Zurückgelassene Portale oder ihre Anker ließen sich vielleicht von der Menschenwelt aus zerstören (Paket 10).

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Richtwerte, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon und bringt 0,125 Energie. Erz wächst ebenfalls mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Tore versperren die Ausgänge eines Raums, bis er geräumt ist.
- Dazu kommt Verstärkung (T48): Die Aufmerksamkeit der Hölle beginnt jeden Einsatz bei null und steigt jede Minute um 1. Solange in einem Raum gekämpft wird, erscheinen alle 15 Sekunden Gegner mit der Stärke der Aufmerksamkeit. Sie bringen keine Beute.
- Ein Einsatz kostet seine Tage am Stück, in Tiefe 2 und 3 mehrere. Die Front rechnet diese Tage nach dem Einsatz einzeln.
- Im Zahlenmodell kostet die erste Heldenstufe 2,3 Energie, jede weitere 0,4 mehr. Jede bringt zwei feste Punkte für die Werte (Teil 4a).
- Das Spiel bietet bisher nur Einsätze um Energie in Tiefe 1 und die Verteidigung an. Das Zahlenmodell kennt in der Hölle dazu „Nachschub stören“ in jeder Tiefe, „Portal schließen“ in Tiefe 2 und den Kampf gegen den Fürsten. Dort wählt der Held vor jedem Einsatz die Tiefe, ab Tiefe 2 kostet ein Einsatz Energie, 3 in Tiefe 2 und 8 in Tiefe 3, und bringt mehr Beute. Der Held beginnt mit 10 Energie.
- Den Fürsten greift der Held im Zahlenmodell erst an, wenn er eine Mindestzahl an Taten hat, nämlich 9: geschlossene Portale, Tiefe 3 erreicht, Artefakte aus Tiefe 3. Der Fürst wartet in Tiefe 3. Neue Portale kosten den Fürsten ein Budget, das langsam nachwächst.
- Das Rückkehr-Ritual ist der einzige Heimweg. Es dauert umso länger, je mehr Beute der Held trägt.
- Wer stirbt, verliert im Zahlenmodell die Hälfte der getragenen Beute und Gefangenen und ein Fünftel seiner eigenen Energie. Dazu regeneriert er je nach Tiefe einen bis drei Tage. Beute, die am Todesort liegen bleibt, war bis nach Version 1 zurückgestellt, weil bleibende Orte fehlten (Spielkonzept, Abschnitt 2).
- Eine Welt hat im Modell etwa 11 Einsätze in der Hölle mit je 6 bis 7 Räumen. Im Spiel dauert die erste Welt zwei bis vier Stunden, spätere bis sechs.
- Offizier, Legende und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Alle Gruppen sind gleich groß.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Legende, Siegel, Ziel der Front und Gegenstand mit Platz und Seltenheit.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch, gemessen am Mittel des Stockwerks. Die Mischung der Gegner bleibt verborgen.
- Weil die Schwierigkeit zufällig ist (Paket 3), sagt die Gefahr viel. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Stockwerke, Abstieg und Pforte

- **Stockwerke:** Die Hölle ist ein Stapel von Stockwerken. Die Höllentiefen sind Abschnitte des Stapels, jede mit eigenem Licht, Nebel und später eigenen Gegnern. Im letzten Stockwerk der letzten Tiefe wartet der Fürst (Paket 9).
- **Form:** Der Eingang liegt am Südrand, der Abstieg am Nordrand. Die Karte zeigt den Abstieg von Anfang an. Der direkte Weg ist kurz, die Räume links und rechts davon sind das, was ein längerer Aufenthalt bringt.
- **Abstieg:** Ihn bewacht ein Elitegegner, zuerst der große Feuerdämon aus T79. Den Wächter muss der Held besiegen, durchlaufen lässt sich dieser Raum nicht. So schließt jedes Stockwerk mit einem Kampf, auf den der Held sich vorbereitet und in dem Können zählt. Das Schild am Abstieg zeigt, wie viel stärker das nächste Stockwerk ist und was zurückbleibt: offene Anker, Siegel, Offiziere und Legenden. Der Abstieg ist endgültig und zählt sofort, auch wenn der Held danach stirbt. Die Aufmerksamkeit beginnt danach bei null. Das Stockwerk darüber ist verschlossen, mit allem, was darin liegt.
- **Einstieg:** Vor jedem Einsatz wählt der Held den Eingang oder die Pforte. Gelingt das Rückkehr-Ritual, wird sein Raum die neue Pforte. Ein Tod öffnet keine Pforte, schließt die alte aber auch nicht: Wie in einem Soulslike setzt der Held an der letzten Pforte wieder an. Der Raum der Pforte bleibt frei von Gegnern.
- **Tage:** Ein Einsatz in der Hölle kostet in jeder Tiefe einen Tag, wie die Verteidigung, und keine Energie. Die Tiefe regelt sich über den Ertrag (Paket 3).
- **Ruhetage:** Vorschlag (Frage 1): Je tiefer der Held war, desto länger ruht der Thron, bevor er ihn wieder hinunterschickt. Nach einem Einsatz in Tiefe 2 folgt ein Ruhetag, ab Tiefe 3 folgen zwei, auch nach einem Tod. Es zählt die Tiefe, in der der Einsatz endet. An Ruhetagen verteidigt der Held, oder der Spieler beendet den Tag. So kostet die Tiefe Zeit statt Energie, und anders als bei einem Einsatz über mehrere Tage gehören die Tage dazwischen der Front.
- **Zurück:** Der Held darf in Räume zurück, in denen er schon war. Geräumte Räume durchquert er schnell. In jedem kann aber ein Überfall warten, umso eher, je höher die Aufmerksamkeit.
- **Durchlaufen:** Ein Tor öffnet sich auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute. Wer zurückkommt, trifft dort wieder auf seine Gegner.
- **Neu besetzt:** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu. Der Weg vom Eingang schließt sich so wieder, das macht die Pforte wertvoll. Neu besetzte Räume bringen nur Energie, keine neuen Funde. Damit sinkt der Ertrag eines Stockwerks schon, je länger der Held bleibt. Ein weiterer Abschlag bleibt in Reserve: Jede neue Besetzung bringt nur noch die halbe Energie der vorigen.
- **Schnell oder gründlich:** Wer bleibt, holt Funde, Siegel und Ziele der Front abseits des Wegs und wird stärker, während die Front Tag für Tag stärker wird. Wer absteigt, trifft auf ein deutlich schwereres Stockwerk und lässt zurück, was er nicht geholt hat.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Endet das Spiel mitten im Einsatz, zählt das wie bisher als Tod ohne getragene Beute (Spielkonzept, Abschnitt 7). Die Räume bleiben dann wie vor dem Einsatz, und liegengebliebene Beute ist verloren. So ist Beenden auch hier kein Ausweg.
- **Tod:** Was der Tod an Gefangenen, Offizier oder Legende kostet, liegt wieder in Ketten in seinem Raum, der Raum wird neu bewacht. Von der übrigen Beute bleibt der Teil, den der Tod kostet, im Raum des Todes liegen, die Karte zeigt ihn. Liegengebliebene Beute gibt es immer nur vom letzten Tod. Vorschlag (Frage 2): Mehr kostet der Tod nicht, weder eigene Energie am Thron noch Tage zur Regeneration. Danach gelten die Ruhetage wie nach jedem Einsatz. Wie in einem Soulslike verliert der Held, was er trägt, und holt es zurück.

### Paket 3: Schwierigkeit, Ertrag und Maßstab

- **Stärke eines Raums** = Grundstärke seines Stockwerks × Zufallsfaktor des Raums. Dazu kommt Verstärkung aus der Aufmerksamkeit.
- **Stockwerk:** Jedes Stockwerk ist deutlich schwerer als das darüber, mit derselben Stärke schafft der Held dort deutlich weniger Räume. Innerhalb eines Stockwerks spielt die Lage keine Rolle.
- **Zufallsfaktor:** Er folgt aus Seed, Stockwerk und Platz. Räume mit wichtigem Fund würfeln höher.
- **Aufmerksamkeit:** Sie ist der Fokus der Dämonen und heißt im Spiel schon so (T48). Sie wächst mit der Zeit im Einsatz und bringt Verstärkung durch Portale, ohne Beute. Mit jedem neuen Tag, also jedem Einsatz, und mit jedem Abstieg beginnt sie bei null. Ein Minimum, das mit jedem Tag im Stockwerk steigt, bleibt als Hebel in Reserve. Vorschlag: Die Verstärkung der Dämonen wächst mit dem Stockwerk wie die Räume. Sonst wäre der Fokus in tiefen Stockwerken kaum zu spüren, denn dort sind schon die Räume ein Vielfaches stärker.
- **Front:** Sie rechnet nur mit Tageswechseln. Die Uhr der Front macht die Hölle nicht schwerer.
- **Sichtbar:** Der Bildschirm zeigt die Aufmerksamkeit im Einsatz.
- **Ertrag regelt die Tiefe:** Energie und Gegenstände wachsen mit der Stärke der Räume. Ein Held auf Augenhöhe holt deshalb aus jedem Stockwerk etwa gleich viel Energie: tiefer weniger Räume, die je mehr bringen. Der Abstieg lohnt sich, sobald er das nächste Stockwerk sicher räumt: Dann bringt dort jeder Raum mehr, ohne viel länger zu dauern, denn Wege, Tore und Ritual kosten in jedem Stockwerk gleich viel Zeit. Dazu sind die Funde neu und die Gegenstände besser. Wer zu früh absteigt, schafft zu wenige Räume oder stirbt. Wer zu lange bleibt, findet nur noch Energie in neu besetzten Räumen, denn Funde gibt es je Stockwerk nur einmal. Ihm fehlen neue Gefangene und Legenden als Verstärkung für die Oberwelt, während die Front Tag für Tag stärker wird.
- **Gegenstände ziehen nach unten:** Ihre Güte hängt am Stockwerk. Aus einem Stockwerk holt der Held die Stärke für das nächste, aus einem flacheren nicht mehr. Das ist der stärkste Zug nach unten.
- **Ein Maßstab für die Hölle:** Gegner, Energie und die Werte der Gegenstände wachsen mit demselben Faktor je Stockwerk. Was den Helden stärker macht, muss mit diesem Faktor Schritt halten, auch die Stufen. Dann spielt sich jedes Stockwerk gleich, nur mit größeren Zahlen, und die Balance hängt an wenigen Verhältnissen statt an Werten für jedes Stockwerk (Richtwerte unten).
- **Was der Front hilft, wächst nur leicht:** Erz und die Größe der Gefangenengruppen wachsen je Stockwerk nur leicht, nicht mit dem Faktor, ebenso alles andere, was der Front hilft, etwa die Stärke befreiter Offiziere und Legenden. Gefangene richten sich weiter nach dem Vorrat der Welt. Vorschlag: Jede Tat hat eine feste Wirkung, etwa ein geschlossenes Portal, ein zerstörtes Lager oder ein Siegel. Ein stärkerer Held gewinnt Einfluss auf die Welt der Menschen, weil er mehr und schwerere Taten am Tag schafft, nicht weil jede Tat mehr bewirkt. An der Front begrenzt die Zeit: Er verteidigt einen Abschnitt am Tag, wie stark er auch ist.
- **Fortschritt über Welten:** Der Held beginnt mit der Account-Stufe stärker, so kommt er mit jeder Welt tiefer. Vorschlag des Inhabers (Frage 3): Die Account-Stufe macht ihn zu Beginn nur wenig stärker, vor allem sammelt er je Stufe einen Anteil mehr Energie. Ein Anteil wirkt in jedem Stockwerk gleich und passt so zum Maßstab. Andere Boni der Account-Stufe wirken ebenfalls als Anteil, nicht als feste Werte, sonst verlieren sie mit jedem Stockwerk an Wert.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Hölle wird nicht beim Start der Welt berechnet. Weil kein Weg nach oben führt, zählt nur das Stockwerk, in dem der Held steht. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe, Siegel, Abstieg | aus Weltseed, Stockwerk und Platz, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten, Ziele der Front | von der Welt bei Ereignissen platziert | ja |
| Zustand | Pforte, betreten, geräumt seit, gesehen, Hinweis, Siegel zerstört, Beute des letzten Todes | durch den Helden und die Zeit | ja |

- Gespeichert werden die Nummer des Stockwerks, der Zustand seiner Räume und die Gefangenen, Offiziere und Legenden, die schon in den Stockwerken darunter warten. Der Spielstand bleibt klein.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Vorschlag (Frage 4): Was neu in Ketten kommt, landet unter dem Helden. Verschleppte aus der Front kommen als neue Gruppen ins nächste Stockwerk, neue Offiziere und Legenden in eines der beiden nächsten, bevorzugt abseits des direkten Wegs. So bringt Bleiben keine neuen Gefangenen, und die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ zieht den Helden nach unten. Bedrohungen wie neue Anker kommen dagegen ins Stockwerk des Helden (Paket 10).
- Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.

### Paket 5: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Legende, Offizier, viele Gefangene, Siegel und guten Gegenstand. Den Abstieg und die Ziele der Front kennt der Held ohnehin.
- Ihre Reichweite in Räumen steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Jede Höllentiefe nach der ersten kostet eine Stufe.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach, ist stärker und größer und wahlweise anders gefärbt. Neues Verhalten hat sie nicht. Dieselbe Regel gilt für Verstärkung, Überfälle und die Wellen des Rituals.
- Jede Stufe ist aus der Spielkamera zu unterscheiden.
- Mit jedem Stockwerk sieht der Spieler höhere Stufen. Daran merkt er, dass die Hölle stärker wird.
- Neue Gegnerarten je Tiefe und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e.

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund oder Siegel, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf eine Legende, falls eine in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Hinweise zeigen ins Stockwerk des Helden. Ein Hinweis auf eine Legende in einem tieferen Stockwerk erscheint erst nach dem Abstieg auf der Karte, wird aber vorher angekündigt.
- Ein Hinweis bleibt, bis der Raum geräumt ist.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

### Paket 8: Ansicht der Höllenkarte

- **Am Thron:** das Stockwerk des Helden mit Eingang, Pforte, Abstieg, Hinweisen, gesehenen Funden, Zielen der Front, der Beute des letzten Todes und der Zahl der Siegel, offen und zerstört. Dort wählt der Held seinen Einstieg.
- **Im Einsatz:** dieselbe Karte mit dem Raum des Helden. Hier wählt er auch das Ziel, wenn er durch bekannte Räume zurückgeht.
- Ein Stockwerk passt nicht ganz auf den Bildschirm. Die Karte lässt sich verschieben und zeigt die Umgebung des Helden größer.

### Paket 9: Siegel und Fürst

„Siegel“ ist ein Arbeitsname.

- **Lage:** In jedem Stockwerk liegen einige Siegel, bevorzugt abseits des direkten Wegs. Die Karte zeigt, wie viele es gibt. Wo sie liegen, zeigen Sicht, Höllensicht und Hinweise.
- **Zerstören:** Ein Siegel steht in einem bewachten Raum. Es zu zerstören löst Alarm aus: Die Aufmerksamkeit steigt sprunghaft. So setzen Siegel die Aufgabe „Infrastruktur zerstören“ aus der Story um (Spielkonzept, Abschnitt 4). Anders als ein Artefakt muss der Held nichts heimtragen: Ein zerstörtes Siegel zählt sofort, auch wenn er danach stirbt.
- **Wirkung im Endkampf:** Jedes zerstörte Siegel schwächt den Fürsten.
- **Wirkung vorher:** Jedes zerstörte Siegel bremst das Budget des Fürsten für neue Portale. So helfen Siegel schon in den vielen Welten, in denen der Held den Fürsten nie erreicht.
- **Verpasst:** Mit dem Abstieg sind die Siegel des Stockwerks darüber verloren.
- **Taten:** Auch die übrigen Taten schwächen den Fürsten, etwa geschlossene Portale und geborgene Artefakte. Die Mindestzahl an Taten entfällt.
- **Fürst:** Er wartet im letzten Stockwerk der letzten Tiefe, das sonst Räume hat wie jedes andere. Vorschlag: Sein Raum liegt dort, wo in anderen Stockwerken der Abstieg liegt. Der Held greift ihn an, so oft er will, ein verlorener Kampf zählt wie ein Tod. Festfahren kann er sich nicht, denn das Stockwerk bleibt begehbar.
- **Durchrushen:** Wer die Siegel auslässt, spart Tage und trifft auf einen Fürsten fast in voller Stärke. Unterwegs kann er Räume durchlaufen, statt sie zu räumen. Die Wächter am Abstieg und den Fürsten muss er besiegen. So zählt Können auf dem Weg und in jedem Kampf, auf den es ankommt.

### Paket 10: Ziele der Front im Stockwerk

- Die Anker offener Portale und die Lager des Nachschubs der Dämonen liegen als Ziele im Stockwerk, in dem der Held steht, wenn sie entstehen. Die Karte zeigt sie von Anfang an, denn die Lage an der Front ist bekannt.
- Zerstört der Held einen Anker, schließt sich sein Portal. Zerstört er ein Lager, schwächt das den Aufmarsch seines Abschnitts. Beides löst Alarm aus wie ein Siegel.
- Öffnet der Fürst ein neues Portal, erscheint sein Anker im Stockwerk des Helden. Mit dem Abstieg bleiben offene Anker zurück, ihre Portale bleiben offen. Wer zu früh absteigt, hat dadurch Nachteile in der Oberwelt, und das lässt sich nicht rückgängig machen. Das Schild am Abstieg zeigt die offenen Anker.
- Vorschlag: Ein Lager besteht nur, solange sein Aufmarsch besteht. Es entsteht im Stockwerk des Helden und verschwindet mit dem Aufmarsch, auch wenn der Held inzwischen abgestiegen ist. Ein zurückgelassenes Lager kostet also nur den laufenden Aufmarsch, ein zurückgelassenes Portal bleibt bis zum Ende der Welt offen.
- Vorschlag des Inhabers: Zurückgelassene Portale ließen sich vielleicht von der Menschenwelt aus zerstören. Vorschlag dazu: nur durch einen Angriff starker Truppen, der in den ersten Welten kaum gelingt, weil ein Angriff dort praktisch keine Chance hat. So bleibt der Abstieg dort endgültig, spätere Welten bekommen einen zweiten Weg, und der Strategie-Teil bekommt ein Ziel jenseits der Verteidigung. Das ändert den Vorschlag, dass sich ein Portal von außen nicht schließen lässt (Spielkonzept, Abschnitt 4).
- Artefakte liegen als Fund in Räumen und zählen erst, wenn der Held sie heimbringt.
- Damit liegen alle Aufgaben aus der Story im Stockwerk: Infrastruktur zerstören (Siegel), Nachschub stören (Lager), Dämonen ausschalten (Wächter), Artefakte bergen und Energie gewinnen. In der Hölle gibt es nur noch eine Art Einsatz, und der Held wählt sein Ziel auf der Karte. Das ersetzt die Kette mit Zeitlimit, die das Spielkonzept für das Schließen eines Portals vorgeschlagen hatte (Abschnitt 4).

## Platzhalter

Einfache Startwerte, die nur die Größenordnung treffen sollen.

| Wert | Platzhalter | Grund |
|---|---|---|
| Größe eines Stockwerks | 12 Räume breit, 8 tief. Der Eingang liegt mitten am Südrand, der Abstieg in einem zufälligen Raum am Nordrand. | Der direkte Weg sind 7 bis 13 Räume, also ein bis zwei Einsätze. Wer bleibt, hat 96 Räume. |
| Tiefen und Stockwerke | vorerst 3 Tiefen mit je 2 Stockwerken: Tiefe 1 hat die Stockwerke 1 und 2, Tiefe 2 die Stockwerke 3 und 4, Tiefe 3 die Stockwerke 5 und 6. In Stockwerk 6 wartet der Fürst. | Das fertige Spiel hat deutlich mehr Tiefen. |
| Grundstärke | Stockwerk 1 im Mittel 6, jedes weitere × 1,5 | Stockwerk 1 entspricht den ersten drei Reihen von heute. Stockwerk 3 liegt bei 13 bis 14, Stockwerk 6 bei 46. |
| Ertrag | Energie und Werte der Gegenstände × 1,5 je Stockwerk, wie die Grundstärke | ein Maßstab |
| Was der Front hilft | Erz, Größe der Gefangenengruppen und Stärke befreiter Offiziere und Legenden: in Stockwerk 1 wie heute, jedes weitere Stockwerk 10 % mehr | leicht steigend. Stockwerk 6 bringt etwa 1,6-mal so viel wie Stockwerk 1, mit × 1,5 wären es fast 8-mal. |
| Zufallsfaktor | 0,5 bis 1,5. Räume mit wichtigem Fund, Siegel oder Ziel der Front 1,0 bis 1,5 | Leichte Räume gibt es in jedem Stockwerk, wichtige Ziele kosten etwas. |
| Gefahr | gering unter 0,8 des Mittels, hoch über 1,2 | Drei klare Stufen |
| Aufmerksamkeit | wie heute: +1 je Minute im Einsatz, Verstärkung alle 15 Sekunden im Kampf. Null mit jedem Einsatz und jedem Abstieg. Ihre Stärke wächst wie die Räume um × 1,5 je Stockwerk. | besteht schon (T48) und wirkt so in jedem Stockwerk gleich |
| Tage je Einsatz | 1, in jeder Tiefe | Tag und Einsatz fallen zusammen, wie beim Fokus. |
| Ruhetage | nach einem Einsatz in Tiefe 1 keiner, in Tiefe 2 einer, ab Tiefe 3 zwei, auch nach einem Tod (Frage 1) | Die erste Welt spielt meist in Tiefe 1. Mehr als zwei gibt es auch bei vielen Tiefen nicht, sonst käme der Held kaum noch hinunter. |
| Neu besetzt | nach 8 Spieltagen, danach nur Energie | In Tiefe 1 etwa so lange, wie ein halbes Stockwerk dauert. Tiefer räumt der Held bis dahin weniger, die Pforte wird wichtiger. |
| Überfall | 15 % je Raum, den der Held erneut betritt, mehr mit der Aufmerksamkeit. Ein Überfall ist eine Gruppe, halb so stark wie ein mittlerer Raum des Stockwerks, dazu die Aufmerksamkeit. | Zurückgehen ist möglich, aber nicht sicher. |
| Durchlaufen | Das Tor öffnet sich nach 30 Sekunden im Raum, nicht am Abstieg. | Gegen Verstärkung so lange zu überleben verlangt Können. |
| Siegel | 2 je Stockwerk, also 12 bis zum Fürsten. Jedes senkt Leben und Schaden des Fürsten um 5 % und den Zuwachs seines Budgets um 5 %. Zerstören hebt die Aufmerksamkeit um 5. | Alle zwölf senken beides um 60 %. Wer in den ersten Welten bis Stockwerk 2 oder 3 kommt und unterwegs alle Siegel zerstört, bremst neue Portale um 20 bis 30 %. |
| Ziele der Front | ein Anker je offenem Portal, ein Lager je Abschnitt mit starkem Aufmarsch. Zerstören hebt die Aufmerksamkeit um 5. | Ein Ziel kostet etwa so viel wie ein Siegel. |
| Gefangene | in jedem vierten Raum wie heute. In Stockwerk 1 sind drei von vier Gruppen klein (8 % des Vorrats), jede vierte ist groß (24 %). | Das Mittel bleibt dort bei 12 %. |
| Gegenstand | in 8 % der Räume | etwa so viele je Welt wie heute |
| Höllensicht | Reichweite 2 ab 3 Punkten Macht, 3 ab 8, 4 ab 15. Jede Tiefe nach der ersten kostet eine Stufe. | Die erste Stufe erreicht fast jeder, die dritte nur ein Held, der auf Macht setzt. |
| Obergrenze | 10 Gegner beim Betreten, 14 mit Verstärkung. Stufe 2 zählt 2 Punkte Stärke, Stufe 3 zählt 4, je Stufe 20 % größer. | Hält Räume übersichtlich und die Bildrate stabil |
| Hinweise | höchstens 3 offen | Hinweise bleiben besonders. |
| Account-Stufe | je Stufe 30 % mehr Energie, dazu etwas Startenergie (Frage 3) | Bei etwa einer Stufe je Welt trifft das grob den Richtwert von einem halben Stockwerk je Welt. |

## Balance und Zahlenmodell

Die Werte folgen später. Sie richten sich dann nach drei Richtwerten:
- **Tempo im Stockwerk** (entschieden): Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste, das sind sieben bis acht Einsätze. Wer schwächer spielt, räumt mehr und verliert Tage an der Front. Wer gut spielt, steigt früher ab und ersetzt fehlende Stärke durch Können.
- **Tempo über Welten** (Vorschlag): In der ersten Welt kommt ein mittlerer Held bis Stockwerk 2 oder 3, mit jeder weiteren Welt etwa ein halbes Stockwerk tiefer. Den Zuwachs bringt vor allem der Bonus der Account-Stufe auf die Energie (Frage 3). Hat das fertige Spiel rund 20 Stockwerke, braucht der Weg zum Fürsten so mehrere Dutzend Welten.
- **Länge einer Welt** (Vorschlag): Die erste Welt bleibt bei etwa 20 Einsätzen, also zwei bis vier Stunden (Spielkonzept, Abschnitt 7). Weil ein Einsatz in der Hölle jetzt einen Tag kostet statt bis zu drei, muss die Front dafür in etwa 20 bis 25 Tagen entscheiden statt in 35 bis 40. Spätere Welten dauern länger, weil der Held länger durchhält. Tief unten geht er aber nur jeden zweiten oder dritten Tag hinunter, und ein Tag ohne Einsatz kostet kaum echte Zeit. So bleiben auch sie bei vier bis sechs Stunden (Frage 1).

Mit dem Maßstab (Paket 3) gelten diese Verhältnisse in jedem Stockwerk. Abzustimmen sind dann vor allem der Faktor je Stockwerk, der Ertrag eines Stockwerks im Verhältnis zu diesem Faktor und das Wachstum der Front.

Das Zahlenmodell ist vorerst nachrangig, weil sich am Konzept noch viel ändert. Später braucht es diese Umbauten: das Stockwerk des Helden statt einer gewählten Tiefe, Ziele im Stockwerk statt Arten von Einsätzen, die Schwächung des Fürsten statt einer Mindestzahl an Taten, einen Tag je Einsatz ohne Kosten für Übergänge, Ruhetage statt Regeneration (Fragen 1 und 2), einen Maßstab je Stockwerk und eine Folge von Welten, in der die Account-Stufe einer Welt die nächste beschleunigt. Die Freischaltung „günstigere Übergänge“ entfällt.

## Reihenfolge

Grob und erst, wenn das Konzept steht:
1. Sicht auf die Nachbarräume mit zufälliger Schwierigkeit, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Stockwerke mit Abstieg, Wächter, Eingang, Pforte, einem Tag je Einsatz, Ruhetagen, Rückweg, Durchlaufen, Überfällen, neuer Besetzung, Beute am Todesort, Ansicht und Spielstand.
3. Siegel mit Alarm und Budget des Fürsten.
4. Ziele der Front im Stockwerk.
5. Obergrenze und Gegnerstufen.
6. Zweite Wirkung der Attribute und Höllensicht.
7. Hinweise aus Befreiten.

Die Aufmerksamkeit besteht schon (T48), ihr Wachstum je Stockwerk kommt mit den Stockwerken. Der Raum des Fürsten und seine Schwächung kommen mit dem Endkampf. Der Fortschritt über Welten braucht die Account-Stufe (Teil 4e, Punkt 3), die Hölle selbst hängt nicht an ihr.

## Nicht enthalten

- Werte, Zielkurve der Fähigkeiten und das Zahlenmodell. Hier stehen nur Richtwerte.
- Weitere Tiefen über die ersten drei hinaus.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Rekorde am Ende einer Welt, das Angebot zum Aufgeben und die Account-Erfahrung, sie gehören zur Account-Stufe (Teil 4e).
- Der Endkampf gegen den Fürsten.
- Weitere Räume mit eigenen Aufgaben, weitere Einstiege und das Lauschen am Thron als Quelle der Aufklärung.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Er wägt in jedem Stockwerk ab, ob er absteigt oder Funde, Siegel und Ziele der Front abseits des Wegs holt.
- Er entscheidet bewusst, ob er für offene Anker bleibt oder sie zurücklässt.
- Er spürt, ob er zu früh oder zu spät abgestiegen ist, und macht es in der nächsten Welt anders.
- Er spürt, wie die Aufmerksamkeit im Einsatz steigt, und plant seine Rückkehr danach.
- Er wählt zwischen Eingang und Pforte bewusst.
- Nach einem Tod holt er seine Beute zurück oder verliert sie beim Versuch.
- Der Wächter am Abstieg fühlt sich wie ein Kampf an, auf den er sich vorbereitet.
- Durchlaufen hilft einem guten Spieler mit schwachem Helden, ersetzt aber nicht das Räumen.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier, einer Legende oder einem Siegel.
- Wie tief er kommt, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hoher Aufmerksamkeit bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Zug nach unten:** Ein Held auf Augenhöhe holt aus jedem Stockwerk etwa gleich viel Energie. Wachsen Energie und Gegenstände langsamer als die Stärke der Räume, lohnt kein Abstieg. Wachsen sie deutlich schneller, lohnt jeder sofort. Den Ausschlag sollen bessere Gegenstände und neue Funde geben.
- **Viele Tiefen:** Bei × 1,5 je Stockwerk sind die Räume im 20. Stockwerk über 2000-mal so stark wie im ersten. Das trägt nur mit einem Maßstab, in dem alles, was den Helden stärker macht, im selben Maß wächst. Feste Punkte je Stufe und Preise, die je Stufe um einen festen Betrag steigen, halten damit nicht Schritt.
- **Der Held entscheidet die Front allein:** Wüchse sein Einfluss mit seiner Stärke, entschiede er nach einigen Stockwerken die Front allein, und die Welt wäre doch zu gewinnen. Dagegen stehen Erz und Verstärkung, die nur leicht wachsen, und Taten mit fester Wirkung.
- **Energie als Erfahrung:** Zählt die Energie, wächst die Account-Erfahrung mit dem Maßstab. Eine Welt bis Stockwerk 10 brächte fast 40-mal so viel wie eine bis Stockwerk 1, und der Fortschritt über Welten beschleunigte sich selbst. Die Account-Erfahrung muss deshalb in einem Maß zählen, das nicht mitwächst, etwa erreichte Stockwerke, Tage und Gerettete. Das passt zur Entscheidung, dass sie aus Meilensteinen entsteht (Spielkonzept, Abschnitt 7, Teil 4e). Mit einem Bonus der Account-Stufe auf die Energie nährte er sich sogar selbst: mehr Energie, mehr Erfahrung, mehr Bonus (Frage 3).
- **Längere Welten:** Ein Einsatz in der Hölle kostet nur noch einen Tag statt bis zu drei. Ohne Anpassung spielt der Held in der ersten Welt mehr Einsätze, bis die Front fällt, und sie dauert länger als zwei bis vier Stunden. Die Front muss dafür in weniger Tagen entscheiden. Spätere Welten halten die Ruhetage im Rahmen (Richtwerte, Frage 1).
- **Leere Ruhetage:** Ohne Durchbruch gibt es an einem Ruhetag nichts zu tun. Das kostet kaum echte Zeit, kann sich aber wie Warten anfühlen, gerade wenn der Spieler lieber in die Hölle will (Frage 1).
- **Billiger Tod:** Ohne Tage und eigene Energie kostet ein Tod weniger als heute (Frage 2). Leichtsinn bremsen die Beute am Todesort, die Gefangenen in Ketten, die Pforte, die sich nur mit einer gelungenen Rückkehr öffnet, und tief unten die Ruhetage. Eine Welt trägt dann deutlich mehr als die vier bis sechs Tode aus dem Spielkonzept (Abschnitt 6), wie es zu einem Soulslike passt.
- **Zurückgelassene Portale:** Jedes Portal, dessen Anker der Held zurücklässt, speist die Front bis zum Ende der Welt. Ein früher Abstieg kann so eine Welt entscheiden, gerade wenn der Fürst kurz davor ein Portal geöffnet hat. Das ist gewollt. Dagegen stehen das Schild am Abstieg und vielleicht später der Angriff starker Truppen (Paket 10).
- **Durchlaufen als Normalfall:** Die Zeit, nach der sich ein Tor öffnet, muss länger sein, als ein Held zum Räumen braucht, der den Raum räumen kann. Sonst wird Durchlaufen der übliche Weg, und neu besetzte Räume und die Pforte verlieren ihren Wert.
- **Flucht nach vorn:** Weil der Abstieg die Aufmerksamkeit auf null setzt, lohnt er sich gerade dann, wenn sie hoch ist. Dagegen steht der Wächter am Abstieg, gegen den der Held mit voller Aufmerksamkeit kämpft.
- **Bleiben kostet nur Tage:** Weil die Aufmerksamkeit jeden Tag bei null beginnt und die Tiefe keine Energie kostet, machen nur die Front und die Funde, die es je Stockwerk nur einmal gibt, das Bleiben teuer. Reicht das nicht, kommen die halbe Energie neu besetzter Räume und das Minimum der Aufmerksamkeit aus der Reserve.
- **Rekord mit Ende:** Mit drei Tiefen wächst der Rekord „tiefstes Stockwerk“ nach einigen Welten nicht mehr. Mehr Tiefen schieben das hinaus. Danach zeigen die zerstörten Siegel und der Endkampf den Fortschritt.
- **Einbahnstraße:** Ohne Weg nach oben gibt es keinen Rückzug, und mit dem Abstieg bleibt zurück, was der Held nicht geholt hat. Wer zu früh absteigt, schafft kaum Räume. Das ist gewollt hart. Festfahren kann sich der Held aber kaum: Wer den Wächter besiegt hat, schafft im nächsten Stockwerk mindestens die leichten Räume, und die Sicht zeigt sie. Dazu warnt das Schild am Abstieg.
- **Spirale nach Toden:** Wer oft stirbt, bringt wenig nach oben, während die Front Tag für Tag stärker wird, und ein Abstieg zählt trotzdem. Das ist gewollt hart.
- **Ohne Account-Stufe kein Fortschritt:** Bis es sie gibt, ist jede Welt gleich, und der Held kommt immer gleich tief.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen, bekanntem Abstieg und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, Verstärkung, Überfälle, neue Besetzungen und jedes neue Stockwerk.
- **Mehr Funde stärken die Front:** Offiziere, Legenden, Befreite, Siegel und Ziele der Front verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Umfang:** Stockwerke, Wächter, Pforte, Rückweg, Durchlaufen, Überfälle, Besetzung, Beute am Todesort, Siegel, Ziele der Front, eine verschiebbare Karte und der Spielstand bleiben der größte Brocken. Kleiner wird er dadurch, dass nur ein Stockwerk gespeichert wird, die Aufmerksamkeit schon besteht und die Arten von Einsätzen in der Hölle entfallen.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Folgen auf tiefe Einsätze Ruhetage?** Vorschlag: ja. Nach einem Einsatz in Tiefe 2 folgt ein Ruhetag, ab Tiefe 3 folgen zwei, auch nach einem Tod. An Ruhetagen verteidigt der Held, oder der Tag endet. Die Tiefe kostet so Zeit statt Energie, der Held steht tief unten öfter an der Front, und spätere Welten bleiben in echter Zeit im Rahmen. Ein Einsatz über mehrere Tage, wie bisher im Zahlenmodell, ließe dagegen keine Tage für die Front frei.
2. **Kostet ein Tod nur noch, was der Held trägt?** Vorschlag: ja. Der verlorene Teil der Beute liegt am Todesort, und was der Tod an Gefangenen kostet, liegt wieder in Ketten. Eigene Energie am Thron und Tage zur Regeneration kostet er nicht mehr, danach gelten die Ruhetage. So stirbt der Held wie in einem Soulslike oft und holt seine Sachen zurück.
3. **Beschleunigt die Account-Stufe vor allem die Energie, und bleibt die Account-Erfahrung bei Meilensteinen?** Vorschlag: ja. Je Stufe sammelt der Held etwa 30 % mehr Energie und beginnt mit etwas Startenergie. Ein Anteil passt zum Maßstab. Die Erfahrung entsteht weiter aus Meilensteinen wie dem tiefsten Stockwerk, gehaltenen Tagen und Geretteten, wie im Spielkonzept entschieden. Zählte sie die Energie, nährte der Bonus sich selbst.
4. **Landet, was neu in Ketten kommt, unter dem Helden?** Vorschlag: ja. Verschleppte kommen ins nächste Stockwerk, neue Offiziere und Legenden in eines der beiden nächsten. So bringt Bleiben keine neuen Gefangenen, wie vom Inhaber beschrieben, und wer an der Front viel verliert, findet die Verschleppten unten wieder.
