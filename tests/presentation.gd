extends "res://tests/wood.gd"

func settle(label: String,x: float,y: float) -> void:
	await place(x,y,35)
	await ticks(100)
	await photo(label)

func run() -> void:
	change_scene_to_file("res://scenes/levels/phase_4_living_forest.tscn")
	await scene_changed
	wood = current_scene
	await ticks(30)
	player = wood.hero
	await settle("Chera42",620,530)
	await settle("Rope42",1340,500)
	await settle("Suspension42",1800,300)
	await settle("Stone42",3730,430)
	await settle("Broken42",2380,480)
	await place(1490,601)
	await press(JOY_BUTTON_Y)
	await ticks(315)
	await photo("Raft42")
	await ticks(470)
	await photo("RaftBank42")
	await settle("Root42",7660,108)
	# A single reference view uses the exact actors and zoom from the game.
	wood.set_physics_process(false)
	wood.hero.set_physics_process(false)
	wood.foe.set_physics_process(false)
	wood.hero.position = Vector2(3000,526)
	wood.camera.position = Vector2(3350,380)
	wood.camera.reset_smoothing()
	wood.zones.enter(2,true)
	wood.foe.position = Vector2(3200,526)
	wood.foe.modulate.a = 1
	wood.foe.hp.health = 48
	wood.foe.state = wood.foe.PATROL
	var big: CharacterBody2D = load("res://scenes/bosses/forest_guardian.tscn").instantiate()
	big.position = Vector2(3700,526)
	wood.add_child(big)
	big.set_physics_process(false)
	big.state = big.PATROL
	big.age = 1
	var medium: Node2D = wood.animals[0]
	medium.position = Vector2(3415,526)
	medium.state = "idle"
	medium.frame = 0
	medium.set_process(false)
	var bird: Node2D = wood.animals[1]
	bird.position = Vector2(3510,526)
	bird.state = "perch"
	bird.frame = 4
	bird.set_process(false)
	var hud := wood.get_node("HUD")
	hud.hide()
	var captions := CanvasLayer.new()
	wood.add_child(captions)
	for row in [[210,560,"Arulvendan"],[430,560,"Stalker"],[660,560,"Deer"],[765,560,"Bird"],[935,560,"Guardian"],[280,40,"Character scale    ·    1280 × 720    ·    Camera 1×"]]:
		var caption := Label.new()
		caption.text = row[2]
		caption.position = Vector2(row[0],row[1])
		caption.add_theme_font_size_override("font_size",20)
		caption.add_theme_color_override("font_color",Color("ffe0a0"))
		captions.add_child(caption)
	await ticks(10)
	var figure: Node2D = wood.hero.get_node("Figure")
	figure.scale = Vector2.ONE*1.18
	await photo("ScaleBefore42")
	figure.scale = Vector2.ONE*1.7
	await photo("ScaleAfter42")
	await finish_suite()
