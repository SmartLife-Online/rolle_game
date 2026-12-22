class_name KampfWerte
extends RefCounted
## Alle Spielwerte der Kampf-Probe an einer Stelle.
##
## Ändern, speichern und die Probe neu starten. Im Editor `kampf_probe.tscn`
## öffnen und F6 drücken oder `godot --path . res://kampf_probe/kampf_probe.tscn` ausführen.
## Zeiten in Sekunden, Strecken in Metern, Tempo in Metern pro Sekunde,
## Winkel in Grad. Schaden und Leben in Lebenspunkten.

# --- Held ---------------------------------------------------------------

var held_leben: float = 100.0
var held_tempo: float = 6.5
## Tempo während Schlag, Aufladen und Stoß.
var held_tempo_im_angriff: float = 2.0
var held_radius: float = 0.4
## Kurze Unverwundbarkeit nach einem erlittenen Treffer, damit mehrere
## Gegner den Helden nicht im selben Augenblick zerlegen. Ein Hieb löst sie
## nicht aus, sonst schluckte er einen folgenden großen Angriff.
var held_unverwundbar_nach_treffer: float = 0.5
## Faktor auf den Schaden, den ein Hieb dem Helden zufügt (1 = voller Schaden).
## Die Werte der Gegner bleiben dabei unverändert. Ein Talent senkt ihn.
var held_hieb_schaden_faktor: float = 1.0

# Glutwacht. Der Winkel ist die gesamte Breite vor dem Helden.
var block_winkel: float = 120.0
var block_tempo_faktor: float = 0.5
var block_schaden_faktor: float = 0.3
var parade_fenster: float = 0.18
## Ab dem Heben. Erneutes Drücken in der Sperre gibt nur normale Deckung.
var parade_sperre: float = 0.5
var parade_glut: float = 10.0
var konter_fenster: float = 0.65
var konter_schaden_faktor: float = 1.5
var konter_ausholen: float = 0.11
var konter_nachlauf: float = 0.24
var trefferstopp_parade: float = 0.075

# Schlagfolge aus drei Treffern, je Feld ein Wert pro Treffer.
var schlag_schaden: Array[float] = [10.0, 10.0, 18.0]
var schlag_reichweite: Array[float] = [2.2, 2.2, 2.6]
var schlag_winkel: Array[float] = [110.0, 110.0, 170.0]
## Zeit vom Klick bis zum Treffermoment.
var schlag_ausholen: Array[float] = [0.07, 0.07, 0.12]
## Zeit nach dem Treffermoment, bis der Held wieder frei ist.
var schlag_nachlauf: Array[float] = [0.16, 0.16, 0.32]
## Wucht gegen die Standfestigkeit der Gegner: Ist sie mindestens so hoch,
## gerät der Gegner ins Taumeln und bricht seinen Angriff ab.
var schlag_wucht: Array[int] = [1, 1, 2]
var schlag_rueckstoss: Array[float] = [3.0, 3.0, 7.0]
## Kleiner Schritt nach vorn bei jedem Schlag.
var schlag_vorschritt: float = 4.0
## So lange nach einem Schlag setzt ein weiterer Klick die Folge fort.
var schlag_kettenfenster: float = 0.35

# Schwerer Schlag, aufladbar.
var schwer_ladezeit: float = 0.9
var schwer_schaden_min: float = 22.0
var schwer_schaden_max: float = 55.0
var schwer_reichweite_min: float = 2.4
var schwer_reichweite_max: float = 3.2
var schwer_winkel: float = 150.0
var schwer_rueckstoss: float = 12.0
## Ab diesem Ladeanteil hat der schwere Schlag Wucht 3 statt 2.
var schwer_volle_wucht_ab: float = 0.6
var schwer_ausholen: float = 0.06
var schwer_nachlauf: float = 0.4

# Glut: der Vorrat für Zauber. Der Held beginnt jeden Kampf mit voller Glut.
var glut_max: float = 100.0
## Glut je Gegner, den ein Schlag der Schlagfolge oder der schwere Schlag trifft.
var glut_je_treffer: float = 3.0
## Glut je Sekunde, nur solange Gegner im Raum sind.
var glut_je_sekunde: float = 2.0

# Dämonischer Stoß: trifft alle Gegner im Umkreis und wirft sie zurück.
var stoss_radius: float = 4.0
var stoss_schaden: float = 12.0
var stoss_rueckstoss: float = 16.0
var stoss_wucht: int = 3
## Kosten in Glut. Die Glut begrenzt, wie oft der Stoß fällt.
var stoss_glut: float = 40.0
## Kurze Sperre nach dem Stoß. Wie oft er fällt, begrenzt die Glut (stoss_glut).
var stoss_abklingzeit: float = 1.0
var stoss_nachlauf: float = 0.3

# Rundumschlag: die Fähigkeit aus dem fünften Talent der Klinge. Ein Hieb im
# Kreis trifft alle Gegner im Umkreis der Klinge.
## Schaltet die Fähigkeit frei. held_werte.gd setzt den Wert mit dem Talent.
var rundumschlag_frei: bool = false
var rundumschlag_radius: float = 3.2
## Wächst mit der Stärke wie der Schaden der Schläge.
var rundumschlag_schaden: float = 25.0
var rundumschlag_rueckstoss: float = 9.0
var rundumschlag_wucht: int = 2
## Kosten in Glut.
var rundumschlag_glut: float = 30.0
## Sperre nach dem Auslösen.
var rundumschlag_abklingzeit: float = 4.0
## Zeit von der Taste bis zum Treffermoment.
var rundumschlag_ausholen: float = 0.18
## Zeit nach dem Treffermoment, bis der Held wieder frei ist.
var rundumschlag_nachlauf: float = 0.35

# Glutbastion: die Fähigkeit aus dem fünften Talent des Bollwerks. Für kurze
# Zeit nimmt der Held weniger Schaden und wird nicht zurückgeworfen.
## Schaltet die Fähigkeit frei. held_werte.gd setzt den Wert mit dem Talent.
var glutbastion_frei: bool = false
## So lange wirkt sie.
var glutbastion_dauer: float = 5.0
## Faktor auf jeden Schaden am Helden, solange sie wirkt (0,5 = halber Schaden).
## Bei einem Hieb kommt held_hieb_schaden_faktor dazu.
var glutbastion_schaden_faktor: float = 0.5
## Kosten in Glut.
var glutbastion_glut: float = 30.0
## Sperre nach dem Auslösen. Sie läuft schon, während die Glutbastion wirkt.
var glutbastion_abklingzeit: float = 12.0
## Zeit von der Taste bis zur Wirkung. Mit 0 wirkt sie sofort beim Auslösen.
var glutbastion_ausholen: float = 0.0
## Zeit danach, bis der Held wieder frei ist.
var glutbastion_nachlauf: float = 0.3

