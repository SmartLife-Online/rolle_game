# Hellbound – Plan für Teil 4d: Einheiten, Karte und Befestigungen

> **Status:** Entwurf vom 11. Dezember 2026, nach der ersten Prüfung (unten unter „Prüfungen“) und vor den Tickets. Der Plan gehört zu Teil 4d des [Umsetzungsplans](umsetzungsplan.md). Die Entscheidungen des Inhabers stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 5 und 10.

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
- Sicht: Vor den Linien sind Größe und Mischung eines Heers grob zu sehen, genau erst nach Aufklärung. Hinter den Linien der Dämonen braucht es Aufklärung.
- Normale Einheiten sind Menschen, die der Held in der Menschenwelt für sich gewinnt. Dörfer, Städte und besondere Orte wie Kloster, Gestüt, Magierschule und Greifenhorst stehen als Siedlungen auf der Karte. Jede hat eine Gesinnung zum Helden. Schutz und Gerettete heben sie. Fällt die Linie davor, ist die Siedlung verloren.
- Gewonnene Siedlungen ersetzen die Gebäude der Basis: Dörfer und Städte liefern Soldaten und Bogenschützen, Gestüte Reiter, Klöster Priester, Magierschulen Magier und Greifenhorste Greifenreiter. Nur Katapulte baut eine Werkstatt der Basis mit Erz.
- Die Versorgung bleibt eine einzige Größe. Sie kommt nur aus gewonnenen Siedlungen hinter gehaltenen Linien, je nach Gesinnung mehr oder weniger. Jede Einheit kostet Versorgung, besondere Arten zusätzlich Erz.
- Der Held darf auch Siedlungen in Abschnitten der Kirche gewinnen. Das kostet Rückhalt, weil er ihr die Menschen abwirbt.
- Geister sind nur besondere Einheiten: Offiziere, die einen Ort führen, und sehr selten benannte Helden der Nachhut mit eigener Fähigkeit. Der Held befreit sie aus Ketten in der Hölle. Fällt ein Geist, ziehen ihn die Dämonen zurück in Ketten, und der Held kann ihn erneut befreien.
- Gewöhnliche Gefangene kehren lebend zurück und zählen als gewonnene Menschen. Je mehr Linien gefallen sind, desto mehr liegen in der Hölle (Spielkonzept, Abschnitt 4).
- Die Truppen der Kirche bleiben vorerst eine Zahl ohne Art.
- Der Held steht nicht auf der Karte, seine Einsätze kosten ihre Tage wie bisher.
- Der Verteidigungseinsatz übernimmt nur die Mischung der Dämonen. Neue Dämonen kommen zuerst an die Front und werden im Einsatz bis zu ihrer Figur durch eine bekannte Art ersetzt.

**Vorschläge:** alles Übrige, also alle Zahlen, die Rechenregeln, die Lage der Siedlungen, die Herkunft der Offiziere, die Konter außerhalb des Dreiecks, die neuen Zielwerte, die Teilung in Kern und Ausbau, die Reihenfolge und die Vorschläge zu den offenen Fragen.

## Ausgangslage
- Je Abschnitt rechnet die Front mit Zahlen: eigene Truppen, Truppen der Kirche, Befestigung und das Heer davor (`sim/front.gd`).
- Je Abschnitt und Tag verliert die aktive Linie 100 / 14 × (Druck / Verteidigung) ^ 1,5 Zustandspunkte. Fällt der Zustand auf 0, fällt die Linie. Dabei gehen ein Viertel der eigenen Truppen und die ganze Befestigung verloren.
- Es gibt eine Art Einheit mit Stärke 12. Sie entsteht aus je 40 Versorgung, kommt sofort im Abschnitt an und bleibt dort. Die Versorgung beträgt zu Beginn 12 je Tag, aus allen drei Abschnitten. Je Welt entstehen so nur etwa 13 neue Einheiten, gegen 100 Starttruppen des Spielers und 200 der Kirche.
- Die Befestigung ist eine Zahl, mit Erz bezahlt, die täglich um 2 % verfällt.
- Die Zielwerte aus Schritt 1b sind schon vor Teil 4d zum Teil verfehlt: Die erste Welt dauert 42,7 bis 43,2 statt 35 bis 40 Spieltage, und die Siegquoten des starken Profils liegen über dem Ziel ([Ergebnisse](ergebnisse-zahlenmodell.md), T45).
- Erledigt: getrennte Währungen für Basis und Held (T44), Energie aus Verteidigungseinsätzen (T45), Erz als Fund in der Hölle (T47).

