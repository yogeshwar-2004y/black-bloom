extends StaticBody2D

const STONE := preload("res://assets/environments/tilesets/stone.png")

@onready var combat := $Arulvendan/CombatController

func _physics_process(_delta: float) -> void:
	var x: float = $Arulvendan.position.x
	$Camera.offset.x = 114.0*(smoothstep(850,990,x) - (1.0-smoothstep(290,430,x)))
	queue_redraw()

func _draw() -> void:
	var ink := Color("0b1725")
	var gold := Color("ffd087")
	var font := ThemeDB.fallback_font
	for x in [160,1040]:
		draw_rect(Rect2(x,135,80,470),ink)
	for x in [240,1004]:
		draw_rect(Rect2(x,135,36,330),ink)
		for y in [182,410,440]:
			draw_rect(Rect2(x-4,y,44,7),gold)
	draw_rect(Rect2(240,464,800,130),ink)
	draw_texture_rect(STONE,Rect2(240,464,800,267),false)
	draw_rect(Rect2(240,495,800,96),Color("091522cc"))
	draw_line(Vector2(240,464),Vector2(1040,464),gold,2)
	# Keep the target display outside the enlarged blade and jump arcs.
	var receiver := $Dummy/Hurtbox
	draw_rect(Rect2(328,154,110,54),ink)
	draw_rect(Rect2(333,194,100.0*receiver.health/receiver.max_health,4),Color("ff835e"))
	draw_string(font,Vector2(328,181),"Dummy  %d HP" % receiver.health,HORIZONTAL_ALIGNMENT_CENTER,110,12,gold)
	draw_rect(Rect2(450,154,380,54),ink)
	draw_string(font,Vector2(450,178),"T H E   S W O R D   Y A R D",HORIZONTAL_ALIGNMENT_CENTER,380,15,gold)
	draw_string(font,Vector2(450,197),"%s   •   Chain three strikes      %s" % [Controls.label("attack"),Controls.label("restart")+"   Reset" if Controls.device<0 else Controls.label("restart")],HORIZONTAL_ALIGNMENT_CENTER,380,11)
	for index in 3:
		var x := 460+index*122
		var active: bool = combat.stage == index+1
		draw_rect(Rect2(x,503,116,29),Color("763833") if active else Color("19313a"))
		draw_string(font,Vector2(x,522),["I   Quick","II   Reverse","III   Finisher"][index],HORIZONTAL_ALIGNMENT_CENTER,116,13,gold)
		if active:
			draw_rect(Rect2(x,532,116*combat.elapsed/combat.strikes[index].duration(),3),gold)
	var hint := "Tap again during each of the first two swings"
	if $Dummy/Hurtbox.health == 0:
		hint = "Training complete    •    "+Controls.label("restart")
	elif combat.queued:
		hint = "Next strike queued"
	draw_string(font,Vector2(440,556),hint,HORIZONTAL_ALIGNMENT_CENTER,400,11)

# Opt-in viewport captures for reviewing each contact pose.
var capture_hits := false

func _ready() -> void:
	$Dummy/Hurtbox.damage_received.connect(_on_hit)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("capture_hits"):
		capture_hits = not capture_hits

func _on_hit(_amount: int, _direction: float, _source: Vector2, _impulse: float) -> void:
	if not capture_hits:
		return
	var index: int = combat.stage
	var midpoint: float = combat.strikes[index-1].active * 0.5
	await get_tree().create_timer(midpoint,false,true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://Strike%d.png" % index)
