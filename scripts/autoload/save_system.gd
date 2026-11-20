extends Node

const SAVE_PATH: String = "user://save_slot_0.json"

func save_game() -> void:
	var data: Dictionary = {
		"pirate_name": GameState.pirate_name,
		"vessel_name": GameState.vessel_name,
		"gold": GameState.gold,
		"rum": GameState.rum,
		"torpedoes": GameState.torpedoes,
		"nuke_missiles": GameState.nuke_missiles,
		"depth_charges": GameState.depth_charges,
		"has_parrot": GameState.has_parrot,
		"upgrades": GameState.upgrades,
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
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
	GameState.rum = int(data.get("rum", 0))
	GameState.torpedoes = int(data.get("torpedoes", Constants.STARTING_TORPEDOES))
	GameState.nuke_missiles = int(data.get("nuke_missiles", 0))
	GameState.depth_charges = int(data.get("depth_charges", 0))
	GameState.has_parrot = bool(data.get("has_parrot", false))
	GameState.upgrades = data.get("upgrades", GameState.upgrades)
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
