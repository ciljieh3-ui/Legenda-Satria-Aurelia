from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
project = (ROOT / "project.godot").read_text(encoding="utf-8")
scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
backdrop = (ROOT / "scripts/parallax_backdrop.gd").read_text(encoding="utf-8")
player = (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
assert 'func _draw_window(' in game
assert 'func _draw_masonry_seams(' in game
assert 'func _draw_banner(' in game
assert '_draw_masonry_seams(x + 7.0' in game
assert '_draw_banner(1164.0' in game
assert 'func _draw_citizens()' in game and 'func _draw_citizen(' in game
assert 'func _draw_market_stall(' in game
assert '_draw_market_stall(535.0' in game and '_draw_market_stall(1450.0' in game
assert game.count('_draw_citizen(') >= 4

assert 'config/features=PackedStringArray("4.7", "GL Compatibility")' in project
assert 'run/main_scene="res://scenes/main.tscn"' in project
assert 'path="res://scripts/game.gd"' in scene
assert 'res://assets/' in game
assert 'preload("res://scripts/parallax_backdrop.gd")' in game
assert 'parallax_backdrop.set_script(BACKDROP_SCRIPT)' in game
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
assert 'sprite.rotation = sin(animation_clock * 1.2) * 0.008' in player
assert 'sprite.position.y = -8.0 if run_frame == 0 else -6.0' in player
assert 'sprite.modulate = Color(1.0, 1.0, 1.0, 0.62)' in player
assert '_draw_mountain_chain()' in backdrop and '_draw_distant_spires()' in backdrop
assert not re.search(r'ATLAS_PNG|BG_SKY|BG_TOWN|lsa_world|house-a\.png|house-b\.png|house-c\.png', game)
for svg in (ROOT / "assets").glob("*.svg"):
    ET.parse(svg)
for script in (ROOT / "scripts").glob("*.gd"):
    text = script.read_text(encoding="utf-8")
    assert "TODO" not in text
print("PASS: project entry, scene references, parallax depth layers, and SVG XML are valid")
