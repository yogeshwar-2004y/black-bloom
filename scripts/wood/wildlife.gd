extends Node2D
const SHEET := preload("res://assets/wood/animals.png")
const Art = preload("res://scripts/wood/art.gd")
var species: String
var home: Vector2
var stop: float
var state := "idle"
var age := 0.0
var next := 0.0
var alarm := false
var frame := 0
var noise := 0.0
var distance := 0.0
var start := 0.0

@onready var world := get_parent()

func setup(row: Array) -> void:
	species = row[0]
	home = Vector2(row[1],row[2])
	position = home
	stop = row[3]
	z_index = 3
	next = randf_range(1.2,2.6)
	noise = randf_range(2.8,6.8)
	if species=="bird":
		frame = 4
		state = "perch"
	elif species=="peacock":
		frame = 12
	elif species=="monkey":
		frame = 8
	else:
		state = "graze"
		frame = 1

func change(to: String, length: float) -> void:
	state = to
	age = 0
	next = length
	start = position.x

func sound(key: String) -> void:
	world.call_at(key,position,0.64)

func _ready() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/effects/bark.gdshader")
	material = mat

func _process(delta: float) -> void:
	distance = position.distance_to(world.hero.position)
	if distance>1000:
		if alarm and home.distance_to(world.hero.position)>1000:
			position = home
			alarm = false
			change({"deer":"graze","bird":"perch"}.get(species,"idle"),randf_range(1.5,4))
		return
	noise -= delta
	age += delta
	if noise<0:
		noise = randf_range(6,16)
		sound({"bird":"bird","monkey":"langur","deer":"snort","peacock":"distant"}[species])
	if not alarm and distance<(183 if species=="deer" else 297):
		alarm = true
		change("alert",randf_range(0.2,0.46))
		sound({"bird":"bird","monkey":"twig","deer":"bark_call","peacock":"distant"}[species])
	if species=="deer":
		_deer()
	elif species=="monkey":
		_langur()
	else:
		_bird()
	queue_redraw()

func _deer() -> void:
	match state:
		"graze","idle","rest":
			frame = 1 if state=="graze" else 0
			if age>next:
				if alarm or position.x>home.x+41:
					change("idle" if state=="graze" else "graze",randf_range(1.5,4))
				else:
					change("walk",1.3)
		"walk":
			position.x = start+age*22
			frame = 2 if int(age*5)%2 else 0
			if age>next:
				change("graze",3)
		"alert":
			frame = 0
			if age>next:
				sound("hoof")
				change("trot",0.38)
		"trot":
			frame = 2 if int(age*8)%2 else 0
			position.x = start+age*115
			if age>next:
				sound("hoof")
				change("flee",1.18)
		"flee":
			var t := minf(1,age/next)
			position.x = lerpf(start,stop,t)
			position.y = home.y-51*sin(PI*clampf((t-0.21)/0.54,0,1))
			frame = 3 if t>0.21 and t<0.75 else (2 if int(age*10)%2 else 0)
			if age>=next:
				position.y = home.y
				sound("brush")
				change("rest",2)

func _bird() -> void:
	var peacock := species=="peacock"
	if state=="alert" and age>=next:
		sound("flap")
		change("flight",randf_range(1.6,2.3))
	if state=="flight":
		var t := minf(1,age/next)
		position = Vector2(lerpf(start,stop,t),home.y-146*sin(t*PI))
		frame = 13 if peacock else 6+int(age*10)%2
		if t>=1:
			change("perch",4)
	else:
		frame = 12 if peacock else (4 if fmod(age,3.2)<2.35 else 5)

func _langur() -> void:
	match state:
		"alert":
			frame = 8
			if age>next:
				change("climb",0.68)
				sound("creak")
		"climb":
			frame = 9
			position.y = home.y-68*smoothstep(0,next,age)
			if age>next:
				change("move",0.50)
		"move":
			frame = 10
			position.x = start+age*118
			if age>next:
				sound("twig")
				change("leap",0.94)
		"leap":
			var t := minf(1,age/next)
			position = Vector2(lerpf(start,stop,t),home.y-68*(1-t)-86*sin(t*PI))
			frame = 11
			if t>=1:
				change("rest",4)
		_:
			frame = 8

func _draw() -> void:
	if species in ["monkey","bird"]:
		for x in [home.x,stop]:
			Art.stamp(self,5,Rect2(x-position.x-97,home.y-position.y-36,187,77))
	var size := 105.0 if species=="deer" else (45.0 if species=="bird" else 77.0)
	var cell := SHEET.get_size()/4.0
	var src := Rect2(Vector2(frame%4,frame/4)*cell,cell)
	var bob := sin(age*3)*1.1
	if state in ["walk","trot","move"]:
		bob -= 3*absf(sin(age*14))
	if state=="alert":
		bob -= 3
	if frame==13:
		bob += sin(age*18)*6
	draw_set_transform(Vector2(0,bob),0.015*sin(age*2.4))
	draw_texture_rect_region(SHEET,Rect2(-size/2,-size*0.94,size,size),src)
