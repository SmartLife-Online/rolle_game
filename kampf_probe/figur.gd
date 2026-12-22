class_name Figur
extends RefCounted
## Vorlage einer Figur aus einer Datei, eingerichtet mit
## werkzeuge/figuren_einrichten.gd, mit Animationsbibliotheken und einem Clip
## je Rolle. Held und Gegner laden ihre Figur hiermit: laden() lädt und prüft
## einmal und meldet jeden Fehler einmal, erzeuge() baut daraus beliebig viele
## Exemplare.

## Deckkraft der Färbung, die bei Treffer, Ausweichen und Ähnlichem über der
## Figur liegt.
const DECKKRAFT: float = 0.55

## Maßstab gegenüber der Datei.
var groesse: float
## Clip je Rolle, nur geprüfte Einträge.
var clips: Dictionary[String, String] = {}
var tempo: Dictionary[String, float] = {}
var ueberblenden: float
## Überblendzeit beim Wechsel in eine Rolle, wo sie von `ueberblenden` abweicht.
var ueberblenden_je_rolle: Dictionary[String, float] = {}
## Rollen, bei deren Beginn ein Clip weiterspielt, den schon die Rolle davor
## spielt. Jede andere Rolle beginnt ihren Clip von vorn.
var weiterspielen: Array[String] = []
var _szene: PackedScene
var _sohlen: Array[PackedVector4Array] = []
var _bibliotheken: Dictionary[String, AnimationLibrary] = {}


## Lädt die Figur und prüft Skelett, Bibliotheken und den Clip jeder Rolle.
## Liefert null für die Grundformen: bei leerem Pfad still, bei einem Fehler
## mit Meldung samt Pfad. Mit `streng` gilt auch ein fehlender Clip als Fehler,
## sonst spielt die Rolle ohne gültigen Clip nichts. `wer` steht in den
## Meldungen, etwa "des Imps", `folge` sagt, was dann gilt. `werte_name`
## ist der Anfang der Namen in KampfWerte, etwa "imp" für imp_clips.
## `groesse_name` nennt den Wert der Größe, wenn er nicht
## `werte_name`_figur_groesse heißt, etwa bei geteilten Clips.
## `blende_je_rolle` gilt beim Wechsel in die genannte Rolle statt `blende`.
## `rollen_weiterspielen` nennt die Rollen, die einen laufenden Clip gleichen
## Namens fortsetzen, statt ihn von vorn zu beginnen.
static func laden(pfad: String, figur_groesse: float, rollen: Array[String], rollen_clips: Dictionary[String, String],
		clip_tempo: Dictionary[String, float], bibliotheken: Dictionary[String, String], blende: float,
		blende_je_rolle: Dictionary[String, float], rollen_weiterspielen: Array[String], streng: bool, wer: String,
		folge: String, werte_name: String, groesse_name: String = "") -> Figur:
	if pfad.is_empty():
		return null
	if figur_groesse <= 0.0:
		push_error("Größe der Figur %s muss über 0 liegen (KampfWerte.%s = %s). %s" % [
				wer, groesse_name if not groesse_name.is_empty() else werte_name + "_figur_groesse", figur_groesse, folge])
		return null
	var szene := load(pfad) as PackedScene
	var probe: Node = szene.instantiate() if szene != null else null
	if not probe is Node3D:
		push_error("Figur %s nicht ladbar: %s. %s" % [wer, pfad, folge])
		if probe != null:
			probe.free()
		return null
	# Die Bibliotheken sprechen das Skelett als %GeneralSkeleton an. So heißt es
	# nur nach dem Einrichten mit werkzeuge/figuren_einrichten.gd.
	var eingerichtet: bool = probe.get_node_or_null("%GeneralSkeleton") is Skeleton3D
	probe.free()
	if not eingerichtet:
		push_error("Figur %s ohne %%GeneralSkeleton: %s. Einrichten mit werkzeuge/figuren_einrichten.gd, dann importieren. %s" % [
				wer, pfad, folge])
		return null

	var figur := Figur.new()
	figur._szene = szene
	figur.groesse = figur_groesse
	figur.tempo = clip_tempo
	figur.ueberblenden = blende
	figur.ueberblenden_je_rolle = blende_je_rolle
	for eine: String in blende_je_rolle:
		if not eine in rollen:
			push_error("Unbekannte Rolle in KampfWerte.%s_rollen_ueberblenden: %s" % [werte_name, eine])
	figur.weiterspielen = rollen_weiterspielen
	for eine: String in rollen_weiterspielen:
		if not eine in rollen:
			push_error("Unbekannte Rolle in KampfWerte.%s_rollen_weiterspielen: %s" % [werte_name, eine])
	for name_bibliothek: String in bibliotheken:
		var bibliothek_pfad: String = bibliotheken[name_bibliothek]
		var bibliothek := load(bibliothek_pfad) as AnimationLibrary
		if bibliothek == null:
			push_error("Animationsbibliothek '%s' nicht ladbar: %s" % [name_bibliothek, bibliothek_pfad])
			continue
		figur._bibliotheken[name_bibliothek] = bibliothek
	var vollstaendig: bool = figur._pruefe_clips(rollen, rollen_clips, streng, wer, folge, werte_name)
	return figur if vollstaendig or not streng else null


