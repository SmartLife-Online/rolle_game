extends SceneTree
## Lauf des Zahlenmodells: startet viele Welten im Kopfmodus, schreibt je Welt
## eine CSV-Zeile und fasst je Kombination aus Profil, Strategie und
## Account-Stufe zusammen. Danach prüft er die Zielwerte aus dem Umsetzungsplan.
##
##   godot --headless --path . --script res://sim/lauf.gd -- --welten 1000 --seed 1
##
## Schalter, alle optional:
##   --welten N         Welten je Kombination (Standard 1000)
##   --seed S           Welt i jeder Kombination bekommt den Seed S + i. Alle
##                      Kombinationen spielen so dieselben Welten.
##   --profile a,b      schwach, mittel, stark (Standard: alle)
##   --strategien a,b   verteidigen, hoelle, gemischt (Standard: alle)
##   --front a,b        wie_heute, faul, kontert (Standard: wie_heute)
##   --stufen 0,4,8     Account-Stufen (Standard: 0,4,8)
##   --ohne a,b         schaltet ab: kurze_front, fluechtlinge, rivalen, versorgung, befreite, ausruestung, reisezeit, konter, sicht, befestigungen, haltung, siedlungen, gefangene, geister, gesinnung, belagerung, magie, flieger, legenden
##   Referenz T93: --ohne legenden (auch bei allen älteren Referenzen abschalten)
##   Referenz T92: --ohne flieger (auch bei allen älteren Referenzen abschalten)
##   Referenz T91: --ohne magie (auch bei allen älteren Referenzen abschalten)
##   Referenz T90: --ohne belagerung (auch bei allen älteren Referenzen abschalten)
##   Referenz T71: --ohne gesinnung (auch bei allen älteren Referenzen abschalten)
##   Jede Referenz vor T71 braucht zusätzlich die alten Startwerte:
##     --setze "grunddruck=85,portal_druck=25,fuerst_budget_fest=0.5,taten_fuer_sieg=11,kraft_tod=0.020629638664440675,reserve_je_punkt=12,reserve_untergrenze=4"
##   Referenz T60: --ohne geister
##   Referenz T57: --ohne "haltung,siedlungen,gefangene,geister" --setze "konter_stark=1.5,konter_schwach=0.67"
##   T60 und T57 stellen nur Regeln und Werte her. Wegen späterer Korrekturen am Bot sind sie nicht bytegleich.
##   Referenz nach T54: --ohne "befestigungen,konter,sicht,siedlungen,gefangene,geister" --setze "reiter_tempo=1,reiter_erz=0"
##   Referenz vor T54:  dazu reisezeit abschalten und bot_verlegt=false setzen
##   --setze a=1,b=2    ändert Zahlen aus sim_werte.gd für diesen Lauf, Listen als beute=0/8/32/70
##   --setze kern=true  rechnet mit den Regeln des Kerns, nur zusammen mit --strategien untaetig
##                      Die Front stellen dort kern_haltetage, kern_durchbruch_chance und kern_fuerst_budget_je_tag ein.
##   Die Strategie "untaetig" (nur per --strategien) zeigt die Front ohne Helden.
##   --csv pfad         Ausgabe je Welt (Standard: sim/ergebnisse/lauf.csv)
##   --vergleich        schaltet jede Regel einzeln ab und zeigt die Wirkung beim mittleren Profil auf Stufe 0

const SPALTEN: Array[String] = [
	"seed", "profil", "strategie", "front", "stufe", "tage", "ende", "ursache", "tode", "einsaetze",
	"verteidigen", "energie", "nachschub", "portal", "fuerst", "warten",
	"linien_gefallen", "linien_halbzeit", "portale_geoeffnet", "portale_geschlossen",
	"endkaempfe", "bitten", "abzuege", "gerettete", "verlorene", "sieg", "taten", "kraft",
	"tage_regeneration", "tage_warten", "tiefe_1", "tiefe_2", "tiefe_3", "durchbrueche", "durchbrueche_geschlossen",
	"persoenlichkeit_fuerst", "persoenlichkeit_kirche", "befreite", "gegenstaende", "ausruestung",
	"erz_ertrag", "erz_bau", "erz_reparatur", "erz_reiter", "erz_rest",
	"stuerme", "sturm_verlust", "sturm_fall", "sturm_geschlossen",
	"vorbereitet_stuerme", "vorbereitet_sturm_verlust", "vorbereitet_sturm_fall", "vorbereitet_sturm_geschlossen",
	"gefangene", "verschleppte", "befreite_staerke", "portal_tage", "offiziere",
	"gewinntag_kirchendorf", "rueckhalt_kirchendorf", "gewinntag_kloster", "rueckhalt_kloster",
	"gewinntag_magierschule", "rueckhalt_magierschule", "gewinntag_greifenhorst", "rueckhalt_greifenhorst",
	"versorgung_kirchendorf", "beschuss", "erz_werkstatt", "katapulte_fertig", "erz_katapulte",
	"magier_fertig", "erz_magier", "priester_fertig", "erz_priester", "geheilt", "beschworen", "unterbunden",
	"greifenreiter_fertig", "erz_greifenreiter", "vorwarnungen", "vorlauf_tage", "flugschaden", "legendenfunde", "schutzeinsaetze",
]
const ABSCHALTBAR: Array[String] = ["kurze_front", "fluechtlinge", "rivalen", "versorgung", "befreite", "ausruestung", "reisezeit",
		"konter", "sicht", "befestigungen", "haltung", "siedlungen", "gefangene", "geister", "gesinnung", "belagerung", "magie", "flieger", "legenden"]
