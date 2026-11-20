class_name IslandGenerator
extends RefCounted

enum IslandType { PUB, TRAP }

static func pub_probability(depth: int, has_parrot: bool) -> float:
	var base: float = 0.35
	if depth < 30:
		base = 0.45
	elif depth >= 70:
		base = 0.25
	if has_parrot:
		base += 0.15
	return clampf(base, 0.05, 0.9)

static func generate(depth: int, rng: RandomNumberGenerator, has_parrot: bool) -> Dictionary:
	var is_pub: bool = rng.randf() < pub_probability(depth, has_parrot)
	var island_type: int = IslandType.PUB if is_pub else IslandType.TRAP
	var hint: String = ""
	if has_parrot:
		hint = "Pub" if is_pub else "Trap"
	return {
		"type": island_type,
		"is_pub": is_pub,
		"depth": depth,
		"name": _random_name(rng, is_pub),
		"hint": hint,
	}

static func _random_name(rng: RandomNumberGenerator, is_pub: bool) -> String:
	var pub_names: Array[String] = ["Rum Row", "The Salty Eel", "Port Nook", "Grog Harbor"]
	var trap_names: Array[String] = ["Dead Man's Cove", "Pirate's Den", "Ambush Isle", "Skull Reef"]
	var pool: Array[String] = pub_names if is_pub else trap_names
	return pool[rng.randi() % pool.size()]
