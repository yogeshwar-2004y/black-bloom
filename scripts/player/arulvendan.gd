extends CharacterBody2D

enum State { IDLE, RUN, JUMP, FALL }
signal state_changed(state: State)

@export var speed := 280.0
@export var acceleration := 2100.0
@export var braking := 2600.0
@export var gravity := 1450.0
@export var jump_velocity := -540.0
var state := State.IDLE

func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, axis * speed, delta * (braking if axis == 0 else acceleration))
	if axis:
		$Figure.scale.x = signf(axis)
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	elif not is_on_floor():
		velocity.y += gravity * delta
	move_and_slide()
	var next := State.RUN if absf(velocity.x) > 1 else State.IDLE
	if not is_on_floor():
		next = State.JUMP if velocity.y < 0 else State.FALL
	if next != state:
		state = next
		state_changed.emit(state)
