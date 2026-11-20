extends GutTest

const SurvivalScript = preload("res://scripts/core/survival.gd")

func test_consume_fuel() -> void:
	assert_eq(SurvivalScript.consume_fuel(10, 3), 7)
	assert_eq(SurvivalScript.consume_fuel(2, 5), 0)

func test_consume_oxygen() -> void:
	assert_eq(SurvivalScript.consume_oxygen(10, 4), 6)

func test_is_stranded() -> void:
	assert_true(SurvivalScript.is_stranded(0, 5))
	assert_true(SurvivalScript.is_stranded(5, 0))
	assert_false(SurvivalScript.is_stranded(5, 5))

func test_refill() -> void:
	assert_eq(SurvivalScript.refill(90, 20, 100), 100)
	assert_eq(SurvivalScript.refill(50, 10, 100), 60)
