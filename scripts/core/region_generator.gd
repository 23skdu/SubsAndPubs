class_name RegionGenerator
extends RefCounted

static func generate(depth: int, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var nodes: Array[Dictionary] = []
	var count: int = 3 + int(float(depth) / 20.0)
	for i in range(count):
		var offset: int = rng.randi_range(0, 5) if rng != null else 0
		nodes.append({"id": i, "depth": depth + i * 10 + offset, "type": "underwater"})
	return nodes
