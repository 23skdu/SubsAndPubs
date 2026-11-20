extends GutTest

const SceneRouteScript = preload("res://scripts/core/scene_route.gd")

func test_routes_exist() -> void:
	assert_true(SceneRouteScript.has_route(&"main_menu"))
	assert_true(SceneRouteScript.has_route(&"name_entry"))

func test_can_transition_boot_to_menu() -> void:
	assert_true(SceneRouteScript.can_transition(&"boot", &"main_menu"))

func test_cannot_transition_same_key() -> void:
	assert_false(SceneRouteScript.can_transition(&"main_menu", &"main_menu"))

func test_path_for() -> void:
	assert_eq(SceneRouteScript.path_for(&"main_menu"), "res://scenes/ui/main_menu.tscn")

func test_all_keys() -> void:
	var keys: Array = SceneRouteScript.all_keys()
	assert_true(keys.size() > 0)

func test_destinations_for() -> void:
	var dests: Array = SceneRouteScript.destinations_for(&"boot")
	assert_true(dests.size() > 0)
