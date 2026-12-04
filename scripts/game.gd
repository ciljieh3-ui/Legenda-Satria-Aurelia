extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const STORY = preload("res://scripts/story_data.gd")
const SAVE_SCRIPT = preload("res://scripts/save_manager.gd")
const PROGRESSION_SCRIPT = preload("res://scripts/progression.gd")
const BACKDROP_SCRIPT = preload("res://scripts/parallax_backdrop.gd")
const WORLD_WIDTH := 2280.0
const GROUND_Y := 230.0

var player: ArvenPlayer
var enemies: Array[SlimeEnemy] = []
var region_boss: SlimeEnemy
var boss_defeated := false
var camera: Camera2D
var save_manager: Node
var progression: CharacterProgression
var progress_hud: Label
var objective_hud: Label
var xp_bar: ProgressBar
var status_button: Button
var progression_panel: PanelContainer
var progression_level_label: Label
var progression_points_label: Label
var vitality_button: Button
var agility_button: Button
var boss_hud: Label
var ui: CanvasLayer
var hud: Label
var health_hud: Label
var dialogue: PanelContainer
var speaker: Label
var line_text: Label
var dash_control: Button
var dialogue_action: Button
var menu: PanelContainer
var results: PanelContainer
var game_state := "menu"
var dialogue_lines: Array = []
var dialogue_index := 0
var coins := 0
var fragments_collected := 0
var checkpoint := 90.0
var items: Array[Dictionary] = []
var slash_time := 0.0
var level_notice := ""
var level_notice_time := 0.0

func _ready() -> void:
	save_manager = Node.new()
	save_manager.set_script(SAVE_SCRIPT)
	add_child(save_manager)
	progression = PROGRESSION_SCRIPT.new()
	progression.load_from(save_manager.data.get("progression", {}))
	progression.leveled_up.connect(_on_level_up)
	_build_world()
	player.max_health = progression.get_max_health()
	player.run_speed = progression.get_run_speed()
	player.attack_damage = 18 + (progression.level - 1)
	player.health = player.max_health
	_build_interface()
	_show_menu()
	queue_redraw()

func _build_world() -> void:
	var background_layer := CanvasLayer.new()
	background_layer.layer = -1
	add_child(background_layer)
	var sky := TextureRect.new()
	sky.texture = load("res://assets/aurelia_sky.svg")
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	background_layer.add_child(sky)

	_add_static_box(Vector2(WORLD_WIDTH * 0.5, GROUND_Y + 20.0), Vector2(WORLD_WIDTH, 40.0))
	for platform in [[380.0, 190.0, 130.0], [620.0, 158.0, 110.0], [950.0, 184.0, 170.0], [1240.0, 150.0, 120.0], [1570.0, 182.0, 180.0], [1860.0, 150.0, 140.0]]:
		_add_static_box(Vector2(platform[0], platform[1]), Vector2(platform[2], 14.0))

	items = [
		{"x": 270.0, "y": 202.0, "taken": false}, {"x": 405.0, "y": 158.0, "taken": false},
		{"x": 660.0, "y": 125.0, "taken": false}, {"x": 905.0, "y": 202.0, "taken": false},
		{"x": 1100.0, "y": 202.0, "taken": false}, {"x": 1280.0, "y": 118.0, "taken": false},
		{"x": 1650.0, "y": 202.0, "taken": false}, {"x": 1900.0, "y": 118.0, "taken": false}
	]

	player = PLAYER_SCRIPT.new()
	player.position = Vector2(90, 170)
	var hero_sprite := Sprite2D.new()
	hero_sprite.texture = load("res://assets/arven_idle.svg")
	hero_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero_sprite.position.y = -7.0
	player.add_child(hero_sprite)
	var hero_hitbox := CollisionShape2D.new()
	var hero_shape := CapsuleShape2D.new()
	hero_shape.radius = 8.0
	hero_shape.height = 34.0
	hero_hitbox.shape = hero_shape
	hero_hitbox.position.y = 7.0
	player.add_child(hero_hitbox)
	add_child(player)
	player.attacked.connect(_on_player_attacked)
	player.health_changed.connect(_on_health_changed)

	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_right = int(WORLD_WIDTH)
	camera.limit_top = 0
	camera.limit_bottom = 270
	player.add_child(camera)
	camera.make_current()

	var parallax_backdrop := Node2D.new()
	parallax_backdrop.set_script(BACKDROP_SCRIPT)
	parallax_backdrop.z_index = -2
	parallax_backdrop.set("follow_camera", camera)
	add_child(parallax_backdrop)

	for index in range(7):
		_spawn_enemy(520.0 + index * 225.0, index % 2 == 0)
	_spawn_enemy(2050.0, false, true)

