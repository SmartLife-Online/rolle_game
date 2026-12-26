# Hellbound – Plan für Animationen und Figuren

> **Status:** Entwurf vom 19. Dezember 2026, in der Findungsphase des Projekts. Der Inhaber erzeugt bald Modelle und Animationen mit GPT 6.3 Astra. Der Plan legt fest, was gebraucht wird, in welcher Reihenfolge und welche Vorgaben jede Datei erfüllt, damit sie ohne Nacharbeit ins Spiel passt. Die Tickets ergänzt der Inhaber. Entscheidungen stehen auch im [Spielkonzept](spielkonzept.md), Abschnitte 4 und 9.

**Ziel:** Jede Figur bewegt sich so, wie sie gebaut ist: Dämonen wie Dämonen, nicht mit den Bewegungen eines Menschen. Neue Figuren bekommen die Animationen, die ihr Platz im Spiel verlangt. Jede Datei passt beim ersten Import.

## Grundlage

**Entscheidungen des Inhabers vom 19. Dezember 2026**
- Fehlende 3D-Modelle entstehen mit GPT 6.3 Astra, einige auf Vorrat, auch für Einheiten, die nicht in der Hölle vorkommen. Astra hat schon einige der Figuren aus Tripo nachbearbeitet.
- Zuerst entstehen die Modelle der Menschen in Ketten: Gefangene, Offiziere und Kameraden. Danach folgen Soldaten und Bogenschützen für die Mauer.
- Einheiten der Menschenwelt erscheinen im Verteidigungseinsatz als wenige gescriptete Figuren am Durchbruch. Bogenschützen schießen von der Mauer in festen Salven.
- Zuerst geht ein Modell durch den ganzen Ablauf, erst dann entstehen weitere.
- Die bestehenden Modelle bekommen neue Animationen. Astra setzt zuerst bei den Dämonen an, wo die Bibliothek nicht passt, die Probe ist der Bodenschlag des Höllengolems. Menschen nutzen zuerst die Bibliothek.
- Die Vorgaben unten gelten für jede Datei aus Astra. Nach der Probe werden sie angepasst.
- Auf der Karte stehen vorerst Bilder aus dem Meistermodell. Karte und Basis in 3D kommen erst später, zuerst kommt die Mauer.
- Der Inhaber erzeugt KI-Videos für den Trailer. Dafür lohnt es sich, Modelle grob zu bauen.
- Neue Dämonen beginnen mit Flugdämon, Belagerungsdämon und Beschwörer aus Plan 4d. In der Hölle bekommt jeder eine eigene Aufgabe und hebt sich klar von den bisherigen ab:
  - Der Flugdämon stößt von oben herab. Vor dem Sturz wirft er einen Schatten auf den Boden, damit der Spieler sieht, wo er landet.
  - Der Belagerungsdämon schießt langsam auf eine Fläche. Eine Marke am Boden zeigt vorher, wo der Schuss einschlägt, denn er ist ein großer Angriff, dem der Held ausweicht. Der Hexer zielt weiter direkt auf den Helden.
  - Der Beschwörer ruft Verstärkung, solange er lebt. Er ist eine Quelle, die der Held im Raum ausschalten kann, und was er ruft, zählt zur Obergrenze der Gegner im Raum ([Plan für Teil 4c](plan-teil-4c.md), Paket 6).

  Ihr Verhalten in der Hölle gehört zu Teil 4b. Weitere Dämonen kommen erst mit einer Rolle, die keiner der bisherigen abdeckt.
- Der Trailer zeigt große Schlachten als Prolog und sonst nur Figuren, die es im Spiel gibt oder bald gibt. Der Fürst erscheint nur als Schatten, der Rivale nur als Stimme, die nicht verrät, wem sie gehört.

**Vorschläge des Inhabers**
- Einheiten, die es in der Hölle nicht gibt, sind später vielleicht in der Basis, auf den Mauern und beim Heranzoomen auf der Karte zu sehen. Dafür entsteht zuerst ein hochwertiges Modell, aus dem kleinere Fassungen entstehen.

