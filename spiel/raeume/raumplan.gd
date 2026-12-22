class_name Raumplan
extends RefCounted
## Der Bauplan eines Höllenraums: wo welcher Stein, welche Kette und welches
## Eisen sitzt. Er entsteht allein aus Karten-Seed, Platz und Maßen des Raums,
## mit eigener Zufallsfolge. So sieht ein Raum bei jeder Rückkehr gleich aus,
## und Karte, Funde und Kampf würfeln unverändert.
##
## Der Plan enthält nur Zahlen und keine Knoten. Hoellenkulisse stellt ihn auf.
## Innerhalb der Mauern liegt nichts Höheres als eine Fuge vor der Wand: Der
## Held läuft bis auf 0,4 m an sie heran.

## Die Bauart gibt jedem Raum sein Merkmal. Benachbarte Räume haben nie dieselbe.
enum Bauart { KETTENHALLE, SCHMIEDE, GRUFT, ZWINGER, RUINE, RUNENHOF }

const STEINREIHE: float = 0.42
const MAUER: float = KampfProbe.WAND_DICKE
## Sichtbare Höhe je Seite. Vorn bleibt die Brüstung niedrig, damit sie den
## Helden dahinter kaum verdeckt.
const HOEHE_HINTEN: float = 2.52
const HOEHE_SEITE: float = 1.98
const HOEHE_VORN: float = 0.74
const PFOSTEN: float = 0.86

var bauart: Bauart
## Kommt eine Bauart auf der Karte zweimal vor, liegt der eine Raum am linken
## Rand. Er bekommt andere Säulen und einen anderen Bodenverband.
var variante: int
## Netz und Stoff → 16 Zahlen je Teil, wie MultiMesh sie erwartet.
var stapel: Dictionary[StringName, Stapel] = {}
var saeulen: Array[Vector2] = []
var ausgaenge: Array[int] = []
var b: float
var t: float
var saat: int
var rng := RandomNumberGenerator.new()

var _ausgang: float


class Stapel:
	var zahlen := PackedFloat32Array()


func _init(raum: Raumkarte.Raum, karten_seed: int, ausgang_breite: float) -> void:
	saat = hash([karten_seed, raum.platz.x, raum.platz.y, "kulisse"])
	rng.seed = saat
	bauart = posmod(hash([karten_seed, "bauart"]) + raum.platz.x + 2 * raum.platz.y, Bauart.size()) as Bauart
	variante = 1 if raum.platz.x == 0 else 0
	b = raum.breite * 0.5
	t = raum.tiefe * 0.5
	saeulen = raum.saeulen.duplicate()
	ausgaenge = raum.nachbarn.keys()
	if raum.am_abstieg:
		ausgaenge.append(KampfProbe.Seite.HINTEN)
	_ausgang = ausgang_breite
	for seite: int in Raumkarte.SCHRITT:
		_mauer(seite)
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			_eckturm(x, z)
	for i: int in saeulen.size():
		_saeule(saeulen[i], i)
	for seite: int in ausgaenge:
		_bruecke(seite)
	_umland()
	_randzier()
	_wahrzeichen()
	_streugut()


## Ein Teil in den Plan. `eigen`: Versatz, Helligkeit, Glut, Asche.
func setze(name: StringName, lage: Transform3D, eigen: Color) -> void:
	if not stapel.has(name):
		stapel[name] = Stapel.new()
	var m: Basis = lage.basis
	var o: Vector3 = lage.origin
	stapel[name].zahlen.append_array([m.x.x, m.y.x, m.z.x, o.x, m.x.y, m.y.y, m.z.y, o.y, m.x.z, m.y.z, m.z.z, o.z, eigen.r, eigen.g, eigen.b, eigen.a])


func _eigen(glut: float = 0.0, asche: float = 0.4, hell: float = 0.0) -> Color:
	return Color(rng.randf(), clampf(rng.randf_range(0.15, 0.85) + hell, 0.0, 1.0), glut, asche)


## Ein Stein mit Maßstab, leicht verkantet.
func _stein(gruppe: String, form: String, ort: Vector3, groesse: Vector3, dreh: float, eigen: Color, unruhe: float = 0.012) -> void:
	var m := Basis(Vector3.UP, dreh) * Basis.from_euler(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * unruhe) * Basis.from_scale(groesse)
	setze(StringName("%s/%s" % [gruppe, form]), Transform3D(m, ort), eigen)


## Längs der Mauer, und vom Raum nach außen.
static func laengs(seite: int) -> Vector3:
	return Vector3.RIGHT if seite == KampfProbe.Seite.HINTEN or seite == KampfProbe.Seite.VORN else Vector3.BACK


static func hinaus(seite: int) -> Vector3:
	match seite:
		KampfProbe.Seite.HINTEN:
			return Vector3.FORWARD
		KampfProbe.Seite.VORN:
			return Vector3.BACK
		KampfProbe.Seite.LINKS:
			return Vector3.LEFT
	return Vector3.RIGHT


## Ein Punkt an der Mauer: `l` längs ab der Mitte, `a` nach außen ab der Innenseite.
func _an(seite: int, l: float, a: float, y: float) -> Vector3:
	var tief: float = t if seite == KampfProbe.Seite.HINTEN or seite == KampfProbe.Seite.VORN else b
	return laengs(seite) * l + hinaus(seite) * (tief + a) + Vector3.UP * y


func _dreh(seite: int) -> float:
	return 0.0 if laengs(seite) == Vector3.RIGHT else PI * 0.5


static func hoehe(seite: int) -> float:
	match seite:
		KampfProbe.Seite.HINTEN:
			return HOEHE_HINTEN
		KampfProbe.Seite.VORN:
			return HOEHE_VORN
	return HOEHE_SEITE


## Mauerwerk einer Seite. Zu sehen sind die Krone und eine Fläche: hinten und
## seitlich die innere, vorn die äußere bis hinab in den Dunst.
func _mauer(seite: int) -> void:
	var vorn: bool = seite == KampfProbe.Seite.VORN
	var halb: float = (b if laengs(seite) == Vector3.RIGHT else t) + 0.1
	var strecken: Array[Vector2] = [Vector2(-halb, halb)]
	if seite in ausgaenge:
		var frei: float = _ausgang * 0.5 + PFOSTEN - 0.08
		strecken = [Vector2(-halb, -frei), Vector2(frei, halb)]
	var h: float = hoehe(seite)
	for strecke: Vector2 in strecken:
		_mauerstueck(seite, strecke, h)
	if vorn:
		# Der Sockel der Festung unter der Brüstung läuft auch unter dem Ausgang durch.
		_flaeche(seite, Vector2(-halb - 0.9, halb + 0.9), -0.12, 9, 0.80, 1.25, 1.5)
		var l: float = -halb + 1.0
		while l < halb - 0.5:
			if bauart == Bauart.SCHMIEDE and absf(absf(l) - b * 0.5 - 0.6) < 1.5:
				l += 1.0
				continue
			var tiefe: float = rng.randf_range(6.0, 6.8)
			_stein("aussen", "block%d" % (rng.randi() % 3), _an(seite, l, 1.30, -0.22 - tiefe * 0.5), Vector3(1.15, tiefe, 0.95), 0.0, Color(rng.randf(), -0.2, 0.0, -1.0))
			l += rng.randf_range(3.4, 4.6)


