extends StaticBody2D

# 32px tile columns, exclusive end and surface row. Merge adjacent solids.
const RUNS := [[-1,0,0],[0,24,17],[24,34,15],[34,40,17],[40,53,20],
	[53,61,18],[61,69,16],[69,76,14],[76,84,12],[84,93,14],[93,112,16],[112,113,0]]
const TILE := 32

func _ready() -> void:
	for span in RUNS:
		var collider := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(span[1]-span[0],30-span[2])*TILE
		collider.shape = box
		collider.position = Vector2(span[0],span[2])*TILE + box.size/2
		add_child(collider)

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 123
	for span in RUNS:
		for col in range(span[0],span[1]):
			var p := Vector2(col,span[2])*TILE
			draw_rect(Rect2(p,Vector2(32,960)),Color("09131f"))
			draw_rect(Rect2(p,Vector2(31,rng.randf_range(18,54))),Color("14313a"))
			draw_rect(Rect2(p,Vector2(32,9)),Color("35756a"))
			draw_rect(Rect2(p,Vector2(32,2)),Color("b1e0aa"))
			for j in 9:
				var v := p + Vector2(rng.randf_range(0,32),2)
				draw_line(v,v+Vector2(rng.randf_range(-6,6),-rng.randf_range(3,14)),Color("70b58b"),1.5)
			if col % 5 == 1:
				draw_polyline([p+Vector2(-4,14),p+Vector2(0,20),p+Vector2(4,14)],Color("d39f56"),2)
	# Stone gateway and suspended lamp
	for x in [3240,3400]:
		draw_rect(Rect2(x,327,31,185),Color("172331"))
		for y in [330,350,465,500]:
			draw_rect(Rect2(x-7,y,45,8),Color("986542"))
	draw_rect(Rect2(3218,310,234,20),Color("382c35"))
	draw_line(Vector2(3335,310),Vector2(3335,377),Color.GOLD,2)
	for radius in range(80,0,-4):
		draw_circle(Vector2(3335,380),radius,Color(1,0.55,0.1,0.045))
	draw_circle(Vector2(3335,380),10,Color("fff7bf"))
	draw_string(ThemeDB.fallback_font,Vector2(3235,296),"T R A I L   E N D",HORIZONTAL_ALIGNMENT_CENTER,200,16,Color("ffdc8c"))
