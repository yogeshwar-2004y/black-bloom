extends "res://tests/controller.gd"

func run() -> void:
	set_meta("voyage",{"x":7360,"seen":{"departure":true,"wood":true,"road":true,"river":true,"coast":true}})
	change_scene_to_file("res://scenes/levels/expedition.tscn")
	await scene_changed
	await ticks(20)
	var w = current_scene
	button(JOY_BUTTON_DPAD_RIGHT,true)
	await ticks(101)
	button(JOY_BUTTON_DPAD_RIGHT,false)
	await ticks(40)
	await press(JOY_BUTTON_Y)
	await ticks(620)
	check("S02 S03",w.beast.active and w.ship.damage==1 and w.beast.warning.contains("Jump"),w.beast.age)
	check("S07",root.get_node("Soundscape").current=="maw" and w.beds.squall.playing and w.get_node("Camera").position.x>w.ship.position.x)
	await ticks(495)
	check("S08",current_scene!=w and not current_scene.beast.active and current_scene.ship.damage==0 and current_scene.hero.health.health==100)
	check("R05",current_scene.story.seen.has("coast") and not current_scene.story.seen.has("shore"))
	await finish_suite()
