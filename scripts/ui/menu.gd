extends CanvasLayer

@export var in_game := false
var ended := false
var save_prompt := false
var save_button: Button
var roads := false
var panel := VBoxContainer.new()
var controls := VBoxContainer.new()
var mix := VBoxContainer.new()
var mix_button: Button
var footer := Label.new()
var bindings := Label.new()
var settings: Button
var held := 0
var repeat_after := 0.0
var disconnected := false
var ivory := Color("fff0cd")
var gold := Color("ffc574")

# Freeze before the hero's next physics step even when the compositor stops
# drawing but still dispatches ticks. Only an explicit Resume can unpause.
var interrupted := false
var watch_window := false

func unavailable() -> bool:
	if not watch_window: return false
	var window := get_window()
	return not window.has_focus() or not window.visible or window.mode == Window.MODE_MINIMIZED or not DisplayServer.window_can_draw()

func _notification(what: int) -> void:
	if watch_window and is_inside_tree() and what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_interrupt()

func _physics_process(_dt:float) -> void:
	if unavailable(): _interrupt()

func _interrupt() -> void:
	held = 0
	if visible or ended or get_tree().paused: return
	interrupted = true
	var hero = get_parent().get_node_or_null("Arulvendan")
	if hero and hero.is_node_ready():
		hero.jump_requested = false
		hero.combat.pressed = false
		hero.combat.queued = false
		hero.combat.buffered_until = -1
		hero.dodge.buffered = 0
	_toggle()

func _ready() -> void:
	var shade := ColorRect.new()
	shade.size = Vector2(1280,720)
	shade.color = Color("071322aa" if in_game else "07132255")
	add_child(shade)
	for box in [panel,controls,mix]:
		add_child(box)
		box.position = Vector2(360 if in_game else 66,36)
		box.custom_minimum_size = Vector2(560,574)
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation",12)
	_label(panel,"B L A C K   B L O O M" if in_game else "T H E   L A S T   B L O O M",17,gold)
	_label(panel,"Paused" if in_game else "BLACK BLOOM",62,ivory)
	_label(panel,"───   ✧   ───",23,gold)
	if in_game:
		_button(panel,"Resume",_toggle)
		_button(panel,"Restart Checkpoint" if get_parent().name in ["Mountain","OtherBed"] else "Restart Level",_restart)
		if get_parent().name=="Mountain" and not Campaign.active:
			_button(panel,"Replay Guardian",func(): get_parent().replay_guardian())
			panel.get_child(-1).hide()
			_button(panel,"Replay Chapter",func(): get_parent().replay_chapter())
			panel.get_child(-1).hide()
		_button(panel,"Main Menu",_title)
		if Campaign.active:
			_button(panel,"Save checkpoint",_confirm_save)
			save_button = panel.get_child(-1)
	else:
		_button(panel,"Movement Test",_start)
		_button(panel,"Combat Test",_combat)
	_button(panel,"Input Settings",_controls)
	settings = panel.get_child(-1)
	_button(panel,"Audio Settings",_mix)
	mix_button = panel.get_child(-1)
	_label(mix,"Audio Settings",40,gold)
	_label(mix,"←   Adjust   →     •     Select to cycle",17,ivory)
	for index in 6:
		_button(mix,"",_adjust.bind(index,1))
		mix.get_child(-1).custom_minimum_size = Vector2(382,46)
	_button(mix,"Back",_mix)
	mix.hide()
	if not in_game:
		if get_tree().has_meta("forest_run"):
			get_tree().remove_meta("forest_run")
		Soundscape.location("title")
		if get_tree().has_meta("recover_gate"):
			_living.call_deferred()
	else:
		if get_parent().name not in ["Chola","Expedition","Mountain","OtherBed"]:
			Soundscape.location({"SwordYard":"combat","Sanctum":"guardian"}.get(get_parent().name,"forest"))
	if not in_game:
		_button(panel,"Encounter Test",_forest)
		_button(panel,"Living Forest",_living)
		_button(panel,"Chola Kingdom",_chola)
		_button(panel,"The Queen’s Journey",_expedition)
		var run := preload("res://scripts/mountain/archive.gd").load_run()
		_button(panel,"Forgotten Kingdom" if run.is_empty() else "Continue Kingdom",_mountain)
		panel.add_theme_constant_override("separation",4)
		for child in panel.get_children():
			if child is Button:
				child.custom_minimum_size.y = 38
		_button(panel,"Exit",Soundscape.close_game)
	_label(controls,"Input Settings",40,gold)
	bindings.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bindings.add_theme_font_size_override("font_size",19)
	controls.add_child(bindings)
	for callback in [_swap,_keys,_zone,_rumble,_defaults,_prompts,_trigger,_controls]:
		_button(controls,"",callback)
		controls.get_child(-1).custom_minimum_size = Vector2(374,43)
	footer.position = Vector2(0,656)
	footer.size = Vector2(1280,44)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size",19)
	footer.add_theme_color_override("font_color",ivory)
	var band := ColorRect.new()
	band.position = footer.position
	band.size = footer.size
	band.color = Color("071322de")
	add_child(band)
	add_child(footer)
	Controls.changed.connect(_refresh)
	Controls.lost_pad.connect(_lost)
	controls.hide()
	_refresh()
	visible = not in_game
	watch_window = in_game and DisplayServer.get_name() != "headless"
	process_physics_priority = -100
	set_physics_process(watch_window)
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
		style.set_border_width_all(3 if mode=="focus" else 1)
		style.set_corner_radius_all(5)
		b.add_theme_stylebox_override(mode,style)
	b.mouse_entered.connect(func():
		if Controls.device < 0:
			b.grab_focus())
	b.focus_entered.connect(func(): Soundscape.play("select",0.26))
	b.pressed.connect(func(): Soundscape.play("confirm",0.35))
	b.pressed.connect(callback)
	box.add_child(b)

