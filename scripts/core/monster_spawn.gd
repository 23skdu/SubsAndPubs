class_name MonsterSpawn
extends RefCounted

## Pure spawn logic for underwater monster encounters.

const MONSTERS: Dictionary = {
	"shallow": ["shark", "squid"],
	"mid": ["shark", "squid", "skeleton_pirate"],
	"deep": ["shark", "squid", "skeleton_pirate", "kraken", "diver_pirate"],
}

static func band_for_depth(depth: int) -> String:
	if depth < 30:
		return "shallow"
	if depth < 70:
		return "mid"
	return "deep"

static func available_monsters(depth: int) -> Array[String]:
	var band: String = band_for_depth(depth)
	var result: Array[String] = []
	for m: String in MONSTERS.get(band, []):
		result.append(m)
	return result

static func boss_for_treasure(depth: int, rng: RandomNumberGenerator) -> String:
	# Tough creatures guarding treasure chests.
	if depth >= 70 and rng.randf() < 0.5:
		return "kraken"
	if rng.randf() < 0.5:
		return "diver_pirate"
	return "kraken"

static func spawn_count(depth: int, rng: RandomNumberGenerator) -> int:
	var base: int = 1
	if depth >= 30:
		base = 2
	if depth >= 70:
		base = 3
	return base + rng.randi_range(0, 2)

static func pick_monster(depth: int, rng: RandomNumberGenerator) -> String:
	var pool: Array[String] = available_monsters(depth)
	if pool.is_empty():
		return ""
	return pool[rng.randi() % pool.size()]
