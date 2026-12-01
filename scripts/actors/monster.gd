extends Area2D

signal defeated()

@export var monster_type: String = "shark"
@export var hp: int = 20
@export var max_hp: int = 20
@export var speed: float = 60.0
@export var damage: int = 5

var target: Node2D = null
var cooldown: float = 0.0
var boss_phase: int = 1
var _dead: bool = false
var passive: bool = false

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

func _ready() -> void:
	add_to_group("monsters")
	var frames_path: String = ""
	match monster_type:
		"kraken":
			frames_path = "res://assets/sprites/kraken_frames.tres"
			if hp == 20:
				hp = 120
			damage = max(damage, 15)
		"squid":
			frames_path = "res://assets/sprites/squid_frames.tres"
		"skeleton_pirate":
			frames_path = "res://assets/sprites/skeleton_frames.tres"
		"diver_pirate":
			frames_path = "res://assets/sprites/diver_frames.tres"
			if hp == 20:
				hp = 90
			damage = max(damage, 12)
		"jellyfish":
			passive = true
			speed = 30.0
	max_hp = max(max_hp, hp)
	if anim and not frames_path.is_empty():
		var frames: SpriteFrames = load(frames_path) as SpriteFrames
		if frames:
			anim.sprite_frames = frames
			anim.play(&"idle")

func _physics_process(delta: float) -> void:
	cooldown = max(0.0, cooldown - delta)
	if anim and cooldown > 0.2:
		anim.modulate = Color(1, 1, 1)
	if target and is_instance_valid(target):
		# decoy attraction
		var decoy_target: Node2D = _nearest_decoy()
		var actual_target: Node2D = decoy_target if decoy_target else target
		var dir: Vector2 = (actual_target.global_position - global_position).normalized()
		global_position += dir * speed * delta
		var dist: float = global_position.distance_to(target.global_position)
		if monster_type == "squid" and dist < 90.0 and cooldown <= 0.0 and target.has_method("apply_grab"):
			# tentacle grab: slow the submarine and lay an ink cloud over sonar
			target.apply_grab(1.5)
			if target.has_method("apply_ink"):
				target.apply_ink(4.0)
			cooldown = 3.0
		elif monster_type == "skeleton_pirate" and dist >= 60.0 and dist <= 160.0 and cooldown <= 0.5:
			# harpoon shot at range, telegraphed
			if anim:
				anim.modulate = Color(1.0, 0.4, 0.4)
			if cooldown <= 0.0:
				if target.has_method("take_damage"):
					target.take_damage(damage)
				cooldown = 2.0
		if dist < 24.0 and cooldown <= 0.0:
			if not passive and target.has_method("take_damage"):
				target.take_damage(damage)
			# ramming: fast submarine damages monster on contact
			if target is CharacterBody2D and (target as CharacterBody2D).velocity.length() > 120.0:
				take_damage(8)
			cooldown = 1.0
		# telegraph
		if not passive and dist < 40.0 and cooldown <= 0.2:
			if anim:
				anim.modulate = Color(1.0, 0.4, 0.4)

func _nearest_decoy() -> Node2D:
	if get_tree() == null:
		return null
	var best: Node2D = null
	var best_dist: float = 9999.0
	for n in get_tree().get_nodes_in_group("decoys"):
		if n is Node2D and is_instance_valid(n):
			var d: float = global_position.distance_to((n as Node2D).global_position)
			if d < best_dist:
				best_dist = d
				best = n as Node2D
	return best

func take_damage(amount: int) -> void:
	if _dead:
		return
	hp -= amount
	if (monster_type == "kraken" or monster_type == "diver_pirate") and boss_phase == 1 and hp > 0 and hp <= int(float(max_hp) / 2.0):
		boss_phase = 2
		speed *= 1.45
		damage += 5
		if anim:
			anim.modulate = Color(1.0, 0.55, 0.55)
	if hp <= 0:
		_dead = true
		defeated.emit()
		queue_free()
