extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var audio = root.get_node("Soundscape")
	audio.prepare_journey()
	var bad := 0
	var size: int = audio.tracks.size()
	audio.prepare_journey()
	if size!=audio.tracks.size(): bad += 1
	var tap := AudioEffectCapture.new()
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"),tap)
	for track in ["departure","highway","wild","crossing","strand","sail","maw","refuge","ascent","summit"]:
		audio.location(track,0.2)
		await create_timer(0.33).timeout
		var p = audio.tracks[track]
		p.seek(p.stream.get_length()-0.12)
		tap.clear_buffer()
		await create_timer(0.22).timeout
		var peak := 0.0
		for s in tap.get_buffer(tap.get_frames_available()):
			peak = maxf(peak,s.length())
		var ok: bool = peak>0.001 and p.playing and p.get_playback_position()<1 and audio.tracks.values().filter(func(v):return v.playing).size()==1
		if not ok: bad += 1
		print(track," PASS " if ok else " FAIL ",p.stream.get_length()," peak ",peak)
	audio.silence()
	await create_timer(0.22).timeout
	quit(bad)
