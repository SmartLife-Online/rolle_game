# Prompt für die Analyse durch andere LLMs

So läuft eine Analyse ab:

1. Im jeweiligen LLM einen neuen Chat öffnen.
2. Den Prompt unten einfügen und abschicken. Er verlinkt die Dokumente im öffentlichen Repo; die Links zeigen immer auf den Standard-Branch.
3. Kann das LLM keine Webseiten lesen, [story.md](story.md) und [spielkonzept.md](spielkonzept.md) zusätzlich anhängen.
4. Die Antworten sammeln und gemeinsam auswerten. Übernommene Punkte fließen nach einer Entscheidung ins Spielkonzept ein.

## Prompt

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
