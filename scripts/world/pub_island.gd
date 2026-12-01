extends Control

const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var status: Label = null
var upgrade_box: VBoxContainer = null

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

	status = Label.new()
	status.position = Vector2(40, 130)
	status.add_theme_font_override("font", font)
	status.add_theme_font_size_override("font_size", 16)
	status.add_theme_color_override("font_color", Color(0.9, 0.6, 0.6))
	add_child(status)

	var rate: int = Economy.rum_value_for_depth(int(GameState.region_progress) + 40)
	var rate_lbl := Label.new()
	rate_lbl.position = Vector2(40, 155)
	rate_lbl.text = "Exchange rate: 1 rum = %d gold (deeper islands pay more)" % rate
	rate_lbl.add_theme_font_override("font", font)
	rate_lbl.add_theme_font_size_override("font_size", 14)
	add_child(rate_lbl)

	var btns := VBoxContainer.new()
	btns.position = Vector2(40, 190)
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

	_add_btn(btns, "Repair Hull (scrap or gold)", func():
		if GameState.hull_hp >= GameState.max_hull:
			status.text = "Hull already at full."
			return
		var r: Dictionary = Hull.repair(GameState.hull_hp, GameState.max_hull, GameState.scrap)
		GameState.hull_hp = int(r["hp"])
		GameState.scrap -= int(r["scrap_used"])
		if GameState.hull_hp < GameState.max_hull:
			var cost: int = Hull.repair_cost(GameState.hull_hp, GameState.max_hull)
			if GameState.gold < cost:
				status.text = "Need %d gold or scrap." % cost
				return
			GameState.gold -= cost
			GameState.hull_hp = GameState.max_hull
		SaveSystem.save_game()
		_refresh(info)
		status.text = "Hull repaired."
	)

	# Unified upgrades menu (toggled submenu)
	_add_btn(btns, "UPGRADES", func():
		if upgrade_box:
			upgrade_box.visible = not upgrade_box.visible
			status.text = "Upgrades %s." % ("open" if upgrade_box.visible else "closed")
	)

	_build_upgrade_menu()

	# Rename services: captain and vessel
	var rename_box := HBoxContainer.new()
	rename_box.position = Vector2(700, 190)
	add_child(rename_box)
	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "New vessel name"
	name_edit.custom_minimum_size = Vector2(240, 44)
	name_edit.add_theme_font_override("font", font)
	rename_box.add_child(name_edit)
	var rename_btn := Button.new()
	rename_btn.text = "Rename Vessel (50g)"
	rename_btn.custom_minimum_size = Vector2(240, 44)
	rename_btn.add_theme_font_override("font", font)
	rename_btn.pressed.connect(func():
		var r: Dictionary = PubShop.rename_vessel(GameState.gold, name_edit.text, 50)
		if r["success"]:
			GameState.gold = r["gold"]
			GameState.vessel_name = String(r["name"])
			SaveSystem.save_game()
			status.text = "Vessel renamed."
			_refresh(info)
		else:
			status.text = "Need 50 gold and a name."
	)
	rename_box.add_child(rename_btn)

	var rename_captain_btn := Button.new()
	rename_captain_btn.text = "Rename Captain (50g)"
	rename_captain_btn.custom_minimum_size = Vector2(240, 44)
	rename_captain_btn.position = Vector2(700, 244)
	rename_captain_btn.add_theme_font_override("font", font)
	rename_captain_btn.pressed.connect(func():
		if GameState.gold < 50:
			status.text = "Need 50 gold."
			return
		GameState.gold -= 50
		GameState.pirate_name = "Renamed Pirate"
		SaveSystem.save_game()
		_refresh(info)
		status.text = "Captain renamed."
	)
	add_child(rename_captain_btn)

	var parrot_lbl := Label.new()
	parrot_lbl.position = Vector2(700, 300)
	var ptier: int = int(GameState.upgrades.get("parrot_tier", 0))
	parrot_lbl.text = "Parrot tier %d: %s" % [ptier, Parrot.hint_for({"is_pub": true}, ptier)]
	parrot_lbl.add_theme_font_override("font", font)
	parrot_lbl.add_theme_font_size_override("font_size", 14)
	add_child(parrot_lbl)

	_add_btn(btns, "Leave Island", func():
		GameState.last_pub = "Pub Island"
		SaveSystem.save_game()
		SceneDirector.request_transition(&"underwater")
	)

	_refresh(info)

func _build_upgrade_menu() -> void:
	upgrade_box = VBoxContainer.new()
	upgrade_box.position = Vector2(400, 190)
	upgrade_box.visible = false
	add_child(upgrade_box)
	var hdr := Label.new()
	hdr.text = "— UPGRADES —"
	hdr.add_theme_font_override("font", font)
	hdr.add_theme_font_size_override("font_size", 16)
	upgrade_box.add_child(hdr)
	for key in Upgrades.MAX_LEVELS.keys():
		_add_btn(upgrade_box, "Upgrade %s (%dg)" % [key, Economy.upgrade_cost(key, 0)], func():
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
				"engine_speed":
					pass
			SaveSystem.save_game()
			status.text = "%s upgraded." % key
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
	info.text = "Gold: %d  Rum: %d  Scrap: %d  Torp: %d  Nukes: %d  DC: %d" % [
		GameState.gold, GameState.rum, GameState.scrap, GameState.torpedoes,
		GameState.nuke_missiles, GameState.depth_charges
	]
