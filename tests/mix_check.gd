extends SceneTree

# Real-time test. Can also run by absolute script path against an exported pack.
var audio: Node
var taps := {}
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func verify(label: String, ok: bool, detail: Variant = "") -> void:
	print(label, " PASS " if ok else " FAIL ", detail)
	if not ok:
		failures += 1

func wait(seconds: float) -> void:
	await create_timer(seconds,true).timeout

func reset() -> void:
	for tap in taps.values():
		tap.clear_buffer()

func peak(bus: String) -> float:
	var tap: AudioEffectCapture = taps[bus]
	var high := 0.0
	for frame in tap.get_buffer(tap.get_frames_available()):
		high = maxf(high,maxf(absf(frame.x),absf(frame.y)))
	return high

func run() -> void:
	audio = root.get_node("Soundscape")
	for bus in audio.BUSES:
		var tap := AudioEffectCapture.new()
		tap.buffer_length = 4.0
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus),tap)
		taps[bus] = tap
	var lengths := {"title":64.0,"forest":90.0,"guardian":80.0,"corruption":63.529,"combat":68.571}
	var scenes := ["main/title","levels/phase_1_test_level","levels/phase_3_boss_arena","levels/phase_2_combat_test"]
	for theme in lengths:
		reset()
		if theme=="corruption":
			current_scene.get_node("Creature/Hurtbox").take_damage(85,1,Vector2.ZERO,0)
		else:
			change_scene_to_file("res://scenes/%s.tscn" % scenes.pop_front())
			await scene_changed
		await wait(2.25)
		var player: AudioStreamPlayer = audio.tracks[theme]
		var duration := player.stream.get_length()
		var level := peak("Master")
		verify(theme,player.playing and absf(duration-lengths[theme])<0.01 and level>0.005 and level<1,[duration,level])
		for other in audio.tracks:
			verify("solo "+other,audio.tracks[other].playing==(other==theme))
		player.seek(duration-0.30)
		await wait(0.15)
		reset()
		await wait(0.35)
		var music: AudioEffectCapture = taps.Music
		var count := music.get_frames_available()
		var gap := 0
		var longest := 0
		for sample in music.get_buffer(count):
			gap = gap+1 if sample.length_squared()<0.00000001 else 0
			longest = maxi(gap,longest)
		var pos := player.get_playback_position()
		verify("wrap "+theme,player.playing and pos>0 and pos<0.8 and count>AudioServer.get_mix_rate()*0.25 and longest<AudioServer.get_mix_rate()*0.005 and peak("Master")>0.005,[pos,longest])
		if theme=="forest":
			verify("ambience",peak("Ambience")>0.001)
			var stream := player.get_stream_playback()
			current_scene.get_node("Pause")._toggle()
			await wait(0.30)
			current_scene.get_node("Pause")._toggle()
			verify("resume",stream==player.get_stream_playback() and player.get_playback_position()>pos)
	reset()
	for delay in [0.20,0.40,0.80]:
		Input.action_press("attack")
		var event := InputEventAction.new()
		event.action = "attack"
		event.pressed = true
		Input.parse_input_event(event)
		await wait(0.04)
		event.pressed = false
		Input.parse_input_event(event)
		Input.action_release("attack")
		await wait(delay-0.04)
	var hp: int = current_scene.get_node("Dummy/Hurtbox").health
	var mix := peak("Master")
	var sfx := peak("SFX")
	var music_peak := peak("Music")
	verify("combo mix",hp==66 and mix<1 and sfx>0.01 and music_peak>0.005,[hp,mix,sfx,music_peak])
	audio.volumes[1]=0.0
	audio.apply_mix()
	await wait(0.2)
	reset()
	audio.play("impact")
	await wait(0.25)
	verify("muted music with effects",AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) and peak("Master")>0.05)
	audio.volumes[1]=0.45
	audio.volumes[2]=0.0
	audio.volumes[3]=0.0
	audio.apply_mix()
	await wait(0.2)
	reset()
	audio.play("impact")
	await wait(0.25)
	verify("muted effects with music",AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")) and peak("Master")>0.005)
	change_scene_to_file("res://scenes/levels/phase_4_living_forest.tscn")
	await scene_changed
	audio.volumes[3]=0.35
	audio.apply_mix()
	current_scene.hero.position = Vector2(1640,475)
	await wait(2.35)
	reset()
	await wait(0.50)
	var river := peak("Ambience")
	var total := peak("Master")
	verify("river mix",river>0.001 and total<1 and audio.tracks.forest.playing,[river,total])
	current_scene.process_mode = Node.PROCESS_MODE_DISABLED
	for source in current_scene.beds+current_scene.voices+current_scene.zones.players:
		source.stop()
	audio.silence()
	await wait(0.2)
	quit(failures)
