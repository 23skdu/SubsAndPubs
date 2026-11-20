extends GutTest

const LootTableScript = preload("res://scripts/core/loot_table.gd")

func test_roll_wreck() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var loot: Dictionary = LootTableScript.roll_wreck(rng)
	assert_true(loot.has("gold"))
	assert_true(loot["gold"] >= 5)

func test_roll_chest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var loot: Dictionary = LootTableScript.roll_chest(rng, true)
	assert_true(loot["gold"] >= 20)

func test_roll_chest_unguarded() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var loot: Dictionary = LootTableScript.roll_chest(rng, false)
	assert_true(loot.has("torpedoes"))

func test_roll_defeated_pirate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var loot: Dictionary = LootTableScript.roll_defeated_pirate(rng)
	assert_true(loot["gold"] >= 15)
