class_name Spielstand
extends RefCounted
## Der eine, automatisch gespeicherte Spielstand einer Welt (Konzept 7). Er
## sichert die Welt vollständig, samt dem Stand ihres Zufalls, sodass eine
## geladene Welt bei gleichen Handlungen genauso weiterläuft wie ohne Pause.
##
## Die Datei beginnt mit KENNUNG, der Version (Konzept 9) und der Länge der
## Daten. Die Daten sind binär, weil Godot Kommazahlen als Text nicht genau
## zurückliest, und enthalten nie Objekte. Geschrieben wird erst in eine
## Nebendatei, die dann die alte ersetzt. Fehlt der Hauptstand nach einem
## Abbruch beim Ersetzen, wird die Nebendatei mit denselben Prüfungen geladen.
## Vor der nächsten Sicherung wird sie zuerst zum Hauptstand.
##
## Läuft beim Sichern ein Einsatz, steht er im Spielstand. Gesichert ist dann
## die Welt vor dem Einsatz samt den Abstiegen, die schon gelten. Beim Laden wird
## der Einsatz als Tod ohne getragene Beute gemeldet. Die Welt verarbeitet ihn
## nach ihren Regeln (Konzept 7).

const VERSION: int = 28
const FELDER_HOELLE: Array[String] = ["stockwerk", "tiefstes_stockwerk", "tiefste_reihe", "waechter_bis", "raeume",
		"gruppen", "wartende", "offiziersorte", "legendenraum", "pforte"]
const KENNUNG: String = "HELLBOUND-SPIELSTAND"
## Der Spielstand des Spiels, außerhalb des Repos.
const PFAD: String = "user://welt.spielstand"

## Was je Objekt in den Spielstand kommt, Feld für Feld mit seinem Typ.
const FELDER_WELT: Array[String] = ["seed_wert", "stufe", "tag", "erz", "erz_ertrag", "erz_bau",
		"erz_reparatur", "erz_reiter", "werkstatt", "erz_werkstatt", "erz_katapulte", "katapulte_fertig",
		"erz_magier", "magier_fertig", "erz_priester", "priester_fertig",
		"erz_greifenreiter", "greifenreiter_fertig", "vorwarnungen", "vorlauf_tage",
		"versorgung", "produktion_art", "produktion_sammelpunkt", "produktion_herkunft", "abbrueche", "rueckhalt", "gerettete", "verlorene", "gefangene",
		"verschleppte", "verschleppte_heute", "befreite", "ende", "ursache", "ursachen", "statistik", "verlauf_linien", "_produktion", "_produktion_folge",
		"_lagebilder", "_linien_gefallen", "bericht", "gewinnkosten", "versorgung_kirchendorf",
		"tag_offen", "verteidigt_ziel", "verteidigt_ausgang", "verteidigt_staerke", "abgerechnete_augenhoehe"]
const FELDER_FRONT: Array[String] = ["durchbrueche", "stuerme", "gewinntag", "verlusttag", "beschuss",
		"geheilt", "beschworen", "unterbunden", "flugschaden", "legendenfunde", "schutzeinsaetze"]
const FELDER_STELLUNG: Array[String] = ["stufe", "zustand", "bautage"]
const FELDER_MAUER: Array[String] = ["stufe", "zustand", "bautage", "reparatur", "haltung"]
const FELDER_TRUPP: Array[String] = ["ort", "staerke", "art", "tempo", "weg", "marsch_tage", "rueckweg", "flugziel_verloren", "vom_vorfeld"]
const FELDER_LEGENDE: Array[String] = ["name", "schutztage", "fundstockwerk", "staerke", "ort", "weg", "marsch_tage", "rueckweg"]
const FELDER_OFFIZIER: Array[String] = ["nummer", "herkunft", "fundstockwerk", "bonus", "in_ketten", "ort", "weg", "marsch_tage", "rueckweg"]
const FELDER_ABSCHNITT: Array[String] = ["nummer", "linie", "zustand", "wiederhergestellt", "truppen_kirche", "befestigung",
		"mischung", "aufmarsch", "sturm_tage", "sturm_druck", "portale", "bevoelkerung", "gefallen", "held_heute",
		"durchbruch_tage", "sturm_messung", "vorbereitet", "abzug_in", "ursachen", "gesinnung", "gewarnter_schub"]
const FELDER_HELD: Array[String] = ["kraft", "attribute", "talente", "rucksack", "plaetze", "energie", "regeneration",
		"im_einsatz", "verteidigt", "tode", "taten", "artefakte", "tiefe_drei_erreicht"]
const FELDER_FUERST: Array[String] = ["persoenlichkeit", "budget", "letztes_ziel"]
const FELDER_KIRCHE: Array[String] = ["persoenlichkeit", "reserve"]
## Felder, die nicht Feld für Feld gesichert werden, mit Grund. Ein Test prüft,
## dass jedes Feld der Klassen hier oder oben steht, damit keins vergessen wird.
const NICHT_GESICHERT: Dictionary[String, String] = {
	"Welt.werte": "Die Spielwerte kommen aus sim_werte.gd.",
	"Welt.rng": "Gesichert wird sein Zustand, der Seed ist seed_wert.",
	"Welt.profil": "Gesichert wird sein Name.",
	"Welt.front": "Eigener Teil des Spielstands.",
	"Welt.reserve_einheiten": "Wartende Trupps in Basis und Siedlungen.",
	"Welt.fuerst": "Eigener Teil des Spielstands.",
	"Welt.kirche": "Eigener Teil des Spielstands.",
	"Welt.held": "Eigener Teil des Spielstands.",
	"Welt.hoelle": "Eigener Teil des Spielstands im Kern.",
	"Welt.spieler": "Gesichert werden Strategie und Frontvariante, leer ohne Bot.",
	"Welt._einsatz_abgebrochen": "Gilt nur während Welt.fuehre_aus().",
	"Welt._verschleppt_je_ort": "Gilt nur während Welt.tag_vergeht(), danach steht es im Bericht.",
	"Front.abschnitte": "Eigener Teil des Spielstands.",
	"Front.siedlungen": "Zuordnung der Orte zur festen Karte aus SimWerte.",
	"Front.Abschnitt.schutz": "Nur während des Schlachttags, danach in der Gesinnung verrechnet.",
	"Front.schubvorschau": "Abfrage der Welt mit dem gespeicherten Lagebild.",
	"Front.Abschnitt.aufmarschraum": "Folgt aus Nummer und aktiver Linie.",
	"Front.Abschnitt.portalort": "Folgt aus der Abschnittsnummer.",
	"Front.tuerme": "Je Ort ein eigener Teil des Spielstands.",
	"Front.stellungen": "Je Ort ein eigener Teil des Spielstands.",
	"Front.Befestigung.besatzung": "Indizes in der gesicherten Truppliste.",
	"Front.rollen": "Aktive Rollen aus SimWerte.",
	"Front.arten": "Arten der aktiven Rollen.",
	"Front.gegenarten": "Paarungen aus SimWerte.",
	"Front.gegenrollen": "Paarungen aus SimWerte.",
	"Front._eigene": "Normierte Faktoren der aktiven Rollen.",
	"Front._daemonen": "Normierte Faktoren der aktiven Rollen.",
	"Front.mauern": "Je Ort ein eigener Teil des Spielstands.",
	"Front.Mauer.berechtigt": "Indizes in der gesicherten Truppliste.",
	"Front.Mauer.besatzung": "Indizes in der gesicherten Truppliste.",
	"Front.trupps": "Eigener Teil des Spielstands.",
	"Front.legende": "Eigener Teil des Spielstands.",
	"Front.Legende.tempo": "Kommt aus sim_werte.gd.",
	"Front.offiziere": "Eigener Teil des Spielstands.",
	"Offizier.tempo": "Kommt aus sim_werte.gd.",
	"Front.Abschnitt.ort": "Folgt aus Nummer und aktiver Linie.",
	"Front.Abschnitt._trupps": "Verweis auf die Trupps der Front.",
	"Front.Abschnitt.truppen_eigen": "Summe der anwesenden Trupps.",
	"Front._werte": "Die Spielwerte kommen aus sim_werte.gd.",
	"Front.ereignisse": "Gilt nur während eines Tages, danach steht alles in Welt.bericht.",
	"SimHeld._werte": "Die Spielwerte kommen aus sim_werte.gd.",
	"SimHeld._profil": "Kommt aus dem Profil der Welt.",
	"Fuerst._gewicht": "Folgt aus der Persönlichkeit.",
	"Fuerst.rng": "Benutzt den Zufall der Welt.",
	"Fuerst.schaerfe": "Fest je Entscheider.",
	"Kirche._gewicht": "Folgt aus der Persönlichkeit.",
	"Kirche.rng": "Benutzt den Zufall der Welt.",
	"Kirche.schaerfe": "Fest je Entscheider.",
	"Bot.rng": "Benutzt den Zufall der Welt.",
	"Bot.schaerfe": "Fest je Entscheider.",
	"Bot.strategie": "Gesichert als Strategie der Welt.",
	"Bot.frontvariante": "Gesichert als Frontvariante der Welt.",
	"Bot.anteil_front": "Kommt aus sim_werte.gd.",
	"Bot._werte": "Die Spielwerte kommen aus sim_werte.gd.",
	"Bot._prognose": "Der Bot rechnet die Lage vor jeder Wahl neu.",
	"Bot._wichtigkeit": "Der Bot rechnet die Lage vor jeder Wahl neu.",
	"Bot._knappste_letzte_linie": "Der Bot rechnet die Lage vor jeder Wahl neu.",
	"Bot._grunddruck": "Der Bot rechnet die Lage vor jeder Wahl neu.",
	"Bot._faktor": "Der Bot rechnet die Lage vor jeder Wahl neu.",
}


## Ergebnis von lade(): die Welt oder der Fehler, mit Pfad.
class Geladen:
	## null, wenn der Spielstand nicht gilt.
	var welt: Welt
	## Optionale Messdaten der Hauptszene. Ältere Spielstände haben keine.
	var spielzeiten: Variant = null
	## Leer, wenn die Welt geladen ist.
	var fehler: String = ""
	## Der Einsatz, in dem das Spiel endete, sonst null.
	var abgebrochen: Option
	var einstieg: int = 0
	## Der Held starb beim Verbuchen des abgebrochenen Einsatzes.
	var abbruch_als_tod: bool = false


