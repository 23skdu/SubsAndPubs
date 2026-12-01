extends GutTest

const MainMenuScene: PackedScene = preload("res://scenes/ui/main_menu.tscn")
const NameEntryScene: PackedScene = preload("res://scenes/ui/name_entry.tscn")
const OceanScene: PackedScene = preload("res://scenes/world/ocean.tscn")
const WorldMapScene: PackedScene = preload("res://scenes/world/world_map.tscn")

func before_each() -> void:
	GameState.reset()

func after_each() -> void:
	assert_no_new_orphans()

func test_main_menu_instantiates() -> void:
	var node: Node = MainMenuScene.instantiate()
	add_child_autofree(node)
	assert_not_null(node)

func test_name_entry_instantiates() -> void:
	var node: Node = NameEntryScene.instantiate()
	add_child_autofree(node)
	assert_not_null(node)

func test_ocean_instantiates() -> void:
	GameState.pirate_name = "Test"
	GameState.vessel_name = "Boat"
	var node: Node = OceanScene.instantiate()
	add_child_autofree(node)
	assert_not_null(node)

func test_world_map_instantiates() -> void:
	GameState.gold = 100
	GameState.rum = 50
	var node: Node = WorldMapScene.instantiate()
	add_child_autofree(node)
	assert_not_null(node)
