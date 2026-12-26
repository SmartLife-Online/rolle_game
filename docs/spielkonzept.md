# Hellbound – Spielkonzept

> **Status:** Stand 19. Dezember 2026, mit den Ergebnissen von zwei Analysen durch andere LLMs und einer Recherche zu Technik und Assets (Abschnitt 9). Dieses Dokument hält fest, was das Spiel sein soll. Wie und in welcher Reihenfolge es entsteht, steht im [Umsetzungsplan](umsetzungsplan.md), die Story in [story.md](story.md). Jeder Abschnitt trennt **Entschieden** von **Vorschlägen**, die noch bestätigt werden müssen. Entscheidungen tragen ihr Datum. Ändert sich eine, ersetzt die neue die alte direkt, ohne Streichung. Der Verlauf steht in Git. Das Projekt ist in der Findungsphase: Das Konzept entsteht Schritt für Schritt, auch tiefgreifende Änderungen sind möglich.

## Kurzbeschreibung

Hellbound ist ein Einzelspieler-Spiel aus zwei Teilen. Im Action-Teil steuert man den Helden direkt, in Einsätzen in der Hölle und an der Front der Menschenwelt. Im Strategie-Teil baut man die eigene Basis aus und weist die Truppen, die aus dem gehaltenen Gebiet nachrücken, den Verteidigungslinien zu.

Jede Spielwelt ist ein Durchgang: Die Dämonen werden immer stärker, und das Ziel ist, die Menschheit so lange wie möglich am Leben zu halten. Den Dämonenfürsten zu besiegen ist möglich, aber nahezu unschaffbar. Nach jedem Durchgang erwacht der Held in einer neuen, sehr ähnlichen Parallelwelt. Eine Account-Stufe sorgt dafür, dass er dort schneller stark wird: Mit ihr behält er von jedem Dämonenkern mehr, am Anfang 1 %, am Ende 100 %. Diese volle Macht ist extrem schwer zu erreichen.

## 1. Rahmen

**Entschieden**
- Entwicklung allein mit KI-Unterstützung.
- Bis Schritt 3 des Umsetzungsplans urteilt nur der Inhaber, ohne Rückmeldung anderer Spieler. Das gilt auch für die erste spielbare Schleife in Schritt 3 (entschieden am 7. und 8. Dezember 2026, Ticket T19).
- Bilder entstehen mit Higgsfield: die Bilder der Einheiten im Strategie-Teil, Vorlagen für Gegenstände und Umgebungen, Hintergrundbilder und Standbilder, später vielleicht auch Videos im Spiel. Auch die Charakterblätter für die 3D-Figuren, also Held und Gegner, entstehen mit Higgsfield und gehen von dort ins 3D-Werkzeug (entschieden am 8. Dezember 2026, Abschnitt 9).
- Zugang zu Higgsfield über die API mit Guthaben nach Verbrauch statt über ein Abo (entschieden am 7. Dezember 2026). Das Skript `werkzeuge/bild.py` erzeugt die Bilder und trägt sie in `assets/QUELLEN.md` ein (README).
- Ein Trailer entsteht später als KI-Video (entschieden am 19. Dezember 2026):
  - Er zeigt größere Schlachten als Prolog, etwa den großen Angriff aus dem Prolog des Spiels, und sonst nur Figuren, die es im Spiel gibt oder bald gibt.
  - Man hört darin, wie der Thron den Helden ruft.
  - Der Fürst erscheint nur als Schatten, der Rivale nur als Stimme, die nicht verrät, wem sie gehört.
  - Für die KI-Videos entstehen grobe Modelle als Vorlage ([Plan für Animationen und Figuren](plan-animationen.md)).
- Das Spiel ist zunächst nur für den eigenen Gebrauch und für Freunde gedacht. Kosten und Datenschutz der KI-Dienste werden erst geklärt, wenn eine Veröffentlichung ansteht.
- Zuerst spielt jeder in seiner eigenen Welt, weil das schneller zu entwickeln ist. Eine gemeinsame Welt ist eine Option für eine spätere Version.
- Konzept und Code des Spiels stehen öffentlich in diesem Repo, damit andere LLMs beides lesen können. Assets wie Bilder, Grafiken, Videos, Audio und 3D-Modelle kommen nie ins Git. Sie werden dafür zu groß, und ein öffentliches Repo wäre bereits eine Veröffentlichung: Viele Lizenzen erlauben zwar, Modelle oder Animationen im Spiel zu nutzen, aber nicht, die Dateien weiterzugeben. Die Assets liegen nur im Projektordner auf dem PC und in dessen Datensicherung.

**Vorschläge**
- „Hellbound“ bleibt vorerst Arbeitstitel. Der Name ist bereits vergeben (unter anderem ein Shooter von 2020 und eine Serie), „The Revenant“ ist ein bekannter Film. Vor einer Veröffentlichung prüfen.

## 2. Umfang von Version 1

**Entschieden**
- Ein Held und ein Dämonenfürst, dessen Reich drei Höllentiefen mit je sieben Stockwerken hat. Das fertige Spiel hat deutlich mehr Tiefen (Abschnitt 4).
- Drei bis vier Gegnertypen mit Varianten. Elitegegner sind in der Regel größere, umgefärbte Fassungen bestehender Gegner. Ausnahme ist der Glutwächter in der Hölle mit eigenem Modell (Ticket T79). Er steht nur am Abstieg, in den Räumen ersetzt ihn ein großer Höllengolem (entschieden am 23. Dezember 2026, [Plan für Teil 4b](plan-teil-4b.md)).
- Die erste Welt hat drei Frontabschnitte mit je zwei Linien. Spätere Welten werden vor allem über zusätzliche Linien länger (Abschnitt 7).
- Rund acht Freischaltungen für die Account-Stufe, umgesetzt als Regel- und Zahlenänderungen statt als neue Modelle.
- Körperveränderungen des Helden als Shader- und Leuchteffekte.
- Der Heldenausbau: Stufen, Attribute, Talente und Ausrüstung (entschieden am 9. Dezember 2026, Abschnitt 6).
- Der Prolog mit Standbildern und dem spielbaren Ende vor dem Thron, gespielt nur in der ersten Welt (entschieden am 19. Dezember 2026, Abschnitt 4).
- Die Story-Phasen I bis V, also bis zum Namen „The Revenant“.
- Die Story läuft in jeder Welt gleich ab, nur einzelne Sätze reagieren auf Taten und Rekorde (entschieden am 22. Dezember 2026, Abschnitt 7).
- Das Lauschen am Thron in einfacher Form, mit vorab geschriebenen Texten. Es bleibt, weil der Spieler darüber den Namen „The Revenant“ mithört, den Höhepunkt der Phasen I bis V.
- Version 1 nutzt kein LLM zur Laufzeit und braucht deshalb keinen API-Schlüssel (Abschnitt 8).
- Version 1 entsteht über eine erste spielbare Schleife. Danach kommen die Inhalte einzeln dazu (Abschnitt 11).
- Zurückgestellt bis nach Version 1: die Festung des Feldherrn und der Kampf gegen ihn (26. Dezember 2026, Abschnitt 5), gemeinsame Welten, Pakte mit Dämonenfürsten, weitere Fürsten, ein LLM zur Laufzeit, JEV im Spiel und Welten über sechs Stunden.

**Vorschläge**
- Ebenfalls erst nach Version 1:
  - das Tor des Throns, das sich in beide Richtungen öffnet (Abschnitt 6);
  - die Kirche als offener Gegner, frühestens mit Story-Phase VII.

  Das Tor verstärkt Abwärtsspiralen. Die Kirche braucht den Helden und geht laut Story nur indirekt gegen ihn vor.

## 3. Spielaufbau

**Entschieden**
- Das Spiel hat zwei Teile:
  - **Action:** Der Held wird direkt gesteuert.
  - **Strategie:** Truppen aus gewonnenen Siedlungen aufstellen, über die Karte der Front führen und Befestigungen bauen (entschieden am 11. Dezember 2026, Abschnitt 5). Die Schlachten laufen automatisch ab.
- Der Spieler befehligt nur seine eigenen Truppen. Die übrigen Frontabschnitte hält die Kirche, gesteuert von einer KI (Abschnitt 8).
- Der Held kämpft auch in der Menschenwelt, wenn eine Linie bricht.
- Alle menschlichen Kampfeinheiten sind männlich. Das gilt für die Vorhut, die Truppen der Kirche und die kämpfenden Geister. Der erste der drei Kameraden heißt Alvar. Sein Zeichen ist das geflügelte Schwert (entschieden am 21. Dezember 2026).
- Die benannten Kameraden des Helden sind drei Hellbound, wie die drei Marken am Gürtel der Montur (Abschnitt 6). Mit dem Helden gehörten sie zur Elite der Vorhut und fielen im Prolog (Abschnitt 4). Der Held befreit ihre Seelen aus den Ketten. Sie kämpfen als besondere Einheiten an der Front, und wer fällt, liegt wieder in Ketten, wie jeder Geist (entschieden am 19. Dezember 2026, Abschnitt 10).

**Vorschläge**
- Beide Teile sind über die Spielzeit (Abschnitt 7) und die Währungen (Abschnitt 10) verbunden. Während der Held im Einsatz ist, geht der Krieg an der Front weiter.
- Die Front liefert Anlässe für Einsätze. Sammelt sich zum Beispiel eine Dämonenarmee vor einem Frontabschnitt, zerstört der Held in der Hölle ihren Nachschub.
- Daraus ergibt sich die zentrale Entscheidung des Spiels: selbst eine Linie verteidigen oder in der Hölle die nächste Welle schwächen. Je nach Lage muss beides die richtige Wahl sein können.
- Eine Einsatzvorschau zeigt, was ein Einsatz an der Front voraussichtlich bewirkt. Kampfberichte nennen die Ursachen eines Ausgangs, etwa zu wenige Truppen, ein Portal im Rücken oder einen Abzug der Kirche. Die Ursachen stammen aus den Spieldaten.
- Der Strategie-Teil bleibt bewusst einfach: Karte, Menüs, Zahlen und Kampfberichte. Einheiten brauchen dann nur Bilder, keine 3D-Modelle. Trotzdem braucht er echte Entscheidungen:
  - Einheiten als Konter gegen bestimmte Gegner (entschieden am 11. Dezember 2026, Abschnitt 5);
  - Zuweisungen mit Risiko;
  - die Verwendung von Erz für die Front und Energie für den Helden, sofort oder später (Abschnitt 10);
  - Bitten an die Kirche, die Rückhalt kosten (Abschnitt 10).

## 4. Einsätze des Helden

**Entschieden**

*Einsätze und Kampf*
- Einsätze in der Hölle mit den Aufgaben aus der Story: Infrastruktur zerstören, Nachschub stören, Dämonen ausschalten, Artefakte bergen, Energie gewinnen.
- Verteidigungseinsätze in der Menschenwelt, wenn eine Linie bricht.
- Portale der Dämonen schließen (Abschnitt 5).
- Auch ein Verteidigungseinsatz bringt dem Helden Energie, aber weniger als ein Einsatz in der Hölle (entschieden am 10. Dezember 2026, Ticket T45). Höhe und Einzelheiten stehen unter den Vorschlägen.
- Verteidigungseinsätze entstehen nur aus Durchbrüchen. Durchbrüche sind die zentrale Mechanik der Front: Bei einem Sturm und mit kleiner Wahrscheinlichkeit an jedem Tag bricht eine Linie an einer Stelle. Der Durchbruch bleibt einige Tage offen, im Modell fünf, und kostet die Linie täglich zusätzlich. Danach endet er von selbst. Vorzeitig schließt ihn nur ein erfolgreicher Verteidigungseinsatz des Helden. Erst dadurch ist Verteidigen je nach Lage die richtige Wahl (entschieden am 7. Dezember 2026, [Ergebnisse des Zahlenmodells](ergebnisse-zahlenmodell.md)). Die Balance hängt daran, wie schwer Verteidigungseinsätze im Spiel wirklich sind. Schritt 3 zeichnet deshalb ihre echten Erfolgsquoten auf.
- Bei Verteidigungseinsätzen kämpft der Held am Durchbruch. Die Trupps des Abschnitts stehen dort als wenige gescriptete Figuren ohne eigenes Kampfverhalten, Bogenschützen schießen von der Mauer in festen Salven. Sie treffen mit einem Anteil am Leben der Dämonen, nach ihrer Stärke im Strategie-Teil (entschieden am 20. Dezember 2026). So bleiben die Einheiten des Strategie-Teils Bilder (entschieden am 19. Dezember 2026, Abschnitt 3).
- Der Verteidigungseinsatz rechnet im Maßstab des tiefsten Stockwerks, das der Held erreicht hat: Leben und Schaden der Dämonen, die Heilung und die Energie wachsen wie die Räume dort. Wie viele Dämonen kommen, bestimmt die Stärke des Durchbruchs im Strategie-Teil. So bleibt die Verteidigung gefährlich, und wer zu früh absteigt, verteidigt gegen zu starke Dämonen (entschieden am 20. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)).
- Einsätze bestehen vor allem daraus, sich zu einem Ziel durchzukämpfen, etwa zu einem Portal, einem Artefakt oder einem Anführer (entschieden am 7. Dezember 2026, nach der Kampf-Probe). Die Kampf-Probe mit ihren Wellen prüft dafür nur die Grundlage: Angriffe, Ausweichen und Ankündigungen.
- Vorbild für das Kampfsystem sind die Diablo-Spiele, als Ideengeber und nicht als Kopie. Übernommen werden Grundsätze, keine Inhalte. Normale Gegner schlagen oft und schwach zu. Ihre Hiebe zeigen sich nur am Ausholen. Marken am Boden gibt es nur für große Angriffe, denen der Held ausweicht. Der Held hat die größere Reichweite als die Hiebe der Gegner (entschieden am 9. Dezember 2026, Ticket T30).
- Neben den Nahkämpfern gibt es Fernkampfgegner. Der erste ist der Hexer: Er hält wenig aus, hält Abstand zum Helden und wirkt aus der Ferne einen Zauber, der eine Wirkzeit braucht. Jeder Treffer bricht den Zauber ab, dann beginnt der Hexer von vorn. Einen anderen Fernangriff hat er nicht, aus der Nähe schlägt er nur schwach zu. Die anderen Gegner stehen zwischen ihm und dem Helden. Der Held muss ihn treffen oder töten, bevor der Zauber wirkt (entschieden am 10. Dezember 2026, Ticket T49).
- Der Zauber des Hexers trifft nur auf Sicht: Wände und Säulen zwischen Hexer und Held halten ihn auf (entschieden am 10. Dezember 2026, Ticket T49).
- Der Hexer beginnt den Zauber nur, wenn er den Helden sieht. Sieht er ihn nicht, sucht er einen Platz mit freier Sicht. Tritt der Held erst während der Wirkzeit in Deckung, endet der Zauber am Hindernis. Steht eine Säule im Weg, laufen alle Gegner um sie herum (entschieden am 10. Dezember 2026, Ticket T53).
- Der Imp beginnt seinen geraden Ansturm nur bei freier Bahn bis zum Helden und umläuft Deckung auf dieser Strecke vor dem Angriff (Ticket T73).
- In der Hölle tritt ein großer Feuerdämon mit eigenem Modell als Elitegegner auf (Ticket T79).

