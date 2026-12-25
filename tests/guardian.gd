extends "res://tests/controller.gd"

var foe: Node
var sounds := []
var motors := []
const FOREST := "res://scenes/levels/phase_3_forest_encounter.tscn"
const BOSS := "res://scenes/levels/phase_3_boss_arena.tscn"

func bind() -> void:
	player = current_scene.get_node("Arulvendan")
	foe = current_scene.get_node("Creature")

func load_level(path: String) -> void:
	change_scene_to_file(path)
	await scene_changed
	await ticks(5)
	bind()

func until(which: int, limit := 300) -> bool:
	for i in limit:
		if foe.state==which:
			return true
		await ticks(1)
	return false

func run() -> void:
	inputs = root.get_node("Controls")
	root.get_node("Haptics").requested.connect(func(id,_device,_strength): motors.append(id))
	root.get_node("Soundscape").cue_played.connect(func(id): sounds.append(id))
	await load_level(FOREST)
	check("E01",foe.hp.health==48)
	check("E02",foe.state==foe.IDLE)
	check("P01",player.health.health==100)
	await ticks(55)
	check("E03",foe.position.x<850 and foe.state==foe.PATROL)
	player.position.x=520
	await ticks(3)
	check("E04",foe.state==foe.ALERT)
	check("E05",sounds.has("alert"))
	await ticks(32)
	check("E06",foe.velocity.x<0 and foe.state==foe.CHASE)
	player.position.x=140
	await ticks(4)
	check("return patrol",foe.state==foe.PATROL)
	player.position.x=foe.position.x-95
	check("E07",await until(foe.ATTACK_TELEGRAPH))
	check("E08",player.health.health==100)
	await photo("Stalker30")
	await until(foe.ATTACK)
	await ticks(7)
	check("E09 P02 P03",player.health.health==86,player.health.health)
	check("P04",player.velocity.x<0)
	check("P05",player.get_node("Figure").reaction>0)
	check("P06 P07",player.health.invulnerable>0.75 and not player.health.take_damage(30,1,Vector2.ZERO,0))
	check("E10",await until(foe.ATTACK_RECOVERY))
	await ticks(16)
	player.position.x=foe.position.x-63
	await press(JOY_BUTTON_X)
	await ticks(7)
	check("E11 E12",foe.hp.health==40,foe.hp.health)
	check("E13",await until(foe.STAGGER,25))
	foe.hp.take_damage(40,1,Vector2.ZERO,0)
	check("E14",foe.state==foe.DEATH)
	await ticks(98)
	check("E15",player.health.health==86 and foe.state==foe.DEATH)
	player.health.take_damage(100,1,Vector2.ZERO,0)
	await ticks(78)
	check("P08",paused and player.health.dead and player.health.health==0)
	await photo("Fallen30")
	await press(JOY_BUTTON_A)
	await ticks(8)
	bind()
	check("P09",not paused and player.health.health==100 and foe.hp.health==48)
	await press(JOY_BUTTON_B)
	check("D01",player.dodge.remaining>0)
	await ticks(8)
	check("D05",player.dodge.remaining>0 and not player.dodge.safe)
	await ticks(6)
	check("D04",player.dodge.remaining<=0)
	await press(JOY_BUTTON_B)
	check("D06",player.dodge.remaining==0 and player.dodge.cooldown>0)
	await ticks(22)
	key(KEY_A)
	await tap(KEY_SHIFT)
	check("D02 D03 P10",player.dodge.safe and player.velocity.x<0,[KEY_SHIFT,player.velocity])
	key(KEY_A,false)
	await ticks(40)
	player.position.x=129
	await press(JOY_BUTTON_B)
	await ticks(18)
	check("D07",player.position.x>=121 and player.position.x<129,player.position)
	await ticks(25)
	await press(JOY_BUTTON_X)
	await press(JOY_BUTTON_B)
	check("D08",player.combat.stage==1 and player.dodge.remaining==0)
	await ticks(38)
	check("D09",player.combat.stage==0 and player.dodge.remaining==0)
	await load_level(BOSS)
	check("B01 B02",foe.boss and foe.state==foe.ENTRANCE and sounds.has("awaken"))
	check("B03",foe.hp.health==170 and foe.phase==1)
	await press(JOY_BUTTON_START)
	var age: float = foe.age
	await ticks(5)
	check("B19",paused and foe.age==age)
	await press(JOY_BUTTON_A)
	check("resume",not paused)
	player.position.x=650
	check("B04",await until(foe.ATTACK_TELEGRAPH) and foe.move=="Root Sweep")
	await ticks(25)
	await photo("Sweep30")
	await until(foe.ATTACK)
	await ticks(4)
	await ticks(5)
	check("B05",player.health.health==80)
	check("B06",await until(foe.ATTACK_TELEGRAPH) and foe.move=="Ground Slam")
	player.position.x=foe.position.x-80
	await until(foe.ATTACK)
	await ticks(6)
	check("B07",player.health.health==56)
	await ticks(96)
	player.position.x=foe.position.x-390
	foe.move="Ground Slam"
	foe.enter(foe.ATTACK_TELEGRAPH)
	await until(foe.ATTACK)
	await ticks(24)
	await photo("Slam30")
	await ticks(18)
	check("B08",player.health.health==32,player.health.health)
	await until(foe.ATTACK_RECOVERY)
	player.position.x=foe.position.x-104
	await tap(KEY_J)
	await ticks(12)
	check("B09 B10",foe.hp.health==162 and current_scene.displayed<170,foe.hp.health)
	foe.hp.take_damage(78,1,Vector2.ZERO,0)
	check("B11",foe.phase==2 and foe.state==foe.TRANSITION and motors.has("corruption"))
	check("B12",await until(foe.ATTACK_TELEGRAPH) and foe.move=="Thorn Rush")
	await ticks(20)
	await photo("Rush30")
	await until(foe.ATTACK)
	await press(JOY_BUTTON_B)
	await ticks(17)
	check("B13",foe.position.x<700,foe.position)
	check("B14",player.health.health==32,player.health.health)
	foe.hp.take_damage(84,1,Vector2.ZERO,0)
	await ticks(112)
	check("B15 B16",foe.state==foe.DEATH and foe.hp.health==0 and player.health.health==32)
	check("B17",paused and current_scene.get_node("Pause").ended)
	await photo("Victory30")
	await press(JOY_BUTTON_A)
	await ticks(7)
	bind()
	check("B18",foe.hp.health==170 and foe.phase==1 and player.health.health==100 and not paused)
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	await ticks(6)
	check("B20",current_scene.name=="Title")
	await load_level(BOSS)
	player.position.x=foe.position.x
	await ticks(15)
	check("No contact damage",player.health.health==100)
	player.position.x=foe.position.x-155
	for strike in ["Root Sweep","Ground Slam"]:
		foe.move = strike
		foe.enter(foe.ATTACK_TELEGRAPH)
		while foe.age<foe.warning-0.24:
			await ticks(1)
		await press(JOY_BUTTON_A)
		await until(foe.ATTACK_RECOVERY)
		check("Jump "+strike,player.health.health==100,player.health.health)
		await ticks(32)
	print("Guardian failures ",failures)
	await finish_suite()
