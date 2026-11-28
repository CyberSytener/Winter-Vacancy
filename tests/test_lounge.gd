extends SceneTree

func _initialize():
	call_deferred("check")

func click(at:Vector2):
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = at
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		root.push_input(e,true)
		await process_frame
		await process_frame

func capture(suffix:String):
	if DisplayServer.get_name() == "headless": return
	var prefix := OS.get_environment("WV_LOUNGE_PREVIEW")
	if prefix.is_empty(): return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(prefix+suffix+".png")

func check():
	var lounge = load("res://scenes/lounge.tscn").instantiate()
	root.add_child(lounge)
	current_scene = lounge
	await process_frame
	await capture("-room")
	await click(lounge.FIGURE.get_center())
	assert(lounge.talking)
	await capture("-talk")
	await click(lounge.options.get_child(0).get_global_rect().get_center())
	assert(lounge.acquainted)
	await click(lounge.options.get_child(2).get_global_rect().get_center())
	assert(not lounge.talking)
	await click(lounge.TEA.get_center())
	assert(lounge.tea_ready)
	await click(lounge.FIGURE.get_center())
	await click(lounge.options.get_child(2).get_global_rect().get_center())
	assert(lounge.served and not lounge.tea_ready)
	await click(lounge.options.get_child(2).get_global_rect().get_center())
	await click(lounge.EXIT.get_center())
	assert(current_scene.scene_file_path == "res://scenes/lobby.tscn")
	print("PASS: lounge greeting, conversation, tea delivery, lobby")
	quit()
