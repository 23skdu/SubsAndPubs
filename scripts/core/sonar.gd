class_name Sonar
extends RefCounted

static func scan_range(base_range: int, sonar_level: int) -> int:
	return base_range + (sonar_level * 15)

static func detect_islands(nodes: Array, max_range: int) -> Array:
	var found: Array = []
	for node in nodes:
		if int(node.get("distance", 9999)) <= max_range:
			found.append(node)
	return found

static func detect_contacts(origin: Vector2, targets: Array, max_range: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for t in targets:
		if t is Dictionary:
			var pos: Vector2 = t.get("position", Vector2.ZERO)
			var dist: float = origin.distance_to(pos)
			if dist <= max_range:
				var entry: Dictionary = t.duplicate(true)
				entry["distance"] = int(round(dist))
				found.append(entry)
	return found
