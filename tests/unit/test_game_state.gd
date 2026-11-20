extends GutTest

const GameStateScript = preload("res://scripts/autoload/game_state.gd")

func test_reset() -> void:
	var gs: Node = GameStateScript.new()
	add_child_autofree(gs)
	gs.pirate_name = "X"
	gs.gold = 50
	gs.reset()
	assert_eq(gs.pirate_name, "")
	assert_eq(gs.gold, 0)
	assert_eq(gs.torpedoes, 10)
