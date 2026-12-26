# Notizen zu Bildern mit Higgsfield

Erfahrungen mit `werkzeuge/bild.py`, damit spätere Bilder schneller gelingen. Aufruf und Schalter stehen im README unter „Bilder mit Higgsfield“, Auftrag, Seed und Datei jedes Bildes in `assets/QUELLEN.md`. Neue Erfahrungen kommen mit Datum dazu, alte bleiben stehen.

## Regeln für Aufträge

Stand 7. Dezember 2026, aus einem Umgebungsbild und fünf Charakterblättern für den Kriecher.

- **Ein guter Auftrag wird nur gezielt geändert.** Mit demselben Seed und fast demselben Auftragstext bleibt die Figur fast gleich: Gesicht, Hörner, Proportionen und Risse ändern sich kaum. Damit lässt sich ein Blatt Stück für Stück korrigieren. Wer viel auf einmal umschreibt, bekommt eine andere Figur.
- **Der Inhaltsfilter prüft das fertige Bild.** Zwei Aufträge für eine Figur ohne Kleidung scheiterten mit Status `nsfw`, sobald der Kopf neu und menschlicher beschrieben war. Gescheiterte Aufträge kosten nichts. Durch kam derselbe Auftrag wie bei einem Bild, das schon durchgegangen war, mit kleiner Ergänzung. Nach einem `nsfw` deshalb zum letzten durchgegangenen Auftrag zurückkehren und nur das Nötige ändern.
- **Umschreibungen werden wörtlich genommen.** Statt eines Lendenschurzes ergab „tight shorts“ eine moderne Unterhose, „dunkle Panzerplatten“ am Becken eine schwarze Badehose. Was Haut bleiben soll, ausdrücklich als Haut in derselben Farbe beschreiben und Kleidung im Negativ-Auftrag ausschließen.
- **Rezept für ein Charakterblatt** (Konzept 9): drei Ansichten nebeneinander in einem Bild im Format 16:9, vorne, Seite, hinten. A-Pose, getrennte Beine, leere Hände mit getrennten Fingern, flaches Licht, hellgrauer Hintergrund, keine Waffe, keine Flügel, kein Schwanz. Das Modell hält die drei Ansichten einheitlich. Von der Seite hängen die Arme in A-Pose scheinbar am Körper, das ist richtig.
- **Keine Kleidung, die die Beine verbindet.** Lendenschurz und Röcke verdecken den Spalt zwischen den Beinen. Meshy verlangt für das Skelett klar getrennte Gliedmaßen (Bericht).
- **Getrennte Bilder je Ansicht** entstehen durch Zerschneiden des Blatts. Manchmal zeichnet das Modell dünne Trennlinien zwischen die Ansichten, sie müssen beim Zerschneiden mit weg.
- **Modell und Kosten:** `qwen` (Qwen Image 3) in 2K mit 0,075 $ je Bild lieferte alle Bilder. Den Look beurteilt der Inhaber, die Modelle `soul2` und Recraft sind noch nicht ausprobiert.

## Vorlage für ein Charakterblatt

Aus dem fünften Blatt des Kriechers. Die Beschreibung der Figur in spitzen Klammern ersetzen, den Rest möglichst wörtlich lassen.

```text
python werkzeuge/bild.py "Character turnaround sheet for a 3D model: the same character shown three times side by side, front view, left side view, back view. Full body from head to feet, standing upright in A-pose, arms angled down and away from the body, legs slightly apart with a clear gap between the legs, open empty hands with clearly separated fingers. Character: <Figur, Körperbau, Haut, Kopf, Hände und Füße>. No wings, no tail, no weapon. Stylized dark fantasy game art, flat even lighting, plain light grey background, identical design and proportions in all three views, orthographic" --ordner charakterblaetter --name <name> --format 16:9 --negativ "text, labels, watermark, logo, extra characters, weapon, wings, tail, dramatic lighting, cast shadows, cropped feet, perspective, background scenery"
```

## 7. Dezember 2026, Kriecher (Inhaber und KI)

Fünf Probeblätter mit Seed 168406 in `assets/vorlagen/charakterblaetter/`, Befund auch in Ticket T10:

1. `kriecher_probe`: Lendenschurz verdeckt den Spalt zwischen den Beinen.
2. `kriecher_probe2`: enge Kleidung, sieht aus wie eine Unterhose. Kopf mit rot glühenden Augen.
3. `kriecher_probe3`: ohne Kleidung, glattes Becken wie bei einer Schaufensterpuppe, Schuppen an den Hüften. Augen glühen nicht.
4. `kriecher_probe4`: Becken wieder als schwarze Hose. Ein Versuch davor scheiterte am Filter.
5. `kriecher_probe5`: Auftrag von Nummer 3 plus „brightly glowing red eyes, fierce scowl“. Ein stärker umgeschriebener Versuch davor scheiterte am Filter.

Urteil des Inhabers: Der Dämon braucht keine Kleidung, er hat nichts zu verdecken. Der Kopf mit den roten Augen aus Nummer 2 ist besser, der Körper aus Nummer 3 passt. Nummer 5 vereint beides und ist der aktuelle Stand für den Kriecher.

Die Aufträge 1 bis 5 liefen noch über `--extra '{"negative_prompt": …}'`. Unter Windows PowerShell 5.1 kommt dieses JSON kaputt an, weil PowerShell die inneren Anführungszeichen entfernt. Seitdem gibt es `--negativ "…"`.

## 8. Dezember 2026, Held und Brecher (Inhaber und KI, Ticket T14)

Vorgabe des Inhabers zum Aussehen:

- **Held:** ein Mann um 40, breitschultrig und muskulös, mit kahl geschorenem Kopf, kurzem Vollbart und einer Brandnarbe über einer Gesichtshälfte. Das Blatt zeigt ihn in enger dunkler Unterkleidung: ärmelloses Hemd, eng anliegende Hose, Stiefel.
- **Brecher:** ein massiger Verwandter des Kriechers. Hünenhaft, sehr breite Schultern, tonnenförmige Brust, dicke Arme, übergroße Hände, kurzer dicker Hals. Aschgraue Haut mit Glutrissen und rot glühende Augen wie beim Kriecher, dazu schwere Hörner und verhärtete Hautplatten auf Schultern und Unterarmen.

Blätter mit Seed 168406 in `assets/vorlagen/charakterblaetter/`, die Aufträge stehen in `assets/QUELLEN.md`:

- `brecher_blatt1`: der Auftrag von `kriecher_probe5`, nur die Beschreibung der Figur ist getauscht. Die Beine sind getrennt, die Hände leer. Die Finger sind aber gekrümmte Krallen, die vorne und hinten teils aneinanderliegen, das verfehlt das Rezept. Die Hörner biegen sich nach oben statt nach vorn. Ersetzt durch `brecher_blatt3`.
- `brecher_blatt2`: derselbe Auftrag, ergänzt um „hands open with straight fingers spread wide apart“, im Negativ-Auftrag „fists, curled fingers“. Die Hände bleiben fast gleich gekrümmt.
- `brecher_blatt3`: statt „clawed fingers“ nun „flat open hands with five straight fingers spread wide apart and short claw tips“, im Negativ-Auftrag zusätzlich „bent fingers, long talons“. Die Finger stehen gerader und sind vorne und hinten durch Lücken getrennt, die Figur bleibt sonst fast gleich, ohne Trennlinien zwischen den Ansichten. Urteil des Inhabers: abgenommen.
- `held_blatt1`: die Vorlage oben mit der Beschreibung des Helden, im Negativ-Auftrag zusätzlich „armor, helmet, cape, cloak, coat, robe, skirt“. Befund der KI: Das Rezept ist erfüllt. Die Narbe liegt auf der linken Gesichtshälfte und wirkt eher wie eine frische Wunde als wie eine alte Brandnarbe. Urteil des Inhabers: abgenommen.
- `kriecher_probe5`: Urteil des Inhabers: abgenommen.

Erfahrungen:

- **Derselbe Seed mit einer anderen Figur** liefert dieselbe Aufteilung des Blatts und denselben Stil, aber eine neue Figur. Beide Aufträge gingen beim ersten Versuch durch den Inhaltsfilter, auch der Brecher ohne Kleidung mit dem Wortlaut des Kriechers zum Becken.
- **Der Seed hält auch die Haltung der Hände fest.** Eine Ergänzung „open hands“ ändert sie kaum, solange „clawed fingers“ im Auftrag steht. Erst die Beschreibung gerader Finger mit kurzen Krallen löst die Krümmung.
- **Weit abgespreizte Arme füllen das Drittel des Blatts.** Beim Helden zeichnete das Modell weiße Trennlinien zwischen die Ansichten und an beide Bildränder. Seine Hände reichen vorne und hinten bis an diese Linien, in der Rückansicht schneidet die Linie eine Hand um etwa 3 Pixel an. Den Ausschnitten fehlt dort der Rand. Ob das die 3D-Werkzeuge stört, zeigt T15. Ein Auftrag, der mehr Abstand zwischen den Ansichten verlangt, ist nicht ausprobiert.
- **Zuschneiden:** Ein Wegwerf-Skript außerhalb des Repos, nur mit der Standardbibliothek von Python, findet die Ansichten über Spalten, die vom Hintergrund abweichen. Eine Trennlinie erkennt es daran, dass die Spalte über die ganze Höhe abweicht. Eine Figur tut das nie, auch wenn sie über 90 % der Höhe füllt. Jeder Ausschnitt behält die volle Höhe des Blatts, damit alle drei Ansichten denselben Maßstab haben.
- **C2PA-Daten:** Die Bilder aus `qwen` tragen C2PA-Daten im PNG-Chunk `caBX`. Ein Bildprogramm verwirft sie beim Speichern, und die Bedingungen von Higgsfield verbieten, sie zu entfernen, zu verändern oder zu verdecken (`assets/QUELLEN.md`). Das Skript übernimmt den Chunk deshalb unverändert in jeden Ausschnitt. Die Signatur gehört zum ganzen Blatt und passt nicht zum Ausschnitt.

## 10. Dezember 2026, Hexer (Inhaber und KI, Ticket T50)

Vorgabe des Inhabers zum Aussehen:

- **Hexer:** ein dürrer Verwandter von Imp und Brecher. Groß und ausgemergelt, schmale Schultern, lange dünne Arme und Beine, aschgraue Haut mit Glutrissen. Er trägt als einziger Dämon Kleidung: ein zerschlissenes dunkles Gewand mit Kapuze, das über den Knien endet, damit die Beine getrennt bleiben. Unter der Kapuze glühen die Augen grün, in der Farbe seines Zaubers. Aus der Spielkamera erkennt man ihn an Kapuze und Stoff.

Blatt mit Seed 168406 in `assets/vorlagen/charakterblaetter/`, der Auftrag steht in `assets/QUELLEN.md`:

- `hexer_blatt1`: die Vorlage oben mit der Beschreibung des Hexers. Das Gewand ist als „tattered dark sleeveless tunic with a deep hood“ beschrieben, „the ragged hem ends at mid-thigh well above the knees“, dazu „bare thin legs clearly separated below the hem“ und die geraden Finger aus `brecher_blatt3`. Im Negativ-Auftrag statt Kleidung nur die langen Formen: „long robe, floor-length robe, cloak, cape, long skirt, loincloth“, dazu „staff, wand“. Befund der KI: Das Rezept ist erfüllt, die Beine sind unter dem Saum klar getrennt, die Hände leer. Die Finger sind leicht gekrümmt, aber überall durch Lücken getrennt. Urteil des Inhabers: abgenommen.

Erfahrungen:

- **Kurze Kleidung geht.** Ein Gewand, das auf halber Höhe der Oberschenkel endet, lässt den Spalt zwischen den Beinen frei. Tripo setzt das Skelett ohne Nacharbeit, das Gewand hängt danach an den Oberschenkeln und reißt bei weiten Schritten zwischen den Beinen auf (`docs/technischer-test.md`, T50).
- **Bekleidete Figur und Inhaltsfilter:** Der Auftrag ging beim ersten Versuch durch.
- **Schmale Seitenansicht:** Das Modell zeichnete wieder weiße Trennlinien, zwischen die Ansichten und an beide Bildränder. Die Seitenansicht füllt in ihren mittleren Spalten über 90 % der Höhe. Das Zuschneiden erkennt eine Trennlinie deshalb nur an der vollen Höhe.