*Prolog* (entschieden am 19. Dezember 2026)
- Der Prolog wird nur in der ersten Welt gespielt. Er spielt in der Hölle. Damals war jeder, der dort starb, wirklich tot.
- Die Vorhut ist der Orden, der in die Hölle geht, nie groß: mehr als ein Trupp, aber nur einige hundert Soldaten. Magier öffneten ihr für kurze Einsätze ein Portal in die Hölle und hielten es eine Zeit lang offen. Bis dahin musste sie ihre Mission abschließen und zurück sein. Wo es sich öffnete, ließ sich nur grob bestimmen (entschieden am 26. Dezember 2026). Die Ausfallquote war hoch, weil die Einsätze so gefährlich und schwer waren.
- Die Hellbound sind die Eliteeinheit der Vorhut, wie SEAL Team 6 bei den SEALs. Der Held führt sie an, weil er der Klügste, Stärkste und Mutigste von ihnen ist, und seine drei Kameraden gehören zu ihnen (entschieden am 26. Dezember 2026). Offiziere und Unteroffiziere sind die Besten der Vorhut, sie steigen als gute Kämpfer und Führer auf.
- Weil die Menschheit am Ende steht, wagt die Vorhut einen großen Angriff. Sein Ziel ist der Thron. Sie weiß nicht, was er ist oder bewirkt, nur dass dort ein mächtiges Artefakt liegt, das den Krieg wenden kann. Die Kunde vom Thron kommt aus dem Ruf, den der Held schon vor dem Angriff hört.
- Der Rivale verrät den Angriff an den Fürsten, denn er braucht den Helden allein am Thron. Die Vorhut gerät in eine Falle, das Portal ihrer Magier für den Rückweg schließt sich zu früh, und alle außer dem Helden fallen (entschieden am 26. Dezember 2026). Der Held hält die Falle für die des Fürsten und gibt sich die Schuld.
- Als alle seine Kameraden gefallen sind, besteigt der Held im letzten Augenblick den Thron. Der Thron tötet jeden Menschen, der ihn besteigt, nur den Helden nimmt er an. Die Bindung reißt den Thron mit ihm aus der Hölle in die Basis der Vorhut, das ist der Raub des Throns. Seitdem ist der Held allein, steht aus der Hölle immer wieder auf und steigt immer wieder hinab ([Story](story.md), Abschnitt 4).
- Die Dämonen des Fürsten merken, wie stark der Thron ist, und wollen ihn zerstören.
- Ablauf:
  1. Standbilder erzählen, wie die Vorhut zum großen Angriff in die Hölle hinabsteigt und in die Falle gerät.
  2. Spielbar ist nur das Ende: Der Rückweg ist zu, und der Held hält mit seinen drei Kameraden vor dem Thron gegen die Wellen der Dämonen, eine Schlacht, die man nicht gewinnen, nur verlängern kann. Sie lehrt das Halten gegen Wellen, das der Held danach bei jeder Rückkehr braucht.
  3. Die Kameraden fallen, im letzten Augenblick besteigt der Held den Thron. Er erwacht an ihm in der Basis der Vorhut.
- Der Orden heißt Vorhut, seine Elite Hellbound (entschieden am 26. Dezember 2026). Die Kirche schuf die Vorhut und verstieß sie, als sie die Kräfte der Hölle zu nutzen begann. Hellbound war zuerst ein Schimpfname der Kirche. *Vorschlag:* Er traf von Anfang an die Elite, weil sie am tiefsten hinabging, und sie hat ihn trotzig übernommen. Im Code bleiben alte Namen intern, etwa die Montur `held_nachhut` (entschieden am 20. Dezember 2026, [Story](story.md), Abschnitt 2).

*Thron und Rivale* (entschieden am 19. Dezember 2026)
- Der Thron ist ein uraltes Artefakt, das die Dämonen korrumpiert haben (entschieden am 26. Dezember 2026). Hingestellt hat ihn dort der Rivale, ein gestürzter Dämonenfürst. Der Fürst, gegen den der Held kämpft, hat ihn zusammen mit einem anderen Fürsten betrogen und ihm seine Macht genommen. Um sich zu rächen, zieht der Rivale mit dem Thron den Helden an, damit er den Fürsten schwächt. Er will den Platz beider Fürsten (entschieden am 26. Dezember 2026).
- Der Rivale hat gerade ihn gewählt, weil er seine Stärke gesehen hat: Der Held ist der Anführer der Hellbound. Mehr erklärt das Spiel dazu nicht (entschieden am 26. Dezember 2026).
- Die Dämonenfürsten sind nicht die höchsten Mächte. Jeder ist einer von vielen Generälen und herrscht über Dutzende bis Hunderte Welten.
- Der Thron ruft den Helden, und lange weiß der Held nicht, wer zu ihm spricht und was er tun soll. Er hält die Stimme für den Thron selbst. Wer spricht, erfährt er erst im Abspann des Siegs über den Fürsten (Abschnitt 5). Die genaue Story entsteht später.
- Die Stimme:
  - Am Anfang des Spiels erklärt sie dem Helden seine neue Kraft, aber nur, was er sofort braucht: dass er am Thron wieder aufsteht, das Rückkehr-Ritual und die Energie. Alles Weitere erklärt sie in der ersten Welt einmal, wenn der Spieler es zum ersten Mal braucht, etwa beim ersten Abstieg, beim ersten Gefangenen und beim ersten Durchbruch, zusätzlich als Text auf dem Bildschirm.
  - Zu Beginn jeder neuen Welt erklärt sie die Lage dort, in zwei bis drei Sätzen: was diese Welt von der vorigen unterscheidet und wie weit der Held zuletzt kam. Jede neue Freischaltung erklärt sie beim ersten Mal. Der Spieler kann sie überspringen.
  - Was sie über die Regeln sagt, stimmt immer. Ihre eigenen Ziele zeigen sich nur darin, worauf sie zeigt.
  - Später hilft sie dem Helden, große Dinge zu finden, die für den Kampf gegen den Fürsten wichtig sind, also was dem Rivalen dient, etwa Siegel und Artefakte. Gewöhnliche Gegenstände und frühere Soldaten, also Gefangene, Kameraden und Offiziere, zeigt sie nie (entschieden am 20. Dezember 2026). Den Menschen helfen die Hinweise der Befreiten.

*Gefangene und Kameraden*
- Dass der Held nicht tot bleibt, erfahren die Menschen als Gerücht von Befreiten. Sie haben ihn unten ums Überleben kämpfen sehen, manche auch, wie er aussichtslos kämpft oder stirbt und ihnen dabei noch zur Flucht hilft (entschieden am 26. Dezember 2026).
- Die Dämonen nehmen lebende Menschen gefangen und halten sie in der Hölle in Ketten, um ihnen die Lebensenergie abzusaugen. Die Gefangenen altern und sterben dabei nicht und liefern den Dämonen ständig Energie, mit der sie Portale öffnen und offen halten. Verschleppt werden Menschen, die beim Fall einer Linie nicht evakuiert sind, Menschen hinter einem offenen Durchbruch und ein Teil der Truppen, die beim Fall einer Linie verloren gehen (entschieden am 11. Dezember 2026).
- Der Held befreit Gefangene nebenbei bei jedem erfolgreichen Einsatz in der Hölle, eine eigene Einsatzart gibt es nicht. Sie liegen als Fund in manchen Räumen, wie das Erz, und zählen nach der Rückkehr als gewonnene Menschen. Sie kämpfen an der Front und ergänzen den Nachschub aus dem gehaltenen Gebiet, ersetzen ihn aber nicht (Abschnitt 10). Wer an der Front viel verliert, findet unten mehr Gefangene, das wirkt als schwache bremsende Regel (Abschnitt 5). Das Zahlenmodell trägt die Regel, die Dauer der ersten Welt aber nur knapp ([Ergebnisse](ergebnisse-zahlenmodell.md), 8. Dezember 2026) (entschieden am 7., 8. und 11. Dezember 2026).
- Die drei Kameraden des Helden sind im Prolog gefallen. Ihre Seelen liegen in Ketten, je einer in den ersten drei Tiefen. Ins Leben kehren sie nicht zurück, befreit kämpfen sie als Geister an der Front, als besondere Elite-Einheiten (Abschnitt 10). Wer fällt, liegt wieder in Ketten (entschieden am 19. Dezember 2026). Im Spiel ändern sich dafür nur die Texte, Code und Spielstand behalten „legende“.
- In jedem Stockwerk liegt ein Offizier, fest in seinem Raum wie Erz und Siegel. Offiziere sind Soldaten der Vorhut, die bei früheren Einsätzen gefallen sind (entschieden am 19. Dezember 2026).

*Räume und Rückkehr*
- Die Räume bilden keine gerade Kette: Jeder Raum hat mehr als einen Ausgang, der Held läuft frei in verschiedene Richtungen, und je nach Weg findet er andere Gegner und andere Belohnungen (entschieden am 9. Dezember 2026, Ticket T24).
- Bei der Rückkehr nimmt der Held die ganze Beute mit. Eine frühe Rückkehr bringt keinen zusätzlichen Einsatz: Jeder Einsatz kostet seinen Spieltag, gleich wie viele Räume er hatte (entschieden am 9. Dezember 2026, Ticket T24).
- Die Rückkehr aus der Hölle ist ein Ritual: Der Held hält einen Punkt gegen Wellen, umso länger, je mehr Beute er trägt. Der Tod ist der Notrückruf, einen eigenen Rückruf gibt es nicht (entschieden am 9. Dezember 2026, Ticket T24).
- **Sicht:** Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Die Stärke zeigen sie als Gefahr, gemessen an der Augenhöhe des Helden, ebenso das Schild am Abstieg (entschieden am 20. Dezember 2026). Weiter entfernte Räume mit wichtigen Funden, etwa einem Kameraden, guter Ausrüstung oder vielen Gefangenen, zeigt die Aufklärung. Sie kommt aus der Höllensicht des Helden (Abschnitt 6) und aus Hinweisen der Befreiten (entschieden am 18. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)).

