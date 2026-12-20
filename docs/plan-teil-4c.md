# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. bis 20. Dezember 2026, in der Findungsphase des Projekts. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind einfache Platzhalter, Abstimmung, Zielkurve und Zahlenmodell folgen deutlich später. Der Inhaber hat ihn am 19. Dezember 2026 zur Prüfung freigegeben, der Prompt dafür steht in [review-prompt.md](review-prompt.md). Nach der Prüfung entstehen die Tickets, und ein großer Schub arbeitet sie ab: die fünf des spielbaren Kerns und Tickets des Inhabers für Assets. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md) und enthält nur, was die Hölle braucht. Story, Prolog, Fürst, Stimme, Namen und die Menschenwelt stehen im [Spielkonzept](spielkonzept.md) und in der [Story](story.md), Figuren und Animationen im [Plan für Animationen und Figuren](plan-animationen.md).

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wägt ab, ob er schnell absteigt oder ein Stockwerk länger ausräumt. Die Hölle ist eine für alle Welten, aber riesig groß. Innerhalb einer Welt bleibt sie bestehen, führt Stockwerk für Stockwerk nach unten bis zum Fürsten und wird schwerer, je tiefer der Held kommt und je länger er an einem Tag bleibt. Die Tiefe regelt sich über den Ertrag. Wie tief er kommt und wie sehr er den Fürsten schwächt, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. bis 20. Dezember 2026**
- Die Welt ist ein Roguelike: Wer sie verliert, beginnt neu, durch die Account-Stufe stärker. Die Welt zu besiegen ist fast unmöglich, frühestens nach mehreren Dutzend Welten. Es geht vor allem darum, mit jeder Welt weiterzukommen und länger durchzuhalten.
- Die Hölle ist eher ein Soulslike: Ein Tod kostet, aber der Fortschritt im Stockwerk bleibt.
- Das Spiel ist sehr schwer. Entscheidungen dürfen schwer wiegen, bis zur verlorenen Welt. Der Spieler lernt mit jeder Welt, welche Taktik trägt.
- Mit jeder Welt kommt der Held tiefer, vor allem durch die Account-Stufe. Sie hat keine Obergrenze, macht ihn zu Beginn einer Welt nur wenig stärker und lässt ihn je Stufe einen Anteil mehr Energie sammeln. Dieser Zuschlag wird mit jeder Stufe kleiner, fällt aber nie unter einen Mindestwert. Die Zuschläge addieren sich, denn weil sich jedes Stockwerk gleich spielt, wirkt der Zuschlag als Tempo und vervielfacht die Stockwerke je Welt. Jede Stufe kostet gleich viel Account-Erfahrung, und die entsteht aus Meilensteinen, nicht aus der Energie ([Spielkonzept](spielkonzept.md), Abschnitt 7).
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Die Stärke zeigen sie als Gefahr, gemessen an der Augenhöhe des Helden, ebenso das Schild am Abstieg. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einem Kameraden, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten. Hilft später auch die Stimme beim Finden, zeigt sie nur Siegel und Artefakte, nie Gefangene oder Kameraden.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt am Stockwerk: Ihre Schwellen sind Anteile der Punkte, die ein Held auf Augenhöhe dort hat.
- Die Hölle ist weltenübergreifend, aber riesig groß. Unter jeder Welt liegt ein eigenes Gebiet, nach unten laufen die Gebiete zusammen, und ganz unten wartet der Fürst. Jede Welt beginnt in einem neuen Gebiet bei Stockwerk 1. Innerhalb einer Welt bleibt ihr Gebiet bestehen, in die nächste nimmt der Held nichts davon mit: Ein zerstörtes Siegel zählt nur in seiner Welt. Über die Welten zählen nur Rekorde, die Account-Stufe und die Stufe, die der Held für den Fürsten erreicht hat. Die Hölle wird nicht beim Start der Welt berechnet.
- Die Hölle hat Stockwerke, breiter als tief, etwa 12 × 8 Räume. Der Held kämpft sich von Süden nach Norden durch. Der Abstieg liegt am anderen Ende, die Karte zeigt ihn. Ein schneller Durchgang ist möglich.
- Die zentrale Abwägung im Stockwerk: schnell absteigen oder länger bleiben. Wer zu lange bleibt, bringt zu langsam Ressourcen und Gefangene nach oben, und die Front fällt. Wer zu schnell absteigt, lässt liegen, was der Front Vorteile bringt. Jeder Abstieg verlangt so eine kritische Entscheidung.
- Jedes Stockwerk ist deutlich schwerer als das darüber: Mit derselben Stärke schafft der Held dort deutlich weniger Räume.
- Die Tiefe kostet keinen Eintritt und keine Energie. Ein Einsatz in der Hölle kostet in jeder Tiefe einen Tag. Tief unten geht der Held aber seltener hinunter: Der Thron sammelt jeden Tag Kraft, so der Arbeitsname, und jeder Einsatz verbraucht davon, umso mehr, je tiefer der Held einsteigt, nie weniger als die Kraft eines Tages. Weil sich die Kraft sammelt, wirken auch Bruchteile, ohne die großen Sprünge fester Ruhetage. Gegengewicht sind Stufen des Throns, die der Held mit eigener Energie kauft, damit er auch tief unten nicht sehr lange warten muss. Eine Thronstufe kostet ein Vielfaches der nächsten Heldenstufe, sonst lohnte der Thron fast immer. Mehr als einen Einsatz am Tag gibt es nie, sonst lohnten viele schnelle Einsätze. An Tagen ohne Einsatz in der Hölle verteidigt der Held, oder der Tag endet.
- Die Tiefe regelt sich über den Ertrag. Wer zu lange in einem Stockwerk bleibt, holt zu wenig heraus. Wer zu früh absteigt, schafft gegen zu starke Gegner zu wenige Räume und holt weniger heraus, als wenn er geblieben wäre.
- Gegner, Energie und Gegenstände wachsen mit demselben Faktor je Stockwerk, ebenso die Verstärkung der Dämonen aus ihrem Fokus.
- Was der Front hilft, wächst nur leicht je Stockwerk: Erz, Gefangene und Verstärkung wie Offiziere und Kameraden. Jede Tat hat eine feste Wirkung, etwa ein geschlossenes Portal, ein zerstörtes Lager oder ein Siegel. Ein stärkerer Held gewinnt Einfluss auf die Menschenwelt, weil er mehr und schwerere Taten am Tag schafft.
- Funde gibt es je Stockwerk nur einmal. Wer zu lange bleibt, befreit keine neuen Gefangenen und findet keine neuen Offiziere, und der Oberwelt fehlt Verstärkung. Was neu in Ketten kommt, landet unter dem Helden: Verschleppte im nächsten Stockwerk, gefallene Offiziere und Kameraden in einem der beiden nächsten.
- Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste. Wer schwächer spielt, räumt mehr, wer gut spielt, steigt früher ab.
- Die Stärke des Helden soll stark steigen, damit er auch mehr Einfluss auf die Welt der Menschen bekommen kann.
- Jede Heldenstufe hebt die Grundwerte des Helden um einen festen Anteil und kostet um denselben Anteil mehr Energie als die vorige, schon im Kern. So hält der Held mit dem Maßstab der Hölle Schritt. Attributpunkte und Talente wirken auf die gehobenen Grundwerte.
- Werte wachsen mit dem Faktor des Stockwerks, Punkte nur gleichmäßig, schon im Kern. Was einen festen Betrag auf einen Wert gibt, wird ein Anteil, etwa Zähigkeit und Bollwerk. Ein Gegenstand bekommt einen Grundwert im Maßstab seines Stockwerks, seine Bonuspunkte wachsen nur gleichmäßig.
- Den Wächter am Abstieg muss der Held besiegen, durchlaufen lässt er sich nicht. Am Ende jeder Tiefe bewacht ein Tiefenwächter den Abstieg, deutlich stärker als die übrigen Wächter. Jede Tiefe hat ihren eigenen Wächter und bringt eine neue Dämonenart, die erste schon ab Stockwerk 4. In einem Einsatz kann der Held mehrmals absteigen. Der Rekord der Tiefe zählt Stockwerk und Reihe.
- Was sofort zählt, speichert das Spiel sofort: einen Abstieg, ein zerstörtes Siegel und einen zerstörten Anker. Das übersteht auch einen Absturz.
- Der Fürst wartet in der letzten Tiefe. Sie hat sonst Räume wie alle anderen, die Hölle hat also ein Ende. Version 1 hat drei Tiefen mit je sieben Stockwerken, zusammen 21, und der Fürst wartet im letzten. Das fertige Spiel hat deutlich mehr Tiefen, und den Fürsten zu erreichen ist fast unmöglich.
- Je länger der Held an einem Tag in der Hölle ist, gemessen an der Zeit im Einsatz, desto mehr Dämonen kommen zusätzlich durch Portale: Die Dämonen bemerken ihn und richten ihren Fokus auf das Gebiet. Mit dem neuen Tag beginnt der Fokus bei null, ebenso mit jedem Abstieg. Ein Minimum, das mit jedem Einsatz im Stockwerk steigt, bleibt als Hebel in Reserve.
- Die Front rechnet nur mit Tageswechseln, die Zeit im Einsatz zählt für sie nicht. Die Uhr der Front macht die Hölle nicht schwerer.
- Ein Abstieg zählt sofort, auch wenn der Held danach stirbt. In Stockwerke, die er schon erreicht hat, kann der Held zurück: Jedes Stockwerk, das er hinauf- oder wieder hinuntergeht, kostet Tage.
- Der Held steigt am Eingang seines Stockwerks ein oder an der Pforte, dem Raum, in dem ihm zuletzt die Rückkehr gelang. Die Pforte öffnet sich nur mit einer gelungenen Rückkehr. Ein Tod öffnet keine, sonst fände der Held beim Einstieg seine Beute direkt wieder. Die Pforte darf mitten in schweren Räumen liegen, denn der Eingang bleibt. Mit dem Abstieg schließt sie sich. „Portal“ bleibt das Wort für die Portale der Dämonen.
- Der Held darf in Räume zurück, in denen er schon war. Dort drohen Überraschungsangriffe.
- Geräumte Räume besetzt die Hölle nach einiger Zeit neu. Sie bringen dann die gewöhnliche Beute, also Energie. Die Zeit zählt in Einsätzen des Helden in der Hölle, nicht in Spieltagen, sonst straft die Tiefe doppelt.
- Wie schwer ein Raum ist, hängt nicht an seiner Lage, sondern ist zufällig.
- Ein Tor öffnet sich auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute.
- In jedem Stockwerk lassen sich Siegel zerstören, so der Arbeitsname. Jedes schwächt den Fürsten im Endkampf und bremst schon vorher das Budget, aus dem er neue Portale öffnet.
- Auch die übrigen Taten schwächen den Fürsten, statt als Mindestzahl den Weg zu ihm zu sperren. So ist ein Durchrushen möglich, aber nur für einen sehr guten Spieler, der den Fürsten auch als deutlich schwächerer Held besiegt.
- Im Endkampf beginnt der Fürst aus Hochmut nicht mit voller Kraft, bis er die Hälfte des Lebens verloren hat, das ihm nach den Siegeln bleibt. Über die Welten wird der Held für ihn nach einem Drittel des Wegs zum Ärgernis und nach zwei Dritteln zur Bedrohung, nur in Worten ([Spielkonzept](spielkonzept.md), Abschnitte 5 und 7). Eine erreichte Stufe fällt nie zurück, auch wenn Erweiterungen neue Tiefen bringen.
- Die Ziele der Front liegen im Stockwerk des Helden: die Anker offener Portale und die Lager des Nachschubs der Dämonen. In der Hölle gibt es nur noch eine Art Einsatz, der Held wählt sein Ziel auf der Karte.
- Anker ziehen beim Abstieg nicht mit. Wer zu früh absteigt, lässt offene Portale zurück und hat dadurch Nachteile in der Oberwelt. Das lässt sich nur teuer rückgängig machen, über den Weg zurück, der Tage kostet. Gutes Spiel gleicht es zum Teil aus: Wer besser spielt, räumt ein Stockwerk in weniger Tagen, und die Aufklärung führt zu den wichtigen Räumen. Ein Lager besteht nur, solange sein Aufmarsch besteht.
- Ein Angriff des Heeres in der Menschenwelt ist lange sinnlos, denn Verteidigung wirkt dort stärker als Angriff. Sinnvoll wird er erst mit gut befestigten Linien und einem starken Heer. Dann kann er auch ein Portal zerstören, etwa eines, dessen Anker der Held zurückgelassen hat ([Spielkonzept](spielkonzept.md), Abschnitt 5).
- Stirbt der Held in der Hölle, bleibt der Teil der Beute, den der Tod kostet, im Raum seines Todes liegen. Holt er ihn zurück, zählt er erst mit einer gelungenen Rückkehr. Stirbt der Held, bevor er ihn aufgehoben hat, ist er verloren.
- Ein Tod in der Hölle kostet nur, was der Held trägt, keine eigene Energie und keine Tage zur Regeneration. Das gilt schon im spielbaren Kern.
- Neue Dämonen beginnen mit Flugdämon, Belagerungsdämon und Beschwörer, die an der Front schon geplant sind. In der Hölle bekommt jeder eine eigene Aufgabe und hebt sich klar von den bisherigen ab ([Plan für Animationen und Figuren](plan-animationen.md)).
- Die benannten Geister heißen Kameraden, bisher Legenden. Es sind drei enge Kameraden des Helden, je einer in den ersten drei Tiefen. Ihre Seelen liegen in Ketten, und der Held kann sie befreien. Sie kämpfen als Geister, und wer fällt, liegt wieder in Ketten. Für die Account-Erfahrung zählen befreite Kameraden. Im Spiel ändern sich nur die Texte, Code und Spielstand behalten „legende“.
- In jedem Stockwerk liegt ein Offizier, fest in seinem Raum wie Erz und Siegel, bevorzugt abseits des direkten Wegs. Ein befreiter Offizier führt einen Ort.
- Alles, was den Helden mit der Hölle vergleicht, rechnet im Maßstab des Stockwerks: die Schwellen der Höllensicht, die Beute, nach der sich die Länge des Rituals richtet, die Heilung als Anteil des Lebens und die Stufen der Gegner. Was sich über viele Stockwerke summiert, wirkt als Anteil vom Rest, etwa die Siegel. Was der Front hilft, wächst je Stockwerk um denselben Betrag, nicht aufeinander aufbauend.
- Ein kleiner spielbarer Kern entsteht, bevor das Konzept ganz steht. Was er zeigt, fließt ins Konzept zurück.
- Das Spielkonzept ist vor dem ersten Schub bereinigt, ohne gestrichene Sätze und Vermerke über Änderungen. Eine geänderte Entscheidung ersetzt dort die alte direkt, mit Datum. Der Verlauf steht in Git.
- Der Kern bekommt einen Schalter für Tests, der eine Welt in einem gewählten Stockwerk mit einem Helden auf Augenhöhe startet.
- Die Regeln des Kerns kommen hinter einen Schalter. Das Spiel schaltet ihn ein, das Zahlenmodell rechnet mit den alten Regeln weiter, bis die Überschlagsrechnung steht. Mit dem Schalter entscheidet auch die Front schneller.
- Tickets entstehen nach der Prüfung dieses Plans. Dann arbeitet ein großer Schub mehrere Tickets ab. Der erste umfasst die fünf Tickets des Kerns mit einer eigenen, kleineren Abnahme, danach spielt der Inhaber eine Welt. Die Wahl zwischen Eingang und Pforte prüft erst die Abnahme nach allen Schritten, denn im Kern fehlen neue Besetzung und Überfälle. Weitere Tickets ergänzt der Inhaber, etwa für Assets.
- Die freie Wahl der Tiefe entfällt. Abschnitt 4 des Spielkonzepts darf sich dafür ändern.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Kamerad nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Die Platzhalter sollen sinnvoll und einfach sein. Balance, Zielkurve und Zahlenmodell kommen deutlich später. Zu klären ist dann vor allem, wie viel stärker jedes Stockwerk ist und wie viel mehr es bringt.

