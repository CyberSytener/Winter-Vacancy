extends Node2D

const ROOM = preload("res://assets/lounge/tatami.webp")
const IDLE = preload("res://assets/lounge/host-idle.png")
const CLERK = preload("res://assets/lounge/player.png")
var portrait := preload("res://scripts/standing.gd").new()

const FIGURE := Rect2(232,248,56,146)
const TEA := Rect2(470,321,100,51)
const EXIT := Rect2(783,477,166,47)
const INK := Color("#252531e4")
const PAPER := Color("#fffbf3")
const GOLD := Color("#ffdc83")
var talking := false
var tea_ready := false
var served := false
var acquainted := false
var line := ""
var elapsed := 0.0
var options := VBoxContainer.new()

func paper_box(fill:Color, radius:int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = Color("#cec3a9")
	s.set_border_width_all(2 if radius else 1)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color("#24203280")
	s.shadow_size = 2
	return s

@onready var bubble := paper_box(INK,8)
@onready var card := paper_box(Color("#252531e5"),0)
@onready var highlight := StyleBoxFlat.new()

var ui_font := SystemFont.new()
var display_font := SystemFont.new()

func _ready() -> void:
	ui_font.font_names = PackedStringArray(["Trebuchet MS", "Verdana"])
	ui_font.font_weight = 500
	display_font.font_names = PackedStringArray(["Georgia"])
	display_font.font_weight = 700
	highlight.bg_color = Color("#686857")
	highlight.border_color = GOLD
	highlight.border_width_left = 3
	highlight.set_corner_radius_all(3)
	add_child(portrait)
	portrait.hide()
	add_child(options)
	options.position = Vector2(199,343)
	options.custom_minimum_size.x = 170
	options.add_theme_constant_override("separation",0)
	options.hide()

func caption(pos:Vector2, text:String, px:int, color:Color = PAPER) -> void:
	var font := ui_font
	draw_string_outline(font,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,2,Color("#322e39"))
	draw_string(font,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _draw() -> void:
	draw_texture_rect(ROOM,Rect2(0,0,960,540),false)
	var phase := fmod(elapsed,3.4)
	var cell := 2 if phase > 3.25 else (1 if phase > 1.65 else 0)
	draw_texture_rect_region(IDLE,FIGURE,Rect2(cell*56,0,56,146))
	# Character art is bottom-aligned at its native aspect ratio.
	var hero_height := 295.0
	var hero_width := hero_height * CLERK.get_width() / CLERK.get_height()
	draw_texture_rect(CLERK,Rect2(5,542-hero_height,hero_width,hero_height),false)
	draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(288,0),Vector2(225,55),Vector2(0,55)]),Color("#191920e8"))
	draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(66,0),Vector2(0,74)]),Color("#8dcadf"))
	draw_string_outline(display_font,Vector2(14,46),"Утро",HORIZONTAL_ALIGNMENT_LEFT,-1,40,5,Color("#25202a"))
	draw_string(display_font,Vector2(14,46),"Утро",HORIZONTAL_ALIGNMENT_LEFT,-1,40,PAPER)
	caption(Vector2(134,44),"08:02",18)
	caption(Vector2(14,77),"27 декабря",16)
	caption(Vector2(117,77),"Первая смена",16,GOLD)
	if not talking:
		draw_circle(Vector2(897,54),34,Color("#302f38"))
		draw_circle(Vector2(897,54),31,Color("#efece0"))
		for mark in range(12):
			var v := Vector2.UP.rotated(mark*TAU/12)
			draw_line(Vector2(897,54)+v*25,Vector2(897,54)+v*28,Color("#343238"),2)
		draw_line(Vector2(897,54),Vector2(881,63),Color("#343238"),3)
		draw_line(Vector2(897,54),Vector2(902,31),Color("#343238"),2)
		draw_circle(Vector2(897,54),2.5,Color("#343238"))
		draw_line(Vector2(782,519),Vector2(948,519),Color("#81c3d4"),4)
		caption(Vector2(790,510),"В вестибюль  ›",20)
		if TEA.has_point(get_local_mouse_position()) or tea_ready:
			caption(Vector2(465,389),"Чай передан" if served else ("Поднос в руках" if tea_ready else "Взять чай"),16)
		return

	draw_style_box(card,Rect2(14,101,209,100))
	caption(Vector2(26,125),"К завтраку",19,GOLD)
	for i in range(2):
		var y := 153 + i*29
		draw_rect(Rect2(26,y-11,13,13),PAPER)
		if [tea_ready or served,served][i]:
			draw_polyline(PackedVector2Array([Vector2(28,y-5),Vector2(32,y-1),Vector2(38,y-10)]),Color("#417262"),2)
		caption(Vector2(48,y+2),["Взять поднос","Передать хозяйке"][i],17)
	draw_colored_polygon(PackedVector2Array([Vector2(729,0),Vector2(960,0),Vector2(960,54),Vector2(800,54)]),Color("#191920e8"))
	caption(Vector2(798,42),"Хозяйка рёкана",19)
	caption(Vector2(783,79),"Знакомство",16)
	caption(Vector2(913,79),"1/1" if acquainted else "0/1",16)
	draw_rect(Rect2(783,87,154,6),Color("#353048"))
	if acquainted: draw_rect(Rect2(784,88,152,4),Color("#e6a1b9"))
	var bubble_height := line.count("\n")*24 + 54
	draw_style_box(bubble,Rect2(270,109,242,bubble_height))
	var foot := 109+bubble_height
	draw_colored_polygon(PackedVector2Array([Vector2(351,foot-1),Vector2(370,foot-1),Vector2(361,foot+10)]),PAPER)
	var lines := line.split("\n")
	for i in range(lines.size()):
		caption(Vector2(286,143+i*24),lines[i],18)
	draw_style_box(bubble,Rect2(189,290,189,options.get_child_count()*34+62))
	caption(Vector2(204,321),"Как поступить?",19,GOLD)
	draw_line(Vector2(203,332),Vector2(363,332),Color("#857c72"),1)

