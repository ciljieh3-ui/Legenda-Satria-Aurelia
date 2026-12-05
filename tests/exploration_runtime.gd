extends SceneTree

const SAVE_SCRIPT = preload("res://scripts/save_manager.gd")

var failures := 0

func _initialize() -> void:
	var test_path := "user://exploration-runtime-test.json"
	var first = SAVE_SCRIPT.new()
	first.save_path = test_path
	first.data["discoveries"] = []
	first.data["fragments"] = []
	first.data["checkpoint_x"] = 90.0
	first.data["root_gate_open"] = false

	_check(first.discover_landmark("old_root_gate"), "first root gate discovery")
	_check(first.has_discovery("old_root_gate"), "root gate discovery is recorded")
	_check(not first.discover_landmark("old_root_gate"), "duplicate root gate discovery is ignored")
	_check(first.discover_landmark("canopy_archive"), "canopy archive discovery")
	_check(not first.discover_landmark("canopy_archive"), "duplicate canopy archive discovery is ignored")
	_check(not first.is_root_gate_open(), "root gate starts closed")
	_check(first.unlock_root_gate(), "root gate unlocks once")
	_check(first.is_root_gate_open(), "root gate open state is recorded")
	_check(not first.unlock_root_gate(), "root gate cannot be unlocked twice")

	first.collect_fragment(4)
	first.collect_fragment(8)
	first.collect_fragment(4)
	_check(first.has_fragment(4), "first fragment recorded")
	_check(first.data["fragments"].size() == 2, "duplicate fragment ignored")

	first.save_checkpoint(1450.0)
	first.save_checkpoint(820.0)
	_check(is_equal_approx(float(first.data["checkpoint_x"]), 1450.0), "checkpoint never moves backwards")

	var restored = SAVE_SCRIPT.new()
	restored.save_path = test_path
	restored.load_save()
	_check(restored.has_discovery("old_root_gate"), "root gate discovery survives reload")
	_check(restored.has_discovery("canopy_archive"), "canopy discovery survives reload")
	_check(restored.data["discoveries"].size() == 2, "duplicate discoveries removed")
	_check(restored.has_fragment(4), "first fragment survives reload")
	_check(restored.data["fragments"].size() == 2, "fragment IDs normalized and deduplicated")
	_check(restored.has_fragment(8), "secret canopy fragment survives reload")
	_check(is_equal_approx(float(restored.data["checkpoint_x"]), 1450.0), "checkpoint survives reload")
	_check(restored.is_root_gate_open(), "root gate state survives reload")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	if failures > 0:
		push_error("FAIL: %d exploration runtime checks" % failures)
		quit(1)
	else:
		print("PASS: discoveries, secret canopy fragment, checkpoints, and root gate state persist across save reload")
		quit(0)

func _check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
	else:
		print("PASS: " + description)
