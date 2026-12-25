extends "res://tests/controller.gd"

func duel() -> void:
	var foe := current_scene.get_node("Creature")
	player = current_scene.get_node("Arulvendan")
	var pressed := false
	var seen := {}
	for tick in 4000:
		if player.health.dead or foe.hp.health==0:
			break
		var dx: float = foe.position.x-player.position.x
		var reach := 105 if foe.boss else 63
		var axis := signf(dx) if absf(dx)>reach or signf(dx)!=signf(player.get_node("Figure").transform.x.x) else 0.0
		stick(JOY_AXIS_LEFT_X,axis)
		var attack: bool = not pressed and absf(dx)<=reach+6 and tick%13==0
		if attack!=pressed:
			button(JOY_BUTTON_X,attack)
			pressed = attack
		if pictures and foe.state==foe.ATTACK_TELEGRAPH and not seen.has(foe.move):
			seen[foe.move]=true
			await photo("Live"+foe.move.replace(" ",""))
		await ticks(1)
	button(JOY_BUTTON_X,false)
	stick(JOY_AXIS_LEFT_X,0)
	check("Controller victory "+current_scene.name,foe.hp.health==0 and player.health.health>0,[foe.hp.health,player.health.health])

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await ticks(28)
	for i in 4:
		await press(JOY_BUTTON_DPAD_DOWN)
	await photo("Entry30")
	await press(JOY_BUTTON_A)
	await ticks(12)
	await duel()
	await ticks(80)
	await press(JOY_BUTTON_Y)
	await ticks(12)
	if current_scene.name=="Sanctum":
		await duel()
		await ticks(123)
		check("Victory",paused and current_scene.get_node("Pause").ended)
		await photo("Cleared30")
	else:
		check("Entry",false)
	await finish_suite()