func _add_static_box(at: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = at
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _spawn_enemy(x: float, is_slime: bool, is_boss: bool = false) -> void:
	var enemy: SlimeEnemy = ENEMY_SCRIPT.new()
	enemy.position = Vector2(x, GROUND_Y - (34.0 if is_boss else 24.0))
	enemy.target = player
	enemy.set_physics_process(false)
	if is_boss:
		enemy.is_boss = true
		enemy.health = 140
		enemy.speed = 42.0
		region_boss = enemy
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/gorgul.svg") if is_boss else load("res://assets/slime.svg" if is_slime else "res://assets/goblin.svg")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	enemy.add_child(sprite)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(42, 48) if is_boss else (Vector2(24, 25) if is_slime else Vector2(23, 38))
	collision.shape = shape
	enemy.add_child(collision)
	enemy.defeated.connect(func(): _enemy_defeated(enemy))
	add_child(enemy)
	enemies.append(enemy)

func _build_interface() -> void:
	ui = CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(root)
	hud = _label(root, Vector2(12, 8), 11, Color("#f2e5c4"))
	health_hud = _label(root, Vector2(12, 23), 10, Color("#eaa19a"))
	progress_hud = _label(root, Vector2(12, 37), 9, Color("#d8c28d"))
	xp_bar = ProgressBar.new()
	xp_bar.position = Vector2(12, 51)
	xp_bar.size = Vector2(132, 5)
	xp_bar.min_value = 0
	xp_bar.max_value = progression.experience_to_next()
	xp_bar.value = progression.experience
	xp_bar.show_percentage = false
	var xp_background := StyleBoxFlat.new()
	xp_background.bg_color = Color("#29394a")
	xp_background.set_corner_radius_all(2)
	var xp_fill := StyleBoxFlat.new()
	xp_fill.bg_color = Color("#d8b86a")
	xp_fill.set_corner_radius_all(2)
	xp_bar.add_theme_stylebox_override("background", xp_background)
	xp_bar.add_theme_stylebox_override("fill", xp_fill)
	root.add_child(xp_bar)
	objective_hud = _label(root, Vector2(12, 62), 8, Color("#c9c0a9"))
	boss_hud = _label(root, Vector2(165, 8), 9, Color("#e8c978"))
	boss_hud.size = Vector2(150, 16)
	boss_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_hud.text = "GORGUL  ·  PENJAGA GERBANG"
	boss_hud.visible = false
	_make_controls(root)
	_make_dialogue(root)
	_make_menu(root)
	_make_results(root)
	_make_progression_panel(root)
	_refresh_hud()

func _label(parent: Control, at: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _button(parent: Control, text_value: String, at: Vector2, dimensions: Vector2, font_size: int) -> Button:
	var button := Button.new()
	button.text = text_value
	button.position = at
	button.size = dimensions
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#f0e4c9"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.055, 0.09, 0.14, 0.88)
	normal.border_color = Color("#9b8152")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.13, 0.18, 0.23, 0.96)
	hover.border_color = Color("#e4c47c")
	button.add_theme_stylebox_override("hover", hover)
	parent.add_child(button)
	return button

func _panel_style() -> StyleBoxFlat:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#101c30")
	panel_style.border_color = Color("#9b8152")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 10.0
	panel_style.content_margin_right = 10.0
	panel_style.content_margin_top = 8.0
	panel_style.content_margin_bottom = 8.0
	return panel_style

func _style_action_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#26364a")
	normal.border_color = Color("#b18a57")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#344b61")
	hover.border_color = Color("#e0bd78")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#17283d")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#f2e5c4"))
	button.add_theme_color_override("font_hover_color", Color("#fff0c4"))
	button.add_theme_color_override("font_pressed_color", Color("#d8b86a"))

func _make_controls(root: Control) -> void:
	status_button = _button(root, "STATUS", Vector2(374, 8), Vector2(60, 25), 8)
	status_button.pressed.connect(_open_progression)
	_button(root, "Ⅱ", Vector2(440, 8), Vector2(30, 25), 12).pressed.connect(_pause)
	var left := _button(root, "◀", Vector2(16, 204), Vector2(38, 38), 17)
	left.button_down.connect(func(): player.touch_left = true)
	left.button_up.connect(func(): player.touch_left = false)
	var right := _button(root, "▶", Vector2(59, 204), Vector2(38, 38), 17)
	right.button_down.connect(func(): player.touch_right = true)
	right.button_up.connect(func(): player.touch_right = false)
	_button(root, "↑", Vector2(365, 202), Vector2(42, 42), 18).button_down.connect(func(): player.touch_jump = true)
	_button(root, "✧", Vector2(414, 192), Vector2(54, 54), 18).button_down.connect(func(): player.touch_attack = true)
	dash_control = _button(root, "✦", Vector2(326, 218), Vector2(32, 32), 14)
	dash_control.button_down.connect(func(): player.touch_dash = true)
	dash_control.visible = false

func _make_dialogue(root: Control) -> void:
	dialogue = PanelContainer.new()
	dialogue.position = Vector2(62, 151)
	dialogue.size = Vector2(356, 104)
	dialogue.visible = false
	root.add_child(dialogue)
	dialogue.add_theme_stylebox_override("panel", _panel_style())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	dialogue.add_child(box)
	speaker = _label(box, Vector2.ZERO, 12, Color("#e8c978"))
	line_text = _label(box, Vector2.ZERO, 11, Color("#f2eadb"))
	line_text.custom_minimum_size = Vector2(330, 54)
	line_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_action = Button.new()
	dialogue_action.text = "LANJUT  ›"
	dialogue_action.custom_minimum_size = Vector2(90, 23)
	dialogue_action.size_flags_horizontal = Control.SIZE_SHRINK_END
	dialogue_action.pressed.connect(_advance_dialogue)
	_style_action_button(dialogue_action)
	box.add_child(dialogue_action)

func _make_menu(root: Control) -> void:
	menu = PanelContainer.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu.position = Vector2(-140, -82)
	menu.size = Vector2(280, 164)
	root.add_child(menu)
	menu.add_theme_stylebox_override("panel", _panel_style())
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	menu.add_child(box)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/aurelia_logo.svg")
	logo.custom_minimum_size = Vector2(260, 60)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(logo)
	var tagline := _label(box, Vector2.ZERO, 9, Color("#c9c0a9"))
	tagline.text = "Fajar tidak diwariskan. Ia dibangun."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var start := Button.new()
	start.text = "MULAI PETUALANGAN"
	start.custom_minimum_size = Vector2(190, 32)
	start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_action_button(start)
	start.pressed.connect(_begin_story)
	box.add_child(start)
	var subtitle := _label(box, Vector2.ZERO, 8, Color("#b5a27c"))
	subtitle.text = "BAB I  ·  GERBANG KOTA AURELIA"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _make_results(root: Control) -> void:
	results = PanelContainer.new()
	results.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	results.position = Vector2(-145, -70)
	results.size = Vector2(290, 140)
	results.visible = false
	root.add_child(results)
	results.add_theme_stylebox_override("panel", _panel_style())
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	results.add_child(box)
	var title := _label(box, Vector2.ZERO, 17, Color("#e8c978"))
	title.text = "EPISODE SELESAI"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var summary := _label(box, Vector2.ZERO, 10, Color("#f2eadb"))
	summary.name = "Summary"
	summary.text = "Jalan ke timur telah terbuka."
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var back := Button.new()
	back.text = "KEMBALI KE MENU"
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_action_button(back)
	back.pressed.connect(_show_menu)
	box.add_child(back)

func _make_progression_panel(root: Control) -> void:
	progression_panel = PanelContainer.new()
	progression_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	progression_panel.position = Vector2(-132, -91)
	progression_panel.size = Vector2(264, 182)
	progression_panel.visible = false
	root.add_child(progression_panel)
	progression_panel.add_theme_stylebox_override("panel", _panel_style())
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	progression_panel.add_child(box)
	var heading := _label(box, Vector2.ZERO, 13, Color("#e8c978"))
	heading.text = "PERKEMBANGAN ARVEN"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progression_level_label = _label(box, Vector2.ZERO, 10, Color("#f2eadb"))
	progression_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progression_points_label = _label(box, Vector2.ZERO, 10, Color("#d8c28d"))
	progression_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vitality_button = Button.new()
	vitality_button.custom_minimum_size = Vector2(220, 27)
	_style_action_button(vitality_button)
	vitality_button.pressed.connect(func(): _spend_progression_point("vitality"))
	box.add_child(vitality_button)
	agility_button = Button.new()
	agility_button.custom_minimum_size = Vector2(220, 27)
	_style_action_button(agility_button)
	agility_button.pressed.connect(func(): _spend_progression_point("agility"))
	box.add_child(agility_button)
	var close := Button.new()
	close.text = "KEMBALI KE PERMAINAN"
	close.custom_minimum_size = Vector2(220, 25)
	_style_action_button(close)
	close.pressed.connect(_close_progression)
	box.add_child(close)
	_refresh_progression_panel()

func _refresh_progression_panel() -> void:
	if not is_instance_valid(progression_panel) or progression == null:
		return
	progression_level_label.text = "LEVEL %d  ·  XP %d / %d" % [progression.level, progression.experience, progression.experience_to_next()]
	progression_points_label.text = "POIN KETERAMPILAN: %d" % progression.skill_points
	vitality_button.text = "VITALITAS  ·  +15 HP  (%d/%d)" % [progression.vitality_rank, progression.MAX_RANK]
	agility_button.text = "KELINCAHAN  ·  +3 GERAK  (%d/%d)" % [progression.agility_rank, progression.MAX_RANK]
	vitality_button.disabled = progression.skill_points <= 0 or progression.vitality_rank >= progression.MAX_RANK
	agility_button.disabled = progression.skill_points <= 0 or progression.agility_rank >= progression.MAX_RANK

func _open_progression() -> void:
	if game_state != "playing":
		return
	game_state = "progression"
	player.set_physics_process(false)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(false)
	progression_panel.visible = true
	_set_gameplay_controls(false)
	_refresh_progression_panel()

func _close_progression() -> void:
	if game_state != "progression":
		return
	progression_panel.visible = false
	_finish_play()

func _spend_progression_point(attribute: String) -> void:
	if not progression.spend_skill_point(attribute):
		return
	player.max_health = progression.get_max_health()
	player.run_speed = progression.get_run_speed()
	if attribute == "vitality":
		player.health = mini(player.max_health, player.health + 15)
		player.health_changed.emit(player.health)
	_save_progression()
	_refresh_hud()

func _show_menu() -> void:
	game_state = "menu"
	if is_instance_valid(progression_panel):
		progression_panel.visible = false
	menu.visible = true
	results.visible = false
	dialogue.visible = false
	boss_hud.visible = false
	player.set_physics_process(false)
	_set_gameplay_controls(false)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(false)

func _begin_story() -> void:
	menu.visible = false
	results.visible = false
	player.position = Vector2(90, 170)
	player.max_health = 100 + ((progression.level - 1) * 5)
	player.attack_damage = 18 + (progression.level - 1)
	player.health = player.max_health
	coins = 0
	fragments_collected = 0
	checkpoint = 90.0
	for item in items:
		item["taken"] = false
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	region_boss = null
	boss_defeated = false
	for index in range(7):
		_spawn_enemy(520.0 + index * 225.0, index % 2 == 0)
	_spawn_enemy(2050.0, false, true)
	game_state = "dialogue"
	dialogue_lines = STORY.INTRO.duplicate(true)
	dialogue_index = 0
	_show_dialogue_line()

func _show_dialogue_line() -> void:
	if dialogue_index >= dialogue_lines.size():
		_finish_dialogue()
		return
	var entry: Array = dialogue_lines[dialogue_index]
	speaker.text = str(entry[0]).to_upper()
	line_text.text = str(entry[1])
	dialogue.visible = true

func _advance_dialogue() -> void:
	if game_state == "defeat":
		player.health = player.max_health
		player.position = Vector2(checkpoint, 170)
		player.health_changed.emit(player.health)
		dialogue.visible = false
		_finish_play()
		return
	if game_state == "paused":
		dialogue.visible = false
		_finish_play()
		return
	dialogue_index += 1
	_show_dialogue_line()

func _finish_dialogue() -> void:
	dialogue.visible = false
	_finish_play()

func _finish_play() -> void:
	game_state = "playing"
	player.set_physics_process(true)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(true)
	_set_gameplay_controls(true)

func _set_gameplay_controls(visible_value: bool) -> void:
	for child in ui.get_child(0).get_children():
		if child is Button:
			child.visible = visible_value
	dash_control.visible = visible_value and player.dash_unlocked

func _pause() -> void:
	if game_state == "playing":
		game_state = "paused"
		player.set_physics_process(false)
		for enemy in enemies:
			if is_instance_valid(enemy):
				enemy.set_physics_process(false)
		speaker.text = "JEDA"
		line_text.text = "Petualangan dihentikan sementara."
		dialogue_action.text = "LANJUTKAN"
		dialogue.visible = true

func _on_player_attacked() -> void:
	slash_time = 0.14
	var strike_x := player.global_position.x + player.facing * 39.0
	for enemy in enemies:
		if is_instance_valid(enemy) and absf(enemy.global_position.x - strike_x) < 42.0 and absf(enemy.global_position.y - player.global_position.y) < 48.0:
			enemy.receive_hit(player.attack_damage)

func _enemy_defeated(defeated_enemy: SlimeEnemy) -> void:
	coins += 24 if defeated_enemy.is_boss else 4
	if defeated_enemy.is_boss:
		boss_defeated = true
	progression.grant_experience(60 if defeated_enemy.is_boss else 12)
	_save_progression()
	_refresh_hud()

func _on_level_up(new_level: int) -> void:
	player.max_health = progression.get_max_health()
	player.run_speed = progression.get_run_speed()
	player.attack_damage += 1
	player.health = mini(player.max_health, player.health + 10)
	player.health_changed.emit(player.health)
	level_notice = "LEVEL %d  ·  +1 POIN KETERAMPILAN" % new_level
	level_notice_time = 2.8
	_refresh_hud()

func _save_progression() -> void:
	if is_instance_valid(save_manager) and progression != null:
		save_manager.data["progression"] = progression.to_dict()
		save_manager.write_save()

func _on_health_changed(_value: int) -> void:
	_refresh_hud()
	if player.health <= 0:
		game_state = "defeat"
		player.set_physics_process(false)
		for enemy in enemies:
			if is_instance_valid(enemy):
				enemy.set_physics_process(false)
		speaker.text = "TERKALAHKAN"
		line_text.text = "Arven terjatuh. Coba lagi dari pos pemeriksaan terakhir."
		dialogue_action.text = "ULANGI"
		dialogue.visible = true

func _refresh_hud() -> void:
	if not is_instance_valid(player):
		return
	hud.text = "ARVEN  ·  BAB I / EP 01     ◈ %d" % coins
	health_hud.text = "HP  %d / %d" % [player.health, player.max_health]
	objective_hud.text = "FRAGMEN SEGEL  %d / 8" % fragments_collected
	if level_notice_time > 0.0:
		progress_hud.text = level_notice
	else:
		progress_hud.text = "LEVEL %d  ·  XP %d / %d  ·  POIN %d" % [progression.level, progression.experience, progression.experience_to_next(), progression.skill_points]
	if is_instance_valid(xp_bar):
		xp_bar.max_value = progression.experience_to_next()
		xp_bar.value = progression.experience
	_refresh_progression_panel()

func _physics_process(_delta: float) -> void:
	slash_time = maxf(0.0, slash_time - _delta)
	if level_notice_time > 0.0:
		level_notice_time = maxf(0.0, level_notice_time - _delta)
		if level_notice_time == 0.0:
			_refresh_hud()
	boss_hud.visible = game_state == "playing" and is_instance_valid(region_boss) and player.global_position.distance_to(region_boss.global_position) < 480.0
	if game_state != "playing":
		return
	for item in items:
		if not item["taken"] and player.global_position.distance_to(Vector2(item["x"], item["y"])) < 24.0:
			item["taken"] = true
			coins += 1
			fragments_collected += 1
			progression.grant_experience(10)
			_save_progression()
			_refresh_hud()
	if player.global_position.x > checkpoint + 500.0:
		checkpoint = 820.0 if checkpoint < 500.0 else 1450.0
	if player.global_position.x > 2230.0:
		if boss_defeated:
			_complete_episode()
		else:
			player.global_position.x = 2218.0
			dialogue_lines = [["GERBANG AURELIA", "Penjaga Gorgul masih menguasai gerbang. Kalahkan dia sebelum meninggalkan kota."]]
			dialogue_index = 0
			game_state = "dialogue"
			_show_dialogue_line()
	queue_redraw()

func _complete_episode() -> void:
	game_state = "clear"
	player.set_physics_process(false)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(false)
	save_manager.data["coins"] = coins
	save_manager.clear_episode(1, 1)
	results.get_node("VBoxContainer/Summary").text = "Arven melewati gerbang luar. Koin: %d · Fragmen: %d/8.\nJalan menuju Hutan Goblin terbuka." % [coins, fragments_collected]
	results.visible = true
	_set_gameplay_controls(false)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_pause()

func _draw() -> void:
	_draw_city()
	_draw_ground()
	_draw_gate()
	_draw_citizens()
	_draw_collectibles()
	_draw_boss_health()
	if slash_time > 0.0 and is_instance_valid(player):
		var origin := player.global_position + Vector2(player.facing * 23.0, -6.0)
		draw_arc(origin, 29.0, -0.85 if player.facing > 0 else 2.1, 0.85 if player.facing > 0 else 4.2, 18, Color("#86dcff"), 3.0, true)

func _draw_boss_health() -> void:
	if not is_instance_valid(region_boss) or region_boss.health <= 0:
		return
	var bar_position := region_boss.global_position + Vector2(-30.0, -48.0)
	draw_rect(Rect2(bar_position, Vector2(60.0, 6.0)), Color("#18212b"))
	draw_rect(Rect2(bar_position + Vector2(1.0, 1.0), Vector2(58.0, 4.0)), Color("#593b43"))
	var fill_width := 56.0 * clampf(float(region_boss.health) / 140.0, 0.0, 1.0)
	draw_rect(Rect2(bar_position + Vector2(2.0, 2.0), Vector2(fill_width, 2.0)), Color("#d66e63"))

func _draw_city() -> void:
	# The skyline is arranged as distinct landmarks, not a repeated building loop.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 188), Vector2(140, 164), Vector2(260, 181), Vector2(420, 150),
		Vector2(560, 178), Vector2(720, 145), Vector2(870, 178), Vector2(1040, 136),
		Vector2(1200, 172), Vector2(1390, 145), Vector2(1540, 178), Vector2(1730, 150),
		Vector2(1900, 180), Vector2(2100, 148), Vector2(2280, 174), Vector2(2280, 230),
		Vector2(0, 230)
	]), Color("#1b3545"))
	_draw_roofed_building(82.0, 104.0, 137.0, Color("#6d5b4c"), Color("#563d40"))
	_draw_banner(466.0, 125.0, 25.0, Color("#8b4d4b"))
	_draw_watchtower(278.0, 105.0, 52.0, Color("#526170"), Color("#69484a"))
	_draw_roofed_building(418.0, 118.0, 151.0, Color("#806a54"), Color("#49383e"))
	_draw_watchtower(644.0, 91.0, 62.0, Color("#5b6870"), Color("#594044"))
	_draw_roofed_building(790.0, 126.0, 143.0, Color("#77624e"), Color("#634447"))
	_draw_keep(1040.0)
	_draw_banner(1164.0, 43.0, 34.0, Color("#8b4d4b"))
	_draw_roofed_building(1374.0, 112.0, 148.0, Color("#76634f"), Color("#4d3b43"))
	_draw_watchtower(1586.0, 112.0, 58.0, Color("#52616b"), Color("#6a4746"))
	_draw_roofed_building(1742.0, 124.0, 145.0, Color("#806c56"), Color("#563c40"))
	_draw_banner(1804.0, 98.0, 24.0, Color("#4c647c"))
	_draw_watchtower(1978.0, 98.0, 64.0, Color("#5a6871"), Color("#604246"))
	for x in [246.0, 588.0, 1352.0, 1810.0]:
		_draw_tree(x)
	_draw_market_stall(535.0, Color("#8b4d4b"), Color("#d1a76a"))
	_draw_market_stall(1450.0, Color("#3e596b"), Color("#c9b47b"))

