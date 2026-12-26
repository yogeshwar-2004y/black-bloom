extends Camera2D

@export var target: Node2D
@export var lead_y := 150.0

func _ready() -> void:
	_physics_process(0)
	reset_smoothing()

func _physics_process(_delta: float) -> void:
	global_position = target.global_position - Vector2(0,lead_y)
	# Make room for a full outward swing at either end without changing zoom.
	var x := target.global_position.x
	offset.x = 152.0*(smoothstep(limit_right-210,limit_right-14,x) - (1.0-smoothstep(limit_left+14,limit_left+210,x)))
