extends CharacterBody2D

signal hull_changed(hp: int)
signal fuel_changed(fuel: int)
signal rum_changed(rum: int)
signal oxygen_changed(oxygen: int)
signal sonar_pinged(origin: Vector2, scan_radius: float)

const SONAR_SFX_PATH: String = "res://assets/audio/sfx_sonar.wav"

@export var max_speed: float = 200.0
@export var thrust: float = 400.0
@export var buoyancy: float = 120.0
@export var max_rum: int = 100
@export var max_oxygen: int = 100
@export var max_hull: int = 100
@export var sonar_cooldown: float = 1.5

var rum: int = 100
var max_fuel: int:
	get:
		return max_rum
	set(value):
		max_rum = value
var fuel: int:
	get:
		return rum
	set(value):
		rum = value
var oxygen: int = 100
var hull_hp: int = 100
var engine_level: int = 0
var sonar_timer: float = 0.0
var sonar_wave_radius: float = 0.0
var sonar_wave_max: float = 0.0
var sonar_wave_active: bool = false
var touch_move_vec: Vector2 = Vector2.ZERO
var grab_timer: float = 0.0
var ink_timer: float = 0.0
var _rum_accum: float = 0.0
var _oxygen_accum: float = 0.0

# drain rates per second (fractional so they do not depend on frame rate)
const RUM_PER_SECOND: float = 1.0
const OXYGEN_PER_SECOND: float = 0.5

func apply_grab(duration: float) -> void:
	grab_timer = maxf(grab_timer, duration)

func apply_ink(duration: float) -> void:
	ink_timer = maxf(ink_timer, duration)

func is_grabbed() -> bool:
	return grab_timer > 0.0

func is_inked() -> bool:
	return ink_timer > 0.0
@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

func _ready() -> void:
	if GameState.max_rum > 0:
		max_rum = GameState.max_rum
	if GameState.max_oxygen > 0:
		max_oxygen = GameState.max_oxygen
	rum = GameState.rum if GameState.rum > 0 else max_rum
	oxygen = GameState.oxygen if GameState.oxygen > 0 else max_oxygen
	if GameState.max_hull > 0:
		max_hull = GameState.max_hull
	hull_hp = GameState.hull_hp if GameState.hull_hp > 0 else max_hull
	engine_level = int(GameState.upgrades.get("engine_speed", 0))
	max_speed = 200.0 + (engine_level * 40.0)
	# cosmetic hull parts
	if anim:
		if GameState.cosmetics.has("hull_paint"):
			anim.self_modulate = Color(1.0, 0.85, 0.4)

func _physics_process(delta: float) -> void:
	sonar_timer = maxf(0.0, sonar_timer - delta)
	grab_timer = maxf(0.0, grab_timer - delta)
	ink_timer = maxf(0.0, ink_timer - delta)
	if sonar_wave_active:
		sonar_wave_radius += (sonar_wave_max * 1.4) * delta
		if sonar_wave_radius >= sonar_wave_max:
			sonar_wave_active = false
		queue_redraw()
	var input_vec := Vector2.ZERO
	input_vec.x = Input.get_axis("ui_left", "ui_right")
	input_vec.y = Input.get_axis("ui_up", "ui_down")
	if input_vec.is_zero_approx() and not touch_move_vec.is_zero_approx():
		input_vec = touch_move_vec
	var effective_speed: float = max_speed * (0.45 if grab_timer > 0.0 else 1.0)
	velocity = velocity.move_toward(input_vec * effective_speed, thrust * delta)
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

func _draw() -> void:
	if not sonar_wave_active or sonar_wave_max <= 0.0:
		return
	var progress: float = clampf(sonar_wave_radius / sonar_wave_max, 0.0, 1.0)
	var alpha: float = (1.0 - progress) * 0.75
	draw_arc(Vector2.ZERO, sonar_wave_radius, 0.0, TAU, 64, Color(0.2, 0.95, 0.75, alpha), 3.0)
	if sonar_wave_radius > 24.0:
		draw_arc(Vector2.ZERO, sonar_wave_radius * 0.65, 0.0, TAU, 48, Color(0.2, 0.85, 1.0, alpha * 0.5), 1.5)

func get_sonar_range() -> float:
	var sonar_lvl: int = int(GameState.upgrades.get("sonar_range", 0))
	var base: float = float(Sonar.scan_range(GameState.sonar_range, sonar_lvl)) * 3.5
	return base * (0.4 if ink_timer > 0.0 else 1.0)

func can_ping_sonar() -> bool:
	return sonar_timer <= 0.0

func ping_sonar() -> float:
	if not can_ping_sonar():
		return 0.0
	sonar_timer = sonar_cooldown
	var radius: float = get_sonar_range()
	sonar_wave_radius = 8.0
	sonar_wave_max = radius
	sonar_wave_active = true
	AudioManager.play_sfx(SONAR_SFX_PATH)
	sonar_pinged.emit(global_position, radius)
	queue_redraw()
	return radius

func _consume(delta: float) -> void:
	# accumulate fractional drain so the rate is per second, not per frame
	_rum_accum += delta * RUM_PER_SECOND
	var rum_ticks: int = int(_rum_accum)
	if rum_ticks > 0 and rum > 0:
		_rum_accum -= rum_ticks
		rum = Survival.consume_fuel(rum, rum_ticks)
		GameState.rum = rum
		fuel_changed.emit(rum)
		rum_changed.emit(rum)
	elif rum <= 0.0:
		_rum_accum = 0.0
	_oxygen_accum += delta * OXYGEN_PER_SECOND
	var oxygen_ticks: int = int(_oxygen_accum)
	if oxygen_ticks > 0 and oxygen > 0:
		_oxygen_accum -= oxygen_ticks
		oxygen = Survival.consume_oxygen(oxygen, oxygen_ticks)
		GameState.oxygen = oxygen
		oxygen_changed.emit(oxygen)
	elif oxygen <= 0.0:
		_oxygen_accum = 0.0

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
		get_tree().create_timer(0.15).timeout.connect(func():
			if is_instance_valid(self) and is_instance_valid(sprite):
				sprite.modulate = Color(1, 1, 1)
		)

func refuel(amount: int) -> void:
	rum = Survival.refill(rum, amount, max_rum)
	GameState.rum = rum
	fuel_changed.emit(rum)
	rum_changed.emit(rum)

func refill_rum(amount: int) -> void:
	refuel(amount)

func refill_oxygen(amount: int) -> void:
	oxygen = Survival.refill(oxygen, amount, max_oxygen)
	oxygen_changed.emit(oxygen)
