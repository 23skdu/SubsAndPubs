extends GutTest

const UnderwaterScene: PackedScene = preload("res://scenes/world/underwater.tscn")

func before_each() -> void:
	GameState.reset()

func after_each() -> void:
	assert_no_new_orphans()

func test_underwater_instantiates() -> void:
	var node: Node = UnderwaterScene.instantiate()
	add_child_autofree(node)
	assert_not_null(node)
