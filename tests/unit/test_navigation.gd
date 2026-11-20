extends GutTest

const NavigationScript = preload("res://scripts/core/navigation.gd")

func test_fuel_cost() -> void:
	assert_eq(NavigationScript.fuel_cost(10, 0), 20)
	assert_true(NavigationScript.fuel_cost(10, 5) < 20)

func test_oxygen_drain() -> void:
	assert_eq(NavigationScript.oxygen_drain(10, 5.0), 5)
	assert_eq(NavigationScript.oxygen_drain(80, 2.0), 6)

func test_max_depth_for_engine() -> void:
	assert_eq(NavigationScript.max_depth_for_engine(0), 30)
	assert_eq(NavigationScript.max_depth_for_engine(2), 70)
