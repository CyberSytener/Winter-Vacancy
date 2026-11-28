extends Node2D

const VALLEY := preload("res://assets/lobby/vestibule-valley.png")
const ROOM := preload("res://assets/lobby/vestibule-shell.png")
const FIXTURES := preload("res://assets/lobby/vestibule-fixtures.png")
const BOILER_SHELL := preload("res://assets/lobby/boiler-shell.png")
const BOILER_FIXTURES := preload("res://assets/lobby/boiler-fixtures.png")
const HERO := preload("res://assets/lounge/player.png")
const ACTOR_SHEET := preload("res://assets/lobby/world-actors-v2.png")
const OWNER_LINEN := preload("res://assets/lobby/owner-linen.png")
const ACTOR_ALPHA := preload("res://assets/lobby/world_sprite.gdshader")
const UI_FONT := preload("res://assets/fonts/GolosText.ttf")
const ACTOR_FRAMES := [
	[Rect2i(248, 52, 178, 547), Rect2i(823, 52, 178, 547)],
	[Rect2i(214, 653, 227, 567), Rect2i(789, 653, 227, 567)]
]
const ACTOR_SIZE := [Vector2(43, 132), Vector2(54, 136)]
# Both atlas frames of each character use the same point between the boots.
const SOLE_OFFSET := [Vector2(19, 132), Vector2(27, 136)]
const PERIODS := ["17:00", "21:00", "08:00"]
const PERIOD_LABELS := ["2 периода до утра", "1 период до утра", "Смена окончена"]
const CAST := ["Owner", "Kaede"]
const NAMES := ["Хозяйка", "Каэдэ"]
const FEET := [Vector2(533, 284), Vector2(605, 367)]
const TARGET_PINS := [Vector2(438, 279), Vector2(722, 304)]
const BOILER_FEET := Vector2(528, 366)
const BOILER_PIN := Vector2(646, 303)
const DOOR_PIN := Vector2(235, 247)
const STEP_PIN := Vector2(578, 488)
const BOILER_STEP := Rect2(563, 478, 31, 20)
const EXIT_TARGET := 2
const STAGE := Rect2(0, 0, 960, 540)
const TASKS := ["Гостевой номер", "Отопление"]
const STEPS := [
	["Автобус отменили. Гость приедет позже. Отнесёшь чистое бельё в свободный номер?",
	"Бельё в номере. Осталось застелить постель и положить запасной ключ на стойку."],
	["Смотри на манометр. Здесь давление почти на нуле. Посвети мне, откроем подачу в дальнее крыло.",
	"Подача открыта, стрелка уже сдвинулась. Осталось выпустить воздух и дождаться, пока прогреется обратная труба."]
]
const ACTIONS := [
	["Отнести бельё", "Подготовить номер"],
	["Открыть вентиль", "Запустить отопление"]
]
const RESULTS := [
	["Спасибо. Полотенца я оставила на стойке. В номере ещё нужно застелить постель.",
	"Номер готов. Положу ключ рядом с журналом, чтобы заселить гостя сразу."],
	["Слышишь воду в трубах? Подача есть. Стрелка пока в жёлтом секторе, в дальних комнатах ещё холодно.",
	"Стрелка держится в зелёном секторе. Обратная труба нагрелась. Теперь можно открывать дальнее крыло."]
]
const PAPER := Color("#fff0d7")
const MUTED := Color("#cbbb9f")
const GOLD := Color("#f4cc87")
const INK := Color("#29221df5")
const PASSIVE_INK := Color("#211b18db")
const RIM := Color("#a48258")
const SURFACE := Color("#3e3026")
const HOVER := preload("res://assets/lobby/hover.wav")
const CONFIRM := preload("res://assets/lobby/confirm.wav")
const RESULT := preload("res://assets/lobby/result.wav")
const LEAVE := preload("res://assets/lobby/leave.wav")
const WIND := preload("res://assets/lobby/wind.wav")

enum { ROOM_VIEW, OFFER, RESULT_VIEW, ENDING }

