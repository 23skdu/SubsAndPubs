extends Node

var pirate_name: String = ""
var vessel_name: String = ""
var gold: int = 0
var rum: int = 0
var torpedoes: int = 10
var nuke_missiles: int = 0
var depth_charges: int = 0
var has_parrot: bool = false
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
	rum = 0
	torpedoes = Constants.STARTING_TORPEDOES
	nuke_missiles = 0
	depth_charges = 0
	has_parrot = false
	upgrades = {
		"engine_speed": 0,
		"multi_torpedo": 0,
		"nuke_capacity": 0,
		"hull_armor": 0,
		"sonar_range": 0,
		"cargo_space": 0,
		"parrot_tier": 0,
	}
