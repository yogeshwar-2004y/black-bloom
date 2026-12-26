extends CharacterBody2D

enum State { IDLE, RUN, JUMP, FALL }
signal state_changed(state: State)

@export var speed := 280.0
@export var acceleration := 2100.0
@export var braking := 2600.0
@export var gravity := 1450.0
@export var jump_velocity := -540.0
@onready var combat := $CombatController
@onready var dodge := $Dodge
@onready var health := $Health
var state := State.IDLE

var stealth: Node
var step_distance := 0.0
var traversal: Node
var jump_requested := false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		jump_requested = true

func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	var disabled: bool = health.dead or health.stun>0
	var evading: bool = dodge.advance(delta,axis,not disabled and not combat.stage and is_on_floor() and not jump_requested and not combat.pressed)
	if disabled or evading:
		jump_requested = false
		combat.pressed = false
		velocity.x = dodge.direction*dodge.speed if evading else move_toward(velocity.x,0,delta*1200)
		velocity.y += gravity*delta
		move_and_slide()
		return
	combat.advance(delta,axis)
	var target: float = axis * speed * (0.42 if stealth and stealth.quiet else 1.0) * (combat.move_scale if combat.stage else 1.0)
	velocity.x = move_toward(velocity.x, target, delta * (braking if axis == 0 else acceleration))
	if axis and not combat.stage:
		$Figure.face(axis)
	if traversal:
		traversal.tick(delta,axis)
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
			var timber := false
			for i in get_slide_collision_count():
				if get_slide_collision(i).get_collider().is_in_group("timber"):
					timber = true
			Soundscape.play("twig" if timber else "step",0.08 if stealth and stealth.quiet else (0.25 if timber else 0.44))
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