## Sichert die Welt. Läuft ein Einsatz, ist sie noch die vor dem Einsatz samt den
## Abstiegen, die schon gelten, und `einsatz` nennt ihn. Liefert einen leeren
## Text oder den Fehler mit Pfad.
## Optionale Messdaten in `spielzeiten` werden ungeprüft mitgesichert.
## Bei `einsatz_laeuft_bereits` bleibt der Einsatz in der Nebendatei erhalten,
## wenn die Übernahme als Hauptstand scheitert.
static func speichere(welt: Welt, pfad: String, einsatz: Option = null, spielzeiten: Dictionary = {},
		einsatz_laeuft_bereits: bool = false, einstieg: int = 0) -> String:
	if welt == null:
		return "Spielstand %s: Es fehlt die Welt." % _zeige(pfad)
	if welt.held.im_einsatz:
		return "Spielstand %s: Die Welt rechnet gerade einen Einsatz, gesichert wird nur zwischen Handlungen." % _zeige(pfad)
	var neu: String = pfad + ".neu"
	if not FileAccess.file_exists(pfad) and FileAccess.file_exists(neu):
		var uebernahme: String = uebernehme_nebendatei(pfad)
		if not uebernahme.is_empty():
			return uebernahme
	if welt.werte.kern and einsatz != null and einsatz.art == "energie" and einstieg == 0:
		if einsatz_laeuft_bereits:
			return "Spielstand %s: Das Stockwerk des Einstiegs fehlt." % _zeige(pfad)
		einstieg = welt.hoelle.stockwerk
	var fehler: String = _schreibe_nebendatei(welt, neu, einsatz, spielzeiten, einstieg)
	if not fehler.is_empty():
		return fehler
	fehler = uebernehme_nebendatei(pfad)
	if einsatz == null or einsatz_laeuft_bereits or fehler.is_empty():
		return fehler

	# Nur bei einem abgewiesenen Start den Einsatz aus der Nebendatei nehmen.
	# Bei einer Zeitsicherung im laufenden Einsatz muss der Abbruch weiter zählen.
	var korrektur: String = _schreibe_nebendatei(welt, neu, null, spielzeiten)
	if korrektur.is_empty():
		korrektur = uebernehme_nebendatei(pfad)
	if not korrektur.is_empty():
		fehler += "\nDer Stand vor dem Einsatz konnte nicht als Hauptstand gesichert werden. " + korrektur
	return fehler


static func _schreibe_nebendatei(welt: Welt, neu: String, einsatz: Option, spielzeiten: Dictionary, einstieg: int = 0) -> String:
	var daten: Dictionary = _daten(welt, einsatz)
	if welt.werte.kern and einsatz != null and einsatz.art == "energie":
		daten["einsatz"]["einstieg"] = einstieg
	if not spielzeiten.is_empty():
		daten["spielzeiten"] = spielzeiten
	var inhalt: PackedByteArray = var_to_bytes(daten)
	var bytes: PackedByteArray = KENNUNG.to_ascii_buffer()
	var kopf: int = bytes.size()
	bytes.resize(kopf + 8)
	bytes.encode_u32(kopf, VERSION)
	bytes.encode_u32(kopf + 4, inhalt.size())
	bytes.append_array(inhalt)
	var datei := FileAccess.open(neu, FileAccess.WRITE)
	if datei == null:
		return "Spielstand %s lässt sich nicht schreiben: %s." % [_zeige(neu), error_string(FileAccess.get_open_error())]
	var geschrieben: bool = datei.store_buffer(bytes)
	var fehler: Error = datei.get_error()
	datei.close()
	if not geschrieben or fehler != OK:
		return "Spielstand %s lässt sich nicht schreiben: %s." % [
				_zeige(neu), error_string(fehler if fehler != OK else ERR_FILE_CANT_WRITE)]
	# Auch beim Schließen kann gepuffertes Schreiben fehlschlagen.
	if FileAccess.get_file_as_bytes(neu) != bytes:
		return "Spielstand %s lässt sich nicht vollständig schreiben." % _zeige(neu)
	return ""


## Verschiebt die Nebendatei zum Hauptstand oder meldet den Fehler mit beiden Pfaden.
static func uebernehme_nebendatei(pfad: String) -> String:
	var neu: String = pfad + ".neu"
	var fehler: Error = DirAccess.rename_absolute(neu, pfad)
	if fehler != OK:
		return "Spielstand %s lässt sich nicht durch %s ersetzen: %s." % [_zeige(pfad), _zeige(neu), error_string(fehler)]
	return ""


## Lädt den Hauptstand oder, wenn er fehlt, die Nebendatei. Einen offenen
## Einsatz verarbeitet die Welt. Die Dateien bleiben beim Laden unverändert.
static func lade(pfad: String, werte: SimWerte) -> Geladen:
	var neu: String = pfad + ".neu"
	if FileAccess.file_exists(pfad) or not FileAccess.file_exists(neu):
		return _lade_datei(pfad, werte)
	var geladen: Geladen = _lade_datei(neu, werte)
	if not geladen.fehler.is_empty():
		geladen.fehler = "Spielstand %s fehlt. %s" % [_zeige(pfad), geladen.fehler]
	return geladen


static func _lade_datei(pfad: String, werte: SimWerte) -> Geladen:
	var geladen := Geladen.new()
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	var lesefehler: Error = FileAccess.get_open_error()
	var kopf: int = KENNUNG.length()
	if lesefehler != OK:
		geladen.fehler = "Spielstand %s lässt sich nicht lesen: %s." % [_zeige(pfad), error_string(lesefehler)]
	elif bytes.size() < kopf + 8 or bytes.slice(0, kopf).get_string_from_ascii() != KENNUNG:
		geladen.fehler = "Spielstand %s ist kein Spielstand von Hellbound oder beschädigt." % _zeige(pfad)
	elif bytes.decode_u32(kopf) != VERSION:
		geladen.fehler = "Spielstand %s hat die unbekannte Version %d, dieses Spiel liest Version %d." % [
				_zeige(pfad), bytes.decode_u32(kopf), VERSION]
	elif bytes.decode_u32(kopf + 4) != bytes.size() - kopf - 8:
		geladen.fehler = "Spielstand %s ist unvollständig oder beschädigt." % _zeige(pfad)
	if not geladen.fehler.is_empty():
		return geladen
	var daten: Variant = bytes_to_var(bytes.slice(kopf + 8))
	var leser := _Leser.new()
	var welt: Welt = null
	if typeof(daten) == TYPE_DICTIONARY:
		welt = _baue_welt(werte, daten as Dictionary, leser)
	else:
		leser.fehler = "Die Daten sind beschädigt."
	if leser.fehler.is_empty():
		_verbuche_abbruch(welt, leser.teil(daten as Dictionary, "einsatz"), geladen, leser)
	if not leser.fehler.is_empty():
		geladen.fehler = "Spielstand %s ist beschädigt: %s" % [_zeige(pfad), leser.fehler]
		geladen.abgebrochen = null
		return geladen
	geladen.welt = welt
	geladen.spielzeiten = (daten as Dictionary).get("spielzeiten")
	return geladen


## Der Pfad, wie ihn der Spieler im Dateisystem findet.
static func _zeige(pfad: String) -> String:
	return ProjectSettings.globalize_path(pfad)


static func _daten(welt: Welt, einsatz: Option) -> Dictionary:
	var abschnitte: Array[Dictionary] = []
	for abschnitt in welt.front.abschnitte:
		abschnitte.append(_felder(abschnitt, FELDER_ABSCHNITT))
	var front: Dictionary = _felder(welt.front, FELDER_FRONT)
	front["abschnitte"] = abschnitte
	var trupps: Array[Dictionary] = []
	for trupp in welt.front.trupps:
		trupps.append(_felder(trupp, FELDER_TRUPP))
	front["trupps"] = trupps
	var offiziere: Array[Dictionary] = []
	for offizier in welt.front.offiziere:
		offiziere.append(_felder(offizier, FELDER_OFFIZIER))
	front["offiziere"] = offiziere
	front["legende"] = _felder(welt.front.legende, FELDER_LEGENDE)
	var mauern: Dictionary = {}
	var stellungen: Dictionary = {}
	var tuerme: Dictionary = {}
	for ort in welt.front.mauern:
		var mauer: Front.Mauer = welt.front.mauern[ort]
		var teil: Dictionary = _bau_daten(welt.front, mauer, FELDER_MAUER)
		tuerme[ort] = _bau_daten(welt.front, welt.front.tuerme[ort], FELDER_STELLUNG)
		stellungen[ort] = _bau_daten(welt.front, welt.front.stellungen[ort], FELDER_STELLUNG)
		var berechtigt: Array[int] = []
		for trupp in mauer.berechtigt:
			berechtigt.append(welt.front.trupps.find(trupp))
		teil["berechtigt"] = berechtigt
		mauern[ort] = teil
	front["mauern"] = mauern
	front["stellungen"] = stellungen
	front["tuerme"] = tuerme
	var teil_welt: Dictionary = _felder(welt, FELDER_WELT)
	if welt.werte.kern:
		teil_welt["hoelle"] = _felder(welt.hoelle, FELDER_HOELLE)
	teil_welt["profil"] = welt.profil.name
	teil_welt["strategie"] = welt.spieler.strategie if welt.spieler != null else Welt.OHNE_BOT
	teil_welt["frontvariante"] = welt.spieler.frontvariante if welt.spieler != null else Welt.OHNE_BOT
	teil_welt["zufall"] = welt.rng.state
	var teil_einsatz: Dictionary = {}
	if einsatz != null:
		teil_einsatz = {"art": einsatz.art, "ziel": einsatz.ziel, "tiefe": einsatz.tiefe}
	return {
		"welt": teil_welt,
		"front": front,
		"held": _felder(welt.held, FELDER_HELD),
		"fuerst": _felder(welt.fuerst, FELDER_FUERST),
		"kirche": _felder(welt.kirche, FELDER_KIRCHE),
		"einsatz": teil_einsatz,
	}


static func _felder(quelle: Object, felder: Array[String]) -> Dictionary:
	var daten: Dictionary = {}
	for feld: String in felder:
		daten[feld] = quelle.get(feld)
	return daten


