extends SceneTree

const SAVE_SCRIPT = preload("res://scripts/save_manager.gd")

func _initialize() -> void:
	var test_path := "user://exploration-runtime-test.json"
	var first = SAVE_SCRIPT.new()
	first.save_path = test_path
	first.data["discoveries"] = []
	first.data["fragments"] = []
	first.data["checkpoint_x"] = 90.0
	first.data["root_gate_open"] = false

	assert(first.discover_landmark("old_root_gate"))
	assert(first.has_discovery("old_root_gate"))
	assert(not first.discover_landmark("old_root_gate"))
	assert(first.discover_landmark("canopy_archive"))
	assert(not first.discover_landmark("canopy_archive"))
	assert(not first.is_root_gate_open())
	assert(first.unlock_root_gate())
	assert(first.is_root_gate_open())
	assert(not first.unlock_root_gate())

	first.collect_fragment(4)
	first.collect_fragment(8)
	first.collect_fragment(4)
	assert(first.has_fragment(4))
	assert(first.data["fragments"].size() == 2)

	first.save_checkpoint(1450.0)
	first.save_checkpoint(820.0)
	assert(is_equal_approx(float(first.data["checkpoint_x"]), 1450.0))

	var restored = SAVE_SCRIPT.new()
	restored.save_path = test_path
	restored.load_save()
	assert(restored.has_discovery("old_root_gate"))
	assert(restored.has_discovery("canopy_archive"))
	assert(restored.data["discoveries"].size() == 2)
	assert(restored.has_fragment(4))
	assert(restored.data["fragments"].size() == 2)
	assert(restored.has_fragment(8))
	assert(is_equal_approx(float(restored.data["checkpoint_x"]), 1450.0))
	assert(restored.is_root_gate_open())

	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("PASS: discoveries, secret canopy fragment, checkpoints, and root gate state persist across save reload")
	quit()
