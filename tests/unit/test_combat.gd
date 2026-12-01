extends GutTest

const CombatScript = preload("res://scripts/core/combat.gd")

func test_apply_damage() -> void:
	assert_eq(CombatScript.apply_damage(100, 30, 5), 75)
	assert_eq(CombatScript.apply_damage(10, 30, 0), 0)

func test_torpedo_damage() -> void:
	assert_eq(CombatScript.torpedo_damage(20, 2), 30)

func test_salvo_count() -> void:
	assert_eq(CombatScript.salvo_count(0), 1)
	assert_eq(CombatScript.salvo_count(3), 4)

func test_nuke_damage() -> void:
	assert_eq(CombatScript.nuke_damage(), 9999)

func test_depth_charge_damage() -> void:
	assert_eq(CombatScript.depth_charge_damage(), 150)
	assert_true(CombatScript.is_defeated(0))
	assert_false(CombatScript.is_defeated(5))

func test_nuke_radius() -> void:
	assert_gt(CombatScript.nuke_radius(), 0)

func test_nuke_cooldown_seconds() -> void:
	assert_gt(CombatScript.nuke_cooldown_seconds(), 0.0)
