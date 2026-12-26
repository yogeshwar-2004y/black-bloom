extends "res://tests/crossing.gd"

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await ticks(30)
	for i in 5:
		await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	await ticks(12)
	player = current_scene.hero
	for row in [[715,0],[865,1],[1510,0],[1550,0]]:
		await travel(row[0],row[1])
	await ticks(50)
	check("River journey boards from village",current_scene.raft.boarded(),player.position)
	await press(JOY_BUTTON_Y)
	await ticks(745)
	check("River journey arrives",current_scene.raft.progress==1 and current_scene.raft.boarded(),player.position)
	await travel(2710,1)
	for row in [[3305,0],[3500,1],[3900,0],[3900,1],[4050,1],[4460,0]]:
		await travel(row[0],row[1])
	if failures==0:
		check("Wind",current_scene.skills.wind==3)
		await duel()
		await ticks(55)
	for row in [[5480,0],[5690,2],[5960,0],[6156,2],[6430,2],[6666,2],[6890,2],[7290,0],[7373,1],[7610,0],[7770,0]]:
		await travel(row[0],row[1])
	if failures==0:
		check("Root",current_scene.skills.root==3)
		await press(JOY_BUTTON_Y)
	for row in [[8460,0],[8320,3],[8590,2],[8960,0],[9200,2],[9490,2],[9755,2],[10360,0]]:
		await travel(row[0],row[1])
	if failures==0:
		await press(JOY_BUTTON_Y)
		await ticks(12)
		check("River journey Sanctum",current_scene.name=="Sanctum")
		await duel()
		await ticks(123)
		check("River journey victory",paused and current_scene.get_node("Pause").ended)
	await finish_suite()
