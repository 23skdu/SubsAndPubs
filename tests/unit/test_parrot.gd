extends GutTest

const ParrotScript = preload("res://scripts/core/parrot.gd")

func test_find_pub_islands() -> void:
	var islands: Array = [{"is_pub": true}, {"is_pub": false}]
	assert_eq(ParrotScript.find_pub_islands(islands).size(), 1)

func test_hint_for() -> void:
	assert_eq(ParrotScript.hint_for({"is_pub": true}), "Squawk! Pub ahead!")
	assert_eq(ParrotScript.hint_for({"is_pub": false}), "Squawk! Trap! Turn back!")
