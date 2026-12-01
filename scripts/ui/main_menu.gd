extends Control

signal play_requested()
signal exit_requested()

const MUSIC_PATH: String = "res://assets/audio/pirate_shanty.wav"
const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var info_panel: PanelContainer = null
var info_title: Label = null
var info_body: RichTextLabel = null
var fronds: Array[Node] = []
var _sway_time: float = 0.0
var audio_panel: PanelContainer = null

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	_build_3d_backdrop()
	_build_backdrop()
	_build_music()
	_build_menu()
	_build_audio_panel()
	accessibility_name = "Main menu"

func _build_3d_backdrop() -> void:
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	add_child(container)
	move_child(container, 0)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)

	var world := Node3D.new()
	viewport.add_child(world)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 8, 12)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 0))
	world.add_child(cam)

	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	plane.subdivide_width = 64
	plane.subdivide_depth = 64
	water.mesh = plane
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/water.gdshader") as Shader
	water.material_override = mat
	world.add_child(water)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, 30, 0)
	world.add_child(light)

	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.05, 0.1, 0.2)
	env.environment = environment
	world.add_child(env)

func _build_backdrop() -> void:
	var sky := ColorRect.new()
	sky.color = Color(0.05, 0.12, 0.28, 0.35)
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sky)

	var sea := ColorRect.new()
	sea.color = Color(0.02, 0.25, 0.35)
	sea.anchor_top = 0.55
	sea.anchor_bottom = 1.0
	sea.anchor_left = 0.0
	sea.anchor_right = 1.0
	sea.offset_top = 0
	sea.offset_bottom = 0
	sea.offset_left = 0
	sea.offset_right = 0
	sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sea)

	var sun := ColorRect.new()
	sun.color = Color(1.0, 0.75, 0.35)
	sun.size = Vector2(90, 90)
	sun.position = Vector2(980, 120)
	sun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sun)

	# Deserted island
	var island := Polygon2D.new()
	island.polygon = PackedVector2Array([
		Vector2(420, 470), Vector2(520, 430), Vector2(650, 420),
		Vector2(780, 440), Vector2(860, 480), Vector2(820, 520),
		Vector2(640, 535), Vector2(460, 520)
	])
	island.color = Color(0.76, 0.62, 0.38)
	island.position = Vector2(0, 0)
	add_child(island)

	# Palm trunk
	var trunk := ColorRect.new()
	trunk.color = Color(0.35, 0.22, 0.1)
	trunk.size = Vector2(14, 110)
	trunk.position = Vector2(600, 320)
	trunk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(trunk)

	# Palm fronds
	for i in range(5):
		var frond := ColorRect.new()
		frond.color = Color(0.18, 0.45, 0.2)
		frond.size = Vector2(70, 12)
		frond.position = Vector2(575 - i*5, 300 + i*6)
		frond.rotation = deg_to_rad(-30 + i*15)
		frond.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(frond)
		fronds.append(frond)

	# Treasure chest
	var chest_body := ColorRect.new()
	chest_body.color = Color(0.45, 0.28, 0.12)
	chest_body.size = Vector2(110, 60)
	chest_body.position = Vector2(690, 430)
	chest_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(chest_body)

	var chest_lid := ColorRect.new()
	chest_lid.color = Color(0.55, 0.34, 0.16)
	chest_lid.size = Vector2(110, 28)
	chest_lid.position = Vector2(690, 402)
	chest_lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(chest_lid)

	var chest_band := ColorRect.new()
	chest_band.color = Color(0.85, 0.72, 0.25)
	chest_band.size = Vector2(110, 8)
	chest_band.position = Vector2(690, 428)
	chest_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(chest_band)

	# Gold coins spilling
	for i in range(8):
		var coin := ColorRect.new()
		coin.color = Color(0.95, 0.82, 0.25)
		coin.size = Vector2(12, 12)
		var row: int = int(float(i) / 4.0)
		coin.position = Vector2(700 + (i % 4) * 16, 492 + row * 14)
		coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(coin)

	# Title label
	var title := Label.new()
	title.text = "NOOKNOOK'S SUBS & PUBS"
	title.position = Vector2(60, 60)
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "POST-APOCALYPSE NUCLEAR SUB PIRATE RPG"
	subtitle.position = Vector2(64, 118)
	subtitle.add_theme_font_override("font", font)
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.85, 0.95))
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(subtitle)

func _build_music() -> void:
	AudioManager.play_music(MUSIC_PATH, true)

