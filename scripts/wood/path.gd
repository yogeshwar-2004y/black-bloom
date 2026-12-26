extends RefCounted
const RUNS := [
	[-40,-1300,130,"limit"],[0,540,765,"ground"],[765,510,485,"ground"],
	[1250,510,280,"rope_bridge"],[1530,480,238,"log"],[1880,439,114,"moss"],
	[2105,501,119,"moss"],[2354,490,203,"broken_bridge"],[2670,526,675,"ground"],
	[3345,494,320,"ground"],[3665,526,555,"ground"],[4220,526,1290,"ground"],
	[5510,366,481,"cliff"],[6080,296,153,"moving"],[6370,230,127,"crumble"],
	[6625,282,100,"branch"],[6840,350,480,"ground"],[7320,350,113,"cap"],
	[7500,118,310,"root_bridge"],[7960,-180,540,"ground"],[8230,-415,155,"branch"],
	[8500,-452,491,"wall"],[9150,-513,118,"moss"],[9430,-580,149,"branch"],
	[9710,-555,990,"ground"],[10600,-1400,120,"limit"],
	# Optional upper routes
	[1585,400,110,"branch"],[1735,322,135,"suspension_bridge"],
	[3840,443,126,"root"],[4000,369,160,"branch"],[4170,302,122,"moss"],
	[7080,198,128,"branch"],[6910,74,125,"moss"],
	[8740,-595,98,"root"],[8880,-720,120,"branch"],
	[3630,443,210,"stone_bridge"],[1240,620,160,"dock"],[2660,620,110,"dock"],
	[1660,322,75,"root"],[1870,322,90,"root"],[7465,118,35,"root"],[7810,118,45,"root"]]
const FRUITS := [Vector2(3050,466),Vector2(3500,434),Vector2(4050,313),
	Vector2(5710,306),Vector2(6430,176),Vector2(7110,290)]
const SEEDS := [Vector2(1800,264),Vector2(4230,242),Vector2(6970,16),Vector2(8940,-780)]
const LAMPS := [Vector2(1150,510),Vector2(2870,526),Vector2(4420,526),Vector2(5850,366),Vector2(7010,350),Vector2(8100,-180),Vector2(8660,-452),Vector2(9950,-555)]
const VINE := Vector2(7840,120)
const EXIT := Vector2(10360,-555)
const NAMES := ["Chera Outskirts","River Crossing","Ancient Shrine","Outer Dark Forest","Stalker Clearing","Windfruit Grove","Vertical Forest","Rootfruit Grotto","Deep Forest","Lotus Sanctum"]
const STARTS := [0,1140,2670,3750,4430,5300,5960,6860,7980,9860]
