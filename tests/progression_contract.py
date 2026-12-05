from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
game = (ROOT / "scripts/game.gd").read_text(encoding="utf-8")
player = (ROOT / "scripts/player.gd").read_text(encoding="utf-8")
enemy = (ROOT / "scripts/enemy.gd").read_text(encoding="utf-8")
progression = (ROOT / "scripts/progression.gd").read_text(encoding="utf-8")
save_manager = (ROOT / "scripts/save_manager.gd").read_text(encoding="utf-8")

checks = {
    "progression module is connected": 'preload("res://scripts/progression.gd")' in game,
    "XP thresholds scale with level": "return 60 + ((level - 1) * 35)" in progression,
    "normal enemies award XP": "progression.grant_experience(60 if defeated_enemy.is_boss else 12)" in game,
    "boss grants a larger reward": "coins += 24 if defeated_enemy.is_boss else 4" in game,
    "level-up applies saved health and movement growth": "player.max_health = progression.get_max_health()" in game and "player.run_speed = progression.get_run_speed()" in game,
    "player damage uses upgraded attack stat": "enemy.receive_hit(player.attack_damage)" in game,
    "progression is serialized": '"progression": {"level": 1, "experience": 0}' in save_manager and '"experience": experience' in progression,
    "boss gates episode completion": "if boss_defeated:" in game and "Penjaga Gorgul masih menguasai gerbang" in game,
    "boss encounter uses boss AI": "enemy.is_boss = true" in game and "enemy.health = 140" in game,
    "defeat restores current max health": "player.health = player.max_health" in game,
    "player has scalable stats": "var max_health := 100" in player and "var attack_damage := 18" in player,
    "starting a new run restores saved progression": "progression.reset()" not in game and "player.max_health = progression.get_max_health()" in game and "player.run_speed = progression.get_run_speed()" in game,
    "jump input has a short buffer": "jump_buffer = 0.13" in player and "jump_buffer > 0.0 and coyote_time > 0.0" in player,
    "dash cooldown is frame-driven": "dash_cooldown = maxf(0.0, dash_cooldown - delta)" in player,
    "landing has a visual impact response": "landing_time = 0.15" in player and "elif landing_time > 0.0:" in player and "1.0 - impact" in player,
    "player attack animation uses a frame timer": "attack_time = maxf(0.0, attack_time - delta)" in player and "attack_time = 0.22" in player and "ATTACK_READY_TEXTURE" in player and "ATTACK_FOLLOW_TEXTURE" in player,
    "enemy telegraphs attacks before damage": "BrainState.WINDUP" in enemy and 'var windup := 0.32 if is_boss else (0.34 if creature_kind == "slime" else 0.18)' in enemy and "windup_duration = maxf(duration, 0.01)" in enemy and "func _perform_attack()" in enemy,
    "enemy hit reactions apply stun and flash": "BrainState.STAGGER" in enemy and "hit_flash = 0.12" in enemy and 'stagger_duration = 0.20 if is_boss else (0.22 if creature_kind == "slime" else 0.15)' in enemy and "var recoil_speed :=" in enemy,
    "enemies patrol outside aggro range": "patrol_half_width := 52.0" in enemy and "var patrol_target := home_x + direction * patrol_half_width" in enemy and "_patrol(delta)" in enemy,
    "boss escalates at low health": "if is_boss and health <= 50:" in enemy and "18 if is_boss and phase_two" in enemy,
    "level-ups award a spendable skill point": "skill_points += 1" in progression and "var skill_points: int = 0" in progression,
    "vitality upgrades max health": "vitality_rank * 15" in progression and "get_max_health()" in progression,
    "agility upgrades movement speed": "agility_rank * 3.0" in progression and "get_run_speed()" in progression and "axis * run_speed" in player,
    "skill ranks persist in save data": '"vitality_rank": vitality_rank' in progression and '"agility_rank": agility_rank' in progression,
    "progression has a visible XP bar": "xp_bar = ColorRect.new()" in game and "xp_bar_fill.size.x = 132.0 * clampf(xp_ratio, 0.0, 1.0)" in game,
    "player can open a skill allocation panel": "_open_progression" in game and "_spend_progression_point" in game,
    "exploration fragments grant persistent XP": "progression.grant_experience(10)" in game and "fragments_collected += 1" in game and "_save_progression()" in game,
    "exploration objective is visible": '"SEGEL %d/9  ·  TEMUAN %d/4"' in game and "objective_hud" in game,
    "fragments restore from persistent IDs": '"id": 7' in game and "save_manager.has_fragment(int(item[\"id\"]))" in game,
    "collected fragments are persisted once": "save_manager.collect_fragment(int(item[\"id\"]))" in game and "func collect_fragment(fragment_id: int)" in save_manager,
    "checkpoint is persisted and restored": "save_manager.save_checkpoint(checkpoint)" in game and 'data.get("checkpoint_x", 90.0)' in game,
    "coins persist across story restarts": 'coins = int(save_manager.data.get("coins", 0))' in game and "save_manager.save_coins(coins)" in game,
}
failed = [name for name, passed in checks.items() if not passed]
for name, passed in checks.items():
    print(("PASS" if passed else "FAIL") + ": " + name)
assert not failed, "Game contract failed: " + ", ".join(failed)
print(f"PASS: {len(checks)} game contracts")

assert "window/handheld/orientation=0" in (ROOT / "project.godot").read_text(encoding="utf-8"), "Android should launch in landscape for the 16:9 game viewport"
assert "GORGUL  ·  PENJAGA GERBANG" in game, "Boss encounter should have an in-range nameplate"
