extends Node

var quiet := false
var noise := 0.0
var burst := 0.0
@onready var hero := get_parent()

func _ready() -> void:
	process_physics_priority = -2

func _physics_process(delta: float) -> void:
	quiet = Input.is_action_pressed("stealth") and hero.is_on_floor() and not hero.combat.stage and not hero.dodge.remaining and not hero.health.dead
	burst = maxf(0,burst-delta)
	if hero.combat.pressed or hero.combat.stage:
		burst = 0.32
	elif hero.jump_requested or hero.dodge.remaining:
		burst = maxf(0.14,burst)
	noise = 0
	if absf(hero.velocity.x)>8 and hero.is_on_floor():
		noise = 26 if quiet else 158
	if burst>0:
		noise = 350 if hero.combat.stage or burst>0.16 else 215
