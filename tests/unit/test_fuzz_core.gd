extends GutTest

const CargoScript = preload("res://scripts/core/cargo.gd")
const CombatScript = preload("res://scripts/core/combat.gd")
const HullScript = preload("res://scripts/core/hull.gd")
const IslandGenScript = preload("res://scripts/core/island_generator.gd")
const LootTableScript = preload("res://scripts/core/loot_table.gd")
const MonsterSpawnScript = preload("res://scripts/core/monster_spawn.gd")
const NavigationScript = preload("res://scripts/core/navigation.gd")
const ParrotScript = preload("res://scripts/core/parrot.gd")
const PirateCoveScript = preload("res://scripts/core/pirate_cove.gd")
const PubShopScript = preload("res://scripts/core/pub_shop.gd")
const RegionGenScript = preload("res://scripts/core/region_generator.gd")
const SceneRouteScript = preload("res://scripts/core/scene_route.gd")
const SonarScript = preload("res://scripts/core/sonar.gd")
const SurvivalScript = preload("res://scripts/core/survival.gd")
const UpgradesScript = preload("res://scripts/core/upgrades.gd")
const WorldMapScript = preload("res://scripts/core/world_map.gd")

func test_fuzz_cargo_and_survival() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in range(100):
		var cap: int = rng.randi_range(10, 200)
		var cur: int = rng.randi_range(0, cap)
		var item: int = rng.randi_range(0, 100)
		var next_w: int = CargoScript.add(cur, item, cap)
		assert_lte(next_w, cap)
		assert_gte(CargoScript.free_space(next_w, cap), 0)

		var fuel: int = SurvivalScript.consume_fuel(rng.randi_range(0, 100), rng.randi_range(0, 120))
		var oxy: int = SurvivalScript.consume_oxygen(rng.randi_range(0, 100), rng.randi_range(0, 120))
		assert_gte(fuel, 0)
		assert_gte(oxy, 0)
		assert_eq(SurvivalScript.is_stranded(fuel, oxy), fuel <= 0 or oxy <= 0)
		assert_lte(SurvivalScript.refill(fuel, rng.randi_range(1, 200), 100), 100)

func test_fuzz_combat_hull_navigation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in range(100):
		var hp: int = rng.randi_range(1, 200)
		var dmg: int = rng.randi_range(0, 300)
		var armor_lvl: int = rng.randi_range(0, 5)
		var new_hp: int = HullScript.apply_armor_damage(hp, dmg, armor_lvl)
		assert_gte(new_hp, 0)
		assert_lte(new_hp, hp)
		assert_eq(CombatScript.is_defeated(new_hp), new_hp <= 0)

		var rep: Dictionary = HullScript.repair(new_hp, 200, rng.randi_range(0, 25))
		assert_gte(int(rep["hp"]), new_hp)
		assert_lte(int(rep["hp"]), 200)

		var dist: int = rng.randi_range(1, 100)
		var eng: int = rng.randi_range(0, 5)
		assert_gte(NavigationScript.fuel_cost(dist, eng), 1)
		assert_gte(NavigationScript.oxygen_drain(rng.randi_range(0, 150), rng.randf_range(0.1, 10.0)), 1)
		assert_gte(NavigationScript.max_depth_for_engine(eng), 30)

func test_fuzz_generators_and_loot() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in range(100):
		var depth: int = rng.randi_range(0, 150)
		var has_p: bool = rng.randf() < 0.5
		var isl: Dictionary = IslandGenScript.generate(depth, rng, has_p)
		assert_true(isl.has("is_pub"))
		assert_eq(PirateCoveScript.is_trap(isl), not bool(isl["is_pub"]))
		var hint: String = ParrotScript.hint_for(isl)
		assert_false(hint.is_empty())

		var m: String = MonsterSpawnScript.pick_monster(depth, rng)
		assert_false(m.is_empty())
		var boss: String = MonsterSpawnScript.boss_for_treasure(depth, rng)
		assert_true(boss in ["kraken", "diver_pirate"])

		var chest: Dictionary = LootTableScript.roll_chest(rng, has_p)
		assert_gte(int(chest["gold"]), 20)
		var wreck: Dictionary = LootTableScript.roll_wreck(rng)
		assert_gte(int(wreck["gold"]), 5)
		var pirate: Dictionary = LootTableScript.roll_defeated_pirate(rng)
		assert_gte(int(pirate["gold"]), 15)

		var reg: Array[Dictionary] = RegionGenScript.generate(depth, rng)
		assert_gte(reg.size(), 3)

func test_fuzz_shop_upgrades_and_map() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7777
	var u: Dictionary = {}
	var keys: Array[String] = ["engine_speed", "multi_torpedo", "nuke_capacity", "hull_armor", "sonar_range", "cargo_space", "parrot_tier"]
	for i in range(100):
		var k: String = keys[rng.randi() % keys.size()]
		u = UpgradesScript.apply_upgrade(u, k)
		assert_lte(int(u.get(k, 0)), UpgradesScript.max_level(k))
		var gold: int = rng.randi_range(0, 1000)
		var res: Dictionary = PubShopScript.buy_torpedoes(gold, rng.randi_range(1, 10))
		assert_lte(int(res["gold"]), gold)

	var wm := WorldMapScript.new()
	for i in range(20):
		var a := StringName("n_%d" % rng.randi_range(0, 9))
		var b := StringName("n_%d" % rng.randi_range(0, 9))
		wm.add_node(a)
		wm.add_node(b)
		wm.add_edge(a, b, rng.randi_range(1, 20))
		assert_true(wm.has_node(a))
		assert_gte(wm.cost(a, b), 1)

	for key in SceneRouteScript.all_keys():
		assert_true(SceneRouteScript.has_route(key))
		for dest in SceneRouteScript.destinations_for(key):
			assert_true(SceneRouteScript.can_transition(key, dest))
