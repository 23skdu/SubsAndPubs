class_name Upgrades
extends RefCounted

const MAX_LEVELS: Dictionary = {
	"engine_speed": 5,
	"multi_torpedo": 3,
	"nuke_capacity": 3,
	"hull_armor": 5,
	"sonar_range": 5,
	"cargo_space": 5,
	"parrot_tier": 3,
}

static func max_level(key: String) -> int:
	return int(MAX_LEVELS.get(key, 0))

static func can_upgrade(key: String, current_level: int) -> bool:
	return current_level < max_level(key)

static func torpedo_salvo_count(multi_level: int) -> int:
	return 1 + multi_level

static func nuke_capacity(cap_level: int) -> int:
	return cap_level

static func parrot_hint_strength(tier: int) -> int:
	return tier

static func apply_upgrade(upgrades: Dictionary, key: String) -> Dictionary:
	var result: Dictionary = upgrades.duplicate(true)
	var current: int = int(result.get(key, 0))
	if can_upgrade(key, current):
		result[key] = current + 1
	return result
