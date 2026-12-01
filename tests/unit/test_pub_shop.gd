extends GutTest

const PubShopScript = preload("res://scripts/core/pub_shop.gd")

func test_trade_rum_to_gold() -> void:
	assert_eq(PubShopScript.trade_rum_to_gold(4, 5), 20)

func test_buy_rum_success() -> void:
	var r: Dictionary = PubShopScript.buy_rum(100, 5, 5)
	assert_true(r["success"])
	assert_eq(r["gold"], 75)
	assert_eq(r["rum"], 5)

func test_buy_rum_fail() -> void:
	var r: Dictionary = PubShopScript.buy_rum(10, 5, 5)
	assert_false(r["success"])

func test_buy_fuel_alias() -> void:
	var r: Dictionary = PubShopScript.buy_fuel(100, 2, 5)
	assert_true(r["success"])
	assert_eq(r["rum"], 2)

func test_buy_torpedoes_success() -> void:
	var r: Dictionary = PubShopScript.buy_torpedoes(100, 5, 10)
	assert_true(r["success"])
	assert_eq(r["gold"], 50)
	assert_eq(r["torpedoes"], 5)

func test_buy_torpedoes_fail() -> void:
	var r: Dictionary = PubShopScript.buy_torpedoes(10, 5, 10)
	assert_false(r["success"])

func test_buy_nuke() -> void:
	var r: Dictionary = PubShopScript.buy_nuke(600, 500)
	assert_true(r["success"])
	assert_eq(r["missiles"], 1)

func test_buy_parrot() -> void:
	var r: Dictionary = PubShopScript.buy_parrot(300, 200)
	assert_true(r["parrot"])

func test_buy_depth_charge() -> void:
	var r: Dictionary = PubShopScript.buy_depth_charge(200, 150)
	assert_true(r["success"])
	assert_eq(r["charges"], 1)

func test_rename_vessel() -> void:
	var r: Dictionary = PubShopScript.rename_vessel(100, "The Kraken", 50)
	assert_true(r["success"])
	assert_eq(r["gold"], 50)
	assert_eq(r["name"], "The Kraken")

func test_buy_upgrade() -> void:
	var u: Dictionary = {"engine_speed": 0}
	var r: Dictionary = PubShopScript.buy_upgrade(200, u, "engine_speed", 100)
	assert_true(r["success"])
	assert_eq(r["upgrades"]["engine_speed"], 1)
	assert_eq(r["gold"], 100)