func _mix() -> void:
	mix.visible = not mix.visible
	panel.visible = not mix.visible
	if mix.visible:
		mix.get_child(2).grab_focus()
	else:
		mix_button.grab_focus()
	_refresh()

func _adjust(index: int, direction: int) -> void:
	if index==3:
		_rumble()
		return
	var channel := 3 if index==5 else index
	var level: float = Haptics.intensity if index==4 else Soundscape.volumes[channel]
	var percent := posmod(roundi(level*100)+5*direction,105)
	if index==4:
		Haptics.stop()
		Haptics.intensity = percent/100.0
	else:
		Soundscape.volumes[channel] = percent/100.0
	Soundscape.apply_mix(true)
	_refresh()

func _controls() -> void:
	controls.visible = not controls.visible
	panel.visible = not controls.visible
	if controls.visible:
		controls.get_child(2).grab_focus()
	else:
		settings.grab_focus()
	_refresh()

func _refresh() -> void:
	if Controls.device >= 0:
		disconnected = false
	for i in 6:
		var caption: String = ["Master","Music","Sound effects","Vibration","Vibration intensity","Ambience"][i]
		var amount: float = Haptics.intensity if i in [3,4] else Soundscape.volumes[3 if i==5 else i]
		var detail := "%d%%" % roundi(amount*100)
		if i==3:
			detail = "On" if Controls.vibration else "Off"
		mix.get_child(i+2).text = caption+"    ·    "+detail
	var back := "Back" if controls.visible or mix.visible else ("Main Menu" if ended else ("Resume" if in_game else "Focus Exit"))
	footer.text = "%s     •     %s   Navigate       %s   Select       %s   %s" % [
		"Controller disconnected" if disconnected else Controls.prompt_family(),Controls.label("navigate"),Controls.label("confirm"),Controls.label("cancel"),back]
	bindings.text = "%s   Move     •     %s   Jump     •     %s   Attack\n%s   Pause     •     %s\n%s   Dodge and %s   Interact" % [
		Controls.label("move"),Controls.label("jump"),Controls.label("attack"),Controls.label("pause"),Controls.label("restart") if Controls.device>=0 else "R   Restart",Controls.label("dodge"),Controls.label("interact")]
	bindings.text += "     •     "+Controls.label("stealth")+"   Sneak"
	controls.get_child(2).text = "Gamepad   ·   "+("Swap jump / attack" if Controls.swapped else "Standard")
	controls.get_child(3).text = "Keyboard   ·   "+("W / K" if Controls.alternate_keys else "Space / J")
	controls.get_child(4).text = "Stick dead zone   ·   %d%%" % roundi(Controls.ZONES[Controls.zone]*100)
	controls.get_child(5).text = "Vibration   ·   "+("On" if Controls.vibration else "Off")
	controls.get_child(6).text = "Restore defaults"
	var family:String = Controls.STYLES[Controls.style]
	if Controls.style==0 and Controls.device>=0: family += " ("+Controls.family+"?)"
	controls.get_child(7).text = "Button labels   ·   "+family
	controls.get_child(8).text = "Stealth   ·   "+("Right trigger" if Controls.right_trigger else "Left trigger")
	controls.get_child(9).text = "Back"

