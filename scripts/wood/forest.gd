extends Node2D
const PathData = preload("res://scripts/wood/path.gd")
const Ledge = preload("res://scripts/wood/ledge.gd")
const Bridge = preload("res://scripts/wood/bridge.gd")
const Raft = preload("res://scripts/wood/raft.gd")
const Zones = preload("res://scripts/wood/zones.gd")
const Skills = preload("res://scripts/wood/traversal.gd")
const Wildlife = preload("res://scripts/wood/wildlife.gd")
const Garden = preload("res://scripts/wood/garden.gd")
const Enemy = preload("res://scenes/enemies/bloom_touched_stalker.tscn")
@export var refill_at_lamp := true
@onready var hero := $Arulvendan
@onready var camera := $Camera
var skills: Node
var ledges := []
var animals := []
var foe: CharacterBody2D
var collected := {}
var lamp := -1
var area := -1
var elapsed := 0.0
var notice := ""
var duration := 0.0
var hint := ""
var departing := false
var died := 0.0
var wildlife_calls := 0
var voices: Array[AudioStreamPlayer2D] = []
var clips := {}
var next_call := 0.0
var beds := []
var reward := 0
var unlocked := -1.0
var glow := Color.WHITE
var gain := 0.8
var raft: AnimatableBody2D
var zones: Node
var gate: AnimatableBody2D

func _ready() -> void:
	skills = Skills.new()
	hero.traversal = skills
	hero.add_child(skills)
	for row in PathData.RUNS:
		var piece: AnimatableBody2D = Bridge.new() if row[3].ends_with("bridge") or row[3]=="dock" else Ledge.new()
		piece.setup(row[0],row[1],row[2],row[3])
		add_child(piece)
		ledges.append(piece)
	raft = Raft.new()
	add_child(raft)
	zones = Zones.new()
	add_child(zones)
	gate = Ledge.new()
	gate.setup(5420,-600,30,"limit")
	add_child(gate)
	add_child(Garden.new())
	for key in ["bird","langur","snort","distant","twig","bark_call","flap","creak","hoof","brush"]:
		clips[key] = Soundscape._asset(key,false)
	for i in 5:
		var v := AudioStreamPlayer2D.new()
		v.bus = "Ambience"
		v.max_distance = 690
		v.attenuation = 1.45
		add_child(v)
		voices.append(v)
	var listener := AudioListener2D.new()
	hero.add_child(listener)
	listener.make_current()
	for row in [["falls",1900,488,1450],["canopy",7540,0,2600]]:
		var water := AudioStreamPlayer2D.new()
		water.bus = "Ambience"
		water.position = Vector2(row[1],row[2])
		water.max_distance = row[3]
		water.stream = Soundscape._asset(row[0],true)
		water.volume_db = -6
		add_child(water)
		water.play()
		beds.append(water)
	for row in [["deer",416,540,716],["bird",810,322,1090],["bird",870,300,1150],["peacock",2760,526,3190],["monkey",3430,274,3770],["deer",4430,526,4880],["monkey",5540,144,5880],["bird",7090,115,7370],["peacock",8120,-180,8400],["monkey",9750,-760,10010]]:
		var creature := Wildlife.new()
		creature.setup(row)
		add_child(creature)
		animals.append(creature)
	if Campaign.active:
		lamp = Campaign.state.lamp
		for id in Campaign.state.picked:
			collected[id] = true
			if id<3: skills.wind += 1
			elif id<6: skills.root += 1
			else: reward += 1
		hero.health.max_health += reward*5
		hero.health.health = hero.health.max_health
		if lamp>=0:
			hero.position = PathData.LAMPS[lamp]-Vector2(0,3)
			camera.position = hero.position-Vector2(0,142)
			camera.reset_smoothing()
	elif get_tree().has_meta("recover_gate"):
		get_tree().remove_meta("recover_gate")
		lamp = PathData.LAMPS.size()-1
		skills.wind = 3
		skills.root = 3
		reward = PathData.SEEDS.size()
		for i in PathData.FRUITS.size()+reward:
			collected[i] = true
		hero.health.max_health += reward*5
		hero.health.health = hero.health.max_health
		hero.position = PathData.EXIT-Vector2(60,3)
		camera.position = hero.position-Vector2(0,140)
		camera.reset_smoothing()
	_spawn()

