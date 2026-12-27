extends Node2D
# Upright enamel inserts sit inside the rotating bronze rings.
const TINT = [Color("ffd466"),Color("ff98ad"),Color("65eee9")]
var mark: int
var lit := false
var rejected := false

func display(active: bool, wrong: bool) -> void:
	if active == lit and wrong == rejected: return
	lit = active
	rejected = wrong
	queue_redraw()

func _draw() -> void:
	var ink: Color = TINT[mark]
	var rim := Color("ff754d") if rejected else (Color("fff2b6") if lit else Color("d6a164"))
	draw_circle(Vector2.ZERO,49,Color("311807"),true,-1,true)
	draw_circle(Vector2.ZERO,46,rim,true,-1,true)
	draw_circle(Vector2.ZERO,43,Color("122030").lerp(ink,0.24 if lit else 0.04),true,-1,true)
	draw_arc(Vector2.ZERO,40,0,TAU,96,Color(rim,0.55),1.2,true)
	for j in 24:
		var v := Vector2.from_angle(j*TAU/24)
		draw_line(v*38,v*(34 if j%3==0 else 36),rim,1.4,true)
	match mark:
		0:
			for j in 8:
				var tip := Vector2.from_angle(j*PI/4)
				var wing := tip.orthogonal()*6
				var end := tip*(33 if j%2==0 else 21)
				draw_colored_polygon([tip*4,tip*9+wing,end,tip*9-wing],ink)
				draw_colored_polygon([tip*4,tip*9+wing,end],ink.darkened(0.43))
			draw_circle(Vector2.ZERO,6,Color("fffbe3"),true,-1,true)
		1:
			for j in range(-2,3):
				var v := Vector2.UP.rotated(j*0.67)
				var b := Vector2(0,13)
				var petal := PackedVector2Array()
				for k in 33:
					var t := k/32.0
					var p: Vector2 = b + v*t*(42-6*abs(j))
					var span := v.orthogonal()*sin(PI*t)*8
					petal.append(p+span)
					if k>0 and k<32: petal.insert(0,p-span)
				draw_colored_polygon(petal,ink.darkened(absf(j)*0.09))
				draw_polyline(petal,Color("652943"),1.6,true)
				draw_line(b,b+v*(32-5*abs(j)),Color("fff0cc"),1.5,true)
			draw_arc(Vector2(0,3),18,0.48,PI-0.48,24,Color("ffe6a2"),4,true)
		2:
			for j in 3:
				var ribbon := PackedVector2Array()
				for x in range(-27,28):
					ribbon.append(Vector2(x,(j-1)*13+5*sin(x*0.13)))
				draw_polyline(ribbon,ink.darkened(j*0.13),6,true)
				draw_polyline(ribbon,Color("e2ffff"),1.5,true)
	if rejected:
		for sign_x in [-1,1]:
			draw_line(Vector2(-9*sign_x,50),Vector2(9*sign_x,68),rim,5,true)
	elif lit:
		draw_polyline([Vector2(-11,58),Vector2(-3,66),Vector2(12,49)],rim,5,true)
