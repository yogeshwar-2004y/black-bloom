extends "res://tests/controller.gd"

var cues := []
var pulses := []
var strengths := []
var frames := {}

func run() -> void:
	inputs = root.get_node("Controls")
	var audio := root.get_node("Soundscape")
	var haptic := root.get_node("Haptics")
	audio.cue_played.connect(func(cue): cues.append(cue))
	haptic.requested.connect(func(event,_device,motors):
		pulses.append(event)
		strengths.append(motors.y))
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await ticks(78)
	check("A01 title",audio.current=="title" and audio.tracks.title.playing)
	for i in 3:
		await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	check("A02 mix",current_scene.mix.visible)
	await press(JOY_BUTTON_DPAD_LEFT)
	check("A03 master",is_equal_approx(audio.volumes[0],0.75))
	for row in 5:
		await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_DPAD_LEFT)
	check("A13 ambience",is_equal_approx(audio.volumes[3],0.30) and audio.ambient.bus=="Ambience")
	audio.volumes[1]=0.0
	audio.apply_mix(true)
	check("A04 mute",AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) and not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	audio.volumes[1]=1.0
	audio.read_mix()
	check("A05 persisted",audio.volumes[1]==0)
	audio.volumes=[0.80,0.45,0.70,0.35]
	audio.apply_mix(true)
	await press(JOY_BUTTON_B)
	await press(JOY_BUTTON_DPAD_UP)
	await press(JOY_BUTTON_DPAD_UP)
	await press(JOY_BUTTON_A)
	await ticks(22)
	check("A06 crossfade",audio.tracks.title.volume_linear>0 and audio.tracks.combat.volume_linear>0)
	await ticks(126)
	check("A07 yard",audio.current=="combat" and audio.tracks.combat.playing and not audio.tracks.title.playing and audio.ambient.playing)
	player = current_scene.get_node("Arulvendan")
	var visual := player.get_node("Figure")
	check("V01 idle",visual.pose=="breathe" and visual.sheet.get_width()>900)
	player.position.x=420
	await press(JOY_BUTTON_X)
	await ticks(28)
	check("H01 miss",pulses.is_empty())
	player.position.x=610
	button(JOY_BUTTON_X,true)
	for i in 96:
		if i in [12,36]:
			button(JOY_BUTTON_X,true)
		if i in [2,14,38]:
			button(JOY_BUTTON_X,false)
		await ticks(1)
		if visual.active_progress>=0:
			frames[visual.attack]=visual.frame
	check("V02 attacks",frames.size()==3 and visual.attack==0,frames)
	check("H02 events",pulses==["light","reverse","finish"],pulses)
	check("H03 strengths",strengths.size()==3 and strengths[0]<strengths[1] and strengths[1]<strengths[2],strengths)
	check("H04 disconnected",haptic.active==-1)
	inputs.vibration=false
	haptic.pulse("hurt")
	check("H05 off",pulses.size()==3)
	inputs.vibration=true
	haptic.second_in = 0.15
	haptic.active = ID
	paused = true
	await ticks(3)
	check("H07 pause cancels",haptic.second_in==0 and haptic.active==-1)
	paused = false
	haptic.active = ID
	haptic.second_in = 0.15
	haptic._connection(ID,false)
	check("H08 unplug cancels",haptic.second_in==0 and haptic.active==-1)
	check("A08 hits",cues.has("impact") and cues.has("finish") and cues.has("straw") and cues.has("swing1") and cues.has("swing2") and cues.has("swing3"))
	stick(JOY_AXIS_LEFT_X,0.54)
	await ticks(16)
	check("V03 walk",visual.pose=="walk",visual.pose)
	stick(JOY_AXIS_LEFT_X,1)
	await ticks(12)
	check("V04 run",visual.pose=="run")
	stick(JOY_AXIS_LEFT_X,0)
	await press(JOY_BUTTON_A)
	await ticks(7)
	check("V05 ascent",visual.pose=="ascent")
	await ticks(23)
	check("V06 fall",visual.pose=="fall",visual.pose)
	await ticks(18)
	check("A09 locomotion",cues.has("step") and cues.has("jump") and cues.has("land"))
	check("H06 landing",pulses.has("landing"))
	visual.react(false)
	await ticks(5)
	check("V07 hurt",visual.pose=="hurt")
	visual.react(true)
	await ticks(5)
	check("V08 knock",visual.pose=="knockback")
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_B)
	check("A10 UI",cues.has("pause") and cues.has("resume") and cues.has("confirm") and cues.has("select"))
	change_scene_to_file("res://scenes/levels/phase_1_test_level.tscn")
	await scene_changed
	await ticks(145)
	check("A11 forest",audio.current=="forest" and audio.tracks.forest.playing and not audio.tracks.combat.playing)
	check("A12 bounded",audio.voices.size()==8 and audio.tracks.size()==5)
	await edges(14,3570,1.0)
	change_scene_to_file("res://scenes/levels/phase_2_combat_test.tscn")
	await scene_changed
	await edges(290,990,1.6)
	print("Feedback failures ",failures)
	await finish_suite()

func edges(left: int, right: int, zoom: float) -> void:
	player = current_scene.get_node("Arulvendan")
	var visual := player.get_node("Figure")
	var camera := root.get_camera_2d()
	var body := player.get_node("CollisionShape2D")
	var blade := player.get_node("CombatController/AttackHitbox/Shape")
	check("V08b geometry",body.shape.size==Vector2(28,72) and blade.shape.size==Vector2(52,30) and player.scale==Vector2.ONE)
	for side in [-1,1]:
		player.position.x = left if side<0 else right
		player.position.y = 360 # Drop from above both terrain heights.
		player.velocity = Vector2.ZERO
		stick(JOY_AXIS_LEFT_X,side)
		await ticks(55)
		await press(JOY_BUTTON_X)
		await ticks(5)
		var margin: float = 640.0/zoom-absf(camera.get_screen_center_position().x-player.position.x)
		check("V09 clearance",margin>104 and camera.zoom.is_equal_approx(Vector2.ONE*zoom),margin)
		check("V10 grounded strike",visual.attack==1 and visual.global_position==player.global_position and player.is_on_floor() and visual.transform.x.is_equal_approx(Vector2(1.18*side,0)) and visual.transform.y.is_equal_approx(Vector2(0,1.18)))
		stick(JOY_AXIS_LEFT_X,0)
		await ticks(30)