func _mauerstueck(seite: int, strecke: Vector2, h: float) -> void:
	var vorn: bool = seite == KampfProbe.Seite.VORN
	var lang: float = strecke.y - strecke.x
	if lang < 0.2:
		return
	var mitte: float = (strecke.x + strecke.y) * 0.5
	# Dunkler Kern hinter den Fugen.
	var kern: float = 0.54 if vorn or seite == KampfProbe.Seite.HINTEN else 0.66
	if bauart == Bauart.RUINE and not vorn:
		var kl: float = strecke.x
		while kl < strecke.y - 0.05:
			var ks: float = minf(0.8, strecke.y - kl)
			var kh: float = h - 0.2 - _abbruch(seite, kl + ks * 0.5)
			setze(&"mauer/block0", Transform3D(Basis(Vector3.UP, _dreh(seite)) * Basis.from_scale(Vector3(ks + 0.04, kh, 1.12 - kern)), _an(seite, kl + ks * 0.5, kern, kh * 0.5)), Color(0.5, 0.0, 0.0, 0.0))
			kl += ks
	else:
		setze(&"mauer/block0", Transform3D(Basis(Vector3.UP, _dreh(seite)) * Basis.from_scale(Vector3(lang, h - 0.12, 1.12 - kern)), _an(seite, mitte, kern, (h - 0.12) * 0.5)), Color(0.5, 0.0, 0.0, 0.0))
	if vorn:
		_flaeche(seite, strecke, h - 0.04, 2, 0.76, 1.0, 1.0)
	else:
		# Vorspringender Sockel aus großen Steinen, darüber das Mauerwerk.
		var l: float = strecke.x
		while l < strecke.y - 0.05:
			var s: float = minf(rng.randf_range(0.95, 1.5), strecke.y - l)
			if seite == KampfProbe.Seite.HINTEN:
				_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, l + s * 0.5, 0.26, 0.2), Vector3(s - 0.02, 0.46, 0.68), _dreh(seite), _eigen(0.0, 0.85), 0.006)
			else:
				_stein("mauer", "werkstein%d" % (rng.randi() % 3), _an(seite, l + s * 0.5, 0.29, 0.2), Vector3(s - 0.03, 0.46, 0.68), _dreh(seite), Color(rng.randf(), rng.randf_range(1.8, 2.8), 0.0, 0.0), 0.004)
			l += s
		if seite == KampfProbe.Seite.HINTEN:
			_flaeche(seite, strecke, h - 0.18, roundi((h - 0.55) / STEINREIHE), 0.24, 1.0, 1.0)
		else:
			# Seitlich sieht die Kamera steil auf die Mauer. Flache Lagen sähen
			# dort wie Bretter aus, deshalb zwei Lagen großer, glatter Quader.
			_flaeche(seite, strecke, h - 0.18, 2, 0.46, 1.5, (h - 0.61) / 2.0 / STEINREIHE, 0.02)
	_krone(seite, strecke, h)


## Reihen von Mauersteinen ab `oben` abwärts, ihre Mitte liegt `a` hinter der
## Innenseite. Mit `boeschung` sind es glatte Quader, und jede Lage weiter unten
## tritt so viel vor.
func _flaeche(seite: int, strecke: Vector2, oben: float, reihen: int, a: float, gross: float, hoch: float, boeschung: float = 0.0) -> void:
	var bruch: float = 0.10 if bauart == Bauart.RUINE else 0.025
	for r: int in reihen:
		var y: float = oben - (r + 0.5) * STEINREIHE * hoch
		var l: float = strecke.x
		var erster: bool = true
		while l < strecke.y - 0.04:
			var binder: bool = rng.randf() < 0.32
			var s: float = (0.55 if binder else 0.9) * gross * rng.randf_range(0.82, 1.22)
			if erster:
				s *= rng.randf_range(0.45, 1.0)
				erster = false
			if strecke.y - l - s < 0.3:
				s = strecke.y - l
			if y > 0.3 and y + STEINREIHE * 0.4 > hoehe(seite) - _abbruch(seite, l + s * 0.5):
				l += s
				continue
			if boeschung > 0.0:
				_stein("mauer", "werkstein%d" % (rng.randi() % 3), _an(seite, l + s * 0.5, a + rng.randf_range(-0.012, 0.012) - r * boeschung, y), Vector3(s - 0.03, STEINREIHE * hoch - 0.03, 0.9), _dreh(seite), Color(rng.randf(), rng.randf_range(2.4, 3.6), 0.0, 0.0), 0.004)
				l += s
				continue
			var form: String = ("binder%d" if binder else "quader%d") % (rng.randi() % 3)
			var vor: float = rng.randf_range(-0.03, 0.03)
			if rng.randf() < bruch:
				vor = 0.16 if seite != KampfProbe.Seite.VORN else -0.16
			_stein("aussen" if seite == KampfProbe.Seite.VORN else "mauer", form, _an(seite, l + s * 0.5, a + vor, y), Vector3((s - 0.022) / (0.55 if binder else 0.9), hoch * 0.97, 1.0), _dreh(seite), _eigen(0.0, 0.25), 0.012)
			l += s


## Decksteine der Mauerkrone. In der Ruine fehlen einige, daneben liegt Schutt.
func _krone(seite: int, strecke: Vector2, h: float) -> void:
	var l: float = strecke.x
	var vorne_hinten: bool = laengs(seite) == Vector3.RIGHT
	var luecke: float = [0.03, 0.05, 0.02, 0.04, 0.30, 0.03][bauart]
	while l < strecke.y - 0.05:
		var s: float = rng.randf_range(0.78, 1.3)
		if strecke.y - l - s < 0.4:
			s = strecke.y - l
		var weg: float = _abbruch(seite, l + s * 0.5)
		if weg > 0.25:
			# Abgebrochene Krone: loses Gestein auf den Reihen darunter.
			for i: int in 2:
				_stein("mauer", "schutt%d" % (rng.randi() % 3), _an(seite, l + rng.randf_range(0.1, s), rng.randf_range(0.2, 0.85), h - weg - 0.1),
						Vector3(0.6, 0.45, 0.6) * rng.randf_range(0.7, 1.2), rng.randf() * TAU, _eigen(0.0, 0.9), 0.5)
		elif rng.randf() < luecke:
			for i: int in 3:
				_stein("mauer", "schutt%d" % (rng.randi() % 3), _an(seite, l + rng.randf_range(0.1, s), rng.randf_range(0.25, 0.8), h - 0.14),
						Vector3.ONE * rng.randf_range(0.22, 0.5), rng.randf() * TAU, _eigen(0.0, 0.9), 0.6)
		else:
			_stein("mauer", "deckstein%d" % (rng.randi() % 3), _an(seite, l + s * 0.5, (0.5 if vorne_hinten else 0.62) + rng.randf_range(-0.02, 0.02), h + rng.randf_range(-0.02, 0.03)),
					Vector3(s - 0.025, 0.92, 1.13 if vorne_hinten else 0.94), _dreh(seite), _eigen(0.0, 0.8, 0.12), 0.018)
		l += s


## Wie viel der Mauerkrone an einer Stelle fehlt. Nur die Ruine ist eingefallen,
## und auch dort bleibt die Mauer mannshoch: Die Kollision steht unverändert.
func _abbruch(seite: int, l: float) -> float:
	if bauart != Bauart.RUINE or seite == KampfProbe.Seite.VORN:
		return 0.0
	var welle: float = sin(l * 0.62 + seite * 2.1 + b) + 0.6 * sin(l * 1.7 + t + seite)
	return clampf(welle * 1.1 - 0.25, 0.0, hoehe(seite) - 1.15)


