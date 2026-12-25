extends Node

@export var grip_seconds := 1.12
var wind := 0
var root := 0
var air := false
var grip := 0.0
var push := 0.0
var side := 0.0
var last_wall: Object
var pose := ""
var clock := 0.0
var vine := false
var buffer := 0.0
@onready var hero := get_parent()

func animate(name_: String, duration: float) -> void:
	pose = name_
	clock = duration

func tick(delta: float, axis: float) -> void:
	clock -= delta
	if clock<=0:
		pose = ""
	push = maxf(0,push-delta)
	buffer = maxf(0,buffer-delta)
	if hero.jump_requested:
		buffer = 0.11
	if hero.is_on_floor():
		last_wall = null
		grip = 0
		air = false
		if buffer>0 and not hero.combat.stage:
			hero.jump_requested = true
			air = wind>=3
			buffer = 0
			pose = ""
		return
	if vine:
		hero.velocity = Vector2(0,-144)
		animate("cling",0.08)
		if buffer>0 or hero.position.y<=-126:
			vine = false
			buffer = 0
			hero.velocity = Vector2(axis*230,-500)
			animate("spring",0.23)
			Soundscape.play("jump")
		return
	var wall: Object
	if root>=3 and not air and hero.is_on_wall() and push<=0:
		for i in hero.get_slide_collision_count():
			var contact: KinematicCollision2D = hero.get_slide_collision(i)
			if contact.get_collider().is_in_group("grip") and absf(contact.get_normal().x)>0.8:
				wall = contact.get_collider()
				side = contact.get_normal().x
	if wall and wall!=last_wall:
		grip = grip_seconds
		last_wall = wall
	if wall and grip>0 and (axis*side<=0 or buffer>0):
		grip -= delta
		hero.velocity.x = -side*40
		hero.velocity.y = minf(hero.velocity.y,0 if grip>0.46 else 65)
		animate("cling" if grip>0.46 else "slide",0.06)
		if buffer>0:
			buffer = 0
			grip = 0
			push = 0.19
			hero.velocity = Vector2(side*305,-580)
			hero.get_node("Figure").face(side)
			animate("spring",0.22)
			Soundscape.play("jump")
	elif push>0:
		hero.velocity.x = side*305
	elif air and buffer>0:
		buffer = 0
		air = false
		hero.velocity.y = -540
		animate("gust",0.29)
		Soundscape.play("evade",0.35)
	else:
		grip = 0 if not wall else grip