## Die Aufholquote wird erst bewertet, wenn beim mittleren Profil (gemischt,
## Stufe 0) mindestens so viele Welten zur Halbzeit zurückliegen. Der volle Lauf
## hat rund 500, der Kurzlauf aus AGENTS.md rund 40. Darunter schwankt die Quote
## zu stark für ein ✓ oder ✗.
const AUFHOLQUOTE_AB_ZURUECK: int = 100


class Auswertung:
	var profil: String
	var strategie: String
	var frontvariante: String
	var stufe: int
	var zeilen: Array[Dictionary] = []
	var verlaeufe: Array[PackedInt32Array] = []
	var mittel_tage: float = 0.0
	var median_tage: float = 0.0
	var mittel_tode: float = 0.0
	var mittel_heldenstufe: float = 0.0
	## Gefundene Gegenstände und Bonuspunkte der angelegten Ausrüstung am Ende der Welt.
	var mittel_gegenstaende: float = 0.0
	var mittel_ausruestung: float = 0.0
	var mittel_einsaetze: float = 0.0
	var einsaetze_min: int = 0
	var einsaetze_max: int = 0
	var anteile: Dictionary[String, float] = {}
	var mittel_linien: float = 0.0
	var mittel_portale_zu: float = 0.0
	var mittel_gerettete: float = 0.0
	## Gefangene am Ende, Verschleppte und Befreite je Welt, Befreite auch als Stärke
	## der Trupps aus ihrer Versorgung. Ohne das Gefangenenmodell alles in Stärke.
	var mittel_gefangene: float = 0.0
	var mittel_verschleppte: float = 0.0
	var mittel_befreite: float = 0.0
	var mittel_befreite_staerke: float = 0.0
	var mittel_portale_auf: float = 0.0
	## Funde eines Offiziers je Welt, auch die erneute Befreiung desselben.
	var mittel_offiziere: float = 0.0
	## Mittlere Zahl gleichzeitig offener Portale je Spieltag.
	var portale_offen: float = 0.0
	var siegquote: float = 0.0
	var tage_regeneration: float = 0.0
	var tage_warten: float = 0.0
	## Anteile der Höllentiefen 1 bis 3 an den Einsätzen in der Hölle.
	var tiefen: Array[float] = []
	var stuerme: Dictionary[String, float] = {}
	var zurueck: int = 0
	var aufgeholt: int = 0

	func aufholquote() -> float:
		return float(aufgeholt) / zurueck if zurueck > 0 else -1.0


func _initialize() -> void:
	var einstellungen: Variant = _lies_argumente(OS.get_cmdline_user_args())
	if einstellungen == null:
		quit(2)
		return
	var start: int = Time.get_ticks_msec()
	var ok: bool = true
	if einstellungen["vergleich"]:
		_vergleiche(einstellungen)
	else:
		ok = _laufe(einstellungen)
	print("Dauer: %.1f s" % ((Time.get_ticks_msec() - start) / 1000.0))
	quit(0 if ok else 1)


## Liefert false, wenn die CSV nicht geschrieben werden konnte.
func _laufe(einstellungen: Dictionary) -> bool:
	var werte: SimWerte = _neue_werte(einstellungen)
	var alle: Array[Auswertung] = []
	var standard: Dictionary[String, Auswertung] = {}
	var fronten: Dictionary[String, Auswertung] = {}
	var ohne: Array = einstellungen["ohne"]
	if not ohne.is_empty():
		print("Abgeschaltet: %s" % ", ".join(ohne))
	var setze: Array = einstellungen["setze"]
	if not setze.is_empty():
		print("Geändert: %s" % ", ".join(setze))
	for frontvariante: String in einstellungen["front"]:
		var auswertungen: Dictionary[String, Auswertung] = {}
		for profil: String in einstellungen["profile"]:
			for stufe: int in einstellungen["stufen"]:
				for strategie: String in einstellungen["strategien"]:
					var auswertung := _spiele(werte, profil, strategie, stufe, frontvariante,
							einstellungen["welten"], einstellungen["seed"])
					auswertungen["%s/%s/%d" % [profil, strategie, stufe]] = auswertung
		alle.append_array(auswertungen.values())
		print("\nFront: %s" % frontvariante)
		_drucke_tabelle(auswertungen)
		if frontvariante == Bot.WIE_HEUTE:
			standard = auswertungen
		if auswertungen.has("mittel/gemischt/0"):
			fronten[frontvariante] = auswertungen["mittel/gemischt/0"]
	_pruefe_ziele(standard, werte, fronten)
	return _schreibe_csv(einstellungen["csv"], alle)


