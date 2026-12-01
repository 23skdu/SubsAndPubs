extends GutTest

const ContentDBScript = preload("res://scripts/core/content_db.gd")

func test_load_json() -> void:
	var data: Dictionary = ContentDBScript.load_json("res://data/monsters.json")
	assert_true(data.has("bands"))

func test_monsters_for_band() -> void:
	var shallow: Array[String] = ContentDBScript.monsters_for_band("shallow")
	assert_true(shallow.has("shark"))
	var deep: Array[String] = ContentDBScript.monsters_for_band("deep")
	assert_true(deep.has("kraken"))

func test_island_names() -> void:
	var pubs: Array[String] = ContentDBScript.island_names(true)
	assert_gt(pubs.size(), 0)
	var traps: Array[String] = ContentDBScript.island_names(false)
	assert_gt(traps.size(), 0)

func test_loot_config() -> void:
	var cfg: Dictionary = ContentDBScript.loot_config()
	assert_true(cfg.has("gold_min"))