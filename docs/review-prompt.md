# Prompt für die Analyse durch andere LLMs

So läuft eine Analyse ab:

1. Im jeweiligen LLM einen neuen Chat öffnen.
2. Einen der Prompts unten einfügen und abschicken. Er verlinkt die Dokumente im öffentlichen Repo; die Links zeigen immer auf den Standard-Branch. Liegt ein Dokument erst auf einem anderen Zweig, in den Links `HEAD` durch den Namen des Zweigs ersetzen.
3. Kann das LLM keine Webseiten lesen, die Dateien zusätzlich anhängen, die der Prompt nennt.
4. Die Antworten sammeln und gemeinsam auswerten. Übernommene Punkte fließen nach einer Entscheidung ins Spielkonzept oder in den Plan ein.

## Ticket T74

Der Prüfauftrag steht in [T74](../tickets/T74.md). Für einen Chat ohne Repo-Zugriff das Ticket, das [Messprotokoll](../reports/T74-Wegsuche.md), den [Bewegungstest aus T73](../tickets/T73.md) und die in `files` aufgeführten Projektdateien anhängen.

```text
Prüfe T74 als unabhängiges Code-Review für ein Einzelspielerspiel in Godot 4.7.2 mit typisiertem GDScript. Die Abnahmekriterien und Dateipfade stehen in tickets/T74.md, die Messdaten in reports/T74-Wegsuche.md und der Bewegungstest in tickets/T73.md.

1. Verfolge den Weg vom Erzeugen eines Gegners bis zum nächsten Wegpunkt. Prüfe den Takt von drei Planungen je Spielsekunde bei bewegtem Helden, den Gruppenversatz bei niedriger Bildrate und die Reaktion des Hexers beim Wechsel in die Flucht. Prüfe auch die Gültigkeit geteilter Zielverbindungen bei wechselndem Radius oder Ziel und den Wechsel des Raums.
2. Prüfe an einer von Nachbarn besetzten Säulenecke, ob ein Höllengolem Platz zum Ausweichen bekommt. Unterscheide Routenneuplanung, lokale Ausweichentscheidung und Kollisionsprüfung. Prüfe, welche Fehler die vorhandenen Tests tatsächlich erkennen.
3. Beurteile den Vergleich zwischen T73 und T74 für Wegfunktionen und den ganzen Schritt mit 40 Gegnern. Prüfe die Ersparnis je Raum und die Vergleichbarkeit der Messstände.

Antworte auf Deutsch. Nenne Befunde nach Schweregrad, jeweils mit Datei und Funktion, einem auslösenden Szenario und einem gezielten Test oder Änderungsvorschlag. Kennzeichne eigene Testläufe und übernommene Messergebnisse. Schließe mit deinem Urteil zur Reviewreife und den verbleibenden Unsicherheiten.
```

## Prompt: Spielkonzept

```text
Du bist ein erfahrener Game Designer und technischer Berater für kleine Indie-Projekte. Lies zuerst diese zwei Dokumente zu einem Spiel im frühen Konzeptstadium:

- Story-Grundlage (Prämisse, Figuren, Fraktionen, offene Story-Fragen):
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/HEAD/docs/story.md
- Spielkonzept (Spielaufbau, Mechaniken, KI und Technik):
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/HEAD/docs/spielkonzept.md

Sind die Dokumente angehängt, nutze die Anhänge. Kannst du weder die Links öffnen noch Anhänge lesen, sag das, statt den Inhalt zu erraten.

Rahmen: Eine einzelne Person entwickelt das Spiel mithilfe von KI-Werkzeugen (Code, Bilder, 3D-Modelle). Zunächst ist es nur für den Entwickler und seine Freunde gedacht. Das Konzept ist bewusst grob. Die ersten Schritte der Umsetzung stehen in docs/umsetzungsplan.md im selben Repo.

Im Spielkonzept ist jeder Abschnitt in „Entschieden“ und „Vorschläge“ geteilt. Die Entscheidungen hat der Entwickler getroffen. Stelle sie nur mit gewichtigen Gründen infrage und kennzeichne solche Befunde ausdrücklich. Die Vorschläge darfst du frei bewerten.

Analysiere das Konzept kritisch:
1. Spielspaß: Trägt der Kreislauf aus Einsätzen, Tod, Spielzeit, Front und Account-Stufe? Wo drohen Langeweile, Frust oder bedeutungslose Entscheidungen?
2. Widersprüche und Lücken: zwischen Story und Mechanik und innerhalb des Konzepts.
3. Umfang und Machbarkeit: Was ist für eine Person mit KI-Unterstützung zu groß oder zu riskant? Was sollte gestrichen, vereinfacht oder verschoben werden?
4. Technik und KI-Architektur: Engine, Erstellung der 3D-Modelle, Einsatz von LLMs und Entscheidungsmodellen. Wo gibt es einfachere oder robustere Wege?
5. Balancing: Wie passt „nahezu unschaffbar“ zu wachsender Stärke der Dämonen und zur Account-Stufe?
6. Offene Fragen: Welche sollten zuerst beantwortet werden, und was schlägst du dafür vor?

Regeln:
- Nenne zu jedem Befund ein konkretes Szenario: Was passiert beim Spielen oder in der Entwicklung, wenn das Problem bestehen bleibt?
- Höchstens 15 Befunde, die wichtigsten zuerst.
- Einige Werkzeuge und Modelle (z. B. JEV, Laya, Kev, Higgsfield, die genannten Claude-Modelle und Preise) sind möglicherweise neuer als dein Wissensstand. Rate dann nicht, sondern bewerte das Prinzip und kennzeichne die Wissenslücke.
- Nenne Annahmen, die du triffst.
- Vergleiche mit bekannten Spielen sind als Beispiele für Mechaniken willkommen.
- Schreibe das Konzept nicht neu, sondern analysiere es.

Antworte auf Deutsch in dieser Form:
1. Gesamteindruck in drei bis fünf Sätzen
2. Befunde als Liste, jeweils mit Priorität (kritisch / wichtig / gering), Bereich, Befund, Szenario und Vorschlag
3. Die drei wichtigsten Empfehlungen für den nächsten Schritt
4. Vorschläge zu den wichtigsten offenen Fragen
5. Was gut ist und unbedingt bleiben sollte
```