# Feuerlanze: die Fähigkeit aus dem fünften Talent der Höllenmacht. Ein Geschoss
# fliegt in Blickrichtung und trifft jeden Gegner auf seiner Linie einmal. Wände,
# Säulen und geschlossene Tore halten es auf (feuerlanze.gd).
## Schaltet die Fähigkeit frei. held_werte.gd setzt den Wert mit dem Talent.
var feuerlanze_frei: bool = false
## Zauberschaden je getroffenem Gegner. Wächst mit der Macht wie der des Stoßes.
var feuerlanze_schaden: float = 28.0
## Tempo des Geschosses. Muss wie feuerlanze_reichweite über 0 liegen.
var feuerlanze_tempo: float = 30.0
## So weit fliegt das Geschoss höchstens.
var feuerlanze_reichweite: float = 18.0
## Halbe Breite der Linie: Getroffen ist ein Gegner, dessen Rand der Flugbahn so
## nah kommt.
var feuerlanze_radius: float = 0.3
## Wirft den Getroffenen in Flugrichtung.
var feuerlanze_rueckstoss: float = 4.0
var feuerlanze_wucht: int = 1
## Kosten in Glut.
var feuerlanze_glut: float = 25.0
## Sperre nach dem Auslösen.
var feuerlanze_abklingzeit: float = 2.5
## Zeit von der Taste bis zum Abschuss.
var feuerlanze_ausholen: float = 0.2
## Zeit nach dem Abschuss, bis der Held wieder frei ist.
var feuerlanze_nachlauf: float = 0.25

# Ausweichen
var ausweichen_tempo: float = 17.0
var ausweichen_dauer: float = 0.2
var ausweichen_unverwundbar: float = 0.28
var ausweichen_abklingzeit: float = 0.45

# --- Heldenausbau -------------------------------------------------------
# Was ein Punkt je Attribut und jedes Talent im Kampf bringt. held_werte.gd
# rechnet damit die Werte der Datei um, bevor der Held entsteht.

## Stärke: Anteil je Punkt, um den jeder Eintrag von schlag_schaden,
## schwer_schaden_min/max und rundumschlag_schaden wächst (0,1 = 10 %).
var staerke_schaden_je_punkt: float = 0.1
## Zähigkeit: Lebenspunkte je Punkt auf held_leben.
var zaehigkeit_leben_je_punkt: float = 10.0
## Macht: Glut je Punkt auf glut_max.
var macht_glut_je_punkt: float = 10.0
## Macht: Anteil je Punkt, um den der Schaden der Zauber wächst, hier
## stoss_schaden und feuerlanze_schaden (0,1 = 10 %).
var macht_zauber_schaden_je_punkt: float = 0.1

# Talente: Was jedes im Kampf ändert. held_werte.gd rechnet damit je Rang.
# Ein Anteil von 0,25 steht für 25 %.

## Klinge 1: Anteil, um den jeder Eintrag von schlag_nachlauf kürzer wird.
var klinge_nachlauf_kuerzer: float = 0.25
## Klinge 2: Meter auf jeden Eintrag von schlag_reichweite und auf schwer_reichweite_min/max.
var klinge_reichweite: float = 0.4
## Klinge 3: Anteil, um den der letzte Eintrag von schlag_schaden wächst.
var klinge_abschluss_schaden: float = 0.5
## Klinge 4: Anteil, um den schwer_ladezeit kürzer wird.
var klinge_ladezeit_kuerzer: float = 0.3
# Klinge 5 schaltet den Rundumschlag frei (rundumschlag_frei, Werte oben beim Helden).

## Bollwerk 1: Lebenspunkte auf held_leben.
var bollwerk_leben: float = 25.0
## Bollwerk 2: Lebenspunkte auf heilung_nach_welle, hoelle_heilung_nach_raum
## und verteidigung_heilung_je_welle.
var bollwerk_heilung: float = 10.0
## Bollwerk 3: Sekunden auf ausweichen_unverwundbar.
var bollwerk_ausweichen_unverwundbar: float = 0.1
## Bollwerk 4: Anteil, um den held_hieb_schaden_faktor sinkt.
var bollwerk_hieb_schaden_weniger: float = 0.3
# Bollwerk 5 schaltet die Glutbastion frei (glutbastion_frei, Werte oben beim Helden).

## Höllenmacht 1: Glut auf glut_max.
var hoellenmacht_glut: float = 30.0
## Höllenmacht 2: Glut auf glut_je_treffer.
var hoellenmacht_glut_je_treffer: float = 2.0
## Höllenmacht 3: Meter auf stoss_radius.
var hoellenmacht_stoss_radius: float = 1.5
## Höllenmacht 4: Anteil, um den stoss_schaden wächst.
var hoellenmacht_stoss_schaden: float = 0.5
# Höllenmacht 5 schaltet die Feuerlanze frei (feuerlanze_frei, Werte oben beim Helden).

## Die Talente je Zweig in der Reihenfolge, in der der Held sie wählt, mit Name
## und Beschreibung für den Heldenbogen. Die Zahl je Zweig steht auch in
## sim/sim_werte.gd (held_talente_je_zweig). Der Eintrag an Stelle n gehört zu
## Rang n + 1 in held_werte.gd.
var talente: Dictionary[String, Array] = {
	"klinge": [
		Talent.new("Schnelle Hand", "Der Nachlauf der Schlagfolge ist %s kürzer." % _prozent(klinge_nachlauf_kuerzer)),
		Talent.new("Lange Klinge", "Schlagfolge und schwerer Schlag reichen %s m weiter." % _zahl(klinge_reichweite)),
		Talent.new("Harter Abschluss", "Der dritte Treffer der Schlagfolge macht %s mehr Schaden." % _prozent(klinge_abschluss_schaden)),
		Talent.new("Rasche Wucht", "Die Ladezeit des schweren Schlags ist %s kürzer." % _prozent(klinge_ladezeit_kuerzer)),
		Talent.new("Rundumschlag", "Schaltet den Rundumschlag frei: Ein Hieb im Kreis trifft alle Gegner im Umkreis von %s m mit %s Schaden, mehr mit Stärke. Er kostet %s Glut." % [
				_zahl(rundumschlag_radius), _zahl(rundumschlag_schaden), _zahl(rundumschlag_glut)]),
	],
	"bollwerk": [
		Talent.new("Zäher Leib", "%s mehr Leben." % _zahl(bollwerk_leben)),
		Talent.new("Kurze Rast", "Nach einem geräumten Raum der Hölle und nach jeder Welle der Verteidigung und der Kampf-Probe heilt der Held %s Leben mehr." % _zahl(bollwerk_heilung)),
		Talent.new("Sicherer Schritt", "Beim Ausweichen bleibt der Held %s s länger unverwundbar." % _zahl(bollwerk_ausweichen_unverwundbar)),
		Talent.new("Feste Deckung", "Hiebe der Gegner machen %s weniger Schaden." % _prozent(bollwerk_hieb_schaden_weniger)),
		Talent.new("Glutbastion", "Schaltet die Glutbastion frei: %s s lang nimmt der Held %s weniger Schaden und wird nicht zurückgeworfen. Sie kostet %s Glut." % [
				_zahl(glutbastion_dauer), _prozent(1.0 - glutbastion_schaden_faktor), _zahl(glutbastion_glut)]),
	],
	"hoellenmacht": [
		Talent.new("Tiefe Glut", "%s mehr Glut." % _zahl(hoellenmacht_glut)),
		Talent.new("Glutfang", "Jeder Treffer der Schlagfolge und des schweren Schlags bringt %s Glut mehr." % _zahl(hoellenmacht_glut_je_treffer)),
		Talent.new("Weiter Stoß", "Der Dämonische Stoß reicht %s m weiter." % _zahl(hoellenmacht_stoss_radius)),
		Talent.new("Sengender Stoß", "Der Dämonische Stoß macht %s mehr Schaden." % _prozent(hoellenmacht_stoss_schaden)),
		Talent.new("Feuerlanze", "Schaltet die Feuerlanze frei: Ein Geschoss fliegt bis zu %s m weit in Blickrichtung und trifft jeden Gegner auf seiner Linie mit %s Schaden, mehr mit Macht. Wände und Säulen halten es auf. Sie kostet %s Glut." % [
				_zahl(feuerlanze_reichweite), _zahl(feuerlanze_schaden), _zahl(feuerlanze_glut)]),
	],
}

