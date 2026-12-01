class_name ContentDB
extends RefCounted

static func load_json(path: String) -> Dictionary:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed

static func monsters_for_band(band: String) -> Array[String]:
	var result: Array[String] = []
	var data: Dictionary = load_json("res://data/monsters.json")
	var bands: Variant = data.get("bands", {})
	if bands is Dictionary and bands.has(band):
		for m in bands[band]:
			result.append(String(m))
	if result.is_empty():
		match band:
			"shallow":
				result = ["shark", "squid", "jellyfish"]
			"mid":
				result = ["shark", "squid", "skeleton_pirate", "jellyfish"]
			"deep":
				result = ["shark", "squid", "skeleton_pirate", "kraken", "diver_pirate"]
	return result

static func island_names(is_pub: bool) -> Array[String]:
	var data: Dictionary = load_json("res://data/islands.json")
	var key: String = "pub_names" if is_pub else "trap_names"
	var result: Array[String] = []
	var arr: Variant = data.get(key, [])
	if arr is Array:
		for n in arr:
			result.append(String(n))
	if result.is_empty():
		if is_pub:
			result = ["Rum Row", "The Salty Eel", "Port Nook", "Grog Harbor"]
		else:
			result = ["Dead Man's Cove", "Pirate's Den", "Ambush Isle", "Skull Reef"]
	return result

static func loot_config() -> Dictionary:
	var data: Dictionary = load_json("res://data/loot.json")
	return data.get("chest", {})