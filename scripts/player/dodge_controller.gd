extends Node

@export var duration := 0.28
@export var speed := 420.0
@export var recovery := 0.35
@export var protection := 0.18
var remaining := 0.0
var cooldown := 0.0
var direction := 1.0
var buffered := 0.0
var safe: bool:
	get: return remaining > duration-protection and remaining>0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dodge"):
		buffered = 0.10

func advance(delta: float, axis: float, allowed: bool) -> bool:
	remaining = maxf(0,remaining-delta)
	cooldown = maxf(0,cooldown-delta)
	if buffered>0 and cooldown<=0 and allowed:
		direction = signf(axis if axis else $"../Figure".transform.x.x)
		remaining = duration
		cooldown = duration+recovery
		buffered = 0
		$"../Figure".face(direction)
		Soundscape.play("evade",0.46)
	buffered = maxf(0,buffered-delta)
	return remaining>0
