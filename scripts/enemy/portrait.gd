extends Node2D
const GUARD := preload("res://assets/characters/forest/guardian.png")
const CAT := preload("res://assets/characters/forest/stalker.png")
@onready var actor := get_parent()
const AMBER := Color("ffbf5b")
const RED := Color("ff5365")

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var a := actor
	var big: bool = a.boss
	var t: float = a.age
	var tint := RED if a.phase==2 else AMBER
	var index := 0
	var bob := 2*sin(t*4)
	var fade := 1.0
	match a.state:
		a.PATROL,a.CHASE:
			index = [0,1,0,2][int(a.pace/17)%4]
			bob = -absf(sin(a.pace/10))*5
		a.ENTRANCE:
			index = 3
			fade = smoothstep(0,1,t)
			bob = -80*(1-fade)
		a.ALERT,a.TRANSITION:
			index = 3
			draw_arc(Vector2(0,-80),t*230,0,TAU,72,Color(tint,maxf(0,1-t)),4,true)
		a.ATTACK_TELEGRAPH:
			index = 6 if a.move=="Ground Slam" else 4
			var width: float = {"Lunge":142,"Root Sweep":275,"Thorn Rush":505,"Ground Slam":108}[a.move]
			for side in ([-1,1] if a.move=="Ground Slam" else [a.face]):
				var tip := Vector2(width*side,-3)
				draw_line(Vector2(0,-3),tip,Color(RED,0.42),9)
				draw_line(Vector2(0,-3),tip*t/a.warning,tint,5)
				draw_line(tip,tip+Vector2(-side*12,-13),tint,4)
		a.ATTACK:
			index = 5
			if a.move=="Ground Slam":
				for side in [-1,1]:
					for i in 9:
						var base := Vector2((a.wave-i*5)*side,0)
						draw_line(base,base+Vector2(-side*9,-34+i*4),Color(tint,1-i*0.11),5,true)
			elif a.move=="Root Sweep":
				for i in 28:
					var base := Vector2(i*10*a.face,-10+6*sin(i*0.7))
					draw_line(base,base+Vector2(-15*a.face,-20-12*sin(i)),tint,5,true)
					draw_line(base,base-Vector2(12*a.face,0),Color("864331"),11)
		a.ATTACK_RECOVERY:
			index = 4 if t<0.32 else 0
		a.HURT,a.STAGGER:
			index = 7
		a.DEATH:
			index = 7 if t<0.28 else 8
			fade = 1-smoothstep(0.55,1.45,t)
	if a.flash>0 and a.state!=a.DEATH:
		index = 7
	var image: Texture2D = GUARD if big else CAT
	var cell := image.get_size()/3
	var src := Rect2(Vector2(index%3,index/3)*cell,cell)
	var w := 285.0 if big else 115.0
	var feet: float = ([125,125,126,121,118,114,126,126,125] if big else [131,131,131,127,127,127,130,130,129])[index]
	draw_set_transform(Vector2.ZERO,0,Vector2(-a.face,1))
	var light := Color(1.46,0.66,0.81) if a.phase==2 else Color.WHITE
	if a.flash>0:
		light = Color(2.6,2.1,1.5)
	light.a = fade
	draw_texture_rect_region(image,Rect2(-w/2,-w*feet/153.33+bob,w,w),src,light)

func _ready() -> void:
	if get_parent().boss:
		var cutout := ShaderMaterial.new()
		cutout.shader = preload("res://assets/effects/bark.gdshader")
		material = cutout