func _spiele(werte: SimWerte, profil: String, strategie: String, stufe: int, frontvariante: String,
		welten: int, seed_start: int) -> Auswertung:
	var auswertung := Auswertung.new()
	auswertung.profil = profil
	auswertung.strategie = strategie
	auswertung.frontvariante = frontvariante
	auswertung.stufe = stufe
	for i in welten:
		var welt := Welt.new(werte, seed_start + i, profil, strategie, stufe, frontvariante)
		welt.spiele()
		auswertung.zeilen.append(_zeile(welt))
		for feld in welt.front.stuerme:
			auswertung.stuerme[feld] = auswertung.stuerme.get(feld, 0.0) + welt.front.stuerme[feld]
		auswertung.verlaeufe.append(welt.verlauf_linien)
	_auswerten(auswertung)
	return auswertung


func _zeile(welt: Welt) -> Dictionary:
	var zeile: Dictionary = {
		"seed": welt.seed_wert,
		"profil": welt.profil.name,
		"strategie": welt.spieler.strategie,
		"front": welt.spieler.frontvariante,
		"stufe": welt.stufe,
		"tage": welt.tag,
		"ende": welt.ende,
		"ursache": welt.ursache,
		"tode": welt.held.tode,
		"gerettete": roundi(welt.gerettete),
		"verlorene": roundi(welt.verlorene),
		"sieg": 1 if welt.ende == "sieg" else 0,
		"taten": welt.held.taten,
		"kraft": welt.held.kraft,
		"persoenlichkeit_fuerst": welt.fuerst.persoenlichkeit,
		"persoenlichkeit_kirche": welt.kirche.persoenlichkeit,
		"linien_halbzeit": "",
		"befreite": roundi(welt.befreite),
		"gegenstaende": welt.statistik["gegenstaende"],
		"ausruestung": welt.held.ausruestungswert(),
		"erz_ertrag": welt.erz_ertrag,
		"erz_bau": welt.erz_bau,
		"erz_reparatur": welt.erz_reparatur,
		"erz_reiter": welt.erz_reiter,
		"erz_rest": welt.erz,
		"gefangene": welt.gefangene,
		"verschleppte": welt.verschleppte,
		"befreite_staerke": welt.staerke_aus_befreiten(welt.befreite) if welt.werte.gefangene_aktiv else welt.befreite,
		"portal_tage": welt.statistik["portal_tage"],
		"offiziere": welt.statistik["offiziere"],
		"versorgung_kirchendorf": welt.versorgung_kirchendorf,
		"beschuss": welt.front.beschuss,
		"erz_werkstatt": welt.erz_werkstatt,
		"katapulte_fertig": welt.katapulte_fertig,
		"erz_katapulte": welt.erz_katapulte,
		"magier_fertig": welt.magier_fertig, "erz_magier": welt.erz_magier,
		"priester_fertig": welt.priester_fertig, "erz_priester": welt.erz_priester,
		"geheilt": welt.front.geheilt, "beschworen": welt.front.beschworen, "unterbunden": welt.front.unterbunden,
		"greifenreiter_fertig": welt.greifenreiter_fertig, "erz_greifenreiter": welt.erz_greifenreiter,
		"vorwarnungen": welt.vorwarnungen, "vorlauf_tage": welt.vorlauf_tage, "flugschaden": welt.front.flugschaden,
		"legendenfunde": welt.front.legendenfunde, "schutzeinsaetze": welt.front.schutzeinsaetze,
	}
	for ort in SimWerte.KIRCHENSIEDLUNGEN:
		zeile["gewinntag_" + ort.to_lower()] = welt.front.gewinntag.get(ort, 0)
		zeile["rueckhalt_" + ort.to_lower()] = welt.gewinnkosten.get(ort, 0.0)
	zeile.merge(welt.front.stuerme)
	var einsaetze: int = 0
	for art in Welt.EINSATZARTEN:
		zeile[art] = welt.statistik[art]
		if art != "warten":
			einsaetze += welt.statistik[art]
	zeile["einsaetze"] = einsaetze
	zeile["durchbrueche"] = welt.front.durchbrueche
	for schluessel: String in ["linien_gefallen", "portale_geoeffnet", "portale_geschlossen", "endkaempfe", "bitten", "abzuege",
			"tage_regeneration", "tage_warten", "tiefe_1", "tiefe_2", "tiefe_3", "durchbrueche_geschlossen"]:
		zeile[schluessel] = welt.statistik[schluessel]
	return zeile


