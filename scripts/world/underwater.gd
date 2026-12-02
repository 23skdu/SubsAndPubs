extends Node2D

const SubmarineScene: PackedScene = preload("res://scenes/actors/submarine.tscn")
const MonsterScene: PackedScene = preload("res://scenes/actors/monster.tscn")
const TreasureScene: PackedScene = preload("res://scenes/actors/treasure_chest.tscn")
const TorpedoScene: PackedScene = preload("res://scenes/actors/torpedo.tscn")
const DepthChargeScene: PackedScene = preload("res://scenes/actors/depth_charge.tscn")
const ExplosionScene: PackedScene = preload("res://scenes/effects/explosion.tscn")
const FONT_PATH: String = "res://assets/fonts/AtomicAge-Regular.ttf"

var font: FontFile = null
var submarine: CharacterBody2D = null
var hud_label: Label = null
var sonar_label: Label = null
var depth: int = 40
var candidate_islands: Array[Dictionary] = []
var detected_islands: Array = []
var sonar_status_text: String = "Press TAB or Q to ping sonar"
var pause_panel: Control = null
var death_panel: Control = null
var is_dead: bool = false
var nuke_cooldown_left: float = 0.0
var minimap_box: Control = null
var inventory_panel: Control = null

func _ready() -> void:
	font = load(FONT_PATH) as FontFile
	AudioManager.play_music("res://assets/audio/gameplay_ambient.wav", true)
	_build_3d_backdrop()
	_build_background()
	_build_light_shafts()
	_build_bubbles()
	_build_boundaries()
	_build_submarine()
	_generate_region_islands()
	_build_hud()
	_build_pause_menu()
	_build_death_panel()
	_build_inventory_panel()
	_spawn_encounter()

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
	cam.position = Vector3(0, 6, 10)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 0))
	world.add_child(cam)

	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	plane.subdivide_width = 48
	plane.subdivide_depth = 48
	water.mesh = plane
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/water.gdshader") as Shader
	water.material_override = mat
	world.add_child(water)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, 20, 0)
	world.add_child(light)

func _build_bubbles() -> void:
	var particles := CPUParticles2D.new()
	particles.amount = 40
	particles.lifetime = 4.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(640, 360)
	particles.direction = Vector2(0, -1)
	particles.spread = 20.0
	particles.initial_velocity_min = 20.0
	particles.initial_velocity_max = 60.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 5.0
	particles.color = Color(0.7, 0.9, 1.0, 0.4)
	add_child(particles)

func _build_light_shafts() -> void:
	for i in range(4):
		var shaft := ColorRect.new()
		shaft.color = Color(1.0, 0.95, 0.7, 0.08)
		shaft.size = Vector2(60, 720)
		shaft.position = Vector2(100 + i*280, 0)
		shaft.rotation_degrees = -15
		shaft.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shaft)
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.08, 0.18, 0.45)
	bg.size = Vector2(4000, 2000)
	bg.position = Vector2(-2000, -1000)
	add_child(bg)

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.08, 0.18, 0.45)
	bg.size = Vector2(4000, 2000)
	bg.position = Vector2(-2000, -1000)
	add_child(bg)