func _trigger() -> void:
	Controls.right_trigger = not Controls.right_trigger
	Controls.save()

func _prompts() -> void:
	Controls.style = (Controls.style+1)%Controls.STYLES.size()
	Controls.save()

func _swap() -> void:
	Controls.swapped = not Controls.swapped
	Controls.save()

func _keys() -> void:
	Controls.alternate_keys = not Controls.alternate_keys
	Controls.save()

func _zone() -> void:
	Controls.zone = (Controls.zone+1)%Controls.ZONES.size()
	Controls.save()

func _rumble() -> void:
	Controls.vibration = not Controls.vibration
	Controls.save()

func _defaults() -> void:
	Controls.style = 0
	Controls.zone = 2
	Controls.right_trigger = false
	Controls.swapped = false
	Controls.alternate_keys = false
	Controls.vibration = true
	Controls.save()

func _lost() -> void:
	disconnected = true
	held = 0
	if in_game and not visible:
		_toggle()
	_refresh()

func _step(direction: int) -> void:
	var box := mix if mix.visible else (controls if controls.visible else panel)
	var first := 2 if controls.visible or mix.visible else 3
	var focus := get_viewport().gui_get_focus_owner()
	var index := focus.get_index() if focus and focus.get_parent()==box else first
	var count := (3 if roads else 2) if ended else box.get_child_count()-first
	for i in count:
		index = first+posmod(index-first+direction,count)
		if box.get_child(index).visible:
			box.get_child(index).grab_focus()
			break

func _process(delta: float) -> void:
	if not visible or held == 0:
		return
	repeat_after -= delta
	if repeat_after <= 0:
		_step(held)
		repeat_after = 0.14

