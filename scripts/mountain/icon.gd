extends Node2D
const Motion = preload("res://scripts/mountain/motion.gd")
func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = preload("res://assets/mountain/motion.gdshader")
@onready var f := get_parent()
func _process(_dt:float) -> void:
	mix_time += _dt
	queue_redraw()
func _draw() -> void:
	var warn:bool = f.state==f.ATTACK_TELEGRAPH
	var strike:bool = f.state==f.ATTACK
	var rise:float = clampf(f.age/f.warning,0,1) if warn else 0
	var death:float = clampf(f.age/1.35,0,1) if f.state==f.DEATH else 0
	var ink := Color("ff713a")
	if warn or strike:
		var r:float = f.reach
		var start:float = -r if f.move in ["Heel","Fault"] else minf(0,r*f.face)
		var span := r-start if f.move in ["Heel","Fault"] else r
		if f.move=="Starfall":
			start = f.mark-f.position.x-r
			span = 2*r
			draw_rect(Rect2(start,-495,span,490),Color(1,0.62,0.2,0.15+0.5*rise))
		draw_line(Vector2(start,-5),Vector2(start+span,-5),ink,6,true)
		draw_line(Vector2(start,-5),Vector2(start+span*rise,-5),Color.WHITE,3,true)
		if strike and f.move=="Fault":
			for side in [-1,1]:
				draw_arc(Vector2(side*f.wave,0),34,PI,TAU,22,Color.GOLD,7,true)
	var h:float = [107,182,315][f.kind]
	if warn:
		var label_height := maxf(h,157)
		draw_rect(Rect2(-96,-label_height-50,192,37),Color("101625ed"))
		draw_string(ThemeDB.fallback_font,Vector2(-96,-label_height-25),f.move,HORIZONTAL_ALIGNMENT_CENTER,192,19,Color("ffdf98"))
	var frame := pose()
	if frame!=current:
		previous = current
		current = frame
		mix_time = 0.0
	var walk := sin(f.pace*0.063)
	draw_set_transform(Vector2.ZERO,0,Vector2(1,0.18))
	draw_circle(Vector2.ZERO,h*0.49,Color("000d2599"))
	var swing := sin(PI*clampf(f.age/0.24,0,1)) if strike else 0.0
	var breath := sin(f.age*3)*0.013
	draw_set_transform(Vector2(f.face*(swing*13-rise*5),3),f.face*(walk*0.012-0.04*rise+0.065*swing),Vector2(f.face,1+breath))
	var tint := Color(1+f.flash*5,1-rise*0.25,1-rise*0.37,1-death)
	var alpha := smoothstep(0,0.065,mix_time) if previous>=0 else 1.0
	if alpha<1: paint(previous,h,Color(tint,tint.a*(1-alpha)))
	paint(frame,h,Color(tint,tint.a*alpha))

var current := -1
var previous := -1
var mix_time := 0.0

func pose() -> int:
	if f.state==f.DEATH: return 7
	if f.state==f.ATTACK:
		if f.boss: return {"Stone fist":2,"Heel":3,"Fault":4,"Starfall":5}[f.move]
		return 3 if f.kind else 5
	if f.state==f.ATTACK_TELEGRAPH:
		if f.boss: return 5 if f.move=="Starfall" else 1
		return 2 if f.kind else 4
	if f.flash>0.07 or f.state==f.HURT: return 6
	if f.state in [f.ENTRANCE,f.TRANSITION]: return 5
	if f.state==f.ATTACK_RECOVERY and f.age<0.42:
		return [1,4,6][f.kind]
	if absf(f.velocity.x)>8:
		var cycle := int(f.pace/34)%4
		if f.kind==0: return [1,2,3,2][cycle]
		if f.kind==1: return cycle%2
	return 0

func paint(index:int,h:float,tint:Color) -> void:
	var tex:Texture2D = Motion.SHEETS[f.kind]
	var rect := Motion.region(f.kind,index)
	var high:float = h*Motion.SCALES[f.kind][index]
	var width := high*rect.size.aspect()
	draw_texture_rect_region(tex,Rect2(-width/2,-high,width,high),rect,tint)