*Die Hölle* (entschieden am 18. und 19. Dezember 2026, Einzelheiten im [Plan für Teil 4c](plan-teil-4c.md))
- **Weltenübergreifend:** Die Hölle ist weltenübergreifend, aber riesig groß. Sie ist keine eigene Dimension, ihre Tiefen sind Welten, die die Dämonen erobert haben (entschieden am 26. Dezember 2026). Auch eine Welt, die der Held verliert, wird ein Stück Hölle, und er kann später durch sie kommen (entschieden am selben Tag, noch nicht gebaut). Unter jeder Welt liegt ein eigenes Gebiet. Nach unten laufen die Gebiete zusammen, und ganz unten wartet der Fürst. Jede neue Welt beginnt in einem neuen Gebiet bei Stockwerk 1. Innerhalb einer Welt bleibt ihr Gebiet bestehen. In die nächste Welt nimmt der Held nichts davon mit, ein zerstörtes Siegel zählt nur in seiner Welt. Über die Welten zählen nur Rekorde, die Account-Stufe und die Stufe, die der Held für den Fürsten erreicht hat (Abschnitt 7). Die Hölle wird nicht beim Start der Welt berechnet.
- **Stockwerke:** Ein Stockwerk ist breiter als tief, etwa 12 × 8 Räume. Der Held kämpft sich von Süden nach Norden durch, der Abstieg liegt am anderen Ende, und die Karte zeigt ihn. Den Wächter am Abstieg muss der Held besiegen, durchlaufen lässt er sich nicht. Jedes Stockwerk ist deutlich schwerer als das darüber: Mit derselben Stärke schafft der Held dort deutlich weniger Räume. Wie schwer ein Raum ist, hängt nicht an seiner Lage, sondern ist zufällig. Am Ende jeder Tiefe bewacht ein Tiefenwächter den Abstieg, deutlich stärker als die übrigen Wächter. Jede Tiefe hat ihren eigenen Wächter und bringt eine neue Dämonenart, die erste schon ab Stockwerk 4. In einem Einsatz kann der Held mehrmals absteigen (entschieden am 19. Dezember 2026). Ab Account-Stufe 1 zeigt jede Welt außerdem eine der fertigen neuen Dämonenarten schon ab Stockwerk 2, welche, entscheidet der Seed (entschieden am 23. Dezember 2026, [Plan für Teil 4b](plan-teil-4b.md)). Jeder Wächter lässt beim ersten Sieg einen Gegenstand seines Stockwerks fallen, ein Tiefenwächter einen seltenen oder besseren. Der Raum des Wächters ist so stark wie ein mittlerer Raum des nächsten Stockwerks, so prüft er, ob der Held bereit ist. Der des Tiefenwächters ist so stark wie einer zwei Stockwerke tiefer (entschieden am 20. Dezember 2026).
- **Abstieg:** Der Held wägt ab, ob er schnell absteigt oder länger bleibt. Wer zu lange bleibt, bringt zu langsam Ressourcen und Gefangene nach oben, und die Front fällt. Wer zu schnell absteigt, lässt liegen, was der Front Vorteile bringt. Jeder Abstieg verlangt so eine kritische Entscheidung. Ein Abstieg zählt sofort, auch wenn der Held danach stirbt. Die freie Wahl der Tiefe entfällt. Seine Kampfschwierigkeit wählt der Spieler über die Räume, die er vorher sieht, und darüber, wann er absteigt.
- **Einstieg:** Der Held steigt am Eingang seines Stockwerks ein oder an der Pforte, dem Raum, in dem ihm zuletzt die Rückkehr gelang. Die Pforte öffnet sich nur mit einer gelungenen Rückkehr. Ein Tod öffnet keine, sonst fände der Held beim Einstieg seine Beute direkt wieder. Die Pforte darf mitten in schweren Räumen liegen, mit dem Abstieg schließt sie sich. „Portal“ bleibt das Wort für die Portale der Dämonen.
- **Weg zurück:** Der Held kann in Stockwerke zurück, die er schon erreicht hat. Jedes Stockwerk, das er hinauf- oder wieder hinuntergeht, kostet Tage, in denen er fehlt.
- **Räume:** In Räume, in denen er schon war, darf der Held zurück, dort drohen Überraschungsangriffe. Geräumte Räume besetzt die Hölle nach einiger Zeit neu, damit er nicht zu schnell vorankommt. Die Zeit zählt in Einsätzen des Helden in der Hölle, nicht in Spieltagen. Sie bringen dann die gewöhnliche Beute, also Energie. Damit die Räume nicht überfüllen, bekommen die Gegner Stufen, zuerst nur stärker, größer und wahlweise anders gefärbt, später kommen neue Arten dazu.
- **Spuren:** Tiefere Stockwerke zeigen Reste eroberter Welten. Selten stößt der Held auf zugemauerte Kammern mit in den Stein gebrannten Umrissen, größer als Menschen. Das Spiel erklärt sie nicht (entschieden am 26. Dezember 2026, noch nicht gebaut).
- **Fokus:** Die Gegner eines Raums sind zweigeteilt. Die einen stehen im Raum, wenn der Held ihn betritt. Dazu kommt Verstärkung durch Portale, umso mehr, je länger der Held an einem Tag in der Hölle ist, gemessen an der Zeit im Einsatz: Die Dämonen bemerken ihn und richten ihren Fokus auf das Gebiet (entschieden am 10. Dezember 2026, Ticket T48). Mit dem neuen Tag beginnt der Fokus bei null, ebenso mit jedem Abstieg. Ein Minimum, das mit jedem Einsatz im Stockwerk steigt, bleibt als Hebel in Reserve. Die Front rechnet nur mit Tageswechseln, die Zeit im Einsatz zählt für sie nicht, und ihre Uhr macht die Hölle nicht schwerer.
- **Tod in der Hölle:** Der Teil der Beute, den der Tod kostet, bleibt im Raum des Todes liegen. Holt der Held ihn zurück, zählt er erst mit einer gelungenen Rückkehr. Stirbt der Held, bevor er ihn aufgehoben hat, ist er verloren. Hat er ihn aufgehoben, kostet ihn ein weiterer Tod vor der Rückkehr ganz, und er liegt mit dem übrigen Verlust am Ort des neuen Todes. Sonst brächte wiederholtes Sterben ihn Stück für Stück heim (entschieden am 20. Dezember 2026). Der Tod kostet im Mittel genau die Hälfte dessen, was der Held trägt: Bei einer ungeraden Zahl verliert er die abgerundete Hälfte und den übrigen Fund mit halber Chance (entschieden am 20. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)). Kommen Gefangene, Offizier oder Kamerad nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, neu bewacht.
- **Maßstab:** Gegner, Energie und Gegenstände wachsen mit demselben Faktor je Stockwerk, ebenso die Verstärkung aus dem Fokus. Alles, was den Helden mit der Hölle vergleicht, rechnet in diesem Maßstab, etwa die Schwellen der Höllensicht und die Stufen der Gegner. Die Augenhöhe des Helden ist das Stockwerk, für das seine Stufen und Gegenstände reichen. Was sich über viele Stockwerke summiert, wirkt als Anteil vom Rest, etwa die Siegel. Was der Front hilft, wächst je Stockwerk nur leicht und um denselben Betrag: Erz, Gefangene und Verstärkung wie Offiziere und Kameraden. Jede Tat hat eine feste Wirkung, etwa ein geschlossenes Portal oder ein Siegel. Ein stärkerer Held gewinnt Einfluss, weil er mehr und schwerere Taten am Tag schafft. Auch seine Stärke im Strategie-Teil und seine Chance im Kampf am Thron wachsen nur leicht, mit seiner Augenhöhe statt mit jeder Heldenstufe (entschieden am 20. Dezember 2026).
- **Funde:** Funde gibt es je Stockwerk nur einmal. Wer zu lange bleibt, befreit keine neuen Gefangenen und findet keine neuen Kameraden, und der Oberwelt fehlt Verstärkung. Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste. Wer schwächer spielt, räumt mehr, wer gut spielt, steigt früher ab. Was neu in Ketten kommt, landet unter dem Helden: Verschleppte im nächsten Stockwerk, gefallene Offiziere und Kameraden in einem der beiden nächsten.
- **Kosten der Tiefe:** Die Höllentiefen kosten keinen Eintritt und keine zusätzlichen Tage. Ein Einsatz in der Hölle kostet in jeder Tiefe einen Spieltag. Die Tiefe regelt sich über den Ertrag: Wer zu lange in einem Stockwerk bleibt, holt zu wenig heraus. Wer zu früh absteigt, schafft gegen zu starke Gegner zu wenige Räume und holt weniger heraus, als wenn er geblieben wäre. Die Stärke des Helden soll stark steigen, damit er auch mehr Einfluss auf die Welt der Menschen bekommen kann. Wie viel stärker jedes Stockwerk ist und wie viel mehr es bringt, klärt die Balance.
- **Thronkraft:** Tief unten geht der Held seltener hinunter. Der Thron sammelt jeden Tag Kraft, so der Arbeitsname. Jeder Einsatz verbraucht davon, umso mehr, je tiefer der Held einsteigt, nie weniger als die Kraft eines Tages. Weil sich die Kraft sammelt, wirken auch Bruchteile. Das Gegengewicht sind Stufen des Throns, die der Held mit eigener Energie kauft. Eine Thronstufe kostet ein Vielfaches der Heldenstufe, die ein Held auf Augenhöhe mit dem Stockwerk, das sie ausgleicht, als nächste kauft, als Platzhalter das Vierfache. Sonst lohnte der Thron fast immer, oder ein erfahrener Spieler kaufte die Thronstufen früh, solange seine Stufen billig sind (entschieden am 20. Dezember 2026). Seine Energie steckt er so in eigene Stärke oder in mehr Einsätze in der Hölle. Mehr als einen Einsatz am Tag gibt es nie. An Tagen ohne Einsatz in der Hölle verteidigt der Held, oder der Tag endet.
- **Ende der Hölle:** Der Fürst wartet in der letzten Tiefe, die sonst Räume hat wie alle anderen. Die Hölle hat also ein Ende. Version 1 hat drei Tiefen mit je sieben Stockwerken, der Fürst wartet in Stockwerk 21 (entschieden am 19. Dezember 2026). Das fertige Spiel hat deutlich mehr Tiefen, und den Fürsten zu erreichen ist fast unmöglich. Dass die Räume irgendwann zu schwer werden, ist gewollt: In der ersten Welt kommt der Held nicht weit, mit jeder neuen Welt kommt er weiter.
- **Siegel:** In jedem Stockwerk lassen sich Siegel zerstören, so der Arbeitsname. Jedes schwächt den Fürsten im Endkampf und bremst schon vorher das Budget, aus dem er neue Portale öffnet (Abschnitt 5). Auch die übrigen Taten schwächen den Fürsten, statt als Mindestzahl den Weg zu ihm zu sperren. So ist ein Durchrushen möglich, aber nur für einen sehr guten Spieler, der den Fürsten auch als deutlich schwächerer Held besiegt. Dazu öffnet sich ein Tor auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute.
- **Ziele der Front:** Die Anker offener Portale und die Lager des Nachschubs der Dämonen liegen im Stockwerk des Helden. Zerstört der Held einen Anker, schließt sich sein Portal, ein zerstörtes Lager schwächt den Aufmarsch seines Abschnitts. In der Hölle gibt es nur noch eine Art Einsatz, der Held wählt sein Ziel auf der Karte. Die Karte zeigt die Anker auch ohne Aufklärung, denn wer absteigt, muss wissen, was er zurücklässt. Zu welchem Abschnitt ein Anker gehört, zeigt sie erst mit Aufklärung (entschieden am 20. Dezember 2026). Alle Aufgaben aus der Story liegen so im Stockwerk. Anker ziehen beim Abstieg nicht mit: Wer zu früh absteigt, lässt offene Portale zurück und hat dadurch Nachteile in der Oberwelt. Das lässt sich nur teuer rückgängig machen, über den Weg zurück oder spät durch ein starkes Heer, das ein solches Portal von der Menschenwelt aus zerstört (Abschnitt 5). Ein Lager besteht nur, solange sein Aufmarsch besteht.

**Vorschläge**
- Der Glutwächter kämpft am Boden mit Hieb und Bodenschlag. Die Schwingen dienen der Erkennbarkeit. Bis der große Höllengolem kommt, ersetzt er in den Räumen noch ein Paar Höllengolems, Raumstärke und Beute bleiben gleich.
- Einsätze in der Hölle bestehen in Version 1 aus Räumen aus Bausteinen. Nach jedem Raum entscheidet man: weitergehen oder zurückkehren.
- Platzhalter für die Hölle ([Plan für Teil 4c](plan-teil-4c.md), Platzhalter):
  - Ein Stockwerk ist 12 Räume breit und 8 tief.
  - Der Eingang liegt mitten am Südrand, der Abstieg in einem zufälligen Raum am Nordrand, bewacht von einem Elitegegner.
  - Offiziere und Kameraden liegen bevorzugt abseits des direkten Wegs.
  - Ein Tod schließt die Pforte nicht.
  - Der Fokus ist die Aufmerksamkeit aus T48.
  - Ein Siegel zu zerstören löst Alarm aus. Nach dem Abstieg sind die Siegel des Stockwerks darüber nur noch über den Weg zurück erreichbar.
- Verstärkung in der Hölle, Startwerte: Die Aufmerksamkeit steigt je Minute im Einsatz um 1, auch in geräumten Räumen. Solange in einem Raum gekämpft wird, erscheint alle 15 Sekunden Verstärkung mit der Stärke der Aufmerksamkeit, aufgeteilt auf Imps, Höllengolems und Hexer. Sie kündigt sich am Boden an und bringt keine Beute. Wer einen Raum schneller räumt, sieht keine. Mit den Regeln des Kerns kommt die Verstärkung auch im Rückkehr-Ritual, zu dessen Wellen. So trifft ein langer Einsatz jeden auf dem Heimweg (entschieden am 20. Dezember 2026). Ob der Druck stimmt, zeigt das Spielen.
- Hexer, Startwerte: 20 Leben, Wirkzeit 2 Sekunden, 18 Schaden. Er zaubert zwischen 6 und 12 m Abstand, näher weicht er zurück, langsamer als der Held läuft. Der Hexer trägt eine glutrote Kapuze und eine gebrochene Krone. An seiner linken Hand wächst eine Feuerkugel. Eine schmale goldene Linie mit rotem Saum zeigt am Boden die Wirkzeit. Am Ende trifft der Feuerstrahl ohne Flugzeit. Deckung oder Ausweichen in diesem Augenblick schützt. Der Zauber kommt zu den Angriffen der anderen Gegner dazu. In der Hölle zählt ein Hexer als Stärke 2, je Hexer hat ein Raum mindestens zwei Imps, die vorderste Reihe hat keinen. Im Rückkehr-Ritual und in der Verteidigung bringt jede dritte Welle einen. Ob der Druck stimmt, zeigt das Spielen.
- Alle Einsatzarten nutzen dasselbe Kampfsystem, aber jede bekommt einen eigenen Regelkniff:
  - Portal schließen: Der Anker liegt in einem Raum im Stockwerk des Helden, ihn zu zerstören löst Alarm aus (oben). Spät kann auch ein Angriff des Heeres ein Portal von der Menschenwelt aus zerstören (Abschnitt 5).
  - Infrastruktur zerstören: eine Alarmstufe, die Wellen auslöst.
  - Verteidigung: einen Punkt halten.
  - Einen mächtigen Dämon ausschalten: ein starker Gegner mit erkennbaren Angriffsmustern.
  - Energie gewinnen: Mehr Beute verlängert das Rückkehr-Ritual.
- Energie aus der Verteidigung: Sie wächst mit der gehaltenen Zeit, ein ganz gehaltener Durchbruch bringt in Stockwerk 1 2 Energie, mit jedem weiteren Stockwerk, das der Held erreicht hat, das 1,5-Fache. Bei einem erfolgreichen Energieeinsatz in Tiefe 1 erhält der Held im Zahlenmodell im Mittel 3,2 Energie aus 8 Beute. Die 2 Energie für die Verteidigung entsprechen 62,5 % davon. Erz und Gegenstände bringt nur die Hölle. Das Zahlenmodell trägt den Wert: Kein Zielwert kippt, die drei schon verfehlten liegen etwas weiter vom Ziel ([Ergebnisse](ergebnisse-zahlenmodell.md), 10. Dezember 2026).
- Ein einziger Spielmodus „Halten gegen Wellen“ trägt Prolog, Verteidigung, Rückkehr-Ritual und den Endkampf um den Thron.
- **Stimme** (Aufgabe oben unter *Thron und Rivale*):
  - Ihre Sätze zu einer neuen Welt entstehen aus Textbausteinen und den Daten der Welt. Damit sie etwas zu sagen hat, müssen sich die Welten sichtbar unterscheiden, etwa in der Lage der Front und in der Persönlichkeit der Kirche.
  - Dass sie nie auf Menschen zeigt, fällt aufmerksamen Spielern auf. So ist die Enthüllung im Abspann vorbereitet.
- Erreicht die Front die Basis, kämpft der Held um den Thron selbst. Dieser Endkampf spiegelt den Prolog und findet immer statt.
- Der Kampf gegen den Fürsten entsteht aus vorhandenen Elitegegnern. Er wäre sonst der teuerste Einzelinhalt, und nur wenige Spieler sehen ihn.

## 5. Front, Portale und Ziel

**Entschieden**
- Ziel einer Welt ist, die Menschheit so lange wie möglich am Leben zu halten, also die Linien zu halten.
- Die Dämonen werden mit der Zeit stärker und greifen häufiger an. Die Menschheit wird dadurch schwächer.
- Die Dämonen kommen über Portale in die Menschenwelt. Portale lassen sich schließen, aber der Dämonenfürst öffnet neue, solange er lebt.
- Der vollständige Sieg ist der Sieg über den Dämonenfürsten. Danach verfallen die Dämonen ins Chaos. Dieser Sieg soll möglich, aber nahezu unschaffbar sein.
- Der Fürst ist in allen Welten des Helden derselbe, ein Sieg trifft ihn ganz (entschieden am 19. Dezember 2026, Abschnitt 7):
  - Der Abspann zeigt die Enthüllung, wer durch den Thron gesprochen hat. Der Rivale nimmt den Platz des Fürsten ein, und der Held erkennt, wem er gedient hat.
  - Wer weiterspielt, kämpft in den folgenden Welten gegen den Rivalen als neuen Fürsten. Die Regeln bleiben, nur Name und Texte ändern sich, bis eine Erweiterung mehr daraus macht. Erweiterungen führen weiter nach oben.
  - Die Phasen VI bis VIII der Story mit eigenem Inhalt bleiben nach Version 1.