**Vorschläge:** alles Übrige, also die Rechenregeln, die Platzhalter, die Richtwerte und die Reihenfolge nach dem Kern.

## Ausgangslage

Am Code geprüft:
- Jeder Einsatz würfelt eine neue Raumkarte aus dem Seed der Welt und dem Tag: drei Spalten, Reihen ohne Ende. Ein Raum entsteht erst, wenn er gebraucht wird, allein aus Kartenseed und Platz (`spiel/raumkarte.gd`).
- Ein Raum hat die Stärke 2, dazu 2 je Reihe und 0 oder 1 Zufall. Jeder Punkt Stärke ist ein Gegner oder ein Teil davon und bringt 0,125 Energie. Erz wächst ebenfalls mit der Stärke, die Güte der Gegenstände mit Tiefe und Reihe.
- Tore versperren die Ausgänge eines Raums, bis er geräumt ist.
- Dazu kommt Verstärkung (T48): Die Aufmerksamkeit der Hölle beginnt jeden Einsatz bei null und steigt jede Minute um 1. Solange in einem Raum gekämpft wird, erscheinen alle 15 Sekunden Gegner mit der Stärke der Aufmerksamkeit. Sie bringen keine Beute.
- Ein Einsatz kostet seine Tage am Stück, in Tiefe 2 und 3 mehrere. Die Front rechnet diese Tage nach dem Einsatz einzeln.
- Im Zahlenmodell kostet die erste Heldenstufe 2,3 Energie, jede weitere 0,4 mehr. Jede bringt zwei feste Punkte für die Attribute (Teil 4a).
- Das Spiel bietet bisher nur Einsätze um Energie in Tiefe 1 und die Verteidigung an. Das Zahlenmodell kennt in der Hölle dazu „Nachschub stören“ in jeder Tiefe, „Portal schließen“ in Tiefe 2 und den Kampf gegen den Fürsten. Dort wählt der Held vor jedem Einsatz die Tiefe, ab Tiefe 2 kostet ein Einsatz Energie, 3 in Tiefe 2 und 8 in Tiefe 3, und bringt mehr Beute. Der Held beginnt mit 10 Energie.
- Den Fürsten greift der Held im Zahlenmodell erst an, wenn er eine Mindestzahl an Taten hat, nämlich 9: geschlossene Portale, Tiefe 3 erreicht, Artefakte aus Tiefe 3. Der Fürst wartet in Tiefe 3. Neue Portale kosten den Fürsten ein Budget, das langsam nachwächst.
- Das Rückkehr-Ritual ist der einzige Heimweg. Es dauert umso länger, je mehr Beute der Held trägt.
- Wer stirbt, verliert im Zahlenmodell die Hälfte der getragenen Beute und Gefangenen und ein Fünftel seiner eigenen Energie. Dazu regeneriert er je nach Tiefe einen bis drei Tage. Beute, die am Todesort liegen bleibt, war bis nach Version 1 zurückgestellt, weil bleibende Orte fehlten (Spielkonzept, Abschnitt 2).
- Eine Welt hat im Modell etwa 11 Einsätze in der Hölle mit je 6 bis 7 Räumen. Im Spiel dauert die erste Welt zwei bis vier Stunden, spätere bis sechs.
- Offizier, Kamerad und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Ein Offizier liegt in 1,5 % der Räume, ein Kamerad in 0,15 %. Alle Gruppen sind gleich groß.
- Es gibt eine Kameradin, Alva, im Spiel noch Legende genannt. „Legende“ steht in vielen Skripten, Tests und Schlüsseln des Spielstands, im Spiel in etwa zehn Texten.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden.
- Der Verteidigungseinsatz schickt Wellen mit festen Werten. Der Held heilt je Welle 15 Leben, und ein ganz gehaltener Durchbruch bringt 2 Energie (`spiel/verteidigungs_einsatz.gd`).

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Kamerad, Siegel, Ziel der Front und Gegenstand mit Platz und Seltenheit.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch. Sie misst sich an der Augenhöhe des Helden (Paket 3), nicht am Mittel des Stockwerks. So sagt sie, was ein Raum für ihn bedeutet, auch wenn er stärker oder schwächer ist als das Stockwerk. Die Mischung der Gegner bleibt verborgen.
- Weil die Schwierigkeit zufällig ist (Paket 3), sagt die Gefahr viel. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Stockwerke, Abstieg und Pforte