## Prüft einmal beim Laden, ob jede Rolle einen Clip hat, den eine Bibliothek
## kennt. Eine Rolle ohne gültigen Clip wird hier gemeldet und spielt danach
## nichts, statt bei jedem Wechsel erneut zu melden. Liefert, ob jede Rolle
## einen gültigen Clip hat.
func _pruefe_clips(rollen: Array[String], rollen_clips: Dictionary[String, String], streng: bool, wer: String,
		folge: String, werte_name: String) -> bool:
	var vollstaendig: bool = true
	var zusatz: String = (" " + folge) if streng else ""
	for eine: String in rollen:
		var clip: String = rollen_clips.get(eine, "")
		if clip.is_empty():
			push_error("Rolle '%s' %s hat keinen Clip in KampfWerte.%s_clips.%s" % [eine, wer, werte_name, zusatz])
			vollstaendig = false
		elif not _kennt_clip(clip):
			push_error("Clip '%s' für die Rolle '%s' %s fehlt in den Animationsbibliotheken.%s" % [clip, eine, wer, zusatz])
			vollstaendig = false
		else:
			clips[eine] = clip
	for unbekannt: String in rollen_clips:
		if not unbekannt in rollen:
			push_error("Unbekannte Rolle in KampfWerte.%s_clips: %s" % [werte_name, unbekannt])
	for clip: String in tempo:
		if not clip in rollen_clips.values():
			push_error("Tempo für einen Clip, den keine Rolle nutzt, in KampfWerte.%s_clip_tempo: %s" % [werte_name, clip])
	return vollstaendig


## Nur diesen Clip der Vorlage bearbeiten. Die geladene Bibliothek
## bleibt für alle anderen Figuren unverändert.
func eigener_clip(rolle: String) -> Animation:
	var pfad: String = clips[rolle]
	var sammlung: String = pfad.get_slice("/", 0)
	var name_clip: String = pfad.get_slice("/", 1)
	var quelle: AnimationLibrary = _bibliotheken[sammlung]
	var kopie := quelle.get_animation(name_clip).duplicate() as Animation
	var eigene := AnimationLibrary.new()
	for eintrag: StringName in quelle.get_animation_list():
		eigene.add_animation(eintrag, kopie if eintrag == name_clip else quelle.get_animation(eintrag))
	_bibliotheken[sammlung] = eigene
	return kopie


## Kennt eine Bibliothek den Clip "bibliothek/clip"?
func _kennt_clip(clip: String) -> bool:
	var teile: PackedStringArray = clip.split("/", true, 1)
	if teile.size() != 2 or not _bibliotheken.has(teile[0]):
		return false
	return _bibliotheken[teile[0]].has_animation(teile[1])


## Baut ein Exemplar: die Figur im Maßstab `groesse` in einer Hülle ohne
## Maßstab, mit einem AnimationPlayer, an dem
## jede Bibliothek unter ihrem Namen hängt. Für eigene Übergänge kann die
## Figur eine Spezialisierung von Exemplar mitbringen.
func erzeuge(exemplar: Exemplar = Exemplar.new()) -> Exemplar:
	exemplar._figur = self
	exemplar.knoten = Node3D.new()
	exemplar.knoten.name = "Figur"
	var modell := _szene.instantiate() as Node3D
	modell.scale = Vector3.ONE * groesse
	exemplar.knoten.add_child(modell)
	exemplar.skelett = modell.get_node("%GeneralSkeleton") as Skeleton3D

	exemplar.animation = AnimationPlayer.new()
	# Im Physiktakt wie die Zustandsautomaten, die die Clips starten. So bleibt
	# ein Clip bei jeder Bildrate auf die Zeiten aus den Werten abgestimmt.
	exemplar.animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	modell.add_child(exemplar.animation)
	for name_bibliothek: String in _bibliotheken:
		exemplar.animation.add_animation_library(name_bibliothek, _bibliotheken[name_bibliothek])
	return exemplar


