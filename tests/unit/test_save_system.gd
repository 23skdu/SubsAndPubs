extends GutTest

const SaveSystemScript = preload("res://scripts/autoload/save_system.gd")
const GameStateScript = preload("res://scripts/autoload/game_state.gd")

var ss: Node
var gs: Node

func before_each() -> void:
	ss = SaveSystemScript.new()
	add_child_autofree(ss)
	gs = GameStateScript.new()
	add_child_autofree(gs)
	GameState.reset()

func after_each() -> void:
	assert_no_new_orphans()

func test_save_and_load_roundtrip() -> void:
	GameState.pirate_name = "Tester"
	GameState.gold = 42
	GameState.depth_charges = 3
	GameState.fuel = 50
	ss.save_game()
	GameState.reset()
	assert_true(ss.load_game())
	assert_eq(GameState.pirate_name, "Tester")
	assert_eq(GameState.gold, 42)
	assert_eq(GameState.depth_charges, 3)
	assert_eq(GameState.fuel, 50)
