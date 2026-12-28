extends "res://scripts/ui/menu.gd"

const OPENING = [
	["Chera  ·  The village well","Yesterday my sister outran me between the tamarind trees. Today she cannot cross the yard."],
	["Arulvendan","The shadow in our well was still there at noon. Black threads clung to the cup. Now the sickness is in every street."],
	["Arulvendan","Our priest knows of a flower that once brought relief. His palm leaf shows the path through the forest. I will find it."]
]
const ROAD = [
	["Lotus Sanctum","Where the Guardian stood, water courses through an old stone channel. The same black threads drift east."],
	["Arulvendan","That channel runs toward Chola. If they draw from it, their wells are in danger too. I must warn them."]
]
var page := ""
var beat := 0
var options:Array[Button] = []
var heading := Label.new()
var detail := Label.new()
var previous := "home"
var slot_mode := "manage"

func _ready() -> void:
	for unused in [controls,mix,bindings]:
		add_child(unused)
		unused.hide()
	if name=="Title":
		Campaign.leave()
		Soundscape.location("title")
	else:
		Soundscape.location("forest")
	var wash := TextureRect.new()
	var gradient := GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color("041321fa"),Color("071e2dec"),Color("08192d00")])
	gradient.gradient.offsets = PackedFloat32Array([0,0.37,0.87])
	gradient.fill_to = Vector2(1,0)
	wash.texture = gradient
	wash.size = Vector2(1280,720)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wash)
	add_child(panel)
	panel.position = Vector2(76,44)
	panel.size = Vector2(615,602)
	panel.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_theme_constant_override("separation",14)
	_label(panel,"B   L   A   C   K      B   L   O   O   M",16,gold)
	panel.get_child(0).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var typeface := SystemFont.new()
	typeface.font_names = PackedStringArray(["Baskerville","Georgia","DejaVu Serif"])
	heading.add_theme_font_override("font",typeface)
	heading.add_theme_color_override("font_color",ivory)
	panel.add_child(heading)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size = Vector2(540,48)
	detail.add_theme_font_size_override("font_size",21)
	detail.add_theme_color_override("font_color",Color("d3dfda"))
	panel.add_child(detail)
	footer.position = Vector2(76,654)
	footer.add_theme_font_size_override("font_size",17)
	footer.add_theme_color_override("font_color",ivory)
	add_child(footer)
	Controls.changed.connect(_refresh)
	Controls.lost_pad.connect(_lost)
	if name=="Title": home()
	else: story()
	panel.modulate.a = 0
	create_tween().tween_property(panel,"modulate:a",1.0,0.35)

func screen(id:String,caption:String,line:String) -> void:
	page = id
	held = 0
	for b in options:
		panel.remove_child(b)
		b.queue_free()
	options.clear()
	heading.text = caption
	heading.add_theme_font_size_override("font_size",74 if id=="home" else 40)
	panel.get_child(0).text = "T H E    L A S T    B L O O M" if id=="home" else "B L A C K    B L O O M"
	detail.text = line
	_refresh()

func option(caption:String,action:Callable) -> void:
	_button(panel,caption,action)
	var b := panel.get_child(-1) as Button
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(560 if page=="slots" else 330,55)
	b.add_theme_font_size_override("font_size",18 if page=="slots" else 20)
	options.append(b)
	if options.size()==1: b.grab_focus()

func home() -> void:
	screen("home","Black Bloom","")
	option("PLAY GAME",play)
	option("SAVE THE GAME",slots.bind("manage"))

func play() -> void:
	var found := Campaign.available()
	if found.is_empty():
		for slot in Campaign.SLOTS:
			if not Campaign.occupied(slot):
				start(slot,false)
				return
		slots("new")
		return
	screen("play","Continue the journey","Resume a saved journey or start again at the village well.")
	if found.size()==1: option("Resume",load_game.bind(found[0]))
	else: option("Resume",slots.bind("load"))
	option("New Game",slots.bind("new"))
	option("Back",home)

func slots(mode:String) -> void:
	slot_mode = mode
	previous = "home" if mode=="manage" or Campaign.available().is_empty() else "play"
	screen("slots","New journey" if mode=="new" else "Saved journeys",
		"Choose a slot. Replacing a journey requires confirmation." if mode=="new" else "Choose a journey to resume. Save at checkpoints from Pause.")
	for slot in Campaign.SLOTS+[Campaign.LEGACY]:
		var d := Campaign.load_slot(slot)
		if slot==Campaign.LEGACY and (not d or mode=="new"): continue
		var title := "Legacy" if slot==Campaign.LEGACY else "Slot %d" % slot
		var caption := Campaign.describe(d) if d else ("Unreadable" if Campaign.occupied(slot) else "Empty")
		option(title+"    ·    "+caption,select_slot.bind(slot))
	option("Back",back)

func select_slot(slot:int) -> void:
	if slot_mode=="new":
		if Campaign.occupied(slot): confirm_replace(slot)
		else: start(slot,false)
	elif Campaign.load_slot(slot):
		load_game(slot)
	elif Campaign.occupied(slot):
		detail.text = "This slot could not be read. It has been left untouched."
	else:
		screen("empty","Slot %d" % slot,"Begin a new journey at the well in Chera?")
		option("Back",back)
		option("New Game",start.bind(slot,false))

func confirm_replace(slot:int) -> void:
	screen("replace","Replace slot %d?" % slot,"A new journey will replace the existing progress in this slot.")
	option("Cancel",back)
	option("Replace and start",start.bind(slot,true))

func start(slot:int,confirmed:bool) -> void:
	if not Campaign.begin(slot,confirmed): detail.text = "Could not start this journey. Check storage and try again."

func load_game(slot:int) -> void:
	if not Campaign.resume(slot): detail.text = "This checkpoint could not be loaded."

func story() -> void:
	var well:bool = Campaign.state.place=="well"
	var lines:Array = OPENING if well else ROAD
	screen("story",lines[beat][0],lines[beat][1])
	option(("Leave for the forest" if well else "Take the Chola road") if beat==lines.size()-1 else "Continue",next_beat)
	if beat>0: option("Previous",back)
	else: option("Main Menu",_title)

func next_beat() -> void:
	var place:String = Campaign.state.place
	if beat+1<(OPENING if place=="well" else ROAD).size():
		beat += 1
		story()
	elif not Campaign.advance(place):
		detail.text = "Could not save the next checkpoint. Please try again."

func back() -> void:
	match page:
		"story":
			if beat==0: _title()
			else:
				beat -= 1
				story()
		"slots":
			if previous=="home":
				home()
				options[1].grab_focus()
			else: play()
		"replace","empty": slots(slot_mode)
		"play": home()
		"home": options[0].grab_focus()

func _refresh() -> void:
	if Controls.device>=0: disconnected = false
	footer.text = "%s    ·    %s  Navigate     %s  Select" % ["Controller disconnected" if disconnected else Controls.prompt_family(),Controls.label("navigate"),Controls.label("confirm")]
	if page!="home": footer.text += "     "+Controls.label("cancel")+"  Back"

func _lost() -> void:
	disconnected = true
	held = 0
	_refresh()

func _step(direction:int) -> void:
	if options.is_empty(): return
	var index := options.find(get_viewport().gui_get_focus_owner())
	options[posmod(index+direction,options.size())].grab_focus()

func _input(event:InputEvent) -> void:
	Controls.observe(event)
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_pause"):
		get_viewport().set_input_as_handled()
		back()
		return
	if event.is_action("menu_up") or event.is_action("menu_down") or event.is_action("ui_accept"):
		super._input(event)
