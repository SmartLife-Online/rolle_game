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
## die Welt vor dem Einsatz. Beim Laden wird der Einsatz als Tod ohne getragene
## Beute gemeldet. Die Welt verarbeitet ihn nach ihren Regeln (Konzept 7).

const VERSION: int = 15
const KENNUNG: String = "HELLBOUND-SPIELSTAND"
## Der Spielstand des Spiels, außerhalb des Repos.
const PFAD: String = "user://welt.spielstand"

## Was je Objekt in den Spielstand kommt, Feld für Feld mit seinem Typ.
const FELDER_WELT: Array[String] = ["seed_wert", "stufe", "tag", "erz", "erz_ertrag", "erz_bau",
		"erz_reparatur", "erz_reiter",
		"versorgung", "produktion_art", "produktion_sammelpunkt", "produktion_herkunft", "abbrueche", "rueckhalt", "gerettete", "verlorene", "gefangene",
		"verschleppte", "verschleppte_heute", "befreite", "ende", "ursache", "ursachen", "statistik", "verlauf_linien", "_produktion", "_produktion_folge",
		"_lagebilder", "_linien_gefallen", "bericht"]
const FELDER_FRONT: Array[String] = ["durchbrueche", "stuerme"]
const FELDER_MAUER: Array[String] = ["stufe", "zustand", "bautage", "reparatur", "haltung"]
const FELDER_TRUPP: Array[String] = ["ort", "staerke", "art", "tempo", "weg", "marsch_tage", "rueckweg"]
const FELDER_OFFIZIER: Array[String] = ["nummer", "in_ketten", "ort", "weg", "marsch_tage", "rueckweg"]
const FELDER_ABSCHNITT: Array[String] = ["nummer", "linie", "zustand", "wiederhergestellt", "truppen_kirche", "befestigung",
		"mischung", "aufmarsch", "sturm_tage", "sturm_druck", "portale", "bevoelkerung", "gefallen", "held_heute",
		"durchbruch_tage", "sturm_messung", "vorbereitet", "abzug_in", "ursachen"]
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
	"Welt.spieler": "Gesichert werden Strategie und Frontvariante, leer ohne Bot.",
	"Welt._einsatz_abgebrochen": "Gilt nur während Welt.fuehre_aus().",
	"Welt._verschleppt_je_ort": "Gilt nur während Welt.tag_vergeht(), danach steht es im Bericht.",
	"Front.abschnitte": "Eigener Teil des Spielstands.",
	"Front.mauern": "Je Ort ein eigener Teil des Spielstands.",
	"Front.Mauer.berechtigt": "Indizes in der gesicherten Truppliste.",
	"Front.Mauer.besatzung": "Indizes in der gesicherten Truppliste.",
	"Front.trupps": "Eigener Teil des Spielstands.",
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
	## Der Held starb beim Verbuchen des abgebrochenen Einsatzes.
	var abbruch_als_tod: bool = false


## Sichert die Welt. Läuft ein Einsatz, ist die Welt noch die vor dem Einsatz,
## und `einsatz` nennt ihn. Liefert einen leeren Text oder den Fehler mit Pfad.
## Optionale Messdaten in `spielzeiten` werden ungeprüft mitgesichert.
## Bei `einsatz_laeuft_bereits` bleibt der Einsatz in der Nebendatei erhalten,
## wenn die Übernahme als Hauptstand scheitert.
static func speichere(welt: Welt, pfad: String, einsatz: Option = null, spielzeiten: Dictionary = {},
		einsatz_laeuft_bereits: bool = false) -> String:
	if welt == null:
		return "Spielstand %s: Es fehlt die Welt." % _zeige(pfad)
	if welt.held.im_einsatz:
		return "Spielstand %s: Die Welt rechnet gerade einen Einsatz, gesichert wird nur zwischen Handlungen." % _zeige(pfad)
	var neu: String = pfad + ".neu"
	if not FileAccess.file_exists(pfad) and FileAccess.file_exists(neu):
		var uebernahme: String = uebernehme_nebendatei(pfad)
		if not uebernahme.is_empty():
			return uebernahme
	var fehler: String = _schreibe_nebendatei(welt, neu, einsatz, spielzeiten)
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


