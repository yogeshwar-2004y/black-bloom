extends AnimatableBody2D
const PLATES := preload("res://assets/wood/raft.png")
const ORIGIN := Vector2(1410,620)
const DESTINATION := Vector2(2470,620)
const WIDTH := 192.0
var shape := CollisionShape2D.new()
var progress := 0.0
var moving := false
var time := 0.0
var splash := 0.0
var direction := 1.0
var timber := 0.0
@onready var world := get_parent()

func _ready() -> void:
	collision_layer = 1
	var deck := RectangleShape2D.new()
	deck.size = Vector2(WIDTH,20)
	shape.shape = deck
	shape.position = Vector2(WIDTH/2,10)
	shape.one_way_collision = true
	add_child(shape)
	reset()
	add_to_group("timber")

func reset() -> void:
	progress = 0
	moving = false
	direction = 1
	position = ORIGIN
	time = 0
	splash = 0
	timber = 0

func boarded() -> bool:
	var hero: CharacterBody2D = world.hero
	return hero.is_on_floor() and hero.position.x>position.x-10 and hero.position.x<position.x+WIDTH+10 and absf(hero.position.y-position.y)<5

func activate() -> bool:
	if moving or not boarded():
		return false
	direction = 1 if progress<0.5 else -1
	moving = true
	splash = 1
	world.call_at("creak",position,0.35)
	world.notify("The current carries the raft. Jump to leave.",2)
	return true

func _physics_process(delta: float) -> void:
	time += delta
	splash = move_toward(splash,0,delta*0.8)
	if moving:
		progress = clampf(progress+direction*delta/12,0,1)
		timber -= delta
		if timber<=0:
			world.call_at("creak",position,0.19)
			timber = randf_range(3.7,5.5)
		if progress>=1 or progress<=0:
			moving = false
			splash = 1
			world.notify("Riverbank reached    ·    Jump onto the landing")
	# AnimatableBody2D reports platform velocity to CharacterBody2D.
	# The collision deck stays horizontal while the illustrated logs rotate slightly.
	position = ORIGIN.lerp(DESTINATION,smoothstep(0,1,progress))+Vector2(0,sin(time*1.1)*1.4)
	queue_redraw()

func _draw() -> void:
	var tilt := sin(time*0.9)*0.009
	draw_set_transform(Vector2(WIDTH/2,9),tilt)
	draw_ellipse_shadow()
	draw_texture_rect(PLATES,Rect2(-WIDTH/2-8,-50,WIDTH+16,72),false)
	draw_set_transform(Vector2.ZERO)
	for i in 16:
		var t := fposmod(time*0.6+i*0.061,1)
		var x := fposmod(i*37-time*48*direction,WIDTH+78)-39
		draw_arc(Vector2(x,18+i%3*4),6+22*t,0.08,PI-0.08,20,Color(0.67,0.94,0.91,(1-t)*(0.3 if moving else 0.11)),1.4,true)
	if splash>0:
		for i in 8:
			var x := i*WIDTH/7
			draw_circle(Vector2(x,15-sin((1-splash)*PI)*17),1.5,Color(0.8,1,1,splash*0.6))

func draw_ellipse_shadow() -> void:
	draw_set_transform(Vector2(0,14),0,Vector2(1,0.12))
	draw_circle(Vector2.ZERO,WIDTH*0.54,Color("061b2280"))
	draw_set_transform(Vector2(WIDTH/2,9),sin(time*0.9)*0.009)
