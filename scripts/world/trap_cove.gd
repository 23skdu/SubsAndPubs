extends Control

const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"
const SubmarineScene: PackedScene = preload("res://scenes/actors/submarine.tscn")
const MonsterScene: PackedScene = preload("res://scenes/actors/monster.tscn")
const TorpedoScene: PackedScene = preload("res://scenes/actors/torpedo.tscn")
const DepthChargeScene: PackedScene = preload("res://scenes/actors/depth_charge.tscn")
const ExplosionScene: PackedScene = preload("res://scenes/effects/explosion.tscn")

var font: FontFile = null
var arena: Node2D = null
var submarine: CharacterBody2D = null
var hud: Label = null
var depth: int = 40
var waves_left: int = 0
var wave_timer: float = 0.0
var spawning: bool = false

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	waves_left = PirateCove.encounter_waves(depth)
	_build_ui()
	_build_arena()
	_spawn_wave()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.15, 0.05, 0.05, 0.6)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	hud = Label.new()
	hud.position = Vector2(20, 20)
	hud.add_theme_font_override("font", font)
	hud.add_theme_font_size_override("font_size", 18)
	hud.add_theme_color_override("font_color", Color(0.95, 0.8, 0.8))
	add_child(hud)
	_update_hud()

func _build_arena() -> void:
	arena = Node2D.new()
	add_child(arena)
	submarine = SubmarineScene.instantiate()
	submarine.position = Vector2(0, 0)
	arena.add_child(submarine)
	var cam := Camera2D.new()
	cam.enabled = true
	submarine.add_child(cam)

func _spawn_wave() -> void:
	if waves_left <= 0:
		_victory()
		return
	waves_left -= 1
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var count: int = MonsterSpawn.spawn_count(depth, rng)
	for i in range(count):
		var m: Node = MonsterScene.instantiate()
		m.monster_type = MonsterSpawn.pick_monster(depth, rng)
		m.position = Vector2(rng.randf_range(-300, 300), rng.randf_range(-200, 200))
		m.target = submarine
		arena.add_child(m)
	# captain
	var cap: Node = MonsterScene.instantiate()
	cap.monster_type = "diver_pirate"
	cap.hp = PirateCove.captain_health(depth)
	cap.damage = 10
	cap.position = Vector2(0, -250)
	cap.target = submarine
	arena.add_child(cap)
	_update_hud()

func _process(delta: float) -> void:
	if submarine == null or submarine.hull_hp <= 0:
		GameState.hull_hp = GameState.max_hull
		GameState.rum = GameState.max_rum
		GameState.oxygen = GameState.max_oxygen
		SceneDirector.request_transition(&"pub_island")
		return
	# check enemies
	var enemies: Array = arena.get_children().filter(func(n): return n.is_in_group("monsters"))
	if enemies.is_empty() and not spawning:
		spawning = true
		wave_timer = 2.0
	if spawning:
		wave_timer -= delta
		if wave_timer <= 0:
			spawning = false
			_spawn_wave()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if submarine == null:
			return
		var torpedo: Node = TorpedoScene.instantiate()
		torpedo.global_position = submarine.global_position
		var dir: Vector2 = (get_global_mouse_position() - submarine.global_position).normalized()
		torpedo.direction = dir
		arena.add_child(torpedo)
		AudioManager.play_sfx("res://assets/audio/sfx_torpedo.wav")
	if event is InputEventKey and event.pressed and event.keycode == KEY_D:
		if GameState.depth_charges > 0 and submarine != null:
			GameState.depth_charges -= 1
			var dc: Node = DepthChargeScene.instantiate()
			dc.global_position = submarine.global_position
			arena.add_child(dc)
			AudioManager.play_sfx("res://assets/audio/sfx_torpedo.wav")
	_update_hud()

func _update_hud() -> void:
	if hud == null:
		return
	hud.text = "TRAP COVE  Waves left: %d  Hull: %d  Torp: %d  DC: %d" % [
		waves_left, submarine.hull_hp if submarine else 0, GameState.torpedoes, GameState.depth_charges
	]

func _victory() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	GameState.gold += PirateCove.reward_gold(depth, rng)
	SaveSystem.save_game()
	hud.text = "Victory! Returning to sea..."
	get_tree().create_timer(1.5).timeout.connect(func():
		if is_instance_valid(self):
			SceneDirector.request_transition(&"underwater")
	)