## Baut die Welt aus den Daten. Bei einem Fehler steht er im Leser, und die Welt taugt nicht.
static func _baue_welt(werte: SimWerte, daten: Dictionary, leser: _Leser) -> Welt:
	var teil_welt: Dictionary = leser.teil(daten, "welt")
	var teil_front: Dictionary = leser.teil(daten, "front")
	var teil_fuerst: Dictionary = leser.teil(daten, "fuerst")
	var teil_kirche: Dictionary = leser.teil(daten, "kirche")
	var teil_held: Dictionary = leser.teil(daten, "held")
	var profil: String = leser.wert(teil_welt, "profil", TYPE_STRING)
	var strategie: String = leser.wert(teil_welt, "strategie", TYPE_STRING)
	var frontvariante: String = leser.wert(teil_welt, "frontvariante", TYPE_STRING)
	var zufall: int = leser.wert(teil_welt, "zufall", TYPE_INT)
	var seed_wert: int = leser.wert(teil_welt, "seed_wert", TYPE_INT)
	var stufe: int = leser.wert(teil_welt, "stufe", TYPE_INT)
	var fuerst: String = leser.wert(teil_fuerst, "persoenlichkeit", TYPE_STRING)
	var kirche: String = leser.wert(teil_kirche, "persoenlichkeit", TYPE_STRING)
	var abschnitte: Array = leser.wert(teil_front, "abschnitte", TYPE_ARRAY)
	leser.pruefe(werte.profile.has(profil), "Unbekanntes Profil %s." % profil)
	leser.pruefe(strategie == Welt.OHNE_BOT or Bot.ERLAUBT.has(strategie), "Unbekannte Strategie %s." % strategie)
	if strategie == Welt.OHNE_BOT:
		leser.pruefe(frontvariante.is_empty(), "Frontvariante %s ohne Bot." % frontvariante)
	else:
		leser.pruefe(frontvariante in Bot.FRONTEN, "Unbekannte Frontvariante %s." % frontvariante)
	leser.pruefe(Fuerst.PERSOENLICHKEITEN.has(fuerst), "Unbekannter Fürst %s." % fuerst)
	leser.pruefe(Kirche.PERSOENLICHKEITEN.has(kirche), "Unbekannte Kirche %s." % kirche)
	leser.pruefe(abschnitte.size() == werte.abschnitte, "%d Abschnitte statt %d." % [abschnitte.size(), werte.abschnitte])
	leser.pruefe(werte.pruefe_gefangene().is_empty(), werte.pruefe_gefangene())
	leser.pruefe(werte.pruefe_gesinnung().is_empty(), werte.pruefe_gesinnung())
	if werte.kern:
		var grund: String = werte.pruefe_stockwerke()
		leser.pruefe(grund.is_empty(), grund)
		grund = werte.pruefe_kernfront()
		leser.pruefe(grund.is_empty(), grund)
	else:
		leser.pruefe(not teil_welt.has("hoelle"), "Stockwerke ohne die Regeln des Kerns.")
	if not leser.fehler.is_empty():
		return null
	var welt := Welt.new(werte, seed_wert, profil, strategie, stufe, frontvariante)
	welt.fuerst = Fuerst.new(welt.rng, werte, fuerst)
	welt.kirche = Kirche.new(welt.rng, werte, kirche)
	leser.uebernimm(welt, teil_welt, FELDER_WELT, "welt")
	if werte.kern:
		leser.uebernimm(welt.hoelle, leser.teil(teil_welt, "hoelle"), FELDER_HOELLE, "hoelle")
		var grund: String = welt.hoelle.pruefe(werte)
		leser.pruefe(grund.is_empty(), grund)
	leser.pruefe(welt.rueckhalt >= 0.0 and welt.rueckhalt <= 100.0 and welt.versorgung >= 0.0,
			"Ungültiger Rückhalt oder negative Versorgung.")
	leser.pruefe(welt.erz >= 0.0 and welt.erz_ertrag >= 0.0 and welt.erz_bau >= 0.0
			and welt.erz_reparatur >= 0.0 and welt.erz_reiter >= 0.0, "Negative Erzmenge.")
	leser.pruefe(welt.gefangene >= 0.0 and welt.befreite >= 0.0 and welt.verschleppte_heute >= 0.0
			and welt.verschleppte >= welt.verschleppte_heute, "Negative Zahl Gefangener, Verschleppter oder Befreiter.")
	if werte.gefangene_aktiv:
		# Jeder Mensch aus Anfangsvorrat und Verschleppten liegt in Ketten oder ist befreit.
		var alle: float = werte.gefangene_start + welt.verschleppte
		leser.pruefe(absf(welt.gefangene + welt.befreite - alle) <= alle * 1e-6,
				"Gefangene und Befreite ergeben nicht Anfangsvorrat und Verschleppte.")
	else:
		leser.pruefe(welt.verschleppte == 0.0, "Verschleppte ohne Gefangenenmodell.")
	leser.uebernimm(welt.front, teil_front, FELDER_FRONT, "front")
	for feld in welt.front.stuerme:
		var wert: float = welt.front.stuerme[feld]
		leser.pruefe(is_finite(wert) and wert >= 0.0 and (feld.ends_with("verlust") or wert == floorf(wert)),
				"Ungültige Sturmmessung für %s." % feld)
		if feld.begins_with("vorbereitet_"):
			leser.pruefe(wert <= welt.front.stuerme[feld.trim_prefix("vorbereitet_")], "Unmögliche Sturmsumme für %s." % feld)
	var summen: Dictionary[String, float] = welt.front.stuerme
	leser.pruefe(summen["stuerme"] <= welt.front.durchbrueche, "Mehr Stürme als Durchbrüche.")
	for gruppe: String in ["", "vorbereitet_"]:
		var anzahl: float = summen[gruppe + "stuerme"]
		leser.pruefe(summen[gruppe + "sturm_fall"] + summen[gruppe + "sturm_geschlossen"] <= anzahl
				and (anzahl > 0.0 or summen[gruppe + "sturm_verlust"] == 0.0), "Unmögliche Sturmergebnisse.")
	leser.uebernimm(welt.held, teil_held, FELDER_HELD, "held")
	leser.uebernimm(welt.fuerst, teil_fuerst, FELDER_FUERST, "fuerst")
	leser.uebernimm(welt.kirche, teil_kirche, FELDER_KIRCHE, "kirche")
	for i in abschnitte.size():
		leser.pruefe(typeof(abschnitte[i]) == TYPE_DICTIONARY, "Abschnitt %d fehlt." % i)
		var teil: Dictionary = abschnitte[i] if leser.fehler.is_empty() else {}
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[i]
		leser.uebernimm(abschnitt, teil, FELDER_ABSCHNITT, "abschnitt %d" % i)
		leser.pruefe(abschnitt.nummer == i, "Abschnitt %d trägt die Nummer %d." % [i, abschnitt.nummer])
		leser.pruefe(abschnitt.linie >= 0 and abschnitt.linie < werte.linien_je_abschnitt,
				"Abschnitt %d hat die ungültige Linie %d." % [i, abschnitt.linie])
		leser.pruefe(abschnitt.durchbruch_tage >= 0 and abschnitt.durchbruch_tage <= werte.durchbruch_dauer,
				"Ungültige Durchbruchsdauer in Abschnitt %d." % i)
		leser.pruefe((not abschnitt.vorbereitet or abschnitt.sturm_messung) and (not abschnitt.sturm_messung
				or (abschnitt.durchbruch_tage > 0 and welt.ende.is_empty() and not abschnitt.gefallen)),
				"Ungültige Sturmmessung in Abschnitt %d." % i)
		if abschnitt.sturm_messung:
			var gruppe: String = "vorbereitet_" if abschnitt.vorbereitet else ""
			leser.pruefe(summen[gruppe + "stuerme"] > 0.0, "Laufender Sturm ohne Messung in Abschnitt %d." % i)
		leser.pruefe(abschnitt.truppen_kirche >= 0.0, "Negative Stärke der Kirche in Abschnitt %d." % i)
		leser.pruefe(abschnitt.gesinnung >= 0.0 and abschnitt.gesinnung <= 100.0,
				"Gesinnung außerhalb von 0 bis 100 in Abschnitt %d." % i)
		leser.pruefe(not abschnitt.wiederhergestellt or (welt.front.letzte_linie(abschnitt) and abschnitt.bevoelkerung == 0.0),
				"Ungültige wiederhergestellte Linie in Abschnitt %d." % i)
		var mangel: String = welt.front.pruefe_mischung(abschnitt.mischung)
		leser.pruefe(mangel.is_empty(), "Abschnitt %d: %s" % [i, mangel])
	if leser.fehler.is_empty():
		var mangel: String = _pruefe_siedlungen(welt)
		leser.pruefe(mangel.is_empty(), mangel)
	if leser.fehler.is_empty():
		_lade_trupps(welt, teil_front, leser)
	if leser.fehler.is_empty():
		_lade_befestigungen(welt, teil_front, leser)
	if leser.fehler.is_empty():
		_lade_offiziere(welt, teil_front, leser)
	if leser.fehler.is_empty():
		var legende: Dictionary = leser.teil(teil_front, "legende")
		leser.uebernimm(welt.front.legende, legende, FELDER_LEGENDE, "Legende")
		if leser.fehler.is_empty():
			var mangel: String = _pruefe_legende(welt)
			leser.pruefe(mangel.is_empty(), "Legende: " + mangel)
	if leser.fehler.is_empty() and werte.kern:
		var mangel: String = _pruefe_raeume(welt)
		leser.pruefe(mangel.is_empty(), mangel)
	if leser.fehler.is_empty():
		var mangel: String = _pruefe_produktion(welt)
		leser.pruefe(mangel.is_empty(), mangel)
	if leser.fehler.is_empty():
		var mangel: String = _pruefe_bericht(welt)
		leser.pruefe(mangel.is_empty(), mangel)
	if leser.fehler.is_empty():
		var mangel: String = _pruefe_offenen_tag(welt)
		leser.pruefe(mangel.is_empty(), mangel)
	leser.pruefe(not welt.held.im_einsatz, "Der Held steht mitten in einem Einsatz.")
	leser.pruefe(welt.held.kraft >= 0 and welt.held.kraft <= SimHeld.MAX_KRAFT, "Ungültige Heldenstufe.")
	for name_attribut: String in welt.held.attribute:
		leser.pruefe(welt.held.attribute[name_attribut] >= 0, "Das Attribut %s ist negativ." % name_attribut)
	if leser.fehler.is_empty():
		leser.pruefe(welt.held.freie_attributpunkte() >= 0, "Mehr Attributpunkte verteilt als durch Stufen erworben.")
	for zweig: String in welt.held.talente:
		leser.pruefe(welt.held.talente[zweig] >= 0 and welt.held.talente[zweig] <= werte.held_talente_je_zweig[zweig],
				"Der Zweig %s hat %d gewählte Talente, möglich sind 0 bis %d." % [
				zweig, welt.held.talente[zweig], werte.held_talente_je_zweig[zweig]])
	if leser.fehler.is_empty():
		leser.pruefe(welt.held.freie_talentpunkte() >= 0, "Mehr Talente gewählt als durch Stufen erworben.")
	for index in welt.held.rucksack.size():
		var mangel: String = Gegenstand.pruefe(welt.held.rucksack[index])
		leser.pruefe(mangel.is_empty(), "Der Gegenstand an Stelle %d des Rucksacks ist ungültig. %s" % [index, mangel])
	for platz: String in welt.held.plaetze:
		var angelegt: Dictionary = welt.held.plaetze[platz]
		if angelegt.is_empty():
			continue
		var mangel: String = Gegenstand.pruefe(angelegt)
		leser.pruefe(mangel.is_empty(), "Der Gegenstand auf dem Platz %s ist ungültig. %s" % [platz, mangel])
		leser.pruefe(not mangel.is_empty() or angelegt["platz"] == platz,
				"Auf dem Platz %s liegt ein Gegenstand für den Platz %s." % [platz, angelegt.get("platz")])
	if werte.kern and leser.fehler.is_empty():
		var hoehe: float = welt.held.augenhoehe()
		leser.pruefe(is_finite(welt.held.aufstiegskosten()) and is_finite(hoehe),
				"Heldenstufe %d ergibt keine endlichen Kosten oder Kampfwerte." % welt.held.kraft)
		var bezahlt: float = welt.abgerechnete_augenhoehe
		leser.pruefe(is_finite(bezahlt) and bezahlt >= 1.0 and bezahlt >= hoehe,
				"Ungültige abgerechnete Augenhöhe %s (mindestens 1 und aktuelle Augenhöhe %s)." % [bezahlt, hoehe])
	var lagebilder: bool = not welt._lagebilder.is_empty()
	for bild in welt._lagebilder:
		lagebilder = lagebilder and bild.size() == werte.abschnitte * Welt.LAGEBILD_WERTE
	leser.pruefe(lagebilder, "Die Lagebilder passen nicht zu den Abschnitten.")
	if leser.fehler.is_empty():
		_pruefe_lagebilder(welt, leser)
	# Der Seed setzt den Zufall zurück, erst danach gilt sein gesicherter Stand.
	welt.rng.seed = seed_wert
	welt.rng.state = zufall
	return welt


