extends Node2D
const GROUND = preload("res://assets/journey/ground.png")
const RUNS = [[0,550,1050],[1050,480,415],[1465,410,1775],[3770,410,270],[4170,410,2820],[6990,338,1120],[8110,268,345],[8455,196,360],[8815,122,2085]]
func _ready() -> void:
	relics()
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
		var origin := x+span*i
		var band := 0
		if origin>=8100: band = 3
		elif origin>=6980 or (origin>=2110 and origin<3100): band = 2
		elif origin>=5740 or (origin>=1050 and origin<2110) or (origin>=3100 and origin<4170): band = 1
		var h := 69.0 if one else 152+18*sin(x+i)
		tile.texture = preload("res://assets/mountain/shelves.png")
		var unit := tile.texture.get_size()/540
		var cuts := [0,138,273,411,540]
		tile.region_enabled = true
		tile.region_rect = Rect2(Vector2(6,cuts[band])*unit,Vector2(528,cuts[band+1]-cuts[band]-1)*unit)
		tile.scale = Vector2(span+9,h)/tile.region_rect.size
		tile.position = Vector2(origin+span/2,y+h*(0.5-0.16))
		tile.modulate = Color.WHITE.lerp(Color("88afbc"),0.18+0.13*sin(origin))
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

func relics() -> void:
	for row in [[0,138,550,412],[3,862,550,128],[0,1380,480,292],[1,2235,410,282],[1,3120,410,188],[3,4440,410,168],[3,5620,410,192],[0,6060,410,355],[0,6660,410,456],[2,7180,338,309],[2,7900,338,372],[2,8610,196,207],[3,9540,122,245],[3,10695,122,245]]:
		var art := Sprite2D.new()
		art.texture = preload("res://assets/mountain/relics.png")
		var size := art.texture.get_size()
		var top := 0.48 if row[0]>=2 else 0.0
		art.region_enabled = true
		art.region_rect = Rect2(Vector2(0.005+0.5*(row[0]%2),top+0.004)*size,Vector2(0.49,0.51 if top else 0.46)*size)
		art.centered = false
		art.offset = -art.region_rect.size*Vector2(0.5,1)
		art.position = Vector2(row[1],row[2]+6)
		art.scale = Vector2.ONE*row[3]/art.region_rect.size.y
		art.z_index = -2
		art.flip_h = row[1] in [7900,3120,6660]
		art.material = ShaderMaterial.new()
		art.material.shader = preload("res://assets/mountain/foliage.gdshader")
		art.material.set_shader_parameter("breeze",4.2 if row[0]==2 else 1.1)
		add_child(art)
