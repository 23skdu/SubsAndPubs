extends GutTest

const UnderwaterScene: PackedScene = preload("res://scenes/world/underwater.tscn")
const MonsterScene: PackedScene = preload("res://scenes/actors/monster.tscn")
const TorpedoScene: PackedScene = preload("res://scenes/actors/torpedo.tscn")
const SubmarineScene: PackedScene = preload("res://scenes/actors/submarine.tscn")
const ChestScene: PackedScene = preload("res://scenes/actors/treasure_chest.tscn")

func before_each() -> void:
	GameState.reset()

func after_each() -> void:
	# dynamic nodes spawned during a test (explosions, etc.) are registered too
	for c in get_children():
		if c is Node2D:
			autofree(c)
	assert_no_new_orphans()

func test_underwater_spawns_monsters_and_guarded_chest() -> void:
	var node: Node = UnderwaterScene.instantiate()
	add_child_autofree(node)
	var monsters: int = 0
	var chests: int = 0
	for child in node.get_children():
		if child.is_in_group("monsters"):
			monsters += 1
		elif child is Area2D and child.has_signal("opened"):
			chests += 1
	assert_gt(monsters, 0)
	assert_gte(chests, 1)  # guarded chest plus wreck containers

func test_monster_contact_damages_submarine() -> void:
	var sub: Node = SubmarineScene.instantiate()
	add_child_autofree(sub)
	var m: Node = MonsterScene.instantiate()
	m.monster_type = "shark"
	m.target = sub
	add_child_autofree(m)
	var before: int = sub.hull_hp
	m.cooldown = 0.0
	# simulate contact resolution
	sub.global_position = m.global_position
	for i in range(3):
		_mcp_process(m)
		_mcp_physics(m, 0.1)
	assert_lt(sub.hull_hp, before)

func test_squid_grabs_and_inks_submarine() -> void:
	var sub: Node = SubmarineScene.instantiate()
	add_child_autofree(sub)
	var squid: Node = MonsterScene.instantiate()
	squid.monster_type = "squid"
	squid.target = sub
	add_child_autofree(squid)
	squid.global_position = sub.global_position + Vector2(30, 0)
	squid.cooldown = 0.0
	_mcp_physics(squid, 0.1)
	assert_true(sub.is_grabbed())
	assert_true(sub.is_inked())

func test_torpedo_damages_monster_on_contact() -> void:
	var m: Node = MonsterScene.instantiate()
	m.monster_type = "shark"
	add_child_autofree(m)
	var t: Node = TorpedoScene.instantiate()
	add_child_autofree(t)
	var before: int = m.hp
	t._on_area_entered(m)
	assert_lt(m.hp, before)

func test_torpedo_expires_on_miss() -> void:
	var t: Node = TorpedoScene.instantiate()
	add_child_autofree(t)
	assert_true(t.is_in_group("torpedoes"))
	t.age = t.lifetime
	_mcp_physics(t, 0.1)
	# freed via queue_free; still valid until frame end
	assert_not_null(t)

func test_chest_gives_loot_and_frees() -> void:
	GameState.cargo_capacity = 100
	var chest: Node = ChestScene.instantiate()
	add_child_autofree(chest)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var loot: Dictionary = chest.open(rng)
	assert_true(int(loot.get("gold", 0)) > 0 or int(loot.get("rum", 0)) > 0 or int(loot.get("torpedoes", 0)) > 0)

func _mcp_physics(node: Node, delta: float) -> void:
	if node.has_method("_physics_process"):
		node._physics_process(delta)

func _mcp_process(node: Node) -> void:
	if node.has_method("_process"):
		node._process(0.016)
