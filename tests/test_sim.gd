extends "res://tests/test_basis.gd"
## Tests des Zahlenmodells: Nachstellbarkeit, Ende jeder Welt, die Regeln mit
## eindeutigem Ausgang und der Aufruf von sim/lauf.gd samt Fehlerfällen.
##
## Aufruf: godot --headless --path . --script res://tests/test_sim.gd

const Lauf := preload("res://sim/lauf.gd")


func _lauf() -> void:
	_teste_gleicher_seed_gleiche_welt()
	_teste_jede_welt_endet()
	_teste_ohne_held_faellt_die_front()
	_teste_verteidigung_schliesst_durchbruch()
	_teste_tod_in_der_hoelle()
	_teste_befreite()
	_teste_setze()
	_teste_aufruf()


## Ein Profil mit fast festen Ausgängen. SimHeld lässt Tod und Erfolg nie ganz
## sicher werden, deshalb prüfen die Regeltests viele Seeds statt eines.
func _test_profil(werte: SimWerte, tod: float, erfolg: float) -> void:
	werte.profile["test"] = SimWerte.Profil.new("test", [erfolg, erfolg, erfolg, erfolg], [tod, tod, tod, tod], 0.5, 0.2)


func _teste_gleicher_seed_gleiche_welt() -> void:
	var werte := SimWerte.new()
	var erste := Welt.new(werte, 42, "mittel", "gemischt", 0)
	var zweite := Welt.new(werte, 42, "mittel", "gemischt", 0)
	erste.spiele()
	zweite.spiele()
	pruefe(erste.tag == zweite.tag and erste.ende == zweite.ende and erste.statistik == zweite.statistik
			and erste.held.tode == zweite.held.tode, "Gleicher Seed spielt die gleiche Welt")
	var andere := Welt.new(werte, 43, "mittel", "gemischt", 0)
	andere.spiele()
	pruefe(andere.statistik != erste.statistik, "Anderer Seed spielt eine andere Welt")


func _teste_jede_welt_endet() -> void:
	var werte := SimWerte.new()
	var alle_enden: bool = true
	var tage_stimmen: bool = true
	for strategie: String in Bot.ERLAUBT:
		for seed_wert in range(1, 21):
			var welt := Welt.new(werte, seed_wert, "stark", strategie, werte.max_stufe)
			welt.spiele()
			alle_enden = alle_enden and welt.ende in ["thron", "sieg", "zeitlimit"]
			# Regeneration und Warten sind Teil der Spieltage, der Rest sind Einsätze.
			tage_stimmen = tage_stimmen and welt.verlauf_linien.size() == welt.tag \
					and welt.statistik["tage_regeneration"] + welt.statistik["tage_warten"] <= welt.tag
	pruefe(alle_enden, "Jede Welt endet mit Thron, Sieg oder Zeitlimit")
	pruefe(tage_stimmen, "Spieltage, Tagesverlauf und Regeneration passen zusammen")


func _teste_ohne_held_faellt_die_front() -> void:
	var welt := Welt.new(SimWerte.new(), 5, "mittel", "untaetig", 0)
	welt.spiele()
	pruefe(welt.ende == "thron" and welt.statistik["warten"] == welt.tag - welt.statistik["tage_regeneration"],
			"Ohne Einsätze fällt die Front, der Held wartet nur")


func _teste_verteidigung_schliesst_durchbruch() -> void:
	var werte := SimWerte.new()
	_test_profil(werte, 0.0, 1.0)
	var geschlossen: int = 0
	var ein_tag: bool = true
	for seed_wert in range(1, 31):
		var welt := Welt.new(werte, seed_wert, "test", "gemischt", 0)
		var abschnitt: Front.Abschnitt = welt.front.abschnitte[1]
		welt.front.oeffne_durchbruch(abschnitt)
		welt.fuehre_aus(Option.new("verteidigen", 1))
		ein_tag = ein_tag and welt.tag == 1
		if abschnitt.durchbruch_tage == 0 and welt.statistik["durchbrueche_geschlossen"] == 1:
			geschlossen += 1
	pruefe(geschlossen >= 25, "Ein erfolgreicher Verteidigungseinsatz schließt den Durchbruch (%d von 30)" % geschlossen)
	pruefe(ein_tag, "Ein Verteidigungseinsatz dauert einen Tag")


