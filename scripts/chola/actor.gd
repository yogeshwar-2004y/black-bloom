extends Node2D

const SHEETS = [preload("res://assets/chola/idle.png"),preload("res://assets/chola/people.png"),preload("res://assets/chola/step.png"),preload("res://assets/chola/attack.png")]
var kind := 0
var speaking := false
var time := 0.0

static func cell(frame: int,id: int) -> Rect2:
	var size: Vector2 = SHEETS[frame].get_size()/Vector2(3,2)
	return Rect2(Vector2(id%3,id/3)*size+Vector2(3,3),size-Vector2(6,6))

func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = preload("res://scripts/chola/matte.gdshader")

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var g = get_parent()
	var facing := -1.0
	var height: float = [135,135,151,152,120,126][kind]
	var frame := 3 if speaking and sin(time*3)>0 else 0
	var tilt := 0.0
	var tint := Color.WHITE
	var lift := 0.0
	if kind==3 and g.site==3:
		facing = -1 if g.hero.position.x<position.x else 1
	if g is CharacterBody2D:
		facing = g.face
		if absf(g.velocity.x)>1:
			frame = 1+int(g.pace/31)%2
			lift = -3*absf(sin(g.pace/20))
		match g.state:
			g.LOOK_AROUND,g.SEARCH: tilt = 0.09*sin(g.age*6)
			g.ALERT,g.SUSPICIOUS: frame = 1
			g.ATTACK_TELEGRAPH: tilt = -0.21*g.age/g.warning
			g.ATTACK:
				frame = 3
				lift = 7
			g.ATTACK_RECOVERY: tilt = 0.16*(1-g.age/0.72)
			g.STAGGER,g.HURT: tilt = -0.24
			g.DEATH:
				tilt = -minf(g.age*3,1.5)
				tint.a = maxf(0,1-g.age*0.65)
		if g.flash>0: tint = Color(2,1.3,1)
		if g.state!=g.DEATH and (g.meter>0 or g.state in [g.SEARCH,g.INVESTIGATE,g.ATTACK_TELEGRAPH,g.CHASE]):
			var top := Vector2(0,-height-24)
			var hot: bool = g.state in [g.ATTACK_TELEGRAPH,g.CHASE,g.ALERT,g.ATTACK]
			draw_circle(top,17,Color("190e18e8"))
			draw_arc(top,17,-PI/2,TAU*maxf(0.05,g.meter)-PI/2,36,Color("ff6040" if hot else "ffda75"),3,true)
			draw_string(ThemeDB.fallback_font,top+Vector2(-15,7),"!" if hot else "?",HORIZONTAL_ALIGNMENT_CENTER,30,21)
	elif kind==4 and position.x>2000:
		position.x = 2140+sin(time)*70
		frame = 1+int(time*4)%2
		facing = signf(cos(time))
	draw_set_transform(Vector2.ZERO,0,Vector2(1,0.16))
	draw_circle(Vector2.ZERO,42,Color(0.04,0.02,0.07,0.48*tint.a))
	draw_set_transform(Vector2(0,lift),tilt*facing,Vector2(facing,1))
	height += sin(time*2.5)*1.2
	if kind==3:
		var q = preload("res://scripts/journey/queen.gd")
		var src: Rect2 = q.cell(5 if frame==3 else 4)
		var width := height*src.size.aspect()
		draw_texture_rect_region(q.SHEET,Rect2(-width/2,-height,width,height),src)
		return
	draw_texture_rect_region(SHEETS[frame],Rect2(-height/2,-height,height,height),cell(frame,kind),tint)
