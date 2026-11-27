extends Control

var data: Dictionary
var counts: Dictionary = {}
var turn: int = 0
var period_label: Label
var story: RichTextLabel
var choices: VBoxContainer

func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/events.json"))
	if not parsed is Dictionary:
		push_error("Invalid events.json")
		return
	data = parsed
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	var column := VBoxContainer.new()
	margin.add_child(column)
	column.add_theme_constant_override("separation", 18)
	var title := Label.new()
	title.text = "WINTER VACANCY  /  Первый рабочий день"
	title.add_theme_font_size_override("font_size", 26)
	column.add_child(title)
	period_label = Label.new()
	column.add_child(period_label)
	story = RichTextLabel.new()
	story.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story.add_theme_font_size_override("normal_font_size", 20)
	column.add_child(story)
	choices = VBoxContainer.new()
	column.add_child(choices)
	_restart()

func _restart() -> void:
	turn = 0
	counts.clear()
	for action in data["actions"]:
		counts[action["id"]] = 0
	_render("Ты приехал на сезонную подработку. За окнами снег. Хозяйка показывает ключ от комнаты и рассказывает о двух срочных делах. До утра осталось два рабочих периода.")

func _render(line: String) -> void:
	period_label.text = ["Сумерки", "Поздний вечер", "Утро"][turn] + "  |  Осталось действий: " + str(2 - turn)
	story.text = line
	for child in choices.get_children():
		choices.remove_child(child)
		child.queue_free()
	if turn == 2:
		var restart := Button.new()
		restart.text = "Начать заново"
		restart.pressed.connect(_restart)
		choices.add_child(restart)
		return
	for action in data["actions"]:
		var button := Button.new()
		button.text = action["title"] + " — 1 период"
		button.custom_minimum_size.y = 48
		button.pressed.connect(_choose.bind(action["id"]))
		choices.add_child(button)

func _choose(id: String) -> void:
	if turn >= 2 or not counts.has(id):
		return
	for action in data["actions"]:
		if action["id"] != id:
			continue
		counts[id] += 1
		turn += 1
		var line: String = action["line"]
		if turn == 2:
			var ending := "split"
			if counts["inn.prepare"] == 2:
				ending = "inn"
			elif counts["maintenance.repair"] == 2:
				ending = "maintenance"
			line += "\n\n" + data["endings"][ending]
		_render(line)
		return
