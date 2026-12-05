from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
save = (ROOT / "scripts/save_manager.gd").read_text(encoding="utf-8")
forest = (ROOT / "scripts/living_forest.gd").read_text(encoding="utf-8")

for landmark_id in ("old_root_gate", "moss_archive", "canopy_archive", "moonwell"):
    assert f'"id": "{landmark_id}"' in game, f"Missing landmark: {landmark_id}"
    assert f'has_discovery("{landmark_id}")' in game, f"Landmark restore missing: {landmark_id}"

assert '"discoveries": []' in save
assert 'if not data["discoveries"] is Array:' in save
assert "func has_discovery(discovery_id: String) -> bool:" in save
assert "func discover_landmark(discovery_id: String) -> bool:" in save
assert "if discovery_id.is_empty() or has_discovery(discovery_id):" in save
assert 'data["discoveries"].append(discovery_id)' in save
assert "save_manager.discover_landmark(str(landmark[\"id\"]))" in game
assert "progression.grant_experience(18)" in game
assert "_count_discovered_landmarks()" in game
assert '"SEGEL %d/9  ·  TEMUAN %d/4"' in game
assert "func _draw_landmark_signals() -> void:" in game
assert "const FOREST_PROPS" not in forest
assert "func _build_understory() -> void:" in forest
assert "var swaying_plants: Array[Node2D] = []" in forest
assert "Tree silhouettes remain the unmodified CC0 Karisori source layers above." in forest

assert '"checkpoint_x": 90.0' in save
assert "func save_checkpoint(position_x: float) -> void:" in save
assert "if next_checkpoint <= float(data[\"checkpoint_x\"]):" in save
assert "func collect_fragment(fragment_id: int) -> void:" in save
assert "if fragment_id < 0 or has_fragment(fragment_id):" in save
assert "checkpoint = float(save_manager.data.get(\"checkpoint_x\", 90.0))" in game
assert "const CHECKPOINT_RESPAWN_Y := GROUND_Y - 25.0" in game
assert game.count("player.position = Vector2(checkpoint, CHECKPOINT_RESPAWN_Y)") == 2
assert '"root_gate_open": false' in save
assert "func is_root_gate_open() -> bool:" in save
assert "func unlock_root_gate() -> bool:" in save
assert "if is_root_gate_open():" in save
assert "save_manager.is_root_gate_open()" in game
assert "func _build_root_gate() -> void:" in game
assert "func _activate_root_switch() -> void:" in game
assert "root_gate_collision.set_deferred(\"disabled\", true)" in game
assert "interact_control.visible = not root_gate_open" in game

assert "var root_switch_visual: Node2D" in game
assert 'root_switch_visual.name = "RootRuneSwitchVisual"' in game
assert 'rune_mark.color = Color("#e5ca7c")' in game
assert "root_switch_visual.visible = false" in game
assert 'opening.tween_property(root_gate_visual, "position:y"' in game
assert 'opening.tween_property(root_gate_visual, "scale"' in game
assert 'root_gate_visual.name = "AncientRootGateVisual"' in game



assert '{"id": 8, "x": 1650.0, "y": 82.0, "taken": save_manager.has_fragment(8)}' in game
assert '"SEGEL %d/9  ·  TEMUAN %d/4"' in game
assert "func _build_secret_canopy_route() -> void:" in game
assert 'secret_altar_visual.name = "CanopyArchiveAltar"' in game
assert 'altar_crystal.color = Color("#a9c58b")' in game
assert "secret_altar_visual.visible = not save_manager.has_discovery(\"canopy_archive\")" in game
assert 'str(landmark["id"]) == "canopy_archive"' in game
assert "secret_altar_visual.position = Vector2(1650.0, 90.0)" in game
assert "Vector2(0, -43)" in game
assert "altar_crystal.color = Color(\"#a9c58b\")" in game

assert "_build_spring_mushrooms()" in game
assert "func _build_spring_mushrooms() -> void:" in game
assert 'mushroom.name = "SpringMushroomVisual"' in game
assert 'cap.color = Color("#b56b55") if index == 0 else Color("#c28b59")' in game
assert 'spot.color = Color("#ead7a3")' in game
assert "func _on_spring_mushroom_body_entered(body: Node2D) -> void:" in game
assert "player.velocity.y = -390.0" in game
assert "bounce_zone.body_entered.connect(_on_spring_mushroom_body_entered)" in game
assert "bounce_zone.position = Vector2(placements[index].x, 222.0)" in game

assert "_build_canopy_lift()" in game
assert "func _build_canopy_lift() -> void:" in game
assert 'canopy_lift.name = "CanopyRootLift"' in game
assert "canopy_lift.sync_to_physics = true" in game
assert "lift_shape.size = Vector2(54.0, 10.0)" in game
assert "player.environmental_wind = Vector2.ZERO" in game
assert "canopy_wind_strength = sin(gust_phase) * 42.0" in game
assert "canopy_lift.position.y = 150.0 - (canopy_wind_strength / 42.0) * 27.0" in game
assert "_build_windborne_branch_platform()" in game
assert "func _build_windborne_branch_platform() -> void:" in game
assert 'canopy_swing_platform.name = "WindborneBranchPlatform"' in game
assert "canopy_swing_platform.sync_to_physics = true" in game
assert "branch_shape.size = Vector2(48.0, 8.0)" in game
assert "var branch_phase := sin(gust_phase - 0.95)" in game
assert "canopy_swing_platform.position = Vector2(1415.0 + sin(gust_phase * 0.7) * 8.0, 128.0 - branch_phase * 16.0)" in game
assert "player.environmental_wind.x = canopy_wind_strength" in game
assert "var direction := signf(canopy_wind_strength)" in game
assert "player.global_position.x >= 1320.0 and player.global_position.x <= 1810.0" in game
assert "var environmental_wind := Vector2.ZERO" in (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
assert "axis * run_speed + environmental_wind.x" in (ROOT / "scripts/player.gd").read_text(encoding="utf-8")


assert "_build_falling_root_shelf()" in game
assert 'falling_shelf_body.name = "CrackingRootShelf"' in game
assert "func _on_falling_shelf_body_entered(body: Node2D) -> void:" in game
assert 'falling_shelf_state = "warning"' in game
assert "falling_shelf_timer >= 0.55" in game
assert 'falling_shelf_state = "falling"' in game
assert 'falling_shelf_collision.set_deferred("disabled", true)' in game
assert "falling_shelf_timer >= 2.4" in game
assert 'falling_shelf_state = "ready"' in game
assert "_update_falling_root_shelf(_delta)" in game


assert "for platform in _canopy_branch_platforms():" in game
assert "func _canopy_branch_platforms() -> Array:" in game
assert "[975.0, 145.0, 68.0]" in game
assert "[1075.0, 112.0, 72.0]" in game
assert "[1180.0, 142.0, 70.0]" in game
assert "[1260.0, 126.0, 58.0]" in game
assert "draw_colored_polygon(PackedVector2Array([" in game

assert "_draw_canopy_wind()" in game
assert "func _draw_canopy_wind() -> void:" in game
assert "for index in range(8):" in game
assert "fposmod(clock * (52.0 + float(index % 3) * 13.0)" in game
assert "draw_colored_polygon(leaf" in game

assert "var swaying_plants: Array[Node2D] = []" in forest
assert "for index in range(swaying_plants.size()):" in forest
assert "plant.rotation = breeze * amplitude" in forest
assert "func _build_understory() -> void:" in forest
assert "swaying_plants.append(plant)" in forest

assert "var canopy_wind_strength := 0.0" in game
assert "canopy_wind_strength = sin(gust_phase) * 42.0" in game
assert "player.environmental_wind.x = canopy_wind_strength" in game
assert "var direction := signf(canopy_wind_strength)" in game
assert "end_x + direction * 6.0" in game

assert "var living_forest: Node2D" in game
assert 'living_forest.set("wind_strength", canopy_wind_strength)' in game
assert "var wind_strength := 0.0" in forest
assert "wind_strength * 0.12" in forest
assert "wind_strength * 0.2" in forest
assert "wind_strength / 42.0 * 0.35" in forest

assert "res://assets/aurelia_" not in game
assert "AURELIA_ENVIRONMENT" not in game
assert "AURELIA_FOREGROUND" not in game
assert "GradientTexture2D.new()" in game
assert 'logo.text = "AURELIA"' in game
assert "var skyline := [" in game

assert "func _update_wind_hud() -> void:" in game
assert "wind_hud.text = \"ANGIN %s\" % arrow" in game
assert "wind_meter_fill.size.x = 82.0 * clampf(absf(canopy_wind_strength) / 42.0, 0.0, 1.0)" in game
assert "wind_hud.visible = in_canopy" in game
assert "_update_wind_hud()" in game

assert "var forest_layers: Array[Sprite2D] = []" in forest
assert "forest_layers.append(layer)" in forest
assert "layer.position = origin + Vector2(" in forest
assert "wind_strength * wind_factor" in forest

print("PASS: persistent exploration, checkpoint restore, root gate, canopy route, spring mushrooms, moving root lift, and collapsing root shelf")
