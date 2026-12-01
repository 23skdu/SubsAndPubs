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

static func stats_for(monster_type: String, depth: int) -> Dictionary:
	var base_hp: int = 20
	var base_damage: int = 5
	var base_speed: float = 60.0
	match monster_type:
		"shark":
			base_hp = 20
			base_damage = 6
			base_speed = 90.0
		"squid":
			base_hp = 25
			base_damage = 7
			base_speed = 50.0
		"skeleton_pirate":
			base_hp = 30
			base_damage = 8
			base_speed = 40.0
		"kraken":
			base_hp = 120
			base_damage = 15
			base_speed = 30.0
		"diver_pirate":
			base_hp = 90
			base_damage = 12
			base_speed = 35.0
	var scale: float = 1.0 + (float(depth) / 100.0)
	return {
		"hp": int(round(base_hp * scale)),
		"damage": int(round(base_damage * scale)),
		"speed": base_speed * scale,
	}
