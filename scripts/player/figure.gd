extends Node2D

const Frames = preload("res://scripts/player/frames.gd")
const PATH := "res://assets/characters/arulvendan/"
const STRIDE := preload(PATH+"stride.png")
const AIR := preload(PATH+"air.png")
const STRIKE := preload(PATH+"strike.png")
const BLADE := preload(PATH+"sword.png")
var phase := 0.0
var attack := 0
var angle := -0.7
var active_progress := -1.0
var pose := "idle"
var sheet: Texture2D = STRIDE
var frame := 12
var grip := Vector2.ZERO
var last_direction := 1.0
var landing := 0.0
var turning := 0.0
var reaction := 0.0
var knock := false
var ready_time := 0.0
var state_time := 0.0
var previous := 0
@onready var player: CharacterBody2D = get_parent()

func face(direction: float) -> void:
	# Mirror only the local horizontal basis around the authored foot pivot.
	var basis := transform
	basis.x.x = signf(direction)*absf(basis.x.x)
	transform = basis

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var library := AnimationLibrary.new()
	var durations := {"IDLE":2.0,"RUN":0.52,"JUMP":0.38,"FALL":0.6}
	for label in durations:
		var clip := Animation.new()
		clip.length = durations[label]
		clip.loop_mode = Animation.LOOP_NONE if label=="JUMP" else Animation.LOOP_LINEAR
		clip.add_track(Animation.TYPE_VALUE)
		clip.track_set_path(0,".:phase")
		clip.track_insert_key(0,0,0.0)
		clip.track_insert_key(0,clip.length,1.0)
		library.add_animation(label,clip)
	$AnimationPlayer.add_animation_library("",library)
	player.state_changed.connect(_play)
	_play(0)

func _play(state: int) -> void:
	if previous==3 and state in [0,1]:
		landing = 0.095
	previous = state
	state_time = 0
	if not attack:
		$AnimationPlayer.play(player.State.keys()[state])

func react(pushed: bool) -> void:
	# Visual hook for a future damage receiver. Never modifies physics.
	knock = pushed
	reaction = 0.24

func _process(delta: float) -> void:
	state_time += delta
	if last_direction != signf(transform.x.x):
		last_direction = signf(transform.x.x)
		turning = 0.09
	turning = maxf(0,turning-delta)
	landing = maxf(0,landing-delta)
	reaction = maxf(0,reaction-delta)
	ready_time = maxf(0,ready_time-delta)
	if attack:
		return
	var speed := absf(player.velocity.x)
	var wave := sin(phase*TAU)
	angle = 0.42+0.035*wave
	if player.dodge.remaining>0:
		angle = -0.35
		_set_frame(AIR,7 if player.dodge.remaining>0.20 else 13,"evade")
	elif reaction>0:
		_set_frame(AIR,10 if knock else (8 if reaction>0.12 else 9),"knockback" if knock else "hurt")
	elif player.has_meta("reading"):
		angle = 0.72+0.04*wave
		_set_frame(STRIDE,12+int(phase*4)%4,"reading")
	elif player.traversal and player.traversal.pose!="":
		var motion: String = player.traversal.pose
		var time: float = player.traversal.clock
		angle = 2.78
		match motion:
			"gust": _set_frame(AIR,1 if time>0.23 else (4 if time>0.10 else 3),motion)
			"spring": _set_frame(AIR,2 if time>0.1 else 3,motion)
			"cling": _set_frame(AIR,13,motion)
			"slide": _set_frame(AIR,6,motion)
	elif player.state==2:
		angle = 2.83
		_set_frame(AIR,1 if state_time<0.045 else (2 if state_time<0.14 else (3 if state_time<0.30 else 4)),"launch" if state_time<0.045 else "ascent")
	elif player.state==3:
		angle = 2.85 if state_time<0.115 else -0.36
		_set_frame(AIR,5 if state_time<0.115 else 6,"descent" if state_time<0.115 else "fall")
	elif player.stealth and player.stealth.quiet:
		angle = -0.32
		$AnimationPlayer.speed_scale = 0.48
		_set_frame(STRIDE,8+int(phase*4)%4 if speed>1 else 9,"cautious")
	elif landing>0:
		angle = -0.2
		_set_frame(AIR,7,"land")
	elif turning>0:
		_set_frame(AIR,13 if turning>0.04 else 14,"turn")
	elif player.state==1:
		angle = -0.46+0.13*wave
		$AnimationPlayer.speed_scale = clampf(speed/280.0,0.48,1.0)
		if speed<156:
			_set_frame(STRIDE,8+int(phase*4)%4,"walk")
		else:
			_set_frame(STRIDE,int(phase*8)%8,"run")
	elif ready_time>0:
		angle = -0.7
		_set_frame(AIR,0,"ready")
	else:
		_set_frame(STRIDE,12+int(phase*4)%4,"breathe" if state_time>0.4 else "idle")
	if player.state!=1:
		$AnimationPlayer.speed_scale = 1

