extends GutTest

const SonarScript = preload("res://scripts/core/sonar.gd")

func test_scan_range() -> void:
	assert_eq(SonarScript.scan_range(100, 2), 130)

func test_detect_islands() -> void:
	var nodes: Array = [{"distance": 50}, {"distance": 200}]
	var found: Array = SonarScript.detect_islands(nodes, 100)
	assert_eq(found.size(), 1)