## Probestand: die Attribute des Helden in der Kampf-Probe und in einem Einsatz
## ohne übergebene Welt, Schlüssel aus HeldWerte.ATTRIBUTE → Punkte, etwa
## {"staerke": 4, "zaehigkeit": 2}. Leer bedeutet ein Held ohne Punkte. So
## lässt sich ein Held ausprobieren, ohne eine Welt zu spielen. Ein Einsatz in
## einer Welt nutzt den Probestand nie.
var probe_attribute: Dictionary[String, int] = {}
## Probestand: die Zahl der gewählten Talente je Zweig aus `talente`, etwa
## {"klinge": 2, "hoellenmacht": 4}. Leer bedeutet ein Held ohne Talente. Gilt
## wie probe_attribute nur ohne übergebene Welt.
var probe_talente: Dictionary[String, int] = {}

# --- Treffergefühl ------------------------------------------------------

## Trefferstopp: Das ganze Spiel läuft kurz fast still.
var trefferstopp_leicht: float = 0.045
var trefferstopp_abschluss: float = 0.08
var trefferstopp_schwer_min: float = 0.06
var trefferstopp_schwer_max: float = 0.13
var trefferstopp_stoss: float = 0.07
var trefferstopp_rundumschlag: float = 0.09
var trefferstopp_feuerlanze: float = 0.05
var trefferstopp_held: float = 0.09
## Spieltempo während des Trefferstopps (0,03 = 3 %).
var trefferstopp_zeitfaktor: float = 0.03

## Kamerawackeln je Ereignis, 0 bis 1.
var wackeln_leicht: float = 0.12
var wackeln_abschluss: float = 0.25
var wackeln_schwer: float = 0.45
var wackeln_stoss: float = 0.35
var wackeln_rundumschlag: float = 0.3
var wackeln_feuerlanze: float = 0.15
var wackeln_held: float = 0.5
var wackeln_bodenschlag: float = 0.3
var wackeln_max_versatz: float = 0.45
var wackeln_abklingen: float = 1.8

var blitz_dauer: float = 0.1

# --- Imp: schnell und schwach -------------------------------------------

var imp_leben: float = 30.0
var imp_tempo: float = 5.0
var imp_radius: float = 0.4
## Dauer der Ankündigung, angezeigt als Linie am Boden.
var imp_ankuendigung: float = 0.5
var imp_sprung_weite: float = 5.0
var imp_sprung_tempo: float = 18.0
var imp_schaden: float = 10.0
var imp_rueckstoss: float = 8.0
var imp_erholung: float = 0.7
## Der Imp stürmt zwischen imp_ansturm_ab und imp_angriffsabstand an. Näher
## am Helden schließt er auf und schlägt Hiebe.
var imp_angriffsabstand: float = 4.5
var imp_ansturm_ab: float = 2.5
## Pause nach dem Ansturm bis zum nächsten Ansturm. Ein Hieb darf gleich nach
## der Erholung folgen.
var imp_abklingzeit: float = 1.5
var imp_standfestigkeit: int = 1
var imp_masse: float = 1.0
var imp_taumeln: float = 0.4
# Hieb: der normale Angriff aus der Nähe, ohne Marke am Boden.
## Zeit vom Beginn des Hiebs bis zum Treffermoment.
var imp_hieb_ausholen: float = 0.3
## So viele Sekunden vor dem Treffermoment setzt das Fauchen ein.
var imp_fauchen_vorlauf: float = 0.067
## Zeit nach dem Treffermoment, bis der Imp wieder jagt.
var imp_hieb_nachlauf: float = 0.3
## Vom Mittelpunkt des Imps, dazu kommt held_radius.
var imp_hieb_reichweite: float = 1.0
var imp_hieb_winkel: float = 110.0
var imp_hieb_schaden: float = 6.0
var imp_hieb_rueckstoss: float = 2.0
## Pause nach einem Hieb, bis zum nächsten Angriff.
var imp_hieb_abklingzeit: float = 0.6

# --- Brecher: langsam und zäh -------------------------------------------

var brecher_leben: float = 150.0
var brecher_tempo: float = 2.2
var brecher_radius: float = 0.75
## Dauer der Ankündigung, angezeigt als Kreis am Boden.
var brecher_ankuendigung: float = 1.1
var brecher_schlag_radius: float = 2.6
## Abstand der Kreismitte vor dem Brecher.
var brecher_schlag_vorne: float = 1.0
var brecher_schaden: float = 28.0
var brecher_rueckstoss: float = 14.0
var brecher_erholung: float = 1.1
var brecher_angriffsabstand: float = 2.8
## Pause nach dem Bodenschlag bis zum nächsten Bodenschlag. Bis dahin schlägt
## der Brecher Hiebe, den ersten gleich nach der Erholung.
var brecher_bodenschlag_abklingzeit: float = 5.0
var brecher_standfestigkeit: int = 3
var brecher_masse: float = 3.0
var brecher_taumeln: float = 0.6
# Hieb, wie beim Imp.
var brecher_hieb_ausholen: float = 0.5
var brecher_hieb_nachlauf: float = 0.4
## Vom Mittelpunkt des Brechers, dazu kommt held_radius.
var brecher_hieb_reichweite: float = 1.6
var brecher_hieb_winkel: float = 110.0
var brecher_hieb_schaden: float = 15.0
var brecher_hieb_rueckstoss: float = 4.0
var brecher_hieb_abklingzeit: float = 1.0

