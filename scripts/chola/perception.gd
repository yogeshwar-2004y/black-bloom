extends RefCounted

static func clear(guard, target: Vector2) -> bool:
	var eye: Vector2 = guard.global_position-Vector2(0,86)
	var ray := PhysicsRayQueryParameters2D.create(eye,target-Vector2(0,52),17)
	ray.hit_from_inside = true
	return guard.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

static func sample(guard,hero) -> float:
	var offset: Vector2 = hero.position-guard.position
	var dist := offset.length()
	if dist>maxf(guard.sight,hero.stealth.noise) or not clear(guard,hero.position):
		return 0
	var visual: bool = offset.x*guard.face>=-15 and absf(offset.y)<115 and dist<guard.sight
	var rate := 0.0
	if visual:
		rate = (2.6-dist/guard.sight) * (0.38 if hero.stealth.quiet else 1.0)
	if dist<hero.stealth.noise:
		rate = maxf(rate,5.0 if hero.stealth.noise>=300 else 1.25)
	return rate
