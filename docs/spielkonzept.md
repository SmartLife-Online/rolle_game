# Hellbound – Spielkonzept

> **Status:** Stand Dezember 2026, mit den Ergebnissen von zwei Analysen durch andere LLMs und einer Recherche zu Technik und Assets (Abschnitt 9). Dieses Dokument hält fest, was das Spiel sein soll. Wie und in welcher Reihenfolge es entsteht, steht im [Umsetzungsplan](umsetzungsplan.md). Jeder Abschnitt trennt **Entschieden** von **Vorschlägen**, die noch bestätigt werden müssen. Die Story steht in [story.md](story.md). Das Projekt ist in der Findungsphase: Das Konzept entsteht Schritt für Schritt, auch tiefgreifende Änderungen sind möglich.

## Kurzbeschreibung

Hellbound ist ein Einzelspieler-Spiel aus zwei Teilen. Im Action-Teil steuert man den Helden direkt, in Einsätzen in der Hölle und an der Front der Menschenwelt. Im Strategie-Teil baut man die eigene Basis aus und weist die Truppen, die aus dem gehaltenen Gebiet nachrücken, den Verteidigungslinien zu.

Jede Spielwelt ist ein Durchgang: Die Dämonen werden immer stärker, und das Ziel ist, die Menschheit so lange wie möglich am Leben zu halten. Den Dämonenfürsten zu besiegen ist möglich, aber nahezu unschaffbar. Nach jedem Durchgang erwacht der Held in einer neuen, sehr ähnlichen Parallelwelt. Eine Account-Stufe sorgt dafür, dass er dort stärker beginnt.

## 1. Rahmen

**Entschieden**
- Entwicklung allein mit KI-Unterstützung.
- Bis Schritt 3 des Umsetzungsplans urteilt nur der Inhaber, ohne Rückmeldung anderer Spieler (entschieden am 7. Dezember 2026). Auch die erste spielbare Schleife in Schritt 3 beurteilt der Inhaber allein, ohne Testspieler (entschieden am 8. Dezember 2026, Ticket T19).
- Bilder entstehen mit Higgsfield: die Bilder der Einheiten im Strategie-Teil, Vorlagen für Gegenstände und Umgebungen, Hintergrundbilder und Standbilder, später vielleicht auch Videos im Spiel. Auch die Charakterblätter für die 3D-Figuren, also Held und Gegner, entstehen mit Higgsfield und gehen von dort ins 3D-Werkzeug (Abschnitt 9). Entschieden am 8. Dezember 2026 bei der Abnahme von Teil 2a. Am 7. Dezember 2026 war vorläufig entschieden, dass sie direkt im 3D-Werkzeug entstehen. Zugang über die Higgsfield-API mit Guthaben nach Verbrauch statt über ein Abo, seit 7. Dezember 2026. Das Skript `werkzeuge/bild.py` erzeugt die Bilder und trägt sie in `assets/QUELLEN.md` ein (README).
- Das Spiel ist zunächst nur für den eigenen Gebrauch und für Freunde gedacht. Kosten und Datenschutz der KI-Dienste werden erst geklärt, wenn eine Veröffentlichung ansteht.
- Zuerst spielt jeder in seiner eigenen Welt, weil das schneller zu entwickeln ist. Eine gemeinsame Welt ist eine Option für eine spätere Version.
- Konzept und Code des Spiels stehen öffentlich in diesem Repo, damit andere LLMs beides lesen können. Assets wie Bilder, Grafiken, Videos, Audio und 3D-Modelle kommen nie ins Git. Sie werden dafür zu groß, und ein öffentliches Repo wäre bereits eine Veröffentlichung: Viele Lizenzen erlauben zwar, Modelle oder Animationen im Spiel zu nutzen, aber nicht, die Dateien weiterzugeben. Die Assets liegen nur im Projektordner auf dem PC und in dessen Datensicherung.

**Vorschläge**
- „Hellbound“ bleibt vorerst Arbeitstitel. Der Name ist bereits vergeben (unter anderem ein Shooter von 2020 und eine Serie), „The Revenant“ ist ein bekannter Film. Vor einer Veröffentlichung prüfen.

## 2. Umfang von Version 1

**Entschieden**
- Ein Held und ein Dämonenfürst, dessen Reich drei Höllentiefen hat.
- Drei bis vier Gegnertypen mit Varianten. Elitegegner sind in der Regel größere, umgefärbte Fassungen bestehender Gegner. Ausnahme ist der Glutwächter in der Hölle mit eigenem Modell (Ticket T79).
- Die erste Welt hat drei Frontabschnitte mit je zwei Linien. Spätere Welten werden vor allem über zusätzliche Linien länger (Abschnitt 7).
- Rund acht Freischaltungen für die Account-Stufe, umgesetzt als Regel- und Zahlenänderungen statt als neue Modelle.
- Körperveränderungen des Helden als Shader- und Leuchteffekte.
- Der Heldenausbau: Stufen, Attribute, Talente und Ausrüstung (Abschnitt 6, entschieden am 9. Dezember 2026).
- Der Prolog als spielbare Nachhut-Schlacht mit Standbildern, gespielt nur in der ersten Welt.
- Die Story-Phasen I bis V, also bis zum Namen „The Revenant“.
- Das Lauschen am Thron in einfacher Form, mit vorab geschriebenen Texten. Es bleibt, weil der Spieler darüber den Namen „The Revenant“ mithört, den Höhepunkt der Phasen I bis V.
- Version 1 nutzt kein LLM zur Laufzeit und braucht deshalb keinen API-Schlüssel (Abschnitt 8).
- Version 1 entsteht über eine erste spielbare Schleife. Danach kommen die Inhalte einzeln dazu (Abschnitt 11).
- Zurückgestellt bis nach Version 1: gemeinsame Welten, Pakte mit Dämonenfürsten, weitere Fürsten, ein LLM zur Laufzeit, JEV im Spiel und Welten über sechs Stunden.

**Vorschläge**
- Ebenfalls erst nach Version 1:
  - das Tor des Throns, das sich in beide Richtungen öffnet (Abschnitt 6);
  - ~~Beute, die am Todesort liegen bleibt;~~ entschieden am 18. Dezember 2026 für die Hölle, die jetzt je Welt bestehen bleibt (Abschnitt 4);
  - die Kirche als offener Gegner, frühestens mit Story-Phase VII.

  Das Tor verstärkt Abwärtsspiralen. Die Kirche braucht den Helden und geht laut Story nur indirekt gegen ihn vor.
- In Version 1 hat jede Welt eine feste Story statt zufälliger Varianten (Abschnitt 12).

## 3. Spielaufbau

**Entschieden**
- Das Spiel hat zwei Teile:
  - **Action:** Der Held wird direkt gesteuert.
  - **Strategie:** Truppen aus gewonnenen Siedlungen aufstellen, über die Karte der Front führen und Befestigungen bauen (geändert am 11. Dezember 2026, Abschnitt 5). Die Schlachten laufen automatisch ab.
- Der Spieler befehligt nur seine eigenen Truppen. Die übrigen Frontabschnitte hält die Kirche, gesteuert von einer KI (Abschnitt 8).
- Der Held kämpft auch in der Menschenwelt, wenn eine Linie bricht.

**Vorschläge**
- Beide Teile sind über die Spielzeit (Abschnitt 7) und die Währungen (Abschnitt 10) verbunden. Während der Held im Einsatz ist ~~oder sich regeneriert~~, geht der Krieg an der Front weiter. Eine Regeneration gibt es seit dem 18. Dezember 2026 nicht mehr (Abschnitt 6).
- Die Front liefert Anlässe für Einsätze. Sammelt sich zum Beispiel eine Dämonenarmee vor einem Frontabschnitt, zerstört der Held in der Hölle ihren Nachschub.
- Daraus ergibt sich die zentrale Entscheidung des Spiels: selbst eine Linie verteidigen oder in der Hölle die nächste Welle schwächen. Je nach Lage muss beides die richtige Wahl sein können.
- Eine Einsatzvorschau zeigt, was ein Einsatz an der Front voraussichtlich bewirkt. Kampfberichte nennen die Ursachen eines Ausgangs, etwa zu wenige Truppen, ein Portal im Rücken oder einen Abzug der Kirche. Die Ursachen stammen aus den Spieldaten.
- Der Strategie-Teil bleibt bewusst einfach: Karte, Menüs, Zahlen und Kampfberichte. Einheiten brauchen dann nur Bilder, keine 3D-Modelle. Trotzdem braucht er echte Entscheidungen:
  - Einheiten als Konter gegen bestimmte Gegner (entschieden am 11. Dezember 2026, Abschnitt 5);
  - Zuweisungen mit Risiko;
  - die Verwendung von Erz für die Front und Energie für den Helden, sofort oder später (Abschnitt 10);
  - Bitten an die Kirche, die Rückhalt kosten (Abschnitt 10).
- Drei bis fünf benannte Hellbound-Kameraden kämpfen als besondere Einheiten an der Front und können endgültig sterben: Der Held kehrt zurück, sie nicht. Sie gehörten nicht zur Nachhut, die im Prolog fällt.

## 4. Einsätze des Helden

