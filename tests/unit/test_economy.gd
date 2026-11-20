extends GutTest

const EconomyScript = preload("res://scripts/autoload/economy.gd")
const GameStateScript = preload("res://scripts/autoload/game_state.gd")

var economy: Node

func before_each() -> void:
	economy = EconomyScript.new()
	add_child_autofree(economy)
	GameState.reset()

func after_each() -> void:
	assert_no_new_orphans()

func test_rum_to_gold() -> void:
	assert_eq(economy.rum_to_gold(3, 5), 15)
	assert_eq(economy.rum_to_gold(0), 0)

func test_gold_to_rum() -> void:
	assert_eq(economy.gold_to_rum(15, 5), 3)
	assert_eq(economy.gold_to_rum(14, 5), 2)

func test_upgrade_cost_increases() -> void:
	assert_eq(economy.upgrade_cost("engine_speed", 0), 100)
	assert_eq(economy.upgrade_cost("engine_speed", 1), 200)

func test_can_afford() -> void:
	assert_true(economy.can_afford(100, 50))
	assert_false(economy.can_afford(10, 50))
