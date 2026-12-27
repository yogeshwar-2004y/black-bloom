extends Node

signal changed
signal lost_pad
const FILE := "user://controls.cfg"
const BASE := {"jump":JOY_BUTTON_A,"attack":JOY_BUTTON_X,"dodge":JOY_BUTTON_B,
	"interact":JOY_BUTTON_Y,"confirm":JOY_BUTTON_A,"cancel":JOY_BUTTON_B,
	"pause":JOY_BUTTON_START,"move_left":JOY_BUTTON_DPAD_LEFT,"move_right":JOY_BUTTON_DPAD_RIGHT,
	"menu_up":JOY_BUTTON_DPAD_UP,"menu_down":JOY_BUTTON_DPAD_DOWN}
const AXES := {"move_left":-1,"move_right":1,"menu_up":-1,"menu_down":1}
const ZONES := [0.15,0.20,0.25,0.30,0.35,0.40]
const STYLES := ["Auto","Xbox","PlayStation","Gamepad"]
var style := 0

func prompt_family() -> String:
	return family if device<0 or style==0 else STYLES[style]

var device := -1
var family := "Keyboard"
var zone := 2
var right_trigger := false
var swapped := false
var alternate_keys := false
var vibration := true
var layout := {}
var settings_path := FILE

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("editor") and OS.get_cmdline_args().has("--script"):
		settings_path = "/tmp/blackbloom-test-controls.cfg"
	else:
		read_settings()
	if OS.get_cmdline_user_args().has("--recover-sanctum"):
		style = 1
		get_tree().set_meta("recover_gate",true)
	apply()
	Input.joy_connection_changed.connect(connection)
	for id in Input.get_connected_joypads():
		print("Detected gamepad ",Input.get_joy_name(id))
		if device < 0:
			connection(id,true)

func read_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) == OK:
		style = clampi(config.get_value("input","prompts",0),0,STYLES.size()-1)
		zone = clampi(config.get_value("input","zone",2),0,ZONES.size()-1)
		right_trigger = config.get_value("input","right_trigger",false)
		swapped = config.get_value("input","swap",false)
		alternate_keys = config.get_value("input","keys",false)
		vibration = config.get_value("input","rumble",true)

func save() -> void:
	var config := ConfigFile.new()
	config.set_value("input","prompts",style)
	config.set_value("input","zone",zone)
	config.set_value("input","right_trigger",right_trigger)
	config.set_value("input","swap",swapped)
	config.set_value("input","keys",alternate_keys)
	config.set_value("input","rumble",vibration)
	if config.save(settings_path) != OK:
		push_warning("Cannot save input settings")
	apply()

func apply() -> void:
	if not InputMap.has_action("stealth"):
		InputMap.add_action("stealth",0.32)
	else:
		InputMap.action_erase_events("stealth")
	var trigger := InputEventJoypadMotion.new()
	trigger.device = -1
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT if right_trigger else JOY_AXIS_TRIGGER_LEFT
	trigger.axis_value = 1
	InputMap.action_add_event("stealth",trigger)
	var ctrl := InputEventKey.new()
	ctrl.keycode = KEY_CTRL
	InputMap.action_add_event("stealth",ctrl)
	layout = BASE.duplicate()
	if swapped:
		layout.jump = JOY_BUTTON_X
		layout.attack = JOY_BUTTON_A
	for action in layout:
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion or (event is InputEventKey and action in ["attack","jump"]):
				InputMap.action_erase_event(action,event)
		var button := InputEventJoypadButton.new()
		button.device = -1
		button.button_index = layout[action]
		InputMap.action_add_event(action,button)
		if action in AXES:
			var motion := InputEventJoypadMotion.new()
			motion.device = -1
			motion.axis = JOY_AXIS_LEFT_Y if action.begins_with("menu") else JOY_AXIS_LEFT_X
			motion.axis_value = AXES[action]
			InputMap.action_add_event(action,motion)
			InputMap.action_set_deadzone(action,maxf(0.5,ZONES[zone]) if action.begins_with("menu") else ZONES[zone])
	for action in ["attack","jump"]:
		var key := InputEventKey.new()
		key.keycode = (KEY_K if alternate_keys else KEY_J) if action=="attack" else (KEY_W if alternate_keys else KEY_SPACE)
		InputMap.action_add_event(action,key)
	# Rebuild UI actions independently of gameplay swaps and engine defaults.
	for pair in [["ui_accept","confirm"],["ui_cancel","cancel"],["ui_pause","pause"],["ui_next_dialogue","confirm"],["ui_previous_dialogue","move_left"]]:
		var action: String = pair[0]
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action)
		for e in InputMap.action_get_events(pair[1]):
			if not e is InputEventJoypadMotion:
				InputMap.action_add_event(action,e)
	var west := InputEventJoypadButton.new()
	west.device = -1
	west.button_index = JOY_BUTTON_X
	InputMap.action_add_event("ui_next_dialogue",west)
	changed.emit()

func dialogue_prompt() -> String:
	match prompt_family():
		"Xbox": return "A / X"
		"PlayStation": return "Cross / Square"
		"Gamepad": return "South / West"
	return "Enter"

func connection(id: int, connected: bool) -> void:
	if connected:
		select_device(id,Input.get_joy_name(id))
	elif device == id:
		select_device(-1,"")
		lost_pad.emit()
		for other in Input.get_connected_joypads():
			if other != id:
				select_device(other,Input.get_joy_name(other))
				break

func select_device(id: int, model: String) -> void:
	var label_text := model.to_lower()
	var kind := "Keyboard" if id<0 else "Gamepad"
	if id>=0:
		var info := Input.get_joy_info(id) if id in Input.get_connected_joypads() else {}
		var vendor := int(info.get("vendor_id",0))
		var xbox := vendor==0x045e or "xbox" in label_text or "xinput" in label_text or "x-box" in label_text
		var ps := vendor==0x054c
		for token in ["dualshock","dual shock","dualsense","dual sense","playstation","ps4","ps5"]:
			if token in label_text: ps = true
		# Contradictory driver reports are ambiguous. Manual choices always win.
		if ps!=xbox: kind = "PlayStation" if ps else "Xbox"
	if kind != family or device != id:
		device = id
		family = kind
		changed.emit()

func observe(event: InputEvent) -> void:
	if (event is InputEventJoypadMotion and absf(event.axis_value)>ZONES[zone] and event.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]) or (event is InputEventJoypadButton and event.pressed):
		if device != event.device:
			select_device(event.device,Input.get_joy_name(event.device))
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		select_device(-1,"")

func label(action: String) -> String:
	if action=="stealth":
		if device<0: return "Ctrl"
		return ("R" if right_trigger else "L")+("2" if prompt_family()=="PlayStation" else "T")
	if device < 0:
		if action == "attack":
			return ("K" if alternate_keys else "J")+" / Click"
		if action == "jump":
			return "W" if alternate_keys else "Space"
		return {"confirm":"Enter","cancel":"Esc","pause":"Esc","dodge":"Shift","interact":"E","move":"A/D or arrows","navigate":"↑ ↓","restart":"R"}[action]
	if action == "move" or action == "navigate":
		return "Left stick / D-pad"
	if action == "pause" or action == "restart":
		var start := "Options" if prompt_family()=="PlayStation" else ("Menu" if prompt_family()=="Xbox" else "Start")
		return start+" → Restart" if action=="restart" else start
	var names := {"Xbox":["A","B","X","Y"],"PlayStation":["Cross","Circle","Square","Triangle"],"Gamepad":["South","East","West","North"]}
	return names[prompt_family()][layout[action]]
