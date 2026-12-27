extends RefCounted
const SHEETS = [preload("res://assets/mountain/wolf_motion.png"),preload("res://assets/mountain/stone_motion.png"),preload("res://assets/mountain/heart_motion.png"),preload("res://assets/mountain/queen_motion.png")]
const SCALES = [
	[1.0,0.97,0.88,0.85,0.79,0.81,0.93,0.48],
	[1.0,0.97,1.05,0.85,0.9,1.0,0.94,0.65],
	[1.0,1.04,0.97,1.0,0.83,1.03,0.91,0.66],
	[1.0,1.0,0.98,1.02,0.95,0.82,1.0,1.0]
]
# Bounds measured in preview coordinates. The lower edge is the contact pivot.
const BOUNDS = [
	[[2,33,134,123],[137,33,269,123],[272,36,404,115],[407,20,539,105],[2,181,133,254],[137,170,267,254],[273,163,391,254],[406,207,539,255]],
	[[7,4,130,133],[140,11,267,133],[282,2,399,133],[407,24,538,133],[7,151,133,267],[140,138,267,267],[274,146,401,268],[407,181,539,266]],
	[[6,0,127,133],[138,136,261,268],[136,0,269,133],[274,0,402,133],[407,15,538,133],[2,136,133,268],[269,151,403,268],[406,173,539,268]],
	[[16,2,120,133],[154,2,230,133],[274,3,399,131],[429,2,511,133],[8,137,120,259],[138,170,265,268],[290,137,384,268],[408,138,538,268]]
]
static func region(kind:int,index:int) -> Rect2:
	var a:Array = BOUNDS[kind][index]
	var scale:float = SHEETS[kind].get_width()/540.0
	return Rect2(a[0]*scale,a[1]*scale,(a[2]-a[0])*scale,(a[3]-a[1])*scale)