func _draw_roofed_building(x: float, width: float, top: float, wall: Color, roof: Color) -> void:
	draw_rect(Rect2(x, top + 19.0, width, 211.0 - top), Color("#182c3b"))
	draw_rect(Rect2(x + 5.0, top + 24.0, width - 10.0, 206.0 - top), wall)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 9.0, top + 22.0), Vector2(x + width * 0.5, top - 15.0),
		Vector2(x + width + 9.0, top + 22.0)
	]), roof)
	draw_line(Vector2(x - 5.0, top + 22.0), Vector2(x + width * 0.5, top - 11.0), Color("#b18a61"), 2.0)
	draw_line(Vector2(x + 7.0, top + 24.0), Vector2(x + width - 7.0, top + 24.0), Color("#c0a078"), 2.0)
	_draw_window(x + 13.0, top + 42.0, 12.0, 18.0)
	_draw_window(x + width - 28.0, top + 42.0, 12.0, 18.0)
	_draw_masonry_seams(x + 7.0, top + 69.0, width - 14.0, 205.0, Color("#493d38", 0.48))
	draw_rect(Rect2(x + 7.0, top + 29.0, 4.0, 176.0), Color("#b18b62", 0.55))
	draw_rect(Rect2(x + width - 11.0, top + 29.0, 4.0, 176.0), Color("#3d3c40", 0.48))
	draw_rect(Rect2(x + width * 0.5 - 9.0, 190.0, 18.0, 40.0), Color("#302d35"))
	draw_rect(Rect2(x + width * 0.5 - 2.0, 195.0, 4.0, 5.0), Color("#d9b978"))

