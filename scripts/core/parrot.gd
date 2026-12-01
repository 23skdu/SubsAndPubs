class_name Parrot
extends RefCounted

static func find_pub_islands(islands: Array) -> Array:
	var result: Array = []
	for island in islands:
		if bool(island.get("is_pub", false)):
			result.append(island)
	return result

static func hint_for(island: Dictionary, tier: int = 0) -> String:
	var base: String = "Squawk! Pub ahead!" if bool(island.get("is_pub", false)) else "Squawk! Trap! Turn back!"
	if tier > 0:
		base += " (confidence %d)" % (tier * 25)
	return base