## Ein Glutwächter ersetzt in einem Höllenraum zwei Brecher. Er teilt deren
## Ankündigungen, Reichweiten, Laufwege und Abklingzeiten.
var glutwaechter_leben: float = 300.0
var glutwaechter_schaden: float = 42.0
var glutwaechter_hieb_schaden: float = 22.0
var glutwaechter_hoehe: float = 3.25

# --- Hexer: schwach, zaubert aus der Ferne ---------------------------------
# Der Hexer hält Abstand zum Helden und wirkt aus der Ferne einen Zauber. Der
# Zauber braucht seine Wirkzeit: Eine goldene Linie am Boden wächst vom Hexer zum
# Helden. Erreicht sie ihn, trifft der Zauber. Jeder Treffer am Hexer bricht ihn
# ab, dann beginnt der Hexer von vorn. Einen anderen Fernangriff hat er nicht.

var hexer_leben: float = 20.0
var hexer_tempo: float = 4.0
var hexer_radius: float = 0.4
## Wirkzeit des Zaubers, angezeigt als Linie am Boden. Muss über 0 liegen.
var hexer_wirkzeit: float = 2.0
## Zwischen Fluchtabstand und Reichweite beginnt der Hexer den Zauber bei freier
## Sicht zum Helden. Bei verdeckter Sicht sucht er einen Platz zum Zaubern und
## nähert sich dabei nur bis kurz vor den Fluchtabstand. Ist der Held näher als
## der Fluchtabstand, weicht er zurück, außerhalb der Reichweite rückt er nach.
## Einen begonnenen Zauber wirkt er im Stehen zu Ende, gleich wohin der Held
## läuft. Die Reichweite muss über dem Fluchtabstand liegen.
var hexer_fluchtabstand: float = 6.0
var hexer_zauber_reichweite: float = 12.0
## Der Zauber trifft am Ende der Wirkzeit, wenn keine Wand, keine Säule und
## kein geschlossenes Tor zwischen Hexer und Held steht. Das Ausweichen schützt
## wie vor jedem Treffer.
var hexer_zauber_schaden: float = 18.0
var hexer_zauber_rueckstoss: float = 6.0
## Pause nach einem gewirkten Zauber bis zum nächsten. Nach einem abgebrochenen
## Zauber gilt sie nicht, dort bremst das Taumeln.
var hexer_zauber_abklingzeit: float = 1.5
## Den Zauber bricht jeder Treffer ab, auch einer mit weniger Wucht.
var hexer_standfestigkeit: int = 1
var hexer_masse: float = 1.0
var hexer_taumeln: float = 0.5
# Hieb, wie beim Imp: nur wenn der Held den Hexer erreicht.
var hexer_hieb_ausholen: float = 0.4
var hexer_hieb_nachlauf: float = 0.4
## Vom Mittelpunkt des Hexers, dazu kommt held_radius.
var hexer_hieb_reichweite: float = 1.0
var hexer_hieb_winkel: float = 110.0
var hexer_hieb_schaden: float = 4.0
var hexer_hieb_rueckstoss: float = 2.0
var hexer_hieb_abklingzeit: float = 1.0

# --- Wellen -------------------------------------------------------------

var erste_welle_nach: float = 1.5
var wellen_pause: float = 3.0
## Welle n bringt imp_basis + n Imps und n / 2 Brecher (abgerundet).
var imp_basis: int = 2
## Alle so vielen Wellen steigt die Zahl der Hexer pro Welle um eins. 0 schaltet sie aus.
var hexer_jede_welle: int = 3
## So lange kündigt sich ein Gegner am Boden an, bevor er erscheint.
var erscheinen_ankuendigung: float = 0.8
## Abstand zwischen dem Erscheinen zweier Gegner derselben Welle.
var erscheinen_abstand: float = 0.25
var erscheinen_mindestabstand_zum_held: float = 7.0
## Höchstens so viele Gegner kündigen gleichzeitig an oder greifen an. Der
## Zauber des Hexers zählt nicht dazu.
var max_gleichzeitige_angriffe: int = 2
var heilung_nach_welle: float = 15.0

# --- Arena --------------------------------------------------------------

var arena_breite: float = 26.0
var arena_tiefe: float = 18.0
var saeulen: Array[Vector2] = [Vector2(-6.0, -3.0), Vector2(6.0, -3.0), Vector2(-6.0, 4.0), Vector2(6.0, 4.0)]
var saeulen_groesse: float = 1.4
## So weit von einer Säule entfernt läuft ein Gegner um sie herum, zusätzlich
## zu seinem Radius (Gegner.wegpunkt()).
var saeulen_abstand: float = 0.3
## Zusätzlicher Abstand zwischen Gegnerkörpern. An Säulen lassen Gegner
## außerdem Platz für den Radius des Nachbarn.
var gegner_abstand: float = 0.4
## So oft je Spielsekunde plant ein laufender Gegner seinen Weg zum aktuellen Ziel.
const WEGPRUEFUNGEN_JE_SEKUNDE: float = 3.0

## Teile eines Bausatzes als sichtbare Hülle von Boden, Wänden und Säulen, hier
## aus dem KayKit Dungeon Pack. Leer bedeutet die Grundform dieses Teils.
## Maße und Kollision der Arena kommen weiter aus den Werten oben.
## Herkunft und Lizenz jeder Datei gehören in assets/QUELLEN.md.
var raum_teile: Dictionary[String, String] = {
	"boden": "res://assets/bausaetze/kaykit_dungeon_pack_1_1_free/Assets/gltf/floor_tile_large.gltf",
	"wand": "res://assets/bausaetze/kaykit_dungeon_pack_1_1_free/Assets/gltf/wall.gltf",
	"saeule": "res://assets/bausaetze/kaykit_dungeon_pack_1_1_free/Assets/gltf/pillar.gltf",
}
## Texturen der Höllenräume (spiel/raeume/). Fehlt eine, bestehen die Räume aus
## den Teilen oben.
var hoelle_stoffe: Dictionary[String, String] = {
	"fels_farbe": "res://assets/bausaetze/polyhaven_hoelle/dark_rock_diff_2k.jpg",
	"fels_relief": "res://assets/bausaetze/polyhaven_hoelle/dark_rock_nor_gl_2k.jpg",
	"fels_arm": "res://assets/bausaetze/polyhaven_hoelle/dark_rock_arm_2k.jpg",
	"eisen_farbe": "res://assets/bausaetze/polyhaven_hoelle/rust_coarse_01_diff_1k.jpg",
	"eisen_relief": "res://assets/bausaetze/polyhaven_hoelle/rust_coarse_01_nor_gl_1k.jpg",
	"eisen_arm": "res://assets/bausaetze/polyhaven_hoelle/rust_coarse_01_arm_1k.jpg",
	"asche_farbe": "res://assets/bausaetze/polyhaven_hoelle/burned_ground_01_diff_1k.jpg",
}
## Maße je Teil, wie es in der Datei steht: x die Länge und z die Tiefe, beide
## mittig um den Ursprung, y die Höhe der Oberseite über dem Ursprung. Bei Wand
## und Säule liegt der Ursprung am Fuß, y ist dort die ganze Höhe. Die Wand
## verläuft entlang x. Der Code vermisst die Modelle nicht, ein anderes Teil
## braucht hier seine Maße (Messung in docs/technischer-test.md).
var raum_teil_masse: Dictionary[String, Vector3] = {
	"boden": Vector3(4.0, 0.05, 4.0),
	"wand": Vector3(4.0, 4.0, 1.0),
	"saeule": Vector3(1.5, 4.0, 1.5),
}

