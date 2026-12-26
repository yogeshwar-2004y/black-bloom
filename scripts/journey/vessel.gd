extends AnimatableBody2D

const RAFT = preload("res://assets/wood/raft.png")
const ART = preload("res://assets/journey/relics.png")
const WIDTH := 350.0
var start := 0.0
var end := 0.0
var ship := false
var moving := false
var done := false
var t := 0.0
var elapsed := 0.0
var roll := 0.0
var damage := 0
var timber := 0.0
@onready var w := get_parent()

func setup(a: float,b: float,sea: bool) -> void:
	start = a
	end = b
	ship = sea
	position = Vector2(a,550)
	collision_layer = 1
	add_to_group("timber")
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(WIDTH,24)
	shape.position = Vector2(WIDTH/2,12)
	add_child(shape)

func aboard(body) -> bool:
	return body.is_on_floor() and absf(body.position.y-position.y)<8 and body.position.x>position.x+4 and body.position.x<position.x+WIDTH-4

func cast_off() -> void:
	if not moving and not done and aboard(w.hero) and aboard(w.queen):
		moving = true
		Soundscape.play("creak")
		w.reveal(2.2)

func _physics_process(dt: float) -> void:
	elapsed += dt
	roll = move_toward(roll,0,dt*0.12)
	if moving:
		if not ship or t<0.36 or w.beast.escaped:
			t = minf(1,t+dt/(16.0 if ship else 10.0))
		elif not w.beast.active:
			w.beast.begin()
		timber -= dt
		if timber<=0:
			timber = 3.8
			Soundscape.play("creak",0.22)
		if t>=1:
			done = true
			moving = false
			w.landed(self)
	position = Vector2(lerpf(start,end,smoothstep(0,1,t)),550+sin(elapsed*1.7)*(4 if ship else 1.5) if moving else 550)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(175,0),sin(elapsed*1.9)*0.009+roll*sin(elapsed*10))
	if ship:
		draw_texture_rect_region(ART,Rect2(-245,-233,490,300),w.region(2))
	else:
		draw_texture_rect(RAFT,Rect2(-187,-73,374,117),false)
	draw_set_transform(Vector2.ZERO)
	for i in 28:
		var age := fposmod(elapsed*0.7+i*0.137,1)
		var p := Vector2(fposmod(i*37-elapsed*59,450)-50,30+20*sin(i))
		draw_arc(p,5+age*20,0.1,PI-0.1,16,Color(0.72,1,1,(1-age)*0.48),2,true)
	if damage:
		for i in damage:
			draw_line(Vector2(150+i*39,8),Vector2(138+i*39,38),Color("301a19"),4,true)
