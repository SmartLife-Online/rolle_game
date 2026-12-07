# Notizen zur Kampf-Probe

Nach jeder Spielsitzung zwei, drei Sätze: was sich gut anfühlt, was nicht und welche Werte sich geändert haben. Die Werte stehen in `kampf_probe/kampf_werte.gd`. Abnahme und Vorgehen stehen im Umsetzungsplan unter Schritt 1a.

Vorlage:

```text
## <Datum>, <Dauer>, erreichte Welle
Gut:
Nicht gut:
Geänderte Werte: name alt → neu, Grund
```

## 6. Dezember 2026, Ausgangsstand (KI, ohne Spielen)

Gebaut und im Kopfmodus geprüft: Schlagfolge, schwerer Schlag, Stoß, Ausweichen, Kriecher, Brecher, Wellen, Tod und Neustart (26 Prüfungen in `tests/test_kampf_probe.gd`). Bildschirmfotos zeigten, dass rote Ankündigungen auf rötlichem Boden schlecht lesbar waren. Boden und Licht sind deshalb grau und kühl, der Brecher kündigt in Orange an.

Noch nicht beurteilt, weil das nur beim Spielen geht:
- Fühlen sich Treffer wuchtig an? Trefferstopp, Kamerawackeln und Aufblitzen stehen in den Werten unter „Treffergefühl“, der Rückstoß bei den Angriffen.
- Sind die Ankündigungen lang genug, um auszuweichen, und kurz genug, um Druck zu machen? Kriecher 0,5 Sekunden, Brecher 1,1 Sekunden.
- Lohnt sich der schwere Schlag gegenüber der Schlagfolge?
- Wird es ab Welle 4 oder 5 zu voll? Höchstens zwei Gegner greifen gleichzeitig an (`max_gleichzeitige_angriffe`).

## 7. Dezember 2026, Dauer nicht angegeben, Welle 5 (Inhaber)

Gut: Der Kampf funktioniert, beim Spielen fiel nichts Negatives auf. Ohne vorher den Code gelesen zu haben, war klar, was Kriecher und Brecher ankündigen und wie man ausweicht. Nach dem Tod sofort neu gestartet.
Nicht gut: nichts aufgefallen.
Geänderte Werte: keine.
Ohne Angabe: Wucht der Treffer, Nutzen des schweren Schlags, Gedränge ab Welle 4 oder 5. Das Gedränge war bis Welle 5 offenbar kein Hindernis.

Hinweis des Inhabers: Das spätere Spiel soll vor allem daraus bestehen, sich zu Zielen durchzukämpfen, etwa zu Portalen, Artefakten oder Anführern. Die Probe prüft die Grundlage, die dafür gleich bleibt: Angriffe, Ausweichen und die Ankündigungen der Gegner.

### Abnahme von Schritt 1a (7. Dezember 2026)

Der Inhaber entwickelt bis Schritt 3 allein und ohne Rückmeldung anderer Spieler. Der Freundestest entfällt deshalb (Umsetzungsplan, Schritt 1a).

- **Den Raum immer wieder spielen wollen:** erfüllt. Nach dem Tod in Welle 5 sofort neu gestartet. Belegt ist eine Sitzung, nicht zwanzig Runden.
- **Freundestest:** entfällt, Entscheidung des Inhabers.
- **Ankündigungen erkennbar, Angriffen lässt sich ausweichen:** erfüllt. Der Inhaber hat beide Gegner ohne Blick in den Code erkannt und ist ausgewichen. Er kannte die Ankündigungen, Linie und Kreis, aber aus dem Konzept.

Entscheidung: weiter mit Schritt 2.

### Nachtrag vom 7. Dezember 2026: Urteile des Inhabers nach dem Review

Die Wertung „erfüllt“ beim Kriterium „Den Raum immer wieder spielen wollen“ und der Satz, das Gedränge sei bis Welle 5 offenbar kein Hindernis gewesen, waren Schlüsse der KI aus der Sitzung, keine Urteile des Inhabers. Auf Nachfrage hat der Inhaber selbst geurteilt:

- **Den Raum immer wieder spielen wollen:** erfüllt. Nach dem Tod in Welle 5 wollte er sofort weiterspielen.
- **Wucht der Treffer:** wuchtig genug.
- **Schwerer Schlag gegenüber der Schlagfolge:** lohnt sich.
- **Gedränge ab Welle 4 oder 5:** nicht zu voll.
- **Länge der Ankündigungen:** lang genug zum Ausweichen (siehe oben) und kurz genug, um Druck zu machen.

Damit sind die vier offenen Fragen aus dem Ausgangsstand beantwortet.

## 7. Dezember 2026, Geräusche aus T02 (Inhaber)

Die Probe spielt jetzt fünf CC0-Geräusche von Kenney statt der Platzhalter (Herkunft in `assets/QUELLEN.md`). Wie lange gespielt wurde und welche Welle erreicht wurde, ist nicht angegeben.
Urteil des Inhabers: Die Geräusche sind okay für die erste Version.
Nicht gut: nichts genannt.
Geänderte Werte: `geraeusch_dateien` → Pfade der fünf Dateien (T02). `lautstaerke_db` unverändert.

### Nachtrag vom 7. Dezember 2026: Wertänderungen aus T02 im Einzelnen

Grund für alle fünf: Die ausgewählten CC0-Geräusche von Kenney ersetzen die Platzhalter, die `kampf_probe/geraeusche.gd` beim Start erzeugt. Ein leerer Pfad bedeutete Platzhalter.

- `geraeusch_dateien["schlag"]`: `""` → `res://assets/geraeusche/knifeSlice.ogg`
- `geraeusch_dateien["treffer"]`: `""` → `res://assets/geraeusche/impactPunch_medium_000.ogg`
- `geraeusch_dateien["schwer"]`: `""` → `res://assets/geraeusche/impactPunch_heavy_000.ogg`
- `geraeusch_dateien["ausweichen"]`: `""` → `res://assets/geraeusche/dropLeather.ogg`
- `geraeusch_dateien["ankuendigung"]`: `""` → `res://assets/geraeusche/lowFrequency_explosion_001.ogg`
