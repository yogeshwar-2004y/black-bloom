extends "res://tests/journey.gd"

func travel(x: int, leap := 0) -> void:
	if failures:
		return
	for t in 360:
		if not is_instance_valid(player):
			check("Fall before "+str(x),false)
			return
		var dx := x-player.position.x
		if leap and (t==0 or t==20 and leap>=2 or t==40 and leap==3):
			button(JOY_BUTTON_A,true)
		if t%20==2:
			button(JOY_BUTTON_A,false)
		var axis := signf(dx) if absf(dx)>16 else 0.0
		if leap==3 and t<40:
			axis = 1
		stick(JOY_AXIS_LEFT_X,axis)
		if t>5 and player.is_on_floor() and absf(dx)<18 and x!=7373:
			break
		if x==7373 and player.velocity.y < -700:
			break
		await ticks(1)
	stick(JOY_AXIS_LEFT_X,0)
	button(JOY_BUTTON_A,false)
	check("Route "+str(x),is_instance_valid(player) and absf(x-player.position.x)<25,player.position)

func run() -> void:
	if campaign_route():
		await start_campaign_segment(true)
	else:
		change_scene_to_file("res://tests/fixtures/title.tscn")
		await scene_changed
		await ticks(30)
		for i in 5:
			await press(JOY_BUTTON_DPAD_DOWN)
		await photo("Menu40")
		await press(JOY_BUTTON_A)
		await ticks(12)
	player = current_scene.hero
	for row in [[715,0],[865,1],[1400,0],[1550,1],[1740,0],[1925,1],[2160,1],[2200,0],[2388,1],[2530,1],[2710,1],[3305,0],[3500,1],[3900,0],[3900,1],[4050,1],[4460,0]]:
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
		check("A13 Sanctum",current_scene.name=="Sanctum" and current_scene.hero.traversal.wind==3)
		await duel()
		await ticks(123)
		if campaign_route():
			check("Road after victory",current_scene.name=="Departure")
			await press(JOY_BUTTON_A)
		else:
			check("Forest victory",paused and current_scene.get_node("Pause").ended)
		await press(JOY_BUTTON_A)
		await ticks(10)
		check("W01",current_scene.name=="Chola" and current_scene.hero.traversal.wind==3)
	await finish_suite()
