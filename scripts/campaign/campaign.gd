extends Node

const Archive = preload("res://scripts/mountain/archive.gd")
const PathData = preload("res://scripts/wood/path.gd")
const Story = preload("res://scripts/journey/story.gd")
const ROUTE = ["well","forest","sanctum","road","court","voyage","mountain","bed"]
const SCENES = {
	"well":"res://scenes/main/departure.tscn",
	"forest":"res://scenes/levels/phase_4_living_forest.tscn",
	"sanctum":"res://scenes/levels/phase_3_boss_arena.tscn",
	"road":"res://scenes/main/departure.tscn",
	"court":"res://scenes/levels/chola.tscn",
	"voyage":"res://scenes/levels/expedition.tscn",
	"mountain":"res://scenes/levels/mountain.tscn",
	"bed":"res://scenes/levels/other_bed.tscn"
}
const SLOTS = [1,2,3]
const LEGACY = 4
var prefix := "user://campaign-v1-"
var active := 0
var state := {}
var failed := false
var moving := false

func _ready() -> void:
	get_tree().scene_changed.connect(func(): moving = false)

func _process(delta:float) -> void:
	if active and not moving:
		state.seconds += delta

func leave() -> void:
	active = 0
	state = {}
	moving = false
	failed = false
	for key in ["forest_run","retry6","voyage"]:
		if get_tree().has_meta(key): get_tree().remove_meta(key)

func fresh() -> Dictionary:
	return {"schema":1,"generation":0,"seconds":0.0,"place":"well","lamp":-1,
		"picked":[],"stage":0,"boat":0,"talks":[],"archive":"","imported":false}

func file(slot:int,side:int) -> String:
	return prefix+str(slot)+"."+str(side)

func occupied(slot:int) -> bool:
	return FileAccess.file_exists(file(slot,0)) or FileAccess.file_exists(file(slot,1))

func integer(n:Variant,lo:int,hi:int) -> bool:
	return typeof(n) in [TYPE_INT,TYPE_FLOAT] and is_finite(n) and n==floor(n) and n>=lo and n<=hi

func valid(d:Dictionary) -> bool:
	if not d.has_all(fresh().keys()) or d.schema!=1 or not d.place is String or not ROUTE.has(d.place): return false
	if not integer(d.generation,1,9007199254740991) or typeof(d.seconds) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(d.seconds) or d.seconds<0: return false
	if not integer(d.lamp,-1,PathData.LAMPS.size()-1) or not integer(d.stage,0,9) or not integer(d.boat,0,10900): return false
	if not d.picked is Array or not d.talks is Array or not d.archive is String or not d.imported is bool: return false
	var unique := {}
	for id in d.picked:
		if not integer(id,0,9) or unique.has(int(id)): return false
		unique[int(id)] = true
	for key in d.talks:
		if not key is String or not Story.PAGES.has(key) or unique.has(key): return false
		unique[key] = true
	if d.place=="bed":
		if not integer(d.get("bed"),0,7): return false
		if not Archive.decode(d.archive).get("seen",{}).has(12): return false
	elif d.has("bed"): return false
	if d.imported: return d.place in ["mountain","bed"] and not Archive.decode(d.archive).is_empty()
	var step := ROUTE.find(d.place)
	if step==0 and (d.lamp!=-1 or d.picked): return false
	if (step>=2 or d.lamp>=3) and not unique.has_all([0,1,2]): return false
	if (step>=2 or d.lamp>=6) and not unique.has_all([3,4,5]): return false
	if (step<4 and d.stage!=0) or (step>=5 and d.stage!=9): return false
	if step<5 and (d.boat!=0 or d.talks): return false
	if not [0,7360,10830,10900].has(int(d.boat)): return false
	if d.boat>0 and not unique.has_all(["departure","wood"]): return false
	if unique.has("wood") and not unique.has("departure"): return false
	if unique.has("shore")!=(d.boat==10900) or (unique.has("gate") and not unique.has("shore")): return false
	if step>=6 and not unique.has("gate"): return false
	return d.archive=="" or (step>=6 and not Archive.decode(d.archive).is_empty())