var stations: Array[PackedVector2Array] = [
	PackedVector2Array([Vector2(466, 176), Vector2(520, 202), Vector2(520, 208),
		Vector2(512, 212), Vector2(512, 278), Vector2(392, 338), Vector2(346, 314),
		Vector2(346, 250), Vector2(338, 246), Vector2(338, 240)]),
	PackedVector2Array([Vector2(692, 246), Vector2(766, 283), Vector2(766, 334),
		Vector2(745, 347), Vector2(671, 310), Vector2(668, 260)]),
]
var boiler_station := PackedVector2Array([Vector2(646, 179), Vector2(733, 223),
	Vector2(733, 335), Vector2(659, 376), Vector2(573, 335), Vector2(573, 216)])
var boiler_door := PackedVector2Array([Vector2(192, 183), Vector2(284, 137),
	Vector2(284, 298), Vector2(192, 343)])
var actors: Array[Sprite2D] = []
var actor_masks: Array[Array] = []
var linen_mask := BitMap.new()
var portrait := preload("res://scripts/standing.gd").new()
var sound := AudioStreamPlayer.new()
var feedback := AudioStreamPlayer.new()
var ambience := AudioStreamPlayer.new()
var events: Dictionary
var counts := [0, 0]
var turn := 0
var elapsed := 0.0
var in_boiler_room := false
var mode := ROOM_VIEW
var modal: bool:
	get:
		return mode != ROOM_VIEW
var status := Label.new()
var remaining := Label.new()
var location_title := Label.new()
var room_button: Button
var board := HBoxContainer.new()
var task_buttons: Array[Button] = []
var character_buttons: Array[Button] = []
var hover_tip := Label.new()
var dialogue := PanelContainer.new()
var speaker := Label.new()
var words := Label.new()
var response := PanelContainer.new()
var choices := HBoxContainer.new()
var scene_font := SystemFont.new()
var active_task := 0
var hover_target := -1
var return_focus: Control

func _ready() -> void:
	events = JSON.parse_string(FileAccess.get_file_as_string("res://data/events.json"))
	scene_font.font_names = PackedStringArray(["Georgia", "Liberation Serif"])
	setup_figures()
	add_child(portrait)
	portrait.hide()
	setup_audio()

	var hud := CanvasLayer.new()
	add_child(hud)
	setup_header(hud)
	setup_journal(hud)
	setup_dialogue(hud)
	room_button = make_button("Котельная →", navigate)
	room_button.position = Vector2(785, 477)
	room_button.custom_minimum_size.x = 157
	room_button.add_theme_stylebox_override("normal", panel(INK, RIM, 11, 5))
	hud.add_child(room_button)
	close_dialog()

func setup_figures() -> void:
	var sheet := ACTOR_SHEET.get_image()
	linen_mask.create_from_image_alpha(OWNER_LINEN.get_image(), 0.5)
	var material := ShaderMaterial.new()
	material.shader = ACTOR_ALPHA
	for i in range(ACTOR_FRAMES.size()):
		var masks: Array[BitMap] = []
		for frame in ACTOR_FRAMES[i]:
			var mask := BitMap.new()
			mask.create_from_image_alpha(sheet.get_region(frame), 0.5)
			masks.append(mask)
		actor_masks.append(masks)
		var actor := Sprite2D.new()
		actor.texture = ACTOR_SHEET
		actor.material = material
		actor.centered = false
		actor.region_enabled = true
		actor.region_rect = Rect2(ACTOR_FRAMES[i][0])
		actor.position = FEET[i] - SOLE_OFFSET[i]
		actor.scale = ACTOR_SIZE[i] / actor.region_rect.size
		actors.append(actor)
		add_child(actor)
	update_figures()

func setup_audio() -> void:
	add_child(sound)
	add_child(feedback)
	add_child(ambience)
	if DisplayServer.get_name() == "headless":
		return
	sound.volume_db = -10.0
	feedback.volume_db = -10.0
	var loop := WIND.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	ambience.stream = loop
	ambience.volume_db = -16.0
	ambience.play()

func play(player: AudioStreamPlayer, cue: AudioStream) -> void:
	if DisplayServer.get_name() == "headless":
		return
	player.stream = cue
	player.play()

func _exit_tree() -> void:
	for player in [sound, feedback, ambience]:
		player.stop()
		player.stream = null