**Entschieden**
- Einsätze in der Hölle mit den Aufgaben aus der Story: Infrastruktur zerstören, Nachschub stören, Dämonen ausschalten, Artefakte bergen, Energie gewinnen.
- Verteidigungseinsätze in der Menschenwelt, wenn eine Linie bricht.
- Portale der Dämonen schließen (Abschnitt 5).
- Auch ein Verteidigungseinsatz bringt dem Helden Energie, aber weniger als ein Einsatz in der Hölle (entschieden am 10. Dezember 2026, Ticket T45). Höhe und Einzelheiten stehen unter den Vorschlägen.
- Der Prolog wird nur in der ersten Welt gespielt.
- Verteidigungseinsätze entstehen nur aus Durchbrüchen. Durchbrüche sind die zentrale Mechanik der Front: Bei einem Sturm und mit kleiner Wahrscheinlichkeit an jedem Tag bricht eine Linie an einer Stelle. Der Durchbruch bleibt einige Tage offen, im Modell fünf, und kostet die Linie täglich zusätzlich. Danach endet er von selbst. Vorzeitig schließt ihn nur ein erfolgreicher Verteidigungseinsatz des Helden. Erst dadurch ist Verteidigen je nach Lage die richtige Wahl (entschieden am 7. Dezember 2026, [Ergebnisse des Zahlenmodells](ergebnisse-zahlenmodell.md)). Die Balance hängt daran, wie schwer Verteidigungseinsätze im Spiel wirklich sind. Schritt 3 zeichnet deshalb ihre echten Erfolgsquoten auf.
- In der Hölle liegen gefallene Soldaten der Menschen in Ketten, und die Dämonen saugen ihre Lebensenergie ab. Der Held kann sie befreien. Sie kehren in die Menschenwelt zurück und kämpfen dort an der Front. Befreite ergänzen den Nachschub aus dem gehaltenen Gebiet, sie ersetzen ihn nicht (Abschnitt 10). Wer an der Front viel verliert, findet unten mehr Gefangene. Das kann als bremsende Regel wirken (Abschnitt 5). Entschieden am 7. Dezember 2026. Das Zahlenmodell trägt die Regel: Alle Zielwerte gelten weiter, die Dauer der ersten Welt aber nur knapp. Der Vorsprung der gemischten Strategie wächst leicht, und als bremsende Regel wirkt sie schwach ([Ergebnisse](ergebnisse-zahlenmodell.md), 8. Dezember 2026). Befreit wird nebenbei bei jedem erfolgreichen Einsatz in der Hölle, eine eigene Einsatzart gibt es nicht (entschieden am 8. Dezember 2026). Geändert am 11. Dezember 2026: Gefangene liegen als Fund in manchen Räumen, wie das Erz, und zählen nach der Rückkehr als gewonnene Menschen (Abschnitt 10). Für spätere Versionen denkbar: Der Held sammelt Informationen über die Hölle und sucht damit gezielter nach Zielen. Ins Spiel kommt die Befreiung frühestens in Schritt 4. Geändert am 11. Dezember 2026: Die Dämonen nehmen lebende Menschen gefangen und halten sie in der Hölle, um sie auszusaugen. Die Gefangenen altern und sterben dabei nicht und liefern den Dämonen ständig Energie, mit der sie Portale öffnen und offen halten. Verschleppt werden Menschen, die beim Fall einer Linie nicht evakuiert sind, Menschen hinter einem offenen Durchbruch und ein Teil der Truppen, die beim Fall einer Linie verloren gehen.
- Sehr selten findet der Held einen Hellbound der Nachhut in Ketten. Befreit kämpft er als besondere Elite-Einheit, als Offizier, an der Front (entschieden am 7. Dezember 2026). Geändert am 11. Dezember 2026: Er kämpft als Geist, als benannter Held der Nachhut (Abschnitt 10). Geändert am selben Tag: Geister sind Hellbound, die in der Hölle gefallen sind. Die Nachhut aus dem Prolog bleibt tot (Abschnitt 7). Die benannten Geister heißen vorerst Legenden.
- Einsätze bestehen vor allem daraus, sich zu einem Ziel durchzukämpfen, etwa zu einem Portal, einem Artefakt oder einem Anführer (entschieden am 7. Dezember 2026, nach der Kampf-Probe). Die Kampf-Probe mit ihren Wellen prüft dafür nur die Grundlage: Angriffe, Ausweichen und Ankündigungen.
- Vorbild für das Kampfsystem sind die Diablo-Spiele, als Ideengeber und nicht als Kopie. Übernommen werden Grundsätze, keine Inhalte. Normale Gegner schlagen oft und schwach zu. Ihre Hiebe zeigen sich nur am Ausholen. Marken am Boden gibt es nur für große Angriffe, denen der Held ausweicht. Der Held hat die größere Reichweite als die Hiebe der Gegner (entschieden am 9. Dezember 2026, Ticket T30).
- Die Räume einer Höllentiefe bilden keine gerade Kette: Jeder Raum hat mehr als einen Ausgang, der Held läuft frei in verschiedene Richtungen, und je nach Weg findet er andere Gegner und andere Belohnungen (entschieden am 9. Dezember 2026, Ticket T24).
- Eine Höllentiefe hat kein Ende: Die Räume gehen endlos weiter und werden immer schwerer, bis der Held zurückkehrt oder zwangsläufig fällt (entschieden am 9. Dezember 2026, Ticket T24). Geändert am 18. Dezember 2026: Die Hölle ist begrenzt. Zu Fall bringen den Helden Stockwerke, die deutlich schwerer werden, und der Fokus der Dämonen, der wächst, je länger er an einem Tag in der Hölle ist (unten).
- Bei der Rückkehr nimmt der Held die ganze Beute mit. Eine frühe Rückkehr bringt keinen zusätzlichen Einsatz: Jeder Einsatz kostet seine Spieltage, gleich wie viele Räume er hatte (entschieden am 9. Dezember 2026, Ticket T24).
- Die Rückkehr aus der Hölle ist ein Ritual: Der Held hält einen Punkt gegen Wellen, umso länger, je mehr Beute er trägt. Der Tod ist der Notrückruf, einen eigenen Rückruf gibt es nicht (bestätigt am 9. Dezember 2026, Ticket T24).
- Was in einem Raum der Hölle wartet, sieht der Held nicht vorher: weder Gegner noch Beute noch Funde. Er erfährt es erst im Raum. Das ersetzt den Vorschlag, Risiko und Nutzen vor jedem Raum zu zeigen (entschieden am 10. Dezember 2026, Ticket T46). Geändert am 18. Dezember 2026: Die Räume hinter den Ausgängen zeigen ihre Funde und grob die Stärke ihrer Gegner, nicht deren Mischung. Weiter entfernte Räume mit wichtigen Funden, etwa einer Legende, guter Ausrüstung oder vielen Gefangenen, zeigt die Aufklärung. Sie kommt aus der Höllensicht des Helden (Abschnitt 6) und aus Hinweisen der Befreiten. Einzelheiten stehen im [Plan für Teil 4c](plan-teil-4c.md).
- Die Gegner eines Raums der Hölle sind zweigeteilt: Die einen stehen im Raum, wenn der Held ihn betritt. Dazu kommt Verstärkung im Kampf, umso mehr, je länger der Held schon in der Hölle ist: Die Hölle wird auf ihn aufmerksam (entschieden am 10. Dezember 2026, Ticket T48).
- Neben den Nahkämpfern gibt es Fernkampfgegner. Der erste ist der Hexer: Er hält wenig aus, hält Abstand zum Helden und wirkt aus der Ferne einen Zauber, der eine Wirkzeit braucht. Jeder Treffer bricht den Zauber ab, dann beginnt der Hexer von vorn. Einen anderen Fernangriff hat er nicht, aus der Nähe schlägt er nur schwach zu. Die anderen Gegner stehen zwischen ihm und dem Helden. Der Held muss ihn treffen oder töten, bevor der Zauber wirkt (entschieden am 10. Dezember 2026, Ticket T49).
- Der Zauber des Hexers trifft nur auf Sicht: Wände und Säulen zwischen Hexer und Held halten ihn auf (entschieden am 10. Dezember 2026, Ticket T49).
- Der Hexer beginnt den Zauber nur, wenn er den Helden sieht. Sieht er ihn nicht, sucht er einen Platz mit freier Sicht. Tritt der Held erst während der Wirkzeit in Deckung, endet der Zauber am Hindernis. Steht eine Säule im Weg, laufen alle Gegner um sie herum (entschieden am 10. Dezember 2026, Ticket T53).
- Der Imp beginnt seinen geraden Ansturm nur bei freier Bahn bis zum Helden und umläuft Deckung auf dieser Strecke vor dem Angriff (Ticket T73).
- In der Hölle tritt ein großer Feuerdämon mit eigenem Modell als Elitegegner auf (Ticket T79).
- Die Hölle bleibt je Welt bestehen (entschieden am 18. Dezember 2026). Sie wird nicht beim Start der Welt berechnet. Sie hat Stockwerke, breiter als tief, etwa 12 × 8 Räume. Der Held kämpft sich von Süden nach Norden durch, der Abstieg liegt am anderen Ende, und die Karte zeigt ihn. Er wägt ab, ob er schnell absteigt oder länger bleibt: Wer zu lange bleibt, bringt zu langsam Ressourcen und Gefangene nach oben, und die Front fällt. Wer zu schnell absteigt, lässt liegen, was der Front Vorteile bringt. Jeder Abstieg verlangt so eine kritische Entscheidung. Zurück nach oben führt kein Weg, und ein Abstieg zählt sofort, auch wenn der Held danach stirbt. Der Held steigt am Eingang seines Stockwerks ein oder an der Pforte, dem Raum, in dem ihm zuletzt die Rückkehr gelang. Die Pforte öffnet sich nur mit einer gelungenen Rückkehr. Ein Tod öffnet keine, sonst fände der Held beim Einstieg seine Beute direkt wieder. Die Pforte darf mitten in schweren Räumen liegen, mit dem Abstieg schließt sie sich. „Portal“ bleibt das Wort für die Portale der Dämonen. In Räume, in denen er schon war, darf der Held zurück, dort drohen Überraschungsangriffe. Geräumte Räume besetzt die Hölle nach einiger Zeit neu, damit er nicht zu schnell vorankommt. Sie bringen dann die gewöhnliche Beute, also Energie. Wie schwer ein Raum ist, hängt nicht an seiner Lage, sondern ist zufällig. Jedes Stockwerk ist deutlich schwerer als das darüber: Mit derselben Stärke schafft der Held dort deutlich weniger Räume. Je länger der Held an einem Tag in der Hölle ist, gemessen an der Zeit im Einsatz, desto mehr Dämonen kommen zu denen eines Raums durch Portale dazu: Die Dämonen bemerken ihn und richten ihren Fokus auf das Gebiet. Mit dem neuen Tag beginnt der Fokus bei null, ebenso mit jedem Abstieg. Ein Minimum, das mit jedem Tag im Stockwerk steigt, bleibt als Hebel in Reserve. Die Front rechnet nur mit Tageswechseln, die Zeit im Einsatz zählt für sie nicht, und ihre Uhr macht die Hölle nicht schwerer. Stirbt der Held, bleibt der Teil der Beute, den der Tod kostet, im Raum seines Todes liegen. Holt er ihn zurück, zählt er erst mit einer gelungenen Rückkehr. Stirbt der Held, bevor er ihn aufgehoben hat, ist er verloren. Dass die Räume irgendwann zu schwer werden, ist gewollt: In der ersten Welt kommt der Held nicht weit, mit jeder neuen Welt kommt er weiter. Die freie Wahl der Tiefe entfällt dafür. Damit die Räume nicht überfüllen, bekommen die Gegner Stufen, zuerst nur stärker, größer und wahlweise anders gefärbt, später kommen neue Arten dazu. Kommen Gefangene, Offizier oder Legende nach einem Tod nicht an, liegen sie wieder in Ketten in ihrem Raum, neu bewacht. Werte und Balance folgen deutlich später ([Plan für Teil 4c](plan-teil-4c.md)).
- Der Fürst wartet in der letzten Tiefe, die sonst Räume hat wie alle anderen. Die Hölle hat also ein Ende (entschieden am 18. Dezember 2026). Das fertige Spiel hat deutlich mehr als drei Tiefen, und den Fürsten zu erreichen ist fast unmöglich. Den Wächter am Abstieg muss der Held besiegen, durchlaufen lässt er sich nicht. In jedem Stockwerk lassen sich Siegel zerstören, so der Arbeitsname. Jedes schwächt den Fürsten im Endkampf und bremst schon vorher das Budget, aus dem er neue Portale öffnet (Abschnitt 5). Auch die übrigen Taten schwächen den Fürsten, statt als Mindestzahl den Weg zu ihm zu sperren. So ist ein Durchrushen möglich, aber nur für einen sehr guten Spieler, der den Fürsten auch als deutlich schwächerer Held besiegt. Dazu öffnet sich ein Tor auch, wenn der Held eine Weile im Raum überlebt. Der Raum bleibt dann besetzt und bringt keine Beute ([Plan für Teil 4c](plan-teil-4c.md)).
- Die Ziele der Front liegen im Stockwerk des Helden: die Anker offener Portale und die Lager des Nachschubs der Dämonen (entschieden am 18. Dezember 2026). Zerstört der Held einen Anker, schließt sich sein Portal, ein zerstörtes Lager schwächt den Aufmarsch seines Abschnitts. In der Hölle gibt es nur noch eine Art Einsatz, der Held wählt sein Ziel auf der Karte. Alle Aufgaben aus der Story liegen so im Stockwerk. Anker ziehen beim Abstieg nicht mit: Wer zu früh absteigt, lässt offene Portale zurück und hat dadurch Nachteile in der Oberwelt. Das lässt sich lange nicht rückgängig machen, erst ein starkes Heer kann ein solches Portal von der Menschenwelt aus zerstören (Abschnitt 5). Ein Lager besteht nur, solange sein Aufmarsch besteht (entschieden am 18. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md), Paket 10).
- Die Höllentiefen kosten nichts extra, also keinen Eintritt und keine zusätzlichen Tage. Ein Einsatz in der Hölle kostet in jeder Tiefe einen Spieltag (entschieden am 18. Dezember 2026). Die Tiefe regelt sich über den Ertrag: Wer zu lange in einem Stockwerk bleibt, holt zu wenig heraus. Wer zu früh absteigt, schafft gegen zu starke Gegner zu wenige Räume und holt weniger heraus, als wenn er geblieben wäre. Die Stärke des Helden soll stark steigen, damit er auch mehr Einfluss auf die Welt der Menschen bekommen kann. Wie viel stärker jedes Stockwerk ist und wie viel mehr es bringt, klärt die Balance ([Plan für Teil 4c](plan-teil-4c.md)). Ergänzt am selben Tag: Tief unten geht der Held seltener hinunter. Auf einen Einsatz in Tiefe 2 folgt ein Ruhetag, ab Tiefe 3 folgen zwei, auch nach einem Tod. An Ruhetagen verteidigt der Held, oder der Tag endet.
- Gegner, Energie und Gegenstände der Hölle wachsen mit demselben Faktor je Stockwerk. Was der Front hilft, wächst nur leicht je Stockwerk: Erz, Gefangene und Verstärkung wie Offiziere und Legenden. Funde gibt es je Stockwerk nur einmal: Wer zu lange bleibt, befreit keine neuen Gefangenen und findet keine neuen Legenden, und der Oberwelt fehlt Verstärkung. Ein durchschnittlicher Spieler ist nach etwa der Hälfte eines Stockwerks bereit für das nächste. Wer schwächer spielt, räumt mehr, wer gut spielt, steigt früher ab (entschieden am 18. Dezember 2026, [Plan für Teil 4c](plan-teil-4c.md)). Ebenso entschieden: Die Verstärkung der Dämonen aus ihrem Fokus wächst wie die Räume. Jede Tat hat eine feste Wirkung, etwa ein geschlossenes Portal oder ein Siegel. Ein stärkerer Held gewinnt Einfluss, weil er mehr und schwerere Taten am Tag schafft. Was neu in Ketten kommt, landet unter dem Helden: Verschleppte im nächsten Stockwerk, neue Offiziere und Legenden in einem der beiden nächsten.

