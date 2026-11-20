extends Control

const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	var bg := ColorRect.new()
	bg.color = Color(0.01, 0.08, 0.18)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var label := Label.new()
	label.text = "OCEAN — %s aboard %s" % [GameState.pirate_name, GameState.vessel_name]
	label.position = Vector2(80, 60)
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
	add_child(label)

	var hint := Label.new()
	hint.text = "Underwater gameplay coming soon. Press Esc to return to menu."
	hint.position = Vector2(80, 120)
	hint.add_theme_font_override("font", font)
	hint.add_theme_font_size_override("font_size", 18)
	add_child(hint)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		SceneDirector.request_transition(&"main_menu")