func _build_menu() -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(80, 220)
	panel.custom_minimum_size = Vector2(320, 0)
	add_child(panel)

	var play_btn := Button.new()
	play_btn.text = "PLAY"
	play_btn.accessibility_name = "Play new game"
	play_btn.custom_minimum_size = Vector2(300, 56)
	play_btn.add_theme_font_override("font", font)
	play_btn.add_theme_font_size_override("font_size", 28)
	play_btn.pressed.connect(_on_play)
	panel.add_child(play_btn)

	var slot_btn := Button.new()
	slot_btn.text = "SLOT %d" % (SaveSystem.active_slot + 1)
	slot_btn.accessibility_name = "Select save slot"
	slot_btn.custom_minimum_size = Vector2(300, 44)
	slot_btn.add_theme_font_override("font", font)
	slot_btn.add_theme_font_size_override("font_size", 20)
	panel.add_child(slot_btn)

	var continue_btn := Button.new()
	continue_btn.text = "CONTINUE"
	continue_btn.accessibility_name = "Continue saved game"
	continue_btn.custom_minimum_size = Vector2(300, 48)
	continue_btn.add_theme_font_override("font", font)
	continue_btn.add_theme_font_size_override("font_size", 22)
	continue_btn.pressed.connect(_on_continue)
	continue_btn.visible = SaveSystem.has_save(SaveSystem.active_slot)
	panel.add_child(continue_btn)

	slot_btn.pressed.connect(func():
		SaveSystem.active_slot = (SaveSystem.active_slot + 1) % 3
		slot_btn.text = "SLOT %d" % (SaveSystem.active_slot + 1)
		continue_btn.visible = SaveSystem.has_save(SaveSystem.active_slot)
	)

	var a11y_btn := Button.new()
	a11y_btn.text = "HIGH CONTRAST: " + ("ON" if GameState.high_contrast else "OFF")
	a11y_btn.accessibility_name = "Toggle high contrast accessibility mode"
	a11y_btn.custom_minimum_size = Vector2(300, 44)
	a11y_btn.add_theme_font_override("font", font)
	a11y_btn.add_theme_font_size_override("font_size", 18)
	a11y_btn.pressed.connect(func():
		GameState.high_contrast = not GameState.high_contrast
		a11y_btn.text = "HIGH CONTRAST: " + ("ON" if GameState.high_contrast else "OFF")
	)
	panel.add_child(a11y_btn)

	var touch_btn := Button.new()
	touch_btn.text = "TOUCH CONTROLS: " + ("ON" if GameState.touch_controls else "OFF")
	touch_btn.accessibility_name = "Toggle mobile touch controls"
	touch_btn.custom_minimum_size = Vector2(300, 44)
	touch_btn.add_theme_font_override("font", font)
	touch_btn.add_theme_font_size_override("font_size", 18)
	touch_btn.pressed.connect(func():
		GameState.touch_controls = not GameState.touch_controls
		touch_btn.text = "TOUCH CONTROLS: " + ("ON" if GameState.touch_controls else "OFF")
	)
	panel.add_child(touch_btn)

	var controls_btn := Button.new()
	controls_btn.text = "CONTROLS"
	controls_btn.custom_minimum_size = Vector2(300, 48)
	controls_btn.add_theme_font_override("font", font)
	controls_btn.add_theme_font_size_override("font_size", 22)
	controls_btn.pressed.connect(_on_controls)
	panel.add_child(controls_btn)

	var about_btn := Button.new()
	about_btn.text = "ABOUT"
	about_btn.custom_minimum_size = Vector2(300, 48)
	about_btn.add_theme_font_override("font", font)
	about_btn.add_theme_font_size_override("font_size", 22)
	about_btn.pressed.connect(_on_about)
	panel.add_child(about_btn)

	var audio_btn := Button.new()
	audio_btn.text = "AUDIO: MUSIC -/+"
	audio_btn.custom_minimum_size = Vector2(300, 44)
	audio_btn.add_theme_font_override("font", font)
	audio_btn.add_theme_font_size_override("font_size", 18)
	audio_btn.pressed.connect(func():
		if audio_panel:
			audio_panel.visible = not audio_panel.visible
	)
	panel.add_child(audio_btn)

	var exit_btn := Button.new()
	exit_btn.text = "EXIT"
	exit_btn.custom_minimum_size = Vector2(300, 48)
	exit_btn.add_theme_font_override("font", font)
	exit_btn.add_theme_font_size_override("font_size", 22)
	exit_btn.pressed.connect(_on_exit)
	panel.add_child(exit_btn)

	# Info panel
	info_panel = PanelContainer.new()
	info_panel.visible = false
	info_panel.position = Vector2(460, 220)
	info_panel.custom_minimum_size = Vector2(420, 260)
	add_child(info_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	info_panel.add_child(margin)

	var stack := VBoxContainer.new()
	margin.add_child(stack)

	info_title = Label.new()
	info_title.text = ""
	info_title.add_theme_font_override("font", font)
	info_title.add_theme_font_size_override("font_size", 24)
	stack.add_child(info_title)

	info_body = RichTextLabel.new()
	info_body.bbcode_enabled = true
	info_body.custom_minimum_size = Vector2(380, 180)
	info_body.add_theme_font_override("normal_font", font)
	stack.add_child(info_body)

	var back_btn := Button.new()
	back_btn.text = "BACK"
	back_btn.add_theme_font_override("font", font)
	back_btn.pressed.connect(func(): info_panel.visible = false)
	stack.add_child(back_btn)

	play_btn.grab_focus()

func _process(delta: float) -> void:
	_sway_time += delta
	for i in range(fronds.size()):
		var f: Node = fronds[i]
		if f is Control:
			(f as Control).rotation = deg_to_rad(-30 + i*15) + sin(_sway_time * 1.5 + i) * 0.05

func _build_audio_panel() -> void:
	audio_panel = PanelContainer.new()
	audio_panel.visible = false
	audio_panel.position = Vector2(460, 220)
	audio_panel.custom_minimum_size = Vector2(320, 160)
	add_child(audio_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	audio_panel.add_child(margin)
	var stack := VBoxContainer.new()
	margin.add_child(stack)
	var t := Label.new()
	t.text = "AUDIO SETTINGS"
	t.add_theme_font_override("font", font)
	t.add_theme_font_size_override("font_size", 20)
	stack.add_child(t)
	var m_btn := Button.new()
	m_btn.text = "Music Volume"
	m_btn.pressed.connect(func(): AudioManager.set_music_volume(AudioManager.music_volume + 0.1 if AudioManager.music_volume < 0.99 else 0.0))
	stack.add_child(m_btn)
	var s_btn := Button.new()
	s_btn.text = "SFX Volume"
	s_btn.pressed.connect(func(): AudioManager.set_sfx_volume(AudioManager.sfx_volume + 0.1 if AudioManager.sfx_volume < 0.99 else 0.0))
	stack.add_child(s_btn)
	var back := Button.new()
	back.text = "BACK"
	back.pressed.connect(func(): audio_panel.visible = false)
	stack.add_child(back)

func _on_play() -> void:
	play_requested.emit()
	GameState.reset()
	SceneDirector.request_transition(&"name_entry")

func _on_continue() -> void:
	if SaveSystem.load_game():
		SceneDirector.request_transition(&"underwater")

func _on_controls() -> void:
	if info_panel and info_title and info_body:
		info_title.text = "CONTROLS"
		info_body.text = (
			"[b]NAVIGATE[/b]  Arrow keys / WASD — steer the submarine\n"
			+ "[b]DIVE[/b]  Shift — descend, Space — ascend\n"
			+ "[b]FIRE[/b]  Left click / Ctrl — torpedoes\n"
			+ "[b]DEPTH CHARGE[/b]  D — drop depth charge\n"
			+ "[b]NUKE[/b]  N — nuke missile (if carried)\n"
			+ "[b]SONAR[/b]  Tab / Q — ping sonar for islands, monsters & treasure\n"
			+ "[b]INTERACT[/b]  E — docks, pubs, loot\n"
			+ "[b]PAUSE[/b]  Esc"
		)
		info_panel.visible = true

func _on_about() -> void:
	if info_panel and info_title and info_body:
		info_title.text = "ABOUT"
		info_body.text = (
			"A post-apocalyptic flooded world. Nuclear war melted the ice caps and "
			+ "drowned the continents. You are a submarine pirate captain. Hunt ships "
			+ "and rival subs for gold, then find islands with pubs to trade rum for "
			+ "gold and buy torpedoes, nuke missiles, and a parrot that helps you "
			+ "find more pubs.\n\n"
			+ "Beware trap islands — pirate coves where you must fight."
		)
		info_panel.visible = true

func _on_exit() -> void:
	exit_requested.emit()
	get_tree().quit()
