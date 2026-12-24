class_name Spielzeiten
extends RefCounted
## Misst mit einer monotonen Uhr. Im Spielstand stehen nur gemessene Dauern,
## kein Zeitpunkt, von dem aus beim nächsten Start weitergezählt würde.
##
## Die Zeit in der Basis zählt zum Strategietag, den setze_tag() zuletzt genannt
## hat. Ein Tag mit neuem Sturm oder Durchbruch im Kampfbericht ist einer, an dem
## der Spieler erstmals darauf reagieren kann (Welt.bericht_mit_sturm_oder_durchbruch()).

enum Phase { INAKTIV, BASIS, EINSATZ }

const MESSWERTE: String = "stockwerk,abstiege,geraeumt,energie,erz,befreite,ritual_s,augenhoehe,raeumzeit_s,verstaerkungen_raum,aufmerksamkeit_ritual,verstaerkungen_ritual,gegner_max,funde_zurueck,waechter_kaempfe,waechter_siege,todesursache,aufmerksamkeit_tod,tod_im_ritual"
const SPALTEN: String = "zeile,seed,ab_spieltag,art,tiefe,dauer_s,ausgang,einsaetze,verteidigungen,verteidigungen_erfolgreich,verteidigung_erfolgsquote,strategie_s,aktiv_s,spieltag,tagesart," + MESSWERTE
## Tagesarten der Tageszeilen.
const GEWOEHNLICH: String = "gewoehnlich"
const STURM_ODER_DURCHBRUCH: String = "sturm_oder_durchbruch"

var kennung: int = roundi(Time.get_unix_time_from_system() * 1_000_000)
var ab_spieltag: int = 1
var _basis_us: int = 0
var _einsatz_us: int = 0
var _einsaetze: Array = []
## Je besuchtem Strategietag [Spieltag, Tagesart, Basiszeit in µs], in aufsteigender Folge.
var _tage: Array = []
var _phase: Phase = Phase.INAKTIV
var _seit: int = 0
var _pausiert: bool = false


func _messe() -> void:
	var jetzt: int = Time.get_ticks_usec()
	if not _pausiert:
		match _phase:
			Phase.BASIS:
				if _tage.is_empty():
					push_error("Basiszeit ohne Strategietag, setze_tag() fehlt. Sie zählt nicht.")
				else:
					_basis_us += jetzt - _seit
					(_tage[-1] as Array)[2] += jetzt - _seit
			Phase.EINSATZ:
				_einsatz_us += jetzt - _seit
	_seit = jetzt


func wechsle(phase: Phase) -> void:
	_messe()
	_phase = phase


## Ab jetzt zählt die Basiszeit für diesen Spieltag. Ein schon besuchter Tag
## behält seine Tagesart, etwa nach einem Neustart.
func setze_tag(spieltag: int, sturm_oder_durchbruch: bool) -> void:
	_messe()
	if _tage.is_empty() or (_tage[-1] as Array)[0] != spieltag:
		_tage.append([spieltag, STURM_ODER_DURCHBRUCH if sturm_oder_durchbruch else GEWOEHNLICH, 0])


func pausiere(pausiert: bool) -> void:
	_messe()
	_pausiert = pausiert


func beende_einsatz(option: Option, ausgang: String, spieltag: int, werte: Dictionary) -> void:
	wechsle(Phase.INAKTIV)
	_einsaetze.append([option.art, option.tiefe, _einsatz_us, ausgang, spieltag, werte])
	_einsatz_us = 0


func hat_einsaetze() -> bool:
	return not _einsaetze.is_empty()


func stand() -> Dictionary:
	_messe()
	return {"kennung": kennung, "ab_spieltag": ab_spieltag, "basis_us": _basis_us,
			"einsatz_us": _einsatz_us, "einsaetze": _einsaetze, "tage": _tage}


