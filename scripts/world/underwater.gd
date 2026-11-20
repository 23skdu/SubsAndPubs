extends Node2D

const SubmarineScene: PackedScene = preload("res://scenes/actors/submarine.tscn")
const MonsterScene: PackedScene = preload("res://scenes/actors/monster.tscn")
const TreasureScene: PackedScene = preload("res://scenes/actors/treasure_chest.tscn")
const TorpedoScene: PackedScene = preload("res://scenes/actors/torpedo.tscn")
const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var submarine: CharacterBody2D = null
var hud_label: Label = null
var depth: int = 40

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	_build_background()
	_build_boundaries()
	_build_submarine()
	_build_hud()
	_spawn_encounter()

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.08, 0.18)
	bg.size = Vector2(4000, 2000)
	bg.position = Vector2(-2000, -1000)
	add_child(bg)

func _build_boundaries() -> void:
	var walls := StaticBody2D.new()
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(4000, 40)
	col.shape = shape
	col.position = Vector2(0, 980)
	walls.add_child(col)
	add_child(walls)

func _build_submarine() -> void:
	submarine = SubmarineScene.instantiate()
	submarine.position = Vector2(0, 0)
	add_child(submarine)
	var cam := Camera2D.new()
	cam.enabled = true
	submarine.add_child(cam)

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	hud_label = Label.new()
	hud_label.position = Vector2(20, 20)
	hud_label.add_theme_font_override("font", font)
	hud_label.add_theme_font_size_override("font_size", 18)
	hud_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	canvas.add_child(hud_label)
	submarine.hull_changed.connect(func(hp): _update_hud())
	submarine.fuel_changed.connect(func(f): _update_hud())
	submarine.oxygen_changed.connect(func(o): _update_hud())
	_update_hud()

func _update_hud() -> void:
	if submarine == null or hud_label == null:
		return
	hud_label.text = "HULL %d  FUEL %d  O2 %d  DEPTH %dm" % [
		submarine.hull_hp, submarine.fuel, submarine.oxygen, depth
	]

func _spawn_encounter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var count: int = MonsterSpawn.spawn_count(depth, rng)
	for i in range(count):
		var m: Node = MonsterScene.instantiate()
		m.monster_type = MonsterSpawn.pick_monster(depth, rng)
		m.position = Vector2(rng.randf_range(-400, 400), rng.randf_range(-200, 200))
		if m.has_method("set_target"):
			pass
		m.target = submarine
		add_child(m)
	# Treasure chest
	var chest: Node = TreasureScene.instantiate()
	chest.position = Vector2(300, 200)
	add_child(chest)

func _spawn_placeholders() -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if submarine == null:
			return
		var torpedo: Node = TorpedoScene.instantiate()
		torpedo.global_position = submarine.global_position
		var dir: Vector2 = (get_global_mouse_position() - submarine.global_position).normalized()
		torpedo.direction = dir
		add_child(torpedo)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		SceneDirector.request_transition(&"main_menu")
