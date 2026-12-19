# Hellbound – Plan für Teil 4c: Höllenräume, Sicht und Aufklärung

> **Status:** Konzeptentwurf vom 18. und 19. Dezember 2026, in der Findungsphase des Projekts. Er klärt, wie die Hölle funktionieren soll. Alle Zahlen sind einfache Platzhalter, Abstimmung, Zielkurve und Zahlenmodell folgen deutlich später. Tickets entstehen erst, wenn der Plan weiter verfeinert ist. Dann arbeitet ein großer Schub mehrere Tickets ab: die fünf des spielbaren Kerns und Tickets des Inhabers für Assets. Der Plan gehört zu Teil 4c des [Umsetzungsplans](umsetzungsplan.md), die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 1 bis 7, 9 und 10, und in der [Story](story.md).

**Ziel:** Der Weg durch die Hölle wird eine Entscheidung. Der Held sieht, was in den nächsten Räumen liegt, klärt weiter voraus auf und wägt ab, ob er schnell absteigt oder ein Stockwerk länger ausräumt. Die Hölle bleibt über eine Welt bestehen, führt Stockwerk für Stockwerk nach unten bis zum Fürsten und wird schwerer, je tiefer der Held kommt und je länger er an einem Tag bleibt. Die Tiefe regelt sich über den Ertrag. Wie tief er kommt und wie sehr er den Fürsten schwächt, ist das Maß seines Fortschritts über die Welten hinweg.

## Grundlage

