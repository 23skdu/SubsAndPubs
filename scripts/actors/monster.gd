extends Area2D

signal defeated()

@export var monster_type: String = "shark"
@export var hp: int = 20
@export var speed: float = 60.0
@export var damage: int = 5

var target: Node2D = null
var cooldown: float = 0.0

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

func _ready() -> void:
	add_to_group("monsters")
	if anim and monster_type == "kraken":
		var frames: SpriteFrames = load("res://assets/sprites/kraken_frames.tres") as SpriteFrames
		if frames:
			anim.sprite_frames = frames
			anim.play(&"idle")

func _physics_process(delta: float) -> void:
	cooldown = max(0.0, cooldown - delta)
	if target and is_instance_valid(target):
		var dir: Vector2 = (target.global_position - global_position).normalized()
		global_position += dir * speed * delta
		if global_position.distance_to(target.global_position) < 24.0 and cooldown <= 0.0:
			if target.has_method("take_damage"):
				target.take_damage(damage)
			cooldown = 1.0

func take_damage(amount: int) -> void:
	hp -= amount
	if hp <= 0:
		defeated.emit()
		queue_free()
