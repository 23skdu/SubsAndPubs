extends Area2D

signal opened(loot: Dictionary)

@export var guarded: bool = true
var is_open: bool = false

func open(rng: RandomNumberGenerator) -> Dictionary:
	if is_open:
		return {}
	is_open = true
	var loot: Dictionary = LootTable.roll_chest(rng, guarded)
	opened.emit(loot)
	queue_free()
	return loot
