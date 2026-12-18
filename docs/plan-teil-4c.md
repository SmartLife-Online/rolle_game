# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. Dezember 2026, in der Findungsphase des Projekts. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind einfache Platzhalter, Abstimmung, Zielkurve und Zahlenmodell folgen deutlich später. Tickets entstehen erst, wenn das Konzept steht. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 2, 4, 5, 6 und 7.

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wägt ab, ob er schnell absteigt oder ein Stockwerk länger ausräumt. Die Hölle bleibt über eine Welt bestehen, führt Stockwerk für Stockwerk nach unten bis zum Fürsten und wird schwerer, je tiefer der Held kommt und je länger er an einem Tag bleibt. Wie tief er kommt und wie sehr er den Fürsten schwächt, ist das Maß seines Fortschritts über die Welten hinweg.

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
- Stirbt der Held, bleibt der Teil der Beute, den der Tod kostet, im Raum seines Todes liegen. Holt er ihn zurück, zählt er erst mit einer gelungenen Rückkehr. Stirbt der Held, bevor er ihn aufgehoben hat, ist er verloren.
- Die freie Wahl der Tiefe entfällt. Abschnitt 4 des Spielkonzepts darf sich dafür ändern.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Die Platzhalter sollen sinnvoll und einfach sein. Balance, Zielkurve und Zahlenmodell kommen deutlich später.

**Vorschläge des Inhabers**
- Ob ein tieferes Stockwerk auch mehr kostet, ist offen. Denkbar ist eine Währung neben den Tagen: Ein stärkerer Held kann öfter hinunter, in tiefen Stockwerken seltener, weil sie mehr kosten (Frage 1).
- Die Account-Erfahrung hängt an der Energie, die der Held sammelt, vielleicht zusammen mit den überlebten Tagen und den Geretteten. Das gehört zu Teil 4e.

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon und bringt 0,125 Energie. Erz wächst ebenfalls mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Tore versperren die Ausgänge eines Raums, bis er geräumt ist.
- Dazu kommt Verstärkung (T48): Die Aufmerksamkeit der Hölle beginnt jeden Einsatz bei null und steigt jede Minute um 1. Solange in einem Raum gekämpft wird, erscheinen alle 15 Sekunden Gegner mit der Stärke der Aufmerksamkeit. Sie bringen keine Beute.
- Ein Einsatz kostet seine Tage am Stück, in Tiefe 2 und 3 mehrere. Die Front rechnet diese Tage nach dem Einsatz einzeln.
- Das Spiel bietet bisher nur Einsätze um Energie in Tiefe 1 und die Verteidigung an. Das Zahlenmodell kennt in der Hölle dazu „Nachschub stören“ in jeder Tiefe, „Portal schließen“ in Tiefe 2 und den Kampf gegen den Fürsten. Dort wählt der Held vor jedem Einsatz die Tiefe, ab Tiefe 2 kostet ein Einsatz Energie, 3 in Tiefe 2 und 8 in Tiefe 3, und bringt mehr Beute. Der Held beginnt mit 10 Energie.
- Den Fürsten greift der Held im Zahlenmodell erst an, wenn er eine Mindestzahl an Taten hat, nämlich 9: geschlossene Portale, Tiefe 3 erreicht, Artefakte aus Tiefe 3. Der Fürst wartet in Tiefe 3. Neue Portale kosten den Fürsten ein Budget, das langsam nachwächst.
- Das Rückkehr-Ritual ist der einzige Heimweg. Es dauert umso länger, je mehr Beute der Held trägt.
- Wer stirbt, verliert im Zahlenmodell einen Teil seiner Beute. Beute, die am Todesort liegen bleibt, war bis nach Version 1 zurückgestellt, weil bleibende Orte fehlten (Spielkonzept, Abschnitt 2).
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
- **Abstieg:** Ihn bewacht ein Elitegegner, zuerst der große Feuerdämon aus T79. Den Wächter muss der Held besiegen, durchlaufen lässt sich dieser Raum nicht. So schließt jedes Stockwerk mit einem Kampf, auf den der Held sich vorbereitet und in dem Können zählt. Das Schild am Abstieg zeigt, wie viel stärker das nächste Stockwerk ist, was ein Einstieg dort kostet (Frage 1) und was zurückbleibt: Siegel, Offiziere und Legenden, die der Held nicht geholt hat. Der Abstieg ist endgültig und zählt sofort, auch wenn der Held danach stirbt. Die Aufmerksamkeit beginnt danach bei null. Das Stockwerk darüber ist verschlossen, mit allem, was darin liegt.
- **Einstieg:** Vor jedem Einsatz wählt der Held den Eingang oder die Pforte. Gelingt das Rückkehr-Ritual, wird sein Raum die neue Pforte. Ein Tod öffnet keine Pforte, schließt die alte aber auch nicht: Wie in einem Soulslike setzt der Held an der letzten Pforte wieder an. Der Raum der Pforte bleibt frei von Gegnern.
- **Zurück:** Der Held darf in Räume zurück, in denen er schon war. Geräumte Räume durchquert er schnell. In jedem kann aber ein Überfall warten, umso eher, je höher die Aufmerksamkeit.
- **Durchlaufen:** Ein Tor öffnet sich auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute. Wer zurückkommt, trifft dort wieder auf seine Gegner.
- **Neu besetzt:** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu. Der Weg vom Eingang schließt sich so wieder, das macht die Pforte wertvoll. Neu besetzte Räume bringen nur Energie, keine neuen Funde.
- **Schnell oder gründlich:** Wer bleibt, holt Funde, Siegel und Ziele der Front abseits des Wegs und wird stärker, während die Front Tag für Tag stärker wird. Wer absteigt, trifft auf ein deutlich schwereres Stockwerk und lässt zurück, was er nicht geholt hat.
- **Preis der Tiefe:** Vorschlag (Frage 1): Jeder Einsatz in der Hölle kostet einen Tag, in jeder Tiefe. Die Tiefe bezahlt der Held mit Energie: Jeder Einstieg kostet einen Eintritt, umso mehr, je tiefer das Stockwerk. Ein starker Held schafft viele Räume, holt mehr Energie heraus, als er zahlt, und kann jeden Tag hinunter. Wer für sein Stockwerk zu schwach ist, schafft kaum genug für den Eintritt und muss Tage aussetzen. Der Eintritt ist mit dem Einstieg bezahlt, auch wenn der Held stirbt. Steigt er im Einsatz ab, zahlt er den neuen Eintritt erst beim nächsten Einstieg. Das ersetzt die zusätzlichen Tage und die Energie, die ein Einsatz heute je Tiefe kostet.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Endet das Spiel mitten im Einsatz, zählt das wie bisher als Tod ohne getragene Beute (Spielkonzept, Abschnitt 7). Die Räume bleiben dann wie vor dem Einsatz, und liegengebliebene Beute ist verloren. So ist Beenden auch hier kein Ausweg.
- **Tod:** Getragene Gefangene, Offizier oder Legende liegen wieder in Ketten in ihrem Raum, der Raum wird neu bewacht. Von der übrigen Beute bleibt der Teil, den der Tod kostet, im Raum des Todes liegen, die Karte zeigt ihn. Liegengebliebene Beute gibt es immer nur vom letzten Tod.

