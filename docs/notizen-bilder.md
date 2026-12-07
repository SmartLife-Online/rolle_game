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
