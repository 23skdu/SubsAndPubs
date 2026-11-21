extends Node

# Exchange rates (gold per rum) vary; default 5.
const DEFAULT_RUM_VALUE: int = 5

func rum_to_gold(rum_amount: int, rate: int = DEFAULT_RUM_VALUE) -> int:
	return rum_amount * rate

func gold_to_rum(gold_amount: int, rate: int = DEFAULT_RUM_VALUE) -> int:
	if rate <= 0:
		return 0
	return int(float(gold_amount) / float(rate))

func upgrade_cost(upgrade_key: String, current_level: int) -> int:
	var base: int = 50
	match upgrade_key:
		"engine_speed":
			base = 100
		"multi_torpedo":
			base = 150
		"nuke_capacity":
			base = 500
		"hull_armor":
			base = 80
		"sonar_range":
			base = 60
		"cargo_space":
			base = 70
		"parrot_tier":
			base = 120
	return base * (current_level + 1)

func can_afford(gold: int, cost: int) -> bool:
	return gold >= cost
