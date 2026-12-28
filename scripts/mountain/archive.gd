extends RefCounted
# Two generations keep an intact snapshot even if a write is interrupted.
const ANCHORS = {360:[550,0],1080:[480,1],2080:[410,2],3170:[410,3],4350:[410,4],5630:[410,4],5770:[410,5],6880:[410,6],8080:[338,7],9330:[122,8],10000:[122,8]}
const FLAGS = [0,3,4,5,6,7,9,12,1940,6450,7580,10160]
static func path() -> String:
	if OS.get_cmdline_args().has("--script"):
		if not OS.get_cmdline_user_args().has("--archive-test"): return ""
		return OS.get_environment("BB_TEST_ARCHIVE") if OS.has_environment("BB_TEST_ARCHIVE") else "/tmp/bloom61-relaunch"
	return "user://mountain-v1"

static func read_slot(file:String) -> Dictionary:
	if not FileAccess.file_exists(file): return {}
	return decode(FileAccess.get_file_as_string(file))

static func decode(text:String) -> Dictionary:
	var parts := text.split("\n")
	if parts.size()!=2 or parts[0].sha256_text()!=parts[1]: return {}
	var d = JSON.parse_string(parts[0])
	if not d is Dictionary or not d.get("flags") is Array: return {}
	for field in ["version","x","region","hp","base","wind","root","generation"]:
		if typeof(d.get(field))!=TYPE_FLOAT or not is_finite(d[field]) or d[field]!=floor(d[field]): return {}
	var x := int(d.x)
	if d.version!=1 or not ANCHORS.has(x) or d.region!=ANCHORS[x][1] or d.generation<1: return {}
	if d.wind!=3 or d.root!=3 or d.base<100 or d.base>140 or int(d.base)%5!=0: return {}
	var flags := {}
	for key in d.flags:
		if typeof(key)!=TYPE_FLOAT or key!=floor(key) or not FLAGS.has(int(key)): return {}
		flags[int(key)] = true
	if not flags.has(0) or (x>=5630 and not flags.has(9)): return {}
	if flags.has(10160)!=(x==10000) or (flags.has(12) and x!=10000): return {}
	if d.hp<1 or d.hp>d.base+(10 if flags.has(3) else 0): return {}
	return {"point":Vector2(x,ANCHORS[x][0]),"seen":flags,"base":int(d.base),"hp":int(d.hp),"wind":int(d.wind),"root":int(d.root),"generation":int(d.generation)}

static func load_run() -> Dictionary:
	var base := path()
	if base.is_empty(): return {}
	var a := read_slot(base+".0")
	var b := read_slot(base+".1")
	return a if a.get("generation",0)>b.get("generation",0) else b

static func encode(s:Dictionary,seq:int) -> String:
	var x := int(s.point.x)
	var payload := JSON.stringify({"version":1,"generation":seq,"x":x,"region":ANCHORS[x][1],"hp":s.hp,"base":s.base,"wind":s.wind,"root":s.root,"flags":s.seen.keys()})
	return payload+"\n"+payload.sha256_text()

static func store_run(s:Dictionary) -> bool:
	var file := path()
	if file.is_empty(): return true
	var seq := int(load_run().get("generation",0))+1
	var target := file+"."+str(seq%2)
	var out := FileAccess.open(target,FileAccess.WRITE)
	if out==null: return false
	out.store_string(encode(s,seq))
	out.close()
	return read_slot(target).get("generation",0)==seq
