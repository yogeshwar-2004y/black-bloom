extends "res://tests/controller.gd"
func run() -> void:
	change_scene_to_file("res://scenes/levels/mountain.tscn")
	await scene_changed
	await ticks(20)
	inputs = root.get_node("Controls")
	inputs.settings_path = "/tmp/family61.cfg"
	for row in [["Dual Sense","Triangle"],["X-Box gamepad","Y"],["PS4 Xbox adapter","North"],["Unknown","North"]]:
		inputs.select_device(ID,row[0])
		check(row[0],inputs.label("interact")==row[1])
	inputs.style = 1
	inputs.save()
	inputs.select_device(ID,"PS4 Controller")
	check("Manual Xbox",inputs.label("interact")=="Y")
	await press(JOY_BUTTON_Y)
	check("Dialogue",paused)
	inputs.connection(ID,false)
	check("Lost",paused and current_scene.get_node("Pause").visible)
	inputs.connection(ID,true)
	await press(JOY_BUTTON_START)
	check("Dialogue held",paused and inputs.label("interact")=="Y")
	for i in 3: await press(JOY_BUTTON_A)
	check("No strike",not paused and current_scene.hero.combat.stage==0)
	await tap(KEY_D)
	check("Keyboard",inputs.label("interact")=="E")
	inputs.style = 3
	inputs.save()
	inputs.style = 0
	inputs.read_settings()
	inputs.select_device(ID,"PS4 Controller")
	check("Generic persisted",inputs.label("interact")=="North")
	await finish_suite()