### Paket 3: Schwierigkeit aus Stockwerk, Zufall und Aufmerksamkeit

- **Stärke eines Raums** = Grundstärke seines Stockwerks × Zufallsfaktor des Raums. Dazu kommt Verstärkung aus der Aufmerksamkeit.
- **Stockwerk:** Jedes Stockwerk ist deutlich schwerer als das darüber, mit derselben Stärke schafft der Held dort deutlich weniger Räume. Innerhalb eines Stockwerks spielt die Lage keine Rolle.
- **Zufallsfaktor:** Er folgt aus Seed, Stockwerk und Platz. Räume mit wichtigem Fund würfeln höher.
- **Aufmerksamkeit:** Sie ist der Fokus der Dämonen und heißt im Spiel schon so (T48). Sie wächst mit der Zeit im Einsatz und bringt Verstärkung durch Portale, ohne Beute. Mit jedem neuen Tag, also jedem Einsatz, und mit jedem Abstieg beginnt sie bei null. Ein Minimum, das mit jedem Tag im Stockwerk steigt, bleibt als Hebel in Reserve.
- **Front:** Sie rechnet nur mit Tageswechseln. Die Uhr der Front macht die Hölle nicht schwerer.
- **Sichtbar:** Der Bildschirm zeigt die Aufmerksamkeit im Einsatz.
- **Beute folgt der Gefahr:** Energie und Erz wachsen weiter mit der Stärke der Gegner eines Raums. Die Güte der Gegenstände richtet sich nach Stockwerk und Stärke.
- **Fortschritt über Welten:** Der Held beginnt mit der Account-Stufe stärker. So kommt er mit jeder Welt tiefer.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Hölle wird nicht beim Start der Welt berechnet. Weil kein Weg nach oben führt, zählt nur das Stockwerk, in dem der Held steht. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe, Siegel, Abstieg | aus Weltseed, Stockwerk und Platz, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, Offiziere und Legenden in Ketten, Ziele der Front | von der Welt bei Ereignissen platziert | ja |
| Zustand | Pforte, betreten, geräumt seit, gesehen, Hinweis, Siegel zerstört, Beute des letzten Todes | durch den Helden und die Zeit | ja |