## 11. Dezember 2026, Gesichtsreferenz für den Imp (T77)

Der Inhaber findet das bisherige Gesicht des Imps unnatürlich und zu wenig bedrohlich.

Bei `imp_gesicht_s168406.png` zeigt Qwen in zwei Nahansichten die fast geschlossenen Zahnreihen, die hochgezogene Oberlippe und die tiefen Augenhöhlen gut erkennbar. Das Profil hilft vor allem beim Modellieren von Nase und Kinn. Die Hornspitzen sind angeschnitten.

## 12. Dezember 2026, Glutwächter (T85)

Der Inhaber findet beide Entwürfe gut und bevorzugt den zweiten mit Seed 168407.

Bei Qwen in 2K und 1:1 passen Hörner, Schwingen und Hufe vollständig ins Bild. Die Glutrisse auf der Brust treten im zweiten Entwurf stärker hervor. Die Flügel liegen im Bild hinter den Armen, der Stoff hängt zwischen den Beinen. Beide Übergänge beim Binden des Skeletts prüfen.

## 14. Dezember 2026, Bildmarken der Karte (T69)

Elf Sinnbilder mit Seed 168406 in `assets/vorlagen/marken/`, Qwen in 2K und 1:1. Alle gingen beim ersten Versuch durch. Die Marken daraus liegen in `assets/marken/`, die Aufträge und die Nacharbeit stehen in `assets/QUELLEN.md`.

Vorlage für eine Marke. Sinnbild und Farbe in spitzen Klammern ersetzen: Türkis „bright turquoise teal“ für Eigene, Glutrot „bright ember red-orange“ für Dämonen, „pale stone beige“ für die Mauer, „pale ghostly blue-white“ für den Offizier.

```text
python werkzeuge/bild.py "Game icon for a dark fantasy strategy map, must stay readable at very small size. One single large emblem centered and filling most of the square image: <Sinnbild>. Bold solid filled silhouette, not an outline drawing, with thick shapes and only a few inner details, painted in <Farbe> with slightly darker shading of the same color, strong contrast against a pure solid black background. Slightly rough hand-painted dark fantasy look. No border, no frame, nothing else in the image." --ordner marken --name <name> --seed 168406 --negativ "text, letters, numbers, watermark, logo, border, frame, circle, badge, multiple objects, tiny details, thin lines, scenery, ground, floor, shadow, glow, smoke, particles, gradient background, grey background, photo, 3D render"
```

Erfahrungen:

- **Derselbe Seed hält den Stil über alle Motive.** Die elf Bilder haben denselben Strich, dieselbe Farbtiefe und einen rein schwarzen Grund.
- **Gefüllte Fläche ausdrücklich verlangen.** Das erste Bild, die Soldaten, entstand noch mit „Bold flat simplified silhouette“ und wurde ein Schild als Umriss mit dunkler Fläche. Mit „Bold solid filled silhouette, not an outline drawing“ sind die übrigen zehn gefüllt.
- **Schwarzer Grund lässt sich sauber entfernen.** Nach dem Verkleinern wird die Helligkeit zur Deckkraft, ohne Saum und ohne Freistellen von Hand.
- **Bei 22 Pixeln trägt nur die Fläche.** Befund der KI am Kartenstand (`spiel/marken_probe.tscn`): Reiter, Brecher, Mauer, Stadt, Gestüt und Offizier sind klar zu erkennen. Der Bogen besteht aus dünnen Linien und wirkt blass, der Schild der Soldaten ist als Umriss dünn, Imp und Hexer sind nur an der Form des Flecks zu unterscheiden, die Hütte des Dorfs verliert ihre Einzelheiten. Freund und Feind trennt die Farbe sicher.

Urteil des Inhabers: Alle elf Marken sind in Spielgröße lesbar, Freund und Feind sind klar zu unterscheiden, abgenommen.

## 18. Dezember 2026, Bildmarken für den Ausbau (T100)

