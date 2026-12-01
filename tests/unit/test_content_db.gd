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