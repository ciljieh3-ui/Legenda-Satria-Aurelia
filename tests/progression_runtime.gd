extends SceneTree

func _initialize() -> void:
	var progression = load("res://scripts/progression.gd").new()
	_check(progression.experience_to_next() == 60, "level 1 XP threshold")
	_check(progression.grant_experience(59) == 0, "partial XP does not level up")
	_check(progression.level == 1 and progression.experience == 59, "partial XP is retained")
	_check(progression.grant_experience(1) == 1, "threshold grants one level")
	_check(progression.level == 2 and progression.skill_points == 1, "level-up awards one skill point")
	_check(progression.get_max_health() == 105, "level adds five max health")
	_check(progression.spend_skill_point("vitality"), "vitality point can be spent")
	_check(progression.skill_points == 0 and progression.vitality_rank == 1, "vitality rank and points update")
	_check(progression.get_max_health() == 120, "vitality adds fifteen max health")
	_check(not progression.spend_skill_point("agility"), "cannot spend a point without points")
	progression.grant_experience(progression.experience_to_next())
	_check(progression.level == 3 and progression.skill_points == 1, "next level awards another point")
	_check(progression.spend_skill_point("agility"), "agility point can be spent")
	_check(progression.get_run_speed() == 121.0, "agility increases run speed")
	var saved: Dictionary = progression.to_dict()
	var restored = load("res://scripts/progression.gd").new()
	restored.load_from(saved)
	_check(restored.to_dict() == saved, "progression round-trips through save data")
	_check(not restored.spend_skill_point("unknown"), "unknown upgrade is rejected")
	print("PASS: progression runtime suite")
	quit(0)

func _check(condition: bool, description: String) -> void:
	if not condition:
		push_error("FAIL: " + description)
		quit(1)
	else:
		print("PASS: " + description)