**Entscheidungen des Inhabers vom 18. und 19. Dezember 2026**
- Die Welt ist ein Roguelike: Wer sie verliert, beginnt neu, durch die Account-Stufe stärker. Die Welt zu besiegen ist fast unmöglich, frühestens nach mehreren Dutzend Welten. Es geht vor allem darum, mit jeder Welt weiterzukommen und länger durchzuhalten.
- Die Hölle ist eher ein Soulslike: Ein Tod kostet, aber der Fortschritt im Stockwerk bleibt.
- Das Spiel ist sehr schwer. Entscheidungen dürfen schwer wiegen, bis zur verlorenen Welt. Der Spieler lernt mit jeder Welt, welche Taktik trägt.
- In den ersten Welten bleibt nur die Verteidigung: Eigene Truppen machen kaum einen Unterschied, zum Angriff ist die Kirche zu schwach, und Verteidiger haben einen starken Bonus. Die Verteidigung der Kirche hält aber viel aus, deshalb dauern auch die ersten Welten einige Tage. Fortschritt zeigt sich dort vor allem in der Dauer.
- Am Ende jeder Welt zeigt das Spiel ihre Rekorde, etwa das tiefste Stockwerk, und die gewonnene Account-Erfahrung. Zeigt die Prognose, dass der Thron fällt, bietet das Spiel das Aufgeben an.
- Die Account-Stufe hat keine Obergrenze. Das ist ein Kern des Spiels: Die Macht des Helden ist unbegrenzt, aber extrem schwer zu erreichen. Erweiterungen sollen die Story später fortführen und den Helden noch mächtiger machen.
- Die Account-Stufe macht den Helden zu Beginn einer Welt nur wenig stärker, etwa mit etwas Startenergie. Vor allem sammelt er je Stufe einen Anteil mehr Energie. Ihre anderen Boni wirken ebenfalls als Anteil. Sie hat deutlich mehr Stufen als Freischaltungen: Den Bonus auf die Energie bringt jede Stufe, eine Freischaltung nur manche. Die Account-Erfahrung entsteht aus Meilensteinen, nicht aus der Energie.
- Der Zuwachs der Account-Stufe flacht ab: Jede Stufe bringt einen Anteil mehr Energie, und dieser Anteil wird mit jeder Stufe kleiner. Er fällt aber nie unter einen Mindestwert, sonst hätte die Macht eine Grenze. Jede Stufe kostet gleich viel Account-Erfahrung, abflachen soll nur der Zuschlag. Die Zahlen stehen unter den Platzhaltern.
- Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Das ändert T46.
- Weiter entfernte Räume zeigt die Aufklärung, und zwar nur Räume mit wichtigen Funden, etwa einem Kameraden, guter Ausrüstung oder vielen Gefangenen. Sie kommt aus zwei Quellen: aus der Höllensicht des Helden und aus Hinweisen der Befreiten.
- Jedes Attribut wirkt im Kampf und in der Hölle: Stärke auf die Schläge und die Tragkraft, Zähigkeit auf das Leben und die Heilung nach jedem Raum und jeder Welle, Macht auf die Zauber und die Höllensicht.
- Die Höllensicht wächst nicht linear mit der Macht und hängt an der Höllentiefe.
- Die Hölle bleibt je Welt bestehen. Sie wird nicht beim Start der Welt berechnet.
- Die Hölle hat Stockwerke, breiter als tief, etwa 12 × 8 Räume. Der Held kämpft sich von Süden nach Norden durch. Der Abstieg liegt am anderen Ende, die Karte zeigt ihn. Ein schneller Durchgang ist möglich.
- Die zentrale Abwägung im Stockwerk: schnell absteigen oder länger bleiben. Wer zu lange bleibt, bringt zu langsam Ressourcen und Gefangene nach oben, und die Front fällt. Wer zu schnell absteigt, lässt liegen, was der Front Vorteile bringt. Jeder Abstieg verlangt so eine kritische Entscheidung.
- Jedes Stockwerk ist deutlich schwerer als das darüber: Mit derselben Stärke schafft der Held dort deutlich weniger Räume.
- Die Tiefe kostet keinen Eintritt und keine Energie. Ein Einsatz in der Hölle kostet in jeder Tiefe einen Tag. Tief unten geht der Held aber seltener hinunter: Der Thron sammelt jeden Tag Kraft, so der Arbeitsname, und jeder Einsatz verbraucht davon, umso mehr, je tiefer der Held einsteigt, nie weniger als die Kraft eines Tages. Weil sich die Kraft sammelt, wirken auch Bruchteile, ohne die großen Sprünge fester Ruhetage. Gegengewicht sind Stufen des Throns, die der Held mit eigener Energie kauft, damit er auch tief unten nicht sehr lange warten muss. Mehr als einen Einsatz am Tag gibt es nie, sonst lohnten viele schnelle Einsätze. An Tagen ohne Einsatz in der Hölle verteidigt der Held, oder der Tag endet.
- Die Tiefe regelt sich über den Ertrag. Wer zu lange in einem Stockwerk bleibt, holt zu wenig heraus. Wer zu früh absteigt, schafft gegen zu starke Gegner zu wenige Räume und holt weniger heraus, als wenn er geblieben wäre.
- Gegner, Energie und Gegenstände wachsen mit demselben Faktor je Stockwerk, ebenso die Verstärkung der Dämonen aus ihrem Fokus.
- Was der Front hilft, wächst nur leicht je Stockwerk: Erz, Gefangene und Verstärkung wie Offiziere und Kameraden. Jede Tat hat eine feste Wirkung, etwa ein geschlossenes Portal, ein zerstörtes Lager oder ein Siegel. Ein stärkerer Held gewinnt Einfluss auf die Menschenwelt, weil er mehr und schwerere Taten am Tag schafft.
- Funde gibt es je Stockwerk nur einmal. Wer zu lange bleibt, befreit keine neuen Gefangenen und findet keine neuen Offiziere, und der Oberwelt fehlt Verstärkung. Was neu in Ketten kommt, landet unter dem Helden: Verschleppte im nächsten Stockwerk, gefallene Offiziere und Kameraden in einem der beiden nächsten.
- Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste. Wer schwächer spielt, räumt mehr, wer gut spielt, steigt früher ab.
- Die Stärke des Helden soll stark steigen, damit er auch mehr Einfluss auf die Welt der Menschen bekommen kann.
- Den Wächter am Abstieg muss der Held besiegen, durchlaufen lässt er sich nicht.
- Der Fürst wartet in der letzten Tiefe. Sie hat sonst Räume wie alle anderen, die Hölle hat also ein Ende. Das fertige Spiel hat deutlich mehr als drei Tiefen, und den Fürsten zu erreichen ist fast unmöglich.
- Je länger der Held an einem Tag in der Hölle ist, gemessen an der Zeit im Einsatz, desto mehr Dämonen kommen zusätzlich durch Portale: Die Dämonen bemerken ihn und richten ihren Fokus auf das Gebiet. Mit dem neuen Tag beginnt der Fokus bei null, ebenso mit jedem Abstieg. Ein Minimum, das mit jedem Tag im Stockwerk steigt, bleibt als Hebel in Reserve.
- Die Front rechnet nur mit Tageswechseln, die Zeit im Einsatz zählt für sie nicht. Die Uhr der Front macht die Hölle nicht schwerer.
- Ein Abstieg zählt sofort, auch wenn der Held danach stirbt. In Stockwerke, die er schon erreicht hat, kann der Held zurück: Jedes Stockwerk, das er hinauf- oder wieder hinuntergeht, kostet Tage.
- Der Held steigt am Eingang seines Stockwerks ein oder an der Pforte, dem Raum, in dem ihm zuletzt die Rückkehr gelang. Die Pforte öffnet sich nur mit einer gelungenen Rückkehr. Ein Tod öffnet keine, sonst fände der Held beim Einstieg seine Beute direkt wieder. Die Pforte darf mitten in schweren Räumen liegen, denn der Eingang bleibt. Mit dem Abstieg schließt sie sich. „Portal“ bleibt das Wort für die Portale der Dämonen.
- Der Held darf in Räume zurück, in denen er schon war. Dort drohen Überraschungsangriffe.
- Geräumte Räume besetzt die Hölle nach einiger Zeit neu. Sie bringen dann die gewöhnliche Beute, also Energie.
- Wie schwer ein Raum ist, hängt nicht an seiner Lage, sondern ist zufällig.
- Ein Tor öffnet sich auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute.
- In jedem Stockwerk lassen sich Siegel zerstören, so der Arbeitsname. Jedes schwächt den Fürsten im Endkampf und bremst schon vorher das Budget, aus dem er neue Portale öffnet.
- Auch die übrigen Taten schwächen den Fürsten, statt als Mindestzahl den Weg zu ihm zu sperren. So ist ein Durchrushen möglich, aber nur für einen sehr guten Spieler, der den Fürsten auch als deutlich schwächerer Held besiegt.
- Die Ziele der Front liegen im Stockwerk des Helden: die Anker offener Portale und die Lager des Nachschubs der Dämonen. In der Hölle gibt es nur noch eine Art Einsatz, der Held wählt sein Ziel auf der Karte.
- Anker ziehen beim Abstieg nicht mit. Wer zu früh absteigt, lässt offene Portale zurück und hat dadurch Nachteile in der Oberwelt. Das lässt sich nur teuer rückgängig machen, über den Weg zurück, der Tage kostet. Gutes Spiel gleicht es zum Teil aus: Wer besser spielt, räumt ein Stockwerk in weniger Tagen, und die Aufklärung führt zu den wichtigen Räumen. Ein Lager besteht nur, solange sein Aufmarsch besteht.
- Ein Angriff in der Menschenwelt ist erlaubt, aber lange sinnlos: Der Gegner ist so viel stärker, dass die Angreifer fallen, ohne etwas zu erreichen. Die Menschheit steht fast vor der Vernichtung und verteidigt nur. Verteidigung ist immer wirksamer als Angriff, bei den Menschen durch ihren Bonus und die Befestigungen deutlich, bei den Dämonen nur wenig. Sinnvoll wird ein Angriff erst mit gut befestigten Linien und einem starken Heer. Dann kann er auch ein Portal zerstören, etwa ein zurückgelassenes. Dass der Held selbst in der Menschenwelt angreift, ist vorerst verworfen, dafür ist die Hölle da. Den Hauptkampf in der Menschenwelt führen die Einheiten, nicht der Held.
- Stirbt der Held in der Hölle, bleibt der Teil der Beute, den der Tod kostet, im Raum seines Todes liegen. Holt er ihn zurück, zählt er erst mit einer gelungenen Rückkehr. Stirbt der Held, bevor er ihn aufgehoben hat, ist er verloren.
- Ein Tod in der Hölle kostet nur, was der Held trägt, keine eigene Energie und keine Tage zur Regeneration.
- Stirbt der Held in der Menschenwelt, endet die Welt für ihn, und er beginnt in einer neuen. Jeder Kampf dort wird so zur Abwägung. Deshalb kann er sich jederzeit zurückziehen: Der Rückzug dauert einige Sekunden, in denen er nicht angreift. Danach bleibt der Durchbruch offen, und der Held erhält die Energie für die gehaltene Zeit. Vorher zeigt eine Vorschau die Stärke am Durchbruch. Endet das Spiel mitten im Verteidigungseinsatz, zählt das als Rückzug ohne Energie. Wer so absichtlich einem Tod entgeht, entscheidet das selbst und nimmt sich damit die Spannung, der Nachteil ist die verlorene Energie. Die Account-Erfahrung bis dahin bleibt, wie beim Aufgeben.
- Der Prolog spielt in der Hölle. Weil die Menschheit am Ende steht, wagen die Hellbound einen großen Angriff, und damals war jeder, der dort starb, wirklich tot. Sie geraten in eine Falle, das Rückkehr-Ritual scheitert, und alle außer dem Helden fallen. Im letzten Augenblick besteigt der Held einen Thron, den er dort gefunden hat. Seitdem steht er aus der Hölle immer wieder auf und steigt immer wieder hinab. Der Thron holt ihn nur aus der Hölle zurück. Die Bindung reißt den Thron mit dem Helden aus der Hölle in die Basis der Hellbound, das ist der Raub des Throns. Jede neue Welt beginnt in dem Augenblick, in dem das Gegenstück des Helden in der Hölle den Thron besteigt, auch nach einem Tod in der Menschenwelt. Von den Menschen erinnert sich nur der Held an frühere Welten.
- Ziel des großen Angriffs ist der Thron. Die Hellbound wissen nicht, was er ist oder bewirkt, nur dass dort ein mächtiges Artefakt liegt, das den Krieg wenden kann. So gelingt der Raub des Throns doch, aber um den Preis aller Hellbound.
- Den Thron hat ein anderer Dämonenfürst dort hingestellt, ein Feind des Fürsten, gegen den der Held kämpft. Beide stehen auf derselben Ebene. Der Fürst hat den anderen betrogen und ihm seine Macht genommen. Um sich zu rächen, nutzt der Betrogene den Thron als Köder und zieht den Helden an, damit er den Fürsten schwächt. Irgendwann will er seinen Platz zurück. Die genaue Story entsteht später.
- Der Thron ruft den Helden. Lange weiß der Held nicht, wer zu ihm spricht und was er tun soll. Er hält die Stimme für den Thron selbst, doch sie gehört dem Rivalen.
- Die Dämonenfürsten sind nicht die höchsten Mächte der Hölle. Jeder ist nur einer von vielen Generälen und herrscht über mehrere hundert Welten.
- Der Thron tötet jeden Menschen, der ihn besteigt, nur den Helden nimmt er an.
- Die Kunde vom Thron kommt aus dem Ruf, den der Held schon vor dem Angriff hört. Seinetwegen ziehen die Hellbound los. Der Rivale verrät den Angriff an den Fürsten, denn er braucht den Helden allein am Thron. Der Held hält die Falle für die des Fürsten und gibt sich die Schuld.
- Die Dämonen des Fürsten merken, wie stark der Thron ist, und wollen ihn zerstören.
- Die Welten des Helden sind die des Fürsten, und in jeder steht der Thron. Deshalb erwacht der Held nach einer verlorenen Welt in der nächsten. Der Fürst ist in allen derselbe, ein Sieg über ihn trifft ihn ganz. Danach nimmt der Rivale seinen Platz ein, und der Held erkennt, wem er gedient hat. Erweiterungen führen weiter nach oben, über weitere Generäle bis zu den höchsten Mächten der Hölle.
- Wer durch den Thron spricht, erfährt der Held erst im Abspann des Siegs über den Fürsten. Die Phasen VI bis VIII des Charakterbogens bleiben mit eigenem Inhalt nach Version 1.
- Nach dem ersten Sieg zeigt der Abspann die Enthüllung. Wer weiterspielt, kämpft in den folgenden Welten gegen den Rivalen als neuen Fürsten. Die Regeln bleiben, nur Name und Texte ändern sich, bis eine Erweiterung mehr daraus macht.
- Der Fürst erkennt den Helden wieder. Weil er über mehrere hundert Welten herrscht, ist der Held für ihn lange nur ein Mensch von vielen und höchstens ein Ärgernis. Erst wenn der Held sehr weit kommt, wird er zur Bedrohung. Die Dämonenfürsten sind eitel und überheblich und glauben nicht, dass Menschen oder der Held ihnen gefährlich werden.
- Die Dämonen einer neuen Welt kennen den Helden nicht, denn der Fürst hält es aus Hochmut nicht für nötig, sie zu warnen. So beginnen die Story-Phasen in jeder Welt neu. Der Rivale kennt den Helden aus allen Welten, denn er ruft ihn.
- Die Wende zur Bedrohung zeigt sich in Worten und im Endkampf, nicht in schärferen Regeln. Mit dem Rekord des Helden über alle Welten wird aus dem Spott des Fürsten Unruhe, der Held hört es beim Lauschen. Im Endkampf beginnt der Fürst aus Hochmut nicht mit voller Kraft und kämpft erst ernst, wenn der Held ihn schwer verwundet hat.
- Neue Dämonen beginnen mit Flugdämon, Belagerungsdämon und Beschwörer, die an der Front schon geplant sind. In der Hölle bekommt jeder eine eigene Aufgabe ([Plan für Animationen und Figuren](plan-animationen.md)).
- Standbilder erzählen den Angriff und die Falle. Spielbar ist nur das Ende: Der Held hält mit seinen drei Kameraden vor dem Thron die Wellen des gescheiterten Rituals, bis sie einer nach dem anderen fallen.
- Die Hellbound selbst sind die Eliteeinheit der Menschen. Sie waren nie groß: mehr als ein Trupp, aber nur einige hundert Soldaten. Sie stiegen für kurze Einsätze in die Hölle hinab und kehrten mit dem Rückkehr-Ritual zurück, mit hoher Ausfallquote, weil die Einsätze so gefährlich und schwer waren. Seit dem Prolog ist der Held allein.
- Innerhalb der Hellbound gibt es noch einmal eine Eliteeinheit, wie SEAL Team 6 bei den SEALs. Der Held und seine drei Kameraden gehören zu ihr. Offiziere und Unteroffiziere sind die Besten der Hellbound: Sie steigen auf, weil sie gute Kämpfer und Führer sind. Im Spiel bleibt „Offizier“ der einzige Rang eines Geists, Unteroffiziere erscheinen nur in Namen und Texten.
- Die Namen sind Arbeitsnamen und können sich später ändern. Vielleicht heißt nur der Held Hellbound, und statt Nachhut passt vielleicht Vorhut, weil die Einheit vorangeht (Frage 4).
- Die benannten Geister heißen Kameraden, bisher Legenden. Es sind drei enge Kameraden des Helden, wie die drei Marken am Gürtel der Montur, je einer in den ersten drei Tiefen. Ihre Seelen liegen in Ketten, und der Held kann sie befreien. Ins Leben kehren sie nicht zurück, sie kämpfen als Geister wie alle in der Hölle gefallenen Hellbound, und wer fällt, liegt wieder in Ketten. Für die Kameraden ist jede Befreiung die erste. Für die Account-Erfahrung zählen befreite Kameraden. Im Spiel ändern sich nur die Texte, Code und Spielstand behalten „legende“.
- In jedem Stockwerk liegt ein Offizier, fest in seinem Raum wie Erz und Siegel, bevorzugt abseits des direkten Wegs. Es sind Hellbound, die bei früheren Einsätzen oder im Prolog gefallen sind. Weil Offiziere als gute Kämpfer und Führer aufgestiegen sind, führt ein befreiter Offizier einen Ort.
- Alles, was den Helden mit der Hölle vergleicht, rechnet im Maßstab des Stockwerks: die Schwellen der Höllensicht, die Beute, nach der sich die Länge des Rituals richtet, die Heilung als Anteil des Lebens und die Stufen der Gegner. Was sich über viele Stockwerke summiert, wirkt als Anteil vom Rest, etwa die Siegel. Was der Front hilft, wächst je Stockwerk um denselben Betrag, nicht aufeinander aufbauend.
- Ein kleiner spielbarer Kern entsteht, bevor das Konzept ganz steht. Was er zeigt, fließt ins Konzept zurück.
- Die Regeln des Kerns kommen hinter einen Schalter. Das Spiel schaltet ihn ein, das Zahlenmodell rechnet mit den alten Regeln weiter, bis die Überschlagsrechnung steht. Mit dem Schalter entscheidet auch die Front schneller.
- Tickets entstehen erst, wenn der Plan weiter verfeinert ist. Dann arbeitet ein großer Schub mehrere Tickets ab. Der erste umfasst die fünf Tickets des Kerns, danach spielt der Inhaber eine Welt. Weitere Tickets ergänzt der Inhaber, etwa für Assets.
- Figuren und Animationen plant der [Plan für Animationen und Figuren](plan-animationen.md). Einige Modelle entstehen auf Vorrat, zuerst die der Menschen in Ketten, danach Soldaten und Bogenschützen für die Mauer. Die Tickets dafür ergänzt der Inhaber.
- Einheiten der Menschenwelt erscheinen im Verteidigungseinsatz als wenige gescriptete Figuren am Durchbruch. Bogenschützen schießen von der Mauer in festen Salven, deren Schaden aus ihrer Stärke im Strategie-Teil folgt.
- Die freie Wahl der Tiefe entfällt. Abschnitt 4 des Spielkonzepts darf sich dafür ändern.
- Gegnerstufen sind zuerst nur stärker und größer, wahlweise auch anders gefärbt, ohne neues Verhalten. Später kommen neue Gegner dazu.
- Kommen Gefangene, Offizier oder Kamerad nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, und der Raum wird neu bewacht.
- Die Talente sind Beispiele und werden später deutlich ausgebaut.
- Die Platzhalter sollen sinnvoll und einfach sein. Balance, Zielkurve und Zahlenmodell kommen deutlich später. Zu klären ist dann vor allem, wie viel stärker jedes Stockwerk ist und wie viel mehr es bringt.

