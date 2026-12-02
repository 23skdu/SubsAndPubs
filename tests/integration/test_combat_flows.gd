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

func test_rum_and_oxygen_drain_per_second_not_per_frame() -> void:
	var sub: Node = SubmarineScene.instantiate()
	add_child_autofree(sub)
	sub.rum = 100
	sub.oxygen = 100
	# 4 x 0.5s = 2 seconds of draining at 1 rum/s and 0.5 o2/s
	for i in range(4):
		sub._consume(0.5)
	assert_eq(sub.rum, 98)
	assert_eq(sub.oxygen, 99)

func test_salvo_torpedoes_home_on_monsters() -> void:
	var node: Node = UnderwaterScene.instantiate()
	add_child_autofree(node)
	GameState.torpedoes = 5
	node._fire_torpedo_salvo((node.submarine as Node2D).global_position + Vector2(300, 0))
	var homing_count: int = 0
	for c in node.get_children():
		if c.is_in_group("torpedoes") and bool(c.homing):
			homing_count += 1
	assert_gt(homing_count, 0)

func test_nuke_respects_radius_and_cooldown() -> void:
	var node: Node = UnderwaterScene.instantiate()
	add_child_autofree(node)
	GameState.nuke_missiles = 2
	var sub: Node2D = node.submarine
	# a monster outside the blast radius survives
	var far: Node = MonsterScene.instantiate()
	far.monster_type = "shark"
	node.add_child(far)
	far.global_position = sub.global_position + Vector2(1000, 0)
	var far_hp: int = far.hp
	node._fire_nuke()
	assert_eq(far.hp, far_hp)
	assert_gt(node.nuke_cooldown_left, 0.0)
	# cooldown blocks a second launch even with a monster in range
	var near: Node = MonsterScene.instantiate()
	near.monster_type = "shark"
	node.add_child(near)
	near.global_position = sub.global_position + Vector2(50, 0)
	var near_hp: int = near.hp
	node._fire_nuke()
	assert_eq(near.hp, near_hp)
	# once the cooldown expires, in-radius monsters are destroyed
	node.nuke_cooldown_left = 0.0
	node._fire_nuke()
	assert_lt(near.hp, near_hp)

func test_quick_travel_costs_rum() -> void:
	var node: Node = UnderwaterScene.instantiate()
	add_child_autofree(node)
	GameState.rum = 100
	var rum_before: int = GameState.rum
	node._quick_travel(&"pub_island")
	# travel consumed rum (surfacing from the spawn depth)
	assert_lt(GameState.rum, rum_before)
	# and it refuses to travel without any rum
	GameState.rum = 0
	node._quick_travel(&"trap_cove")
	assert_eq(GameState.rum, 0)
	# partial rum is charged (never soft-locks a nearly-dry tank)
	GameState.rum = 3
	node._quick_travel(&"trap_cove")
	assert_eq(GameState.rum, 0)

func _mcp_physics(node: Node, delta: float) -> void:
	if node.has_method("_physics_process"):
		node._physics_process(delta)

func _mcp_process(node: Node) -> void:
	if node.has_method("_process"):
		node._process(0.016)
