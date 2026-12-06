# Herkunft und Lizenz der Assets

Jede Datei in `assets/` steht hier mit Quelle und Lizenz, bevor sie im Spiel verwendet wird. Die Dateien selbst stehen nicht im Git (siehe `.gitignore`), diese Liste schon.

| Datei | Quelle | Lizenz | Notiz |
|---|---|---|---|

Derzeit gibt es keine Asset-Dateien:
- Die fünf Geräusche der Kampf-Probe (Schlag, Treffer, schwerer Treffer, Ausweichen, Ankündigung) erzeugt `kampf_probe/geraeusche.gd` beim Start im Code. Sie brauchen keine Lizenz.
- Figuren und Raum der Kampf-Probe bestehen aus Godots Grundformen.

## Eigene Geräusche einbinden

1. Eine Datei unter CC0 wählen, etwa aus den Audio-Paketen von Kenney (kenney.nl), und als `.ogg` oder `.wav` nach `assets/geraeusche/` legen.
2. Hier eine Zeile eintragen: Datei, Paket mit Link, Lizenz.
3. In `kampf_probe/kampf_werte.gd` unter `geraeusch_dateien` den Pfad eintragen, etwa `"treffer": "res://assets/geraeusche/treffer.ogg"`. Ein leerer Pfad behält den Platzhalter.
4. Ein falscher Pfad oder Name erscheint als Fehler in der Ausgabe. Das Spiel spielt dann den Platzhalter.