- Gespeichert werden die Nummer des Stockwerks und der Zustand seiner Räume. Der Spielstand bleibt klein.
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

- Die Anker offener Portale und die Lager des Nachschubs der Dämonen liegen als Ziele in Räumen des Stockwerks, in dem der Held steht. Die Karte zeigt sie von Anfang an, denn die Lage an der Front ist bekannt.
- Zerstört der Held einen Anker, schließt sich sein Portal. Zerstört er ein Lager, schwächt das den Aufmarsch seines Abschnitts. Beides löst Alarm aus wie ein Siegel.
- Öffnet der Fürst ein neues Portal, erscheint sein Anker im Stockwerk des Helden. Vorschlag: Mit dem Abstieg ziehen offene Anker und Lager ins neue Stockwerk mit und sind dort schwerer zu zerstören (Frage 2). Wer zu schnell absteigt, hat sie also nicht zerstört, solange es leicht war.
- Artefakte liegen als Fund in Räumen und zählen erst, wenn der Held sie heimbringt.
- Damit liegen alle Aufgaben aus der Story im Stockwerk: Infrastruktur zerstören (Siegel), Nachschub stören (Lager), Dämonen ausschalten (Wächter), Artefakte bergen und Energie gewinnen. In der Hölle gibt es nur noch eine Art Einsatz, und der Held wählt sein Ziel auf der Karte. Das ersetzt die Kette mit Zeitlimit, die das Spielkonzept für das Schließen eines Portals vorgeschlagen hatte (Abschnitt 4).

## Platzhalter

Einfache Startwerte, die nur die Größenordnung treffen sollen.

| Wert | Platzhalter | Grund |
|---|---|---|
| Größe eines Stockwerks | 12 Räume breit, 8 tief. Der Eingang liegt mitten am Südrand, der Abstieg in einem zufälligen Raum am Nordrand. | Der direkte Weg sind 7 bis 13 Räume, also ein bis zwei Einsätze. Wer bleibt, hat 96 Räume. |
| Tiefen und Stockwerke | vorerst 3 Tiefen mit je 2 Stockwerken: Tiefe 1 hat die Stockwerke 1 und 2, Tiefe 2 die Stockwerke 3 und 4, Tiefe 3 die Stockwerke 5 und 6. In Stockwerk 6 wartet der Fürst. | Das fertige Spiel hat deutlich mehr Tiefen. |
| Grundstärke | Stockwerk 1 im Mittel 6, jedes weitere × 1,5 | Stockwerk 1 entspricht den ersten drei Reihen von heute. Stockwerk 3 liegt bei 13 bis 14, Stockwerk 6 bei 46. |
| Zufallsfaktor | 0,5 bis 1,5. Räume mit wichtigem Fund, Siegel oder Ziel der Front 1,0 bis 1,5 | Leichte Räume gibt es in jedem Stockwerk, wichtige Ziele kosten etwas. |
| Gefahr | gering unter 0,8 des Mittels, hoch über 1,2 | Drei klare Stufen |
| Aufmerksamkeit | wie heute: +1 je Minute im Einsatz, Verstärkung alle 15 Sekunden im Kampf. Null mit jedem Einsatz und jedem Abstieg. | besteht schon (T48) |
| Tage je Einsatz | 1, in jeder Tiefe (Frage 1) | Tag und Einsatz fallen zusammen, wie beim Fokus. |
| Eintritt | Stockwerk 1 frei, danach so viel Energie, wie zwei mittlere Räume des Stockwerks bringen: etwa 2 in Stockwerk 2, 3 in Stockwerk 3 und 11 in Stockwerk 6 (Frage 1) | Wer mehr als zwei Räume schafft, gewinnt Energie. Die Höhe liegt nahe an den 3 und 8 Energie, die ein Einsatz heute in Tiefe 2 und 3 kostet. |
| Neu besetzt | nach 8 Spieltagen | etwa drei Einsätze |
| Überfall | 15 % je Raum, den der Held erneut betritt, mehr mit der Aufmerksamkeit. Ein Überfall ist eine Gruppe, halb so stark wie ein mittlerer Raum des Stockwerks, dazu die Aufmerksamkeit. | Zurückgehen ist möglich, aber nicht sicher. |
| Durchlaufen | Das Tor öffnet sich nach 30 Sekunden im Raum, nicht am Abstieg. | Gegen Verstärkung so lange zu überleben verlangt Können. |
| Siegel | 2 je Stockwerk, also 12 bis zum Fürsten. Jedes senkt Leben und Schaden des Fürsten um 5 % und den Zuwachs seines Budgets um 5 %. Zerstören hebt die Aufmerksamkeit um 5. | Alle zwölf senken beides um 60 %. Wer in den ersten Welten bis Stockwerk 2 oder 3 kommt und unterwegs alle Siegel zerstört, bremst neue Portale um 20 bis 30 %. |
| Ziele der Front | ein Anker je offenem Portal, ein Lager je Abschnitt mit starkem Aufmarsch. Zerstören hebt die Aufmerksamkeit um 5. | Ein Ziel kostet etwa so viel wie ein Siegel. |
| Gefangene | in jedem vierten Raum wie heute. Drei von vier Gruppen sind klein (8 % des Vorrats), jede vierte ist groß (24 %). | Das Mittel bleibt bei 12 %. |
| Gegenstand | in 8 % der Räume | etwa so viele je Welt wie heute |
| Höllensicht | Reichweite 2 ab 3 Punkten Macht, 3 ab 8, 4 ab 15. Jede Tiefe nach der ersten kostet eine Stufe. | Die erste Stufe erreicht fast jeder, die dritte nur ein Held, der auf Macht setzt. |
| Obergrenze | 10 Gegner beim Betreten, 14 mit Verstärkung. Stufe 2 zählt 2 Punkte Stärke, Stufe 3 zählt 4, je Stufe 20 % größer. | Hält Räume übersichtlich und die Bildrate stabil |
| Hinweise | höchstens 3 offen | Hinweise bleiben besonders. |

