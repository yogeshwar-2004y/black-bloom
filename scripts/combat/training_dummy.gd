extends Node2D

@onready var receiver := $Hurtbox
@onready var anchor := position
var speed := 0.0
var flash := 0.0
var damage := 0
var direction := 1.0

func _ready() -> void:
	receiver.damage_received.connect(_react)

func _react(amount: int, facing: float, _source: Vector2, impulse: float) -> void:
	damage = amount
	direction = facing
	speed = impulse*facing
	flash = 0.36
	queue_redraw()

func _physics_process(delta: float) -> void:
	if flash <= 0 and speed == 0:
		return
	flash = maxf(0,flash-delta)
	speed += ((anchor.x-position.x)*290 - speed*23)*delta
	position.x += speed*delta
	if absf(speed)<0.1 and absf(position.x-anchor.x)<0.1:
		position = anchor
		speed = 0
	queue_redraw()

func _draw() -> void:
	var wood := Color("975333")
	var straw := Color.WHITE if flash > 0.24 else Color("e6ab5d")
	var center := Vector2(0,-43)
	draw_rect(Rect2(-23,-7,46,7),wood)
	draw_rect(Rect2(-6,-76,12,72),wood)
	draw_line(Vector2(-28,-54),Vector2(28,-54),wood,9)
	draw_circle(Vector2(0,-72),12,straw)
	draw_rect(Rect2(-12,-75,24,5),Color("ac3237"))
	draw_circle(center,19,straw)
	draw_circle(center,13,Color("aa3033"))
	draw_circle(center,7,straw)
	draw_circle(center,3,wood)
	draw_rect(Rect2(-55,-129,110,36),Color("091625"))
	draw_rect(Rect2(-50,-101,100.0*receiver.health/receiver.max_health,4),Color("ff835e"))
	draw_string(ThemeDB.fallback_font,Vector2(-55,-107),"%d HP" % receiver.health,HORIZONTAL_ALIGNMENT_CENTER,110,16)
	if flash > 0:
		var t := 1-flash/0.36
		var tint := Color(1,0.87,0.43,1-t)
		draw_string(ThemeDB.fallback_font,Vector2(direction*28,-65-t*32),"−%d"%damage,HORIZONTAL_ALIGNMENT_CENTER,48,21,tint)
		for i in 10:
			var ray := Vector2.from_angle(i*TAU/10)
			var radius := 7+t*(44+damage)
			draw_line(center+ray*radius,center+ray*(radius+12),tint,3,true)
		draw_circle(center,22*(1-t),Color(1,1,0.85,(1-t)*0.8))
