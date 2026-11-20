class_name Cargo
extends RefCounted

static func can_add(current_weight: int, item_weight: int, capacity: int) -> bool:
	return current_weight + item_weight <= capacity

static func add(current_weight: int, item_weight: int, capacity: int) -> int:
	if not can_add(current_weight, item_weight, capacity):
		return current_weight
	return current_weight + item_weight

static func free_space(current_weight: int, capacity: int) -> int:
	return max(0, capacity - current_weight)