## Inhalt

Zahlen und Namen sind Startwerte. Teil 4d entsteht in zwei Stufen. Der **Kern** enthält die drei Rollen des Dreiecks, die Mauer, die Siedlungen des eigenen Abschnitts und die Offiziere. Der **Ausbau** bringt die übrigen Arten, Turm und Geschützstellung, die Gesinnung und die Helden der Nachhut. Was nur zum Ausbau gehört, ist markiert.

- **Karte:** Orte und Wege, fest. Die Zahlen sind die Länge eines Wegs in Wegtagen. Neben jeder Linie stehen die Siedlungen hinter ihr, je einen Wegtag entfernt. Fällt eine Linie, wird ihr Ort zum Aufmarschraum vor der nächsten. Jeder Ort hat eine Lage auf der Karte, daraus ergibt sich die Luftlinie für Flieger (Ausbau).

  ```text
         [Portal]               [Portal]               [Portal]
            |2                     |2                     |2
       (Aufmarsch 1)          (Aufmarsch 2)          (Aufmarsch 3)
            |1                     |1                     |1
        [A1 Linie 1]-----2-----[A2 Linie 1]-----2-----[A3 Linie 1]
     Dorf, Gestüt |1             Dorf |1        Magierschule |1
        [A1 Linie 2]-----2-----[A2 Linie 2]-----2-----[A3 Linie 2]
            Stadt  \2         Kloster |2       Greifenhorst /2
                    \---------------[Basis]---------------/
                                Werkstatt, Thron
  ```

- **Bewegung:** Reisezeit = Länge des ganzen Wegs / Tempo der Art, aufgerundet auf ganze Tage. Von der Basis zur Linie 1 eines Abschnitts sind es 3 Wegtage: Soldaten brauchen 3 Tage, Reiter 2, Katapulte 6. Wer unterwegs ist, kämpft nicht. Ein Befehl kostet keine Spielzeit und kann alle Trupps eines Orts zugleich ziehen lassen. Die Bewegung läuft mit jedem Tag weiter, auch während der Einsätze des Helden. Im Kern sammeln sich die Heere der Dämonen wie heute im Aufmarschraum, über die Karte ziehen Dämonen erst im Ausbau.
- **Rollen und Konter:** Eine Rolle macht gegen die Rollen, die sie schlägt, 1,5-fachen Schaden, gegen die, denen sie unterliegt, 0,67-fachen, sonst einfachen. Im Dreieck werden die drei Faktoren durch ihren Mittelwert (1,06) geteilt, damit eine ausgewogene Truppe genau einfach zählt. Im Kern gibt es nur das Dreieck.

  | Rolle | Menschen | Dämonen | stark gegen | schwach gegen |
  |---|---|---|---|---|
  | Fußvolk | Soldaten | Brecher | Schnelle | Fernkampf. Trifft Flieger kaum (0,3-fach) |
  | Schnelle | Reiter | Imps | Fernkampf, Belagerung, Unterstützung | Fußvolk. Trifft Flieger kaum (0,3-fach) |
  | Fernkampf | Bogenschützen, Magier | Hexer | Fußvolk, Flieger | Schnelle |
  | Flieger (Ausbau) | Greifenreiter | Flugdämon | Belagerung, Greifenreiter auch Flugdämonen. Fliegt über Feld und Mauer direkt zu Fernkampf und Belagerung | Fernkampf |
  | Belagerung (Ausbau) | Katapulte | Belagerungsdämon | Befestigungen, Fußvolk, Katapulte auch Belagerungsdämonen | Schnelle |
  | Unterstützung (Ausbau) | Priester | Beschwörer | kämpft kaum (0,5-fach gegen alle) | Schnelle |

