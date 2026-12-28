extends "res://tests/controller.gd"
# Run with -- --archive-test. All paths are private to this invocation.
const Archive = preload("res://scripts/mountain/archive.gd")
var game
var folder:String

func home() -> void:
	paused = false
	change_scene_to_file("res://scenes/main/title.tscn")
	await scene_changed
	await ticks(30)

func load_again(slot:=1) -> void:
	await home()
	check("Load slot "+str(slot),game.resume(slot))
	await ticks(20)

func run() -> void:
	if not OS.get_cmdline_user_args().has("--archive-test"):
		quit(2)
		return
	folder = "/tmp/bb-campaign-%d-%d/" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(folder)
	OS.set_environment("BB_TEST_ARCHIVE",folder+"mountain-v1")
	game = root.get_node("Campaign")
	game.prefix = folder+"campaign-"
	print("Sandbox ",folder," devices ",Input.get_connected_joypads())
	await home()
	check("Only two primary buttons",current_scene.options.map(func(b):return b.text)==["PLAY GAME","SAVE THE GAME"])
	await press(JOY_BUTTON_DPAD_DOWN)
	check("D-pad focus",root.gui_get_focus_owner().text=="SAVE THE GAME")
	await press(JOY_BUTTON_A)
	check("Empty slots",current_scene.page=="slots" and current_scene.options.size()==4)
	await press(JOY_BUTTON_B)
	stick(JOY_AXIS_LEFT_Y,-0.9)
	await ticks(3)
	stick(JOY_AXIS_LEFT_Y,0)
	check("Stick focus",root.gui_get_focus_owner().text=="PLAY GAME")
	await tap(KEY_ENTER)
	await ticks(12)
	check("Fresh opening",current_scene.name=="Departure" and game.state.place=="well" and game.active==1)
	await tap(KEY_ENTER)
	await tap(KEY_ESCAPE)
	check("Back cannot skip opening",current_scene.beat==0)
	for i in 3: await press(JOY_BUTTON_A)
	await ticks(20)
	check("Chera departure",current_scene.name=="Living" and game.load_slot(1).place=="forest")
	await tap(KEY_ESCAPE)
	for i in 3: await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	check("Pause save defaults to cancel",root.gui_get_focus_owner().text=="Cancel")
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	check("Confirmed checkpoint",game.load_slot(1).generation==3)
	await tap(KEY_ESCAPE)
	await home()
	await tap(KEY_ENTER)
	check("Existing campaign offers resume",current_scene.options[0].text=="Resume")
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await tap(KEY_ENTER)
	check("Replacement protected",current_scene.page=="replace" and root.gui_get_focus_owner().text=="Cancel")
	await tap(KEY_ENTER)
	check("Cancel preserves save",game.load_slot(1).place=="forest" and not game.begin(1))
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await ticks(12)
	check("Separate new journey",game.active==2 and game.load_slot(1).place=="forest")
	await home()
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await tap(KEY_ENTER)
	await ticks(12)
	check("Manage loads original",current_scene.name=="Living" and game.active==1)
	var w = current_scene
	w.hero.position = w.PathData.EXIT
	await tap(KEY_E)
	check("Missing abilities block gate",game.state.place=="forest")
	for id in 7: w.collect(id)
	w.foe.hp.health = 0
	w.hero.position = Vector2(9950,-558)
	await ticks(8)
	check("Lamp saved",game.load_slot(1).lamp==7)
	await load_again()
	w = current_scene
	check("Lamp inventory and HP",w.skills.wind==3 and w.skills.root==3 and w.hero.health.max_health==105 and w.lamp==7)
	var old:int = w.hero.get_instance_id()
	w.hero.health.take_damage(500,1,w.hero.position,0)
	await ticks(80)
	check("Death returns to lamp",w.hero.get_instance_id()!=old and absf(w.hero.position.x-9950)<5)
	w.hero.position = w.PathData.EXIT
	await tap(KEY_E)
	await ticks(18)
	check("Lotus gate",current_scene.name=="Sanctum" and current_scene.hero.health.max_health==105)
	await load_again()
	current_scene.foe.hp.health = 0
	await ticks(125)
	check("Guardian victory opens road",current_scene.name=="Departure" and game.state.place=="road")
	for i in 2: await tap(KEY_ENTER)
	await ticks(15)
	w = current_scene
	check("Court entry",w.name=="Chola" and w.quest.stage==0)
	w.quest.advance(8)
	check("Cannot skip proof",w.quest.stage==0)
	for i in 6: w.quest.advance(i)
	await load_again()
	w = current_scene
	check("Queen audience restored",w.quest.stage==6 and w.quest.trust==2 and not w.get_node("Seal").visible)
	for i in [6,7,8]: w.quest.advance(i)
	await load_again()
	w = current_scene
	check("Passage restored",not w.door.visible and w.quest.stage==9)
	w.hero.position = Vector2(8430,548)
	await ticks(8)
	await tap(KEY_E)
	await ticks(15)
	w = current_scene
	check("Queen joins",w.name=="Expedition" and w.queen.is_on_floor())
	for id in ["departure","wood"]:
		w.story.pending = id
		w._finish(1)
	w.checkpoint(7360)
	await load_again()
	w = current_scene
	check("Pre-sea Queen",w.raft.done and not w.ship.done and absf(w.queen.position.x-w.hero.position.x)<200)
	w.landed(w.ship)
	await load_again()
	w = current_scene
	check("Shore and companion",w.ship.done and w.beast.escaped and not w.story.seen.has("shore") and w.queen.is_on_floor())
	for id in ["shore","gate"]:
		w.story.pending = id
		w._finish(1)
	await load_again()
	w = current_scene
	check("Required talks only",w.story.seen.size()==4 and w.story.seen.has("gate"))
	w.hero.position = Vector2(14510,344)
	w.queen.position = Vector2(14440,344)
	await ticks(10)
	await tap(KEY_E)
	await ticks(20)
	w = current_scene
	check("Mountain begins before seal",w.name=="Mountain" and not w.seen and w.base_hp==105)
	await tap(KEY_E)
	for i in 3: await tap(KEY_ENTER)
	check("Seal completed",w.seen.has(0))
	w.seen[9] = true
	w.checkpoint(5630,410)
	await load_again()
	w = current_scene
	check("Sluice checkpoint",w.sluice.step==3 and w.queen.position.x>5400)
	w.seen[10160] = true
	w.write_point(Vector2(10000,122))
	await load_again()
	w = current_scene
	check("Victory distinct from dawn",w.guardian.hp.health==0 and not w.seen.has(12))
	await tap(KEY_E)
	for i in 7: await tap(KEY_ENTER)
	await ticks(10)
	await load_again()
	w = current_scene
	check("Dawn persists",w.seen.has(12) and not game.advance("mountain") and game.state.place=="mountain")
	await tap(KEY_ESCAPE)
	check("No campaign replay selector",not w.get_node("Pause").panel.get_children().any(func(b):return b is Button and b.text.contains("Replay")))
	await home()
	var legacy := '{"base":100,"flags":[0,3,7,9,10160,12],"generation":7,"hp":34,"region":8,"root":3,"version":1,"wind":3,"x":10000}'
	var f := FileAccess.open(Archive.path()+".1",FileAccess.WRITE)
	f.store_string(legacy+"\n"+legacy.sha256_text())
	f.close()
	var before := FileAccess.get_sha256(Archive.path()+".1")
	await load_again(4)
	w = current_scene
	check("Legacy flags HP and Queen",w.seen.has(12) and w.seen.has(7) and w.hero.health.health==34 and w.hero.health.max_health==110 and w.queen.position.x>9700)
	check("Legacy source retained",game.save() and FileAccess.get_sha256(Archive.path()+".1")==before and not FileAccess.file_exists(Archive.path()+".0"))
	await home()
	var newest:int = game.load_slot(1).generation
	f = FileAccess.open(game.file(1,newest%2),FileAccess.WRITE)
	f.store_string("interrupted")
	f.close()
	check("Backup generation",game.load_slot(1).generation==newest-1)
	check("Explicit replacement",game.begin(2,true))
	await ticks(10)
	check("Other saves independent",game.load_slot(1).place=="mountain" and game.load_slot(4).imported and game.load_slot(2).place=="well")
	print("Campaign failures ",failures)
	await finish_suite()
