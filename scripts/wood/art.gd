extends RefCounted
const PROPS := preload("res://assets/wood/props.png")
# Normalized painted silhouettes, including the uneven gutters in the source sheet.
const CELLS := [Rect2(4,35,149,71),Rect2(155,28,150,78),Rect2(307,34,151,69),
	Rect2(18,151,120,116),Rect2(196,128,62,155),Rect2(302,152,158,81),
	Rect2(0,274,155,155),Rect2(183,283,97,177),Rect2(319,276,124,164)]

static func stamp(canvas: CanvasItem, id: int, rect: Rect2, color:=Color.WHITE) -> void:
	var src: Rect2 = CELLS[id]
	var factor := PROPS.get_size()/460
	canvas.draw_texture_rect_region(PROPS,rect,Rect2(src.position*factor,src.size*factor),color)
