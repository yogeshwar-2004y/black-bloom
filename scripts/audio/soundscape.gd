extends Node

signal cue_played(cue: String)
const BUSES := ["Master","Music","SFX","Ambience"]
const THEMES := ["title","forest","combat","guardian","corruption"]
const CUES := ["step","jump","land","swing1","swing2","swing3","impact","straw","finish","select","confirm","pause","resume","leaves","alert","lunge","wound","wither","awaken","slam","bark","rupture","release","evade","windfruit","rootfruit","lamp","gift","twig","creak"]
const FADE_SECONDS := 2.0
const PATHS := {
	"falls":"ambience/falls", "canopy":"ambience/canopy",
	"guardian":"music/guardian", "corruption":"music/corruption",
	"title":"music/main_menu_theme", "forest":"music/forest_exploration",
	"combat":"music/combat_theme", "grove":"ambience/forest_ambience",
	"step":"sfx/footsteps", "land":"sfx/landing", "impact":"sfx/sword_impact",
	"swing1":"sfx/sword_swing_1", "swing2":"sfx/sword_swing_2", "swing3":"sfx/sword_swing_3",
	"select":"sfx/menu_select", "confirm":"sfx/menu_confirm"
}
var volumes := [0.80,0.45,0.70,0.35]
var tracks := {}
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var current := ""
var transition: Tween
var ambient: AudioStreamPlayer
var settings_path := "user://mix.cfg"
var next_voice := 0
var leaf_delay := 5.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	for channel in BUSES:
		if AudioServer.get_bus_index(channel) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,channel)
	var cut := AudioEffectHighPassFilter.new()
	cut.cutoff_hz = 88
	cut.resonance = 0.1
	cut.db = AudioEffectFilter.FILTER_12DB
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"),cut)
	AudioServer.add_bus_effect(0,AudioEffectHardLimiter.new())
	if OS.get_cmdline_args().has("--script"):
		settings_path = "/tmp/blackbloom-test-mix.cfg"
	else:
		read_mix()
	apply_mix()
	for theme in THEMES:
		var player := _voice("Music")
		player.stream = _asset(theme,true)
		player.volume_linear = 0
		tracks[theme] = player
	ambient = _voice("Ambience")
	ambient.stream = _asset("grove",true)
	ambient.volume_linear = 0
	for cue in CUES:
		sounds[cue] = _asset(cue,false)
	for i in 8:
		voices.append(_voice("SFX"))

func _asset(key: String, repeat: bool) -> AudioStreamOggVorbis:
	var path := "res://assets/audio/%s.ogg" % PATHS.get(key,"sfx/"+key)
	var asset := load(path) as AudioStreamOggVorbis
	asset.loop = repeat
	asset.loop_offset = 0
	return asset

func _voice(channel: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = channel
	add_child(player)
	return player

func read_mix() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(settings_path)==OK:
		for i in BUSES.size():
			volumes[i] = clampf(cfg.get_value("mix",BUSES[i],volumes[i]),0,1)
		Haptics.intensity = clampf(cfg.get_value("mix","strength",0.8),0,1)

func apply_mix(save := false) -> void:
	var cfg := ConfigFile.new()
	for i in BUSES.size():
		var bus := AudioServer.get_bus_index(BUSES[i])
		AudioServer.set_bus_mute(bus,volumes[i]<=0.001)
		AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(volumes[i],0.0001)))
		cfg.set_value("mix",BUSES[i],volumes[i])
	if save:
		cfg.set_value("mix","strength",Haptics.intensity)
		if cfg.save(settings_path)!=OK:
			push_warning("Audio settings could not be saved")

func prepare_kingdom() -> void:
	if tracks.has("road"):
		return
	for key in ["road","market","fort","garden","court","secret"]:
		var p := _voice("Music")
		p.stream = load("res://assets/audio/chola/"+key+".ogg")
		p.stream.loop = true
		p.volume_linear = 0
		tracks[key] = p
	sounds.horn = load("res://assets/audio/chola/horn.ogg")

func prepare_journey() -> void:
	if tracks.has("departure"): return
	for key in ["departure","highway","wild","crossing","strand","sail","maw","refuge","ascent","summit"]:
		var p := _voice("Music")
		p.stream = load("res://assets/audio/journey/"+key+".ogg")
		p.stream.loop = true
		p.volume_linear = 0
		tracks[key] = p
	for cue in ["roar","crack"]:
		sounds[cue] = load("res://assets/audio/journey/"+cue+".ogg")

func location(theme: String, seconds := FADE_SECONDS) -> void:
	if theme==current:
		return
	current = theme
	if transition:
		transition.kill()
	transition = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for key in tracks:
		var p: AudioStreamPlayer = tracks[key]
		if key == theme and not p.playing:
			p.play()
		transition.tween_property(p,"volume_linear",1.0 if key==theme else 0.0,seconds)
	if theme in THEMES and theme!="title" and not ambient.playing:
		ambient.play()
	transition.tween_property(ambient,"volume_linear",0.0 if theme=="title" or theme not in THEMES else 1.0,seconds)
	transition.finished.connect(_settled)

func _settled() -> void:
	for key in tracks:
		if key!=current:
			tracks[key].stop()
	if current=="title" or current not in THEMES:
		ambient.stop()

func _process(delta: float) -> void:
	if get_tree().paused or current=="title" or current not in THEMES:
		return
	leaf_delay -= delta
	if leaf_delay <= 0:
		play("leaves",0.25)
		leaf_delay = randf_range(6,14)

func play(key: String, gain := 0.72) -> void:
	var p := voices[next_voice]
	next_voice = (next_voice+1)%voices.size()
	p.stop()
	p.stream = sounds[key]
	p.pitch_scale = randf_range(0.95,1.05)
	p.volume_linear = gain*randf_range(0.86,1)
	p.play()
	cue_played.emit(key)

func silence() -> void:
	if transition:
		transition.kill()
	set_process(false)
	for channel in get_children():
		if channel is AudioStreamPlayer:
			channel.stop()

var closing := false

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		close_game()

func close_game() -> void:
	if closing:
		return
	closing = true
	Haptics.stop()
	silence()
	# Let the mixer drain its final playback references before the window closes.
	await get_tree().create_timer(0.15,true).timeout
	get_tree().quit()

func prepare_mountain() -> void:
	prepare_journey()
	prepare_kingdom()
	if tracks.has("heights"): return
	for key in ["heights","heart"]:
		var p := _voice("Music")
		p.stream = load("res://assets/audio/mountain/"+key+".ogg")
		p.stream.loop = true
		p.volume_linear = 0
		tracks[key] = p
	for cue in ["grind","toll"]:
		sounds[cue] = load("res://assets/audio/mountain/"+cue+".ogg")
