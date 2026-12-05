from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
environment = (ROOT / "scripts/level_environment.gd").read_text(encoding="utf-8")

assert 'preload("res://scripts/level_environment.gd")' in game
assert 'level_environment.name = "LevelEnvironmentZones"' in game
assert "level_environment.z_index = -3" in game
for zone in (
    "func _draw_ruined_outskirts()",
    "func _draw_rootwood_grove()",
    "func _draw_glimmer_marsh()",
    "func _draw_moonstone_approach()",
):
    assert zone in environment, f"Missing distinct level environment: {zone}"
assert "func _draw_route_obstacle(obstacle: Array)" in game
for palette in ("#55505a", "#514638", "#365b58", "#515b70"):
    assert palette in game, f"Missing obstacle region palette: {palette}"
assert "for obstacle in _route_obstacles():" in game
assert "draw_colored_polygon" in environment
assert "draw_arc" in environment
print("PASS: four distinct environment zones and region-specific obstacle visuals")