## Prompt: Plan für Teil 4d

Prüft den [Plan für Teil 4d](plan-teil-4d.md) zu Einheiten, Karte und Befestigungen, bevor daraus Tickets entstehen.

```text
Du bist ein erfahrener Game Designer für Strategiespiele und technischer Berater für kleine Indie-Projekte. Prüfe einen Plan für den nächsten Ausbau eines Spiels, bevor daraus Arbeitspakete entstehen. Lies dafür:

- Plan für Teil 4d: Einheiten, Karte und Befestigungen (Gegenstand der Prüfung):
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/HEAD/docs/plan-teil-4d.md
- Spielkonzept, vor allem die Abschnitte 3, 4, 5, 7 und 10:
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/HEAD/docs/spielkonzept.md
- Umsetzungsplan, vor allem Schritt 1b mit den Zielwerten des Zahlenmodells:
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/HEAD/docs/umsetzungsplan.md
- Die heutige Tagesschlacht an der Front und ihre Werte im Code (GDScript):
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/HEAD/sim/front.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/HEAD/sim/sim_werte.gd

Sind Dateien angehängt, nutze die Anhänge. Kannst du eine Datei weder öffnen noch lesen, sag das, statt ihren Inhalt zu erraten.

Rahmen: Eine einzelne Person entwickelt das Spiel mithilfe von KI-Werkzeugen in Godot 4.7 mit GDScript. Es ist ein Einzelspieler-Spiel aus zwei Teilen: Im Action-Teil steuert man den Helden in 3D, im Strategie-Teil verwaltet man Front und Basis, Einheiten sind dort nur Bilder. Spielzeit vergeht in Spieltagen durch Handlungen, nicht in echter Zeit. Die Weltsimulation in sim/ ist zugleich ein Zahlenmodell: Bots spielen darin viele Welten, und ein Lauf prüft die Zielwerte. Was die Front ändert, kommt zuerst dorthin, dann ins Spiel.

Am Ende des Plans steht unter „Prüfungen“, was frühere Prüfungen geändert haben und was verworfen wurde. Bewerte vor allem, ob die Änderungen tragen. Einen verworfenen Befund bringe nur mit neuen Gründen wieder vor.

Der Plan trennt im Abschnitt „Grundlage“ die Entscheidungen des Entwicklers von Vorschlägen. Stelle Entscheidungen nur mit gewichtigen Gründen infrage und kennzeichne solche Befunde ausdrücklich. Die Vorschläge, also Zahlen, Namen, Tabellen, Reihenfolge und die Antworten auf offene Fragen, darfst du frei bewerten.

Prüfe:
1. Stimmigkeit: Passen Karte, Tempo, Rollen und Konter, Befestigungen, Haltung, Sicht und die Herkunft der Einheiten zusammen? Wo widerspricht sich der Plan, wo widerspricht er dem Spielkonzept?
2. Entscheidungen im Spiel: Erzeugt jede Regel eine echte Wahl? Suche dominante Strategien, nutzlose Arten oder Befestigungen und Schleifen, die sich selbst verstärken. Spiele dafür zwei oder drei typische Lagen in Gedanken durch, etwa einen Sturm auf einen entfernten Abschnitt oder ein Heer mit Beschwörer.
3. Anschluss an das Zahlenmodell: Lässt sich der Plan auf die heutige Tagesschlacht in sim/front.gd setzen, ohne die Zielwerte aus Schritt 1b zu verlieren? Stimmt die Annahme, dass die Konterfaktoren bei gleich gemischten Truppen das Verhältnis von Druck und Verteidigung nicht ändern? Was muss der Bot können, damit die Zielwerte noch etwas aussagen?
4. Offene Fragen: Bewerte die offenen Fragen am Ende des Plans und die Vorschläge dazu. Welche Fragen fehlen? Vor welchem Paket muss jede geklärt sein?
5. Umfang und Reihenfolge: Ist ein Paket zu groß für einen Durchgang aus Umsetzung und Prüfung? Stimmt die Reihenfolge? Was ließe sich streichen oder verschieben, ohne das Ziel zu verfehlen?
6. Bedienung und Spielzeit: Wie viele Handgriffe kostet ein Spieltag im Strategie-Teil? Passt das zum Ziel von zwei bis vier Stunden für die erste Welt?

Regeln:
- Nenne zu jedem Befund ein konkretes Szenario: Was passiert beim Spielen oder in der Entwicklung, wenn das Problem bleibt?
- Höchstens 15 Befunde, die wichtigsten zuerst.
- Wo du mit Zahlen aus dem Plan oder dem Code argumentierst, zeige die Rechnung kurz.
- Nenne Annahmen, die du triffst.
- Vergleiche mit bekannten Spielen sind als Beispiele für Mechaniken willkommen.
- Schreibe den Plan nicht neu, sondern prüfe ihn.

Antworte auf Deutsch in dieser Form:
1. Gesamteindruck in drei bis fünf Sätzen
2. Befunde als Liste, jeweils mit Priorität (kritisch / wichtig / gering), Stelle im Plan, Befund, Szenario und Vorschlag
3. Offene Fragen: zuerst die aus dem Plan mit deiner Empfehlung, dann fehlende, jeweils mit dem Paket, vor dem sie geklärt sein muss
4. Vorschläge zu Umfang und Reihenfolge
5. Was gut ist und unbedingt bleiben sollte
```