## Leer, wenn der offene Tag und die Verteidigung, die auf den Tageswechsel wartet, gelten.
static func _pruefe_offenen_tag(welt: Welt) -> String:
	if welt.tag_offen and not (welt.werte.kern and welt.ende.is_empty() and welt.held.regeneration == 0):
		return "Offener Tag ohne die Regeln des Kerns, nach dem Weltende oder während der Regeneration."
	if welt.verteidigt_ziel == -1:
		var leer: bool = welt.verteidigt_ausgang.is_empty() and welt.verteidigt_staerke == 0.0
		return "" if leer else "Ausgang oder Stärke einer Verteidigung ohne Abschnitt."
	if not welt.tag_offen:
		return "Verteidigung ohne offenen Tag."
	if welt.verteidigt_ziel < 0 or welt.verteidigt_ziel >= welt.front.abschnitte.size():
		return "Verteidigung im unbekannten Abschnitt %d." % welt.verteidigt_ziel
	var abschnitt: Front.Abschnitt = welt.front.abschnitte[welt.verteidigt_ziel]
	if abschnitt.gefallen or abschnitt.durchbruch_tage <= 0:
		return "Verteidigung in Abschnitt %d ohne offenen Durchbruch." % welt.verteidigt_ziel
	if not welt.verteidigt_ausgang in Welt.AUSGAENGE:
		return "Unbekannter Ausgang der Verteidigung: %s." % welt.verteidigt_ausgang
	if not is_finite(welt.verteidigt_staerke) or welt.verteidigt_staerke <= 0.0:
		return "Ungültige Stärke der Verteidigung: %s." % welt.verteidigt_staerke
	return ""


## Jeder Wert eines Lagebilds ist endlich. Verteidigung und Stärken der Rollen sind
## nicht negativ. Der Zustand darf es sein: Fällt der Thron, sinkt er unter 0.
static func _pruefe_lagebilder(welt: Welt, leser: _Leser) -> void:
	var lagebilder: Array[PackedFloat32Array] = welt._lagebilder
	for tag in lagebilder.size():
		var bild: PackedFloat32Array = lagebilder[tag]
		for i in bild.size():
			var stelle: int = i % Welt.LAGEBILD_WERTE
			var zustand: bool = stelle == 1
			if stelle >= Welt.LAGEBILD_ROLLEN and SimWerte.ROLLEN[stelle - Welt.LAGEBILD_ROLLEN] not in welt.front.rollen:
				leser.pruefe(bild[i] == 0.0, "Inaktive Rolle im Lagebild %d an Stelle %d." % [tag, stelle])
			leser.pruefe(is_finite(bild[i]) and (zustand or bild[i] >= 0.0),
					"Lagebild %d, Abschnitt %d: Der Wert %s an Stelle %d ist %s." % [
					tag, (i - stelle) / Welt.LAGEBILD_WERTE, bild[i], stelle,
					"keine endliche Zahl" if zustand else "keine endliche Zahl ab 0"])
			if not leser.fehler.is_empty():
				return


static func _lade_trupps(welt: Welt, daten: Dictionary, leser: _Leser) -> void:
	var trupps: Array = leser.wert(daten, "trupps", TYPE_ARRAY)
	welt.front.trupps.clear()
	for i in trupps.size():
		if not trupps[i] is Dictionary:
			leser.pruefe(false, "Trupp %d fehlt." % i)
			return
		var trupp := Trupp.new("", 0.0)
		leser.uebernimm(trupp, trupps[i], FELDER_TRUPP, "Trupp %d" % i)
		if not leser.fehler.is_empty():
			return
		var fehler: String = _pruefe_trupp(welt, trupp)
		if not fehler.is_empty():
			leser.pruefe(false, "Trupp %d: %s" % [i, fehler])
			return
		welt.front.trupps.append(trupp)


## Raumdaten werden erst nach dem Einlesen der zugehörigen Personen geprüft.
static func _pruefe_raeume(welt: Welt) -> String:
	var h: Hoelle = welt.hoelle
	var w: SimWerte = welt.werte
	var saat: int = welt.seed_wert
	if h.wartende < 0.0 or h.wartende > welt.verschleppte or welt.freier_vorrat() < 0.0:
		return "Ungültiger freier Vorrat %s bei %s wartenden Verschleppten." % [welt.freier_vorrat(), h.wartende]
	for ort: Vector3i in h.gruppen:
		if h.gruppen[ort] <= 0 or not w.befreite_aktiv or not w.gefangene_aktiv \
				or h.raeume.get(ort, -1) not in [Hoelle.Zustand.BETRETEN, Hoelle.Zustand.NEU_BEWACHT]:
			return "Ungültige Gruppe von %d Menschen in Raum %s." % [h.gruppen[ort], ort]
	var belegt: Array[Vector3i] = []
	if h.offiziersorte.size() != welt.front.offiziere.size():
		return "Zahl der Offiziersorte passt nicht zu den Befreiungen."
	var bekannte: Array[int] = []
	for o in welt.front.offiziere:
		if o.herkunft in bekannte or not h.offiziersorte.has(o.herkunft) or o.herkunft < 1 \
				or o.herkunft > o.fundstockwerk or o.fundstockwerk > h.stockwerk \
				or o.bonus != w.offizier_bonus * w.front_massstab(o.fundstockwerk):
			return "Ungültige Herkunft oder Wirkung von Offizier %d." % o.nummer
		var ursprung: Vector3i = Hoelle.ursprung(w, saat, o.herkunft)
		if h.raeume.get(ursprung, -1) not in [Hoelle.Zustand.GERAEUMT, Hoelle.Zustand.NEU_BEWACHT]:
			return "Offizier %d ohne geräumten Ursprungsraum %s." % [o.nummer, ursprung]
		bekannte.append(o.herkunft)
		var ort: Vector3i = h.offiziersorte[o.herkunft]
		if o.in_ketten:
			if not Hoelle.abseits(w, saat, ort) or ort in belegt or ort.z > h.stockwerk + 2 \
					or ort.z < mini(w.stockwerke, o.fundstockwerk + 1):
				return "Ungültiger Raum %s für Offizier %d." % [ort, o.nummer]
			belegt.append(ort)
		elif ort != Vector3i.ZERO:
			return "Freier Offizier %d in Raum %s." % [o.nummer, ort]
	for nummer in range(1, w.stockwerke + 1):
		if w.geister and not h.offiziersorte.has(nummer):
			var ort: Vector3i = Hoelle.ursprung(w, saat, nummer)
			if ort in belegt:
				return "Zwei Offiziere in Raum %s." % ort
			belegt.append(ort)
	var l: Front.Legende = welt.front.legende
	if l.fundstockwerk < 1 or l.fundstockwerk > h.stockwerk or l.staerke != w.legenden_staerke * w.front_massstab(l.fundstockwerk):
		return "Ungültige Stärke oder Fundstockwerk für %s." % l.name
	if welt.front.legendenfunde > 0:
		var ursprung: Vector3i = Hoelle.alvar(w, saat)
		if l.fundstockwerk < ursprung.z or h.raeume.get(ursprung, -1) not in [Hoelle.Zustand.GERAEUMT, Hoelle.Zustand.NEU_BEWACHT]:
			return "Ungültiger Ursprungsraum %s für %s." % [ursprung, l.name]
	if w.legenden and l.ort.is_empty():
		if welt.front.legendenfunde == 0:
			if h.legendenraum != Hoelle.alvar(w, saat) or l.fundstockwerk != 1:
				return "Falscher ursprünglicher Raum für %s." % l.name
		elif not Hoelle.abseits(w, saat, h.legendenraum) or h.legendenraum.z > h.stockwerk + 2 \
				or h.legendenraum.z < mini(w.stockwerke, l.fundstockwerk + 1):
			return "Ungültiger Raum %s für %s." % [h.legendenraum, l.name]
		belegt.append(h.legendenraum)
	elif h.legendenraum != Vector3i.ZERO:
		return "Unerwarteter Kamerad in Raum %s." % h.legendenraum
	for ort: Vector3i in h.raeume:
		var zustand: int = h.raeume[ort]
		if zustand == Hoelle.Zustand.GERAEUMT and ort in belegt:
			return "Geist in geräumtem Raum %s." % ort
		if zustand == Hoelle.Zustand.NEU_BEWACHT and ort not in belegt and not h.gruppen.has(ort):
			return "Neu bewachter Raum %s ohne Gefangene." % ort
	return h.pruefe_tore(w, saat)


static func _pruefe_legende(welt: Welt) -> String:
	var front: Front = welt.front
	var l: Front.Legende = front.legende
	if l.name != SimWerte.LEGENDE:
		return "Unbekannter Name %s." % l.name
	if front.legendenfunde < 0 or front.schutzeinsaetze < 0 or front.schutzeinsaetze > front.durchbrueche \
			or (not welt.werte.legenden and front.legendenfunde > 0) \
			or (front.legendenfunde == 0 and (front.schutzeinsaetze > 0 or not l.ort.is_empty())):
		return "Ungültige Zahl der Funde oder Einsätze."
	if l.ort.is_empty():
		var frei: bool = l.weg.is_empty() and l.rueckweg == 0.0 and l.marsch_tage == 0 and l.schutztage == 0
		return "" if frei else "In Ketten ohne Weg und Schutz erwartet."
	for ort: String in [l.ort] + l.weg:
		if ort != SimWerte.BASIS and not front.mauern.has(ort):
			return "Ungültiger Ort %s." % ort
	if not front.gehalten(l.zielort()):
		return "Verlorenes Ziel %s." % l.zielort()
	if l.schutztage != 0:
		var moeglich: int = 0
		for a in front.abschnitte:
			if not a.gefallen and l.steht_in(a.ort) and a.durchbruch_tage > 0:
				var vergangen: int = welt.werte.durchbruch_dauer - a.durchbruch_tage
				moeglich = mini(SimWerte.SCHUTZTAGE, welt.werte.durchbruch_dauer) - vergangen
		if l.schutztage < 0 or front.schutzeinsaetze == 0 or l.schutztage != moeglich:
			return "Ungültige Schutzdauer."
	return _pruefe_route(welt, l, false)


