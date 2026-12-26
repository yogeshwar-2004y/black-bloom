extends "res://tests/controller.gd"

func run() -> void:
	change_scene_to_file("res://scenes/levels/chola.tscn")
	await scene_changed
	await ticks(8)
	var w = current_scene
	player = w.hero
	stick(JOY_AXIS_TRIGGER_LEFT,1)
	button(JOY_BUTTON_DPAD_RIGHT,true)
	await ticks(12)
	check("ST01 ST03",player.stealth.quiet and player.velocity.x<120 and player.stealth.noise==26)
	stick(JOY_AXIS_TRIGGER_LEFT,0)
	await ticks(12)
	check("ST11 ST13",not player.stealth.quiet and player.stealth.noise==158)
	button(JOY_BUTTON_DPAD_RIGHT,false)
	var controls = root.get_node("Controls")
	controls.right_trigger = true
	controls.apply()
	stick(JOY_AXIS_TRIGGER_RIGHT,1)
	await ticks(3)
	check("Stealth remap",player.stealth.quiet and controls.label("stealth")=="RT")
	stick(JOY_AXIS_TRIGGER_RIGHT,0)
	controls.right_trigger = false
	controls.apply()
	key(KEY_CTRL)
	await ticks(12)
	check("ST02",player.stealth.quiet)
	key(KEY_CTRL,false)
	await press(JOY_BUTTON_X)
	check("ST12",player.stealth.noise==350)
	var g = w.guards[0]
	await ticks(45)
	check("G01",g.position.x<2755)
	g.position.x = g.left+1
	await ticks(74)
	check("G02",g.face>0 and g.position.x>g.left)
	var music = root.get_node("Soundscape")
	player.position.x = 1650
	await ticks(83)
	check("W04 overlap",music.tracks.road.volume_linear>0 and music.tracks.market.volume_linear>0)
	await ticks(165)
	check("W04 settle",music.tracks.market.playing and not music.tracks.road.playing)
	g.position.x = 2960
	g.face = -1
	player.position.x = 2750
	await ticks(8)
	check("ST06",g.meter==0 and not g.Sense.clear(g,player.position))
	player.position.x = 2880
	var wall = w.block(2900,300,10,250,1)
	await ticks(7)
	check("ST05",not g.Sense.clear(g,player.position) and g.meter==0)
	wall.queue_free()
	await ticks(10)
	check("ST04 ST07 G03",g.meter>0 and g.meter<1 and g.state==g.SUSPICIOUS,g.meter)
	await ticks(28)
	check("ST08 G04",g.state==g.ALERT or g.state==g.CHASE,g.state)
	await ticks(66)
	check("G05",player.health.health<100,player.health.health)
	player.position.x = 1750
	await ticks(96)
	check("ST09",g.last>2800 and g.state in [g.SEARCH,g.INVESTIGATE],g.state)
	await ticks(350)
	check("ST10 G08",g.state in [g.IDLE,g.PATROL,g.LOOK_AROUND],g.state)
	var watch = w.guards[1]
	watch.position.x = 3350
	watch.face = -1
	player.position.x = 3260
	await ticks(30)
	check("G09",watch.state==watch.ALERT and g.state==g.INVESTIGATE,[watch.state,g.state])
	player.position.x = 2900
	g.position.x = 2950
	g.velocity = Vector2.ZERO
	g.enter(g.IDLE)
	player.get_node("Figure").face(1)
	for i in 10:
		if g.hp.health<=0: break
		await press(JOY_BUTTON_X)
		await ticks(14)
		if i==0: check("G06",g.hp.health<48,g.hp.health)
		if g.hp.health>0: player.position.x = g.position.x-45
	check("G07",g.hp.health==0 and g.state==g.DEATH,g.hp.health)
	for guard in w.guards:
		check("W05",guard.position.x>=guard.left and guard.position.x<=guard.right)
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	await ticks(10)
	check("G10",current_scene.guards[0].hp.health==48 and current_scene.quest.stage==0)
	await finish_suite()
