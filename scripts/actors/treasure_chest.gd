extends Area2D

signal opened(loot: Dictionary)

@export var guarded: bool = true
@export var loot_kind: String = "chest"
var is_open: bool = false

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

func open(rng: RandomNumberGenerator) -> Dictionary:
	if is_open:
		return {}
	is_open = true
	if anim:
		anim.play(&"open")
	var loot: Dictionary
	match loot_kind:
		"wreck":
			loot = LootTable.roll_wreck(rng)
		"pirate":
			loot = LootTable.roll_defeated_pirate(rng)
		_:
			loot = LootTable.roll_chest(rng, guarded)
	opened.emit(loot)
	# delay free to show animation
	if get_tree():
		get_tree().create_timer(0.3).timeout.connect(func():
			if is_instance_valid(self):
				queue_free()
		)
	return loot