func _auswerten(auswertung: Auswertung) -> void:
	var anzahl: int = auswertung.zeilen.size()
	var tage: Array[int] = []
	var summe := {"tode": 0.0, "einsaetze": 0.0, "linien_gefallen": 0.0, "portale_geschlossen": 0.0, "gerettete": 0.0, "sieg": 0.0,
			"kraft": 0.0, "tage_regeneration": 0.0, "tage_warten": 0.0, "tiefe_1": 0.0, "tiefe_2": 0.0, "tiefe_3": 0.0,
			"gegenstaende": 0.0, "ausruestung": 0.0, "gefangene": 0.0, "verschleppte": 0.0, "befreite": 0.0,
			"befreite_staerke": 0.0, "portale_geoeffnet": 0.0, "portal_tage": 0.0, "offiziere": 0.0}
	var arten: Dictionary[String, float] = {}
	auswertung.einsaetze_min = 1 << 30
	for zeile in auswertung.zeilen:
		tage.append(zeile["tage"])
		for schluessel: String in summe:
			summe[schluessel] += zeile[schluessel]
		for art in Welt.EINSATZARTEN:
			arten[art] = arten.get(art, 0.0) + zeile[art]
		auswertung.einsaetze_min = mini(auswertung.einsaetze_min, zeile["einsaetze"])
		auswertung.einsaetze_max = maxi(auswertung.einsaetze_max, zeile["einsaetze"])
	var tage_summe: float = 0.0
	for t in tage:
		tage_summe += t
	auswertung.mittel_tage = tage_summe / anzahl
	auswertung.median_tage = _median(tage)
	auswertung.mittel_tode = summe["tode"] / anzahl
	auswertung.mittel_heldenstufe = summe["kraft"] / anzahl
	auswertung.mittel_gegenstaende = summe["gegenstaende"] / anzahl
	auswertung.mittel_ausruestung = summe["ausruestung"] / anzahl
	auswertung.mittel_einsaetze = summe["einsaetze"] / anzahl
	auswertung.mittel_linien = summe["linien_gefallen"] / anzahl
	auswertung.mittel_portale_zu = summe["portale_geschlossen"] / anzahl
	auswertung.mittel_gerettete = summe["gerettete"] / anzahl
	auswertung.mittel_gefangene = summe["gefangene"] / anzahl
	auswertung.mittel_verschleppte = summe["verschleppte"] / anzahl
	auswertung.mittel_befreite = summe["befreite"] / anzahl
	auswertung.mittel_befreite_staerke = summe["befreite_staerke"] / anzahl
	auswertung.mittel_portale_auf = summe["portale_geoeffnet"] / anzahl
	auswertung.mittel_offiziere = summe["offiziere"] / anzahl
	auswertung.portale_offen = summe["portal_tage"] / maxf(1.0, tage_summe)
	auswertung.siegquote = summe["sieg"] / anzahl
	auswertung.tage_regeneration = summe["tage_regeneration"] / anzahl
	auswertung.tage_warten = summe["tage_warten"] / anzahl
	var hoelle: float = maxf(1.0, summe["tiefe_1"] + summe["tiefe_2"] + summe["tiefe_3"])
	for tiefe in range(1, 4):
		auswertung.tiefen.append(summe["tiefe_%d" % tiefe] / hoelle)
	for art in Welt.EINSATZARTEN:
		auswertung.anteile[art] = arten[art] / maxf(1.0, summe["einsaetze"])

	# Aufholquote: Zur Halbzeit (halbe mittlere Überlebensdauer) liegt zurück,
	# wer mehr Linien verloren hat als der Median. Aufgeholt hat, wer trotzdem
	# die mittlere Überlebensdauer erreicht.
	var halbzeit: int = roundi(auswertung.mittel_tage / 2.0)
	var staende: Array[int] = []
	for verlauf in auswertung.verlaeufe:
		if verlauf.size() > halbzeit:
			staende.append(verlauf[halbzeit])
	var median_stand: float = _median(staende)
	for i in anzahl:
		var verlauf: PackedInt32Array = auswertung.verlaeufe[i]
		if verlauf.size() <= halbzeit:
			continue
		var stand: int = verlauf[halbzeit]
		auswertung.zeilen[i]["linien_halbzeit"] = stand
		if stand > median_stand:
			auswertung.zurueck += 1
			if auswertung.zeilen[i]["tage"] >= auswertung.mittel_tage:
				auswertung.aufgeholt += 1