func _spawn_encounter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var count: int = MonsterSpawn.spawn_count(depth, rng)
	for i in range(count):
		var m: Node = MonsterScene.instantiate()
		m.monster_type = MonsterSpawn.pick_monster(depth, rng)
		var mstats: Dictionary = MonsterSpawn.stats_for(String(m.monster_type), depth)
		m.hp = int(mstats["hp"])
		m.damage = int(mstats["damage"])
		m.speed = float(mstats["speed"])
		m.position = Vector2(rng.randf_range(-400, 400), rng.randf_range(-200, 200))
		m.target = submarine
		m.defeated.connect(func():
			# captured-pirate / defeated monster drops
			var drop: Dictionary = LootTable.roll_defeated_pirate(rng)
			GameState.gold += int(drop["gold"])
			GameState.rum = min(GameState.max_rum, GameState.rum + int(drop["rum"]))
			GameState.torpedoes += int(drop["torpedoes"])
			_update_hud()
		)
		add_child(m)
	# wreck scavenging: sunken wrecks with scrap
	for i in range(2):
		var wreck: Node = TreasureScene.instantiate()
		wreck.loot_kind = "wreck"
		wreck.guarded = false
		wreck.position = Vector2(rng.randf_range(-600, 600), rng.randf_range(-300, 400))
		wreck.opened.connect(_on_chest_opened)
		add_child(wreck)
	var chest: Node = TreasureScene.instantiate()
	chest.position = Vector2(300, 200)
	chest.opened.connect(_on_chest_opened)
	chest.body_entered.connect(func(body: Node) -> void:
		if body == submarine and not chest.is_open:
			chest.open(rng)
	)
	add_child(chest)
	# boss-only treasure guard
	if chest.get("guarded"):
		var boss: Node = MonsterScene.instantiate()
		boss.monster_type = MonsterSpawn.boss_for_treasure(depth, rng)
		var stats: Dictionary = MonsterSpawn.stats_for(String(boss.monster_type), depth)
		boss.hp = int(stats["hp"])
		boss.damage = int(stats["damage"])
		boss.speed = float(stats["speed"])
		boss.position = chest.position + Vector2(80, -40)
		boss.target = submarine
		add_child(boss)

func _build_boundaries() -> void:
	var walls := StaticBody2D.new()
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(4000, 40)
	col.shape = shape
	col.position = Vector2(0, 980)
	walls.add_child(col)
	add_child(walls)

func _build_submarine() -> void:
	submarine = SubmarineScene.instantiate()
	# spawn at the depth the world map travelled to (depth 40 => y 0)
	var spawn_depth: int = clampi(GameState.current_depth, 10, 105)
	submarine.position = Vector2(0, (spawn_depth - 40) * 15)
	add_child(submarine)
	var cam := Camera2D.new()
	cam.enabled = true
	submarine.add_child(cam)

