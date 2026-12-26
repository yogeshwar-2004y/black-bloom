extends Node2D
const GROUND = preload("res://assets/journey/ground.png")
const RUNS = [[0,550,1050],[1050,480,415],[1465,410,1775],[3770,410,270],[4170,410,2820],[6990,338,1120],[8110,268,345],[8455,196,360],[8815,122,2085]]
func _ready() -> void:
	for r in RUNS: slab(r[0],r[1],r[2])
	body(-30,-1200,32,1900)

func body(x: int,y: int,width: int,h: int,one:=false) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.position = Vector2(x+width/2.0,y+h/2.0)
	var c := CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = Vector2(width,h)
	c.one_way_collision = one
	b.add_child(c)
	add_child(b)
	return b

func slab(x: int,y: int,width: int,one:=false) -> void:
	body(x,y,width,24 if one else 350,one)
	var count := ceili(width/545.0)
	var span := float(width)/count
	for i in count:
		var tile := Sprite2D.new()
		tile.texture = GROUND
		tile.region_enabled = true
		tile.region_rect = Rect2(1,1214,1022,319)
		var h := 74.0 if one else 245+17*sin(x+i)
		tile.scale = Vector2(span+6,h)/tile.region_rect.size
		tile.position = Vector2(x+span*(i+0.5),y+h*0.285)
		tile.flip_h = i%2==1
		add_child(tile)

func landscape(world: Node) -> void:
	body(10900,-900,30,1500)
	slab(2480,245,375,true)
	body(2840,248,15,60).add_to_group("grip")
	for row in [[3240,410,320,"suspension_bridge"],[3560,410,210,"broken_bridge"]]:
		var b := preload("res://scripts/wood/bridge.gd").new()
		b.setup(row[0],row[1],row[2],row[3])
		world.add_child(b)
	for row in [["bird",1110,480,1420],["peacock",2340,410,2850],["deer",5920,410,6230],["monkey",7820,338,8030]]:
		var animal := preload("res://scripts/wood/wildlife.gd").new()
		animal.setup(row)
		world.add_child(animal)
	# Lower rope for the companion. She takes this route while the lift moves.
	for x in [3654,4040]:
		var rope := preload("res://scripts/wood/bridge.gd").new()
		rope.setup(x,456,130,"root_bridge")
		rope.modulate = Color("70989d")
		world.add_child(rope)
		rope.collision_layer = 16
		world.queen.collision_mask |= 16
	var lift := AnimatableBody2D.new()
	lift.position = Vector2(4105,410)
	var c := CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = Vector2(127,19)
	c.position.y = 10
	c.one_way_collision = true
	lift.add_child(c)
	add_child(lift)
	var cycle = lift.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE)
	cycle.tween_property(lift,"position:y",315.0,2.0)
	cycle.tween_property(lift,"position:y",410.0,2.0)
	var stone := Sprite2D.new()
	stone.texture = GROUND
	stone.region_enabled = true
	stone.region_rect = Rect2(1,1214,330,180)
	stone.scale = Vector2(0.39,0.38)
	stone.position.y = 10
	lift.add_child(stone)
