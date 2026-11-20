class_name RegionGenerator
extends RefCounted

static func generate(depth: int, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var nodes: Array[Dictionary] = []
	var count: int = 3 + (depth / 20)
	for i in range(count):
		nodes.append({"id": i, "depth": depth + i * 10, "type": "underwater"})
	return nodes
