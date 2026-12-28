extends Node2D

const Actor = preload("res://scripts/chola/actor.gd")
const Guard = preload("res://scenes/enemies/guard.tscn")
const Prop = preload("res://assets/chola/props.png")
const Bridge = preload("res://scripts/wood/bridge.gd")
const ZONES := [
	[0,"Border road",0,"road","canopy"],[630,"Tiger checkpoint",0,"road","canopy"],
	[1230,"Garland market",1,"market","bazaar"],[2410,"Outer fort",2,"fort","hall"],
	[4020,"Royal gardens",3,"garden","falls"],[5230,"Training court",2,"fort","hall"],
	[6000,"Palace approach",2,"fort","hall"],[6650,"Hall of lamps",4,"court","hall"],
	[7900,"Lotus passage",5,"secret","drip"]]
const SITES := [Vector2(860,550),Vector2(1730,550),Vector2(6220,550),Vector2(7290,550),Vector2(4540,395),Vector2(8500,550)]
const LABELS := ["Question the sentry","Speak to Malli","Speak to the physician","Audience with the Queen","Draw a sample","Open the hidden gate"]
const ART := [Rect2(6,271,609,178),Rect2(784,6,454,607),Rect2(8,700,603,487),Rect2(637,633,606,564)]
@onready var hero := $Arulvendan
var guards := []
var quest := preload("res://scripts/chola/quest.gd").new()
var talk := preload("res://scripts/chola/dialogue.gd").new()
var zone := -1
var site := -1
var beds := {}
var fade: Tween
var elapsed := 0.0
var door: Sprite2D
var queen: Node2D
var bar: StaticBody2D
var status_text := ""
var alert := false
var expired := false
var cover := []
var resting := 0.0

func _ready() -> void:
	Soundscape.prepare_kingdom()
	var run: Vector3i = get_tree().get_meta("forest_run",Vector3i(3,3,0))
	var skills := preload("res://scripts/wood/traversal.gd").new()
	skills.wind = run.x
	skills.root = run.y
	hero.traversal = skills
	hero.add_child(skills)
	hero.health.max_health += run.z*5
	hero.health.health = hero.health.max_health
	hero.stealth = preload("res://scripts/chola/stealth.gd").new()
	hero.add_child(hero.stealth)
	talk.finished.connect(_finish)
	quest.completed.connect(_reward)
	for row in [[0,4720],[5010,3990]]:
		block(row[0],550,row[1],200,1)
		var x: int = row[0]
		while x<row[0]+row[1]:
			var w := mini(350+int(55*sin(x)),row[0]+row[1]-x)
			prop(0,x+w*0.5,665,w+7,120)
			x += w
	block(-40,-500,55,1200,1)
	block(8970,-500,40,1200,1)
	var bridge := Bridge.new()
	bridge.setup(4720,550,290,"stone_bridge")
	add_child(bridge)
	for r in [[1110,480,180],[1350,404,375],[1770,370,290],[2110,452,174],
		[2360,475,175],[2530,400,232],[2750,318,350],[3180,315,390],[3650,400,240],
		[4140,486,150],[4310,440,130],[4440,395,210],[4960,472,210],[5180,390,300],
		[5540,340,300],[5900,475,150],[6050,408,180],[6320,355,260],[6880,445,220],[7510,445,220]]:
		block(r[0],r[1],r[2],24,1,true)
		prop(0,r[0]+r[2]*0.5,r[1]+44,r[2]+4,46)
	# Stone steps interrupt the lower route. The roofs bypass them.
	for x in [2260,5030]:
		for j in 5:
			var h := 22*(3-absi(2-j))
			block(x+j*34,550-h,34,h,1)
			prop(0,x+j*34+17,552,37,h+3)
	for x in [730,1050,2280,2680,3130,3700,3970,5230,5690,6130,6480,6850,7730,8150]:
		prop(1,x+13,554,194,258)
		cover.append(block(x-23,305,46,245,16))
	for x in [380,1210,2040,2820,3470,4090,4390,4630,5090,5480,6400,7870,8880]:
		prop(2,x,559,146,113).z_index = 3
		cover.append(block(x-53,458,106,92,16))
	for r in [[860,0],[1510,5],[1730,4],[2140,4],[6220,5],[6930,2],[7650,2]]:
		actor(r[0],r[1])
	var cistern := Sprite2D.new()
	cistern.texture = load("res://assets/chola/cistern.png")
	cistern.scale = Vector2(120,108)/cistern.texture.get_size()
	cistern.position = Vector2(4590,342)
	add_child(cistern)
	queen = actor(7290,3)
	queen.process_mode = Node.PROCESS_MODE_ALWAYS
	for r in [[2470,3060,0],[3070,3660,1],[3680,3970,0],[5260,5930,2]]:
		var g := Guard.instantiate()
		g.setup(r[0],r[1],r[2])
		g.z_index = 2
		add_child(g)
		guards.append(g)
	bar = block(6530,-500,44,1050,1)
	prop(3,6550,550,216,290).name = "Seal"
	door = prop(3,8500,550,316,334)
	block(8580,-500,42,1050,1)
	for k in ["canopy","bazaar","hall","falls","drip"]:
		var p := AudioStreamPlayer.new()
		p.bus = "Ambience"
		p.stream = Soundscape._asset(k,true) if k in ["canopy","falls"] else load("res://assets/audio/chola/"+k+".ogg")
		p.stream.loop = true
		p.volume_linear = 0
		add_child(p)
		p.add_to_group("zone_audio")
		beds[k] = p
	if Campaign.active:
		quest.stage = Campaign.state.stage
		quest.trust = quest.TRUST_BY_STAGE[quest.stage]
		if quest.stage>=5:
			bar.queue_free()
			$Seal.hide()
		if quest.stage==9: door.hide()
		if quest.stage:
			hero.position = Vector2([0,770,940,1830,4090,6290,7160,4430,7370,8410][quest.stage],548)
			$Camera.position = hero.position-Vector2(0,165)
			$Camera.reset_smoothing()
	_enter(0)