## Prüft vor der Übernahme auch alle Werte, die später in Dateiname und CSV stehen.
func uebernimm(daten: Variant, welt: Welt) -> bool:
	if not daten is Dictionary:
		return false
	var stand_daten: Dictionary = daten
	for feld: String in ["kennung", "ab_spieltag", "basis_us", "einsatz_us"]:
		if not stand_daten.get(feld) is int or stand_daten[feld] < 0:
			return false
	if stand_daten["kennung"] == 0 or stand_daten["ab_spieltag"] == 0 or not stand_daten.get("einsaetze") is Array:
		return false
	var letzter_tag: int = stand_daten["ab_spieltag"]
	if letzter_tag > welt.tag + 1:
		return false
	for eintrag: Variant in stand_daten["einsaetze"]:
		if not eintrag is Array or not _einsatz_gueltig(eintrag, letzter_tag, welt):
			return false
		# Nur nach einem abgelehnten Ausgang bleibt der Einsatz des Tages frei.
		letzter_tag = eintrag[4] + (0 if eintrag[3] == "abgelehnt" else 1)
	if not stand_daten.get("tage") is Array:
		return false
	var summe: int = 0
	var bisher: int = stand_daten["ab_spieltag"] - 1
	for eintrag: Variant in stand_daten["tage"]:
		if not eintrag is Array:
			return false
		var tag: Array = eintrag
		if tag.size() != 3 or not tag[0] is int or tag[0] <= bisher or tag[0] > welt.tag + 1 or tag[1] not in [GEWOEHNLICH, STURM_ODER_DURCHBRUCH] \
				or not tag[2] is int or tag[2] < 0:
			return false
		bisher = tag[0]
		summe += tag[2]
	if summe != stand_daten["basis_us"]:
		return false
	kennung = stand_daten["kennung"]
	ab_spieltag = stand_daten["ab_spieltag"]
	_basis_us = stand_daten["basis_us"]
	_einsatz_us = stand_daten["einsatz_us"]
	_einsaetze = stand_daten["einsaetze"]
	_tage = stand_daten["tage"]
	return true


## [Art, Tiefe, Dauer in µs, Ausgang, Spieltag, Messwerte]. Nur im jeweiligen
## Einsatz mögliche Felder dürfen in die CSV. Auch leere und echte Nullwerte
## bleiben damit über einen Neustart unterscheidbar.
static func _einsatz_gueltig(zeile: Array, ab_tag: int, welt: Welt) -> bool:
	if zeile.size() != 6 or zeile[0] not in ["energie", "verteidigen"] or not zeile[1] is int \
			or not zeile[2] is int or zeile[2] < 0 or zeile[3] not in ["erfolg", "misserfolg", "tod", "weltende", "abgelehnt"] \
			or not zeile[4] is int or zeile[4] < ab_tag or zeile[4] > welt.tag + 1 or not zeile[5] is Dictionary:
		return false
	var hoelle: bool = zeile[0] == "energie"
	if zeile[1] != (Welt.OHNE_BOT_TIEFE if hoelle else 0):
		return false
	var daten: Dictionary = zeile[5]
	var felder: Array[String] = ["augenhoehe"]
	if hoelle:
		felder.append("stockwerk")
	if daten.has("todesursache") and not daten["todesursache"] is String:
		return false
	var abbruch: bool = daten.get("todesursache", "") == "abbruch"
	if abbruch:
		if zeile[3] != "tod":
			return false
	else:
		felder.append_array(["energie", "gegner_max"])
		if hoelle:
			felder.append_array(["abstiege", "geraeumt", "erz", "befreite", "verstaerkungen_raum",
					"waechter_kaempfe", "waechter_siege"])
			if not daten.get("geraeumt") is int or not daten.get("abstiege") is int:
				return false
			if daten["abstiege"] > 0:
				felder.append("funde_zurueck")
			if daten["geraeumt"] > 0:
				felder.append("raeumzeit_s")
			if daten.has("ritual_s") or zeile[3] == "erfolg":
				felder.append_array(["ritual_s", "aufmerksamkeit_ritual", "verstaerkungen_ritual"])
			if zeile[3] == "tod" or (zeile[3] == "abgelehnt" and daten.has("aufmerksamkeit_tod")):
				felder.append_array(["aufmerksamkeit_tod", "tod_im_ritual"])
				if not daten.get("tod_im_ritual") is int or daten["tod_im_ritual"] != int(daten.has("ritual_s")):
					return false
	if daten.has("todesursache") or zeile[3] == "tod":
		if zeile[3] not in ["tod", "abgelehnt", "weltende"]:
			return false
		felder.append("todesursache")
	if daten.size() != felder.size():
		return false
	for feld: String in felder:
		var wert: Variant = daten.get(feld)
		match feld:
			"todesursache":
				if not wert is String or not abbruch and not Gegner.Art.has((wert as String).to_upper()):
					return false
			"energie", "erz", "ritual_s", "augenhoehe", "raeumzeit_s":
				if not wert is float or not is_finite(wert) or wert < 0.0:
					return false
			_:
				if not wert is int or wert < 0:
					return false
	if hoelle:
		if daten["stockwerk"] < 1 or daten["stockwerk"] > welt.hoelle.stockwerk - daten.get("abstiege", 0):
			return false
		if not abbruch and (daten["waechter_siege"] > daten["waechter_kaempfe"] or daten["waechter_siege"] > daten["geraeumt"]
				or daten["waechter_kaempfe"] > daten["abstiege"] + 1
				or (daten.has("aufmerksamkeit_ritual") and daten.has("aufmerksamkeit_tod")
				and daten["aufmerksamkeit_tod"] < daten["aufmerksamkeit_ritual"])):
			return false
	return true


