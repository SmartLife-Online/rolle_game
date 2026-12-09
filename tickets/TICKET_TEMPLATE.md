# Ticketvorlage

Vorlage für ein einzelnes, klar abgegrenztes Arbeitspaket. Sie folgt dem Ticketformat von Smart Tickets, damit sich
die Tickets dort lesen, umsetzen, prüfen und abschließen lassen. Für ein neues Ticket die Kopiervorlage unten nach
`tickets/TXX.md` kopieren, alle Platzhalter ersetzen und eine Zeile in der Übersicht von [README.md](README.md)
ergänzen.

## Format und Inhalt

- Die erste nichtleere Zeile folgt dem Muster `**T00 — Titel** · P1 · Phase 1a`. Daraus liest Smart Tickets Titel und
  Metadaten. Direkt danach folgt der einzige ```` ```yaml ````-Block des gesamten Tickets mit den sieben Feldern aus
  der Tabelle. Weitere Beispiele stehen in einem ```` ```text ````-Block. Ein zweiter ```` ```yaml ````-Block macht die
  Metadaten ungültig.
- Die Phasen sind die Schritte des [Umsetzungsplans](../docs/umsetzungsplan.md): `1a`, `1b`, `2` und `3`, bei
  Schritt 4 seine Teile `4a` bis `4e`. Phase `0` sammelt Arbeitsweise und Werkzeuge, die zu keinem Schritt gehören.
- Ein Ticket bleibt kurz: nur die Aufgaben, Kriterien und Hinweise, die das Ergebnis braucht. Je Testfall ein Satz.
- Ein Ticket beschreibt ein überprüfbares Ergebnis und ist klein genug für einen Durchgang aus Umsetzung und Review.
  Unabhängige Ergebnisse kommen in getrennte Tickets. Reine Mechanik ohne beobachtbares Ergebnis rechtfertigt kein
  Ticket.
- Arbeit des Inhabers, etwa Spielen, Urteilen, Entscheiden oder Assets laden, steht in den Aufgaben ausdrücklich mit
  „Inhaber“. Spielgefühl und Look beurteilt nur ein Mensch. Die KI erfindet keine Spieleindrücke und keine Nachweise.
  Ein Urteil des Inhabers steht als Ergebnis in einem Satz, ohne Wortlaut und ohne Angaben zur Sitzung.
- `files` nennt die geplanten Dateien und Ordner relativ zum Repo, einschließlich Tests, Dokumentation, der eigenen
  Ticketdatei und `tickets/README.md` (Statusspalte). Erforderliche Änderungen an weiteren Pfaden im Repo sind
  erlaubt und werden in den Umsetzungshinweisen genannt. Änderungen außerhalb des Repos brauchen die Freigabe des
  Inhabers.
- Asset-Dateien stehen nie in `files`, denn sie kommen nie ins Git (AGENTS.md). Ihre Zeile in `assets/QUELLEN.md`
  steht dagegen in `files`.
- Code startet und besteht seine Tests auch ohne Dateien in `assets/`, denn ein frischer Klon hat keine. Ein leerer
  Asset-Pfad in den Werten bedeutet Grundformen oder Platzhalter. Ein Pfad zu einer fehlenden Datei erscheint als
  Fehlermeldung mit dem Pfad. Vorbild ist `geraeusch_dateien` in `kampf_probe/kampf_werte.gd`.
- Dieselbe Datei in mehreren Tickets erzwingt keine Reihenfolge.
- Akzeptanzkriterien beschreiben beobachtbares Verhalten. Mindestens Happy Path, ein relevanter Fehlerfall und eine
  Regression beziehungsweise Sicherheitsgrenze sind abgedeckt.
- Bezüge nennen den Abschnitt, statt dessen Inhalt zu wiederholen: „Plan 2a“ für den
  [Umsetzungsplan](../docs/umsetzungsplan.md), „Konzept 9“ für das [Spielkonzept](../docs/spielkonzept.md),
  „Ergebnisse“ für die [Ergebnisse des Zahlenmodells](../docs/ergebnisse-zahlenmodell.md) und „Bericht“ für
  [Technik und Assets für Hellbound](<../reports/Technik und Assets für Hellbound.md>).
- API-Schlüssel und personenbezogene Daten gehören weder ins Ticket noch in Tests oder Nachweise.
- Ziel, Aufgaben, Akzeptanzkriterien und Testfälle bleiben nach Freigabe verbindlich. Abweichungen werden in den
  Umsetzungshinweisen festgehalten.

## Metadaten

| Feld | Bedeutung |
|---|---|
| `id` | Ticket-ID `T` plus mindestens zwei Ziffern, identisch zu Dateiname und Kopfzeile. |
| `titel` | Kurzer, eindeutiger Titel, identisch zur Kopfzeile. |
| `phase` | Schritt des Umsetzungsplans als String, etwa `"1a"` oder `"2"`, bei Schritt 4 der Teil, etwa `"4a"`. |
| `prio` | `P0` kritisch, `P1` hoch, `P2` normal, `P3` nachrangig oder reserviert. |
| `status` | `todo`, `in_progress`, `review`, `done`, `closed_no_go` oder `reserved` (siehe unten). |
| `depends_on` | Nur direkte fachliche Vorgänger. `[]`, wenn es keine gibt. |
| `files` | Geplanter Änderungsumfang. Ein Eintrag mit abschließendem `/` bezeichnet einen Ordner. |

`prio` bewertet Kritikalität und Dringlichkeit des **eigenen** Ergebnisses, nicht die Startreihenfolge. Die
Reihenfolge ergibt sich aus `phase` und `depends_on`.

## Kopiervorlage

````markdown
**T00 — Kurztitel** · P1 · Phase 1a

```yaml
id: T00
titel: "Kurztitel"
phase: "1a"
prio: P1
status: todo
depends_on: []
files:
  - kampf_probe/<datei>
  - tests/<datei>
  - tickets/T00.md
  - tickets/README.md