func read(path:String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var parts := FileAccess.get_file_as_string(path).split("\n")
	if parts.size()!=2 or parts[0].sha256_text()!=parts[1]: return {}
	var d = JSON.parse_string(parts[0])
	if not d is Dictionary or not valid(d): return {}
	for key in ["lamp","stage","boat","generation"]: d[key] = int(d[key])
	if d.has("bed"): d.bed = int(d.bed)
	d.picked = d.picked.map(func(id): return int(id))
	return d

func load_slot(slot:int) -> Dictionary:
	var a := read(file(slot,0))
	var b := read(file(slot,1))
	if a or b: return a if a.get("generation",0)>b.get("generation",0) else b
	if slot==LEGACY:
		var run := Archive.load_run()
		if run:
			var d := fresh()
			d.place = "mountain"
			d.imported = true
			d.archive = Archive.encode(run,run.generation)
			return d
	return {}

func available() -> Array:
	var result := []
	for slot in SLOTS+[LEGACY]:
		if load_slot(slot): result.append(slot)
	return result

func describe(d:Dictionary) -> String:
	var label:String = {"well":"Chera well","forest":"Chera outskirts","sanctum":"Lotus Sanctum",
		"road":"Chola road","court":"Chola palace","voyage":"Royal road","mountain":"Mountain gate","bed":"Return road"}[d.place]
	if d.place=="forest" and d.lamp>=0:
		label = PathData.NAMES[PathData.STARTS.bsearch(int(PathData.LAMPS[d.lamp].x),false)-1]
	if d.place=="court":
		label = ["Border road","Tiger gate","Garland market","Outer fort","Royal gardens","Palace gate","Garden cistern","Hall of lamps","Lotus passage","Lotus gate"][d.stage]
	if d.place=="voyage":
		label = {0:"Royal road",7360:"Pearl coast",10830:"Unknown shore",10900:"Mountain road"}[d.boat]
	if d.place=="bed":
		label = ["Return road","Lotus passage","Counterweight","Far bank","Root chamber","Upper outlet","Living channel","The way home"][d.bed]
	elif d.archive:
		var run := Archive.decode(d.archive)
		label = "Dawn at the summit" if run.seen.has(12) else ["Buried seal","Forgotten Pass","Abandoned village","Waterfall ravine","Ancient temple","Sacred forest","Ruined fortress","Cursed mountain","Mountain Sanctum"][Archive.ANCHORS[int(run.point.x)][1]]
	var time := "%02d:%02d" % [int(d.seconds/3600),int(d.seconds/60)%60]
	return label+"   ·   "+(time+" since import" if d.imported else time)

func save() -> bool:
	if not active: return false
	var previous := load_slot(active)
	if int(previous.get("generation",0))!=state.generation:
		failed = true
		return false
	var next := state.duplicate(true)
	next.generation += 1
	failed = true
	if not valid(next): return false
	var line := JSON.stringify(next)
	var target := file(active,next.generation%2)
	var out := FileAccess.open(target+".tmp",FileAccess.WRITE)
	if not out: return false
	out.store_string(line+"\n"+line.sha256_text())
	out.close()
	if read(target+".tmp").get("generation",0)!=next.generation: return false
	if DirAccess.rename_absolute(target+".tmp",target)!=OK: return false
	state.generation = next.generation
	failed = false
	return true

func begin(slot:int,confirmed:=false) -> bool:
	if moving or not SLOTS.has(slot) or (occupied(slot) and not confirmed): return false
	leave()
	active = slot
	state = fresh()
	state.generation = load_slot(slot).get("generation",0)
	if not save():
		leave()
		return false
	return launch()

func resume(slot:int) -> bool:
	if moving or not (SLOTS+[LEGACY]).has(slot): return false
	var run := load_slot(slot)
	if not run: return false
	leave()
	active = slot
	state = run
	return launch()

func advance(expected:String) -> bool:
	if not active or moving or state.place!=expected or expected in ["mountain","bed"]: return false
	state.place = ROUTE[ROUTE.find(expected)+1]
	if not save():
		state.place = expected
		return false
	return launch()

func launch() -> bool:
	var bonus := 0
	for id in state.picked:
		if id>=6: bonus += 1
	if state.place in ["sanctum","court","voyage","mountain","bed"]:
		get_tree().set_meta("forest_run",Vector3i(3,3,bonus))
	moving = true
	get_tree().paused = false
	var err := get_tree().change_scene_to_file(SCENES[state.place])
	if err!=OK:
		moving = false
		failed = true
		return false
	return true

# Only the completed stone palm exchange can leave the dawn archive.
func take_return_road() -> bool:
	if not active or moving or state.place!="mountain": return false
	if not Archive.decode(state.archive).get("seen",{}).has(12): return false
	state.place = "bed"
	state.bed = 0
	if not save():
		state.erase("bed")
		state.place = "mountain"
		return false
	return launch()

func restore_channel(expected:int) -> bool:
	if not active or moving or state.place!="bed" or state.bed!=expected or expected>=7: return false
	state.bed += 1
	if save(): return true
	state.bed = expected
	return false
