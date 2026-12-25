extends Node2D

var phase := 0.0:
	set(value):
		phase = value
		queue_redraw()

func _ready() -> void:
	var library := AnimationLibrary.new()
	var durations := {"IDLE":2.0, "RUN":0.52, "JUMP":0.38, "FALL":0.6}
	for name_key in durations:
		var clip := Animation.new()
		clip.length = durations[name_key]
		clip.loop_mode = Animation.LOOP_NONE if name_key == "JUMP" else Animation.LOOP_LINEAR
		clip.add_track(Animation.TYPE_VALUE)
		clip.track_set_path(0, ".:phase")
		clip.track_insert_key(0, 0, 0.0)
		clip.track_insert_key(0, clip.length, TAU)
		library.add_animation(name_key, clip)
	$AnimationPlayer.add_animation_library("", library)
	get_parent().state_changed.connect(_play)
	_play(0)

func _play(state: int) -> void:
	$AnimationPlayer.play(get_parent().State.keys()[state])
	queue_redraw()

func _draw() -> void:
	var pose: String = get_parent().State.keys()[get_parent().state]
	var run := pose == "RUN"
	var air := pose in ["JUMP","FALL"]
	var wave := sin(phase)
	var lift := absf(wave)*4 if run else wave*1.5
	var gold := Color("ffcf68")
	var skin := Color("dc8050")
	var robe := Color("fff0ba")
	var ink := Color("21162b")
	var red := Color("fc4837")
	var hip := Vector2(0,-29-lift)
	var neck := hip + Vector2(6 if run else 0,-25)
	for side in [-1,1]:
		var stride: float = side * (wave*20 if run else 7)
		var foot := Vector2(stride,-4-maxf(0,side*cos(phase)*12) if run else -4)
		if air:
			foot = Vector2(side*14,-23 if side == (1 if pose=="JUMP" else -1) else -6)
		var knee := (hip+foot)/2 + Vector2(7,0)
		draw_polyline([hip,knee,foot,foot+Vector2(5,0)],skin.darkened(0.3 if side<0 else 0),7,true)
		draw_polyline([hip,knee],robe.darkened(0.32 if side<0 else 0),13,true)
		var hand := neck + Vector2(-stride,22 if not air else -5)
		draw_polyline([neck,neck+Vector2(-stride,10),hand],skin,6,true)
		draw_circle(hand,3,gold)
	draw_line(hip,neck,ink,20)
	draw_line(hip+Vector2(6,0),neck-Vector2(7,0),robe,6)
	draw_line(hip-Vector2(11,0),hip+Vector2(11,0),gold,5)
	var head := neck-Vector2(0,11)
	draw_circle(head,13,ink)
	draw_circle(head+Vector2(-8,-12),7,ink)
	draw_circle(head+Vector2(4,2),9,skin)
	draw_line(head+Vector2(-11,-4),head+Vector2(13,-6),gold,4)
	draw_line(head+Vector2(7,0),head+Vector2(11,0),ink,2)
	draw_circle(head+Vector2(-5,5),3,gold)
	var tail := neck + Vector2(-52 if run or air else -32,(-13 if pose=="FALL" else 10)+wave*6)
	draw_colored_polygon([neck,tail.lerp(neck,0.5)+Vector2(0,-7),tail,tail+Vector2(6,9),neck+Vector2(0,7)],red)
	draw_line(neck-Vector2(11,0),neck+Vector2(11,1),red,8)