func _eckturm(x: int, z: int) -> void:
	var hinten: bool = z < 0
	var h: float = 3.0 if hinten else 1.12
	var ort := Vector3(x * (b + 0.72), 0.0, z * (t + 0.72))
	var y: float = 0.0
	if not hinten:
		# Der vordere Turm steht auf einem Schaft, der in die Tiefe reicht.
		for i: int in 4:
			_stein("aussen", "block%d" % (i % 3), ort + Vector3(0.0, -0.75 - i * 1.5, 0.0), Vector3(1.9, 1.54, 1.9), 0.0, _eigen(0.0, 0.4))
	while y < h - 0.05:
		var s: float = minf(rng.randf_range(0.62, 0.9), h - y)
		_stein("mauer", "block%d" % (rng.randi() % 3), ort + Vector3(0.0, y + s * 0.5, 0.0), Vector3(1.66, s - 0.02, 1.66), rng.randf_range(-0.025, 0.025), _eigen(0.0, 0.4))
		y += s
	_stein("mauer", "deckstein%d" % (rng.randi() % 3), ort + Vector3(0.0, h + 0.1, 0.0), Vector3(1.86, 1.0, 1.86), 0.0, _eigen(0.0, 0.8, 0.15))
	setze(&"eisen/reif", Transform3D(Basis.from_scale(Vector3(1.2, 1.1, 1.2)), ort + Vector3(0.0, h + 0.24, 0.0)), _eigen())
	for i: int in 4:
		var w: float = TAU * (i + 0.5) / 4.0
		var neig := Basis(Vector3(sin(w), 0.0, -cos(w)), -0.24)
		setze(&"eisen/dorn", Transform3D(neig * Basis.from_scale(Vector3(1.5, 0.72, 1.5)), ort + Vector3(cos(w) * 0.66, h + 0.2, sin(w) * 0.66)), _eigen())


## Säulen füllen ihre Grundfläche von 1,4 × 1,4 m am Fuß ganz aus. Der Schaft
## ist schlanker und endet unter Kopfhöhe der alten Säule, damit Gegner
## dahinter zu sehen bleiben.
func _saeule(ort2: Vector2, nr: int) -> void:
	var ort := Vector3(ort2.x, 0.0, ort2.y)
	_stein("saeule", "block%d" % (rng.randi() % 3), ort + Vector3(0.0, 0.15, 0.0), Vector3(1.4, 0.34, 1.4), 0.0, _eigen(0.0, 0.9), 0.0)
	if variante == 1 and bauart != Bauart.KETTENHALLE:
		_zweite_saeule(ort, nr)
		return
	match bauart:
		Bauart.KETTENHALLE when variante == 1:
			# Rundpfeiler, von dessen Kopf schwere Ketten bis zum Fuß fallen.
			setze(&"saeule/trommel", Transform3D(Basis.from_scale(Vector3(0.98, 1.95, 0.98)), ort + Vector3(0.0, 0.3, 0.0)), _eigen(0.0, 0.2))
			setze(&"saeule/achtkant", Transform3D(Basis.from_scale(Vector3(1.3, 0.3, 1.3)), ort + Vector3(0.0, 2.2, 0.0)), _eigen(0.0, 0.8, 0.15))
			for h: float in [0.42, 2.02]:
				setze(&"eisensaeule/reif", Transform3D(Basis.from_scale(Vector3(1.08, 1.7, 1.08)), ort + Vector3(0.0, h, 0.0)), _eigen())
			for i: int in 6:
				var w: float = TAU * (i + 0.5) / 6.0
				var arm := Vector3(cos(w), 0.0, sin(w))
				kette("eisensaeule", ort + arm * 0.66 + Vector3.UP * 2.25, ort + arm * 0.68 + Vector3.UP * 0.35, 0.0, 0.85)
		Bauart.KETTENHALLE:
			_stein("saeule", "block1", ort + Vector3(0.0, 0.42, 0.0), Vector3(1.18, 0.24, 1.18), 0.0, _eigen(0.0, 0.6))
			for i: int in 3:
				_stein("saeule", "block%d" % i, ort + Vector3(0.0, 0.84 + i * 0.6, 0.0), Vector3(0.94, 0.59, 0.94), rng.randf_range(-0.03, 0.03), _eigen(0.0, 0.2))
			_stein("saeule", "deckstein%d" % (rng.randi() % 3), ort + Vector3(0.0, 2.44, 0.0), Vector3(1.24, 0.95, 1.24), 0.0, _eigen(0.0, 0.75, 0.15))
			# Zwei Windungen einer schweren Kette.
			for i: int in 30:
				var w: float = TAU * i / 15.0 + nr
				var r: float = 0.66 + 0.10 * absf(sin(w * 2.0))
				var weg := Vector3(-sin(w), 0.10, cos(w)).normalized()
				_glied("eisensaeule", ort + Vector3(cos(w) * r, 1.1 + 0.52 * i / 15.0, sin(w) * r), weg, i, 0.72)
		Bauart.SCHMIEDE:
			setze(&"saeule/trommel", Transform3D(Basis.from_scale(Vector3(1.22, 0.42, 1.22)), ort + Vector3(0.0, 0.3, 0.0)), _eigen(0.0, 0.5))
			for i: int in 2:
				setze(&"saeule/trommel", Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(1.04, 0.8, 1.04)), ort + Vector3(0.0, 0.7 + i * 0.8, 0.0)), _eigen(0.0, 0.2))
			for h: float in [0.72, 1.44, 2.16]:
				setze(&"eisensaeule/reif", Transform3D(Basis.from_scale(Vector3(1.08, 1.5, 1.08)), ort + Vector3(0.0, h, 0.0)), _eigen())
				for i: int in 8:
					var w: float = TAU * i / 8.0
					setze(&"eisensaeule/niete", Transform3D(Basis(Quaternion(Vector3.UP, Vector3(cos(w), 0.0, sin(w)))) * Basis.from_scale(Vector3.ONE * 1.2), ort + Vector3(cos(w) * 0.565, h + 0.09, sin(w) * 0.565)), _eigen())
			setze(&"saeule/achtkant", Transform3D(Basis.from_scale(Vector3(1.2, 0.24, 1.2)), ort + Vector3(0.0, 2.3, 0.0)), _eigen(0.0, 0.8, 0.15))
		Bauart.GRUFT:
			# Ein schlanker Schaft, den sechs Rippenknochen wie eine Kralle umgreifen.
			setze(&"saeule/achtkant", Transform3D(Basis.from_scale(Vector3(0.66, 1.75, 0.66)), ort + Vector3(0.0, 0.3, 0.0)), _eigen(0.0, 0.2))
			for i: int in 6:
				var w: float = TAU * (i + 0.5) / 6.0
				var arm := Vector3(cos(w), 0.0, sin(w))
				var alt: Vector3 = ort + arm * 0.60 + Vector3.UP * 0.28
				for k: int in 6:
					var u: float = (k + 1.0) / 6.0
					var neu: Vector3 = ort + arm * (0.60 + 0.16 * sin(PI * u * 0.9) - 0.42 * u * u * u) + Vector3.UP * (0.28 + 2.35 * u)
					_knochen("knochensaeule", alt, neu, 0.20 - 0.09 * u)
					alt = neu
			_schaedel("knochensaeule", ort + Vector3(0.0, 2.02, 0.0), 0.56, 0.35 * sin(nr * 2.1))
		Bauart.ZWINGER:
			# Ein Käfigpfeiler: schmaler Kern hinter einem Kranz aus Eisenstäben.
			for i: int in 3:
				_stein("saeule", "block%d" % (i % 3), ort + Vector3(0.0, 0.58 + i * 0.52, 0.0), Vector3(0.66, 0.51, 0.66), rng.randf_range(-0.1, 0.1), _eigen(0.0, 0.2))
			for h: float in [0.42, 1.18, 1.86]:
				setze(&"eisensaeule/reif", Transform3D(Basis.from_scale(Vector3(1.2, 1.1, 1.2)), ort + Vector3(0.0, h, 0.0)), _eigen())
			for i: int in 12:
				var w: float = TAU * (i + 0.5) / 12.0
				var arm := Vector3(cos(w), 0.0, sin(w))
				setze(&"eisensaeule/schiene", Transform3D(Basis(Vector3.UP, -w) * Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(1.65, 0.8, 0.8)), ort + arm * 0.60 + Vector3.UP * 1.12), _eigen())
				# Oben biegen sich die Stäbe zu Spießen nach außen.
				setze(&"eisensaeule/dorn", Transform3D(Basis(Vector3(sin(w), 0.0, -cos(w)), -0.42 if i % 2 == 0 else 0.30) * Basis.from_scale(Vector3(1.5, 0.72 if i % 2 == 0 else 0.5, 1.5)), ort + arm * 0.60 + Vector3.UP * 1.88), _eigen())
		Bauart.RUINE:
			# Je Paar ist eine Säule weiter heruntergebrochen.
			var rest: float = [1.55, 0.85, 1.1, 1.75][(nr + rng.randi() % 2) % 4]
			setze(&"saeule/trommel", Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(1.12, rest, 1.12)), ort + Vector3(0.0, 0.3, 0.0)), _eigen(0.0, 0.3, 0.25))
			setze(&"saeule/stumpf", Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(1.12, 0.9, 1.12)), ort + Vector3(0.0, rest + 0.28, 0.0)), _eigen(0.0, 0.7, 0.5))
			for i: int in 7:
				var w: float = rng.randf() * TAU
				_stein("saeule", "schutt%d" % (i % 3), ort + Vector3(cos(w) * 0.6, 0.36, sin(w) * 0.6), Vector3.ONE * rng.randf_range(0.14, 0.3), rng.randf() * TAU, _eigen(0.0, 0.7), 0.7)
		Bauart.RUNENHOF:
			setze(&"saeule/obelisk", Transform3D(Basis.from_scale(Vector3(1.02, 2.5, 1.02)), ort + Vector3(0.0, 0.3, 0.0)), _eigen(0.0, 0.15))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					_stein("saeule", "zacke%d" % (rng.randi() % 3), ort + Vector3(x * 0.52, 0.25, z * 0.52), Vector3(0.34, rng.randf_range(0.6, 1.05), 0.34), rng.randf() * TAU, _eigen(0.0, 0.3), 0.08)
			setze(&"rune/obeliskrune", Transform3D(Basis.IDENTITY, ort), _eigen())