- **Eine Hölle für alle Welten:** Die Hölle ist weltenübergreifend, aber riesig groß. Unter jeder Welt liegt ein eigenes Gebiet. Jede neue Welt beginnt in einem neuen Gebiet bei Stockwerk 1, denn der Held beginnt sie schwach. Nach unten laufen die Gebiete zusammen wie in einem Trichter, ganz unten wartet der Fürst. Was der Held in einem Gebiet räumt, bleibt bis zum Ende seiner Welt bestehen. Über die Welten zählen nur Rekorde, die Account-Stufe und die Stufe, die der Held für den Fürsten erreicht hat (Spielkonzept, Abschnitt 7). An den Regeln ändert das nichts: Der feste Teil eines Raums folgt aus dem Seed der Welt, jede Welt hat also ihr eigenes Gebiet.
- **Stockwerke:** Die Hölle ist ein Stapel von Stockwerken. Die Höllentiefen sind Abschnitte des Stapels, jede mit eigenem Licht, Nebel und später eigenen Gegnern. In Version 1 hat jede Tiefe sieben Stockwerke. Im letzten Stockwerk der letzten Tiefe, Stockwerk 21, wartet der Fürst (Paket 9).
- **Form:** Der Eingang liegt am Südrand, der Abstieg am Nordrand. Die Karte zeigt den Abstieg von Anfang an. Der direkte Weg ist kurz, die Räume links und rechts davon sind das, was ein längerer Aufenthalt bringt.
- **Abstieg:** Ihn bewacht ein Elitegegner, zuerst der große Feuerdämon aus T79. Den Wächter muss der Held besiegen, durchlaufen lässt sich dieser Raum nicht. So schließt jedes Stockwerk mit einem Kampf, auf den der Held sich vorbereitet und in dem Können zählt. Das Schild am Abstieg zeigt die Gefahr des nächsten Stockwerks für den Helden, gemessen an seiner Augenhöhe, und was zurückbleibt: offene Anker, Siegel, Offiziere und Kameraden. Der Abstieg zählt sofort, auch wenn der Held danach stirbt. Die Aufmerksamkeit beginnt danach bei null. Das Stockwerk darüber bleibt mit allem zurück, was darin liegt. Hinein führt dann nur der Weg zurück, der Tage kostet.
- **Tiefenwächter:** Am Ende jeder Tiefe, in den Stockwerken 7 und 14, bewacht ein Tiefenwächter den Abstieg, deutlich stärker als die übrigen Wächter. Jede Tiefe hat ihren eigenen Wächter und bringt eine neue Dämonenart. So hat der Weg einen Rhythmus: ein Wächter je Stockwerk, ein großer Kampf je Tiefe, am Ende der Fürst. Zuerst entstehen die Wächter aus vorhandenen Elitegegnern, größer und anders gefärbt wie die Gegnerstufen (Paket 6).
- **Beute der Wächter** (Vorschlag, Frage 3): Jeder Wächter lässt einen Gegenstand seines Stockwerks fallen, ein Tiefenwächter einen seltenen oder besseren. Bisher bringt der schwerste Kampf des Stockwerks nur den Abstieg und Energie wie ein starker Raum. Wie in einem Soulslike lohnt der Sieg dann auch für sich. Seit Gegenstände einen Grundwert im Maßstab tragen (Paket 3), zählt jeder Fund mehr. Wer schnell durchgeht, findet auf den 7 bis 13 Räumen des direkten Wegs im Mittel höchstens einen Gegenstand, mit dem des Wächters sicher einen. Ein gründlicher Held holt aus einem halben Stockwerk etwa vier, der Abstand bleibt also groß.
- **Mehrere Abstiege:** In einem Einsatz kann der Held mehrmals absteigen. Die Thronkraft zahlt er beim Einstieg, nach dem Stockwerk, in dem er einsteigt. Sein Ritual hält er danach gegen die Wellen des neuen Stockwerks. Sofort weiter oder erst heim und am nächsten Tag von der Pforte aus, das ist die Abwägung nach jedem Wächter.
- **Tiefster Punkt:** Der Rekord der Tiefe zählt Stockwerk und Reihe, etwa „Stockwerk 5, Reihe 3“. Mit dem Zuschlag der Account-Stufe kommt der Held je Welt anfangs gut ein halbes Stockwerk tiefer, um Stufe 30 ein Viertel (Platzhalter). Nach ganzen Stockwerken gezählt, brächte nur jede zweite oder dritte Welt einen neuen Rekord, später noch weniger. Nach Reihen gezählt, sind es anfangs vier bis fünf Reihen je Welt, und auch ab Stufe 90 kommt etwa alle drei Welten eine dazu. Die Stufen des Fürsten und die Stücke der Story bleiben an Stockwerken und Tiefen.
- **Einstieg:** Vor jedem Einsatz wählt der Held den Eingang oder die Pforte. Gelingt das Rückkehr-Ritual, wird sein Raum die neue Pforte. Ein Tod öffnet keine Pforte, schließt die alte aber auch nicht: Wie in einem Soulslike setzt der Held an der letzten Pforte wieder an. Der Raum der Pforte bleibt frei von Gegnern.
- **Tage:** Ein Einsatz in der Hölle kostet in jeder Tiefe einen Tag, wie die Verteidigung, und keine Energie. Die Tiefe regelt sich über den Ertrag (Paket 3).
- **Wie oft hinunter:** Tief unten geht der Held seltener hinunter, nie öfter als einmal am Tag. Die Tage dazwischen gehören der Front. Dafür sammelt der Thron Kraft, so der Arbeitsname:
  - Der Thron sammelt jeden Tag einen Punkt Kraft. Jeder Einsatz in der Hölle verbraucht davon, umso mehr, je tiefer das Stockwerk ist, in dem der Held einsteigt. Reicht die Kraft nicht, bleibt er oben und verteidigt, oder der Tag endet.
  - Weil sich die Kraft sammelt, wirken auch Bruchteile: Kostet ein Einsatz 1,25 Punkte, geht der Held an vier von fünf Tagen hinunter. So wirkt jedes Stockwerk, ohne große Sprünge.
  - Gegengewicht sind Stufen des Throns. Der Held kauft sie mit eigener Energie, wie seine eigenen Stufen, und wie diese gelten sie für eine Welt. Jede senkt den Preis eines Einsatzes, aber nie unter einen Punkt. Seine Energie steckt der Held so in eigene Stärke oder in mehr Einsätze in der Hölle. Eine Thronstufe macht jeden folgenden Einsatz der Welt häufiger, eine Heldenstufe macht den Helden einmal etwas stärker. Damit beides eine Wahl bleibt, kostet eine Thronstufe ein Vielfaches der nächsten Heldenstufe, als Platzhalter das Vierfache. Eine neue Währung braucht es nicht.
  - Der Preis steigt je Stockwerk langsamer als der Ertrag. Die Energie je Tag wächst so weiter mit der Tiefe, und ein tiefer Einsatz braucht keinen Ausgleich. Erz und Gefangene gibt es je Stockwerk nur einmal, seltenere Einsätze strecken nur ihre Bergung, und an den übrigen Tagen hilft der Held der Front selbst.
  - Bezahlt wird beim Einstieg. Stirbt der Held, ist die Kraft verbraucht.
- **Bekannte Räume:** Der Held darf in Räume zurück, in denen er schon war. Geräumte Räume durchquert er schnell. In jedem kann aber ein Überfall warten, umso eher, je höher die Aufmerksamkeit.
- **Durchlaufen:** Ein Tor öffnet sich auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute. Wer zurückkommt, trifft dort wieder auf seine Gegner.
- **Neu besetzt:** Ein geräumter Raum bleibt eine Weile frei, dann besetzt die Hölle ihn neu. Die Weile zählt in Einsätzen des Helden in der Hölle, nicht in Spieltagen. Tief unten geht der Held seltener hinunter, nach Tagen gezählt wäre ein Stockwerk dort zwischen zwei Einsätzen schon wieder besetzt. Der Weg vom Eingang schließt sich so wieder, das macht die Pforte wertvoll. Neu besetzte Räume bringen nur Energie, keine neuen Funde. Damit sinkt der Ertrag eines Stockwerks schon, je länger der Held bleibt. Ein weiterer Abschlag bleibt in Reserve: Jede neue Besetzung bringt nur noch die halbe Energie der vorigen.
- **Schnell oder gründlich:** Wer bleibt, holt Funde, Siegel und Ziele der Front abseits des Wegs und wird stärker, während die Front Tag für Tag stärker wird. Wer absteigt, trifft auf ein deutlich schwereres Stockwerk und lässt zurück, was er nicht geholt hat.
- **Weg zurück:** Der Held kann in Stockwerke zurück, die er schon erreicht hat. Jedes Stockwerk, das er hinauf- oder wieder hinuntergeht, kostet Tage, in denen er fehlt. Vorschlag dazu:
  - Das Stockwerk wechselt der Held nur am Thron. Die einzige Ausnahme ist der Abstieg in ein neues Stockwerk: Er zählt sofort und kostet keine Tage. Sonst umginge der Held die Tage durch einen Abstieg, dessen Wächter er schon besiegt hat.
  - In einem oberen Stockwerk steigt er am Eingang ein oder im Raum des Abstiegs.
  - Es gibt nur eine Pforte. Wechselt der Held das Stockwerk, schließt sie sich, beim Abstieg wie auf dem Weg zurück.
  - Neue Anker, Lager und Gefangene richten sich nach dem tiefsten Stockwerk, das der Held erreicht hat, sonst holte er sie sich ins leichtere.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Endet das Spiel mitten im Einsatz, zählt das wie bisher als Tod ohne getragene Beute (Spielkonzept, Abschnitt 7). Die Räume bleiben dann wie vor dem Einsatz, und liegengebliebene Beute ist verloren. So ist Beenden auch hier kein Ausweg. Was sofort zählt, speichert das Spiel sofort, also einen Abstieg, ein zerstörtes Siegel und einen zerstörten Anker. Das bleibt auch nach einem Absturz.
- **Tod:** Was der Tod an Gefangenen, Offizier oder Kamerad kostet, liegt wieder in Ketten in seinem Raum, der Raum wird neu bewacht. Von der übrigen Beute bleibt der Teil, den der Tod kostet, im Raum des Todes liegen, die Karte zeigt ihn. Liegengebliebene Beute gibt es immer nur vom letzten Tod. Mehr kostet der Tod nicht, weder eigene Energie am Thron noch Tage zur Regeneration. Wie in einem Soulslike verliert der Held, was er trägt, und holt es zurück.

### Paket 3: Schwierigkeit, Ertrag und Maßstab