- **Rechenregel der Konter:** Je Ort zählt jeder eigene Trupp in der Verteidigung mit dem Faktor seiner Rolle gegen die Mischung der Dämonen dort, gemittelt nach ihren Anteilen. Seinen Verschleiß verändert ebenso der Faktor der Dämonen gegen seine Rolle. Truppen der Kirche, Mauer und Held zählen einfach, der Druck bleibt, wie er ist. Ist eine Seite ausgewogen gemischt, zählt die eigene Truppe zusammen einfach, und die Front rechnet wie bisher. Jeder Trupp zählt für sich, damit ein weiterer Trupp die Verteidigung nie senkt, auch ein unterlegener nicht. Beispiel gegen ein Heer aus 60 % Brechern und je 20 % Imps und Hexern: Bogenschützen zählen 1,17-fach, Soldaten 0,98-fach, Reiter 0,85-fach.
- **Mischung der Dämonen:** Jedes Heer hat eine Leitrolle, im Mittel 60 % des Heers, der Rest verteilt sich auf die übrigen Rollen. Das gilt auch für den Grunddruck eines Abschnitts. Der Fürst wählt die Leitrolle je Abschnitt mit jedem Schub neu, nach seiner Persönlichkeit: Der aggressive bevorzugt Brecher, der geduldige Hexer, und der listige kontert die größte Rolle des Spielers an diesem Ort, wie er sie mit seiner Verzögerung von zwei Tagen kennt. So lohnt es, den Fürsten zu lesen, eine einmal gefundene Antwort trägt nicht in jeder Welt, und gegen den listigen Fürsten helfen eine ausgewogene Truppe oder eine Finte.
- **Eigene Arten.** Tempo in Wegtagen je Tag. Ein Trupp hat Stärke 12 wie die bisherige Einheit. Die 100 Starttruppen des Spielers sind zu gleichen Teilen Soldaten, Bogenschützen und Reiter. Trupps kosten keinen Unterhalt, der Verschleiß begrenzt ihre Zahl wie heute.

  | Art | Rolle | Tempo | Kosten | Herkunft | Plätze | Stufe |
  |---|---|---|---|---|---|---|
  | Soldaten | Fußvolk | 1 | Versorgung | Dorf, Stadt | Mauer | Kern |
  | Bogenschützen | Fernkampf | 1 | Versorgung | Dorf, Stadt | Mauer, Turm | Kern |
  | Reiter | Schnelle | 2 | Versorgung und Erz | Gestüt | keine | Kern |
  | Katapulte | Belagerung | ½ | Versorgung und Erz | Werkstatt der Basis | Geschützstellung | Ausbau |
  | Magier | Fernkampf | 2 | Versorgung und Erz | Magierschule | Mauer, Turm | Ausbau |
  | Greifenreiter | Flieger | 3, Luftlinie | Versorgung und Erz | Greifenhorst | Turm | Ausbau |
  | Priester | Unterstützung | 1 | Versorgung und Erz | Kloster | Mauer | Ausbau |

  Magier tragen doppelten Verschleiß, ihr Wert ist das Tempo. Priester senken den Verschleiß der Trupps an ihrem Ort um einen Teil. Katapulte beschießen von einer Geschützstellung das Heer im Aufmarschraum schon vor dem Sturm und senken seine Stärke. Greifenreiter klären auf (unten).
- **Dämonen.** Flugdämon und Belagerungsdämon sind Arbeitsnamen.

  | Art | Rolle | Tempo | Besonderheit | Im Verteidigungseinsatz | Stufe |
  |---|---|---|---|---|---|
  | Imp | Schnelle | 2 | – | vorhanden | Kern |
  | Brecher | Fußvolk | 1 | beschädigt Befestigungen leicht | vorhanden | Kern |
  | Hexer | Fernkampf | 1 | trifft Flieger voll | vorhanden | Kern |
  | Flugdämon | Flieger | 2, Luftlinie | fliegt über Mauern auf Fernkämpfer und Katapulte | bis zur Figur als Imp | Ausbau |
  | Belagerungsdämon | Belagerung | ½ | beschädigt Befestigungen stark aus der Ferne | bis zur Figur als Brecher | Ausbau |
  | Beschwörer | Unterstützung | 1 | beschwört jeden Tag Imps in sein Heer, bis zu einer Obergrenze | bis zur Figur als Hexer | Ausbau |

