# Hellbound – Plan für Teil 4e: Account-Stufe, Weltende und Inhalte von Version 1

> **Status:** Entwurf vom 22. Dezember 2026, Stand nach [T102](../tickets/T102.md). Am selben Tag hat der Inhaber die ersten drei Freischaltungen, ihren Zeitpunkt, den Ablauf der Story und den Zuschlag entschieden, danach ist der Plan kritisch geprüft (Prüfungen). Den Zuschlag ersetzt seit dem 26. Dezember der Anteil von 1 bis 100 % in Schritten von 0,25 Prozentpunkten. Ausgearbeitet sind die Pakete 1 bis 4 (Weltende, Account-Stufe, Freischaltungen, Rekorde). Die Pakete 5 bis 11 sind ein Gerüst. Tickets entstehen erst nach der Abnahme des Kerns von Teil 4c ([T111](../tickets/T111.md)) und der Überschlagsrechnung ([T112](../tickets/T112.md)). Der Plan gehört zu Teil 4e des [Umsetzungsplans](umsetzungsplan.md).

**Ziel:** Aus einzelnen Welten wird ein Spiel mit Fortschritt. Jede Welt zählt, auch eine verlorene, und der Held kommt mit den Welten tiefer.

## Grundlage

Entschieden vom Inhaber ([Spielkonzept](spielkonzept.md), Abschnitte 4 bis 7):

- **Tod in der Menschenwelt:** Er beendet die Welt. Der Held kann sich jederzeit zurückziehen, das dauert wenige Sekunden. Er erhält die Energie für die gehaltene Zeit, ein Durchbruch zahlt sie aber höchstens einmal ganz. Auch seine Stärke im Abschnitt und seine Hilfe beim Evakuieren zählen nur für die gehaltene Zeit.
- **Beenden in der Verteidigung:** Es zählt als Rückzug ohne Energie.
- **Aufgeben:** Eine aussichtslose Welt lässt sich aufgeben, dafür gibt es eine Teilbelohnung. Zeigt die Prognose, dass der Thron fällt, bietet das Spiel es an.
- **Account-Stufe:** Sie bestimmt, welchen Anteil jedes Dämonenkerns der Held behält, am Anfang 1 %, am Ende 100 % (26. Dezember 2026). Die Schritte addieren sich als Prozentpunkte und wirken deshalb immer schwächer. Zu Beginn einer Welt ist der Held nur wenig stärker.
- **Account-Erfahrung:** Sie entsteht aus Meilensteinen, nie aus Energie. Späte Meilensteine zählen mehr als frühe. Tiefe, geschlossene Portale und Gerettete zählen mehr als Überlebenstage. Kameraden zählen nur, wenn sie an der Front standen.
- **Tempo:** Der Fürst in Stockwerk 21 kommt nach rund 45 Welten in Reichweite.
- **Zwischen den Welten** bleiben nur die Account-Stufe, die Rekorde und die Stufe, die der Held für den Fürsten erreicht hat.
- **Freischaltungen:** rund acht in Version 1. Sie ändern Regeln und Zahlen und brauchen keine neuen Modelle. Zuerst kommen „Vorbereitete Linie“, „Stilles Ritual“ und „Erinnerung an die Tiefe“, mit Account-Stufe 1, 3 und 6, danach eine mit jeder vierten Stufe (22. Dezember 2026).
- **Schritt je Stufe:** 0,25 Prozentpunkte (26. Dezember 2026). Das ersetzt den Zuschlag von 17 %.
- **Story:** In Version 1 läuft sie in jeder Welt gleich ab, nur einzelne Sätze reagieren auf Taten und Rekorde (22. Dezember 2026).

## Ausgangslage

Stand nach T102:

- **Schon da:** Jeder Einsatz läuft durch denselben Abschluss und kostet einen Tag. Danach bleibt der Tag offen, und die Front rechnet erst mit „Tag beenden“. Eine Verteidigung hält die Welt bis dahin mit Abschnitt, Ausgang und Stärke fest.
- **Weltende:** Eine Welt endet im Spiel nur, wenn der gewürfelte Endkampf um den Thron verloren geht, oder nach 200 Tagen. Aufgeben und Rückzug gibt es nicht.
- **Tod am Durchbruch:** Er kostet einen Tag Regeneration, ein Fünftel der eigenen Energie und die Hälfte der getragenen. Er beendet die Welt noch nicht.
- **Beenden mitten im Einsatz:** Das Laden verbucht jeden abgebrochenen Einsatz als Tod, auch eine Verteidigung.
- **Account:** `Spiel.neue_welt()` beginnt jede Welt mit Stufe 0, über die Welten speichert das Spiel nichts. `Welt` nimmt eine Stufe an, rechnet aber mit alten Platzhaltern: 12 Energie und 12 Erz je Stufe und dazu Kraft. Das widerspricht den Entscheidungen oben. Der Rabatt auf Übergänge wirkt mit den Regeln des Kerns schon nicht mehr.
- **Kirche:** Bitten rechnet das Zahlenmodell, im Spiel fehlen sie.
- **Esc im Einsatz:** Es hält den Einsatz an und fragt, ob das Spiel enden soll. Das Beenden zählt einen laufenden Einsatz als Tod, die Tafel nennt das vorher. In der Basis hat Esc keine Wirkung.

Neue Regeln in `sim/` kommen hinter denselben Schalter wie der Kern (`SimWerte.kern`). So bleibt das Zahlenmodell vergleichbar.

## Ausgearbeitet

### Paket 1: Weltende

- **Vier Enden:** Der Thron fällt, der Held stirbt in der Menschenwelt, der Spieler gibt auf, oder der Fürst fällt. Alle zahlen die verdienten Punkte aus Paket 2 aus, über einen gemeinsamen Abschluss der Welt nach dem Vorbild des Einsatzes aus T102. Die Grenze von 200 Tagen bleibt als Sicherung und läuft durch denselben Abschluss.
- **Tod am Durchbruch:** Die Welt endet sofort, ohne offenen Tag und ohne Tageswechsel. Regeneration und Energieverlust nach einem Tod am Durchbruch entfallen damit.
- **Rückzug am Durchbruch:** Die Taste F, in der Hölle das Rückkehr-Ritual, 3 Sekunden halten. Der Held bewegt sich, greift aber nicht an. Loslassen bricht ab, ein Treffer nicht. Danach ist der Tag offen wie nach jedem Einsatz. Der Durchbruch bleibt offen und merkt sich, welchen Anteil seiner Energie er schon gezahlt hat. Beim Tageswechsel zählen Stärke und Evakuierungshilfe des Helden mit dem gehaltenen Anteil der Zeit.
- **Beenden mitten im Einsatz:** Das Laden unterscheidet künftig. In der Hölle bleibt es ein Tod ohne getragene Beute. In der Verteidigung wird es ein Rückzug ohne Energie, dessen gehaltene Zeit als 0 zählt, denn der Spielstand kennt nur die Welt vor dem Einsatz. Beides muss zusammen mit dem Tod am Durchbruch kommen, sonst beendet ein Absturz in der Verteidigung die Welt.
- **Warnung:** Die Gefahr nach Augenhöhe steht ab [T105](../tickets/T105.md) am Einsatzknopf. Vor der ersten Verteidigung einer Welt sagt das Spiel dazu ausdrücklich, dass ein Tod dort die Welt beendet.
- **Aufgeben:** In der Basis jederzeit möglich, auch im offenen Tag, mit Rückfrage. Die Rückfrage nennt die bisher verdiente Account-Erfahrung. Zeigt die Prognose den Fall des Throns, steht das Angebot sichtbar im Bild. Einen Zuschlag gibt es nicht.
- **Abschlussbericht:** Zu Grund, Tagen, Toden, Geretteten, Ursachen und dem tiefsten Punkt aus [T109](../tickets/T109.md) kommen neue Rekorde, die Account-Erfahrung je Meilenstein und die neue Stufe.
- **Messwerte:** Die Spielzeiten bekommen den Ausgang „Rückzug“, ihr Weltbericht die neuen Enden.