- **Stärke eines Raums** = Grundstärke seines Stockwerks × Zufallsfaktor des Raums. Dazu kommt Verstärkung aus der Aufmerksamkeit.
- **Stockwerk:** Jedes Stockwerk ist deutlich schwerer als das darüber, mit derselben Stärke schafft der Held dort deutlich weniger Räume. Innerhalb eines Stockwerks spielt die Lage keine Rolle.
- **Zufallsfaktor:** Er folgt aus Seed, Stockwerk und Platz. Räume mit wichtigem Fund würfeln höher.
- **Aufmerksamkeit:** Sie ist der Fokus der Dämonen und heißt im Spiel schon so (T48). Sie wächst mit der Zeit im Einsatz und bringt Verstärkung durch Portale, ohne Beute. Mit jedem neuen Tag, also jedem Einsatz, und mit jedem Abstieg beginnt sie bei null. Ein Minimum, das mit jedem Einsatz im Stockwerk steigt, bleibt als Hebel in Reserve. Die Verstärkung der Dämonen wächst mit dem Stockwerk wie die Räume. Sonst wäre der Fokus in tiefen Stockwerken kaum zu spüren, denn dort sind schon die Räume ein Vielfaches stärker.
- **Front:** Sie rechnet nur mit Tageswechseln. Die Uhr der Front macht die Hölle nicht schwerer.
- **Sichtbar:** Der Bildschirm zeigt die Aufmerksamkeit im Einsatz.
- **Ertrag regelt die Tiefe:** Energie und Gegenstände wachsen mit der Stärke der Räume. Ein Held auf Augenhöhe holt deshalb aus jedem Stockwerk etwa gleich viel Energie: tiefer weniger Räume, die je mehr bringen. Der Abstieg lohnt sich, sobald er das nächste Stockwerk sicher räumt: Dann bringt dort jeder Raum mehr, ohne viel länger zu dauern, denn Wege, Tore und Ritual kosten in jedem Stockwerk gleich viel Zeit. Dazu sind die Funde neu und die Gegenstände besser. Wer zu früh absteigt, schafft zu wenige Räume oder stirbt. Wer zu lange bleibt, findet nur noch Energie in neu besetzten Räumen, denn Funde gibt es je Stockwerk nur einmal. Ihm fehlen neue Gefangene und Offiziere als Verstärkung für die Oberwelt, während die Front Tag für Tag stärker wird. Dass der Held tief unten seltener hinunterkann, ändert daran nichts, solange der Preis je Stockwerk langsamer steigt als der Ertrag (Paket 2).
- **Gegenstände ziehen nach unten:** Ihr Grundwert wächst mit dem Stockwerk. Aus einem Stockwerk holt der Held die Stärke für das nächste, aus einem flacheren nicht mehr. Das ist der stärkste Zug nach unten.
- **Ein Maßstab für die Hölle:** Gegner, Energie und der Grundwert der Gegenstände wachsen mit demselben Faktor je Stockwerk. Was den Helden stärker macht, muss mit diesem Faktor Schritt halten, auch die Stufen. Heute bringt jede Heldenstufe zwei feste Punkte, und jeder Punkt wirkt um einen festen Betrag, etwa 10 % Schaden oder 10 Leben. Das wächst nur gleichmäßig, die Räume aber um das 1,5-Fache je Stockwerk, in Stockwerk 5 sind sie schon gut fünfmal so stark wie in Stockwerk 1. Deshalb hebt jede Heldenstufe die Grundwerte des Helden um einen festen Anteil und kostet um denselben Anteil mehr Energie als die vorige, schon im Kern. Attributpunkte und Talente wirken auf die gehobenen Grundwerte. Dann spielt sich jedes Stockwerk gleich, nur mit größeren Zahlen, und die Balance hängt an wenigen Verhältnissen statt an Werten für jedes Stockwerk (Richtwerte unten). Alles, was den Helden mit der Hölle vergleicht, rechnet deshalb im Maßstab des Stockwerks: die Schwellen der Höllensicht, die Beute, nach der sich die Länge des Rituals richtet, die Heilung als Anteil des Lebens und die Stufen der Gegner. Sonst sähe ein Held tief unten immer alles, sein Ritual dauerte wegen der großen Beute sehr lange, und die Gegner würden riesig (Paket 6).
- **Werte und Punkte:** Mit dem Maßstab gibt es zwei Arten von Zahlen. Werte wie Leben, Schaden, Heilung, Energie und die Stärke der Gegner wachsen mit dem Faktor. Punkte wie Attribute, Talente und Bonuspunkte wachsen nur gleichmäßig, mit den Stufen. Drei Stellen behandeln heute Punkte wie Werte:
  - Was einen festen Betrag auf einen Wert gibt, wird ein Anteil: Zähigkeit bringt 10 % Leben je Punkt statt 10 Leben, Bollwerk 1 und 2 werden ebenso Anteile. Stärke und Macht wirken schon als Anteil. Glut, Meter und Sekunden bleiben, wie sie sind.
  - Die Schwellen der Höllensicht sind Anteile der Punkte, die ein Held auf Augenhöhe im Stockwerk hat. Wüchsen sie um × 1,5 je Stockwerk, sähe ab etwa Stockwerk 12 kein Held mehr über die Nachbarräume hinaus, denn dort lägen sie über allen seinen Punkten.
  - Ein Gegenstand bekommt einen Grundwert im Maßstab seines Stockwerks: eine Waffe Schaden, Rüstung und Helm Leben, ein Amulett Zauberschaden. Seine Bonuspunkte wachsen nur gleichmäßig, wie die Punkte des Helden. Wüchsen sie um × 1,5, brächte ein Gegenstand aus Stockwerk 15 fast dreihundertmal so viele Punkte wie einer aus Stockwerk 1, und jeder Punkt wirkt als Anteil.
- **Augenhöhe:** das Stockwerk, für das die Stufen und Gegenstände des Helden reichen. Sie folgt aus dem Maßstab. Nach ihr richten sich der Schalter für Tests, die Gefahr der Räume und das Schild am Abstieg (Pakete 1 und 2).
- **Was der Front hilft, wächst nur leicht:** Erz und die Größe der Gefangenengruppen wachsen je Stockwerk nur leicht, nicht mit dem Faktor, ebenso alles andere, was der Front hilft, etwa die Stärke befreiter Offiziere und Kameraden. Sie wachsen je Stockwerk um denselben Betrag, nicht aufeinander aufbauend. Sonst wird aus „leicht“ über viele Stockwerke ein Vielfaches. Gefangene richten sich weiter nach dem Vorrat der Welt. Jede Tat hat eine feste Wirkung, etwa ein geschlossenes Portal, ein zerstörtes Lager oder ein Siegel. Ein stärkerer Held gewinnt Einfluss auf die Welt der Menschen, weil er mehr und schwerere Taten am Tag schafft, nicht weil jede Tat mehr bewirkt. An der Front begrenzt die Zeit: Er verteidigt einen Abschnitt am Tag, wie stark er auch ist.
- **Verteidigung im Maßstab** (Vorschlag, Frage 1): Bisher kommen am Durchbruch Wellen mit festen Werten, ein ganz gehaltener Durchbruch bringt 2 Energie, und der Schaden der Bogenschützen folgt aus ihrer Stärke im Strategie-Teil. Ein Held auf Augenhöhe ist aber in Stockwerk 5 etwa fünfmal so stark wie in Stockwerk 1, in Stockwerk 8 siebzehnmal. Dann wird die Verteidigung leicht, ein Tod in der Menschenwelt kommt kaum noch vor, und 2 Energie sind tief unten fast nichts. Deshalb rechnet der Verteidigungseinsatz im Maßstab des tiefsten Stockwerks, das der Held erreicht hat: Leben und Schaden der Dämonen, die Heilung je Welle als Anteil des Lebens und die Energie. Wie viele Dämonen kommen, bestimmt weiter die Stärke des Durchbruchs im Strategie-Teil. Die Salven der Bogenschützen treffen mit einem Anteil am Leben der Dämonen, nach ihrer Stärke. Die Vorschau zeigt die Gefahr wie ein Schild, gemessen an der Augenhöhe des Helden. In der Story kommen die Dämonen durch Portale, deren Anker im tiefsten Stockwerk des Helden liegen (Paket 10). Nach der Augenhöhe zu rechnen, machte die Verteidigung immer gleich schwer, was der Held auch tut. Nach dem tiefsten Stockwerk wird sie leichter für den, der gründlich räumt, und schwerer für den, der zu früh absteigt. Das ist ein weiterer Preis des frühen Abstiegs, und er trifft die Menschenwelt, wo ein Tod die Welt beendet.
- **Fortschritt über Welten:** Mit der Account-Stufe kommt der Held mit jeder Welt tiefer. Ein Anteil mehr Energie wirkt in jedem Stockwerk gleich und passt so zum Maßstab. Andere Boni der Account-Stufe wirken ebenfalls als Anteil, nicht als feste Werte, sonst verlieren sie mit jedem Stockwerk an Wert. Die Account-Erfahrung entsteht aus Meilensteinen, sonst nährte der Bonus auf die Energie sich selbst. Den Bonus bringt jede Stufe, eine Freischaltung nur manche. So bringt fast jede Welt eine Stufe und spürbaren Fortschritt. Weil sich jedes Stockwerk gleich spielt, wirkt der Bonus als Tempo, nicht als einmaliger Vorsprung: Mit doppelter Energie kommt der Held doppelt so schnell durch jedes Stockwerk und schafft in einer Welt doppelt so viele, solange nicht der Weg selbst bremst. Deshalb addieren sich die Zuschläge. So wächst die Zahl der Stockwerke je Welt gleichmäßig mit der Account-Stufe, und mit dem kleiner werdenden Zuschlag kommt der Held anfangs mit jeder Welt gut ein halbes Stockwerk tiefer, später langsamer, aber ohne Ende weiter. Bauten die Zuschläge aufeinander auf, wüchse der Faktor auf die Energie mit jeder Stufe um ein Vielfaches, und schon nach etwa 10 Welten reichte er für den ganzen Weg zum Fürsten (Platzhalter). Wie viele Stufen eine Welt bringt, wirkt aber ebenso stark wie die Formel: Bringt eine tiefe Welt mehr Meilensteine als eine flache, flacht der Fortschritt je Welt weniger ab, als die Formel zeigt. Die Überschlagsrechnung prüft beides zusammen.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Hölle wird nicht beim Start der Welt berechnet. Es zählen nur die Stockwerke, die der Held schon erreicht hat. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe, Offizier, Siegel, Abstieg | aus Weltseed, Stockwerk und Platz, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, gefallene Offiziere und Kameraden in Ketten, Ziele der Front | von der Welt bei Ereignissen platziert, die Kameraden zu Beginn aus dem Seed | ja |
| Zustand | Pforte, betreten, geräumt seit, gesehen, Hinweis, Siegel zerstört, Beute des letzten Todes | durch den Helden und die Zeit | ja |

- Gespeichert werden das Stockwerk des Helden, das tiefste erreichte, der Zustand der betretenen und der gesehenen Räume jedes erreichten Stockwerks und die Gefangenen, Offiziere und Kameraden, die schon in den Stockwerken darunter warten. Der feste Teil folgt aus dem Seed, deshalb bleibt der Spielstand auch mit vielen Stockwerken klein.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Was neu in Ketten kommt, landet unter dem tiefsten Stockwerk, das der Held erreicht hat. Verschleppte aus der Front kommen als neue Gruppen ins nächste Stockwerk, gefallene Offiziere und Kameraden in eines der beiden nächsten, bevorzugt abseits des direkten Wegs. Reicht die Hölle nicht so weit, landen sie im letzten Stockwerk. So bringt Bleiben keine neuen Gefangenen, und die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ zieht den Helden nach unten. Bedrohungen wie neue Anker kommen dagegen ins tiefste Stockwerk (Paket 10).
- Die Kameraden liegen schon vom Prolog an in Ketten, je einer in den ersten drei Tiefen, bevorzugt abseits des direkten Wegs. Stockwerk und Raum folgen aus dem Seed der Welt, der erste liegt in den ersten drei Stockwerken. So findet ein neuer Spieler ihn schon in den ersten Welten, und jeder weitere zeigt, wie weit er gekommen ist. Fällt ein befreiter Kamerad an der Front, kommt er wie ein gefallener Offizier unter den Helden.
- Offiziere gehören zum festen Teil eines Raums, wie Erz und Siegel, einer je Stockwerk, bevorzugt abseits des direkten Wegs. Bisher würfelt jeder Raum beim Betreten, ob dort einer liegt. Weil es Funde je Stockwerk nur einmal gibt, braucht es eine feste Zahl.
- Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.

