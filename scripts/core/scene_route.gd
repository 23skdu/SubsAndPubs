class_name SceneRoute
extends RefCounted

const ROUTES: Dictionary = {
	&"boot": "res://scenes/boot/boot.tscn",
	&"main_menu": "res://scenes/ui/main_menu.tscn",
	&"name_entry": "res://scenes/ui/name_entry.tscn",
	&"ocean": "res://scenes/world/ocean.tscn",
	&"underwater": "res://scenes/world/underwater.tscn",
	&"pub_island": "res://scenes/world/pub_island.tscn",
	&"trap_cove": "res://scenes/world/trap_cove.tscn",
	&"world_map": "res://scenes/world/world_map.tscn",
}

const ADJACENT: Dictionary = {
	&"boot": [&"main_menu"],
	&"main_menu": [&"name_entry", &"underwater"],
	&"name_entry": [&"underwater", &"main_menu"],
	&"ocean": [&"main_menu"],
	&"underwater": [&"main_menu", &"pub_island", &"trap_cove", &"world_map"],
	&"pub_island": [&"underwater", &"main_menu"],
	&"trap_cove": [&"underwater", &"pub_island", &"main_menu"],
	&"world_map": [&"underwater", &"main_menu"],
}

static func has_route(key: StringName) -> bool:
	return ROUTES.has(key)

static func path_for(key: StringName) -> String:
	return String(ROUTES.get(key, ""))

static func can_transition(from_key: StringName, to_key: StringName) -> bool:
	if from_key == to_key or not has_route(from_key) or not has_route(to_key):
		return false
	var destinations: Array = ADJACENT.get(from_key, [])
	return destinations.has(to_key)

static func all_keys() -> Array[StringName]:
	var keys: Array[StringName] = []
	for key: StringName in ROUTES.keys():
		keys.append(key)
	return keys

static func destinations_for(key: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	for destination: StringName in ADJACENT.get(key, []):
		result.append(destination)
	return result