func setup_header(hud: CanvasLayer) -> void:
	var location := PanelContainer.new()
	location.position = Vector2(18, 18)
	location.add_theme_stylebox_override("panel", panel(PASSIVE_INK, Color.TRANSPARENT, 12, 6))
	hud.add_child(location)
	location_title.text = "Вестибюль"
	style_label(location_title, 24, PAPER, true)
	location.add_child(location_title)

	var clock := PanelContainer.new()
	clock.position = Vector2(785, 18)
	clock.custom_minimum_size.x = 157
	clock.add_theme_stylebox_override("panel", panel(PASSIVE_INK, Color.TRANSPARENT, 12, 6))
	hud.add_child(clock)
	var time := VBoxContainer.new()
	time.add_theme_constant_override("separation", 0)
	clock.add_child(time)
	style_label(status, 27, GOLD, true)
	style_label(remaining, 13, PAPER)
	for label in [status, remaining]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		time.add_child(label)

func setup_journal(hud: CanvasLayer) -> void:
	var journal := PanelContainer.new()
	journal.position = Vector2(174, 471)
	journal.add_theme_stylebox_override("panel", panel(PASSIVE_INK, Color.TRANSPARENT, 8, 4))
	hud.add_child(journal)
	board.add_theme_constant_override("separation", 4)
	journal.add_child(board)
	for i in range(CAST.size()):
		var task := make_button("", open_task.bind(i))
		task.custom_minimum_size = Vector2(180, 43)
		task.alignment = HORIZONTAL_ALIGNMENT_LEFT
		task.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		task.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
		task.add_theme_color_override("font_disabled_color", MUTED)
		task_buttons.append(task)
		board.add_child(task)
		var actor := make_button(NAMES[i], open_task.bind(i))
		actor.position = FEET[i] + Vector2(-49, 5)
		actor.custom_minimum_size.x = 98
		actor.add_theme_color_override("font_color", Color.TRANSPARENT)
		actor.add_theme_color_override("font_focus_color", PAPER)
		actor.add_theme_stylebox_override("focus", panel(INK, RIM, 9, 5))
		character_buttons.append(actor)
		hud.add_child(actor)

	style_label(hover_tip, 14, GOLD)
	hover_tip.add_theme_color_override("font_outline_color", Color("#271c14"))
	hover_tip.add_theme_constant_override("outline_size", 5)
	hover_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hover_tip)
	hover_tip.hide()

func setup_dialogue(hud: CanvasLayer) -> void:
	dialogue.custom_minimum_size.x = 339
	dialogue.add_theme_stylebox_override("panel", panel(Color("#261e18f5"), RIM, 13, 10))
	dialogue.resized.connect(place_dialogue)
	hud.add_child(dialogue)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	dialogue.add_child(column)
	style_label(speaker, 22, GOLD, true)
	column.add_child(speaker)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size.x = 313
	words.add_theme_constant_override("line_spacing", 4)
	style_label(words, 18, PAPER)
	column.add_child(words)

	response.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	column.add_child(response)
	choices.add_theme_constant_override("separation", 6)
	response.add_child(choices)

func place_dialogue() -> void:
	var left := 244.0
	if portrait.visible:
		left = 146.0 if in_boiler_room else 167.0
	dialogue.position = Vector2(left, 452.0 - dialogue.size.y)