Alle 13 Aufträge mit der Vorlage aus T69 gelangen mit Qwen in 2K, 1:1 und Seed 168406 beim ersten Versuch. Für Turm und Geschützstellung passt das Steinbeige der Mauer, für Alvas geflügeltes Schwert das Blauweiß der Offizierskrone. Der schwarze Grund ließ sich bei allen Motiven über die Helligkeit entfernen.

Die Karte zeigt den Beschwörer wegen des Hinweises zum Gegenmittel mit 16 statt 22 Pixeln. In dieser Größe verschmelzen die Finger der Hand mit der Flamme. Beim Greifenhorst bleibt vom Nest vor allem die breite Fläche unter dem Ei.

Der Inhaber erkennt alle 13 neuen Marken in Spielgröße, kann die Karte gut lesen und Freund und Feind klar unterscheiden.

## 20. Dezember 2026, Gesichtsreferenz für den Brecher

Bei `brecher_gesicht_s168406.png` zeigt Qwen in der Frontalansicht die tiefen Augenhöhlen und den fast geschlossenen Kiefer. In der Dreiviertelansicht ist der Übergang von der Wange zum kräftigen Hals gut erkennbar. Die Hornspitzen sind nur in der Frontalansicht abgebrochen.

## 20. Dezember 2026, Brecher als Steingolem

Bei `brecher_steingolem_s168406.png` zeigt Qwen den ganzen Golem und eine Nahansicht von Kopf und Brust. Das Blatt macht den Verlauf der Steinrippen um den glühenden Kern gut erkennbar. Trotz Negativ-Auftrag enthält es Beschriftungen und frei erfundene technische Angaben.

## 20. Dezember 2026, Trailer – Schlüssel zum Kornspeicher

- Für `tafel_fest_s168406.png` erhielt Qwen Image 3 Edit die Raumansicht `tafel_s168406.png` und das Porträt `oberhaupt_s168406.png` von Soul 2 in dieser Reihenfolge. Die Positionen von Fenster und Figuren blieben erhalten. Der Braten und das frische Brot machen den Überfluss sichtbar.
- Für den Wechsel zur Nahaufnahme taugt die Totale schlecht als erste Vorlage. In `schluessel_s168406.png` erscheinen Saal und Tisch in verschiedenen Maßstäben und zwei Schlüssel. Ein eigenes Detailbild aus Text trennt die Hand vom Raum.
- Bei der Aufsicht `schluessel_griff_s168408.png` verschwindet ein Finger hinter dem flach liegenden Ring. Die flachere Sicht von Soul 2 in `schluessel_seite_s168411.png` zeigt die drei Zähne und den freien Weg nach rechts am deutlichsten. Nur der Zeigefinger liegt im Ring. Für die Bewegung dieselbe Fingerstellung in Bild, 3D-Vorlage und Auftrag wählen.

## 21. Dezember 2026, Trailer – Schlüssel mit Seedance 2.5

Bei `zug_b01_1080p.mp4` bleibt der Zeigefinger im Ring und der Teller steht still. Gegenüber dem grauen Clip setzt der Zug früher ein und klingt länger aus. Entwurf und Ausarbeitung lieferten für fünf Sekunden je 121 Bilder bei 24 Bildern/s. Die Schnittfassung nutzt Bilder 38 bis 86 und hält Anfang und Ende je 1,5 Sekunden.

**Vergleich mit `zug_a01_1080p.mp4` ohne 3D-Clip.** Gleiche Bilder in gleicher Reihenfolge und gleicher Grundtext. Der Zeigefinger bleibt in beiden Takes im Ring, der Teller steht still. Auf 854 × 480 Pixel verkleinert bewegt sich der Absatz am Schlüsselschaft in der grauen Vorlage rund 180 Pixel nach rechts und 35 nach oben. A erreicht 96 und 1 Pixel, B 186 und 34 Pixel. Zwischen 1,5 und 3,5 Sekunden liegen bei A rund 64 % des waagerechten Wegs, bei B 90 %. Je ein Take ohne festen Video-Seed.

## 21. Dezember 2026, Bewegungsvorlagen für den Imp

