class_name PubShop
extends RefCounted

const TORPEDO_PRICE: int = 10
const RUM_PRICE: int = 5
const NUKE_PRICE: int = 500
const DEPTH_CHARGE_PRICE: int = 150
const PARROT_PRICE: int = 200

static func trade_rum_to_gold(rum_amount: int, rate: int = 5) -> int:
	return rum_amount * rate

static func buy_rum(gold: int, amount: int, price_per: int = RUM_PRICE) -> Dictionary:
	var cost: int = amount * price_per
	if gold < cost or amount <= 0:
		return {"success": false, "gold": gold, "rum": 0}
	return {"success": true, "gold": gold - cost, "rum": amount}

static func buy_fuel(gold: int, amount: int, price_per: int = RUM_PRICE) -> Dictionary:
	return buy_rum(gold, amount, price_per)

static func buy_torpedoes(gold: int, count: int, price_per: int = TORPEDO_PRICE) -> Dictionary:
	var cost: int = count * price_per
	if gold < cost:
		return {"success": false, "gold": gold, "torpedoes": 0}
	return {"success": true, "gold": gold - cost, "torpedoes": count}

static func buy_nuke(gold: int, price: int = NUKE_PRICE) -> Dictionary:
	if gold < price:
		return {"success": false, "gold": gold, "missiles": 0}
	return {"success": true, "gold": gold - price, "missiles": 1}

static func buy_depth_charge(gold: int, price: int = DEPTH_CHARGE_PRICE) -> Dictionary:
	if gold < price:
		return {"success": false, "gold": gold, "charges": 0}
	return {"success": true, "gold": gold - price, "charges": 1}

static func buy_parrot(gold: int, price: int = PARROT_PRICE) -> Dictionary:
	if gold < price:
		return {"success": false, "gold": gold, "parrot": false}
	return {"success": true, "gold": gold - price, "parrot": true}

static func rename_vessel(gold: int, new_name: String, cost: int = 50) -> Dictionary:
	if gold < cost or new_name.strip_edges().is_empty():
		return {"success": false, "gold": gold, "name": ""}
	return {"success": true, "gold": gold - cost, "name": new_name.strip_edges()}

static func buy_upgrade(gold: int, upgrades: Dictionary, key: String, economy_cost: int) -> Dictionary:
	if gold < economy_cost:
		return {"success": false, "gold": gold, "upgrades": upgrades}
	var new_upgrades: Dictionary = upgrades.duplicate(true)
	new_upgrades[key] = int(new_upgrades.get(key, 0)) + 1
	return {"success": true, "gold": gold - economy_cost, "upgrades": new_upgrades}