func open_talk() -> void:
	talking = true
	portrait.configure("Owner","smile" if acquainted else "neutral",Rect2(480,34,312,552))
	line = "Уже освоился?\nСадись, пока тихо."
	show_choices()

func show_choices() -> void:
	for b in options.get_children():
		options.remove_child(b)
		b.queue_free()
	add_choice("Поговорить",chat)
	add_choice("Спросить о смене",ask)
	if tea_ready and not served: add_choice("Передать чай",serve)
	add_choice("Попрощаться",leave)
	options.show()
	options.get_child(0).grab_focus()
	queue_redraw()

func add_choice(title:String, action:Callable) -> void:
	var b := Button.new()
	b.text = "  " + title
	b.add_theme_font_override("font",ui_font)
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_constant_override("outline_size",1)
	b.add_theme_color_override("font_outline_color",Color("#383139"))
	b.mouse_entered.connect(b.grab_focus)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 34
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	for state in ["hover","pressed","focus"]: b.add_theme_stylebox_override(state,highlight)
	b.pressed.connect(action)
	options.add_child(b)

func chat() -> void:
	line = "Ночью выпал снег.\nСлышишь? Даже ручей\nсегодня притих."
	acquainted = true
	portrait.emotion = "smile"

func ask() -> void:
	line = "Подай мне чай\nсо стола, пожалуйста." if not served else "Спасибо за помощь.\nВнизу уже ждут гости."

func serve() -> void:
	served = true
	tea_ready = false
	acquainted = true
	portrait.emotion = "smile"
	line = "Спасибо. Первая\nчашка — тебе."
	show_choices()

func leave() -> void:
	talking = false
	portrait.hide()
	options.hide()
	queue_redraw()

func _process(dt:float) -> void:
	elapsed += dt
	var at := get_local_mouse_position()
	var clickable := not talking and (FIGURE.has_point(at) or EXIT.has_point(at) or (TEA.has_point(at) and not served and not tea_ready))
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if clickable else Input.CURSOR_ARROW)
	queue_redraw()

func _unhandled_input(e:InputEvent) -> void:
	if talking:
		if e.is_action_pressed("ui_cancel"): leave()
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if FIGURE.has_point(e.position): open_talk()
		elif EXIT.has_point(e.position): get_tree().change_scene_to_file("res://scenes/lobby.tscn")
		elif TEA.has_point(e.position) and not served: tea_ready = true