### Paket 2: Account-Stufe und Account-Erfahrung

**Punkte je Welt** (Platzhalter)

| Meilenstein | Punkte | Grund |
|---|---|---|
| Tiefster Punkt der Welt, je Reihe | Stockwerk 1 insgesamt 3, jedes weitere 10 + seine Nummer, verteilt auf seine 8 Reihen | Tiefe zählt am meisten, späte Stockwerke mehr. Auch eine Welt, die vor einem Wächter endet, bringt etwas. |
| Portal geschlossen | 15 | verlangt Risiko |
| Kamerad, der an der Front stand | 15, je Kamerad einmal | verlangt Befreiung und Einsatz |
| Gerettete an Tagen mit Einsatz | in einer mittleren ersten Welt etwa 15 | Ziel der Welt |
| Tag mit Einsatz | ½, höchstens 15 je Welt | abnehmender Ertrag |
| Story-Phase erreicht | 5 | kommt mit Paket 7 |
| Fürst besiegt | 200 | Höhepunkt einer Welt |

**Tag mit Einsatz:** Tage und ihre Geretteten zählen nur, wenn der Held an dem Tag mindestens drei Räume geräumt oder einen Durchbruch ganz gehalten hat. Ohne diese Regel brächte bloßes „Tag beenden“ Punkte in wenigen Minuten. Eine Schonfrist nach Tagen, wie im ersten Entwurf, hilft dagegen nicht: Gut die Hälfte der Welten ohne Einsätze hält länger als ihr Mittel, und eine früh verlorene erste Welt brächte fast nichts.

**Gehaltene Linien** nennt das Spielkonzept als Beispiel für einen Meilenstein. Sie bekommen hier keine eigenen Punkte, denn zu Beginn einer Welt stehen alle Linien, und sofortiges Aufgeben brächte die meisten. Sie zählen über Tage und Gerettete mit.

**Stufe und Anteil** (Schritt entschieden am 26. Dezember 2026, Preise sind Platzhalter)

Eine mittlere erste Welt bringt etwa 60 Punkte. Überzählige Punkte bleiben stehen, eine Welt kann mehrere Stufen bringen. Die heutigen Energiewerte gelten als 1 %. Die Tabelle zeigt, in welchem Stockwerk eine Welt etwa endet:

| Welt | Entschieden: 0,25 Prozentpunkte je Stufe, erste Stufe 60 Punkte, jede weitere 8 % mehr | 1 Prozentpunkt je Stufe, erste Stufe 100 Punkte, jede weitere 40 % mehr | 1 Prozentpunkt je Stufe, immer 60 Punkte |
|---|---|---|---|
| 1 | 3,0 | 3,0 | 3,0 |
| 2 | 3,5 | 3,0 | 5,0 |
| 5 | 5,0 | 7,0 | 17,0 |
| 10 | 7,5 | 13,0 | Fürst |
| 20 | 13,0 | 19,0 | |
| 30 | 16,5 | Fürst | |
| Fürst in Reichweite | Welt 45 | Welt 22 | Welt 6 |

