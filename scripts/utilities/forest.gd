extends Node2D

const PLATE := preload("res://assets/environments/backgrounds/sacred_grove.png")
var time := 0.0
var travel := Vector2.ZERO
var mist := Sprite2D.new()
var grove := Sprite2D.new()
var atmosphere := Node2D.new()

func _ready() -> void:
	grove.texture = PLATE
	grove.centered = false
	grove.scale = Vector2.ONE*maxf(1420.0/PLATE.get_width(),800.0/PLATE.get_height())
	add_child(grove)
	var noise := FastNoiseLite.new()
	noise.frequency = 0.017
	var texture := NoiseTexture2D.new()
	texture.noise = noise
	texture.seamless = true
	texture.width = 512
	texture.height = 128
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(0.35,0.71,0.76,0),Color(0.62,0.86,0.83,0.25)])
	texture.color_ramp = ramp
	mist.texture = texture
	mist.scale = Vector2(3.8,2)
	var material_fx := ShaderMaterial.new()
	material_fx.shader = preload("res://assets/effects/mist.gdshader")
	mist.material = material_fx
	add_child(mist)
	atmosphere.draw.connect(_sparkles)
	add_child(atmosphere)

func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera:
		travel = camera.get_screen_center_position()-Vector2(640,360)
	time += delta
	grove.position = -travel*Vector2(0.055,0.22)
	mist.position = Vector2(750+sin(time*0.14)*93,403+sin(time*0.29)*11)-travel*Vector2(0.13,0.32)
	atmosphere.queue_redraw()

func _sparkles() -> void:
	for i in 65:
		var p := Vector2(fposmod(i*239+time*6-travel.x*0.23,1280),150+i*137%490+12*sin(time+i))
		atmosphere.draw_circle(p,5,Color(1,0.85,0.3,0.08))
		atmosphere.draw_circle(p,1.5,Color(1,0.9,0.55,0.55+0.4*sin(i+time)))
	for i in 19:
		var leaf := Vector2(fposmod(i*113+time*18+20*sin(time+i)-travel.x*0.38,1310)-15,fposmod(i*171+time*24,760)-20)
		var axis := Vector2.from_angle(sin(time+i)*1.3)*5
		atmosphere.draw_colored_polygon([leaf-axis,leaf+axis.orthogonal()*0.38,leaf+axis,leaf-axis.orthogonal()*0.22],Color(0.79,0.63,0.24,0.42))