**Vorschläge:** alles Übrige.

## Ausgangslage

- **Figuren:** Held, Imp, Höllengolem, Hexer, Glutwächter, Gefangener, Offizier, Alvar, Soldat und Bogenschütze. Alle beruhen auf Modellen aus Tripo und sind lokal überarbeitet ([Quellen](../assets/QUELLEN.md)). Im Hölleneinsatz kniet ein Gefangener pro Gruppe in Ketten und atmet mit `InKetten_loop`. Der Geisteroffizier hebt und senkt den Kopf und bewegt den Mantel mit `Geisterwacht_loop`. Alvar steht am gegabelten Kettenpfahl neben seinem Flügelschwert. Bei `Seelenwacht_loop` hebt und senkt er den Kopf, sein Geistermantel bewegt sich mit. Alle drei Schleifen dauern vier Sekunden und laufen bis zur Befreiung.
- Im Verteidigungseinsatz steht je Soldatentrupp vor Ort ein Paar auf den Seitenmauern, höchstens vier Soldaten. Von der Reserve zählen nur die beim Durchbruch berechtigten Trupps. Die Wachen wechseln zeitversetzt zwischen Stand und Schildabwehr und haben keine eigene Trefferprüfung.
- Die Bogenschützen stehen ebenfalls paarweise auf den Seitenmauern, höchstens vier Figuren. Sobald Gegner aktiv sind, wechseln sie im festen Fünfsekundentakt von `Wache` zu `Salve`. Sie heben den Bogen leicht versetzt, ziehen bis zur Wange und lösen gemeinsam. Nach dem Öffnen der Finger schwingt der Zugarm zurück. Jeder Schütze legt in seinem eigenen Tempo aus dem Rückenköcher nach. Der Marker `Schuss` übergibt den Pfeil an den Kampf. Die Flugbahn bleibt nach dem Lösen fest. Säulen fangen Pfeile ab, der Held bleibt verschont.
- **Geplante Dämonen:** Der [Plan für Teil 4d](plan-teil-4d.md) sieht an der Front Flugdämon, Belagerungsdämon und Beschwörer vor, so die Arbeitsnamen. Bis sie eigene Figuren haben, zeigt der Verteidigungseinsatz sie mit den Figuren von Imp, Höllengolem und Hexer.
- **Bewegungen:** eigene Godot-Bibliotheken und Universal Animation Library 1 und 2 von Quaternius (CC0). Die Stützpose des Glutwächters nutzt eine einzelne Gelenkstellung aus Mixamo. Bodenschlag und Sprungangriff als Bewegung aus Text in Tripo sind verworfen (T18).
- **Einbau:** `werkzeuge/figuren_einrichten.gd` richtet jede Datei für das Humanoid-Profil von Godot ein. So läuft jeder Clip auf jeder menschenähnlichen Figur. `kampf_probe/kampf_werte.gd` legt je Figur fest, welcher Clip welche Rolle spielt, etwa stehen, laufen, ankündigen, hieb, treffer und tod. Die Clips spielen auf der Stelle, die Bewegung kommt aus dem Code. Ein Abspieltempo je Clip legt den Treffer auf die Zeit aus den Kampfwerten.
- **Held:** Die Nachhut hat 16 Rollen. Zu den 14 bisherigen Bewegungen aus den beiden Bibliotheken von Quaternius kommen Blocken und Konter auf Grundlage von `Idle`. `HeldAnimation` passt das Lauftempo des Clips an den Weg an, hält die Deckung beim Laden und stimmt die Schwertbewegungen auf die Trefferzeiten ab. Die linke Faust hält den Griff von „Glutwacht“. Schulter und Ellbogen führen den Schild beim Laufen mit den Schritten, beim Rückhandschwung aus der Schwertbahn und beim Rollen seitlich am Knie vorbei. Im Schildstand setzt der Held auch seitlich und rückwärts um. Beim Block gibt die Schulter nach, bei der Parade lenkt die Kante den Angriff nach außen. Der Konter ist ein kurzer Schwertstoß mit einem Ausfallschritt.
- **Imp:** `ImpAnimation` verbindet die vier Clips aus T83 mit einem tiefen Lauf auf Basis von `Sprint` und zwei Klauenhieben auf Basis von `Zombie_Scratch`. Der Imp richtet den Ausfallschritt beim Ausholen auf den Knieschutz des Helden aus. Die linke Klaue schwingt mit, die Füße setzen beim Abbremsen und Landen versetzt auf. Beim Tod fängt eine Klaue den Fall kurz ab. Bei Seitentreffern kippt er über die Schulter in Stoßrichtung. `Schadenspose` richtet die Füße an den Sohlen der Aschehaut aus.
- **Höllengolem:** Der Steingolem hat eigene Clips für Atmung, Lauf, Hieb, Folgehieb, Deckung und Aufrichten. `BrecherAnimation` steuert die Übergänge und übernimmt beim Tod die letzte sichtbare Pose. Die Sohlen behalten ihre Richtung, die Knie geben nach und die Fäuste stützen den Körper ab. Der Basaltpanzer zerfällt entlang glühender Kanten.
- **Hexer:** `HexerAnimation` verbindet die Schritte mit der Zaubergeste. Die linke Hand hält den Strahl bis zum Verblassen. Nach dem Gegenhieb setzt der Hexer mit Blick zum Helden zurück. Beim Tod geben die Knie nach. Die Krone kippt vor und die ausgestreckte Zauberhand sinkt zeitversetzt ab. Die Trefferseite bestimmt, wohin der Oberkörper fällt. In Bodennähe biegt `aschenhaut.gdshader` die Gewandspitzen nach vorn und außen. Die Füße behalten ihre Pose.
- **Glutwächter:** `GlutwaechterAnimation` richtet die Füße schon beim Aufstellen für den ersten Schritt aus. Beim Gehen verlagert er das Gewicht von Fuß zu Fuß. Die Schultern drehen gegen das Becken, die Schwingen federn nach. Den Bodenschlag fängt er auf beiden Klauen ab und drückt sich über die rechte hoch. Beim Hieb leitet die Schulter den Schlag ein. Zwischen den Hieben setzt er mit kürzeren Schritten nach. Beim Tod geben die Beine nach und der Panzer zerfällt entlang glühender Risse. Trifft ihn der tödliche Schlag direkt nach dem Bodenschlag, bleiben beide Klauen am Boden und die Brust sinkt zwischen die Arme.
- **Treffer und Tod der Dämonen.** `Schadenspose` überlagert den laufenden Schritt oder Angriff abhängig von Richtung, Stärke und Standfestigkeit. Beim Taumeln bleibt `Hit_Chest` der Grundclip. Beim Tod gibt `Hit_Knockback` den Takt vor. Imp und Hexer fallen aus der letzten Pose, der Imp nimmt den Sprungschwung mit und der Hexer verliert beim Zusammensacken seine Seelenenergie. Höllengolem und Glutwächter führen ihre eigene Stützbewegung aus. Abgelöste Teile bleiben bis zum Ausklingen im Raum.
- **Körperanimationen vom 22. Dezember 2026.** Unter `assets/animationen/hoellenkoerper/` liegen drei lokale Bibliotheken. Beim `Basaltschlag` fängt der Höllengolem sein Gewicht auf den Fäusten ab. Der Glutwächter spreizt zum `Fluegelschlag` die Schwingen. `Glutwacht`, `Schreiten` und `Sichelhieb` gehören nur ihm. Der Hexer führt die Hände in `Beschwoerer` zum Zaubern, setzt mit `Pirsch` in Laufrichtung um und schlägt mit `Abwehr` kurz aus der Deckung. Die Stützpose für G12 bleibt erhalten.
- **Karte und Basis:** Die Karte der Front ist zweidimensional, mit Bildern als Marken und ohne Zoom. Eine Basis in 3D gibt es nicht.

