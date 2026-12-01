extends Control

const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var status: Label = null

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.12, 0.18)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "PUB ISLAND"
	title.position = Vector2(40, 30)
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
	add_child(title)

	var info := Label.new()
	info.position = Vector2(40, 90)
	info.add_theme_font_override("font", font)
	info.add_theme_font_size_override("font_size", 18)
	add_child(info)
	info.text = "Gold: %d  Rum: %d  Torpedoes: %d  Nukes: %d  DepthCharges: %d" % [
		GameState.gold, GameState.rum, GameState.torpedoes, GameState.nuke_missiles, GameState.depth_charges
	]

	status = Label.new()
	status.position = Vector2(40, 130)
	status.add_theme_font_override("font", font)
	status.add_theme_font_size_override("font_size", 16)
	status.add_theme_color_override("font_color", Color(0.9, 0.6, 0.6))
	add_child(status)

	var btns := VBoxContainer.new()
	btns.position = Vector2(40, 180)
	add_child(btns)

	_add_btn(btns, "Buy 5 Rum (25g)", func():
		var r: Dictionary = PubShop.buy_rum(GameState.gold, 5, 5)
		if r["success"]:
			GameState.gold = r["gold"]
			GameState.rum = min(GameState.max_rum, GameState.rum + int(r["rum"]))
			_refresh(info)
			status.text = "Bought rum."
		else:
			status.text = "Not enough gold."
	)

	_add_btn(btns, "Buy 5 Torpedoes (50g)", func():
		var r: Dictionary = PubShop.buy_torpedoes(GameState.gold, 5, 10)
		if r["success"]:
			GameState.gold = r["gold"]
			GameState.torpedoes += r["torpedoes"]
			_refresh(info)
			status.text = "Bought torpedoes."
		else:
			status.text = "Not enough gold."
	)

	_add_btn(btns, "Buy Nuke Missile (500g)", func():
		var cap_lvl: int = max(1, int(GameState.upgrades.get("nuke_capacity", 0)) + 1)
		if GameState.nuke_missiles >= Upgrades.nuke_capacity(cap_lvl):
			status.text = "At nuke capacity (%d)." % Upgrades.nuke_capacity(cap_lvl)
			return
		var r: Dictionary = PubShop.buy_nuke(GameState.gold, 500)
		if r["success"]:
			GameState.gold = r["gold"]
			GameState.nuke_missiles += r["missiles"]
			_refresh(info)
			status.text = "Bought nuke."
		else:
			status.text = "Not enough gold."
	)

	_add_btn(btns, "Buy Depth Charge (150g)", func():
		var r: Dictionary = PubShop.buy_depth_charge(GameState.gold, 150)
		if r["success"]:
			GameState.gold = r["gold"]
			GameState.depth_charges += r["charges"]
			_refresh(info)
			status.text = "Bought depth charge."
		else:
			status.text = "Not enough gold."
	)

	_add_btn(btns, "Buy Parrot (200g)", func():
		if GameState.has_parrot:
			status.text = "Already have a parrot."
			return
		var r: Dictionary = PubShop.buy_parrot(GameState.gold, 200)
		if r["success"]:
			GameState.gold = r["gold"]
			GameState.has_parrot = true
			_refresh(info)
			status.text = "Bought parrot."
		else:
			status.text = "Not enough gold."
	)

	_add_btn(btns, "Upgrade Engine (gold)", func():
		var lvl: int = int(GameState.upgrades.get("engine_speed", 0))
		var cost: int = Economy.upgrade_cost("engine_speed", lvl)
		if GameState.gold < cost:
			status.text = "Need %d gold." % cost
			return
		GameState.gold -= cost
		GameState.upgrades = Upgrades.apply_upgrade(GameState.upgrades, "engine_speed")
		SaveSystem.save_game()
		_refresh(info)
		status.text = "Engine upgraded."
	)

	_add_btn(btns, "Upgrade Multi-Torpedo (gold)", func():
		var lvl: int = int(GameState.upgrades.get("multi_torpedo", 0))
		var cost: int = Economy.upgrade_cost("multi_torpedo", lvl)
		if GameState.gold < cost:
			status.text = "Need %d gold." % cost
			return
		GameState.gold -= cost
		GameState.upgrades = Upgrades.apply_upgrade(GameState.upgrades, "multi_torpedo")
		SaveSystem.save_game()
		_refresh(info)
		status.text = "Multi-torpedo upgraded."
	)

	_add_btn(btns, "Buy 10 Rum (50g)", func():
		var r: Dictionary = PubShop.buy_rum(GameState.gold, 10, 5)
		if r["success"]:
			GameState.gold = r["gold"]
			GameState.rum = min(GameState.max_rum, GameState.rum + int(r["rum"]))
			SaveSystem.save_game()
			_refresh(info)
			status.text = "Bought rum."
		else:
			status.text = "Not enough gold."
	)

	_add_btn(btns, "Refill Oxygen (20g)", func():
		if GameState.gold < 20:
			status.text = "Need 20 gold."
			return
		GameState.gold -= 20
		GameState.oxygen = GameState.max_oxygen
		SaveSystem.save_game()
		_refresh(info)
		status.text = "Oxygen refilled."
	)
	_add_btn(btns, "Repair Hull (30g)", func():
		if GameState.gold < 30:
			status.text = "Need 30 gold."
			return
		GameState.gold -= 30
		GameState.hull_hp = GameState.max_hull
		SaveSystem.save_game()
		_refresh(info)
		status.text = "Hull repaired."
	)

	for key in ["nuke_capacity", "hull_armor", "sonar_range", "cargo_space", "parrot_tier"]:
		_add_btn(btns, "Upgrade %s (gold)" % key, func():
			var lvl: int = int(GameState.upgrades.get(key, 0))
			if not Upgrades.can_upgrade(key, lvl):
				status.text = "%s is at max level." % key
				return
			var cost: int = Economy.upgrade_cost(key, lvl)
			if GameState.gold < cost:
				status.text = "Need %d gold." % cost
				return
			GameState.gold -= cost
			GameState.upgrades = Upgrades.apply_upgrade(GameState.upgrades, key)
			# apply stat changes
			match key:
				"cargo_space":
					GameState.cargo_capacity += 10
				"hull_armor":
					GameState.max_hull += 10
					GameState.hull_hp = GameState.max_hull
				"sonar_range":
					GameState.sonar_range += 15
				"parrot_tier":
					GameState.has_parrot = true
			SaveSystem.save_game()
			_refresh(info)
			status.text = "%s upgraded." % key
		)

	_add_btn(btns, "Rename Captain (50g)", func():
		if GameState.gold < 50:
			status.text = "Need 50 gold."
			return
		GameState.gold -= 50
		GameState.pirate_name = "Renamed Pirate"
		SaveSystem.save_game()
		status.text = "Captain renamed."
	)

	_add_btn(btns, "Leave Island", func():
		SaveSystem.save_game()
		SceneDirector.request_transition(&"underwater")
	)

func _add_btn(parent: Node, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 44)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(cb)
	parent.add_child(b)

func _refresh(info: Label) -> void:
	info.text = "Gold: %d  Rum: %d  Torpedoes: %d  Nukes: %d  DepthCharges: %d" % [
		GameState.gold, GameState.rum, GameState.torpedoes, GameState.nuke_missiles, GameState.depth_charges
	]
	# keep reference
	pass
