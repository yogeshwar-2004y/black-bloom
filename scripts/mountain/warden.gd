extends "res://scripts/enemy/creature.gd"
const CYCLES = [["Stone fist","Heel"],["Fault","Stone fist","Heel"],["Starfall","Fault","Starfall"]]
const TITLES = ["The Awakening","The Mountain’s Wrath","The Last Guardian"]
var kind := 0
var home := 0.0
var mark := 0.0
var reach := 0
var used := {}
func spawn(role:int,x:int,y:int) -> void:
	kind = role
	boss = role==2
	position = Vector2(x,y)
	home = x
	z_index = 3
	$Hurtbox.max_health = [36,68,210][role]
	var shape := RectangleShape2D.new()
	shape.size = [Vector2(82,68),Vector2(88,134),Vector2(148,224)][kind]
	$Hurtbox/Shape.shape = shape
	$Hurtbox/Shape.position.y = -shape.size.y/2

func _ready() -> void:
	hp.damage_received.connect(_wounded)
	if boss:
		add_to_group("guardian")
		hp.monitorable = false

func enter(next:int) -> void:
	state = next
	age = 0
	changed.emit(next)
	match next:
		ENTRANCE:
			get_parent().terrain.body(9240,-780,24,910).name = "ArenaSeal"
			Soundscape.play("awaken")
			Soundscape.location("heart")
			get_parent().reveal_time = 2.4
		ATTACK_TELEGRAPH:
			mark = hero.position.x
			move = CYCLES[phase-1][pattern%CYCLES[phase-1].size()] if boss else ("Bite" if kind==0 else "Hammer")
			pattern += 1
			used[move] = true
			warning = {"Stone fist":0.8,"Heel":0.67,"Fault":0.94,"Starfall":1.14,"Bite":0.46,"Hammer":0.96}[move]
			reach = {"Stone fist":230,"Heel":156,"Fault":480,"Starfall":69,"Bite":139,"Hammer":168}[move]
			Soundscape.play("alert",0.4)
		ATTACK:
			connected = false
			active = 0.81 if move=="Fault" else 0.18
			Soundscape.play("lunge" if kind==0 else ("toll" if boss else "slam"),0.45)
		TRANSITION:
			pattern = 0
			Haptics.pulse("corruption")
			Soundscape.play("rupture")
		DEATH:
			hp.set_deferred("monitorable",false)
			Soundscape.play("release" if boss else "wither")
			get_parent().seen[int(home)] = true
			if boss:
				get_parent().terrain.get_node("ArenaSeal").queue_free()
				get_parent().write_point(Vector2(10000,122))

func _wounded(_amount:int,direction:float,_source:Vector2,impulse:float) -> void:
	flash = 0.16
	if hp.health<=0:
		enter(DEATH)
	elif boss:
		var stage := 3 if hp.health<=70 else (2 if hp.health<=140 else 1)
		if phase!=stage:
			phase = stage
			enter(TRANSITION)
	elif kind==0 or state==ATTACK_RECOVERY:
		force = impulse*direction*0.56
		enter(HURT)

func _physics_process(dt:float) -> void:
	age += dt
	flash = maxf(0,flash-dt)
	if state==DEATH:
		visible = age<1.38
		return
	var dx: float = hero.position.x-position.x
	var distance := absf(dx)
	velocity.x = 0
	match state:
		IDLE:
			if (boss and hero.position.x>=9450) or (not boss and distance<375):
				enter(ENTRANCE if boss else CHASE)
		ENTRANCE,TRANSITION:
			if age>=(1.8 if state==ENTRANCE else 0.68):
				hp.monitorable = true
				enter(CHASE)
		CHASE:
			face = 1 if dx>0 else -1
			if distance<([100,152,208][kind] if phase==1 else 305):
				enter(ATTACK_TELEGRAPH)
			else:
				velocity.x = face*([215,82,128][kind]+38*(phase-1))
		ATTACK_TELEGRAPH:
			if age>=warning: enter(ATTACK)
		ATTACK:
			if kind==0: velocity.x = face*295
			if age>=active: enter(ATTACK_RECOVERY)
			else: _strike()
		ATTACK_RECOVERY:
			if kind==0 and age<0.38: velocity.x = -face*187
			if age>=(1.06 if boss else 0.76): enter(CHASE)
		HURT:
			velocity.x = force
			force = move_toward(force,0,dt*900)
			if age>0.23: enter(CHASE)
	velocity.y += 1450*dt
	move_and_slide()
	position.x = clampf(position.x,9490 if boss else home-335,10730 if boss else home+335)
	pace += absf(velocity.x)*dt

func _strike() -> void:
	if connected: return
	var dx: float = hero.position.x-position.x
	var height: float = position.y-hero.position.y
	var hit := dx*face>=-30 and dx*face<(84 if kind==0 else reach) and height<76
	if move=="Fault":
		wave = age*600
		hit = absf(absf(dx)-wave)<34 and height<38
	elif move=="Starfall":
		hit = absf(hero.position.x-mark)<reach
	elif move=="Heel": hit = absf(dx)<reach and height<45
	if hit:
		connected = true
		hero.health.take_damage([10,16,19][kind],signf(dx),position,230)