func actor(x: int, kind: int) -> Node2D:
	var a := Actor.new()
	a.kind = kind
	a.position = Vector2(x,550)
	a.z_index = 2
	add_child(a)
	return a

func block(x: float,y: float,w: float,h: float,mask: int,one_way:=false) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2(x+w/2,y+h/2)
	body.collision_layer = mask
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(w,h)
	shape.one_way_collision = one_way
	body.add_child(shape)
	add_child(body)
	return body

func prop(id: int,x: float,y: float,w: float,h: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Prop
	s.region_enabled = true
	s.region_rect = ART[id]
	s.region_filter_clip_enabled = true
	s.scale = Vector2(w,h)/s.region_rect.size
	s.position = Vector2(x,y-h/2)
	add_child(s)
	return s

func _enter(i: int) -> void:
	zone = i
	$Sky/Landscape.change(ZONES[i][2])
	var bed: String = ZONES[i][4]
	if fade: fade.kill()
	fade = create_tween().set_parallel()
	for k in beds:
		if k==bed and not beds[k].playing: beds[k].play()
		fade.tween_property(beds[k],"volume_linear",0.56 if k==bed else 0.0,2.4)
	fade.finished.connect(func():
		for k in beds:
			if k!=bed: beds[k].stop())
	Soundscape.location(ZONES[i][3],3.5)

func _physics_process(delta: float) -> void:
	if not talk.pages.is_empty(): return
	if hero.health.dead:
		if not expired:
			expired = true
			await get_tree().create_timer(1.2,false).timeout
			get_tree().reload_current_scene()
		return
	elapsed += delta
	quest.notice -= delta
	var pos: Vector2 = hero.position
	var next := 0
	for i in ZONES.size():
		if pos.x>=ZONES[i][0]: next = i
	if next!=zone: _enter(next)
	if pos.y>708:
		hero.position = Vector2(4670,530)
		hero.velocity = Vector2.ZERO
	$Camera.position = Vector2(pos.x+60*cos(pos.x/350),minf(385,pos.y-132))
	if pos.x>610: quest.advance(0)
	if pos.x>4020: quest.advance(3)
	site = -1
	for i in SITES.size():
		if pos.distance_to(SITES[i])<142 and (i!=4 or (hero.is_on_floor() and absf(pos.y-395)<6)): site = i
	var danger := false
	for g in guards:
		if absf(pos.x-g.position.x)>=510 or g.state==g.DEATH: continue
		if g.state in [g.SEARCH,g.INVESTIGATE]:
			status_text = "Searching the road"
			danger = true
		elif g.meter>0.15:
			danger = true
			status_text = "The watch stirs"
			if g.state!=g.SUSPICIOUS:
				status_text = "Guard alerted"
				break
	if danger!=alert:
		alert = danger
		resting = 1.7
	resting -= delta
	Soundscape.location("combat" if alert else ZONES[zone][3],3.5)
	queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if not e.is_action_pressed("interact") or site<0 or hero.health.dead: return
	match site:
		0: talk.begin([["Sentry","Another stranger from the west! We were warned that a jewel thief would come by the forest road."],["Sentry","Keep away from the royal vault. Ask Malli at the garland stalls if you need a guide."]],1)
		1: talk.begin([["Malli","A thief would carry a sack, not a priest’s medicine cup. The royal physician will know that mark."],["Malli","Go east over the market roofs. Keep low behind pillars and leaves. Cross the gardens to the palace gate."]],2)
		2: talk.begin([["Physician","I know that cup. Your priest once treated me for fever. I can grant an audience, but only the Queen can lift the watch."] if quest.stage>=4 else ["Physician","Bring word from Malli at the market before I open this gate."]],4)
		3:
			if quest.stage==5:
				talk.begin([["Chola Queen","My guards say you came for the jewels. What brings a Chera warrior so far from home?",["Our well has poisoned the village.","Our priest sent me for a mountain flower."]],["Arulvendan","Black threads drift in our water. My people are ill. Only the mountain flower can save them."],["Chola Queen","Then help me protect my people too. I will call off the watch. Fill this cup at the high cistern west of the garden bridge."]],5)
			elif quest.stage==7:
				talk.begin([["Chola Queen","The same black threads. Seal the channel! You could have fled, yet you returned to warn us."],["Chola Queen","You are a friend to this house. Go east in my name. The lotus passage leads to the old road. I will come with you."],["Chola Queen","Physician, hold my seal. Send clean water to every ward. I must find where this sickness begins."]],7)
			else: talk.begin([["Chola Queen","Follow the passage east, my friend." if quest.stage>=8 else "Bring me water from the high garden cistern."]],-1)
			queen.speaking = true
		4:
			if quest.stage==6:
				talk.begin([["Arulvendan","Black threads curl beneath the lotus leaves. This is the same blight. I must warn her."]],6)
		5:
			if quest.stage==9 and not door.visible:
				if Campaign.active: Campaign.advance("court")
				else: get_tree().change_scene_to_file("res://scenes/levels/expedition.tscn")
			else: quest.advance(8)

	if not talk.pages.is_empty():
		if site in [0,1,2,3]:
			if absf(hero.position.x-SITES[site].x)<80 and hero.is_on_floor():
				hero.position.x = SITES[site].x-88
			hero.velocity = Vector2.ZERO
			hero.get_node("Figure").face(1)
		get_tree().paused = true

func _finish(goal: int) -> void:
	get_tree().paused = false
	queen.speaking = false
	quest.advance(goal)
	Soundscape.play("confirm",0.35)

func _reward(stage: int) -> void:
	if Campaign.active:
		Campaign.state.stage = stage
		Campaign.save()
	Haptics.pulse("gate" if stage==9 else ("audience" if stage in [6,8] else "fruit"))
	Soundscape.play("release" if stage==9 else "gift",0.48)
	if stage==6:
		for g in guards:
			if g.state!=g.DEATH:
				g.meter = 0
				g.enter(g.RETURN_TO_POST)
	if stage==5:
		bar.queue_free()
		create_tween().tween_property($Seal,"modulate:a",0.0,0.8)
	if stage==9:
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(door,"position:y",door.position.y+380,2.1).finished.connect(door.hide)

func _draw() -> void:
	draw_rect(Rect2(0,583,9000,350),Color("20191a"))
	for i in 42:
		var p := Vector2(4720+fmod(i*59+elapsed*15,270),574+i*1.4)
		draw_line(p,p+Vector2(20,0),Color("65dbcb88"),2)

	draw_string(ThemeDB.fallback_font,Vector2(4450,239),"Lotus cistern",HORIZONTAL_ALIGNMENT_CENTER,180,18,Color("fff3bd"))