**Vorschläge des Inhabers**
- Später könnten Reiter und andere schnelle Einheiten vorstoßen und sich wieder hinter die eigenen Linien zurückziehen.
- Die Stimme erklärt vor allem am Anfang, was der Spieler tun muss, als Tutorial. Ihre Aufgabe überlegt sich der Inhaber noch (Frage 1).
- Ein Trailer entsteht später als KI-Video und darf größere Schlachten zeigen. Man hört darin, wie der Thron den Helden ruft.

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
- Offizier, Kamerad und Größe einer Gefangenengruppe legt der Einsatz erst beim Betreten fest. Ein Offizier liegt in 1,5 % der Räume, ein Kamerad in 0,15 %. Alle Gruppen sind gleich groß.
- Es gibt eine Kameradin, Alva, im Spiel noch Legende genannt. „Legende“ steht in vielen Skripten, Tests und Schlüsseln des Spielstands, im Spiel in etwa zehn Texten.
- Schilder und Karte zeigen nur „?“, „geräumt“ und den Raum des Helden.

## Inhalt

### Paket 1: Sicht auf die Nachbarräume

- Schild und Kartenfeld eines Nachbarraums zeigen seine Funde: Erz, Gefangene (wenige oder viele), Offizier, Kamerad, Siegel, Ziel der Front und Gegenstand mit Platz und Seltenheit.
- Dazu zeigen sie die Gefahr in drei Stufen: gering, mittel oder hoch, gemessen am Mittel des Stockwerks. Die Mischung der Gegner bleibt verborgen.
- Weil die Schwierigkeit zufällig ist (Paket 3), sagt die Gefahr viel. So wird aus der Sicht eine Wahl zwischen Fund und Gefahr.
- Gefangenengruppen gibt es in zwei Größen, wenige und viele, bei gleichem Mittel.

### Paket 2: Stockwerke, Abstieg und Pforte

- **Stockwerke:** Die Hölle ist ein Stapel von Stockwerken. Die Höllentiefen sind Abschnitte des Stapels, jede mit eigenem Licht, Nebel und später eigenen Gegnern. Im letzten Stockwerk der letzten Tiefe wartet der Fürst (Paket 9).
- **Form:** Der Eingang liegt am Südrand, der Abstieg am Nordrand. Die Karte zeigt den Abstieg von Anfang an. Der direkte Weg ist kurz, die Räume links und rechts davon sind das, was ein längerer Aufenthalt bringt.
- **Abstieg:** Ihn bewacht ein Elitegegner, zuerst der große Feuerdämon aus T79. Den Wächter muss der Held besiegen, durchlaufen lässt sich dieser Raum nicht. So schließt jedes Stockwerk mit einem Kampf, auf den der Held sich vorbereitet und in dem Können zählt. Das Schild am Abstieg zeigt, wie viel stärker das nächste Stockwerk ist und was zurückbleibt: offene Anker, Siegel, Offiziere und Kameraden. Der Abstieg zählt sofort, auch wenn der Held danach stirbt. Die Aufmerksamkeit beginnt danach bei null. Das Stockwerk darüber bleibt mit allem zurück, was darin liegt. Hinein führt dann nur der Weg zurück, der Tage kostet.
- **Einstieg:** Vor jedem Einsatz wählt der Held den Eingang oder die Pforte. Gelingt das Rückkehr-Ritual, wird sein Raum die neue Pforte. Ein Tod öffnet keine Pforte, schließt die alte aber auch nicht: Wie in einem Soulslike setzt der Held an der letzten Pforte wieder an. Der Raum der Pforte bleibt frei von Gegnern.
- **Tage:** Ein Einsatz in der Hölle kostet in jeder Tiefe einen Tag, wie die Verteidigung, und keine Energie. Die Tiefe regelt sich über den Ertrag (Paket 3).
- **Wie oft hinunter:** Tief unten geht der Held seltener hinunter, nie öfter als einmal am Tag. Die Tage dazwischen gehören der Front. Dafür sammelt der Thron Kraft, so der Arbeitsname:
  - Der Thron sammelt jeden Tag einen Punkt Kraft. Jeder Einsatz in der Hölle verbraucht davon, umso mehr, je tiefer das Stockwerk ist, in dem der Held einsteigt. Reicht die Kraft nicht, bleibt er oben und verteidigt, oder der Tag endet.
  - Weil sich die Kraft sammelt, wirken auch Bruchteile: Kostet ein Einsatz 1,25 Punkte, geht der Held an vier von fünf Tagen hinunter. So wirkt jedes Stockwerk, ohne große Sprünge.
  - Gegengewicht sind Stufen des Throns. Der Held kauft sie mit eigener Energie, wie seine eigenen Stufen, und wie diese gelten sie für eine Welt. Jede senkt den Preis eines Einsatzes, aber nie unter einen Punkt. Seine Energie steckt der Held so in eigene Stärke oder in mehr Einsätze in der Hölle. Eine neue Währung braucht es nicht.
  - Der Preis steigt je Stockwerk langsamer als der Ertrag. Die Energie je Tag wächst so weiter mit der Tiefe, und ein tiefer Einsatz braucht keinen Ausgleich. Erz und Gefangene gibt es je Stockwerk nur einmal, seltenere Einsätze strecken nur ihre Bergung, und an den übrigen Tagen hilft der Held der Front selbst.
  - Bezahlt wird beim Einstieg. Stirbt der Held, ist die Kraft verbraucht.
