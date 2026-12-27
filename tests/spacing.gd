extends "res://tests/controller.gd"
func run() -> void:
	change_scene_to_file("res://scenes/levels/mountain.tscn")
	await scene_changed
	var w = current_scene
	player = w.hero
	await ticks(30)
	var close := 0
	for dir in [1,-1,-1,-1,1,1,-1]:
		stick(JOY_AXIS_LEFT_X,dir)
		for i in 56:
			await ticks(1)
			var delta:Vector2 = w.queen.position-player.position
			if absf(delta.x)<42 and absf(delta.y)<113:
				close += 1
				print(player.position,w.queen.position,w.queen.crossing)
	stick(JOY_AXIS_LEFT_X,0)
	await ticks(72)
	check("Reversal",close==0,close)
	w.seen[0] = true
	w.seal.queue_free()
	player.position = Vector2(1320,480)
	w.queen.position = Vector2(1020,550)
	w.queen.side = -1
	w.queen.crossing = 0
	var peak := 0.0
	for i in 136:
		var before:Vector2 = w.queen.position
		await ticks(1)
		peak = maxf(peak,before.distance_to(w.queen.position))
	check("Blocked lip recovery",w.queen.position.x>1150 and w.queen.is_on_floor() and peak<18,[w.queen.position,peak])
	await finish_suite()
