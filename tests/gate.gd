extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	for i in 50:
		await physics_frame
	if current_scene.name!="Living" or current_scene.hero.health.max_health!=120:
		quit(1)
		return
	var input := root.get_node("Controls")
	input.select_device(7,"PS4 Controller")
	print("Gate prompt ",input.label("interact")," at ",current_scene.hero.position)
	var event := InputEventJoypadButton.new()
	event.device = 7
	event.button_index = JOY_BUTTON_Y
	event.pressed = true
	Input.parse_input_event(event)
	for i in 35:
		await physics_frame
	print("Y opened ",current_scene.name," HP ",current_scene.hero.health.max_health)
	root.get_node("Soundscape").silence()
	for i in 16:
		OS.delay_msec(15)
		await process_frame
	quit(0 if current_scene.name=="Sanctum" and current_scene.hero.health.max_health==120 and input.label("interact")=="Y" else 1)
