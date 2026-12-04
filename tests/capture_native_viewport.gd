extends SceneTree

func _initialize() -> void:
	root.size = Vector2i(480, 270)
	call_deferred("_capture_native_scene")

func _capture_native_scene() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	scene.menu.visible = false
	scene.dialogue.visible = false
	scene.results.visible = false
	scene.call("_finish_play")
	await process_frame
	await process_frame
	var image := root.get_viewport().get_texture().get_image()
	if image.get_width() != 480 or image.get_height() != 270:
		push_error("Native viewport mismatch: %dx%d" % [image.get_width(), image.get_height()])
		quit(1)
		return
	var output_dir := ProjectSettings.globalize_path("res://build")
	DirAccess.make_dir_recursive_absolute(output_dir)
	var output_path := output_dir.path_join("native-gameplay-480x270.png")
	var error := image.save_png(output_path)
	if error != OK:
		push_error("Could not save native gameplay capture: %s" % error_string(error))
		quit(1)
		return
	print("PASS: captured running gameplay at 480x270: ", output_path)
	quit(0)