- **Bekannte Räume:** Der Held darf in Räume zurück, in denen er schon war. Geräumte Räume durchquert er schnell. In jedem kann aber ein Überfall warten, umso eher, je höher die Aufmerksamkeit.
- **Durchlaufen:** Ein Tor öffnet sich auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute. Wer zurückkommt, trifft dort wieder auf seine Gegner.
- **Neu besetzt:** Ein geräumter Raum bleibt einige Spieltage frei, dann besetzt die Hölle ihn neu. Der Weg vom Eingang schließt sich so wieder, das macht die Pforte wertvoll. Neu besetzte Räume bringen nur Energie, keine neuen Funde. Damit sinkt der Ertrag eines Stockwerks schon, je länger der Held bleibt. Ein weiterer Abschlag bleibt in Reserve: Jede neue Besetzung bringt nur noch die halbe Energie der vorigen.
- **Schnell oder gründlich:** Wer bleibt, holt Funde, Siegel und Ziele der Front abseits des Wegs und wird stärker, während die Front Tag für Tag stärker wird. Wer absteigt, trifft auf ein deutlich schwereres Stockwerk und lässt zurück, was er nicht geholt hat.
- **Weg zurück:** Der Held kann in Stockwerke zurück, die er schon erreicht hat. Jedes Stockwerk, das er hinauf- oder wieder hinuntergeht, kostet Tage, in denen er fehlt. Vorschlag dazu:
  - Das Stockwerk wechselt der Held nur am Thron. Die einzige Ausnahme ist der Abstieg in ein neues Stockwerk: Er zählt sofort und kostet keine Tage. Sonst umginge der Held die Tage durch einen Abstieg, dessen Wächter er schon besiegt hat.
  - In einem oberen Stockwerk steigt er am Eingang ein oder im Raum des Abstiegs.
  - Es gibt nur eine Pforte. Wechselt der Held das Stockwerk, schließt sie sich, beim Abstieg wie auf dem Weg zurück.
  - Neue Anker, Lager und Gefangene richten sich nach dem tiefsten Stockwerk, das der Held erreicht hat, sonst holte er sie sich ins leichtere.
- **Ende eines Einsatzes:** Räume gelten erst mit dem Ende des Einsatzes als geräumt, auch nach einem Tod. Endet das Spiel mitten im Einsatz, zählt das wie bisher als Tod ohne getragene Beute (Spielkonzept, Abschnitt 7). Die Räume bleiben dann wie vor dem Einsatz, und liegengebliebene Beute ist verloren. So ist Beenden auch hier kein Ausweg.
- **Tod:** Was der Tod an Gefangenen, Offizier oder Kamerad kostet, liegt wieder in Ketten in seinem Raum, der Raum wird neu bewacht. Von der übrigen Beute bleibt der Teil, den der Tod kostet, im Raum des Todes liegen, die Karte zeigt ihn. Liegengebliebene Beute gibt es immer nur vom letzten Tod. Mehr kostet der Tod nicht, weder eigene Energie am Thron noch Tage zur Regeneration. Wie in einem Soulslike verliert der Held, was er trägt, und holt es zurück.

### Paket 3: Schwierigkeit, Ertrag und Maßstab

- **Stärke eines Raums** = Grundstärke seines Stockwerks × Zufallsfaktor des Raums. Dazu kommt Verstärkung aus der Aufmerksamkeit.
- **Stockwerk:** Jedes Stockwerk ist deutlich schwerer als das darüber, mit derselben Stärke schafft der Held dort deutlich weniger Räume. Innerhalb eines Stockwerks spielt die Lage keine Rolle.
- **Zufallsfaktor:** Er folgt aus Seed, Stockwerk und Platz. Räume mit wichtigem Fund würfeln höher.
- **Aufmerksamkeit:** Sie ist der Fokus der Dämonen und heißt im Spiel schon so (T48). Sie wächst mit der Zeit im Einsatz und bringt Verstärkung durch Portale, ohne Beute. Mit jedem neuen Tag, also jedem Einsatz, und mit jedem Abstieg beginnt sie bei null. Ein Minimum, das mit jedem Tag im Stockwerk steigt, bleibt als Hebel in Reserve. Die Verstärkung der Dämonen wächst mit dem Stockwerk wie die Räume. Sonst wäre der Fokus in tiefen Stockwerken kaum zu spüren, denn dort sind schon die Räume ein Vielfaches stärker.
- **Front:** Sie rechnet nur mit Tageswechseln. Die Uhr der Front macht die Hölle nicht schwerer.
- **Sichtbar:** Der Bildschirm zeigt die Aufmerksamkeit im Einsatz.
- **Ertrag regelt die Tiefe:** Energie und Gegenstände wachsen mit der Stärke der Räume. Ein Held auf Augenhöhe holt deshalb aus jedem Stockwerk etwa gleich viel Energie: tiefer weniger Räume, die je mehr bringen. Der Abstieg lohnt sich, sobald er das nächste Stockwerk sicher räumt: Dann bringt dort jeder Raum mehr, ohne viel länger zu dauern, denn Wege, Tore und Ritual kosten in jedem Stockwerk gleich viel Zeit. Dazu sind die Funde neu und die Gegenstände besser. Wer zu früh absteigt, schafft zu wenige Räume oder stirbt. Wer zu lange bleibt, findet nur noch Energie in neu besetzten Räumen, denn Funde gibt es je Stockwerk nur einmal. Ihm fehlen neue Gefangene und Offiziere als Verstärkung für die Oberwelt, während die Front Tag für Tag stärker wird. Dass der Held tief unten seltener hinunterkann, ändert daran nichts, solange der Preis je Stockwerk langsamer steigt als der Ertrag (Paket 2).
- **Gegenstände ziehen nach unten:** Ihre Güte hängt am Stockwerk. Aus einem Stockwerk holt der Held die Stärke für das nächste, aus einem flacheren nicht mehr. Das ist der stärkste Zug nach unten.
- **Ein Maßstab für die Hölle:** Gegner, Energie und die Werte der Gegenstände wachsen mit demselben Faktor je Stockwerk. Was den Helden stärker macht, muss mit diesem Faktor Schritt halten, auch die Stufen. Dann spielt sich jedes Stockwerk gleich, nur mit größeren Zahlen, und die Balance hängt an wenigen Verhältnissen statt an Werten für jedes Stockwerk (Richtwerte unten). Alles, was den Helden mit der Hölle vergleicht, rechnet deshalb im Maßstab des Stockwerks: die Schwellen der Höllensicht, die Beute, nach der sich die Länge des Rituals richtet, die Heilung als Anteil des Lebens und die Stufen der Gegner. Sonst sähe ein Held tief unten immer alles, sein Ritual dauerte wegen der großen Beute sehr lange, und die Gegner würden riesig (Paket 6).
- **Was der Front hilft, wächst nur leicht:** Erz und die Größe der Gefangenengruppen wachsen je Stockwerk nur leicht, nicht mit dem Faktor, ebenso alles andere, was der Front hilft, etwa die Stärke befreiter Offiziere und Kameraden. Sie wachsen je Stockwerk um denselben Betrag, nicht aufeinander aufbauend. Sonst wird aus „leicht“ über viele Stockwerke ein Vielfaches. Gefangene richten sich weiter nach dem Vorrat der Welt. Jede Tat hat eine feste Wirkung, etwa ein geschlossenes Portal, ein zerstörtes Lager oder ein Siegel. Ein stärkerer Held gewinnt Einfluss auf die Welt der Menschen, weil er mehr und schwerere Taten am Tag schafft, nicht weil jede Tat mehr bewirkt. An der Front begrenzt die Zeit: Er verteidigt einen Abschnitt am Tag, wie stark er auch ist.
- **Fortschritt über Welten:** Mit der Account-Stufe kommt der Held mit jeder Welt tiefer. Sie macht ihn zu Beginn nur wenig stärker, vor allem sammelt er je Stufe einen Anteil mehr Energie. Ein Anteil wirkt in jedem Stockwerk gleich und passt so zum Maßstab. Andere Boni der Account-Stufe wirken ebenfalls als Anteil, nicht als feste Werte, sonst verlieren sie mit jedem Stockwerk an Wert. Die Account-Erfahrung entsteht aus Meilensteinen, nicht aus der Energie, sonst nährte der Bonus sich selbst. Die Account-Stufe hat keine Obergrenze und deutlich mehr Stufen als Freischaltungen. Der Bonus auf die Energie kommt mit jeder Stufe und baut auf der vorigen auf, eine Freischaltung nur mit manchen. So bringt fast jede Welt eine Stufe und spürbaren Fortschritt. Der Zuschlag je Stufe wird mit jeder Stufe kleiner, so flacht der Zuwachs ab. Er fällt aber nie unter einen Mindestwert, sonst hätte die Macht eine Grenze, die keine Stufe überschreitet. So kommt der Held anfangs mit jeder Welt mehr als ein halbes Stockwerk tiefer, später langsamer, aber ohne Ende weiter. Jede Stufe kostet gleich viel Account-Erfahrung, abflachen soll nur der Zuschlag. Wie viele Stufen eine Welt bringt, wirkt aber ebenso stark wie die Formel: Bringt eine tiefe Welt mehr Meilensteine als eine flache, flacht der Fortschritt je Welt weniger ab, als die Formel zeigt. Die Überschlagsrechnung prüft beides zusammen.

### Paket 4: Was in einem Raum liegt und wann es entsteht

Die Hölle wird nicht beim Start der Welt berechnet. Es zählen nur die Stockwerke, die der Held schon erreicht hat. Ein Raum besteht aus drei Teilen:

| Teil | Inhalt | Entsteht | Gespeichert |
|---|---|---|---|
| Fester Teil | Maße, Säulen, Zufallsfaktor, Mischung der Gegner, Erz, Gegenstand, Gefangenengruppe mit Größe, Offizier, Siegel, Abstieg | aus Weltseed, Stockwerk und Platz, sobald der Raum gebraucht wird | nie |
| Lebender Teil | Verschleppte aus der Front, gefallene Offiziere und Kameraden in Ketten, Ziele der Front | von der Welt bei Ereignissen platziert, die Kameraden zu Beginn aus dem Seed | ja |
| Zustand | Pforte, betreten, geräumt seit, gesehen, Hinweis, Siegel zerstört, Beute des letzten Todes | durch den Helden und die Zeit | ja |

