extends "res://tests/mountain.gd"
var frames := 0
var last := -1
var times := []
var prior := 0
func measure() -> void:
	var now := Time.get_ticks_usec()
	if prior>0: times.append((now-prior)/1000.0)
	prior = now

func capture() -> void:
	var slot := int(Engine.get_physics_frames()/4.0)
	if slot==last: return
	last = slot
	var image := root.get_texture().get_image()
	if not image.is_empty():
		image.save_jpg("/tmp/frames61/%05d.jpg"%frames,0.9)
		frames += 1

func run() -> void:
	if not pictures:
		quit(1)
		return
	change_scene_to_file("res://scenes/levels/mountain.tscn")
	await scene_changed
	await ticks(15)
	w = current_scene
	player = w.hero
	await speak()
	player.position = Vector2(3420,410)
	w.queen.position = Vector2(3310,410)
	await ticks(90)
	RenderingServer.frame_post_draw.connect(measure)
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec()-start<32000:
		stick(JOY_AXIS_LEFT_X,0.5 if int((Time.get_ticks_msec()-start)/1000)%2==0 else -0.5)
		await ticks(1)
	stick(JOY_AXIS_LEFT_X,0)
	RenderingServer.frame_post_draw.disconnect(measure)
	times.sort()
	print("REAL waterfall ms n=",times.size()," mean=",float(times.reduce(func(a,b):return a+b))/times.size()," median=",times[times.size()/2]," p95=",times[int(times.size()*0.95)]," p99=",times[int(times.size()*0.99)]," worst=",times[-1])
	DirAccess.make_dir_recursive_absolute("/tmp/frames61")
	RenderingServer.frame_post_draw.connect(capture)
	await super.run()

func finish_suite() -> void:
	RenderingServer.frame_post_draw.disconnect(capture)
	print("Film frames ",frames)
	await super.finish_suite()