- **Befestigungen** an jeder Linie, mit den Stufen 1 bis 3. Sie ersetzen `befestigung`, `befestigung_verfall_je_tag` und den Regler „Befestigen“.

  | Befestigung | Plätze je Stufe | Wirkung | Wer darauf darf | Stufe |
  |---|---|---|---|---|
  | Mauer | 2 / 4 / 6 | Verteidigung 20 / 35 / 50 × Zustand / 100, wie heute die Befestigung. Die Besatzung trägt halben Verschleiß. | Soldaten, Bogenschützen, Magier, Priester | Kern |
  | Turm | 1 / 2 / 3 | Fernkampf auf ihm trifft stärker, auch Flieger | Bogenschützen, Magier, Greifenreiter | Ausbau, mit den Greifenreitern |
  | Geschützstellung | 1 / 2 / 3 | Nur von hier schießen Katapulte | Katapulte | Ausbau, mit den Katapulten |

  Bau und jede weitere Stufe kosten Erz und Bautage. Der Zustand läuft von 100 bis 0. Brecher senken ihn mit ihrem Anteil am Druck, Belagerungsdämonen stark. Das ersetzt den Verfall. Die Reparatur läuft von selbst, solange Erz da ist, und hebt den Zustand je Tag um einen festen Wert. Der Spieler kann sie je Ort abschalten. Ankommende Trupps belegen freie Plätze von selbst, Fernkampf zuerst, und der Spieler kann sie tauschen. Bei 0 ist die Befestigung zerstört, ihre Verteidigung entfällt, und ihre Besatzung folgt der Haltung des Orts. Der Spieler darf auch an Linien der Kirche bauen, mit eigenem Erz. Die Plätze gehören seinen Trupps, die Verteidigung der Mauer zählt für die ganze Linie. Die Kirche baut selbst nicht.
- **Haltung je Ort:** Trupps ohne Platz, im Kern also Reiter und Trupps, für die die Mauer voll ist, stehen im Feld oder in der Reserve. Im Feld kämpfen sie jeden Tag mit und tragen den vollen Verschleiß. Die Reserve trägt keinen Verschleiß und kämpft nur bei zerstörter Mauer oder offenem Durchbruch. Dort senkt sie den täglichen Zusatzverlust des Durchbruchs, höchstens um die Hälfte. Schließen kann ihn weiter nur der Held (Spielkonzept, Abschnitt 4). So hängt die Wahl an der Mischung davor: Reiter gehören ins Feld, wenn Hexer führen, und in die Reserve, wenn Brecher führen.
- **Linie fällt:** Jeder Trupp dort verliert wie heute ein Viertel seiner Stärke und steht danach an der nächsten Linie. Befestigungen und Siedlungen an der Linie sind verloren, ein Geist dort liegt wieder in Ketten. Trupps auf dem Weg dorthin halten am letzten Ort davor.
- **Siedlungen und Versorgung:** Zu Beginn gehören dem Spieler Dorf, Gestüt und Stadt in seinem Abschnitt. Nur gewonnene Siedlungen hinter gehaltenen Linien liefern Versorgung. Vorschlag: nur Dörfer und Städte, besondere Orte liefern nur ihre Art (Frage 4). Startwerte: Dorf 5 und Stadt 7 je Tag, zusammen 12 wie heute, nach dem Fall der eigenen Linie 1 noch 7. Die Siedlungen ersetzen `versorgung_je_abschnitt` und `gebiet_anteil`, die Kürzung bei Misstrauen der Kirche bleibt.
- **Gesinnung (Ausbau):** Jede Siedlung hat eine Gesinnung von 0 bis 100, ab 50 ist sie gewonnen. Die eigenen beginnen gewonnen, die der Kirche darunter. Vorschlag: Die Gesinnung steigt durch Schutz, an jedem Tag, an dem eigene Trupps an der Linie davor stehen, mit ihrem Anteil an der Verteidigung, und durch Gerettete, die der Held bei einem Verteidigungseinsatz zusätzlich in Sicherheit bringt. Ein Durchbruch im Abschnitt senkt sie (Frage 3). Mit der Gesinnung wächst die Versorgung einer Siedlung, die Startwerte bleiben bei 12 je Tag. Kippt eine Siedlung der Kirche zum Helden, sinkt der Rückhalt einmal.
- **Produktion:** Der Spieler wählt je Produktion eine Art und eine gewonnene Siedlung, die sie liefert. Nach drei Tagen steht der Trupp dort und zieht von dort über die Karte. Die Produktion wiederholt die letzte Wahl, bis der Spieler sie ändert. Katapulte entstehen in der Werkstatt der Basis, die einmal Erz kostet (Ausbau).
- **Gefangene aus der Hölle:** Gewöhnliche Gefangene liegen in manchen Räumen, wie das Erz (T47). Je mehr Linien gefallen sind, desto mehr liegen dort. Sie zählen als Beute, beim Tod geht ein Teil verloren. Bei der Rückkehr kommen sie als gewonnene Menschen in den Vorrat der Versorgung. Das ersetzt `befreite` als Stärke, die direkt an der Front ankommt.
- **Geister:** Sie liegen sehr selten in Ketten und kommen bei der Rückkehr des Helden am Thron an. Von dort ziehen sie mit Tempo 2 über die Karte.
  - Ein **Offizier** ist ein gefallener Anführer der Menschen, im Mittel etwa einer je Welt. Er führt einen Ort: Alle eigenen Trupps dort zählen stärker, Startwert 20 %. Er kämpft selbst kaum und braucht keinen Platz. An einem Ort steht höchstens einer.
  - Ein **Held der Nachhut** (Ausbau) ist benannt und kämpft selbst wie ein starker Trupp mit eigener Fähigkeit, etwa durch Mauern gehen oder Furcht verbreiten. Er ersetzt den seltenen Offizier der Nachhut aus dem Spielkonzept, Abschnitt 4.
  - Fällt die Linie, an der ein Geist steht, liegt er wieder in Ketten. Bei einem der nächsten Funde in der Hölle ist er es bevorzugt.
