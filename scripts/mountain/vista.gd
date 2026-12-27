extends Node2D
const PASS = preload("res://assets/mountain/pass.png")
const SEAL = preload("res://assets/mountain/seal.png")
@onready var w := get_parent().get_parent()
var mist := ColorRect.new()
const LANDS = [preload("res://assets/mountain/lands0.png"),preload("res://assets/mountain/lands1.png"),preload("res://assets/mountain/lands2.png"),preload("res://assets/mountain/lands3.png")]
const TONES = ["fff7ea","ecfaff","ffeace","cff4ff","daeaff","defce7","ffd9c8","e2d6ff","e3edff"]
var grade := Color.WHITE
var sunrise := 0.0
var opening := 0.0

func _ready() -> void:
	mist.size = Vector2(1280,720)
	mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mist.material = ShaderMaterial.new()
	mist.material.shader = preload("res://assets/mountain/dawn.gdshader")
	add_child(mist)

func _process(dt: float) -> void:
	if w.seen.has(12): sunrise = move_toward(sunrise,1,dt*0.51)
	if w.seen.has(0): opening = move_toward(opening,1,dt*0.5)
	mist.material.set_shader_parameter("clock",w.elapsed)
	var camera: Vector2 = w.get_node("Camera").get_screen_center_position()
	grade = grade.lerp(Color(TONES[maxi(0,w.zone)]),1-exp(-dt*2.3))
	mist.material.set_shader_parameter("grade",Vector3(grade.r,grade.g,grade.b))
	mist.material.set_shader_parameter("surface",(862-camera.y)/720.0)
	mist.material.set_shader_parameter("falls",smoothstep(2960,3380,camera.x)*(1-smoothstep(4040,4520,camera.x)))
	mist.material.set_shader_parameter("shrine",float(w.zone in [4,8]))
	mist.material.set_shader_parameter("gale",smoothstep(7900,8410,camera.x)*(1-smoothstep(9030,9510,camera.x)))
	queue_redraw()

func _draw() -> void:
	var camera: Vector2 = w.get_node("Camera").get_screen_center_position()
	var x := -145.0-116*sin(camera.x/975)
	draw_texture_rect(PASS,Rect2(x,-50+0.07*camera.y,1570,865),false)
	for i in 7:
		var blend := smoothstep(-225,225,camera.x-w.ZONES[i+2][0])
		if blend<=0: break
		if i<6 and camera.x>w.ZONES[i+3][0]+225: continue
		var tex: Texture2D = LANDS[i/2]
		var half := tex.get_height()/2.0
		var row := i%2
		draw_texture_rect_region(tex,Rect2(x,-64+0.055*camera.y,1570,815),Rect2(0,half*row+2,tex.get_width(),half-4),Color(1,1,1,blend))
		if i==6 and sunrise>0:
			draw_texture_rect_region(tex,Rect2(x,-64+0.055*camera.y,1570,815),Rect2(0,half+2,tex.get_width(),half-4),Color(1,1,1,blend*sunrise))
	var pos := Vector2(620,550)-camera+Vector2(640,360)
	var size := SEAL.get_size()
	for side in 2:
		var dir := side*2-1
		var offset := 330*smoothstep(0,1,opening)*dir
		draw_texture_rect_region(SEAL,Rect2(pos.x+(side-1)*325+offset,pos.y-544,325,560),Rect2(side*size.x/2,0,size.x/2,size.y),Color(1,1,1,1-opening))
	for i in 68:
		var pt := Vector2(fposmod(179*i-w.elapsed*(22+i%20)*(3 if w.zone in [1,7] else 1)-camera.x*0.31,1280),fposmod(91*i+w.elapsed*9+12*sin(w.elapsed+i),720))
		draw_circle(pt,1.5,Color(1,0.9,0.61,0.35+0.3*sin(w.elapsed*2+i)))
	for prop in [[1650,410,2,95],[2010,410,1,342],[2990,410,2,148],[4270,410,1,345],[5790,410,2,235],[6790,410,2,225],[9350,122,1,335],[10770,122,1,465]]:
		decor(prop[2],Vector2(prop[0],prop[1])-camera+Vector2(640,367),prop[3])
	decor(0,Vector2(2480,396)-camera+Vector2(640,360),433)
	if w.zone==3:
		for i in 64:
			var age := fposmod(i*0.17+w.elapsed*0.54,1)
			draw_circle(Vector2(640+sin(i*53.2+age)*610,862-camera.y-age*125),1+age*3,Color(0.86,1,1,0.38*sin(age*PI)))
	if w.zone in [0,1,2,3,5]:
		decor(0,Vector2(55-camera.x*0.2,267),285)
	if w.zone in [1,2,3,5]:
		decor(2,Vector2(1300-90*sin(camera.x*0.003),830),235,Color("608087"))

const DETAIL = preload("res://assets/mountain/detail.png")
func decor(index:int,base:Vector2,height:float,tint:=Color.WHITE) -> void:
	var rect: Rect2 = [Rect2(0,0,290,275),Rect2(292,0,231,263),Rect2(0,278,277,260),Rect2(285,270,253,269)][index]
	var width := height*rect.size.aspect()
	draw_texture_rect_region(DETAIL,Rect2(base.x-width/2,base.y-height,width,height),Rect2(rect.position*DETAIL.get_size()/540,rect.size*DETAIL.get_size()/540),tint)