static func _schreibe_nebendatei(welt: Welt, neu: String, einsatz: Option, spielzeiten: Dictionary) -> String:
	var daten: Dictionary = _daten(welt, einsatz)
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
	var mauern: Dictionary = {}
	for ort in welt.front.mauern:
		var mauer: Front.Mauer = welt.front.mauern[ort]
		var teil: Dictionary = _felder(mauer, FELDER_MAUER)
		var besatzung: Array[int] = []
		for trupp in mauer.besatzung:
			besatzung.append(welt.front.trupps.find(trupp))
		teil["besatzung"] = besatzung
		var berechtigt: Array[int] = []
		for trupp in mauer.berechtigt:
			berechtigt.append(welt.front.trupps.find(trupp))
		teil["berechtigt"] = berechtigt
		mauern[ort] = teil
	front["mauern"] = mauern
	var teil_welt: Dictionary = _felder(welt, FELDER_WELT)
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
	if not leser.fehler.is_empty():
		return null
	var welt := Welt.new(werte, seed_wert, profil, strategie, stufe, frontvariante)
	welt.fuerst = Fuerst.new(welt.rng, werte, fuerst)
	welt.kirche = Kirche.new(welt.rng, werte, kirche)
	leser.uebernimm(welt, teil_welt, FELDER_WELT, "welt")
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
		leser.pruefe(not abschnitt.wiederhergestellt or (welt.front.letzte_linie(abschnitt) and abschnitt.bevoelkerung == 0.0),
				"Ungültige wiederhergestellte Linie in Abschnitt %d." % i)
		var mangel: String = Front.pruefe_mischung(abschnitt.mischung)
		leser.pruefe(mangel.is_empty(), "Abschnitt %d: %s" % [i, mangel])
	if leser.fehler.is_empty():
		_lade_trupps(welt, teil_front, leser)
	if leser.fehler.is_empty():
		_lade_mauern(welt, teil_front, leser)
	if leser.fehler.is_empty():
		_lade_offiziere(welt, teil_front, leser)
	if leser.fehler.is_empty():
		var mangel: String = _pruefe_produktion(welt)
		leser.pruefe(mangel.is_empty(), mangel)
	if leser.fehler.is_empty():
		var mangel: String = _pruefe_bericht(welt)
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
	var lagebilder: bool = not welt._lagebilder.is_empty()
	for bild in welt._lagebilder:
		lagebilder = lagebilder and bild.size() == werte.abschnitte * Welt.LAGEBILD_WERTE
	leser.pruefe(lagebilder, "Die Lagebilder passen nicht zu den Abschnitten.")
	if leser.fehler.is_empty():
		_pruefe_lagebilder(welt._lagebilder, leser)
	# Der Seed setzt den Zufall zurück, erst danach gilt sein gesicherter Stand.
	welt.rng.seed = seed_wert
	welt.rng.state = zufall
	return welt


## Jeder Wert eines Lagebilds ist endlich. Verteidigung und Stärken der Rollen sind
## nicht negativ. Der Zustand darf es sein: Fällt der Thron, sinkt er unter 0.
static func _pruefe_lagebilder(lagebilder: Array[PackedFloat32Array], leser: _Leser) -> void:
	for tag in lagebilder.size():
		var bild: PackedFloat32Array = lagebilder[tag]
		for i in bild.size():
			var stelle: int = i % Welt.LAGEBILD_WERTE
			var zustand: bool = stelle == 1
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


