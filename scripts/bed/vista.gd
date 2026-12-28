extends Node2D
const PASS = preload("res://assets/mountain/pass.png")
const SEA = preload("res://assets/journey/lands.png")
const COURT = preload("res://assets/chola/city.png")
const VAULT = preload("res://assets/bed/vault.png")
const ROOTS = preload("res://assets/bed/roots.png")
@onready var w := get_parent().get_parent()

func _process(_delta:float) -> void:
	queue_redraw()

func _draw() -> void:
	var x:float = w.hero.position.x
	var t:float = w.elapsed
	var backdrop := Rect2(-90-80*sin(x/600),-8,1460,740)
	draw_texture_rect(PASS,backdrop,false,Color("ffebcd"))
	draw_texture_rect_region(SEA,backdrop,Rect2(4,686,760,332),Color(1,1,1,smoothstep(480,920,x)))
	draw_texture_rect_region(COURT,backdrop,Rect2(772,686,760,332),Color(1,1,1,smoothstep(1350,1910,x)))
	draw_texture_rect(VAULT,backdrop,false,Color(1,1,1,smoothstep(2150,2540,x)))
	var alpha := smoothstep(3660,4110,x)
	if alpha>0:
		var fill:float = w.flow if w.step!=7 else 8.0
		draw_texture_rect_region(ROOTS,Rect2(0,0,1280,720),Rect2(Vector2.ZERO,ROOTS.get_size()),Color(0.83,0.88,0.95,alpha))
		# Reveal the painted water in sequence, from the inlet to the outlet.
		for i in 128:
			var progress := smoothstep(0.0,0.7,fill-i*0.024)
			draw_rect(Rect2(i*10,401,10,121),Color(0.07,0.05,0.06,0.82*alpha*(1-progress)))
		for i in 105:
			var u := fposmod(i*0.173+t*0.39,1.0)
			var v := sin(i*71.0)
			var p := Vector2(185+416*u,486+19*v+3*sin(17*u+t*3))
			var ink := Color("21112e")
			ink.a = alpha
			if i%3==0:
				p = Vector2(588+v*38+21*sin(u*6+v),475-u*255)
				ink.a = alpha*smoothstep(1.1,2.5,fill)*(1-u)
				draw_line(p,p+Vector2(-4,19),ink,3,true)
			elif i%3==1:
				p.x += 483
				ink = Color(0.63,1,0.94,alpha*smoothstep(2.0,3.8,fill))
				draw_line(p,p+Vector2(22,0),ink,1.7,true)
			elif fill>u*1.5:
				draw_line(p,p+Vector2(14,1),ink,2.8,true)
	for i in 68:
		var p := Vector2(fposmod(i*157-x*0.21,1280),fposmod(i*93-t*10,720))
		draw_circle(p,1.55,Color(1,0.81,0.46,0.33+0.26*sin(t*2+i)))
	draw_rect(Rect2(0,675,1280,45),Color("06131c"))