**Überschlag, grob geschätzt:** Ein mittlerer Held kommt in der ersten Welt bis Stockwerk 2 oder 3, erreicht Tiefe 3 etwa ab Account-Stufe 4 und das Stockwerk des Fürsten etwa ab Account-Stufe 6.

## Zahlenmodell

Vorerst nachrangig, weil sich am Konzept noch viel ändert. Später braucht es fünf Umbauten: das Stockwerk des Helden statt einer gewählten Tiefe, Ziele im Stockwerk statt Arten von Einsätzen, die Schwächung des Fürsten statt einer Mindestzahl an Taten, den Preis der Tiefe nach Frage 1 und eine Folge von Welten, in der die Account-Erfahrung einer Welt die Stufe der nächsten hebt.

## Reihenfolge

Grob und erst, wenn das Konzept steht:
1. Sicht auf die Nachbarräume mit zufälliger Schwierigkeit, zuerst auf der heutigen Karte. So zeigt sich früh, ob sich die Wahl gut anfühlt.
2. Stockwerke mit Abstieg, Wächter, Eingang, Pforte, Eintritt, Rückweg, Durchlaufen, Überfällen, neuer Besetzung, Beute am Todesort, Ansicht und Spielstand.
3. Siegel mit Alarm und Budget des Fürsten.
4. Ziele der Front im Stockwerk.
5. Obergrenze und Gegnerstufen.
6. Zweite Wirkung der Attribute und Höllensicht.
7. Hinweise aus Befreiten.

Die Aufmerksamkeit besteht schon (T48). Der Raum des Fürsten und seine Schwächung kommen mit dem Endkampf. Der Fortschritt über Welten braucht die Account-Stufe (Teil 4e, Punkt 3), die Hölle selbst hängt nicht an ihr.

## Nicht enthalten

- Balance, Zielkurve der Fähigkeiten und das Zahlenmodell.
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
- Vor jedem Abstieg prüft er, ob er sich das nächste Stockwerk schon leisten kann.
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