- **Sicht:** Grob sieht der Spieler jedes Heer in einem Aufmarschraum vor einer Linie, auch vor denen der Kirche: Größe als Spanne, etwa ±20 %, und die Leitrolle, etwa „50 bis 70, vor allem Brecher“. Genau sieht er eigene Orte und das Heer am Durchbruch, an dem der Held kämpft. Verborgen bleiben ohne Aufklärung die Portale und die Wege dorthin. Die Prognose und der Bot rechnen mit dem, was der Spieler sieht. Im Ausbau hält ein Greifenreiter mit dem Auftrag Aufklärung einen Ort genau sichtbar, solange er dort steht, auch hinter den Linien der Dämonen. Er zeigt Heere, bevor sie den Aufmarschraum erreichen, und bringt so Vorwarnzeit.
- **Kirche:** Ihre Truppen bleiben eine Zahl ohne Art und zählen einfach, wie eine ausgewogene Truppe.
- **Strategie-Teil:** Die Karte ersetzt die Felder der Abschnitte. Einheiten und Heere sind Bildmarken. Ein gewählter Ort zeigt Mauer, Besatzung, Haltung, das Heer davor und die Prognose. Befehle: ziehen, auch mit allen Trupps eines Orts, Haltung wählen, Mauer bauen und ausbauen, Reparatur abschalten, Plätze tauschen, Art und Siedlung der Produktion wählen. Der Kampfbericht des Tages nennt nur, was sich geändert hat: einen Fall, einen Durchbruch, eine zerstörte Mauer, Trupps im Nachteil gegen die Mischung. Im Ausbau kommt eine Ansicht der Siedlungen mit Gesinnung und der Geister dazu.
- **Zeitbudget:** Ein gewöhnlicher Tag im Strategie-Teil braucht etwa eine Minute, ein Tag mit Sturm oder Durchbruch höchstens etwa drei. Deshalb laufen Plätze, Reparatur und Produktion von selbst weiter, bis der Spieler eingreift.
- **Verteidigungseinsatz:** Er übernimmt die Mischung des Heers am Durchbruch. Eigene Einheiten und Befestigungen zeigt er nicht.

## Zahlenmodell zuerst

