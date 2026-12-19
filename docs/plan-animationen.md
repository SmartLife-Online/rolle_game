# Hellbound – Plan für Animationen und Figuren

> **Status:** Entwurf vom 19. Dezember 2026, in der Findungsphase des Projekts. Der Inhaber erzeugt bald Modelle mit GPT 6.3 Astra, vielleicht auch Animationen. Der Plan legt fest, was gebraucht wird, in welcher Reihenfolge und welche Vorgaben jede Datei erfüllt, damit sie ohne Nacharbeit ins Spiel passt. Die Tickets ergänzt der Inhaber. Entscheidungen stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4 und 9.

**Ziel:** Jede Figur bewegt sich so, wie sie gebaut ist: Dämonen wie Dämonen, nicht mit den Bewegungen eines Menschen. Neue Figuren bekommen die Animationen, die ihr Platz im Spiel verlangt. Jede Datei passt beim ersten Import.

## Grundlage

**Entscheidungen des Inhabers vom 19. Dezember 2026**
- Fehlende 3D-Modelle entstehen mit GPT 6.3 Astra, einige auf Vorrat, auch für Einheiten, die nicht in der Hölle vorkommen. Astra hat schon einige der Figuren aus Tripo nachbearbeitet.
- Zuerst entstehen die Modelle der Menschen in Ketten: Gefangene, Offiziere und Kameraden. Danach folgen Soldaten und Bogenschützen für die Mauer.
- Einheiten der Menschenwelt erscheinen im Verteidigungseinsatz als wenige gescriptete Figuren am Durchbruch. Bogenschützen schießen von der Mauer in festen Salven.
- Zuerst geht ein Modell durch den ganzen Ablauf, erst dann entstehen weitere.

**Vorschläge des Inhabers**
- Auch Animationen entstehen mit Astra. Die Bewegungen aus Tripo und den Bibliotheken passen nicht zu allem, was Einheiten tun sollen, gerade bei den Dämonen.
- Einheiten, die es in der Hölle nicht gibt, sind vielleicht in der Basis, auf den Mauern und beim Heranzoomen auf der Karte zu sehen. Dafür entsteht zuerst ein hochwertiges Modell, aus dem kleinere Fassungen entstehen.

**Vorschläge:** alles Übrige.

## Ausgangslage

- **Figuren:** Held, Imp, Brecher, Hexer und Glutwächter. Alle beruhen auf Modellen aus Tripo und sind lokal überarbeitet ([Quellen](../assets/QUELLEN.md)). Gefangene, Offiziere und Kameraden stehen in den Räumen der Hölle als Grundformen in Ketten.
- **Bewegungen:** aus der Universal Animation Library 1 und 2 von Quaternius (CC0), ein Clip aus Mixamo und eigene Zusammenstellungen aus der Bibliothek wie die Clips des Imps aus T83. Bodenschlag und Sprungangriff als Bewegung aus Text in Tripo sind verworfen (T18).
- **Einbau:** `werkzeuge/figuren_einrichten.gd` richtet jede Datei für das Humanoid-Profil von Godot ein. So läuft jeder Clip auf jeder menschenähnlichen Figur. `kampf_probe/kampf_werte.gd` legt je Figur fest, welcher Clip welche Rolle spielt, etwa stehen, laufen, ankündigen, hieb, treffer und tod. Die Clips spielen auf der Stelle, die Bewegung kommt aus dem Code. Ein Abspieltempo je Clip legt den Treffer auf die Zeit aus den Kampfwerten.
- **Was nicht passt:**
  - Brecher und Hexer stehen und laufen mit den Clips eines Menschen, der Imp läuft mit `Sprint`.
  - Imp, Brecher und Hexer sterben alle mit `Hit_Knockback`, fast dreimal so schnell abgespielt.
  - Alle Dämonen schlagen mit `Zombie_Scratch` und reagieren auf Treffer mit `Hit_Chest`.
  - Der Bodenschlag des Brechers ist ein Zauber aus Mixamo. Dateien aus Mixamo dürfen nicht weitergegeben werden.
  - Der Glutwächter nutzt die Clips des Brechers, dazu eine eigene Bewegung seiner Schwingen.
- **Karte und Basis:** Die Karte der Front ist zweidimensional, mit Bildern als Marken und ohne Zoom. Eine Basis in 3D gibt es nicht.