func _teste_tod_in_der_hoelle() -> void:
	var werte := SimWerte.new()
	_test_profil(werte, 1.0, 1.0)
	var tode: int = 0
	var regeln_gelten: bool = true
	for seed_wert in range(1, 31):
		var welt := Welt.new(werte, seed_wert, "test", "hoelle", 0)
		var energie_vorher: float = welt.held.energie - welt.uebergangskosten(2)
		welt.fuehre_aus(Option.new("energie", -1, 2))
		if welt.held.tode == 0:
			continue
		tode += 1
		# Vom Tod geht ein Anteil der Energie ab, getragene Beute kommt höchstens zur Hälfte zurück.
		var hoechstens: float = energie_vorher * (1.0 - werte.tod_energie_verlust) + werte.beute[2] \
				* (1.0 + werte.beute_streuung) * (1.0 - werte.tod_beute_verlust) * (1.0 - werte.bot_anteil_front)
		regeln_gelten = regeln_gelten and welt.held.regeneration == werte.tod_regeneration[2] \
				and welt.tag >= 1 and welt.tag <= 2 and welt.held.energie <= hoechstens + 0.001
	pruefe(tode >= 25, "Ein Profil mit sicherem Tod stirbt fast immer (%d von 30)" % tode)
	pruefe(regeln_gelten, "Ein Tod in Tiefe 2 kürzt den Einsatz, hängt die Regeneration an und kostet Energie")


## Fällt eine Linie, liegen Gefangene in der Hölle. Ein erfolgreicher Einsatz bringt einen
## Anteil davon an den Abschnitt, den der Spieler zuweist. Misserfolg, Tod und eine
## abgeschaltete Regel befreien niemanden.
func _teste_befreite() -> void:
	var erfolge: int = 0
	var mit_fall: int = 0
	var kommt_an: bool = true
	var richtiger_abschnitt: bool = true
	var aus_leer: bool = true
	for seed_wert in range(1, 31):
		var aus: Welt = _welt_mit_gefallener_linie(seed_wert, 1.0, 0.0, false)
		var truppen_aus: Array[float] = _truppen_je_abschnitt(aus)
		aus.fuehre_aus(Option.new("energie", -1, 1))
		aus_leer = aus_leer and aus.linien_gefallen() > 0 and aus.gefangene == 0.0 and aus.befreite == 0.0 \
				and _truppen_je_abschnitt(aus) == truppen_aus
		var welt: Welt = _welt_mit_gefallener_linie(seed_wert, 1.0, 0.0, true)
		var vorrat: float = welt.gefangene
		kommt_an = kommt_an and vorrat > 0.0 \
				and is_equal_approx(vorrat, welt.werte.gefangene_je_linie * welt.linien_gefallen())
		# Bei jedem zweiten Seed fällt während des Einsatzes eine weitere Linie. Ihre
		# Gefangenen kommen vor der Befreiung in den Vorrat.
		if seed_wert % 2 == 0:
			welt.front.abschnitte[2].zustand = 0.0
		var linien_vorher: int = welt.linien_gefallen()
		var truppen: Array[float] = _truppen_je_abschnitt(welt)
		welt.fuehre_aus(Option.new("energie", -1, 1))
		if welt.befreite <= 0.0:
			continue
		erfolge += 1
		if welt.linien_gefallen() > linien_vorher:
			mit_fall += 1
		var vorrat_ohne_befreiung: float = welt.werte.gefangene_je_linie * welt.linien_gefallen()
		kommt_an = kommt_an \
				and is_equal_approx(welt.befreite, vorrat_ohne_befreiung * welt.werte.befreiung_anteil[1]) \
				and is_equal_approx(welt.gefangene, vorrat_ohne_befreiung - welt.befreite)
		richtiger_abschnitt = richtiger_abschnitt and _nur_zugewiesener_waechst(welt, truppen)
	var ohne := SimWerte.new()
	pruefe(ohne.schalte_ab("befreite") and not ohne.befreite_aktiv, "Die Befreiten lassen sich abschalten")
	pruefe(erfolge >= 25, "Ein erfolgreicher Einsatz in der Hölle befreit Gefangene (%d von 30)" % erfolge)
	pruefe(mit_fall >= 10, "Bei %d Erfolgen fällt während des Einsatzes eine Linie" % mit_fall)
	pruefe(kommt_an, "Befreit wird ein Anteil des Vorrats nach dem Einsatz, der Vorrat sinkt um dieselbe Stärke")
	pruefe(richtiger_abschnitt, "Nur der zugewiesene Abschnitt wächst, um die befreite Stärke")
	pruefe(aus_leer, "Die abgeschaltete Regel erzeugt weder Gefangene noch Befreite")
	# Misserfolg und Tod stehen vorab fest: Erfolg 0 lässt keinen Erfolg zu, beim
	# Todesprofil zählen nur die Einsätze, in denen der Held gestorben ist.
	var misserfolg_leer: bool = true
	for seed_wert in range(1, 31):
		var welt: Welt = _welt_mit_gefallener_linie(seed_wert, 0.0, 0.0, true)
		misserfolg_leer = misserfolg_leer and _befreit_niemanden(welt)
	var tode: int = 0
	var tod_leer: bool = true
	for seed_wert in range(1, 31):
		var welt: Welt = _welt_mit_gefallener_linie(seed_wert, 1.0, 1.0, true)
		var leer: bool = _befreit_niemanden(welt)
		if welt.held.tode > 0:
			tode += 1
			tod_leer = tod_leer and leer
	pruefe(misserfolg_leer, "Ein Misserfolg befreit niemanden, Vorrat und Truppen bleiben")
	pruefe(tode >= 25 and tod_leer, "Ein Tod befreit niemanden, Vorrat und Truppen bleiben (%d Tode von 30)" % tode)


