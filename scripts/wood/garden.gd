extends Node2D
const Art = preload("res://scripts/wood/art.gd")
const Route = preload("res://scripts/wood/path.gd")
const TREES := preload("res://assets/wood/trees.png")
const ANIMALS := preload("res://assets/wood/animals.png")
@onready var world := get_parent()
var hit := 0.0
var time := 0.0
var center := Vector2.ZERO

func _init() -> void:
	name = "Garden"
	z_index = 2

func _process(delta: float) -> void:
	time += delta
	hit = maxf(0,hit-delta)
	center = world.camera.get_screen_center_position()
	queue_redraw()

func light(p: Vector2, radius: float, tint: Color) -> void:
	for j in range(10,0,-1):
		draw_circle(p,radius*j/10,Color(tint,0.048))

func _draw() -> void:
	if center.x>570 and center.x<3400:
		draw_rect(Rect2(1250,582,1420,258),Color("08535ec4"))
		for i in 150:
			var p := Vector2(1250+fposmod(i*119+time*(51+i%10*8),1390),585+i%85+3*sin(time*2+i))
			draw_line(p,p+Vector2(22+i%39,1),Color(0.63,0.98,1,0.32 if i%85<7 else 0.14),1.6,true)
		for i in 45:
			var t := fposmod(time*1.4+i*0.27,1)
			draw_circle(Vector2(1520+sin(i)*55+t*21,582-56*t*(1-t)),2,Color(0.87,1,1,1-t))
	for i in Route.LAMPS.size():
		var p: Vector2 = Route.LAMPS[i]
		if absf(p.x-center.x)>770:
			continue
		var lit: bool = world.lamp>=i
		Art.stamp(self,8,Rect2(p-Vector2(31,85),Vector2(62,85)),Color.WHITE if lit else Color("918977"))
		light(p-Vector2(0,60),62+sin(time*5)*4 if lit else 27,Color.GOLD)
	var items := Route.FRUITS+Route.SEEDS
	for i in items.size():
		var p: Vector2 = items[i]
		if world.collected.has(i) or absf(p.x-center.x)>720:
			continue
		p.y += 4*sin(time*2.4+i)
		var tint := Color("71edff") if i<3 else Color("ff9c39")
		light(p,47+7*sin(time*3+i),tint)
		Art.stamp(self,6 if i<3 else (7 if i<6 else 8),Rect2(p-Vector2(18,24),Vector2(36,48)))
		for j in 7:
			draw_circle(p+Vector2.from_angle(time+j*TAU/7)*30,1.5,tint)
	if absf(center.x-5420)<750 and world.foe.hp.health>0:
		for i in 4:
			Art.stamp(self,4,Rect2(5395+i%2*18,29+i*130,54,150),Color("af457c"))
	if absf(center.x-7840)<800:
		Art.stamp(self,4,Rect2(7809+sin(time)*4,-412,62,538))
	if center.x>9650:
		light(Route.EXIT-Vector2(0,80),128,Color.GOLD)
		Art.stamp(self,8,Rect2(10310,-706,102,151))
	for i in 78:
		var pos := Vector2(fposmod(i*431-center.x*0.81+sin(time+i)*22,1350)-675,fposmod(i*179-center.y*0.82+cos(time*0.62+i)*19,756)-378)+center
		draw_circle(pos,4.0,Color(1,0.86,0.29,0.13))
		draw_circle(pos,1.45,Color(1,0.95,0.5,0.54+0.45*sin(i+time*1.5)))
	for row in Route.RUNS:
		if row[3] not in ["ground","cliff","wall"] or absf(center.x-row[0]-row[2]/2.0)>740+row[2]/2.0:
			continue
		for i in range(12,row[2],14):
			var p := Vector2(row[0]+i,row[1])
			var top := p+Vector2(5*sin(time*1.76+i),-8+6*cos(i))
			draw_line(p,top,Color("8eb863"),1.3,true)
			if i%7==5:
				draw_circle(top,2.6,Color("fa88de") if p.x>4300 else Color("ffd27a"))
			if i%154==12 and i>25:
				var w := 6+12*absf(sin(time*9+i))
				var pt := top+Vector2(36*sin(time*0.7+i),-50+19*sin(time*1.7+i))
				draw_texture_rect_region(ANIMALS,Rect2(pt,Vector2(w,17)),Rect2(ANIMALS.get_size()*Vector2(0.5,0.75),ANIMALS.get_size()/4))
	if hit>0:
		for i in 12:
			var ray := Vector2.from_angle(i*TAU/12)
			var p: Vector2 = world.foe.position-Vector2(0,40)+ray*(0.22-hit)*340
			draw_line(p,p+ray*11,Color(1,0.84,0.52,hit*4),3)
	if world.unlocked>=0 and time-world.unlocked<1.1:
		var t: float = clampf(time-world.unlocked,0,1.1)
		var p: Vector2 = world.hero.position-Vector2(0,46)
		for i in 18:
			var vec := Vector2.from_angle(i*TAU/18+t*3)
			var q := p+vec*t*116 if world.skills.root<3 else p+Vector2(vec.x*80,58-t*160+i%3*16)
			draw_line(q,q+vec*12,Color(world.glow,1.1-t),3,true)