func _draw_watchtower(x: float, top: float, width: float, wall: Color, roof: Color) -> void:
	draw_rect(Rect2(x + 5.0, top + 17.0, width - 10.0, 213.0 - top), Color("#1a2d3a"))
	draw_rect(Rect2(x + 9.0, top + 23.0, width - 18.0, 207.0 - top), wall)
	draw_rect(Rect2(x, top + 13.0, width, 8.0), Color("#b39a70"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 7.0, top + 14.0), Vector2(x + width * 0.5, top - 26.0),
		Vector2(x + width + 7.0, top + 14.0)
	]), roof)
	_draw_window(x + width * 0.5 - 5.0, top + 39.0, 10.0, 23.0)
	_draw_masonry_seams(x + 10.0, top + 70.0, width - 20.0, 205.0, Color("#35424b", 0.58))
	for battlement in range(1, 4):
		draw_rect(Rect2(x + battlement * (width - 10.0) / 4.0, top + 7.0, 5.0, 7.0), Color("#c3a36c"))
	draw_rect(Rect2(x + 14.0, 190.0, width - 28.0, 40.0), Color("#293b49"))

func _draw_keep(x: float) -> void:
	draw_rect(Rect2(x + 20.0, 105.0, 210.0, 125.0), Color("#1a2e3d"))
	draw_rect(Rect2(x + 29.0, 113.0, 192.0, 117.0), Color("#75624f"))
	draw_rect(Rect2(x + 48.0, 126.0, 154.0, 104.0), Color("#8a7159"))
	draw_rect(Rect2(x + 82.0, 91.0, 86.0, 139.0), Color("#9b805e"))
	draw_rect(Rect2(x + 89.0, 98.0, 72.0, 132.0), Color("#77634f"))
	_draw_masonry_seams(x + 31.0, 142.0, 188.0, 225.0, Color("#3d4142", 0.48))
	_draw_masonry_seams(x + 91.0, 111.0, 68.0, 224.0, Color("#3d4142", 0.48))
	for tower_x in [x, x + 188.0]:
		draw_rect(Rect2(tower_x, 88.0, 42.0, 142.0), Color("#8a755b"))
		draw_rect(Rect2(tower_x - 5.0, 81.0, 52.0, 9.0), Color("#c1a06b"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(tower_x - 4.0, 82.0), Vector2(tower_x + 21.0, 48.0),
			Vector2(tower_x + 46.0, 82.0)
		]), Color("#563d43"))
		_draw_window(tower_x + 16.0, 111.0, 10.0, 19.0)
		for notch in range(3):
			draw_rect(Rect2(tower_x + 5.0 + notch * 14.0, 84.0, 7.0, 6.0), Color("#c1a06b"))
	draw_rect(Rect2(x + 108.0, 164.0, 32.0, 66.0), Color("#2b3039"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + 105.0, 166.0), Vector2(x + 124.0, 143.0), Vector2(x + 143.0, 166.0)
	]), Color("#4a3b40"))
	draw_rect(Rect2(x + 116.0, 177.0, 16.0, 4.0), Color("#c9a66b"))
	draw_rect(Rect2(x + 116.0, 188.0, 16.0, 4.0), Color("#c9a66b"))
	draw_rect(Rect2(x + 116.0, 199.0, 16.0, 4.0), Color("#c9a66b"))
	draw_rect(Rect2(x + 120.0, 60.0, 8.0, 24.0), Color("#9b805e"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + 112.0, 61.0), Vector2(x + 124.0, 49.0), Vector2(x + 136.0, 61.0)
	]), Color("#b08a5e"))
	draw_line(Vector2(x + 124.0, 61.0), Vector2(x + 124.0, 82.0), Color("#d7c08c"), 1.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + 125.0, 63.0), Vector2(x + 145.0, 68.0), Vector2(x + 125.0, 76.0)
	]), Color("#8b4d4b"))