static func _lade_offiziere(welt: Welt, daten: Dictionary, leser: _Leser) -> void:
	var offiziere: Array = leser.wert(daten, "offiziere", TYPE_ARRAY)
	leser.pruefe(welt.werte.geister or offiziere.is_empty(), "Offiziere ohne die Regel der Geister.")
	for i in offiziere.size():
		if not offiziere[i] is Dictionary:
			leser.pruefe(false, "Offizier %d fehlt." % (i + 1))
			return
		var offizier := Offizier.new(0, welt.werte.offizier_tempo)
		leser.uebernimm(offizier, offiziere[i], FELDER_OFFIZIER, "Offizier %d" % (i + 1))
		if not leser.fehler.is_empty():
			return
		var fehler: String = _pruefe_offizier(welt, offizier, i + 1)
		if not fehler.is_empty():
			leser.pruefe(false, "Offizier %d: %s" % [i + 1, fehler])
			return
		welt.front.offiziere.append(offizier)


## Leer, wenn Identität, Ort und Reise des Offiziers gelten. Die bisher geladenen
## Offiziere stehen schon in der Front.
static func _pruefe_offizier(welt: Welt, offizier: Offizier, nummer: int) -> String:
	if offizier.nummer != nummer:
		return "Er trägt die Nummer %d." % offizier.nummer
	if offizier.in_ketten:
		return "" if offizier.ort.is_empty() and not offizier.unterwegs() and offizier.marsch_tage == 0 \
				else "In Ketten hat er weder Ort noch Weg."
	# Offiziere ziehen nur zwischen Linien und Basis (Front.weg, Front.rueckzugslinie).
	for ort: String in [offizier.ort] + offizier.weg:
		if ort != SimWerte.BASIS and not welt.front.mauern.has(ort):
			return "Er zieht nur zwischen Linien und Basis, nicht über %s." % ort
	var fehler: String = _pruefe_route(welt, offizier, true)
	if not fehler.is_empty():
		return fehler
	var ziel: String = offizier.zielort()
	if ziel != SimWerte.BASIS and not welt.front.gehalten(ziel):
		return "Das Ziel %s ist weder eine gehaltene Linie noch die Basis." % ziel
	if welt.front.belegt_von(ziel) != null:
		return "%s hat schon Offizier %d." % [ziel, welt.front.belegt_von(ziel).nummer]
	return ""


static func _bau_daten(front: Front, bau: Front.Befestigung, felder: Array[String]) -> Dictionary:
	var teil: Dictionary = _felder(bau, felder)
	var besatzung: Array[int] = []
	for trupp in bau.besatzung:
		besatzung.append(front.trupps.find(trupp))
	teil["besatzung"] = besatzung
	return teil


static func _lade_bau(welt: Welt, ort: String, bau: Front.Befestigung, teil: Dictionary, leser: _Leser) -> void:
	var front: Front = welt.front
	var mauer: bool = bau is Front.Mauer
	leser.uebernimm(bau, teil, FELDER_MAUER if mauer else FELDER_STELLUNG, ort)
	var plaetze: Array = leser.wert(teil, "besatzung", TYPE_ARRAY)
	var maximum: int = welt.werte.mauer_kosten.size()
	var erlaubt: bool = welt.werte.befestigungen and front.gehalten(ort) \
			and (mauer or (welt.werte.flieger if bau is Front.Turm else welt.werte.belagerung))
	leser.pruefe(bau.stufe >= 0 and bau.stufe <= maximum, "Ungültige Baustufe in %s." % ort)
	leser.pruefe(bau.zustand >= 0.0 and bau.zustand <= 100.0 and (bau.stufe == 0) == (bau.zustand == 0.0),
			"Ungültiger Zustand der Befestigung in %s." % ort)
	leser.pruefe(bau.bautage >= 0 and bau.bautage <= SimWerte.MAUER_TAGE
			and (bau.bautage == 0 or bau.stufe < maximum), "Ungültiger Bau in %s." % ort)
	leser.pruefe(erlaubt or (bau.stufe == 0 and bau.bautage == 0), "Keine Befestigung in %s möglich." % ort)
	if not leser.fehler.is_empty():
		return
	if plaetze.size() > bau.plaetze():
		leser.pruefe(false, "Zu viele besetzte Plätze in %s." % ort)
		return
	for index: Variant in plaetze:
		if typeof(index) != TYPE_INT or index < 0 or index >= front.trupps.size():
			leser.pruefe(false, "Unbekannter Trupp in der Besatzung in %s." % ort)
			return
		var trupp: Trupp = front.trupps[index]
		if not trupp.steht_in(ort) or trupp.art not in bau.arten() or front.platz_von(trupp) != null:
			leser.pruefe(false, "Ungültige oder doppelte Besatzung in %s." % ort)
			return
		bau.besatzung.append(trupp)


static func _lade_befestigungen(welt: Welt, daten: Dictionary, leser: _Leser) -> void:
	var mauern: Dictionary = leser.teil(daten, "mauern")
	var stellungen: Dictionary = leser.teil(daten, "stellungen")
	var tuerme: Dictionary = leser.teil(daten, "tuerme")
	leser.pruefe(tuerme.size() == welt.front.tuerme.size() and tuerme.has_all(welt.front.tuerme.keys()),
			"Die Türme passen nicht zur Karte.")
	leser.pruefe(stellungen.size() == welt.front.stellungen.size() and stellungen.has_all(welt.front.stellungen.keys()),
			"Die Geschützstellungen passen nicht zur Karte.")
	var front: Front = welt.front
	leser.pruefe(mauern.size() == front.mauern.size() and mauern.has_all(front.mauern.keys()),
			"Die Mauerorte passen nicht zur Karte.")
	for ort in front.mauern:
		var teil: Dictionary = leser.teil(mauern, ort)
		var mauer: Front.Mauer = front.mauern[ort]
		_lade_bau(welt, ort, mauer, teil, leser)
		_lade_bau(welt, ort, front.stellungen[ort], leser.teil(stellungen, ort), leser)
		_lade_bau(welt, ort, front.tuerme[ort], leser.teil(tuerme, ort), leser)
		if not leser.fehler.is_empty():
			return
		# Ein freier Platz ist nur dann widersprüchlich, wenn der geeignete
		# Trupp auch auf keinem anderen Gebäude steht.
		for bau: Front.Befestigung in [mauer, front.stellungen[ort], front.tuerme[ort]]:
			if bau.besatzung.size() < bau.plaetze():
				for trupp in front.trupps:
					if trupp.steht_in(ort) and trupp.art in bau.arten() and front.platz_von(trupp) == null:
						leser.pruefe(false, "Unvollständige Besatzung in %s." % ort)
						return
		leser.pruefe(mauer.haltung == SimWerte.FELD or (mauer.haltung == SimWerte.RESERVE
				and welt.werte.haltung and front.gehalten(ort)), "Ungültige Haltung in %s." % ort)
		if not leser.fehler.is_empty():
			return
		var berechtigt: Array = leser.wert(teil, "berechtigt", TYPE_ARRAY)
		if not berechtigt.is_empty():
			var offen: bool = false
			for abschnitt in front.abschnitte:
				if abschnitt.ort == ort and abschnitt.durchbruch_tage > 0:
					offen = true
			for index: Variant in berechtigt:
				if not offen or typeof(index) != TYPE_INT or index < 0 or index >= front.trupps.size():
					leser.pruefe(false, "Ungültige Berechtigung am Durchbruch in %s." % ort)
					return
				var trupp: Trupp = front.trupps[index]
				if trupp.art == SimWerte.KATAPULTE or not front.in_reserve(trupp) or trupp.ort != ort or trupp in mauer.berechtigt:
					leser.pruefe(false, "Ungültige oder doppelte Reserve in %s." % ort)
					return
				mauer.berechtigt.append(trupp)


## Die Gesinnung darf nach dem Erstgewinn wieder unter die Schwelle sinken.
static func _pruefe_siedlungen(welt: Welt) -> String:
	var front: Front = welt.front
	var tage: Dictionary[int, int] = {}
	for ort in front.siedlungen:
		var abschnitt: Front.Abschnitt = front.siedlungen[ort]
		var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
		var verlust: int = front.verlusttag[ort]
		var gefallen: bool = abschnitt.gefallen or abschnitt.wiederhergestellt \
				or linien.find(SimWerte.SIEDLUNGEN[ort]) < abschnitt.linie
		if verlust < 0 or verlust > welt.tag or (gefallen and verlust == 0) \
				or (verlust > 0 and not gefallen and welt.ende != "thron"):
			return "Ungültiger Verlusttag für %s." % ort
		if not front.gewinntag.has(ort):
			continue
		var tag: int = front.gewinntag[ort]
		var kosten: float = welt.gewinnkosten[ort]
		if tag < 0 or tag > welt.tag or (tag > 0 and not front.verblieben(ort) and tag >= verlust):
			return "Ungültiger Gewinntag für %s." % ort
		if not is_finite(kosten) or kosten < 0.0 or kosten > welt.werte.rueckhalt_gewinn or (tag == 0 and kosten != 0.0):
			return "Ungültige Rückhaltkosten für %s." % ort
		if tag > 0:
			tage[abschnitt.nummer] = mini(tag, tage.get(abschnitt.nummer, tag))
		elif front.verblieben(ort) and abschnitt.gesinnung >= SimWerte.GEWINNSCHWELLE:
			return "Gewinntag für %s fehlt trotz erreichter Schwelle." % ort
	# Am ersten Gewinntag eines Abschnitts gehören alle damals verbliebenen Orte dazu.
	for ort in front.gewinntag:
		var tag: int = tage.get(front.siedlungen[ort].nummer, 0)
		if tag > 0 and (front.verblieben(ort) or front.verlusttag[ort] > tag) and front.gewinntag[ort] != tag:
			return "Widersprüchlicher Gewinntag für %s." % ort
	var dorf: String = SimWerte.KIRCHENDORF
	if welt.versorgung_kirchendorf < 0.0 or (welt.versorgung_kirchendorf > 0.0 and not front.jemals_eigen(dorf)):
		return "Ungültige Versorgung aus dem Kirchendorf."
	return ""


