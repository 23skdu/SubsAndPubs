extends Control

const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var info: Label = null

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.1, 0.18)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "WORLD MAP"
	title.position = Vector2(40, 30)
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
	add_child(title)

	info = Label.new()
	info.position = Vector2(40, 90)
	info.add_theme_font_override("font", font)
	info.add_theme_font_size_override("font_size", 16)
	add_child(info)
	_refresh_info()

	var nodes := VBoxContainer.new()
	nodes.position = Vector2(40, 150)
	add_child(nodes)

	var rng := RandomNumberGenerator.new()
	rng.seed = GameState.region_progress + 1
	var generated: Array[Dictionary] = RegionGenerator.generate(40, rng)
	for n in generated:
		var btn := Button.new()
		var target_depth: int = int(n.get("depth", 40))
		var cost: int = Navigation.travel_cost(GameState.current_depth, target_depth, int(GameState.upgrades.get("engine_speed", 0)))
		btn.text = "Dive to depth %d (rum %d)" % [target_depth, cost]
		btn.custom_minimum_size = Vector2(360, 44)
		btn.add_theme_font_override("font", font)
		btn.pressed.connect(func():
			if GameState.rum >= cost:
				GameState.rum -= cost
				GameState.current_depth = target_depth
				SaveSystem.save_game()
				SceneDirector.request_transition(&"underwater")
			else:
				info.text = "Not enough rum (need %d, have %d)." % [cost, GameState.rum]
		)
		nodes.add_child(btn)

	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(40, 600)
	back.custom_minimum_size = Vector2(160, 44)
	back.add_theme_font_override("font", font)
	back.pressed.connect(func(): SceneDirector.request_transition(&"underwater"))
	add_child(back)

func _refresh_info() -> void:
	if info:
		info.text = "Rum: %d  Gold: %d  Region: %d  Current depth: %dm" % [
			GameState.rum, GameState.gold, GameState.region_progress, GameState.current_depth
		]