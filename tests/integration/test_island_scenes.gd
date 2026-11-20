extends GutTest

const PubIslandScene: PackedScene = preload("res://scenes/world/pub_island.tscn")
const TrapCoveScene: PackedScene = preload("res://scenes/world/trap_cove.tscn")

func before_each() -> void:
	GameState.reset()
	GameState.gold = 500
	GameState.rum = 10

func after_each() -> void:
	assert_no_new_orphans()

func test_pub_island_instantiates() -> void:
	var node: Node = PubIslandScene.instantiate()
	add_child_autofree(node)
	assert_not_null(node)

func test_trap_cove_instantiates() -> void:
	var node: Node = TrapCoveScene.instantiate()
	add_child_autofree(node)
	assert_not_null(node)