## Die Säulen des zweiten Raums derselben Bauart.
func _zweite_saeule(ort: Vector3, nr: int) -> void:
	match bauart:
		Bauart.SCHMIEDE:
			# Ein Schlot: Zwischen vier Eckpfosten steht die Glut.
			setze(&"glutsaeule/block0", Transform3D(Basis.from_scale(Vector3(0.62, 1.5, 0.62)), ort + Vector3(0.0, 1.05, 0.0)), _eigen())
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					_stein("saeule", "block%d" % (rng.randi() % 3), ort + Vector3(x * 0.41, 1.05, z * 0.41), Vector3(0.36, 1.52, 0.36), 0.0, _eigen(0.0, 0.3), 0.01)
			for h: float in [0.55, 1.1, 1.62]:
				for i: int in 4:
					var w: float = PI * 0.5 * i
					setze(&"eisensaeule/schiene", Transform3D(Basis(Vector3.UP, w) * Basis.from_scale(Vector3(1.2, 1.0, 0.6)), ort + Vector3(sin(w) * 0.60, h, cos(w) * 0.60)), _eigen())
			setze(&"saeule/achtkant", Transform3D(Basis.from_scale(Vector3(1.16, 0.36, 1.16)), ort + Vector3(0.0, 1.8, 0.0)), _eigen(0.0, 0.7, 0.1))
			setze(&"eisensaeule/reif", Transform3D(Basis.from_scale(Vector3(0.95, 1.6, 0.95)), ort + Vector3(0.0, 2.12, 0.0)), _eigen())
			setze(&"glutsaeule/schutt1", Transform3D(Basis.from_scale(Vector3(0.8, 0.2, 0.8)), ort + Vector3(0.0, 2.16, 0.0)), _eigen())
		Bauart.GRUFT:
			# Reihen von Schädeln um einen Kern.
			setze(&"saeule/achtkant", Transform3D(Basis.from_scale(Vector3(0.84, 1.95, 0.84)), ort + Vector3(0.0, 0.3, 0.0)), Color(0.4, 0.0, 0.0, 0.0))
			for k: int in 5:
				for i: int in 9:
					var w: float = TAU * (i + 0.5 * (k % 2)) / 9.0 + rng.randf_range(-0.06, 0.06)
					_schaedel("knochensaeule", ort + Vector3(sin(w), 0.0, cos(w)) * 0.45 + Vector3.UP * (0.36 + k * 0.36), 0.40, w)
			_stein("saeule", "deckstein%d" % (rng.randi() % 3), ort + Vector3(0.0, 2.32, 0.0), Vector3(1.05, 0.7, 1.05), 0.4, _eigen(0.0, 0.8, 0.2))
			for i: int in 3:
				var w: float = TAU * i / 3.0 + nr
				_schaedel("knochensaeule", ort + Vector3(sin(w) * 0.2, 2.42, cos(w) * 0.2), 0.42, w)
		Bauart.ZWINGER:
			# Ein heller Steinschaft mit zwei Kragen aus Stacheln, deren Spitzen blank sind.
			for i: int in 3:
				_stein("saeule", "block%d" % i, ort + Vector3(0.0, 0.62 + i * 0.6, 0.0), Vector3(0.62, 0.59, 0.62), rng.randf_range(-0.05, 0.05), _eigen(0.0, 0.3, 0.45), 0.01)
			_stein("saeule", "deckstein%d" % (rng.randi() % 3), ort + Vector3(0.0, 2.2, 0.0), Vector3(0.74, 0.8, 0.74), 0.0, _eigen(0.0, 0.8, 0.5), 0.0)
			for h: float in [0.74, 1.72]:
				var zahl: int = 6 if h < 1.0 else 8
				setze(&"eisensaeule/reif", Transform3D(Basis.from_scale(Vector3(0.90, 1.8, 0.90)), ort + Vector3(0.0, h, 0.0)), _eigen())
				for i: int in zahl:
					var w: float = TAU * (i + 0.5) / zahl
					setze(&"eisensaeule/stachel", Transform3D(Basis(Vector3(sin(w), 0.0, -cos(w)), 1.05) * Basis.from_scale(Vector3(1.0, 0.58, 1.0)), ort + Vector3(cos(w) * 0.30, h + 0.08, sin(w) * 0.30)), _eigen(0.0, 0.5))
		Bauart.RUINE:
			# Obsidian ist durch den Sockel gebrochen und spreizt sich zur Krone.
			for i: int in 7:
				var w: float = TAU * i / 6.0 + nr
				var arm := Vector3(cos(w), 0.0, sin(w))
				var neig := Basis(Vector3(arm.z, 0.0, -arm.x), rng.randf_range(0.24, 0.40) if i < 6 else 0.05)
				var gross := Vector3(0.50, rng.randf_range(1.5, 2.0), 0.50) if i < 6 else Vector3(0.95, 2.5, 0.95)
				setze(StringName("obsidiansaeule/zacke%d" % (i % 3)), Transform3D(neig * Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(gross), ort + (arm * 0.26 if i < 6 else Vector3.ZERO) + Vector3.UP * 0.2), _eigen(0.0, 0.0))
			for i: int in 6:
				var w: float = rng.randf() * TAU
				_stein("saeule", "schutt%d" % (i % 3), ort + Vector3(cos(w) * 0.6, 0.36, sin(w) * 0.6), Vector3.ONE * rng.randf_range(0.14, 0.3), rng.randf() * TAU, _eigen(0.0, 0.7), 0.7)
		Bauart.RUNENHOF:
			# Ein Runenaltar zwischen vier Hörnern. Die Schrift liegt obenauf und
			# läuft um den Block.
			setze(&"saeule/block1", Transform3D(Basis.from_scale(Vector3(1.16, 0.9, 1.16)), ort + Vector3(0.0, 0.7, 0.0)), _eigen(0.0, 0.1))
			for x: int in [-1, 1]:
				for z: int in [-1, 1]:
					setze(&"saeule/obelisk", Transform3D(Basis.from_scale(Vector3(0.30, rng.randf_range(1.5, 2.1), 0.30)), ort + Vector3(x * 0.55, 0.3, z * 0.55)), _eigen(0.0, 0.2))
			var zeile := Basis.from_scale(Vector3(1.7, 0.56, 0.12))
			setze(&"rune/wandrune", Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * zeile, ort + Vector3(0.0, 1.155, 0.69)), _eigen())
			for k: int in 4:
				var dreh := Basis(Vector3.UP, PI * 0.5 * k)
				setze(&"rune/wandrune", Transform3D(dreh * Basis(Vector3.BACK, PI * 0.5) * zeile, ort + dreh * Vector3(0.69, 0.72, 0.585)), _eigen())