- An der Front führt in jeder Welt ein anderer Feldherr den Krieg für den Fürsten. Deshalb hat der Gegner je Welt eine andere Persönlichkeit, etwa aggressiv, listig oder geduldig, obwohl der Fürst überall derselbe ist (entschieden am 26. Dezember 2026). Die Persönlichkeiten gibt es im Zahlenmodell schon, im Code heißt der Entscheider weiter `Fuerst`. Wo hier an der Front vom Fürsten die Rede ist, handelt der Feldherr für ihn.
- Die Festung des Feldherrn in der Hölle kommt erst deutlich später, vielleicht mit einer Erweiterung. Bis dahin ist er nur der Name hinter dem Gegner an der Front, treffen kann ihn der Held noch nicht. Mit der Festung gilt: Sein Tod entlastet die Front spürbar, rettet aber keine Welt. Das bleibt dem Sieg über den Fürsten vorbehalten. Der Fürst schickt einen neuen Feldherrn, der erst ankommen und einen eigenen Plan machen muss. Bis dahin vergehen etwa 14 Spieltage oder mehr, die genaue Dauer folgt mit der Balance (entschieden am 26. Dezember 2026).
- Fürst und Feldherr sind körperlich und magisch stark, aber nur so klug wie ein menschlicher Stratege. Sie sehen nicht alles, sondern immer nur einen Ort zur selben Zeit. Mit Magie können sie durch ihre Dämonen sehen, hören und sprechen (entschieden am 26. Dezember 2026).
- Im Endkampf beginnt der Fürst aus Hochmut nicht mit voller Kraft (entschieden am 19. Dezember 2026). Die Phase endet an einer festen Schwelle seines Lebens, als Platzhalter bei der Hälfte des Lebens, das ihm nach den Siegeln bleibt. Vorher kann er nicht fallen, danach kämpft er mit voller Kraft. Der Wechsel ist deutlich zu sehen und zu hören.
- „Nahezu unschaffbar“ ist eine Kurve über die Account-Stufe: Anfangs liegt die Siegchance praktisch bei null, später für starke Spieler bei etwa 10 %. Bis zum ersten Sieg verliert man mehrere Dutzend Welten (entschieden am 18. Dezember 2026, Abschnitt 7). Für welche Account-Stufe die 10 % gelten, folgt mit der Balance.
- Ein Erfolgsmaß erreicht jede Welt, auch eine verlorene: die Zahl der Geretteten, wie im Prolog (Abschnitt 10).
- Die Front wird eine Karte aus Orten und Wegen (entschieden am 11. Dezember 2026). Orte sind die Linien der Abschnitte, die Basis, die Portale und die Aufmarschräume der Dämonen. Jeder Weg hat eine Länge in Spieltagen, schnelle Einheiten brauchen dafür weniger Tage als langsame. Die Bewegung läuft Tag für Tag mit der Spielzeit (Abschnitt 7). Die erste Karte ist fest und bildet den bisherigen Aufbau ab, Abwandlungen per Seed folgen später. Der Held steht nicht auf der Karte, seine Einsätze kosten ihre Tage wie bisher. Einzelheiten und Startwerte stehen im [Plan für Teil 4d](plan-teil-4d.md).
- Eigene Einheiten und Dämonen haben Arten mit Rollen, die sich kontern. Fußvolk, Schnelle und Fernkampf bilden ein Dreieck: Fußvolk schlägt Schnelle, Schnelle schlagen Fernkampf, Fernkampf schlägt Fußvolk. Dazu kommen Flieger, Belagerung und Unterstützung. Der Inhaber hat nach dem Messpunkt in T58 härtere Konter nur im Rollendreieck entschieden. Dort gelten vor dem Teilen durch den Mittelwert die Faktoren 2 bei Vorteil, 0,5 bei Nachteil und 1 bei gleicher Rolle. Eine ausgewogene Truppe zählt weiterhin einfach.
- Eigene Arten: Soldaten, Bogenschützen, Reiter, Katapulte, Magier, Greifenreiter und Priester, die Verbündete heilen. Dämonen: Imps, Höllengolems und Hexer wie im Action-Teil, dazu ein fliegender Dämon, ein Belagerungsdämon und ein Beschwörer, der jeden Tag Dämonen dazu beschwört (entschieden am 11. Dezember 2026).
- Ein Verteidigungseinsatz schickt dem Helden die Mischung des Heers am Durchbruch. Eigene Einheiten erscheinen dort nur als gescriptete Figuren, Bogenschützen auf der Mauer (Abschnitt 4). Eine neue Dämonenart kommt zuerst an die Front, bis zu ihrer Figur ersetzt sie im Einsatz eine bekannte Art (entschieden am 11. und 19. Dezember 2026).
- Die Schlachten bleiben eine Tagesrechnung je Ort. Die Karte zeigt Einheiten als Bildmarken, ein Kampfbericht nennt Verluste und Ursachen, etwa „Reiter gegen Höllengolems unterlegen“ (entschieden am 11. Dezember 2026, Abschnitt 3).
- Befestigungen stehen an den Linien: Mauer, Turm und Geschützstellung. Jede hat eine Stufe, die Wirkung und Plätze bestimmt, und einen Zustand, den Belagerung senkt und Reparatur mit Erz hebt. Auf die Plätze eines Gebäudes dürfen nur bestimmte Arten, etwa auf Türme nur Fernkämpfer, und Reiter auf keines. Fällt eine Linie, sind ihre Befestigungen verloren. Sie ersetzen die Befestigung als Zahl samt ihrem Verfall. Ideengeber für Stufe und Zustand ist Supremacy 1914, übernommen werden Grundsätze, keine Inhalte (entschieden am 11. Dezember 2026).
- Einheiten ohne Platz auf einer Befestigung kämpfen nach der Haltung, die der Spieler je Ort wählt (11. Dezember 2026). Im Feld verteidigen sie täglich und erleiden Verschleiß. Das gilt auch ohne stehende Mauer. Hinter der Mauer kämpft die Reserve ohne Verschleiß nur an Durchbrüchen, bei deren Beginn sie schon bereitstand. Wer abzieht, ins Feld oder auf die Mauer wechselt, verliert die Teilnahme bis zum nächsten Durchbruch. Bei Zerstörung der Mauer endet sie für alle. Je 2 mit dem Rollenfaktor gewichtete Stärkepunkte senken den täglichen Zusatzverlust um einen Punkt, von 8 auf mindestens 0,5 (T58, Werte seit T71).
- Sicht: Vor allen Linien, auch denen der Kirche, zeigt die Karte Größe und Mischung eines Heers grob, genau erst nach Aufklärung. Hinter den Linien der Dämonen ist ohne Aufklärung nichts zu sehen (entschieden am 11. Dezember 2026). Nur die Höllenkarte zeigt die Anker offener Portale und damit ihre Zahl, nicht ihren Abschnitt (entschieden am 20. Dezember 2026, Abschnitt 4).
- Die Truppen der Kirche bleiben vorerst eine Zahl ohne Art und zählen wie eine ausgewogen gemischte Truppe, also ohne Konter. Der Spieler kann eigene Einheiten in Abschnitte der Kirche schicken. Arten bekommt die Kirche mit dem Ausbau ihrer KI (entschieden am 11. Dezember 2026).
- Die Verteidigung der Kirche hält viel aus, deshalb dauern auch die ersten Welten einige Tage. Zum Angriff ist die Kirche deutlich zu schwach. Verteidiger haben einen starken Bonus, Angreifer sind deutlich im Nachteil (entschieden am 18. Dezember 2026).
- Ein Angriff in der Menschenwelt ist erlaubt, aber lange sinnlos. Eine feste Schranke gibt es nicht (entschieden am 18. und 19. Dezember 2026):
  - Die Angreifer fallen, ohne etwas zu erreichen, denn der Gegner ist viel stärker.
  - Verteidigung ist immer wirksamer als Angriff, bei den Menschen durch ihren Bonus und die Befestigungen deutlich, bei den Dämonen nur wenig.
  - Die Menschheit steht fast vor der Vernichtung und verteidigt nur, ihre Niederlage ist absehbar.
  - Sinnvoll wird ein Angriff erst mit gut befestigten Linien und einem starken Heer. Dann kann er auch ein Portal zerstören, etwa eines, dessen Anker der Held in der Hölle zurückgelassen hat (Abschnitt 4).
  - Der Held selbst greift in der Menschenwelt vorerst nicht an, dafür ist die Hölle da. Den Hauptkampf in der Menschenwelt führen die Einheiten, nicht der Held.
- Normale Einheiten sind Menschen, die der Held in der Menschenwelt für sich gewinnt. Dörfer, Städte und besondere Orte stehen als Siedlungen auf der Karte. Gewonnene Dörfer und Städte liefern Soldaten, Bogenschützen und Versorgung, besondere Orte nur ihre Art. Das Gestüt liegt im Abschnitt des Spielers, Kloster, Magierschule und Greifenhorst liegen in Abschnitten der Kirche. Nur Katapulte baut eine Werkstatt der Basis (entschieden am 11. Dezember 2026). Magier gelten der Kirche als Ketzer. Ihre Schule duldet sie, weil sie im Krieg jeden braucht und nur Magier Portale in die Hölle öffnen können (entschieden am 26. Dezember 2026, [Story](story.md), Abschnitt 10).
- Die aktive Linie schützt alle verbliebenen Siedlungen ihres Abschnitts. Eigene Trupps dort und zusätzlich Gerettete bei erfolgreicher Verteidigung heben deren Gesinnung zum Helden. Ein Durchbruch senkt sie. Bei 50 gewinnt der Held die Siedlung. Sinkt die Gesinnung unter 50, sinkt nur der Ertrag. Der Besitz bleibt bis zum Fall der zugehörigen Linie. Der Gewinn kostet einmal je Kirchensiedlung und Welt Rückhalt (entschieden am 14. Dezember 2026).
- Gewinnt der Held den Endkampf um den Thron, steht die letzte Linie wieder und die Trupps bleiben dort. Die Mauer und die Siedlungen bleiben verloren, der Offizier kommt wieder in Ketten. Im eigenen Abschnitt endet damit die Produktion für diese Welt.
- Der Kern von Teil 4d trägt: Konter, Verlegen und befreite Gefangene wirken im Spiel, und das Zeitbudget hält. Mauer, Reserve, Erz und Offiziere beurteilt der Inhaber in der Abnahme nach dem Ausbau. Der Ausbau folgt wie geplant mit Siedlungen der Kirche und Gesinnung, Katapulten mit Geschützstellung, Magiern, Priestern, Greifenreitern mit Turm und Aufklärung, den drei neuen Dämonen und den Kameraden (entschieden am 14. Dezember 2026, [Plan für Teil 4d](plan-teil-4d.md), Zwischenprüfung).
- Jeder Beschwörer ruft in allen Kämpfen fortlaufend Imps herbei, auch bei leerem Aufmarsch. Pro Tageskampf verstärken sie die Schnellen um 20 % des Drucks der Beschwörer und verschwinden am Tagesende. Ein Reitertrupp im Feld an der aktiven Linie unterbindet die Beschwörung. Aufmarsch, Sturmwahl und Mischung des Schubs bleiben davon unabhängig.
- Zunächst gibt es einen Kameraden mit fester Verteidigungsstärke ohne Platz, Haltung, Konter, Verschleiß oder Heilung. Er hält einen Durchbruch an seinem Ort zwei Tage auf. Neben ihm kann ein Offizier stehen, dessen Bonus nur Trupps verstärkt. Die beiden übrigen Kameraden folgen nach einem Spieltest.
- Ist der Kamerad beim Öffnen vor Ort, verhindert er an den ersten beiden Schadenstagen den Zusatzverlust und die Verschleppung durch den Durchbruch. Dessen fünf Tage laufen weiter. Danach wirkt die bei Beginn bestimmte Reserve wie bisher. Spätere Ankunft hilft erst beim nächsten Durchbruch. Abzug, Schließung, Ablauf oder Linienfall beenden den Schutz. Ein Folgesturm ersetzt ihn und prüft die Anwesenheit neu ([Plan für Teil 4d, Frage 4](plan-teil-4d.md#offene-fragen)).

**Vorschläge**
- Drei Zielebenen: kurzfristig die Linien halten, mittelfristig Portale schließen, langfristig tief genug in die Hölle vordringen, um den Fürsten zu besiegen.
- Die Front besteht aus mehreren Verteidigungslinien hintereinander. Fällt eine, zieht sich die Menschheit hinter die nächste zurück und verliert dabei Gebiet und Versorgung.
- Jedes offene Portal speist die Angriffe auf einen Frontabschnitt.
- Neue Portale kosten den Fürsten ein begrenztes Budget. Es wächst mit der Zahl der Gefangenen in der Hölle (Abschnitt 4), zerstörte Siegel bremsen es. Wer Gefangene befreit, bremst neue Portale. Wer schnell mehrere Portale schließt, öffnet ein Zeitfenster: Der Fürst ist geschwächt, die Front entlastet, und der Held findet Hinweise oder eine Schwachstelle.
- Ein Portal kann auch hinter den Linien entstehen, kündigt sich aber vorher an, etwa durch das Lauschen am Thron.
- Die Basis liegt hinter der letzten Linie. Fällt sie, ist die Welt verloren.
- Die Dämonen werden in Schüben stärker, mit Atempausen dazwischen.
- Ein bis zwei bremsende Regeln verhindern, dass eine Welt nach einem Rückschlag nur noch abwärts läuft. Kandidaten, die zur Story passen:
  - Eine kürzere Front hält besser.
  - Flüchtlinge aus gefallenen Gebieten werden zu Rekruten.
  - Ein Fürst, der zu deutlich führt, muss Kräfte gegen seine Rivalen in der Hölle abziehen.

  Welche davon wirken, zeigt das Zahlenmodell.
- Die Prognose (Abschnitt 7) ist das Lagebild der Menschen. Sie rechnet nur mit sichtbaren Kräften und zeigt eine Spanne, etwa „4 bis 8 Tage, ohne neue Portale“. Sie zeigt auch die Absichten der Kirche, etwa „zieht in zwei Tagen aus Abschnitt 3 ab“. Gerüchte stehen als eigene Einträge daneben und werden später aufgelöst, etwa als „war wahr“ oder „war veraltet“.
- Vor jedem Angriff zeigt die Vorschau die voraussichtlichen Verluste. Sonst opfert ein neuer Spieler Truppen, ohne zu ahnen, dass der Angriff sinnlos ist ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- Später könnten Reiter und andere schnelle Einheiten vorstoßen und sich wieder hinter die eigenen Linien zurückziehen (Vorschlag des Inhabers).
- Der Feldherr kennt die Aufstellung der Menschen nur verzögert. Das erlaubt Finten und passt zur Story: Die Dämonen sind mächtig, aber nicht allwissend.
- „Nahezu unschaffbar“ entsteht über die Stärke des Fürsten und über die Tage, die das Schwächen kostet, nicht über eine Mindestzahl an Taten (Abschnitt 4). Ein vollständiger Sieg soll extrem schwer bleiben, auch mit Teil 4d (bestätigt am 11. Dezember 2026).
- Der Abschlussbericht jeder Welt nennt die drei größten Ursachen der Niederlage. Davon lebt ein Spiel, das man fast immer verliert.
- Das Zahlenmodell prüft die Zielwerte mit drei Spielerprofilen (schwach, mittel und stark): Überlebensdauer und Siegchance je Account-Stufe, Tode je Welt und eine Aufholquote. Die Werte stehen im [Umsetzungsplan](umsetzungsplan.md).

## 6. Held, Thron und Tod

**Entschieden**
- Der Thron steht in der eigenen Basis des Helden in der Menschenwelt.
- Der Thron ist der Zugang des Helden zur Hölle. Nur er, der an ihn gebunden ist, kann hindurch.
- Durch ein Dämonenportal kommt jeder Mensch lebend hinunter, hinauf aber nur, wer dem Fürsten dient. Zurück kam die Vorhut durch die Portale ihrer Magier (Abschnitt 4). Tödlich ist die Hölle selbst, sie ist die Höhle des Löwen: Die Menschen verlieren schon als Verteidiger, obwohl sie dabei deutlich im Vorteil sind (entschieden am 26. Dezember 2026). Vor dem Raub des Throns hat die Vorhut dort viele Leben geopfert. Heute geht nur der Held hinunter, weil er nach dem Tod zurückkehrt. Deshalb kämpft er allein in der Hölle, und seine Truppen bleiben an der Front.
- Stirbt der Held in der Hölle, kehrt er am Thron zurück. Das kostet ihn einen Teil der Beute, die er bei sich trägt, aber keine eigene Energie und keine Tage (entschieden am 18. Dezember 2026). Was der Menschheit schon zugutekommt, wird dafür nicht verbraucht: Das Erz in der Basis bleibt, verloren geht ein Teil des Transports (Begriffe in Abschnitt 10). Ohne diesen Verlust wäre der Tod der bequemste Heimweg. Der verlorene Teil bleibt im Raum des Todes liegen, und der Held kann ihn zurückholen (Abschnitt 4).
- Die Kosten des Todes richten sich nach einer Zielzahl: Die erste Welt soll vier bis sechs Tode tragen, ohne zu kippen. Weil ein Tod nur kostet, was der Held trägt, trägt eine Welt deutlich mehr, wie es zu einem Soulslike passt.
- Stirbt der Held in der Menschenwelt, endet die Welt für ihn, und er beginnt in einer neuen (entschieden am 19. Dezember 2026). Der Thron holt ihn nur aus der Hölle zurück, wie der Prolog zeigt (Abschnitt 4). Jeder Kampf in der Menschenwelt wird so zur Abwägung:
  - Der Held kann sich jederzeit zurückziehen. Der Rückzug dauert wenige Sekunden, in denen er nicht angreift. Danach bleibt der Durchbruch offen, und der Held erhält die Energie für die gehaltene Zeit. Ein Durchbruch zahlt seine Energie aber höchstens einmal ganz, ein späterer Einsatz dort bringt nur den Rest. Sonst brächte wiederholter Rückzug ein Vielfaches (entschieden am 20. Dezember 2026). Auch seine Stärke im Abschnitt und seine Hilfe beim Evakuieren zählen nur für die gehaltene Zeit, sonst brächte ein sofortiger Rückzug beides ohne Risiko (entschieden am 21. Dezember 2026).
  - Vorher zeigt eine Vorschau die Gefahr am Durchbruch, gemessen an der Augenhöhe des Helden.
  - Endet das Spiel mitten im Verteidigungseinsatz, zählt das als Rückzug ohne Energie. Die Account-Erfahrung bis dahin bleibt, wie beim Aufgeben. Wer so absichtlich einem Tod entgeht, nimmt sich selbst die Spannung ([Plan für Teil 4d](plan-teil-4d.md), Risiken).
- Eingebaute Verbesserungen gehen nie verloren.
- Jeder Tod bringt ein belauschtes Gespräch über diesen Tod.
- Aussehen des Helden: ein Mann um 40, breitschultrig und muskulös, mit kahl geschorenem Kopf, kurzem Vollbart und einer Brandnarbe über einer Gesichtshälfte (vorgegeben vom Inhaber am 8. Dezember 2026), auf dem Charakterblatt die linke. Das Charakterblatt zeigt ihn in enger dunkler Unterkleidung, ohne Rüstung und ohne Waffe. Waffen sind eigene Modelle (Abschnitt 9).
- Der Inhaber hat das Modell mit der Montur der Hellbound für die Einsätze gewählt. Das rote Tuch und die drei Marken am Gürtel erinnern an die Gefallenen, der Glutkern auf der Brust zeigt die Bindung an den Thron. Er ist zugleich der Kern des Helden. Der Thron fügt ihm die Teile der Dämonenkerne hinzu, die der Held heimbringt (entschieden am 26. Dezember 2026, Abschnitt 10). Die Montur bleibt beim Wechsel angelegter Gegenstände gleich.
- **Licht und Dämonenfeuer im Gleichgewicht** (entschieden am 26. Dezember 2026, noch nicht im Spiel):
  - Hat der Held zu viel von einer Kraft im Vergleich zur anderen, beeinflusst sie ihn. Bei zu viel Dämonenfeuer gerät er in einen Rausch und tötet ungewollt auch andere, etwa Gefangene.
  - Im Rausch steuert der Spieler den Helden weiter selbst. Dämonenfeuer bricht aus dem Helden heraus und trifft jeden in seiner Nähe, Dämonen wie Gefangene.
  - Dämonenfeuer sammelt sich von selbst, denn seine Energie stammt aus Dämonenkernen. Götterlicht muss er suchen: Lichtkerne und Artefakte liegen in der Hölle bei Gefallenen der eroberten Welt, durch die er gerade kommt, also bei fremden Völkern.
  - Beide Kräfte zusammen werden Einklang. Er hebt ihre schlechten Wirkungen auf. Das geschieht am Thron: Lichtkerne sind Beute, und der Held muss sie erst heimbringen. Für sie gelten die Regeln der Beute, auch beim Tod.
  - *Idee für später:* Der Held wandelt Dämonenfeuer selbst in Götterlicht um.
- Der Held führt „Letzte Wacht“ einhändig rechts und trägt links „Glutwacht“, einen kompakten, unten spitz zulaufenden Schild aus dunklem Stahl mit Glutkern. Der große Turmschild bleibt als Entwurf für später erhalten (entschieden am 21. Dezember 2026).
- Mit E hält der Held den Schild zur Maus und bewegt sich mit halbem Tempo. Die Deckung schützt im vorderen Bogen von 120° gegen Hiebe und Imp-Sprünge. Sie fängt 70 % des Schadens und den Rückstoß ab. Wer den Schild kurz vor dem Treffer hebt, pariert ohne Schaden, gewinnt 10 Glut und bringt den Gegner ins Taumeln. Ein Linksklick setzt mit einem 50 % stärkeren ersten Schlag nach. Gegen Bodenschläge, Hexerstrahlen und Angriffe außerhalb der Deckung bleibt die Rolle wichtig (entschieden am 21. Dezember 2026).
- Der Held wird auf drei Wegen stärker, und der Spieler formt ihn dabei nach eigener Wahl (entschieden am 9. Dezember 2026). Vorbild sind klassische Rollenspiele, übernommen werden Grundsätze, keine Inhalte (Abschnitt 4).
  - **Stufen und Attribute:** Mit der Energie, die er sammelt, steigt der Held auf. Jede Stufe bringt Punkte, die der Spieler auf Attribute verteilt: mehr aushalten, mehr zaubern, mehr Schaden.
  - **Talente:** Der Spieler wählt Talente und passt den Helden damit an seine Spielweise an. Einen Talentpunkt bringt jede dritte Stufe, den ersten Stufe 2. Das zweite Talent eines Zweigs schaltet seine Fähigkeit frei (entschieden am 23. Dezember 2026, [Plan für Teil 4b](plan-teil-4b.md)).
  - **Ausrüstung:** In der Hölle findet der Held Gegenstände, die er anlegt. Jede Welt beginnt er mit gewöhnlichen Gegenständen aus Stockwerk 1 auf allen vier Plätzen, zu Beginn ist er so auf Augenhöhe mit Stockwerk 1 (entschieden am 21. Dezember 2026).
- Einzelheiten zum Heldenausbau (entschieden am 25. Dezember 2026), mit Startwerten im [Umsetzungsplan](umsetzungsplan.md), Teil 4a:
  - Der Held steigt am Thron auf und bezahlt jede Stufe mit eigener Energie (Abschnitt 10). Stufen ersetzen die bisherigen Verbesserungen.
  - Drei Attribute: Stärke für den Schaden der Schläge, Zähigkeit für das Leben und Macht für die Zauber. Jeder hat eine zweite Wirkung (unten).
  - Zauber kosten Glut, einen Vorrat, der sich im Kampf wieder füllt. Der dämonische Stoß ist der erste Zauber.
  - Drei Zweige von Talenten: Klinge für den Nahkampf, Bollwerk für das Aushalten und Höllenmacht für die Zauber. Die meisten Talente ändern Werte. Eine Welt reicht nicht für alle Talente, damit die Wahl zählt.
  - Vier Plätze für Ausrüstung: Waffe, Rüstung, Helm und Amulett. Gegenstände haben eine Seltenheit und Boni auf die Attribute. Tiefer in der Hölle liegen bessere.
  - Stufen, Talente und angelegte Ausrüstung sind eingebaute Verbesserungen und bleiben beim Tod. Gefundene Gegenstände zählen bis zur Rückkehr als getragene Beute.
  - Stufen, Talente und Ausrüstung gelten für eine Welt. In der nächsten baut der Spieler den Helden neu auf. Die Account-Stufe macht ihn zu Beginn nur wenig stärker und lässt ihn vor allem mehr Energie sammeln (Abschnitt 7).
- Jedes Attribut wirkt im Kampf und in der Hölle (entschieden am 18. Dezember 2026): Stärke hebt den Schaden der Schläge und verkürzt das Rückkehr-Ritual, Zähigkeit hebt das Leben und die Heilung nach jedem Raum und jeder Welle, Macht hebt Glut und Zauber und die Höllensicht. Die Höllensicht wächst nicht linear und hängt am Stockwerk: Wer zu früh absteigt, sieht weniger. Die Talente sind Beispiele und werden später deutlich ausgebaut. Einzelheiten stehen im [Plan für Teil 4c](plan-teil-4c.md).
- Jede Stufe hebt die Grundwerte des Helden um einen festen Anteil und kostet um einen festen Anteil mehr Energie als die vorige. Mit ihren Punkten macht sie den Helden etwa um so viel stärker, wie sie teurer wird. So hält er mit dem Maßstab der Hölle Schritt. Attributpunkte und Talente wirken auf die gehobenen Grundwerte. Das Tempo im Stockwerk wird schon im Kern grob abgestimmt, sodass ein Held auf Augenhöhe sieben bis acht Einsätze je Stockwerk braucht (entschieden am 20. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)).
- Werte wachsen mit dem Faktor des Stockwerks, Punkte nur gleichmäßig. Werte sind etwa Leben, Schaden, Heilung und Energie, Punkte die Attribute, Talente und Bonuspunkte. Was einen festen Betrag auf einen Wert gibt, wird ein Anteil: Zähigkeit hebt das Leben um einen Anteil je Punkt, ebenso Bollwerk. Die Schwellen der Höllensicht sind Anteile der Punkte eines Helden auf Augenhöhe. Ein Gegenstand bekommt einen Grundwert im Maßstab seines Stockwerks, etwa eine Waffe Schaden, und seine Bonuspunkte wachsen nur gleichmäßig. Mit Gegenständen auf Augenhöhe stammt etwa ein Viertel von Leben und Schaden aus ihnen, drei Viertel aus den Stufen (entschieden am 20. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)).

