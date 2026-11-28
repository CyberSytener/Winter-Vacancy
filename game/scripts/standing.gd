extends Node2D

const SIZE := Vector2(260,460)
const SEQUENCE := [0,1,2,1]
var layers := {}
var character := ""
var emotion := "neutral":
	set(value):
		emotion = value
		queue_redraw()
var clock := 0.0
var idle_motion := true

func configure(id:String, state:String, dest:Rect2, animate_idle := true) -> void:
	if id != character:
		character = id
		for layer in ["body","neutral","smile"]:
			layers[layer] = load("res://assets/standing/%s/%s.png" % [id,layer])
	emotion = state
	idle_motion = animate_idle
	set_process(idle_motion)
	position = dest.position
	scale = dest.size / SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	show()
	queue_redraw()

func _process(dt:float) -> void:
	if visible:
		clock += dt
		queue_redraw()

func _draw() -> void:
	if layers.is_empty(): return
	var dy:int = SEQUENCE[int(clock / 0.5) % SEQUENCE.size()] if idle_motion else 0
	# Head and face move together; the lower edge of the sweater stays anchored.
	for tex in [layers.body,layers[emotion]]:
		draw_texture_rect_region(tex,Rect2(0,dy,260,160),Rect2(0,0,260,160))
		draw_texture_rect_region(tex,Rect2(0,160+dy,260,300-dy),Rect2(0,160,260,300))
