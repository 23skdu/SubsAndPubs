class_name PirateCove
extends RefCounted

static func encounter_waves(depth: int) -> int:
	if depth < 30:
		return 1
	if depth < 70:
		return 2
	return 3

static func captain_health(depth: int) -> int:
	return 50 + (depth * 2)

static func reward_gold(depth: int, rng: RandomNumberGenerator) -> int:
	return 40 + depth + rng.randi_range(0, 30)

static func is_trap(island: Dictionary) -> bool:
	return not bool(island.get("is_pub", true))