Jedes Paket kommt erst in die Weltsimulation, dann ins Spiel. Die Werte, auch der Aufbau der Karte, stehen in `sim/sim_werte.gd`.
- Maßstab ist der Stand vor Teil 4d mit den Seeds 1, 7001 und 20001 (Ergebnisse, T45), nicht die Zielwerte, die er schon verfehlt.
- Jede neue Regel bekommt einen Schalter für `--vergleich` (`SimWerte.schalte_ab()`): `reisezeit`, `konter`, `sicht`, `befestigungen`, `siedlungen` und `geister`. Mit allen neuen Schaltern aus rechnet die Front wie bisher.
- Der Bot baut Arten in drei Varianten: ausgewogen, nur eine Art und kontert. Der ausgewogene ist der Maßstab: Mit ihm verschiebt ein Paket die Dauer der ersten Welt um höchstens einen Spieltag, sonst nennen die Ergebnisse den Grund. Wer kontert, sieht nur, was der Spieler sieht. Er baut die Art, die die Leitrolle am bedrohten Ort kontert, und verlegt Trupps dorthin, wo ihre Rolle kontert, wenn sie vor dem Sturm ankommen.
- Der Bot lernt mit jedem Paket dazu: verlegen, Arten wählen, Haltung, Mauer bauen, Offiziere setzen, im Ausbau Siedlungen gewinnen und aufklären.
- Die Ursache „Konter“ rechnet das Modell wie die übrigen Ursachen: als Mehrverlust gegenüber demselben Tag mit ausgewogener Mischung.
- Zwei neue Zielwerte als Vorschlag. Sie kommen mit Paket 3 in die Tabelle von Schritt 1b und in `sim/lauf.gd`, weil sie mit der Sicht gelten müssen:
  - Kontern lohnt sich: Der Bot, der kontert, überlebt im Mittel mindestens 5 % länger als der ausgewogene.
  - Keine Art genügt allein: Kein Bot, der nur eine Art baut, überlebt so lange wie der ausgewogene.
- Verfehlt Kontern sein Ziel, werden zuerst der Anteil der Leitrolle und die Vorlieben des Fürsten angepasst. Über härtere Faktoren entscheidet der Inhaber, denn er hat weiche Konter gewählt (Frage 5).

## Reihenfolge

Aus diesen Paketen entstehen die Tickets. Nach jedem Paket lässt sich das Spiel starten.

**Stufe A: Kern**

Zahlenmodell:
1. Karte aus Orten und Wegen mit Reisezeit. Die bisherige Art zieht über die Wege, neue Trupps beginnen in der Basis, der Bot verlegt Trupps.
2. Arten und Konter: Soldaten, Bogenschützen und Reiter gegen Brecher, Imps und Hexer. Rechenregel, Mischung des Fürsten, Startaufstellung, Bot in drei Varianten, Ursache „Konter“.
3. Sicht als Spanne, Prognose und Bot rechnen mit ihr. Dazu die neuen Zielwerte.
4. Mauer mit Stufe, Zustand, Plätzen und Reparatur, dazu die Haltung.
5. Siedlungen des eigenen Abschnitts als Herkunft der Arten und Quelle der Versorgung. Geprüft wird vor allem der Vorsprung der gemischten Strategie aus Schritt 1b, denn verlorene Linien der Kirche kosten den Spieler dann keine Versorgung mehr.
6. Gefangene und Offiziere.

Spiel:

7. Kartenansicht mit Bildmarken, Befehlen, Produktion je Art, Sicht und Kampfbericht (nach 1 bis 3). Der Spielstand bekommt eine neue Version. Ältere lehnt das Spiel wie bisher ab (`sim/spielstand.gd`), eine laufende Welt beginnt dann neu.
8. Ansicht eines Orts mit Mauer, Plätzen und Haltung (nach 4).
9. Verteidigungseinsatz mit der Mischung des Heers (nach 2).
10. Siedlungen auf der Karte, Gefangene und Offiziere als Fund in den Räumen der Hölle, Offiziere auf der Karte (nach 5 und 6).
11. **Inhaber:** Bilder für den Kern aus Higgsfield: drei Arten, drei Dämonen, Mauer, Siedlungen und Offizier. Bis dahin Platzhalter von game-icons.net oder Kenney (Spielkonzept, Abschnitt 9).
12. **Zwischenprüfung** (unten). Danach entscheidet der Inhaber über Stufe B und darüber, wann die verfehlten Zielwerte aus Schritt 1b neu geeicht werden.

