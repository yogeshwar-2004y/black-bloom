extends Node2D
const KING = preload("res://assets/mountain/guardian.png")
const PAIR = preload("res://assets/mountain/foes.png")
@onready var f := get_parent()
func _process(_dt:float) -> void:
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
		draw_rect(Rect2(-96,-h-50,192,37),Color("101625ed"))
		draw_string(ThemeDB.fallback_font,Vector2(-96,-h-25),f.move,HORIZONTAL_ALIGNMENT_CENTER,192,19,Color("ffdf98"))
	var tex: Texture2D = KING if f.boss else PAIR
	var cell := Rect2(Vector2.ZERO,tex.get_size())
	if not f.boss:
		cell.position.y = tex.get_height()*(0.43 if f.kind else 0.063)
		cell.size.y *= 0.557 if f.kind else 0.33
	var width := cell.size.aspect()*h
	var walk := sin(f.pace*0.063)
	draw_set_transform(Vector2.ZERO,0,Vector2(1,0.18))
	draw_circle(Vector2.ZERO,width*0.38,Color("000d2599"))
	var swing := sin(PI*clampf(f.age/0.28,0,1)) if strike else 0.0
	var breath := sin(f.age*3)*0.013
	draw_set_transform(Vector2(f.face*(swing*23-rise*8),4-5*absf(walk)),f.face*(walk*0.035-0.15*rise+0.27*swing+death*0.79),Vector2(f.face,1+breath-0.55*death))
	var tint := Color(1+f.flash*6,1-rise*0.33,1-rise*0.45,1-death)
	draw_texture_rect_region(tex,Rect2(-width/2,-h,width,h),cell,tint)
