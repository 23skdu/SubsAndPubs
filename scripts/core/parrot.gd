class_name Parrot
extends RefCounted

static func find_pub_islands(islands: Array) -> Array:
	var result: Array = []
	for island in islands:
		if bool(island.get("is_pub", false)):
			result.append(island)
	return result

static func hint_for(island: Dictionary) -> String:
	if bool(island.get("is_pub", false)):
		return "Squawk! Pub ahead!"
	return "Squawk! Trap! Turn back!"
