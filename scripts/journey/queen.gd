extends CharacterBody2D
const SHEET = preload("res://assets/journey/queen.png")
enum {IDLE,FOLLOW,WAIT,OBSERVE,ALERT,ASSIST,DIALOGUE,CINEMATIC,RECOVER}
var state := IDLE
var face := 1.0
var clock := 0.0
var turn := 0.0
var stride := 0.0
var side := -1.0
var ward := 0.0
var concern := 0.0
var landing := 0.0
var jump_count := 0
@onready var w := get_parent()

static func cell(i: int) -> Rect2:
	var regions := [Rect2(13,0,130,180),Rect2(160,0,122,180),Rect2(310,0,114,180),Rect2(451,0,144,180),Rect2(22,185,90,202),Rect2(151,185,121,202),Rect2(274,185,144,173),Rect2(409,185,191,202)]
	var r: Rect2 = regions[i]
	var ratio: Vector2 = SHEET.get_size()/Vector2(600,400)
	return Rect2(r.position*ratio,r.size*ratio)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	floor_snap_length = 12
	var c := CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = Vector2(30,80)
	c.position.y = -40
	add_child(c)
	process_mode = Node.PROCESS_MODE_ALWAYS
	w.hero.health.damage_received.connect(func(_a,_d,_s,_i): concern=2.3)

func _physics_process(dt: float) -> void:
	clock += dt
	queue_redraw()
	if get_tree().paused:
		if w.talk.pages.size()>0: state = DIALOGUE
		return
	ward = maxf(0,ward-dt)
	concern = maxf(0,concern-dt)
	landing = maxf(0,landing-dt)
	var h = w.hero
	var dx: float = position.x-h.position.x
	if absf(dx)>45: side = signf(dx)
	var target: float = h.position.x+side*103
	var deck = w.vessel() if w.has_method("vessel") else null
	if deck and (deck.moving or deck.aboard(h)):
		target = deck.position.x+(76 if h.position.x>deck.position.x+175 else 272)
	elif deck and deck.done and h.position.x>deck.position.x+350:
		target = maxf(target,deck.position.x+387)
	if w.has_method("companion_target"):
		target = w.companion_target(target)
	elif w.story.seen.has("gate"): target = clampf(h.position.x-95,14300,14850)
	var previous_face := face
	var gap := target-position.x
	if absf(gap)>9:
		face = signf(gap)
		state = FOLLOW
	else:
		face = -side
		state = OBSERVE if sin(clock)>0.1 else IDLE
	turn = 0.16 if face!=previous_face else maxf(0,turn-dt)
	var speed := clampf(gap*7,-342,342) if absf(gap)>5 else 0.0
	if not h.is_on_floor() and absf(dx)<145 and not deck:
		speed = 0
		state = WAIT
	if absf(dx)<62 and absf(position.y-h.position.y)<65 and is_on_floor() and absf(h.velocity.x)>90 and h.velocity.x*side>0 and not deck:
		velocity.y = -510
		jump_count += 1
	elif is_on_floor() and is_on_wall() and absf(gap)>10:
		velocity.y = -605
		jump_count += 1
	velocity.x = move_toward(velocity.x,speed,dt*2300)
	velocity.y += 1450*dt
	var drop := velocity.y
	move_and_slide()
	stride += absf(velocity.x)*dt
	if is_on_floor() and drop>275: landing = 0.18
	if landing>0: state = RECOVER
	var danger: bool = w.danger_near() if w.has_method("danger_near") else w.beast.active
	if concern>0 or danger: state = ALERT
	if w.reveal_time>0 and not danger: state = CINEMATIC
	if ward>0: state = ASSIST

func _draw() -> void:
	var frame := 4
	if absf(velocity.x)>20:
		frame = int(stride/(28 if absf(velocity.x)>160 else 19))%4
	if state in [OBSERVE,ALERT,CINEMATIC] and absf(velocity.x)<25: frame = 5
	if state==DIALOGUE: frame = 5 if sin(clock*3)>0 else 4
	if not is_on_floor() or state==RECOVER: frame = 6
	if state==ASSIST: frame = 7
	if w.has_method("companion_target"):
		if state==WAIT: frame = 4
		if state==ALERT and is_on_floor(): frame = 5
		if state==DIALOGUE and w.talk.pages.size()>0 and w.talk.pages[w.talk.index][0]!="Chola Queen": frame = 4
	if is_on_floor():
		draw_set_transform(Vector2.ZERO,0,Vector2(1,0.17))
		draw_circle(Vector2.ZERO,36,Color("041c2666"))
	var bank := 0.0
	if w.has_method("companion_target"):
		bank = velocity.x*0.00019 + face*(0.07*sin(turn*PI/0.16)+0.08*sin(landing*PI/0.18))
		if not is_on_floor(): bank += face*clampf(velocity.y*0.00024,-0.1,0.1)
	draw_set_transform(Vector2(0,4),bank,Vector2(face,1))
	var height := 151.0+sin(clock*3)*1.2
	var width := height*cell(frame).size.aspect()
	draw_texture_rect_region(SHEET,Rect2(-width/2,-height,width,height),cell(frame))
	if ward>0:
		draw_arc(Vector2(0,-55),100,-2.9,-0.24,45,Color(0.48,1,0.95,minf(1,ward*2)),4,true)
