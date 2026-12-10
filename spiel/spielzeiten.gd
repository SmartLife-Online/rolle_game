class_name Spielzeiten
extends RefCounted
## Misst mit einer monotonen Uhr. Im Spielstand stehen nur gemessene Dauern,
## kein Zeitpunkt, von dem aus beim nächsten Start weitergezählt würde.

enum Phase { INAKTIV, BASIS, EINSATZ }

const SPALTEN: String = "zeile,seed,ab_spieltag,art,tiefe,dauer_s,ausgang,einsaetze,verteidigungen,verteidigungen_erfolgreich,verteidigung_erfolgsquote,strategie_s,aktiv_s"

var kennung: int = roundi(Time.get_unix_time_from_system() * 1_000_000)
var ab_spieltag: int = 1
var _basis_us: int = 0
var _einsatz_us: int = 0
var _einsaetze: Array = []
var _phase: Phase = Phase.INAKTIV
var _seit: int = 0
var _pausiert: bool = false


func _messe() -> void:
	var jetzt: int = Time.get_ticks_usec()
	if not _pausiert:
		match _phase:
			Phase.BASIS:
				_basis_us += jetzt - _seit
			Phase.EINSATZ:
				_einsatz_us += jetzt - _seit
	_seit = jetzt


func wechsle(phase: Phase) -> void:
	_messe()
	_phase = phase


func pausiere(pausiert: bool) -> void:
	_messe()
	_pausiert = pausiert


func beende_einsatz(option: Option, ausgang: String) -> void:
	wechsle(Phase.INAKTIV)
	_einsaetze.append([option.art, option.tiefe, _einsatz_us, ausgang])
	_einsatz_us = 0


func stand() -> Dictionary:
	_messe()
	return {"kennung": kennung, "ab_spieltag": ab_spieltag, "basis_us": _basis_us,
			"einsatz_us": _einsatz_us, "einsaetze": _einsaetze}


## Prüft vor der Übernahme auch alle Werte, die später in Dateiname und CSV stehen.
func uebernimm(daten: Variant) -> bool:
	if not daten is Dictionary:
		return false
	var stand_daten: Dictionary = daten
	for feld: String in ["kennung", "ab_spieltag", "basis_us", "einsatz_us"]:
		if not stand_daten.get(feld) is int or stand_daten[feld] < 0:
			return false
	if stand_daten["kennung"] == 0 or stand_daten["ab_spieltag"] == 0 or not stand_daten.get("einsaetze") is Array:
		return false
	for eintrag: Variant in stand_daten["einsaetze"]:
		if not eintrag is Array:
			return false
		var zeile: Array = eintrag
		if zeile.size() != 4 or zeile[0] not in ["energie", "verteidigen"] or not zeile[1] is int \
				or not zeile[2] is int or zeile[2] < 0 or zeile[3] not in ["erfolg", "misserfolg", "tod", "rueckruf", "weltende", "abgelehnt"]:
			return false
	kennung = stand_daten["kennung"]
	ab_spieltag = stand_daten["ab_spieltag"]
	_basis_us = stand_daten["basis_us"]
	_einsatz_us = stand_daten["einsatz_us"]
	_einsaetze = stand_daten["einsaetze"]
	return true


## Eine Zeile je gespieltem Einsatz und eine Weltzeile, auch ohne Einsätze.
## Ohne Verteidigung bleibt die Quote leer. Sie liegt sonst zwischen 0 und 1.
func schreibe_csv(ordner_name: String, seed_wert: int) -> String:
	if not ordner_name.is_valid_filename() or ordner_name in [".", ".."]:
		return "Ungültiger Ordner für Spielzeiten unter user://: %s" % ordner_name
	var pfad: String = ProjectSettings.globalize_path("user://%s/welt_%d_%d.spielzeiten.csv" % [
			ordner_name, seed_wert, kennung])
	var zeilen: PackedStringArray = [SPALTEN]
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
		zeilen.append("einsatz,%d,%d,%s,%d,%.6f,%s,,,,,," % [
				seed_wert, ab_spieltag, einsatz[0], einsatz[1], dauer / 1e6, einsatz[3]])
	var quote: String = "%.6f" % (float(erfolge) / verteidigungen) if verteidigungen > 0 else ""
	zeilen.append("welt,%d,%d,,,,,%d,%d,%d,%s,%.6f,%.6f" % [
			seed_wert, ab_spieltag, _einsaetze.size(), verteidigungen, erfolge, quote, _basis_us / 1e6, aktiv_us / 1e6])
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