func _generate_region_islands() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	candidate_islands.clear()
	var distances: Array[int] = [75, 115, 155]
	var offsets: Array[Vector2] = [Vector2(260, -180), Vector2(-340, -140), Vector2(440, 120)]
	for i in range(distances.size()):
		var isl: Dictionary = IslandGenerator.generate(depth + i * 10, rng, GameState.has_parrot)
		isl["distance"] = distances[i]
		isl["position"] = offsets[i]
		candidate_islands.append(isl)

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	hud_label = Label.new()
	hud_label.position = Vector2(20, 20)
	hud_label.add_theme_font_override("font", font)
	hud_label.add_theme_font_size_override("font_size", 18)
	hud_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	canvas.add_child(hud_label)

	sonar_label = Label.new()
	sonar_label.position = Vector2(20, 48)
	sonar_label.add_theme_font_override("font", font)
	sonar_label.add_theme_font_size_override("font_size", 16)
	sonar_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.8))
	canvas.add_child(sonar_label)

	var action_bar := HBoxContainer.new()
	action_bar.position = Vector2(20, 660)
	action_bar.add_theme_constant_override("separation", 12)
	canvas.add_child(action_bar)

	var ping_btn := Button.new()
	ping_btn.text = "PING SONAR (TAB)"
	ping_btn.custom_minimum_size = Vector2(180, 38)
	ping_btn.add_theme_font_override("font", font)
	ping_btn.add_theme_font_size_override("font_size", 15)
	ping_btn.pressed.connect(_trigger_sonar)
	action_bar.add_child(ping_btn)

	var pub_btn := Button.new()
	pub_btn.text = "DOCK PUB (E)"
	pub_btn.custom_minimum_size = Vector2(150, 38)
	pub_btn.add_theme_font_override("font", font)
	pub_btn.add_theme_font_size_override("font_size", 15)
	pub_btn.pressed.connect(func(): _quick_travel(&"pub_island"))
	action_bar.add_child(pub_btn)

	var cove_btn := Button.new()
	cove_btn.text = "RAID COVE (R)"
	cove_btn.custom_minimum_size = Vector2(150, 38)
	cove_btn.add_theme_font_override("font", font)
	cove_btn.add_theme_font_size_override("font_size", 15)
	cove_btn.pressed.connect(func(): _quick_travel(&"trap_cove"))
	action_bar.add_child(cove_btn)

	var map_btn := Button.new()
	map_btn.text = "WORLD MAP (M)"
	map_btn.custom_minimum_size = Vector2(160, 38)
	map_btn.add_theme_font_override("font", font)
	map_btn.add_theme_font_size_override("font_size", 15)
	map_btn.pressed.connect(func(): SceneDirector.request_transition(&"world_map"))
	action_bar.add_child(map_btn)

	var jettison_btn := Button.new()
	jettison_btn.text = "JETTISON RUM"
	jettison_btn.accessibility_name = "Jettison rum from cargo"
	jettison_btn.custom_minimum_size = Vector2(150, 38)
	jettison_btn.add_theme_font_override("font", font)
	jettison_btn.add_theme_font_size_override("font_size", 15)
	jettison_btn.pressed.connect(func():
		if GameState.rum > 0:
			GameState.rum -= 1
			GameState.cargo_weight = max(0, GameState.cargo_weight - 2)
			_update_hud()
	)
	action_bar.add_child(jettison_btn)

	var haul_btn := Button.new()
	haul_btn.text = "HAUL LOOT (H)"
	haul_btn.accessibility_name = "Haul nearby treasure chest aboard"
	haul_btn.custom_minimum_size = Vector2(150, 38)
	haul_btn.add_theme_font_override("font", font)
	haul_btn.add_theme_font_size_override("font_size", 15)
	haul_btn.pressed.connect(_haul_nearest_chest)
	action_bar.add_child(haul_btn)

	if GameState.touch_controls:
		var touch_bar := HBoxContainer.new()
		touch_bar.position = Vector2(20, 610)
		touch_bar.add_theme_constant_override("separation", 8)
		canvas.add_child(touch_bar)
		var dirs: Array[Dictionary] = [
			{"label": "LEFT", "vec": Vector2.LEFT},
			{"label": "UP", "vec": Vector2.UP},
			{"label": "DOWN", "vec": Vector2.DOWN},
			{"label": "RIGHT", "vec": Vector2.RIGHT},
		]
		for d in dirs:
			var d_btn := Button.new()
			d_btn.text = String(d["label"])
			d_btn.accessibility_name = "Move " + String(d["label"]).to_lower()
			d_btn.custom_minimum_size = Vector2(76, 36)
			d_btn.add_theme_font_override("font", font)
			d_btn.add_theme_font_size_override("font_size", 14)
			var v: Vector2 = d["vec"]
			d_btn.button_down.connect(func():
				if submarine != null:
					submarine.set("touch_move_vec", v)
			)
			d_btn.button_up.connect(func():
				if submarine != null:
					submarine.set("touch_move_vec", Vector2.ZERO)
			)
			touch_bar.add_child(d_btn)
		var fire_btn := Button.new()
		fire_btn.text = "FIRE TORP"
		fire_btn.accessibility_name = "Fire torpedo salvo"
		fire_btn.custom_minimum_size = Vector2(120, 36)
		fire_btn.add_theme_font_override("font", font)
		fire_btn.add_theme_font_size_override("font_size", 14)
		fire_btn.pressed.connect(func():
			if submarine != null:
				_fire_torpedo_salvo(submarine.global_position + Vector2.RIGHT * 200.0)
		)
		touch_bar.add_child(fire_btn)
		var nuke_btn := Button.new()
		nuke_btn.text = "NUKE (N)"
		nuke_btn.accessibility_name = "Launch nuke missile"
		nuke_btn.custom_minimum_size = Vector2(110, 36)
		nuke_btn.add_theme_font_override("font", font)
		nuke_btn.add_theme_font_size_override("font_size", 14)
		nuke_btn.pressed.connect(_fire_nuke)
		touch_bar.add_child(nuke_btn)

	minimap_box = Control.new()
	minimap_box.position = Vector2(1080, 20)
	minimap_box.custom_minimum_size = Vector2(180, 180)
	var mm_bg := ColorRect.new()
	mm_bg.color = Color(0.05, 0.1, 0.15, 0.8)
	mm_bg.size = Vector2(180, 180)
	minimap_box.add_child(mm_bg)
	canvas.add_child(minimap_box)

	if GameState.high_contrast:
		hud_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.2))
		sonar_label.add_theme_color_override("font_color", Color(0.2, 1.0, 1.0))

	submarine.hull_changed.connect(func(_hp): _update_hud())
	submarine.fuel_changed.connect(func(_f): _update_hud())
	submarine.rum_changed.connect(func(_r): _update_hud())
	submarine.oxygen_changed.connect(func(_o): _update_hud())
	submarine.sonar_pinged.connect(_on_submarine_sonar_pinged)
	_update_hud()

