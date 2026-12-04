extends SceneTree

const SAVE_SCRIPT = preload("res://scripts/save_manager.gd")

func _initialize() -> void:
	var test_path := "user://exploration-runtime-test.json"
	var first = SAVE_SCRIPT.new()
	first.save_path = test_path
	first.data["discoveries"] = []
	assert(first.discover_landmark("old_root_gate"))
	assert(first.has_discovery("old_root_gate"))
	assert(not first.discover_landmark("old_root_gate"))

	var restored = SAVE_SCRIPT.new()
	restored.save_path = test_path
	restored.load_save()
	assert(restored.has_discovery("old_root_gate"))
	assert(restored.data["discoveries"].size() == 1)

	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("PASS: landmark discovery persists across save reload and cannot be awarded twice")
	quit()