# --- Höllentiefe: Raumkarte und Rückkehr-Ritual ---------------------------
# Für den Einsatz „Energie und Erz gewinnen“ (spiel/hoellen_einsatz.gd). Er setzt
# arena_breite, arena_tiefe und saeulen je Raum aus spiel/raumkarte.gd.

## So viele Räume liegen nebeneinander. Nach hinten folgen Reihen ohne Ende.
## Benachbarte Räume verbindet ein Ausgang. Der Held beginnt vorn in der Mitte.
var hoelle_spalten: int = 3
## Kleinstes und größtes Maß eines Raums. Der Seed wählt dazwischen, in
## Schritten von 2 m.
var hoelle_raum_breite := Vector2(20.0, 28.0)
var hoelle_raum_tiefe := Vector2(14.0, 20.0)
## Säulen stehen paarweise gespiegelt: kleinste und größte Zahl der Paare.
var hoelle_saeulenpaare := Vector2i(1, 3)
## So breit bleibt jeder Durchgang zwischen Säulen und zu den Wänden. So weit
## vor der Wand betritt der Held einen Raum.
var hoelle_durchgang: float = 2.5
## Breite eines Ausgangs in der Mitte seiner Wand.
var hoelle_ausgang_breite: float = 3.0
## Stärke der Gegner eines Raums: Ein Imp zählt 1, ein Brecher
## hoelle_brecher_staerke, ein Hexer hoelle_hexer_staerke. Die vorderste Reihe
## hat hoelle_staerke_erste_reihe, jede Reihe dahinter hoelle_staerke_je_reihe
## mehr, ohne Grenze: Irgendwann fällt jeder Held. Der Seed legt je Raum bis zu
## hoelle_staerke_streuung drauf und teilt die Stärke auf die Arten auf
## (Raumkarte.teile_auf()): Je Brecher bleibt mindestens ein Imp, je Hexer
## bleiben mindestens zwei weitere. Räume der vordersten Reihe haben keine Hexer.
var hoelle_staerke_erste_reihe: int = 2
var hoelle_staerke_je_reihe: int = 2
var hoelle_staerke_streuung: int = 1
var hoelle_brecher_staerke: int = 3
var hoelle_hexer_staerke: int = 2
## Die Gegner eines Raums stehen schon darin, wenn der Held ihn betritt. Dazu
## kommt Verstärkung: Die Hölle wird auf den Helden aufmerksam, je
## hoelle_aufmerksamkeit_alle Sekunden im Einsatz um 1. Solange in einem Raum
## gekämpft wird, erscheinen alle hoelle_verstaerkung_abstand Sekunden Gegner
## mit der Stärke der Aufmerksamkeit dazu. Sie bringen keine Beute. Wer einen
## Raum schneller räumt, sieht keine.
var hoelle_aufmerksamkeit_alle: float = 60.0
var hoelle_verstaerkung_abstand: float = 15.0
## Energie für den Helden, die jeder geräumte Raum bringt, je Stärke seiner Gegner.
var hoelle_energie_je_staerke: float = 0.125
## Erz für die Basis ist ein Fund: Mit dieser Chance liegt es in einem Raum,
## dann hoelle_erz_je_staerke je Stärke seiner Gegner. Im Mittel bringt ein
## Raum damit so viel Erz wie Energie. Energie und Erz der ersten drei Reihen
## ergeben im Mittel zusammen etwa 10, die höchste Beute der Tiefe 1 im
## Zahlenmodell (beute und beute_streuung in sim_werte.gd).
var hoelle_erz_chance: float = 0.25
var hoelle_erz_je_staerke: float = 0.5
## Gefangene in Ketten sind ein Fund: Mit dieser Chance liegt eine Gruppe in
## einem Raum. Betritt der Held ihn, umfasst sie diesen Anteil der Gefangenen
## zu Einsatzbeginn, gerundet und mindestens einen Menschen, höchstens die noch
## nicht vergebenen. Je Einheit Beute befreien die ersten drei Reihen damit
## etwa so viele Menschen wie ein erfolgreicher Einsatz der Tiefe 1 im Zahlenmodell
## (befreiung_anteil und beute in sim_werte.gd). Die Karte würfelt den Fund,
## die Größe der Gruppe legt der Einsatz fest (spiel/hoellen_einsatz.gd).
var hoelle_gefangene_chance: float = 0.25
var hoelle_gefangene_anteil: float = 0.12
## Eine Figur für die ganze Gruppe. Die Szene enthält Ketten, Pfeiler und
## die automatisch laufende Atemschleife. Ein leerer Pfad lässt die Grundformen.
var hoelle_gefangene_figur: String = "res://assets/figuren/gefangener/gefangener.scn"
## Ein Offizier in Ketten ist ein sehr seltener Fund: Mit dieser Chance liegt
## einer in einem Raum, je Einsatz zeigt sich höchstens einer. Ein Einsatz der
## Tiefe 1 mit 6 bis 7 Räumen findet damit in etwa 9 bis 10 % einen, das Zahlenmodell
## in 10 % der erfolgreichen Einsätze (offizier_chance in sim_werte.gd).
## Ohne Geister (SimWerte.geister) zeigt sich keiner.
var hoelle_offizier_chance: float = 0.015
## Der Geisteroffizier mit Ketten, Pfeilern und automatisch laufender
## Geisterwacht. Ein leerer Pfad lässt die Grundform mit goldenem Reif.
var hoelle_offizier_figur: String = "res://assets/figuren/offizier_tripo/offizier.scn"
## Eine Legende in Ketten ist noch seltener: Mit dieser Chance liegt eine in
## einem Raum, je Einsatz zeigt sich höchstens eine und nur, solange die Welt
## eine verfügbar hat. Ein Einsatz mit 6 bis 7 Räumen findet damit in etwa 1 %
## eine, wie das Zahlenmodell in Tiefe 1 (legenden_chance in sim_werte.gd).
## Ohne Legenden (SimWerte.legenden) würfelt die Karte keine.
var hoelle_legenden_chance: float = 0.0015
## Alvar in Ketten mit Flügelschwert und automatisch laufender Seelenwacht.
## Ein leerer Pfad lässt die Grundform mit leuchtender Klinge.
var hoelle_legende_figur: String = "res://assets/figuren/alvar_tripo/alvar.scn"
var hoelle_heilung_nach_raum: float = 15.0
## Chance eines Raums auf einen Gegenstand: in Reihe 0 diese, in jeder Reihe
## dahinter diese mehr, höchstens 1. Die Räume der ersten drei Reihen bringen
## damit je Einheit Beute etwa so viele Gegenstände wie ein erfolgreicher
## Einsatz der Tiefe 1 im Zahlenmodell (gegenstand_chance und beute in
## sim_werte.gd: 0,3 Gegenstände zu 8 Beute).
var hoelle_gegenstand_chance_je_reihe: float = 0.02