func _median(werte_liste: Array[int]) -> float:
	if werte_liste.is_empty():
		return 0.0
	var sortiert: Array[int] = werte_liste.duplicate()
	sortiert.sort()
	var mitte: int = floori(sortiert.size() / 2.0)
	if sortiert.size() % 2 == 1:
		return sortiert[mitte]
	return (sortiert[mitte - 1] + sortiert[mitte]) / 2.0


func _drucke_tabelle(auswertungen: Dictionary[String, Auswertung]) -> void:
	print("")
	print("Profil   Strategie    Account  Ø Heldenstufe  Tage  Median  Tode  Einsätze (min-max)  V/E/N/P/F in %        Linien  Portale zu  Gerettete  Sieg   Aufholquote")
	for schluessel: String in auswertungen:
		var a: Auswertung = auswertungen[schluessel]
		var anteile: String = "%2d/%2d/%2d/%2d/%2d" % [
			roundi(a.anteile["verteidigen"] * 100), roundi(a.anteile["energie"] * 100), roundi(a.anteile["nachschub"] * 100),
			roundi(a.anteile["portal"] * 100), roundi(a.anteile["fuerst"] * 100)]
		var aufholen: String = "%3d %% (%d/%d)" % [roundi(a.aufholquote() * 100), a.aufgeholt, a.zurueck] if a.zurueck > 0 else "-"
		print("%-8s %-12s %7d  %12.1f  %4.1f  %6.1f  %4.1f  %4.1f (%2d-%2d)       %-20s  %6.1f  %10.1f  %9d  %4.1f %%  %s" % [
			a.profil, a.strategie, a.stufe, a.mittel_heldenstufe, a.mittel_tage, a.median_tage, a.mittel_tode, a.mittel_einsaetze,
			a.einsaetze_min, a.einsaetze_max, anteile, a.mittel_linien, a.mittel_portale_zu,
			roundi(a.mittel_gerettete), a.siegquote * 100.0, aufholen])
	print("V/E/N/P/F: Anteile der Einsätze Verteidigung, Energie, Nachschub stören, Portal schließen, Fürst angreifen.")