## Leer, wenn die Wahl der Produktion und jede laufende Produktion gelten.
static func _pruefe_produktion(welt: Welt) -> String:
	var werte: SimWerte = welt.werte
	var verloren: bool = werte.siedlungen and not welt.front.gehalten(SimWerte.STADT)
	var gekauft: bool = welt.erz_werkstatt > 0.0
	if welt.erz_werkstatt < 0.0 or (gekauft and (not werte.belagerung or welt.erz_werkstatt != werte.werkstatt_erz)) \
			or welt.werkstatt != (gekauft and not verloren):
		return "Ungültiger Werkstattkauf oder Werkstatt nach Stadtverlust."
	if welt.front.beschuss < 0.0 or (welt.front.beschuss > 0.0 and (not werte.belagerung or not werte.befestigungen)):
		return "Ungültiger Beschuss."
	var front: Front = welt.front
	if front.geheilt < 0.0 or front.beschworen < 0.0 or front.unterbunden < 0 \
			or front.unterbunden > welt.tag * werte.abschnitte or front.geheilt > welt.tag * (front.mauern.size() + front.siedlungen.size() + 1) * SimWerte.HEILUNG \
			or (not werte.magie and (front.geheilt > 0.0 or front.beschworen > 0.0 or front.unterbunden > 0)):
		return "Ungültige Bilanz der Heilung oder Beschwörung."
	if not welt.produktion_art.is_empty() and welt.produktion_art not in welt.front.arten:
		return "Die Produktion nennt die unbekannte Art %s." % welt.produktion_art
	if welt.produktion_art in SimWerte.SPEZIALORTE and not front.jemals_eigen(SimWerte.SPEZIALORTE[welt.produktion_art]):
		return "Produktionswahl ohne gewonnenen Ort."
	if welt.produktion_art == SimWerte.KATAPULTE and not gekauft:
		return "Katapultwahl ohne Werkstatt."
	if not welt.produktion_herkunft.is_empty() and (welt.produktion_art.is_empty() \
			or not welt.liefert(welt.produktion_herkunft, welt.produktion_art) \
			or not _ist_sammelpunkt(welt, welt.produktion_herkunft)):
		return "Ungültige Herkunft der gewählten Produktion."
	var gesehen: Array[String] = []
	for ort in welt.abbrueche:
		var abbruch: bool = gekauft and verloren if ort == SimWerte.BASIS else (welt.front.jemals_eigen(ort) \
				and not welt.front.gehalten(ort) and (welt.liefert(ort, SimWerte.SOLDATEN) or welt.liefert(ort, SimWerte.REITER) \
				or (ort in SimWerte.SPEZIALORTE.values() and SimWerte.SPEZIALORTE.find_key(ort) in front.arten)))
		if not abbruch or ort in gesehen:
			return "Ungültiger Produktionsabbruch in %s." % ort
		gesehen.append(ort)
	if not _ist_sammelpunkt(welt, welt.produktion_sammelpunkt, welt.produktion_art):
		return "Die Produktion nennt den unbekannten Sammelpunkt %s." % welt.produktion_sammelpunkt
	if welt._produktion_folge < 0 or welt._produktion_folge >= welt.front.arten.size():
		return "Die Produktion reihum steht an der ungültigen Stelle %d." % welt._produktion_folge
	var laufend: int = 0
	for i in welt._produktion.size():
		var auftrag: Dictionary = welt._produktion[i]
		if auftrag.size() != 4 or typeof(auftrag.get("herkunft")) != TYPE_STRING or typeof(auftrag.get("art")) != TYPE_STRING \
				or typeof(auftrag.get("sammelpunkt")) != TYPE_STRING or typeof(auftrag.get("tage")) != TYPE_INT:
			return "Der laufenden Produktion %d fehlt Art, Herkunft, Sammelpunkt oder Resttage." % i
		if auftrag["art"] not in welt.front.arten:
			return "Die laufende Produktion %d nennt die unbekannte Art %s." % [i, auftrag["art"]]
		if auftrag["art"] == SimWerte.KATAPULTE:
			if not welt.werkstatt:
				return "Laufender Katapultauftrag ohne Werkstatt."
			laufend += 1
		if not welt.liefert(auftrag["herkunft"], auftrag["art"]) or not welt.front.gehalten(auftrag["herkunft"]):
			return "Die laufende Produktion %d hat eine ungültige Herkunft." % i
		if not _ist_sammelpunkt(welt, auftrag["sammelpunkt"], auftrag["art"]):
			return "Die laufende Produktion %d nennt den unbekannten Sammelpunkt %s." % [i, auftrag["sammelpunkt"]]
		if auftrag["tage"] < 1 or auftrag["tage"] > welt.werte.produktion_tage:
			return "Die laufende Produktion %d hat %d Resttage, möglich sind 1 bis %d." % [
					i, auftrag["tage"], welt.werte.produktion_tage]
	var starts: float = welt.erz_katapulte / werte.erzkosten(SimWerte.KATAPULTE)
	var abgebrochen: float = roundf(starts) - welt.katapulte_fertig - laufend
	if not is_finite(starts) or absf(starts - roundf(starts)) > SimWerte.ERZ_TOLERANZ or welt.katapulte_fertig < 0 \
			or welt.erz_katapulte < 0.0 or (starts > 0.0 and not gekauft) or abgebrochen < 0.0 \
			or (abgebrochen > 0.0) != (SimWerte.BASIS in welt.abbrueche):
		return "Ungültige Bilanz der Katapultaufträge."
	for art in SimWerte.SPEZIALORTE:
		var ort: String = SimWerte.SPEZIALORTE[art]
		var fertig: int = welt.get(art + "_fertig")
		var erz: float = welt.get("erz_" + art)
		var kosten: float = werte.erzkosten(art)
		if not is_finite(kosten) or kosten <= SimWerte.ERZ_TOLERANZ:
			return "Ungültiger Erzaufpreis für %s." % art
		starts = erz / kosten
		laufend = 0
		for auftrag in welt._produktion:
			if auftrag["art"] == art:
				laufend += 1
		abgebrochen = roundf(starts) - fertig - laufend
		if not is_finite(starts) or erz < 0.0 or fertig < 0 or absf(starts - roundf(starts)) > SimWerte.ERZ_TOLERANZ \
				or (starts > 0.0 and (art not in front.arten or not front.jemals_eigen(ort))) or abgebrochen < 0.0 \
				or (abgebrochen > 0.0) != (ort in welt.abbrueche):
			return "Ungültige Auftragsbilanz für %s." % art
	return ""


