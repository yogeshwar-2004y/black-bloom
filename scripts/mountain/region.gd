extends Node2D
const ZONES = [[0,"Mountain Gate"],[875,"Forgotten Pass"],[2050,"Abandoned Village"],[3140,"Waterfall Ravine"],[4320,"Ancient Temple"],[5740,"Sacred Forest"],[6850,"Ruined Fortress"],[8050,"Cursed Mountain"],[9300,"Mountain Sanctum"]]
var gallery := preload("res://scripts/mountain/gallery.gd").new()
var memory := preload("res://scripts/mountain/memory.gd").new()
var foes := []
var guardian
var sluice := preload("res://scripts/mountain/sluice.gd").new()
const Archive = preload("res://scripts/mountain/archive.gd")
var save_error := false
var base_hp := 100
var saved := {}
var restarting := false
var terrain := preload("res://scripts/mountain/terrain.gd").new()
var talk := preload("res://scripts/chola/dialogue.gd").new()
var queen := preload("res://scripts/journey/queen.gd").new()
@onready var hero := $Arulvendan
var zone := -1
var elapsed := 0.0
var reveal_time := 0.0
var hint := ""
var seen := {}
var seal: StaticBody2D
var moonlight := ShaderMaterial.new()
var rim_active := false

func _ready() -> void:
	moonlight.shader = preload("res://assets/mountain/edge.gdshader")
	# Use the same shader at scene entry and in the arena. The first draw
	# prepares the pipeline while the inactive branch preserves normal artwork.
	hero.get_node("Figure").material = moonlight
	add_child(terrain)
	seal = terrain.body(740,-500,30,1060)
	var skills := preload("res://scripts/wood/traversal.gd").new()
	skills.wind = 3
	skills.root = 3
	hero.traversal = skills
	hero.add_child(skills)
	var bonus: Vector3i = get_tree().get_meta("forest_run",Vector3i.ZERO)
	base_hp += 5*bonus.z
	if get_tree().has_meta("retry6"):
		saved = get_tree().get_meta("retry6")
		get_tree().remove_meta("retry6")
	elif Campaign.active:
		if Campaign.state.archive: saved = Archive.decode(Campaign.state.archive)
	else:
		saved = Archive.load_run()
	if saved:
		seen = saved.seen.duplicate()
		hero.position = saved.point
		base_hp = saved.base
		skills.wind = saved.wind
		skills.root = saved.root
		seal.queue_free()
		$Camera.position = hero.position-Vector2(0,171)
		$Camera.reset_smoothing()
	hero.health.max_health = base_hp+(10 if seen.has(3) else 0)
	hero.health.health = saved.get("hp",hero.health.max_health)
	queen.position = hero.position-Vector2(112,0)
	queen.z_index = 4
	add_child(queen)
	terrain.landscape(self)
	add_child(sluice)
	for row in [[0,1940,410],[0,6450,410],[1,7580,338],[2,10160,122]]:
		if seen.has(row[1]) and row[0]!=2: continue
		var foe := preload("res://scenes/enemies/mountain_warden.tscn").instantiate()
		foe.spawn(row[0],row[1],row[2])
		add_child(foe)
		foes.append(foe)
		if foe.boss:
			guardian = foe
			if seen.has(10160):
				foe.hp.health = 0
				foe.state = foe.DEATH
				foe.age = 2
				foe.visible = false
	add_child(memory)
	add_child(gallery)
	talk.finished.connect(finish)
	prepare_audio()

func companion_target(target: float) -> float:
	if guardian and guardian.state not in [guardian.IDLE,guardian.DEATH]: return 9340
	if zone==4 and not seen.has(9) and sluice.step>0: return 4520
	if hero.position.x>2440 and hero.position.x<2810 and hero.position.y<275: return 2510 if hero.position.x>2605 else 2620
	if hero.position.x>3540 and hero.position.x<3830 and not hero.is_on_floor(): return 3505
	if danger_near(): return hero.position.x+queen.side*165
	return target

func danger_near() -> bool:
	for foe in foes:
		if foe.hp.health>0 and absf(foe.position.x-hero.position.x)<380: return true
	return false