func _pruefe_ziele(auswertungen: Dictionary[String, Auswertung], werte: SimWerte,
		fronten: Dictionary[String, Auswertung]) -> void:
	print("")
	print("Zielwerte aus dem Umsetzungsplan (Schritt 1b):")
	var faul: Auswertung = fronten.get(Bot.FAUL)
	var kontert: Auswertung = fronten.get(Bot.KONTERT)
	if faul and kontert:
		_ziel(kontert.mittel_tage * 10 >= faul.mittel_tage * 11,
				"Kontert überlebt mindestens 10 %% länger als faul: %+.2f %%" % [(kontert.mittel_tage / faul.mittel_tage - 1.0) * 100])
	else:
		print("  -  Dauervergleich nicht geprüft: braucht faul und kontert bei mittel/gemischt/0")
	if faul and kontert and faul.stuerme["stuerme"] > 0 and kontert.stuerme["vorbereitet_stuerme"] > 0:
		var alle: float = faul.stuerme["sturm_verlust"] / faul.stuerme["stuerme"]
		var vorbereitet: float = kontert.stuerme["vorbereitet_sturm_verlust"] / kontert.stuerme["vorbereitet_stuerme"]
		_ziel(3 * vorbereitet <= 2 * alle, "Vorbereitete Stürme kosten höchstens zwei Drittel: %.3f gegenüber %.3f" % [vorbereitet, alle])
	else:
		print("  -  Sturmvergleich nicht geprüft: braucht Stürme bei faul und vorbereitete bei kontert (mittel/gemischt/0)")
	if auswertungen.is_empty():
		return
	var mittel_gemischt: Auswertung = auswertungen.get("mittel/gemischt/0")
	var mittel_verteidigen: Auswertung = auswertungen.get("mittel/verteidigen/0")
	var mittel_hoelle: Auswertung = auswertungen.get("mittel/hoelle/0")
	if mittel_gemischt and mittel_verteidigen and mittel_hoelle:
		var gemischt: float = mittel_gemischt.mittel_tage
		var verteidigen: float = mittel_verteidigen.mittel_tage
		var hoelle: float = mittel_hoelle.mittel_tage
		_ziel(gemischt >= 1.2 * verteidigen and gemischt >= 1.2 * hoelle,
				"Gemischt überlebt mindestens 20 %% länger als die reinen Strategien: %+.0f %% gegenüber verteidigen, %+.0f %% gegenüber Hölle"
				% [(gemischt / verteidigen - 1.0) * 100.0, (gemischt / hoelle - 1.0) * 100.0])
		var beste: float = maxf(gemischt, maxf(verteidigen, hoelle))
		var schlechteste: float = minf(gemischt, minf(verteidigen, hoelle))
		_ziel(beste >= 1.3 * schlechteste, "Mindestens 30 %% Abstand zwischen bester und schlechtester Strategie: %.0f %%"
				% ((beste / schlechteste - 1.0) * 100.0))
	else:
		print("  -  Strategievergleich nicht geprüft: braucht mittel, alle drei Strategien, Stufe 0")
	if mittel_gemischt:
		_ziel(mittel_gemischt.mittel_tage >= 35.0 and mittel_gemischt.mittel_tage <= 40.0,
				"Erste Welt dauert 35 bis 40 Spieltage (mittel, gemischt, Stufe 0): %.1f" % mittel_gemischt.mittel_tage)
		_ziel(mittel_gemischt.mittel_tode >= 4.0 and mittel_gemischt.mittel_tode <= 6.0,
				"4 bis 6 Tode je Welt (mittel, gemischt, Stufe 0): %.1f" % mittel_gemischt.mittel_tode)
		var g: Auswertung = mittel_gemischt
		if g.zurueck >= AUFHOLQUOTE_AB_ZURUECK:
			var quote: float = g.aufholquote()
			_ziel(quote >= 0.25 and quote <= 0.42, "Etwa jede dritte zurückliegende Welt holt auf (25 bis 42 %%): %.0f %%" % (quote * 100.0))
		else:
			print("  -  Aufholquote nicht bewertet, erst ab %d zurückliegenden Welten: %d von %d holen auf (mittel, gemischt, Stufe 0)"
					% [AUFHOLQUOTE_AB_ZURUECK, g.aufgeholt, g.zurueck])
		print("     Info: %.1f Einsätze je Welt, %d bis %d, Höllentiefe 1/2/3: %d/%d/%d %%. Plan: 6 bis 19, im Mittel etwa 12."
				% [g.mittel_einsaetze, g.einsaetze_min, g.einsaetze_max,
				roundi(g.tiefen[0] * 100), roundi(g.tiefen[1] * 100), roundi(g.tiefen[2] * 100)])
		print("     Info: Spieltage durch Einsätze %.1f, Regeneration %.1f, Warten %.1f. Plan: etwa 20, 10 und 5 bis 10."
				% [g.mittel_tage - g.tage_regeneration - g.tage_warten, g.tage_regeneration, g.tage_warten])
		print("     Info: %.1f Gegenstände je Welt gefunden, angelegt am Ende %.1f Bonuspunkte, das sind %.1f Heldenstufen an Kraft."
				% [g.mittel_gegenstaende, g.mittel_ausruestung,
				g.mittel_ausruestung * werte.ausruestung_kraft_je_punkt if werte.ausruestung_aktiv else 0.0])
		if werte.gefangene_aktiv:
			print("     Info: %d Gefangene am Ende, %d Verschleppte und %d Befreite je Welt, das sind %.1f Stärke. Plan 4d: 40 bis 50."
					% [roundi(g.mittel_gefangene), roundi(g.mittel_verschleppte), roundi(g.mittel_befreite), g.mittel_befreite_staerke])
		print("     Info: %.2f neue Portale je Welt, im Mittel %.3f zugleich offen je Spieltag."
				% [g.mittel_portale_auf, g.portale_offen])
		if werte.geister:
			var je_front: PackedStringArray = []
			for frontvariante: String in fronten:
				je_front.append("%s %.2f" % [frontvariante, fronten[frontvariante].mittel_offiziere])
			print("     Info: Offiziersfunde je Welt: %s. Plan 4d: etwa einer." % ", ".join(je_front))
		if werte.siedlungen and werte.gesinnung:
			for frontvariante: String in fronten:
				_drucke_gewinne(fronten[frontvariante])
	var stufe_null: Array[String] = []
	var hoechste_siegquote: float = 0.0
	for profil: String in ["schwach", "mittel", "stark"]:
		var a: Auswertung = auswertungen.get("%s/gemischt/0" % profil)
		if a:
			stufe_null.append("%s %.1f %%" % [profil, a.siegquote * 100.0])
			hoechste_siegquote = maxf(hoechste_siegquote, a.siegquote)
	if not stufe_null.is_empty():
		_ziel(hoechste_siegquote <= 0.01, "Siegchance auf Stufe 0 praktisch null (höchstens 1 %%): %s" % ", ".join(stufe_null))
	var stark_max: Auswertung = auswertungen.get("stark/gemischt/%d" % werte.max_stufe)
	if stark_max:
		_ziel(stark_max.siegquote >= 0.07 and stark_max.siegquote <= 0.13,
				"Siegchance stark auf Stufe %d etwa 10 %% (7 bis 13 %%): %.1f %%" % [werte.max_stufe, stark_max.siegquote * 100.0])
	else:
		print("  -  Siegchance auf der höchsten Stufe nicht geprüft: braucht stark, gemischt, Stufe %d" % werte.max_stufe)


