extends Area2D

signal defeated()

@export var monster_type: String = "shark"
@export var hp: int = 20
@export var speed: float = 60.0
@export var damage: int = 5

var target: Node2D = null

func _ready() -> void:
	add_to_group("monsters")

func _physics_process(delta: float) -> void:
	if target and is_instance_valid(target):
		var dir: Vector2 = (target.global_position - global_position).normalized()
		global_position += dir * speed * delta

func take_damage(amount: int) -> void:
	hp -= amount
	if hp <= 0:
		defeated.emit()
		queue_free()
