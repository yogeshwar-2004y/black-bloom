extends Node2D
const PLATES := [preload("res://assets/wood/chera.png"),preload("res://assets/wood/river.png"),
	preload("res://assets/wood/shrine.png"),preload("res://assets/environments/backgrounds/sacred_grove.png"),
	preload("res://assets/wood/heights.png"),preload("res://assets/environments/backgrounds/lotus_sanctum.png")]
const TREES := preload("res://assets/wood/trees.png")
const SWITCH := [1280,2670,3930,6080,9820]
@onready var world := get_parent().get_parent()
var drift := Vector2.ZERO
var mist := Sprite2D.new()

func _ready() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.018
	var fog := NoiseTexture2D.new()
	fog.noise = noise
	fog.width = 512
	fog.height = 128
	fog.seamless = true
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(0.3,0.61,0.73,0),Color(0.8,1,0.93,0.22)])
	fog.color_ramp = gradient
	mist.texture = fog
	mist.scale = Vector2(3.7,2)
	var fx := ShaderMaterial.new()
	fx.shader = preload("res://assets/effects/mist.gdshader")
	mist.material = fx
	add_child(mist)

func _process(_delta: float) -> void:
	drift = world.camera.get_screen_center_position()-Vector2(640,360)
	mist.position = Vector2(650+sin(world.elapsed*0.2)*95,421+cos(world.elapsed*0.33)*18)
	queue_redraw()

func _draw() -> void:
	var x := drift.x+640
	for i in PLATES.size():
		var start: int = SWITCH[i-1] if i else 0
		if i<SWITCH.size() and x>SWITCH[i]+365:
			continue
		var opacity := smoothstep(start-360,start+360,x) if i else 1.0
		if opacity>0:
			var offset := clampf((x-start)*0.09+40,0,290)
			draw_texture_rect(PLATES[i],Rect2(-offset,-92-drift.y*0.068,1580,889),false,Color(1,1,1,opacity))
	draw_rect(Rect2(0,0,1280,720),Color(0.01,0.05,0.10,0.13+0.19*smoothstep(840,4950,x)))
	var sz := TREES.get_size()
	for i in 12:
		var px := 1050+i*540-drift.x*0.56
		if px< -420 or px>1280:
			continue
		var w := 310+90*sin(i*65.0)
		draw_texture_rect_region(TREES,Rect2(px,-106+53*cos(i)-drift.y*0.033,w,880),Rect2(0,0,sz.x*0.57,sz.y),Color(0.48,0.65,0.73,0.66))
	for i in 5:
		var px := fposmod(i*352-drift.x*0.23+17*sin(world.elapsed*0.13+i),1700)
		draw_colored_polygon([Vector2(px,0),Vector2(px+56,0),Vector2(px-221,606),Vector2(px-373,610)],Color(1,0.91,0.66,0.023))
