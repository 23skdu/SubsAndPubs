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

func test_submarine_sonar_ping() -> void:
	var node: Node = UnderwaterScene.instantiate()
	add_child_autofree(node)
	var sub: Node = node.get("submarine")
	assert_not_null(sub)
	assert_true(sub.can_ping_sonar())
	var radius: float = sub.ping_sonar()
	assert_gt(radius, 0.0)
	assert_false(sub.can_ping_sonar())
	assert_true(sub.sonar_wave_active)
	assert_ne(node.get("sonar_status_text"), "Press TAB or Q to ping sonar")