func _build_inventory_panel() -> void:
	inventory_panel = Control.new()
	inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inventory_panel.visible = false
	inventory_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inventory_panel.add_child(bg)
	var lbl := Label.new()
	lbl.text = "INVENTORY (I to close)"
	lbl.position = Vector2(40, 40)
	lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", 24)
	inventory_panel.add_child(lbl)
	var info_lbl := Label.new()
	info_lbl.name = "Info"
	info_lbl.position = Vector2(40, 90)
	info_lbl.add_theme_font_override("font", font)
	info_lbl.add_theme_font_size_override("font_size", 18)
	inventory_panel.add_child(info_lbl)
	var canvas := CanvasLayer.new()
	canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	canvas.add_child(inventory_panel)
	add_child(canvas)

func _build_death_panel() -> void:
	death_panel = Control.new()
	death_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	death_panel.visible = false
	death_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.2, 0.0, 0.0, 0.7)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	death_panel.add_child(bg)
	var lbl := Label.new()
	lbl.name = "DeathText"
	lbl.text = "VESSEL LOST — Restarting from last pub..."
	lbl.position = Vector2(340, 320)
	lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.add_theme_color_override("font_color", Color(1, 0.8, 0.8))
	death_panel.add_child(lbl)
	var canvas := CanvasLayer.new()
	canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	canvas.add_child(death_panel)
	add_child(canvas)

func _build_pause_menu() -> void:
	pause_panel = Control.new()
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel.visible = false
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel.add_child(bg)
	var box := VBoxContainer.new()
	box.position = Vector2(540, 280)
	pause_panel.add_child(box)
	var t := Label.new()
	t.text = "PAUSED"
	t.add_theme_font_override("font", font)
	t.add_theme_font_size_override("font_size", 36)
	box.add_child(t)
	var resume := Button.new()
	resume.text = "RESUME"
	resume.process_mode = Node.PROCESS_MODE_ALWAYS
	resume.pressed.connect(func():
		pause_panel.visible = false
		get_tree().paused = false
	)
	box.add_child(resume)
	var quit := Button.new()
	quit.text = "QUIT TO MENU"
	quit.process_mode = Node.PROCESS_MODE_ALWAYS
	quit.pressed.connect(func():
		get_tree().paused = false
		SceneDirector.request_transition(&"main_menu")
	)
	box.add_child(quit)
	var canvas := CanvasLayer.new()
	canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	canvas.add_child(pause_panel)
	add_child(canvas)

func _handle_death() -> void:
	get_tree().create_timer(1.5).timeout.connect(func():
		if not is_instance_valid(self):
			return
		GameState.rum = GameState.max_rum
		GameState.cargo_weight = 0
		GameState.hull_hp = GameState.max_hull
		GameState.oxygen = GameState.max_oxygen
		get_tree().paused = false
		SceneDirector.request_transition(&"pub_island")
	)

