extends Area2D

const Receiver = preload("res://scripts/combat/damage_receiver.gd")
const Strike = preload("res://scripts/combat/combat_data.gd")
signal hit_connected(target: Area2D)
var struck := {}

func close() -> void:
	$Shape.disabled = true
	struck.clear()

func sweep(data: Strike, facing: float, attacker: CharacterBody2D) -> void:
	position = Vector2(42*facing,-39)
	$Shape.disabled = false
	# Query now so an Area enter notification cannot leak into recovery.
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = $Shape.shape
	query.transform = global_transform
	query.collide_with_bodies = false
	query.collide_with_areas = true
	query.collision_mask = collision_mask
	for result in get_world_2d().direct_space_state.intersect_shape(query):
		var target := result.collider as Receiver
		if not is_instance_valid(target) or attacker.is_ancestor_of(target):
			continue
		var id := target.get_instance_id()
		if struck.has(id) or target.get_parent().is_queued_for_deletion():
			continue
		struck[id] = true
		if target.take_damage(data.damage,facing,attacker.global_position,data.impulse) and is_instance_valid(target):
			hit_connected.emit(target)