## Vorgaben für jede Animation

1. **Datei:** FBX oder GLB mit Skelett und Clips, ohne Netz, wie die Datei aus Mixamo. Die Knochen heißen wie bei den Figuren aus Tripo. Dann genügt ein Eintrag in `werkzeuge/figuren_einrichten.gd`.
2. **Grundlage:** Ein Dämon wird auf seiner eigenen Austauschfassung animiert, etwa `brecher_basalt.glb` mit Skelett und Standpose. So passt die Bewegung zu seinen Proportionen. Menschen teilen sich ihre Clips.
3. **Auf der Stelle:** Der Körper bleibt über dem Ursprung, auch beim Sprung. Die Bewegung kommt aus dem Code.
4. **Zielzeiten:** Die Kampfwerte geben vor, wann ein Angriff trifft, etwa 0,3 s nach Beginn beim Hieb des Imps, 0,5 s beim Hieb des Höllengolems und 1,1 s Ankündigung beim Bodenschlag. Der Clip trifft zu dieser Zeit. Das Abspieltempo bleibt nahe 1 und dient nur dem Feinschliff.
5. **Schritte:** Gehen und Laufen passen zum Tempo der Figur in den Kampfwerten, beim Höllengolem 2,2, beim Hexer 4 und beim Imp 5 Meter je Sekunde. Sonst gleiten die Füße.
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
| 1, Probe | Höllengolem und Glutwächter | Bodenschlag (ankündigen) | Zwei eigene Bewegungen mit derselben Ankündigungszeit |
| 2 | Höllengolem mit Glutwächter, dann Imp, dann Hexer | tod und treffer, bei Glutwächter und Hexer auch hieb, laufen und stehen | Sieht der Spieler in jedem Raum |
| 3 | Die beiden weiteren Kameraden | stehen in Ketten, als Schleife | Eigene Haltung und Bewegung für jeden der beiden Geister |
| 4 | Soldaten | Stand und Abwehr in `Soldat_Wache_Abwehr` | Am Durchbruch eingebaut |
| 4 | Bogenschützen | stehen, spannen und schießen | Salven von der Mauer |
| 5 | Flugdämon, Belagerungsdämon, Beschwörer | Modell und alle Rollen | An der Front geplant, heute mit fremden Figuren |
| später | Held | Rückkehr-Ritual, Befreien, Besteigen des Throns | Prolog und Hölle |
| später | Kameraden | kämpfen, fallen | Ende des Prologs |
| nebenbei | Figuren des Trailers | grobes Modell, Haltungen für Bilder | Vorlage für die KI-Videos |

