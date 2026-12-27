extends "res://tests/controller.gd"
const Archive = preload("res://scripts/mountain/archive.gd")
func run() -> void:
	if not OS.get_cmdline_user_args().has("--archive-test"):
		quit(2)
		return
	var mode := OS.get_cmdline_user_args()[-1]
	if mode=="init":
		for suffix in [".0",".1"]:
			var p:String = Archive.path()+suffix
			if FileAccess.file_exists(p): DirAccess.remove_absolute(p)
		check("Clean player",Archive.load_run().is_empty())
		await finish_suite()
		return
	change_scene_to_file("res://scenes/levels/mountain.tscn")
	await scene_changed
	await ticks(20)
	var w = current_scene
	player = w.hero
	if mode=="ended":
		check("Relaunch",w.seen.has(12) and w.guardian.hp.health==0 and player.health.health==34,[w.seen,player.health.health])
		check("Skills",player.traversal.root==3 and player.traversal.wind==3)
		check("Rewards",player.health.max_health==110 and w.seen.has(7) and w.sluice.step==3)
		await press(JOY_BUTTON_START)
		await press(JOY_BUTTON_DPAD_DOWN)
		await press(JOY_BUTTON_DPAD_DOWN)
		await press(JOY_BUTTON_A)
		await ticks(30)
		w = current_scene
		check("Replay",w.guardian.hp.health==210 and not w.seen.has(12) and w.hero.health.health==110 and w.seen.has(7))
	elif mode=="retry":
		check("Fresh encounter",w.guardian.state==w.guardian.IDLE and w.hero.position.x==9330)
		w.hero.health.health = 55
		await press(JOY_BUTTON_START)
		await press(JOY_BUTTON_DPAD_DOWN)
		await press(JOY_BUTTON_A)
		await ticks(20)
		check("Restart",current_scene.hero.health.health==110 and current_scene.seen.has(9))
		var n:int = Archive.load_run().generation
		var file := FileAccess.open(Archive.path()+"."+str(n%2),FileAccess.WRITE)
		file.store_string("incomplete")
		file.close()
		check("Backup",Archive.load_run().generation==n-1)
		var bad := "{\"flags\":[]}"
		file = FileAccess.open(Archive.path()+"."+str((n-1)%2),FileAccess.WRITE)
		file.store_string(bad+"\n"+bad.sha256_text())
		file.close()
		check("No valid slot",Archive.load_run().is_empty())
	await finish_suite()