### Paket 5: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Kamerad, Offizier, viele Gefangene, Siegel und guten Gegenstand. Den Abstieg und die Ziele der Front kennt der Held ohnehin.
- Ihre Reichweite in Räumen steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Die Schwellen wachsen mit dem Stockwerk, als Anteile der Punkte, die ein Held auf Augenhöhe dort hat (Paket 3). So sieht ein Held auf Augenhöhe in jedem Stockwerk gleich weit, und wer zu früh absteigt, sieht weniger. Die Regel, dass jede Höllentiefe eine Stufe kostet, entfällt. Mit festen Schwellen sähe ein Held tief unten immer alles.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach, ist stärker und größer und wahlweise anders gefärbt. Neues Verhalten hat sie nicht. Dieselbe Regel gilt für Verstärkung, Überfälle und die Wellen des Rituals.
- Jede Stufe ist aus der Spielkamera zu unterscheiden.
- Die Stufen zählen im Maßstab des Stockwerks. Stufe 1 ist der gewöhnliche Gegner des Stockwerks, mit dem Maßstab wachsen seine Werte, nicht seine Größe. Höhere Stufen entstehen nur durch einen hohen Zufallsfaktor und durch die Aufmerksamkeit. Zählten die Stufen in fester Stärke, bräuchte ein Raum in Stockwerk 21 Gegner der Stufe 12, über siebenmal so groß. Dass die Hölle stärker wird, zeigen das Licht der Tiefe, die Zahlen und später neue Gegnerarten.
- Neue Gegnerarten je Tiefe und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e. Zuerst kommen Flugdämon, Belagerungsdämon und Beschwörer. Was der Beschwörer ruft, zählt zur Obergrenze ([Plan für Animationen und Figuren](plan-animationen.md)).
- **Vielfalt, wo die Spieler sind:** Die erste neue Dämonenart erscheint schon in Tiefe 1, ab Stockwerk 4. Tiefe 2 und 3 bringen je eine weitere, so verteilen sich die drei geplanten auf die drei Tiefen. Tiefe 2 erreicht ein Spieler, der in der ersten Welt bis Stockwerk 2 oder 3 kommt, erst nach etwa neun bis elf Account-Stufen, also nach neun bis elf Welten und 30 bis 50 Stunden. Bis dahin sähe er sonst nur die vier Gegnerarten von heute und einen Wächter.

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund oder Siegel, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf einen Kameraden, falls einer in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Hinweise zeigen ins Stockwerk des Helden. Ein Hinweis auf einen Kameraden in einem tieferen Stockwerk erscheint erst nach dem Abstieg auf der Karte, wird aber vorher angekündigt.
- Ein Hinweis bleibt, bis der Raum geräumt ist.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).
- Hilft später auch die Stimme beim Finden, zeigt sie nur Siegel und Artefakte, also was ihrem Herrn gegen den Fürsten dient, nie Gefangene oder Kameraden (Spielkonzept, Abschnitt 4). Vorschlag: Ihre Hinweise zählen zu den höchstens drei offenen.

### Paket 8: Ansicht der Höllenkarte

- **Am Thron:** das Stockwerk des Helden mit Eingang, Pforte, Abstieg, Hinweisen, gesehenen Funden, Zielen der Front, der Beute des letzten Todes und der Zahl der Siegel, offen und zerstört. Dort wählt der Held seinen Einstieg und, gegen Tage, ein anderes erreichtes Stockwerk. Die Ansicht zeigt auch die Thronkraft und wann sie für den nächsten Einsatz reicht, aber erst ab dem Stockwerk, in dem sie wirkt.
- **Im Einsatz:** dieselbe Karte mit dem Raum des Helden. Hier wählt er auch das Ziel, wenn er durch bekannte Räume zurückgeht.
- Ein Stockwerk passt nicht ganz auf den Bildschirm. Die Karte lässt sich verschieben und zeigt die Umgebung des Helden größer.

### Paket 9: Siegel und Fürst

„Siegel“ ist ein Arbeitsname.

- **Lage:** In jedem Stockwerk liegen einige Siegel, bevorzugt abseits des direkten Wegs. Die Karte zeigt, wie viele es gibt. Wo sie liegen, zeigen Sicht, Höllensicht und Hinweise.
- **Zerstören:** Ein Siegel steht in einem bewachten Raum. Es zu zerstören löst Alarm aus: Die Aufmerksamkeit steigt sprunghaft. So setzen Siegel die Aufgabe „Infrastruktur zerstören“ aus der Story um (Spielkonzept, Abschnitt 4). Anders als ein Artefakt muss der Held nichts heimtragen: Ein zerstörtes Siegel zählt sofort, auch wenn er danach stirbt.
- **Wirkung im Endkampf:** Jedes zerstörte Siegel schwächt den Fürsten.
- **Wirkung vorher:** Jedes zerstörte Siegel bremst das Budget des Fürsten für neue Portale. So helfen Siegel schon in den vielen Welten, in denen der Held den Fürsten nie erreicht.
- **Verpasst:** Nach dem Abstieg erreicht der Held die Siegel des Stockwerks darüber nur noch über den Weg zurück.
- **Über die Welten:** Ein zerstörtes Siegel zählt nur in seiner Welt. Es bindet die Macht des Fürsten an diese Welt, und fällt sie, gehört sie wieder ihm. Summierten sich Siegel über die Welten, käme der Sieg aus Ausdauer statt aus Können (Risiken).
- **Taten:** Auch die übrigen Taten schwächen den Fürsten, etwa geschlossene Portale und geborgene Artefakte. Die Mindestzahl an Taten entfällt.
- **Fürst:** Er wartet im letzten Stockwerk der letzten Tiefe, das sonst Räume hat wie jedes andere. Vorschlag: Sein Raum liegt dort, wo in anderen Stockwerken der Abstieg liegt. Der Held greift ihn an, so oft er will, ein verlorener Kampf zählt wie ein Tod. Festfahren kann er sich nicht, denn das Stockwerk bleibt begehbar. Im Endkampf beginnt der Fürst aus Hochmut nicht mit voller Kraft, bis er die Hälfte des Lebens verloren hat, das ihm nach den Siegeln bleibt. Der Wechsel ist deutlich zu sehen und zu hören (Spielkonzept, Abschnitt 5).
- **Stufen des Fürsten:** Über die Welten wird der Held für den Fürsten nach einem Drittel des Wegs zu ihm zum Ärgernis, nach zwei Dritteln zur Bedrohung (Spielkonzept, Abschnitt 7). In Version 1 liegen die Schwellen am Anfang von Tiefe 2 und 3, bei Stockwerk 8 und 15. Eine erreichte Stufe fällt nie zurück. Bringt eine Erweiterung neue Tiefen, wandert nur die nächste Schwelle nach unten.
- **Durchrushen:** Wer die Siegel auslässt, spart Tage und trifft auf einen Fürsten fast in voller Stärke. Unterwegs kann er Räume durchlaufen, statt sie zu räumen. Die Wächter am Abstieg und den Fürsten muss er besiegen. So zählt Können auf dem Weg und in jedem Kampf, auf den es ankommt.

### Paket 10: Ziele der Front im Stockwerk

- Die Anker offener Portale und die Lager des Nachschubs der Dämonen liegen als Ziele im tiefsten Stockwerk, das der Held erreicht hat, wenn sie entstehen. Die Karte zeigt sie von Anfang an, denn die Lage an der Front ist bekannt.
- Zerstört der Held einen Anker, schließt sich sein Portal. Zerstört er ein Lager, schwächt das den Aufmarsch seines Abschnitts. Beides löst Alarm aus wie ein Siegel.
- Öffnet der Fürst ein neues Portal, erscheint sein Anker im tiefsten Stockwerk des Helden. Mit dem Abstieg bleiben offene Anker zurück, ihre Portale bleiben offen. Wer zu früh absteigt, hat dadurch Nachteile in der Oberwelt, und das lässt sich nur teuer rückgängig machen: über den Weg zurück, der Tage kostet, oder spät durch einen Angriff des Heeres, der lange sinnlos ist (Spielkonzept, Abschnitt 5). Das Schild am Abstieg zeigt die offenen Anker.
- Ein Lager besteht nur, solange sein Aufmarsch besteht. Es entsteht im tiefsten Stockwerk des Helden und verschwindet mit dem Aufmarsch, auch wenn der Held inzwischen abgestiegen ist. Ein zurückgelassenes Lager kostet also nur den laufenden Aufmarsch, ein zurückgelassenes Portal bleibt bis zum Ende der Welt offen.
- Artefakte liegen als Fund in Räumen und zählen erst, wenn der Held sie heimbringt.
- Damit liegen alle Aufgaben aus der Story im Stockwerk: Infrastruktur zerstören (Siegel), Nachschub stören (Lager), Dämonen ausschalten (Wächter), Artefakte bergen und Energie gewinnen. In der Hölle gibt es nur noch eine Art Einsatz, und der Held wählt sein Ziel auf der Karte. Das ersetzt die Kette mit Zeitlimit, die das Spielkonzept für das Schließen eines Portals vorgeschlagen hatte (Abschnitt 4).

## Platzhalter

Einfache Startwerte, die nur die Größenordnung treffen sollen.