**Vorschläge**
- Der Dämon, der den Helden getötet hat, wird zum Ziel. Besiegt ihn der Held nach der Rückkehr, zählt das für die Story (Abschnitt 7). Mittelerde: Mordors Schatten zeigt, wie stark Gegner wirken, die sich erinnern. Das dortige System ist patentiert, vor einer Veröffentlichung prüfen.
- Vor dem Thron stieg die Vorhut für kurze Einsätze durch Portale ihrer Magier hinab und kehrte durch sie zurück, mit hoher Ausfallquote (Abschnitt 4).
- Der Held ist eine feste Figur mit Name, Charakter und Vergangenheit. Sprachaufnahmen sind nicht geplant. Das Aussehen ist entschieden (oben), der Name entsteht noch. Abwechslung entsteht über Körperveränderungen und Entscheidungen.
- An Körperstellen wie Arm, Augen, Haut oder Stimme wählt der Held zwischen zwei bis drei dämonischen Verbesserungen oder bleibt menschlich. Dämonische Verbesserungen machen stärker und senken den Rückhalt der Kirche, menschlich zu bleiben bringt einen kleinen Vorteil bei ihr (Abschnitt 10). So ist der Preis der Macht eine Wahl und keine Steuer, ohne sichtbare Moralpunkte. Diese Verbesserungen können später Talente des Zweigs Höllenmacht werden statt eines eigenen Systems.
- Lauschen am Thron: Gelauscht wird bei jedem Durchgang durch den Thron, also auf dem Weg in die Hölle und bei jeder Rückkehr, auch nach einem Tod. So wird das Lauschen kein Pflichtklick. Die Gespräche reagieren auf die Taten des Spielers und verraten echte Pläne des Fürsten. Sobald der Fürst vom Lauscher weiß, kann er ihn gezielt täuschen. Was wahr und was Täuschung ist, legt das Spiel fest, nicht der Text (Abschnitt 8).
- Nach Version 1: Pakte mit Dämonenfürsten bringen starke Vorteile mit Bedingungen und verschieben das Machtgefüge der Hölle.
- Nach Version 1: Das Tor des Throns öffnet sich in beide Richtungen. Je öfter der Held hindurchgeht, desto leichter finden die Dämonen den Weg in seine Basis.

## 7. Spielwelten, Account und Zeit

**Entschieden**

*Welten*
- Jede Spielwelt ist ein eigener Durchgang. Mit jedem Versuch erwacht der Held in einer neuen Welt. Die Welten sind sehr ähnliche Parallelwelten. Die Hölle ist eine für alle, unter jeder Welt liegt ein eigenes Gebiet (Abschnitt 4). Zeitreisen gibt es in der Story nicht.
- Die Welten des Helden sind die seines Fürsten, der über Dutzende bis Hunderte herrscht. In jeder steht der Thron, deshalb erwacht der Held nach einer verlorenen Welt in der nächsten (entschieden am 19. Dezember 2026, Abschnitt 4).
- Übergang (entschieden am 19. Dezember 2026): Fällt der Thron oder stirbt der Held in der Menschenwelt, zieht ihn die Bindung in die nächste Welt. Sie beginnt in dem Augenblick, in dem sein Gegenstück in der Hölle den Thron besteigt, und der Held nimmt dessen Platz ein. Deshalb wird der Prolog nur einmal gespielt. In jeder Welt liegen die Seelen der Kameraden in Ketten. Von den Menschen erinnert sich nur der Held an frühere Welten, für die Kameraden ist jede Befreiung die erste.
- Jede Welt erzählt eine ähnliche Story, leicht verändert. In Version 1 bleibt der Ablauf gleich, nur einzelne Sätze reagieren auf Taten und Rekorde, denn jede eigene Story vervielfacht den Inhalt (entschieden am 22. Dezember 2026). Mit späteren Inhalten wird die Story tiefer, und es kommen mehr Bausteine hinzu, aus denen zufällige Varianten entstehen.
- Das Spiel ist sehr schwer, wie typische Roguelikes und Soulslikes (entschieden am 18. Dezember 2026). Entscheidungen dürfen schwer wiegen, bis zur verlorenen Welt. Die Welt ist ein Roguelike: Wer sie verliert, beginnt neu. Die Hölle ist eher ein Soulslike: Ein Tod kostet, aber der Fortschritt im Stockwerk bleibt. Die Welt zu besiegen ist fast unmöglich, frühestens nach mehreren Dutzend Welten. Es geht vor allem darum, mit jeder Welt weiterzukommen und länger durchzuhalten: Der Held beginnt mit jedem Neustart stärker, und der Spieler lernt, welche Taktik trägt.
- In den ersten Welten bleibt nur die Verteidigung: Eigene Truppen machen kaum einen Unterschied, ein Angriff hat praktisch keine Chance. Fortschritt zeigt sich dort vor allem in der Dauer (entschieden am 18. Dezember 2026).
- Am Ende jeder Welt zeigt das Spiel ihre Rekorde, etwa den tiefsten Punkt nach Stockwerk und Reihe, und die gewonnene Account-Erfahrung. Nach Reihen gezählt, bringt fast jede Welt einen neuen Rekord der Tiefe (entschieden am 19. Dezember 2026). Zeigt die Prognose, dass der Thron fällt, bietet das Spiel das Aufgeben an (entschieden am 18. Dezember 2026).
- Eine aussichtslose Welt lässt sich aufgeben, dafür gibt es eine Teilbelohnung. So muss niemand eine verlorene Welt stundenlang zu Ende spielen.

*Der Fürst über die Welten* (entschieden am 19. Dezember 2026)
- Der Fürst erkennt den Helden wieder. Weil er über Dutzende bis Hunderte Welten herrscht, ist der Held für ihn lange nur ein Mensch von vielen. Die Dämonenfürsten sind eitel und überheblich und glauben nicht, dass Menschen oder der Held ihnen gefährlich werden.
- Die Dämonen einer neuen Welt kennen den Helden nicht, weil der Fürst sie aus Hochmut nicht warnt.
- Die Wende zur Bedrohung zeigt sich in Worten und im Endkampf, nicht in schärferen Regeln. Über die Welten durchläuft der Fürst drei Stufen, ausgelöst durch Rekorde, die über alle Welten zählen:
  1. Zuerst erwähnt er den Helden beim Lauschen nicht, nur die Dämonen der Welt spotten über ihn.
  2. Hat der Held zum ersten Mal ein Drittel des Wegs zum Fürsten geschafft, wird er für ihn zum Ärgernis.
  3. Nach zwei Dritteln wird aus dem Spott Unruhe, und der Held ist eine Bedrohung.

  In Version 1 liegen die Schwellen am Anfang von Tiefe 2 und 3, bei Stockwerk 8 und 15. Eine erreichte Stufe fällt nie zurück. Bringt eine Erweiterung neue Tiefen, wandert nur die nächste Schwelle nach unten.
