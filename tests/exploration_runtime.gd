extends SceneTree

const SAVE_SCRIPT = preload("res://scripts/save_manager.gd")

func _initialize() -> void:
	var test_path := "user://exploration-runtime-test.json"
	var first = SAVE_SCRIPT.new()
	first.save_path = test_path
	first.data["discoveries"] = []
	first.data["fragments"] = []
	first.data["checkpoint_x"] = 90.0

	assert(first.discover_landmark("old_root_gate"))
	assert(first.has_discovery("old_root_gate"))
	assert(not first.discover_landmark("old_root_gate"))

	first.collect_fragment(4)
	first.collect_fragment(4)
	assert(first.has_fragment(4))
	assert(first.data["fragments"].size() == 1)

	first.save_checkpoint(1450.0)
	first.save_checkpoint(820.0)
	assert(is_equal_approx(float(first.data["checkpoint_x"]), 1450.0))

	var restored = SAVE_SCRIPT.new()
	restored.save_path = test_path
	restored.load_save()
	assert(restored.has_discovery("old_root_gate"))
	assert(restored.data["discoveries"].size() == 1)
	assert(restored.has_fragment(4))
	assert(restored.data["fragments"].size() == 1)
	assert(is_equal_approx(float(restored.data["checkpoint_x"]), 1450.0))

	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("PASS: discoveries, fragments, and forward-only checkpoints persist across save reload")
	quit()