## Ein Stück Knochen zwischen zwei Punkten.
func _knochen(gruppe: String, von: Vector3, nach: Vector3, dick: float) -> void:
	var y: Vector3 = von.direction_to(nach)
	var x: Vector3 = y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	setze(StringName(gruppe + "/rohr"), Transform3D(Basis(x, y, x.cross(y)) * Basis.from_scale(Vector3(dick, von.distance_to(nach) * 1.12, dick)), von), _eigen(0.0, 0.15, 0.2))


## Ein Schädel, der ohne Drehung zur Kamera blickt.
func _schaedel(gruppe: String, ort: Vector3, mass: float, dreh: float) -> void:
	var m := Basis(Vector3.UP, dreh) * Basis.from_euler(Vector3(rng.randf_range(-0.25, 0.05), rng.randf_range(-0.2, 0.2), rng.randf_range(-0.12, 0.12)))
	setze(StringName(gruppe + "/schaedel"), Transform3D(m * Basis.from_scale(Vector3.ONE * mass), ort), _eigen(0.0, 0.1, 0.2))


func _glied(gruppe: String, ort: Vector3, weg: Vector3, nr: int, mass: float, hitze: float = 0.0) -> void:
	var quer: Vector3 = Vector3.UP if absf(weg.y) < 0.9 else Vector3.RIGHT
	var z: Vector3 = weg.cross(quer).normalized()
	var m := Basis(weg, z.cross(weg), z)
	if nr % 2 == 1:
		m = m * Basis(Vector3.RIGHT, PI * 0.5)
	m = m * Basis(Vector3.RIGHT, rng.randf_range(-0.18, 0.18))
	setze(StringName(gruppe + "/glied"), Transform3D(m * Basis.from_scale(Vector3.ONE * mass), ort), _eigen(hitze))


## Eine Kette, die zwischen zwei Punkten durchhängt.
func kette(gruppe: String, von: Vector3, nach: Vector3, durchhang: float, mass: float) -> void:
	var schritt: float = 0.39 * mass
	var weit: float = von.distance_to(nach) + durchhang * durchhang * 2.6 / maxf(0.1, von.distance_to(nach))
	var zahl: int = maxi(2, roundi(weit / schritt))
	var alt: Vector3 = von
	for i: int in zahl:
		var u: float = (i + 1.0) / zahl
		var ort: Vector3 = von.lerp(nach, u) - Vector3.UP * durchhang * 4.0 * u * (1.0 - u)
		_glied(gruppe, (alt + ort) * 0.5, alt.direction_to(ort), i, mass)
		alt = ort


## Die Brücke hinter einem Ausgang. Sie führt in den Dunst und zeigt, dass es
## dort weitergeht. Eine Wand ohne Ausgang hat davor nur den Abgrund.
func _bruecke(seite: int) -> void:
	var quer: float = _ausgang + 0.3
	for r: int in 9:
		var a: float = MAUER + 0.45 + r * 0.98
		var l: float = -quer * 0.5
		while l < quer * 0.5 - 0.1:
			var s: float = minf(rng.randf_range(0.9, 1.5), quer * 0.5 - l)
			if quer * 0.5 - l - s < 0.45:
				s = quer * 0.5 - l
			if r < 3 or rng.randf() > 0.05:
				_stein("mauer", "platte%d" % (rng.randi() % 3), _an(seite, l + s * 0.5, a, -0.13 + rng.randf_range(-0.03, 0.01)), Vector3(s - 0.03, 1.0, 0.95), _dreh(seite), _eigen(0.0, 0.7), 0.016)
			l += s
		for rand: int in [-1, 1]:
			if r > 0 and rng.randf() < 0.84:
				_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, rand * (quer * 0.5 + 0.16), a, 0.12), Vector3(0.9, 0.5, 0.4), _dreh(seite) + PI * 0.5, _eigen(0.0, 0.7), 0.03)
	for a: float in [3.6, 7.6]:
		_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, 0.0, a, -4.2), Vector3(quer * 0.82, 7.9, 1.1), _dreh(seite), _eigen(0.0, 0.3))
	# Die Türme des nächsten Raums als Schattenriss.
	if seite != KampfProbe.Seite.VORN:
		for rand: int in [-1, 1]:
			var y: float = -4.4
			while y < 2.0:
				var s: float = rng.randf_range(0.7, 1.15)
				_stein("fern", "block%d" % (rng.randi() % 3), _an(seite, rand * 2.75, 10.4, y + s * 0.5), Vector3(1.85, s - 0.03, 1.85), rng.randf_range(-0.03, 0.03), _eigen(0.0, 0.3))
				y += s
			_stein("fern", "deckstein%d" % (rng.randi() % 3), _an(seite, rand * 2.75, 10.4, y + 0.1), Vector3(2.15, 1.1, 2.15), 0.0, _eigen(0.0, 0.8))
			for i: int in 4:
				var w: float = TAU * (i + 0.5) / 4.0
				_stein("fern", "zacke%d" % (i % 3), _an(seite, rand * 2.75, 10.4, y + 0.2) + Vector3(cos(w), 0.0, sin(w)) * 0.8, Vector3(0.42, 0.85, 0.42), rng.randf() * TAU, _eigen(0.0, 0.3), 0.1)
			# Daneben ein Rest Mauer: volle Blöcke, nach außen abgebrochen.
			var l: float = 3.6
			var oben: float = 1.25
			while l < 8.8 and oben > -1.8:
				var s: float = rng.randf_range(1.3, 2.3)
				_stein("fern", "block%d" % (rng.randi() % 3), _an(seite, rand * (l + s * 0.5), 10.7, (oben - 5.0) * 0.5), Vector3(s + 0.05, oben + 5.0, 1.15), _dreh(seite), _eigen(0.0, 0.6), 0.004)
				if rng.randf() < 0.6:
					_stein("fern", "schutt%d" % (rng.randi() % 3), _an(seite, rand * (l + s * rng.randf_range(0.3, 0.8)), 10.7, oben + 0.05), Vector3(0.9, 0.5, 0.8) * rng.randf_range(0.6, 1.1), rng.randf() * TAU, _eigen(0.0, 0.8), 0.4)
				l += s
				oben -= rng.randf_range(0.15, 1.3)


