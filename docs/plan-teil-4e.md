# Hellbound – Plan für Teil 4e: Account-Stufe, Weltende und Inhalte von Version 1

> **Status:** Entwurf vom 22. Dezember 2026, noch nicht vom Inhaber bestätigt. Ausgearbeitet sind die Pakete 1 bis 4 (Weltende, Account-Stufe, Freischaltungen, Rekorde). Die Pakete 5 bis 10 sind ein Gerüst. Tickets entstehen erst nach der Abnahme des Kerns von Teil 4c ([T111](../tickets/T111.md)) und der Überschlagsrechnung ([T112](../tickets/T112.md)). Der Plan gehört zu Teil 4e des [Umsetzungsplans](umsetzungsplan.md).

**Ziel:** Aus einzelnen Welten wird ein Spiel mit Fortschritt. Jede Welt zählt, auch eine verlorene, und der Held kommt mit den Welten tiefer.

## Grundlage

Entschieden vom Inhaber ([Spielkonzept](spielkonzept.md), Abschnitte 4 bis 7):

- **Tod in der Menschenwelt:** Er beendet die Welt. Der Held kann sich jederzeit zurückziehen, das dauert wenige Sekunden. Er erhält die Energie für die gehaltene Zeit, ein Durchbruch zahlt sie aber höchstens einmal ganz.
- **Beenden in der Verteidigung:** Es zählt als Rückzug ohne Energie.
- **Aufgeben:** Eine aussichtslose Welt lässt sich aufgeben, dafür gibt es eine Teilbelohnung. Zeigt die Prognose, dass der Thron fällt, bietet das Spiel es an.
- **Account-Stufe:** Sie hat keine Obergrenze. Der Held beginnt nur wenig stärker und sammelt je Stufe einen Anteil mehr Energie. Die Zuschläge addieren sich, werden kleiner und fallen nie unter einen Mindestwert. Jede Stufe kostet gleich viel Account-Erfahrung.
- **Account-Erfahrung:** Sie entsteht aus Meilensteinen, nie aus Energie. Späte Meilensteine zählen mehr als frühe. Tiefe, geschlossene Portale und Gerettete zählen mehr als Überlebenstage. Kameraden zählen nur, wenn sie an der Front standen.
- **Tempo:** Der Fürst in Stockwerk 21 kommt nach rund 45 Welten in Reichweite.
- **Zwischen den Welten** bleiben nur die Account-Stufe, die Rekorde und die Stufe, die der Held für den Fürsten erreicht hat.
- **Freischaltungen:** rund acht in Version 1, zuerst drei. Sie ändern Regeln und Zahlen und brauchen keine neuen Modelle.

## Ausgangslage

- `Spiel.neue_welt()` beginnt jede Welt mit Account-Stufe 0. Über die Welten speichert das Spiel nichts.
- `Welt` nimmt eine Account-Stufe an, rechnet aber mit alten Platzhaltern: feste 12 Energie und 12 Erz je Stufe, dazu Kraft und günstigere Übergänge, höchstens Stufe 8. Das widerspricht den Entscheidungen oben.
- Eine Welt endet im Spiel nur, wenn der Endkampf um den Thron verloren geht. Er wird gewürfelt.
- Aufgeben und Rückzug gibt es nicht. Ein Tod am Durchbruch kostet wie bisher Tag und Energie, auch noch im Kern von Teil 4c.
- Bitten an die Kirche rechnet das Zahlenmodell, im Spiel fehlen sie.

## Ausgearbeitet

### Paket 1: Weltende

- **Vier Enden:** Der Thron fällt, der Held stirbt in der Menschenwelt, der Spieler gibt auf, oder der Fürst fällt. Alle laufen durch denselben Abschluss und zahlen dieselben Meilensteine aus.
- **Rückzug am Durchbruch:** Die Taste F, in der Hölle das Rückkehr-Ritual, 3 Sekunden halten. Der Held bewegt sich, greift aber nicht an. Loslassen bricht ab, ein Treffer nicht. Der Durchbruch bleibt offen und merkt sich, welchen Anteil seiner Energie er schon gezahlt hat.
- **Warnung:** Vor jedem Verteidigungseinsatz steht die Gefahr nach Augenhöhe. Vor dem ersten einer Welt sagt das Spiel ausdrücklich, dass ein Tod dort die Welt beendet.
- **Aufgeben:** In der Basis jederzeit möglich, mit Rückfrage. Die Rückfrage nennt die bisher verdiente Account-Erfahrung. Zeigt die Prognose den Fall des Throns, steht das Angebot sichtbar im Bild. Einen Zuschlag gibt es nicht.
- **Abschlussbericht:** Zu Grund, Tagen, Toden, Geretteten und Ursachen kommen der tiefste Punkt, neue Rekorde, die Account-Erfahrung je Meilenstein und die neue Stufe.

