extends "res://tests/crossing.gd"
var w
func speak() -> void:
	await press(JOY_BUTTON_Y)
	for i in 8:
		if not paused: break
		await press(JOY_BUTTON_A)
	await ticks(4)
func battle(home:int) -> void:
	if failures: return
	var foe
	for f in w.foes:
		if f.home==home: foe = f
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
		if pictures and foe.state==foe.ATTACK_TELEGRAPH and foe.age>0.13 and not seen.has(foe.move):
			seen[foe.move]=true
			await photo("Warden"+foe.move.replace(" ","")+"06")
		await ticks(1)
	button(JOY_BUTTON_X,false)
	stick(JOY_AXIS_LEFT_X,0)
	check("Controller victory "+current_scene.name,foe.hp.health==0 and player.health.health>0,[home,foe.hp.health,player.health.health,foe.used])

	await ticks(65)

func run() -> void:
	if campaign_route():
		await start_campaign_segment()
	else:
		change_scene_to_file("res://tests/fixtures/title.tscn")
		await scene_changed
		await ticks(18)
		for i in 8: await press(JOY_BUTTON_DPAD_DOWN)
		await press(JOY_BUTTON_A)
		if current_scene and current_scene.name=="Mountain":
			await ticks(1)
		else:
			await scene_changed
		await ticks(30)
	w = current_scene
	player = w.hero
	await press(JOY_BUTTON_START)
	check("Pause",paused)
	await press(JOY_BUTTON_START)
	check("Resume",not paused)
	await photo("Threshold06")
	check("Wind",w.beds.breeze.playing and root.get_node("Soundscape").current=="heights")
	await speak()
	check("Seal",w.seen.has(0))
	await travel(990)
	await travel(1230,1)
	await travel(1400)
	await travel(1660,1)
	await ticks(65)
	check("Pass",w.queen.position.y<415,w.queen.position)
	await ticks(80)
	await photo("Pass06")
	await battle(1940)
	await travel(2515)
	await press(JOY_BUTTON_Y)
	await ticks(108)
	await travel(2670)
	await ticks(45)
	await speak()
	check("Loft",w.seen.has(3),player.position)
	check("Climb",w.queen.climb_count>0 and w.queen.land_count>0,[w.queen.position,w.queen.climb_count])
	await photo("Loft06")
	await travel(2885)
	await travel(2700)
	await speak()
	check("Channel stone",w.seen.has(6))
	await travel(2910)
	await speak()
	check("Keeper",w.seen.has(4) and not player.combat.stage)
	await travel(3150)
	await travel(3560)
	await photo("Bridge06")
	check("Falls",w.beds.falls.playing)
	await travel(3810,1)
	await travel(3970)
	await travel(4205,2)
	await travel(4690)
	await speak()
	check("Reset",w.sluice.step==0 and w.sluice.warning>0)
	await photo("Temple06")
	await travel(4710,2)
	check("Upper path",w.gallery.above(),player.position)
	await speak()
	check("Unlit",w.gallery.lights==0)
	for lamp in [5200,4670,4940]:
		if lamp==4670: await travel(4950)
		await travel(lamp,2 if lamp==4940 else 1)
		await speak()
	check("Moon pearl",w.seen.has(7))
	await photo("Pearl61")
	await travel(5370)
	for x in [5220,4690,4955]:
		await travel(x)
		await speak()
	check("Door",w.seen.has(9))
	player.health.invulnerable = 0
	player.health.take_damage(999,1,player.position,0)
	await scene_changed
	await ticks(18)
	w = current_scene
	player = w.hero
	check("Checkpoint",w.seen.has(9) and player.health.max_health>=110 and not player.health.dead,player.position)
	await travel(5890)
	await ticks(80)
	check("Queen crossing",w.queen.position.x>5600,w.queen.position)
	await photo("Spring06")
	await travel(6000)
	await speak()
	check("Spring",w.seen.has(5))
	await travel(6130)
	await battle(6450)
	await travel(6945)
	await travel(7230,1)
	await battle(7580)
	await travel(8060)
	await travel(8390,1)
	await travel(8750,1)
	await travel(9020,1)
	await travel(9490)
	await ticks(60)
	check("Summit",w.queen.position.y<130,w.queen.position)
	await battle(10160)
	check("Three phases",w.guardian.phase==3 and w.guardian.used.has("Fault") and w.guardian.used.has("Starfall"))
	check("Score",root.get_node("Soundscape").current=="heart")
	await ticks(42)
	await press(JOY_BUTTON_Y)
	await photo("Heart06")
	for i in 7: await press(JOY_BUTTON_A)
	await ticks(143)
	check("Ending",w.seen.has(12) and not paused and not player.combat.stage)
	if campaign_route():
		await start_campaign_segment()
		check("Resume at dawn",current_scene.seen.has(12))
	await photo("Dawn06")
	print("Profile ",Engine.get_physics_frames()," physics ticks / ",Engine.get_process_frames()," frames in ",Time.get_ticks_msec()," ms")
	await finish_suite()
