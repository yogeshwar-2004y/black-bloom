extends CanvasLayer

@export var in_game := false
var panel := VBoxContainer.new()
var controls := VBoxContainer.new()
var ivory := Color("fff0cd")
var gold := Color("ffc574")

func _ready() -> void:
	var shade := ColorRect.new()
	shade.size = Vector2(1280,720)
	shade.color = Color("071322aa" if in_game else "07132244")
	add_child(shade)
	for box in [panel,controls]:
		add_child(box)
		box.position = Vector2(360 if in_game else 66,136)
		box.custom_minimum_size = Vector2(560,448)
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation",12)
	_label(panel,"B L A C K   B L O O M" if in_game else "T H E   L A S T   B L O O M",17,gold)
	_label(panel,"Paused" if in_game else "BLACK BLOOM",62,ivory)
	_label(panel,"───   ✧   ───",23,gold)
	if in_game:
		_button(panel,"Resume",_toggle)
		_button(panel,"Restart Level",_restart)
		_button(panel,"Main Menu",_title)
	else:
		_button(panel,"Movement Test",_start)
		_button(panel,"Combat Test",_combat)
		_button(panel,"Controls",_controls)
		_button(panel,"Exit",get_tree().quit)
		_label(controls,"Controls",46,gold)
		_label(controls,"A / D   or   ← / →     Move\nSpace     Jump\nJ / Left click     Sword combo\nEsc     Pause or resume\nR     Restart level\nE     Interact (reserved)",23,ivory)
		_button(controls,"Back",_controls)
	controls.hide()
	visible = not in_game
	if visible:
		panel.get_child(3).grab_focus()
		panel.modulate.a = 0
		create_tween().tween_property(panel,"modulate:a",1.0,0.35)

func _label(box: VBoxContainer, caption: String, size_px: int, tint: Color) -> void:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",size_px)
	label.add_theme_color_override("font_color",tint)
	label.add_theme_color_override("font_shadow_color",Color("060d21"))
	label.add_theme_constant_override("shadow_offset_y",3)
	if size_px > 40:
		var serif := SystemFont.new()
		serif.font_names = PackedStringArray(["Baskerville","Georgia","DejaVu Serif"])
		label.add_theme_font_override("font",serif)
	box.add_child(label)

func _button(box: VBoxContainer, caption: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(284,52)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size",21)
	b.add_theme_color_override("font_color",ivory)
	for mode in ["normal","hover","focus","pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("0a1929ed" if mode=="normal" else "214049")
		style.border_color = Color("457072") if mode=="normal" else gold
		style.set_border_width_all(1)
		style.set_corner_radius_all(5)
		b.add_theme_stylebox_override(mode,style)
	b.mouse_entered.connect(b.grab_focus)
	b.pressed.connect(callback)
	box.add_child(b)

func _controls() -> void:
	controls.visible = not controls.visible
	panel.visible = not controls.visible
	if controls.visible:
		controls.get_child(-1).grab_focus()
	else:
		panel.get_child(5).grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if in_game:
			_toggle()
		elif controls.visible:
			_controls()
	elif in_game and event.is_action_pressed("restart"):
		_restart()

func _toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		panel.get_child(3).grab_focus()

func _combat() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/phase_2_combat_test.tscn")

func _start() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/phase_1_test_level.tscn")

func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main/title.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_F9 and event.pressed and not event.echo:
		await RenderingServer.frame_post_draw
		var path := "user://%s.png" % get_tree().current_scene.name
		get_viewport().get_texture().get_image().save_png(path)