## Rückkehr-Ritual: Der Held hält den Kreis in der Raummitte gegen Wellen. Die
## Zeit läuft nur, solange er im Kreis steht.
## So groß, dass der Held im Kreis ausweichen kann: Ein Ausweichen reicht
## ausweichen_tempo × ausweichen_dauer weit, der Bodenschlag des Brechers hat
## brecher_schlag_radius.
var ritual_radius: float = 4.5
## Dauer ohne Beute und Funde, dazu ritual_dauer_je_beute je Einheit getragener Beute, Energie wie Erz.
var ritual_grunddauer: float = 20.0
var ritual_dauer_je_beute: float = 4.0
## Dazu je getragenem Fund, je Gruppe Befreiter, je befreitem Offizier und je befreiter Legende, so viel wie 2 Einheiten Beute.
var ritual_dauer_je_fund: float = 8.0
var ritual_wellen_abstand: float = 8.0
var ritual_imps_je_welle: int = 3
## Jede so vielte Welle bringt zusätzlich einen Brecher, 0 bringt nie einen.
var ritual_brecher_jede_welle: int = 2
## Jede so vielte Welle bringt zusätzlich einen Hexer, 0 bringt nie einen.
var ritual_hexer_jede_welle: int = 3

# --- Verteidigung am Durchbruch -------------------------------------------
# Für den Verteidigungseinsatz (spiel/verteidigungs_einsatz.gd) in der Arena
# oben. Der Held hält den Kreis in der Raummitte gegen Wellen, wie im
# Rückkehr-Ritual: Die Zeit läuft nur, solange er im Kreis steht.
# Die Stückzahlen unten gelten für ein ausgewogenes Heer. Der Einsatz gewichtet
# jede Art mit dem Anteil ihrer Rolle am Heer des Durchbruchs mal 3: Bei 60 %
# Brechern kommen 1,8-mal so viele Brecher (Einsatz._halte()).

## Soldat mit Wach- und Abwehrbewegung auf der Mauer. Leer lässt die Mauer frei.
var verteidigung_soldat_figur: String = "res://assets/figuren/soldat_mauer/einsatz/soldat.scn"
## Am Durchbruch schießen alle anwesenden Bogenschützentrupps gemeinsam.
var verteidigung_bogenschuetze_figur: String = "res://assets/figuren/bogenschuetze_mauer/einsatz/bogenschuetze.scn"
var verteidigung_salven_abstand: float = 5.0
## Nach dem Erscheinen der ersten Gegner beginnt der Auszug.
var verteidigung_salven_vorlauf: float = 0.15
## Schussfeld zur Kreismitte. Nahe Gegner kann die Gegenseite treffen.
var verteidigung_pfeil_mindestabstand: float = 3.0
var verteidigung_pfeil_halbwinkel: float = 0.8
## Gesamtschaden einer Salve je Punkt Truppstärke, verteilt auf die Pfeile.
var verteidigung_salven_schaden: float = 0.6
## Waagerechte Geschwindigkeit in m/s.
var verteidigung_pfeil_tempo: float = 27.0
## Wie ritual_radius.
var verteidigung_radius: float = 4.5
## So lange hält der Held den Kreis. Mit den Schritten aus dem Kreis soll ein
## Einsatz etwa 5 Minuten dauern.
var verteidigung_dauer: float = 240.0
var verteidigung_wellen_abstand: float = 15.0
var verteidigung_imps_je_welle: int = 4
## Jede so vielte Welle bringt zusätzlich einen Brecher, 0 bringt nie einen.
var verteidigung_brecher_jede_welle: int = 2
## Jede so vielte Welle bringt zusätzlich einen Hexer, 0 bringt nie einen.
var verteidigung_hexer_jede_welle: int = 3
## Jede Welle nach der ersten heilt den Helden um so viel.
var verteidigung_heilung_je_welle: float = 15.0

# --- Geräusche ----------------------------------------------------------

## Eigene Dateien statt der erzeugten Platzhalter, etwa
## "res://assets/geraeusche/schlag.ogg". Leer bedeutet Platzhalter.
## Herkunft und Lizenz jeder Datei gehören in assets/QUELLEN.md.
var geraeusch_dateien: Dictionary[String, String] = {
	"schlag": "res://assets/geraeusche/knifeSlice.ogg",
	"treffer": "res://assets/geraeusche/impactPunch_medium_000.ogg",
	"schwer": "res://assets/geraeusche/impactPunch_heavy_000.ogg",
	"ausweichen": "res://assets/geraeusche/dropLeather.ogg",
	"ankuendigung": "res://assets/geraeusche/lowFrequency_explosion_001.ogg",
	"imp_hieb": "res://assets/geraeusche/imp/fauchen.wav",
	"imp_tod": "res://assets/geraeusche/imp/raubkatze.wav",
	# Die drei Beschwörungen wechseln sich bei jedem Zauberbeginn ab.
	"zauber_wirken": "res://assets/geraeusche/glutkrone/seelensog1.wav",
	"zauber_wirken_2": "res://assets/geraeusche/glutkrone/seelensog2.wav",
	"zauber_wirken_3": "res://assets/geraeusche/glutkrone/seelensog3.wav",
	"zauber_entladen": "res://assets/geraeusche/glutkrone/feuerstrahl_mirelo.wav",
	"zauber_einschlag": "res://assets/geraeusche/glutkrone/stahlpanzer.wav",
	"zauber_abbruch": "res://assets/geraeusche/glutkrone/seelenbruch.wav",
	"hexer_abprall": "res://assets/geraeusche/glutkrone/felsbruch.wav",
	"hexer_hieb": "res://assets/geraeusche/hexer/glutklaue.wav",
	"hexer_schmerz": "res://assets/geraeusche/hexer/aufschrei.wav",
	"hexer_tod": "res://assets/geraeusche/hexer/seelenklage.wav",
}
var lautstaerke_db: float = -4.0