## Vorgaben für jede Animation

1. **Datei:** FBX oder GLB mit Skelett und Clips, ohne Netz, wie die Datei aus Mixamo. Die Knochen heißen wie bei den Figuren aus Tripo. Dann genügt ein Eintrag in `werkzeuge/figuren_einrichten.gd`.
2. **Grundlage:** Ein Dämon wird auf seiner eigenen Austauschfassung animiert, etwa `brecher_basalt.glb` mit Skelett und Standpose. So passt die Bewegung zu seinen Proportionen. Menschen teilen sich ihre Clips.
3. **Auf der Stelle:** Der Körper bleibt über dem Ursprung, auch beim Sprung. Die Bewegung kommt aus dem Code.
4. **Zielzeiten:** Die Kampfwerte geben vor, wann ein Angriff trifft, etwa 0,3 s nach Beginn beim Hieb des Imps, 0,5 s beim Hieb des Brechers und 1,1 s Ankündigung beim Bodenschlag. Der Clip trifft zu dieser Zeit. Das Abspieltempo bleibt nahe 1 und dient nur dem Feinschliff.
5. **Schritte:** Gehen und Laufen passen zum Tempo der Figur in den Kampfwerten, beim Brecher 2,2, beim Hexer 4 und beim Imp 5 Meter je Sekunde. Sonst gleiten die Füße.
6. **Schleifen:** Stehen, Gehen, Laufen und Haltungen wie Lauern oder Zaubern laufen ohne Sprung in Schleife.
7. **Lesbarkeit:** Das Ausholen ist aus der Kamera des Spiels von schräg oben zu erkennen, mit großer, klarer Silhouette. Es ist die Warnung, auf die der Spieler reagiert.
8. **Name:** Datei und Clip nennen Figur und Rolle, etwa `brecher_bodenschlag.glb` mit dem Clip `Bodenschlag`.
9. **Zusätzliche Knochen:** Schwingen, Schwänze und Ketten bekommen eigene Spuren je Figur, denn das Humanoid-Profil kennt sie nicht.

## Ablauf je Datei

1. Der Inhaber erzeugt die Datei mit Astra nach den Vorgaben und legt sie in `assets/`.
2. Herkunft und Lizenz kommen in `assets/QUELLEN.md`: Werkzeug, Tarif und die gelesenen Bedingungen zu Eigentum, kommerzieller Nutzung und Training, wie bei Tripo und Higgsfield. Die Datei kommt nie ins Git.
3. Die KI trägt die Datei in `werkzeuge/figuren_einrichten.gd` ein, importiert sie und prüft den Import mit `--pruefen`.
4. Die KI bindet den Clip in den Kampfwerten an seine Rolle, misst den Treffermoment und hält die Messung in `docs/technischer-test.md` fest.
5. Bilder und ein kurzes Video aus der Kamera des Spiels gehen an den Inhaber. Er urteilt über Aussehen und Lesbarkeit.

## Was gebraucht wird

| Stufe | Figur | Rollen | Warum |
|---|---|---|---|
| 1, Probe | Brecher | Bodenschlag (ankündigen) | Strengste Zeit, ersetzt den Clip aus Mixamo, gilt auch für den Glutwächter |
| 2 | Imp, Brecher, Hexer | tod, hieb, treffer | Sieht der Spieler in jedem Raum, heute bei allen gleich |
| 2 | Brecher, Hexer, Imp | laufen, bei Brecher und Hexer auch stehen | Heute Clips eines Menschen |
| 3 | Gefangene | stehen oder knien in Ketten, als Schleife | Ersetzt die Grundform, mit dem Modell zusammen |
| 3 | Offizier, Kameraden | stehen in Ketten, als Schleife | Wie oben, als Geist |
| 4 | Soldaten | stehen, abwehren als Schleife | Figuren am Durchbruch |
| 4 | Bogenschützen | stehen, spannen und schießen | Salven von der Mauer |
| später | Held | Rückkehr-Ritual, Befreien, Besteigen des Throns | Prolog und Hölle |
| später | Kameraden | kämpfen, fallen | Ende des Prologs |

Menschen nutzen zuerst, was die Bibliothek für Menschen schon hat. Astra füllt nur die Lücken, etwa den Bogen, falls die Bibliothek keinen hat. Jedes Modell auf Vorrat bekommt mindestens eine Haltung zum Stehen, sonst lässt es sich nicht aufstellen.

