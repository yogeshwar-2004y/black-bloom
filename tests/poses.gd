extends "res://tests/controller.gd"
func run() -> void:
	change_scene_to_file("res://scenes/levels/mountain.tscn")
	await scene_changed
	await ticks(15)
	var w = current_scene
	var g = w.guardian
	var art = g.get_node("Portrait")
	for move in ["Stone fist","Heel","Fault","Starfall"]:
		g.move = move
		g.state = g.ATTACK
		check(move,art.pose()=={"Stone fist":2,"Heel":3,"Fault":4,"Starfall":5}[move])
	g.state = g.DEATH
	check("Collapse",art.pose()==7)
	g.state = g.IDLE
	for f in w.foes:
		f.state = f.ATTACK_TELEGRAPH
		check("Windup",f.get_node("Portrait").pose()>0)
		f.state = f.IDLE
	await finish_suite()
