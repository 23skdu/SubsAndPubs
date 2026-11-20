extends Control

const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var pirate_input: LineEdit = null
var vessel_input: LineEdit = null
var status_label: Label = null

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.1, 0.22)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "NAME YOUR PIRATE & VESSEL"
	title.position = Vector2(80, 60)
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
	add_child(title)

	var pirate_label := Label.new()
	pirate_label.text = "PIRATE NAME"
	pirate_label.position = Vector2(80, 180)
	pirate_label.add_theme_font_override("font", font)
	pirate_label.add_theme_font_size_override("font_size", 20)
	add_child(pirate_label)

	pirate_input = LineEdit.new()
	pirate_input.position = Vector2(80, 210)
	pirate_input.custom_minimum_size = Vector2(400, 40)
	pirate_input.placeholder_text = "e.g. Black Barnaby"
	add_child(pirate_input)

	var vessel_label := Label.new()
	vessel_label.text = "VESSEL NAME"
	vessel_label.position = Vector2(80, 280)
	vessel_label.add_theme_font_override("font", font)
	vessel_label.add_theme_font_size_override("font_size", 20)
	add_child(vessel_label)

	vessel_input = LineEdit.new()
	vessel_input.position = Vector2(80, 310)
	vessel_input.custom_minimum_size = Vector2(400, 40)
	vessel_input.placeholder_text = "e.g. The Rusty Eel"
	add_child(vessel_input)

	status_label = Label.new()
	status_label.position = Vector2(80, 380)
	status_label.add_theme_font_override("font", font)
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", Color(0.95, 0.4, 0.4))
	add_child(status_label)

	var confirm_btn := Button.new()
	confirm_btn.text = "SET SAIL"
	confirm_btn.position = Vector2(80, 430)
	confirm_btn.custom_minimum_size = Vector2(220, 52)
	confirm_btn.add_theme_font_override("font", font)
	confirm_btn.add_theme_font_size_override("font_size", 24)
	confirm_btn.pressed.connect(_on_confirm)
	add_child(confirm_btn)

	var back_btn := Button.new()
	back_btn.text = "BACK"
	back_btn.position = Vector2(320, 430)
	back_btn.custom_minimum_size = Vector2(160, 52)
	back_btn.add_theme_font_override("font", font)
	back_btn.add_theme_font_size_override("font_size", 20)
	back_btn.pressed.connect(func(): SceneDirector.request_transition(&"main_menu"))
	add_child(back_btn)

	pirate_input.grab_focus()

func _on_confirm() -> void:
	var pn: String = pirate_input.text.strip_edges()
	var vn: String = vessel_input.text.strip_edges()
	if pn.is_empty() or vn.is_empty():
		status_label.text = "Both names are required."
		return
	GameState.pirate_name = pn
	GameState.vessel_name = vn
	SceneDirector.request_transition(&"underwater")