## Prompt: Plan für Teil 4c

Prüft den [Plan für Teil 4c](plan-teil-4c.md) zur Hölle, bevor daraus Tickets entstehen. Die Links zeigen auf `main`, den Zweig, auf dem gearbeitet wird. Für eine weitere Prüfung bleibt der Prompt gleich, was frühere Prüfungen ergeben haben, steht im Plan.

```text
Du bist ein erfahrener Game Designer für Action-Rollenspiele, Roguelikes und Soulslikes und technischer Berater für kleine Indie-Projekte. Prüfe einen Plan für den nächsten Ausbau eines Spiels, bevor daraus Arbeitspakete entstehen. Lies dafür:

- Plan für Teil 4c: Höllenräume, Sicht und Aufklärung (Gegenstand der Prüfung):
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/docs/plan-teil-4c.md
- Spielkonzept, vor allem die Abschnitte 4, 5, 6 und 7:
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/docs/spielkonzept.md
- Umsetzungsplan, vor allem Schritt 1b mit den Zielwerten des Zahlenmodells und Teil 4c:
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/docs/umsetzungsplan.md
- Die heutige Raumkarte, der heutige Einsatz in der Hölle, die Werte der Weltsimulation und der Held im Strategie-Teil im Code (GDScript):
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/spiel/raumkarte.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/spiel/hoellen_einsatz.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/sim/sim_werte.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/sim/sim_held.gd
- Bei Bedarf weiterer Code: Abschluss eines Einsatzes und Tageswechsel, Spielstand, Werte des Kampfs mit Ritual und Aufmerksamkeit, der Fürst und der Verteidigungseinsatz:
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/sim/welt.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/sim/spielstand.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/kampf_probe/kampf_werte.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/sim/fuerst.gd
  https://raw.githubusercontent.com/SmartLife-Online/rolle_game/main/spiel/verteidigungs_einsatz.gd

Sind Dateien angehängt, nutze die Anhänge. Kannst du eine Datei weder öffnen noch lesen, sag das, statt ihren Inhalt zu erraten.

Rahmen: Eine einzelne Person entwickelt das Spiel mithilfe von KI-Werkzeugen in Godot 4.7 mit GDScript. Es ist ein Einzelspieler-Spiel aus zwei Teilen: Im Action-Teil kämpft der Held in 3D durch die Räume der Hölle, im Strategie-Teil verteidigt die Menschheit eine Front. Spielzeit vergeht in Spieltagen durch Handlungen, nicht in echter Zeit. Die Welt ist ein Roguelike, das man fast nie gewinnt, die Hölle eher ein Soulslike. Das Projekt ist in der Findungsphase, auch grundlegende Änderungen sind möglich. Alle Zahlen im Plan sind Platzhalter, Balance und Zahlenmodell kommen deutlich später. Story, Prolog, Stimme und Namen gehören nicht zum Plan.

Am Ende des Plans steht unter „Prüfungen“, was frühere Prüfungen geändert haben und was verworfen wurde. Bewerte vor allem, ob die Änderungen tragen. Einen verworfenen Befund bringe nur mit neuen Gründen wieder vor. Mit jeder Prüfung ist der Plan gewachsen. Prüfe deshalb auch, ob sich Ergänzungen widersprechen und was sich vereinfachen ließe.

Der Plan trennt im Abschnitt „Grundlage“ die Entscheidungen des Entwicklers von Vorschlägen. Stelle Entscheidungen nur mit gewichtigen Gründen infrage und kennzeichne solche Befunde ausdrücklich. Die Vorschläge, also Rechenregeln, Platzhalter, Richtwerte und die Reihenfolge nach dem Kern, darfst du frei bewerten.

Prüfe:
1. Stimmigkeit: Passen Stockwerke, Abstieg und Wächter, Pforte, Weg zurück, Aufmerksamkeit, Thronkraft, Funde, Siegel und Ziele der Front zusammen? Wo widerspricht sich der Plan, wo widerspricht er dem Spielkonzept?
2. Entscheidungen im Spiel: Bleibt die Wahl zwischen schnellem Abstieg und längerem Bleiben in jedem Stockwerk offen? Suche dominante Strategien, etwa immer sofort absteigen, nie zurückgehen, Durchlaufen statt Räumen, nur Verteidigen oder die Thronkraft ansparen, und Schleifen, die sich selbst verstärken. Spiele dafür zwei oder drei Lagen in Gedanken durch, etwa einen schwachen Spieler in der ersten Welt, einen guten Spieler, der durchrushen will, und einen späten Helden mit hoher Account-Stufe.
3. Maßstab und Zahlen: Trägt der eine Faktor je Stockwerk für Gegner, Energie und Gegenstände, während Erz, Gefangene und Verstärkung nur leicht wachsen? Passen Thronkraft, Siegel und Account-Stufe zu 21 Stockwerken und zum Ziel, dass der erste Sieg mehrere Dutzend Welten braucht?
4. Kern: Ist der Kern aus neun Tickets klein genug, nach jedem Ticket spielbar und auf den heutigen Code zu setzen? Zeigt er schon, ob die Abwägung zwischen Absteigen und Bleiben trägt? Was fehlt ihm dafür?
5. Risiken und Lücken: Welche Risiken im Plan wiegen am schwersten, welche fehlen? Was muss vor dem ersten Ticket geklärt sein?
6. Umfang und Reihenfolge: Ist ein Schritt zu groß für einen Durchgang aus Umsetzung und Prüfung? Stimmt die Reihenfolge nach dem Kern? Was ließe sich streichen oder verschieben, ohne das Ziel zu verfehlen?

Regeln:
- Nenne zu jedem Befund ein konkretes Szenario: Was passiert beim Spielen oder in der Entwicklung, wenn das Problem bleibt?
- Höchstens 15 Befunde, die wichtigsten zuerst.
- Wo du mit Zahlen aus dem Plan oder dem Code argumentierst, zeige die Rechnung kurz.
- Nenne Annahmen, die du triffst.
- Vergleiche mit bekannten Spielen sind als Beispiele für Mechaniken willkommen.
- Schreibe den Plan nicht neu, sondern prüfe ihn.

Antworte auf Deutsch in dieser Form:
1. Gesamteindruck in drei bis fünf Sätzen
2. Befunde als Liste, jeweils mit Priorität (kritisch / wichtig / gering), Stelle im Plan, Befund, Szenario und Vorschlag
3. Fragen, die vor dem ersten Ticket geklärt sein müssen, jeweils mit deiner Empfehlung
4. Vorschläge zu Kern, Umfang und Reihenfolge
5. Was gut ist und unbedingt bleiben sollte
```