func panel(fill: Color, rim: Color, horizontal: int, vertical: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = rim
	style.set_border_width_all(1)
	style.border_width_left = 2
	style.set_corner_radius_all(3)
	style.content_margin_left = horizontal
	style.content_margin_right = horizontal
	style.content_margin_top = vertical
	style.content_margin_bottom = vertical
	return style

func style_label(label: Label, points: int, color: Color, serif := false) -> void:
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_override("font", scene_font if serif else UI_FONT)

func make_button(title: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", UI_FONT)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", PAPER)
	button.add_theme_color_override("font_hover_color", GOLD)
	button.add_theme_stylebox_override("hover", panel(SURFACE, Color("#846a4c"), 9, 5))
	button.add_theme_stylebox_override("pressed", panel(SURFACE, GOLD, 9, 5))
	var focus := panel(Color.TRANSPARENT, RIM, 9, 5)
	focus.draw_center = false
	button.add_theme_stylebox_override("focus", focus)
	button.custom_minimum_size.y = 32
	# Keep text in the same place when a row gains hover or focus.
	var padding := StyleBoxEmpty.new()
	padding.content_margin_left = 9
	padding.content_margin_right = 9
	button.add_theme_stylebox_override("normal", padding)
	button.pressed.connect(action)
	return button

func show_dialog(title: String, text: String, actions: Dictionary) -> void:
	for task in task_buttons:
		task.disabled = true
	for button in character_buttons:
		button.hide()
	room_button.hide()
	set_hover(-1)
	speaker.text = title
	words.text = text
	for button in choices.get_children():
		choices.remove_child(button)
		button.queue_free()
	for label in actions:
		choices.add_child(make_button(label, actions[label]))
	var primary := choices.get_child(0) as Button
	primary.add_theme_stylebox_override("normal", panel(Color("#513a25"), RIM, 9, 5))
	response.show()
	dialogue.show()
	dialogue.reset_size()
	place_dialogue()
	primary.grab_focus()

func close_dialog() -> void:
	mode = ROOM_VIEW
	portrait.hide()
	dialogue.hide()
	response.hide()
	for task in task_buttons:
		task.disabled = false
	for index in range(actors.size()):
		character_buttons[index].visible = actors[index].visible
	room_button.show()
	update_board()
	if is_instance_valid(return_focus) and return_focus.is_visible_in_tree():
		return_focus.grab_focus()

func cancel_dialog() -> void:
	play(sound, LEAVE)
	close_dialog()

func update_board() -> void:
	status.text = PERIODS[turn]
	remaining.text = PERIOD_LABELS[turn]
	for i in range(TASKS.size()):
		task_buttons[i].text = "%s  %s\n%s" % [
			TASKS[i], ["○ ○", "● ○", "● ●"][counts[i]],
			["Не начато", "В работе", "Готово"][counts[i]]
		]

func open_task(index: int) -> void:
	if modal or turn >= 2:
		return
	if index == 0 and in_boiler_room:
		set_location(false)
	return_focus = get_viewport().gui_get_focus_owner()
	if return_focus == null:
		return_focus = character_buttons[index]
	mode = OFFER
	active_task = index
	portrait.configure(CAST[index], "neutral", Rect2(617, 81, 268, 474), false)
	var step: int = counts[index]
	if index == 1 and not in_boiler_room:
		var invitation := "В дальнем крыле холодные батареи. Пойдём в котельную, покажу, где перекрыта подача."
		if step > 0:
			invitation = "В котельной стрелка ещё в жёлтом секторе. Вернёмся и проверим обратную трубу?"
		show_dialog(NAMES[index], invitation, {
			"В котельную": follow_kaede,
			"Позже": cancel_dialog
		})
		return
	show_dialog(NAMES[index], STEPS[index][step], {
		ACTIONS[index][step] + " · 1 период": commit.bind(index, step),
		"Позже": cancel_dialog
	})

func commit(index: int, step: int) -> void:
	if mode != OFFER or turn >= 2 or index != active_task or counts[index] != step:
		return
	if index == 1 and not in_boiler_room:
		return
	mode = RESULT_VIEW
	counts[index] += 1
	turn += 1
	update_figures()
	play(sound, CONFIRM)
	play(feedback, RESULT)
	update_board()
	portrait.emotion = "smile"
	var next := finish if turn == 2 else close_dialog
	show_dialog(NAMES[index], RESULTS[index][step], {
		"Посмотреть итог" if turn == 2 else "Продолжить смену": next
	})

func finish() -> void:
	mode = ENDING
	set_location(false)
	portrait.hide()
	var ending := "inn" if counts[0] == 2 else ("maintenance" if counts[1] == 2 else "split")
	show_dialog("Утро в гостинице", events.endings[ending], {
		"Начать смену заново": get_tree().reload_current_scene
	})

func set_location(boiler: bool) -> void:
	in_boiler_room = boiler
	location_title.text = "Котельная" if boiler else "Вестибюль"
	room_button.text = "← Вестибюль" if boiler else "Котельная →"
	actors[0].visible = not boiler
	for index in range(actors.size()):
		actors[index].position = actor_rect(index).position
		character_buttons[index].position = foot(index) + Vector2(-49, 5)
		character_buttons[index].visible = actors[index].visible and not modal
	set_hover(-1)
	queue_redraw()

func navigate() -> void:
	if modal or turn >= 2:
		return
	set_location(not in_boiler_room)
	play(sound, LEAVE)
	room_button.grab_focus()

func follow_kaede() -> void:
	if mode != OFFER or active_task != 1 or in_boiler_room:
		return
	return_focus = room_button
	close_dialog()
	navigate()

func foot(index: int) -> Vector2:
	return BOILER_FEET if in_boiler_room and index == 1 else FEET[index]

func actor_rect(index: int) -> Rect2:
	return Rect2(foot(index) - SOLE_OFFSET[index], ACTOR_SIZE[index])

func actor_phase(index: int) -> int:
	# Pause the phase while the large portrait carries the active line.
	if modal and active_task == index:
		return 0
	return (int(elapsed / (50.0 / 60.0)) + index) % 2

func holds_linen(index: int) -> bool:
	return index == 0 and counts[0] == 0

func update_figures() -> void:
	for index in range(actors.size()):
		var actor := actors[index]
		var texture := ACTOR_SHEET
		var frame := Rect2(ACTOR_FRAMES[index][actor_phase(index)])
		if holds_linen(index):
			texture = OWNER_LINEN
			frame = Rect2(Vector2.ZERO, OWNER_LINEN.get_size())
		if actor.texture != texture or actor.region_rect != frame:
			actor.texture = texture
			actor.region_rect = frame
			actor.scale = ACTOR_SIZE[index] / frame.size

func actor_at(point: Vector2) -> int:
	for index in range(actor_masks.size() - 1, -1, -1):
		if not actors[index].visible:
			continue
		var area := actor_rect(index)
		if area.has_point(point):
			var mask: BitMap = linen_mask if holds_linen(index) else actor_masks[index][actor_phase(index)]
			var pixel := Vector2i((point - area.position) / area.size * Vector2(mask.get_size()))
			if mask.get_bitv(pixel):
				return index
	return -1

func target_at(point: Vector2) -> int:
	var actor := actor_at(point)
	if actor != -1:
		return actor
	if in_boiler_room:
		if Geometry2D.is_point_in_polygon(point, boiler_station):
			return 1
		return EXIT_TARGET if Geometry2D.is_point_in_polygon(point, boiler_door) else -1
	if BOILER_STEP.has_point(point):
		return EXIT_TARGET
	for index in range(stations.size()):
		if Geometry2D.is_point_in_polygon(point, stations[index]):
			return index
	return -1

func target_pin(index: int) -> Vector2:
	if index == EXIT_TARGET:
		return DOOR_PIN if in_boiler_room else STEP_PIN
	return BOILER_PIN if in_boiler_room else TARGET_PINS[index]

func set_hover(index: int) -> void:
	if index == hover_target:
		return
	hover_target = index
	hover_tip.visible = index != -1
	if index != -1:
		if index == EXIT_TARGET:
			hover_tip.text = "Вернуться в вестибюль" if in_boiler_room else "Спуститься в котельную"
		else:
			hover_tip.text = "Поговорить с хозяйкой" if index == 0 else "Спросить Каэдэ об отоплении"
		hover_tip.reset_size()
		hover_tip.position = target_pin(index) - Vector2(hover_tip.size.x / 2, 37)
		play(sound, HOVER)

func _unhandled_input(event: InputEvent) -> void:
	if modal:
		if turn < 2 and event.is_action_pressed("ui_cancel"):
			cancel_dialog()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local_event := make_input_local(event) as InputEventMouseButton
		var hit := target_at(local_event.position)
		if hit != -1:
			if hit == EXIT_TARGET:
				navigate()
			else:
				open_task(hit)
			get_viewport().set_input_as_handled()

func _process(dt: float) -> void:
	elapsed += dt
	update_figures()
	var hit := -1 if modal else target_at(get_local_mouse_position())
	set_hover(hit)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hit != -1 else Input.CURSOR_ARROW)
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(VALLEY, STAGE, false)
	draw_texture_rect(BOILER_SHELL if in_boiler_room else ROOM, STAGE, false)
	draw_texture_rect(BOILER_FIXTURES if in_boiler_room else FIXTURES, STAGE, false)
	if turn == 1:
		draw_rect(STAGE, Color("#15162a34"))
	if turn == 2:
		draw_rect(STAGE, Color("#ffdd9e1f"))
	if in_boiler_room:
		draw_boiler_panel()
	else:
		draw_task_results()
	for index in range(actors.size()):
		if actors[index].visible:
			draw_set_transform(foot(index) + Vector2(0, -1), 0, Vector2(1, 0.2))
			draw_circle(Vector2.ZERO, 11, Color("#4e291c40"))
	draw_set_transform(Vector2.ZERO)
	# Anchor the clerk to the bottom of the frame so the portrait ends at the window edge.
	draw_texture_rect(HERO, Rect2(21, 315, 123, 226), false)
	if not modal:
		for index in ([1, EXIT_TARGET] if in_boiler_room else [0, 1, EXIT_TARGET]):
			var pin := target_pin(index)
			var diamond := PackedVector2Array([pin + Vector2(0, -5), pin + Vector2(5, 0),
				pin + Vector2(0, 5), pin + Vector2(-5, 0)])
			draw_colored_polygon(diamond, GOLD if hover_target == index else Color("#dac7a4"))
			diamond.append(diamond[0])
			draw_polyline(diamond, Color("#513c2c"), 1.0)

