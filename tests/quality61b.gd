extends "res://tests/controller.gd"

# The headless test calls the interruption handler directly. The separate
# graphical probe verifies that actual window events reach that handler.
func run() -> void:
	change_scene_to_file("res://scenes/levels/mountain.tscn")
	await scene_changed
	await ticks(24)
	var w = current_scene
	var menu = w.get_node("Pause")
	player = w.hero
	var clock: float = w.elapsed
	var at := player.position
	var hp: int = player.health.health
	var progress: Dictionary = w.saved.duplicate(true)
	player.jump_requested = true
	player.combat.pressed = true
	player.combat.buffered_until = 1.0
	player.dodge.buffered = 0.1
	menu._interrupt()
	menu._interrupt()
	check("Interruption is idempotent",paused and menu.visible and menu.interrupted)
	check("Deferred actions cleared",not player.jump_requested and not player.combat.pressed and player.combat.buffered_until<0 and player.dodge.buffered==0)
	stick(JOY_AXIS_LEFT_X,1.0)
	await press(JOY_BUTTON_X)
	await ticks(30)
	stick(JOY_AXIS_LEFT_X,0.0)
	check("Progress frozen",w.elapsed==clock and player.position==at and player.health.health==hp and w.saved==progress)
	await press(JOY_BUTTON_START)
	check("Resume",not paused and not menu.visible and not menu.interrupted and w.elapsed>clock and player.combat.stage==0)
	await tap(KEY_ESCAPE)
	menu._interrupt()
	check("Manual pause retained",paused and menu.visible and not menu.interrupted)
	await tap(KEY_ESCAPE)
	check("Keyboard resume",not paused)
	check("Separate symbols",w.sluice.inserts.map(func(v):return v.mark)==[0,1,2])
	w.sluice.turn(0)
	check("Wrong turn",w.sluice.step==0 and w.sluice.wrong_index==0 and w.sluice.warning>0)
	w.sluice.turn(2)
	check("River accepted",w.sluice.step==1 and w.sluice.warning==0)
	w.sluice.turn(0)
	w.sluice.turn(1)
	check("Temple solved",w.sluice.step==3 and w.seen.has(9))
	await finish_suite()
