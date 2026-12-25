extends "res://tests/trail.gd"

func run() -> void:
	if not pictures:
		quit(1)
		return
	change_scene_to_file("res://scenes/levels/phase_2_combat_test.tscn")
	await scene_changed
	await ticks(34)
	await photo("Ready22")
	await tap(KEY_J)
	await ticks(7)
	await photo("Quick22")
	await tap(KEY_J)
	await ticks(21)
	await photo("Reverse22")
	await tap(KEY_J)
	await ticks(24)
	await photo("Finish22")
	await ticks(40)
	await tap(KEY_ESCAPE)
	await tap(KEY_UP)
	await tap(KEY_ENTER)
	await ticks(6)
	await photo("Settings22")
	await finish_suite()