**Vorschläge**
- Der Glutwächter ersetzt pro Raum höchstens ein Paar Brecher. Er kämpft am Boden mit Hieb und Bodenschlag. Die Schwingen dienen der Erkennbarkeit. Raumstärke und Beute bleiben gleich.
- Einsätze in der Hölle bestehen in Version 1 aus Räumen aus Bausteinen. Nach jedem Raum entscheidet man: weitergehen oder zurückkehren.
- ~~Schilder und Karte zeigen von den Räumen nur die Lage und welche geräumt sind. Denkbar für später: Der Held deckt den Inhalt eines Raums auf, etwa mit gesammelten Informationen über die Hölle.~~ Ersetzt am 18. Dezember 2026 durch die Sicht auf die Nachbarräume und die Aufklärung (oben).
- Ein Stockwerk ist 12 Räume breit und 8 tief, jede Tiefe hat zwei Stockwerke. Der Eingang liegt mitten am Südrand, der Abstieg in einem zufälligen Raum am Nordrand, bewacht von einem Elitegegner. Offiziere und Legenden liegen bevorzugt abseits des direkten Wegs. Ein Tod schließt die Pforte nicht. Der Fokus ist die Aufmerksamkeit aus T48. Ein Siegel zu zerstören löst Alarm aus, mit dem Abstieg sind die Siegel des Stockwerks darüber verloren ([Plan für Teil 4c](plan-teil-4c.md), Platzhalter und offene Fragen).
- Ein Einsatz in der Hölle bringt so viel mehr Energie, wie Ruhetage folgen. Sonst brächte jeder Tag in Tiefe 2 weniger Energie als in Tiefe 1. Der Held kann ein Stockwerk zurückgehen, gegen einige Tage (Vorschlag des Inhabers vom 18. Dezember 2026). Einzelheiten stehen im [Plan für Teil 4c](plan-teil-4c.md), Fragen 1 und 2.
- Verstärkung in der Hölle, Startwerte: Die Aufmerksamkeit steigt je Minute im Einsatz um 1, auch in geräumten Räumen. Solange in einem Raum gekämpft wird, erscheint alle 15 Sekunden Verstärkung mit der Stärke der Aufmerksamkeit, aufgeteilt auf Imps, Brecher und Hexer. Sie kündigt sich am Boden an und bringt keine Beute. Wer einen Raum schneller räumt, sieht keine. Im Rückkehr-Ritual kommen nur dessen Wellen. Ob der Druck stimmt, zeigt das Spielen.
- Hexer, Startwerte: 20 Leben, Wirkzeit 2 Sekunden, 18 Schaden. Er zaubert zwischen 6 und 12 m Abstand, näher weicht er zurück, langsamer als der Held läuft. Der Hexer trägt eine glutrote Kapuze und eine gebrochene Krone. An seiner linken Hand wächst eine Feuerkugel. Eine schmale goldene Linie mit rotem Saum zeigt am Boden die Wirkzeit. Am Ende trifft der Feuerstrahl ohne Flugzeit. Deckung oder Ausweichen in diesem Augenblick schützt. Der Zauber kommt zu den Angriffen der anderen Gegner dazu. In der Hölle zählt ein Hexer als Stärke 2, je Hexer hat ein Raum mindestens zwei Imps, die vorderste Reihe hat keinen. Im Rückkehr-Ritual und in der Verteidigung bringt jede dritte Welle einen. Ob der Druck stimmt, zeigt das Spielen.
- Alle Einsatzarten nutzen dasselbe Kampfsystem, aber jede bekommt einen eigenen Regelkniff:
  - Portal schließen: ~~Von außen lässt sich ein Portal nicht schließen.~~ ~~Der Held geht hindurch, der Anker steht im letzten Raum der Kette, und ein Zeitlimit läuft über die ganze Kette.~~ Geändert am 18. Dezember 2026: Der Anker liegt in einem Raum im Stockwerk des Helden, ihn zu zerstören löst Alarm aus (oben). Spät kann auch ein Angriff des Heeres ein Portal von der Menschenwelt aus zerstören (Abschnitt 5).
  - Infrastruktur zerstören: eine Alarmstufe, die Wellen auslöst.
  - Verteidigung: einen Punkt halten.
  - Einen mächtigen Dämon ausschalten: ein starker Gegner mit erkennbaren Angriffsmustern.
  - Energie gewinnen: Mehr Beute verlängert das Rückkehr-Ritual.
- Energie aus der Verteidigung: Sie wächst mit der gehaltenen Zeit, ein ganz gehaltener Durchbruch bringt 2 Energie. Bei einem erfolgreichen Energieeinsatz in Tiefe 1 erhält der Held im Zahlenmodell im Mittel 3,2 Energie aus 8 Beute. Die 2 Energie für die Verteidigung entsprechen 62,5 % davon. Erz und Gegenstände bringt nur die Hölle. Stirbt der Held, verliert er von der Energie den Anteil wie von der Beute der Hölle (Abschnitt 6). Das Zahlenmodell trägt den Wert: Kein Zielwert kippt, die drei schon verfehlten liegen etwas weiter vom Ziel ([Ergebnisse](ergebnisse-zahlenmodell.md), 10. Dezember 2026).
- Ein einziger Spielmodus „Halten gegen Wellen“ trägt Prolog, Verteidigung, Rückkehr-Ritual und den Endkampf um den Thron.
- Die Zeit macht die Front stärker, die Tiefe die Einsätze. So wählt jeder Spieler seine Kampfschwierigkeit selbst. Geändert am 18. Dezember 2026: Auch die Hölle wird stärker, je tiefer der Held kommt und je länger er dort ist. Die Wahl bleibt über zufällig schwere Räume, die der Held vorher sieht, und darüber, wann er tiefer steigt.
- Bei Verteidigungseinsätzen kämpft der Held am Durchbruch. Verbündete stehen höchstens als gescriptete Figuren an festen Plätzen, ohne eigenes Kampfverhalten. So bleiben die Einheiten des Strategie-Teils Bilder (Abschnitt 3), und die Nachhut im Prolog ist trotzdem sichtbar.
- Der Prolog dient als Einführung:
  1. Standbilder erzählen, wie die Hellbound den Thron stehlen.
  2. Spielbar ist die Nachhut beim Dorf: eine Schlacht, die man nicht gewinnen, nur verlängern kann.
  3. Die Nachhut stirbt, der Held erwacht am Thron.
- Erreicht die Front die Basis, kämpft der Held um den Thron selbst. Dieser Endkampf spiegelt den Prolog und findet immer statt. ~~Regeneriert der Held gerade, erwacht er geschwächt.~~ Eine Regeneration gibt es seit dem 18. Dezember 2026 nicht mehr (Abschnitt 6).
- Der Kampf gegen den Fürsten entsteht aus vorhandenen Elitegegnern. Er wäre sonst der teuerste Einzelinhalt, und nur wenige Spieler sehen ihn.

## 5. Front, Portale und Ziel