**Stufe B: Ausbau, nach der Zwischenprüfung.** Jede neue Art kommt mit ihrem Gegenspieler, damit sich ihr Wert messen lässt.

Zahlenmodell:

13. Siedlungen der Kirche mit Gesinnung und Rückhalt.
14. Katapulte mit Werkstatt und Geschützstellung, dazu der Belagerungsdämon.
15. Magier und Priester aus Magierschule und Kloster, dazu der Beschwörer.
16. Greifenreiter aus dem Greifenhorst mit Turm, Flugdämon, Flugregeln und Aufklärung.
17. Helden der Nachhut.

Spiel:

18. Zu jedem der Pakete 13 bis 17 seine Ansicht und Bildmarken: Siedlungen mit Gesinnung, Turm und Geschützstellung, neue Arten und Dämonen.
19. **Inhaber:** Bilder für den Ausbau aus Higgsfield.
20. Teil 4d abnehmen.

Figur, Animationen und Kampfverhalten der drei neuen Dämonen gehören zu Teil 4b (Umsetzungsplan, Teile 4b und 4c).

## Nicht enthalten

Der Held auf der Karte, Arten und Befestigungen der Kirche, eigene Einheiten im Action-Teil, Karten per Seed, Gelände, Ausbau von Siedlungen, Hilfe mit Erz und Einsätze des Helden, um Siedlungen zu gewinnen, Erfahrung und Zusammenlegen von Trupps, Kameraden als Einheiten (Teil 4e, Punkt 7) und die Wirkung von Geistern auf den Rückhalt der Kirche.

## Zwischenprüfung und Abnahme

**Zwischenprüfung nach Stufe A.** Der Inhaber spielt mindestens eine Welt mit dem Kern:
- Eine Aufstellung, die die Mischung der Dämonen kontert, hält spürbar besser als eine ausgewogene, und der Kampfbericht nennt den Grund.
- Trupps dorthin zu verlegen, wo ihre Rolle kontert, ist eine Entscheidung: Schnelle kommen rechtzeitig, langsame müssen vorher dort stehen, und am alten Ort fehlen sie.
- Die Mauer und wer auf ihr steht ändern den Ausgang.
- Ein Offizier am richtigen Ort ändert den Ausgang.
- Das Zeitbudget hält, gemessen mit der Aufzeichnung aus T28.
- Voller Lauf und `--vergleich` sind gelaufen, verfehlte Zielwerte stehen in den Ergebnissen.

**Abnahme nach Stufe B.** Wie die Zwischenprüfung, dazu:
- Eine Siedlung zu halten oder zu gewinnen ist ein eigener Grund, Truppen an einen Ort zu stellen.
- Turm und Geschützstellung ändern den Ausgang.
- Aufklärung lohnt sich mindestens einmal je Welt.
- Wo ein Held der Nachhut steht, ändert den Ausgang.

## Risiken

- Kontern trägt wenig, wenn nur neue Trupps zählen, denn je Welt entstehen nur etwa 13. Ein Prototyp aus der ersten Prüfung, ohne Karte und ohne Verlegen, fand mit den weichen Faktoren nur 3 bis 7 % längere Welten. Der größere Hebel ist das Verlegen der vorhandenen Trupps. Paket 3 misst den Wert deshalb mit Karte und Sicht, die Zwischenprüfung im Spiel.
- Die Schätzung im Spielkonzept, Abschnitt 7, von 3,2 bis 4,4 Stunden für die erste Welt geht von 35 bis 40 Spieltagen aus, das Modell liegt bei 43. Mit Teil 4d wächst der Strategie-Teil. Dagegen stehen das Zeitbudget und die selbsttätigen Abläufe.
- Viele neue Stellschrauben im Zahlenmodell. Spielt der Bot sie schlecht, sagen die Zielwerte wenig. Deshalb kommt jede Regel einzeln und mit Schalter.
- Der Flugdämon passt nicht auf das gemeinsame menschenähnliche Skelett und braucht eigene Animationen (Spielkonzept, Abschnitt 9).