# --- Figur des Helden ---------------------------------------------------

## Die Nachhut-Szene enthält Körper und Montur am selben GeneralSkeleton.
## Ein leerer Pfad bedeutet Grundformen.
## Herkunft und Lizenz jeder Datei gehören in assets/QUELLEN.md.
## Die CC0-Figur aus T08 (Plan B) steht unter
## "res://assets/figuren/universal_base_characters_standard/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf"
## und braucht held_figur_groesse = 1.
const HELD_NACHHUT: String = "res://assets/figuren/held_nachhut/held_veteran.scn"
var held_figur: String = HELD_NACHHUT
## Eigenes Netz mit Ursprung im Griff und Spitze auf +X. Ein leerer Pfad
## lässt die einfache Klinge an der Hand.
var held_schwert: String = "res://assets/waffen/letzte_wacht/letzte_wacht.res"
## Glutwacht der Nachhut, Ursprung im Griff, Vorderseite nach +Z.
## Mit leerem Pfad trägt der Held nur das Schwert.
var held_schild: String = "res://assets/waffen/glutwacht/glutwacht.res"
## Maßstab der Figur gegenüber der Datei. Die Figuren aus Tripo sind in der
## Datei etwa 1 Einheit hoch, der Wert ist dann ihre Höhe in Metern.
var held_figur_groesse: float = 1.8
## Animationsbibliotheken, Name → Pfad. Jede hängt unter ihrem Namen am
## AnimationPlayer der Figur.
var held_bibliotheken: Dictionary[String, String] = {
	"ual1": "res://assets/animationen/ual1_standard/Unreal-Godot/UAL1_Standard.glb",
	"ual2": "res://assets/animationen/ual2_standard/Unreal-Godot/UAL2_Standard.glb",
}
## Clip je Rolle als "bibliothek/clip". Mehrere Rollen dürfen denselben Clip
## nutzen. Die Clips spielen auf der Stelle, die Bewegung kommt aus dem Code.
var held_clips: Dictionary[String, String] = {
	"stehen": "ual1/Idle",
	"laufen": "ual1/Jog_Fwd",
	"blocken": "ual1/Idle",
	"konter": "ual1/Idle",
	"schlag_1": "ual2/Sword_Regular_A",
	"schlag_2": "ual2/Sword_Regular_B",
	"schlag_3": "ual2/Sword_Regular_C",
	"laden": "ual2/Sword_Block",
	"schwer": "ual1/Sword_Attack",
	"stoss": "ual1/Spell_Simple_Shoot",
	"rundumschlag": "ual2/Sword_Dash",
	"glutbastion": "ual2/Idle_Shield_Break",
	"feuerlanze": "ual1/Spell_Simple_Enter",
	"ausweichen": "ual1/Roll",
	"treffer": "ual1/Hit_Chest",
	"tod": "ual1/Death01",
}
## Abspieltempo je Clip, nur wo der Clip nicht zu den Zeiten oben passt. Ohne
## Eintrag gilt 1. Bei den Schlägen trifft die Klinge im Clip so zum
## Treffermoment aus schlag_ausholen und schwer_ausholen (Messung in
## docs/technischer-test.md), beim Rundumschlag zu rundumschlag_ausholen. Bei der
## Feuerlanze ist die linke Hand zum Abschuss vorn (feuerlanze_ausholen). Die
## Rolle dauert so lange wie ausweichen_dauer, und der Block hält bis zur
## vollen Ladung (schwer_ladezeit). Die Spielregeln ändern sich dadurch nicht.
var held_clip_tempo: Dictionary[String, float] = {
	"ual2/Sword_Regular_A": 3.6,
	"ual2/Sword_Regular_B": 3.7,
	"ual2/Sword_Regular_C": 5.8,
	"ual1/Sword_Attack": 7.3,
	"ual2/Sword_Dash": 1.78,
	"ual1/Spell_Simple_Enter": 2.0,
	"ual1/Roll": 7.3,
	"ual2/Sword_Block": 0.7,
}
## Überblendzeit beim Wechsel des Clips.
var held_ueberblenden: float = 0.05
## Wie schnell sich die Figur zur Lauf-, Ausweich- oder Blickrichtung dreht.
## Höher dreht schneller, ab etwa 60 springt sie.
var held_figur_drehen: float = 20.0

# --- Figuren der Gegner -------------------------------------------------

