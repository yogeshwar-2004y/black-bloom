extends "res://tests/mix_check.gd"
func run() -> void:
	audio = root.get_node("Soundscape")
	audio.prepare_mountain()
	for bus in audio.BUSES:
		var tap := AudioEffectCapture.new()
		tap.buffer_length = 3
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus),tap)
		taps[bus] = tap
	change_scene_to_file("res://scenes/levels/mountain.tscn")
	await scene_changed
	for row in [["heights","breeze","step"],["crossing","falls","creak"],["secret","grotto","grind"],["heart","grotto","toll"],["heart","grotto","impact"]]:
		audio.location(row[0],0.3)
		current_scene.ambient(row[1])
		await wait(2.5)
		reset()
		audio.play(row[2],0.55)
		await wait(1.25)
		var mix := peak("Master")
		var music := peak("Music")
		var fx := peak("SFX")
		var air := peak("Ambience")
		verify(row[2],mix>0.001 and mix<1 and music>0 and fx>0 and air>0,[mix,music,fx,air])
	for p in current_scene.beds.values(): p.stop()
	audio.silence()
	await wait(0.24)
	quit(failures)
