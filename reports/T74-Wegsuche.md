# Messprotokoll zu T74 – Wegsuche und Ausweichen

Für die CPU-Abnahme von [T74](../tickets/T74.md) gilt die erste Tabelle mit vier und sechs Säulen. Gemessen wurde der Endstand mit allen Korrekturen für Start und Ziel in überlappenden Sperren, für fernere Zielränder und schräge Ausstiege.

## CPU-Messung mit 40 Gegnern

Ryzen 7 2700X, Godot 4.7.2 im Kopfmodus bei 60 Physikschritten je Spielsekunde. Je Raum liefen 20 Imps, 12 Brecher und 8 Hexer mit den Seeds 713, 7001 und 20001. Nach je 180 Aufwärmschritten wurden 1.200 Schritte gemessen. Der unverwundbare Held lief dabei jeweils 130 m auf derselben Außenrunde und konnte durch Gegner laufen. Die Gegner behielten ihre normalen Kollisionen.

Für T73 gelten die archivierten Messläufe mit einer Planung je Physikschritt. T74 wurde mit dem physikbasierten Wegrhythmus, dem sofortigen Laufmoduswechsel des Hexers und dem verbesserten Ausweichen im gleichen Aufbau neu gemessen. Als Tonstand diente die T74-Reviewfassung. Für eine gemeinsame Neumessung fehlt der damalige lauffähige T73-Code.

Die Wegzeit umfasst Wegpunkt- beziehungsweise Routensuche und Säulengeometrie. Der ganze Schritt wurde in separaten Läufen ohne Funktionszähler ab Ende der Eingabevorgabe bis zum nächsten Physiksignal gemessen.

| Säulen | Wegfunktionen T73 → T74 | Ersparnis der Wegfunktionen je Schritt | Ganzer Schritt T73 → T74 | Schritte über 16,67 ms T73 → T74 |
|---|---|---|---|---|
| 4 | 2,67 → 0,47 ms | 2,20 ms | 10,68 → 7,24 ms | 209 → 15 von 3.600 |
| 6 | 5,27 → 0,70 ms | 4,57 ms | 12,80 → 6,35 ms | 347 → 3 von 3.600 |

Je Seed (713, 7001, 20001) lagen die Wegfunktionen bei 0,45, 0,51 und 0,45 ms mit vier Säulen und 0,84, 0,58 und 0,68 ms mit sechs, der ganze Schritt bei 6,67, 7,95 und 7,10 ms bzw. 6,52, 6,40 und 6,14 ms.

Bei drei Planungen je Spielsekunde spart allein die gemeinsame Zielprüfung im Mittel weitere 0,020 ms je Physikschritt bei vier Säulen und 0,059 ms bei sechs. Dafür wurden dieselben aufgezeichneten Anfragen je Seed achtmal paarweise mit und ohne gemeinsame Berechnung abgespielt. Alle Wegpunkte stimmten überein. Im Spiel entfielen dadurch 59 % bzw. 64 % der Zielprüfungen für Umwege.

## Stillstand an Säulen mit 40 Gegnern

Vor der Änderung am Ausweichen blieben Gegner bei drei Wegprüfungen je Spielsekunde zeitweise im Gedränge an Säulen hängen. Der Test erfasste jeden Gegner in jedem Physikschritt. Eine Blockade zählte, wenn der Gegner trotz Laufabsicht mindestens eine Sekunde in einem Feld von 25 × 25 cm blieb, mit höchstens 1 m Abstand zwischen Körper und Säule. Angriffe, Zaubern und gewolltes Warten waren ausgenommen. Direkter Säulenkontakt wurde über die Physikkollision erfasst.

Zwölf Läufe über je 60 Spielsekunden mit je 20 Imps, 12 Brechern und 8 Hexern, den Seeds 713, 7001 und 20001 und zwei Wegen je Raum. Auf der Außenrunde lief der unverwundbare Held wie in der CPU-Messung durch Gegner. Auf der Querstrecke nutzte er die normalen Körperkollisionen und bei Bedarf Ausweichrollen. Er legte je Lauf 390–434 m zurück.

| Säulen | Blockaden in Säulennähe | Davon mit direktem Säulenkontakt | Längster Stillstand in Säulennähe |
|---|---:|---:|---:|
| 4 | 197 | 2 | 4,60 s |
| 6 | 302 | 0 | 7,53 s |

Beide Blockaden mit Säulenkontakt trafen Brecher mit Seed 713, auf jeder Strecke einen. In 489 der 499 Blockaden berührte der Gegner einen Nachbarn oder hatte ihn unmittelbar in Laufrichtung vor sich. Die Wegsuche meldete in allen zwölf Läufen einen erreichbaren Weg, wenn sie einen Umweg suchte.

