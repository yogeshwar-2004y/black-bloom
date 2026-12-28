extends Node2D
const Vessel = preload("res://scripts/journey/vessel.gd")
const Queen = preload("res://scripts/journey/queen.gd")
const ART = preload("res://assets/journey/relics.png")
const AREAS := [
	[0,"The royal departure","departure","canopy",0],
	[770,"Royal road","highway","canopy",0],
	[2460,"The broken trail","wild","grove",1],
	[3820,"River of reeds","crossing","falls",2],
	[6280,"The pearl coast","strand","surf",3],
	[7720,"Beyond the shoals","sail","surf",4],
	[10640,"The unknown shore","refuge","surf",3],
	[11900,"Ascent of the keepers","ascent","canopy",5],
	[14000,"Gate of the next land","summit","grove",5]]
@onready var hero := $Arulvendan
var queen := Queen.new()
var beast := preload("res://scripts/journey/beast.gd").new()
var story := preload("res://scripts/journey/story.gd").new()
var talk := preload("res://scripts/chola/dialogue.gd").new()
var raft := Vessel.new()
var ship := Vessel.new()
var zone := -1
var elapsed := 0.0
var reveal_time := 0.0
var beds := {}
var fade: Tween
var hint := ""
var action := ""
var foe
var resetting := false
var barriers := {}
var saved := {}
var sky_index := 0

static func region(id: int) -> Rect2:
	var r: Rect2 = [Rect2(0,10,290,311),Rect2(295,12,305,304),Rect2(0,342,288,200),Rect2(293,399,307,160)][id]
	var k: Vector2 = ART.get_size()/Vector2(600,600)
	return Rect2(r.position*k,r.size*k)

func _ready() -> void:
	Soundscape.prepare_journey()
	var run: Vector3i = get_tree().get_meta("forest_run",Vector3i(3,3,0))
	var skills := preload("res://scripts/wood/traversal.gd").new()
	skills.wind = 3
	skills.root = 3
	hero.traversal = skills
	hero.add_child(skills)
	hero.health.max_health += run.z*5
	hero.health.health = hero.health.max_health
	queen.position = Vector2(234,550)
	queen.z_index = 4
	add_child(queen)
	for deck in [raft,ship]:
		if deck==raft: deck.setup(4500,5850,false)
		else: deck.setup(7600,10300,true)
		add_child(deck)
	add_child(beast)
	for r in [[0,550,1700],[2020,550,720],[2740,482,360],[3100,550,520],[3620,550,390],[4290,550,210],[6200,550,1400],[10650,550,870],[11520,477,215],[11735,550,635],[12370,482,490],[12860,413,510],[13370,344,365],[13965,344,1535]]:
		land(r[0],r[1],r[2])
	for row in [[1700,550,320,"stone_bridge"],[4010,550,280,"root_bridge"],[13735,344,230,"rope_bridge"]]:
		var b := preload("res://scripts/wood/bridge.gd").new()
		b.setup(row[0],row[1],row[2],row[3])
		add_child(b)
	for r in [[2560,392,150],[2860,318,184],[3190,421,176],[3840,461,105],[3990,415,104],[4160,467,82],[12050,455,175]]:
		land(r[0],r[1],r[2],true)
	block(0,-550,24,1200)
	block(14950,-700,30,1100)
	for r in [["departure",625],["wood",3600],["shore",11430]]:
		barriers[r[0]] = block(r[1],-550,15,1100)
	for row in [["peacock",1100,550,1450],["monkey",2840,482,3040],["deer",3240,550,3520],["bird",6640,550,7200],["bird",10820,550,11290]]:
		var animal := preload("res://scripts/wood/wildlife.gd").new()
		animal.setup(row)
		add_child(animal)
	foe = preload("res://scenes/enemies/bloom_touched_stalker.tscn").instantiate()
	foe.position = Vector2(12100,550)
	foe.patrol_offset = 11270
	foe.z_index = 3
	add_child(foe)
	for key in ["canopy","grove","falls","surf","squall"]:
		var p := AudioStreamPlayer.new()
		p.bus = "Ambience"
		p.stream = load("res://assets/audio/journey/"+key+".ogg") if key in ["surf","squall"] else Soundscape._asset(key,true)
		p.stream.loop = true
		p.volume_linear = 0
		add_child(p)
		p.add_to_group("zone_audio")
		beds[key] = p
	talk.finished.connect(_finish)
	if Campaign.active:
		for key in Campaign.state.talks: story.seen[key] = true
		if Campaign.state.boat:
			saved = {"x":Campaign.state.boat,"seen":story.seen.duplicate()}
	elif get_tree().has_meta("voyage"):
		saved = get_tree().get_meta("voyage")
		get_tree().remove_meta("voyage")
		story.seen = saved.seen.duplicate()
	for key in barriers:
		if story.seen.has(key): barriers[key].queue_free()
	if saved:
		hero.position = Vector2(saved.x,550)
		queen.position = hero.position-Vector2(110,0)
		raft.done = true
		raft.t = 1
		if saved.x>10000:
			ship.done = true
			ship.t = 1
			beast.escaped = true
		$Camera.position = hero.position-Vector2(0,165)
		$Camera.reset_smoothing()
	$Camera.position_smoothing_speed = 6

