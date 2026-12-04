from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
player = (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
progression = (ROOT / "scripts/progression.gd").read_text(encoding="utf-8")
save_manager = (ROOT / "scripts/save_manager.gd").read_text(encoding="utf-8")

checks = {
    "progression module is connected": 'preload("res://scripts/progression.gd")' in game,
    "XP thresholds scale with level": "return 60 + ((level - 1) * 35)" in progression,
    "normal enemies award XP": "progression.grant_experience(60 if defeated_enemy.is_boss else 12)" in game,
    "boss grants a larger reward": "coins += 24 if defeated_enemy.is_boss else 4" in game,
    "level-up improves player stats": "player.max_health += 5" in game and "player.attack_damage += 1" in game,
    "player damage uses upgraded attack stat": "enemy.receive_hit(player.attack_damage)" in game,
    "progression is serialized": '"progression": {"level": 1, "experience": 0}' in save_manager and '"experience": experience' in progression,
    "boss gates episode completion": "if boss_defeated:" in game and "Penjaga Gorgul masih menguasai gerbang" in game,
    "boss encounter uses boss AI": "enemy.is_boss = true" in game and "enemy.health = 140" in game,
    "defeat restores current max health": "player.health = player.max_health" in game,
    "player has scalable stats": "var max_health := 100" in player and "var attack_damage := 18" in player,
    "starting a new run preserves saved progression": "progression.reset()" not in game and "player.max_health = 100 + ((progression.level - 1) * 5)" in game and "player.attack_damage = 18 + (progression.level - 1)" in game,
}
failed = [name for name, passed in checks.items() if not passed]
for name, passed in checks.items():
    print(("PASS" if passed else "FAIL") + ": " + name)
assert not failed, "Progression contract failed: " + ", ".join(failed)
print(f"PASS: {len(checks)} progression contracts")

assert "window/handheld/orientation=0" in (ROOT / "project.godot").read_text(encoding="utf-8"), "Android should launch in landscape for the 16:9 game viewport"
assert "GORGUL  ·  PENJAGA GERBANG" in game, "Boss encounter should have an in-range nameplate"