## Eine Zeile je gespieltem Einsatz, eine je besuchtem Strategietag mit seiner
## Basiszeit und eine Weltzeile, auch ohne Einsätze. Ohne Verteidigung bleibt die
## Quote leer. Sie liegt sonst zwischen 0 und 1.
func schreibe_csv(ordner_name: String, seed_wert: int) -> String:
	if not ordner_name.is_valid_filename() or ordner_name in [".", ".."]:
		return "Ungültiger Ordner für Spielzeiten unter user://: %s" % ordner_name
	var pfad: String = ProjectSettings.globalize_path("user://%s/welt_%d_%d.spielzeiten.csv" % [
			ordner_name, seed_wert, kennung])
	var zeilen: PackedStringArray = [SPALTEN]
	var leer: String = ",".repeat(MESSWERTE.get_slice_count(","))
	var aktiv_us: int = _basis_us
	var verteidigungen: int = 0
	var erfolge: int = 0
	for einsatz: Array in _einsaetze:
		var dauer: int = einsatz[2]
		aktiv_us += dauer
		if einsatz[0] == "verteidigen":
			verteidigungen += 1
			if einsatz[3] == "erfolg":
				erfolge += 1
		var daten: Dictionary = einsatz[5]
		var felder: PackedStringArray = []
		for feld: String in MESSWERTE.split(","):
			var wert: Variant = daten.get(feld, "")
			felder.append("%.6f" % wert if wert is float else str(wert))
		zeilen.append("einsatz,%d,%d,%s,%d,%.6f,%s,,,,,,,%d,,%s" % [
				seed_wert, ab_spieltag, einsatz[0], einsatz[1], dauer / 1e6, einsatz[3], einsatz[4], ",".join(felder)])
	for tag: Array in _tage:
		zeilen.append("tag,%d,%d,,,,,,,,,%.6f,,%d,%s" % [seed_wert, ab_spieltag, tag[2] / 1e6, tag[0], tag[1]] + leer)
	var quote: String = "%.6f" % (float(erfolge) / verteidigungen) if verteidigungen > 0 else ""
	zeilen.append("welt,%d,%d,,,,,%d,%d,%d,%s,%.6f,%.6f,," % [
			seed_wert, ab_spieltag, _einsaetze.size(), verteidigungen, erfolge, quote, _basis_us / 1e6, aktiv_us / 1e6] + leer)
	var bytes: PackedByteArray = ("\n".join(zeilen) + "\n").to_utf8_buffer()
	if FileAccess.file_exists(pfad) and FileAccess.get_file_as_bytes(pfad) == bytes:
		return ""
	var fehler: Error = DirAccess.make_dir_recursive_absolute(pfad.get_base_dir())
	if fehler == OK:
		var neu: String = pfad + ".neu"
		var datei := FileAccess.open(neu, FileAccess.WRITE)
		if datei == null:
			fehler = FileAccess.get_open_error()
		else:
			var geschrieben: bool = datei.store_buffer(bytes)
			datei.close()
			if geschrieben and FileAccess.get_file_as_bytes(neu) == bytes:
				fehler = DirAccess.rename_absolute(neu, pfad)
			else:
				fehler = ERR_FILE_CANT_WRITE
	return "" if fehler == OK else "Spielzeiten nicht geschrieben: %s (%s)" % [pfad, error_string(fehler)]