func _spawn() -> void:
	hero.health.damage_received.connect(func(_n,_d,_p,_i): notify("The thorns bite",0.65))
	if is_instance_valid(foe):
		remove_child(foe)
		foe.queue_free()
	foe = Enemy.instantiate()
	foe.position = Vector2(4990,526)
	foe.patrol_offset = 4140
	foe.z_index = 4
	add_child(foe)
	if lamp>=3:
		foe.hp.health = 0
		foe.state = foe.DEATH
		foe.age = 3
		foe.hp.monitorable = false
	foe.impact.connect(func(_p,_h): $Garden.hit = 0.22)

func notify(line: String, seconds:=2.4) -> void:
	notice = line
	duration = seconds

func call_at(key: String, point: Vector2, volume:=0.75) -> void:
	if elapsed<next_call or hero.position.distance_to(point)>665:
		return
	for source in voices:
		if not source.playing:
			source.stream = clips[key]
			source.position = point
			source.pitch_scale = randf_range(0.91,1.09)
			source.volume_linear = volume
			source.play()
			next_call = elapsed+0.33
			wildlife_calls += 1
			break

func collect(id: int) -> void:
	if collected.has(id):
		return
	collected[id] = true
	if Campaign.active:
		Campaign.state.picked = collected.keys()
		Campaign.save()
	if id>=6:
		reward += 1
		hero.health.max_health += 5
		hero.health.health = mini(hero.health.max_health,hero.health.health+15)
		Soundscape.play("gift")
		notify("Lotus seed    ·    +5 maximum health")
		return
	var wind := id<3
	if wind:
		skills.wind += 1
	else:
		skills.root += 1
	var count: int = skills.wind if wind else skills.root
	Soundscape.play("windfruit" if wind else "rootfruit")
	Haptics.pulse("unlock" if count==3 else "fruit")
	if count==3:
		unlocked = elapsed
		glow = Color("8bfaff") if wind else Color("ffd082")
		notify("Wind awakened    ·    Double jump" if wind else "Roots awakened    ·    Grip and wall jump",3.0)
	else:
		notify(("Windfruit" if wind else "Rootfruit")+"    %d / 3" % count,1.35)

func respawn() -> void:
	Haptics.stop()
	var old := hero
	remove_child(old)
	old.queue_free()
	hero = preload("res://scenes/player/arulvendan.tscn").instantiate()
	hero.name = "Arulvendan"
	hero.process_physics_priority = -1
	hero.z_index = 6
	hero.position = (PathData.LAMPS[lamp] if lamp>=0 else Vector2(192,540))-Vector2(0,3)
	add_child(hero)
	var fresh := Skills.new()
	fresh.wind = skills.wind
	fresh.root = skills.root
	skills = fresh
	hero.traversal = skills
	hero.add_child(skills)
	hero.health.max_health += reward*5
	hero.health.health = hero.health.max_health
	var listener := AudioListener2D.new()
	hero.add_child(listener)
	listener.make_current()
	raft.reset()
	for block in ledges:
		if block.has_method("reset"):
			block.reset()
	_spawn()
	died = 0
	camera.position = hero.position-Vector2(0,142)
	camera.reset_smoothing()
	notify("Returned to the lamp" if lamp>=0 else "Chera Outskirts",1.4)

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or hero.health.dead:
		return
	if raft.activate():
		return
	if hero.position.distance_to(PathData.EXIT)<130 and not departing:
		if Campaign.active:
			if skills.wind!=3 or skills.root!=3 or foe.hp.health>0:
				notify("Awaken wind and roots and break the thorn seal first.")
				return
			departing = Campaign.advance("forest")
			if not departing: notify("Could not save. Try the gate again.")
			return
		departing = true
		get_tree().set_meta("forest_run",Vector3i(skills.wind,skills.root,reward))
		Haptics.stop()
		var arena := preload("res://scenes/levels/phase_3_boss_arena.tscn")
		if get_tree().change_scene_to_packed(arena)!=OK:
			departing = false
			get_tree().remove_meta("forest_run")
			notify("The gate is closed. Try again.")
	elif skills.root==3 and absf(hero.position.x-7840)<95 and hero.position.y<165 and hero.position.y> -100:
		hero.position.x = 7840
		hero.combat.cancel()
		hero.position.y -= 5
		hero.velocity.y = -144
		hero.dodge.remaining = 0
		skills.vine = true
		Soundscape.play("creak")