func _drucke_gewinne(lauf: Auswertung) -> void:
	var anzahl: int = lauf.zeilen.size()
	for ort in SimWerte.KIRCHENSIEDLUNGEN:
		var tage: int = 0
		var gewinne: int = 0
		var kosten: float = 0.0
		var ertrag: float = 0.0
		for zeile in lauf.zeilen:
			var tag: int = zeile["gewinntag_" + ort.to_lower()]
			if tag > 0:
				tage += tag
				gewinne += 1
				kosten += zeile["rueckhalt_" + ort.to_lower()]
				ertrag += zeile["versorgung_kirchendorf"]
		var mittel: String = "%.2f" % (float(tage) / gewinne) if gewinne > 0 else "–"
		var zusatz: String = ", %.3f Versorgung/Welt" % (ertrag / anzahl) if ort == SimWerte.KIRCHENDORF else ""
		print("     %s · %s: %.1f %% gewonnen, erster Tag Ø %s, %.3f Rückhalt/Welt%s" % [
				lauf.frontvariante, ort, 100.0 * gewinne / anzahl, mittel, kosten / anzahl, zusatz])


func _ziel(erfuellt: bool, text: String) -> void:
	print("  %s  %s" % ["✓" if erfuellt else "✗", text])


## Schaltet jede Regel einzeln ab, beim mittleren Profil auf Stufe 0.
func _vergleiche(einstellungen: Dictionary) -> void:
	for frontvariante: String in einstellungen["front"]:
		print("\nFront: %s" % frontvariante)
		_vergleiche_regeln(einstellungen, frontvariante)


func _vergleiche_regeln(einstellungen: Dictionary, frontvariante: String) -> void:
	print("Vergleich beim mittleren Profil auf Stufe 0, %d Welten je Strategie" % einstellungen["welten"])
	print("Variante              verteidigen  Hölle  gemischt  Vorsprung gemischt  Tode  Aufholquote  Gerettete    Sieg")
	for variante: String in [""] + ABSCHALTBAR:
		var werte: SimWerte = _neue_werte(einstellungen)
		if not variante.is_empty():
			werte.schalte_ab(variante)
		var tage: Dictionary[String, float] = {}
		var gemischt: Auswertung
		for strategie in Bot.STRATEGIEN:
			var auswertung := _spiele(werte, "mittel", strategie, 0, frontvariante, einstellungen["welten"], einstellungen["seed"])
			tage[strategie] = auswertung.mittel_tage
			if strategie == "gemischt":
				gemischt = auswertung
		var vorsprung: float = gemischt.mittel_tage / maxf(tage["verteidigen"], tage["hoelle"]) - 1.0
		var quote: String = "%.0f %%" % (gemischt.aufholquote() * 100.0) if gemischt.zurueck > 0 else "-"
		print("%-20s  %11.1f  %5.1f  %8.1f  %17.0f %%  %4.1f  %11s  %9d  %4.1f %%" % [
			"alle Regeln" if variante.is_empty() else "ohne " + variante,
			tage["verteidigen"], tage["hoelle"], tage["gemischt"], vorsprung * 100.0,
			gemischt.mittel_tode, quote, roundi(gemischt.mittel_gerettete), gemischt.siegquote * 100.0])


## Werte für einen Lauf: Startwerte mit --ohne und --setze. --ohne gilt schon, wenn
## --setze geprüft wird, und hat danach Vorrang, auch vor einem --setze regel=true.
## Liefert null und meldet den Fehler, wenn --setze nicht passt.
func _neue_werte(einstellungen: Dictionary) -> SimWerte:
	var werte := SimWerte.new()
	for name_regel: String in einstellungen["ohne"]:
		werte.schalte_ab(name_regel)
	var zuweisungen: Array = einstellungen["setze"]
	if not zuweisungen.is_empty():
		var fehler: String = werte.setze(",".join(zuweisungen))
		if not fehler.is_empty():
			printerr(fehler)
			return null
	for name_regel: String in einstellungen["ohne"]:
		werte.schalte_ab(name_regel)
	return werte


func _schreibe_csv(pfad: String, auswertungen: Array[Auswertung]) -> bool:
	var absolut: String = ProjectSettings.globalize_path(pfad if pfad.is_absolute_path() else "res://" + pfad)
	var ordner: String = absolut.get_base_dir()
	DirAccess.make_dir_recursive_absolute(ordner)
	# Godot hält CSV-Dateien im Projekt für Übersetzungen und importiert sie beim
	# Öffnen des Editors. Eine .gdignore verhindert das, aber nie im Projektordner
	# selbst: Dort würde sie das ganze Projekt ausblenden.
	var projekt: String = ProjectSettings.globalize_path("res://").trim_suffix("/")
	if ordner.begins_with(projekt + "/") and not FileAccess.file_exists(ordner.path_join(".gdignore")):
		FileAccess.open(ordner.path_join(".gdignore"), FileAccess.WRITE)
	var datei := FileAccess.open(absolut, FileAccess.WRITE)
	if datei == null:
		push_error("CSV nicht schreibbar: %s (%s)" % [absolut, error_string(FileAccess.get_open_error())])
		return false
	datei.store_line(",".join(SPALTEN))
	for auswertung: Auswertung in auswertungen:
		for zeile in auswertung.zeilen:
			var felder: PackedStringArray = []
			for spalte in SPALTEN:
				felder.append(str(zeile[spalte]))
			datei.store_line(",".join(felder))
	print("CSV: %s" % absolut)
	return true


