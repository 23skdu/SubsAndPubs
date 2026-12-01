extends GutTest

const MonsterSpawnScript = preload("res://scripts/core/monster_spawn.gd")

func test_band_for_depth() -> void:
	assert_eq(MonsterSpawnScript.band_for_depth(10), "shallow")
	assert_eq(MonsterSpawnScript.band_for_depth(50), "mid")
	assert_eq(MonsterSpawnScript.band_for_depth(80), "deep")

func test_available_monsters() -> void:
	var shallow: Array = MonsterSpawnScript.available_monsters(10)
	assert_true(shallow.has("shark"))
	var deep: Array = MonsterSpawnScript.available_monsters(80)
	assert_true(deep.has("kraken"))

func test_spawn_count_range() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var count: int = MonsterSpawnScript.spawn_count(80, rng)
	assert_true(count >= 3 and count <= 5)

func test_pick_monster() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var m: String = MonsterSpawnScript.pick_monster(10, rng)
	assert_true(m == "shark" or m == "squid")

func test_boss_for_treasure() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var boss: String = MonsterSpawnScript.boss_for_treasure(80, rng)
	assert_true(boss == "kraken" or boss == "diver_pirate")

func test_stats_for() -> void:
	var s: Dictionary = MonsterSpawnScript.stats_for("shark", 50)
	assert_gt(int(s["hp"]), 0)
	assert_gt(float(s["speed"]), 0.0)
