extends RefCounted
# Temporary offline mix-test stimuli. No production recordings are stored here.
const RATE := 16000
const LENGTHS := {"step":0.105,"jump":0.23,"land":0.19,"swing1":0.16,"swing2":0.21,
	"swing3":0.28,"impact":0.14,"straw":0.18,"finish":0.31,"select":0.07,
	"confirm":0.22,"pause":0.25,"resume":0.24,"leaves":0.68}
const FREQUENCIES := {"select":660,"confirm":880,"pause":440,"resume":554,"impact":1200,"finish":490}

static func make(key: String, repeat: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	var samples := PackedByteArray()
	var size := int(RATE*float(LENGTHS.get(key,4.0)))
	samples.resize(size*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = key.hash()
	var filtered := 0.0
	var freq: float = {"title":146.75,"forest":110.0,"combat":82.5}.get(key,0)
	for i in size:
		var t := float(i)/RATE
		var x := float(i)/size
		var noise := rng.randf_range(-1,1)
		filtered = lerpf(filtered,noise,0.09)
		var value := 0.0
		if repeat:
			# Distinct, steady bus identification beds for testing crossfades.
			var phase := TAU*t*freq
			value = 0.068*sin(phase)+0.037*sin(phase*2+0.3*sin(TAU*x))+0.024*sin(phase*3)
			value *= 0.73-0.26*cos(TAU*x*(8 if key=="combat" else 1))
			if key=="grove":
				value = filtered*0.26*sin(PI*x)
		elif key in FREQUENCIES:
			var phase: float = TAU*FREQUENCIES[key]*t
			value = (sin(phase)+0.42*sin(phase*2.007)+0.22*sin(phase*3.9))*0.22*exp(-5*x)
			if key in ["impact","finish"]:
				value += (noise*0.52+sin(TAU*t*115)*0.4)*exp(-10*x)
		elif key in ["step","land","straw"]:
			value = (filtered*1.4+0.32*sin(TAU*t*(125-65*x)))*exp(-5*x)
		else:
			value = (filtered*0.92+noise*0.07)*pow(sin(PI*x),2)
		if not repeat:
			value *= minf(1,t*800)*minf(1,(1-x)*20)
		samples.encode_s16(i*2,roundi(clampf(value,-0.95,0.95)*32767))
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	if repeat:
		stream.loop_end = size
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream
