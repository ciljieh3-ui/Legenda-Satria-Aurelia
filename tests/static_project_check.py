from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
project = (ROOT / "project.godot").read_text(encoding="utf-8")
scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
backdrop = (ROOT / "scripts/parallax_backdrop.gd").read_text(encoding="utf-8")
player = (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
enemy = (ROOT / "scripts/enemy.gd").read_text(encoding="utf-8")

assert 'config/features=PackedStringArray("4.7", "GL Compatibility")' in project
assert 'window/handheld/orientation=0' in project
assert 'window/stretch/aspect="keep"' in project
assert 'run/main_scene="res://scenes/main.tscn"' in project
assert 'path="res://scripts/game.gd"' in scene
assert "var hud_panel: Panel" in game
assert "hud_panel.size = Vector2(150, 86)" in game
assert "hud_panel_style.bg_color = Color(0.035, 0.065, 0.095, 0.88)" in game
assert "progress_hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART" in game
assert 'hud.text = "ARVEN  ·  BAB I / EP 01"' in game
assert 'health_hud.text = "HP %d/%d  ·  KOIN %d"' in game
assert "wind_meter.position = Vector2(239, 33)" in game
assert "var xp_bar: ColorRect" in game and "var xp_bar_fill: ColorRect" in game
assert "var wind_meter: ColorRect" in game and "var wind_meter_fill: ColorRect" in game
assert "xp_bar_fill.size.x = 132.0 * clampf(xp_ratio, 0.0, 1.0)" in game
assert "wind_meter_fill.size.x = 82.0 * clampf(absf(canopy_wind_strength) / 42.0, 0.0, 1.0)" in game
assert "xp_bar = ProgressBar.new()" not in game
assert "wind_meter = ProgressBar.new()" not in game
assert "boss_hud.size = Vector2(196, 15)" in game
assert "func _route_platforms() -> Array:" in game
assert "func _route_obstacles() -> Array:" in game
assert "const CHECKPOINTS := [820.0, 1450.0]" in game
assert "for checkpoint_position in CHECKPOINTS:" in game
assert "save_manager.save_coins(coins)" in game
assert "func _draw_checkpoint_markers() -> void:" in game
assert "for obstacle in _route_obstacles():" in game
assert "[755.0, 174.0, 42.0, 56.0]" in game
assert "[1980.0, 176.0, 46.0, 54.0]" in game
assert "[2160.0, 178.0, 48.0, 52.0]" in game
assert game.count("_spawn_enemy(300.0, true)") == 2 and game.count("_spawn_enemy(430.0, false)") == 2
assert "[612.0, 91.0, 126.0]" not in game
assert "for x in [74.0, 318.0, 492.0]:" in game
assert 'Rect2(1260, GROUND_Y, WORLD_WIDTH - 1260, 40)' in game
assert 'hero_sprite.name = "Sprite2D"' in game
assert 'sprite.name = "Sprite2D"' in game
assert '_draw_city()' in game
assert "func _draw_gate(" not in game
assert "func _draw_market_stall(" not in game
assert "func _draw_roofed_building(" not in game
assert 'camera_x * 0.66' in backdrop
assert 'draw_set_transform(Vector2(-camera_x * 0.31, 0.0))' in backdrop
assert 'draw_set_transform(Vector2(-camera_x * 0.14, 0.0))' in backdrop
assert '_draw_horizon_haze()' in backdrop
assert 'queue_redraw()' in backdrop
assert 'fposmod(elapsed * 2.2' in backdrop

for contract in (
    "GROUND_ACCELERATION", "GROUND_FRICTION", "AIR_ACCELERATION", "DASH_ACCELERATION",
    "move_toward(velocity.x, facing * 340.0, DASH_ACCELERATION * delta)",
    "_update_visual(axis, delta)", "sprite.position.lerp(", "sprite.scale.lerp(", "lerp_angle(sprite.rotation, tilt,",
    "jump_buffer", "coyote_time", "landing_time", "attack_time",
    "func _update_visual(", "RUN_TEXTURE_ALT", "RUN_TEXTURE_THIRD", "JUMP_TEXTURE", "FALL_TEXTURE", "LAND_TEXTURE", "run_step", "run_frame", "ATTACK_READY_TEXTURE", "ATTACK_TEXTURE", "ATTACK_FOLLOW_TEXTURE",
):
    assert contract in player, f"Missing player movement/animation contract: {contract}"
assert 'const IDLE_TEXTURE = preload("res://assets/procedural/arven.svg")' in player
assert "const RUN_TEXTURE = IDLE_TEXTURE" in player
assert "const JUMP_TEXTURE = IDLE_TEXTURE" in player
assert "move_and_slide()" in player
assert "health_changed.emit(health)" in player
assert "sprite.texture = JUMP_TEXTURE" in player
assert "sprite.texture = FALL_TEXTURE" in player
assert "sprite.texture = LAND_TEXTURE" in player
assert "sprite.texture = ATTACK_READY_TEXTURE" in player
assert "progress < 0.72 else ATTACK_FOLLOW_TEXTURE" in player
assert "attacked.emit()" in player

for contract in (
    "enum BrainState", "PATROL", "CHASE", "WINDUP", "RECOVER", "STAGGER",
    "VERTICAL_TOLERANCE", "func _patrol(", "func _chase(",
    "func _perform_attack(", "func _update_visual(", "phase_two",
    "SLIME_MOVE_TEXTURE", "SLIME_MOVE_THIRD", "SLIME_ATTACK_TEXTURE", "SLIME_HIT_TEXTURE", "GOBLIN_MOVE_TEXTURE", "GOBLIN_MOVE_THIRD", "GOBLIN_ATTACK_TEXTURE", "GOBLIN_HIT_TEXTURE", "GORGUL_ATTACK_TEXTURE", "GORGUL_HIT_TEXTURE", "GORGUL_MOVE_TEXTURE", "GORGUL_MOVE_THIRD",
    "frame_step", "locomotion_frame", "idle_breath", "windup_duration", '8.4 if creature_kind == "slime" else (7.2 if creature_kind == "goblin" else 6.5)', "stagger_duration", "chase_multiplier",
):
    assert contract in enemy, f"Missing enemy AI/animation contract: {contract}"
assert 'const SLIME_BASE_TEXTURE = preload("res://assets/procedural/slime.svg")' in enemy
assert 'const GOBLIN_BASE_TEXTURE = preload("res://assets/procedural/goblin.svg")' in enemy
assert 'const GORGUL_BASE_TEXTURE = preload("res://assets/procedural/gorgul.svg")' in enemy
assert "const SLIME_MOVE_TEXTURE = SLIME_BASE_TEXTURE" in enemy
assert "const GOBLIN_MOVE_TEXTURE = GOBLIN_BASE_TEXTURE" in enemy
assert "const GORGUL_MOVE_TEXTURE = GORGUL_BASE_TEXTURE" in enemy
assert 'res://assets/procedural/arven.svg' in game
assert 'res://assets/procedural/gorgul.svg' in game
assert 'res://assets/procedural/slime.svg' in game
assert 'res://assets/procedural/goblin.svg' in game
assert 'sprite.texture = GORGUL_ATTACK_TEXTURE' in enemy
assert 'sprite.texture = GORGUL_MOVE_TEXTURE' in enemy
assert 'sprite.texture = GORGUL_MOVE_THIRD' in enemy
assert "sprite.texture = SLIME_ATTACK_TEXTURE" in enemy
assert "sprite.texture = GOBLIN_ATTACK_TEXTURE" in enemy
assert "sprite.texture = SLIME_HIT_TEXTURE if creature_kind == \"slime\"" in enemy
assert "target.take_damage(damage, global_position.x)" in enemy
assert "defeated.emit()" in enemy
assert "0.34 if creature_kind == \"slime\" else 0.18" in enemy
assert "6 if creature_kind == \"slime\" else 10" in enemy
assert "var flicker_clock :=" in game
assert "draw_colored_polygon(flame" in game

for asset in (
    "arven_idle.svg", "arven_run.svg", "arven_run_alt.svg", "arven_run_3.svg",
    "arven_jump.svg", "arven_fall.svg", "arven_land.svg", "arven_attack_ready.svg",
    "arven_attack.svg", "arven_attack_follow.svg",
    "slime.svg", "slime_move.svg", "slime_move_3.svg", "slime_attack.svg", "slime_hit.svg",
    "goblin.svg", "goblin_run.svg", "goblin_run_3.svg", "goblin_attack.svg", "goblin_hit.svg",
    "gorgul.svg", "gorgul_attack.svg", "gorgul_move_2.svg", "gorgul_move_3.svg", "gorgul_hit.svg",
):
    assert (ROOT / "assets" / asset).is_file(), f"Missing legacy character asset pending source migration: {asset}"

for procedural_asset in ("arven.svg", "slime.svg", "goblin.svg", "gorgul.svg"):
    assert (ROOT / "assets" / "procedural" / procedural_asset).is_file(), f"Missing procedural character art: {procedural_asset}"

for source_asset in (
    "woods_background_layer_1.png",
    "woods_background_layer_3.png",
    "woods_foreground_layer_6.png",
):
    assert (ROOT / "assets" / "source" / "karsiori" / source_asset).is_file(), f"Missing licensed source asset: {source_asset}"

for retired_ai_asset in (
    "aurelia_environment.svg", "aurelia_foreground.svg", "aurelia_sky.svg", "aurelia_logo.svg",
    "goblin_forest_environment.svg", "goblin_forest_foreground.svg", "goblin_forest_props.svg",
):
    assert not (ROOT / "assets" / retired_ai_asset).exists(), f"Confirmed AI artwork must stay removed: {retired_ai_asset}"

assert "res://assets/aurelia_" not in game
assert "AURELIA_ENVIRONMENT" not in game
assert "AURELIA_FOREGROUND" not in game
assert "GradientTexture2D.new()" in game
assert 'logo.text = "AURELIA"' in game
assert "var skyline := [" in game

for svg in (ROOT / "assets").glob("*.svg"):
    ET.parse(svg)
for script in (ROOT / "scripts").glob("*.gd"):
    source = script.read_text(encoding="utf-8")
    assert "TODO" not in source


assert 'preload("res://scripts/living_forest.gd")' in game
assert "living_forest.set_script(LIVING_FOREST_SCRIPT)" in game
save_manager = (ROOT / "scripts/save_manager.gd").read_text(encoding="utf-8")
assert "func save_coins(amount: int) -> void:" in save_manager
assert "var save_path := SAVE_PATH" in save_manager
assert "var valid_fragments: Array[int] = []" in save_manager
assert "var valid_discoveries: Array[String] = []" in save_manager
assert "func discover_landmark(discovery_id: String) -> bool:" in save_manager
living_forest = (ROOT / "scripts/living_forest.gd").read_text(encoding="utf-8")
for contract in (
    "func _build_forest_layers()", "func _build_understory()", "func _build_ambient_life()",
    "Sprite2D.new()", "Polygon2D.new()", "Line2D.new()",
    "MIDGROUND", "CANOPY", "FOREGROUND",
    "Vector2(x, -8.0)", "Color(\"#78916b\")", "Color(\"#405b48\")",
    "fly.position = origin + Vector2",
):
    assert contract in living_forest, f"Missing current forest scene contract: {contract}"

assert "FOREST_ENVIRONMENT" not in living_forest
assert "FOREST_FOREGROUND" not in living_forest
assert "for x in [1260.0, 1772.0]:" in living_forest
assert "func _build_stream()" not in living_forest
assert "AtlasTexture.new()" not in living_forest
assert "const FOREST_PROPS" not in living_forest
assert "root.points = PackedVector2Array" in living_forest
for contract in (
    "func _build_mist()", "func _build_ambient_life()",
    "Polygon2D.new()", "mist_bands.append(mist)",
):
    assert contract in living_forest, f"Missing forest environment contract: {contract}"

assert "landing_time = maxf(0.0, landing_time - delta)" in enemy
assert "if is_on_floor() and not was_on_floor:" in enemy
assert "landing_time = 0.12" in enemy
assert "landing_impact := 1.0 - landing_time / 0.12" in enemy
assert "squash.y *= 1.0 - landing_impact * 0.10" in enemy
assert "state != BrainState.WINDUP and state != BrainState.STAGGER" in enemy

print("PASS: project entry, SVG assets, environment integration, player movement/animation, enemy AI/animation contracts")
