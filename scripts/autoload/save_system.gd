extends Node

const SAVE_PATH: String = "user://save_slot_0.json"

var active_slot: int = 0

func slot_path(slot: int = active_slot) -> String:
	return "user://save_slot_%d.json" % clampi(slot, 0, 9)

func save_game(slot: int = active_slot) -> void:
	active_slot = clampi(slot, 0, 9)
	var data: Dictionary = {
		"pirate_name": GameState.pirate_name,
		"vessel_name": GameState.vessel_name,
		"gold": GameState.gold,
		"rum": GameState.rum,
		"max_rum": GameState.max_rum,
		"torpedoes": GameState.torpedoes,
		"nuke_missiles": GameState.nuke_missiles,
		"depth_charges": GameState.depth_charges,
		"fuel": GameState.rum,
		"oxygen": GameState.oxygen,
		"max_fuel": GameState.max_rum,
		"max_oxygen": GameState.max_oxygen,
		"hull_hp": GameState.hull_hp,
		"max_hull": GameState.max_hull,
		"cargo_weight": GameState.cargo_weight,
		"cargo_capacity": GameState.cargo_capacity,
		"sonar_range": GameState.sonar_range,
		"has_parrot": GameState.has_parrot,
		"upgrades": GameState.upgrades,
		"last_pub": GameState.last_pub,
		"discovered_islands": GameState.discovered_islands,
		"region_progress": GameState.region_progress,
		"current_depth": GameState.current_depth,
		"settings": GameState.settings,
		"scrap": GameState.scrap,
		"cosmetics": GameState.cosmetics,
	}
	var file: FileAccess = FileAccess.open(slot_path(active_slot), FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_game(slot: int = active_slot) -> bool:
	active_slot = clampi(slot, 0, 9)
	var path: String = slot_path(active_slot)
	if not FileAccess.file_exists(path):
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parsed
	GameState.pirate_name = String(data.get("pirate_name", ""))
	GameState.vessel_name = String(data.get("vessel_name", ""))
	GameState.gold = int(data.get("gold", 0))
	GameState.rum = int(data.get("rum", data.get("fuel", 100)))
	GameState.max_rum = int(data.get("max_rum", data.get("max_fuel", 100)))
	GameState.torpedoes = int(data.get("torpedoes", Constants.STARTING_TORPEDOES))
	GameState.nuke_missiles = int(data.get("nuke_missiles", 0))
	GameState.depth_charges = int(data.get("depth_charges", 0))
	GameState.oxygen = int(data.get("oxygen", 100))
	GameState.max_oxygen = int(data.get("max_oxygen", 100))
	GameState.hull_hp = int(data.get("hull_hp", 100))
	GameState.max_hull = int(data.get("max_hull", 100))
	GameState.cargo_weight = int(data.get("cargo_weight", 0))
	GameState.cargo_capacity = int(data.get("cargo_capacity", 50))
	GameState.sonar_range = int(data.get("sonar_range", 100))
	GameState.has_parrot = bool(data.get("has_parrot", false))
	GameState.upgrades = data.get("upgrades", GameState.upgrades)
	GameState.last_pub = String(data.get("last_pub", ""))
	var disc: Variant = data.get("discovered_islands", [])
	if disc is Array:
		GameState.discovered_islands.clear()
		for item in disc:
			GameState.discovered_islands.append(String(item))
	GameState.region_progress = int(data.get("region_progress", 0))
	GameState.current_depth = int(data.get("current_depth", 40))
	var sett: Variant = data.get("settings", {})
	if sett is Dictionary:
		GameState.settings = sett.duplicate(true)
	GameState.scrap = int(data.get("scrap", 0))
	var cos: Variant = data.get("cosmetics", [])
	if cos is Array:
		GameState.cosmetics.clear()
		for c in cos:
			GameState.cosmetics.append(String(c))
	return true

func has_save(slot: int = active_slot) -> bool:
	return FileAccess.file_exists(slot_path(slot))
