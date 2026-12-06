# Herkunft und Lizenz der Assets

Jede Datei in `assets/` steht hier mit Quelle und Lizenz, bevor sie im Spiel verwendet wird. Die Dateien selbst stehen nicht im Git (siehe `.gitignore`), diese Liste schon.

| Datei | Quelle | Lizenz | Notiz |
|---|---|---|---|

Derzeit gibt es keine Asset-Dateien:
- Die fünf Geräusche der Kampf-Probe (Schlag, Treffer, schwerer Treffer, Ausweichen, Ankündigung) erzeugt `kampf_probe/geraeusche.gd` beim Start im Code. Sie brauchen keine Lizenz.
- Figuren und Raum der Kampf-Probe bestehen aus Godots Grundformen.

## KI-erzeugte Dateien

Die Rechte an einer KI-erzeugten Datei hängen am Tarif am Tag der Erzeugung, und die Anbieter ändern ihre Bedingungen mehrmals im Jahr. In der Spalte „Notiz“ stehen deshalb zusätzlich:

- Werkzeug und Modellversion, etwa „Meshy 7.1“
- Tarif am Tag der Erzeugung, etwa „Pro“, und das Datum
- Auftragstext und verwendete Vorlagenbilder
- Adresse der Lizenzbedingungen und ihr Stand
- eigene Nacharbeit, etwa in Blender oder im Bildprogramm
- der Merker „KI-erzeugt“. Steam verlangt diese Angabe bei einer Veröffentlichung.

Versuche aus Gratis-Tarifen kommen nicht nach `assets/`. Ihre Rechte sind oft eingeschränkt: Die Ergebnisse sind etwa öffentlich, nur unter CC BY 4.0 nutzbar oder nicht kommerziell nutzbar. Der Hintergrund steht im Spielkonzept, Abschnitt 9.

## Eigene Geräusche einbinden

1. Eine Datei unter CC0 wählen, etwa aus den Audio-Paketen von Kenney (kenney.nl), und als `.ogg` oder `.wav` nach `assets/geraeusche/` legen.
2. Hier eine Zeile eintragen: Datei, Paket mit Link, Lizenz.
3. In `kampf_probe/kampf_werte.gd` unter `geraeusch_dateien` den Pfad eintragen, etwa `"treffer": "res://assets/geraeusche/treffer.ogg"`. Ein leerer Pfad behält den Platzhalter.
4. Ein falscher Pfad oder Name erscheint als Fehler in der Ausgabe. Das Spiel spielt dann den Platzhalter.