- **Ausgesperrt:** Kann der Held den Eintritt seines Stockwerks nicht zahlen, kommt er nicht in die Hölle, und nach oben führt kein Weg. Ihm bleiben Verteidigung und Warten, bis er genug Energie hat. Das ist die gewollte Folge eines zu frühen Abstiegs. Das Schild am Abstieg zeigt den Eintritt deshalb vorher (Frage 1).
- **Mehr Einsätze je Welt:** Wer stark ist und jeden Tag hinuntergeht, spielt mehr Einsätze je Welt als heute, wo ein tiefer Einsatz mehrere Tage kostet. Das verlängert die Spielzeit einer Welt (Frage 1).
- **Viele Tiefen:** Bei × 1,5 je Stockwerk wären die Räume im 20. Stockwerk über 2000-mal so stark wie im ersten. Der Held muss dann ähnlich schnell wachsen, über Stufen und Ausrüstung, sonst endet jede Welt an derselben Wand. Wie, klärt die Balance.
- **Durchlaufen als Normalfall:** Die Zeit, nach der sich ein Tor öffnet, muss länger sein, als ein Held zum Räumen braucht, der den Raum räumen kann. Sonst wird Durchlaufen der übliche Weg, und neu besetzte Räume und die Pforte verlieren ihren Wert.
- **Flucht nach vorn:** Weil der Abstieg die Aufmerksamkeit auf null setzt, lohnt er sich gerade dann, wenn sie hoch ist. Dagegen steht der Wächter am Abstieg, gegen den der Held mit voller Aufmerksamkeit kämpft.
- **Bleiben kostet nur Tage:** Weil die Aufmerksamkeit jeden Tag bei null beginnt, macht nur die Front das Bleiben teuer, dazu die Funde, die es nur einmal gibt. Das trägt, solange tiefere Stockwerke je Tag deutlich mehr bringen. Sonst kommt das Minimum aus der Reserve.
- **Rekord mit Ende:** Mit drei Tiefen wächst der Rekord „tiefstes Stockwerk“ nach einigen Welten nicht mehr. Mehr Tiefen schieben das hinaus. Danach zeigen die zerstörten Siegel und der Endkampf den Fortschritt.
- **Energie als Erfahrung:** Zählt sie, dann die gesammelte, nicht die übrige, denn der Held gibt sie für Stufen und Eintritt aus. Entschieden ist bisher, dass die Account-Erfahrung aus Meilensteinen entsteht (Spielkonzept, Abschnitt 7). Beides muss zusammenpassen (Teil 4e).
- **Einbahnstraße:** Ohne Weg nach oben gibt es kein leichteres Stockwerk als Rückzug, und mit dem Abstieg bleibt zurück, was der Held nicht geholt hat. Das ist gewollt hart. Dagegen stehen das Schild am Abstieg, der Eingang als Einstieg und der Zufall, der leichte Räume bringt.
- **Spirale nach Toden:** Wer stirbt, verliert Tage, in denen die Front stärker wird, und ein Abstieg zählt trotzdem. Das ist gewollt hart.
- **Ohne Account-Stufe kein Fortschritt:** Bis es sie gibt, ist jede Welt gleich, und der Held kommt immer gleich tief.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen, bekanntem Abstieg und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, Verstärkung, Überfälle, neue Besetzungen und jedes neue Stockwerk.
- **Mehr Funde stärken die Front:** Offiziere, Legenden, Befreite, Siegel und Ziele der Front verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Umfang:** Stockwerke, Wächter, Pforte, Eintritt, Rückweg, Durchlaufen, Überfälle, Besetzung, Beute am Todesort, Siegel, Ziele der Front, eine verschiebbare Karte und der Spielstand bleiben der größte Brocken. Kleiner wird er dadurch, dass nur ein Stockwerk gespeichert wird, die Aufmerksamkeit schon besteht und die Arten von Einsätzen in der Hölle entfallen.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Kostet jeder Einsatz in der Hölle einen Tag, und die Tiefe bezahlt der Held mit Energie als Eintritt?** Vorschlag: ja. Der Eintritt entspricht etwa der Energie aus zwei mittleren Räumen des Stockwerks, Stockwerk 1 ist frei. Ein starker Held holt mehr heraus, als er zahlt, und kann jeden Tag hinunter. In einem zu tiefen Stockwerk reicht es kaum für den Eintritt. Eine neue Währung bräuchte eigene Quellen und Anzeigen, Energie hat beides und bezahlt laut Spielkonzept schon die Übergänge in tiefere Höllenebenen. Mehr Tage je Tiefe neben der Energie wären ein zweiter Preis für dasselbe.
2. **Ziehen Anker und Lager beim Abstieg mit ins neue Stockwerk?** Vorschlag: ja, dort sind sie schwerer zu zerstören. Blieben sie zurück, bliebe jedes Portal nach einem Abstieg für immer offen. Weil der Fürst ständig neue Portale öffnet, dürfte der Held dann kaum je absteigen.