static func _lade_mauern(welt: Welt, daten: Dictionary, leser: _Leser) -> void:
	var mauern: Dictionary = leser.teil(daten, "mauern")
	var front: Front = welt.front
	leser.pruefe(mauern.size() == front.mauern.size() and mauern.has_all(front.mauern.keys()),
			"Die Mauerorte passen nicht zur Karte.")
	for ort in front.mauern:
		var teil: Dictionary = leser.teil(mauern, ort)
		var mauer: Front.Mauer = front.mauern[ort]
		leser.uebernimm(mauer, teil, FELDER_MAUER, ort)
		leser.pruefe(mauer.haltung == SimWerte.FELD or (mauer.haltung == SimWerte.RESERVE
				and welt.werte.haltung and front.gehalten(ort)), "Ungültige Haltung in %s." % ort)
		var plaetze: Array = leser.wert(teil, "besatzung", TYPE_ARRAY)
		var maximum: int = welt.werte.mauer_kosten.size()
		leser.pruefe(mauer.stufe >= 0 and mauer.stufe <= maximum, "Ungültige Mauerstufe in %s." % ort)
		leser.pruefe(mauer.zustand >= 0.0 and mauer.zustand <= 100.0 and (mauer.stufe == 0) == (mauer.zustand == 0.0),
				"Ungültiger Mauerzustand in %s." % ort)
		leser.pruefe(mauer.bautage >= 0 and mauer.bautage <= SimWerte.MAUER_TAGE
				and (mauer.bautage == 0 or mauer.stufe < maximum), "Ungültiger Bau in %s." % ort)
		leser.pruefe((welt.werte.befestigungen and front.gehalten(ort)) or (mauer.stufe == 0 and mauer.bautage == 0),
				"Keine Mauer in %s möglich." % ort)
		if not leser.fehler.is_empty():
			return
		if plaetze.size() > mauer.plaetze():
			leser.pruefe(false, "Zu viele Mauerplätze in %s." % ort)
			return
		for index: Variant in plaetze:
			if typeof(index) != TYPE_INT or index < 0 or index >= front.trupps.size():
				leser.pruefe(false, "Unbekannter Trupp auf der Mauer in %s." % ort)
				return
			var trupp: Trupp = front.trupps[index]
			if not trupp.steht_in(ort) or not trupp.art in SimWerte.MAUER_ARTEN or trupp in mauer.besatzung:
				leser.pruefe(false, "Ungültige oder doppelte Besatzung in %s." % ort)
				return
			mauer.besatzung.append(trupp)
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
				if not trupp.steht_in(ort) or not front.in_reserve(trupp) or trupp in mauer.berechtigt:
					leser.pruefe(false, "Ungültige oder doppelte Reserve in %s." % ort)
					return
				mauer.berechtigt.append(trupp)
		if mauer.besatzung.size() < mauer.plaetze():
			for trupp in front.trupps:
				if trupp.steht_in(ort) and trupp.art in SimWerte.MAUER_ARTEN and not trupp in mauer.besatzung:
					leser.pruefe(false, "Unvollständige Besatzung in %s." % ort)
					return


## Leer, wenn die Wahl der Produktion und jede laufende Produktion gelten.
static func _pruefe_produktion(welt: Welt) -> String:
	if not welt.produktion_art.is_empty() and not SimWerte.ARTEN.has(welt.produktion_art):
		return "Die Produktion nennt die unbekannte Art %s." % welt.produktion_art
	if not welt.produktion_herkunft.is_empty() and (welt.produktion_art.is_empty() \
			or not welt.liefert(welt.produktion_herkunft, welt.produktion_art)):
		return "Ungültige Herkunft der gewählten Produktion."
	var gesehen: Array[String] = []
	for ort in welt.abbrueche:
		if not welt.werte.siedlungen or not SimWerte.SIEDLUNGEN.has(ort) or welt.front.gehalten(ort) or ort in gesehen:
			return "Ungültiger Produktionsabbruch in %s." % ort
		gesehen.append(ort)
	if not _ist_sammelpunkt(welt, welt.produktion_sammelpunkt):
		return "Die Produktion nennt den unbekannten Sammelpunkt %s." % welt.produktion_sammelpunkt
	if welt._produktion_folge < 0 or welt._produktion_folge >= SimWerte.ARTEN.size():
		return "Die Produktion reihum steht an der ungültigen Stelle %d." % welt._produktion_folge
	for i in welt._produktion.size():
		var auftrag: Dictionary = welt._produktion[i]
		if auftrag.size() != 4 or typeof(auftrag.get("herkunft")) != TYPE_STRING or typeof(auftrag.get("art")) != TYPE_STRING \
				or typeof(auftrag.get("sammelpunkt")) != TYPE_STRING or typeof(auftrag.get("tage")) != TYPE_INT:
			return "Der laufenden Produktion %d fehlt Art, Herkunft, Sammelpunkt oder Resttage." % i
		if not SimWerte.ARTEN.has(auftrag["art"]):
			return "Die laufende Produktion %d nennt die unbekannte Art %s." % [i, auftrag["art"]]
		if not welt.liefert(auftrag["herkunft"], auftrag["art"]) or not welt.front.gehalten(auftrag["herkunft"]):
			return "Die laufende Produktion %d hat eine ungültige Herkunft." % i
		if not _ist_sammelpunkt(welt, auftrag["sammelpunkt"]):
			return "Die laufende Produktion %d nennt den unbekannten Sammelpunkt %s." % [i, auftrag["sammelpunkt"]]
		if auftrag["tage"] < 1 or auftrag["tage"] > welt.werte.produktion_tage:
			return "Die laufende Produktion %d hat %d Resttage, möglich sind 1 bis %d." % [
					i, auftrag["tage"], welt.werte.produktion_tage]
	return ""


