class_name Raumwechsel
extends CanvasLayer
## Der Übergang zwischen zwei Räumen: Das letzte Bild des verlassenen Raums
## verglimmt vom Helden aus über dem neuen, unter der Anzeige. Der neue Raum
## läuft dabei schon, es gibt keine Wartezeit.

const DAUER: float = 0.30

var _abzug := SubViewport.new()
var _bild := TextureRect.new()
var _uhr: float = DAUER


func _ready() -> void:
	# Die Anzeige liegt auf Ebene 1.
	layer = 0
	_abzug.disable_3d = true
	_abzug.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_abzug)
	var quelle := TextureRect.new()
	quelle.texture = get_viewport().get_texture()
	quelle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_abzug.add_child(quelle)
	_bild.texture = _abzug.get_texture()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://spiel/raeume/raumwechsel.gdshader")
	_bild.material = stoff
	_bild.visible = false
	add_child(_bild)
	set_process(false)


## Hält das letzte Bild des Raums fest und beginnt den Übergang. Dafür zeichnet
## die Grafikkarte ihn einmal ohne die Anzeige, sonst stünden deren alte und
## neue Zeilen übereinander. Der Aufruf kommt, bevor der neue Raum entsteht.
func beginne() -> void:
	_zeichne_ohne_anzeige()
	var groesse := Vector2i(get_viewport().get_visible_rect().size)
	_abzug.size = groesse
	_abzug.render_target_update_mode = SubViewport.UPDATE_ONCE
	var stoff := _bild.material as ShaderMaterial
	stoff.set_shader_parameter(&"seitenverhaeltnis", float(groesse.x) / groesse.y)
	stoff.set_shader_parameter(&"lauf", 0.0)
	_uhr = 0.0
	_bild.visible = true
	set_process(true)


func _zeichne_ohne_anzeige() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var schirm: RID = get_viewport().get_viewport_rid()
	var anzeigen: Array[CanvasLayer] = []
	for knoten: Node in get_tree().root.find_children("*", "CanvasLayer", true, false):
		var ebene := knoten as CanvasLayer
		if ebene != self and ebene.visible and ebene.get_viewport() == get_viewport():
			anzeigen.append(ebene)
	for ebene: CanvasLayer in anzeigen:
		RenderingServer.viewport_remove_canvas(schirm, ebene.get_canvas())
	_bild.visible = false
	RenderingServer.force_draw(false)
	for ebene: CanvasLayer in anzeigen:
		RenderingServer.viewport_attach_canvas(schirm, ebene.get_canvas())
		RenderingServer.viewport_set_canvas_stacking(schirm, ebene.get_canvas(), ebene.layer, ebene.get_index())
		RenderingServer.viewport_set_canvas_transform(schirm, ebene.get_canvas(), ebene.transform)


func _process(_delta: float) -> void:
	_uhr += KampfProbe.bildzeit
	(_bild.material as ShaderMaterial).set_shader_parameter(&"lauf", minf(1.0, _uhr / DAUER))
	if _uhr >= DAUER:
		_bild.visible = false
		set_process(false)
