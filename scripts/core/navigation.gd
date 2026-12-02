class_name Navigation
extends RefCounted

static func fuel_cost(distance: int, engine_level: int) -> int:
	var base: int = distance * 2
	var reduction: int = engine_level * 2
	return max(1, base - reduction)

static func travel_cost(from_depth: int, to_depth: int, engine_level: int) -> int:
	var distance: int = absi(to_depth - from_depth)
	return max(1, (distance / 4) - (engine_level * 2))

static func oxygen_drain(depth: int, seconds: float) -> int:
	var rate: int = 1
	if depth >= 30:
		rate = 2
	if depth >= 70:
		rate = 3
	return int(ceil(seconds * rate))

static func max_depth_for_engine(engine_level: int) -> int:
	return 30 + (engine_level * 20)