func _input(event: InputEvent) -> void:
	if unavailable():
		_interrupt()
		get_viewport().set_input_as_handled()
		return
	Controls.observe(event)
	if in_game and not visible and get_parent().name in ["Chola","Expedition","Mountain","OtherBed"] and not get_parent().talk.pages.is_empty():
		get_viewport().set_input_as_handled()
		if event.is_action_pressed("ui_pause") and not event.is_action_pressed("ui_cancel"):
			_toggle()
		else:
			get_parent().talk.input(event)
		return
	if save_prompt:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_pause"):
			get_viewport().set_input_as_handled()
			_cancel_save()
			return
		if event.is_action_pressed("restart"): return
	if ended and (event.is_action_pressed("ui_pause") or event.is_action_pressed("ui_cancel")):
		_title()
		return
	if event.is_action_pressed("ui_pause") or (visible and event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if mix.visible:
			_mix()
		elif controls.visible:
			_controls()
		elif in_game:
			_toggle()
		else:
			panel.get_child(-1).grab_focus()
		return
	if in_game and event.is_action_pressed("restart"):
		_restart()
		return
	if not visible:
		return
	if mix.visible and (event.is_action("move_left") or event.is_action("move_right")):
		get_viewport().set_input_as_handled()
		var index := get_viewport().gui_get_focus_owner().get_index()-2
		if index>=0 and index<6 and (event.is_action_pressed("move_left") or event.is_action_pressed("move_right")) and not event is InputEventJoypadMotion:
			_adjust(index,1 if event.is_action_pressed("move_right") else -1)
		return
	if event.is_action("menu_down") or event.is_action("menu_up"):
		get_viewport().set_input_as_handled()
		var direction := int(Input.is_action_pressed("menu_down"))-int(Input.is_action_pressed("menu_up"))
		# Keep a held direction latched through minor stick jitter.
		if event is InputEventJoypadMotion and held and direction == 0 and event.axis_value*held > 0.34:
			return
		if direction != held:
			held = direction
			repeat_after = 0.40
			if held:
				_step(held)
	elif event.is_action("ui_accept"):
		get_viewport().set_input_as_handled()
		var button := get_viewport().gui_get_focus_owner() as Button
		if button and event.is_action_pressed("ui_accept"):
			held = 0
			button.pressed.emit()

func _toggle() -> void:
	if visible and unavailable(): return
	if visible: interrupted = false
	held = 0
	if in_game and get_parent().name=="Mountain" and not Campaign.active:
		panel.get_child(5).visible = get_parent().seen.has(12)
		panel.get_child(6).visible = get_parent().seen.has(12)
	visible = not visible
	get_tree().paused = visible or (in_game and get_parent().name in ["Chola","Expedition","Mountain","OtherBed"] and not get_parent().talk.pages.is_empty())
	Haptics.stop()
	Soundscape.play("pause" if visible else "resume")
	if visible:
		panel.get_child(3).grab_focus()
		_refresh()
		if Campaign.failed: footer.text = "Checkpoint write failed. Check storage and save again."

func _confirm_save() -> void:
	held = 0
	save_prompt = true
	for child in panel.get_children():
		if child is Button: child.hide()
	panel.get_child(1).text = "Save progress?"
	_button(panel,"Cancel",_cancel_save)
	_button(panel,"Update current checkpoint",_write_save)
	panel.get_child(-2).grab_focus()

func _cancel_save() -> void:
	held = 0
	save_prompt = false
	for i in 2:
		var b := panel.get_child(-1)
		panel.remove_child(b)
		b.queue_free()
	for child in panel.get_children(): child.show()
	panel.get_child(1).text = "Paused"
	save_button.grab_focus()
	_refresh()

func _write_save() -> void:
	var ok := Campaign.save()
	_cancel_save()
	footer.text = "Checkpoint saved   ·   "+Campaign.describe(Campaign.state) if ok else "Save failed. Your previous checkpoint is safe."

func _combat() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/phase_2_combat_test.tscn")

func _start() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/phase_1_test_level.tscn")

func _restart() -> void:
	get_tree().paused = false
	if get_tree().current_scene.has_method("respawn"):
		hide()
		get_tree().current_scene.respawn()
	else:
		get_tree().reload_current_scene()

func _title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main/title.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("capture"):
		await RenderingServer.frame_post_draw
		var path := "user://%s.png" % get_tree().current_scene.name
		get_viewport().get_texture().get_image().save_png(path)

func _expedition() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/expedition.tscn")

func _chola() -> void:
	if Campaign.active:
		Campaign.advance("sanctum")
		return
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/levels/chola.tscn")

func _living() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/phase_4_living_forest.tscn")

func _forest() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/phase_3_forest_encounter.tscn")

func result(won: bool) -> void:
	ended = true
	held = 0
	get_tree().paused = true
	controls.hide()
	mix.hide()
	panel.show()
	show()
	panel.get_child(0).text = "THE DARK FOREST"
	panel.get_child(1).text = "Victory" if won else "Fallen"
	var resume := panel.get_child(3)
	panel.remove_child(resume)
	resume.queue_free()
	panel.get_child(3).text = "Retry"
	if won:
		roads = true
		_button(panel,"Take the Chola road",_chola)
		panel.move_child(panel.get_child(-1),3)
	settings.hide()
	mix_button.hide()
	if save_button: save_button.hide()
	panel.get_child(4 if roads and not get_tree().has_meta("forest_run") else 3).grab_focus()
	_refresh()

func _mountain() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/mountain.tscn")