## Figuren und Detailstufen

Vorschlag zur Idee des Inhabers, je Einheit drei Fassungen:
1. **Meistermodell:** hochwertig, für Bilder, für die Marken der Karte und als Vorlage für den Trailer, damit Einheiten dort gleich aussehen. Es kommt so nicht ins Spiel.
2. **Spielmodell:** aus dem Meistermodell auf die Größe der heutigen Figuren reduziert, wie beim Glutwächter von rund 5 Millionen auf 75.000 Dreiecke, mit Skelett.
3. **Detailstufen:** Godot kann sie beim Import erzeugen. Ob das bei jeder Figur trägt, zeigt der Probelauf.

Auf der Karte stehen vorerst Bilder aus dem Meistermodell statt 3D-Figuren. Sie passen zum Stil der Figuren und können die Marken aus Higgsfield ersetzen. 3D-Figuren auf der Karte verlangen eine Karte in 3D, also einen Umbau des Strategie-Teils. Eine Basis in 3D wäre eine neue Szene. Zuerst kommt die Mauer (Frage 1). Je Trupp stehen nur wenige Figuren, denn Figuren mit Skelett kosten Rechenzeit.

## Reihenfolge

1. Probe: der Bodenschlag des Brechers durch den ganzen Ablauf. Gelingt sie, gelten die Vorgaben, sonst werden sie angepasst.
2. Tod, Hieb, Treffer, Stehen und Laufen der Dämonen.
3. Menschen in Ketten, Modell und Haltung zusammen.
4. Soldaten und Bogenschützen, zusammen mit den Figuren am Durchbruch.
5. Weitere Modelle auf Vorrat.

## Abnahme

Der Inhaber spielt einen Einsatz in der Hölle und einen am Durchbruch:
- Jeder Dämon bewegt sich anders als der Held, und keine zwei Dämonen sterben gleich.
- Er erkennt jedes Ausholen rechtzeitig aus der Kamera des Spiels.
- Ein Treffer kommt, wenn die Bewegung trifft.
- Die Füße gleiten nicht, und beim Wechsel der Clips springt keine Figur.
- Gefangene, Offiziere und Kameraden sind als Menschen und Geister in Ketten zu erkennen.
- Bogenschützen auf der Mauer sind als solche zu erkennen.

## Risiken

- **Unbekanntes Format:** Wie Astra Animationen liefert, zeigt erst die Probe. Heißen die Knochen anders, braucht der Import eine eigene Knochentabelle.
- **Stilbruch:** Clips aus der Bibliothek und aus Astra können verschieden wirken. Dagegen hilft, dass jede Figur ihre Clips möglichst aus einer Quelle bekommt.
- **Kein Ende:** Animationen lassen sich endlos verbessern. Der Plan begrenzt sie auf die Rollen, die der Code abspielt.
- **Rechenzeit:** Viele Figuren mit Skelett, etwa auf der Mauer, in einer Basis oder auf einer Karte in 3D, senken die Bildrate. Ihre Zahl bleibt deshalb klein, wie die der Gegner in der Hölle mit ihrer Obergrenze ([Plan für Teil 4c](plan-teil-4c.md), Paket 6).
- **Lizenz:** Ohne gelesene Bedingungen von Astra ist offen, ob Modelle und Animationen kommerziell nutzbar sind. Das klärt der erste Eintrag in `assets/QUELLEN.md`.
- **Herkunft der Nacharbeit:** `assets/QUELLEN.md` nennt die bisherige Nacharbeit „Modellarbeit mit KI-Unterstützung“, ohne Werkzeug. Wo es Astra war, gehört der Name dazu.

## Offene Fragen

Entscheidung des Inhabers:
1. **Karte und Basis:** Stehen auf der Karte vorerst Bilder aus dem Meistermodell, und kommen Karte und Basis in 3D erst später? Vorschlag: ja. Zuerst kommt die Mauer.
2. **Rangfolge:** Setzt Astra zuerst dort an, wo die Bibliothek nicht passt, also bei den Dämonen, mit dem Bodenschlag als Probe? Vorschlag: ja. Menschen nutzen zuerst die Bibliothek.
3. **Vorgaben:** Gelten die Vorgaben oben für jede Datei aus Astra? Vorschlag: ja, nach der Probe angepasst.
