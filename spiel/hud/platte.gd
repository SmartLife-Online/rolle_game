extends ColorRect
## Tafel aus geschwärztem Eisen als Grund einer Anzeige (platte.gdshader).


func _init(glut: float = 0.25, deckung: float = 0.84, beschlag: float = 1.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_behind_parent = true
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://spiel/hud/platte.gdshader")
	stoff.set_shader_parameter("glut", glut)
	stoff.set_shader_parameter("deckung", deckung)
	stoff.set_shader_parameter("beschlag", beschlag)
	material = stoff
	resized.connect(func() -> void: stoff.set_shader_parameter("groesse", size))


func setze(name_wert: String, wert: Variant) -> void:
	(material as ShaderMaterial).set_shader_parameter(name_wert, wert)
