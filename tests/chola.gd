extends "res://tests/controller.gd"

var pad := true
var w

func action(b: JoyButton,k: Key) -> void:
	if pad: await press(b)
	else: await tap(k)

func walk(x: int) -> void:
	if player.position.x<2210 and x>2440:
		await walk(2210)
		await action(JOY_BUTTON_A,KEY_SPACE)
	if player.position.x<4980 and x>5210:
		await walk(4980)
		await action(JOY_BUTTON_A,KEY_SPACE)
	if player.position.x>5240 and x<5030:
		await walk(5240)
		await action(JOY_BUTTON_A,KEY_SPACE)
	var right: bool = player.position.x<x
	var b := JOY_BUTTON_DPAD_RIGHT if right else JOY_BUTTON_DPAD_LEFT
	var k := KEY_D if right else KEY_A
	if pad: button(b,true)
	else: key(k)
	for i in 950:
		if not pad and i%15==0 and not Input.is_action_pressed("move_right" if right else "move_left"):
			print("Re-press after lost key at ",player.position)
			key(k)
		if (x-player.position.x)*(1 if right else -1)<16: break
		await physics_frame
	if pad: button(b,false)
	else: key(k,false)
	await ticks(10)
	check("Walk "+str(x),absf(player.position.x-x)<32,player.position)

func speak(stage: int) -> void:
	await action(JOY_BUTTON_Y,KEY_E)
	if stage==6:
		await action(JOY_BUTTON_DPAD_DOWN,KEY_DOWN)
		check("Q06" if pad else "Q07",w.talk.option==1)
		if pad:
			await action(JOY_BUTTON_START,KEY_ESCAPE)
			check("Dialogue pause",w.get_node("Pause").visible)
			await press(JOY_BUTTON_A)
			check("Dialogue resume",paused and not w.get_node("Pause").visible)
			await photo("Audience50")
	for i in 7:
		if w.talk.pages.is_empty(): break
		await action(JOY_BUTTON_A,KEY_ENTER)
	await ticks(3)
	check("Mission "+str(stage),w.quest.stage==stage and not paused,w.quest.stage)

func run() -> void:
	for use_pad in ([true] if campaign_route() else [true,false]):
		pad = use_pad
		if campaign_route():
			await start_campaign_segment()
		else:
			change_scene_to_file("res://tests/fixtures/title.tscn")
			await scene_changed
			await ticks(15)
			for i in 6: await action(JOY_BUTTON_DPAD_DOWN,KEY_DOWN)
			await action(JOY_BUTTON_A,KEY_ENTER)
			await ticks(10)
		w = current_scene
		player = w.hero
		check("Q01 W02",w.name=="Chola" and w.quest.stage==0)
		await walk(760)
		check("Q02",w.quest.stage==1)
		await speak(2)
		await walk(1630)
		if pad: await photo("Market50")
		await speak(3)
		await walk(3210)
		if pad: await photo("Fort50")
		await walk(6120)
		check("Q03 Q04",w.quest.stage==4)
		await speak(5)
		await walk(7190)
		await ticks(95)
		check("Q05 W03 W06 W07",root.get_node("Soundscape").current=="court" and w.site==3)
		await speak(6)
		await walk(4465)
		await action(JOY_BUTTON_A,KEY_SPACE)
		await ticks(16)
		await action(JOY_BUTTON_A,KEY_SPACE)
		await ticks(46)
		if pad: await photo("Garden50")
		await speak(7)
		check("Q08",w.quest.trust==3)
		await walk(7190)
		await speak(8)
		check("Q09",w.quest.trust==4)
		await walk(8380)
		await speak(9)
		await ticks(220)
		if pad: await photo("Passage50")
		check("Q10 W08 "+("W09" if pad else "W10"),w.quest.stage==9 and w.door.position.y>700)
		await action(JOY_BUTTON_Y,KEY_E)
		await ticks(10)
		check("Passage connects to departure",current_scene.name=="Expedition")
	await finish_suite()