Jeder Dämon bekommt seine Rollen möglichst auf einmal und aus einer Quelle, damit er wie aus einem Guss wirkt. Menschen nutzen zuerst, was die Bibliothek für Menschen schon hat. Astra füllt nur die Lücken, etwa den Bogen, falls die Bibliothek keinen hat. Jedes Modell auf Vorrat bekommt mindestens eine Haltung zum Stehen, sonst lässt es sich nicht aufstellen.

## Figuren und Detailstufen

Zur Idee des Inhabers entstehen je Einheit drei Fassungen:
1. **Meistermodell:** hochwertig, für Bilder, für die Marken der Karte und als Vorlage für den Trailer, damit Einheiten dort gleich aussehen. Es kommt so nicht ins Spiel.
2. **Spielmodell:** aus dem Meistermodell auf die Größe der heutigen Figuren reduziert, wie beim Glutwächter von rund 5 Millionen auf 75.000 Dreiecke, mit Skelett.
3. **Detailstufen:** Godot kann sie beim Import erzeugen. Ob das bei jeder Figur trägt, zeigt der Probelauf.

Auf der Karte stehen vorerst Bilder aus dem Meistermodell statt 3D-Figuren. Sie passen zum Stil der Figuren und ersetzen die Marken aus Higgsfield. 3D-Figuren auf der Karte verlangen eine Karte in 3D, also einen Umbau des Strategie-Teils. Eine Basis in 3D wäre eine neue Szene. Die erste Stelle in 3D ist deshalb die Mauer am Durchbruch, denn der Verteidigungseinsatz ist schon eine Szene in 3D. Je Trupp stehen dort nur wenige Figuren, denn Figuren mit Skelett kosten Rechenzeit.