| Wert | Platzhalter | Grund |
|---|---|---|
| Größe eines Stockwerks | 12 Räume breit, 8 tief. Der Eingang liegt mitten am Südrand, der Abstieg in einem zufälligen Raum am Nordrand. | Der direkte Weg sind 7 bis 13 Räume, also ein bis zwei Einsätze. Wer bleibt, hat 96 Räume. |
| Wächter | ein Elitegegner am Abstieg jedes Stockwerks, in den Stockwerken 7 und 14 ein Tiefenwächter mit doppelter Stärke | Der Tiefenwächter ist der große Kampf am Ende einer Tiefe. |
| Tiefen und Stockwerke | entschieden für Version 1: 3 Tiefen mit je 7 Stockwerken. Tiefe 1 hat die Stockwerke 1 bis 7, Tiefe 2 die Stockwerke 8 bis 14, Tiefe 3 die Stockwerke 15 bis 21. In Stockwerk 21 wartet der Fürst. | Mit den Platzhaltern der Account-Stufe liegt der Fürst nach rund 75 Welten in Reichweite. Mehr Stockwerke kosten kaum Arbeit, denn sie entstehen aus dem Seed, und die Stockwerke einer Tiefe teilen Licht und Nebel. Abwechslung innerhalb einer Tiefe bringen Gegnerstufen und neue Dämonen. Das fertige Spiel hat deutlich mehr Tiefen. |
| Grundstärke | Stockwerk 1 im Mittel 6, jedes weitere × 1,5 | Stockwerk 1 entspricht den ersten drei Reihen von heute. Stockwerk 8, das erste von Tiefe 2, liegt bei etwa 100, Stockwerk 15 bei etwa 1750, Stockwerk 21 bei etwa 20 000. |
| Ertrag | Energie und Grundwert der Gegenstände × 1,5 je Stockwerk, wie die Grundstärke | ein Maßstab |
| Was der Front hilft | Erz, Größe der Gefangenengruppen und Stärke befreiter Offiziere und Kameraden: in Stockwerk 1 wie heute, jedes weitere Stockwerk 10 % des Werts von Stockwerk 1 mehr | leicht steigend. Stockwerk 8 bringt 1,7-mal so viel wie Stockwerk 1, Stockwerk 21 das Dreifache. Bauten die 10 % aufeinander auf, wäre es dort fast das Siebenfache und in Stockwerk 50 über das Hundertfache. Mit × 1,5 wäre es schon in Stockwerk 8 das Siebzehnfache. |
| Zufallsfaktor | 0,5 bis 1,5. Räume mit wichtigem Fund, Siegel oder Ziel der Front 1,0 bis 1,5 | Leichte Räume gibt es in jedem Stockwerk, wichtige Ziele kosten etwas. |
| Gefahr | gering unter dem 0,8-Fachen der Grundstärke auf Augenhöhe des Helden, hoch über dem 1,2-Fachen. Im ersten Ticket des Kerns, auf der heutigen Karte, gemessen am Mittel der Reihe. Vorschlag: Kommt die Sicht nach dem Maßstab des Helden, entfällt diese Zwischenregel (Frage 2). | Drei klare Stufen |
| Aufmerksamkeit | wie heute: +1 je Minute im Einsatz, Verstärkung alle 15 Sekunden im Kampf. Null mit jedem Einsatz und jedem Abstieg. Ihre Stärke wächst wie die Räume um × 1,5 je Stockwerk. | besteht schon (T48) und wirkt so in jedem Stockwerk gleich |
| Tage je Einsatz | 1, in jeder Tiefe | Tag und Einsatz fallen zusammen, wie beim Fokus. |
| Thronkraft | 1 Punkt je Tag, sie sammelt sich. Ein Einsatz kostet in den Stockwerken 1 und 2 einen Punkt, ab Stockwerk 3 je Stockwerk 0,25 mehr: Stockwerk 3 kostet 1,25, Stockwerk 6 kostet 2, Stockwerk 8 kostet 2,5, Stockwerk 21 kostet 5,75. | In Stockwerk 3 geht der Held an vier von fünf Tagen hinunter, in Stockwerk 6 an jedem zweiten, in Stockwerk 21 etwa an jedem sechsten. Der Preis steigt je Stockwerk um höchstens ein Viertel, der Ertrag um die Hälfte. |
| Thronstufe | senkt den Preis um 0,25, nie unter 1, und kostet viermal so viel Energie wie die nächste Heldenstufe. | Jede Thronstufe gleicht ein Stockwerk aus. Mit sechs Stufen geht der Held auch in Stockwerk 8 jeden Tag hinunter, mit 19 in Stockwerk 21. Zum Preis einer Heldenstufe kosteten die sechs in Stockwerk 8 weniger als ein Stockwerk an Stärke und brächten zweieinhalbmal so viele Einsätze, der Thron lohnte also fast immer. Zum vierfachen Preis kosten sie fast drei Stockwerke an Stärke, und der Thron lohnt sich erst, wenn noch einige Stockwerke vor dem Helden liegen. |
| Weg zurück | 1 Tag ohne Held je Stockwerk, hinauf wie hinunter | Ein Stockwerk hinauf und zurück kostet zwei Tage, dazu die Einsätze oben: teuer genug, damit der Abstieg zählt, bezahlbar für einen echten Fehler. |
| Neu besetzt | nach 8 Einsätzen des Helden in der Hölle, danach nur Energie | etwa so lange, wie ein halbes Stockwerk dauert. Nach 8 Spieltagen gezählt, wären es in Stockwerk 15, wo ein Einsatz ohne Thronstufen 4,25 Punkte Kraft kostet, keine zwei Einsätze. |
| Überfall | 15 % je Raum, den der Held erneut betritt, mehr mit der Aufmerksamkeit. Ein Überfall ist eine Gruppe, halb so stark wie ein mittlerer Raum des Stockwerks, dazu die Aufmerksamkeit. | Zurückgehen ist möglich, aber nicht sicher. |
| Durchlaufen | Das Tor öffnet sich nach 30 Sekunden im Raum, nicht am Abstieg. | Gegen Verstärkung so lange zu überleben verlangt Können. |
| Siegel | 2 je Stockwerk, also 42 in den 21 Stockwerken. Jedes senkt Leben und Schaden des Fürsten und den Zuwachs seines Budgets um 5 % des Rests. Zerstören hebt die Aufmerksamkeit um 5. | Die 14 Siegel aus Tiefe 1 senken beides um gut die Hälfte, alle 42 um 88 %. Addiert ergäben 42 Siegel 210 %. Wer in den ersten Welten bis Stockwerk 2 oder 3 kommt und unterwegs alle Siegel zerstört, bremst neue Portale um etwa ein Fünftel bis ein Viertel. |
| Ziele der Front | ein Anker je offenem Portal, ein Lager je Abschnitt mit starkem Aufmarsch. Zerstören hebt die Aufmerksamkeit um 5. | Ein Ziel kostet etwa so viel wie ein Siegel. |
| Gefangene | in jedem vierten Raum wie heute. In Stockwerk 1 sind drei von vier Gruppen klein (8 % des Vorrats), jede vierte ist groß (24 %). | Das Mittel bleibt dort bei 12 %. |
| Offiziere | einer je Stockwerk, im festen Teil eines Raums | In den ersten Welten liegen so zwei bis drei in Reichweite. |
| Kameraden | drei, je einer in den ersten drei Tiefen. Der erste liegt in den Stockwerken 1 bis 3. | wie die drei Marken am Gürtel der Montur. Den ersten findet ein neuer Spieler früh, den dritten erst nach mehreren Dutzend Welten. |
| Gegenstand | in 8 % der Räume | etwa so viele je Welt wie heute |
| Heldenstufe | hebt Leben und den Schaden von Schlägen und Zaubern um 5 % und kostet 5 % mehr Energie als die vorige | Gut acht Stufen gleichen ein Stockwerk aus, und ihre Kosten wachsen so schnell wie der Ertrag. |
| Verteidigung | Vorschlag: im Maßstab des tiefsten Stockwerks, das der Held erreicht hat. Ein ganz gehaltener Durchbruch bringt in Stockwerk 1 wie heute 2 Energie, jedes weitere × 1,5 (Frage 1). | Die Energie wächst wie der Ertrag der Hölle, so bleibt auch tief unten ein Tag an der Front etwas wert. |
| Höllensicht | Reichweite 2, wenn die Macht 10 % der Punkte eines Helden auf Augenhöhe erreicht, 3 ab 25 %, 4 ab 45 %. Boni der Ausrüstung zählen mit. | Wer seine Punkte gleichmäßig verteilt, sieht 3 Räume weit, wer auf Macht setzt, 4. Wer zu früh absteigt, sieht weniger. |
| Obergrenze | 10 Gegner beim Betreten, 14 mit Verstärkung. Stufe 2 zählt doppelt, Stufe 3 vierfach, je Stufe 20 % größer. Ihre Stärke zählt im Maßstab des Stockwerks. | Hält Räume übersichtlich und die Bildrate stabil. Höhere Stufen bringen dann vor allem Zufallsfaktor und Aufmerksamkeit. |
| Hinweise | höchstens 3 offen | Hinweise bleiben besonders. |
| Account-Stufe | keine Obergrenze. Stufe 1 bringt 30 % mehr Energie, jede weitere 97 % des vorigen Zuschlags, aber nie weniger als 2 %. Die Zuschläge addieren sich, nach drei Stufen sind es also 30 + 29 + 28 = 87 % mehr. Jede Stufe kostet gleich viel Account-Erfahrung. Dazu etwas Startenergie und eine Freischaltung mit jeder vierten Stufe, solange es neue gibt. | Weil sich jedes Stockwerk gleich spielt, schafft der Held mit dem Faktor auf die Energie entsprechend mehr Stockwerke je Welt. Mit etwa 15 Einsätzen in der Hölle je Welt und einer Stufe je Welt kommt er in der ersten Welt bis Stockwerk 2 oder 3, danach mit jeder Welt anfangs gut ein halbes Stockwerk tiefer, um Stufe 30 ein Viertel und ab Stufe 90 ein Fünfundzwanzigstel, ohne Ende. Den Fürsten in Stockwerk 21 erreicht er so nach rund 75 Welten. Bauten die Zuschläge aufeinander auf, hätte er nach 10 Stufen zehnmal so viel Energie und erreichte den Fürsten schon nach rund 11 Welten. Längere Welten verkürzen den Weg, die Thronkraft verlängert ihn, weil der Held tief unten seltener hinunterkann. |

## Balance und Zahlenmodell

Die Werte folgen später. Sie richten sich dann nach drei Richtwerten:
- **Tempo im Stockwerk** (entschieden): Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste, das sind sieben bis acht Einsätze. Wer schwächer spielt, räumt mehr und verliert Tage an der Front. Wer gut spielt, steigt früher ab und ersetzt fehlende Stärke durch Können. Das gilt ohne den Zuschlag der Account-Stufe, mit ihm ist der Held entsprechend früher bereit.
- **Tempo über Welten** (Vorschlag): In der ersten Welt kommt ein mittlerer Held bis Stockwerk 2 oder 3, mit jeder weiteren Welt anfangs gut ein halbes Stockwerk tiefer, später langsamer. Den Zuwachs bringt vor allem der Bonus der Account-Stufe auf die Energie. Mit den 21 Stockwerken von Version 1 braucht der Weg zum Fürsten so mehrere Dutzend Welten, mit den Platzhaltern etwa 75, und auch danach steigt die Siegchance nur langsam.
- **Länge einer Welt** (Vorschlag): Die erste Welt bleibt bei etwa 20 Einsätzen, also zwei bis vier Stunden (Spielkonzept, Abschnitt 7). Weil ein Einsatz in der Hölle jetzt einen Tag kostet statt bis zu drei, muss die Front dafür in etwa 20 bis 25 Tagen entscheiden statt in 35 bis 40. Spätere Welten dauern länger, weil der Held länger durchhält. Tief unten geht er aber seltener hinunter, und ein Tag ohne Einsatz kostet kaum echte Zeit. So bleiben auch sie bei vier bis sechs Stunden.

Die Rechnung hinter der Account-Stufe gilt nur, wenn Stufen die Stärke des Helden tragen. Tragen Gegenstände einen großen Teil, bringt der Zuschlag auf die Energie weniger, und der Fürst rückt später in Reichweite. Die Überschlagsrechnung legt deshalb fest, welchen Anteil Stufen und Gegenstände an der Stärke haben.