## Eine Welt, in der am ersten Tag eine Linie fällt. Alles, was die eigenen Truppen
## sonst ändert, ist abgestellt: Verschleiß, Rückzug, Flüchtlinge und Versorgung.
func _welt_mit_gefallener_linie(seed_wert: int, erfolg: float, tod: float, mit_befreiten: bool) -> Welt:
	var werte := SimWerte.new()
	_test_profil(werte, tod, erfolg)
	werte.verschleiss_truppen = 0.0
	werte.rueckzug_verlust = 0.0
	werte.bremse_fluechtlinge = false
	werte.versorgung_aktiv = false
	if not mit_befreiten:
		werte.schalte_ab("befreite")
	var welt := Welt.new(werte, seed_wert, "test", "hoelle", 0)
	welt.front.abschnitte[1].zustand = 0.0
	welt.tag_vergeht()
	return welt


## Führt einen Einsatz in Tiefe 1 aus. Wahr, wenn danach niemand befreit ist, der Vorrat
## alle gefallenen Linien enthält und die Truppen unverändert sind.
func _befreit_niemanden(welt: Welt) -> bool:
	var truppen: Array[float] = _truppen_je_abschnitt(welt)
	welt.fuehre_aus(Option.new("energie", -1, 1))
	return welt.befreite == 0.0 and _truppen_je_abschnitt(welt) == truppen \
			and is_equal_approx(welt.gefangene, welt.werte.gefangene_je_linie * welt.linien_gefallen())


## Wahr, wenn genau ein Abschnitt um die befreite Stärke gewachsen ist und es der ist,
## den der Spieler ohne die Befreiten zuweist.
func _nur_zugewiesener_waechst(welt: Welt, vorher: Array[float]) -> bool:
	var gewachsen: Front.Abschnitt = null
	for abschnitt in welt.front.abschnitte:
		var alt: float = vorher[abschnitt.nummer]
		if is_equal_approx(abschnitt.truppen_eigen, alt + welt.befreite) and gewachsen == null:
			gewachsen = abschnitt
		elif abschnitt.truppen_eigen != alt:
			return false
	if gewachsen == null:
		return false
	gewachsen.truppen_eigen -= welt.befreite
	var gewaehlt: Front.Abschnitt = welt.spieler.zuweisung(welt)
	gewachsen.truppen_eigen += welt.befreite
	return gewaehlt == gewachsen


func _truppen_je_abschnitt(welt: Welt) -> Array[float]:
	var truppen: Array[float] = []
	for abschnitt in welt.front.abschnitte:
		truppen.append(abschnitt.truppen_eigen)
	return truppen