### Paket 2: Account-Stufe und Account-Erfahrung

**Punkte je Welt** (Platzhalter)

| Meilenstein | Punkte | Grund |
|---|---|---|
| Stockwerk ab 2 erstmals in dieser Welt erreicht | 10 + Nummer des Stockwerks | Tiefe zählt am meisten, späte Stockwerke mehr |
| Portal geschlossen | 15 | verlangt Risiko |
| Gerettete | bis Ende der Schonfrist 0, danach gleichmäßig, in einer mittleren ersten Welt etwa 15 | Ziel der Welt |
| Kamerad, der an der Front stand | 15, je Kamerad einmal | verlangt Befreiung und Einsatz |
| Überlebenstage | 5 × Wurzel aus den Tagen nach der Schonfrist | abnehmender Ertrag |
| Story-Phase erreicht | 5 | kommt mit Paket 7 |
| Fürst besiegt | 200 | Höhepunkt einer Welt |

**Schonfrist:** Tage und Gerettete zählen erst nach dem Tag, an dem eine Welt ohne Einsätze fällt. Mit den Regeln des Kerns sind das etwa 14 Tage, den Wert liefert [T110](../tickets/T110.md). Ohne sie ließe sich Account-Erfahrung durch bloßes „Tag beenden“ sammeln: Im Zahlenmodell rettet eine Welt ganz ohne Einsätze 77 % der Menschen einer gespielten Welt (Prüfungen).

**Gehaltene Linien** nennt das Spielkonzept als Beispiel für einen Meilenstein. Sie bekommen hier keine eigenen Punkte, denn zu Beginn einer Welt stehen alle Linien, und sofortiges Aufgeben brächte die meisten. Sie zählen über Tage und Gerettete mit.

**Stufe und Zuschlag** (Platzhalter)

- Eine Stufe kostet 80 Punkte. Überzählige Punkte bleiben stehen, eine Welt kann mehrere Stufen bringen.
- Stufe 1 bringt **17 %** mehr Energie, jede weitere 98 % des vorigen Zuschlags, nie weniger als 2 %.
- Die bisherigen 30 % gelten nur, wenn jede Welt genau eine Stufe bringt. Tiefe Welten bringen aber mehrere. Mit den Punkten oben käme der Fürst dann schon um Welt 18 in Reichweite, mit 17 % um Welt 44.

| Welt | Stufe zu Beginn | Stockwerk am Ende, etwa |
|---|---|---|
| 1 | 0 | 3 |
| 5 | 4 | 4 |
| 10 | 12 | 6 bis 7 |
| 20 | 39 | 12 |
| 30 | 89 | 17 |
| 44 | über 150 | 21 |

Die Rechnung ist grob: Nur die Energie bremst, ohne Thronkraft und Freischaltungen. Sie reagiert stark auf die erste Welt. Kommt der Held dort bis Stockwerk 2,5 statt 3, sind es 81 Welten, bis 3,5 sind es 26. Fest werden die Werte deshalb erst mit T112.

- **Wo der Zuschlag wirkt:** auf Energie aus der Hölle und aus der Verteidigung, nicht auf Erz. Die Dauer des Rückkehr-Rituals rechnet ohne ihn ([Plan für Teil 4c](plan-teil-4c.md), Paket 2).
- **Startenergie:** 1 je Stufe, höchstens 10. Die alten 12 je Stufe brächten einen Helden mit Stufe 30 schon zu Beginn auf Augenhöhe mit Stockwerk 5.
- Die alten Platzhalter für Kraft, Erz, Übergänge und die höchste Stufe entfallen mit dem Schalter des Kerns.

**Speichern**

