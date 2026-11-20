class_name Sonar
extends RefCounted

static func scan_range(base_range: int, sonar_level: int) -> int:
	return base_range + (sonar_level * 15)

static func detect_islands(nodes: Array, range: int) -> Array:
	var found: Array = []
	for node in nodes:
		if int(node.get("distance", 9999)) <= range:
			found.append(node)
	return found