## Trailer

- Der Trailer entsteht als KI-Video. Für Figuren, die nur der Trailer braucht, reicht ein grobes Modell. Kommt die Figur später ins Spiel, wird es zum Meistermodell ausgebaut.
- Aus jedem Modell entstehen Bilder aus festen Blickwinkeln. Das Video-Werkzeug bekommt in jeder Szene dieselben Bilder, so sieht eine Figur in allen Szenen gleich aus, wie mit den Charakterblättern aus Higgsfield.
- Was der Trailer zeigt, legt das Aussehen fest, und der Spieler erwartet es im Spiel. Deshalb zeigt er nur Figuren, die es im Spiel gibt oder bald gibt, den Fürsten nur als Schatten und den Rivalen nur als Stimme.
- Gespielt werden der Held in der Hölle und am Durchbruch, die großen Schlachten nur als Karte und Kampfbericht. Deshalb zeigt der Trailer die Schlachten nur als Prolog. Er entsteht spät, wenn Held und Dämonen fertig aussehen, mit dem Charakterblatt des Helden als Vorlage.
- Videos und die Bilder dafür kommen nie ins Git. Werkzeug, Tarif und Bedingungen des Video-Werkzeugs kommen in `assets/QUELLEN.md`.

## Reihenfolge

Modelle und Animationen entstehen nebeneinander. Bei beiden geht zuerst eine Datei durch den ganzen Ablauf.

**Animationen**
1. Probe: der Bodenschlag des Höllengolems. Gelingt sie, gelten die Vorgaben, sonst werden sie angepasst.
2. Alle Rollen des Höllengolems, mit ihm der Glutwächter, danach Imp und Hexer.
3. Haltungen der Menschen in Ketten, zusammen mit ihren Modellen.
4. Soldaten und Bogenschützen, zusammen mit den Figuren am Durchbruch.

**Modelle**
1. Menschen in Ketten: Gefangene, Offiziere und Kameraden.
2. Soldaten und Bogenschützen.
3. Neue Dämonen: Flugdämon, Belagerungsdämon und Beschwörer.
4. Weitere Modelle auf Vorrat und grobe Modelle für den Trailer.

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
- **Stilbruch:** Clips aus der Bibliothek und aus Astra können verschieden wirken. Dagegen hilft, dass jede Figur ihre Clips möglichst auf einmal aus einer Quelle bekommt.
- **Kein Ende:** Animationen lassen sich endlos verbessern. Der Plan begrenzt sie auf die Rollen, die der Code abspielt.
- **Neue Dämonen ohne Platz:** Ein neuer Dämon braucht mehr als Modell und Animationen: Verhalten im Kampf, Werte, eine Rolle an der Front und im Zahlenmodell. Ohne Rolle bleibt er ein Modell auf Vorrat. Deshalb beginnen neue Dämonen mit den drei Arten, die Plan 4d schon vorsieht. Gleicht ein neuer Dämon einem bisherigen, merkt der Spieler den Unterschied kaum, deshalb hebt sich jeder in der Hölle klar ab (Grundlage).
- **Rechenzeit:** Viele Figuren mit Skelett, etwa auf der Mauer, in einer Basis oder auf einer Karte in 3D, senken die Bildrate. Ihre Zahl bleibt deshalb klein, wie die der Gegner in der Hölle mit ihrer Obergrenze ([Plan für Teil 4c](plan-teil-4c.md), Paket 6).
- **Lizenz:** Ohne gelesene Bedingungen von Astra und vom Video-Werkzeug ist offen, ob Modelle, Animationen und Videos kommerziell nutzbar sind. Das klärt der erste Eintrag in `assets/QUELLEN.md`.
- **Herkunft der Nacharbeit:** `assets/QUELLEN.md` nennt die bisherige Nacharbeit „Modellarbeit mit KI-Unterstützung“, ohne Werkzeug. Wo es Astra war, gehört der Name dazu.

## Offene Fragen

Keine.