func _teste_setze() -> void:
	var werte := SimWerte.new()
	pruefe(werte.setze("grunddruck=90").is_empty() and werte.grunddruck == 90.0, "--setze ändert eine Zahl")
	pruefe(werte.setze("sturm_dauer=4").is_empty() and werte.sturm_dauer == 4, "--setze ändert eine ganze Zahl")
	pruefe(werte.setze("bremse_rivalen=false").is_empty() and not werte.bremse_rivalen, "--setze ändert einen Wahrheitswert")
	pruefe(werte.setze("beute=0/10/30/60").is_empty() and werte.beute == [0.0, 10.0, 30.0, 60.0], "--setze ändert eine Liste")
	var vorher: Array[float] = werte.beute.duplicate()
	pruefe(not werte.setze("beute=0/10/30").is_empty() and werte.beute == vorher, "Eine Liste mit falscher Länge wird abgelehnt")
	pruefe(not werte.setze("beute=0/x/30/60").is_empty() and werte.beute == vorher, "Eine Liste mit Text wird abgelehnt")
	pruefe(not werte.setze("grundruck=90").is_empty(), "Ein unbekannter Name wird abgelehnt")
	pruefe(not werte.setze("sturm_dauer=2.5").is_empty() and werte.sturm_dauer == 4, "Eine Kommazahl für eine ganze Zahl wird abgelehnt")
	pruefe(not werte.setze("profile=1").is_empty(), "Werte ohne Zahl lassen sich nicht setzen")


func _teste_aufruf() -> void:
	var csv: String = OS.get_user_data_dir().path_join("test_sim.csv")
	var ausgabe: Array = []
	var code: int = OS.execute(OS.get_executable_path(), _aufruf(["--welten", "3", "--profile", "mittel",
			"--stufen", "0", "--csv", csv]), ausgabe, true)
	var text: String = "".join(ausgabe)
	pruefe(code == 0 and "Zielwerte" in text, "sim/lauf.gd läuft durch und prüft die Zielwerte")
	# Bei drei Welten liegen viel zu wenige zur Halbzeit zurück: Die Aufholquote
	# erscheint mit "-", aufgeholten und zurückliegenden Welten und der Mindestzahl,
	# ohne Prozentzahl und ohne ✓ oder ✗. Gesucht wird nur nach ASCII-Text, weil
	# OS.execute die Ausgabe unter Windows nicht als UTF-8 liest.
	var zeilen_aufholen: Array[String] = []
	for zeile: String in text.split("\n"):
		if "holt auf" in zeile or "holen auf" in zeile:
			zeilen_aufholen.append(zeile.strip_edges(false, true))
	var aufholen: String = zeilen_aufholen[0] if zeilen_aufholen.size() == 1 else ""
	var anzahl: RegExMatch = RegEx.create_from_string("(\\d+) von (\\d+) holen auf").search(aufholen)
	pruefe(aufholen.begins_with("  -  ") and "ab %d " % Lauf.AUFHOLQUOTE_AB_ZURUECK in aufholen and not "%" in aufholen
			and anzahl != null and anzahl.get_string(2).to_int() < Lauf.AUFHOLQUOTE_AB_ZURUECK,
			"Zu wenige zurückliegende Welten: Aufholquote mit - statt bewertet")
	var datei := FileAccess.open(csv, FileAccess.READ)
	var zeilen: PackedStringArray = datei.get_as_text().strip_edges().split("\n") if datei else PackedStringArray()
	pruefe(zeilen.size() == 1 + 3 * 3 and zeilen[0].begins_with("seed,profil,strategie"),
			"Die CSV hat eine Kopfzeile und je Welt eine Zeile")
	for falsch: Array in [["--welten", "0"], ["--profile", "mittelmaessig"], ["--setze", "grundruck=90"], ["--unbekannt"]]:
		code = OS.execute(OS.get_executable_path(), _aufruf(falsch), [], true)
		pruefe(code == 2, "Ungültiger Aufruf endet mit Code 2: %s" % " ".join(falsch))


func _aufruf(argumente: Array) -> PackedStringArray:
	var liste := PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"),
			"--script", "res://sim/lauf.gd", "--"])
	liste.append_array(PackedStringArray(argumente))
	return liste
