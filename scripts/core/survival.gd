class_name Survival
extends RefCounted

static func consume_fuel(current: int, amount: int) -> int:
	return max(0, current - amount)

static func consume_oxygen(current: int, amount: int) -> int:
	return max(0, current - amount)

static func is_stranded(fuel: int, oxygen: int) -> bool:
	return fuel <= 0 or oxygen <= 0

static func refill(current: int, amount: int, max_value: int) -> int:
	return min(max_value, current + amount)