Neun Clips in `assets/trailer/imp_vergleich/`, je fünf Sekunden in 480p mit demselben Startbild und drei gleichen Aufgaben pro Modell. Die API schätzt insgesamt 3,2505 USD. Je ein Durchlauf ohne festen Video-Seed.

Happy Wan zeigt den klarsten Bremsschritt und den diagonalen Klauenbogen, schlägt aber dreimal zu. Kling 4.5 Preview liefert den versetzten Fußaufsatz nach dem Sprung und zwei unterschiedliche Hiebe. Seedance 2.5 zeigt einen gut lesbaren Antritt, hält die Figur beim Sprung lange in der Luft und richtet sie zwischen den Hieben auf.

## 21. Dezember 2026, Trailer – Durchbruch

Qwen Image 3 Edit erhielt zwei Fotoreferenzen und als drittes Bild die gewünschte 3D-Pose. Bei `anlauf_s168412.png` weist die Klinge nach vorn. Seedance 2.5 folgt hier der nach hinten geführten Klinge im grauen Clip. Die vier Szenenbilder stehen in der Reihenfolge Anlauf, Ausweichen, Sprunghieb, Aufprall.

In `kampf_b01.mp4` treffen die Schläge wie in `bewegung.mp4` in Bild 20 und 82 ab Bild 0. Der Held weicht der Faust aus. Der Brecher wirkt glatter als im Referenzbild. Am Ende wechselt der Blickwinkel abrupt zur letzten Bildvorlage. Die Fünf-Sekunden-Fassung hält deshalb Bild 116 für drei weitere Bilder. Die API veranschlagte 0,348 USD für zwölf Bilder und 0,6935 USD für den 480p-Entwurf.

**Spielvorlagen, 21. Dezember 2026.** Für `kampf_spiel_01.mp4` erhielt Seedance 2.5 denselben grauen Clip und fünf Bilder in dieser Reihenfolge. Die Frontansichten von Held und Kriecher, das Imp-Gesicht, die Frontansicht von Brecher Blatt 3 und der Steingolem. Die Montur stand im angepassten Auftrag. Beide Schläge treffen wieder in Bild 20 und 82. Die Kamera bleibt bis zum Ende in der Einstellung. Rüstung und Boden wirken glatter als im ersten Take, die Glut im Brecher ist schwächer. Die API schätzte 0,6935 USD für 480p.

## 21. Dezember 2026, Alvar als Einzelansicht für Tripo

Qwen Image 3 Edit erhielt Alvars Godot-Gesamtansicht. Eine einzelne Frontansicht in A-Pose vor grauem Hintergrund hielt Hände und Rüstung frei von Ketten, Pfahl, Schwert und Geistermantel. Tripo P2 übernahm den kurzen Bart, die geflügelten Schulterplatten und das goldene Brustzeichen. Für die Spielszene ließen sich die Fesseln und die Bewegung der ersten Fassung wiederverwenden.

## 21. Dezember 2026, Offizier als Einzelansicht für Tripo

Qwen Image 3 Edit übernahm aus der Godot-Gesamtansicht den dunklen Kurzhaarschnitt, den gefassten Kragen, die drei Rangwinkel und den Brustkristall. Die Frontansicht in A-Pose ohne Ketten und Pfeiler ließ die Hände frei. Beim Übertragen auf die asymmetrische Kettenpose müssen die Schulterplatten mit den Rangwinkeln ihre Form behalten. Dafür folgt erst der Ärmel der Beugung des Arms.

## 21. Dezember 2026, Gefangener als Einzelansicht für Tripo

Qwen Image 3 Edit übernahm aus der knienden Godot-Figur Bart, geflicktes Hemd und grüne Schärpe. In der stehenden Frontansicht mit erhobenen Armen und locker herabhängenden Händen blieben Finger und Handgelenke für Tripo P2 frei. Für die spätere Kniepose lohnt sich ein seitlicher Blick auf die Kniepolster. Beim Beugen können sich zwischen Leder und Stoff Spalten öffnen.

Der Inhaber bevorzugt beim Gefangenen in Ketten die bisherige Spielfigur gegenüber der Tripo-Fassung.