func _physics_process(dt: float) -> void:
	elapsed += dt
	var fighting: bool = is_instance_valid(guardian) and guardian.state not in [guardian.IDLE, guardian.DEATH]
	if fighting != rim_active:
		rim_active = fighting
		moonlight.set_shader_parameter("fight_light",rim_active)
	reveal_time = maxf(0,reveal_time-dt)
	var x: float = hero.position.x
	if restarting: return
	if hero.health.dead or hero.position.y>680 or queen.position.y>690:
		restarting = true
		if saved: get_tree().set_meta("retry6",saved)
		get_tree().call_deferred("reload_current_scene")
		return
	for i in hero.get_slide_collision_count():
		var deck = hero.get_slide_collision(i).get_collider()
		if deck.has_method("step_on"): deck.step_on()
	var next := 0
	for i in ZONES.size():
		if x>=ZONES[i][0]: next = i
	if hero.is_on_floor() and next>=2 and not seen.has(10160):
		var anchor:int = ZONES[next][0]+30
		if x>=anchor: checkpoint(anchor,Archive.ANCHORS[anchor][0])
	if next!=zone:
		zone = next
		Soundscape.location("refuge" if seen.has(12) else SCORE[zone],2.4)
		ambient(AIR[zone])
		reveal_time = 2.4
	$Camera.position = hero.position+Vector2(92+114*sin(PI*reveal_time/2.4),-171)
	var use := Controls.label("interact")+"   "
	hint = ""
	if not seen.has(0): hint = use+"Read the buried seal"
	elif x<1460: hint = Controls.label("jump")+"   Ascend the pass"
	elif absf(x-2450)<113 and hero.position.y>345: hint = use+"Climb the hanging roots"
	elif hero.position.y<275 and zone==2 and not seen.has(3): hint = use+"Search the potter’s loft"
	elif zone==3: hint = Controls.label("jump")+"   Leap the broken boards and ride the stone"
	elif zone==4 and not seen.has(9):
		hint = ("Try again    ·    " if sluice.warning>0 else "")+"River   ›   Star   ›   Flower      %d / 3" % sluice.step
		if sluice.focus()>=0: hint += "      "+use+"Turn "+sluice.MARKS[sluice.focus()]
	var site := memory.focus()
	if site>=0 and not seen.has(site): hint = use+memory.PROMPTS[site]
	if gallery.above(): hint = gallery.hint()
	if seen.has(12): hint = "Dawn    ·    A second bed beneath the palace     "+Controls.label("pause")+"   Menu"
	if hero.traversal.vine and hero.position.y<196: hero.traversal.vine = false

	if Campaign.active and seen.has(12):
		hint = use+"Examine the stone palm" if x>=9800 else "Return to the open heart"
		if Campaign.failed: hint = "Save failed. Check storage and try the palm again."

const PALM = [
	["Chola Queen","Wait. Look at the stone hand beneath the petals."],
	["Arulvendan","One seed fell into it. The coat is whole. See the little white root pushing through?"],
	["Chola Queen","It’s alive. Leave the flower where the springs can reach it. Is your cup dry?"],
	["Arulvendan","Yes. I’ll carry the seed in it. My sister used to cup her hands like this to catch the first rain."],
	["Chola Queen","That curve in the stone… I know it from the lotus arch. Come. We’ll go back by the coast."]
]

func checkpoint(x:int,y:int) -> void:
	if saved and saved.point.x>=x: return
	hero.health.health = hero.health.max_health
	write_point(Vector2(x,y))

func write_point(point:Vector2) -> void:
	if hero.health.dead: return
	saved = {"point":point,"seen":seen.duplicate(),"hp":hero.health.health,"base":base_hp,"wind":hero.traversal.wind,"root":hero.traversal.root}
	if Campaign.active:
		Campaign.state.archive = Archive.encode(saved,Campaign.state.generation+1)
		save_error = not Campaign.save()
	else:
		save_error = not Archive.store_run(saved)
	if save_error: push_warning("Mountain checkpoint could not be written")

func respawn() -> void:
	if saved: get_tree().set_meta("retry6",saved)
	get_tree().call_deferred("reload_current_scene")

func replay_chapter() -> void:
	# Keep the last chapter on disk until the new seal is opened.
	get_tree().set_meta("retry6",{})
	get_tree().paused = false
	get_tree().call_deferred("reload_current_scene")