## Die Gegner nutzen fertige Szenen. Die ursprünglichen FBX-Figuren richtet
## werkzeuge/figuren_einrichten.gd ein. Leer bedeutet Grundformen. Fehlt die
## Figur oder ein Clip, bleibt die Art aus Grundformen. Die Clips kommen aus
## held_bibliotheken. Imp und Brecher haben zusätzlich eigene Bibliotheken.
## Die Kollision folgt weiter imp_radius, brecher_radius
## und hexer_radius, die Größe ist der Maßstab gegenüber der Datei wie bei
## held_figur_groesse. Herkunft und Lizenz jeder Datei gehören in
## assets/QUELLEN.md.
var imp_figur: String = "res://assets/figuren/imp_glut/imp_gesicht.scn"
var imp_bibliothek: String = "res://assets/figuren/imp_glut/imp_jagd.res"
var imp_figur_groesse: float = 1.2
var brecher_figur: String = "res://assets/figuren/brecher_steingolem/brecher_steingolem.scn"
var brecher_bibliothek: String = "res://assets/figuren/brecher_steingolem/brecher_steingolem.res"
var brecher_wechsel_bibliothek: String = "res://assets/figuren/brecher_steingolem/brecher_wechsel.res"
var brecher_schlag_bibliothek: String = "res://assets/animationen/hoellenkoerper/brecher.res"
var brecher_figur_groesse: float = 2.35
var glutwaechter_figur: String = "res://assets/figuren/glutwaechter_schmelze/schmelze.scn"
var glutwaechter_bibliothek: String = "res://assets/animationen/hoellenkoerper/glutwaechter.res"
var glutwaechter_figur_groesse: float = 2.95
var hexer_figur: String = "res://assets/figuren/hexer_glutkrone/hexer_glutkrone.scn"
var hexer_bibliothek: String = "res://assets/animationen/hoellenkoerper/hexer.res"
var hexer_figur_groesse: float = 1.9
## Clip je Rolle als "bibliothek/clip". Die Rolle folgt aus Gegner.Zustand.
## Die eigenen Imp-Clips aus T83 spielen am Platz. Die Bewegung bestimmt
## weiterhin der Ansturm. Der Bodenschlag kommt aus Mixamo (T20).
## Der Brecher hat keine Rolle angriff, sein Schlag fällt am Ende der
## Ankündigung. Die Rolle hieb ist der normale Angriff aus der Nähe (T30).
var imp_clips: Dictionary[String, String] = {
	"stehen": "imp/Lauern",
	"laufen": "ual1/Sprint",
	"ankuendigen": "imp/Ausholen",
	"angriff": "imp/Anspringen",
	"hieb": "ual2/Zombie_Scratch",
	"erholen": "imp/Landen",
	"treffer": "ual1/Hit_Chest",
	"tod": "ual2/Hit_Knockback",
}
## Deckung und Folgehieb sind Varianten von Stehen und Hieb im Nahkampf.
var brecher_clips: Dictionary[String, String] = {
	"stehen": "brecher/Atmen",
	"laufen": "brecher/Lauf",
	"ankuendigen": "basalt/Basaltschlag",
	"hieb": "wechsel/Hieb",
	"folgehieb": "wechsel/Folgehieb",
	"deckung": "wechsel/Nachsetzen",
	"erholen": "wechsel/Aufrichten",
	"treffer": "ual1/Hit_Chest",
	"tod": "ual2/Hit_Knockback",
}
var glutwaechter_clips: Dictionary[String, String] = {
	"stehen": "glut/Glutwacht",
	"laufen": "glut/Schreiten",
	"ankuendigen": "glut/Fluegelschlag",
	"hieb": "glut/Sichelhieb",
	"erholen": "ual1/Crouch_Idle",
	"treffer": "ual1/Hit_Chest",
	"tod": "ual2/Hit_Knockback",
}
## Abspieltempo je Clip, ohne Eintrag 1 (Messung in docs/technischer-test.md).
## Imp: Der Sprung dauert imp_sprung_weite / imp_sprung_tempo,
## die Landung imp_erholung. Brecher: Die Hände sind am Ende von
## brecher_ankuendigung unten vor dem Körper. Der Tod passt in die Zeit, bis
## der Gegner verschwindet. Hieb und Folgehieb des Brechers treffen bei
## Originaltempo nach brecher_hieb_ausholen.
var imp_clip_tempo: Dictionary[String, float] = {
	"ual2/Zombie_Scratch": 2.0,
	"ual2/Hit_Knockback": 2.8,
}
var brecher_clip_tempo: Dictionary[String, float] = {
	"ual2/Hit_Knockback": 2.8,
}
var glutwaechter_clip_tempo: Dictionary[String, float] = brecher_clip_tempo.duplicate()
## Hexer, gemessen an seiner Figur (docs/technischer-test.md, T51). Die Rolle
## zaubern hält die ausgestreckte Hand als Schleife über die ganze Wirkzeit.
## Die Rolle entladen zeigt den Rückstoß der Hand nach einem gewirkten Zauber,
## solange der Hexer steht (Gegner.ENTLADEN_DAUER). Einen Zustand ERHOLEN hat
## er nicht.
var hexer_clips: Dictionary[String, String] = {
	"stehen": "hexen/Beschwoerer",
	"laufen": "hexen/Pirsch",
	"zaubern": "ual1/Spell_Simple_Idle",
	"entladen": "ual1/Spell_Simple_Shoot",
	"hieb": "hexen/Abwehr",
	"treffer": "ual1/Hit_Chest",
	"tod": "ual2/Hit_Knockback",
}
## Knochen der Hand, die der Clip der Rolle zaubern ausstreckt. Vor ihr
## sammelt sich der Zauber, und von dort geht der Strahl aus.
var hexer_zauber_hand: String = "LeftHand"
## HexerAnimation koppelt den Laufclip an den Doppelschritt. Die Klaue
## ist nach hexer_hieb_ausholen vorn, die Reaktion füllt hexer_taumeln.
var hexer_clip_tempo: Dictionary[String, float] = {
	"ual1/Hit_Chest": 0.67,
	"ual2/Hit_Knockback": 2.8,
}
## Überblendzeit beim Wechsel des Clips.
var gegner_ueberblenden: float = 0.05
## ImpAnimation übernimmt die Bewegung aus den letzten beiden Posen.
## Die Blenden ändern weder die Angriffszeiten noch den Treffpunkt.
var imp_rollen_ueberblenden: Dictionary[String, float] = {
	"stehen": 0.285,
	"laufen": 0.224,
	"ankuendigen": 0.258,
	"angriff": 0.116,
	"hieb": 0.167,
	"erholen": 0.148,
	"treffer": 0.085,
	"tod": 0.080,
}
## GlutwaechterAnimation setzt beim Aufrichten die Landepose direkt fort.
## Nach einem Hieb braucht der kurze Schritt zum Helden etwas länger.
var glutwaechter_rollen_ueberblenden: Dictionary[String, float] = {
	"stehen": 0.372,
	"laufen": 0.286,
	"ankuendigen": 0.334,
	"hieb": 0.284,
	"erholen": 0.0,
	"treffer": 0.15,
	"tod": 0.145,
}
## Beim Loslaufen übernimmt BrecherAnimation die Bewegung aus der letzten Pose.
var brecher_rollen_ueberblenden: Dictionary[String, float] = {
	"stehen": 0.2,
	"laufen": 0.0,
	"ankuendigen": 0.205,
	"erholen": 0.26,
	"hieb": 0.115,
	"deckung": 0.095,
}
## Der Hexer übernimmt Schwung und Stand aus der letzten Bewegung.
var hexer_rollen_ueberblenden: Dictionary[String, float] = {
	"stehen": 0.28,
	"laufen": 0.185,
	"zaubern": 0.275,
	"entladen": 0.072,
	"hieb": 0.225,
	"treffer": 0.112,
	"tod": 0.12,
}
## Rollen, bei deren Beginn ein Clip weiterspielt, den schon die Rolle davor
## spielt. Ankündigung und Sprung des Imps haben derzeit eigene Clips. Ohne
## Eintrag beginnt ein geteilter Clip beim Wechsel der Rolle von vorn, beim
## Helden immer.
var imp_rollen_weiterspielen: Array[String] = ["angriff"]
var brecher_rollen_weiterspielen: Array[String] = []
var hexer_rollen_weiterspielen: Array[String] = []


## Ein Talent, wie es der Heldenbogen zeigt (Abschnitt „Heldenausbau“).
class Talent:
	var name: String
	var beschreibung: String

	func _init(talent_name: String, talent_beschreibung: String) -> void:
		name = talent_name
		beschreibung = talent_beschreibung


## Ein Anteil als Text für eine Beschreibung: 0,25 wird zu „25 %“.
static func _prozent(anteil: float) -> String:
	return "%d %%" % roundi(anteil * 100.0)


## Eine Zahl als Text für eine Beschreibung: mit Komma, ohne Nullen am Ende.
static func _zahl(wert: float) -> String:
	return ("%.2f" % wert).rstrip("0").rstrip(".").replace(".", ",")