- Der Account bekommt eine eigene Datei, getrennt von der Welt. Einen Spielstand der Welt mit alter Version lehnt das Spiel ab, der Account muss solche Wechsel überstehen. Seine Datei wird deshalb bei einer neuen Version umgewandelt, nie verworfen.
- Jede Welt hat eine eigene Kennung. Der Account merkt sich die zuletzt abgerechnete und zählt jede Welt genau einmal, auch wenn das Spiel zwischen beiden Dateien abstürzt.
- Eine unlesbare Account-Datei meldet das Spiel mit Pfad und lässt sie unverändert. Es beginnt nicht still bei Stufe 0.
- Ein Werkzeug für Tests setzt Stufe und Freischaltungen in einer eigenen Datei, wie der Schalter aus [T104](../tickets/T104.md).

### Paket 3: Die ersten drei Freischaltungen

Auswahl offen (Offene Fragen, 1). Vorschlag:

| Freischaltung | Wirkung | Hilft gegen |
|---|---|---|
| **Vorbereitete Linie** | Eine Linie eigener Wahl beginnt die Welt mit einer Mauer. | frühen Fall der ersten Linie |
| **Stilles Ritual** | Einmal je Welt kommt im Rückkehr-Ritual keine Verstärkung. | Verlust großer Beute |
| **Erinnerung an die Tiefe** | Die Höllenkarte zeigt in jedem Stockwerk von Anfang an einen Raum mit wichtigem Fund. | zielloses Suchen |

- Startenergie ist keine Freischaltung, denn sie kommt schon mit jeder Account-Stufe.
- Der Spieler wählt vor jeder Welt zwei aktive Freischaltungen. Eine echte Wahl entsteht so erst mit der dritten.
- Vorschlag: Die ersten drei kommen mit Stufe 1, 3 und 6, danach folgt eine mit jeder vierten Stufe. Kämen sie nur mit jeder vierten Stufe, gäbe es die erste erst nach etwa vier Welten, also nach 14 bis 20 Stunden.
- Die übrigen fünf entstehen aus den häufigsten Niederlagen in den Abschlussberichten.
- „Eine Welt beginnt tiefer“ bleibt ein Hebel in Reserve ([Plan für Teil 4c](plan-teil-4c.md)).

### Paket 4: Rekorde und Beginn einer Welt

- **Rekorde:** tiefster Punkt nach Stockwerk und Reihe, meiste Gerettete, längste Welt und meiste geschlossene Portale. Sie stehen in der Account-Datei.
- **Stufen des Fürsten:** Die Rekorde bei Stockwerk 8 und 15 machen den Helden zum Ärgernis und zur Bedrohung. Paket 2 speichert die Stufe, die Texte folgen mit Paket 7.
- **Beginn einer Welt:** Ein Bild zeigt Account-Stufe, Zuschlag, letzten Rekord und die Wahl der Freischaltungen. Zwei bis drei Sätze der Stimme kommen mit Paket 7 dazu.

## Gerüst

Umfang und Reihenfolge. Die Ausarbeitung folgt jeweils vor den Tickets.

- **Paket 5, Portale:** Das Schließen über Anker liefert Teil 4c, Schritt 2. Hier bleiben das Budget des Fürsten in der Anzeige und Portale hinter den Linien.
- **Paket 6, Kirche:** Bitten um Verstärkung im Spiel, Absichten der Kirche in der Prognose, sichtbare Folgen von niedrigem Rückhalt. Dabei entscheidet der Inhaber, ob Geister den Rückhalt senken.
- **Paket 7, Story:** Phasen I bis V mit Auslösern aus Taten, Lauschen bei jedem Durchgang durch den Thron, Sätze der Stimme, einmalige Stücke bei Rekorden. Texte entstehen vorab und stehen in Dateien mit Platzhaltern.
- **Paket 8, Prolog:** Standbilder, dann das spielbare Ende vor dem Thron. Er nutzt „Halten gegen Wellen“ und führt damit ins Spiel ein. Gespielt nur in der ersten Welt.
- **Paket 9, Endkämpfe:** Der Kampf um den Thron wird gespielt statt gewürfelt. Dazu der Kampf gegen den Fürsten in Stockwerk 21 mit Siegeln, Hochmut und Abspann.
- **Paket 10, Weitere Inhalte:** Körperveränderungen, die zwei übrigen Kameraden, die übrigen fünf Freischaltungen.

