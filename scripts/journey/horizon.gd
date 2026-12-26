extends Node2D
const CITY = preload("res://assets/journey/lands.png")
var weights := [1.0,0.0,0.0,0.0,0.0,0.0]
var fade: Tween
var target := 0
@onready var world := get_parent().get_parent()

func change(index: int) -> void:
	if target==index: return
	target = index
	if fade: fade.kill()
	var start := weights.duplicate()
	fade = create_tween()
	fade.tween_method(func(t: float):
		for i in 6: weights[i] = lerpf(start[i],float(i==index),t),0.0,1.0,1.85)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var total := 0.0
	for i in 6:
		if weights[i]<0.001: continue
		total += weights[i]
		var x := -180.0-135*sin((world.hero.position.x-7290)/1000)
		draw_texture_rect_region(CITY,Rect2(x,-15,1640,740),Rect2(768*(i%2)+4,341*floori(i/2.0)+4,760,332),Color(0.78,0.76,0.81,weights[i]/total))
	for i in 66:
		var pt := Vector2(fposmod(i*157-world.hero.position.x*0.27,1280),fposmod(i*93-world.elapsed*11,720))
		draw_circle(pt,1.6,Color(1,0.86,0.55,0.28+0.24*sin(world.elapsed*2+i)))
	if world.zone==0:
		draw_texture_rect_region(preload("res://assets/chola/city.png"),Rect2(-174,-12,1640,740),Rect2(4,686,760,332),Color(1,1,1,1-smoothstep(415,759,world.hero.position.x)))
	if world.beast.active:
		for i in 165:
			var pt := Vector2(fposmod(197*i-world.elapsed*205,1280),fposmod(i*31+world.elapsed*600,720))
			draw_line(pt,pt+Vector2(-6,20),Color("cdf4ff60"),1,true)
