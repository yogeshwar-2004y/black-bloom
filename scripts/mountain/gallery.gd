extends Node2D
const ART = preload("res://assets/mountain/relics.png")
const MARKS = [4670,4940,5190]
var lights := 0
var lift := 0.0
@onready var w := get_parent()

func _ready() -> void:
	w.terrain.slab(4540,236,310,true)
	w.terrain.slab(4900,236,410,true)
	if w.seen.has(7): lights = 2

func above() -> bool:
	return w.hero.position.x>4520 and w.hero.position.x<5350 and w.hero.position.y<259

func focus() -> int:
	for i in MARKS.size():
		if absf(w.hero.position.x-MARKS[i])<94: return i
	return -1

func hint() -> String:
	if w.seen.has(7): return "Moon pearl recovered    ·    Drop from either end"
	var use := Controls.label("interact")+"   "
	if lights==2: return use+"Read the open niche beneath the middle lamp"
	return use+"Light the lamps    ·    Dawn in the east, then dusk in the west"

func touch() -> void:
	var i := focus()
	if i<0 or w.seen.has(7): return
	if i==1 and lights==2:
		w.memory.read(7)
	elif lights<2:
		lights = lights+1 if i==[2,0][lights] else 0
		Soundscape.play("lamp",0.45)

func _process(dt:float) -> void:
	if w.zone!=4: return
	lift = move_toward(lift,1 if above() else 0,dt*3)
	queue_redraw()

func _draw() -> void:
	for i in MARKS.size():
		var x:int = MARKS[i]
		var lit := lights==2 or (i==2 and lights==1)
		var h := 29.0+lift*117
		draw_texture_rect_region(ART,Rect2(x-h/2,236-h,h,h),Rect2(ART.get_size()*Vector2(0.51,0.49),ART.get_size()*Vector2(0.48,0.50)),Color.WHITE if lit else Color("476778"))
		if lit or i==2:
			for j in 12:
				var age := fposmod(j*0.19+w.elapsed*0.58,1)
				draw_circle(Vector2(x+24*sin(age*6+j),222-h/2-age*90),2,Color(1,0.83,0.35,1-age))