## Offene Fragen

Entscheidung des Inhabers:
1. Senken Geister den Rückhalt der Kirche? Entschieden wird das mit dem Ausbau der Kirche (Umsetzungsplan, Teil 4e, Punkt 2).
2. Wann werden die verfehlten Zielwerte aus Schritt 1b neu geeicht? Vorschlag: nach der Zwischenprüfung, denn der Kern ändert die Front ohnehin, und eine Eichung davor wäre doppelte Arbeit. Bis dahin misst Teil 4d am heutigen Stand. Vor Paket 1.
3. Wie gewinnt der Held eine Siedlung? Vorschlag: Die Gesinnung steigt nicht von selbst, sondern durch eigene Trupps an der Linie davor und durch Gerettete, die der Held bei einem Verteidigungseinsatz zusätzlich rettet (oben). So bleibt der Gewinn eine Entscheidung, ohne neuen Befehl. Vor Paket 13.
4. Liefern auch besondere Orte Versorgung? Vorschlag: nein, nur Dörfer und Städte. So steigt die Versorgung mit dem Dorf der Kirche höchstens von 12 auf 17 je Tag, und besondere Orte gewinnt man für ihre Art. Vor Paket 5.
5. Härtere Konter, falls Kontern auch nach Anpassen der Mischung sein Ziel verfehlt? Vorschlag: nur, wenn auch die Zwischenprüfung im Spiel keinen spürbaren Unterschied zeigt. Bei der Zwischenprüfung.
6. Wo liegen die besonderen Siedlungen? Vorschlag wie auf der Karte: Reiter kommen aus dem eigenen Abschnitt, Priester, Magier und Greifenreiter aus Abschnitten der Kirche. So kostet jede besondere Art außer den Reitern zuerst Rückhalt. Vor Paket 13.

Weitere Fragen:

7. Wie wächst ein Heer mit Beschwörer nicht ohne Ende? Vorschlag: Er beschwört bis zu einem Anteil seines Heers, die Spanne zeigt das Wachstum, und Reiter im Feld treffen ihn stark. Vor Paket 15.
8. Welche Fähigkeiten haben die Helden der Nachhut, und wie viele gibt es? Vorschlag: drei Helden mit je einer Fähigkeit, die Regeln der Tagesschlacht nutzt, etwa durch Mauern gehen oder Furcht, die Heere schwächt. Vor Paket 17.

## Prüfungen

**Erste Prüfung, 11. Dezember 2026.** Eingearbeitet: eine Rechenregel für Konter, die Mischung des Fürsten nach Persönlichkeit, der ausgewogene Bot als Maßstab und die Messung am heutigen Stand, das Zeitbudget mit selbsttätigen Abläufen, die Reisezeit über den ganzen Weg, Sicht vor allen Linien, Kern und Ausbau mit Zwischenprüfung, zuerst nur die Mauer, der Offizier im Kern, die Regeln für den Fall einer Linie und die Widersprüche in der Tabelle der Rollen.

Nicht übernommen:
- Härtere Faktoren (2,0 und 0,5): Der Inhaber hat weiche Konter gewählt. Zuerst wird mit Karte gemessen.
- Ein Konterverhältnis je Ort: Dort senkten weitere unterlegene Trupps die Verteidigung. Deshalb zählt jeder Trupp mit seinem eigenen Faktor.
- Ein erster Versuch ohne Karte: Er misst nur neue Trupps, nicht das Verlegen der vorhandenen.
- Der Beschwörer im Kern: Die Haltung hat schon mit Brechern und Hexern einen Zweck.
- Die Reserve senkt die Chance eines Durchbruchs: Der Inhaber hat gewählt, dass sie am offenen Durchbruch kämpft.
- Gesinnung gegen Erz oder Bitten: Der Inhaber hat Schutz und Gerettete gewählt, Frage 3 schärft diese.
- Alte Spielstände umwandeln: bleibt ein Vorschlag (Spielkonzept, Abschnitt 9). Bisher lehnt das Spiel ältere Versionen ab.
