extends "res://tests/trail.gd"

func pair(label: String) -> void:
	paused = true
	var figure := current_scene.get_node("Arulvendan/Figure") as Node2D
	var original := figure.transform
	figure.scale = Vector2.ONE
	await photo(label+"Before")
	figure.transform = original
	await photo(label+"After")
	paused = false

func contact(stage: int, label: String) -> void:
	var figure := current_scene.get_node("Arulvendan/Figure")
	for i in 45:
		if figure.attack==stage and figure.active_progress>=0.45:
			await pair(label)
			return
		await ticks(1)
	check(label,false)

func run() -> void:
	if not pictures:
		quit(1)
		return
	change_scene_to_file("res://scenes/levels/phase_1_test_level.tscn")
	await scene_changed
	await ticks(45)
	await pair("Forest")
	key(KEY_D)
	await ticks(25)
	await pair("Run")
	await tap(KEY_SPACE)
	await ticks(15)
	await pair("Leap")
	key(KEY_D,false)
	change_scene_to_file("res://scenes/levels/phase_2_combat_test.tscn")
	await scene_changed
	await ticks(34)
	await photo("Ready22")
	await tap(KEY_J)
	await contact(1,"Quick")
	await tap(KEY_J)
	await contact(2,"Reverse")
	await tap(KEY_J)
	await contact(3,"Finish")
	await ticks(40)
	await tap(KEY_ESCAPE)
	await tap(KEY_UP)
	await tap(KEY_ENTER)
	await ticks(6)
	await photo("Settings22")
	await finish_suite()
