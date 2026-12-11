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
- Normale Einheiten sind Menschen, die der Held in der Menschenwelt für sich gewinnt. Dörfer, Städte und besondere Orte wie Kloster, Gestüt, Magierschule und Greifenhorst stehen als Siedlungen auf der Karte. Jede hat eine Gesinnung zum Helden. Schutz und Gerettete heben sie. Fällt die Linie davor, ist die Siedlung verloren.
- Gewonnene Siedlungen ersetzen die Gebäude der Basis: Dörfer und Städte liefern Soldaten und Bogenschützen, Gestüte Reiter, Klöster Priester, Magierschulen Magier und Greifenhorste Greifenreiter. Nur Katapulte baut eine Werkstatt der Basis mit Erz.
- Die Versorgung bleibt eine einzige Größe. Sie kommt nur aus gewonnenen Siedlungen hinter gehaltenen Linien, je nach Gesinnung mehr oder weniger. Jede Einheit kostet Versorgung, besondere Arten zusätzlich Erz.
- Der Held darf auch Siedlungen in Abschnitten der Kirche gewinnen. Das kostet Rückhalt, weil er ihr die Menschen abwirbt.
- Geister sind nur besondere Einheiten: Offiziere, die einen Ort führen, und sehr selten benannte Helden der Nachhut mit eigener Fähigkeit. Der Held befreit sie aus Ketten in der Hölle. Fällt ein Geist, ziehen ihn die Dämonen zurück in Ketten, und der Held kann ihn erneut befreien.
- Gewöhnliche Gefangene kehren lebend zurück und zählen als gewonnene Menschen. Je mehr Linien gefallen sind, desto mehr liegen in der Hölle (Spielkonzept, Abschnitt 4).
- Die Truppen der Kirche bleiben vorerst eine Zahl ohne Art.
- Der Held steht nicht auf der Karte, seine Einsätze kosten ihre Tage wie bisher.
- Der Verteidigungseinsatz übernimmt nur die Mischung der Dämonen. Neue Dämonen kommen zuerst an die Front und werden im Einsatz bis zu ihrer Figur durch eine bekannte Art ersetzt.

**Vorschläge:** alles Übrige, also alle Zahlen, die Lage der Siedlungen, die Herkunft der Offiziere, die Konter außerhalb des Dreiecks und der genannten Fälle, die neuen Zielwerte, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage
- Je Abschnitt rechnet die Front mit Zahlen: eigene Truppen, Truppen der Kirche, Befestigung und das Heer davor (`sim/front.gd`).
- Es gibt eine Art Einheit mit Stärke 12. Sie entsteht aus der Versorgung, kommt sofort im Abschnitt an und bleibt dort.
- Die Befestigung ist eine Zahl, mit Erz bezahlt, die täglich um 2 % verfällt.
- Je Abschnitt und Tag verliert die aktive Linie 100 / 14 × (Druck / Verteidigung) ^ 1,5 Zustandspunkte. Fällt der Zustand auf 0, fällt die Linie.
- Die Zielwerte des Zahlenmodells stehen im Umsetzungsplan, Schritt 1b, etwa 35 bis 40 Spieltage für die erste Welt beim mittleren Profil.
- Begonnen: getrennte Währungen für Basis und Held (T44), Energie aus Verteidigungseinsätzen (T45), Erz als Fund in der Hölle (T47).

## Inhalt

Zahlen und Namen sind Startwerte.

