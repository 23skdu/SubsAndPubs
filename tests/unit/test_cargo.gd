extends GutTest

const CargoScript = preload("res://scripts/core/cargo.gd")

func test_can_add() -> void:
	assert_true(CargoScript.can_add(10, 5, 20))
	assert_false(CargoScript.can_add(18, 5, 20))

func test_add() -> void:
	assert_eq(CargoScript.add(10, 5, 20), 15)
	assert_eq(CargoScript.add(18, 5, 20), 18)

func test_free_space() -> void:
	assert_eq(CargoScript.free_space(10, 20), 10)
	assert_eq(CargoScript.free_space(25, 20), 0)