func draw_boiler_panel() -> void:
	var step: int = counts[1]
	var gauge := Vector2(610, 267)
	draw_circle(gauge, 16, Color("#323a34"))
	draw_circle(gauge, 13, Color("#d6c7a7"))
	draw_circle(gauge, 11, Color("#e7d7b2"))
	draw_arc(gauge, 9, -2.7, -1.9, 6, Color("#b66b54"), 2)
	draw_arc(gauge, 9, -1.9, -1.24, 6, Color("#b28a48"), 2)
	draw_arc(gauge, 9, -1.24, -0.45, 6, Color("#6e9062"), 2)
	var angle: float = [-2.5, -1.59, -0.72][step]
	draw_line(gauge, gauge + Vector2.from_angle(angle) * 9, Color("#392c28"), 2)
	draw_circle(gauge, 2, Color("#503c30"))
	var lamp := Vector2(614, 303)
	draw_rect(Rect2(lamp - Vector2(8, 5), Vector2(16, 10)), Color("#39493d"))
	draw_rect(Rect2(lamp - Vector2(5, 3), Vector2(10, 6)),
		[Color("#cb765b"), Color("#e9b764"), Color("#a8d384")][step])

func draw_task_results() -> void:
	if counts[0] > 0:
		# The cloth follows the same 2:1 axes as the counter's working surface.
		draw_colored_polygon(PackedVector2Array([Vector2(394, 231), Vector2(424, 216),
			Vector2(446, 227), Vector2(416, 242)]), Color("#f7e4be"))
		draw_colored_polygon(PackedVector2Array([Vector2(394, 231), Vector2(416, 242),
			Vector2(416, 246), Vector2(394, 235)]), Color("#b39473"))
		draw_colored_polygon(PackedVector2Array([Vector2(416, 242), Vector2(446, 227),
			Vector2(446, 231), Vector2(416, 246)]), Color("#dbc3a1"))
		draw_line(Vector2(396, 233), Vector2(414, 242), Color("#f2d9b4"))
	if counts[0] == 2:
		draw_circle(Vector2(479, 200), 4, Color("#6e4929"))
		draw_arc(Vector2(479, 200), 3, 0, TAU, 12, GOLD, 2)
		draw_line(Vector2(482, 199), Vector2(495, 193), GOLD, 2)
		draw_line(Vector2(491, 195), Vector2(492, 198), GOLD, 2)
	if counts[1] > 0:
		draw_line(Vector2(725, 350), Vector2(742, 341), Color("#463746"), 5)
		draw_line(Vector2(727, 349), Vector2(742, 341), Color("#cdc5b1"), 2)
		draw_arc(Vector2(744, 340), 4, 0, PI * 1.5, 10, Color("#ddd2be"), 2)
	if counts[1] == 2:
		for index in range(4):
			var x := 685.0 + index * 19.0
			var y := 250.0 + index * 9.5 + sin(elapsed * 2.0 + index) * 3
			draw_polyline(PackedVector2Array([Vector2(x, y), Vector2(x + 3, y - 6),
				Vector2(x - 1, y - 12), Vector2(x + 2, y - 18)]), Color("#fddd9da8"), 2, true)