## 21. Dezember 2026, Soldat am Durchbruch

Qwen Image 3 Edit übernahm vom Offizier die gestaffelte Rüstung und ersetzte die Geisterzüge und Rangwinkel durch ein menschliches Gesicht unter einem offenen Eisenhut. Die Hände blieben trotz der Vorgabe für geschlossene Fäuste offen. Für die Wachhaltung ließen sich Handschuhe, Schwert und Schild separat modellieren und an den Griffen ausrichten.

## 21. Dezember 2026, Trailer – Durchbruch mit und ohne 3D-Vorlage

Zwei Entwürfe mit Seedance 2.5 in `assets/trailer/durchbruch_ab/`. Beide nutzen die fünf Spielvorlagen von `kampf_spiel_01.mp4` in gleicher Reihenfolge und einen gemeinsamen neuen Grundtext mit Zweihandgriff. Die API schätzte 0,6935 USD für A und 0,5885 USD für B.

Bei A folgt der Held trotz freier Vorgabe für die Körperbewegung dem Zweihand-Clip bis zu den Treffern in Bild 20 und 82. Bei B ohne Clip wirkt der Anlauf natürlicher. Die Treffer liegen etwa bei Bild 37 und 91. Die Kamera zeigt den Helden näher und schneidet den Brecher an. Je ein Take ohne gemeinsamen Seed, gezählt ab Bild 0 bei 24 Bildern/s.

Der Inhaber bevorzugt Variante B deutlich.

**Kamera, 21. Dezember 2026.** Bei `b_weite_kamera.mp4` blieben die fünf Bilder und die Kampfbeschreibung von B gleich. Die seitliche 24-mm-Totale mit Größenangaben und leichtem Schwenk zeigt den Helden beim Sprung ganz. Kopf und Hörner des Brechers bleiben zeitweise angeschnitten. Beim Sturz reicht er über den rechten Rand. Die API schätzte 0,5885 USD.

**Feste Totale, 21. Dezember 2026.** Bei `b_totale_imp.mp4` mit denselben fünf Spielbildern ohne Videovorlage hielt Seedance 2.5 die Kamera auf der erhöhten Galerie fest. Der Imp fällt nach dem Hieb in zwei Teilen zu Boden. Der Brecher tritt von rechts ins Bild. Während des Zweikampfs sind beide Kämpfer ganz zu sehen. Nach dem Aufprall bei Bild 103 gerät ein Teil des Brechers über den rechten Rand. Der Held führt das Schwert zeitweise einhändig. Die API schätzte 0,5885 USD.

## 21. Dezember 2026, Bogenschütze am Durchbruch

Qwen Image 3 Edit übernahm vom Soldaten den schweren Brustpanzer und die Schulterplatten trotz der Vorgabe für leichtere Lederrüstung. Der Eisenhut wich einer petrolfarbenen Kapuze mit Metallgrat. Durch die leeren Hände in A-Pose ließen sich Bogen, Sehne und Pfeil nach dem Tripo-Export getrennt an den Griffen ausrichten.

## 26. Dezember 2026, Bilder für das Storyvideo

52 Bilder in 2K mit Qwen Image 3, zusammen auf etwa 2,80 USD geschätzt. Held und Thron entstanden zuerst als eigene Vorlagen, danach bekam jede Szene sie als Referenz. So blieben Gesicht, Brandnarbe, Rüstung und Thron über alle Bilder gleich.

- Von hinten leuchtet der Glutkern sonst auf dem Rücken. Es half, den Rücken als geschlossene dunkle Stahlfläche ohne Licht zu beschreiben.
- „Portal anchor“ wird ein Schiffsanker. Besser den Gegenstand beschreiben: ein gezacktes Tor aus schwarzem Eisen, mit Ketten umwickelt.
- Ein Gefecht um eine bekannte Gruppe wirkt gestellt, wenn der Auftrag nur die Aufstellung nennt. Jede Figur braucht eine eigene Handlung, und die Gegner müssen nah an der Kamera stehen.
- Zwei verschiedene Lichter in den Händen gelingen, wenn der Auftrag sie der linken und rechten Bildhälfte zuordnet statt der linken und rechten Hand.
