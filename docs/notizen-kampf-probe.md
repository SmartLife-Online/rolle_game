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
