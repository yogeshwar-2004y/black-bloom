extends CharacterBody2D

enum State { IDLE, RUN, JUMP, FALL }
signal state_changed(state: State)

@export var speed := 280.0
@export var acceleration := 2100.0
@export var braking := 2600.0
@export var gravity := 1450.0
@export var jump_velocity := -540.0
@onready var combat := $CombatController
var state := State.IDLE

var step_distance := 0.0
var jump_requested := false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		jump_requested = true

func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	combat.advance(delta,axis)
	var target: float = axis * speed * (combat.move_scale if combat.stage else 1.0)
	velocity.x = move_toward(velocity.x, target, delta * (braking if axis == 0 else acceleration))
	if axis and not combat.stage:
		$Figure.scale = Vector2(signf(axis),1)
	if not combat.stage and is_on_floor() and jump_requested:
		velocity.y = jump_velocity
		Soundscape.play("jump")
	elif not is_on_floor():
		velocity.y += gravity * delta
	jump_requested = false
	var impact := velocity.y
	var airborne := not is_on_floor()
	move_and_slide()
	if is_on_floor():
		if airborne and impact > 130:
			Soundscape.play("land",clampf(impact/650,0.25,0.86))
			if impact > 480:
				Haptics.pulse("landing")
		step_distance += absf(velocity.x)*delta
		if step_distance >= 70:
			step_distance = 0
			Soundscape.play("step",0.44)
	else:
		step_distance = 0
	var next := State.RUN if absf(velocity.x) > 1 else State.IDLE
	if not is_on_floor():
		next = State.JUMP if velocity.y < 0 else State.FALL
	if next != state:
		state = next
		state_changed.emit(state)
	if combat.stage and not is_on_floor():
		combat.cancel()