func _draw_ground() -> void:
	draw_rect(Rect2(0, GROUND_Y, WORLD_WIDTH, 40), Color("#342d31"))
	draw_rect(Rect2(0, GROUND_Y, WORLD_WIDTH, 7), Color("#6f7850"))
	for x in range(0, int(WORLD_WIDTH), 32):
		draw_rect(Rect2(x, GROUND_Y + 8, 30, 22), Color("#51413a" if (x / 32) % 2 == 0 else "#493a35"))
		draw_line(Vector2(x, GROUND_Y + 8), Vector2(x + 30, GROUND_Y + 8), Color("#80664d"), 1.0)
	for platform in [[380.0, 190.0, 130.0], [620.0, 158.0, 110.0], [950.0, 184.0, 170.0], [1240.0, 150.0, 120.0], [1570.0, 182.0, 180.0], [1860.0, 150.0, 140.0]]:
		draw_rect(Rect2(platform[0] - platform[2] * 0.5, platform[1] - 7.0, platform[2], 14), Color("#493a39"))
		draw_rect(Rect2(platform[0] - platform[2] * 0.5, platform[1] - 7.0, platform[2], 4), Color("#b18b5b"))
	for x in [330.0, 760.0, 1170.0, 1510.0, 1930.0]:
		draw_rect(Rect2(x, 166, 5, 63), Color("#5d483b"))
		draw_rect(Rect2(x - 7, 160, 19, 7), Color("#9a784c"))
		draw_rect(Rect2(x - 3, 143, 11, 17), Color("#e4b85f"))
		draw_rect(Rect2(x, 146, 5, 11), Color("#fff0b2"))


