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

func test_travel_cost() -> void:
	# costs scale with distance travelled, not absolute depth
	assert_eq(NavigationScript.travel_cost(40, 40, 0), 1)
	assert_eq(NavigationScript.travel_cost(40, 80, 0), 10)
	assert_gt(NavigationScript.travel_cost(40, 200, 0), NavigationScript.travel_cost(40, 80, 0))
	# engine upgrades reduce the cost and it never drops below 1
	assert_lt(NavigationScript.travel_cost(40, 80, 3), NavigationScript.travel_cost(40, 80, 0))
	assert_eq(NavigationScript.travel_cost(40, 40, 5), 1)
	# direction does not matter
	assert_eq(NavigationScript.travel_cost(80, 40, 0), NavigationScript.travel_cost(40, 80, 0))