## Felsnadeln und Riesenketten im Abgrund. Vor der Vorderwand bleibt alles
## tief unten, damit nichts vor die Kampffläche gerät.
func _umland() -> void:
	for i: int in 30:
		var w: float = TAU * (i + rng.randf()) / 30.0
		var aus := Vector2(cos(w), sin(w))
		var ab: float = rng.randf_range(3.2, 13.0)
		var skala: float = maxf(absf(aus.x) / (b + 1.0 + ab), absf(aus.y) / (t + 1.0 + ab))
		var ort: Vector2 = aus / skala
		if _nahe_bruecke(ort, 3.1):
			continue
		var vorn: bool = ort.y > t
		var hoch: float = rng.randf_range(5.0, 9.5) if vorn else rng.randf_range(8.5, 13.0) + ab * 0.12
		_stein("fern", "zacke%d" % (rng.randi() % 3), Vector3(ort.x, -12.5, ort.y), Vector3(rng.randf_range(2.6, 5.4), hoch, rng.randf_range(2.6, 5.4)), rng.randf() * TAU, _eigen(0.0, 0.5), 0.07)
	# Die Festung hängt an Ketten von Gliedern so groß wie ein Mensch.
	for x: int in [-1, 1]:
		kette("eisen", Vector3(x * (b + 1.1), 2.2, -t - 1.1), Vector3(x * (b + 11.0), 7.0, -t - 13.0), 1.6, 2.6)
		kette("eisen", Vector3(x * (b + 1.4), -0.6, t + 1.2), Vector3(x * (b + 9.0), -9.0, t + 6.0), 1.0, 2.6)


func _nahe_bruecke(ort: Vector2, weit: float) -> bool:
	for seite: int in ausgaenge:
		var l: float = ort.x if laengs(seite) == Vector3.RIGHT else ort.y
		var a: float = Vector2(hinaus(seite).x, hinaus(seite).z).dot(ort)
		if a > 0.0 and absf(l) < weit + 0.6:
			return true
	return false


## Freie Stellen auf der Mauer: längs, abseits von Ausgang und Ecke.
func _stellen(seite: int, abstand: float) -> Array[float]:
	var halb: float = (b if laengs(seite) == Vector3.RIGHT else t) - 1.3
	var innen: float = _ausgang * 0.5 + PFOSTEN + 0.75 if seite in ausgaenge else 0.0
	var liste: Array[float] = []
	var zahl: int = maxi(1, floori((halb - innen) / abstand))
	for i: int in zahl:
		var l: float = innen + (halb - innen) * (i + 0.5) / zahl
		liste.append(l)
		liste.append(-l)
	return liste


## Was die Bauart ausmacht, an Wänden und auf der Mauerkrone.
func _randzier() -> void:
	const HI: int = KampfProbe.Seite.HINTEN
	var seiten: Array[int] = [HI, KampfProbe.Seite.LINKS, KampfProbe.Seite.RECHTS]
	for seite: int in seiten:
		var h: float = hoehe(seite)
		var stellen: Array[float] = _stellen(seite, 3.3)
		for i: int in stellen.size():
			var l: float = stellen[i]
			match bauart:
				Bauart.KETTENHALLE:
					_strebe(seite, l, h, 0.7, 0.3)
					# Bögen aus Ketten von Strebe zu Strebe, dazu lose Enden mit Schellen.
					if i + 2 < stellen.size():
						kette("eisen", _an(seite, l, -0.10, h + 0.1), _an(seite, stellen[i + 2], -0.12, h + 0.1), 0.85, 1.25)
					for k: int in 2:
						var s: float = l + (k - 0.5) * 1.25
						var ende: Vector3 = _an(seite, s + 0.06, -0.12, h - 1.35 - 0.3 * k)
						kette("eisen", _an(seite, s, -0.05, h - 0.5), ende, 0.0, 0.62)
						# Die Schelle am Ende hängt offen zur Kamera.
						setze(&"eisen/reif", Transform3D(Basis(hinaus(seite), rng.randf_range(-0.3, 0.3)) * Basis(laengs(seite), PI * 0.5) * Basis.from_scale(Vector3(0.36, 1.5, 0.36)), ende - Vector3(0.0, 0.17, 0.0)), _eigen())
				Bauart.SCHMIEDE:
					_ofen(seite, l, h)
				Bauart.GRUFT:
					_rippe(seite, l, h)
				Bauart.ZWINGER:
					_strebe(seite, l, h, 0.55, 0.12)
					_kerker(seite, l, h)
				Bauart.RUINE:
					if i % 2 == 0:
						_strebe(seite, l, h * rng.randf_range(0.55, 0.9), 0.85, 0.0)
					for k: int in 6:
						_stein("mauer", "schutt%d" % (k % 3), _an(seite, l + rng.randf_range(-1.3, 1.3), rng.randf_range(0.02, 0.16), 0.1), Vector3.ONE * rng.randf_range(0.2, 0.46), rng.randf() * TAU, _eigen(0.0, 0.8), 0.7)
				Bauart.RUNENHOF:
					_stele(seite, l, h)
	_krone_zier()


func _strebe(seite: int, l: float, h: float, breit: float, ueber: float) -> void:
	var y: float = 0.0
	while y < h + ueber - 0.05:
		var s: float = minf(rng.randf_range(0.5, 0.75), h + ueber - y)
		_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, l, 0.36, y + s * 0.5), Vector3(breit, s - 0.015, 1.02), _dreh(seite), _eigen(0.0, 0.3))
		y += s
	_stein("mauer", "deckstein%d" % (rng.randi() % 3), _an(seite, l, 0.4, h + ueber + 0.08), Vector3(breit + 0.2, 0.8, 1.22), _dreh(seite), _eigen(0.0, 0.8, 0.15))
	setze(&"eisen/reif", Transform3D(Basis.from_scale(Vector3(0.34, 1.0, 0.34)), _an(seite, l, 0.4, h + ueber + 0.2)), _eigen())


## Glutöffnung einer Esse: Rost aus Stäben vor glühendem Stein.
func _ofen(seite: int, l: float, h: float) -> void:
	for r: int in [-1, 1]:
		_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, l + r * 0.86, 0.3, h * 0.5), Vector3(0.44, h + 0.1, 0.98), _dreh(seite), _eigen(0.0, 0.4))
	_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, l, 0.32, h - 0.28), Vector3(2.1, 0.62, 1.04), _dreh(seite), _eigen(0.0, 0.6, 0.1))
	setze(&"glut/block0", Transform3D(Basis(Vector3.UP, _dreh(seite)) * Basis.from_scale(Vector3(1.32, h - 1.0, 0.3)), _an(seite, l, 0.14, 0.40 + (h - 1.0) * 0.5)), _eigen())
	for i: int in 6:
		setze(&"eisen/schiene", Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(h - 0.95, 0.62, 0.62)), _an(seite, l - 0.55 + i * 0.22, -0.045, 0.38 + (h - 0.95) * 0.5)), _eigen(0.10))
	setze(&"eisen/schiene", Transform3D(Basis(Vector3.UP, _dreh(seite)) * Basis.from_scale(Vector3(1.5, 0.8, 0.8)), _an(seite, l, -0.07, 0.95)), _eigen(0.06))
	# Abzug auf der Krone.
	setze(&"mauer/achtkant", Transform3D(Basis.from_scale(Vector3(0.8, 0.62, 0.8)), _an(seite, l, 0.55, h + 0.05)), _eigen(0.0, 0.5))
	setze(&"glut/schutt0", Transform3D(Basis.from_scale(Vector3(0.62, 0.2, 0.62)), _an(seite, l, 0.55, h + 0.66)), _eigen())