- **Warum 0,25:** Das hält das Ziel von rund 45 Welten. Der Held kommt anfangs ein halbes Stockwerk je Welt tiefer, und bis Welt 19 bringt jede Welt mindestens eine Stufe. Mit ganzen Prozentpunkten und 22 Welten bliebe gut jede zweite Welt ohne neue Stufe, dafür brächte jede Stufe zwei Stockwerke.
- **Preis der Stufen:** Er steigt. Bei gleichem Preis käme der Fürst viel früher in Reichweite.
- **100 %** erreicht der Held auf Stufe 396, also praktisch nie. Für den Fürsten reichen etwa 10 %.
- **Grenzen der Rechnung:** Nur die Energie bremst, ohne Thronkraft und Freischaltungen. Ab etwa Stockwerk 10 bremst zusätzlich der Weg: 15 Einsätze in der Hölle schaffen rund 100 bis 195 Räume, ein Stockwerk verlangt 7 bis 13. Das Ergebnis hängt stark an der ersten Welt: Endet sie in Stockwerk 2,5 oder 3,5 statt 3, kommt der Fürst in Welt 117 oder 25. Fest werden die Werte deshalb erst mit einer gespielten Welt und `werkzeuge/ueberschlag.gd`. Das Skript rechnet seit dem 26. Dezember 2026 mit diesem Schritt und vergleicht ihn mit ganzen Prozentpunkten (dritte Spalte).
- **Wo der Anteil wirkt:** auf Energie aus der Hölle und aus der Verteidigung, nicht auf Erz. Die Dauer des Rückkehr-Rituals rechnet ohne ihn ([Plan für Teil 4c](plan-teil-4c.md), Paket 2).
- **Startenergie:** 5 ab Account-Stufe 1, danach 1 je Stufe mehr, höchstens 10. Ab [T104](../tickets/T104.md) beginnt der Held ohne Energie, und die erste Heldenstufe kostet 4,6. So reicht sie schon ab Account-Stufe 1 für eine Heldenstufe, mit 1 je Account-Stufe wäre es erst ab 5 so weit. Mehr als 10 gibt es nicht, sonst beginnt ein Held mit hoher Account-Stufe weit über Stockwerk 1.
- Die übrigen alten Platzhalter für Kraft, Erz und die höchste Stufe entfallen mit dem Schalter des Kerns.

**Speichern**

- Der Account bekommt eine eigene Datei, getrennt von der Welt. Einen Spielstand der Welt mit alter Version lehnt das Spiel ab, zuletzt mit T102, und bis T110 kommen weitere Wechsel. Der Account muss sie überstehen. Seine Datei wird deshalb bei einer neuen Version umgewandelt, nie verworfen.
- Jede Welt hat eine eigene Kennung. Die Account-Datei führt die laufende Welt mit Kennung und bisher verdienten Punkten und schreibt sie bei jedem Speichern der Welt fort. Am Weltende bucht sie diese Punkte um und löscht den Eintrag. So zählt jede Welt genau einmal, auch wenn das Spiel zwischen beiden Dateien abstürzt.
- Lässt sich der Spielstand der Welt nicht laden, etwa nach einem Update, zahlt der Account den letzten Stand der Punkte aus. Die Welt ist verloren, ihr Fortschritt nicht.
- Eine unlesbare Account-Datei meldet das Spiel mit Pfad und lässt sie unverändert. Es beginnt nicht still bei Stufe 0.
- Ein Werkzeug für Tests setzt Stufe und Freischaltungen in einer eigenen Datei, wie der Schalter für Tests aus T104.

### Paket 3: Die ersten drei Freischaltungen

| Account-Stufe | Freischaltung | Wirkung | Hilft gegen |
|---|---|---|---|
| 1 | **Vorbereitete Linie** | Eine Linie eigener Wahl beginnt die Welt mit einer Mauer, Startwert Ausbaustufe 2. | frühen Fall der ersten Linie |
| 3 | **Stilles Ritual** | Einmal je Welt kommt im Rückkehr-Ritual keine Verstärkung. | Verlust großer Beute |
| 6 | **Erinnerung an die Tiefe** | Die Höllenkarte zeigt in jedem Stockwerk von Anfang an einen Raum mit wichtigem Fund. | zielloses Suchen |

