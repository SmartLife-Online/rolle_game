# Tickets — Hellbound

Arbeitspakete im Format von Smart Tickets. Die [Ticketvorlage](TICKET_TEMPLATE.md) enthält die Regeln für Format,
Inhalt und Status. Die Phasen sind die Schritte des [Umsetzungsplans](../docs/umsetzungsplan.md), Phase 0 sammelt
Arbeitsweise und Werkzeuge.

Die ersten Tickets entstanden am 6. Dezember 2026 aus dem Umsetzungsplan, den Ergebnissen des Zahlenmodells, den
Notizen zur Kampf-Probe und dem Bericht zu Technik und Assets. Sie reichen bis zur Abnahme von Teil 2a. Tickets für
Teil 2b und Schritt 3 entstehen erst nach den Entscheidungen in T10 und T04.

Am selben Tag wurden die Tickets nach drei unabhängigen Reviews überarbeitet. Neu ist T12. T03 hat einen neuen
Zuschnitt und Titel. Die Gegenproben aus den Reviews stehen in den Hinweisen der Tickets.

## Übersicht Phase 0: Arbeitsweise und Werkzeuge

| ID | Titel | Phase | Prio | Status |
|---|---|---|---|---|
| [T11](T11.md) | Auf Godot 4.8.1 wechseln | 0 | P3 | reserved |

## Übersicht Phase 1a: Kampf-Probe

| ID | Titel | Phase | Prio | Status |
|---|---|---|---|---|
| [T01](T01.md) | Kampf-Probe spielen und Schritt 1a abnehmen | 1a | P1 | todo |
| [T02](T02.md) | Fünf CC0-Geräusche in die Kampf-Probe einbinden | 1a | P2 | todo |
| [T12](T12.md) | Assets einheitlich laden und Fehlerfälle testbar machen | 1a | P2 | todo |

## Übersicht Phase 1b: Zahlenmodell

| ID | Titel | Phase | Prio | Status |
|---|---|---|---|---|
| [T03](T03.md) | Zielwerte des Zahlenmodells erst ab genug Welten bewerten | 1b | P2 | todo |
| [T04](T04.md) | Schritt 1b abnehmen und offene Entscheidungen ins Konzept übernehmen | 1b | P2 | todo |
| [T05](T05.md) | Experiment mit JEV an aufgezeichneten Spielzuständen | 1b | P3 | reserved |

## Übersicht Phase 2: Technischer Test

| ID | Titel | Phase | Prio | Status |
|---|---|---|---|---|
| [T06](T06.md) | Freie Assets für Teil 2a laden und die Animationen sichten | 2 | P1 | todo |
| [T07](T07.md) | Figuren und Animationen per Skript importieren | 2 | P1 | todo |
| [T08](T08.md) | Held als CC0-Figur mit Animationen in der Kampf-Probe | 2 | P1 | todo |
| [T09](T09.md) | Raum der Kampf-Probe aus einem CC0-Bausatz | 2 | P2 | todo |
| [T10](T10.md) | Teil 2a abnehmen und über Teil 2b entscheiden | 2 | P1 | todo |

## Reihenfolge

```text
T01 ──► T06 ──► T07 ──► T08 ──┐
          └───► T09 ──────────┼──► T10
T12 ──► T02 ──────────────────┘
T03
T04 ──► T05
T11
```

T01, T03, T04 und T12 können sofort beginnen. T02 folgt auf T12, und auch T08 und T09 nutzen die Ladefunktion aus
T12. T06 wartet auf die Entscheidung aus T01, weil der Umsetzungsplan nach jedem Schritt entscheidet, ob es wie
geplant weitergeht. Ändert die Entscheidung in T04 Regeln oder Werte der Simulation, entsteht dafür ein Folgeticket.