## Leer, wenn jedes Ereignis des Kampfberichts gilt: passende Linie oder verlorene Siedlung, ein
## vergangener Tag in aufsteigender Folge, eine endliche Zahl und eigene Arten nur bei Kontern.
static func _pruefe_bericht(welt: Welt) -> String:
	var bisher: int = 0
	var warnungen: int = 0
	var vorlauf: int = 0
	var hoechstens: int = 0
	var mindestens: int = 0
	var flugschaden: float = 0.0
	for abschnitt in welt.front.abschnitte:
		var nummer: int = abschnitt.gewarnter_schub
		if nummer < 0 or nummer > welt.schub() + 1 or (nummer > 0 and
				(nummer * welt.werte.schub_intervall - welt.tag > welt.werte.fuerst_verzoegerung or not welt.werte.flieger)):
			return "Ungültiger angekündigter Schub."
		hoechstens += nummer
		mindestens += int(nummer > 0)
	if welt.vorwarnungen < mindestens or welt.vorwarnungen > hoechstens or welt.vorlauf_tage < welt.vorwarnungen \
			or welt.vorlauf_tage > welt.vorwarnungen * mini(welt.werte.schub_intervall, welt.werte.fuerst_verzoegerung) \
			or welt.front.flugschaden < 0.0 or (not welt.werte.flieger and welt.front.flugschaden > 0.0):
		return "Ungültige Bilanz der Warnungen oder Flugschäden."
	var gemeldet: Dictionary[String, bool] = {}
	var heilung: float = 0.0
	var beschworen: float = 0.0
	var unterbunden: int = 0
	for i in welt.bericht.size():
		var ereignis: Dictionary = welt.bericht[i]
		var typen: Dictionary[String, Variant.Type] = {"tag": TYPE_INT, "art": TYPE_STRING, "ort": TYPE_STRING,
				"wert": TYPE_FLOAT, "vorteil": TYPE_PACKED_STRING_ARRAY, "nachteil": TYPE_PACKED_STRING_ARRAY}
		if typeof(ereignis.get("art")) == TYPE_STRING and ereignis["art"] == "gesinnung":
			typen.merge({"siedlungen": TYPE_PACKED_STRING_ARRAY, "schutz": TYPE_FLOAT, "rettung": TYPE_FLOAT,
					"zusaetzlich": TYPE_FLOAT, "durchbrueche": TYPE_INT, "abzug": TYPE_FLOAT})
		elif typeof(ereignis.get("art")) == TYPE_STRING and ereignis["art"] == "schaden":
			typen.merge({"bau": TYPE_STRING, "ursachen": TYPE_PACKED_STRING_ARRAY})
		elif typeof(ereignis.get("art")) == TYPE_STRING and ereignis["art"] in ["beschwoerung", "unterbunden"]:
			typen["genau"] = TYPE_BOOL
		elif typeof(ereignis.get("art")) == TYPE_STRING and ereignis["art"] == "vorwarnung":
			typen.merge({"wechsel": TYPE_INT, "rolle": TYPE_STRING})
		elif typeof(ereignis.get("art")) == TYPE_STRING and ereignis["art"] in ["legendenschutz", "legendenfall"]:
			typen["name"] = TYPE_STRING
		var vollstaendig: bool = ereignis.size() == typen.size()
		for feld in typen:
			vollstaendig = vollstaendig and typeof(ereignis.get(feld)) == typen[feld]
		if not vollstaendig:
			return "Dem Ereignis %d des Kampfberichts fehlt ein Feld, oder eines hat den falschen Typ." % (i + 1)
		var tag: int = ereignis["tag"]
		if tag < bisher or tag > welt.tag or (tag == 0 and ereignis["art"] != "vorwarnung"):
			return "Das Ereignis %d des Kampfberichts nennt den ungültigen Tag %d." % [i + 1, tag]
		bisher = tag
		if ereignis["art"] not in SimWerte.BERICHT_ARTEN:
			return "Das Ereignis %d des Kampfberichts hat die unbekannte Art %s." % [i + 1, ereignis["art"]]
		var linie: bool = false
		for linien: Array in SimWerte.LINIEN:
			linie = linie or ereignis["ort"] in linien
		if ereignis["art"] == "siedlung":
			var ort: String = ereignis["ort"]
			if welt.front.verlusttag.get(ort) != tag or welt.front.verblieben(ort):
				return "Das Ereignis %d des Kampfberichts nennt keine verlorene Siedlung: %s." % [i + 1, ort]
		elif ereignis["art"] == "gewinn":
			var ort: String = ereignis["ort"]
			if welt.front.gewinntag.get(ort) != tag or welt.gewinnkosten.get(ort) != ereignis["wert"]:
				return "Ungültiger Gewinn im Kampfbericht für %s." % ort
		elif ereignis["art"] == "vorwarnung":
			var wechsel: int = ereignis["wechsel"]
			var nummer: int = floori(float(tag) / welt.werte.schub_intervall) + 1
			var schluessel: String = "%s/%d" % [ereignis["ort"], nummer]
			var gueltig: bool = false
			for abschnitt in welt.front.abschnitte:
				if abschnitt.portalort == ereignis["ort"] and abschnitt.gewarnter_schub >= nummer:
					gueltig = true
			warnungen += 1
			vorlauf += wechsel - tag
			if not gueltig or wechsel != nummer * welt.werte.schub_intervall or wechsel - tag > welt.werte.fuerst_verzoegerung \
					or ereignis["rolle"] not in welt.front.rollen or ereignis["wert"] != welt._grunddruck(nummer) \
					or gemeldet.has(schluessel) or warnungen > welt.vorwarnungen or vorlauf > welt.vorlauf_tage:
				return "Ungültige Vorwarnung im Kampfbericht."
			gemeldet[schluessel] = true
		elif not linie and not (ereignis["art"] == "heilung" and ereignis["ort"] != "" and _ist_sammelpunkt(welt, ereignis["ort"])):
			return "Das Ereignis %d des Kampfberichts nennt den unbekannten Ort %s." % [i + 1, ereignis["ort"]]
		elif ereignis["art"] == "gesinnung":
			var mangel: String = _pruefe_bilanz(welt, ereignis)
			if not mangel.is_empty():
				return mangel
		if not is_finite(ereignis["wert"]):
			return "Das Ereignis %d des Kampfberichts hat keinen endlichen Wert." % (i + 1)
		if ereignis["art"] == "verschleppt" and not ereignis["wert"] > 0.0:
			return "Das Ereignis %d des Kampfberichts nennt keine Verschleppten." % (i + 1)
		var nummer: float = ereignis["wert"]
		if ereignis["art"] in ["heilung", "magierverlust", "beschwoerung", "unterbunden"]:
			var art: String = ereignis["art"]
			var gruppe: String = "beschwoerung" if art == "unterbunden" else art
			var schluessel: String = "%d/%s/%s" % [tag, ereignis["ort"], gruppe]
			if not welt.werte.magie or gemeldet.has(schluessel):
				return "Unzulässiges oder doppeltes Magieereignis."
			gemeldet[schluessel] = true
		match ereignis["art"]:
			"legendenschutz", "legendenfall":
				var id: String = "%d/%s" % [tag, ereignis["art"]]
				var schutz: bool = ereignis["art"] == "legendenschutz"
				if ereignis["name"] != SimWerte.LEGENDE or welt.front.legendenfunde == 0 or gemeldet.has(id) \
						or (schutz and (welt.front.schutzeinsaetze == 0 or nummer < 0.0 or nummer > welt.werte.durchbruch_verlust)) \
						or (not schutz and nummer != 0.0):
					return "Ungültige Legende oder Wirkung im Kampfbericht."
				gemeldet[id] = true
			"heilung":
				heilung += nummer
				if nummer <= 0.0 or nummer > SimWerte.HEILUNG or heilung > welt.front.geheilt + Front.RECHEN_TOLERANZ:
					return "Ungültige Heilung im Kampfbericht."
			"magierverlust":
				if nummer <= 0.0 or Front.rueckzugslinie(ereignis["ort"]) == SimWerte.BASIS:
					return "Ungültiger Rückzugsverlust der Magier."
			"beschwoerung", "unterbunden":
				if ereignis["art"] == "unterbunden":
					unterbunden += 1
					if nummer != 0.0 or unterbunden > welt.front.unterbunden:
						return "Ungültige unterbundene Beschwörung."
				else:
					beschworen += nummer
					if nummer < 0.0 or (nummer > 0.0) != ereignis["genau"] or welt.front.beschworen <= 0.0 \
							or beschworen > welt.front.beschworen + Front.RECHEN_TOLERANZ:
						return "Ungültige Stärke oder Sicht der Beschwörung."
			"flugschaden":
				flugschaden += nummer
				var schluessel: String = "%d/%s/flugschaden" % [tag, ereignis["ort"]]
				if gemeldet.has(schluessel) or nummer <= 0.0 or flugschaden > welt.front.flugschaden + Front.RECHEN_TOLERANZ:
					return "Ungültiger Flugschaden im Kampfbericht."
				gemeldet[schluessel] = true
			"stellung", "turm":
				var aktiv: bool = welt.werte.flieger if ereignis["art"] == "turm" else welt.werte.belagerung
				if not aktiv or not welt.werte.befestigungen or nummer != floorf(nummer) \
						or nummer < 1.0 or nummer > welt.werte.mauer_kosten.size():
					return "Ungültiger Gebäudeverlust im Kampfbericht."
			"beschuss":
				if not welt.werte.belagerung or not welt.werte.befestigungen or nummer <= 0.0 or nummer > welt.front.beschuss:
					return "Ungültiger Beschuss im Kampfbericht."
			"schaden":
				var ursachen: PackedStringArray = ereignis["ursachen"]
				if not welt.werte.befestigungen or nummer <= 0.0 or nummer > 100.0 or ursachen.is_empty() \
						or ereignis["bau"] not in ["mauer", "stellung", "turm"] or (ereignis["bau"] == "turm" and not welt.werte.flieger) \
						or (ereignis["bau"] == "stellung" and not welt.werte.belagerung):
					return "Ungültiger Gebäudeschaden im Kampfbericht."
				for rolle in ursachen:
					if rolle not in ["fussvolk", "belagerung"] or rolle not in welt.front.rollen or ursachen.count(rolle) != 1:
						return "Ungültige Schadensursache im Kampfbericht."
		if ereignis["art"] == "offizier" and (nummer != floorf(nummer) or nummer < 1.0 or nummer > welt.front.offiziere.size()):
			return "Das Ereignis %d des Kampfberichts nennt keinen bekannten Offizier." % (i + 1)
		var arten: PackedStringArray = ereignis["vorteil"] + ereignis["nachteil"]
		if ereignis["art"] != "konter" and not arten.is_empty():
			return "Das Ereignis %d des Kampfberichts nennt Arten, obwohl es kein Konter ist." % (i + 1)
		for art in arten:
			if art not in welt.front.arten:
				return "Das Ereignis %d des Kampfberichts nennt die unbekannte Art %s." % [i + 1, art]
	return ""


static func _pruefe_bilanz(welt: Welt, eintrag: Dictionary) -> String:
	var werte: SimWerte = welt.werte
	for feld: String in ["schutz", "rettung", "zusaetzlich", "abzug"]:
		if not is_finite(eintrag[feld]) or eintrag[feld] < 0.0:
			return "Ungültiger Wert für %s in der Gesinnungsbilanz." % feld
	var anzahl: int = eintrag["durchbrueche"]
	var delta: float = eintrag["wert"]
	var summe: float = eintrag["schutz"] + eintrag["rettung"] - eintrag["abzug"]
	if not werte.gesinnung or not werte.siedlungen or anzahl < 0 or anzahl > welt.front.durchbrueche \
			or (anzahl == 0 and eintrag["zusaetzlich"] == 0.0) or eintrag["schutz"] > werte.gesinnung_schutz \
			or eintrag["rettung"] != eintrag["zusaetzlich"] * werte.gesinnung_rettung \
			or eintrag["abzug"] != anzahl * werte.gesinnung_durchbruch or absf(delta) > 100.0 \
			or delta < minf(0.0, summe) - Front.RECHEN_TOLERANZ or delta > maxf(0.0, summe) + Front.RECHEN_TOLERANZ:
		return "Ungültige Gesinnungsbilanz im Kampfbericht."
	var orte: PackedStringArray = []
	for ort in welt.front.siedlungen:
		var falltag: int = welt.front.verlusttag[ort]
		if eintrag["ort"] in SimWerte.LINIEN[welt.front.siedlungen[ort].nummer] and (falltag == 0 or falltag > eintrag["tag"]):
			orte.append(ort)
	if orte != eintrag["siedlungen"]:
		return "Ungültige Siedlungen in der Gesinnungsbilanz."
	return ""


## Auch ein inzwischen verlorener Sammelpunkt bleibt gültig.
static func _ist_sammelpunkt(welt: Welt, ort: String, art: String = "") -> bool:
	if art == SimWerte.GREIFENREITER and SimWerte.SIEDLUNGEN.has(ort) and ort != SimWerte.GREIFENHORST:
		return false
	if SimWerte.SIEDLUNGEN.has(ort):
		return welt.front.jemals_eigen(ort)
	if ort.is_empty() or ort == SimWerte.BASIS:
		return true
	for linien: Array in SimWerte.LINIEN:
		if ort in linien:
			return true
	return false


static func _pruefe_trupp(welt: Welt, trupp: Trupp) -> String:
	if trupp.art not in welt.front.arten:
		return "Unbekannte Art %s." % trupp.art
	if trupp.art in [SimWerte.KATAPULTE, SimWerte.MAGIER, SimWerte.PRIESTER, SimWerte.GREIFENREITER] and trupp.tempo != welt.werte.tempo(trupp.art):
		return "Ungültiges Tempo für %s." % trupp.art
	if not trupp.gueltige_werte():
		return "Stärke oder Tempo ist ungültig."
	if trupp.art == SimWerte.GREIFENREITER:
		return _pruefe_flug(welt, trupp)
	if not trupp.flugziel_verloren.is_empty() or trupp.vom_vorfeld:
		return "Bodentrupp mit Flugauftrag."
	return _pruefe_route(welt, trupp, false)