func _update_hud() -> void:
	if submarine == null or hud_label == null:
		return
	var text: String = "HULL %d/%d  RUM %d  O2 %d  DEPTH %dm  GOLD %d  SCRAP %d  CARGO %d/%d  TORP %d  DC %d  NUKE %d%s" % [
		submarine.hull_hp, submarine.max_hull, submarine.rum, submarine.oxygen, depth,
		GameState.gold, GameState.scrap, GameState.cargo_weight, GameState.cargo_capacity,
		GameState.torpedoes, GameState.depth_charges, GameState.nuke_missiles,
		(" (CD %d)" % int(ceil(nuke_cooldown_left))) if nuke_cooldown_left > 0.0 else ""
	]
	hud_label.text = text
	if sonar_label != null:
		sonar_label.text = "SONAR: " + sonar_status_text

func _trigger_sonar() -> void:
	if submarine != null and submarine.has_method("ping_sonar"):
		submarine.ping_sonar()

func _on_submarine_sonar_pinged(origin: Vector2, scan_radius: float) -> void:
	var sonar_lvl: int = int(GameState.upgrades.get("sonar_range", 0))
	var eff_range: int = Sonar.scan_range(GameState.sonar_range, sonar_lvl)
	detected_islands = Sonar.detect_islands(candidate_islands, eff_range)
	# fog-of-war discovery feedback
	var new_names: Array[String] = []
	for isl in detected_islands:
		var nm: String = String(isl.get("name", ""))
		if not nm.is_empty() and not GameState.discovered_islands.has(nm):
			GameState.discovered_islands.append(nm)
			isl["discovered"] = true
			new_names.append(nm)
	# update minimap dots (fog of war: only discovered islands render; live ones are bright)
	if minimap_box:
		for c in minimap_box.get_children():
			if c is ColorRect and c.size != Vector2(180, 180):
				c.queue_free()
		var i: int = 0
		for isl in candidate_islands:
			var nm: String = String(isl.get("name", ""))
			if not GameState.discovered_islands.has(nm):
				continue
			var live: bool = detected_islands.has(isl)
			var dot := ColorRect.new()
			if bool(isl.get("is_pub", false)):
				dot.color = Color(0.2, 1.0, 0.6) if live else Color(0.1, 0.5, 0.3)
			else:
				dot.color = Color(1.0, 0.4, 0.4) if live else Color(0.5, 0.2, 0.2)
			dot.size = Vector2(6, 6)
			dot.position = Vector2(90 + (i % 3) * 20 - 20, 90 + int(i / 3) * 20 - 20)
			minimap_box.add_child(dot)
			i += 1
	var target_list: Array = []
	for child in get_children():
		if child.is_in_group("monsters") and child is Node2D:
			target_list.append({"kind": "monster", "type": child.get("monster_type"), "position": (child as Node2D).global_position})
		elif child is Area2D and child.has_signal("opened") and not bool(child.get("is_open")):
			target_list.append({"kind": "treasure", "type": "chest", "position": (child as Node2D).global_position})
	var contacts: Array[Dictionary] = Sonar.detect_contacts(origin, target_list, scan_radius)
	var monster_count: int = 0
	var chest_count: int = 0
	for c in contacts:
		if c.get("kind") == "monster":
			monster_count += 1
		elif c.get("kind") == "treasure":
			chest_count += 1
	var summary: String = "%dm range | %d hostiles, %d chests, %d islands" % [
		eff_range, monster_count, chest_count, detected_islands.size()
	]
	if not detected_islands.is_empty():
		var first_island: Dictionary = detected_islands[0]
		summary += " [%s" % String(first_island.get("name", "Unknown Island"))
		if GameState.has_parrot:
			summary += " — " + Parrot.hint_for(first_island, int(GameState.upgrades.get("parrot_tier", 0)))
		summary += "]"
	elif GameState.has_parrot:
		var pubs: Array = Parrot.find_pub_islands(candidate_islands)
		if not pubs.is_empty():
			summary += " | Parrot senses a pub at %dm" % int(pubs[0].get("distance", 0))
	if not new_names.is_empty():
		summary += " | NEW: %s" % ", ".join(new_names)
	sonar_status_text = summary
	_update_hud()

