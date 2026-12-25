extends AnimatableBody2D
const Art = preload("res://scripts/wood/art.gd")
const STONE = preload("res://assets/environments/tilesets/stone.png")
var kind: String
var base: Vector2
var width: float
var time := 0.0
var countdown := -1.0
var shape := CollisionShape2D.new()

func setup(x: float, y: float, span: float, style: String) -> void:
	kind = style
	width = span
	base = Vector2(x,y)
	position = base
	var solid := style in ["ground","cliff","wall","limit"]
	var box := RectangleShape2D.new()
	box.size = Vector2(span,2200 if solid else 21)
	shape.position = box.size/2
	shape.shape = box
	shape.one_way_collision = not solid
	add_child(shape)
	if style=="wall":
		add_to_group("grip")
	set_physics_process(style in ["moving","crumble"])

func reset() -> void:
	position = base
	time = 0
	countdown = -1
	shape.disabled = false
	modulate = Color.WHITE

func step_on() -> void:
	if kind=="crumble" and countdown<0:
		countdown = 0.68
		Soundscape.play("twig",0.55)

func _physics_process(delta: float) -> void:
	time += delta
	if kind=="moving":
		position = base+Vector2(sin(time*1.34)*61,cos(time*1.34)*32)
	elif countdown>=0:
		countdown = maxf(0,countdown-delta)
		if countdown>0:
			position = base+Vector2(sin(time*55)*2,0)
			modulate = Color(1.3,0.7+0.3*countdown,0.5)
		else:
			shape.disabled = true
			position.y += 480*delta
			modulate.a = maxf(0,modulate.a-2*delta)
			if position.y>base.y+850:
				reset()

func _draw() -> void:
	if kind=="limit":
		return
	if kind in ["ground","cliff","wall"]:
		draw_rect(Rect2(0,0,width,2200),Color("05141b"))
		var n := ceili(width/721)
		var span := width/n
		for i in n:
			var ratio := fposmod(base.x*0.37+i*0.63,1)
			draw_texture_rect_region(STONE,Rect2(i*span,0,span,350),Rect2((STONE.get_width()-span*2)*ratio,0,span*2,STONE.get_height()))
		if kind=="wall":
			for i in 3:
				Art.stamp(self,4,Rect2(-18,-10+110*i,37,124),Color(1.4,1.04,0.52))
	elif kind=="cap":
		Art.stamp(self,3,Rect2(-7,-2,width+14,106))
	elif kind in ["root","log"]:
		Art.stamp(self,1,Rect2(-6,-23,width+12,85))
	elif kind=="bridge":
		Art.stamp(self,2,Rect2(-6,-16,width+12,74))
	elif kind=="branch":
		Art.stamp(self,5,Rect2(-6,-32,width+12,75))
	else:
		Art.stamp(self,0,Rect2(-5,-12,width+10,79),Color("ffb09a") if kind=="crumble" else Color.WHITE)
		if kind=="crumble":
			for i in [0.3,0.7]:
				draw_polyline([Vector2(width*i,0),Vector2(width*i+8,19),Vector2(width*i-5,42)],Color("321f21"),3)
	draw_line(Vector2.ZERO,Vector2(width,0),Color("ffdda690" if kind in ["bridge","log","branch","root","cap"] else "bcfbd690"),2,true)
