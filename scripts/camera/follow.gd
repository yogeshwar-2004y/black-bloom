extends Camera2D

@export var target: Node2D
@export var lead_y := 150.0

func _ready() -> void:
	_physics_process(0)
	reset_smoothing()

func _physics_process(_delta: float) -> void:
	global_position = target.global_position - Vector2(0,lead_y)
