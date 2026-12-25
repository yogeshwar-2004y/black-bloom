extends Resource

@export var startup := 0.10
@export var active := 0.12
@export var recovery := 0.18
@export var damage := 8
@export var impulse := 130.0

func duration() -> float:
	return startup + active + recovery