## Leer, wenn jedes Ereignis des Kampfberichts gilt: passende Linie oder verlorene Siedlung, ein
## vergangener Tag in aufsteigender Folge, eine endliche Zahl und eigene Arten nur bei Kontern.
static func _pruefe_bericht(welt: Welt) -> String:
	var bisher: int = 1
	for i in welt.bericht.size():
		var ereignis: Dictionary = welt.bericht[i]
		var typen: Dictionary[String, Variant.Type] = {"tag": TYPE_INT, "art": TYPE_STRING, "ort": TYPE_STRING,
				"wert": TYPE_FLOAT, "vorteil": TYPE_PACKED_STRING_ARRAY, "nachteil": TYPE_PACKED_STRING_ARRAY}
		var vollstaendig: bool = ereignis.size() == typen.size()
		for feld in typen:
			vollstaendig = vollstaendig and typeof(ereignis.get(feld)) == typen[feld]
		if not vollstaendig:
			return "Dem Ereignis %d des Kampfberichts fehlt ein Feld, oder eines hat den falschen Typ." % (i + 1)
		var tag: int = ereignis["tag"]
		if tag < bisher or tag > welt.tag:
			return "Das Ereignis %d des Kampfberichts nennt den ungültigen Tag %d." % [i + 1, tag]
		bisher = tag
		if ereignis["art"] not in SimWerte.BERICHT_ARTEN:
			return "Das Ereignis %d des Kampfberichts hat die unbekannte Art %s." % [i + 1, ereignis["art"]]
		var linie: bool = false
		for linien: Array in SimWerte.LINIEN:
			linie = linie or ereignis["ort"] in linien
		if ereignis["art"] == "siedlung":
			var ort: String = ereignis["ort"]
			if not welt.werte.siedlungen or not SimWerte.SIEDLUNGEN.has(ort) or welt.front.gehalten(ort):
				return "Das Ereignis %d des Kampfberichts nennt keine verlorene Siedlung: %s." % [i + 1, ort]
		elif not linie:
			return "Das Ereignis %d des Kampfberichts nennt den unbekannten Ort %s." % [i + 1, ereignis["ort"]]
		if not is_finite(ereignis["wert"]):
			return "Das Ereignis %d des Kampfberichts hat keinen endlichen Wert." % (i + 1)
		if ereignis["art"] == "verschleppt" and not ereignis["wert"] > 0.0:
			return "Das Ereignis %d des Kampfberichts nennt keine Verschleppten." % (i + 1)
		var nummer: float = ereignis["wert"]
		if ereignis["art"] == "offizier" and (nummer != floorf(nummer) or nummer < 1.0 or nummer > welt.front.offiziere.size()):
			return "Das Ereignis %d des Kampfberichts nennt keinen bekannten Offizier." % (i + 1)
		var arten: PackedStringArray = ereignis["vorteil"] + ereignis["nachteil"]
		if ereignis["art"] != "konter" and not arten.is_empty():
			return "Das Ereignis %d des Kampfberichts nennt Arten, obwohl es kein Konter ist." % (i + 1)
		for art in arten:
			if not SimWerte.ARTEN.has(art):
				return "Das Ereignis %d des Kampfberichts nennt die unbekannte Art %s." % [i + 1, art]
	return ""


## Auch ein inzwischen verlorener Sammelpunkt bleibt gültig.
static func _ist_sammelpunkt(welt: Welt, ort: String) -> bool:
	if welt.werte.siedlungen and SimWerte.SIEDLUNGEN.has(ort):
		return true
	if ort.is_empty() or ort == SimWerte.BASIS:
		return true
	for linien: Array in SimWerte.LINIEN:
		if ort in linien:
			return true
	return false


static func _pruefe_trupp(welt: Welt, trupp: Trupp) -> String:
	if not SimWerte.ARTEN.has(trupp.art):
		return "Unbekannte Art %s." % trupp.art
	if not trupp.gueltige_werte():
		return "Stärke oder Tempo ist ungültig."
	return _pruefe_route(welt, trupp, false)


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
			if gleich and typeof(alt) == TYPE_DICTIONARY:
				var schluessel: Array = (alt as Dictionary).keys()
				var tabelle: Dictionary = neu as Dictionary
				pruefe(tabelle.size() == schluessel.size() and tabelle.has_all(schluessel),
						"Das Feld %s.%s hat abweichende Schlüssel." % [ort, feld])
			if not fehler.is_empty():
				return
			ziel.set(feld, neu)