**Entschieden**
- Ziel einer Welt ist, die Menschheit so lange wie möglich am Leben zu halten, also die Linien zu halten.
- Die Dämonen werden mit der Zeit stärker und greifen häufiger an. Die Menschheit wird dadurch schwächer.
- Die Dämonen kommen über Portale in die Menschenwelt. Portale lassen sich schließen, aber der Dämonenfürst öffnet neue, solange er lebt.
- Der vollständige Sieg ist der Sieg über den Dämonenfürsten. Danach verfallen die Dämonen ins Chaos. Dieser Sieg soll möglich, aber nahezu unschaffbar sein.
- „Nahezu unschaffbar“ ist eine Kurve über die Account-Stufe: Anfangs liegt die Siegchance praktisch bei null, auf der höchsten Stufe für starke Spieler bei etwa 10 %. Ergänzt am 18. Dezember 2026: Bis zum ersten Sieg verliert man mehrere Dutzend Welten (Abschnitt 7).
- Ein Erfolgsmaß erreicht jede Welt, auch eine verlorene: die Zahl der Geretteten, wie im Prolog (Abschnitt 10).
- Die Front wird eine Karte aus Orten und Wegen (entschieden am 11. Dezember 2026). Orte sind die Linien der Abschnitte, die Basis, die Portale und die Aufmarschräume der Dämonen. Jeder Weg hat eine Länge in Spieltagen, schnelle Einheiten brauchen dafür weniger Tage als langsame. Die Bewegung läuft Tag für Tag mit der Spielzeit (Abschnitt 7). Die erste Karte ist fest und bildet den bisherigen Aufbau ab, Abwandlungen per Seed folgen später. Der Held steht nicht auf der Karte, seine Einsätze kosten ihre Tage wie bisher. Einzelheiten und Startwerte stehen im [Plan für Teil 4d](plan-teil-4d.md).
- Eigene Einheiten und Dämonen haben Arten mit Rollen, die sich kontern. Fußvolk, Schnelle und Fernkampf bilden ein Dreieck: Fußvolk schlägt Schnelle, Schnelle schlagen Fernkampf, Fernkampf schlägt Fußvolk. Dazu kommen Flieger, Belagerung und Unterstützung. Der Inhaber hat nach dem Messpunkt in T58 härtere Konter nur im Rollendreieck entschieden. Dort gelten vor dem Teilen durch den Mittelwert die Faktoren 2 bei Vorteil, 0,5 bei Nachteil und 1 bei gleicher Rolle. Eine ausgewogene Truppe zählt weiterhin einfach.
- Eigene Arten: Soldaten, Bogenschützen, Reiter, Katapulte, Magier, Greifenreiter und Priester, die Verbündete heilen. Dämonen: Imps, Brecher und Hexer wie im Action-Teil, dazu ein fliegender Dämon, ein Belagerungsdämon und ein Beschwörer, der jeden Tag Dämonen dazu beschwört (entschieden am 11. Dezember 2026).
- Ein Verteidigungseinsatz schickt dem Helden die Mischung des Heers am Durchbruch. Eigene Einheiten und Befestigungen erscheinen im Einsatz nicht. Eine neue Dämonenart kommt zuerst an die Front, bis zu ihrer Figur ersetzt sie im Einsatz eine bekannte Art (entschieden am 11. Dezember 2026).
- Die Schlachten bleiben eine Tagesrechnung je Ort. Die Karte zeigt Einheiten als Bildmarken, ein Kampfbericht nennt Verluste und Ursachen, etwa „Reiter gegen Brecher unterlegen“ (entschieden am 11. Dezember 2026, Abschnitt 3).
- Befestigungen stehen an den Linien: Mauer, Turm und Geschützstellung. Jede hat eine Stufe, die Wirkung und Plätze bestimmt, und einen Zustand, den Belagerung senkt und Reparatur mit Erz hebt. Auf die Plätze eines Gebäudes dürfen nur bestimmte Arten, etwa auf Türme nur Fernkämpfer, und Reiter auf keines. Fällt eine Linie, sind ihre Befestigungen verloren. Sie ersetzen die Befestigung als Zahl samt ihrem Verfall. Ideengeber für Stufe und Zustand ist Supremacy 1914, übernommen werden Grundsätze, keine Inhalte (entschieden am 11. Dezember 2026).
- Einheiten ohne Platz auf einer Befestigung kämpfen nach der Haltung, die der Spieler je Ort wählt (11. Dezember 2026). Im Feld verteidigen sie täglich und erleiden Verschleiß. Das gilt auch ohne stehende Mauer. Hinter der Mauer kämpft die Reserve ohne Verschleiß nur an Durchbrüchen, bei deren Beginn sie schon bereitstand. Wer abzieht, ins Feld oder auf die Mauer wechselt, verliert die Teilnahme bis zum nächsten Durchbruch. Bei Zerstörung der Mauer endet sie für alle. Je 2 mit dem Rollenfaktor gewichtete Stärkepunkte senken den täglichen Zusatzverlust um einen Punkt, von 8 auf mindestens 0,5 (T58, Werte seit T71).
- Sicht: Vor allen Linien, auch denen der Kirche, zeigt die Karte Größe und Mischung eines Heers grob, genau erst nach Aufklärung. Hinter den Linien der Dämonen ist ohne Aufklärung nichts zu sehen (entschieden am 11. Dezember 2026).
- Die Truppen der Kirche bleiben vorerst eine Zahl ohne Art und zählen wie eine ausgewogen gemischte Truppe, also ohne Konter. Der Spieler kann eigene Einheiten in Abschnitte der Kirche schicken. Arten bekommt die Kirche mit dem Ausbau ihrer KI (entschieden am 11. Dezember 2026).
- Die Verteidigung der Kirche hält viel aus, deshalb dauern auch die ersten Welten einige Tage. Zum Angriff ist die Kirche deutlich zu schwach. Verteidiger haben einen starken Bonus, Angreifer sind deutlich im Nachteil (entschieden am 18. Dezember 2026).
- Ein Angriff in der Menschenwelt ist lange gar nicht möglich (entschieden am 18. Dezember 2026). Die Menschheit steht fast vor der Vernichtung und verteidigt nur, ihre Niederlage ist absehbar. Sinnvoll wird ein Angriff erst mit gut befestigten Linien und einem starken Heer. Dann kann er auch ein Portal zerstören, etwa eines, dessen Anker der Held in der Hölle zurückgelassen hat (Abschnitt 4). Der Held selbst greift in der Menschenwelt vorerst nicht an, dafür ist die Hölle da. Wann ein Abschnitt angreifen kann, steht als Vorschlag im [Plan für Teil 4c](plan-teil-4c.md), Frage 3.
- Normale Einheiten sind Menschen, die der Held in der Menschenwelt für sich gewinnt. Dörfer, Städte und besondere Orte stehen als Siedlungen auf der Karte. Gewonnene Dörfer und Städte liefern Soldaten, Bogenschützen und Versorgung, besondere Orte nur ihre Art. Das Gestüt liegt im Abschnitt des Spielers, Kloster, Magierschule und Greifenhorst liegen in Abschnitten der Kirche. Nur Katapulte baut eine Werkstatt der Basis (entschieden am 11. Dezember 2026).
- Die aktive Linie schützt alle verbliebenen Siedlungen ihres Abschnitts. Eigene Trupps dort und zusätzlich Gerettete bei erfolgreicher Verteidigung heben deren Gesinnung zum Helden. Ein Durchbruch senkt sie. Bei 50 gewinnt der Held die Siedlung. Sinkt die Gesinnung unter 50, sinkt nur der Ertrag. Der Besitz bleibt bis zum Fall der zugehörigen Linie. Der Gewinn kostet einmal je Kirchensiedlung und Welt Rückhalt (entschieden am 14. Dezember 2026).
- Gewinnt der Held den Endkampf um den Thron, steht die letzte Linie wieder und die Trupps bleiben dort. Die Mauer und die Siedlungen bleiben verloren, der Offizier kommt wieder in Ketten. Im eigenen Abschnitt endet damit die Produktion für diese Welt.
- Der Kern von Teil 4d trägt: Konter, Verlegen und befreite Gefangene wirken im Spiel, und das Zeitbudget hält. Mauer, Reserve, Erz und Offiziere beurteilt der Inhaber in der Abnahme nach dem Ausbau. Der Ausbau folgt wie geplant mit Siedlungen der Kirche und Gesinnung, Katapulten mit Geschützstellung, Magiern, Priestern, Greifenreitern mit Turm und Aufklärung, den drei neuen Dämonen und den Legenden (entschieden am 14. Dezember 2026, [Plan für Teil 4d](plan-teil-4d.md), Zwischenprüfung).

