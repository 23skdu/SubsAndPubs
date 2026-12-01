class_name LootTable
extends RefCounted

## Pure loot rolling for wrecks and treasure chests.

static func roll_wreck(rng: RandomNumberGenerator) -> Dictionary:
	return {
		"gold": rng.randi_range(5, 25),
		"scrap": rng.randi_range(1, 5),
		"rum": 0,
	}

static func roll_chest(rng: RandomNumberGenerator, guarded: bool = true, depth: int = 0) -> Dictionary:
	var gold: int = rng.randi_range(20, 80)
	if guarded:
		gold += 20
	gold += int(depth / 10)
	var rum: int = rng.randi_range(0, 4)
	var ammo: int = rng.randi_range(0, 6)
	var upgrade: String = ""
	if rng.randf() < 0.25 + (float(depth) / 200.0):
		upgrade = "hull_armor"
	var cosmetic: String = ""
	if rng.randf() < 0.15:
		cosmetic = "hull_paint"
	return {
		"gold": gold,
		"rum": rum,
		"torpedoes": ammo,
		"upgrade": upgrade,
		"cosmetic": cosmetic,
	}

static func roll_defeated_pirate(rng: RandomNumberGenerator) -> Dictionary:
	return {
		"gold": rng.randi_range(15, 60),
		"rum": rng.randi_range(0, 3),
		"torpedoes": rng.randi_range(0, 4),
	}
