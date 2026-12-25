extends Area2D

signal damage_received(amount: int, direction: float, source: Vector2, impulse: float)
@export var max_health := 100
@onready var health := max_health

func take_damage(amount: int, direction: float, source: Vector2, impulse: float) -> bool:
	if amount <= 0 or health <= 0 or is_queued_for_deletion():
		return false
	var dealt := mini(amount, health)
	health -= dealt
	damage_received.emit(dealt, direction, source, impulse)
	return true