func block(x: int,y: int,width: int,h: int,one:=false) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2(x+width*0.5,y+h*0.5)
	var c := CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = Vector2(width,h)
	c.one_way_collision = one
	body.add_child(c)
	add_child(body)
	return body

func land(x: int,y: int,width: int,one:=false) -> void:
	block(x,y,width,26 if one else 265,one)
	var n := ceili(width/574.0)
	var span := float(width)/n
	for i in n:
		var s := Sprite2D.new()
		s.texture = preload("res://assets/journey/ground.png")
		s.region_enabled = true
		var row := 0 if x<900 else (1 if x<6200 else (2 if x<11900 else 3))
		var bounds: Vector3 = [Vector3(54,99,63),Vector3(198,105,205),Vector3(318,133,372),Vector3(474,125,501)][row]
		s.region_rect = Rect2(1,bounds.x*2.56,1022,bounds.y*2.56)
		var h := 68 if one else 192+int(19*sin(x+i))
		s.scale = Vector2(span+9,h)/s.region_rect.size
		s.position = Vector2(x+span*(i+0.5),y+h*(0.5-(bounds.z-bounds.x)/bounds.y))
		s.flip_h = i%2==1
		add_child(s)

func vessel():
	for deck in [raft,ship]:
		if deck.moving or absf(hero.position.x-deck.position.x-175)<350: return deck
	return null

func call_at(key: String,pos: Vector2,volume: float) -> void:
	if hero.position.distance_to(pos)>600: return
	if not Soundscape.sounds.has(key): Soundscape.sounds[key] = Soundscape._asset(key,false)
	Soundscape.play(key,volume*0.52)

func reveal(seconds: float) -> void:
	reveal_time = seconds

func checkpoint(x: int) -> void:
	saved = {"x":x,"seen":story.seen.duplicate()}
	if Campaign.active:
		Campaign.state.boat = x
		Campaign.state.talks = story.seen.keys()
		Campaign.save()

func retry_sea() -> void:
	if resetting: return
	resetting = true
	if not Campaign.active and not saved.is_empty(): get_tree().set_meta("voyage",saved)
	get_tree().call_deferred("reload_current_scene")

func landed(deck) -> void:
	reveal(2.2)
	Soundscape.play("lamp",0.45)
	if deck==ship:
		hero.health.health = hero.health.max_health
		checkpoint(10830)

func jump_prompt() -> String:
	return Controls.label("jump")

func enter(i: int) -> void:
	zone = i
	reveal(2.3)
	sky_index = AREAS[i][4]
	$Sky/Landscape.change(sky_index)
	Soundscape.location(AREAS[i][2],3.2)
	ambient(AREAS[i][3])

func ambient(key: String) -> void:
	if fade: fade.kill()
	fade = create_tween().set_parallel()
	for k in beds:
		if k==key and not beds[k].playing: beds[k].play()
		fade.tween_property(beds[k],"volume_linear",0.55 if k==key else 0.0,2.4)
	fade.finished.connect(func():
		for k in beds:
			if k!=key: beds[k].stop())

