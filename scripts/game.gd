extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const STORY = preload("res://scripts/story_data.gd")
const SAVE_SCRIPT = preload("res://scripts/save_manager.gd")
const PROGRESSION_SCRIPT = preload("res://scripts/progression.gd")
const BACKDROP_SCRIPT = preload("res://scripts/parallax_backdrop.gd")
const LIVING_FOREST_SCRIPT = preload("res://scripts/living_forest.gd")
const LEVEL_ENVIRONMENT_SCRIPT = preload("res://scripts/level_environment.gd")
const WORLD_WIDTH := 2280.0
const GROUND_Y := 230.0
const CHECKPOINT_RESPAWN_Y := GROUND_Y - 25.0
const CHECKPOINTS := [820.0, 1450.0]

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
var hud_panel: Panel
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
var landmarks: Array[Dictionary] = []
var slash_time := 0.0
var level_notice := ""
var level_notice_time := 0.0
var interact_control: Button
var root_gate_body: StaticBody2D
var root_gate_collision: CollisionShape2D
var root_gate_visual: Node2D
var root_switch_visual: Node2D
var secret_altar_visual: Node2D
var root_switch_position := Vector2(1780.0, 170.0)
var root_gate_open := false
var canopy_lift: AnimatableBody2D
var canopy_swing_platform: AnimatableBody2D
var canopy_wind_strength := 0.0
var living_forest: Node2D
var wind_hud: Label
var wind_meter: ProgressBar
var falling_shelf_body: StaticBody2D
var falling_shelf_collision: CollisionShape2D
var falling_shelf_visual: Node2D
var falling_shelf_state := "ready"
var falling_shelf_timer := 0.0
var falling_shelf_home := Vector2(1475.0, 150.0)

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
	var sky_gradient := Gradient.new()
	sky_gradient.colors = PackedColorArray([Color("#17283c"), Color("#b17a69")])
	var sky_texture := GradientTexture2D.new()
	sky_texture.gradient = sky_gradient
	sky_texture.width = 2
	sky_texture.height = 270
	sky.texture = sky_texture
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	background_layer.add_child(sky)

	_add_static_box(Vector2(WORLD_WIDTH * 0.5, GROUND_Y + 20.0), Vector2(WORLD_WIDTH, 40.0))
	# The route is built as distinct traversal beats: stepping shelves, low rock barriers, and elevated bypasses.
	for platform in _route_platforms():
		_add_static_box(Vector2(platform[0], platform[1]), Vector2(platform[2], 14.0))
	for platform in _canopy_branch_platforms():
		_add_static_box(Vector2(platform[0], platform[1]), Vector2(platform[2], 12.0))
	for obstacle in _route_obstacles():
		_add_static_box(Vector2(obstacle[0], obstacle[1] + obstacle[3] * 0.5), Vector2(obstacle[2], obstacle[3]))

	items = [
		{"id": 0, "x": 270.0, "y": 202.0, "taken": save_manager.has_fragment(0)},
		{"id": 1, "x": 405.0, "y": 158.0, "taken": save_manager.has_fragment(1)},
		{"id": 2, "x": 660.0, "y": 125.0, "taken": save_manager.has_fragment(2)},
		{"id": 3, "x": 905.0, "y": 202.0, "taken": save_manager.has_fragment(3)},
		{"id": 4, "x": 1100.0, "y": 202.0, "taken": save_manager.has_fragment(4)},
		{"id": 5, "x": 1280.0, "y": 118.0, "taken": save_manager.has_fragment(5)},
		{"id": 6, "x": 1650.0, "y": 202.0, "taken": save_manager.has_fragment(6)},
		{"id": 7, "x": 1900.0, "y": 118.0, "taken": save_manager.has_fragment(7)},
		{"id": 8, "x": 1650.0, "y": 82.0, "taken": save_manager.has_fragment(8)}
	]
	fragments_collected = _count_collected_fragments()
	landmarks = [
		{"id": "old_root_gate", "x": 1390.0, "y": 204.0, "title": "Gerbang Akar Tua", "discovered": save_manager.has_discovery("old_root_gate")},
		{"id": "moss_archive", "x": 1740.0, "y": 204.0, "title": "Arsip Lumut", "discovered": save_manager.has_discovery("moss_archive")},
		{"id": "canopy_archive", "x": 1650.0, "y": 106.0, "title": "Arsip Kanopi", "discovered": save_manager.has_discovery("canopy_archive")},
		{"id": "moonwell", "x": 2110.0, "y": 204.0, "title": "Sumur Bulan", "discovered": save_manager.has_discovery("moonwell")}
	]

	player = PLAYER_SCRIPT.new()
	player.position = Vector2(90, 170)
	var hero_sprite := Sprite2D.new()
	hero_sprite.name = "Sprite2D"
	hero_sprite.texture = load("res://assets/procedural/arven.svg")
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

	living_forest = Node2D.new()
	living_forest.set_script(LIVING_FOREST_SCRIPT)
	living_forest.z_index = 0
	add_child(living_forest)
	_build_root_gate()
	_build_secret_canopy_route()
	_build_spring_mushrooms()
	_build_canopy_lift()
	_build_windborne_branch_platform()
	_build_falling_root_shelf()

	var parallax_backdrop := Node2D.new()
	parallax_backdrop.set_script(BACKDROP_SCRIPT)
	parallax_backdrop.z_index = -2
	parallax_backdrop.set("follow_camera", camera)
	add_child(parallax_backdrop)

	var level_environment := Node2D.new()
	level_environment.name = "LevelEnvironmentZones"
	level_environment.set_script(LEVEL_ENVIRONMENT_SCRIPT)
	level_environment.z_index = -3
	add_child(level_environment)

	_spawn_enemy(300.0, true)
	_spawn_enemy(430.0, false)
	for index in range(7):
		_spawn_enemy(520.0 + index * 225.0, index % 2 == 0)
	_spawn_enemy(2050.0, false, true)

func _build_root_gate() -> void:
	root_gate_open = save_manager.is_root_gate_open()
	root_gate_body = StaticBody2D.new()
	root_gate_body.name = "AncientRootGate"
	root_gate_body.position = Vector2(1940.0, 125.0)
	root_gate_collision = CollisionShape2D.new()
	var gate_shape := RectangleShape2D.new()
	gate_shape.size = Vector2(28.0, 220.0)
	root_gate_collision.shape = gate_shape
	root_gate_collision.disabled = root_gate_open
	root_gate_body.add_child(root_gate_collision)
	add_child(root_gate_body)

	root_gate_visual = Node2D.new()
	root_gate_visual.name = "AncientRootGateVisual"
	root_gate_visual.position = Vector2(1940.0, 125.0)
	root_gate_visual.z_index = 1
	var gate_trunk := Polygon2D.new()
	gate_trunk.polygon = PackedVector2Array([
		Vector2(-15, 110), Vector2(-13, -102), Vector2(-7, -110),
		Vector2(1, -101), Vector2(5, 110)
	])
	gate_trunk.color = Color("#514033")
	root_gate_visual.add_child(gate_trunk)
	for index in range(5):
		var root_bar := Polygon2D.new()
		var y := -88.0 + float(index) * 42.0
		root_bar.polygon = PackedVector2Array([
			Vector2(-13, y), Vector2(-31, y - 11), Vector2(-35, y - 5),
			Vector2(-15, y + 7), Vector2(14, y + 5), Vector2(31, y - 8),
			Vector2(27, y - 14), Vector2(8, y - 2)
		])
		root_bar.color = Color("#6b543c") if index % 2 == 0 else Color("#795e40")
		root_gate_visual.add_child(root_bar)
	var gate_vine := Line2D.new()
	gate_vine.points = PackedVector2Array([Vector2(-19, 88), Vector2(7, 54), Vector2(-9, 17), Vector2(13, -18), Vector2(-5, -55), Vector2(12, -93)])
	gate_vine.width = 3.0
	gate_vine.default_color = Color("#84915a")
	root_gate_visual.add_child(gate_vine)
	add_child(root_gate_visual)
	root_gate_visual.visible = not root_gate_open

	root_switch_visual = Node2D.new()
	root_switch_visual.name = "RootRuneSwitchVisual"
	root_switch_visual.position = root_switch_position
	root_switch_visual.z_index = 1
	var rune_stone := Polygon2D.new()
	rune_stone.polygon = PackedVector2Array([
		Vector2(-17, 18), Vector2(-13, -13), Vector2(-5, -20),
		Vector2(9, -18), Vector2(17, -7), Vector2(14, 18)
	])
	rune_stone.color = Color("#59614a")
	root_switch_visual.add_child(rune_stone)
	var rune_mark := Polygon2D.new()
	rune_mark.polygon = PackedVector2Array([
		Vector2(0, -13), Vector2(7, -3), Vector2(2, 2),
		Vector2(7, 10), Vector2(-1, 14), Vector2(-6, 4),
		Vector2(-1, -1), Vector2(-6, -8)
	])
	rune_mark.color = Color("#e5ca7c")
	root_switch_visual.add_child(rune_mark)
	var rune_glow := Polygon2D.new()
	rune_glow.polygon = PackedVector2Array([
		Vector2(-3, -25), Vector2(3, -25), Vector2(3, -20), Vector2(-3, -20)
	])
	rune_glow.color = Color("#f1d994")
	root_switch_visual.add_child(rune_glow)
	add_child(root_switch_visual)
	root_switch_visual.visible = not root_gate_open

func _activate_root_switch() -> void:
	if game_state != "playing" or root_gate_open:
		return
	if player.global_position.distance_to(root_switch_position) > 58.0:
		return
	if not save_manager.unlock_root_gate():
		return
	root_gate_open = true
	root_gate_collision.set_deferred("disabled", true)
	var opening := create_tween()
	opening.set_parallel(true)
	opening.tween_property(root_gate_visual, "position:y", root_gate_visual.position.y - 150.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	opening.tween_property(root_gate_visual, "scale", Vector2(0.12, 0.12), 0.7)
	opening.chain().tween_callback(func():
		root_gate_visual.visible = false
		root_switch_visual.visible = false
	)
	progression.grant_experience(30)
	_save_progression()
	level_notice = "MEKANISME AKAR TERBUKA  ·  JALAN MENUJU GERBANG TERBUKA"
	level_notice_time = 3.5
	if is_instance_valid(interact_control):
		interact_control.visible = false
	_refresh_hud()

func _build_spring_mushrooms() -> void:
	var placements := [Vector2(1350.0, 178.0), Vector2(1840.0, 178.0)]
	for index in range(placements.size()):
		var mushroom := Node2D.new()
		mushroom.name = "SpringMushroomVisual"
		mushroom.position = placements[index]
		mushroom.z_index = 1
		var stem := Polygon2D.new()
		stem.polygon = PackedVector2Array([
			Vector2(-5, 2), Vector2(5, 2), Vector2(7, 25),
			Vector2(2, 29), Vector2(-4, 27)
		])
		stem.color = Color("#d8c69a")
		mushroom.add_child(stem)
		var cap := Polygon2D.new()
		cap.polygon = PackedVector2Array([
			Vector2(-19, 1), Vector2(-17, -8), Vector2(-10, -16),
			Vector2(0, -20), Vector2(11, -16), Vector2(18, -8),
			Vector2(20, 0), Vector2(12, 4), Vector2(-12, 4)
		])
		cap.color = Color("#b56b55") if index == 0 else Color("#c28b59")
		mushroom.add_child(cap)
		for spot_position in [Vector2(-9, -8), Vector2(2, -13), Vector2(11, -6)]:
			var spot := Polygon2D.new()
			spot.polygon = PackedVector2Array([
				spot_position + Vector2(-2, -2), spot_position + Vector2(2, -2),
				spot_position + Vector2(2, 2), spot_position + Vector2(-2, 2)
			])
			spot.color = Color("#ead7a3")
			mushroom.add_child(spot)
		add_child(mushroom)

		var bounce_zone := Area2D.new()
		bounce_zone.name = "SpringMushroomZone"
		bounce_zone.position = Vector2(placements[index].x, 222.0)
		bounce_zone.collision_layer = 0
		bounce_zone.collision_mask = 1
		var zone_shape := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = Vector2(38.0, 14.0)
		zone_shape.shape = rectangle
		bounce_zone.add_child(zone_shape)
		bounce_zone.body_entered.connect(_on_spring_mushroom_body_entered)
		add_child(bounce_zone)

func _on_spring_mushroom_body_entered(body: Node2D) -> void:
	if body != player or game_state != "playing":
		return
	if player.velocity.y < 0.0:
		return
	player.velocity.y = -390.0
	player.jump_buffer = 0.0
	player.coyote_time = 0.0
	player.landing_time = 0.0
	player.was_on_floor = false
	level_notice = "JAMUR PANTUL  ·  LOMPAT LEBIH TINGGI"
	level_notice_time = 1.8
	_refresh_hud()


func _build_canopy_lift() -> void:
	canopy_lift = AnimatableBody2D.new()
	canopy_lift.name = "CanopyRootLift"
	canopy_lift.position = Vector2(1355.0, 150.0)
	canopy_lift.sync_to_physics = true
	var lift_collision := CollisionShape2D.new()
	var lift_shape := RectangleShape2D.new()
	lift_shape.size = Vector2(54.0, 10.0)
	lift_collision.shape = lift_shape
	canopy_lift.add_child(lift_collision)

	var stone_base := Polygon2D.new()
	stone_base.polygon = PackedVector2Array([
		Vector2(-27.0, -4.0), Vector2(27.0, -4.0),
		Vector2(23.0, 8.0), Vector2(-23.0, 8.0)
	])
	stone_base.color = Color("#384438")
	canopy_lift.add_child(stone_base)
	var moss_cap := Polygon2D.new()
	moss_cap.polygon = PackedVector2Array([
		Vector2(-27.0, -6.0), Vector2(27.0, -6.0),
		Vector2(23.0, -1.0), Vector2(-23.0, -1.0)
	])
	moss_cap.color = Color("#91a36a")
	canopy_lift.add_child(moss_cap)
	var root_mark := Polygon2D.new()
	root_mark.polygon = PackedVector2Array([
		Vector2(-5.0, -5.0), Vector2(0.0, -9.0),
		Vector2(5.0, -5.0), Vector2(0.0, -2.0)
	])
	root_mark.color = Color("#d8c28d")
	canopy_lift.add_child(root_mark)
	add_child(canopy_lift)

func _build_windborne_branch_platform() -> void:
	canopy_swing_platform = AnimatableBody2D.new()
	canopy_swing_platform.name = "WindborneBranchPlatform"
	canopy_swing_platform.position = Vector2(1415.0, 128.0)
	canopy_swing_platform.sync_to_physics = true
	var branch_collision := CollisionShape2D.new()
	var branch_shape := RectangleShape2D.new()
	branch_shape.size = Vector2(48.0, 8.0)
	branch_collision.shape = branch_shape
	canopy_swing_platform.add_child(branch_collision)

	var branch_body := Polygon2D.new()
	branch_body.polygon = PackedVector2Array([
		Vector2(-24.0, -3.0), Vector2(-17.0, -6.0), Vector2(18.0, -5.0),
		Vector2(24.0, -1.0), Vector2(19.0, 5.0), Vector2(-20.0, 4.0)
	])
	branch_body.color = Color("#514638")
	canopy_swing_platform.add_child(branch_body)
	var moss_edge := Polygon2D.new()
	moss_edge.polygon = PackedVector2Array([
		Vector2(-23.0, -4.0), Vector2(-16.0, -7.0), Vector2(18.0, -6.0),
		Vector2(23.0, -2.0), Vector2(17.0, -2.0), Vector2(-20.0, -1.0)
	])
	moss_edge.color = Color("#a0a66b")
	canopy_swing_platform.add_child(moss_edge)
	var root_fiber := Line2D.new()
	root_fiber.points = PackedVector2Array([
		Vector2(-13.0, 3.0), Vector2(-8.0, 8.0), Vector2(-5.0, 13.0)
	])
	root_fiber.width = 1.5
	root_fiber.default_color = Color("#786044")
	canopy_swing_platform.add_child(root_fiber)
	var leaf := Polygon2D.new()
	leaf.polygon = PackedVector2Array([
		Vector2(12.0, -5.0), Vector2(17.0, -12.0), Vector2(21.0, -5.0), Vector2(17.0, -3.0)
	])
	leaf.color = Color("#78945b")
	canopy_swing_platform.add_child(leaf)
	canopy_swing_platform.z_index = 2
	add_child(canopy_swing_platform)

func _build_falling_root_shelf() -> void:
	falling_shelf_body = StaticBody2D.new()
	falling_shelf_body.name = "CrackingRootShelf"
	falling_shelf_body.position = falling_shelf_home
	falling_shelf_collision = CollisionShape2D.new()
	var shelf_shape := RectangleShape2D.new()
	shelf_shape.size = Vector2(64.0, 10.0)
	falling_shelf_collision.shape = shelf_shape
	falling_shelf_body.add_child(falling_shelf_collision)
	add_child(falling_shelf_body)

	falling_shelf_visual = Node2D.new()
	falling_shelf_visual.name = "CrackingRootShelfVisual"
	falling_shelf_visual.position = falling_shelf_home
	var stone := Polygon2D.new()
	stone.polygon = PackedVector2Array([
		Vector2(-32.0, -5.0), Vector2(32.0, -5.0),
		Vector2(27.0, 7.0), Vector2(-27.0, 7.0)
	])
	stone.color = Color("#3e4938")
	falling_shelf_visual.add_child(stone)
	var moss := Polygon2D.new()
	moss.polygon = PackedVector2Array([
		Vector2(-32.0, -6.0), Vector2(32.0, -6.0),
		Vector2(25.0, -1.0), Vector2(-27.0, -1.0)
	])
	moss.color = Color("#82935b")
	falling_shelf_visual.add_child(moss)
	var crack := Line2D.new()
	crack.points = PackedVector2Array([
		Vector2(-7.0, -5.0), Vector2(-2.0, 0.0),
		Vector2(-6.0, 4.0), Vector2(1.0, 7.0)
	])
	crack.width = 1.5
	crack.default_color = Color("#c0a477")
	falling_shelf_visual.add_child(crack)
	falling_shelf_visual.z_index = 2
	add_child(falling_shelf_visual)

	var trigger := Area2D.new()
	trigger.name = "RootShelfTrigger"
	trigger.position = falling_shelf_home + Vector2(0.0, -8.0)
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	var trigger_shape := CollisionShape2D.new()
	var trigger_rectangle := RectangleShape2D.new()
	trigger_rectangle.size = Vector2(58.0, 8.0)
	trigger_shape.shape = trigger_rectangle
	trigger.add_child(trigger_shape)
	trigger.body_entered.connect(_on_falling_shelf_body_entered)
	add_child(trigger)

func _on_falling_shelf_body_entered(body: Node2D) -> void:
	if body != player or game_state != "playing" or falling_shelf_state != "ready":
		return
	if player.velocity.y < 0.0:
		return
	falling_shelf_state = "warning"
	falling_shelf_timer = 0.0
	level_notice = "AKAR RAPUH  ·  PIJAKAN AKAN RUNTUH"
	level_notice_time = 1.4
	_refresh_hud()

func _update_falling_root_shelf(delta: float) -> void:
	if falling_shelf_state == "ready":
		return
	falling_shelf_timer += delta
	if falling_shelf_state == "warning":
		falling_shelf_visual.position = falling_shelf_home + Vector2(sin(falling_shelf_timer * 52.0) * 1.8, 0.0)
		if falling_shelf_timer >= 0.55:
			falling_shelf_collision.set_deferred("disabled", true)
			falling_shelf_state = "falling"
			falling_shelf_timer = 0.0
	elif falling_shelf_state == "falling":
		falling_shelf_visual.position.y += 175.0 * delta
		falling_shelf_visual.modulate = Color(1.0, 1.0, 1.0, clampf(1.0 - falling_shelf_timer / 0.38, 0.0, 1.0))
		if falling_shelf_timer >= 0.38:
			falling_shelf_visual.visible = false
			falling_shelf_state = "reset"
			falling_shelf_timer = 0.0
	elif falling_shelf_state == "reset" and falling_shelf_timer >= 2.4:
		falling_shelf_collision.set_deferred("disabled", false)
		falling_shelf_visual.position = falling_shelf_home
		falling_shelf_visual.modulate.a = 1.0
		falling_shelf_visual.visible = true
		falling_shelf_state = "ready"
		falling_shelf_timer = 0.0

func _build_secret_canopy_route() -> void:
	secret_altar_visual = Node2D.new()
	secret_altar_visual.name = "CanopyArchiveAltar"
	secret_altar_visual.position = Vector2(1650.0, 90.0)
	secret_altar_visual.z_index = 1
	var altar_base := Polygon2D.new()
	altar_base.polygon = PackedVector2Array([
		Vector2(-25, 18), Vector2(-20, 7), Vector2(20, 7),
		Vector2(26, 18), Vector2(20, 24), Vector2(-20, 24)
	])
	altar_base.color = Color("#514b3d")
	secret_altar_visual.add_child(altar_base)
	var altar_pillar := Polygon2D.new()
	altar_pillar.polygon = PackedVector2Array([
		Vector2(-17, 7), Vector2(-13, -22), Vector2(-8, -27),
		Vector2(10, -27), Vector2(15, -20), Vector2(18, 7)
	])
	altar_pillar.color = Color("#77745b")
	secret_altar_visual.add_child(altar_pillar)
	var altar_face := Polygon2D.new()
	altar_face.polygon = PackedVector2Array([
		Vector2(0, -22), Vector2(9, -10), Vector2(0, 2), Vector2(-9, -10)
	])
	altar_face.color = Color("#d8c27d")
	secret_altar_visual.add_child(altar_face)
	var altar_crystal := Polygon2D.new()
	altar_crystal.polygon = PackedVector2Array([
		Vector2(0, -43), Vector2(8, -31), Vector2(0, -20), Vector2(-8, -31)
	])
	altar_crystal.color = Color("#a9c58b")
	secret_altar_visual.add_child(altar_crystal)
	secret_altar_visual.visible = not save_manager.has_discovery("canopy_archive")
	add_child(secret_altar_visual)

func _route_platforms() -> Array:
	return [
		[350.0, 194.0, 78.0], [430.0, 164.0, 82.0], [555.0, 186.0, 72.0],
		[690.0, 168.0, 92.0], [805.0, 142.0, 76.0], [930.0, 184.0, 88.0],
		[1050.0, 158.0, 76.0], [1170.0, 184.0, 86.0], [1290.0, 146.0, 82.0],
		[1415.0, 174.0, 74.0], [1540.0, 190.0, 88.0], [1665.0, 160.0, 78.0],
		[1785.0, 184.0, 84.0], [1910.0, 148.0, 86.0], [2040.0, 180.0, 82.0]
	]

func _canopy_branch_platforms() -> Array:
	# Optional high route over the dense ground obstacles; the final shelf reconnects with the main trail.
	return [
		[975.0, 145.0, 68.0],
		[1075.0, 112.0, 72.0],
		[1180.0, 142.0, 70.0],
		[1260.0, 126.0, 58.0]
	]

func _route_obstacles() -> Array:
	# Each entry is [center_x, top_y, width, height]; platforms beside them create alternate jump routes.
	return [
		[505.0, 196.0, 38.0, 34.0], [755.0, 174.0, 42.0, 56.0],
		[1000.0, 194.0, 48.0, 36.0], [1230.0, 174.0, 44.0, 56.0],
		[1490.0, 190.0, 52.0, 40.0], [1735.0, 180.0, 42.0, 50.0],
		[1980.0, 176.0, 46.0, 54.0],
		[330.0, 198.0, 36.0, 32.0], [880.0, 190.0, 44.0, 40.0],
		[1390.0, 186.0, 48.0, 44.0], [1845.0, 184.0, 46.0, 46.0],
		[2160.0, 178.0, 48.0, 52.0]
	]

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
	enemy.creature_kind = "boss" if is_boss else ("slime" if is_slime else "goblin")
	enemy.set_physics_process(false)
	if is_boss:
		enemy.is_boss = true
		enemy.health = 140
		enemy.speed = 42.0
		region_boss = enemy
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load("res://assets/procedural/gorgul.svg") if is_boss else load("res://assets/procedural/slime.svg" if is_slime else "res://assets/procedural/goblin.svg")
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
	hud_panel = Panel.new()
	hud_panel.position = Vector2(7, 7)
	hud_panel.size = Vector2(150, 86)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud_panel_style := StyleBoxFlat.new()
	hud_panel_style.bg_color = Color(0.035, 0.065, 0.095, 0.88)
	hud_panel_style.border_color = Color("#88734e")
	hud_panel_style.set_border_width_all(1)
	hud_panel_style.set_corner_radius_all(5)
	hud_panel_style.content_margin_left = 5.0
	hud_panel_style.content_margin_right = 5.0
	hud_panel.add_theme_stylebox_override("panel", hud_panel_style)
	root.add_child(hud_panel)
	hud = _label(root, Vector2(14, 10), 9, Color("#f2e5c4"))
	hud.size = Vector2(136, 13)
	health_hud = _label(root, Vector2(14, 24), 9, Color("#eaa19a"))
	health_hud.size = Vector2(136, 13)
	progress_hud = _label(root, Vector2(14, 38), 8, Color("#d8c28d"))
	progress_hud.size = Vector2(136, 22)
	progress_hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_hud = _label(root, Vector2(14, 61), 8, Color("#c9c0a9"))
	objective_hud.size = Vector2(136, 13)
	xp_bar = ProgressBar.new()
	xp_bar.position = Vector2(14, 77)
	xp_bar.size = Vector2(132, 4)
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
	wind_hud = _label(root, Vector2(166, 29), 8, Color("#c7d6a0"))
	wind_hud.size = Vector2(72, 14)
	wind_hud.visible = false
	wind_meter = ProgressBar.new()
	wind_meter.position = Vector2(239, 33)
	wind_meter.size = Vector2(82, 5)
	wind_meter.min_value = 0.0
	wind_meter.max_value = 100.0
	wind_meter.show_percentage = false
	wind_meter.visible = false
	var wind_track := StyleBoxFlat.new()
	wind_track.bg_color = Color("#1c2a2b")
	wind_track.set_corner_radius_all(2)
	var wind_fill := StyleBoxFlat.new()
	wind_fill.bg_color = Color("#9fb879")
	wind_fill.set_corner_radius_all(2)
	wind_meter.add_theme_stylebox_override("background", wind_track)
	wind_meter.add_theme_stylebox_override("fill", wind_fill)
	root.add_child(wind_meter)
	boss_hud = _label(root, Vector2(164, 8), 8, Color("#e8c978"))
	boss_hud.size = Vector2(196, 15)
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
	interact_control = _button(root, "AKSI", Vector2(258, 207), Vector2(58, 38), 9)
	interact_control.pressed.connect(_activate_root_switch)
	interact_control.visible = false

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
	var logo := Label.new()
	logo.text = "AURELIA"
	logo.custom_minimum_size = Vector2(260, 60)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 30)
	logo.add_theme_color_override("font_color", Color("#f0d49a"))
	logo.add_theme_color_override("font_shadow_color", Color("#17232d"))
	logo.add_theme_constant_override("shadow_offset_x", 2)
	logo.add_theme_constant_override("shadow_offset_y", 3)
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
	player.max_health = progression.get_max_health()
	player.run_speed = progression.get_run_speed()
	player.attack_damage = 18 + (progression.level - 1)
	player.health = player.max_health
	checkpoint = float(save_manager.data.get("checkpoint_x", 90.0))
	player.position = Vector2(checkpoint, CHECKPOINT_RESPAWN_Y)
	coins = int(save_manager.data.get("coins", 0))
	fragments_collected = _count_collected_fragments()
	for item in items:
		item["taken"] = save_manager.has_fragment(int(item["id"]))
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	region_boss = null
	boss_defeated = false
	_spawn_enemy(300.0, true)
	_spawn_enemy(430.0, false)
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
		checkpoint = float(save_manager.data.get("checkpoint_x", checkpoint))
		player.position = Vector2(checkpoint, CHECKPOINT_RESPAWN_Y)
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
	if is_instance_valid(interact_control):
		interact_control.visible = false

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
		save_manager.save_coins(coins)

func _count_collected_fragments() -> int:
	var total := 0
	for item in items:
		if save_manager.has_fragment(int(item["id"])):
			total += 1
	return total

func _count_discovered_landmarks() -> int:
	var total := 0
	for landmark in landmarks:
		if bool(landmark["discovered"]):
			total += 1
	return total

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

func _update_wind_hud() -> void:
	var in_canopy := player.global_position.x >= 1260.0 and player.global_position.x <= 1810.0
	wind_hud.visible = in_canopy
	wind_meter.visible = in_canopy
	if not in_canopy:
		return
	var arrow := "→" if canopy_wind_strength > 2.0 else ("←" if canopy_wind_strength < -2.0 else "·")
	wind_hud.text = "ANGIN %s" % arrow
	wind_meter.value = absf(canopy_wind_strength) / 42.0 * 100.0

func _refresh_hud() -> void:
	if not is_instance_valid(player):
		return
	hud.text = "ARVEN  ·  BAB I / EP 01"
	health_hud.text = "HP %d/%d  ·  KOIN %d" % [player.health, player.max_health, coins]
	objective_hud.text = "SEGEL %d/9  ·  TEMUAN %d/4" % [fragments_collected, _count_discovered_landmarks()]
	if level_notice_time > 0.0:
		progress_hud.text = level_notice
	else:
		progress_hud.text = "LVL %d  ·  XP %d/%d  ·  POIN %d" % [progression.level, progression.experience, progression.experience_to_next(), progression.skill_points]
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
		if is_instance_valid(wind_hud):
			wind_hud.visible = false
			wind_meter.visible = false
		return
	player.environmental_wind = Vector2.ZERO
	var gust_phase := float(Time.get_ticks_msec()) * 0.00125
	canopy_wind_strength = sin(gust_phase) * 42.0
	_update_wind_hud()
	living_forest.set("wind_strength", canopy_wind_strength)
	canopy_lift.position.y = 150.0 - (canopy_wind_strength / 42.0) * 27.0
	var branch_phase := sin(gust_phase - 0.95)
	canopy_swing_platform.position = Vector2(1415.0 + sin(gust_phase * 0.7) * 8.0, 128.0 - branch_phase * 16.0)
	_update_falling_root_shelf(_delta)
	if player.global_position.x >= 1320.0 and player.global_position.x <= 1810.0 and player.global_position.y >= 70.0 and player.global_position.y <= 205.0 and not player.is_on_floor():
		player.environmental_wind.x = canopy_wind_strength
	if is_instance_valid(interact_control):
		interact_control.visible = not root_gate_open and player.global_position.distance_to(root_switch_position) <= 58.0
	for item in items:
		if not item["taken"] and player.global_position.distance_to(Vector2(item["x"], item["y"])) < 24.0:
			item["taken"] = true
			save_manager.collect_fragment(int(item["id"]))
			coins += 1
			fragments_collected += 1
			progression.grant_experience(10)
			_save_progression()
			_refresh_hud()
	for landmark in landmarks:
		if not bool(landmark["discovered"]) and player.global_position.distance_to(Vector2(float(landmark["x"]), float(landmark["y"]))) < 34.0:
			landmark["discovered"] = true
			if save_manager.discover_landmark(str(landmark["id"])):
				if str(landmark["id"]) == "canopy_archive" and is_instance_valid(secret_altar_visual):
					secret_altar_visual.visible = false
				progression.grant_experience(18)
				_save_progression()
				level_notice = "LOKASI DITEMUKAN  ·  " + str(landmark["title"]).to_upper()
				level_notice_time = 3.0
				_refresh_hud()
	for checkpoint_position in CHECKPOINTS:
		if player.global_position.x >= float(checkpoint_position) and checkpoint < float(checkpoint_position):
			checkpoint = float(checkpoint_position)
			save_manager.save_checkpoint(checkpoint)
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
	save_manager.save_coins(coins)
	save_manager.clear_episode(1, 1)
	results.get_node("VBoxContainer/Summary").text = "Arven melewati gerbang luar. Koin: %d · Fragmen: %d/9.\nJalan menuju Hutan Goblin terbuka." % [coins, fragments_collected]
	results.visible = true
	_set_gameplay_controls(false)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_pause()

func _draw() -> void:
	_draw_city()
	_draw_ground()
	_draw_canopy_wind()
	_draw_collectibles()
	_draw_landmark_signals()
	_draw_checkpoint_markers()
	_draw_boss_health()
	if slash_time > 0.0 and is_instance_valid(player):
		var origin := player.global_position + Vector2(player.facing * 23.0, -6.0)
		draw_arc(origin, 29.0, -0.85 if player.facing > 0 else 2.1, 0.85 if player.facing > 0 else 4.2, 18, Color("#86dcff"), 3.0, true)

func _draw_checkpoint_markers() -> void:
	for checkpoint_position in CHECKPOINTS:
		var marker_x := float(checkpoint_position)
		var active := checkpoint >= marker_x
		var base := Vector2(marker_x, GROUND_Y - 2.0)
		var glow := Color("#e8c978", 0.24) if active else Color("#6f8290", 0.12)
		var stone := Color("#c7a66a") if active else Color("#65717a")
		draw_circle(base + Vector2(0.0, -24.0), 15.0, glow)
		draw_rect(Rect2(base + Vector2(-3.0, -34.0), Vector2(6.0, 32.0)), stone)
		draw_colored_polygon(PackedVector2Array([
			base + Vector2(-8.0, -34.0), base + Vector2(0.0, -45.0),
			base + Vector2(8.0, -34.0), base + Vector2(0.0, -27.0)
		]), Color("#f3d58d") if active else Color("#91a0a8"))

func _draw_boss_health() -> void:
	if not is_instance_valid(region_boss) or region_boss.health <= 0:
		return
	var bar_position := region_boss.global_position + Vector2(-30.0, -48.0)
	draw_rect(Rect2(bar_position, Vector2(60.0, 6.0)), Color("#18212b"))
	draw_rect(Rect2(bar_position + Vector2(1.0, 1.0), Vector2(58.0, 4.0)), Color("#593b43"))
	var fill_width := 56.0 * clampf(float(region_boss.health) / 140.0, 0.0, 1.0)
	draw_rect(Rect2(bar_position + Vector2(2.0, 2.0), Vector2(fill_width, 2.0)), Color("#d66e63"))

func _draw_city() -> void:
	var skyline := [
		[0.0, 126.0, 104.0], [122.0, 98.0, 86.0], [228.0, 138.0, 112.0],
		[365.0, 82.0, 104.0], [492.0, 116.0, 94.0]
	]
	var wall_colors := [Color("#35404b"), Color("#41424a"), Color("#4b4140"), Color("#3c4a50")]
	for index in range(skyline.size()):
		var building: Array = skyline[index]
		var x := float(building[0])
		var top := float(building[1])
		var width := float(building[2])
		var shade: Color = wall_colors[index % wall_colors.size()]
		draw_rect(Rect2(x, top, width, 230.0 - top), shade)
		draw_rect(Rect2(x - 3.0, top - 4.0, width + 6.0, 4.0), Color("#697078"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 5.0, top), Vector2(x + width * 0.5, top - 17.0),
			Vector2(x + width + 5.0, top)
		]), Color("#68564f"))
		for row in range(2, int((230.0 - top) / 18.0)):
			for column in range(1, int(width / 22.0)):
				var window_x := x + float(column) * 18.0
				var window_y := top + float(row) * 15.0
				draw_rect(Rect2(window_x, window_y, 5.0, 7.0), Color("#d5b27b", 0.48))
	for x in [74.0, 318.0, 492.0]:
		draw_rect(Rect2(x, 170.0, 4.0, 60.0), Color("#292f38"))
		draw_circle(Vector2(x + 2.0, 166.0), 5.0, Color("#d4a875", 0.72))

func _draw_ground() -> void:
	draw_rect(Rect2(0, GROUND_Y, 1260, 40), Color("#342d31"))
	draw_rect(Rect2(1260, GROUND_Y, WORLD_WIDTH - 1260, 40), Color("#29392d"))
	draw_rect(Rect2(0, GROUND_Y, 1260, 7), Color("#6f7850"))
	draw_rect(Rect2(1260, GROUND_Y, WORLD_WIDTH - 1260, 7), Color("#72834f"))
	for x in range(0, int(WORLD_WIDTH), 32):
		var forest_floor := x >= 1260
		var tile_color := Color("#405039") if forest_floor and (x / 32) % 2 == 0 else Color("#35452f") if forest_floor else Color("#51413a") if (x / 32) % 2 == 0 else Color("#493a35")
		var seam_color := Color("#84915a") if forest_floor else Color("#80664d")
		draw_rect(Rect2(x, GROUND_Y + 8, 30, 22), tile_color)
		draw_line(Vector2(x, GROUND_Y + 8), Vector2(x + 30, GROUND_Y + 8), seam_color, 1.0)
	for platform in _route_platforms():
		draw_rect(Rect2(platform[0] - platform[2] * 0.5, platform[1] - 7.0, platform[2], 14), Color("#493a39"))
		draw_rect(Rect2(platform[0] - platform[2] * 0.5, platform[1] - 7.0, platform[2], 4), Color("#b18b5b"))
	for platform in _canopy_branch_platforms():
		var left_edge: float = platform[0] - platform[2] * 0.5
		var top_edge: float = platform[1] - 6.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(left_edge, top_edge + 3.0),
			Vector2(left_edge + 7.0, top_edge),
			Vector2(left_edge + platform[2] - 5.0, top_edge),
			Vector2(left_edge + platform[2], top_edge + 4.0),
			Vector2(left_edge + platform[2] - 4.0, top_edge + 12.0),
			Vector2(left_edge + 5.0, top_edge + 12.0)
		]), Color("#46513c"))
		draw_line(Vector2(left_edge + 5.0, top_edge + 2.0), Vector2(left_edge + platform[2] - 5.0, top_edge + 2.0), Color("#a0a66b"), 2.0)
		draw_line(Vector2(left_edge + platform[2] * 0.5 - 4.0, top_edge + 5.0), Vector2(left_edge + platform[2] * 0.5 + 2.0, top_edge + 10.0), Color("#776b4c"), 1.0)
	for obstacle in _route_obstacles():
		_draw_route_obstacle(obstacle)
	var flicker_clock := float(Time.get_ticks_msec()) * 0.012
	for x in [330.0, 760.0, 1170.0, 1510.0, 1930.0]:
		draw_rect(Rect2(x, 166, 5, 63), Color("#5d483b"))
		draw_rect(Rect2(x - 7, 160, 19, 7), Color("#9a784c"))
		var flicker := sin(flicker_clock + x * 0.07)
		var flame_height := 14.0 + flicker * 2.2
		draw_circle(Vector2(x + 2.5, 151.0), 8.0 + flicker * 1.1, Color(1.0, 0.62, 0.24, 0.10))
		var flame := PackedVector2Array([
			Vector2(x - 3.0, 160.0), Vector2(x - 4.0 + flicker, 160.0 - flame_height * 0.55),
			Vector2(x + 1.0, 160.0 - flame_height), Vector2(x + 6.0 - flicker, 160.0 - flame_height * 0.48),
			Vector2(x + 7.0, 160.0)
		])
		draw_colored_polygon(flame, Color("#e4a94f"))
		draw_circle(Vector2(x + 2.0, 154.0 - flicker * 0.35), 2.6, Color("#fff0b2"))


