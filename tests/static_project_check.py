from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
project = (ROOT / "project.godot").read_text(encoding="utf-8")
scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
backdrop = (ROOT / "scripts/parallax_backdrop.gd").read_text(encoding="utf-8")
player = (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
assert 'config/features=PackedStringArray("4.7", "GL Compatibility")' in project
assert 'run/main_scene="res://scenes/main.tscn"' in project
assert 'path="res://scripts/game.gd"' in scene
assert 'preload("res://assets/aurelia_environment.svg")' in game
assert 'draw_texture_rect(AURELIA_ENVIRONMENT, Rect2(0.0, 0.0, WORLD_WIDTH, 230.0), false)' in game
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
assert 'var moving := absf(velocity.x) > 12.0 and grounded' in player
assert 'var phase := animation_clock * 12.0' in player
assert 'var breath := sin(animation_clock * 2.4)' in player
assert 'sprite.scale = Vector2(1.0, 1.0 + breath * 0.018)' in player
assert 'sprite.position.y = -7.0 + sin(phase) * 1.15' in player
assert 'sprite.modulate = Color(1.0, 1.0, 1.0, 0.62)' in player
assert '_draw_mountain_chain()' in backdrop and '_draw_distant_spires()' in backdrop
assert (ROOT / "assets/aurelia_environment.svg").is_file()
assert (ROOT / "assets/goblin_forest_environment.svg").is_file()
assert (ROOT / "assets/goblin_forest_props.svg").is_file()
assert (ROOT / "assets/aurelia_foreground.svg").is_file()
assert (ROOT / "assets/goblin_forest_foreground.svg").is_file()
assert (ROOT / "assets/arven_run_alt.svg").is_file()
assert (ROOT / "assets/slime_move.svg").is_file()
assert (ROOT / "assets/goblin_run.svg").is_file()
assert (ROOT / "assets/gorgul_attack.svg").is_file()
for svg in (ROOT / "assets").glob("*.svg"):
    ET.parse(svg)
for script in (ROOT / "scripts").glob("*.gd"):
    text = script.read_text(encoding="utf-8")
    assert "TODO" not in text
print("PASS: project entry, SVG asset family, Aurelia scene integration, parallax layers and SVG XML")
