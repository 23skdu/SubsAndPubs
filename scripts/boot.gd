extends Node

func _ready() -> void:
	SceneDirector.current_key = &"boot"
	var started: bool = SceneDirector.request_transition(&"main_menu")
	if not started:
		push_warning("NookNook's Subs & Pubs: could not load the main menu.")