- Gespeichert werden das Stockwerk des Helden, das tiefste erreichte, der Zustand der betretenen Räume jedes erreichten Stockwerks und die Gefangenen, Offiziere und Kameraden, die schon in den Stockwerken darunter warten. Der feste Teil folgt aus dem Seed, deshalb bleibt der Spielstand auch mit vielen Stockwerken klein.
- Was die Karte zeigt, stimmt also immer. Wie viele Menschen eine Gruppe zählt, bestimmt weiter der Vorrat beim Betreten.
- Was neu in Ketten kommt, landet unter dem tiefsten Stockwerk, das der Held erreicht hat. Verschleppte aus der Front kommen als neue Gruppen ins nächste Stockwerk, gefallene Offiziere und Kameraden in eines der beiden nächsten, bevorzugt abseits des direkten Wegs. So bringt Bleiben keine neuen Gefangenen, und die Regel „Wer an der Front viel verliert, findet unten mehr Gefangene“ zieht den Helden nach unten. Bedrohungen wie neue Anker kommen dagegen ins tiefste Stockwerk (Paket 10).
- Die Kameraden liegen schon vom Prolog an in Ketten, je einer in den ersten drei Tiefen, bevorzugt abseits des direkten Wegs. Stockwerk und Raum folgen aus dem Seed der Welt. So findet ein neuer Spieler den ersten schon in den ersten Welten, und jeder weitere zeigt, wie weit er gekommen ist. Fällt ein befreiter Kamerad an der Front, kommt er wie ein gefallener Offizier unter den Helden.
- Offiziere gehören zum festen Teil eines Raums, wie Erz und Siegel, einer je Stockwerk, bevorzugt abseits des direkten Wegs. Bisher würfelt jeder Raum beim Betreten, ob dort einer liegt. Weil es Funde je Stockwerk nur einmal gibt, braucht es eine feste Zahl. Es sind Hellbound, die bei früheren Einsätzen oder im Prolog gefallen sind. Bei der hohen Ausfallquote liegen viele in Ketten.
- Ändern sich die Regeln des Würfelns, ändern sich bestehende Welten, das fängt die Versionsnummer des Spielstands ab.

### Paket 5: Zweite Wirkung der Attribute und Höllensicht

| Attribut | Wirkung im Kampf, wie bisher | Zweite Wirkung |
|---|---|---|
| Stärke | Schaden der Schläge | Tragkraft: Der Teil des Rückkehr-Rituals, der von Beute und Funden kommt, wird kürzer. |
| Zähigkeit | Leben | Heilung nach jedem Raum und nach jeder Welle, wo auch Bollwerk 2 wirkt |
| Macht | Glut und Schaden der Zauber | Höllensicht |

**Höllensicht**
- Sie zeigt wichtige Funde in Räumen jenseits der Nachbarräume, ohne Gegner und Gefahr: Kamerad, Offizier, viele Gefangene, Siegel und guten Gegenstand. Den Abstieg und die Ziele der Front kennt der Held ohnehin.
- Ihre Reichweite in Räumen steigt in Stufen, jede Stufe verlangt mehr Macht als die vorige. Die Schwellen wachsen mit dem Maßstab des Stockwerks. So sieht ein Held auf Augenhöhe in jedem Stockwerk gleich weit, und wer zu früh absteigt, sieht weniger. Die Regel, dass jede Höllentiefe eine Stufe kostet, entfällt. Mit festen Schwellen sähe ein Held tief unten immer alles.
- Boni der Ausrüstung zählen mit. Der Heldenbogen zeigt die Sicht und die nächste Schwelle.

### Paket 6: Gegnerstufen statt Überfüllung

- **Obergrenze:** Ein Raum hat höchstens eine feste Zahl Gegner zugleich, auch mit Verstärkung.
- **Gegnerstufen:** Stärke über der Obergrenze steckt in höheren Stufen derselben Art. Eine Stufe zählt mehrfach, ist stärker und größer und wahlweise anders gefärbt. Neues Verhalten hat sie nicht. Dieselbe Regel gilt für Verstärkung, Überfälle und die Wellen des Rituals.
- Jede Stufe ist aus der Spielkamera zu unterscheiden.
- Die Stufen zählen im Maßstab des Stockwerks. Stufe 1 ist der gewöhnliche Gegner des Stockwerks, mit dem Maßstab wachsen seine Werte, nicht seine Größe. Höhere Stufen entstehen nur durch einen hohen Zufallsfaktor und durch die Aufmerksamkeit. Zählten die Stufen in festen Punkten, bräuchte ein Raum in Stockwerk 20 Gegner der Stufe 11 oder 12, sechs- bis siebenmal so groß. Dass die Hölle stärker wird, zeigen das Licht der Tiefe, die Zahlen und später neue Gegnerarten.
- Neue Gegnerarten je Tiefe und eigenes Verhalten je Stufe kommen mit den Teilen 4b und 4e. Zuerst kommen Flugdämon, Belagerungsdämon und Beschwörer, die an der Front schon geplant sind ([Plan für Animationen und Figuren](plan-animationen.md)).

### Paket 7: Hinweise aus Befreiten

- Viele Gefangene, die am Thron ankommen, bringen einen Hinweis auf einen Raum mit wichtigem Fund oder Siegel, den der Held noch nicht sieht. Ein befreiter Offizier bringt einen Hinweis auf einen Kameraden, falls einer in Ketten liegt. Wenige Gefangene bringen keinen, sonst wären Hinweise immer da.
- Hinweise zeigen ins Stockwerk des Helden. Ein Hinweis auf einen Kameraden in einem tieferen Stockwerk erscheint erst nach dem Abstieg auf der Karte, wird aber vorher angekündigt.
- Ein Hinweis bleibt, bis der Raum geräumt ist.
- Später kommt das Lauschen am Thron als Quelle dazu (Teil 4e).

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
- **Taten:** Auch die übrigen Taten schwächen den Fürsten, etwa geschlossene Portale und geborgene Artefakte. Die Mindestzahl an Taten entfällt.
- **Fürst:** Er wartet im letzten Stockwerk der letzten Tiefe, das sonst Räume hat wie jedes andere. Vorschlag: Sein Raum liegt dort, wo in anderen Stockwerken der Abstieg liegt. Der Held greift ihn an, so oft er will, ein verlorener Kampf zählt wie ein Tod. Festfahren kann er sich nicht, denn das Stockwerk bleibt begehbar.
- **Durchrushen:** Wer die Siegel auslässt, spart Tage und trifft auf einen Fürsten fast in voller Stärke. Unterwegs kann er Räume durchlaufen, statt sie zu räumen. Die Wächter am Abstieg und den Fürsten muss er besiegen. So zählt Können auf dem Weg und in jedem Kampf, auf den es ankommt.

### Paket 10: Ziele der Front im Stockwerk

