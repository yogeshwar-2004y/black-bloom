extends "res://tests/crossing.gd"
var game
var out:String
var slot := 1
var snapshots := []

func keep_checkpoint() -> void:
	var run:Dictionary = game.load_slot(1)
	snapshots.append(FileAccess.get_file_as_string(game.file(1,run.generation%2)))
func snap(label:String) -> void:
	if not pictures: return
	await ticks(10)
	await RenderingServer.frame_post_draw
	check(label,root.get_texture().get_image().save_png(out+"/"+label+".png")==OK)

func restore() -> void:
	change_scene_to_file("res://scenes/main/title.tscn")
	await scene_changed
	await ticks(10)
	check("Resume",game.resume(slot))
	await ticks(35)
	player = current_scene.hero

func use_site(goal:int) -> void:
	await ticks(14)
	await press(JOY_BUTTON_Y)
	for i in 7:
		if not paused: break
		await press(JOY_BUTTON_A)
	await ticks(12)
	keep_checkpoint()
	check("Milestone "+str(goal),game.state.get("bed",-1)==goal and game.load_slot(slot).get("bed",-1)==goal and not paused,player.position)

func run() -> void:
	out = OS.get_cmdline_user_args()[0] if pictures else "/tmp/bb-bed-%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(out)
	game = root.get_node("Campaign")
	game.prefix = out+"/journey-"
	var records := FileAccess.get_file_as_string("res://docs/campaign/qa/dawn.txt").strip_edges().split("\n\n")
	var f := FileAccess.open(game.file(1,0),FileAccess.WRITE)
	f.store_string(records[1])
	f.close()
	await restore()
	var dawn:String = game.state.archive
	check("Original dawn",current_scene.seen.has(12))
	await tap(KEY_E)
	await snap("Palm")
	await tap(KEY_ESCAPE)
	check("Cancel before custody",not paused and game.load_slot(1).place=="mountain")
	await press(JOY_BUTTON_Y)
	for i in 5: await press(JOY_BUTTON_A)
	await ticks(30)
	check("Stone palm",current_scene.name=="OtherBed" and game.state.bed==0)
	player = current_scene.hero
	keep_checkpoint()
	check("Abilities and health",player.traversal.wind==3 and player.traversal.root==3 and player.health.health==34)
	await travel(890)
	await snap("Pass")
	await travel(1170,2)
	await travel(2110)
	await snap("Lotus")
	await use_site(1)
	await travel(2760)
	await use_site(2)
	await ticks(45)
	check("Queen anchors",absf(current_scene.queen.position.x-2650)<20,current_scene.queen.position)
	await snap("Chain")
	stick(JOY_AXIS_LEFT_X,1)
	await scene_changed
	stick(JOY_AXIS_LEFT_X,0)
	await ticks(36)
	player = current_scene.hero
	check("Fall resets both",current_scene.step==2 and absf(player.position.x-2840)<30 and absf(current_scene.queen.position.x-2650)<20)
	await travel(2955)
	await travel(3195,2)
	await travel(3465,2)
	await snap("Crossing")
	await travel(3740,2)
	await travel(3830)
	await use_site(3)
	await travel(4490)
	await press(JOY_BUTTON_Y)
	check("Wait for partner",not paused and game.state.bed==3)
	await ticks(180)
	check("Reunion",current_scene.queen.position.x>4100,current_scene.queen.position)
	await use_site(4)
	await travel(4150)
	await tap(KEY_E)
	check("Inlet blocked",current_scene.warning>0 and game.state.bed==4)
	await travel(4780)
	await travel(5010,2)
	await use_site(5)
	await restore()
	check("Outlet saved",current_scene.step==5 and player.position.y<410)
	await travel(4150)
	await use_site(6)
	await restore()
	check("Restore flow",current_scene.step==6)
	await travel(4490)
	await press(JOY_BUTTON_Y)
	check("Observation cannot skip",not paused and game.state.bed==6)
	await ticks(245)
	await snap("Filtration")
	await tap(KEY_E)
	await tap(KEY_ENTER)
	await snap("Decision")
	await tap(KEY_ESCAPE)
	check("Observation cancelled",game.load_slot(1).bed==6)
	await use_site(7)
	await restore()
	check("Home still pending",game.state.bed==7 and game.state.archive==dawn and not game.advance("bed"))
	await snap("Channel")
	if not pictures:
		slot = 2
		for i in snapshots.size():
			f = FileAccess.open(game.file(2,0),FileAccess.WRITE)
			f.store_string(snapshots[i])
			f.close()
			await restore()
			check("Reload milestone "+str(i),current_scene.step==i and player.is_on_floor() and current_scene.queen.is_on_floor() and game.state.archive==dawn)
		OS.set_environment("BB_TEST_ARCHIVE",out+"/old")
		f = FileAccess.open(out+"/old.1",FileAccess.WRITE)
		var minimum := '{"base":100,"flags":[0,9,10160,12],"generation":2,"hp":30,"region":8,"root":3,"version":1,"wind":3,"x":10000}'
		var legacy := minimum+"\n"+minimum.sha256_text()
		f.store_string(legacy)
		f.close()
		slot = 4
		await restore()
		await tap(KEY_E)
		for i in 5: await tap(KEY_ENTER)
		await ticks(30)
		check("Legacy transfer",game.state.imported and game.load_slot(4).bed==0 and FileAccess.get_file_as_string(out+"/old.1")==legacy and current_scene.hero.health.max_health==100)
		var invalid:Dictionary = game.state.duplicate(true)
		invalid.archive = JSON.parse_string(records[0].split("\n")[0]).archive
		check("Reject pre-dawn",not game.valid(invalid))
		check("Reject skip",not game.restore_channel(3))
		var good:String = game.prefix
		game.prefix = out+"/missing/sub/"
		check("Rollback",not game.restore_channel(0) and game.state.bed==0)
		game.prefix = good
		current_scene.hero.health.take_damage(999,1,current_scene.hero.position,0)
		await scene_changed
		await ticks(30)
		check("Death recovery",current_scene.step==0 and not current_scene.hero.health.dead)
	print("Bed failures ",failures)
	await finish_suite()