## Beinhaus: ein Spitzbogen aus Rippenknochen, dahinter Reihen von Schädeln.
func _rippe(seite: int, l: float, h: float) -> void:
	var blick: float = [0.0, PI, PI * 0.5, -PI * 0.5][seite]
	# Dunkle Lagen, zur Spitze hin schmaler: Der Bogen liest sich als Nische.
	for k: int in 6:
		var u: float = (k + 0.5) / 6.0
		_nische(seite, l, 0.05 + (h - 0.1) * u, 1.78 * sqrt(1.0 - u * u), (h - 0.1) / 6.0 + 0.02)
	var y: float = 0.45
	while y < h - 0.55:
		var weit: float = 0.70 * sqrt(1.0 - pow(y / h, 2.0) * 0.9)
		var zahl: int = floori(weit * 2.0 / 0.33)
		for i: int in zahl:
			if rng.randf() < 0.9:
				_schaedel("knochen", _an(seite, l + (i - (zahl - 1) * 0.5) * 0.33, 0.0, y), 0.36, blick)
		y += 0.36
	for r: int in [-1, 1]:
		var alt: Vector3 = _an(seite, l + r * 0.92, -0.04, 0.05)
		for k: int in 6:
			var u: float = (k + 1.0) / 6.0
			var neu: Vector3 = _an(seite, l + r * 0.92 * sqrt(maxf(0.0, 1.0 - u * u)), -0.06 - 0.08 * sin(PI * u), 0.05 + (h - 0.02) * u)
			_knochen("knochen", alt, neu, 0.25 - 0.08 * u)
			alt = neu
	# Rippenspitzen über der Krone.
	for r: int in [-1, 0, 1]:
		_stein("knochen", "zacke%d" % (rng.randi() % 3), _an(seite, l + r * 0.62, 0.5, h + 0.02), Vector3(0.36, 0.95 - 0.32 * absi(r), 0.36), rng.randf() * TAU, _eigen(0.0, 0.2, 0.2), 0.14)


func _kerker(seite: int, l: float, h: float) -> void:
	for k: int in [-1, 1]:
		var m: float = l + k * 0.95
		var mitte: float = 0.42 + (h - 0.95) * 0.5
		_nische(seite, m, mitte, 0.95, h - 0.95)
		for r: int in [-1, 1]:
			_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, m + r * 0.53, 0.3, mitte), Vector3(0.17, h - 0.8, 0.92), _dreh(seite), _eigen(0.0, 0.4), 0.006)
			_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, m, 0.3, mitte + r * (h - 0.86) * 0.5), Vector3(1.22, 0.17, 0.94), _dreh(seite), _eigen(0.0, 0.5, 0.1), 0.006)
		for i: int in 4:
			setze(&"eisen/schiene", Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(h - 0.85, 0.55, 0.55)), _an(seite, m - 0.33 + i * 0.22, -0.04, 0.38 + (h - 0.85) * 0.5)), _eigen())
		for y: float in [0.85, h - 0.75]:
			setze(&"eisen/schiene", Transform3D(Basis(Vector3.UP, _dreh(seite)) * Basis.from_scale(Vector3(1.08, 0.7, 0.7)), _an(seite, m, 0.02, y)), Color(rng.randf(), -0.6, 0.0, 0.0))


## Eine dunkle Fläche dicht vor dem Mauerwerk. Mit einer Laibung davor sieht
## sie aus wie eine Öffnung in der Mauer.
func _nische(seite: int, l: float, y: float, breit: float, hoch: float) -> void:
	setze(&"mauer/block2", Transform3D(Basis(Vector3.UP, _dreh(seite)) * Basis.from_scale(Vector3(breit, hoch, 0.2)), _an(seite, l, 0.06, y)), Color(0.2, -1.2, 0.0, 0.0))


func _stele(seite: int, l: float, h: float) -> void:
	setze(&"mauer/obelisk", Transform3D(Basis.from_scale(Vector3(0.95, h + 0.85, 0.95)), _an(seite, l, 0.28, 0.0)), _eigen(0.0, 0.2))
	for r: int in [-1, 1]:
		_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, l + r * 0.62, 0.34, h * 0.4), Vector3(0.36, h * 0.8, 0.9), _dreh(seite), _eigen(0.0, 0.4))
	setze(&"rune/wandrune", Transform3D(Basis(Vector3.UP, [0.0, PI, PI * 0.5, -PI * 0.5][seite]), _an(seite, l, 0.0, 0.0)), _eigen())


## Eisendornen und Zinnen auf der Krone, je Bauart in anderem Takt.
func _krone_zier() -> void:
	for seite: int in Raumkarte.SCHRITT:
		var h: float = hoehe(seite)
		var vorn: bool = seite == KampfProbe.Seite.VORN
		var halb: float = (b if laengs(seite) == Vector3.RIGHT else t) - 0.7
		var frei: float = _ausgang * 0.5 + PFOSTEN + 0.3 if seite in ausgaenge else -1.0
		var schritt: float = [2.4, 3.1, 2.9, 0.62, 2.7, 2.5][bauart]
		var l: float = -halb
		while l <= halb:
			if absf(l) > frei:
				match bauart:
					Bauart.ZWINGER:
						var neig := Basis(laengs(seite), (0.26 if seite in [KampfProbe.Seite.VORN, KampfProbe.Seite.LINKS] else -0.26))
						setze(&"eisen/dorn", Transform3D(neig * Basis.from_scale(Vector3(1.15, 0.42 if vorn else 0.8, 1.15)), _an(seite, l, 0.66, h + 0.1)), _eigen())
					Bauart.KETTENHALLE, Bauart.RUNENHOF:
						_stein("mauer", "block%d" % (rng.randi() % 3), _an(seite, l, 0.66, h + (0.2 if vorn else 0.32)), Vector3(0.86, 0.2 if vorn else 0.5, 0.52), _dreh(seite), _eigen(0.0, 0.7, 0.1))
					Bauart.SCHMIEDE:
						setze(&"eisen/schiene", Transform3D(Basis(Vector3.UP, _dreh(seite) + PI * 0.5) * Basis.from_scale(Vector3(1.28, 1.1, 1.6)), _an(seite, l, 0.5, h + 0.15)), _eigen())
					Bauart.GRUFT:
						if vorn:
							_stein("mauer", "zacke%d" % (rng.randi() % 3), _an(seite, l, 0.6, h + 0.02), Vector3(0.4, 0.42, 0.4), rng.randf() * TAU, _eigen(0.0, 0.3, 0.3), 0.14)
			l += schritt * rng.randf_range(0.9, 1.1)
		if bauart == Bauart.ZWINGER:
			# Querstab, an dem die Dornen sitzen.
			for teil: Vector2 in ([Vector2(-halb, -frei), Vector2(frei, halb)] if frei > 0.0 else [Vector2(-halb, halb)]):
				setze(&"eisen/schiene", Transform3D(Basis(Vector3.UP, _dreh(seite)) * Basis.from_scale(Vector3(teil.y - teil.x, 0.7, 0.7)), _an(seite, (teil.x + teil.y) * 0.5, 0.68, h + 0.24)), _eigen())


