extends Node
# All world presentation reads these profiles. Settings volumes stay on the buses.
const PROFILES := [
	{"id":"CHERA_OUTSKIRTS","plate":0,"light":Color("fff2c9"),"mist":0.05,"bed":"grove","music":"forest","gain":0.84,"ambient":0.34,"seconds":3.5,"reveal":Vector2(130,-15)},
	{"id":"RIVER_CROSSING","plate":1,"light":Color("d4f4f1"),"mist":0.12,"bed":"falls","music":"forest","gain":0.55,"ambient":0.55,"seconds":3.5,"reveal":Vector2(155,-30)},
	{"id":"ANCIENT_SHRINE","plate":2,"light":Color("deedca"),"mist":0.16,"bed":"canopy","music":"forest","gain":0.78,"ambient":0.38,"seconds":4.0,"reveal":Vector2(125,-28)},
	{"id":"OUTER_FOREST","plate":3,"light":Color("b8d7c9"),"mist":0.22,"bed":"grove","music":"forest","gain":0.72,"ambient":0.48,"seconds":3.5,"reveal":Vector2(115,-8)},
	{"id":"WILDLIFE_CLEARING","plate":3,"light":Color("c4dfcc"),"mist":0.19,"bed":"grove","music":"forest","gain":0.63,"ambient":0.43,"seconds":3.5,"reveal":Vector2(110,0)},
	{"id":"WINDFRUIT_GROVE","plate":3,"light":Color("c3e9e0"),"mist":0.20,"bed":"canopy","music":"forest","gain":0.82,"ambient":0.36,"seconds":3.5,"reveal":Vector2(110,-30)},
	{"id":"VERTICAL_FOREST","plate":4,"light":Color("cbe6e5"),"mist":0.17,"bed":"canopy","music":"forest","gain":0.67,"ambient":0.48,"seconds":4.0,"reveal":Vector2(106,-62)},
	{"id":"ROOTFRUIT_GROTTO","plate":4,"light":Color("ccdcc5"),"mist":0.27,"bed":"canopy","music":"forest","gain":0.57,"ambient":0.45,"seconds":3.5,"reveal":Vector2(100,-45)},
	{"id":"DEEP_FOREST","plate":4,"light":Color("adbfd6"),"mist":0.32,"bed":"canopy","music":"forest","gain":0.73,"ambient":0.42,"seconds":4.0,"reveal":Vector2(100,-40)},
	{"id":"LOTUS_SANCTUM","plate":5,"light":Color("b5d8dc"),"mist":0.25,"bed":"canopy","music":"forest","gain":0.47,"ambient":0.29,"seconds":4.0,"reveal":Vector2(140,-32)}]
var profile := {}
var index := -1
var light := Color.WHITE
var mist := 0.05
var reveal := Vector2(86,0)
var gain := 0.84
var weight := []
var players: Array[AudioStreamPlayer] = []
var fade: Tween
var bed_key := ""
var slot := 0
var bell := 0.0
@onready var world := get_parent()

func _ready() -> void:
	weight.resize(6)
	weight.fill(0.0)
	weight[0] = 1
	for i in 2:
		var bed := AudioStreamPlayer.new()
		bed.bus = "Ambience"
		bed.add_to_group("zone_audio")
		bed.volume_linear = 0
		add_child(bed)
		players.append(bed)
	enter(0,true)

func enter(next: int, instant := false) -> void:
	if next==index:
		return
	index = clampi(next,0,PROFILES.size()-1)
	profile = PROFILES[index]
	bell = 3.0 if index==2 else 0.0
	if fade:
		fade.kill()
	fade = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	var seconds: float = 0.01 if instant else profile.seconds
	fade.tween_property(self,"light",profile.light,seconds)
	fade.tween_property(self,"mist",profile.mist,seconds)
	fade.tween_property(self,"reveal",profile.reveal,seconds)
	fade.tween_property(self,"gain",profile.gain,seconds)
	for i in 6:
		fade.tween_method(_weight.bind(i),weight[i],1.0 if i==profile.plate else 0.0,seconds)
	if bed_key!=profile.bed:
		bed_key = profile.bed
		slot = 1-slot
		var stream := Soundscape._asset(bed_key,true)
		if players[slot].stream!=stream:
			players[slot].volume_linear = 0
			players[slot].stream = stream
		if not players[slot].playing:
			players[slot].play()
	fade.tween_property(players[slot],"volume_linear",profile.ambient,3.0 if not instant else 0.01)
	fade.tween_property(players[1-slot],"volume_linear",0.0,3.0 if not instant else 0.01)
	fade.finished.connect(func(): players[1-slot].stop(),CONNECT_ONE_SHOT)
	# A shared score continues through exploration boundaries without restarting.
	if Soundscape.current not in ["combat","guardian","corruption"]:
		Soundscape.location(profile.music,4.0)

func _weight(value: float, i: int) -> void:
	weight[i] = value

func _process(delta: float) -> void:
	if index==2:
		bell -= delta
		if bell<=0:
			world.call_at("creak",Vector2(3150,430),0.15)
			bell = randf_range(14,23)