func _set_frame(texture: Texture2D, index: int, label: String) -> void:
	sheet = texture
	frame = index
	pose = label
	queue_redraw()

func strike(index: int, elapsed: float, data: Resource) -> void:
	if not attack:
		$AnimationPlayer.pause()
	attack = index
	var windup: float = [-1.24,0.78,-1.76][index-1]
	var sweep: float = [0.35,-0.48,0.58][index-1]
	active_progress = -1
	var base := (index-1)*4
	if elapsed+0.00001<data.startup:
		var t := smoothstep(0,data.startup,elapsed)
		angle = lerpf(-0.7,windup,t)
		if t>0.7:
			angle = lerpf(windup,[-0.23,0.56,-0.14][index-1],(t-0.7)/0.3)
		_set_frame(STRIKE,base+(int(t>0.28)+int(t>0.64) if index==3 else int(t>0.47)),"windup")
	elif elapsed+0.00001<data.startup+data.active:
		active_progress = maxf(0,(elapsed-data.startup)/data.active)
		angle = lerpf([-0.23,0.56,-0.14][index-1],sweep,active_progress)
		_set_frame(STRIKE,base+2+int(index==3 or active_progress>0.67),"slash")
	else:
		var t := smoothstep(data.startup+data.active,data.duration(),elapsed)
		angle = lerpf(sweep,-0.7,t)
		_set_frame(STRIKE,base+3 if t<0.25 else 12+mini(3,int(t*4)),"recovery")

func end_strike() -> void:
	attack = 0
	active_progress = -1
	ready_time = 0.46
	angle = -0.7
	_play(player.state)

func _draw() -> void:
	if player.is_on_floor():
		draw_set_transform(Vector2(0,1),0,Vector2(1,0.19))
		draw_circle(Vector2.ZERO,23,Color("05091399"))
		draw_set_transform(Vector2.ZERO)
	var mark: Vector4 = Frames.STRIDE[frame] if sheet==STRIDE else (Frames.AIR[frame] if sheet==AIR else Frames.STRIKE[frame])
	var pivot := Vector2(mark.x,mark.y)
	var bounds := Rect2(Vector2(frame%4,floori(frame/4.0))*150,Vector2(150,150))
	var size := Vector2(0.56,0.56)
	# Keep the foot pivot and hand mark on the same eased transform.
	if landing>0 and not attack:
		size.y -= 0.022*sin(PI*landing/0.095)
	if pose=="windup":
		size.y -= 0.012*absf(sin(angle))
	if pose=="slash" and active_progress>=0:
		size.x += 0.012*sin(PI*active_progress)
	if pose in ["breathe","idle"]:
		size.y += sin(phase*TAU)*0.009
	var src := Rect2(bounds.position*sheet.get_size()/600,bounds.size*sheet.get_size()/600)
	if pose=="gust":
		for i in 3:
			draw_arc(Vector2(0,4+i*5),16+i*5,0.15,PI-0.15,24,Color(0.45,1,1,player.traversal.clock*2),1.6,true)
	if pose=="evade":
		for i in [3,2,1]:
			draw_texture_rect_region(sheet,Rect2((bounds.position-pivot)*size-Vector2(12*i,0),bounds.size*size),src,Color(0.48,1,0.92,0.32/i))
	draw_texture_rect_region(sheet,Rect2((bounds.position-pivot)*size,bounds.size*size),src)
	grip = (Vector2(mark.z,mark.w)-pivot)*size
	if active_progress>=0:
		var arc := 1.45 if attack==3 else 0.83
		var tint := Color("ffc674") if attack==3 else Color("afffea")
		for i in 14:
			var a := angle - (1 if attack!=2 else -1)*arc*(i+1)/14.0
			draw_line(grip+Vector2.from_angle(a)*19,grip+Vector2.from_angle(a)*47,Color(tint,(14-i)*0.028),4,true)
	draw_set_transform(grip,angle)
	draw_texture_rect(BLADE,Rect2(-7,-9,54,18),false)
	draw_set_transform(Vector2.ZERO)