Zwei Dinge verschieben das Tempo zusätzlich. Weil Attributpunkte als Anteil wirken, wächst ein Held auf Augenhöhe je Stockwerk um mehr als das 1,5-Fache, in den ersten Stockwerken um gut das Doppelte, in Stockwerk 20 noch um knapp das 1,6-Fache. Die Überschlagsrechnung stimmt deshalb den Anteil je Punkt und den Zuwachs je Stufe gemeinsam ab. Startenergie kauft zu Beginn einer Welt Heldenstufen und wirkt so als Vorsprung: Mit den 12 Energie je Account-Stufe aus dem Zahlenmodell wäre ein Held mit Account-Stufe 30 zu Beginn schon stark genug für Stockwerk 6. Sie bleibt deshalb klein.

Mit dem Maßstab (Paket 3) gelten diese Verhältnisse in jedem Stockwerk. Abzustimmen sind dann vor allem der Faktor je Stockwerk, der Ertrag eines Stockwerks im Verhältnis zu diesem Faktor und das Wachstum der Front.

Das Zahlenmodell ist vorerst nachrangig, weil sich am Konzept noch viel ändert. Später braucht es diese Umbauten: das Stockwerk des Helden statt einer gewählten Tiefe, Ziele im Stockwerk statt Arten von Einsätzen, die Schwächung des Fürsten statt einer Mindestzahl an Taten, einen Tag je Einsatz ohne Kosten für Übergänge, die Thronkraft statt der Regeneration, den Weg zurück, das Ende der Welt durch einen Tod in der Menschenwelt, einen Maßstab je Stockwerk und eine Folge von Welten, in der die Account-Stufe einer Welt die nächste beschleunigt. Die Freischaltung „günstigere Übergänge“ entfällt. Der Zielwert „Siegchance auf der höchsten Stufe“ braucht eine feste Stufe, denn eine höchste gibt es nicht mehr. Welche, folgt mit der Balance.

## Reihenfolge

Ein kleiner spielbarer Kern entsteht, bevor das Konzept ganz steht. Viele Entscheidungen lassen sich erst im Spiel beurteilen, etwa ob die Abwägung zwischen Absteigen und Bleiben trägt, wie groß ein Stockwerk sein soll und wie stark die Aufmerksamkeit drückt. Was der Kern zeigt, fließt ins Konzept zurück. Seine Tickets entstehen nach der Prüfung dieses Plans, und ein großer Schub arbeitet sie ab. Das Spielkonzept ist dafür bereinigt. Sobald das Konzept steht, prüft vor Schritt 2 eine kleine Überschlagsrechnung die Verhältnisse von Stockwerk, Ertrag, Thronkraft, Account-Stufe und Front. Wechselwirkungen wie die zwischen dem Preis der Tiefe und dem Ertrag zeigen sich erst in Zahlen, das volle Zahlenmodell braucht es dafür nicht. Danach grob:
1. Kern in fünf Tickets, nach jedem spielbar. Seine Regeln kommen hinter einen Schalter.
   - Sicht auf die Nachbarräume mit zufälliger Schwierigkeit und zwei Größen von Gefangenengruppen, auf der heutigen Karte. Dort multipliziert der Zufallsfaktor die heutige Stärke der Reihe, und die Gefahr misst sich am Mittel der Reihe.
   - Stockwerke mit Eingang, Abstieg und Wächter, auch mehrmals in einem Einsatz, dazu der Maßstab je Stockwerk, auch für Heldenstufen, Punkte und Gegenstände (Paket 3), und ein Tag je Einsatz. Ab hier misst sich die Gefahr an der Augenhöhe des Helden. Der feste Teil eines Raums folgt aus dem Seed, ein Stockwerk sieht also bei jedem Einsatz gleich aus. Ein Tod kostet dann schon nur noch die halbe getragene Beute, ohne eigene Energie und ohne Tage. Die Beute am Todesort folgt mit Schritt 2. Ein Schalter für Tests startet eine Welt in einem gewählten Stockwerk mit einem Helden auf Augenhöhe. Den Abstieg speichert das Spiel sofort.
   - Zustand der Räume im Spielstand: Geräumte Räume bleiben geräumt, Funde gibt es nur einmal, und Offiziere liegen fest. Alva, bisher die einzige Kameradin, liegt fest in einem Raum der Stockwerke 1 bis 3.
   - Pforte: Einstieg am Eingang oder dort, wo zuletzt die Rückkehr gelang.
   - Ansicht der Höllenkarte am Thron und im Einsatz.

   Vorschlag (Frage 2): sechs Tickets in anderer Reihenfolge. Das zweite Ticket ist für einen Schritt zu groß, und das erste baut eine Gefahr auf der heutigen Karte, die das zweite gleich wieder ersetzt. Weil der Inhaber erst nach dem ganzen Kern spielt, zählt die Reihenfolge im Schub nur für die Arbeit:
   1. Stockwerke mit Eingang, Abstieg und Wächter, auch mehrmals in einem Einsatz. Räume im Maßstab des Stockwerks mit Zufallsfaktor, ihr fester Teil aus dem Seed. Ein Tag je Einsatz, der neue Tod und der sofort gespeicherte Abstieg.
   2. Maßstab des Helden: Heldenstufen, Werte und Punkte, Grundwert der Gegenstände, Augenhöhe, der Verteidigungseinsatz im Maßstab (Frage 1) und der Schalter für Tests.
   3. Sicht auf die Nachbarräume mit der Gefahr nach Augenhöhe und zwei Größen von Gefangenengruppen. Die Zwischenregel auf der heutigen Karte entfällt.
   4. Zustand der Räume im Spielstand.
   5. Pforte.
   6. Ansicht der Höllenkarte.

   Tickets des Inhabers für Assets laufen im selben Schub mit, denn sie ändern keine Regeln. Danach spielt der Inhaber mindestens eine Welt.
2. Thronkraft mit Thronstufen, bekannte Räume mit Überfällen, Durchlaufen, neue Besetzung und Beute am Todesort.
3. Siegel mit Alarm und Budget des Fürsten.
4. Ziele der Front im Stockwerk.
5. Obergrenze, Gegnerstufen und Tiefenwächter.
6. Zweite Wirkung der Attribute und Höllensicht.
7. Hinweise aus Befreiten.
8. Weg zurück in erreichte Stockwerke.

Die Aufmerksamkeit besteht schon (T48), ihr Wachstum je Stockwerk kommt mit den Stockwerken. Der Raum des Fürsten und seine Schwächung kommen mit dem Endkampf. Der Fortschritt über Welten braucht die Account-Stufe (Teil 4e, Punkt 3), die Hölle selbst hängt nicht an ihr.

## Nicht enthalten

- Werte, Zielkurve der Fähigkeiten und das Zahlenmodell. Hier stehen nur Richtwerte.
- Weitere Tiefen über die ersten drei hinaus.
- Neue Gegnerarten und eigenes Verhalten je Stufe (Teile 4b und 4e).
- Der Umbau der Talente.
- Rekorde am Ende einer Welt, das Angebot zum Aufgeben und die Account-Erfahrung, sie gehören zur Account-Stufe (Teil 4e).
- Der Prolog in der Hölle und der Endkampf gegen den Fürsten (Teil 4e, Punkt 6).
- Story, Stimme und Namen. Sie stehen im Spielkonzept und in der Story.
- Figuren und Animationen, auch die am Durchbruch. Sie stehen im [Plan für Animationen und Figuren](plan-animationen.md).
- Der Angriff in der Menschenwelt, er gehört zu Teil 4d.
- Tod und Rückzug in der Menschenwelt, sie gehören zum Verteidigungseinsatz und zum Ende einer Welt ([Plan für Teil 4d](plan-teil-4d.md), Risiken, und Teil 4e, Punkt 3).
- Weitere Räume mit eigenen Aufgaben, weitere Einstiege und das Lauschen am Thron als Quelle der Aufklärung.

## Abnahme

Nach dem Kern prüft der Inhaber zuerst nur, was der Kern schon kann:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Er wägt ab, ob er absteigt oder die Funde abseits des Wegs holt, und spürt, ob er zu früh oder zu spät abgestiegen ist.
- Der Wächter am Abstieg fühlt sich wie ein Kampf an, auf den er sich vorbereitet.
- Ein Tod kostet spürbar, obwohl er nur die getragene Beute kostet.
- Mit dem Schalter für Tests spielt sich ein Stockwerk auf Augenhöhe wie jedes andere, nur mit größeren Zahlen.

