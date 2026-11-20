extends GutTest

const EconomyScript = preload("res://scripts/autoload/economy.gd")

func test_rum_to_gold() -> void:
	var e: Node = EconomyScript.new()
	add_child_autofree(e)
	assert_eq(e.rum_to_gold(3, 5), 15)

func test_upgrade_cost_all_keys() -> void:
	var e: Node = EconomyScript.new()
	add_child_autofree(e)
	for key in ["engine_speed","multi_torpedo","nuke_capacity","hull_armor","sonar_range","cargo_space","parrot_tier"]:
		assert_true(e.upgrade_cost(key, 0) > 0)