func _draw_market_stall(x: float, canopy: Color, trim: Color) -> void:
	draw_rect(Rect2(x + 3.0, 181.0, 3.0, 49.0), Color("#493c35"))
	draw_rect(Rect2(x + 65.0, 181.0, 3.0, 49.0), Color("#493c35"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 3.0, 183.0), Vector2(x + 14.0, 161.0),
		Vector2(x + 58.0, 161.0), Vector2(x + 75.0, 183.0)
	]), canopy)
	draw_rect(Rect2(x + 5.0, 179.0, 62.0, 4.0), trim)
	for stripe in range(3):
		var stripe_x := x + 13.0 + stripe * 19.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(stripe_x, 163.0), Vector2(stripe_x + 8.0, 163.0),
			Vector2(stripe_x + 13.0, 180.0), Vector2(stripe_x - 5.0, 180.0)
		]), trim.darkened(0.12))
	draw_rect(Rect2(x, 198.0, 74.0, 8.0), Color("#634a3a"))
	draw_rect(Rect2(x - 2.0, 194.0, 78.0, 5.0), Color("#b18b5b"))
	draw_rect(Rect2(x + 9.0, 187.0, 13.0, 7.0), Color("#b77c4e"))
	draw_rect(Rect2(x + 28.0, 186.0, 12.0, 8.0), Color("#8e9b67"))
	draw_rect(Rect2(x + 48.0, 187.0, 14.0, 7.0), Color("#b8a16d"))
	draw_rect(Rect2(x + 11.0, 208.0, 9.0, 13.0), Color("#79583f"))
	draw_rect(Rect2(x + 12.0, 210.0, 7.0, 2.0), Color("#b18b5b"))

