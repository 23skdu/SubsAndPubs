extends Control

const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var status: Label = null
var waves_left: int = 0
var captain_hp: int = 0

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	waves_left = PirateCove.encounter_waves(40)
	captain_hp = PirateCove.captain_health(40)
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.15, 0.05, 0.05)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "PIRATE COVE - TRAP!"
	title.position = Vector2(40, 30)
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.95, 0.4, 0.4))
	add_child(title)

	status = Label.new()
	status.position = Vector2(40, 100)
	status.add_theme_font_override("font", font)
	status.add_theme_font_size_override("font_size", 20)
	add_child(status)
	_update_status()

	var fight_btn := Button.new()
	fight_btn.text = "FIGHT (auto-resolve)"
	fight_btn.position = Vector2(40, 180)
	fight_btn.custom_minimum_size = Vector2(260, 48)
	fight_btn.add_theme_font_override("font", font)
	fight_btn.pressed.connect(_resolve_fight)
	add_child(fight_btn)

	var flee_btn := Button.new()
	flee_btn.text = "FLEE"
	flee_btn.position = Vector2(40, 240)
	flee_btn.custom_minimum_size = Vector2(260, 48)
	flee_btn.add_theme_font_override("font", font)
	flee_btn.pressed.connect(func(): SceneDirector.request_transition(&"underwater"))
	add_child(flee_btn)

func _update_status() -> void:
	status.text = "Waves: %d   Captain HP: %d" % [waves_left, captain_hp]

func _resolve_fight() -> void:
	# Simple auto-resolve: torpedoes deal damage
	var dmg: int = GameState.torpedoes * 20
	captain_hp = max(0, captain_hp - dmg)
	GameState.torpedoes = 0
	waves_left = max(0, waves_left - 1)
	if captain_hp <= 0 and waves_left <= 0:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		GameState.gold += PirateCove.reward_gold(40, rng)
		SaveSystem.save_game()
		status.text = "Victory! Loot taken."
		return
	_update_status()
	status.text += "  (Captain still standing)"
