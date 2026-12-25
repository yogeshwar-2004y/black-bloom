extends CharacterBody2D

enum {IDLE,PATROL,ALERT,CHASE,ATTACK_TELEGRAPH,ATTACK,ATTACK_RECOVERY,STAGGER,HURT,DEATH,ENTRANCE,TRANSITION}
signal changed(state: int)
signal impact(point: Vector2, heavy: bool)
@export var boss := false
@export var patrol_offset := 0.0
@export var sight := 400.0
@onready var hero := $"../Arulvendan"
@onready var hp := $Hurtbox
var state := IDLE
var age := 0.0
var phase := 1
var face := -1.0
var move := "Lunge"
var pattern := 0
var flash := 0.0
var connected := false
var force := 0.0
var warning := 0.56
var active := 0.20
var origin := 0.0
var wave := 0.0
var pace := 0.0
const PATTERNS := [["Root Sweep","Ground Slam"],["Thorn Rush","Ground Slam","Root Sweep","Thorn Rush","Root Sweep"]]

func _ready() -> void:
	hp.damage_received.connect(_wounded)
	if boss:
		add_to_group("guardian")
		enter(ENTRANCE)
		Soundscape.play("awaken")

func enter(next: int) -> void:
	state = next
	age = 0
	if state==ALERT:
		Soundscape.play("alert")
	if state==ATTACK_TELEGRAPH:
		face = 1 if hero.position.x>position.x else -1
		if boss:
			pattern += 1
		warning = {"Root Sweep":0.86,"Ground Slam":1.02,"Thorn Rush":0.94,"Lunge":0.56}[move]
		if phase==2:
			warning *= 0.86
		active = {"Root Sweep":0.17,"Ground Slam":1.32,"Thorn Rush":0.52,"Lunge":0.20}[move]
	if state==ATTACK:
		connected = false
		origin = position.x
		wave = 0
		Soundscape.play("slam" if move=="Ground Slam" else "lunge")
		if boss:
			impact.emit(position+Vector2(65*face,-3),true)
	if state==TRANSITION:
		phase = 2
		pattern = 0
		Haptics.pulse("corruption")
		Soundscape.location("corruption")
		Soundscape.play("rupture")
		impact.emit(position-Vector2(0,104),true)
	if state==DEATH:
		hp.set_deferred("monitorable",false)
		Soundscape.play("release" if boss else "wither")
		Soundscape.location("forest")
	changed.emit(state)

func _wounded(amount: int, direction: float, _source: Vector2, impulse: float) -> void:
	flash = 0.13
	impact.emit(position+Vector2(-direction*(75 if boss else 34),-52),hp.health==0)
	if hp.health==0:
		enter(DEATH)
		return
	Soundscape.play("bark" if boss else "wound",0.46)
	if boss:
		if phase==1 and hp.health*2<=hp.max_health:
			enter(TRANSITION)
		elif state==ATTACK_RECOVERY and amount>=16:
			enter(STAGGER)
	else:
		force = impulse*direction*0.62
		enter(HURT)

func _physics_process(delta: float) -> void:
	if hero.health.dead:
		return
	age += delta
	flash = maxf(0,flash-delta)
	velocity.x = 0
	var gap: float = hero.position.x-position.x
	var distance := absf(gap)
	match state:
		ENTRANCE:
			if age>=1.45:
				enter(ALERT)
		IDLE,PATROL:
			if distance<sight:
				face = -1 if gap<0 else 1
				enter(ALERT)
			elif state==IDLE:
				if age>=0.60:
					enter(PATROL)
			else:
				if position.x<=648+patrol_offset or position.x>=986+patrol_offset or is_on_wall():
					face = 1 if position.x<=648+patrol_offset else -1
				velocity.x = face*58
		ALERT:
			if age>=0.42:
				enter(CHASE)
		CHASE:
			face = -1 if gap<0 else 1
			if boss:
				var cycle: Array = PATTERNS[phase-1]
				move = cycle[pattern%cycle.size()]
			var reach := 108 if not boss else (244 if move=="Root Sweep" else 514)
			if not boss and distance>sight+110:
				face = 1 if position.x<818+patrol_offset else -1
				enter(PATROL)
			elif distance<=reach:
				enter(ATTACK_TELEGRAPH)
			else:
				velocity.x = face*(128 if phase==1 else 181)
		ATTACK_TELEGRAPH:
			if age>=warning:
				enter(ATTACK)
		ATTACK:
			if age>=active:
				enter(ATTACK_RECOVERY)
			else:
				if move=="Lunge" or move=="Thorn Rush":
					velocity.x = face*(770 if boss else 310)
				_strike()
		ATTACK_RECOVERY:
			if age>=(0.83 if phase==2 else 1.14) or (not boss and age>=0.72):
				enter(CHASE)
		HURT:
			velocity.x = force
			force = move_toward(force,0,delta*900)
			if age>=0.12:
				enter(STAGGER)
		STAGGER:
			if age>=(0.72 if boss else 0.26):
				enter(CHASE)
		TRANSITION:
			if age>=1.34:
				enter(CHASE)
		DEATH:
			return
	velocity.y += 1450*delta
	move_and_slide()
	pace += absf(velocity.x)*delta

func _strike() -> void:
	if connected and move!="Ground Slam":
		return
	var dx: float = hero.position.x-position.x
	var elevation: float = position.y-hero.position.y
	var hit := false
	var damage := 14
	match move:
		"Lunge":
			hit = dx*face>=-27 and dx*face<=80 and elevation<55
		"Root Sweep":
			hit = dx*face>=-48 and dx*face<=275 and elevation<46
			damage = 20
		"Ground Slam":
			wave = age*650
			hit = (age<0.14 and absf(dx)<108 and elevation<80) or (absf(absf(dx)-wave)<29 and elevation<33)
			damage = 24
		"Thorn Rush":
			hit = absf(dx)<105 and elevation<85
			damage = 18
	if hit and not connected:
		connected = true
		if hero.health.take_damage(damage,1 if dx>0 else -1,position,365 if boss else 260):
			impact.emit(hero.position-Vector2(0,43),false)