- Die Anker offener Portale und die Lager des Nachschubs der Dämonen liegen als Ziele im tiefsten Stockwerk, das der Held erreicht hat, wenn sie entstehen. Die Karte zeigt sie von Anfang an, denn die Lage an der Front ist bekannt.
- Zerstört der Held einen Anker, schließt sich sein Portal. Zerstört er ein Lager, schwächt das den Aufmarsch seines Abschnitts. Beides löst Alarm aus wie ein Siegel.
- Öffnet der Fürst ein neues Portal, erscheint sein Anker im tiefsten Stockwerk des Helden. Mit dem Abstieg bleiben offene Anker zurück, ihre Portale bleiben offen. Wer zu früh absteigt, hat dadurch Nachteile in der Oberwelt, und das lässt sich nur teuer rückgängig machen: über den Weg zurück, der Tage kostet, oder spät durch einen Angriff des Heeres (unten). Das Schild am Abstieg zeigt die offenen Anker.
- Ein Lager besteht nur, solange sein Aufmarsch besteht. Es entsteht im tiefsten Stockwerk des Helden und verschwindet mit dem Aufmarsch, auch wenn der Held inzwischen abgestiegen ist. Ein zurückgelassenes Lager kostet also nur den laufenden Aufmarsch, ein zurückgelassenes Portal bleibt bis zum Ende der Welt offen.
- **Angriff in der Menschenwelt:** Er ist erlaubt, aber lange sinnlos: Die Angreifer fallen, ohne etwas zu erreichen, denn der Gegner ist viel stärker, und Verteidigung ist immer wirksamer als Angriff. Bei den Menschen ist der Unterschied durch ihren Bonus und die Befestigungen groß, bei den Dämonen klein. Sinnvoll wird ein Angriff erst mit gut befestigten Linien und einem starken Heer. Dann kann er auch ein Portal zerstören, etwa eines, dessen Anker der Held zurückgelassen hat. So bekommen späte Welten einen zweiten Weg und der Strategie-Teil ein Ziel jenseits der Verteidigung. Der Held selbst greift in der Menschenwelt nicht an, dafür ist die Hölle da. Vorschlag: Vor jedem Angriff zeigt eine Vorschau die voraussichtlichen Verluste, damit kein neuer Spieler seine Truppen ahnungslos opfert. Schnelle Vorstöße mit Reitern kommen später. Einzelheiten gehören zu Teil 4d.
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
| Was der Front hilft | Erz, Größe der Gefangenengruppen und Stärke befreiter Offiziere und Kameraden: in Stockwerk 1 wie heute, jedes weitere Stockwerk 10 % des Werts von Stockwerk 1 mehr | leicht steigend. Stockwerk 6 bringt 1,5-mal so viel wie Stockwerk 1, Stockwerk 20 knapp das Dreifache. Bauten die 10 % aufeinander auf, wäre es dort das Sechsfache und in Stockwerk 50 über das Hundertfache. Mit × 1,5 wäre es schon in Stockwerk 6 fast das Achtfache. |
| Zufallsfaktor | 0,5 bis 1,5. Räume mit wichtigem Fund, Siegel oder Ziel der Front 1,0 bis 1,5 | Leichte Räume gibt es in jedem Stockwerk, wichtige Ziele kosten etwas. |
| Gefahr | gering unter 0,8 des Mittels, hoch über 1,2 | Drei klare Stufen |
| Aufmerksamkeit | wie heute: +1 je Minute im Einsatz, Verstärkung alle 15 Sekunden im Kampf. Null mit jedem Einsatz und jedem Abstieg. Ihre Stärke wächst wie die Räume um × 1,5 je Stockwerk. | besteht schon (T48) und wirkt so in jedem Stockwerk gleich |
| Tage je Einsatz | 1, in jeder Tiefe | Tag und Einsatz fallen zusammen, wie beim Fokus. |
| Thronkraft | 1 Punkt je Tag, sie sammelt sich. Ein Einsatz kostet in den Stockwerken 1 und 2 einen Punkt, ab Stockwerk 3 je Stockwerk 0,25 mehr: Stockwerk 3 kostet 1,25, Stockwerk 6 kostet 2, Stockwerk 10 kostet 3. | In Stockwerk 3 geht der Held an vier von fünf Tagen hinunter, in Stockwerk 6 an jedem zweiten. Der Preis steigt je Stockwerk um höchstens ein Viertel, der Ertrag um die Hälfte. |
| Thronstufe | senkt den Preis um 0,25, nie unter 1. Kostet so viel Energie wie die nächste Heldenstufe. | Jede Thronstufe gleicht ein Stockwerk aus. Mit vier Stufen geht der Held auch in Stockwerk 6 jeden Tag hinunter. |
| Weg zurück | 1 Tag ohne Held je Stockwerk, hinauf wie hinunter | Ein Stockwerk hinauf und zurück kostet zwei Tage, dazu die Einsätze oben: teuer genug, damit der Abstieg zählt, bezahlbar für einen echten Fehler. |
| Neu besetzt | nach 8 Spieltagen, danach nur Energie | In Tiefe 1 etwa so lange, wie ein halbes Stockwerk dauert. Tiefer räumt der Held bis dahin weniger, die Pforte wird wichtiger. |
| Überfall | 15 % je Raum, den der Held erneut betritt, mehr mit der Aufmerksamkeit. Ein Überfall ist eine Gruppe, halb so stark wie ein mittlerer Raum des Stockwerks, dazu die Aufmerksamkeit. | Zurückgehen ist möglich, aber nicht sicher. |
| Durchlaufen | Das Tor öffnet sich nach 30 Sekunden im Raum, nicht am Abstieg. | Gegen Verstärkung so lange zu überleben verlangt Können. |
| Siegel | 2 je Stockwerk, also 12 bis zum Fürsten. Jedes senkt Leben und Schaden des Fürsten und den Zuwachs seines Budgets um 5 % des Rests. Zerstören hebt die Aufmerksamkeit um 5. | Zwölf senken beides um knapp die Hälfte, 40 in einem Spiel mit 20 Stockwerken um 87 %. Addiert ergäben 40 Siegel 200 %. Wer in den ersten Welten bis Stockwerk 2 oder 3 kommt und unterwegs alle Siegel zerstört, bremst neue Portale um etwa ein Fünftel bis ein Viertel. |
| Ziele der Front | ein Anker je offenem Portal, ein Lager je Abschnitt mit starkem Aufmarsch. Zerstören hebt die Aufmerksamkeit um 5. | Ein Ziel kostet etwa so viel wie ein Siegel. |
| Gefangene | in jedem vierten Raum wie heute. In Stockwerk 1 sind drei von vier Gruppen klein (8 % des Vorrats), jede vierte ist groß (24 %). | Das Mittel bleibt dort bei 12 %. |
| Offiziere | einer je Stockwerk, im festen Teil eines Raums | In den ersten Welten liegen so zwei bis drei in Reichweite. |
| Kameraden | drei, je einer in den ersten drei Tiefen | wie die drei Marken am Gürtel der Montur |
| Gegenstand | in 8 % der Räume | etwa so viele je Welt wie heute |
| Höllensicht | Reichweite 2 ab 3 Punkten Macht, 3 ab 8, 4 ab 15. Die Schwellen wachsen wie die Grundstärke um × 1,5 je Stockwerk. | Die erste Stufe erreicht fast jeder Held auf Augenhöhe, die dritte nur einer, der auf Macht setzt oder länger bleibt. |
| Obergrenze | 10 Gegner beim Betreten, 14 mit Verstärkung. Stufe 2 zählt 2 Punkte Stärke, Stufe 3 zählt 4, je Stufe 20 % größer. Die Punkte zählen im Maßstab des Stockwerks. | Hält Räume übersichtlich und die Bildrate stabil. Höhere Stufen bringen dann vor allem Zufallsfaktor und Aufmerksamkeit. |
| Hinweise | höchstens 3 offen | Hinweise bleiben besonders. |
| Account-Stufe | keine Obergrenze. Stufe 1 bringt 30 % mehr Energie, jede weitere 97 % des vorigen Zuschlags, aber nie weniger als 2 %. Die Zuschläge bauen aufeinander auf. Jede Stufe kostet gleich viel Account-Erfahrung. Dazu etwas Startenergie und eine Freischaltung mit jeder vierten Stufe, solange es neue gibt. | Grob gerechnet bringt 1,5-mal so viel Energie ein Stockwerk. Bei etwa einer Stufe je Welt kommt der Held anfangs je Welt etwa zwei Drittel eines Stockwerks tiefer, um Stufe 30 knapp ein Drittel und ab Stufe 90 ein Zwanzigstel, ohne Ende. Insgesamt bringen 10 Stufen etwa 6 Stockwerke, 30 Stufen etwa 13 und 50 Stufen etwa 18, genug für den Fürsten in Stockwerk 20. Mit 95 % statt 97 % reichte es erst nach rund 150 Stufen. |
| Rückzug in der Menschenwelt | 3 Sekunden, in denen der Held sich bewegt, aber nicht angreift | Lang genug, dass er nicht erst im letzten Augenblick geht, kurz genug, dass ein rechtzeitiger Rückzug gelingt. |

## Balance und Zahlenmodell

Die Werte folgen später. Sie richten sich dann nach drei Richtwerten:
- **Tempo im Stockwerk** (entschieden): Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste, das sind sieben bis acht Einsätze. Wer schwächer spielt, räumt mehr und verliert Tage an der Front. Wer gut spielt, steigt früher ab und ersetzt fehlende Stärke durch Können.
- **Tempo über Welten** (Vorschlag): In der ersten Welt kommt ein mittlerer Held bis Stockwerk 2 oder 3, mit jeder weiteren Welt etwa ein halbes Stockwerk tiefer, später langsamer. Den Zuwachs bringt vor allem der Bonus der Account-Stufe auf die Energie. Hat das fertige Spiel rund 20 Stockwerke, braucht der Weg zum Fürsten so mehrere Dutzend Welten, mit den Platzhaltern etwa 50, und auch danach steigt die Siegchance nur langsam.
- **Länge einer Welt** (Vorschlag): Die erste Welt bleibt bei etwa 20 Einsätzen, also zwei bis vier Stunden (Spielkonzept, Abschnitt 7). Weil ein Einsatz in der Hölle jetzt einen Tag kostet statt bis zu drei, muss die Front dafür in etwa 20 bis 25 Tagen entscheiden statt in 35 bis 40. Spätere Welten dauern länger, weil der Held länger durchhält. Tief unten geht er aber seltener hinunter, und ein Tag ohne Einsatz kostet kaum echte Zeit. So bleiben auch sie bei vier bis sechs Stunden.

Mit dem Maßstab (Paket 3) gelten diese Verhältnisse in jedem Stockwerk. Abzustimmen sind dann vor allem der Faktor je Stockwerk, der Ertrag eines Stockwerks im Verhältnis zu diesem Faktor und das Wachstum der Front.

Das Zahlenmodell ist vorerst nachrangig, weil sich am Konzept noch viel ändert. Später braucht es diese Umbauten: das Stockwerk des Helden statt einer gewählten Tiefe, Ziele im Stockwerk statt Arten von Einsätzen, die Schwächung des Fürsten statt einer Mindestzahl an Taten, einen Tag je Einsatz ohne Kosten für Übergänge, die Thronkraft statt der Regeneration, den Weg zurück, das Ende der Welt durch einen Tod in der Menschenwelt, einen Maßstab je Stockwerk und eine Folge von Welten, in der die Account-Stufe einer Welt die nächste beschleunigt. Die Freischaltung „günstigere Übergänge“ entfällt. Der Zielwert „Siegchance auf der höchsten Stufe“ braucht eine feste Stufe, denn eine höchste gibt es nicht mehr. Welche, folgt mit der Balance.

## Reihenfolge

