extends "res://scripts/mountain/terrain.gd"
# Keep the stone art and collision helpers, without the mountain spawns.
func _ready() -> void:
	body(-40,-450,40,1200)
	body(5450,-450,40,1200)
	slab(0,550,950)
	slab(1100,550,1890)
	slab(3690,550,1760)
	slab(4880,400,365,true)
	var rope := preload("res://scripts/wood/bridge.gd").new()
	rope.setup(950,590,150,"root_bridge")
	rope.collision_layer = 16
	get_parent().add_child(rope)

var raised:Array[Node] = []

func lift(locked:bool) -> void:
	var first := get_child_count()
	if locked:
		for piece in raised: piece.queue_free()
		raised.clear()
		slab(2990,550,700,true)
	else:
		slab(3120,510,140,true)
		slab(3390,465,160,true)
		for i in range(first,get_child_count()): raised.append(get_child(i))
	if get_parent().elapsed>0:
		for i in range(first,get_child_count()):
			var shelf := get_child(i)
			if shelf is Sprite2D:
				var y:float = shelf.position.y
				shelf.position.y += 275
				shelf.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(shelf,"position:y",y,0.48)
