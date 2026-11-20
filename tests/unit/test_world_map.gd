extends GutTest

const WorldMapScript = preload("res://scripts/core/world_map.gd")

func test_add_and_neighbors() -> void:
	var m = WorldMapScript.new()
	m.add_node(&"a")
	m.add_node(&"b")
	m.add_edge(&"a", &"b", 5)
	assert_true(m.has_node(&"a"))
	assert_eq(m.neighbors(&"a").size(), 1)
	assert_eq(m.cost(&"a", &"b"), 5)