- Jeder neue Rekord bringt ein Stück Story, das nur einmal kommt, etwa eine Erinnerung an einen Kameraden bei seiner ersten Befreiung. Die Story-Phasen einer Welt laufen weiter, mit wenigen, kurzen Texten ([Story](story.md), Abschnitt 7).

*Account*
- Eine Account-Stufe steigt über alle Welten hinweg und lässt jede neue Welt stärker beginnen. Zwischen den Welten bleiben nur die Account-Stufe, die Rekorde und die Stufe, die der Held für den Fürsten erreicht hat (Abschnitt 4).
- Zu Beginn einer Welt macht die Account-Stufe den Helden nur wenig stärker, etwa mit etwas Startenergie. Vor allem behält er mit jeder Stufe mehr von der Energie, die er gewinnt. Auch ihre anderen Boni wirken als Anteil, damit sie in jedem Stockwerk gleich viel wert sind (entschieden am 18. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)).
- Die Account-Stufe bestimmt, welchen Anteil jedes Dämonenkerns der Held behält: am Anfang 1 %, am Ende 100 % (entschieden am 26. Dezember 2026). Das ist eine Steigerung um das Hundertfache, und sie flacht von selbst ab: Von 1 auf 2 % verdoppelt sich die Energie, von 50 auf 51 % wächst sie nur noch um ein Fünfzigstel. Der Rest fließt in die Hölle zurück und wird wieder ein Dämon. Herausreißen muss der Held die Kerne nicht. Die heutigen Energiewerte gelten als 1 %. Die volle Macht ist extrem schwer zu erreichen. Erweiterungen sollen die Story später fortführen und den Helden noch mächtiger machen.
  - Einen größeren Anteil bringt jede Stufe, eine Freischaltung nur manche: die ersten drei mit Stufe 1, 3 und 6, danach vorerst jede vierte (entschieden am 22. Dezember 2026).
  - Die ersten drei Freischaltungen (entschieden am 22. Dezember 2026, [Plan für Teil 4e](plan-teil-4e.md), Paket 3): „Vorbereitete Linie“, eine Linie beginnt die Welt mit einer Mauer. „Stilles Ritual“, einmal je Welt kommt im Rückkehr-Ritual keine Verstärkung. „Erinnerung an die Tiefe“, die Höllenkarte zeigt in jedem Stockwerk einen Raum mit wichtigem Fund.
  - Die Schritte addieren sich als Prozentpunkte. Weil sich jedes Stockwerk gleich spielt, wirkt der Anteil als Tempo und vervielfacht die Stockwerke je Welt.
  - Die Account-Stufe reicht nach rund 45 Welten für den Fürsten in Stockwerk 21 (entschieden am 21. Dezember 2026). Nach der Rechnung mit der Energie allein braucht er dafür einen Anteil von etwa 10 %.
  - Jede Stufe bringt 0,25 Prozentpunkte (entschieden am 26. Dezember 2026). Mit ganzen Prozentpunkten käme der Fürst viel zu früh in Reichweite. Platzhalter: Die erste Stufe kostet 60 Punkte Account-Erfahrung, jede weitere 8 % mehr als die vorige ([Plan für Teil 4e](plan-teil-4e.md), Paket 2).
- Die Account-Erfahrung entsteht aus Meilensteinen, etwa gehaltenen Linien, geschlossenen Portalen, erreichten Story-Phasen und befreiten Kameraden. Überlebte Tage und Gerettete zählen mit. Aus der Energie entsteht sie nicht, sonst nährte der Anteil der Account-Stufe an der Energie sich selbst (entschieden am 18. und 19. Dezember 2026).
- Gewichtung der Account-Erfahrung: Späte Meilensteine zählen mehr als frühe. Tiefe, geschlossene Portale und Gerettete zählen mehr als Überlebenstage, die nur mit abnehmendem Ertrag zählen. Kameraden zählen nur, wenn sie an der Front standen. Sonst bekommt am meisten, wer sich einigelt, obwohl der Sieg Risiko verlangt. Nach dieser Gewichtung zählt eine Welt, die genauen Gewichte folgen mit Teil 4e (entschieden am 21. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)).

*Zeit*
- Welten werden mit neuen Inhalten länger, nicht mit der Zahl der Versuche. In Version 1 dauert die erste Welt zwei bis vier Stunden, spätere Welten höchstens vier bis sechs. Langfristiges Ziel bleiben Welten, an denen man über viele Spielsitzungen hinweg Wochen oder Monate spielt. Sie kommen mit den Inhalten späterer Versionen.
- In der Solo-Version hängt die Spielzeit nicht an der echten Zeit. Sie vergeht durch Handlungen, etwa Einsätze. Ob eine spätere gemeinsame Welt in Echtzeit läuft, ist offen.
- Eine Prognose zeigt, wann ein Frontabschnitt voraussichtlich fällt, etwa „Abschnitt 2 fällt voraussichtlich in 6 Tagen“ (Einzelheiten in Abschnitt 5).
- Ein Einsatz in der Hölle dauert in echter Zeit etwa 10 bis 15 Minuten, ein Verteidigungseinsatz etwa 5 Minuten. Der Spieltag ist die Recheneinheit der Spielzeit: Jeder Einsatz dauert einen Spieltag (entschieden am 18. Dezember 2026, Abschnitt 4). Verworfen ist, Einsätze zusätzlich mehrere Tage überspringen zu lassen, um die Zahl der Einsätze zu senken.
- Laut Zahlenmodell hat die erste Welt etwa 20 Einsätze, davon etwa 9 zur Verteidigung, und dauert 35 bis 40 Spieltage. Das ergibt 2,6 bis 3,5 Stunden in Einsätzen und mit dem Strategie-Teil 3,2 bis 4,4 Stunden, teils über dem Ziel von zwei bis vier Stunden. Das Zahlenmodell rechnet dabei noch mit Einsätzen, die in der Tiefe mehrere Tage kosten. Echte Einsatzzeiten und die Zahl der Einsätze werden gemessen und dann neu beurteilt (entschieden am 7. Dezember 2026, Überschlagsrechnung im [Umsetzungsplan](umsetzungsplan.md)). Mit den Regeln des Kerns kostet ein Einsatz in der Hölle einen Tag. Die Front entscheidet dann schneller, sodass die erste Welt nach 20 bis 25 Tagen endet, wenn der Held jeden Tag einen Einsatz macht. Ohne Helden fällt sie dann nach etwa 14 Tagen (entschieden am 20. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)).
- Jede Welt hat einen einzigen, automatisch gespeicherten Spielstand, schon in Schritt 3. So lässt sich eine Welt über mehrere Sitzungen spielen, und Laden macht keinen Tod rückgängig (entschieden am 9. Dezember 2026, Ticket T26, Umsetzung in Ticket T31).
- Ein laufender Einsatz wird nicht gespeichert. Endet das Spiel mitten in einem Einsatz in der Hölle, zählt er beim nächsten Start als Tod ohne getragene Beute. So ist Beenden kein Ausweg vor dem Tod (entschieden am 9. Dezember 2026, Ticket T31). Was sofort zählt, speichert das Spiel aber sofort: einen Abstieg, ein zerstörtes Siegel und einen zerstörten Anker (entschieden am 19. Dezember 2026).
- Story-Phasen werden durch Taten und durch Rückkehren des Helden ausgelöst, die die Dämonen beobachten, nicht durch bloße Überlebensdauer. Ein Tod zählt dabei erst mit einer Tat nach der Rückkehr, etwa dem Sieg über den Dämon, der den Helden getötet hat. So wird Sterben erzählerisch belohnt, ohne dass sich absichtliches Sterben lohnt, und der Name „The Revenant“ entsteht wie in der Story.

**Vorschläge**
- Zeitkosten als Startwerte für das Zahlenmodell, in Spieltagen:

  | Handlung | Spielzeit |
  |---|---|
  | Einsatz in der Hölle | 1 Tag in jeder Tiefe, tief unten seltener (Abschnitt 4) |
  | Verteidigungseinsatz | 1 Tag |
  | Tod des Helden in der Hölle | keine eigenen Tage (Abschnitte 4 und 6) |
  | Weg zurück in der Hölle | 1 Tag je Stockwerk, hinauf wie hinunter (Abschnitt 4) |
  | Bauen und Zuweisen | keine |
  | Produktion | 2–6 Tage |

- „Tag beenden“ ist eine bewusste Aktion. Warten ist erlaubt, kostet aber Spielzeit, und Zeit hilft den Dämonen.
- Spätere Welten werden vor allem über zusätzliche Linien je Abschnitt länger, nicht über mehr Abschnitte. Sonst verdünnt sich der Einfluss des einen Helden.
- Eine Freischaltung kommt nur mit manchen Account-Stufen (oben). Je Welt aktiviert man zwei bis drei davon, sonst bestimmt die Wahl am Ende nur die Reihenfolge. Nach den ersten drei leiten sich die übrigen aus den häufigsten Niederlagen ab. Freischaltungen bringen vor allem neue Möglichkeiten und Zeit statt pauschal höherer Werte.
- Mit dem Platzhalter der Account-Stufe gelten die 10 % Siegchance für starke Spieler für eine feste Stufe (Abschnitt 5).
- Aufgeben zahlt genau die bis dahin verdiente Account-Erfahrung aus, ohne Zuschlag. So lohnt sich frühes Aufgeben nie mehr als Weiterspielen.
- Jede Welt unterscheidet sich durch Karte, Ereignisse und Eigenschaften des Feldherrn, etwa „öffnet Portale schnell“ oder „schickt Jäger“.
- Der Held beginnt jede Welt stärker, weil er Erinnerungen und Kraft aus früheren Welten mitbringt. Jeder Wechsel bindet ihn enger an den Thron. Die Umkehr der Bindung aus Abschnitt 5 der Story bleibt eine Drohung für später.
- Entscheidungen verzweigen über Weltzustand, Beziehungen und Enden statt über getrennte Handlungsstränge.

## 8. KI für Kirche, Dämonenfürst und Gegner

**Entschieden**
- Langfristig ist die KI teils programmiert, teils eine Kombination aus LLM und JEV von TypeSafe AI oder einer vergleichbaren Open-Source-Alternative.
- Zuerst entscheiden programmierte Regeln mit Persönlichkeitswerten, etwa ein aggressiver oder listiger Feldherr und eine vorsichtige oder politische Kirche. Entscheidungsmodelle kommen erst ins Spiel, wenn Tests einen Mangel der Regeln zeigen.
- Version 1 nutzt kein LLM zur Laufzeit. Die Texte entstehen während der Entwicklung mit dem LLM, werden durchgesehen und als Dateien mit Platzhaltern ausgeliefert. Der erste Einsatz zur Laufzeit wird später eine Chronik am Ende jeder Welt: einmal je Welt, nicht zeitkritisch und ohne Einfluss auf das Balancing.
- Das Experiment mit JEV kommt, sobald die Regeln im Zahlenmodell stabil sind, und ist auf zwei Tage begrenzt. JEV bewertet 200 aufgezeichnete Spielzustände. Verglichen wird, wo es von den Regeln abweicht und ob das zur Persönlichkeit passt. Die Modellversion wird dafür festgelegt. Haltedauer und Verluste taugen nicht als Maßstab: Die Stärke lässt sich über Zahlen einstellen, ein Entscheidungsmodell soll Charakter und Abwechslung bringen.
- Lokale Modelle kommen erst bei Bedarf, damit Freunde nichts zusätzlich installieren müssen.

**Vorschläge**

Jede Art von KI übernimmt, was sie gut kann. Die Spalte „Später, falls nötig“ gilt erst, wenn Tests einen Mangel der Regeln zeigen, etwa einen berechenbaren Feldherrn:

| Aufgabe | Beispiel | Häufigkeit | Zuerst | Später, falls nötig |
|---|---|---|---|---|
| Kampfverhalten | Dämonen greifen an, weichen aus, kreisen den Helden ein | ständig | programmiert | lokales Entscheidungsmodell für Elitegegner |
| Frontschlachten | Verluste, Durchbrüche | laufend | programmierte Simulation | unverändert |
| Taktik an der Front | Truppen der Kirche halten, ziehen sich zurück oder greifen an | regelmäßig | Regeln mit Persönlichkeit | JEV oder lokale Alternative |
| Strategie der Fraktionen | Die Kirche verteilt Truppen und Versorgung. Der Feldherr wählt Angriffsziele, öffnet Portale und schickt Jäger auf den Helden. | selten | Regeln mit Persönlichkeit | LLM wählt aus drei bis fünf gültigen Optionen |
| Texte | Predigten, Frontberichte, belauschte Gespräche | bei Bedarf | vorab mit dem LLM erzeugt und durchgesehen | LLM zur Laufzeit, zuerst für die Chronik |

- Die Regeln entstehen als bewertete Optionen: Jede gültige Option bekommt eine Bewertung aus Lage und Persönlichkeitsgewichten, gewählt wird gewichtet zufällig mit Seed („Utility AI“). Das liefert wie ein Entscheidungsmodell Wahrscheinlichkeiten, bleibt nachstellbar und begründet jede Wahl. Diese Gründe brauchen Kampfberichte und Lauschen.

Grundregeln:
- Die KI schlägt vor, das Spiel entscheidet. LLM und Entscheidungsmodelle wählen nur aus Aktionen, die das Spiel anbietet, und das Spiel prüft jede Wahl.
- Das Spiel läuft auch ohne LLM und ohne Internet. Die programmierte KI ist Grundlage und Ersatz, für Texte gibt es Textbausteine. Der Ersatz greift auch, wenn ein Modell unsicher ist, eine Antwort ablehnt oder Unbrauchbares liefert.
- Die Wahrheit liegt im Spiel, nur der Wortlaut kommt vom LLM. Das Spiel erzeugt zum Beispiel ein Gerücht mit Ziel, Zeitpunkt und Verlässlichkeit (wahr, Täuschung oder veraltet), das LLM formuliert es nur. Eine Täuschung ist ein Datenfeld, kein Zufall im Text. Auch die Ursachen in Kampfberichten stammen aus den Spieldaten.
- Jeder Prompt enthält einen Abschnitt zur Lore und eine Liste von Fragen, die das LLM nicht beantworten darf: die offenen Story-Fragen. So erfindet es keinen Kanon. Das gilt auch für Texte, die während der Entwicklung entstehen.
- Anfragen zur Laufzeit laufen im Hintergrund, damit niemand auf Antworten wartet.
- Jede Anfrage an LLM oder Entscheidungsmodell wird im Spielstand protokolliert: Anfrage, Antwort, Zeitpunkt, Kosten und ob der Ersatz griff. Antworten wirken nur an festen Zeitpunkten. Kommt keine rechtzeitig, greift der Ersatz. Zufall läuft mit Seed. So lassen sich Fehler nachstellen.
- Das Balancing erfolgt gegen die programmierte KI. LLM und Entscheidungsmodelle wählen nur innerhalb derselben Optionen und Kostenregeln, damit ihre Streuung messbar bleibt.
- Alle Entscheider haben im Spiel dieselbe Schnittstelle und sind damit austauschbar. Verglichen werden sie an aufgezeichneten Spielzuständen: wo sie von den Regeln abweichen und ob die Abweichungen zur Persönlichkeit passen. Die Stärke stellen Zahlen ein, nicht der Entscheider.
- Ein API-Schlüssel kommt nie ins Repo. Er liegt in einer lokalen Konfigurationsdatei außerhalb des Projektordners. Version 1 braucht keinen. Kommt später ein LLM zur Laufzeit dazu, kann jeder den Schlüssel auslesen, der das Spiel damit bekommt. Unter Freunden ist das mit einem Ausgabenlimit vertretbar, vor einer Veröffentlichung ist es neu zu klären.

