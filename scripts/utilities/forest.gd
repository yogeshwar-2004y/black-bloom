extends Node2D

var rng := RandomNumberGenerator.new()
var layers: Array[Node2D] = []
var motes := Node2D.new()
var time := 0.0

func _ready() -> void:
	for depth in 3:
		var trees := Node2D.new()
		layers.append(trees)
		trees.draw.connect(_grove.bind(trees,depth))
		add_child(trees)
	add_child(motes)
	motes.draw.connect(_sparkles)

func _process(delta: float) -> void:
	# CanvasLayer is screen aligned. Apply only a fraction of camera travel.
	var camera := get_viewport().get_camera_2d()
	if camera:
		var travel := camera.get_screen_center_position() - Vector2(640,360)
		for depth in layers.size():
			layers[depth].position = -travel * Vector2(0.08,0.04)*(depth+1)
	time += delta
	motes.queue_redraw()

func _sparkles() -> void:
	for i in 65:
		var p := Vector2(fmod(i*239+time*6,1280),150+i*137%490+12*sin(time+i))
		motes.draw_circle(p,5,Color(1,0.85,0.3,0.08))
		motes.draw_circle(p,1.6,Color(1,0.9,0.55,0.55+0.4*sin(i+time)))

func _draw() -> void:
	for y in range(0,720,2):
		draw_rect(Rect2(0,y,1280,2),Color("10152e").lerp(Color("64b4a3"),smoothstep(0,560,y)))
	var moon := Vector2(906,214)
	for r in range(310,70,-4):
		draw_circle(moon,r,Color(0.8,1,0.85,0.009))
	draw_circle(moon,76,Color("fff1c4"))
	for i in 9:
		var width := 24+i*15
		draw_rect(Rect2(906-width/2.0,318+i*18,width,18),Color("40777a"))
		draw_rect(Rect2(900-width/2.0,318+i*18,width+12,4),Color("366875"))
		for x in range(912-width/2,906+width/2,14):
			draw_rect(Rect2(x,324+i*18,4,9),Color("285562"))
	draw_circle(Vector2(906,310),6,Color("efbd79"))

func _grove(layer: Node2D, depth: int) -> void:
	rng.seed = 242+depth
	var shade := Color(["356772","1d4856","102b39"][depth])
	for i in range(-1,19):
		var x := i*156.0+rng.randf_range(-55,55)
		if absf(x-906)<160 or (depth==2 and i%3!=1):
			continue
		var base := Vector2(x,820)
		var bend := Vector2(x+rng.randf_range(-60,60),rng.randf_range(120,255))
		var top := bend+Vector2(rng.randf_range(-115,115),-410)
		var w := Vector2(12+depth*10,0)
		layer.draw_colored_polygon([base-w*2,bend-w,top-w,top+w,bend+w,base+w*2],shade)
		for side in [-1,1]:
			var tip := bend+Vector2(side*rng.randf_range(80,210),-rng.randf_range(60,200))
			layer.draw_colored_polygon([bend-w,bend+w,tip],shade)
			for j in 14:
				var leaf := tip+Vector2(rng.randf_range(-97,97),rng.randf_range(-60,8))
				layer.draw_circle(leaf,rng.randf_range(22,60),shade)
				if j%4==0:
					layer.draw_line(leaf,leaf+Vector2(0,rng.randf_range(70,225)),shade,2)
		for j in 18:
			layer.draw_circle(Vector2(x+rng.randf_range(-120,120),rng.randf_range(525,730)),rng.randf_range(25,105),shade)
