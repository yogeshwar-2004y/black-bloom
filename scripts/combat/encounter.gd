extends StaticBody2D

const STONE := preload("res://assets/environments/tilesets/stone.png")
const GOLD := Color("ffd48b")
const INK := Color("07141ef2")
@onready var foe := $Creature
@onready var hero := $Arulvendan
var particles := []
var displayed := 0.0
var ending := false
var shake := 0.0
var freeze := 0.0

func _ready() -> void:
	if foe.boss:
		if get_tree().has_meta("forest_run"):
			var progress: Vector3i = get_tree().get_meta("forest_run")
			var skills := preload("res://scripts/wood/traversal.gd").new()
			skills.wind = progress.x
			skills.root = progress.y
			hero.traversal = skills
			hero.add_child(skills)
			hero.health.max_health += progress.z*5
			hero.health.health = hero.health.max_health
		var plate: Sprite2D = $Forest/Sky.grove
		plate.texture = preload("res://assets/environments/backgrounds/lotus_sanctum.png")
		plate.scale = Vector2.ONE*maxf(1281.0/plate.texture.get_width(),721.0/plate.texture.get_height())
	displayed = foe.hp.health
	foe.impact.connect(_burst)

func _burst(point: Vector2, heavy: bool) -> void:
	shake = 4 if heavy else 1.5
	freeze = 0.05 if heavy else 0.025
	for i in (34 if heavy else 12):
		var v := Vector2.from_angle(randf_range(-PI,0))*randf_range(70,390)
		particles.append([point,v,randf_range(0.22,0.59)])

func _unhandled_input(event: InputEvent) -> void:
	if not foe.boss and foe.hp.health==0 and foe.age>0.85 and event.is_action_pressed("interact"):
		Haptics.stop()
		get_tree().change_scene_to_file("res://scenes/levels/phase_3_boss_arena.tscn")

func _physics_process(delta: float) -> void:
	if freeze>0:
		freeze -= delta
		hero.set_physics_process(false)
		foe.set_physics_process(false)
	elif not hero.is_physics_processing():
		hero.set_physics_process(true)
		foe.set_physics_process(true)
	if hero.health.dead or (foe.boss and foe.hp.health==0):
		if not ending:
			ending = true
			if not hero.health.dead:
				hero.combat.cancel()
				hero.combat.set_process_unhandled_input(false)
			await get_tree().create_timer(1.65 if foe.boss and not hero.health.dead else 0.95,false).timeout
			if Campaign.active and foe.boss and not hero.health.dead:
				if Campaign.advance("sanctum"): return
			$Pause.result(not hero.health.dead)

func _process(delta: float) -> void:
	displayed = move_toward(displayed,foe.hp.health,delta*67)
	shake = move_toward(shake,0,delta*25)
	$Camera.offset = Vector2(0,shake*sin(Time.get_ticks_msec()*0.23))
	for p in particles:
		p[0] += p[1]*delta
		p[1].y += 580*delta
		p[2] -= delta
	particles = particles.filter(func(p): return p[2]>0)
	queue_redraw()

func text_at(caption: String, x: float, y: float, width: float, size: int, color := GOLD) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),caption,HORIZONTAL_ALIGNMENT_CENTER,width,size,color)

func gauge(x: float, y: float, width: float, ratio: float, tint: Color) -> void:
	draw_rect(Rect2(x-2,y-2,width+4,12),GOLD)
	draw_rect(Rect2(x-1,y-1,width+2,10),INK)
	draw_rect(Rect2(x,y,width*ratio,8),tint)
	for end in [x-6,x+width+6]:
		draw_colored_polygon([Vector2(end-8,y+4),Vector2(end,y-5),Vector2(end+8,y+4),Vector2(end,y+13)],GOLD)

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("220e25a3" if foe.phase==2 else "03152a77"))
	draw_texture_rect(STONE,Rect2(0,526,1280,266),false)
	draw_line(Vector2(0,526),Vector2(1280,526),GOLD,2)
	for x in [108,1172]:
		for r in range(39,0,-3):
			draw_circle(Vector2(x,525),r,Color(1,0.59,0.16,0.04))
		for i in 5:
			var y := 512-i*18.0+sin(Time.get_ticks_msec()*0.002+i)*4
			draw_circle(Vector2(x,y),3.0-i*0.4,Color(GOLD,0.9-i*0.16))
	draw_rect(Rect2(0,574,1280,152),INK)
	draw_rect(Rect2(42,38,274,78),INK)
	text_at("A R U L V E N D A N     %d / %d" % [hero.health.health,hero.health.max_health],42,68,274,15)
	gauge(68,84,222,float(hero.health.health)/hero.health.max_health,Color("61dbc2"))
	var hint := "%s  Attack       %s  Jump       %s  Dodge" % [Controls.label("attack"),Controls.label("jump"),Controls.label("dodge")]
	if foe.boss:
		if foe.state==foe.ENTRANCE:
			var lift := 20.0*(1.0-smoothstep(0,1,foe.age))
			text_at("T H E    L O T U S    S A N C T U M",0,172+lift,1280,24,Color(GOLD,1.0-smoothstep(1.0,1.45,foe.age)))
		var tint := Color("ff5365") if foe.phase==2 else Color("ed9b48")
		text_at("F O R E S T   G U A R D I A N      ·      %s      %d / %d" % ["Corrupted" if foe.phase==2 else "Ancient",foe.hp.health,foe.hp.max_health],0,614,1280,20)
		gauge(245,632,790,displayed/foe.hp.max_health,tint)
		if foe.state==foe.TRANSITION:
			hint = "The Bloom takes root"
	else:
		text_at("B L O O M   •   T O U C H E D     S T A L K E R",0,613,1280,18)
		gauge(450,632,380,displayed/foe.hp.max_health,Color("dc8843"))
		if foe.hp.health==0:
			hint = "%s    Enter the Guardian’s sanctum" % Controls.label("interact")
			for r in range(100,0,-4):
				draw_circle(Vector2(1090,440),r,Color(1,0.72,0.27,0.029))
	if foe.state==foe.ATTACK_TELEGRAPH or foe.state==foe.ALERT:
		draw_rect(Rect2(462,56,356,58),INK)
		text_at(foe.move.to_upper() if foe.state==foe.ATTACK_TELEGRAPH else "A W A K E N E D",462,93,356,24)
	text_at(hint,0,685,1280,18,Color("ffefd3"))
	for p in particles:
		draw_line(p[0],p[0]-p[1]*0.039,Color(GOLD,minf(1,p[2]*4)),3,true)
