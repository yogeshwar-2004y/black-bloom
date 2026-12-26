extends "res://scripts/enemy/creature.gd"

const Sense = preload("res://scripts/chola/perception.gd")
const LOOK_AROUND = 12
const SUSPICIOUS = 13
const INVESTIGATE = 14
const SEARCH = 15
const RETURN_TO_POST = 16
var role := 0
var left := 0.0
var right := 0.0
var meter := 0.0
var last := 0.0
var lost := 0.0
var step := 0.0
var foot := AudioStreamPlayer2D.new()

func setup(a: float,b: float,kind: int) -> void:
	left = a
	right = b
	role = kind
	position = Vector2((a+b)/2,550)
	sight = [320,480,365][role]
	$Hurtbox.max_health = [48,36,80][role]
	$Portrait.kind = role
	foot.bus = "SFX"
	foot.max_distance = 510
	foot.stream = Soundscape.sounds.step
	foot.volume_db = -13
	add_child(foot)

func enter(next: int) -> void:
	if next==DEATH:
		hp.set_deferred("monitorable",false)
		Soundscape.play("wound")
		state = DEATH
		age = 0
		meter = 0
		changed.emit(state)
		return
	super.enter(next)
	if next==ALERT:
		Haptics.pulse("alarm")
		if role==1:
			Soundscape.play("horn",0.48)
			for other in get_parent().guards:
				if other!=self and absf(other.position.x-position.x)<850 and other.state in [PATROL,IDLE,LOOK_AROUND,RETURN_TO_POST]:
					other.last = last
					other.meter = 0.45
					other.enter(INVESTIGATE)

func _strike() -> void:
	if not Sense.clear(self,hero.position):
		return
	if role!=2:
		super._strike()
	elif not connected and absf(hero.position.y-position.y)<65 and (hero.position.x-position.x)*face>=-25 and absf(hero.position.x-position.x)<106:
		connected = true
		if hero.health.take_damage(23,face,position,345):
			Haptics.pulse("guardian")

func _physics_process(delta: float) -> void:
	if state==DEATH:
		age += delta
		return
	if hero.health.dead:
		return
	if state in [ATTACK_TELEGRAPH,ATTACK,ATTACK_RECOVERY,HURT,STAGGER]:
		super._physics_process(delta)
		position.x = clampf(position.x,left,right)
		return
	age += delta
	velocity.x = 0
	var rate := Sense.sample(self,hero) if get_parent().quest.stage<6 else 0.0
	var gap: float = hero.position.x-position.x
	if rate>0:
		last = hero.position.x
		lost = 0
		meter = minf(1,meter+rate*delta)
		if state not in [CHASE,ALERT,SUSPICIOUS]:
			enter(SUSPICIOUS)
			Soundscape.play("select",0.36)
	else:
		lost += delta
		meter = maxf(0,meter-delta*0.45)
	match state:
		IDLE:
			if age>0.5: enter(PATROL)
		PATROL:
			velocity.x = 56*face
			if position.x<=left and face<0 or position.x>=right and face>0:
				enter(LOOK_AROUND)
		LOOK_AROUND:
			if age>0.85:
				face *= -1
				enter(PATROL)
		SUSPICIOUS:
			face = 1 if last>position.x else -1
			if meter>=1: enter(ALERT)
			elif lost>0.35: enter(INVESTIGATE)
		ALERT:
			if age>0.38: enter(CHASE)
		CHASE:
			if lost>0.45 or last<left-105 or last>right+105:
				enter(INVESTIGATE)
			else:
				face = 1 if last>position.x else -1
				if rate>0 and absf(gap)<93:
					enter(ATTACK_TELEGRAPH)
				else: velocity.x = face*195
		INVESTIGATE,RETURN_TO_POST:
			var target := clampf(last,left,right) if state==INVESTIGATE else (left+right)*0.5
			face = signf(target-position.x)
			if absf(target-position.x)<4 or age>5:
				if not face: face = -1
				enter(SEARCH if state==INVESTIGATE else IDLE)
			else: velocity.x = face*107
		SEARCH:
			if age>1.8: enter(RETURN_TO_POST)
			elif age>0.85 and age-delta<=0.85: face *= -1
	velocity.y += delta*1450
	move_and_slide()
	position.x = clampf(position.x,left,right)
	pace += absf(velocity.x)*delta
	if pace-step>62:
		step = pace
		foot.play()