## Liest die Schalter nach "--". Liefert null und meldet den Fehler, wenn etwas nicht passt.
func _lies_argumente(argumente: PackedStringArray) -> Variant:
	var zuweisungen: Array[String] = []
	var einstellungen: Dictionary = {
		"welten": 1000,
		"seed": 1,
		"profile": ["schwach", "mittel", "stark"],
		"strategien": Bot.STRATEGIEN.duplicate(),
		"front": [Bot.WIE_HEUTE],
		"stufen": [0, 4, 8],
		"ohne": [],
		"setze": zuweisungen,
		"csv": "sim/ergebnisse/lauf.csv",
		"vergleich": false,
	}
	var werte := SimWerte.new()
	var i: int = 0
	while i < argumente.size():
		var schalter: String = argumente[i]
		if schalter == "--vergleich":
			einstellungen["vergleich"] = true
			i += 1
			continue
		if i + 1 >= argumente.size():
			printerr("Wert fehlt für %s" % schalter)
			return null
		var wert: String = argumente[i + 1]
		match schalter:
			"--welten":
				if not wert.is_valid_int() or wert.to_int() < 1:
					printerr("--welten braucht eine Zahl ab 1, nicht %s" % wert)
					return null
				einstellungen["welten"] = wert.to_int()
			"--seed":
				if not wert.is_valid_int():
					printerr("--seed braucht eine ganze Zahl, nicht %s" % wert)
					return null
				einstellungen["seed"] = wert.to_int()
			"--profile":
				var liste: Array = Array(wert.split(","))
				for name_profil: String in liste:
					if not werte.profile.has(name_profil):
						printerr("Unbekanntes Profil: %s (bekannt: %s)" % [name_profil, ", ".join(werte.profile.keys())])
						return null
				einstellungen["profile"] = liste
			"--strategien":
				var liste: Array = Array(wert.split(","))
				for strategie: String in liste:
					if not Bot.ERLAUBT.has(strategie):
						printerr("Unbekannte Strategie: %s (bekannt: %s)" % [strategie, ", ".join(Bot.ERLAUBT.keys())])
						return null
				einstellungen["strategien"] = liste
			"--front":
				var liste: Array[String] = []
				for variante in wert.split(","):
					if variante not in Bot.FRONTEN:
						printerr("Unbekannte Frontvariante für --front: '%s' (bekannt: %s)" % [variante, ", ".join(Bot.FRONTEN)])
						return null
					if variante in liste:
						printerr("Doppelte Frontvariante für --front: %s" % variante)
						return null
					liste.append(variante)
				einstellungen["front"] = liste
			"--stufen":
				var liste: Array = []
				for teil in wert.split(","):
					if not teil.is_valid_int() or teil.to_int() < 0 or teil.to_int() > werte.max_stufe:
						printerr("Account-Stufen gehen von 0 bis %d, nicht %s" % [werte.max_stufe, teil])
						return null
					liste.append(teil.to_int())
				einstellungen["stufen"] = liste
			"--ohne":
				var liste: Array = Array(wert.split(","))
				for name_regel: String in liste:
					if not name_regel in ABSCHALTBAR:
						printerr("Nicht abschaltbar: %s (abschaltbar: %s)" % [name_regel, ", ".join(ABSCHALTBAR)])
						return null
				einstellungen["ohne"] = liste
			"--setze":
				zuweisungen.append_array(wert.split(","))
			"--csv":
				einstellungen["csv"] = wert
			_:
				printerr("Unbekannter Schalter: %s" % schalter)
				return null
		i += 2
	var neue_werte: SimWerte = _neue_werte(einstellungen)
	if neue_werte == null:
		return null
	if neue_werte.kern:
		if einstellungen["vergleich"]:
			printerr("--vergleich lässt den Bot spielen, er kennt die Regeln des Kerns (kern=true) nicht.")
			return null
		for strategie: String in einstellungen["strategien"]:
			if strategie != "untaetig":
				printerr("Der Bot kennt die Regeln des Kerns (kern=true) nicht. Möglich ist nur --strategien untaetig, nicht %s." % strategie)
				return null
	return einstellungen