func _draw_tree(x: float) -> void:
	draw_rect(Rect2(x - 3, 207, 8, 23), Color("#493a32"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 23, 207), Vector2(x - 15, 159), Vector2(x - 4, 150), Vector2(x + 14, 160), Vector2(x + 22, 207)]), Color("#294b42"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 16, 203), Vector2(x - 7, 170), Vector2(x + 9, 165), Vector2(x + 17, 203)]), Color("#3e6850"))
	draw_rect(Rect2(x - 8, 169, 4, 4), Color("#7e9b5e"))

func _draw_house(x: float) -> void:
	draw_rect(Rect2(x, 155, 82, 75), Color("#66564a"))
	draw_rect(Rect2(x + 8, 166, 66, 64), Color("#8a7159"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 8, 158), Vector2(x + 40, 116), Vector2(x + 91, 158)]), Color("#563b3d"))
	draw_rect(Rect2(x + 34, 189, 18, 41), Color("#302f38"))
	for window_x in [x + 14, x + 60]:
		draw_rect(Rect2(window_x, 174, 13, 16), Color("#e0b96e"))
		draw_rect(Rect2(window_x + 3, 177, 7, 10), Color("#334b59"))

func _draw_gate() -> void:
	var x := 2150.0
	draw_rect(Rect2(x - 22, 111, 136, 119), Color("#293b4b"))
	draw_rect(Rect2(x - 14, 120, 120, 110), Color("#78644e"))
	for tower_x in [x - 30, x + 82]:
		draw_rect(Rect2(tower_x, 103, 38, 127), Color("#9b805e"))
		draw_rect(Rect2(tower_x - 5, 97, 48, 8), Color("#c3a36c"))
		draw_colored_polygon(PackedVector2Array([Vector2(tower_x - 4, 98), Vector2(tower_x + 19, 67), Vector2(tower_x + 42, 98)]), Color("#573d3c"))
	draw_rect(Rect2(x + 27, 163, 38, 67), Color("#302e38"))
	for offset in range(0, 38, 6):
		draw_line(Vector2(x + 29 + offset, 164), Vector2(x + 29 + offset, 229), Color("#765c47"), 2.0)
	draw_rect(Rect2(x + 40, 132, 12, 19), Color("#e0b96e"))
	draw_rect(Rect2(x + 43, 135, 6, 13), Color("#395365"))
	_draw_masonry_seams(x - 10.0, 128.0, 112.0, 225.0, Color("#3f4244", 0.55))
	for hinge_y in [177.0, 202.0]:
		draw_rect(Rect2(x + 26.0, hinge_y, 4.0, 5.0), Color("#c3a36c"))
		draw_rect(Rect2(x + 62.0, hinge_y, 4.0, 5.0), Color("#c3a36c"))

