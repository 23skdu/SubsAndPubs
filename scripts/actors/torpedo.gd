extends Area2D

const ExplosionScene: PackedScene = preload("res://scenes/effects/explosion.tscn")

@export var speed: float = 400.0
@export var damage: int = 20
@export var lifetime: float = 4.0
var direction: Vector2 = Vector2.RIGHT
var age: float = 0.0

func _ready() -> void:
	add_to_group("torpedoes")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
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
	var parent_node: Node = get_parent()
	if parent_node:
		parent_node.add_child(ex)
	elif get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(ex)
