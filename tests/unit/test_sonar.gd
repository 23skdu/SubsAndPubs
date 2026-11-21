extends GutTest

const SonarScript = preload("res://scripts/core/sonar.gd")

func test_scan_range() -> void:
	assert_eq(SonarScript.scan_range(100, 2), 130)

func test_detect_islands() -> void:
	var nodes: Array = [{"distance": 50}, {"distance": 200}]
	var found: Array = SonarScript.detect_islands(nodes, 100)
	assert_eq(found.size(), 1)

func test_detect_contacts() -> void:
	var targets: Array = [
		{"kind": "monster", "type": "shark", "position": Vector2(30, 40)},
		{"kind": "treasure", "type": "chest", "position": Vector2(500, 500)},
	]
	var found: Array[Dictionary] = SonarScript.detect_contacts(Vector2.ZERO, targets, 100.0)
	assert_eq(found.size(), 1)
	assert_eq(found[0]["kind"], "monster")
	assert_eq(found[0]["distance"], 50)

func test_fuzz_sonar() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	for i in range(64):
		var base: int = rng.randi_range(50, 300)
		var lvl: int = rng.randi_range(0, 5)
		var r: int = SonarScript.scan_range(base, lvl)
		assert_gte(r, base)
		var nodes: Array = [
			{"distance": rng.randi_range(0, 500)},
			{"distance": rng.randi_range(0, 500)},
		]
		var det: Array = SonarScript.detect_islands(nodes, r)
		for n in det:
			assert_lte(int(n["distance"]), r)
