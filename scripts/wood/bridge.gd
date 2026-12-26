extends AnimatableBody2D
# Painted deck pieces use stable collision. Only the visible rope and supports sway.
const PLATES := preload("res://assets/wood/travel.png")
var kind := "rope_bridge"
var width := 180.0
var time := 0.0
var reaction := 0.0
var quiet := 0.0
var last_contact := -10.0
var last_step := -10000.0
var shape := CollisionShape2D.new()

func setup(x: float, y: float, span: float, style: String) -> void:
	position = Vector2(x,y)
	width = span
	kind = style
	collision_layer = 1
	var intervals := [Vector2(0,width)]
	if kind=="broken_bridge":
		intervals = [Vector2(0,94),Vector2(146,width)]
	for extent in intervals:
		var support := shape if get_child_count()==0 else CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(extent.y-extent.x,18)
		support.shape = box
		support.position = Vector2((extent.x+extent.y)/2,9)
		support.one_way_collision = true
		add_child(support)
	add_to_group("timber" if kind not in ["stone_bridge","root_bridge"] else "stone")

func step_on() -> void:
	var foot_x: float = get_parent().hero.position.x
	var fresh := time-last_contact>0.1
	last_contact = time
	if not fresh and absf(foot_x-last_step)<48:
		return
	last_step = foot_x
	reaction = 1.0
	if quiet<=0 and is_in_group("timber"):
		get_parent().call_at("creak",position+Vector2(width/2,0),0.22)
		quiet = randf_range(3.2,6.0)

func _physics_process(delta: float) -> void:
	time += delta
	quiet -= delta
	reaction = move_toward(reaction,0,delta*1.4)
	queue_redraw()

func stamp(row: int, target: Rect2, fraction:=Vector2(0,1)) -> void:
	var rows := [Vector2(0,218),Vector2(218,477),Vector2(477,714),Vector2(714,923),Vector2(923,1120),Vector2(1090,1312)]
	var extent: Vector2 = rows[row]
	draw_texture_rect_region(PLATES,target,Rect2(Vector2(PLATES.get_width()*fraction.x,extent.x),Vector2(PLATES.get_width()*(fraction.y-fraction.x),extent.y-extent.x)))

func _draw() -> void:
	var row: int = ["rope_bridge","suspension_bridge","stone_bridge","broken_bridge","root_bridge","dock"].find(kind)
	row = maxi(row,0)
	var h := 126.0 if kind=="suspension_bridge" else (98.0 if kind=="stone_bridge" else 72.0)
	var deck: float = [0.76,0.84,0.27,0.48,0.30,0.59][row]
	if kind=="broken_bridge":
		stamp(3,Rect2(0,-h*deck,94,h),Vector2(0,0.42))
		stamp(3,Rect2(146,-h*deck,width-146,h),Vector2(0.68,1))
	else:
		stamp(row,Rect2(0,-h*deck,width,h))
	if kind in ["rope_bridge","suspension_bridge","broken_bridge","dock"]:
		for i in range(0,int(width),15):
			if kind=="broken_bridge" and i>=94 and i<146:
				continue
			var flex := sin(PI*i/width)*(sin(time*1.5)*1.0+sin(time*16)*reaction*1.4)
			draw_line(Vector2(i,flex),Vector2(minf(i+12,width),flex),Color("dcc89c"),2,true)
		if kind in ["rope_bridge","suspension_bridge"]:
			var rope := PackedVector2Array()
			for i in 25:
				var x := width*i/24.0
				rope.append(Vector2(x,-29+sin(PI*x/width)*(6+sin(time*1.4)*1.5)))
			draw_polyline(rope,Color("c5a66f"),2.4,true)
