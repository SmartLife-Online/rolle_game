# Hellbound – Plan für Teil 4d: Einheiten, Karte und Befestigungen

> **Status:** Entwurf vom 11. Dezember 2026, vor der Prüfung durch andere LLMs und vor den Tickets. Der Plan gehört zu Teil 4d des [Umsetzungsplans](umsetzungsplan.md). Die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 5 und 10.

**Ziel:** Die Front wird eine Karte, auf der der Spieler verschiedene Einheiten baut, bewegt und auf Befestigungen setzt. Konter, Tempo und Befestigungen machen aus dem Strategie-Teil echte Entscheidungen ([Spielkonzept, Abschnitte 3, 5 und 10](spielkonzept.md#5-front-portale-und-ziel)).

## Grundlage

**Entschieden vom Inhaber am 11. Dezember 2026**
- Die Front ist eine Karte aus Orten und Wegen. Wege haben eine Länge in Spieltagen, die Bewegung läuft Tag für Tag. Die erste Karte ist fest, Karten per Seed folgen später.
- Die Schlachten bleiben eine Tagesrechnung je Ort. Einheiten sind Bildmarken, ein Kampfbericht nennt Verluste und Ursachen.
- Rollen im Dreieck: Fußvolk schlägt Schnelle, Schnelle schlagen Fernkampf, Fernkampf schlägt Fußvolk. Soldaten und Brecher sind Fußvolk, Reiter und Imps Schnelle, Bogenschützen und Hexer Fernkampf. Konter wirken weich.
- Eigene Arten im ersten Ausbau: Soldaten, Bogenschützen, Reiter, Magier, Greifenreiter, Belagerungsgeräte wie Katapulte und Priester, die Verbündete heilen.
- Der Magier ist ein schneller Fernkämpfer, teurer und zerbrechlicher als Bogenschützen, und darf auf Mauer und Turm.
- Der Greifenreiter ist ein Flieger, die vierte Rolle: am schnellsten, in Luftlinie. Nahkämpfer am Boden treffen ihn kaum, Fernkampf voll. Er klärt Heere auf und landet nur auf Türmen.
- Das Katapult ist sehr langsam, steht nur auf einer Geschützstellung und beschießt das Heer im Aufmarsch schon vor dem Sturm. Es ist stark gegen Brecher, schwach gegen Imps und im Nahkampf wehrlos.
- Dämonen an der Front sind Imps, Brecher und Hexer wie im Action-Teil. Dazu kommen ein fliegender Dämon, der über Mauern auf Fernkämpfer und Katapulte fliegt, mit Greifenreitern und Fernkampf als Konter, ein Belagerungsdämon, der Mauern und Türme aus der Ferne zerstört, mit Reitern und Katapulten als Konter, und ein Beschwörer, der jeden Tag Dämonen dazu beschwört.
- Befestigungen haben eine Stufe, einen Zustand und lassen sich reparieren, nach dem Vorbild Supremacy 1914. Auf Mauern dürfen Nah- und Fernkämpfer, auf Türme nur Fernkämpfer, Reiter auf keine.
- Einheiten ohne Platz kämpfen nach der Haltung, die der Spieler je Ort wählt: im Feld davor oder als Reserve dahinter.
- Sicht: Vor den eigenen Linien sind Größe und Mischung eines Heers grob zu sehen, genau erst nach Aufklärung. Hinter den Linien der Dämonen braucht es Aufklärung.
- Gebäude der Basis schalten Arten frei. Einheiten kosten Versorgung, besondere Arten zusätzlich Erz.
- Aus der Versorgung entstehen lebende Truppen. Gefallene aus der Hölle sind die zweite, stärkere Quelle: Der Held findet sie in manchen Räumen, in der Basis bindet der Spieler sie an eine Art, und sie kämpfen als Untote oder Geister.
- Die Truppen der Kirche bleiben vorerst eine Zahl ohne Art.
- Der Held steht nicht auf der Karte, seine Einsätze kosten ihre Tage wie bisher.
- Der Verteidigungseinsatz übernimmt nur die Mischung der Dämonen. Neue Dämonen kommen zuerst an die Front und werden im Einsatz bis zu ihrer Figur durch eine bekannte Art ersetzt.

**Vorschläge:** alles Übrige, also alle Zahlen, die Namen der Gebäude, die Konter außerhalb des Dreiecks und der genannten Fälle, die Arten aus Gefangenen, die neuen Zielwerte, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage
- Je Abschnitt rechnet die Front mit Zahlen: eigene Truppen, Truppen der Kirche, Befestigung und das Heer davor (`sim/front.gd`).
- Es gibt eine Art Einheit mit Stärke 12. Sie entsteht aus der Versorgung, kommt sofort im Abschnitt an und bleibt dort.
- Die Befestigung ist eine Zahl, mit Erz bezahlt, die täglich um 2 % verfällt.
- Je Abschnitt und Tag verliert die aktive Linie 100 / 14 × (Druck / Verteidigung) ^ 1,5 Zustandspunkte. Fällt der Zustand auf 0, fällt die Linie.
- Die Zielwerte des Zahlenmodells stehen im Umsetzungsplan, Schritt 1b, etwa 35 bis 40 Spieltage für die erste Welt beim mittleren Profil.
- Begonnen: getrennte Währungen für Basis und Held (T44), Energie aus Verteidigungseinsätzen (T45), Erz als Fund in der Hölle (T47).

## Inhalt

Zahlen und Namen sind Startwerte.

- **Karte:** Orte und Wege, fest. Die Zahlen sind die Länge eines Wegs in Tagen für langsame Einheiten. Fällt eine Linie, wird ihr Ort zum Aufmarschraum vor der nächsten. Jeder Ort hat eine Lage auf der Karte, daraus ergibt sich die Luftlinie für Flieger.

  ```text
      [Portal]          [Portal]          [Portal]
         |2                |2                |2
    (Aufmarsch 1)     (Aufmarsch 2)     (Aufmarsch 3)
         |1                |1                |1
     [A1 Linie 1]--2--[A2 Linie 1]--2--[A3 Linie 1]
         |1                |1                |1
     [A1 Linie 2]--2--[A2 Linie 2]--2--[A3 Linie 2]
            \2             |2             2/
             \----------[Basis]----------/
  ```

- **Bewegung:** Reisezeit = Länge des Wegs / Tempo der Art, aufgerundet auf ganze Tage. Wer unterwegs ist, kämpft nicht. Ein Befehl kostet keine Spielzeit. Die Bewegung läuft mit jedem Tag, auch während der Einsätze des Helden.
- **Rollen und Konter:** Eine Rolle macht gegen die Rollen, die sie schlägt, 1,5-fachen Schaden, gegen die, denen sie unterliegt, 0,67-fachen, sonst einfachen. Stehen sich gleich gemischte Truppen aus Fußvolk, Schnellen und Fernkampf gegenüber, wirken die Faktoren auf beide Seiten gleich. Das Verhältnis von Druck und Verteidigung bleibt dann wie bisher.

  | Rolle | Menschen | Dämonen | stark gegen | schwach gegen |
  |---|---|---|---|---|
  | Fußvolk | Soldaten | Brecher | Schnelle | Fernkampf. Trifft Flieger kaum (0,3-fach) |
  | Schnelle | Reiter | Imps | Fernkampf, Belagerung, Unterstützung | Fußvolk. Trifft Flieger kaum (0,3-fach) |
  | Fernkampf | Bogenschützen, Magier | Hexer | Fußvolk, Flieger | Schnelle |
  | Flieger | Greifenreiter | Flugdämon | Fernkampf, Belagerung. Greifenreiter auch Flugdämonen | – |
  | Belagerung | Katapulte | Belagerungsdämon | Befestigungen, Fußvolk. Katapulte auch Belagerungsdämonen | Schnelle |
  | Unterstützung | Priester | Beschwörer | kämpft kaum (0,5-fach gegen alle) | – |

- **Eigene Arten.** Tempo in Wegtagen je Tag. Ein Trupp hat Stärke 12 wie die bisherige Einheit.

  | Art | Rolle | Tempo | Kosten | Gebäude der Basis | Plätze |
  |---|---|---|---|---|---|
  | Soldaten | Fußvolk | 1 | Versorgung | Kaserne | Mauer |
  | Bogenschützen | Fernkampf | 1 | Versorgung | Kaserne | Mauer, Turm |
  | Reiter | Schnelle | 2 | Versorgung und Erz | Stall | keine |
  | Katapulte | Belagerung | ½ | Versorgung und Erz | Werkstatt | Geschützstellung |
  | Magier | Fernkampf | 2 | ein Gefangener aus der Hölle und Erz | Bindungskreis | Mauer, Turm |
  | Greifenreiter | Flieger | 3, Luftlinie | ein Gefangener aus der Hölle und Erz | Bindungskreis | Turm |
  | Priester | Unterstützung | 1 | ein Gefangener aus der Hölle und Erz | Bindungskreis | Mauer |

  Magier verlieren mehr als Bogenschützen, ihr Wert ist das Tempo. Priester heilen die Trupps an ihrem Ort um einen Teil der Tagesverluste. Katapulte beschießen nur von einer Geschützstellung, dort auch das Heer im Aufmarschraum, schon vor dem Sturm. Greifenreiter klären auf (unten).
- **Dämonen.** Flugdämon und Belagerungsdämon sind Arbeitsnamen. Der Fürst wählt die Mischung seiner Heere nach seiner Persönlichkeit und nach der Aufstellung, die er verzögert kennt (Spielkonzept, Abschnitt 5).

  | Art | Rolle | Tempo | Besonderheit | Im Verteidigungseinsatz |
  |---|---|---|---|---|
  | Imp | Schnelle | 2 | – | vorhanden |
  | Brecher | Fußvolk | 1 | beschädigt Befestigungen leicht | vorhanden |
  | Hexer | Fernkampf | 1 | trifft Flieger voll | vorhanden |
  | Flugdämon | Flieger | 2, Luftlinie | fliegt über Mauern auf Fernkämpfer und Katapulte | bis zur Figur als Imp |
  | Belagerungsdämon | Belagerung | ½ | beschädigt Befestigungen stark aus der Ferne | bis zur Figur als Brecher |
  | Beschwörer | Unterstützung | 1 | beschwört jeden Tag Imps in sein Heer | bis zur Figur als Hexer |

- **Befestigungen** an jeder Linie, mit den Stufen 1 bis 3:

  | Befestigung | Plätze je Stufe | Wirkung | Wer darauf darf |
  |---|---|---|---|
  | Mauer | 2 / 4 / 6 | Die Besatzung verliert weniger. Nahkampfdämonen erreichen sie erst nach dem Feld. | Soldaten, Bogenschützen, Magier, Priester |
  | Turm | 1 / 2 / 3 | Fernkampf trifft stärker, auch Flieger | Bogenschützen, Magier, Greifenreiter |
  | Geschützstellung | 1 / 2 / 3 | Nur von hier schießen Katapulte | Katapulte |

  Bau und jede weitere Stufe kosten Erz und Bautage. Der Zustand läuft von 100 bis 0, die Wirkung sinkt mit ihm. Belagerungsdämonen senken ihn stark, Brecher leicht. Reparatur kostet Erz und hebt ihn je Tag um einen festen Wert. Bei 0 ist die Befestigung zerstört, und ihre Besatzung folgt der Haltung des Orts. Fällt die Linie, sind ihre Befestigungen verloren. Die Befestigungen ersetzen `befestigung`, `befestigung_verfall_je_tag` und den Regler „Befestigen“.
- **Haltung je Ort:** Trupps ohne Platz stehen im Feld oder in der Reserve (Spielkonzept, Abschnitt 5). Im Feld treffen sie zuerst auf Nahkampfdämonen und erreichen die hinteren Dämonen, etwa Reiter die Hexer und Beschwörer. Die Reserve kämpft erst bei zerstörter Mauer oder an einem Durchbruch und senkt dort dessen Tagesverlust.
- **Gebäude der Basis:** Kaserne, Stall, Werkstatt und der Bindungskreis am Thron, jedes einmal mit Erz gebaut, ohne Stufen. Die Versorgung füllt den Vorrat wie bisher. Der Spieler wählt je Produktion die Art. Nach drei Tagen steht der Trupp in der Basis und zieht von dort über die Karte.
- **Gefangene aus der Hölle:** Sie liegen in manchen Räumen, wie das Erz (T47), und zählen als Beute. Beim Tod geht ein Teil verloren. Je mehr Linien gefallen sind, desto mehr liegen unten (Spielkonzept, Abschnitt 4). Am Bindungskreis bindet der Spieler jeden an eine Art. Das ersetzt `befreite` als Stärke, die direkt an der Front ankommt.
- **Sicht:** Genau sieht der Spieler eigene und aufgeklärte Orte. Grob sieht er Heere an Orten neben eigenen Stellungen: Größe und Mischung als Spanne, etwa „50 bis 70, vor allem Brecher“. Verborgen bleiben ohne Aufklärung die Portale und die Wege dorthin. Ein Greifenreiter klärt einen Ort auf, der danach einige Tage genau bleibt. Die Prognose rechnet mit dem, was der Spieler sieht.
- **Kirche:** Ihre Truppen bleiben eine Zahl ohne Art und zählen gegen jede Rolle einfach.
- **Strategie-Teil:** Die Karte ersetzt die Felder der Abschnitte. Einheiten und Heere sind Bildmarken. Ein gewählter Ort zeigt Befestigungen, Besatzung, Haltung, das Heer davor und die Prognose. Befehle: ziehen, Platz belegen, Haltung wählen, bauen, ausbauen, reparieren. Eine Ansicht der Basis zeigt Gebäude, Produktion und das Binden. Jeden Tag nennt ein Kampfbericht Verluste und Ursachen.
- **Verteidigungseinsatz:** Er übernimmt die Mischung des Heers am Durchbruch. Eigene Einheiten und Befestigungen zeigt er nicht.

## Zahlenmodell zuerst

Jedes Paket kommt erst in die Weltsimulation, dann ins Spiel. Die Werte, auch der Aufbau der Karte, stehen in `sim/sim_werte.gd`.
- Mit ausgewogener Mischung auf beiden Seiten und ohne die neuen Regeln rechnet die Front wie bisher. So bleibt die Eichung aus Schritt 1b erhalten.
- Der Bot lernt mit jedem Paket dazu: Arten nach der sichtbaren Mischung bauen, Plätze belegen, eine schnelle Reserve halten, Befestigungen bauen und reparieren, aufklären.
- Jede neue Regel bekommt einen Schalter für `--vergleich` (`SimWerte.schalte_ab()`), etwa `konter`, `befestigungen` und `sicht`.
- Die Zielwerte aus dem Umsetzungsplan, Schritt 1b, gelten weiter. Zwei neue als Vorschlag, sie kommen mit Paket 2 in die Tabelle dort und in `sim/lauf.gd`:
  - Konter zählen: Ein Bot, der die sichtbare Mischung kontert, überlebt im Mittel mindestens 10 % länger als einer, der nur Soldaten baut.
  - Keine Art genügt allein: Kein Bot, der nur eine Art baut, überlebt so lange wie der, der kontert.

## Reihenfolge

Aus diesen Paketen entstehen die Tickets. Nach jedem Paket lässt sich das Spiel starten.

Zahlenmodell:
1. Karte aus Orten und Wegen. Die bisherige Art zieht in Tagen über die Wege, neue Trupps beginnen in der Basis.
2. Arten, Rollen und Konter: Soldaten, Bogenschützen und Reiter gegen Imps, Brecher und Hexer. Der Fürst wählt Mischungen, der Bot kontert. Dazu die neuen Zielwerte.
3. Befestigungen mit Stufe, Zustand, Plätzen und Reparatur, dazu die Haltung je Ort.
4. Gebäude der Basis und Produktion je Art.
5. Sicht, grob und verborgen. Die Prognose rechnet mit der Sicht.
6. Katapulte und Geschützstellung, dazu der Belagerungsdämon.
7. Gefangene und Bindungskreis mit Magiern und Priestern, dazu der Beschwörer.
8. Greifenreiter, Flugdämon und ihre Flugregeln, dazu die Aufklärung.

Spiel, jedes Paket nach seinem Gegenstück im Zahlenmodell:

9. Kartenansicht im Strategie-Teil mit Bildmarken und Bewegungsbefehlen (nach 1 und 2). Der Spielstand bekommt eine neue Version. Ältere Versionen lehnt das Spiel ab (`sim/spielstand.gd`), eine laufende Welt beginnt dann neu.
10. Ansicht eines Orts: Befestigungen bauen, ausbauen und reparieren, Plätze belegen, Haltung wählen (nach 3).
11. Ansicht der Basis: Gebäude, Produktion und Binden (nach 4 und 7).
12. Kampfbericht des Tages und Sicht auf der Karte (nach 2 und 5).
13. Verteidigungseinsatz mit der Mischung des Heers (nach 2).
14. Gefangene als Fund in den Räumen der Hölle (nach 7).
15. **Inhaber:** Bilder der Einheiten und Dämonen für die Karte aus Higgsfield. Bis dahin Platzhalter von game-icons.net oder Kenney (Spielkonzept, Abschnitt 9).
16. Teil 4d abnehmen.

Figur, Animationen und Kampfverhalten der drei neuen Dämonen gehören zu Teil 4b (Umsetzungsplan, Teile 4b und 4c).

## Nicht enthalten

Der Held auf der Karte, Arten und Befestigungen der Kirche, eigene Einheiten im Action-Teil, Karten per Seed, Gelände, Stufen der Gebäude in der Basis, Erfahrung und Zusammenlegen von Trupps, Kameraden und Offiziere als Einheiten (Teil 4e, Punkte 7 und 8) und die Wirkung von Untoten auf den Rückhalt der Kirche.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Eine Aufstellung, die die Mischung der Dämonen kontert, hält spürbar besser als eine, die es nicht tut, und der Kampfbericht nennt den Grund.
- Schnelle Einheiten erreichen einen bedrohten Abschnitt rechtzeitig, langsame müssen vorher dort stehen, und das ist eine Entscheidung.
- Welche Befestigung wo steht und wer auf ihr steht, ändert den Ausgang.
- Aufklärung lohnt sich mindestens einmal je Welt.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.
- Die Zeit im Strategie-Teil ist gemessen (T28) und gegen die Annahme aus Schritt 1b beurteilt, dass auf ihn etwa 20 % der Spielzeit entfallen.

## Risiken

- Viele neue Stellschrauben im Zahlenmodell. Spielt der Bot sie schlecht, sagen die Zielwerte wenig. Deshalb kommt jede Regel einzeln und mit Schalter.
- Mehr Bedienung kostet Zeit im Strategie-Teil. Die erste Welt liegt nach der Schätzung schon bei bis zu 4,4 Stunden (Spielkonzept, Abschnitt 7).
- Der Flugdämon passt nicht auf das gemeinsame menschenähnliche Skelett und braucht eigene Animationen (Spielkonzept, Abschnitt 9).

## Offene Fragen

Entscheidungen des Inhabers:
1. Kämpfen die Gefangenen als Untote oder als Geister (Spielkonzept, Abschnitt 12)?
2. Werden Gefangene nur zu Magiern, Greifenreitern und Priestern gebunden oder auch zu anderen Arten? Vorschlag: nur zu diesen drei, damit beide Quellen eigene Arten haben.
3. Senken Untote oder Geister den Rückhalt der Kirche? Entschieden wird das mit dem Ausbau der Kirche (Umsetzungsplan, Teil 4e, Punkt 2).

Regeln, vor Paket 2 zu klären:

4. Was entscheidet über den Fall einer Linie? Heute fällt sie, wenn ihr Zustand 0 erreicht. Neu kommen die Stärke der Trupps und der Zustand der Befestigungen dazu. Vorschlag: Der Zustand der Linie bleibt das Maß des Haltens. Trupps und Befestigungen wirken über die Verteidigung auf ihn, Trupps verlieren Stärke wie heute durch Verschleiß.
5. Verlieren Dämonen in der Schlacht Stärke? Heute ist der Grunddruck fest, nur Stürme enden nach einigen Tagen. Vorschlag: Der Grunddruck bekommt eine Mischung und bleibt sonst, wie er ist. Heere im Aufmarsch verlieren Stärke durch Katapulte und im Sturm.
6. Wie hängen Durchbruch und zerstörte Mauer zusammen? Vorschlag: Der Durchbruch bleibt, wie er ist (Spielkonzept, Abschnitt 4). Ist die Mauer zerstört, steigt seine Chance.
7. Darf der Spieler in Abschnitten der Kirche Befestigungen bauen? Vorschlag: ja, mit eigenem Erz. Die Kirche baut selbst nicht.

Weitere Fragen:

8. Neue Trupps beginnen in der Basis und brauchen Tage bis zur Front, heute kommen sie sofort an. Das schwächt die Front etwas. Vorschlag: so lassen, das Zahlenmodell zeigt, ob die Versorgung dafür steigen muss.
9. Kosten Trupps laufend etwas? Vorschlag: nein, der Verschleiß begrenzt ihre Zahl wie heute.
10. Wie wächst ein Heer mit Beschwörer nicht ohne Ende? Vorschlag: Er beschwört bis zu einer Obergrenze je Heer, und Reiter im Feld treffen ihn stark. Vor Paket 7 zu klären.
11. Wie heißen die Priester? Priester stehen in der Story für die Kirche, die dämonische Energie verbietet. Vorschlag: Der Name folgt mit der Frage Untote oder Geister. Vor Paket 7 zu klären.
