# HELLBOUND – Storyvideo

Eine Erzählstimme erklärt die Geschichte, den Spielablauf und zwei offene Fragen, dazu laufen Bildentwürfe, Musik und Geräusche. Das Video prüft, ob [Story](story.md) und [Spielkonzept](spielkonzept.md) richtig verstanden sind, und **verrät alles**. Stand 26. Dezember 2026.

**Rückmeldung geben:** Unten links steht zu jedem Bild seine Nummer. Es reicht „12 anders“ oder „Frage 2 ja“.

| | |
|---|---|
| Datei | `storyvideo.mp4` im Projektordner, nicht im Git |
| Aufbau | Bild 1 bis 34 Geschichte, 35 bis 40 Spielablauf, 41 bis 44 zwei Fragen mit Vorschlägen der KI |
| Bilder | Entwürfe von Higgsfield in 2K, Held nach dem Modell im Spiel. Thron, Feldherr, Fürst, Rivale und zwei der drei Kameraden sind nur Vorschläge. |
| Stimme | ElevenLabs, Brian (`eleven_multilingual_v2`, Tempo 0,92) |
| Musik | Scott Buckley, wie im Hölleneinsatz ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)) |

Die beiden Fragen in Bild 42 und 43 sind beantwortet: Beide Vorschläge gelten (26. Dezember 2026, [Spielkonzept](spielkonzept.md), Abschnitt 6).

## Neu schneiden

Die Tabelle unten steuert alles. Danach im Projektordner:

1. `python werkzeuge/storybilder.py AUFTRAEGE.json` erzeugt neue Bilder und kostet Guthaben bei Higgsfield.
2. `python werkzeuge/storyvideo.py stimme` spricht nur geänderte Sätze neu ein und verbraucht Punkte bei ElevenLabs.
3. `python werkzeuge/storyvideo.py schnitt ARBEITSORDNER storyvideo.mp4` mischt und schneidet kostenlos.

## Text und Bilder

**Luft** sind zusätzliche Sekunden nach dem Satz. Ein Geräusch beginnt mit dem Bild, „nach“ heißt am Ende des Satzes, eine Zahl verschiebt es in Sekunden. Ein Name bei **Musik** wechselt das Stück. **Schrift** steht unten im Bild.