```

## Ziel

Nach Abschluss dieses Tickets …

Der für den Inhaber oder andere Tickets beobachtbare Nutzen ist …

## Aufgaben

- …
- Relevante Fehlerfälle offen melden, statt sie mit stillen Ersatzwerten zu kaschieren.
- Passende automatisierte Tests ergänzen.

## Akzeptanzkriterien

- [ ] Der Happy Path liefert …
- [ ] Bei … erscheint …, ohne unerwünschte Seiteneffekte.
- [ ] Bestehendes Verhalten von … bleibt unverändert.
- [ ] Keine Asset-Datei und kein Schlüssel gelangt ins Git.

## Testfälle

- **Happy Path:** *Given* … *When* … *Then* …
- **Fehlerfall:** *Given* … *When* … *Then* …
- **Regression/Sicherheit:** *Given* … *When* … *Then* …
- **Automatisierter Check:** nur die nötigen Befehle aus der Tabelle in `AGENTS.md` nennen, etwa die Skriptprüfung,
  den Test der Kampf-Probe, den Test des Zahlenmodells und die kurze Simulation → alle grün.
- **Manueller Nachweis:** …; entfällt, wenn vollständig automatisiert abgedeckt.

## Nicht ändern (Out of Scope)

- …
- Keine Refactorings außerhalb des Ticket-Scope.

## Hinweise

- Einfachster Weg: …; bewusst nicht: …
- Risiken, Reihenfolge oder offene Punkte, bei denen beim Inhaber nachgefragt wird: …

## Umsetzungshinweise für die Review-KI

<!-- Wird von der Umsetzung ausgefüllt. Selbstauskunft für das Review, keine Anforderung. -->
````

## Status-Lebenszyklus

- `todo`: entscheidungsreif, aber noch nicht begonnen.
- `in_progress`: Umsetzung läuft oder ein geforderter Nachweis steht noch aus.
- `review`: Anforderungen erfüllt und alle geforderten Prüfungen tatsächlich gelaufen.
- `done`: fachlich abgenommen. Setzt nur der Inhaber.
- `closed_no_go`: ohne Umsetzung geschlossen, erfüllt keine fachliche Abhängigkeit. Setzt nur der Inhaber. Der Grund
  steht in den Umsetzungshinweisen.
- `reserved`: Platzhalter, noch nicht zur Umsetzung freigegeben (`prio: P3`).

Bei einem Statuswechsel werden das YAML-Feld `status` und die Statuszelle der eigenen Zeile in `tickets/README.md`
gemeinsam geändert.

Ist eine geforderte Prüfung nicht durchführbar, etwa weil sie Assets oder den PC des Inhabers braucht, wird das in
den Umsetzungshinweisen offen festgehalten, und der Status bleibt `in_progress`.

Die Umsetzungshinweise sind eine kurze Liste, höchstens etwa zehn Zeilen: Abweichungen vom Ticket (sonst „Keine.“),
geänderte Pfade außerhalb von `files`, die gelaufenen Prüfungen mit Ergebnis und was offen ist. Gibt es
Auslegungsentscheidungen oder Stellen mit erhöhtem Prüfbedarf, stehen sie knapp dabei. Kein Verlauf der Arbeit,
keine Nacherzählung von Reviews und nichts, was schon in `docs/` steht.
