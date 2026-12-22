extends CanvasLayer
## Die Pause im Einsatz. Esc hält ihn an und fragt, ob das Spiel enden soll. Ein
## zweites Esc oder „Weiterspielen“ setzt ihn fort. Die Tafel nennt vorher, was
## das Beenden kostet (Einsatz.folge_beim_beenden()).
##
## Esc liest nur diese Tafel. Sie nimmt das Ereignis vor jedem _process()
## entgegen, sonst öffnete derselbe Tastendruck die Pause nach dem Schließen neu.

const Platte = preload("res://spiel/hud/platte.gd")
const THEMA: Theme = preload("res://spiel/hud/hud_thema.tres")
const RAND := Vector2i(46, 30)
const TEXTBREITE: float = 560.0
const KNOPFBREITE: float = 262.0
## So dicht liegt der Schleier hinter der Tafel. Das Ergebnis des Einsatzes steht
## selbst in der Bildmitte und ragte sonst hinter ihr hervor.
const SCHLEIER_KAMPF: float = 0.62
const SCHLEIER_ERGEBNIS: float = 0.97

var _einsatz: Einsatz
var _haelt_an: bool = false
var _schleier := ColorRect.new()
var _folge := Label.new()
var _weiter := Button.new()


func _init(einsatz: Einsatz) -> void:
	_einsatz = einsatz
	name = "Pause"
	# Über dem Einsatz und der Anzeige des Spiels.
	layer = 3
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _ready() -> void:
	# Die Fläche fängt Klicks ab, solange die Tafel offen ist.
	var flaeche := Control.new()
	flaeche.theme = THEMA
	flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(flaeche)
	_schleier.color = Color(0.02, 0.012, 0.014)
	_schleier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_schleier.set_anchors_preset(Control.PRESET_FULL_RECT)
	flaeche.add_child(_schleier)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	flaeche.add_child(mitte)
	var tafel := PanelContainer.new()
	tafel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	mitte.add_child(tafel)
	tafel.add_child(Platte.new(0.5, 0.95))
	var rahmen := MarginContainer.new()
	for seite: String in ["margin_left", "margin_right"]:
		rahmen.add_theme_constant_override(seite, RAND.x)
	for seite: String in ["margin_top", "margin_bottom"]:
		rahmen.add_theme_constant_override(seite, RAND.y)
	tafel.add_child(rahmen)
	var inhalt := VBoxContainer.new()
	inhalt.add_theme_constant_override("separation", 14)
	rahmen.add_child(inhalt)

	var titel := Label.new()
	titel.text = "Pause"
	titel.theme_type_variation = &"HudErgebnis"
	titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inhalt.add_child(titel)
	_folge.name = "PauseFolge"
	_folge.add_theme_font_size_override("font_size", 19)
	_folge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_folge.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_folge.custom_minimum_size.x = TEXTBREITE
	inhalt.add_child(_folge)
	var knoepfe := HBoxContainer.new()
	knoepfe.alignment = BoxContainer.ALIGNMENT_CENTER
	knoepfe.add_theme_constant_override("separation", 18)
	inhalt.add_child(knoepfe)
	_weiter.name = "PauseWeiter"
	_weiter.text = "Weiterspielen (Esc)"
	_weiter.pressed.connect(schliesse)
	var ende := Button.new()
	ende.name = "PauseBeenden"
	ende.text = "Spiel beenden"
	ende.pressed.connect(_beende_spiel)
	for knopf: Button in [_weiter, ende]:
		knopf.custom_minimum_size.x = KNOPFBREITE
		knoepfe.add_child(knopf)


func _input(ereignis: InputEvent) -> void:
	if not ereignis.is_action_pressed("beenden"):
		return
	get_viewport().set_input_as_handled()
	if visible:
		schliesse()
	else:
		oeffne()


## Ohne Einsatz gibt es keine Pause mehr, die Basis läuft weiter.
func _exit_tree() -> void:
	if _haelt_an:
		_haelt_an = false
		get_tree().paused = false


func oeffne() -> void:
	_folge.text = "Willst du das Spiel beenden? %s" % _einsatz.folge_beim_beenden()
	_schleier.color.a = SCHLEIER_KAMPF if _einsatz.ausgang == null else SCHLEIER_ERGEBNIS
	visible = true
	_haelt_an = true
	get_tree().paused = true
	_weiter.grab_focus()


func schliesse() -> void:
	if not visible:
		return
	visible = false
	# Ein schneller Klick oder die Leertaste auf dem Knopf gilt noch im nächsten
	# Physikschritt als gerade gedrückt. Der Held schlüge sonst sofort zu.
	var baum: SceneTree = get_tree()
	for i in 2:
		await baum.physics_frame
	if _haelt_an and not visible:
		_haelt_an = false
		baum.paused = false


## Wie beim Schließen des Fensters: Zuerst sichert das Spiel die Spielzeit.
func _beende_spiel() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()