- Jeder Beschwörer ruft in allen Kämpfen fortlaufend Imps herbei, auch bei leerem Aufmarsch. Pro Tageskampf verstärken sie die Schnellen um 20 % des Drucks der Beschwörer und verschwinden am Tagesende. Ein Reitertrupp im Feld an der aktiven Linie unterbindet die Beschwörung. Aufmarsch, Sturmwahl und Mischung des Schubs bleiben davon unabhängig.
- Zunächst gibt es eine Legende mit fester Verteidigungsstärke ohne Platz, Haltung, Konter, Verschleiß oder Heilung. Sie hält einen Durchbruch an ihrem Ort zwei Tage auf. Neben ihr kann ein Offizier stehen, dessen Bonus nur Trupps verstärkt. Weitere Legenden werden nach einem Spieltest geprüft.
- Ist die Legende beim Öffnen vor Ort, verhindert sie an den ersten beiden Schadenstagen den Zusatzverlust und die Verschleppung durch den Durchbruch. Seine fünf Tage laufen weiter. Danach wirkt die bei Beginn bestimmte Reserve wie bisher. Spätere Ankunft hilft erst beim nächsten Durchbruch. Abzug, Schließung, Ablauf oder Linienfall beenden den Schutz. Ein Folgesturm ersetzt ihn und prüft die Anwesenheit neu ([Plan für Teil 4d, Frage 4](plan-teil-4d.md#offene-fragen)).

**Vorschläge**
- Drei Zielebenen: kurzfristig die Linien halten, mittelfristig Portale schließen, langfristig tief genug in die Hölle vordringen, um den Fürsten zu besiegen.
- Die Front besteht aus mehreren Verteidigungslinien hintereinander. Fällt eine, zieht sich die Menschheit hinter die nächste zurück und verliert dabei Gebiet und Versorgung.
- Jedes offene Portal speist die Angriffe auf einen Frontabschnitt.
- Neue Portale kosten den Fürsten ein begrenztes Budget, das langsam nachwächst. Wer schnell mehrere Portale schließt, öffnet ein Zeitfenster: Der Fürst ist geschwächt, die Front entlastet, und der Held findet Hinweise oder eine Schwachstelle. Geändert am 11. Dezember 2026: Das Budget wächst mit der Zahl der Gefangenen in der Hölle (Abschnitt 4). Wer Gefangene befreit, bremst neue Portale. Ergänzt am 18. Dezember 2026: Auch zerstörte Siegel in der Hölle bremsen es (Abschnitt 4).
- Ein Portal kann auch hinter den Linien entstehen, kündigt sich aber vorher an, etwa durch das Lauschen am Thron.
- Die Basis liegt hinter der letzten Linie. Fällt sie, ist die Welt verloren.
- Die Dämonen werden in Schüben stärker, mit Atempausen dazwischen.
- Ein bis zwei bremsende Regeln verhindern, dass eine Welt nach einem Rückschlag nur noch abwärts läuft. Kandidaten, die zur Story passen:
  - Eine kürzere Front hält besser.
  - Flüchtlinge aus gefallenen Gebieten werden zu Rekruten.
  - Ein Fürst, der zu deutlich führt, muss Kräfte gegen seine Rivalen in der Hölle abziehen.

  Welche davon wirken, zeigt das Zahlenmodell.
- Die Prognose (Abschnitt 7) ist das Lagebild der Menschen. Sie rechnet nur mit sichtbaren Kräften und zeigt eine Spanne, etwa „4 bis 8 Tage, ohne neue Portale“. Sie zeigt auch die Absichten der Kirche, etwa „zieht in zwei Tagen aus Abschnitt 3 ab“. Gerüchte stehen als eigene Einträge daneben und werden später aufgelöst, etwa als „war wahr“ oder „war veraltet“.
- Der Fürst kennt die Aufstellung der Menschen nur verzögert. Das erlaubt Finten und passt zur Story: Die Dämonen sind mächtig, aber nicht allwissend.
- „Nahezu unschaffbar“ entsteht über Zeitdruck statt über Lebenspunkte. ~~Der Sieg verlangt eine Mindestzahl an Taten, etwa geschlossene Portale, geborgene Artefakte und erreichte Tiefe. Ohne gutes Zeitmanagement reicht die Zeit dafür knapp nicht.~~ Bestätigt am 11. Dezember 2026: Ein vollständiger Sieg soll extrem schwer bleiben, auch mit Teil 4d. Geändert am 18. Dezember 2026: Taten und Siegel schwächen den Fürsten, statt als Mindestzahl den Weg zu ihm zu sperren (Abschnitt 4). „Nahezu unschaffbar“ entsteht damit über seine Stärke und über die Tage, die das Schwächen kostet.
- Der Abschlussbericht jeder Welt nennt die drei größten Ursachen der Niederlage. Davon lebt ein Spiel, das man fast immer verliert.
- Das Zahlenmodell prüft die Zielwerte mit drei Spielerprofilen (schwach, mittel und stark): Überlebensdauer und Siegchance je Account-Stufe, Tode je Welt und eine Aufholquote. Die Werte stehen im [Umsetzungsplan](umsetzungsplan.md).

## 6. Held, Thron und Tod

**Entschieden**
- Der Thron steht in der eigenen Basis des Helden in der Menschenwelt.
- Der Thron ist der Zugang der Hellbound zur Hölle. Nur der Held, der an ihn gebunden ist, kann hindurch.
- Für Menschen ist der Weg durch ein Dämonenportal fast immer tödlich. Vor dem Thronraub haben die Hellbound dafür viele Leben geopfert. Heute geht nur der Held hindurch, weil er nach dem Tod zurückkehrt. Deshalb kämpft er allein in der Hölle, und seine Truppen bleiben an der Front.
- Stirbt der Held, kehrt er am Thron zurück. Das kostet ihn ~~eigene Energie, Zeit zur Regeneration, in der der Krieg ohne ihn weitergeht, und~~ einen Teil der Beute, die er bei sich trägt. Was der Menschheit schon zugutekommt, wird dafür nicht verbraucht: Das Erz in der Basis bleibt, verloren geht ein Teil des Transports (Begriffe in Abschnitt 10). Ohne diesen Verlust wäre der Tod der bequemste Heimweg. Geändert am 18. Dezember 2026: Eigene Energie und Zeit zur Regeneration kostet ein Tod nicht mehr. Der verlorene Teil der Beute bleibt im Raum des Todes liegen, und der Held kann ihn zurückholen. Danach gelten die Ruhetage wie nach jedem Einsatz (Abschnitt 4).
- Die Kosten des Todes richten sich nach einer Zielzahl: Die erste Welt soll vier bis sechs Tode tragen, ohne zu kippen. Seit dem 18. Dezember 2026 kostet ein Tod nur noch, was der Held trägt. Eine Welt trägt damit deutlich mehr Tode, wie es zu einem Soulslike passt.
- Eingebaute Verbesserungen gehen nie verloren.
- Jeder Tod bringt ein belauschtes Gespräch über diesen Tod.
- Aussehen des Helden: ein Mann um 40, breitschultrig und muskulös, mit kahl geschorenem Kopf, kurzem Vollbart und einer Brandnarbe über einer Gesichtshälfte (vorgegeben vom Inhaber am 8. Dezember 2026), auf dem Charakterblatt die linke. Das Charakterblatt zeigt ihn in enger dunkler Unterkleidung, ohne Rüstung und ohne Waffe. Waffen sind eigene Modelle (Abschnitt 9).
- Der Inhaber hat das Modell mit der Montur der Nachhut für die Einsätze gewählt. Das rote Tuch und die drei Marken am Gürtel erinnern an die Gefallenen, der Glutkern auf der Brust zeigt die Bindung an den Thron. Die Montur bleibt beim Wechsel angelegter Gegenstände gleich.
- Der Held wird auf drei Wegen stärker, und der Spieler formt ihn dabei nach eigener Wahl (entschieden am 9. Dezember 2026). Vorbild sind klassische Rollenspiele, übernommen werden Grundsätze, keine Inhalte (Abschnitt 4).
  - **Stufen und Werte:** Mit der Energie, die er sammelt, steigt der Held auf. Jede Stufe bringt Punkte, die der Spieler auf Werte verteilt: mehr aushalten, mehr zaubern, mehr Schaden.
  - **Talente:** Der Spieler wählt Talente und passt den Helden damit an seine Spielweise an.
  - **Ausrüstung:** In der Hölle findet der Held Gegenstände, die er anlegt.
- Jedes Attribut wirkt im Kampf und in der Hölle (entschieden am 18. Dezember 2026): Stärke hebt den Schaden der Schläge und verkürzt das Rückkehr-Ritual, Zähigkeit hebt das Leben und die Heilung nach jedem Raum und jeder Welle, Macht hebt Glut und Zauber und die Höllensicht. Die Höllensicht wächst nicht linear und sinkt mit der Höllentiefe des Einsatzes. Die Talente sind Beispiele und werden später deutlich ausgebaut. Einzelheiten stehen im [Plan für Teil 4c](plan-teil-4c.md).

**Vorschläge**
- Einzelheiten zum Heldenausbau, mit Startwerten im [Umsetzungsplan](umsetzungsplan.md), Teil 4a:
  - Der Held steigt am Thron auf und bezahlt jede Stufe mit eigener Energie (Abschnitt 10). Stufen ersetzen die bisherigen Verbesserungen.
  - Drei Werte: Stärke für den Schaden der Schläge, Zähigkeit für das Leben und Macht für die Zauber. Seit dem 18. Dezember 2026 hat jeder eine zweite Wirkung (oben).
  - Zauber kosten Glut, einen Vorrat, der sich im Kampf wieder füllt. Der dämonische Stoß ist der erste Zauber.
  - Drei Zweige von Talenten: Klinge für den Nahkampf, Bollwerk für das Aushalten und Höllenmacht für die Zauber. Die meisten Talente ändern Werte, das letzte eines Zweigs schaltet eine neue Fähigkeit frei. Eine Welt reicht nicht für alle Talente, damit die Wahl zählt.
  - Vier Plätze für Ausrüstung: Waffe, Rüstung, Helm und Amulett. Gegenstände haben eine Seltenheit und Boni auf die Werte. Tiefer in der Hölle liegen bessere.
  - Stufen, Talente und angelegte Ausrüstung sind eingebaute Verbesserungen und bleiben beim Tod. Gefundene Gegenstände zählen bis zur Rückkehr als getragene Beute.
  - Stufen, Talente und Ausrüstung gelten für eine Welt. In der nächsten baut der Spieler den Helden neu auf, die Account-Stufe ~~gibt ihm Startstufen~~ macht ihn zu Beginn nur wenig stärker und lässt ihn vor allem mehr Energie sammeln (Abschnitt 7, geändert am 18. Dezember 2026).
  - Die dämonischen Verbesserungen an Körperstellen (unten) können später Talente des Zweigs Höllenmacht werden statt eines eigenen Systems.
- ~~Die Regeneration hat eine Obergrenze. Mit eigener Energie lässt sie sich verkürzen. Bei jedem Tod wägt man dann ab, was gerade wichtiger ist, Zeit oder Stärke.~~ Entfällt seit dem 18. Dezember 2026: Ein Tod kostet keine Zeit zur Regeneration mehr (oben).
- Der Dämon, der den Helden getötet hat, wird zum Ziel. Besiegt ihn der Held nach der Rückkehr, zählt das für die Story (Abschnitt 7). Mittelerde: Mordors Schatten zeigt, wie stark Gegner wirken, die sich erinnern. Das dortige System ist patentiert, vor einer Veröffentlichung prüfen.
- Der Thron kann den Helden an verschiedene Orte der Hölle schicken. ~~Je tiefer das Ziel, desto mehr eigene Energie kostet der Übergang.~~ Geändert am 18. Dezember 2026: Der Held steigt am Eingang seines Stockwerks oder an der Pforte ein, und die Tiefe kostet nichts extra (Abschnitt 4).
- Die Bindung an den Thron schützt den Helden beim Durchgang durch ein Dämonenportal. Deshalb überlebt er, was für andere Menschen fast immer tödlich ist.
- Der Held ist eine feste Figur mit Name, Charakter und Vergangenheit. Sprachaufnahmen sind nicht geplant. Das Aussehen ist entschieden (oben), der Name entsteht noch. Abwechslung entsteht über Körperveränderungen und Entscheidungen.
- An Körperstellen wie Arm, Augen, Haut oder Stimme wählt der Held zwischen zwei bis drei dämonischen Verbesserungen oder bleibt menschlich. Dämonische Verbesserungen machen stärker und senken den Rückhalt der Kirche, menschlich zu bleiben bringt einen kleinen Vorteil bei ihr (Abschnitt 10). So ist der Preis der Macht eine Wahl und keine Steuer, ohne sichtbare Moralpunkte.
- Lauschen am Thron: Gelauscht wird bei jedem Durchgang durch den Thron, also auf dem Weg in die Hölle und bei jeder Rückkehr, auch nach einem Tod. So wird das Lauschen kein Pflichtklick. Die Gespräche reagieren auf die Taten des Spielers und verraten echte Pläne des Fürsten. Sobald der Fürst vom Lauscher weiß, kann er ihn gezielt täuschen. Was wahr und was Täuschung ist, legt das Spiel fest, nicht der Text (Abschnitt 8).
- Nach Version 1: Pakte mit Dämonenfürsten bringen starke Vorteile mit Bedingungen und verschieben das Machtgefüge der Hölle.
- Nach Version 1: Das Tor des Throns öffnet sich in beide Richtungen. Je öfter der Held hindurchgeht, desto leichter finden die Dämonen den Weg in seine Basis.

## 7. Spielwelten, Account und Zeit

**Entschieden**
- Jede Spielwelt ist ein eigener Durchgang. Mit jedem Versuch erwacht der Held in einer neuen Welt. Die Welten sind sehr ähnliche Parallelwelten, jede mit Menschenwelt und Hölle. Zeitreisen gibt es in der Story nicht.
- Jede Welt erzählt eine ähnliche Story, leicht verändert. Mit späteren Inhalten wird die Story tiefer, und es kommen mehr Bausteine hinzu, aus denen zufällige Varianten entstehen.
- Eine Account-Stufe steigt über alle Welten hinweg und lässt jede neue Welt stärker beginnen. In Version 1 bleibt zwischen den Welten nur die Account-Stufe erhalten. Ergänzt am 18. Dezember 2026: Die Account-Stufe macht den Helden zu Beginn einer Welt nur wenig stärker, etwa mit etwas Startenergie. Vor allem sammelt er je Stufe einen Anteil mehr Energie. Auch ihre anderen Boni wirken als Anteil, damit sie in jedem Stockwerk gleich viel wert sind ([Plan für Teil 4c](plan-teil-4c.md)).
- Das Spiel ist sehr schwer, wie typische Roguelikes und Soulslikes (entschieden am 18. Dezember 2026). Entscheidungen dürfen schwer wiegen, bis zur verlorenen Welt. Die Welt ist ein Roguelike: Wer sie verliert, beginnt neu. Die Hölle ist eher ein Soulslike: Ein Tod kostet, aber der Fortschritt im Stockwerk bleibt. Die Welt zu besiegen ist fast unmöglich, frühestens nach mehreren Dutzend Welten. Es geht vor allem darum, mit jeder Welt weiterzukommen und länger durchzuhalten: Der Held beginnt mit jedem Neustart stärker, und der Spieler lernt, welche Taktik trägt.
- In den ersten Welten bleibt nur die Verteidigung: Eigene Truppen machen kaum einen Unterschied, ein Angriff hat praktisch keine Chance. Fortschritt zeigt sich dort vor allem in der Dauer (entschieden am 18. Dezember 2026).
- Am Ende jeder Welt zeigt das Spiel ihre Rekorde, etwa das tiefste Stockwerk, und die gewonnene Account-Erfahrung. Zeigt die Prognose, dass der Thron fällt, bietet das Spiel das Aufgeben an (entschieden am 18. Dezember 2026).
- Die Account-Erfahrung entsteht aus Meilensteinen, etwa gehaltenen Linien, geschlossenen Portalen, erreichten Story-Phasen und überlebenden Kameraden. Bestätigt am 18. Dezember 2026: nicht aus der Energie, sonst nährte der Bonus der Account-Stufe auf die Energie sich selbst.
- Welten werden mit neuen Inhalten länger, nicht mit der Zahl der Versuche. In Version 1 dauert die erste Welt zwei bis vier Stunden, spätere Welten höchstens vier bis sechs. Langfristiges Ziel bleiben Welten, an denen man über viele Spielsitzungen hinweg Wochen oder Monate spielt. Sie kommen mit den Inhalten späterer Versionen.
- In der Solo-Version hängt die Spielzeit nicht an der echten Zeit. Sie vergeht durch Handlungen, etwa Einsätze, ~~und durch Tode des Helden, also seine Regeneration~~. Ob eine spätere gemeinsame Welt in Echtzeit läuft, ist offen. Geändert am 18. Dezember 2026: Ein Tod kostet keine Regeneration mehr, dafür folgen auf Einsätze in der Tiefe Ruhetage (Abschnitt 4).
- Eine Prognose zeigt, wann ein Frontabschnitt voraussichtlich fällt, etwa „Abschnitt 2 fällt voraussichtlich in 6 Tagen“ (Einzelheiten in Abschnitt 5).
- Eine aussichtslose Welt lässt sich aufgeben, dafür gibt es eine Teilbelohnung. So muss niemand eine verlorene Welt stundenlang zu Ende spielen.
- Ein Einsatz in der Hölle dauert in echter Zeit etwa 10 bis 15 Minuten, ein Verteidigungseinsatz etwa 5 Minuten. Der Spieltag ist die Recheneinheit der Spielzeit: Ein Verteidigungseinsatz dauert einen Spieltag, ein Einsatz in der Hölle je nach Tiefe ein bis drei Spieltage, die einzeln ablaufen. Verworfen ist nur, Einsätze zusätzlich mehrere Tage überspringen zu lassen, um die Zahl der Einsätze zu senken. Laut Zahlenmodell hat die erste Welt etwa 20 Einsätze, davon etwa 9 zur Verteidigung, und dauert 35 bis 40 Spieltage. Das ergibt 2,6 bis 3,5 Stunden in Einsätzen und mit dem Strategie-Teil 3,2 bis 4,4 Stunden. Die Schätzung liegt damit teilweise über dem Ziel von zwei bis vier Stunden, um bis zu 0,4 Stunden. Schritt 3 prüft das. Echte Einsatzzeiten und die Zahl der Einsätze werden in Schritt 3 gemessen und dann neu beurteilt (entschieden am 7. Dezember 2026, Überschlagsrechnung im [Umsetzungsplan](umsetzungsplan.md)). Geändert am 18. Dezember 2026: Ein Einsatz in der Hölle kostet in jeder Tiefe einen Spieltag (Abschnitt 4). Ab Tiefe 2 folgen ihm Ruhetage.
- Jede Welt hat einen einzigen, automatisch gespeicherten Spielstand, schon in Schritt 3. So lässt sich eine Welt über mehrere Sitzungen spielen, und Laden macht keinen Tod rückgängig (entschieden am 9. Dezember 2026, Ticket T26, Umsetzung in Ticket T31).
- Ein laufender Einsatz wird nicht gespeichert. Endet das Spiel mitten in einem Einsatz, zählt er beim nächsten Start als Tod ohne getragene Beute. So ist Beenden kein Ausweg vor dem Tod (entschieden am 9. Dezember 2026, Ticket T31).
- Story-Phasen werden durch Taten und durch Rückkehren des Helden ausgelöst, die die Dämonen beobachten, nicht durch bloße Überlebensdauer. Ein Tod zählt dabei erst mit einer Tat nach der Rückkehr, etwa dem Sieg über den Dämon, der den Helden getötet hat. So wird Sterben erzählerisch belohnt, ohne dass sich absichtliches Sterben lohnt, und der Name „The Revenant“ entsteht wie in der Story.

**Vorschläge**
- Zeitkosten als Startwerte für das Zahlenmodell, in Spieltagen:

  | Handlung | Spielzeit |
  |---|---|
  | Einsatz in der Hölle | ~~1–3 Tage, je nach Tiefe~~ 1 Tag in jeder Tiefe, danach in Tiefe 2 ein Ruhetag, ab Tiefe 3 zwei (geändert am 18. Dezember 2026, Abschnitt 4) |
  | Verteidigungseinsatz | 1 Tag |
  | Tod des Helden | ~~1–3 Tage je nach Tiefe, mit Energie kürzbar~~ keine eigenen Tage, danach Ruhetage wie nach jedem Einsatz (geändert am 18. Dezember 2026, Abschnitt 6) |
  | Bauen und Zuweisen | keine |
  | Produktion | 2–6 Tage |

- „Tag beenden“ ist eine bewusste Aktion. Warten ist erlaubt, kostet aber Spielzeit, und Zeit hilft den Dämonen.
- Spätere Welten werden vor allem über zusätzliche Linien je Abschnitt länger, nicht über mehr Abschnitte. Sonst verdünnt sich der Einfluss des einen Helden.
- Pro Account-Stufe kommt eine Freischaltung dazu, mit den rund acht Freischaltungen von Version 1 also etwa acht Stufen. Je Welt aktiviert man zwei bis drei davon, sonst bestimmt die Wahl am Ende nur die Reihenfolge. Zuerst entstehen drei Freischaltungen, die übrigen leiten sich aus den häufigsten Niederlagen ab. Freischaltungen bringen vor allem neue Möglichkeiten und Zeit, etwa ~~günstigere Übergänge in die Hölle oder~~ Startenergie, statt pauschal höherer Werte. Übergänge kosten seit dem 18. Dezember 2026 nichts mehr (Abschnitt 4). Vorschlag vom selben Tag: Die Account-Stufe bekommt deutlich mehr Stufen als Freischaltungen. Der Bonus auf die Energie kommt mit jeder Stufe, eine Freischaltung nur mit manchen ([Plan für Teil 4c](plan-teil-4c.md), Frage 4).
- Gewichtung der Account-Erfahrung: Späte Meilensteine zählen mehr als frühe. Tiefe, geschlossene Portale und Gerettete zählen mehr als Überlebenstage, die nur mit abnehmendem Ertrag zählen. Kameraden zählen nur, wenn sie an der Front standen. Sonst bekommt am meisten, wer sich einigelt, obwohl der Sieg Risiko verlangt.
- ~~Die Account-Erfahrung hängt an der Energie, die der Held in einer Welt sammelt, vielleicht zusammen mit den überlebten Tagen und den Geretteten. Einzelheiten folgen (Vorschlag des Inhabers vom 18. Dezember 2026).~~ Verworfen am selben Tag: Die Account-Erfahrung bleibt bei Meilensteinen (oben). Überlebte Tage und Gerettete zählen dort mit.
- Aufgeben zahlt genau die bis dahin verdiente Account-Erfahrung aus, ohne Zuschlag. So lohnt sich frühes Aufgeben nie mehr als Weiterspielen.
- Jede Welt unterscheidet sich durch Karte, Ereignisse und Eigenschaften des Fürsten, etwa „öffnet Portale schnell“ oder „schickt Jäger“.
- Übergang zwischen den Welten: Fällt der Thron, erwacht der Held am Thron einer sehr ähnlichen Parallelwelt. Dort ist die Nachhut ebenfalls gefallen, auch sein Gegenstück, und er nimmt dessen Platz ein. Deshalb wird der Prolog nur einmal gespielt, und die Nachhut bleibt in jeder Welt tot. Die einzige Ausnahme sind die sehr seltenen Offiziere der Nachhut, die der Held in der Hölle befreit (Abschnitt 4). Er beginnt stärker, weil er Erinnerungen und Kraft aus früheren Welten mitbringt. Jeder Wechsel bindet ihn enger an den Thron. Die Umkehr der Bindung aus Abschnitt 5 der Story bleibt eine Drohung für später.
- Entscheidungen verzweigen über Weltzustand, Beziehungen und Enden statt über getrennte Handlungsstränge.

## 8. KI für Kirche, Dämonenfürst und Gegner

**Entschieden**
- Langfristig ist die KI teils programmiert, teils eine Kombination aus LLM und JEV von TypeSafe AI oder einer vergleichbaren Open-Source-Alternative.
- Zuerst entscheiden programmierte Regeln mit Persönlichkeitswerten, etwa ein aggressiver oder listiger Fürst und eine vorsichtige oder politische Kirche. Entscheidungsmodelle kommen erst ins Spiel, wenn Tests einen Mangel der Regeln zeigen.
- Version 1 nutzt kein LLM zur Laufzeit. Die Texte entstehen während der Entwicklung mit dem LLM, werden durchgesehen und als Dateien mit Platzhaltern ausgeliefert. Der erste Einsatz zur Laufzeit wird später eine Chronik am Ende jeder Welt: einmal je Welt, nicht zeitkritisch und ohne Einfluss auf das Balancing.
- Das Experiment mit JEV kommt, sobald die Regeln im Zahlenmodell stabil sind, und ist auf zwei Tage begrenzt. JEV bewertet 200 aufgezeichnete Spielzustände. Verglichen wird, wo es von den Regeln abweicht und ob das zur Persönlichkeit passt. Die Modellversion wird dafür festgelegt. Haltedauer und Verluste taugen nicht als Maßstab: Die Stärke lässt sich über Zahlen einstellen, ein Entscheidungsmodell soll Charakter und Abwechslung bringen.
- Lokale Modelle kommen erst bei Bedarf, damit Freunde nichts zusätzlich installieren müssen.

**Vorschläge**

Jede Art von KI übernimmt, was sie gut kann. Die Spalte „Später, falls nötig“ gilt erst, wenn Tests einen Mangel der Regeln zeigen, etwa einen berechenbaren Fürsten:

| Aufgabe | Beispiel | Häufigkeit | Zuerst | Später, falls nötig |
|---|---|---|---|---|
| Kampfverhalten | Dämonen greifen an, weichen aus, kreisen den Helden ein | ständig | programmiert | lokales Entscheidungsmodell für Elitegegner |
| Frontschlachten | Verluste, Durchbrüche | laufend | programmierte Simulation | unverändert |
| Taktik an der Front | Truppen der Kirche halten, ziehen sich zurück oder greifen an | regelmäßig | Regeln mit Persönlichkeit | JEV oder lokale Alternative |
| Strategie der Fraktionen | Die Kirche verteilt Truppen und Versorgung. Der Fürst wählt Angriffsziele, öffnet Portale und schickt Jäger auf den Helden. | selten | Regeln mit Persönlichkeit | LLM wählt aus drei bis fünf gültigen Optionen |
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
- Beim Imp glimmen feine Risse unruhig über den ganzen Körper. Er lauert mit offenen Klauen, duckt sich vor dem Sprung und greift mit beiden Händen vor. Beim Ausholen leuchten die Risse gemeinsam auf. So unterscheidet er sich auch in der Gruppe von den glühenden Unterarmen des Brechers und den goldenen Schwingen des Glutwächters.

**Stand:** Tendenz zu 3D, noch nicht entschieden. Der technische Test soll das klären (Abschnitt 11). Eine Recherche vom 6. Dezember 2026 stützt Godot, 3D und die Kamera von schräg oben und hat keinen Grund für einen Wechsel der Engine gefunden. Ihr Bericht steht in [Technik und Assets für Hellbound](<../reports/Technik und Assets für Hellbound.md>), die Notizen dazu liegen im Ordner `research_notes/`. Die Vorschläge und Recherche-Notizen unten fassen den Bericht zusammen. Teil 2a des technischen Tests ist am 8. Dezember 2026 abgenommen: Eine CC0-Figur kämpft mit Animationen aus einer freien Bibliothek in einem Raum aus einem freien Bausatz, eingerichtet per Skript ohne den Editor. Dieser Stand ist die Grundlage von Plan B. Ob KI-erzeugte Figuren taugen, zeigt Teil 2b ([Umsetzungsplan](umsetzungsplan.md), Schritt 2). *Abgeschlossen am 8. Dezember 2026:* Teil 2b ist abgenommen, 3D, Kamera und Engine sind bestätigt (oben unter „Entschieden“).

**Vorschläge**
- Kamera von schräg oben statt Schulterkamera. Modelle brauchen weniger Details, Fehler in KI-Modellen fallen weniger auf, und Level und Kamera sind einfacher.
- Ein stilisierter, dunkler Look statt Realismus. Dunkelheit, Nebel und leuchtende Effekte lassen Modelle aus verschiedenen KI-Werkzeugen einheitlich wirken. Die Tiefen der Hölle unterscheiden sich zunächst über Licht, Nebel und Farbe statt über eigene Modelle. Jede Tiefe bekommt dafür eine eigene `Environment`-Ressource mit Nebel, Glühen und Farbtabelle. Das ist eine Textdatei, die die KI anlegen und abstimmen kann.
- Dämonen überwiegend menschenähnlich gebaut, damit sie ein gemeinsames Skelett und fertige Animationen nutzen können. Nur wenige Sonderwesen brauchen eigene Animationen.
- Ablauf für Modelle: Charakterblatt → Tripo (3D-Modell mit Skelett, Export als FBX) → Godot. Blender braucht es nur, wenn ein Modell Nacharbeit verlangt. Die Lizenzen für kommerzielle Nutzung sind vor einer Veröffentlichung zu prüfen. Modelle, Animationen und gekaufte Dateien kommen nicht ins Git (Abschnitt 1).
  - Das Charakterblatt besteht aus getrennten Bildern von vorne, von der Seite und von hinten, in T- oder A-Pose, mit flachem Licht und leeren Händen. Waffen sind eigene Modelle und hängen später an einem Handknochen.
  - Das Skelett bekommt Knochennamen wie bei Mixamo. Tripos Voreinstellung Mixamo liefert sie mit dem Vorsatz `mixamorig_` (T15).
  - Godot überträgt jedes Skelett beim Import auf sein Humanoid-Profil. Dieses Profil ist das gemeinsame Skelett des Spiels, damit bleibt der Generator austauschbar. Modelle in A-Pose brauchen beim Import die Option „Fix Silhouette“.
  - Die KI richtet den Import über Textdateien und die Kommandozeile ein, ohne den Editor (Recherche-Notizen).
- Animationen kommen aus einer freien Bibliothek statt aus dem Generator, etwa aus der Universal Animation Library von Quaternius unter CC0. Sie wird einmal importiert und läuft auf allen menschenähnlichen Figuren. Mixamo kann Lücken füllen, seine Dateien dürfen aber nicht weitergegeben werden. Für den Bodenschlag des Brechers und den Sprungangriff des Imps enthalten die freien Fassungen der Bibliothek keinen Clip. Beide entstehen in Teil 2b als Bewegung aus Text im 3D-Werkzeug, Mixamo ist der Rückfall (entschieden am 8. Dezember 2026). *Stand 8. Dezember 2026:* Beide Bewegungen aus Tripo sind verworfen (T18). Bis zum Ersatz aus Mixamo (T20, T21) bleibt der Behelf aus der Kampf-Probe: ein verlangsamter Schwertschlag und ein beschleunigter Sprungansatz aus der Bibliothek.
- Der schnelle, schwache Gegner heißt Imp statt Kriecher, weil der Name besser zum Modell passt (entschieden am 8. Dezember 2026). Ältere Berichte und Tickets sowie die Dateinamen der Assets, etwa `kriecher_tripo_p2.fbx`, behalten den alten Namen.
- Das Charakterblatt entsteht über die Higgsfield-API mit `werkzeuge/bild.py` (entschieden am 8. Dezember 2026). Die Blätter gehen von dort in Tripo, sie stammen aus einem bezahlten Tarif und bleiben nutzbar. Die Entscheidung vom 7. Dezember 2026, das Blatt direkt im 3D-Werkzeug zu erzeugen, ist damit geändert: Meshys Bilderzeugung gibt es laut Recherche-Notizen nicht im Gratis-Tarif, in dem der Vergleich beginnt. Regeln für die Aufträge stehen in den [Notizen zu Bildern](notizen-bilder.md).
- Räume sind Szenen aus Teilen freier Bausätze unter CC0, etwa von KayKit, Kenney und Quaternius, verkettet von einem Skript mit Seed. Einen fertigen Höllen-Bausatz unter CC0 gibt es nicht. KI-Modelle taugen für Einzelstücke wie den Thron, nicht für Wände und Böden.
- Effekte entstehen mit Godots Partikeln und kleinen eigenen Shadern. Ankündigungen am Boden sind flache Netze mit einem Shader.
- Der Strategie-Teil nutzt ein einziges `Theme` für das ganze Projekt. Icons kommen von game-icons.net (CC BY 3.0, mit Nennung der Urheber) oder von Kenney (CC0).
- Geräusche kommen aus freien Paketen unter CC0. Ein KI-Generator füllt nur Lücken wie Dämonenstimmen. Musik kommt aus von Menschen gemachten Paketen unter CC0 oder CC BY. Suno und Udio scheiden vorerst aus (Recherche-Notizen).
- Alles, was ins Spiel soll, entsteht in einem bezahlten Tarif, denn die Rechte hängen am Tarif am Tag der Erzeugung. Werkzeug, Tarif und Datum stehen in `assets/QUELLEN.md`. Abos laufen monatlich und nur so lange, wie Assets entstehen.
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
- **Held:** Nur er gelangt in die Hölle (Abschnitt 6). Er kämpft dort, an Portalen und bei Durchbrüchen an der Front.
- **Eigene Truppen:** kämpfen nur in der Menschenwelt, in automatisch berechneten Schlachten (Abschnitte 3 und 6).
- **Truppen der Kirche:** halten die übrigen Frontabschnitte, gesteuert von der KI (Abschnitte 3 und 8).
- **Dämonen:** kämpfen in der Hölle und kommen über Portale an die Front (Abschnitt 5).
- **Tod des Helden:** kostet ihn ~~eigene Energie, Zeit und~~ einen Teil der Beute, die er bei sich trägt, aber nichts, was der Menschheit schon zugutekommt: Das Erz in der Basis bleibt. Eingebaute Verbesserungen bleiben (Abschnitt 6). Geändert am 18. Dezember 2026: Eigene Energie und Zeit kostet er nicht mehr, der verlorene Teil liegt im Raum des Todes.
- **Spielzeit:** vergeht durch Handlungen ~~und Tode des Helden~~ (Abschnitt 7, geändert am 18. Dezember 2026).
- **Gerettete:** das Erfolgsmaß, das jede Welt erreicht (Abschnitt 5).
- **Versorgung:** Rekruten und Material aus dem Gebiet, das die Menschheit hält. Sie ist keine Währung, die der Spieler ausgibt, sondern automatischer Nachschub: Aus ihr entstehen nach und nach Einheiten, und der Spieler entscheidet, welchem Abschnitt er sie zuweist. Fallen Linien, schrumpft sie. Dadurch lohnt sich Verteidigen auch dann, wenn ein Einsatz in der Hölle mehr Energie bringt. Entschieden am 7. Dezember 2026: Das Zahlenmodell rechnet schon so, und ohne Versorgung fiele der Vorsprung der gemischten Strategie unter den Zielwert ([Ergebnisse](ergebnisse-zahlenmodell.md)). Geklärt am 11. Dezember 2026: Die Versorgung kommt nur noch aus Dörfern und Städten, die der Held für sich gewonnen hat. Gewonnene Siedlungen bestimmen, welche Arten entstehen (Abschnitt 5). Der Spieler wählt je Produktion die Art. Jede Einheit kostet Versorgung, besondere Arten zusätzlich Erz.
- **Menschen und Geister:** Normale Einheiten sind Menschen aus gewonnenen Siedlungen (Abschnitt 5). Geister sind nur besondere Einheiten: Offiziere, die einen Ort führen, und sehr selten benannte Helden der Nachhut mit eigener Fähigkeit. Der Held befreit sie aus Ketten in der Hölle. Fällt ein Geist, ziehen ihn die Dämonen zurück in Ketten, und der Held kann ihn erneut befreien. Gewöhnliche Befreite kehren lebend zurück und zählen als gewonnene Menschen (entschieden am 11. Dezember 2026). Geändert am selben Tag: Geister sind in der Hölle gefallene Hellbound, die benannten heißen vorerst Legenden (Abschnitt 4).
- **Befreite:** gefallene Soldaten, die der Held in der Hölle aus den Ketten befreit. Sie kämpfen als eigene Truppen an der Front und ergänzen den Nachschub aus der Versorgung. Die seltenen Offiziere der Nachhut sind Elite-Einheiten (Abschnitt 4). Entschieden am 7. Dezember 2026. Geändert am 11. Dezember 2026: Befreite zählen als gewonnene Menschen, Hellbound der Nachhut kämpfen als Geister (unten unter „Menschen und Geister“). Im Zahlenmodell gelten mit ihnen alle Zielwerte weiter ([Ergebnisse](ergebnisse-zahlenmodell.md), 8. Dezember 2026). Geändert am selben Tag: Befreite sind gefangene Menschen, keine Gefallenen (Abschnitt 4).
- **Getrennte Währungen:** Basis und Held haben je eine eigene Währung. Die Beute wird nicht mehr in der Basis aufgeteilt (entschieden am 10. Dezember 2026, Ticket T44). Namen und Einzelheiten stehen unter den Vorschlägen.
- **Erz als Fund:** Die Währung der Basis liegt nicht in jedem Raum der Hölle. Der Held findet sie wie einen Gegenstand, sie zählt aber als Währung und nicht als Gegenstand. Das ersetzt den Vorschlag, dass ein Raum entweder Erz oder Energie bringt (entschieden am 10. Dezember 2026, Ticket T47).

**Vorschläge**
- ~~**Art der Einheiten** und **Konter-Einheiten**~~: Entschieden am 11. Dezember 2026 (Abschnitt 5 und oben unter „Versorgung“).
- **Energie:** die Währung des Helden, dämonische Energie, auch eigene Energie genannt. Er gewinnt sie in der Hölle und, weniger, bei Verteidigungseinsätzen (Abschnitt 4). Sie bezahlt seine Stufen (Abschnitt 6) ~~und eine kürzere Regeneration~~. Übergänge in tiefere Höllenebenen kosten seit dem 18. Dezember 2026 nichts mehr (Abschnitt 4). ~~Jeder Tod kostet ihn einen Teil davon.~~ Seit dem 18. Dezember 2026 kostet ein Tod nur einen Teil der Beute, die er trägt (Abschnitt 6).
- **Erz** (Arbeitsname): die Währung der Basis, Höllenerz, das der Held in manchen Räumen der Hölle findet. Es bezahlt Verteidigungsanlagen und Ausrüstung der Truppen, im Spiel bisher die Befestigung der Abschnitte. Mit Teil 4d bezahlt es die Werkstatt der Basis, Bau, Ausbau und Reparatur von Befestigungen und den Aufpreis besonderer Arten.
- **Energie und Erz in der Hölle:** Jeder geräumte Raum bringt Energie. Startwerte: In einem Viertel der Räume liegt zusätzlich ein Erzfund, viermal so groß wie die Energie des Raums. Im Mittel bringt ein Raum damit so viel Erz wie Energie, und das Zahlenmodell bleibt unverändert. Folge: Der Spieler wählt im Einsatz nicht mehr zwischen Front und Held, er entscheidet nur, wie weit er geht.
- **Stufe:** Maß für die Stärke des Helden in einer Welt. Jede Stufe kostet eigene Energie und bringt Punkte für Werte und Talente (Abschnitt 6).
- **Glut:** der Vorrat des Helden für Zauber im Kampf. Er füllt sich im Kampf wieder und ist keine Währung.
- **Ausrüstung:** Gegenstände aus der Hölle auf den Plätzen Waffe, Rüstung, Helm und Amulett. Bis zur Rückkehr zählen Funde als Beute (Abschnitt 6).
- **Beute:** Energie, Erz und Funde, die der Held in der Hölle bei sich trägt. Bei der Rückkehr geht die Energie an den Helden und das Erz an die Basis, beim Tod geht von allem ein Teil verloren (Abschnitt 6).
- **Rückhalt der Kirche:** ein Wert von 0 bis 100. Der Spieler gibt ihn für Bitten aus, etwa um Verstärkung für einen Frontabschnitt. Gehaltene Linien, Gerettete und menschlich gebliebene Körperstellen heben ihn, dämonische Verbesserungen senken ihn. Niedriger Rückhalt löst die indirekten Mittel aus der Story aus: weniger Versorgung, weniger Freiwillige, ein Kamerad wendet sich ab. Zum offenen Gegner wird die Kirche in Version 1 nicht, denn sie braucht den Helden ([story.md](story.md), Abschnitt 10).
- **Gerettete:** Gerettet ist, wer hinter eine gehaltene Linie gebracht wird. Jeder Tag, an dem eine Linie hält, bringt Gerettete. Fällt sie, gehen die Menschen davor verloren. Gerettete heben den Rückhalt der Kirche und zählen für die Account-Erfahrung.
- Die Spielzeit wird in Spieltagen gemessen.
- ~~Die eigenen Truppen sind Hellbound und Freiwillige, die dem Helden folgen, darunter die benannten Kameraden (Abschnitt 3). Das passt zu Variante B der Story: Die Hellbound gelten als Ketzer, sind aber unverzichtbar.~~ Geändert am 11. Dezember 2026: Die eigenen Truppen sind Menschen aus gewonnenen Siedlungen und Geister aus der Hölle (Abschnitt 5). Die benannten Kameraden bleiben (Abschnitt 3).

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

- Welche rund acht Freischaltungen bekommt Version 1? Zuerst entstehen drei (Abschnitt 7).
- Erzählen die Welten in Version 1 dieselbe feste Story oder je eine eigene? Vorschlag: dieselbe, denn jede eigene Story vervielfacht den Inhalt.
- Name, Aussehen und Vergangenheit des Helden, nach der Kampf-Probe.
  *Teilweise geklärt am 8. Dezember 2026:* Das Aussehen ist vorgegeben (Abschnitt 6). Name und Vergangenheit bleiben offen.
- 3D, Kamera und Engine nach dem technischen Test bestätigen.
  *Geklärt am 8. Dezember 2026:* 3D, Kamera von schräg oben und Godot sind bestätigt, die KI-Figuren aus Tripo gelten (Abschnitt 9).
- Bleibt Higgsfield im Ablauf für Modelle (Abschnitt 1), oder entstehen die Charakterblätter direkt im 3D-Werkzeug (Abschnitt 9)?
  *Geklärt am 7. Dezember 2026:* Die Charakterblätter der 3D-Figuren entstehen im 3D-Werkzeug. Higgsfield bleibt für Einheiten, Gegenstände, Umgebungen, Hintergründe und später Videos (Abschnitt 1).
  *Geändert am 8. Dezember 2026:* Die Charakterblätter entstehen doch mit Higgsfield, über die API, und gehen von dort in beide 3D-Werkzeuge (Abschnitte 1 und 9).
- Meshy oder Tripo? Entschieden am 8. Dezember 2026: Tripo. Beide Gratis-Tarife sperren den Export, Imp und Brecher aus Tripos bezahltem Tarif bestehen die Prüfung in Godot, Meshy blieb ungeprüft (Umsetzungsplan, Teil 2b). Offen für T16: Beim Brecher zieht sich in `Sword_Regular_A` die Schulterpanzerung zu einer Fläche, dort zu prüfen als mögliche Handarbeit an den Gewichten. *Geklärt am 8. Dezember 2026:* Der Inhaber hält die Verformung für hinnehmbar, Handarbeit war nicht nötig.
- Wie gelangt der Held in die nächste Parallelwelt? Ein Vorschlag steht in Abschnitt 7.
- Für später: Bleibt außer der Account-Stufe etwas zwischen den Welten erhalten, etwa der Ruf des Helden als „Legende“?
- Bleiben Stufen, Talente oder Ausrüstung des Helden über Welten hinweg erhalten? Vorschlag: nein, wie in Abschnitt 7 entschieden. Jede Welt ist ein neuer Aufbau des Helden, die Account-Stufe ~~gibt Startstufen~~ lässt ihn vor allem mehr Energie sammeln (Abschnitt 6, geändert am 18. Dezember 2026).
- Kämpfen die Befreiten aus der Hölle als Untote oder als Geister (Abschnitt 10)?
  *Geklärt am 11. Dezember 2026:* Als Geister, und nur Offiziere und Helden der Nachhut. Gewöhnliche Befreite kehren lebend zurück (Abschnitt 10).
- Senken Geister den Rückhalt der Kirche? Entschieden wird das mit dem Ausbau der Kirche (Umsetzungsplan, Teil 4e, Punkt 2).
- Offene Story-Fragen: siehe [story.md](story.md), Abschnitt 16.
