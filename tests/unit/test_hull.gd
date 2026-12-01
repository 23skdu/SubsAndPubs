extends GutTest

const HullScript = preload("res://scripts/core/hull.gd")

func test_repair() -> void:
	var r: Dictionary = HullScript.repair(50, 100, 3)
	assert_true(r["hp"] > 50)
	assert_true(r["scrap_used"] >= 0)

func test_repair_full() -> void:
	var r: Dictionary = HullScript.repair(100, 100, 3)
	assert_eq(r["hp"], 100)
	assert_eq(r["scrap_used"], 0)

func test_apply_armor_damage() -> void:
	assert_eq(HullScript.apply_armor_damage(100, 30, 2), 80)

func test_repair_cost() -> void:
	assert_gte(HullScript.repair_cost(50, 100), 0)
