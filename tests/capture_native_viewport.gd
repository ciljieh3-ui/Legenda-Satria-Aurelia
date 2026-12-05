extends SceneTree

func _initialize() -> void:
	root.content_scale_size = Vector2i(480, 270)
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
	scene.camera.position_smoothing_enabled = false
	scene.player.position = Vector2(1780.0, 170.0)
	scene.call("_finish_play")
	await process_frame
	await process_frame
	var image := root.get_viewport().get_texture().get_image()
	print("Viewport capture source: %dx%d; content scale: %s" % [image.get_width(), image.get_height(), str(root.content_scale_size)])
	if image.get_width() == 960 and image.get_height() == 540:
		image.resize(480, 270, Image.INTERPOLATE_NEAREST)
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
	print("PASS: captured gameplay at native 480x270 pixel scale: ", output_path)
	quit(0)
