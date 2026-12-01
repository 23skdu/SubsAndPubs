extends Area2D

signal opened(loot: Dictionary)

@export var guarded: bool = true
var is_open: bool = false

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

func open(rng: RandomNumberGenerator) -> Dictionary:
	if is_open:
		return {}
	is_open = true
	if anim:
		anim.play(&"open")
	var loot: Dictionary = LootTable.roll_chest(rng, guarded)
	opened.emit(loot)
	# delay free to show animation
	await get_tree().create_timer(0.3).timeout
	if is_instance_valid(self):
		queue_free()
	return loot