func _physics_process(delta: float) -> void:
	elapsed += delta
	duration -= delta
	var p: Vector2 = hero.position
	camera.position = Vector2(p.x+zones.reveal.x,p.y-140+zones.reveal.y)
	var floor_limit := (730 if p.x>1220 and p.x<2810 else 642) if p.x<7460 else (325 if p.x<7960 else (-32 if p.x<8500 else -246))
	if hero.health.dead:
		died += delta
		if died>0.9:
			respawn()
		return
	if p.y>floor_limit:
		respawn()
		return
	if hero.is_on_floor():
		for i in hero.get_slide_collision_count():
			var contact: KinematicCollision2D = hero.get_slide_collision(i)
			var block = contact.get_collider()
			if (block is Ledge or block is Bridge) and contact.get_normal().y< -0.8:
				block.step_on()
				if block is Ledge and block.kind=="cap":
					hero.velocity.y = -920
					hero.position.y -= 3
					skills.animate("spring",0.32)
					Soundscape.play("gift",0.5)
	var region := PathData.STARTS.bsearch(int(p.x),false)-1
	if region!=area:
		area = region
		gain = Zones.PROFILES[area].gain
		zones.enter(area)
	var music: AudioStreamPlayer = Soundscape.tracks.forest
	if Soundscape.current=="forest" and not Soundscape.transition.is_running():
		music.volume_linear = move_toward(music.volume_linear,zones.gain,delta*0.18)
		Soundscape.ambient.volume_linear = move_toward(Soundscape.ambient.volume_linear,1.38-gain,delta*0.18)
	var separation := absf(p.x-foe.position.x)
	if foe.hp.health>0 and separation<400 and Soundscape.current=="forest":
		Soundscape.location("combat")
	elif (foe.hp.health<=0 or separation>600) and Soundscape.current=="combat":
		Soundscape.location("forest",4.0)
	foe.set_physics_process(absf(p.x-foe.position.x)<940)
	gate.shape.disabled = foe.hp.health<=0
	var all := PathData.FRUITS+PathData.SEEDS
	for i in all.size():
		if not collected.has(i) and (p-Vector2(0,44)).distance_to(all[i])<52:
			collect(i)
	for i in PathData.LAMPS.size():
		var site: Vector2 = PathData.LAMPS[i]
		if i>lamp and absf(site.x-p.x)<88 and absf(site.y-p.y)<170 and (i<3 or skills.wind==3) and (i<6 or skills.root==3):
			lamp = i
			if Campaign.active:
				Campaign.state.lamp = lamp
				Campaign.save()
			if refill_at_lamp:
				hero.health.health = hero.health.max_health
			Soundscape.play("lamp",0.62)
			if duration<=0:
				notify("Lamp kindled    ·    Restored" if refill_at_lamp else "Lamp kindled",1.45)
	guide(p)

func guide(p: Vector2) -> void:
	var jump := Controls.label("jump")
	if raft.boarded():
		hint = "The river carries you" if raft.moving else Controls.label("interact")+"    Ride the raft across the river"
		return
	var use := Controls.label("interact")
	hint = ""
	if p.x<710:
		hint = "The village water is sick. Seek the mountain flower beyond the forest."
	elif p.x<1440:
		hint = jump+"    Leap across the broken bridge"
	elif p.x>2630 and p.x<4250 and skills.wind<3:
		hint = "Three blue fruits awaken the wind. Look above the shrine."
	elif p.x>=4450 and p.x<5510 and foe.hp.health>0:
		hint = Controls.label("attack")+"   Break the thorn seal       "+Controls.label("dodge")+"   Dodge"
	elif p.x>5100 and p.x<5510:
		hint = jump+"   Jump again near the crest" if skills.wind==3 else "Return to the shrine for three Windfruits"
	elif p.x>5900 and p.x<7100:
		hint = "Gather the amber fruit. Red stone crumbles."
	elif p.x>=7100 and p.x<7450:
		hint = "Land on the red cap to spring upward" if skills.root==3 else "Find three Rootfruits before ascending"
	elif p.x>=7450 and p.x<7960 and skills.root<3:
		hint = "Return left for the amber fruit"
	elif p.x>=7450 and p.x<7960:
		hint = "Hold right at the top to leap" if skills.vine else use+"    Catch the hanging vine"
	elif p.x>=7960 and p.x<8500:
		hint = "Double jump into the gold roots, then "+jump+" to kick left" if skills.root==3 else "Return for three Rootfruits"
	elif p.x>10000:
		hint = use+"    Enter the Lotus Sanctum"
