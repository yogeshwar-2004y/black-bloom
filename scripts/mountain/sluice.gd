extends Node2D
const MARKS = ["Star","Flower","River"]
const ORDER = [2,0,1]
const ART = preload("res://assets/mountain/detail.png")
var angles := [0.0,0.0,0.0]
var step := 0
var door: StaticBody2D
var wrong_index := -1
var inserts := []
var warning := 0.0
var fall := 0.0
var target := Vector2.ZERO
@onready var w := get_parent()
func _ready() -> void:
	z_index = 1
	for i in 3:
		var insert := preload("res://scripts/mountain/inlay.gd").new()
		insert.mark = i
		insert.position = Vector2(4690+i*265,303)
		add_child(insert)
		inserts.append(insert)
	if w.seen.has(9): step = 3
	if not w.seen.has(9): door = w.terrain.body(5520,-650,60,1060)

func focus() -> int:
	for i in 3:
		if absf(w.hero.position.x-4690-i*265)<98: return i
	return -1

func turn(index:int) -> void:
	if index<0 or step==3: return
	if ORDER[step]!=index:
		step = 0
		wrong_index = index
		warning = 1.3
		Haptics.pulse("hurt")
	else:
		step += 1
		warning = 0
	Soundscape.play("grind",0.23)
	if step==3:
		door.queue_free()
		w.seen[9] = true
		w.queen.ward = 2
		w.checkpoint(5630,410)

func _physics_process(dt:float) -> void:
	queue_redraw()
	warning = maxf(0,warning-dt)
	var h = w.hero
	if fall<=0 and (absf(h.position.x-4460)<92 or w.zone==7):
		target = Vector2(h.position.x,410)
		for r in w.terrain.RUNS:
			if r[0]<=target.x: target.y = r[1]
		fall = 2.8
	if fall>0:
		fall -= dt
		if fall<1.65 and fall+dt>=1.65 and absf(h.position.x-target.x)<59:
			h.health.take_damage(12,1,target,135)

func _draw() -> void:
	if fall>1.63:
		draw_arc(target,57,PI,TAU,30,Color("ff955c"),5,true)
		var y := target.y-490+450*pow((2.8-fall)/1.17,4)
		draw_texture_rect_region(ART,Rect2(target.x-38,y-40,76,80),Rect2(ART.get_size()*Vector2(0.68,0.11),ART.get_size()*0.2),Color("ffb890"))
	if w.zone not in [3,4,5]: return
	for i in 3:
		var p := Vector2(4690+i*265,410)
		var lit: bool = w.seen.has(9) or ORDER.find(i)<step
		inserts[i].display(lit,warning>0 and wrong_index==i)
		angles[i] = lerpf(angles[i],PI if lit else 0.0,1-exp(-get_process_delta_time()*5))
		draw_set_transform(Vector2(p.x,303),angles[i])
		draw_texture_rect_region(ART,Rect2(-100,-109,200,216),Rect2(ART.get_size()*Vector2(0.53,0.5),ART.get_size()*Vector2(0.46,0.49)),Color("80fffa") if lit else Color("a59080"))
		draw_set_transform(Vector2.ZERO)
		if w.gallery.above(): continue
		draw_rect(Rect2(p.x-64,154,128,37),Color("0e1326"))
		var label := str(MARKS[i])
		var text_color := Color("ffdc96")
		if warning>0 and i==wrong_index:
			label += "  ×"
			text_color = Color("ff956c")
		elif lit:
			label = "%d  ·  %s" % [ORDER.find(i)+1,label]
			text_color = Color.CYAN
		draw_string(ThemeDB.fallback_font,p+Vector2(-64,-230),label,HORIZONTAL_ALIGNMENT_CENTER,128,20,text_color)
	if not w.seen.has(9):
		draw_texture_rect(preload("res://assets/mountain/seal.png"),Rect2(5370,-165,377,580),false)
