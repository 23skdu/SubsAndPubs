extends Area2D

const ExplosionScene: PackedScene = preload("res://scenes/effects/explosion.tscn")

@export var speed: float = 400.0
@export var damage: int = 20
var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	add_to_group("torpedoes")

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("monsters"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
	_spawn_explosion()
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("monsters"):
		if area.has_method("take_damage"):
			area.take_damage(damage)
		_spawn_explosion()
		queue_free()

func _spawn_explosion() -> void:
	var ex: Node = ExplosionScene.instantiate()
	ex.global_position = global_position
	if get_tree().current_scene:
		get_tree().current_scene.add_child(ex)