func _process(delta: float) -> void:
	if submarine == null:
		return
	depth = clampi(40 + int(submarine.global_position.y / 15.0), 10, 200)
	GameState.current_depth = depth
	if nuke_cooldown_left > 0.0:
		var seconds_before: int = int(ceil(nuke_cooldown_left))
		nuke_cooldown_left = maxf(0.0, nuke_cooldown_left - delta)
		if int(ceil(nuke_cooldown_left)) != seconds_before:
			if nuke_cooldown_left == 0.0 and sonar_status_text.begins_with("Nuke recharging"):
				sonar_status_text = "Press TAB or Q to ping sonar"
			_update_hud()
	if (submarine.hull_hp <= 0 or Survival.is_stranded(submarine.rum, submarine.oxygen)) and not is_dead:
		is_dead = true
		# death consequences: lose half your loose gold, restart at last pub
		var lost: int = int(GameState.gold / 2.0)
		GameState.gold -= lost
		var death_lbl: Node = death_panel.find_child("DeathText", true, false) if death_panel else null
		if death_lbl and death_lbl is Label:
			(death_lbl as Label).text = "%s lost %d gold — restarting from %s..." % [
				GameState.vessel_name if GameState.vessel_name != "" else "Your vessel",
				lost,
				GameState.last_pub if GameState.last_pub != "" else "the last pub"
			]
		if death_panel:
			death_panel.visible = true
		_handle_death()

func _haul_nearest_chest() -> void:
	if submarine == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for child in get_children():
		if child is Area2D and child.has_signal("opened") and not bool(child.get("is_open")):
			if (child as Node2D).global_position.distance_to(submarine.global_position) <= 450.0:
				child.open(rng)
				return

func _on_chest_opened(loot: Dictionary) -> void:
	GameState.gold += int(loot.get("gold", 0))
	var rum: int = int(loot.get("rum", 0))
	var ammo: int = int(loot.get("torpedoes", 0))
	GameState.scrap += int(loot.get("scrap", 0))
	var cosmetic: String = String(loot.get("cosmetic", ""))
	if not cosmetic.is_empty() and not GameState.cosmetics.has(cosmetic):
		GameState.cosmetics.append(cosmetic)
	var upgrade: String = String(loot.get("upgrade", ""))
	if not upgrade.is_empty():
		GameState.upgrades = Upgrades.apply_upgrade(GameState.upgrades, upgrade)
		if upgrade == "hull_armor":
			GameState.max_hull += 10
			GameState.hull_hp = GameState.max_hull
	# enforce cargo capacity
	var rum_weight: int = rum * 2
	var ammo_weight: int = ammo * 1
	if Cargo.can_add(GameState.cargo_weight, rum_weight + ammo_weight, GameState.cargo_capacity):
		GameState.rum += rum
		GameState.torpedoes += ammo
		GameState.cargo_weight = Cargo.add(GameState.cargo_weight, rum_weight + ammo_weight, GameState.cargo_capacity)
	_update_hud()

func _fire_torpedo_salvo(target_pos: Vector2) -> void:
	if submarine == null or GameState.torpedoes <= 0:
		return
	var multi_lvl: int = int(GameState.upgrades.get("multi_torpedo", 0))
	var salvo: int = min(GameState.torpedoes, Combat.salvo_count(multi_lvl))
	var base_dir: Vector2 = (target_pos - submarine.global_position).normalized()
	if base_dir.is_zero_approx():
		base_dir = Vector2.RIGHT
	for i in range(salvo):
		var spread_angle: float = deg_to_rad((i - (salvo - 1) * 0.5) * 8.0)
		var torpedo: Node = TorpedoScene.instantiate()
		torpedo.global_position = submarine.global_position
		torpedo.direction = base_dir.rotated(spread_angle)
		torpedo.damage = Combat.torpedo_damage(20, multi_lvl)
		torpedo.homing = true
		add_child(torpedo)
	GameState.torpedoes -= salvo
	AudioManager.play_sfx("res://assets/audio/sfx_torpedo.wav")
	_update_hud()

