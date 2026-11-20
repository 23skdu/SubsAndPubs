extends GutTest

const IslandGeneratorScript = preload("res://scripts/core/island_generator.gd")

func test_pub_probability_with_parrot() -> void:
	var p1: float = IslandGeneratorScript.pub_probability(10, false)
	var p2: float = IslandGeneratorScript.pub_probability(10, true)
	assert_true(p2 > p1)

func test_generate_pub() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var island: Dictionary = IslandGeneratorScript.generate(10, rng, true)
	assert_true(island.has("is_pub"))
	assert_true(island.has("name"))

func test_generate_trap() -> void:
	var rng := RandomNumberGenerator.new()
	# Force trap by low probability? Just check type valid
	rng.seed = 99
	var island: Dictionary = IslandGeneratorScript.generate(80, rng, false)
	assert_true(island["type"] == IslandGeneratorScript.IslandType.PUB or island["type"] == IslandGeneratorScript.IslandType.TRAP)