func _physics_process(dt: float) -> void:
	if resetting: return
	elapsed += dt
	reveal_time = maxf(0,reveal_time-dt)
	var x: float = hero.position.x
	if hero.health.dead or hero.position.y>730 or queen.position.y>730:
		retry_sea()
		return
	if not talk.pages.is_empty(): return
	var next := 0
	for i in AREAS.size():
		if x>=AREAS[i][0]: next = i
	if next!=zone: enter(next)
	var deck = vessel()
	if deck and deck.moving:
		for person in [hero,queen]:
			person.position.x = clampf(person.position.x,deck.position.x+20,deck.position.x+330)
	var look := 90+100*sin(minf(1,reveal_time/2.3)*PI)
	$Camera.position = Vector2(x+look,clampf(hero.position.y-170,125,380))
	if beast.active:
		$Camera.position = ship.position+Vector2(265,-168+beast.hit*11*sin(elapsed*52))
		if beast.age<2: beds.surf.volume_linear = 0.08
		elif beds.squall.playing==false: ambient("squall")
	elif beast.escaped and beds.squall.playing and beds.surf.playing==false:
		ambient("surf")
	if foe.hp.health==0 and Soundscape.current=="forest": Soundscape.location(AREAS[zone][2],3)
	guide(deck,x)
	queue_redraw()

func guide(deck,x: float) -> void:
	action = ""
	hint = "Follow the eastern road"
	if beast.active:
		hint = beast.warning
		return
	if deck and deck.moving:
		hint = "Hold steady   ·   Watch the horizon"
		if deck==raft and not story.seen.has("river"): action = "river"
	elif deck and deck.aboard(hero) and not deck.done:
		if deck.aboard(queen):
			action = "sail" if deck.ship else "raft"
		else: hint = "Move to the centre and wait for the Queen"
	elif not story.seen.has("departure"): action = "departure"
	elif x>1100 and x<2370 and not story.seen.has("road"): action = "road"
	elif x>2460 and x<3030: hint = jump_prompt()+"   Climb the fallen ridge"
	elif x>=3140 and not story.seen.has("wood"): action = "wood"
	elif x>3750 and x<4500: hint = "Board the raft together"
	elif x>6230 and x<7600:
		if not story.seen.has("coast"): action = "coast"
		else: hint = "Walk aboard the fishing boat"
	elif x>=10650 and not story.seen.has("shore"): action = "shore"
	elif x>=11430 and x<12500: hint = "Climb inland   ·   Watch the thorns"
	elif x>=12940 and x<13730 and not story.seen.has("ridge"): action = "ridge"
	elif x>=14000:
		hint = "Approach the keepers’ gate together"
		if x>14400 and absf(queen.position.x-x)<180:
			if story.seen.has("gate"): action = "cross"
			else: action = "gate"
	if action!="":
		hint = Controls.label("interact")+"    "+str({"cross":"Cross the mountain gate","departure":"Leave the palace","wood":"Help each other across","raft":"Push off","sail":"Set sail","shore":"Tend to the Queen","gate":"Ask for passage"}.get(action,"Talk with the Queen"))

func _unhandled_input(e: InputEvent) -> void:
	if action=="" or not e.is_action_pressed("interact") or not hero.is_on_floor() or hero.combat.stage: return
	if action=="cross":
		var path := "res://scenes/levels/mountain.tscn"
		if Campaign.active:
			if ship.done and story.seen.has_all(["departure","wood","shore","gate"]):
				Campaign.advance("voyage")
		elif ResourceLoader.exists(path):
			get_tree().change_scene_to_file(path)
		return
	if action=="sail":
		checkpoint(7360)
		ship.cast_off()
	elif action=="raft": raft.cast_off()
	else:
		story.start(action,talk)
		get_tree().set_deferred("paused",true)
		hero.velocity.x = 0
		hero.get_node("Figure").face(queen.position.x-hero.position.x)
		queen.face = signf(hero.position.x-queen.position.x)

func _finish(result: int) -> void:
	var id := story.pending
	get_tree().set_deferred("paused",false)
	story.finish(result)
	if result==1:
		if barriers.has(id): barriers[id].queue_free()
		Haptics.pulse("gate" if id=="gate" else "audience")
		Soundscape.play("release" if id=="gate" else "confirm",0.48)
		if id=="shore": checkpoint(10900)
		elif Campaign.active:
			Campaign.state.talks = story.seen.keys()
			Campaign.save()
		reveal(2.1)

func _draw() -> void:
	draw_texture_rect_region(ART,Rect2(14520,-151,531,509),region(1))
	for area in [[4500,6200],[7600,10650]]:
		if hero.position.x<area[0]-850 or hero.position.x>area[1]+850: continue
		draw_rect(Rect2(area[0],575,area[1]-area[0],360),Color("10516eba"))
		for i in 145:
			var p := Vector2(area[0]+fposmod(133*i-elapsed*44,area[1]-area[0]),579+fmod(29*i,211)+5*sin(elapsed*2+i))
			draw_line(p,p+Vector2(38+19*sin(i),2),Color("99dedc70"),1.6,true)