func _quick_travel(dest: StringName) -> void:
	if submarine == null:
		return
	# travelling costs rum: surfacing to a pub/cove from the current depth
	var engine: int = int(GameState.upgrades.get("engine_speed", 0))
	var cost: int = Navigation.travel_cost(depth, 0, engine)
	var paid: int = min(cost, GameState.rum)
	if paid <= 0:
		# no rum at all: stranded (death/respawn handles the rest)
		sonar_status_text = "Stranded — need rum to travel (need %d)." % cost
		_update_hud()
		return
	GameState.rum -= paid
	SaveSystem.save_game()
	SceneDirector.request_transition(dest)

func _fire_nuke() -> void:
	if submarine == null or GameState.nuke_missiles <= 0:
		return
	if nuke_cooldown_left > 0.0:
		sonar_status_text = "Nuke recharging (%ds)." % int(ceil(nuke_cooldown_left))
		_update_hud()
		return
	GameState.nuke_missiles -= 1
	nuke_cooldown_left = Combat.nuke_cooldown_seconds()
	if sonar_status_text.begins_with("Nuke recharging"):
		sonar_status_text = "Press TAB or Q to ping sonar"
	var dmg: int = Combat.nuke_damage()
	var blast_radius: float = float(Combat.nuke_radius())
	for child in get_children():
		if child.is_in_group("monsters") and child.has_method("take_damage"):
			if child is Node2D and (child as Node2D).global_position.distance_to(submarine.global_position) <= blast_radius:
				child.take_damage(dmg)
	var ex: Node = ExplosionScene.instantiate()
	ex.global_position = submarine.global_position
	if ex is Node2D:
		(ex as Node2D).scale = Vector2.ONE * (blast_radius / 100.0)
	add_child(ex)
	AudioManager.play_sfx("res://assets/audio/sfx_explosion.wav")
	_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_fire_torpedo_salvo(get_global_mouse_position())
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_TAB or event.keycode == KEY_Q:
			_trigger_sonar()
			return
		if event.keycode == KEY_D:
			if GameState.depth_charges > 0 and submarine != null:
				GameState.depth_charges -= 1
				var dc: Node = DepthChargeScene.instantiate()
				dc.global_position = submarine.global_position
				add_child(dc)
				_update_hud()
			return
		if event.keycode == KEY_N:
			_fire_nuke()
			return
		if event.keycode == KEY_H:
			_haul_nearest_chest()
			return
		if event.keycode == KEY_X:
			if GameState.depth_charges > 0:
				GameState.depth_charges -= 1
				var decoy := Node2D.new()
				decoy.add_to_group("decoys")
				decoy.position = submarine.global_position
				add_child(decoy)
				var timer := get_tree().create_timer(5.0)
				timer.timeout.connect(func():
					if is_instance_valid(decoy):
						decoy.queue_free()
				)
				_update_hud()
			return
		if event.keycode == KEY_E:
			_quick_travel(&"pub_island")
			return
		if event.keycode == KEY_R:
			_quick_travel(&"trap_cove")
			return
		if event.keycode == KEY_M:
			SceneDirector.request_transition(&"world_map")
			return
		if event.keycode == KEY_I:
			if inventory_panel:
				inventory_panel.visible = not inventory_panel.visible
				if inventory_panel.visible:
					var info_lbl: Node = inventory_panel.find_child("Info", true, false)
					if info_lbl and info_lbl is Label:
						(info_lbl as Label).text = "Gold: %d  Rum: %d  Cargo: %d/%d  Torp: %d  DC: %d  Nuke: %d" % [
							GameState.gold, GameState.rum, GameState.cargo_weight, GameState.cargo_capacity,
							GameState.torpedoes, GameState.depth_charges, GameState.nuke_missiles
						]
			return
		if event.keycode == KEY_ESCAPE:
			if pause_panel:
				pause_panel.visible = not pause_panel.visible
				get_tree().paused = pause_panel.visible
