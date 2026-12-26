extends Node2D
const ART = preload("res://assets/journey/relics.png")
var active := false
var escaped := false
var age := 0.0
var wave := 0
var next := 5.0
var hit := 0.0
var avoided := 0
var blocked := 0
var warning := ""
@onready var w := get_parent()

func begin() -> void:
	active = true
	w.reveal(3.1)
	w.ship.roll = 0.065
	w.ship.damage = 1
	Soundscape.location("maw",3.2)

func _physics_process(dt: float) -> void:
	if not active: return
	age += dt
	hit = maxf(0,hit-dt)
	position = w.ship.position
	if age<1.7: warning = "Queen   ·   The birds have gone quiet."
	elif age<3.3: warning = "Queen   ·   Look below the keel!"
	elif next-age<0.83: warning = "Queen   ·   My shield!" if wave==2 else w.jump_prompt()+"   Jump the crest!"
	else: warning = "The Conch Crown    ·    Wave %d / 5" % mini(5,wave+1)
	if age>=2.4 and age-dt<2.4:
		Soundscape.play("roar",0.48)
		Haptics.pulse("alarm")
	if wave==2 and next-age<0.55: w.queen.ward = 1
	if age>=next and wave<5:
		w.ship.roll = 0.07
		hit = 0.48
		Soundscape.play("crack",0.36)
		if wave==2:
			blocked += 1
			Soundscape.play("gift")
		elif w.hero.position.y<position.y-42 or w.hero.dodge.safe:
			avoided += 1
		else:
			w.ship.damage += 1
			w.hero.health.take_damage(28,1,position,30)
			if w.ship.damage>=4: w.retry_sea()
		wave += 1
		next += 2.45
	if wave==5 and age>=next-0.8:
		active = false
		escaped = true
		warning = ""
		Soundscape.location("sail",3)
		Soundscape.play("release",0.45)
	queue_redraw()

func _draw() -> void:
	if not active: return
	var crest := smoothstep(1.7,3.4,age)*(1-smoothstep(14.9,16.4,age))
	var x := 86+crest*231+sin(age*2)*23
	var y := 10-373*crest+sin(age*3)*22
	draw_texture_rect_region(ART,Rect2(x,y,365,390),w.region(0),Color(0.25+0.75*crest,0.4+0.6*crest,0.58+0.42*crest,0.6+0.4*crest))
	if wave<5 and next-age<0.9:
		var p := 374+(next-age)*220
		for i in 12:
			draw_arc(Vector2(p+i*4,40),83+i*3,PI,TAU,36,Color(0.52,0.93,1,0.55),3,true)
	if hit>0:
		for i in 27:
			draw_arc(Vector2(i*15,39),32+sin(i)*14,PI,TAU,18,Color(0.63,0.96,1,hit),6,true)