Im Standardraum mit vier Säulen war der Fall auf dem damaligen Stand mit Seed 713 reproduzierbar. Auf der Querstrecke mit normalen Kollisionen und Ausweichrollen blieb der 16. erzeugte Gegner (Brecher) ab 14,3 s für 2,73 s vor der Säule bei (−6, 4). Davon berührte er sie 1,10 s ohne Unterbrechung. In 154 von 165 Schritten stand ein anderer Gegner direkt vor ihm. Bei 17,5 s war er über einen Meter weiter. Die Wiederholung ergab dieselbe Bewegungsspur.

Im Nachtest hatte dieser Brecher keinen Stau an der Säule bei (−6, 4). Eine vollständige Passage ist für ihn nicht belegt. In zwölf Läufen gab es 108 Brecher-Staus in Säulennähe, alle ohne direkten Säulenkontakt. [Nachtest in T73](../tickets/T73.md#nachtest-mit-40-gegnern)

<details>
<summary>Archiv vom 11. Dezember 2026 · Ausweichen vor der Anpassung von Jagdziel und Hexer-Laufmodus</summary>

Die Paarmessung stammt aus der Fassung vor den Korrekturen an Ausweichen, Jagdziel, Ansturm und Hexer-Laufmodus. Die Ersparnis lässt sich nicht auf die heutige Wegsuche übertragen.

Verglichen wurden die Ausweichsteuerung vor und nach der Änderung aus T73, beide mit drei Wegplanungen je Spielsekunde und geteiltem Wegenetz je Körperradius. Auf der Außenrunde liefen dieselben 20 Imps, 12 Brecher und 8 Hexer wie in der ersten CPU-Messung mit den Seeds 713, 7001 und 20001. Der unverwundbare Held konnte durch Gegner laufen und legte in jedem Messfenster 130 m zurück. Gegner behielten ihre normalen Kollisionen.

Godot 4.7.2 im Kopfmodus auf dem Ryzen 7 2700X, 60 Physikschritte je Spielsekunde. Die frühere Steuerung wurde für die Messung rekonstruiert. Die Positionen und Zustände der Gegner in Säulennähe stimmten an beiden Messgrenzen mit den gespeicherten Bewegungsspuren der jeweiligen Variante überein.

| Mittel je Physikschritt für alle 40 Gegner | 4 Säulen vorher → jetzt | 6 Säulen vorher → jetzt |
|---|---:|---:|
| CPU-Zeit des gesamten Godot-Prozesses | 8,84 → 7,60 ms | 8,42 → 7,76 ms |
| Eingesparte Prozess-CPU-Zeit | **1,24 ms (14 %)** | **0,66 ms (8 %)** |
| Laufzeit der Ausweichfunktion einschließlich Nachbarabstand | 2,40 → 2,02 ms | 2,61 → 2,09 ms |
| Verstrichene Zeit je Schritt einschließlich Eingabevorgabe | 7,78 → 6,69 ms | 7,66 → 6,60 ms |

36 Läufe mit je 180 Aufwärm- und 1.200 Messschritten. Windows erfasste die Benutzer- und Kernelzeit aller Godot-Threads in 24 Läufen ohne Funktionsmessung, paarweise mit umgekehrter Startreihenfolge wiederholt. Das Zeitfenster umfasst hier auch die Eingabevorgabe des Messskripts. In elf von zwölf Paaren sank die Prozess-CPU-Zeit. In einem Paar mit sechs Säulen stieg sie um 0,34 ms je Schritt. Die Laufzeit in `_laufen_mit_abstand()` wurde in zwölf separaten Läufen gemessen und sank in allen sechs Paaren.

Die Werte sind Mittel in Millisekunden je Physikschritt, jeweils frühere → verbesserte Ausweichsteuerung. Die Spalten zur Prozess-CPU enthalten je ein Paar aus zwei Läufen ohne Funktionsmessung. Die letzte Spalte enthält die separaten Messläufe mit Zähler.

| Säulen | Seed | Prozess-CPU, erstes Paar | Prozess-CPU, umgekehrte Reihenfolge | Laufzeit der Ausweichfunktion |
|---:|---:|---:|---:|---:|
| 4 | 713 | 8,3333 → 7,3568 | 9,4401 → 8,2422 | 2,4615 → 2,0402 |
| 4 | 7001 | 8,7240 → 7,4089 | 8,9453 → 7,6953 | 2,3804 → 2,0383 |
| 4 | 20001 | 8,7760 → 7,1094 | 8,8151 → 7,7995 | 2,3574 → 1,9911 |
| 6 | 713 | 8,4766 → 7,2266 | 9,1797 → 8,0729 | 2,7443 → 1,9945 |
| 6 | 7001 | 8,3073 → 7,6562 | 8,0339 → 7,6172 | 2,4584 → 2,1140 |
| 6 | 20001 | 8,2682 → 7,3828 | 8,2812 → 8,6198 | 2,6169 → 2,1532 |

</details>
