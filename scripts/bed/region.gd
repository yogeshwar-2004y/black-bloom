extends Node2D

const POINTS = [240,2220,2840,3830,4490,5010,4150,4490]
const SITES = [2110,2760,3830,4490,5010,4150,4490]
const ACTION = ["Follow the Queen below the lotus arch","Ask the Queen to hold the chain",
	"Lock the crossing","Trace the roots","Open the high outlet","Release the garden reserve","Watch the water together"]
const LINES = [
	[["Chola Queen","There. See the curve above the lotus? We came out through that arch. This stair runs beneath my garden."],
	["Arulvendan","The stair is wet at the top. Down here even the moss has turned to dust."]],
	[["Chola Queen","The chain lifts those two stones. I can hold it from here."],
	["Arulvendan","When I set the pin across the gap, let go. The whole span should rise."]],
	[],
	[["Arulvendan","A second bed. The stone is dry, but feel the roots under it. They’re still soft."],
	["Chola Queen","Two channels. The one from the garden runs down to us. The other rises over that lip."],
	["Arulvendan","The black mark stops just below the rim. Let’s give the water a way out before we let it in."]],
	[],
	[["Chola Queen","The garden can spare the water. I’ll free the catch. Turn the wheel when you’re ready."]],
	[["Arulvendan","There. The black threads turn up into the veins. Look how clear the water runs beyond them."],
	["Chola Queen","Just as it did in the mountain. The roots here were alive all this time. All they needed was water."],
	["Arulvendan","I thought I’d have to leave the seed here. All the way down I kept thinking of my sister waiting by the door."],
	["Chola Queen","And now?"],
	["Arulvendan","Now I know where it needs to grow. Beside our well. She’ll be able to draw water there again."]]
]
var terrain := preload("res://scripts/bed/terrain.gd").new()
var queen := preload("res://scripts/journey/queen.gd").new()
var talk := preload("res://scripts/chola/dialogue.gd").new()
@onready var hero := $Arulvendan
var step:int
var elapsed := 0.0
var reveal_time := 0.0
var flow := 0.0
var warning := 0.0
var hint := ""
var barrier:StaticBody2D
var restarting := false
var wheels := []
var phase := ""

func _ready() -> void:
	step = Campaign.state.bed
	var saved := Campaign.Archive.decode(Campaign.state.archive)
	var skills := preload("res://scripts/wood/traversal.gd").new()
	hero.traversal = skills
	skills.wind = saved.wind
	skills.root = saved.root
	hero.add_child(skills)
	hero.health.max_health = saved.base+(10 if saved.seen.has(3) else 0)
	hero.health.health = saved.hp
	hero.position = Vector2(POINTS[step],400 if step==5 else 550)
	add_child(terrain)
	queen.position = Vector2(2650 if step==2 else hero.position.x-109,550)
	queen.z_index = 4
	add_child(queen)
	queen.collision_mask |= 16
	talk.finished.connect(finish)
	for row in [[2110,1],[2760,0],[3830,0],[4150,2],[4490,1],[5010,2]]:
		var face := preload("res://scripts/mountain/inlay.gd").new()
		face.position = Vector2(row[0],285 if row[0]==5010 else 435)
		face.mark = row[1]
		add_child(face)
		wheels.append(face)
	Soundscape.prepare_mountain()
	rebuild()
	$Camera.position = Vector2(hero.position.x+80,360)
	$Camera.reset_smoothing()

func rebuild() -> void:
	if barrier: barrier.queue_free()
	if step<2: barrier = terrain.body(2250 if step==0 else 2970,-500,24,1050)
	elif step==2:
		terrain.lift(false)
		barrier = terrain.body(3960,-500,24,1050)
	elif step==3 or elapsed==0: terrain.lift(true)
	if step>=6:
		flow = 0
		if not has_node("Water"):
			var water := AudioStreamPlayer.new()
			water.name = "Water"
			water.stream = Soundscape._asset("falls",true)
			water.bus = "Ambience"
			water.volume_db = -19
			add_child(water)
			water.add_to_group("zone_audio")
			water.play()
	queue_redraw()

func companion_target(target:float) -> float:
	if step==2: return 2650
	if step>=3: return clampf(hero.position.x-106,3720,4830)
	return clampf(target,120,2840)

func danger_near() -> bool:
	return false

func nearby() -> bool:
	if step==3 and absf(queen.position.x-hero.position.x)>220: return false
	if step>=7 or absf(hero.position.x-SITES[step])>107: return false
	return hero.position.y<420 if step==4 else hero.position.y>490

func _physics_process(dt:float) -> void:
	if restarting: return
	if hero.health.dead or hero.position.y>735 or queen.position.y>735:
		restarting = true
		get_tree().call_deferred("reload_current_scene")
		return
	elapsed += dt
	warning = maxf(0,warning-dt)
	if step>=6: flow += dt
	if step==2: queen.ward = 0.3
	var x:float = hero.position.x
	var score := "refuge" if x<2150 or step==7 else "secret"
	if score!=phase:
		phase = score
		Soundscape.location(score,1.6)
	$Camera.position.x = x+80
	for i in wheels.size():
		var wheel = wheels[i]
		wheel.visible = (i==0 and step==0) or (i in [1,2] and step in [1,2]) or (i==4 and step==3) or (i in [3,5] and step in [4,5])
		wheel.display(i==5 and step==5 or i==1 and step==2,i==3 and warning>0)
		wheel.rotation = lerpf(wheel.rotation,PI if wheel.lit else 0.0,dt*4)
	queue_redraw()
	hint = ""
	if step==3 and absf(x-4490)<107 and not nearby(): hint = "Wait for the Queen to cross"
	if nearby(): hint = Controls.label("interact")+"    "+ACTION[step]
	if step==4 and absf(x-4150)<107: hint = Controls.label("interact")+"    Turn the garden wheel"
	if step==6 and flow<4: hint = "Follow the stain into the veins"
	if warning>0: hint = "The water backs up. Open the outlet on the high ledge first."
	if Campaign.failed: hint = "Save failed. Check storage and repeat the interaction."
	if step==7: hint = "The seed is safe in the cup     ·     "+Controls.label("pause")+"   Menu"

func _unhandled_input(event:InputEvent) -> void:
	if not event.is_action_pressed("interact") or not hero.is_on_floor() or hero.combat.stage or hero.health.dead: return
	if step==4 and absf(hero.position.x-4150)<107:
		warning = 3
		Soundscape.play("grind",0.3)
		return
	if not nearby() or (step==6 and flow<4): return
	if LINES[step].is_empty():
		finish(step)
	else:
		talk.begin(LINES[step],step)
		get_tree().paused = true

func finish(id:int) -> void:
	get_tree().paused = false
	if id<0 or id!=step or not Campaign.restore_channel(id): return
	step += 1
	warning = 0
	queen.ward = 1.3
	Haptics.pulse("gate")
	Soundscape.play("release",0.5)
	rebuild()

func _draw() -> void:
	var art := preload("res://assets/mountain/detail.png")
	for face in wheels:
		if face.visible:
			draw_texture_rect_region(art,Rect2(face.position-Vector2(82,87),Vector2(164,174)),Rect2(art.get_size()*Vector2(0.53,0.5),art.get_size()*Vector2(0.46,0.49)))
