extends Area2D

const ExplosionScene: PackedScene = preload("res://scenes/effects/explosion.tscn")

@export var sink_speed: float = 80.0
@export var fuse_time: float = 2.0
@export var damage: int = 150
var timer: float = 0.0
var exploded: bool = false

func _ready() -> void:
	add_to_group("depth_charges")

func _physics_process(delta: float) -> void:
	if exploded:
		return
	timer += delta
	global_position.y += sink_speed * delta
	if timer >= fuse_time:
		_explode()

func _explode() -> void:
	exploded = true
	for body in get_overlapping_areas():
		if body.is_in_group("monsters") and body.has_method("take_damage"):
			body.take_damage(damage)
	for body in get_overlapping_bodies():
		if body.is_in_group("monsters") and body.has_method("take_damage"):
			body.take_damage(damage)
	var ex: Node = ExplosionScene.instantiate()
	ex.global_position = global_position
	var parent_node: Node = get_parent()
	if parent_node:
		parent_node.add_child(ex)
	elif get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(ex)
	AudioManager.play_sfx("res://assets/audio/sfx_explosion.wav")
	queue_free()
