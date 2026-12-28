extends "res://tests/controller.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/title.tscn")
	await scene_changed
	await ticks(10)
	await press(JOY_BUTTON_X)
	await press(JOY_BUTTON_DPAD_DOWN)
	check("C07",current_scene.name=="Title" and root.gui_get_focus_owner().text=="SAVE THE GAME")
	change_scene_to_file("res://scenes/levels/chola.tscn")
	await scene_changed
	var w = current_scene
	inputs = root.get_node("Controls")
	w.hero.position.x = 765
	await ticks(10)
	for model in ["PS4 Controller","Xbox Wireless Controller"]:
		inputs.select_device(ID,model)
		var prior: int = w.quest.stage
		await press(JOY_BUTTON_Y)
		check("C09 "+model,paused and inputs.dialogue_prompt()==("A / X" if model.begins_with("Xbox") else "Cross / Square"))
		await press(JOY_BUTTON_A)
		check("C01" if model.begins_with("PS") else "C02",w.talk.index==1)
		await press(JOY_BUTTON_DPAD_LEFT)
		check("Previous",w.talk.index==0)
		await press(JOY_BUTTON_X)
		check("C03",w.talk.index==1)
		await press(JOY_BUTTON_B)
		check("C05",not paused and w.quest.stage==prior)
		await press(JOY_BUTTON_Y)
		await press(JOY_BUTTON_X)
		await press(JOY_BUTTON_X)
		check("C08",not paused and w.hero.combat.stage==0 and w.hero.is_on_floor())
	await tap(KEY_E)
	await tap(KEY_ENTER)
	check("C06",w.talk.index==1)
	await tap(KEY_ESCAPE)
	w.hero.position.x = 7200
	w.quest.stage = 5
	await ticks(4)
	await press(JOY_BUTTON_Y)
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_X)
	check("C04",w.talk.pages[1][1].begins_with("Our priest"))
	await press(JOY_BUTTON_B)
	await press(JOY_BUTTON_X)
	check("West remains attack",w.hero.combat.stage==1)
	await finish_suite()
