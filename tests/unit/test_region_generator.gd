extends GutTest

const RegionGeneratorScript = preload("res://scripts/core/region_generator.gd")

func test_generate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var nodes: Array = RegionGeneratorScript.generate(10, rng)
	assert_true(nodes.size() > 0)