static func _pruefe_flug(welt: Welt, trupp: Trupp) -> String:
	var front: Front = welt.front
	var start: String = trupp.ort
	var ziel: String = trupp.zielort()
	if not front.flugort(start) or not front.flugort(ziel) or trupp.weg.size() > 1:
		return "Unbekannter Flugort oder Umweg von %s nach %s." % [start, ziel]
	if trupp.marsch_tage < 0 or trupp.marsch_tage > welt.tag:
		return "Ungültige Flugdauer."
	var vorfeld: bool = front.aufklaerungsort(start, true)
	if not trupp.unterwegs():
		if trupp.rueckweg != 0.0 or trupp.marsch_tage != 0 or trupp.vom_vorfeld or not trupp.flugziel_verloren.is_empty() \
				or not (front.gehalten(start) or vorfeld or (welt.ende == "thron" and front.mauern.has(start))):
			return "Ungültiger Aufenthalt in %s." % start
		return ""
	var start_verloren: bool = not trupp.vom_vorfeld and not front.gehalten(start)
	if trupp.vom_vorfeld and not vorfeld:
		return "Ungültiges Vorfeld."
	if start_verloren and ((trupp.marsch_tage == 0 and trupp.rueckweg == 0.0)
			or not (front.mauern.has(start) or start == SimWerte.GREIFENHORST)):
		return "Ungültiger Flugstart."
	if trupp.rueckweg == 0.0:
		if not trupp.flugziel_verloren.is_empty() or start == ziel or not (front.gehalten(ziel) or front.aufklaerungsort(ziel, true)):
			return "Ungültiges Flugziel."
	else:
		var alt: String = trupp.flugziel_verloren
		# Am Thron sperrt die Front auch gleichzeitig gefallene, noch nicht verbuchte Linien.
		if not (front.mauern.has(alt) or (alt == SimWerte.GREIFENHORST and front.jemals_eigen(alt))) \
				or alt == start or (front.gehalten(alt) and welt.ende != "thron" and not _wiederhergestellt(front, alt)) \
				or trupp.weg.size() != int(start_verloren) or (start_verloren and ziel != SimWerte.BASIS) \
				or trupp.rueckweg <= 0.0 or trupp.rueckweg >= SimWerte.LAGEN[start].distance_to(SimWerte.LAGEN[alt]) \
				or fmod(trupp.rueckweg, trupp.tempo) != 0.0 or trupp.rueckweg / trupp.tempo > welt.tag - trupp.marsch_tage:
			return "Ungültiger Umkehrpunkt des Rückflugs."
	if trupp.resttage(welt.werte) <= 0:
		return "Der Flug ist bereits beendet."
	return ""


static func _wiederhergestellt(front: Front, ort: String) -> bool:
	for abschnitt in front.abschnitte:
		if abschnitt.ort == ort:
			return abschnitt.wiederhergestellt
	return false


## Leer, wenn Marschdauer und Route des Reisenden gelten. Ein Offizier darf von
## einem Halt aus auf der Rückzugslinie zur Basis weiterziehen (Front._zur_basis).
static func _pruefe_route(welt: Welt, trupp: Reisender, zur_basis: bool) -> String:
	if trupp.marsch_tage < 0 or trupp.marsch_tage > welt.tag:
		return "Ungültige Marschdauer."
	if trupp.rueckweg != 0.0 and not _rueckweg_moeglich(welt, trupp):
		return "Ungültige Strecke des Rückmarschs."
	var ueber_gehaltenen: bool = false
	var orte: Array[String] = [trupp.ort]
	orte.append_array(trupp.weg)
	# Index in orte, bis zu dem der Hinmarsch reicht. Danach folgt beim Offizier die Rückzugslinie zur Basis.
	var halt: int = _halt_vor_basis(orte) if zur_basis and trupp.rueckweg == 0.0 else orte.size() - 1
	var strecke_bis_halt: int = 0
	var von: String = trupp.ort
	var besucht: Array[String] = []
	var strecke: int = 0
	var vollstaendig_gehalten: bool = true
	for i in orte.size():
		var ort: String = orte[i]
		if not welt.werte.nachbarn.has(ort):
			return "Unbekannter Ort %s." % ort
		if SimWerte.SIEDLUNGEN.has(ort) and not welt.front.jemals_eigen(ort):
			return "Gesperrte Siedlung %s auf dem Marsch." % ort
		if not besucht.is_empty():
			if ort in besucht or not welt.werte.nachbarn[von].has(ort):
				return "Ungültiger Weg von %s nach %s." % [von, ort]
			if trupp.rueckweg > 0.0:
				ueber_gehaltenen = ueber_gehaltenen or welt.front.gehalten(von)
				if (welt.front.gehalten(von) and not zur_basis) or Front.rueckzugslinie(von) != ort:
					return "Ungültige Rückzugslinie %s für %s." % [ort, von]
			strecke += welt.werte.nachbarn[von][ort]
		if trupp.rueckweg > 0.0:
			if ort == trupp.zielort() and not welt.front.gehalten(ort):
				return "Gesperrtes Ziel des Rückmarschs %s." % ort
		elif not welt.front.gehalten(ort):
			vollstaendig_gehalten = false
			# Ein seit dem Aufbruch gefallener Ort darf nur hinter dem Trupp
			# liegen. Bei Weltende bleiben die Verteidiger am verlorenen Thron.
			var passiert: bool = trupp.marsch_tage > 0 and strecke <= trupp.marsch_tage * trupp.tempo
			var am_ende: bool = welt.ende == "thron" and trupp.weg.is_empty()
			var erlaubt: bool = passiert and welt.werte.siedlungen and SimWerte.SIEDLUNGEN.has(ort) and ort == trupp.ort
			for abschnitt in welt.front.abschnitte:
				var linien: Array = SimWerte.LINIEN[abschnitt.nummer]
				if (passiert and ort in linien) or (am_ende and abschnitt.gefallen and abschnitt.ort == ort):
					erlaubt = true
			if not erlaubt:
				return "Gesperrter Ort %s." % ort
		besucht.append(ort)
		if i == halt:
			strecke_bis_halt = strecke
			besucht.assign([ort])
		von = ort
	if ueber_gehaltenen and trupp.zielort() != SimWerte.BASIS:
		return "Der Rückmarsch über einen gehaltenen Ort endet nicht an der Basis."
	if not trupp.unterwegs():
		if trupp.marsch_tage != 0:
			return "Marschdauer ohne Weg."
	elif trupp.resttage(welt.werte) <= 0:
		return "Die Ankunft liegt nicht mehr in der Zukunft."
	elif vollstaendig_gehalten and trupp.rueckweg == 0.0 and halt > 0:
		var kuerzester: Array[String] = welt.front.weg(trupp.ort, orte[halt])
		if strecke_bis_halt != Reisender.reisezeit(welt.werte, trupp.ort, kuerzester, 1.0):
			return "Der Marsch enthält einen Umweg."
	return ""


## Index des Halts in orte, von dem aus der Rest der Route genau der Rückzugslinie
## zur Basis folgt, sonst der letzte Index.
static func _halt_vor_basis(orte: Array[String]) -> int:
	if orte[-1] == SimWerte.BASIS:
		for i in orte.size() - 1:
			var kette: Array[String] = []
			var ort: String = orte[i]
			while ort != SimWerte.BASIS and not ort.is_empty():
				ort = Front.rueckzugslinie(ort)
				kette.append(ort)
			if kette == orte.slice(i + 1):
				return i
	return orte.size() - 1


## Der Hinmarsch dauerte ganze Tage. Bis zum letzten gehaltenen Ort
## liegen ganze Wegtage, der Rest ist die Strecke vom Umkehrpunkt zurück.
static func _rueckweg_moeglich(welt: Welt, trupp: Reisender) -> bool:
	if welt.linien_gefallen() == 0 or trupp.rueckweg <= 0.0 or trupp.rueckweg >= SimWerte.MAX_WEGTAGE:
		return false
	for bis_halt in SimWerte.MAX_WEGTAGE:
		var tage: int = roundi((bis_halt + trupp.rueckweg) / trupp.tempo)
		if tage > 0 and tage <= welt.tag - trupp.marsch_tage and tage * trupp.tempo < SimWerte.MAX_WEGTAGE \
				and tage * trupp.tempo - bis_halt == trupp.rueckweg:
			return true
	return false


## Verarbeitet den offenen Einsatz als gemeldeten Tod ohne getragene Beute.
static func _verbuche_abbruch(welt: Welt, einsatz: Dictionary, geladen: Geladen, leser: _Leser) -> void:
	if einsatz.is_empty():
		return
	var option := Option.new(leser.wert(einsatz, "art", TYPE_STRING), leser.wert(einsatz, "ziel", TYPE_INT),
			leser.wert(einsatz, "tiefe", TYPE_INT))
	if not leser.fehler.is_empty():
		return
	if welt.werte.kern and option.art == "energie":
		geladen.einstieg = leser.wert(einsatz, "einstieg", TYPE_INT)
		leser.pruefe(geladen.einstieg >= 1 and geladen.einstieg <= welt.hoelle.stockwerk,
				"Ungültiger Einstieg in Stockwerk %d bei Stand %d." % [geladen.einstieg, welt.hoelle.stockwerk])
	else:
		leser.pruefe(not einsatz.has("einstieg"), "Unerwartetes Stockwerk des Einstiegs.")
	if not leser.fehler.is_empty():
		return
	var tode_vorher: int = welt.held.tode
	var fehler: String = welt.fuehre_aus(option, Welt.Ausgang.new("tod"))
	leser.pruefe(fehler.is_empty(), "Der Einsatz %s, in dem das Spiel endete, lässt sich nicht verbuchen: %s" % [option, fehler])
	if fehler.is_empty():
		geladen.abgebrochen = option
		geladen.abbruch_als_tod = welt.held.tode > tode_vorher


## Liest Teile und Felder und merkt sich den ersten Fehler. Danach liefert er
## nur noch leere Werte des verlangten Typs.
class _Leser:
	var fehler: String = ""

	func pruefe(bedingung: bool, meldung: String) -> void:
		if fehler.is_empty() and not bedingung:
			fehler = meldung

	func wert(daten: Dictionary, feld: String, typ: Variant.Type) -> Variant:
		pruefe(daten.has(feld) and typeof(daten[feld]) == typ, "Das Feld %s fehlt oder hat den falschen Typ." % feld)
		return daten[feld] if fehler.is_empty() else type_convert(null, typ)

	func teil(daten: Dictionary, feld: String) -> Dictionary:
		return wert(daten, feld, TYPE_DICTIONARY)

	## Übernimmt die Felder in das Objekt, wenn jedes da ist und den Typ des Objekts hat.
	func uebernimm(ziel: Object, daten: Dictionary, felder: Array[String], ort: String) -> void:
		for feld: String in felder:
			var alt: Variant = ziel.get(feld)
			var neu: Variant = daten.get(feld)
			var gleich: bool = daten.has(feld) and typeof(neu) == typeof(alt)
			if gleich and typeof(alt) == TYPE_ARRAY:
				gleich = (neu as Array).is_same_typed(alt as Array)
			elif gleich and typeof(alt) == TYPE_DICTIONARY:
				gleich = (neu as Dictionary).is_same_typed(alt as Dictionary)
			elif gleich and typeof(alt) == TYPE_FLOAT:
				gleich = is_finite(neu as float)
			pruefe(gleich, "Das Feld %s.%s fehlt oder hat den falschen Typ." % [ort, feld])
			if gleich and typeof(alt) == TYPE_DICTIONARY and not ziel is Hoelle:
				var schluessel: Array = (alt as Dictionary).keys()
				var tabelle: Dictionary = neu as Dictionary
				pruefe(tabelle.size() == schluessel.size() and tabelle.has_all(schluessel),
						"Das Feld %s.%s hat abweichende Schlüssel." % [ort, feld])
			if not fehler.is_empty():
				return
			ziel.set(feld, neu)
