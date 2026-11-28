extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func click(at: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = at
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
		await process_frame

func press_button(button: Button) -> void:
	await click(button.get_global_rect().get_center())

func capture(suffix: String) -> void:
	var prefix := OS.get_environment("WV_PREVIEW")
	if prefix.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(prefix + suffix + ".png")

func check_dialogue_layout(lobby: Node2D, prop: Rect2) -> void:
	var card: Rect2 = lobby.dialogue.get_global_rect()
	var paragraph: Rect2 = lobby.words.get_global_rect()
	var answer: Rect2 = lobby.response.get_global_rect()
	assert(card.encloses(answer))
	assert(answer.position.y - paragraph.end.y <= 12)
	assert(card.end.y <= lobby.board.get_global_rect().position.y)
	assert(not card.intersects(prop))

func check() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await process_frame
	await process_frame
	var lobby = current_scene
	assert(lobby.scene_file_path == "res://scenes/lobby.tscn")
	assert(lobby.actors[0].texture == lobby.OWNER_LINEN)
	await capture("-room")

	var transparent_corner: Vector2 = lobby.actor_rect(0).position + Vector2(1, 2)
	await click(transparent_corner)
	assert(not lobby.modal and lobby.turn == 0)

	await click(lobby.actor_rect(0).get_center())
	assert(lobby.speaker.text == "Хозяйка" and lobby.turn == 0)
	assert(lobby.dialogue.visible and lobby.response.visible and lobby.board.visible)
	assert(lobby.task_buttons[0].disabled)
	assert(not lobby.portrait.idle_motion)
	check_dialogue_layout(lobby, Rect2(394, 216, 52, 30))
	await capture("-offer")
	await press_button(lobby.choices.get_child(1))
	assert(not lobby.modal and lobby.turn == 0 and lobby.counts == [0, 0])
	assert(not lobby.dialogue.visible and not lobby.response.visible)
	assert(not lobby.task_buttons[0].disabled and lobby.character_buttons[0].visible)

	await click(Vector2(466, 196))
	assert(lobby.modal and lobby.speaker.text == "Хозяйка")
	await click(lobby.TARGET_PINS[1])
	assert(lobby.modal and lobby.speaker.text == "Хозяйка" and lobby.turn == 0)
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	root.push_input(cancel, true)
	await process_frame
	assert(not lobby.modal and lobby.turn == 0)
	await click(lobby.TARGET_PINS[1])
	assert(lobby.modal and lobby.speaker.text == "Каэдэ")
	await capture("-kaede")
	await press_button(lobby.choices.get_child(1))
	await click(Vector2(342, 184))
	assert(not lobby.modal and lobby.turn == 0)

	var owner_point: Vector2 = lobby.actor_rect(0).get_center()
	await click(lobby.STEP_PIN)
	assert(lobby.in_boiler_room and lobby.location_title.text == "Котельная")
	assert(lobby.turn == 0 and lobby.counts == [0, 0])
	assert(not lobby.character_buttons[0].visible and lobby.actor_at(owner_point) == -1)
	await capture("-boiler")
	await click(lobby.actor_rect(1).get_center())
	assert(lobby.modal and "манометр" in lobby.words.text)
	await click(lobby.DOOR_PIN)
	assert(lobby.modal and lobby.in_boiler_room and lobby.turn == 0)
	await press_button(lobby.choices.get_child(1))
	await click(lobby.DOOR_PIN)
	assert(not lobby.in_boiler_room and lobby.location_title.text == "Вестибюль")
	assert(lobby.turn == 0 and lobby.counts == [0, 0] and lobby.character_buttons[0].visible)

	for pair in [[0, 0], [1, 1], [0, 1], [1, 0]]:
		for step in range(2):
			var task: int = pair[step]
			if step == 0 or not lobby.character_buttons[task].visible:
				await press_button(lobby.task_buttons[task])
			else:
				await press_button(lobby.character_buttons[task])
			assert(lobby.speaker.text == lobby.NAMES[task])
			assert(lobby.turn == step)
			if task == 1 and not lobby.in_boiler_room:
				assert(lobby.choices.get_child(0).text == "В котельную")
				lobby.commit(task, lobby.counts[task])
				assert(lobby.turn == step and not lobby.in_boiler_room)
				await press_button(lobby.choices.get_child(0))
				assert(lobby.in_boiler_room and not lobby.modal and lobby.turn == step)
				await click(lobby.BOILER_PIN)
				assert(lobby.modal and lobby.speaker.text == "Каэдэ")
			assert("1 период" in lobby.choices.get_child(0).text)
			var prop := Rect2(394, 216, 52, 30) if task == 0 else Rect2(594, 251, 32, 32)
			check_dialogue_layout(lobby, prop)
			await press_button(lobby.choices.get_child(0))
			assert(lobby.turn == step + 1)
			assert(lobby.portrait.emotion == "smile")
			check_dialogue_layout(lobby, prop)
			if task == 0:
				assert(lobby.actors[0].texture == lobby.ACTOR_SHEET)
			var completed: Array = lobby.counts.duplicate()
			lobby.commit(task, completed[task])
			assert(lobby.turn == step + 1 and lobby.counts == completed)
			if pair == [0, 0] and step == 0:
				await capture("-result")
			if pair == [1, 1]:
				await capture("-boiler-result" if step == 0 else "-boiler-warm")
			await press_button(lobby.choices.get_child(0))
			if pair == [1, 1] and step == 0:
				await press_button(lobby.room_button)
				assert(not lobby.in_boiler_room and lobby.turn == 1 and lobby.counts == [0, 1])
				await press_button(lobby.room_button)
				assert(lobby.in_boiler_room and lobby.turn == 1 and lobby.counts == [0, 1])

		var expected := "split"
		if pair[0] == pair[1]:
			expected = ["inn", "maintenance"][pair[0]]
		assert(lobby.words.text == lobby.events.endings[expected])
		assert(not lobby.in_boiler_room)
		assert(lobby.choices.get_child_count() == 1 and lobby.turn == 2)
		if pair == [0, 0]:
			await capture("-ending")
		# Reload is deferred until the end of the frame.
		await press_button(lobby.choices.get_child(0))
		await process_frame
		lobby = current_scene
		assert(lobby.turn == 0 and not lobby.modal and not lobby.in_boiler_room and lobby.counts == [0, 0])
	lobby.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	print("PASS: both rooms and click targets, free travel and cancellation, single confirmation, four action sequences, three endings and restart")
	quit()
