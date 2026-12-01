class_name Combat
extends RefCounted

static func apply_damage(hp: int, damage: int, armor: int = 0) -> int:
	var effective: int = max(0, damage - armor)
	return max(0, hp - effective)

static func torpedo_damage(base: int, multi_level: int) -> int:
	return base + (multi_level * 5)

static func salvo_count(multi_level: int) -> int:
	return 1 + multi_level

static func nuke_damage() -> int:
	return 9999

static func nuke_radius() -> int:
	return 200

static func nuke_cooldown_seconds() -> float:
	return 5.0

static func depth_charge_damage() -> int:
	return 150

static func is_defeated(hp: int) -> bool:
	return hp <= 0
