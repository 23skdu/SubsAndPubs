extends GutTest

const PirateCoveScript = preload("res://scripts/core/pirate_cove.gd")
const ParrotScript = preload("res://scripts/core/parrot.gd")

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

func test_parrot_find_pub() -> void:
	var islands: Array = [{"is_pub": true}, {"is_pub": false}]
	assert_eq(ParrotScript.find_pub_islands(islands).size(), 1)

func test_parrot_hint() -> void:
	assert_eq(ParrotScript.hint_for({"is_pub": true}), "Squawk! Pub ahead!")
