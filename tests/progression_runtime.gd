extends SceneTree

var failures := 0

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
	var save_manager = Node.new()
	save_manager.set_script(load("res://scripts/save_manager.gd"))
	save_manager.save_path = "user://lsa_test_save_v2.json"
	save_manager.collect_fragment(3)
	_check(save_manager.has_fragment(3), "fragment is recorded once")
	save_manager.collect_fragment(3)
	_check(save_manager.data["fragments"].size() == 1, "duplicate fragment collection is ignored")
	save_manager.save_coins(4)
	_check(save_manager.discover_landmark("ancient_oak"), "first landmark discovery is recorded")
	_check(not save_manager.discover_landmark("ancient_oak"), "duplicate landmark discovery is ignored")
	_check(save_manager.data["coins"] == 4, "coin balance is persisted on collection")
	save_manager.save_checkpoint(820.0)
	save_manager.save_checkpoint(400.0)
	_check(save_manager.data["checkpoint_x"] == 820.0, "checkpoint never moves backwards")
	var malformed_file := FileAccess.open(save_manager.save_path, FileAccess.WRITE)
	malformed_file.store_string(JSON.stringify({"version": 2, "fragments": [3, 3, -1, "bad", 1], "discoveries": ["ancient_oak", "", 4, "ancient_oak"], "coins": 4, "checkpoint_x": 820.0}))
	malformed_file.close()
	var restored_save = Node.new()
	restored_save.set_script(load("res://scripts/save_manager.gd"))
	restored_save.save_path = "user://lsa_test_save_v2.json"
	restored_save.load_save()
	_check(restored_save.has_fragment(3), "fragment survives save reload")
	_check(restored_save.data["coins"] == 4, "coins survive save reload")
	_check(restored_save.data["discoveries"] == ["ancient_oak"], "valid discoveries survive reload and malformed IDs are discarded")
	_check(restored_save.data["checkpoint_x"] == 820.0, "checkpoint survives save reload")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://lsa_test_save_v2.json"))
	if failures > 0:
		push_error("FAIL: %d progression runtime checks" % failures)
		quit(1)
	else:
		print("PASS: progression and save runtime suite")
		quit(0)

func _check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
	else:
		print("PASS: " + description)
