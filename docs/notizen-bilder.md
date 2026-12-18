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
