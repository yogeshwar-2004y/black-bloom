extends SceneTree

var failures := 0
var player: CharacterBody2D
var pictures := DisplayServer.get_name() != "headless"

func _initialize() -> void:
	run.call_deferred()

func check(id: String, ok: bool, detail: Variant = "") -> void:
	print(id, " PASS " if ok else " FAIL ", detail)
	if not ok:
		failures += 1

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func key(code: Key, down := true) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code)
	await ticks(2)
	key(code,false)
	await ticks(1)

func photo(file: String) -> void:
	if pictures:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/bb-"+file+".png")

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await ticks(30)
	check("T01",current_scene.name=="Title")
	await photo("title")
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	var shown: bool = current_scene.controls.visible
	await tap(KEY_ESCAPE)
	check("T02",shown and current_scene.panel.visible)
	await tap(KEY_UP)
	await tap(KEY_UP)
	await tap(KEY_ENTER)
	await ticks(6)
	player = current_scene.get_node("Arulvendan")
	check("T03",player.is_on_floor(),player.position)
	await photo("trail")
	key(KEY_D)
	await ticks(30)
	check("T04",player.position.x>330,player.position)
	var right: bool = player.get_node("Figure").scale.x>0
	key(KEY_D,false)
	key(KEY_LEFT)
	await ticks(30)
	check("T05",player.velocity.x<0,player.position)
	check("T06",right and player.get_node("Figure").transform.x.x<0)
	key(KEY_LEFT,false)
	await ticks(9)
	check("T07",player.velocity.x==0)
	var anim: AnimationPlayer = player.get_node("Figure/AnimationPlayer")
	var idle := anim.current_animation=="IDLE"
	await tap(KEY_SPACE)
	check("T08",player.velocity.y<0,player.velocity)
	var rising := anim.current_animation=="JUMP"
	await ticks(8)
	var vy := player.velocity.y
	await tap(KEY_SPACE)
	check("T09",player.velocity.y>vy,player.velocity)
	await ticks(16)
	check("T10",player.velocity.y>0,player.velocity)
	var falling := anim.current_animation=="FALL"
	await ticks(24)
	check("T11",player.is_on_floor() and absf(player.position.y-544)<1)
	key(KEY_RIGHT)
	await ticks(130)
	check("T13",player.is_on_wall() and absf(player.position.x-754)<1,player.position)
	await tap(KEY_SPACE)
	await ticks(42)
	check("T11 raised",player.is_on_floor() and absf(player.position.y-480)<1,player.position)
	check("T15",idle and rising and falling and anim.current_animation=="RUN")
	var cam := root.get_camera_2d()
	var previous := cam.get_screen_center_position()
	var step := 0.0
	for i in 157:
		await physics_frame
		var center := cam.get_screen_center_position()
		step = maxf(step,center.distance_to(previous))
		previous = center
	check("T12",player.is_on_floor() and absf(player.position.y-640)<1,player.position)
	check("T14",previous.x>1300 and step<20,[previous,step])
	await photo("basin")
	for height in [576,512,448,384]:
		await ticks(65)
		await tap(KEY_SPACE)
		await ticks(44)
		check("stair",player.is_on_floor() and absf(player.position.y-height)<1,player.position)
	await ticks(270)
	check("end wall",player.is_on_wall() and absf(player.position.x-3570)<1,player.position)
	await photo("end")
	key(KEY_RIGHT,false)
	await tap(KEY_ESCAPE)
	check("T16",paused and current_scene.get_node("Pause").visible)
	await tap(KEY_ENTER)
	check("T17",not paused)
	var old := player.get_instance_id()
	await tap(KEY_R)
	await ticks(4)
	player = current_scene.get_node("Arulvendan")
	check("T18 R",player.get_instance_id()!=old and player.position.x==240)
	old = player.get_instance_id()
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await ticks(4)
	check("T18 button",not paused and current_scene.get_node("Arulvendan").get_instance_id()!=old)
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await ticks(5)
	check("T19",not paused and current_scene.name=="Title")
	await finish_suite()

func finish_suite() -> void:
	# Give the audio driver time to retire voices before closing fast simulations.
	if current_scene:
		current_scene.process_mode = Node.PROCESS_MODE_DISABLED
		for source in current_scene.find_children("*","AudioStreamPlayer2D",true,false):
			source.stop()
	for node in get_nodes_in_group("zone_audio"):
		node.stop()
	root.get_node("Soundscape").silence()
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	quit(failures)
