extends Node2D
const Art = preload("res://scripts/wood/art.gd")
const Route = preload("res://scripts/wood/path.gd")
const TREES := preload("res://assets/wood/trees.png")
const GOLD := Color("ffda94")
const INK := Color("051420eb")
@onready var world := get_parent().get_parent()

func _process(_delta: float) -> void:
	queue_redraw()

func caption(line: String, x: float, y: float, width: float, size: int, tint:=GOLD) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_CENTER,width,size,tint)

func _draw() -> void:
	var cam: Vector2 = world.camera.get_screen_center_position()
	var dim := TREES.get_size()
	for i in 4:
		var x := fposmod(i*503-cam.x*1.19+sin(world.elapsed+i)*9,2012)-230
		draw_texture_rect_region(TREES,Rect2(x,-340+i%3*34,136,458),Rect2(dim.x*0.59,0,dim.x*0.41,dim.y),Color(0.76,0.85,0.91,0.87))
	draw_rect(Rect2(30,24,333,81),INK)
	draw_line(Vector2(30,24),Vector2(363,24),GOLD,2)
	var hp = world.hero.health
	draw_rect(Rect2(48,43,199,7),Color("483334"))
	draw_rect(Rect2(48,43,199.0*hp.health/hp.max_health,7),Color("7eebc2"))
	caption("%d / %d"%[hp.health,hp.max_health],249,52,109,15)
	for i in 2:
		var amount: int = world.skills.wind if i==0 else world.skills.root
		Art.stamp(self,6+i,Rect2(48+151*i,59,28,37))
		caption((["Double jump","Wall grip"][i] if amount==3 else "%d / 3"%amount),79+i*151,83,112,16,Color("abf8ff") if i==0 else GOLD)
	draw_rect(Rect2(982,26,270,46),INK)
	caption(Route.NAMES[maxi(0,world.area)].to_upper(),982,56,270,17)
	if world.duration>0:
		draw_rect(Rect2(373,39,534,49),INK)
		caption(world.notice,373,70,534,19)
	if world.hint!="":
		var width := minf(1200,ThemeDB.fallback_font.get_string_size(world.hint,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+64)
		draw_rect(Rect2(640-width/2,640,width,49),INK)
		caption(world.hint,640-width/2,671,width,19,Color("ffefd5"))
	if world.foe.hp.health>0 and absf(world.foe.position.x-world.hero.position.x)<490:
		var p: Vector2 = world.foe.position-cam+Vector2(580,244)
		draw_rect(Rect2(p,Vector2(120,7)),INK)
		draw_rect(Rect2(p,Vector2(world.foe.hp.health*2.5,5)),Color("ff8554"))
