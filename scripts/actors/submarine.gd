extends CharacterBody2D

signal hull_changed(hp: int)
signal fuel_changed(fuel: int)
signal oxygen_changed(oxygen: int)

@export var max_speed: float = 200.0
@export var thrust: float = 400.0
@export var buoyancy: float = 120.0
@export var max_fuel: int = 100
@export var max_oxygen: int = 100
@export var max_hull: int = 100

var fuel: int = 100
var oxygen: int = 100
var hull_hp: int = 100
var engine_level: int = 0
@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

func _ready() -> void:
	if GameState.max_fuel > 0:
		max_fuel = GameState.max_fuel
	if GameState.max_oxygen > 0:
		max_oxygen = GameState.max_oxygen
	fuel = GameState.fuel if GameState.fuel > 0 else max_fuel
	oxygen = GameState.oxygen if GameState.oxygen > 0 else max_oxygen
	if GameState.max_hull > 0:
		max_hull = GameState.max_hull
	engine_level = int(GameState.upgrades.get("engine_speed", 0))
	max_speed = 200.0 + (engine_level * 40.0)

func _physics_process(delta: float) -> void:
	var input_vec := Vector2.ZERO
	input_vec.x = Input.get_axis("ui_left", "ui_right")
	input_vec.y = Input.get_axis("ui_up", "ui_down")
	velocity = velocity.move_toward(input_vec * max_speed, thrust * delta)
	# buoyancy drift upward
	velocity.y -= buoyancy * delta * 0.1
	move_and_slide()
	if anim:
		if velocity.length() > 10:
			if anim.animation != &"move":
				anim.play(&"move")
		else:
			if anim.animation != &"idle":
				anim.play(&"idle")
	_consume(delta)

func _consume(delta: float) -> void:
	if fuel > 0:
		fuel = Survival.consume_fuel(fuel, int(ceil(delta * 5)))
		GameState.fuel = fuel
		fuel_changed.emit(fuel)
	if oxygen > 0:
		oxygen = Survival.consume_oxygen(oxygen, int(ceil(delta * 2)))
		GameState.oxygen = oxygen
		oxygen_changed.emit(oxygen)

func take_damage(amount: int) -> void:
	var armor: int = int(GameState.upgrades.get("hull_armor", 0)) * 5
	var effective: int = max(0, amount - armor)
	hull_hp = max(0, hull_hp - effective)
	GameState.hull_hp = hull_hp
	AudioManager.play_sfx("res://assets/audio/sfx_damage.wav")
	hull_changed.emit(hull_hp)
	# flash
	var sprite: Node = get_node_or_null("AnimatedSprite2D")
	if sprite:
		sprite.modulate = Color(1, 0.3, 0.3)
		await get_tree().create_timer(0.15).timeout
		if is_instance_valid(sprite):
			sprite.modulate = Color(1, 1, 1)

func refuel(amount: int) -> void:
	fuel = Survival.refill(fuel, amount, max_fuel)
	fuel_changed.emit(fuel)

func refill_oxygen(amount: int) -> void:
	oxygen = Survival.refill(oxygen, amount, max_oxygen)
	oxygen_changed.emit(oxygen)