Neue Gegnerarten und Elitegegner plant Teil 4b.

## Reihenfolge

1. Kern von Teil 4c mit Abnahme und Überschlagsrechnung (T102 bis T112).
2. Teil 4c, Schritt 2: Ziele der Front, damit Portale zählen können.
3. Paket 1, dann Paket 2, dann 4, dann 3. Nach jedem lässt sich das Spiel starten. Paket 1 kommt zuerst, weil der Account ein einheitliches Weltende braucht.
4. Abnahme des Fortschritts (unten). Danach die Thronkraft aus Teil 4c.
5. Pakete 5 bis 10. Vorschlag: Paket 7 vor 8 und 9, denn Prolog und Endkämpfe brauchen Stimme und Texte.

## Abnahme

**Nach den Paketen 1 bis 4** spielt der Inhaber zwei Welten nacheinander, dazu eine mit dem Werkzeug für Tests auf Stufe 10:

- Eine verlorene Welt fühlt sich nicht umsonst an, und er will die nächste beginnen.
- In der zweiten Welt spürt er den Fortschritt, ohne dass sie leicht wird.
- Er verteidigt trotz des Risikos und hat sich mindestens einmal bewusst zurückgezogen.
- Aufgeben war nie die beste Art, Account-Erfahrung zu sammeln.
- Die Wahl der Freischaltungen ändert, wie er die Welt beginnt.

**Nach allen Paketen:** Der Held kommt mit jeder Welt tiefer, und die Befreiung eines Kameraden fühlt sich auch in späteren Welten besonders an (Umsetzungsplan, Teil 4e).

## Risiken

- **Punkte ohne Spielen:** Jede Belohnung, die auch eine Welt ohne Einsätze bekommt, lässt sich durch Klicken sammeln. Dagegen steht die Schonfrist. Verlängern Freischaltungen eine Welt ohne Einsätze, muss sie mitwachsen.
- **Tempo über Welten:** Schon kleine Abweichungen der ersten Welt verschieben den Fürsten um Dutzende Welten. Das Ziel von rund 45 bleibt, angepasst wird der Zuschlag.
- **Viele Stufen spät:** Ab etwa Welt 20 bringt eine Welt mehrere Stufen, und die acht Freischaltungen sind vergeben. Die einzelne Stufe ist dann kaum noch zu spüren.
- **Verteidigung wird gemieden:** Der Tod beendet die Welt. Verteidigt der Inhaber in der Abnahme kaum noch, steigt zuerst die Energie für einen ganz gehaltenen Durchbruch.
- **Verlorene Welt durch ein Update:** Lehnt das Spiel einen alten Spielstand ab, ist die Account-Erfahrung dieser Welt verloren. In der Findungsphase ist das hinnehmbar, vor der Weitergabe an Freunde nicht.

## Offene Fragen

1. Welche drei Freischaltungen kommen zuerst? Vorschlag: die drei aus Paket 3.
2. Erzählt in Version 1 jede Welt dieselbe Story? Vorschlag: ja, denn jede eigene Story vervielfacht den Inhalt.
3. Gilt der kleinere Zuschlag von 17 % statt 30 %? Er hält das Ziel von rund 45 Welten.
4. Kommen die ersten drei Freischaltungen früher, mit Stufe 1, 3 und 6 statt mit jeder vierten?

## Prüfungen

**Grundlage der Zahlen, 22. Dezember 2026**

- Zahlenmodell nach den bisherigen Regeln, 200 Welten, mittleres Profil, Account-Stufe 0: Ohne Einsätze dauert eine Welt 22,9 Tage mit 11.579 Geretteten, gemischt gespielt 35,9 Tage mit 14.945.
- Überschlag der Welten bis Stockwerk 21 mit den Punkten aus Paket 2: Zuschlag 30 % 18 Welten, 18 % 40, 17 % 44, 16 % 49. Angenommen sind Stockwerk 3 am Ende der ersten Welt, 22 Tage, später bis 40, und 45 Punkte aus Portalen, Geretteten und Kameraden in der ersten Welt.
- Bringt jede Welt genau eine Stufe, sind es mit 30 % etwa 47 Welten, passend zu Plan 4c.