- **Karte:** Orte und Wege, fest. Die Zahlen sind die Länge eines Wegs in Tagen für langsame Einheiten. Fällt eine Linie, wird ihr Ort zum Aufmarschraum vor der nächsten. Jeder Ort hat eine Lage auf der Karte, daraus ergibt sich die Luftlinie für Flieger. Hinter jeder Linie liegt eine Siedlung (in Klammern).

  ```text
      [Portal]          [Portal]          [Portal]
         |2                |2                |2
    (Aufmarsch 1)     (Aufmarsch 2)     (Aufmarsch 3)
         |1                |1                |1
     [A1 Linie 1]--2--[A2 Linie 1]--2--[A3 Linie 1]
         |1 (Gestüt)       |1 (Dorf)         |1 (Magierschule)
     [A1 Linie 2]--2--[A2 Linie 2]--2--[A3 Linie 2]
         | (Stadt)         | (Kloster)       | (Greifenhorst)
          \2               |2              2/
           \------------[Basis]------------/
                    Werkstatt, Thron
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

  | Art | Rolle | Tempo | Kosten | Herkunft | Plätze |
  |---|---|---|---|---|---|
  | Soldaten | Fußvolk | 1 | Versorgung | Dorf, Stadt | Mauer |
  | Bogenschützen | Fernkampf | 1 | Versorgung | Dorf, Stadt | Mauer, Turm |
  | Reiter | Schnelle | 2 | Versorgung und Erz | Gestüt | keine |
  | Katapulte | Belagerung | ½ | Versorgung und Erz | Werkstatt der Basis | Geschützstellung |
  | Magier | Fernkampf | 2 | Versorgung und Erz | Magierschule | Mauer, Turm |
  | Greifenreiter | Flieger | 3, Luftlinie | Versorgung und Erz | Greifenhorst | Turm |
  | Priester | Unterstützung | 1 | Versorgung und Erz | Kloster | Mauer |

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
- **Siedlungen und Versorgung:** Jede Siedlung hat eine Gesinnung von 0 bis 100, ab 50 ist sie gewonnen. Zu Beginn sind die Siedlungen im Abschnitt des Spielers gewonnen, die der Kirche nicht. Solange die Linie davor hält, steigt die Gesinnung langsam, ein Durchbruch im Abschnitt senkt sie. Gerettete siedeln sich in der nächsten Siedlung hinter der aktiven Linie an und heben ihre Gesinnung. Jede gewonnene Siedlung füllt den gemeinsamen Vorrat der Versorgung, mit höherer Gesinnung mehr. Kippt eine Siedlung der Kirche zum Helden, sinkt der Rückhalt einmal.
- **Produktion:** Der Spieler wählt je Produktion eine Art, die eine gewonnene Siedlung liefert. Nach drei Tagen steht der Trupp in dieser Siedlung und zieht von dort über die Karte. Katapulte entstehen in der Werkstatt der Basis, die einmal Erz kostet.
- **Geister:** Sie kommen bei der Rückkehr des Helden am Thron an und ziehen von dort über die Karte, mit Tempo 2.
  - Ein **Offizier** führt einen Ort: Alle Trupps dort kämpfen stärker, er selbst kämpft kaum und braucht keinen Platz. Höchstens einer je Ort. Offiziere sind gefallene Anführer der Menschen.
  - Ein **Held der Nachhut** ist sehr selten, benannt und kämpft selbst wie ein starker Trupp mit eigener Fähigkeit, etwa durch Mauern gehen oder Furcht verbreiten. Er ersetzt den seltenen Offizier der Nachhut aus dem Spielkonzept, Abschnitt 4.
  - Fällt ein Geist, liegt er wieder in Ketten. Bei einem der nächsten Funde in der Hölle ist er es bevorzugt.
- **Gefangene aus der Hölle:** Gewöhnliche Gefangene liegen in manchen Räumen, wie das Erz (T47), Geister sehr selten. Beide zählen als Beute, beim Tod geht ein Teil verloren. Bei der Rückkehr kommen gewöhnliche Gefangene als gewonnene Menschen in den Vorrat der Versorgung. Das ersetzt `befreite` als Stärke, die direkt an der Front ankommt.
- **Sicht:** Genau sieht der Spieler eigene und aufgeklärte Orte. Grob sieht er Heere an Orten neben eigenen Stellungen: Größe und Mischung als Spanne, etwa „50 bis 70, vor allem Brecher“. Verborgen bleiben ohne Aufklärung die Portale und die Wege dorthin. Ein Greifenreiter klärt einen Ort auf, der danach einige Tage genau bleibt. Die Prognose rechnet mit dem, was der Spieler sieht.
- **Kirche:** Ihre Truppen bleiben eine Zahl ohne Art und zählen gegen jede Rolle einfach.
- **Strategie-Teil:** Die Karte ersetzt die Felder der Abschnitte. Einheiten und Heere sind Bildmarken. Ein gewählter Ort zeigt Befestigungen, Besatzung, Haltung, das Heer davor und die Prognose. Befehle: ziehen, Platz belegen, Haltung wählen, bauen, ausbauen, reparieren. Eine eigene Ansicht zeigt die Siedlungen mit Gesinnung, die Produktion und die Geister. Jeden Tag nennt ein Kampfbericht Verluste und Ursachen.
- **Verteidigungseinsatz:** Er übernimmt die Mischung des Heers am Durchbruch. Eigene Einheiten und Befestigungen zeigt er nicht.

## Zahlenmodell zuerst

Jedes Paket kommt erst in die Weltsimulation, dann ins Spiel. Die Werte, auch der Aufbau der Karte, stehen in `sim/sim_werte.gd`.
- Mit ausgewogener Mischung auf beiden Seiten und ohne die neuen Regeln rechnet die Front wie bisher. So bleibt die Eichung aus Schritt 1b erhalten.
- Zu Beginn einer Welt liefern die gewonnenen Siedlungen so viel Versorgung wie heute alle drei Abschnitte zusammen, 12 je Tag. Sonst verschiebt schon Paket 4 die Zielwerte.
- Der Bot lernt mit jedem Paket dazu: Arten nach der sichtbaren Mischung bauen, Plätze belegen, eine schnelle Reserve halten, Befestigungen bauen und reparieren, Siedlungen schützen, Geister einsetzen, aufklären.
- Jede neue Regel bekommt einen Schalter für `--vergleich` (`SimWerte.schalte_ab()`), etwa `konter`, `befestigungen`, `siedlungen`, `geister` und `sicht`.
- Die Zielwerte aus dem Umsetzungsplan, Schritt 1b, gelten weiter. Zwei neue als Vorschlag, sie kommen mit Paket 2 in die Tabelle dort und in `sim/lauf.gd`:
  - Konter zählen: Ein Bot, der die sichtbare Mischung kontert, überlebt im Mittel mindestens 10 % länger als einer, der nur Soldaten baut.
  - Keine Art genügt allein: Kein Bot, der nur eine Art baut, überlebt so lange wie der, der kontert.

## Reihenfolge

Aus diesen Paketen entstehen die Tickets. Nach jedem Paket lässt sich das Spiel starten.

Zahlenmodell:
1. Karte aus Orten und Wegen. Die bisherige Art zieht in Tagen über die Wege, neue Trupps beginnen in der Basis.
2. Arten, Rollen und Konter: Soldaten, Bogenschützen und Reiter gegen Imps, Brecher und Hexer. Der Fürst wählt Mischungen, der Bot kontert. Dazu die neuen Zielwerte.
3. Befestigungen mit Stufe, Zustand, Plätzen und Reparatur, dazu die Haltung je Ort.
4. Siedlungen mit Gesinnung: Versorgung aus gewonnenen Siedlungen, Produktion je Art nach Herkunft, Rückhalt für Siedlungen der Kirche.
5. Sicht, grob und verborgen. Die Prognose rechnet mit der Sicht.
6. Katapulte mit Werkstatt und Geschützstellung, dazu der Belagerungsdämon.
7. Magier und Priester mit Magierschule und Kloster, dazu der Beschwörer.
8. Greifenreiter mit Greifenhorst, Flugdämon und ihre Flugregeln, dazu die Aufklärung.
9. Gefangene und Geister: Gewöhnliche Gefangene zählen als gewonnen, dazu Offiziere und Helden der Nachhut. Ein gefallener Geist liegt wieder in Ketten.

Spiel, jedes Paket nach seinem Gegenstück im Zahlenmodell:

10. Kartenansicht im Strategie-Teil mit Bildmarken und Bewegungsbefehlen (nach 1 und 2). Der Spielstand bekommt eine neue Version. Ältere Versionen lehnt das Spiel ab (`sim/spielstand.gd`), eine laufende Welt beginnt dann neu.
11. Ansicht eines Orts: Befestigungen bauen, ausbauen und reparieren, Plätze belegen, Haltung wählen (nach 3).
12. Ansicht der Siedlungen mit Gesinnung und Produktion (nach 4).
13. Kampfbericht des Tages und Sicht auf der Karte (nach 2 und 5).
14. Verteidigungseinsatz mit der Mischung des Heers (nach 2).
15. Gefangene und Geister als Fund in den Räumen der Hölle, Geister auf der Karte (nach 9).
16. **Inhaber:** Bilder der Einheiten, Geister und Dämonen für die Karte aus Higgsfield. Bis dahin Platzhalter von game-icons.net oder Kenney (Spielkonzept, Abschnitt 9).
17. Teil 4d abnehmen.

Figur, Animationen und Kampfverhalten der drei neuen Dämonen gehören zu Teil 4b (Umsetzungsplan, Teile 4b und 4c).

## Nicht enthalten

Der Held auf der Karte, Arten und Befestigungen der Kirche, eigene Einheiten im Action-Teil, Karten per Seed, Gelände, Ausbau von Siedlungen, Hilfe mit Erz und Einsätze des Helden, um Siedlungen zu gewinnen, Erfahrung und Zusammenlegen von Trupps, Kameraden als Einheiten (Teil 4e, Punkt 7) und die Wirkung von Geistern auf den Rückhalt der Kirche.

## Abnahme

Der Inhaber spielt mindestens eine Welt:
- Eine Aufstellung, die die Mischung der Dämonen kontert, hält spürbar besser als eine, die es nicht tut, und der Kampfbericht nennt den Grund.
- Schnelle Einheiten erreichen einen bedrohten Abschnitt rechtzeitig, langsame müssen vorher dort stehen, und das ist eine Entscheidung.
- Welche Befestigung wo steht und wer auf ihr steht, ändert den Ausgang.
- Eine Siedlung zu halten oder zu gewinnen ist ein eigener Grund, Truppen an einen Ort zu stellen.
- Wo ein Offizier oder Held der Nachhut steht, ändert den Ausgang.
- Aufklärung lohnt sich mindestens einmal je Welt.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.
- Die Zeit im Strategie-Teil ist gemessen (T28) und gegen die Annahme aus Schritt 1b beurteilt, dass auf ihn etwa 20 % der Spielzeit entfallen.

## Risiken

- Viele neue Stellschrauben im Zahlenmodell. Spielt der Bot sie schlecht, sagen die Zielwerte wenig. Deshalb kommt jede Regel einzeln und mit Schalter.
- Mehr Bedienung kostet Zeit im Strategie-Teil. Die erste Welt liegt nach der Schätzung schon bei bis zu 4,4 Stunden (Spielkonzept, Abschnitt 7).
- Der Flugdämon passt nicht auf das gemeinsame menschenähnliche Skelett und braucht eigene Animationen (Spielkonzept, Abschnitt 9).

## Offene Fragen

Entscheidung des Inhabers:
1. Senken Geister den Rückhalt der Kirche? Entschieden wird das mit dem Ausbau der Kirche (Umsetzungsplan, Teil 4e, Punkt 2).

Regeln, vor Paket 2 zu klären:

2. Was entscheidet über den Fall einer Linie? Heute fällt sie, wenn ihr Zustand 0 erreicht. Neu kommen die Stärke der Trupps und der Zustand der Befestigungen dazu. Vorschlag: Der Zustand der Linie bleibt das Maß des Haltens. Trupps und Befestigungen wirken über die Verteidigung auf ihn, Trupps verlieren Stärke wie heute durch Verschleiß.
3. Verlieren Dämonen in der Schlacht Stärke? Heute ist der Grunddruck fest, nur Stürme enden nach einigen Tagen. Vorschlag: Der Grunddruck bekommt eine Mischung und bleibt sonst, wie er ist. Heere im Aufmarsch verlieren Stärke durch Katapulte und im Sturm.
4. Wie hängen Durchbruch und zerstörte Mauer zusammen? Vorschlag: Der Durchbruch bleibt, wie er ist (Spielkonzept, Abschnitt 4). Ist die Mauer zerstört, steigt seine Chance.
5. Darf der Spieler in Abschnitten der Kirche Befestigungen bauen? Vorschlag: ja, mit eigenem Erz. Die Kirche baut selbst nicht.

Siedlungen, vor Paket 4 zu klären:

6. Welche Siedlungen sind zu Beginn gewonnen? Vorschlag: nur die im Abschnitt des Spielers, die dafür die ganze Versorgung zu Beginn liefern (oben). Jede Siedlung der Kirche bringt dann zusätzlichen Nachschub und kostet Rückhalt.
7. Wo liegen die besonderen Siedlungen? Vorschlag wie auf der Karte: Reiter kommen aus dem eigenen Abschnitt, Priester, Magier und Greifenreiter aus Abschnitten der Kirche. So kostet jede besondere Art außer den Reitern zuerst Rückhalt.

Weitere Fragen:

8. Neue Trupps beginnen in ihrer Siedlung oder in der Basis und brauchen Tage bis zur Front, heute kommen sie sofort an. Das schwächt die Front etwas. Vorschlag: so lassen, das Zahlenmodell zeigt, ob die Versorgung dafür steigen muss.
9. Kosten Trupps laufend etwas? Vorschlag: nein, der Verschleiß begrenzt ihre Zahl wie heute.
10. Wie wächst ein Heer mit Beschwörer nicht ohne Ende? Vorschlag: Er beschwört bis zu einer Obergrenze je Heer, und Reiter im Feld treffen ihn stark. Vor Paket 7 zu klären.
11. Welche Fähigkeiten haben die Helden der Nachhut, und wie viele gibt es? Vorschlag: drei Helden mit je einer Fähigkeit, die Regeln der Tagesschlacht nutzen, etwa durch Mauern gehen oder Furcht, die Heere schwächt. Vor Paket 9 zu klären.