| Nr. | Sprecher | Bilddatei | Geräusche | Musik | Luft | Schrift |
|---|---|---|---|---|---|---|
| 1 | Die Menschen verlieren einen Krieg gegen die Hölle. | mauer_s261301.png | schlacht | abstieg | 0,4 | Teil 1: Die Geschichte |
| 2 | Die Dämonen kommen durch Portale. Offen gehalten werden sie mit der Lebenskraft von Gefangenen, die unten in Ketten liegen. Dort altern sie nicht, und sie sterben auch nicht. | ketten_s261302.png | ketten |  |  |  |
| 3 | Den größten Teil der Front hält die Kirche. Ihre einfachen Priester glauben ehrlich an die Götter und kämpfen mit Götterlicht. | priester_s261303.png | licht |  |  |  |
| 4 | Ihre Anführer, die Hirten, haben die Menschheit längst aufgegeben. Ihnen geht es vor allem um die eigene Macht. | ../trailer/tafel_fest_s168406.png | fest |  |  |  |
| 5 | Einst gründete die Kirche einen Orden, der in die Hölle geht: die Vorhut. Als er anfing, die Kräfte der Dämonen zu nutzen, verstieß sie ihn. | verstossen_s261304.png | heer |  | 0,3 |  |
| 6 | Mehr als einige hundert waren es nie. Ihre Elite sind die Hellbound. Der Held führt sie an, denn er ist der Klügste, der Stärkste und der Mutigste von ihnen. Auch seine drei Kameraden gehören dazu. | vier_s261300.png |  |  | 0,3 |  |
| 7 | Magier öffnen der Vorhut ein Portal in die Hölle und halten es eine Zeit lang offen. Wer dann nicht zurück ist, bleibt unten. | magierportal_s261305.png | einklang |  |  |  |
| 8 | Dann hört der Held einen Ruf, den sonst niemand hört. Tief in der Hölle steht ein Thron. Was er ist, weiß keiner, nur dass er mächtig genug ist, den Krieg zu wenden. | ruf_s261340.png | leerer_wind | gefahr |  |  |
| 9 | Die Menschheit steht am Ende. Also setzt die Vorhut alles auf einen Angriff und steigt zum Thron hinab. | angriff_s261341.png | heer |  | 0,6 |  |
| 10 | Doch jemand hat sie verraten, und der Fürst der Hölle wartet schon. Das Portal der Magier schließt sich, bevor sie zurück sind. | falle_s261306.png | portal_aus nach -0,8 | kampf | 1,4 |  |
| 11 | Vor dem Thron stehen am Ende nur noch vier, der Held und seine drei Kameraden. Sie halten stand, so lange sie können. Dann fallen auch die drei. | letzte_s261360.png | falle |  | 0,8 |  |
| 12 | Im letzten Augenblick setzt er sich auf den Thron. Der tötet jeden Menschen, der das versucht. Nur ihn nimmt er an. | bindung_s261361.png | licht nach -0,2 |  | 1,8 |  |
| 13 | Die Bindung reißt den Thron mit ihm aus der Hölle. Er erwacht in der leeren Burg der Vorhut, und auf seiner Brust glüht ein Kern. | erwachen_s261309.png | herz | abstieg | 0,6 |  |
| 14 | Stirbt er jetzt in der Hölle, steht er am Thron wieder auf. Er ist der Einzige. Und er gibt sich die Schuld, denn er ist dem Ruf gefolgt. | schuld_s261310.png | regen |  | 0,4 |  |
| 15 | Die Seelen seiner Kameraden liegen unten in Ketten. Er kann sie befreien, dann kämpfen sie als Geister an der Front. Ins Leben kehren sie nicht zurück. | kamerad_s261311.png | kette_reisst |  | 0,4 |  |
| 16 | Aus dem Thron spricht eine Stimme. Der Held hält sie für den Thron selbst. Sie erklärt ihm seine neue Kraft, und was sie sagt, stimmt. Nur wo die Gefangenen liegen, verrät sie ihm nie. | stimme_s261312.png | zweiherz | gefahr |  |  |
| 17 | Jeder Dämon hat einen Kern, der Dämonenfeuer anzieht. Besiegt der Held ihn, behält er einen Teil davon für seinen eigenen. Der Rest fließt zurück in die Hölle und wird wieder ein Dämon. | kern_s261313.png | kern |  | 0,3 |  |
| 18 | Dämonenfeuer ist im Grunde dieselbe Kraft wie das Götterlicht, nur gegensätzlich geladen. Magier verbinden beide zu einer dritten, dem Einklang. Für die Kirche ist das Ketzerei. Sie duldet die Magier nur, weil sie sie braucht. | einklang_s261307.png | einklang | abstieg |  |  |
| 19 | Auch den Helden braucht sie. Aber sie fürchtet ihn, denn immer mehr Menschen vertrauen ihm statt den Hirten. | volk_s261314.png | tor |  |  |  |
| 20 | Die Hölle war nicht immer die Hölle. Sie besteht aus Welten, die die Dämonen erobert haben. Deren Völkern haben sie auch ihre Waffen und Rüstungen geraubt. | welten_s261315.png | leerer_wind |  |  |  |
| 21 | Das Dämonenfeuer verändert auch den Helden. Hat er zu viel davon in sich, gerät er in einen Rausch. Dann tötet er sogar Gefangene, ohne es zu wollen. | rausch_s261400.png | feuer | gefahr | 0,5 |  |
| 22 | Dagegen hilft nur Götterlicht. Er findet es bei Gefallenen der eroberten Welten, in Lichtkernen und Artefakten fremder Völker. | lichtkern_s261401.png | lichtkern | abstieg | 0,4 |  |
| 23 | Halten sich Licht und Feuer die Waage, wird daraus Einklang. Der hebt die schlechten Seiten von beiden auf, und der Held bleibt er selbst. | gleichgewicht_s261410.png | einklang |  | 0,4 |  |
| 24 | In jeder Welt führt ein anderer Feldherr den Krieg. Über ihm steht der Fürst, und der herrscht über Dutzende, vielleicht Hunderte Welten. | feldherr_s261308.png | statthalter | ritual | 0,3 |  |
| 25 | Für die Dämonen ist der Held anfangs nur ein Mensch von vielen. Sie töten ihn. Er kommt wieder. Sie töten ihn noch einmal. | spott_s261316.png | falle |  | 0,4 |  |
| 26 | Am Thron kann er hören, wie sie über ihn reden. Erst spotten sie, dann fürchten sie ihn. Und irgendwann geben sie ihm einen Namen: The Revenant. | revenant_s261317.png | marsch |  | 1,2 |  |
| 27 | Auch oben spricht sich etwas herum. Befreite erzählen, wie er unten gekämpft hat, damit sie fliehen konnten. Manche haben ihn dabei sterben sehen. | flucht_s261403.png | ansturm |  | 0,3 |  |
| 28 | Und dann steht er wieder vor ihnen. | heimkehr_s261332.png |  |  | 1,2 |  |
| 29 | Fällt der Thron, ist die Welt verloren. Dasselbe gilt, wenn der Held oben in der Menschenwelt stirbt. Dann erwacht er am Thron der nächsten Welt, und alles beginnt von vorn. Nur er erinnert sich. | naechste_s261344.png | welt_faellt | abstieg | 0,4 |  |
| 30 | Auch die verlorene Welt wird ein Stück Hölle. Eines Tages kann sein Weg durch Straßen führen, die er selbst einmal verteidigt hat. | strasse_s261318.png | leerer_wind |  | 0,4 |  |
| 31 | Ganz unten wartet der Fürst, in allen Welten derselbe. Selbst im letzten Kampf nimmt er den Helden erst nicht ernst. | fuerst_s261320.png | fuerst nach 0,1 | kampf | 1,6 |  |
| 32 | Besiegt ihn der Held, versinken die Dämonen im Chaos. Und erst jetzt erfährt er, wer die ganze Zeit durch den Thron gesprochen hat. | sieg_s261345.png | esse |  | 0,5 |  |
| 33 | Es war ein Rivale des Fürsten, selbst ein gestürzter Fürst. Zwei andere hatten ihn gemeinsam betrogen. Einen davon hat der Held gerade für ihn besiegt. | rivale_s261322.png | rat | gefahr | 0,3 |  |
| 34 | Er hat den Thron dort hingestellt. Er hat den Helden gerufen, weil er seine Stärke gesehen hat. Und er hat die Vorhut verraten, damit am Ende nur einer vor dem Thron steht. Jetzt nimmt er den Platz des Fürsten ein. | platz_s261405.png | feuer |  | 1,2 |  |
| 35 | So spielt es sich: Jeder Tag verlangt eine Entscheidung. Steigt der Held in die Hölle hinab, oder kämpft er oben, wo die Front gerade bricht? | wahl_s261350.png | schlacht | ritual |  | Teil 2: So spielt es sich |
| 36 | Unten geht es Raum für Raum und Stockwerk für Stockwerk tiefer. Er findet Energie, Erz, Ausrüstung, Gefangene und manchmal einen Lichtkern. Zerstört er den Anker eines Portals, schließt es sich oben an der Front. | raum_s261362.png | feuer |  |  |  |
| 37 | Nach Hause kommt er nur durch ein Ritual. Er muss seinen Platz gegen Wellen von Dämonen halten, und zwar umso länger, je mehr Beute er trägt. | ritual_s261326.png | ansturm |  | 0,3 |  |
| 38 | Stirbt er dabei, verliert er einen Teil der Beute. Sie bleibt liegen, wo er gefallen ist, und er kann sie sich zurückholen. | beute_s261327.png | leerer_wind |  |  |  |
| 39 | Mit der Energie wird er selbst stärker, mit dem Erz die Mauern. Befreite kämpfen als Soldaten an der Front. Offiziere und Kameraden kommen als Geister dazu. | front_s261328.png | bastion |  |  | Energie für den Helden, Erz für die Mauern |
| 40 | Fast jede Welt geht verloren. Was bleibt, ist die Stufe des Spielers. Am Anfang behält der Held ein Prozent von jedem Kern, am Ende alles. | anteil_s261329.png | feuer |  | 0,4 | Von 1 % bis 100 % jedes Kerns |
| 41 | Deine Antworten sind jetzt eingebaut. Dabei sind zwei neue Fragen entstanden. | morgen_s261351.png | tor | abstieg | 0,4 | Teil 3: Zwei neue Fragen |
| 42 | Erstens: Wie spielt sich der Rausch? Mein Vorschlag: Du steuerst den Helden weiter selbst. Aber das Feuer bricht aus ihm heraus und trifft jeden in seiner Nähe, auch Gefangene. | koerper_s261331.png |  |  | 0,8 | Frage 1: Wie spielt sich der Rausch? |
| 43 | Zweitens: Wo wird aus Licht und Feuer Einklang? Mein Vorschlag: am Thron. Lichtkerne sind Beute wie alles andere, und der Held muss sie erst nach Hause bringen. | thronlicht_s261404.png |  |  | 0,8 | Frage 2: Wo entsteht der Einklang? |
| 44 | Zu jedem Bild steht unten links eine Nummer. Sag mir einfach, wo ich etwas falsch verstanden habe. | thron_s261201.png |  |  | 0,8 | Was stimmt nicht? |
| 45 | – |  | titel |  |  |  |
