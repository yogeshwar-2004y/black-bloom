extends "res://tests/crossing.gd"

var wood: Node

func place(x: float,y: float,count:=24) -> void:
	player = wood.hero
	player.position = Vector2(x,y)
	player.velocity = Vector2.ZERO
	await ticks(count)

func run() -> void:
	change_scene_to_file("res://scenes/levels/phase_4_living_forest.tscn")
	await scene_changed
	wood = current_scene
	await ticks(28)
	player = wood.hero
	check("CS01 CS05",is_equal_approx(player.get_node("Figure").scale.y,1.7) and player.get_node("Figure").position==Vector2.ZERO)
	check("CS06",player.scale==Vector2.ONE and player.get_node("CollisionShape2D").shape.size==Vector2(28,72) and player.get_node("CombatController/AttackHitbox/Shape").shape.size==Vector2(52,30))
	await place(1175,500)
	await travel(1365)
	check("BR01 BR02",player.is_on_floor() and absf(player.position.y-510)<0.2,player.position)
	await ticks(18)
	var base: Vector2 = player.position
	await ticks(120)
	check("BR03",player.position.distance_to(base)<1)
	await photo("Rope42")
	await place(2380,480)
	await travel(2530,1)
	check("BR04 BR05",player.position.x>2500 and player.is_on_floor(),player.position)
	await photo("Broken42")
	await place(7560,108)
	check("BR06",player.is_on_floor() and absf(player.position.y-118)<0.2)
	await photo("Root42")
	await place(1780,300)
	check("Suspension deck",player.is_on_floor() and absf(player.position.y-322)<0.2,player.position)
	await photo("Suspension42")
	await place(3690,423)
	check("Stone deck",player.is_on_floor() and absf(player.position.y-443)<0.2,player.position)
	await photo("Stone42")
	# Board from the dock using ordinary horizontal input, then ride hands-free.
	await place(1310,605)
	await travel(1495)
	check("RA01 RA02",wood.raft.boarded(),player.position)
	var start: Vector2 = player.position
	await press(JOY_BUTTON_Y)
	check("RA04",wood.raft.moving)
	await ticks(180)
	check("RA03 RA05",player.position.x>start.x+110 and wood.raft.progress>0.2,[player.position,wood.raft.progress])
	await photo("Raft42")
	var stable := true
	for i in 590:
		await ticks(1)
		stable = stable and player.is_on_floor() and absf(player.position.y-wood.raft.position.y)<3
	check("RA06",stable and not wood.raft.moving,[wood.raft.progress,player.position])
	await travel(2720,1)
	check("RA07",player.is_on_floor() and absf(player.position.y-526)<0.3,player.position)
	await photo("RaftBank42")
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	await ticks(20)
	check("RA08",not wood.raft.moving and wood.raft.progress==0 and wood.hero!=player)
	player = wood.hero
	# Keyboard interaction can also start the raft.
	await place(1490,600)
	await tap(KEY_E)
	check("Keyboard raft",wood.raft.moving)
	wood.raft.reset()
	wood.set_physics_process(false)
	player.set_physics_process(false)
	for region in [0,1,2,3,6,8,9]:
		var pos := Vector2(preload("res://scripts/wood/path.gd").STARTS[region]+100,526)
		if region>=6:
			pos.y = -180 if region>=8 else 300
		player.position = pos
		wood.zones.enter(region)
		await ticks(250)
		check("TR profile "+str(region),wood.zones.index==region and absf(wood.zones.light.r-wood.zones.profile.light.r)<0.02)
		# Move directly to next profile to test fades independently from falling.
	# Verify the active fade, interruption and camera response independently.
	var score: AudioStreamPlayer = root.get_node("Soundscape").tracks.forest
	var playback := score.get_stream_playback()
	wood.zones.enter(0,true)
	await ticks(3)
	wood.zones.enter(1)
	await ticks(70)
	var first: float = wood.zones.players[0].volume_linear
	var second: float = wood.zones.players[1].volume_linear
	check("TR06 TR07 TR09",playback==score.get_stream_playback() and first>0.01 and second>0.01 and first+second<1.1,[first,second])
	paused = true
	var frozen: float = wood.zones.players[0].volume_linear
	await ticks(15)
	check("Pause zone fade",is_equal_approx(frozen,wood.zones.players[0].volume_linear))
	paused = false
	wood.zones.enter(2)
	await ticks(255)
	check("Interrupted fade settles",wood.zones.players.filter(func(v):return v.playing).size()==1)
	player.position = Vector2(3040,526)
	wood.camera.position = Vector2(3120,380)
	wood.camera.reset_smoothing()
	await ticks(6)
	var previous: Vector2 = wood.camera.get_screen_center_position()
	var max_step := 0.0
	for i in 120:
		wood.camera.position.x += 2
		await ticks(1)
		var next: Vector2 = wood.camera.get_screen_center_position()
		max_step = maxf(max_step,previous.distance_to(next))
		previous = next
	check("TR10",max_step<12,max_step)
	check("TR08",root.get_node("Soundscape").tracks.size()==5 and wood.zones.players.size()==2)
	await finish_suite()
