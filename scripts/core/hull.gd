class_name Hull
extends RefCounted

static func repair(current_hp: int, max_hp: int, scrap: int) -> Dictionary:
	var healed: int = scrap * 10
	var new_hp: int = min(max_hp, current_hp + healed)
	var used_scrap: int = min(scrap, int(ceil((max_hp - current_hp) / 10.0)))
	if current_hp >= max_hp:
		used_scrap = 0
	return {"hp": new_hp, "scrap_used": used_scrap}

static func apply_armor_damage(hp: int, damage: int, armor_level: int) -> int:
	var armor: int = armor_level * 5
	return Combat.apply_damage(hp, damage, armor)

static func repair_cost(current_hp: int, max_hp: int) -> int:
	var missing: int = max(0, max_hp - current_hp)
	return int(ceil(float(missing) / 10.0)) * 5
