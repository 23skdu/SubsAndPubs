extends GutTest

const PirateCoveScript = preload("res://scripts/core/pirate_cove.gd")

func test_encounter_waves() -> void:
	assert_eq(PirateCoveScript.encounter_waves(10), 1)
	assert_eq(PirateCoveScript.encounter_waves(80), 3)

func test_captain_health() -> void:
	assert_eq(PirateCoveScript.captain_health(10), 70)

func test_reward_gold() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var gold: int = PirateCoveScript.reward_gold(10, rng)
	assert_true(gold >= 50)

func test_is_trap() -> void:
	assert_true(PirateCoveScript.is_trap({"is_pub": false}))
	assert_false(PirateCoveScript.is_trap({"is_pub": true}))
