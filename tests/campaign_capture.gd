extends Node
# Autoload in a disposable export only. Preserve real saves and settings.
var folder:String
var game
func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	folder = OS.get_cmdline_user_args()[0]+"/"
	game = get_node("/root/Campaign")
	game.prefix = folder+"capture-"
	call_deferred("run")

func settle():
	for i in 32: await get_tree().process_frame

func snap(label):
	await settle()
	await RenderingServer.frame_post_draw
	var im = get_viewport().get_texture().get_image()
	var rc = im.save_png(folder+label+".png")
	print("Capture ",label," ",im.get_size()," result ",rc)
	await get_tree().process_frame

func tap(code):
	for down in [true,false]:
		var e = InputEventKey.new()
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await get_tree().process_frame
		await get_tree().process_frame

func run():
	await snap("Title")
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await snap("Empty")
	await tap(KEY_ESCAPE)
	await tap(KEY_UP)
	await tap(KEY_ENTER)
	await snap("Chera")
	await tap(KEY_ENTER)
	await tap(KEY_ENTER)
	await tap(KEY_ENTER)
	await settle()
	print("Entered ",get_tree().current_scene.name)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main/title.tscn")
	await get_tree().scene_changed
	await settle()
	await tap(KEY_ENTER)
	await snap("Resume")
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await tap(KEY_ENTER)
	await snap("Replace")
	await tap(KEY_ESCAPE)
	await tap(KEY_ESCAPE)
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await snap("Saves")
	print("DONE")
	get_node("/root/Soundscape").close_game()