## Das weithin sichtbare Merkmal der Bauart, außerhalb der Mauern.
func _wahrzeichen() -> void:
	match bauart:
		Bauart.KETTENHALLE:
			# Riesenketten laufen von Turm zu Turm um die Halle.
			kette("eisen", Vector3(-b - 0.7, 3.1, -t - 0.8), Vector3(-1.9, 2.9, -t - 0.9), 0.55, 1.9)
			kette("eisen", Vector3(1.9, 2.9, -t - 0.9), Vector3(b + 0.7, 3.1, -t - 0.8), 0.55, 1.9)
			for x: int in [-1, 1]:
				kette("eisen", Vector3(x * (b + 0.8), 3.1, -t - 0.7), Vector3(x * (b + 0.9), 2.2, -1.9), 0.4, 1.9)
				kette("eisen", Vector3(x * (b + 0.9), 2.2, 1.9), Vector3(x * (b + 0.8), 1.4, t + 0.7), 0.3, 1.9)
				_kaefig(Vector3(x * (b * 0.5), 0.6, -t - 3.6))
		Bauart.GRUFT:
			# Der Raum liegt im Brustkorb eines Riesen: Zu beiden Seiten wölben
			# sich Rippen in gleichem Abstand aus dem Dunst bis über die Krone.
			for seite: int in [KampfProbe.Seite.LINKS, KampfProbe.Seite.RECHTS]:
				var l: float = -t + 0.9
				while l < t - 0.4:
					if seite not in ausgaenge or absf(l) > _ausgang * 0.5 + 1.7:
						var h: float = hoehe(seite)
						var alt: Vector3 = _an(seite, l - 0.4, 1.7, -5.5)
						for k: int in 16:
							var u: float = (k + 1.0) / 16.0
							var bogen: Vector2 = Vector2(1.7, -5.5).bezier_interpolate(Vector2(2.7, -0.5), Vector2(2.4, h + 2.3), Vector2(-0.05, h + 1.75), u)
							var neu: Vector3 = _an(seite, l - 0.4 + 0.8 * u, bogen.x, bogen.y)
							_knochen("knochen", alt, neu, 0.52 * pow(1.0 - (k / 16.0), 0.85) + 0.03)
							alt = neu
					l += 1.9
		Bauart.RUINE when variante == 1:
			# Obsidian bricht ringsum durch die Mauern.
			for seite: int in [KampfProbe.Seite.HINTEN, KampfProbe.Seite.LINKS, KampfProbe.Seite.RECHTS]:
				for l: float in _stellen(seite, 1.9):
					var gross: float = rng.randf_range(0.75, 1.2)
					for k: int in 3:
						var kipp := Basis(laengs(seite), (0.62 if seite in [KampfProbe.Seite.VORN, KampfProbe.Seite.LINKS] else -0.62) * rng.randf_range(0.5, 1.2)) * Basis(hinaus(seite), rng.randf_range(-0.5, 0.5))
						setze(StringName("obsidian/zacke%d" % k), Transform3D(kipp * Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(0.85, 3.4 - 0.7 * k, 0.85) * gross), _an(seite, l + (k - 1) * 0.55, 0.85, 0.5)), _eigen(0.0, 0.0))
		Bauart.ZWINGER:
			for x: int in [-1, 1]:
				_kaefig(Vector3(x * (b * 0.5 + 0.4), 1.1, -t - 3.2))
				_kaefig(Vector3(x * (b + 3.4), 0.7, -t * 0.55))
		Bauart.SCHMIEDE:
			# Aus dem Sockel vor dem Raum stürzt Glut in den Abgrund.
			for x: int in [-1, 1]:
				var ort: float = x * (b * 0.5 + 0.6)
				for k: int in 6:
					setze(StringName("glut/quader%d" % (k % 3)), Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(1.6, 1.75 - 0.12 * k, 0.8)), Vector3(ort, -0.75 - 1.2 * k, t + 1.42 + 0.05 * k)), _eigen())
				for r: int in [-1, 1]:
					_stein("aussen", "block%d" % (rng.randi() % 3), Vector3(ort + r * 0.62, -0.5, t + 1.35), Vector3(0.34, 1.2, 0.9), 0.0, _eigen(0.0, 0.2))
				_stein("aussen", "block%d" % (rng.randi() % 3), Vector3(ort, 0.12, t + 1.38), Vector3(1.6, 0.34, 1.0), 0.0, _eigen(0.0, 0.3))
		Bauart.RUNENHOF:
			# Schwebende Monolithe über dem Abgrund.
			for x: int in [-1, 1]:
				for z: float in [-t - 5.2, -t * 0.35]:
					var ort := Vector3(x * (b * (0.62 if z < -t else 1.0) + (0.0 if z < -t else 4.6)), -1.6, z)
					setze(&"mauer/obelisk", Transform3D(Basis(Vector3.UP, 0.35 * x) * Basis.from_scale(Vector3(1.9, 5.4, 1.9)), ort), _eigen(0.0, 0.3))
					setze(&"rune/obeliskrune", Transform3D(Basis(Vector3.UP, 0.35 * x) * Basis.from_scale(Vector3(1.9, 2.1, 1.9)), ort - Vector3(0.0, 0.7, 0.0)), _eigen())


## Ein Eisenkäfig an einer Kette, die nach oben aus dem Bild läuft.
func _kaefig(ort: Vector3) -> void:
	for h: float in [0.0, 0.8, 1.6]:
		setze(&"eisen/reif", Transform3D(Basis.from_scale(Vector3(1.5, 0.8, 1.5)), ort + Vector3(0.0, h, 0.0)), _eigen())
	for i: int in 9:
		var w: float = TAU * i / 9.0
		setze(&"eisen/schiene", Transform3D(Basis(Vector3.UP, -w) * Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(1.7, 0.6, 0.6)), ort + Vector3(cos(w) * 0.75, 0.83, sin(w) * 0.75)), _eigen())
		setze(&"eisen/schiene", Transform3D(Basis(Vector3.UP, -w) * Basis(Vector3.BACK, 0.75 + PI * 0.5) * Basis.from_scale(Vector3(1.0, 0.6, 0.6)), ort + Vector3(cos(w) * 0.42, 2.0, sin(w) * 0.42)), _eigen())
	setze(&"mauer/achtkant", Transform3D(Basis.from_scale(Vector3(1.4, 0.1, 1.4)), ort - Vector3(0.0, 0.05, 0.0)), _eigen())
	kette("eisen", ort + Vector3(0.0, 2.35, 0.0), ort + Vector3(signf(ort.x) * 1.5, 13.0, -3.0), 0.0, 1.1)


## Kleines Streugut am Fuß der Wände und in den Ecken hinter den Schalen. Es
## liegt höchstens 0,25 m vor der Wand, so weit reicht der Held nicht heran.
func _streugut() -> void:
	for seite: int in Raumkarte.SCHRITT:
		var stellen: Array[float] = _stellen(seite, 2.1)
		for l: float in stellen:
			var was: float = rng.randf()
			var hier: float = l + rng.randf_range(-0.8, 0.8)
			if was < 0.45:
				for i: int in rng.randi_range(2, 5):
					_stein("mauer", "schutt%d" % (rng.randi() % 3), _an(seite, hier + rng.randf_range(-0.5, 0.5), rng.randf_range(-0.14, 0.02), 0.05), Vector3.ONE * rng.randf_range(0.10, 0.28), rng.randf() * TAU, _eigen(0.0, 0.7), 0.7)
			elif was < 0.62:
				# Ein Stück Kette, das von der Wand gefallen ist.
				var ende: Vector3 = _an(seite, hier + 1.1, -0.12, 0.05)
				kette("eisen", _an(seite, hier, -0.06, 0.05), ende, 0.0, 0.5)
			elif was < (0.9 if bauart == Bauart.GRUFT else 0.72) and bauart in [Bauart.GRUFT, Bauart.ZWINGER, Bauart.KETTENHALLE]:
				for i: int in rng.randi_range(3, 6):
					setze(StringName("knochen/binder%d" % (i % 3)), Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3))) * Basis.from_scale(Vector3(rng.randf_range(0.4, 0.75), 0.16, 0.12)), _an(seite, hier + rng.randf_range(-0.35, 0.35), rng.randf_range(-0.18, 0.0), 0.05 + 0.03 * i)), _eigen())
				_schaedel("knochen", _an(seite, hier, -0.1, 0.02), 0.32, rng.randf_range(-0.9, 0.9))
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			for i: int in 5:
				_stein("mauer", "schutt%d" % (rng.randi() % 3), Vector3(x * (b - rng.randf_range(0.02, 0.35)), 0.05, z * (t - rng.randf_range(0.02, 0.35))), Vector3.ONE * rng.randf_range(0.12, 0.34), rng.randf() * TAU, _eigen(0.0, 0.7), 0.7)