Nach allen Schritten spielt der Inhaber mindestens eine Welt:
- Er wählt Ausgänge wegen eines gesehenen Funds und wegen der Gefahr.
- Er wägt in jedem Stockwerk ab, ob er absteigt oder Funde, Siegel und Ziele der Front abseits des Wegs holt.
- Er entscheidet bewusst, ob er für offene Anker bleibt oder sie zurücklässt.
- Er spürt, ob er zu früh oder zu spät abgestiegen ist, und macht es in der nächsten Welt anders.
- Den Weg zurück nimmt er nach einem echten Fehler, nicht aus Gewohnheit.
- Er spürt, wie die Aufmerksamkeit im Einsatz steigt, und plant seine Rückkehr danach.
- Er wählt zwischen Eingang und Pforte bewusst.
- Er wägt ab, ob er Energie in eine Heldenstufe oder in den Thron steckt.
- Tage ohne Einsatz in der Hölle fühlen sich nicht wie leeres Warten an.
- Nach einem Tod holt er seine Beute zurück oder verliert sie beim Versuch.
- Der Wächter am Abstieg fühlt sich wie ein Kampf an, auf den er sich vorbereitet.
- Der Tiefenwächter am Ende einer Tiefe fühlt sich wie ein Meilenstein an.
- Durchlaufen hilft einem guten Spieler mit schwachem Helden, ersetzt aber nicht das Räumen.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier, einem Kameraden oder einem Siegel.
- Die Befreiung eines Kameraden fühlt sich auch in späteren Welten besonders an.
- Wie tief er kommt, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hoher Aufmerksamkeit bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Zug nach unten:** Ein Held auf Augenhöhe holt aus jedem Stockwerk etwa gleich viel Energie. Wachsen Energie und Gegenstände langsamer als die Stärke der Räume, lohnt kein Abstieg. Wachsen sie deutlich schneller, lohnt jeder sofort. Den Ausschlag sollen bessere Gegenstände und neue Funde geben.
- **Preis der Tiefe gegen Ertrag:** Steigt der Preis je Stockwerk schneller als der Ertrag, bringt ein tieferer Einsatz je Tag weniger Energie, und der Held bliebe oben. Der Platzhalter hält den Preis deshalb deutlich unter dem Ertrag. Ohne Thronstufen kostete ein Einsatz in Stockwerk 50 trotzdem 13 Punkte. Deshalb gleicht jede Thronstufe ein Stockwerk aus.
- **Große Zahlen:** Bei × 1,5 je Stockwerk sind die Räume schon in Version 1 im 21. Stockwerk über 3000-mal so stark wie im ersten. Das trägt nur mit einem Maßstab, in dem alles, was den Helden stärker macht, im selben Maß wächst. Deshalb heben Heldenstufen die Grundwerte um einen Anteil und werden um denselben Anteil teurer, und alles, was Held und Hölle vergleicht, rechnet im Maßstab. Die Zahlen werden dabei groß, in Stockwerk 50 gehen sie in die Milliarden. Die Anzeige braucht dann Kurzformen wie Mio. und Mrd.
- **Eine Hölle für alle Welten:** Zählte ihr Zustand über die Welten, begänne ein neuer, schwacher Held tief unten, und zerstörte Siegel summierten sich. Nach zehn Welten mit je etwa fünf Siegeln hätte der Fürst nur noch 8 % seiner Kraft, und der Sieg käme aus Ausdauer statt aus Können. Deshalb beginnt jede Welt in einem neuen Gebiet, und ein Siegel zählt nur in seiner Welt.
- **Der Held entscheidet die Front allein:** Wüchse sein Einfluss mit seiner Stärke, entschiede er nach einigen Stockwerken die Front allein, und die Welt wäre doch zu gewinnen. Dagegen stehen Erz und Verstärkung, die nur leicht wachsen, und Taten mit fester Wirkung.
- **Längere Welten:** Ein Einsatz in der Hölle kostet nur noch einen Tag statt bis zu drei. Ohne Anpassung spielt der Held in der ersten Welt mehr Einsätze, bis die Front fällt, und sie dauert länger als zwei bis vier Stunden. Die Front muss dafür in weniger Tagen entscheiden. Spätere Welten hält die Thronkraft im Rahmen (Richtwerte).
- **Gesammelte Kraft:** Die Thronkraft sammelt sich ohne Grenze. Wer früh viele Tage verteidigt, kann später tief unten öfter hinunter. Das ist eine Wahl, kein Fehler. Wird es zum Trick, bekommt die Kraft eine Obergrenze.
- **Leere Tage:** Ohne Durchbruch gibt es an einem Tag ohne Einsatz in der Hölle nichts zu tun. Das kostet kaum echte Zeit, kann sich aber wie Warten anfühlen, gerade wenn der Spieler lieber in die Hölle will.
- **Billiger Tod:** Ohne Tage und eigene Energie kostet ein Tod weniger als heute. Leichtsinn bremsen die Beute am Todesort, die Gefangenen in Ketten, die Pforte, die sich nur mit einer gelungenen Rückkehr öffnet, und tief unten die verbrauchte Thronkraft. Eine Welt trägt dann deutlich mehr als die vier bis sechs Tode aus dem Spielkonzept (Abschnitt 6), wie es zu einem Soulslike passt.
- **Zurückgelassene Portale:** Jedes Portal, dessen Anker der Held zurücklässt, speist die Front bis zum Ende der Welt. Ein früher Abstieg kann so eine Welt entscheiden, gerade wenn der Fürst kurz davor ein Portal geöffnet hat. Das ist gewollt. Dagegen stehen das Schild am Abstieg, der Weg zurück und spät ein Angriff des Heeres (Paket 10).
- **Weg zurück als Normalfall:** Ist er billig, holt jeder nach, was er zurückgelassen hat, und der Abstieg verliert sein Gewicht. Er muss deshalb spürbar kosten: Tage ohne Held, die Pforte und den Weg durch neu besetzte Räume. Reicht das nicht, geht er je Stockwerk nur einmal.
- **Dieselben Kameraden in jeder Welt:** In jeder Welt liegen dieselben Kameraden in Ketten. Wer sie zum zwanzigsten Mal befreit, spürt den Fund kaum noch. Dagegen stehen ihr Raum, der in jeder Welt ein anderer ist, und die Story: Von den Menschen erinnert sich nur der Held an frühere Welten, für die Kameraden ist jede Befreiung die erste. Erzählt jede Befreiung ein Stück ihrer Geschichte weiter, wird die Wiederholung zum Fortschritt, das kostet aber Text.
- **Durchlaufen als Normalfall:** Die Zeit, nach der sich ein Tor öffnet, muss länger sein, als ein Held zum Räumen braucht, der den Raum räumen kann. Sonst wird Durchlaufen der übliche Weg, und neu besetzte Räume und die Pforte verlieren ihren Wert.
- **Flucht nach vorn:** Weil der Abstieg die Aufmerksamkeit auf null setzt, lohnt er sich gerade dann, wenn sie hoch ist. Dagegen steht der Wächter: Wer vor der Aufmerksamkeit flieht, kämpft gegen ihn mit voller Aufmerksamkeit. Wer vorsichtig ist, hält sein Ritual vor dem Raum des Wächters und tritt ihm am nächsten Tag von der Pforte aus frisch entgegen. Das ist gewollt, so bereitet er sich auf den Kampf vor.
- **Bleiben kostet nur Tage:** Weil die Aufmerksamkeit jeden Tag bei null beginnt und die Tiefe keine Energie kostet, machen nur die Front und die Funde, die es je Stockwerk nur einmal gibt, das Bleiben teuer. Reicht das nicht, kommen die halbe Energie neu besetzter Räume und das Minimum der Aufmerksamkeit aus der Reserve.
- **Langer Weg zum Rekord:** Jede Welt beginnt bei Stockwerk 1. Mit vielen Stockwerken wird der Weg zurück zum Rekord in jeder Welt länger. Mit dem Rekord 18 liegen 17 Wächter vor neuem Gelände, und ohne Thronstufen kosten die Einstiege bis dahin zusammen 47 Punkte Kraft, wenn der Held je Stockwerk einmal einsteigt. Mehrere Abstiege in einem Einsatz kürzen ihn. Das trägt, solange ein Held mit hoher Account-Stufe die ersten Stockwerke schnell durchläuft, weil er dort ein Vielfaches an Energie sammelt. Wird es zäh, kommt eine Freischaltung dazu, mit der eine Welt tiefer beginnt, ohne die Funde der übersprungenen Stockwerke.
- **Falsche Abstiege:** Mit dem Abstieg bleibt zurück, was der Held nicht geholt hat, und wer zu früh absteigt, schafft kaum Räume. Das ist gewollt hart. Festfahren kann sich der Held aber kaum: Wer den Wächter besiegt hat, schafft im nächsten Stockwerk mindestens die leichten Räume, und die Sicht zeigt sie. Dazu warnt das Schild am Abstieg, und der Weg zurück ist ein teurer Ausweg.
- **Spirale nach Toden:** Wer oft stirbt, bringt wenig nach oben, während die Front Tag für Tag stärker wird, und ein Abstieg zählt trotzdem. Das ist gewollt hart.
- **Ohne Account-Stufe kein Fortschritt:** Bis es sie gibt, ist jede Welt gleich, und der Held kommt immer gleich tief.
- **Unbegrenzte Macht gegen eine Hölle mit Ende:** Weil die Macht ohne Grenze wächst, besiegt mit genug Welten jeder den Fürsten, auch wenn der Zuwachs abflacht. Mit dem Mindestwert kommt der Held ab Stufe 90 alle 25 Stufen ein Stockwerk tiefer. Das passt zu einem Spiel, das man fast nie gewinnt, aber irgendwann gewinnen kann. Erweiterungen mit neuen Tiefen schieben das Ende hinaus. Ab etwa Stufe 32 sind zudem die rund acht Freischaltungen von Version 1 vergeben, spätere Stufen bringen dann nur noch wenig Energie und sind kaum zu spüren. Erweiterungen sollten deshalb auch neue Freischaltungen bringen.
- **Stufen je Welt:** Die Formel der Account-Stufe rechnet mit etwa einer Stufe je Welt. Eine tiefe Welt bringt aber mehr Meilensteine als eine flache, bei gleichen Kosten je Stufe also mehr Stufen. Dann flacht der Fortschritt je Welt weniger ab, als die Formel zeigt, und der Fürst kommt früher. Die Überschlagsrechnung prüft Formel und Account-Erfahrung zusammen.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen, bekanntem Abstieg und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, Verstärkung, Überfälle, neue Besetzungen und jedes neue Stockwerk.
- **Mehr Funde stärken die Front:** Offiziere, Kameraden, Befreite, Siegel und Ziele der Front verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Kern und Zahlenmodell:** Der Kern ändert Regeln, die auch das Zahlenmodell rechnet, deshalb kommen sie hinter einen Schalter. Bleibt er im Zahlenmodell lange aus, laufen Spiel und Zahlenmodell auseinander, und die Überschlagsrechnung muss das aufholen.
- **Großer Schub:** Viele Tickets auf einmal bauen auf Annahmen, die erst das Spielen prüft. Deshalb umfasst der erste Schub nur den Kern und Assets. Thronkraft, Siegel und Ziele der Front kommen erst, wenn sich gezeigt hat, ob Stockwerke und Abstieg tragen.
- **Kern ohne Gegengewichte:** Im Kern fehlen Siegel, Ziele der Front und Thronkraft. Er zeigt die Abwägung deshalb nur zum Teil: Bleiben kostet Tage an der Front, Absteigen bringt neue Funde und bessere Gegenstände. Ob zurückgelassene Anker schwer genug wiegen, zeigt erst Schritt 4. Die Thronkraft wirkt ohnehin erst ab Stockwerk 3, das die ersten Welten kaum erreichen.
- **Umfang:** Stockwerke, Wächter, Pforte, Thronkraft, Weg zurück, bekannte Räume, Durchlaufen, Überfälle, Besetzung, Beute am Todesort, Siegel, Ziele der Front, eine verschiebbare Karte und der Spielstand bleiben der größte Brocken. Kleiner wird er dadurch, dass je Stockwerk nur betretene Räume gespeichert werden, die Aufmerksamkeit schon besteht und die Arten von Einsätzen in der Hölle entfallen.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

1. **Rechnet der Verteidigungseinsatz im Maßstab des tiefsten Stockwerks, das der Held erreicht hat?** Das betrifft Leben und Schaden der Dämonen, die Heilung, die Energie und die Salven der Bogenschützen. Wie viele Dämonen kommen, bestimmt weiter der Strategie-Teil. Vorschlag: ja, schon im Kern (Paket 3, Platzhalter).
2. **Bekommt der Kern sechs Tickets, mit der Sicht erst nach den Stockwerken und dem Maßstab des Helden?** Vorschlag: ja (Reihenfolge).
3. **Lässt jeder Wächter einen Gegenstand seines Stockwerks fallen, ein Tiefenwächter einen seltenen oder besseren?** Vorschlag: ja, schon im Kern (Paket 2).

Offen sind außerdem Fragen der Story, etwa die Namen und ob die Stimme beim Finden hilft. Sie stehen in der [Story](story.md) und im [Spielkonzept](spielkonzept.md), Abschnitt 12, und ändern an diesem Plan nichts.

## Prüfungen

Noch keine. Der Prompt steht in [review-prompt.md](review-prompt.md). Nach jeder Prüfung steht hier, was eingearbeitet wurde und was nicht, mit Grund, wie im [Plan für Teil 4d](plan-teil-4d.md).
