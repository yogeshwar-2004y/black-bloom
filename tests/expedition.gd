extends "res://tests/controller.gd"

var w
var pad := true

func tap_action(b: JoyButton,k: Key) -> void:
	if pad: await press(b)
	else: await tap(k)

func walk(x: int) -> void:
	if pad: button(JOY_BUTTON_DPAD_RIGHT,true)
	else: key(KEY_D)
	for i in 670:
		if not is_instance_valid(player) or player.position.x>=x-16: break
		await physics_frame
	if pad: button(JOY_BUTTON_DPAD_RIGHT,false)
	else: key(KEY_D,false)
	await ticks(22)
	check("Walk "+str(x),is_instance_valid(player) and absf(player.position.x-x)<28,player.position if is_instance_valid(player) else "reset")

func chat(id: String) -> void:
	await tap_action(JOY_BUTTON_Y,KEY_E)
	for i in 6:
		if not paused: break
		if pictures: await ticks(78)
		await tap_action(JOY_BUTTON_X,KEY_ENTER)
	check(id,w.story.seen.has(id) and not paused,w.hint)

func leap(x: int) -> void:
	await tap_action(JOY_BUTTON_A,KEY_SPACE)
	await walk(x)

var frames := 0
var captures := 0

func record() -> void:
	frames += 1
	if frames%2==0 and pad:
		var img := root.get_texture().get_image()
		if not img.is_empty():
			img.save_jpg("/tmp/frames51/%05d.jpg" % captures,0.84)
			captures += 1

func run() -> void:
	if pictures: RenderingServer.frame_post_draw.connect(record)
	for mode in ([true] if campaign_route() else [true,false]):
		if pictures and not mode: break
		pad = mode
		if campaign_route():
			await start_campaign_segment()
		else:
			change_scene_to_file("res://tests/fixtures/title.tscn")
			await scene_changed
			await ticks(20)
			for i in 7: await tap_action(JOY_BUTTON_DPAD_DOWN,KEY_DOWN)
			await tap_action(JOY_BUTTON_A,KEY_ENTER)
			await ticks(15)
		w = current_scene
		player = w.hero
		check("CP01 R01",w.queen.is_on_floor() and w.story.seen.is_empty())
		if pictures: await photo("Court51")
		await chat("departure")
		await walk(1420)
		check("T01 CP02 CP03",w.zone==1 and player.position.x-w.queen.position.x>70 and player.position.x-w.queen.position.x<180)
		await photo("Road51")
		await chat("road")
		await walk(2680)
		await leap(2970)
		await walk(3450)
		check("CP04 T02",w.queen.jump_count>0 and w.queen.position.x>3100,w.queen.position)
		await chat("wood")
		await walk(4710)
		await ticks(50)
		check("CP06 T04",w.raft.aboard(w.queen),w.queen.position)
		await tap_action(JOY_BUTTON_Y,KEY_E)
		await ticks(256)
		check("T03 CP05 CP07",w.raft.moving and w.raft.aboard(w.queen) and w.raft.aboard(player))
		await photo("River51")
		await chat("river")
		await ticks(365)
		await walk(6750)
		check("CP08 T05 T06",w.raft.done and w.queen.position.x>6300,w.queen.position)
		await photo("Coast51")
		await chat("coast")
		await walk(7810)
		await ticks(46)
		await tap_action(JOY_BUTTON_Y,KEY_E)
		await ticks(400)
		check("S01 T07 T08",w.beast.active,w.ship.t)
		for wave in 5:
			for j in 350:
				if w.beast.next-w.beast.age<0.32: break
				await physics_frame
			if wave==2: await photo("Crown51")
			if wave!=2: await tap_action(JOY_BUTTON_A,KEY_SPACE)
			await ticks(42)
		await ticks(775)
		check("T09 S04 S05 S06",w.beast.escaped and w.beast.avoided==4 and w.beast.blocked==1 and w.ship.done,[w.beast.avoided,w.ship.t])
		await walk(11100)
		await chat("shore")
		await walk(11460)
		await leap(11650)
		await walk(11940)
		await leap(12315)
		await leap(12650)
		await walk(12800)
		await leap(13120)
		await chat("ridge")
		await walk(13310)
		await leap(13600)
		await walk(14720)
		await ticks(74)
		check("T11 T12 R06",w.zone==8 and not w.story.seen.has("gate"),w.queen.position)
		await photo("Gate51")
		await chat("gate")
		check("R07 CP10",w.story.seen.size()==8,w.story.seen)
		await tap_action(JOY_BUTTON_Y,KEY_E)
		await ticks(12)
		check("Mountain connection",current_scene.name=="Mountain")
	if pictures:
		print("Frames ",captures)
		RenderingServer.frame_post_draw.disconnect(record)
	await finish_suite()