func _draw_route_obstacle(obstacle: Array) -> void:
	var center_x := float(obstacle[0])
	var top_y := float(obstacle[1])
	var width := float(obstacle[2])
	var height := float(obstacle[3])
	var bounds := Rect2(center_x - width * 0.5, top_y, width, height)
	var body_color := Color("#4c5155")
	var cap_color := Color("#8d9a9b")
	var seam_color := Color("#303a40")
	if center_x < 560.0:
		body_color = Color("#55505a")
		cap_color = Color("#b0a0a0")
		seam_color = Color("#383744")
	elif center_x < 1120.0:
		body_color = Color("#514638")
		cap_color = Color("#8b9a61")
		seam_color = Color("#342f2b")
	elif center_x < 1680.0:
		body_color = Color("#365b58")
		cap_color = Color("#8bc4ad")
		seam_color = Color("#203c40")
	else:
		body_color = Color("#515b70")
		cap_color = Color("#bdc8d5")
		seam_color = Color("#303d55")
	if center_x < 560.0:
		draw_colored_polygon(PackedVector2Array([
			Vector2(bounds.position.x, bounds.end.y), Vector2(bounds.position.x, top_y + 8.0),
			Vector2(center_x - width * 0.22, top_y), Vector2(center_x + width * 0.24, top_y + 4.0),
			Vector2(bounds.end.x, top_y + 10.0), Vector2(bounds.end.x, bounds.end.y)
		]), body_color)
	elif center_x < 1120.0:
		draw_colored_polygon(PackedVector2Array([
			Vector2(bounds.position.x, bounds.end.y), Vector2(bounds.position.x + 3.0, top_y + 9.0),
			Vector2(center_x - 5.0, top_y), Vector2(center_x + 4.0, top_y + 8.0),
			Vector2(bounds.end.x, top_y + 5.0), Vector2(bounds.end.x - 2.0, bounds.end.y)
		]), body_color)
		draw_line(Vector2(center_x, top_y + 8.0), Vector2(center_x + 10.0, top_y - 4.0), cap_color, 2.0)
	elif center_x < 1680.0:
		draw_colored_polygon(PackedVector2Array([
			Vector2(center_x, top_y), Vector2(bounds.end.x - 5.0, top_y + height * 0.45),
			Vector2(center_x + 3.0, bounds.end.y), Vector2(bounds.position.x + 4.0, top_y + height * 0.55)
		]), body_color)
		draw_line(Vector2(center_x, top_y + 4.0), Vector2(center_x, bounds.end.y - 5.0), cap_color, 2.0)
	else:
		draw_colored_polygon(PackedVector2Array([
			Vector2(center_x, top_y), Vector2(bounds.end.x, top_y + height * 0.38),
			Vector2(center_x + width * 0.25, bounds.end.y), Vector2(bounds.position.x, top_y + height * 0.62)
		]), body_color)
		draw_line(Vector2(center_x, top_y + 7.0), Vector2(center_x, bounds.end.y - 7.0), cap_color, 1.5)
	draw_rect(Rect2(bounds.position.x + 2.0, bounds.position.y + height - 4.0, width - 4.0, 4.0), seam_color)
	draw_line(bounds.position + Vector2(4.0, 10.0), bounds.position + Vector2(width * 0.42, height * 0.42), seam_color, 2.0)
	draw_line(bounds.position + Vector2(width * 0.42, height * 0.42), bounds.position + Vector2(width - 5.0, height - 7.0), seam_color, 1.5)
	if center_x >= 1120.0 and center_x < 1680.0:
		draw_colored_polygon(PackedVector2Array([
			Vector2(center_x, top_y - 7.0), Vector2(center_x + 5.0, top_y),
			Vector2(center_x, top_y + 4.0), Vector2(center_x - 5.0, top_y)
		]), Color("#b1e4cb", 0.82))
	elif center_x >= 1680.0:
		draw_line(Vector2(center_x, top_y + 8.0), Vector2(center_x, top_y + height - 8.0), Color("#d8e2e9", 0.8), 1.0)


func _draw_canopy_wind() -> void:
	var clock := float(Time.get_ticks_msec()) * 0.001
	var direction := signf(canopy_wind_strength)
	if absf(canopy_wind_strength) < 6.0:
		direction = 0.0
	for index in range(8):
		var travel := fposmod(clock * (52.0 + float(index % 3) * 13.0) + float(index) * 43.0, 300.0)
		var x := 1510.0 + (travel if direction >= 0.0 else 300.0 - travel)
		var y := 88.0 + float((index * 29) % 112) + sin(clock * 2.1 + float(index)) * 5.0
		var length := 15.0 + float(index % 3) * 5.0
		var alpha := 0.10 + absf(canopy_wind_strength) / 42.0 * 0.2
		var wind_color := Color(0.72, 0.84, 0.67, alpha)
		var end_x := x + direction * length
		draw_line(Vector2(x, y), Vector2(x + direction * length * 0.55, y - 2.0), wind_color, 1.2)
		draw_line(Vector2(x + direction * length * 0.55, y - 2.0), Vector2(end_x, y + 1.0), wind_color, 1.0)
		if index % 2 == 0 and direction != 0.0:
			var leaf := PackedVector2Array([
				Vector2(end_x, y + 1.0),
				Vector2(end_x + direction * 4.0, y - 1.5),
				Vector2(end_x + direction * 6.0, y + 2.0)
			])
			draw_colored_polygon(leaf, Color(0.68, 0.78, 0.49, alpha + 0.08))


func _draw_collectibles() -> void:
	for item in items:
		if item["taken"]:
			continue
		var point := Vector2(item["x"], item["y"] + sin(Time.get_ticks_msec() * 0.004) * 2.0)
		draw_colored_polygon(PackedVector2Array([point + Vector2(0, -7), point + Vector2(6, 0), point + Vector2(0, 7), point + Vector2(-6, 0)]), Color("#f3d26f"))
		draw_rect(Rect2(point.x - 1, point.y - 4, 2, 8), Color("#fff0b0"))

func _draw_landmark_signals() -> void:
	var clock := float(Time.get_ticks_msec()) * 0.002
	for landmark in landmarks:
		if bool(landmark["discovered"]):
			continue
		var point := Vector2(float(landmark["x"]), float(landmark["y"]) - 27.0)
		var pulse := 1.0 + sin(clock + float(landmark["x"]) * 0.01) * 0.18
		draw_arc(point, 8.0 * pulse, 0.0, TAU, 16, Color(0.91, 0.78, 0.46, 0.52), 1.2, true)
		draw_circle(point, 2.2, Color(0.96, 0.84, 0.58, 0.82))