Ein kleiner spielbarer Kern entsteht, bevor das Konzept ganz steht. Viele Entscheidungen lassen sich erst im Spiel beurteilen, etwa ob die Abwägung zwischen Absteigen und Bleiben trägt, wie groß ein Stockwerk sein soll und wie stark die Aufmerksamkeit drückt. Was der Kern zeigt, fließt ins Konzept zurück. Seine Tickets entstehen, wenn der Plan weiter verfeinert ist, und ein großer Schub arbeitet sie ab. Sobald das Konzept steht, prüft vor Schritt 2 eine kleine Überschlagsrechnung die Verhältnisse von Stockwerk, Ertrag, Thronkraft, Account-Stufe und Front. Wechselwirkungen wie die zwischen dem Preis der Tiefe und dem Ertrag zeigen sich erst in Zahlen, das volle Zahlenmodell braucht es dafür nicht. Danach grob:
1. Kern in fünf Tickets, nach jedem spielbar. Seine Regeln kommen hinter einen Schalter.
   - Sicht auf die Nachbarräume mit zufälliger Schwierigkeit und zwei Größen von Gefangenengruppen, auf der heutigen Karte.
   - Stockwerke mit Eingang, Abstieg und Wächter, dazu der Maßstab je Stockwerk und ein Tag je Einsatz. Der feste Teil eines Raums folgt aus dem Seed, ein Stockwerk sieht also bei jedem Einsatz gleich aus.
   - Zustand der Räume im Spielstand: Geräumte Räume bleiben geräumt, Funde gibt es nur einmal, und Offiziere liegen fest.
   - Pforte: Einstieg am Eingang oder dort, wo zuletzt die Rückkehr gelang.
   - Ansicht der Höllenkarte am Thron und im Einsatz.

   Tickets des Inhabers für Assets laufen im selben Schub mit, denn sie ändern keine Regeln. Danach spielt der Inhaber mindestens eine Welt.
2. Thronkraft mit Thronstufen, bekannte Räume mit Überfällen, Durchlaufen, neue Besetzung und Beute am Todesort.
3. Siegel mit Alarm und Budget des Fürsten.
4. Ziele der Front im Stockwerk.
5. Obergrenze und Gegnerstufen.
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
- Figuren und Animationen, auch die am Durchbruch. Sie stehen im [Plan für Animationen und Figuren](plan-animationen.md).
- Der Trailer, er gehört zur Vorstellung des Spiels.
- Der Angriff in der Menschenwelt, er gehört zu Teil 4d.
- Tod und Rückzug in der Menschenwelt, sie gehören zum Verteidigungseinsatz und zum Ende einer Welt (Teil 4e, Punkt 3).
- Weitere Räume mit eigenen Aufgaben, weitere Einstiege und das Lauschen am Thron als Quelle der Aufklärung.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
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
- Durchlaufen hilft einem guten Spieler mit schwachem Helden, ersetzt aber nicht das Räumen.
- Ein Held mit viel Macht plant seinen Weg anders als einer ohne.
- Ein Hinweis führt mindestens einmal je Welt zu einem Offizier, einem Kameraden oder einem Siegel.
- Die Befreiung eines Kameraden fühlt sich auch in späteren Welten besonders an.
- Wie tief er kommt, hängt an seinem Spiel und seiner Account-Stufe.
- Auch bei hoher Aufmerksamkeit bleibt die Zahl der Gegner unter der Obergrenze, und ihre Stufen sind zu unterscheiden.

## Risiken

- **Zug nach unten:** Ein Held auf Augenhöhe holt aus jedem Stockwerk etwa gleich viel Energie. Wachsen Energie und Gegenstände langsamer als die Stärke der Räume, lohnt kein Abstieg. Wachsen sie deutlich schneller, lohnt jeder sofort. Den Ausschlag sollen bessere Gegenstände und neue Funde geben.
- **Preis der Tiefe gegen Ertrag:** Steigt der Preis je Stockwerk schneller als der Ertrag, bringt ein tieferer Einsatz je Tag weniger Energie, und der Held bliebe oben. Der Platzhalter hält den Preis deshalb deutlich unter dem Ertrag. Ohne Thronstufen kostete ein Einsatz in Stockwerk 50 trotzdem 13 Punkte. Deshalb gleicht jede Thronstufe ein Stockwerk aus.
- **Viele Tiefen:** Bei × 1,5 je Stockwerk sind die Räume im 20. Stockwerk über 2000-mal so stark wie im ersten. Das trägt nur mit einem Maßstab, in dem alles, was den Helden stärker macht, im selben Maß wächst. Feste Punkte je Stufe und Preise, die je Stufe um einen festen Betrag steigen, halten damit nicht Schritt. Deshalb rechnet auch alles, was Held und Hölle vergleicht, im Maßstab. Die Zahlen werden dabei groß, in Stockwerk 50 gehen sie in die Milliarden. Die Anzeige braucht dann Kurzformen wie Mio. und Mrd.
- **Der Held entscheidet die Front allein:** Wüchse sein Einfluss mit seiner Stärke, entschiede er nach einigen Stockwerken die Front allein, und die Welt wäre doch zu gewinnen. Dagegen stehen Erz und Verstärkung, die nur leicht wachsen, und Taten mit fester Wirkung.
- **Längere Welten:** Ein Einsatz in der Hölle kostet nur noch einen Tag statt bis zu drei. Ohne Anpassung spielt der Held in der ersten Welt mehr Einsätze, bis die Front fällt, und sie dauert länger als zwei bis vier Stunden. Die Front muss dafür in weniger Tagen entscheiden. Spätere Welten hält die Thronkraft im Rahmen (Richtwerte).
- **Gesammelte Kraft:** Die Thronkraft sammelt sich ohne Grenze. Wer früh viele Tage verteidigt, kann später tief unten öfter hinunter. Das ist eine Wahl, kein Fehler. Wird es zum Trick, bekommt die Kraft eine Obergrenze.
- **Leere Tage:** Ohne Durchbruch gibt es an einem Tag ohne Einsatz in der Hölle nichts zu tun. Das kostet kaum echte Zeit, kann sich aber wie Warten anfühlen, gerade wenn der Spieler lieber in die Hölle will.
- **Billiger Tod:** Ohne Tage und eigene Energie kostet ein Tod weniger als heute. Leichtsinn bremsen die Beute am Todesort, die Gefangenen in Ketten, die Pforte, die sich nur mit einer gelungenen Rückkehr öffnet, und tief unten die verbrauchte Thronkraft. Eine Welt trägt dann deutlich mehr als die vier bis sechs Tode aus dem Spielkonzept (Abschnitt 6), wie es zu einem Soulslike passt.
- **Zurückgelassene Portale:** Jedes Portal, dessen Anker der Held zurücklässt, speist die Front bis zum Ende der Welt. Ein früher Abstieg kann so eine Welt entscheiden, gerade wenn der Fürst kurz davor ein Portal geöffnet hat. Das ist gewollt. Dagegen stehen das Schild am Abstieg, der Weg zurück und spät ein Angriff des Heeres (Paket 10).
- **Weg zurück als Normalfall:** Ist er billig, holt jeder nach, was er zurückgelassen hat, und der Abstieg verliert sein Gewicht. Er muss deshalb spürbar kosten: Tage ohne Held, die Pforte und den Weg durch neu besetzte Räume. Reicht das nicht, geht er je Stockwerk nur einmal.
- **Sinnlose Angriffe:** Ist ein Angriff erlaubt, aber lange sinnlos, opfert ein neuer Spieler vielleicht Truppen, ohne es zu ahnen. Dagegen steht die Vorschau der Verluste (Paket 10).
- **Verteidigung wird gemieden:** Beendet ein Tod in der Menschenwelt die Welt, verteidigt ein vorsichtiger Spieler vielleicht kaum noch oder zieht sich sofort zurück. Das Halten muss sich dann lohnen, etwa mit mehr Energie für einen ganz gehaltenen Durchbruch.
- **Ein Fehler beendet die Welt:** Ein Verteidigungseinsatz dauert etwa 5 Minuten, eine Welt Stunden. Das passt zu einem Roguelike, verlangt aber einen Rückzug, der immer möglich ist, und eine klare Warnung vor dem ersten Verteidigungseinsatz. Der Prolog in der Hölle stützt die Regel, denn er zeigt, dass der Thron den Helden nur aus der Hölle zurückholt.
- **Beenden als Ausweg:** Weil Beenden mitten in der Verteidigung als Rückzug ohne Energie zählt, entkommt ein Spieler kurz vor dem Tod mit einem Klick, ohne die Sekunden des Rückzugs. Das ist seine eigene Entscheidung, er nimmt sich damit die Spannung. Der Nachteil ist klein: Er verliert die Energie, und der Durchbruch bleibt offen. Ein härterer Nachteil träfe vor allem Spieler, deren Spiel abstürzt.
- **Dieselben Kameraden in jeder Welt:** In jeder Welt liegen dieselben Kameraden in Ketten. Wer sie zum zwanzigsten Mal befreit, spürt den Fund kaum noch. Dagegen stehen ihr Raum, der in jeder Welt ein anderer ist, und die Story: Von den Menschen erinnert sich nur der Held an frühere Welten, für die Kameraden ist jede Befreiung die erste. Erzählt jede Befreiung ein Stück ihrer Geschichte weiter, wird die Wiederholung zum Fortschritt, das kostet aber Text.
- **Durchlaufen als Normalfall:** Die Zeit, nach der sich ein Tor öffnet, muss länger sein, als ein Held zum Räumen braucht, der den Raum räumen kann. Sonst wird Durchlaufen der übliche Weg, und neu besetzte Räume und die Pforte verlieren ihren Wert.
- **Flucht nach vorn:** Weil der Abstieg die Aufmerksamkeit auf null setzt, lohnt er sich gerade dann, wenn sie hoch ist. Dagegen steht der Wächter am Abstieg, gegen den der Held mit voller Aufmerksamkeit kämpft.
- **Bleiben kostet nur Tage:** Weil die Aufmerksamkeit jeden Tag bei null beginnt und die Tiefe keine Energie kostet, machen nur die Front und die Funde, die es je Stockwerk nur einmal gibt, das Bleiben teuer. Reicht das nicht, kommen die halbe Energie neu besetzter Räume und das Minimum der Aufmerksamkeit aus der Reserve.
- **Rekord mit Ende:** Mit drei Tiefen wächst der Rekord „tiefstes Stockwerk“ nach einigen Welten nicht mehr. Mehr Tiefen und Erweiterungen schieben das hinaus. Danach zeigen die zerstörten Siegel und der Endkampf den Fortschritt.
- **Falsche Abstiege:** Mit dem Abstieg bleibt zurück, was der Held nicht geholt hat, und wer zu früh absteigt, schafft kaum Räume. Das ist gewollt hart. Festfahren kann sich der Held aber kaum: Wer den Wächter besiegt hat, schafft im nächsten Stockwerk mindestens die leichten Räume, und die Sicht zeigt sie. Dazu warnt das Schild am Abstieg, und der Weg zurück ist ein teurer Ausweg.
- **Spirale nach Toden:** Wer oft stirbt, bringt wenig nach oben, während die Front Tag für Tag stärker wird, und ein Abstieg zählt trotzdem. Das ist gewollt hart.
- **Ohne Account-Stufe kein Fortschritt:** Bis es sie gibt, ist jede Welt gleich, und der Held kommt immer gleich tief.
- **Unbegrenzte Macht gegen eine Hölle mit Ende:** Weil die Macht ohne Grenze wächst, besiegt mit genug Welten jeder den Fürsten, auch wenn der Zuwachs abflacht. Mit dem Mindestwert kommt der Held ab Stufe 90 alle 20 Stufen ein Stockwerk tiefer. Das passt zu einem Spiel, das man fast nie gewinnt, aber irgendwann gewinnen kann. Erweiterungen mit neuen Tiefen schieben das Ende hinaus. Ab etwa Stufe 32 sind zudem die rund acht Freischaltungen von Version 1 vergeben, spätere Stufen bringen dann nur noch wenig Energie und sind kaum zu spüren. Erweiterungen sollten deshalb auch neue Freischaltungen bringen.
- **Stufen je Welt:** Die Formel der Account-Stufe rechnet mit etwa einer Stufe je Welt. Eine tiefe Welt bringt aber mehr Meilensteine als eine flache, bei gleichen Kosten je Stufe also mehr Stufen. Dann flacht der Fortschritt je Welt weniger ab, als die Formel zeigt, und der Fürst kommt früher. Die Überschlagsrechnung prüft Formel und Account-Erfahrung zusammen.
- **Ungewissheit schwindet:** Mit Sicht, Höllensicht, Hinweisen, bekanntem Abstieg und Gedächtnis kennt der Held viel. Dagegen stehen die verborgene Mischung, Verstärkung, Überfälle, neue Besetzungen und jedes neue Stockwerk.
- **Mehr Funde stärken die Front:** Offiziere, Kameraden, Befreite, Siegel und Ziele der Front verlängern Welten, und schon heute siegt das starke Profil zu oft ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- **Ungleiche Attribute:** Zähigkeit wirkt doppelt aufs Überleben, Macht trägt drei Wirkungen. Werden die Talente ausgebaut, sind Bollwerk 2 und die Heilung durch Zähigkeit gemeinsam abzustimmen.
- **Zähe Gegner:** Stufen mit nur mehr Leben und Schaden fühlen sich zäh an. Größe und Farbe machen sie erkennbar, eigenes Verhalten kommt später (Teil 4b).
- **Kern und Zahlenmodell:** Der Kern ändert Regeln, die auch das Zahlenmodell rechnet, deshalb kommen sie hinter einen Schalter. Bleibt er im Zahlenmodell lange aus, laufen Spiel und Zahlenmodell auseinander, und die Überschlagsrechnung muss das aufholen.
- **Großer Schub:** Viele Tickets auf einmal bauen auf Annahmen, die erst das Spielen prüft. Deshalb umfasst der erste Schub nur den Kern und Assets. Thronkraft, Siegel und Ziele der Front kommen erst, wenn sich gezeigt hat, ob Stockwerke und Abstieg tragen.
- **Trailer verspricht zu viel:** Zeigt er große Schlachten, erwartet der Spieler sie im Spiel. Gespielt werden aber der Held in der Hölle und am Durchbruch, die Schlachten nur als Karte und Kampfbericht. Deshalb zeigt der Trailer die Schlachten als Prolog und sonst nur Figuren, die es im Spiel gibt oder bald gibt. Der Fürst erscheint nur als Schatten, der Rivale nur als Stimme, die nicht verrät, wem sie gehört. Der Trailer entsteht spät, wenn Held und Dämonen fertig aussehen, mit dem Charakterblatt des Helden als Vorlage.
- **Stimme ohne Aufgabe:** Spricht der Rivale nur in Texten und im Trailer, merkt der Spieler im Spiel nichts von ihm. Als Erklärer am Anfang bekäme die Stimme eine Aufgabe, die er spürt (Frage 1).
- **Kern ohne Gegengewichte:** Im Kern fehlen Siegel, Ziele der Front und Thronkraft. Er zeigt die Abwägung deshalb nur zum Teil: Bleiben kostet Tage an der Front, Absteigen bringt neue Funde und bessere Gegenstände. Ob zurückgelassene Anker schwer genug wiegen, zeigt erst Schritt 4. Die Thronkraft wirkt ohnehin erst ab Stockwerk 3, das die ersten Welten kaum erreichen.
- **Umfang:** Stockwerke, Wächter, Pforte, Thronkraft, Weg zurück, bekannte Räume, Durchlaufen, Überfälle, Besetzung, Beute am Todesort, Siegel, Ziele der Front, eine verschiebbare Karte und der Spielstand bleiben der größte Brocken. Kleiner wird er dadurch, dass je Stockwerk nur betretene Räume gespeichert werden, die Aufmerksamkeit schon besteht und die Arten von Einsätzen in der Hölle entfallen.
- **Leistung:** Die Obergrenze schützt auch die Bildrate, denn viele Figuren mit Skelett kosten Rechenzeit.