func _draw_window(x: float, y: float, width: float, height: float) -> void:
	draw_rect(Rect2(x - 2.0, y - 2.0, width + 4.0, height + 4.0), Color("#352f34"))
	draw_rect(Rect2(x, y, width, height), Color("#e3bd76"))
	draw_rect(Rect2(x + 2.0, y + 2.0, width - 4.0, height - 4.0), Color("#f1d99a"))
	draw_rect(Rect2(x + width * 0.5 - 1.0, y + 1.0, 2.0, height - 2.0), Color("#5a4c43"))
	draw_rect(Rect2(x + 1.0, y + height * 0.55, width - 2.0, 2.0), Color("#5a4c43"))

func _draw_masonry_seams(x: float, top: float, width: float, bottom: float, tint: Color) -> void:
	for row in range(int(top), int(bottom), 15):
		draw_line(Vector2(x, row), Vector2(x + width, row), tint, 1.0)
		var stagger := 10 if int(row / 15.0) % 2 == 0 else 25
		for joint_x in range(int(x + stagger), int(x + width), 31):
			draw_line(Vector2(joint_x, row + 1), Vector2(joint_x, row + 7), tint, 1.0)

func _draw_banner(x: float, y: float, height: float, cloth: Color) -> void:
	draw_rect(Rect2(x, y, 2.0, height + 5.0), Color("#c4ad82"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + 2.0, y + 2.0), Vector2(x + 18.0, y + 5.0),
		Vector2(x + 15.0, y + height * 0.55), Vector2(x + 9.0, y + height),
		Vector2(x + 2.0, y + height * 0.78)
	]), cloth)
	draw_line(Vector2(x + 4.0, y + 5.0), Vector2(x + 4.0, y + height * 0.7), Color("#d9b978", 0.65), 1.0)


func _draw_citizens() -> void:
	_draw_citizen(310.0, 230.0, 35.0, Color("#735344"), Color("#d8b86a"), Color("#d4a17c"), true)
	_draw_citizen(1090.0, 230.0, 39.0, Color("#3e5368"), Color("#aeb7b4"), Color("#c99c79"), false)
	_draw_citizen(1810.0, 230.0, 27.0, Color("#506b50"), Color("#c69b61"), Color("#d9aa84"), false)

func _draw_citizen(x: float, foot_y: float, height: float, robe: Color, trim: Color, skin: Color, hooded: bool) -> void:
	var head_y := foot_y - height + 5.0
	draw_rect(Rect2(x - 8.0, foot_y - 2.0, 16.0, 3.0), Color("#111b25", 0.48))
	draw_rect(Rect2(x - 5.0, foot_y - 8.0, 4.0, 7.0), Color("#273244"))
	draw_rect(Rect2(x + 1.0, foot_y - 8.0, 4.0, 7.0), Color("#273244"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 7.0, foot_y - 26.0), Vector2(x - 4.0, foot_y - height + 12.0),
		Vector2(x + 4.0, foot_y - height + 12.0), Vector2(x + 8.0, foot_y - 26.0),
		Vector2(x + 6.0, foot_y - 9.0), Vector2(x - 6.0, foot_y - 9.0)
	]), robe)
	draw_line(Vector2(x - 6.0, foot_y - 23.0), Vector2(x + 6.0, foot_y - 23.0), trim, 2.0)
	draw_rect(Rect2(x - 4.0, head_y, 8.0, 9.0), skin)
	draw_rect(Rect2(x - 5.0, head_y - 2.0, 10.0, 3.0), Color("#292b32") if hooded else trim)
	draw_rect(Rect2(x + 2.0, head_y + 3.0, 2.0, 2.0), Color("#302d30"))
	draw_rect(Rect2(x - 7.0, foot_y - height + 13.0, 4.0, 11.0), robe.darkened(0.18))
	draw_rect(Rect2(x + 4.0, foot_y - height + 13.0, 4.0, 11.0), robe.lightened(0.08))
	if hooded:
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 7.0, head_y + 3.0), Vector2(x - 5.0, head_y - 5.0),
			Vector2(x + 4.0, head_y - 5.0), Vector2(x + 7.0, head_y + 3.0),
			Vector2(x + 3.0, head_y + 1.0), Vector2(x - 3.0, head_y + 1.0)
		]), robe.darkened(0.22))

func _draw_collectibles() -> void:
	for item in items:
		if item["taken"]:
			continue
		var point := Vector2(item["x"], item["y"] + sin(Time.get_ticks_msec() * 0.004) * 2.0)
		draw_colored_polygon(PackedVector2Array([point + Vector2(0, -7), point + Vector2(6, 0), point + Vector2(0, 7), point + Vector2(-6, 0)]), Color("#f3d26f"))
		draw_rect(Rect2(point.x - 1, point.y - 4, 2, 8), Color("#fff0b0"))