func replay_guardian() -> void:
	seen.erase(10160)
	seen.erase(12)
	hero.health.health = hero.health.max_health
	write_point(Vector2(9330,122))
	get_tree().paused = false
	respawn()

func call_at(key:String,pos:Vector2,volume:float) -> void:
	if hero.position.distance_to(pos)>600: return
	if not Soundscape.sounds.has(key): Soundscape.sounds[key] = Soundscape._asset(key,false)
	Soundscape.play(key,volume*0.52)

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or not hero.is_on_floor() or hero.combat.stage or hero.dodge.remaining>0: return
	var site := memory.focus()
	if Campaign.active and seen.has(12) and hero.position.x>=9800:
		talk.begin(PALM,13)
		get_tree().set_deferred("paused",true)
	elif gallery.above():
		gallery.touch()
	elif site>=0 and not seen.has(site):
		memory.read(site)
	elif zone==4 and not seen.has(9):
		sluice.turn(sluice.focus())
	elif zone==2 and hero.position.y<275 and not seen.has(3):
		talk.begin([["Potter’s tally","One blue shard for each child escorted below the mountain. The last line is still wet."],["Chola Queen","Keep the kiln glass close. It holds the warmth.   +10 vitality"]],3)
		get_tree().set_deferred("paused",true)
	elif absf(hero.position.x-2450)<113 and hero.position.y>345:
		hero.traversal.vine = true
		hero.position.y -= 2
		hero.velocity.y = -260
	elif not seen.has(0):
		hero.set_meta("reading",true)
		hero.get_node("Figure")._process(0)
		talk.begin([["Chola Queen","Two fins around a falling star. The lost Pandya court carved this mark. Our chronicles end at this very gate."],["Arulvendan","The same star fell above our well. Somewhere up there grows the flower that can save my village."],["Chola Queen","Then we cross together. Put your hand beside mine."]],0)
		get_tree().set_deferred("paused",true)

func finish(id: int) -> void:
	hero.remove_meta("reading")
	get_tree().set_deferred("paused",false)
	if id<0: return
	if id==13:
		Campaign.take_return_road()
		return
	seen[id] = true
	if id==12:
		reveal_time = 2.4
		queen.ward = 2.5
		Soundscape.location("refuge",3)
	if id==3:
		hero.health.max_health += 10
		hero.health.health = hero.health.max_health
	if id==0:
		seal.queue_free()
		Haptics.pulse("gate")
		Soundscape.play("release",0.46)
	write_point(saved.get("point",Vector2(360,550)))

var beds := {}
var fade: Tween
const SCORE = ["heights","heights","refuge","crossing","secret","wild","fort","ascent","summit"]
const AIR = ["breeze","canopy","breeze","falls","grotto","grove","breeze","breeze","grotto"]
var filters := {}
func prepare_audio() -> void:
	for bus in ["Music","Ambience"]:
		var eq := AudioEffectEQ6.new()
		eq.set_band_gain_db(0,-4)
		eq.set_band_gain_db(3,-1.5)
		eq.set_band_gain_db(4,-3 if bus=="Music" else -4)
		eq.set_band_gain_db(5,-5)
		filters[bus] = eq
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus),eq)
	Soundscape.prepare_mountain()
	for key in ["breeze","grotto","canopy","grove","falls"]:
		var p := AudioStreamPlayer.new()
		p.bus = "Ambience"
		p.stream = load("res://assets/audio/mountain/"+key+".ogg") if key in ["breeze","grotto"] else Soundscape._asset(key,true)
		p.stream.loop = true
		p.volume_linear = 0
		add_child(p)
		p.add_to_group("zone_audio")
		beds[key] = p

func ambient(key: String) -> void:
	if fade: fade.kill()
	fade = create_tween().set_parallel()
	for k in beds:
		if k==key and not beds[k].playing: beds[k].play()
		fade.tween_property(beds[k],"volume_linear",(0.36 if k in ["grotto","falls"] else 0.43) if k==key else 0.0,2.4)
	fade.finished.connect(func():
		for k in beds:
			if k!=key: beds[k].stop())

func _exit_tree() -> void:
	for bus in filters:
		var i := AudioServer.get_bus_index(bus)
		for slot in AudioServer.get_bus_effect_count(i):
			if AudioServer.get_bus_effect(i,slot)==filters[bus]:
				AudioServer.remove_bus_effect(i,slot)
				break