# Die lokalen Stützpunkte beider Sohlen nur einmal aus dem jeweiligen Netz lesen.
# Pro Punkt je ein gewichteter Vektor für Unterschenkel, Fuß und Zehen.
func sohlen(netz: MeshInstance3D, skelett: Skeleton3D, fuesse: Array[int]) -> Array[PackedVector4Array]:
	if not _sohlen.is_empty():
		return _sohlen
	_sohlen.assign([PackedVector4Array(), PackedVector4Array()])
	# An Textur- und Materialnähten liegen mehrere Eckpunkte mit identischen
	# Beiträgen aller drei Knochen. Für das Minimum genügt jeweils einer.
	var gesehen: Array[Dictionary] = [{}, {}]
	var haut := netz.skin
	var indizes := PackedInt32Array()
	for i: int in haut.get_bind_count():
		var k := haut.get_bind_bone(i)
		indizes.append(k if k >= 0 else skelett.find_bone(haut.get_bind_name(i)))
	for flaeche: int in netz.mesh.get_surface_count():
		var daten: Array = netz.mesh.surface_get_arrays(flaeche)
		var orte: PackedVector3Array = daten[Mesh.ARRAY_VERTEX]
		var knochen: PackedInt32Array = daten[Mesh.ARRAY_BONES]
		var gewichte: PackedFloat32Array = daten[Mesh.ARRAY_WEIGHTS]
		var anzahl := knochen.size() / orte.size()
		for j: int in orte.size():
			if orte[j].y * groesse > 0.42:
				continue
			var anfang := j * anzahl
			var staerkster := anfang
			for r: int in range(anfang + 1, anfang + anzahl):
				if gewichte[r] > gewichte[staerkster]:
					staerkster = r
			var k := indizes[knochen[staerkster]]
			var i := 0 if k < fuesse[1] else 1
			if k < fuesse[i] or k > fuesse[i] + 1:
				continue
			var punkt := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
			for r: int in range(anfang, anfang + anzahl):
				if gewichte[r] == 0.0:
					continue
				var bindung := knochen[r]
				var v := haut.get_bind_pose(bindung) * orte[j]
				var nr := indizes[bindung] - fuesse[i] + 1
				assert(nr >= 0 and nr < 3)
				punkt[nr] += Vector4(v.x, v.y, v.z, 1.0) * gewichte[r]
			if not gesehen[i].has(punkt):
				gesehen[i][punkt] = true
				_sohlen[i].append_array(punkt)
	return _sohlen


## Eine Figur im Spiel. Die Hülle `knoten` blickt nach +Z und hat keinen
## Maßstab, die Figur darin den Maßstab der Vorlage.
class Exemplar:
	extends RefCounted

	var knoten: Node3D
	var skelett: Skeleton3D
	var animation: AnimationPlayer
	var faerbung: StandardMaterial3D
	var _figur: Figur
	var _gespielte_rolle: String = ""

	## Startet den Clip der Rolle, sobald sie wechselt, mit der Überblendzeit
	## dieser Rolle. Teilen sich zwei aufeinanderfolgende Rollen einen Clip,
	## beginnt er von vorn. Nur in einer Rolle aus `weiterspielen` läuft er
	## weiter, wo er steht.
	func spiele(rolle: String) -> void:
		if rolle == _gespielte_rolle:
			return
		_gespielte_rolle = rolle
		var clip: String = _figur.clips.get(rolle, "")
		if clip.is_empty():
			return
		var clip_tempo: float = _figur.tempo.get(clip, 1.0)
		var derselbe: bool = animation.current_animation == clip
		animation.play(clip, _figur.ueberblenden_je_rolle.get(rolle, _figur.ueberblenden), clip_tempo)
		# play() lässt einen laufenden Clip gleichen Namens weiterlaufen.
		if derselbe and not rolle in _figur.weiterspielen:
			animation.seek(0.0, true)

	## Nur der Held braucht diese Schicht. Die Dämonen leuchten im eigenen
	## Material. Selbst bei Alpha null würde Godot jedes Netz erneut zeichnen.
	func richte_faerbung_ein() -> void:
		faerbung = StandardMaterial3D.new()
		faerbung.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		faerbung.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		faerbung.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
		for teil: Node in knoten.find_children("*", "MeshInstance3D", true, false):
			(teil as MeshInstance3D).material_overlay = faerbung

	## Legt einen Effekt halbdurchsichtig über die Figur. Durchsichtig heißt:
	## kein Effekt.
	func faerbe(effekt: Color) -> void:
		faerbung.albedo_color = Color(effekt, effekt.a * DECKKRAFT)