- **Wert der Mauer:** Ausbaustufe 1 kostet 10 Erz, etwa so viel wie ein Einsatz heimbringt, und zwei Bautage. Das ist als Belohnung für eine ganze Welt wenig, deshalb Stufe 2 (25 Erz).
- **Wert des Stillen Rituals:** Seit T102 kostet ein Tod nur die Hälfte der getragenen Beute, es rettet also höchstens einen halben Einsatz. Es ist wohl die schwächste der drei. Wählt der Inhaber es in der Abnahme nie, wird es stärker, etwa mit einem halb so langen Ritual.
- **„Erinnerung an die Tiefe“** braucht wenig Neues: Wichtige Funde und ihre Räume legt [T103](../tickets/T103.md) aus dem Seed fest, gesehene Räume merkt sich [T107](../tickets/T107.md).
- Startenergie ist keine Freischaltung, denn sie kommt schon mit jeder Account-Stufe.
- Der Spieler wählt vor jeder Welt zwei aktive Freischaltungen. Eine echte Wahl entsteht so erst mit der dritten.
- **Vorschlag für die vierte, Account-Stufe 10: „Tiefer Einstieg“.** Eine Welt beginnt auf Wunsch einige Stockwerke tiefer. Im Plan für Teil 4c ist das ein Hebel in Reserve. Die Rechnung oben zeigt aber, dass der Weg ab etwa Stockwerk 10 bremst und jede Welt immer mehr bekannte, zu leichte Stockwerke wiederholt. Der Held beginnt dann mit den Heldenstufen für sein Startstockwerk, sonst wäre der Einstieg wertlos. Übersprungene Stockwerke bringen keine Punkte und keine Funde.
- Die übrigen vier entstehen aus den häufigsten Niederlagen in den Abschlussberichten.

### Paket 4: Rekorde und Beginn einer Welt

- **Rekorde:** tiefster Punkt nach Stockwerk und Reihe, meiste Gerettete, längste Welt und meiste geschlossene Portale. Sie stehen in der Account-Datei. Den tiefsten Punkt einer Welt führt T103.
- **Stufen des Fürsten:** Die Rekorde bei Stockwerk 8 und 15 machen den Helden zum Ärgernis und zur Bedrohung. Paket 2 speichert die Stufe, die Texte folgen mit Paket 7.
- **Beginn einer Welt:** Ein Bild zeigt Account-Stufe, Anteil, letzten Rekord und die Wahl der Freischaltungen, im Stil der neuen Oberfläche aus `spiel/hud/`. Zwei bis drei Sätze der Stimme kommen mit Paket 7 dazu.

## Gerüst

Umfang und Reihenfolge. Die Ausarbeitung folgt jeweils vor den Tickets.

- **Paket 5, Portale:** Das Schließen über Anker liefert Teil 4c, Schritt 2. Hier bleiben das Budget des Fürsten in der Anzeige und Portale hinter den Linien.
- **Paket 6, Kirche:** Bitten um Verstärkung im Spiel, Absichten der Kirche in der Prognose, sichtbare Folgen von niedrigem Rückhalt. Dabei entscheidet der Inhaber, ob Geister den Rückhalt senken.
- **Paket 7, Story:** In Version 1 läuft sie in jeder Welt gleich ab (Grundlage). Phasen I bis V mit Auslösern aus Taten, Lauschen bei jedem Durchgang durch den Thron, Sätze der Stimme, einmalige Stücke bei Rekorden. Texte entstehen vorab und stehen in Dateien mit Platzhaltern.
- **Paket 8, Prolog:** Standbilder, dann das spielbare Ende vor dem Thron. Er nutzt „Halten gegen Wellen“ und führt damit ins Spiel ein. Gespielt nur in der ersten Welt.
- **Paket 9, Endkämpfe:** Der Kampf um den Thron wird gespielt statt gewürfelt. Dazu der Kampf gegen den Fürsten in Stockwerk 21 mit Siegeln, Hochmut und Abspann. Das Bild vom Weltende nach einem Hölleneinsatz (`spiel/funde/thronkehr.gd`) ist seit T102 nicht mehr erreichbar. Hier wird es für den Sieg genutzt oder entfernt.
- **Paket 10, Weitere Inhalte:** Körperveränderungen, die zwei übrigen Kameraden, die übrigen fünf Freischaltungen.
- **Paket 11, Rahmen des Spiels:** Hauptmenü, Lautstärke, Auflösung und Vollbild. Die Pause im Einsatz mit Rückfrage vor dem Beenden ist gebaut, ihre Abnahme steht aus.

