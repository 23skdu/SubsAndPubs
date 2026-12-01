extends Area2D

const ExplosionScene: PackedScene = preload("res://scenes/effects/explosion.tscn")

@export var speed: float = 400.0
@export var damage: int = 20
@export var lifetime: float = 4.0
@export var homing: bool = false
var direction: Vector2 = Vector2.RIGHT
var age: float = 0.0
var _target: Node2D = null

func _ready() -> void:
	add_to_group("torpedoes")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
	if homing:
		if _target == null or not is_instance_valid(_target):
			_target = _find_nearest_monster()
		if _target:
			var desired: Vector2 = (_target.global_position - global_position).normalized()
			direction = direction.lerp(desired, 0.15).normalized()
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

func _find_nearest_monster() -> Node2D:
	var best: Node2D = null
	var best_dist: float = 400.0
	if get_tree() == null:
		return null
	for node in get_tree().get_nodes_in_group("monsters"):
		if node is Node2D and is_instance_valid(node):
			var d: float = global_position.distance_to((node as Node2D).global_position)
			if d < best_dist:
				best_dist = d
				best = node as Node2D
	return best

func _spawn_explosion() -> void:
	var ex: Node = ExplosionScene.instantiate()
	ex.global_position = global_position
	var parent_node: Node = get_parent()
	if parent_node:
		parent_node.add_child(ex)
	elif get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(ex)
