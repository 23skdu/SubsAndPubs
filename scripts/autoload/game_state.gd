extends Node

var pirate_name: String = ""
var vessel_name: String = ""
var gold: int = 0
var rum: int = 100
var max_rum: int = 100
var torpedoes: int = 10
var nuke_missiles: int = 0
var depth_charges: int = 0
# Backwards-compatible aliases: rum powers the submarine (fuel == rum).
var fuel: int:
	get:
		return rum
	set(value):
		rum = value
var max_fuel: int:
	get:
		return max_rum
	set(value):
		max_rum = value
var oxygen: int = 100
var max_oxygen: int = 100
var hull_hp: int = 100
var max_hull: int = 100
var cargo_weight: int = 0
var cargo_capacity: int = 50
var sonar_range: int = 100
var has_parrot: bool = false
var high_contrast: bool = false
var touch_controls: bool = true
var last_pub: String = ""
var discovered_islands: Array[String] = []
var region_progress: int = 0
var current_depth: int = 40
var settings: Dictionary = {}
var scrap: int = 0
var cosmetics: Array[String] = []
var upgrades: Dictionary = {
	"engine_speed": 0,
	"multi_torpedo": 0,
	"nuke_capacity": 0,
	"hull_armor": 0,
	"sonar_range": 0,
	"cargo_space": 0,
	"parrot_tier": 0,
}

func reset() -> void:
	pirate_name = ""
	vessel_name = ""
	gold = Constants.STARTING_GOLD
	rum = 100
	max_rum = 100
	torpedoes = Constants.STARTING_TORPEDOES
	nuke_missiles = 0
	depth_charges = 0
	oxygen = 100
	max_oxygen = 100
	hull_hp = 100
	max_hull = 100
	cargo_weight = 0
	cargo_capacity = 50
	sonar_range = 100
	has_parrot = false
	last_pub = ""
	discovered_islands = []
	region_progress = 0
	current_depth = 40
	settings = {}
	scrap = 0
	cosmetics = []
	upgrades = {
		"engine_speed": 0,
		"multi_torpedo": 0,
		"nuke_capacity": 0,
		"hull_armor": 0,
		"sonar_range": 0,
		"cargo_space": 0,
		"parrot_tier": 0,
	}
