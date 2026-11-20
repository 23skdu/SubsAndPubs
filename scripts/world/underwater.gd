extends Node2D

const SubmarineScene: PackedScene = preload("res://scenes/actors/submarine.tscn")
const MonsterScene: PackedScene = preload("res://scenes/actors/monster.tscn")
const TreasureScene: PackedScene = preload("res://scenes/actors/treasure_chest.tscn")
const TorpedoScene: PackedScene = preload("res://scenes/actors/torpedo.tscn")
const DepthChargeScene: PackedScene = preload("res://scenes/actors/depth_charge.tscn")
const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var submarine: CharacterBody2D = null
var hud_label: Label = null
var depth: int = 40

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	AudioManager.play_music("res://assets/audio/gameplay_ambient.wav", true)
	_build_3d_backdrop()
	_build_background()
	_build_light_shafts()
	_build_bubbles()
	_build_boundaries()
	_build_submarine()
	_build_hud()
	_spawn_encounter()

func _build_3d_backdrop() -> void:
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	add_child(container)
	move_child(container, 0)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)

	var world := Node3D.new()
	viewport.add_child(world)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 6, 10)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 0))
	world.add_child(cam)

	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	plane.subdivide_width = 48
	plane.subdivide_depth = 48
	water.mesh = plane
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/water.gdshader") as Shader
	water.material_override = mat
	world.add_child(water)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, 20, 0)
	world.add_child(light)

func _build_bubbles() -> void:
	var particles := CPUParticles2D.new()
	particles.amount = 40
	particles.lifetime = 4.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(640, 360)
	particles.direction = Vector2(0, -1)
	particles.spread = 20.0
	particles.initial_velocity_min = 20.0
	particles.initial_velocity_max = 60.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 5.0
	particles.color = Color(0.7, 0.9, 1.0, 0.4)
	add_child(particles)

func _build_light_shafts() -> void:
	for i in range(4):
		var shaft := ColorRect.new()
		shaft.color = Color(1.0, 0.95, 0.7, 0.08)
		shaft.size = Vector2(60, 720)
		shaft.position = Vector2(100 + i*280, 0)
		shaft.rotation_degrees = -15
		shaft.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shaft)
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.08, 0.18, 0.45)
	bg.size = Vector2(4000, 2000)
	bg.position = Vector2(-2000, -1000)
	add_child(bg)

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.08, 0.18, 0.45)
	bg.size = Vector2(4000, 2000)
	bg.position = Vector2(-2000, -1000)
	add_child(bg)

func _spawn_encounter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var count: int = MonsterSpawn.spawn_count(depth, rng)
	for i in range(count):
		var m: Node = MonsterScene.instantiate()
		m.monster_type = MonsterSpawn.pick_monster(depth, rng)
		m.position = Vector2(rng.randf_range(-400, 400), rng.randf_range(-200, 200))
		m.target = submarine
		add_child(m)
	var chest: Node = TreasureScene.instantiate()
	chest.position = Vector2(300, 200)
	chest.opened.connect(_on_chest_opened)
	chest.body_entered.connect(func(body: Node) -> void:
		if body == submarine and not chest.is_open:
			chest.open(rng)
	)
	add_child(chest)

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
	var text: String = "HULL %d  FUEL %d  O2 %d  DEPTH %dm  TORP %d  DC %d" % [
		submarine.hull_hp, submarine.fuel, submarine.oxygen, depth, GameState.torpedoes, GameState.depth_charges
	]
	if GameState.has_parrot:
		text += "  PARROT: " + Parrot.hint_for({"is_pub": false})
	hud_label.text = text

func _process(_delta: float) -> void:
	if submarine and submarine.hull_hp <= 0:
		SceneDirector.request_transition(&"main_menu")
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
	chest.opened.connect(_on_chest_opened)
	chest.body_entered.connect(func(body: Node) -> void:
		if body == submarine and not chest.is_open:
			chest.open(rng)
	)
	add_child(chest)

func _on_chest_opened(loot: Dictionary) -> void:
	GameState.gold += int(loot.get("gold", 0))
	var rum: int = int(loot.get("rum", 0))
	var ammo: int = int(loot.get("torpedoes", 0))
	# enforce cargo capacity
	var rum_weight: int = rum * 2
	var ammo_weight: int = ammo * 1
	if Cargo.can_add(GameState.cargo_weight, rum_weight + ammo_weight, GameState.cargo_capacity):
		GameState.rum += rum
		GameState.torpedoes += ammo
		GameState.cargo_weight += rum_weight + ammo_weight
	_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if submarine == null:
			return
		var torpedo: Node = TorpedoScene.instantiate()
		torpedo.global_position = submarine.global_position
		var dir: Vector2 = (get_global_mouse_position() - submarine.global_position).normalized()
		torpedo.direction = dir
		add_child(torpedo)
		AudioManager.play_sfx("res://assets/audio/sfx_torpedo.wav")
	if event is InputEventKey and event.pressed and event.keycode == KEY_D:
		if GameState.depth_charges > 0 and submarine != null:
			GameState.depth_charges -= 1
			var dc: Node = DepthChargeScene.instantiate()
			dc.global_position = submarine.global_position
			add_child(dc)
			_update_hud()
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		SceneDirector.request_transition(&"main_menu")