## Offene Fragen

Entscheidung des Inhabers:
1. **Welche Aufgabe hat die Stimme im Spiel?** Der Inhaber überlegt sich das noch, etwa als Erklärer am Anfang, als Tutorial. Vorschlag dazu: Sie erklärt jede Sache einmal, wenn der Spieler sie zum ersten Mal braucht, etwa beim ersten Abstieg, beim ersten Gefangenen und beim ersten Durchbruch. Das geschieht nur in der ersten Welt, danach schweigt sie dazu, denn der Held erinnert sich. Was sie sagt, steht auch als Text auf dem Bildschirm. Später zeigt sie Siegel, denn der Rivale will den Fürsten geschwächt sehen. Das Lauschen bleibt, was es ist: Der Held hört die Dämonen des Fürsten mit. Weil der Spieler der Stimme von Anfang an vertraut, trifft ihn die Enthüllung im Abspann umso stärker. Ob ihre Macht in der Story der Grund für die Account-Stufe ist, bleibt offen.
2. **Wie wird der Held für den Fürsten vom Menschen von vielen zur Bedrohung?** Die Story-Phasen beginnen in jeder Welt neu. Nach einigen Dutzend Welten kennt der Spieler ihre Texte, und die Story stünde über die Welten still. Vorschlag: Über die Welten durchläuft der Fürst drei Stufen, nur in Worten. Sie hängen an Rekorden, die über alle Welten zählen:
   - **Mensch von vielen:** Beim Lauschen erwähnt der Fürst den Helden nicht, nur die Dämonen der Welt spotten über ihn.
   - **Ärgernis:** Erreicht der Held zum ersten Mal Tiefe 2, als Platzhalter, nimmt der Fürst ihn wahr und spottet über ihn.
   - **Bedrohung:** Erreicht er zum ersten Mal Tiefe 3, wird aus dem Spott Unruhe.

   Dazu bringt jeder neue Rekord ein Stück Story, das nur einmal kommt, etwa eine Erinnerung an einen Kameraden bei seiner ersten Befreiung oder einen Hinweis der Stimme. Die Story-Phasen einer Welt laufen weiter, aber mit wenigen, kurzen Texten. So geht die Story über die Welten weiter, auch wenn jede Welt neu beginnt.
3. **Kann der Fürst in der Phase des Hochmuts fallen?** Tötet ein Held mit hohem Schaden ihn, bevor er ernst macht, wird der Endkampf zum Trick. Vorschlag: nein. Die Phase endet an einer festen Schwelle seines Lebens, als Platzhalter bei der Hälfte, danach kämpft er mit voller Kraft. Der Gewinn des guten Spielers ist der Schaden, den er bis dahin leicht anrichtet.
4. **Wie heißen der Orden und die Eliteeinheit des Helden?** Das eilt nicht, gebraucht wird es erst für die Texte des Prologs und der Oberfläche. Vorschlag für später: Der Orden heißt Hellbound, die Eliteeinheit Vorhut, denn sie geht den Hellbound voran. Der Name Hellbound meint „die in die Hölle gehen“ und „an die Hölle gebunden“ (Story, Abschnitt 7). Ganz trifft er nur auf den Helden zu. Im Code bleiben die alten Namen intern, wie bei „legende“, etwa die Montur `held_nachhut`.
5. **Soll der Plan vor den Tickets schlanker werden?** Er umfasst über 370 Zeilen, seine Grundlage über 70 Punkte. Viele betreffen Prolog, Thron, Fürst, Rivale, Stimme, Trailer und Namen und stehen auch im Spielkonzept und in der Story. Wer ein Ticket des Kerns bearbeitet, muss sie trotzdem lesen, und doppelte Texte laufen auseinander. Vorschlag: Vor dem ersten Schub wandern diese Punkte ganz in Story und Spielkonzept. Plan 4c behält nur, was die Hölle braucht, und verweist auf den Rest. Für die fünf Tickets des Kerns ist nichts mehr offen, die übrigen Fragen hier betreffen nur die Story.