**Recherche-Notizen** (Dezember 2026, aus Suchergebnissen, nicht selbst geprüft)
- **JEV** (TypeSafe AI) ist ein Entscheidungsmodell („System One“). Es bekommt Spielzustand und eine Frage mit festen Antwortmöglichkeiten und liefert eine Entscheidung mit Wahrscheinlichkeit. Soweit erkennbar gibt es JEV nur als Cloud-Dienst, direkt oder über OpenRouter. Dort ist [Version 1.14](https://openrouter.ai/typesafe/jev-1.14) seit dem 14.10.2026 gelistet, zum selben Preis wie 1.13. Die Kennung `~typesafe/jev-latest` zeigt immer auf die neueste Version, für das Experiment wird deshalb eine feste Version gewählt. Laut Hersteller dauert eine Entscheidung 70–500 ms, ein Test ergab im Median 0,33 s. Laut Drittseiten kostet es 0,042 $ pro Million Eingabe-Token, die Ausgabe ist kostenlos.
- **Laya**: Entscheidungsmodell mit etwa 0,3–0,4 Mrd. Parametern, wird als Python-Paket installiert und läuft lokal.
- **[Kev](https://github.com/jaredpalmer/kev)**: Open Source unter Apache-2.0, an JEV angelehnt, mit 0,8, 4 oder 9 Mrd. Parametern. Es soll die Schnittstelle von JEV nachbilden. Laut Projekt läuft Kev-0.8B auf Grafikkarten mit 4 GB, Kev-4B ist für Rechenzentrums-GPUs oder einen Mac mit 32 GB ausgelegt.
- **H2O-Lightning-4B**: 4 Mrd. Parameter, Apache-2.0-Lizenz, Gewichte im GGUF-Format.
- Übersichten der Alternativen: [DataCamp](https://www.datacamp.com/blog/top-open-source-jev-alternatives), [KDnuggets](https://www.kdnuggets.com/5-free-open-source-alternatives-to-jev).
- **[NobodyWho](https://nobodywho-ooo.github.io/nobodywho)**: Open-Source-Plugin für Godot, das lokale Sprachmodelle im GGUF-Format im Spiel ausführt.
- **LLM-Kosten** (Claude, Listenpreise November 2026): Eine Anfrage mit etwa 3.000 Token Eingabe und 1.000 Token Ausgabe kostet mit Claude Haiku 5.5 etwa 0,08 Cent, mit Claude Opus 5.5 etwa 3,2 Cent. Denk-Token zählen als Ausgabe. Bei Claude Opus 5.5 lässt sich das Denken nicht abschalten, längeres Denken kostet entsprechend mehr.

## 9. Grafik und Technik

**Entschieden**
- Version 1 läuft nur auf dem PC. Eine Browser-Version ist gestrichen, bis es einen Grund dafür gibt, denn 3D und lokale KI-Modelle passen schlecht zum Browser.
- Bleibt es bei Godot, wird in GDScript entwickelt. Es braucht kein zusätzliches .NET, und die meisten Anleitungen und Beispiele zu Godot nutzen es.
- Das Zahlenmodell ist von Anfang an die Weltsimulation des Spiels, damit die Regeln nur einmal existieren (Abschnitt 11).
- Das Spiel ist 3D, mit einer Kamera von schräg oben, in Godot. Held und Gegner entstehen über den Ablauf Charakterblatt → Tripo → Godot, Plan B wird nicht gebraucht. Bestätigt vom Inhaber am 8. Dezember 2026 nach dem technischen Test: Alle drei KI-Figuren bestehen ohne Handarbeit an den Gewichten ([Umsetzungsplan](umsetzungsplan.md), Schritt 2).
- Das Charakterblatt entsteht über die Higgsfield-API mit `werkzeuge/bild.py` und geht von dort in Tripo (entschieden am 8. Dezember 2026). Die Blätter stammen aus einem bezahlten Tarif und bleiben nutzbar. Regeln für die Aufträge stehen in den [Notizen zu Bildern](notizen-bilder.md).
- Der schnelle, schwache Gegner heißt Imp statt Kriecher, weil der Name besser zum Modell passt (entschieden am 8. Dezember 2026). Ältere Berichte und Tickets sowie die Dateinamen der Assets, etwa `kriecher_tripo_p2.fbx`, behalten den alten Namen.
- Beim Imp glimmen feine Risse unruhig über den ganzen Körper. Er lauert mit offenen Klauen, duckt sich vor dem Sprung und greift mit beiden Händen vor. Beim Ausholen leuchten die Risse gemeinsam auf. So unterscheidet er sich auch in der Gruppe von den glühenden Unterarmen des Höllengolems und den goldenen Schwingen des Glutwächters.
- Die roten Augen des Imps liegen tief unter den Brauen, die Fangzähne greifen versetzt ineinander. Beim Hieb setzt der Imp den rechten Fuß je nach Abstand vor und schlägt mit der rechten Klaue nach dem Knieschutz des Helden. Die linke Klaue schwingt gegenläufig mit. Aus der Landung und zwischen den Schlägen geht er fließend ins Lauern über (entschieden am 21. Dezember 2026).
- Der Höllengolem, bisher „Brecher“ genannt, ist ein Steingolem (entschieden am 26. Dezember 2026), den Dämonenfeuer von innen erfüllt. Er atmet ruhig mit leicht beweglichem Unterkiefer und läuft mit schweren Schritten (entschieden am 20. Dezember 2026).
- Nach einem wuchtigen Hieb zieht der Höllengolem die Fäuste versetzt in Deckung. Aus der Bewegung heraus schlägt er erneut zu, setzt nach oder kehrt zur ruhigen Atmung zurück (entschieden am 21. Dezember 2026).
- Beim Tod knickt der Höllengolem ein und stützt sich auf die Fäuste. Glühende Risse ziehen sich durch den Basaltpanzer. Schwere Platten brechen ab und das Dämonenfeuer entweicht (entschieden am 21. Dezember 2026).
- Der Inhaber hat den knienden Gefangenen in Ketten mit seiner Atembewegung abgenommen (21. Dezember 2026).
- Der Inhaber hat den Geisteroffizier in Ketten mit Rangwinkeln, gefasstem Kragen und Geisterwacht in der Fassung aus Higgsfield und Tripo P2 abgenommen (21. Dezember 2026).
- Der Inhaber hat Alvar als Geist in Ketten mit Flügelschwert und Seelenwacht in der Fassung aus Higgsfield und Tripo P2 abgenommen (21. Dezember 2026).
- Dem Inhaber gefällt, wie der Gefangene, der Offizier und Alvar mit ihren Animationen aus der Spielkamera im Hölleneinsatz zusammen wirken (21. Dezember 2026).
- Funde, Befreiungen und Rückkehr in der Hölle (vom Inhaber abgenommen am 22. Dezember 2026): Energie strömt violett zum Helden, Erz bricht als schwerer Brocken aus dem Boden. Ausrüstung zeigt ihren Platz an der Form und ihren Rang zusätzlich an ein bis drei Rauten. Befreite lösen sich sichtbar aus ihren Ketten und ziehen als Licht mit dem Helden. Der Ritualkreis trägt Runen, Siebenstern und Thronkrone. Sein Rand ist genau der Radius, der zählt, ein umlaufender Bogen der Fortschritt. Nach der Rückkehr steht der Held in der Thronhalle, und nur was am Thron ankommt, erscheint dort. Beim Tod fällt zuerst der Held, dann löst sich die Beute: Das Gerettete steigt auf, das Verlorene versinkt.
- Neue Modelle (entschieden am 19. Dezember 2026, [Plan für Animationen und Figuren](plan-animationen.md)):
  - Fehlende Modelle, etwa für Einheiten wie Bogenschützen, entstehen auch mit GPT 6.3 Astra. Astra hat schon einige der Figuren aus Tripo nachbearbeitet.
  - Der Inhaber erstellt einige Modelle auf Vorrat. Zuerst geht eines durch den ganzen Ablauf, mit Skelett, Animationen und dem Blick aus der Kamera des Spiels, erst dann entstehen weitere.
  - Zuerst entstehen die Modelle der Menschen in Ketten, danach Soldaten und Bogenschützen.
  - Einheiten, die es in der Hölle nicht gibt, entstehen als hochwertiges Meistermodell, aus dem kleinere Fassungen entstehen. Sie sind später in der Basis, auf der Mauer und beim Heranzoomen auf der Karte zu sehen. Auf der Karte stehen vorerst Bilder aus dem Meistermodell, Karte und Basis in 3D kommen später, zuerst die Mauer.
  - Für die KI-Videos des Trailers lohnt es sich, Modelle grob zu bauen (Abschnitt 1).
  - Neue Dämonen beginnen mit Flugdämon, Belagerungsdämon und Beschwörer, die an der Front schon geplant sind. In der Hölle bekommt jeder eine eigene Aufgabe und hebt sich klar von den bisherigen ab: Der Flugdämon wirft vor dem Sturz einen Schatten auf den Boden, der Belagerungsdämon beschießt langsam eine Fläche, die eine Marke am Boden vorher zeigt, und der Beschwörer ist eine Quelle der Verstärkung, die der Held ausschalten kann.
- Die bestehenden Modelle bekommen neue Animationen mit GPT 6.3 Astra, zuerst die Dämonen, bei denen Bibliothek, Tripo und Mixamo nicht passen (entschieden am 19. Dezember 2026). Die Probe ist der Bodenschlag des Höllengolems. Jede Datei spielt auf der Stelle, läuft auf dem Humanoid-Profil und trifft zur Zeit aus den Kampfwerten. Menschen nutzen zuerst die Bibliothek. Was gebraucht wird und welche Vorgaben gelten, steht im [Plan für Animationen und Figuren](plan-animationen.md).

**Stand:** Eine Recherche vom 6. Dezember 2026 stützt Godot, 3D und die Kamera von schräg oben und hat keinen Grund für einen Wechsel der Engine gefunden. Ihr Bericht steht in [Technik und Assets für Hellbound](<../reports/Technik und Assets für Hellbound.md>), die Notizen dazu liegen im Ordner `research_notes/`. Die Vorschläge und Recherche-Notizen unten fassen den Bericht zusammen. Der technische Test hat 3D, Kamera und Engine am 8. Dezember 2026 bestätigt ([Umsetzungsplan](umsetzungsplan.md), Schritt 2).

**Vorschläge**
- Kamera von schräg oben statt Schulterkamera. Modelle brauchen weniger Details, Fehler in KI-Modellen fallen weniger auf, und Level und Kamera sind einfacher.
- Ein stilisierter, dunkler Look statt Realismus. Dunkelheit, Nebel und leuchtende Effekte lassen Modelle aus verschiedenen KI-Werkzeugen einheitlich wirken. Die Tiefen der Hölle unterscheiden sich zunächst über Licht, Nebel und Farbe statt über eigene Modelle. Jede Tiefe bekommt dafür eine eigene `Environment`-Ressource mit Nebel, Glühen und Farbtabelle. Das ist eine Textdatei, die die KI anlegen und abstimmen kann.
- Dämonen überwiegend menschenähnlich gebaut, damit sie ein gemeinsames Skelett und fertige Animationen nutzen können. Nur wenige Sonderwesen brauchen eigene Animationen.
- Ablauf für Modelle: Charakterblatt → Tripo (3D-Modell mit Skelett, Export als FBX) → Godot. Blender braucht es nur, wenn ein Modell Nacharbeit verlangt. Die Lizenzen für kommerzielle Nutzung sind vor einer Veröffentlichung zu prüfen. Modelle, Animationen und gekaufte Dateien kommen nicht ins Git (Abschnitt 1).
  - Das Charakterblatt besteht aus getrennten Bildern von vorne, von der Seite und von hinten, in T- oder A-Pose, mit flachem Licht und leeren Händen. Waffen sind eigene Modelle und hängen später an einem Handknochen.
  - Das Skelett bekommt Knochennamen wie bei Mixamo. Tripos Voreinstellung Mixamo liefert sie mit dem Vorsatz `mixamorig_` (T15).
  - Godot überträgt jedes Skelett beim Import auf sein Humanoid-Profil. Dieses Profil ist das gemeinsame Skelett des Spiels, damit bleibt der Generator austauschbar. Modelle in A-Pose brauchen beim Import die Option „Fix Silhouette“.
  - Die KI richtet den Import über Textdateien und die Kommandozeile ein, ohne den Editor (Recherche-Notizen).
- Animationen kommen aus einer freien Bibliothek statt aus dem Generator, etwa aus der Universal Animation Library von Quaternius unter CC0. Sie wird einmal importiert und läuft auf allen menschenähnlichen Figuren. Mixamo kann Lücken füllen, seine Dateien dürfen aber nicht weitergegeben werden. Bodenschlag des Höllengolems und Sprungangriff des Imps kommen aus Mixamo, weil die freien Fassungen der Bibliothek keinen passenden Clip enthalten (T20, T21).
- Räume sind Szenen aus Teilen freier Bausätze unter CC0, etwa von KayKit, Kenney und Quaternius, verkettet von einem Skript mit Seed. Einen fertigen Höllen-Bausatz unter CC0 gibt es nicht. KI-Modelle taugen für Einzelstücke wie den Thron, nicht für Wände und Böden.
- Effekte entstehen mit Godots Partikeln und kleinen eigenen Shadern. Ankündigungen am Boden sind flache Netze mit einem Shader.
- Der Strategie-Teil nutzt ein einziges `Theme` für das ganze Projekt. Icons kommen von game-icons.net (CC BY 3.0, mit Nennung der Urheber) oder von Kenney (CC0).
- Geräusche kommen aus freien Paketen unter CC0. Ein KI-Generator füllt nur Lücken wie Dämonenstimmen. Musik kommt aus von Menschen gemachten Paketen unter CC0 oder CC BY. Suno und Udio scheiden vorerst aus (Recherche-Notizen).
- Zusätzliche Kampfgeräusche kommen sparsam zum Einsatz, damit einzelne Aktionen auch bei vielen Gegnern hörbar bleiben. Überlebt der Imp einen Treffer, reichen Schwert und Aufprall als Rückmeldung. Beim tödlichen Treffer erklingt die Raubkatze (entschieden am 21. Dezember 2026).
- Alles, was ins Spiel soll, entsteht in einem bezahlten Tarif, denn die Rechte hängen am Tarif am Tag der Erzeugung. Ausgenommen sind die bis zum 21. Dezember 2026 ausgewählten Mirelo-Klänge des Hexers sowie das Fauchen und die Raubkatze des Imps aus Higgsfield Free ([§ 4.4](https://higgsfield.ai/terms)). Werkzeug, Tarif und Datum stehen in `assets/QUELLEN.md`. Abos laufen monatlich und nur so lange, wie Assets entstehen.
- Engine Godot: kostenlos, Szenen und Skripte sind Textdateien, gut für die Entwicklung mit KI. Unreal ist dafür ungünstig, weil viel Arbeit mit Blueprints und Binärdateien im Editor stattfindet. Die wichtigste Alternative wäre Unity. Sie käme erst in Frage, wenn der technische Test auch mit fertigen Basisfiguren scheitert.
- Godot 4.8 steht kurz vor der Veröffentlichung. Der Wechsel folgt nach dem ersten Patch-Update 4.8.1.
- Die Weltsimulation besteht aus GDScript-Klassen ohne Grafik und läuft im Kopfmodus (`--headless`), mit Seed und CSV-Ausgabe. Das ermöglicht das Zahlenmodell, schnelle Tests über viele Spieltage und später einen Server für gemeinsame Welten.
- Spielstände tragen eine Versionsnummer. So lassen sich ältere Stände nach einem Update umwandeln, statt laufende Welten zu verlieren.
- Freunde bekommen das Spiel als unsignierten Export in einer ZIP-Datei. Windows warnt dann vor dem ersten Start. Die Freunde brauchen dazu den Klickweg „Weitere Informationen“ und „Trotzdem ausführen“.

**Recherche-Notizen** (6. Dezember 2026)

Selbst geprüft mit Godot 4.7.2 unter Linux, Einzelheiten in `research_notes/Technik und Assets für Hellbound/praxistest_retargeting.md`:
- Zwei Testfiguren mit verschiedenen Knochennamen, Proportionen, Größen und Ruheposen teilen sich eine Animation. Eingerichtet wird das über eine `BoneMap`-Datei und einen Eintrag in der `.import`-Datei, importiert mit `godot --headless --import`.
- Bei der Figur in A-Pose weichen die Arme ohne „Fix Silhouette“ dauerhaft um 45° ab, mit der Option um weniger als 1°.
- Eine Datei, die nur Animationen enthält, lässt sich auf demselben Weg als gemeinsame `AnimationLibrary` importieren.
- Getestet wurden selbst erzeugte Kastenfiguren, keine Modelle aus Meshy oder Tripo. Ob deren Skelette und Gewichte taugen, zeigt erst der technische Test.

Aus Suchergebnissen, nicht selbst geprüft. Die Seiten der Anbieter ließen sich in der Sitzung nicht öffnen. Preise und Lizenzen sind deshalb vor einem Kauf auf der Originalseite nachzulesen:
- **Godot:** 4.7.2 vom 18. August 2026 ist die neueste stabile Version. 4.8 steht seit dem 4. Dezember 2026 beim zweiten Release-Kandidaten. Für den Nahkampf bringt 4.8 einen Knoten für Waffenschweife (`Trail3D`), animierte Decals und Kontaktschatten.
- **Meshy** (Version 7.1): Der Pro-Tarif kostet etwa 20 $ im Monat für rund 1.000 Credits. Bezahlte Modelle sind privat und kommerziell nutzbar. Modelle aus dem Gratis-Tarif sind öffentlich und stehen unter CC BY 4.0. Skelett und Animationen aus der Bibliothek kosten in der Web-Oberfläche keine Credits.
- **Tripo** (Modell P2.0 vom September 2026): Der Professional-Tarif kostet etwa 20 $ im Monat für 3.000 Credits. Die Netze bestehen aus Vierecken mit 500 bis 25.000 Flächen. Zu den Rechten im Gratis-Tarif widersprechen sich Tripos eigene Seiten.
- Einen unabhängigen Bericht über Skelette aus Meshy oder Tripo in Godot 4 gibt es nicht. Das ist die größte offene Frage.
- **Higgsfield** bündelt vor allem fremde Bildmodelle wie Nano Banana Pro, GPT Image, Seedream und FLUX. Die Preisangaben widersprechen sich, der kleinste Tarif kostet 15 oder 19 $ im Monat.
- **Lokale Modelle:** Die Lizenzen von Hunyuan3D und HY-Motion (Tencent) gelten nicht in der EU. TRELLIS.2 braucht 24 GB Grafikspeicher und liefert kein Skelett.
- **Universal Animation Library** von Quaternius, Teil 1 und 2: CC0, zusammen über 250 Animationen, darunter Schlagfolgen aus drei und vier Treffern. Ob Ausweichen, Trefferreaktion und Bodenschlag enthalten sind, ist offen.
- **Musik:** Udio hat die Downloads im Oktober 2025 abgeschaltet. Suno bindet die kommerzielle Nutzung seit September 2026 an eine begrenzte Zahl bezahlter Downloads. Die GEMA hat am 31. Juli 2026 vor dem Landgericht München I gegen Suno gewonnen, das Urteil ist nicht rechtskräftig.
- **Recht**, keine Rechtsberatung: Steam verlangt die Angabe von KI-Inhalten, die Spieler sehen oder hören. Die KI-Verordnung der EU verlangt für erkennbar fiktionale Inhalte höchstens einen Hinweis, etwa im Abspann. Reine KI-Ergebnisse sind in den USA und in Deutschland sehr wahrscheinlich nicht urheberrechtlich geschützt.
- **Kosten** der Assets für Version 1 nach diesen Preisen: etwa 50 bis 140 $ zuzüglich Umsatzsteuer, verteilt auf zwei bis drei Monate.

## 10. Regeln und Begriffe

Dieses Glossar sammelt Währungen und Kämpfer an einer Stelle. Die Vorschläge prüft das Zahlenmodell (Abschnitt 11).

**Entschieden**
- **Held:** Nur er kann durch den Thron in die Hölle und kehrt nach einem Tod dort zurück (Abschnitt 6). Er kämpft dort, an Portalen und bei Durchbrüchen an der Front.
- **Eigene Truppen:** kämpfen nur in der Menschenwelt, in automatisch berechneten Schlachten (Abschnitte 3 und 6).
- **Truppen der Kirche:** halten die übrigen Frontabschnitte, gesteuert von der KI (Abschnitte 3 und 8).
- **Dämonen:** kämpfen in der Hölle und kommen über Portale an die Front (Abschnitt 5).
- **Tod des Helden:** In der Hölle kostet er einen Teil der Beute, die er bei sich trägt, und dieser Teil liegt im Raum des Todes. Was der Menschheit schon zugutekommt, bleibt, etwa das Erz in der Basis. Eingebaute Verbesserungen bleiben. Ein Tod in der Menschenwelt beendet die Welt (Abschnitt 6).
- **Spielzeit:** vergeht durch Handlungen (Abschnitt 7).
- **Gerettete:** das Erfolgsmaß, das jede Welt erreicht (Abschnitt 5).
- **Versorgung:** Rekruten und Material aus dem Gebiet, das die Menschheit hält. Sie ist keine Währung, die der Spieler ausgibt, sondern automatischer Nachschub: Aus ihr entstehen nach und nach Einheiten, und der Spieler entscheidet, welchem Abschnitt er sie zuweist. Fallen Linien, schrumpft sie. Dadurch lohnt sich Verteidigen auch dann, wenn ein Einsatz in der Hölle mehr Energie bringt. Die Versorgung kommt nur aus Dörfern und Städten, die der Held für sich gewonnen hat. Gewonnene Siedlungen bestimmen, welche Arten entstehen (Abschnitt 5). Der Spieler wählt je Produktion die Art. Jede Einheit kostet Versorgung, besondere Arten zusätzlich Erz. Das Zahlenmodell rechnet so, und ohne Versorgung fiele der Vorsprung der gemischten Strategie unter den Zielwert ([Ergebnisse](ergebnisse-zahlenmodell.md)) (entschieden am 7. und 11. Dezember 2026).
- **Menschen und Geister:** Normale Einheiten sind Menschen aus gewonnenen Siedlungen (Abschnitt 5). Gewöhnliche Befreite kehren lebend zurück und zählen als gewonnene Menschen. Geister sind in der Hölle gefallene Soldaten der Vorhut und nur besondere Einheiten: Offiziere, die einen Ort führen, und die drei Kameraden mit eigener Fähigkeit (Abschnitt 4). Der Held befreit sie aus Ketten in der Hölle. Fällt ein Geist, ziehen ihn die Dämonen zurück in Ketten, und der Held kann ihn erneut befreien (entschieden am 11. und 19. Dezember 2026).
- **Offiziere:** Offiziere und Unteroffiziere sind die Besten der Vorhut, sie steigen als gute Kämpfer und Führer auf. Deshalb führt ein befreiter Offizier einen Ort. Im Spiel bleibt Offizier der einzige Rang, Unteroffiziere erscheinen nur in Namen und Texten (entschieden am 19. Dezember 2026).
- **Befreite:** gefangene Menschen, die der Held in der Hölle aus den Ketten befreit. Sie kämpfen als eigene Truppen an der Front und ergänzen den Nachschub aus der Versorgung (Abschnitt 4). Im Zahlenmodell gelten mit ihnen alle Zielwerte weiter ([Ergebnisse](ergebnisse-zahlenmodell.md), 8. Dezember 2026) (entschieden am 7. und 11. Dezember 2026).
- **Getrennte Währungen:** Basis und Held haben je eine eigene Währung. Die Beute wird nicht mehr in der Basis aufgeteilt (entschieden am 10. Dezember 2026, Ticket T44). Namen und Einzelheiten stehen unter den Vorschlägen.
- **Erz als Fund:** Die Währung der Basis liegt nicht in jedem Raum der Hölle. Der Held findet sie wie einen Gegenstand, sie zählt aber als Währung und nicht als Gegenstand (entschieden am 10. Dezember 2026, Ticket T47).
- **Stufe:** Maß für die Stärke des Helden in einer Welt. Jede Stufe kostet eigene Energie, hebt die Grundwerte des Helden um einen festen Anteil und bringt Punkte für Attribute, jede dritte auch einen für Talente (Abschnitt 6).
- **Glut:** der Vorrat des Helden für Zauber im Kampf. Er füllt sich im Kampf wieder und ist keine Währung (Abschnitt 6).
- **Lichtkern:** Gegenstück zum Dämonenkern, zieht Götterlicht an. Der Held bringt ihn als Beute heim, am Thron gleicht er das Dämonenfeuer aus (Abschnitt 6, noch nicht im Spiel).
- **Rausch:** Zu viel Dämonenfeuer bricht aus dem Helden heraus und trifft jeden in seiner Nähe (Abschnitt 6, noch nicht im Spiel).
- **Ausrüstung:** Gegenstände aus der Hölle auf den Plätzen Waffe, Rüstung, Helm und Amulett. Jeder hat einen Grundwert im Maßstab seines Stockwerks und Bonuspunkte. Bis zur Rückkehr zählen Funde als Beute (Abschnitt 6).

**Vorschläge**
- **Energie:** die Währung des Helden, auch eigene Energie genannt. In der Geschichte sind es die Teile besiegter Dämonenkerne, die er behält: Ein Kern speichert keine Energie, er zieht Dämonenfeuer an. Der Held trägt die Teile als Beute, und am Thron werden sie Teil seines Glutkerns oder stärken den Thron selbst (entschieden am 26. Dezember 2026). Er gewinnt sie in der Hölle und, weniger, bei Verteidigungseinsätzen (Abschnitt 4). Sie bezahlt seine Stufen (Abschnitt 6) und die Stufen des Throns (Abschnitt 4).
- **Erz** (Arbeitsname): die Währung der Basis, Höllenerz, das der Held in manchen Räumen der Hölle findet. Es bezahlt Verteidigungsanlagen und Ausrüstung der Truppen, im Spiel bisher die Befestigung der Abschnitte. Mit Teil 4d bezahlt es die Werkstatt der Basis, Bau, Ausbau und Reparatur von Befestigungen und den Aufpreis besonderer Arten.
- **Energie und Erz in der Hölle:** Jeder geräumte Raum bringt Energie. Startwerte: In einem Viertel der Räume liegt zusätzlich ein Erzfund, in Stockwerk 1 viermal so groß wie die Energie des Raums. Dort bringt ein Raum damit im Mittel so viel Erz wie Energie, wie im Zahlenmodell. Tiefer wächst die Energie mit dem Faktor des Stockwerks, das Erz nur leicht (Abschnitt 4). Wer absteigt, stärkt so vor allem den Helden, wer bleibt, holt die übrigen Erzfunde für die Front.
- **Beute:** Energie, Erz und Funde, die der Held in der Hölle bei sich trägt. Bei der Rückkehr geht die Energie an den Helden und das Erz an die Basis. Beim Tod bleibt von allem ein Teil im Raum des Todes (Abschnitte 4 und 6).
- **Rückhalt der Kirche:** ein Wert von 0 bis 100. Der Spieler gibt ihn für Bitten aus, etwa um Verstärkung für einen Frontabschnitt. Gehaltene Linien, Gerettete und menschlich gebliebene Körperstellen heben ihn, dämonische Verbesserungen senken ihn. Niedriger Rückhalt löst die indirekten Mittel aus der Story aus: weniger Versorgung, weniger Freiwillige, ein Kamerad wendet sich ab. Zum offenen Gegner wird die Kirche in Version 1 nicht, denn sie braucht den Helden ([story.md](story.md), Abschnitt 10).
- **Gerettete:** Gerettet ist, wer hinter eine gehaltene Linie gebracht wird. Jeder Tag, an dem eine Linie hält, bringt Gerettete. Fällt sie, gehen die Menschen davor verloren. Gerettete heben den Rückhalt der Kirche und zählen für die Account-Erfahrung.
- Die Spielzeit wird in Spieltagen gemessen.

## 11. Nächste Schritte

**Entschieden**
- Die Umsetzung beginnt, in dieser Reihenfolge:
  1. **Kampf-Probe** mit Platzhalterfiguren, ein bis zwei Wochen lang. Sie klärt, ob sich der Kampf gut anfühlt. Parallel dazu entsteht das **Zahlenmodell** als Weltsimulation des Spiels.
  2. **Technischer Test:** Kommen KI-erzeugte Modelle mit Animationen ins Spiel?
  3. **Erste spielbare Schleife:** eine Tiefe, zwei Gegnertypen, Energie gewinnen und Verteidigung, drei Abschnitte, Spieltage und Tod.
  4. **Ausbau zu Version 1:** Jeder weitere Inhalt kommt einzeln dazu, wenn die Schleife den Bedarf zeigt.

  Ziele, Abnahmekriterien und Startwerte stehen im [Umsetzungsplan](umsetzungsplan.md).
- Die Schritte 1 bis 3 sind als Prototyp abgeschlossen. Er zeigt die Richtung, ist vom fertigen Spiel aber weit entfernt. Schritt 4 baut ihn in Teilen zum Spiel aus: zuerst den Helden, danach Kampfsystem, Höllenräume, Einheiten und Ressourcensystem, dann die übrigen Inhalte von Version 1 (entschieden am 9. Dezember 2026).
- Vorerst gibt es keine weiteren Analysen auf dem Papier, zwei sind eingearbeitet. Die nächste lohnt sich mit Ergebnissen aus Simulation und Kampf-Probe. Der Prompt dafür steht in [review-prompt.md](review-prompt.md).

## 12. Offene Fragen

- Welche rund fünf Freischaltungen folgen auf die ersten drei (Abschnitt 7)?
- Name und Vergangenheit des Helden. Das Aussehen ist vorgegeben (Abschnitt 6).
- Einzelheiten zum Gleichgewicht von Licht und Dämonenfeuer (Abschnitt 6): Offen sind Anzeige, Schwelle und Dauer des Rauschs, die Zahl der Lichtkerne, die Wirkung von zu viel Licht und ob es schon in Version 1 kommt.
- Senken Geister den Rückhalt der Kirche? Entschieden wird das mit dem Ausbau der Kirche (Umsetzungsplan, Teil 4e, Punkt 2).