Neue Gegnerarten, Elitegegner und den Ausbau der Talente plant der [Plan für Teil 4b](plan-teil-4b.md).

## Reihenfolge

1. Pause aus Paket 11: gebaut.
2. Kern von Teil 4c mit Abnahme und Überschlagsrechnung. T102 bis T104 sind erledigt, es folgen T113 für die Talente ([Plan für Teil 4b](plan-teil-4b.md)) und T105 bis T112.
3. Paket 1, dann Paket 2, dann 4, dann 3. Nach jedem lässt sich das Spiel starten. Paket 1 kommt zuerst, weil der Account ein einheitliches Weltende braucht.
4. Abnahme des Fortschritts (unten).
5. Teil 4c, Schritt 2: Ziele der Front. Ab dann zählen Portale. Danach die Thronkraft aus Teil 4c.
6. Pakete 5 bis 10 und der Rest von Paket 11. Vorschlag: Paket 7 vor 8 und 9, denn Prolog und Endkämpfe brauchen Stimme und Texte.

**Vorschlag, Schritt 3 vor Schritt 5:** Der Plan für Teil 4c lässt nach dem Kern zuerst die Ziele der Front folgen. Sie sind der größte Brocken, und bis sie fertig sind, bliebe jede Welt ohne Fortschritt. Die Pakete 1 bis 4 sind kleiner und brauchen die Portale nicht. Der [Plan für Teil 4b](plan-teil-4b.md#reihenfolge) schlägt vor, auch Gruppen, Anführer und die erste Gabelung der Talente vor die Ziele der Front zu ziehen. Der Inhaber entscheidet über beides in T111, wo die Reihenfolge ohnehin ansteht.

## Abnahme

**Nach den Paketen 1 bis 4** spielt der Inhaber eine Welt mit dem Account-Stand, den seine Welt aus T111 gebracht hätte. Das Werkzeug für Tests trägt ihn ein. Zwei neue Welten nacheinander wären 7 bis 10 Stunden Spiel, ohne mehr zu zeigen. Dazu beginnt er eine Welt auf Account-Stufe 10 und spielt die ersten Einsätze:

- Eine verlorene Welt fühlt sich nicht umsonst an, und er will die nächste beginnen.
- Gegenüber der Welt aus T111 spürt er den Fortschritt, ohne dass die Welt leicht wird.
- Er verteidigt trotz des Risikos und hat sich mindestens einmal bewusst zurückgezogen.
- Aufgeben war nie die beste Art, Account-Erfahrung zu sammeln.
- Die Wahl der Freischaltungen ändert, wie er die Welt beginnt.

**Nach allen Paketen:** Der Held kommt mit jeder Welt tiefer, und die Befreiung eines Kameraden fühlt sich auch in späteren Welten besonders an (Umsetzungsplan, Teil 4e).

## Risiken

- **Rund 200 Stunden bis zum Fürsten:** 45 Welten zu 4 bis 5 Stunden sind 180 bis 225 Stunden bis zum ersten Versuch. Version 1 hat dafür 21 Stockwerke, drei Kameraden und wenige Gegnerarten. Das ist das größte Risiko des Plans. Vorschlag: Nach T111 stehen echte Spielzeiten fest, dann legt der Inhaber das Ziel in Stunden fest, nicht nur in Welten. Kürzere Welten oder etwa 25 statt 45 sind die Hebel, beides ändert nur Werte.
- **Kurze Welten als Trick:** Eine neue Welt nach ein bis zwei Einsätzen aufzugeben bringt etwa 13 bis 16 Punkte je Stunde, eine ganze erste Welt 14, eine Welt bis Stockwerk 10 schon 39. Der Trick lohnt sich also höchstens in den ersten Welten und kaum. Verschiebt die Abstimmung das, sinken die Punkte für Stockwerk 1 und 2.
- **Tempo über Welten:** Schon kleine Abweichungen der ersten Welt verschieben den Fürsten um Dutzende Welten. Das Ziel von rund 45 bleibt, angepasst wird der Preis der Stufen.
- **Wenig Neues spät:** Die achte Freischaltung kommt mit Stufe 26, also etwa nach Welt 27. Danach bringt eine Stufe nur noch Energie und ist kaum zu spüren, und ab etwa Welt 35 bringt nur noch jede zweite Welt eine. Fühlt sich das leer an, bekommen spätere Freischaltungen größere Abstände.
- **Verteidigung wird gemieden:** Der Tod beendet die Welt. Verteidigt der Inhaber in der Abnahme kaum noch, steigt zuerst die Energie für einen ganz gehaltenen Durchbruch.
- **Verlorene Welt durch ein Update:** Lehnt das Spiel einen alten Spielstand ab, endet diese Welt. Die Punkte bleiben (Paket 2, Speichern).

## Offene Fragen

Derzeit keine.

## Prüfungen

**Grundlage der Zahlen, 22. Dezember 2026**

- Zahlenmodell nach den bisherigen Regeln, 200 Welten, mittleres Profil, Account-Stufe 0: Ohne Einsätze dauert eine Welt 22,9 Tage mit 11.579 Geretteten, gemischt gespielt 35,9 Tage mit 14.945.
- Dieselbe Welt ohne Einsätze mit den Regeln aus T102: unverändert 22,9 Tage mit 11.579 Geretteten. Gespielte Welten kann das Modell damit nicht rechnen, denn der Bot kennt die Regeln des Kerns nicht.
- Überschlag der Welten mit den Punkten aus Paket 2. Angenommen sind Stockwerk 3 am Ende der ersten Welt, 20 Einsätze in der ersten, später bis 30 Tage mit Einsatz, und 20 Punkte aus Kamerad oder Portal in der ersten Welt, später bis 30.
- Punkte je Stunde rechnen mit 12,5 Minuten je Einsatz in der Hölle, 5 je Verteidigung und einem Fünftel dazu für die Basis.
- Welten ohne Einsätze dauern 13 bis 32 Tage, 55 % länger als das Mittel. Mit einer Schonfrist bis zum Mittel brächte bloßes Klicken im Schnitt 5 bis 7 Punkte je Welt, bei ein bis zwei Minuten je Welt.
- Bringt jede Welt genau eine Stufe, sind es mit 30 % etwa 47 Welten, passend zu Plan 4c.

**Kritische Prüfung, 22. Dezember 2026.** Geändert:

- Tage und Gerettete zählen nur an Tagen mit Einsatz statt nach einer Schonfrist.
- Die Tiefe zählt nach Reihen, damit auch eine kurze Welt etwas bringt.
- Punkte der laufenden Welt stehen schon in der Account-Datei und überstehen Absturz und Update.
- Startenergie wirkt ab der ersten Account-Stufe, die Mauer beginnt mit Ausbaustufe 2.
- „Tiefer Einstieg“ rückt von der Reserve zum Vorschlag für die vierte Freischaltung.
- Neu sind Paket 11 mit der Pause und der Vorschlag, die Pakete 1 bis 4 vor die Ziele der Front zu ziehen.
- Die Abnahme braucht eine ganze Welt statt drei.
