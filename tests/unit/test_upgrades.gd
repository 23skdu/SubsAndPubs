extends GutTest

const UpgradesScript = preload("res://scripts/core/upgrades.gd")

func test_max_level() -> void:
	assert_eq(UpgradesScript.max_level("engine_speed"), 5)
	assert_eq(UpgradesScript.max_level("unknown"), 0)

func test_can_upgrade() -> void:
	assert_true(UpgradesScript.can_upgrade("engine_speed", 0))
	assert_false(UpgradesScript.can_upgrade("engine_speed", 5))

func test_apply_upgrade() -> void:
	var u: Dictionary = {"engine_speed": 0}
	var r: Dictionary = UpgradesScript.apply_upgrade(u, "engine_speed")
	assert_eq(r["engine_speed"], 1)
	# original unchanged
	assert_eq(u["engine_speed"], 0)

func test_apply_upgrade_at_max() -> void:
	var u: Dictionary = {"engine_speed": 5}
	var r: Dictionary = UpgradesScript.apply_upgrade(u, "engine_speed")
	assert_eq(r["engine_speed"], 5)

func test_torpedo_salvo_count() -> void:
	assert_eq(UpgradesScript.torpedo_salvo_count(2), 3)

func test_nuke_capacity() -> void:
	assert_eq(UpgradesScript.nuke_capacity(2), 2)

func test_parrot_hint_strength() -> void:
	assert_eq(UpgradesScript.parrot_hint_strength(3), 3)
