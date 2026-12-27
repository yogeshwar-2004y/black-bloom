extends Node2D
const PAGES = {
	7:[["The kiln keeper’s niche","A moon pearl rests in the wick. Beneath it someone has scratched a list of names."],["Chola Queen","My mother’s name is here. She kept the lamps lit long after the court called this place empty."],["Arulvendan","We’ll take the pearl back to her."]],
	4:[["Keeper of the kilns","All the doors face downhill. We meant to see our children coming home."],["Chola Queen","Who led them out?"],["Keeper of the kilns","A woman in your crown. She taught them the order of the sluices. River, then star, then flower."]],
	5:[["Arulvendan","When the well went black I let my sister drink first. I thought it was only the shadow of a cloud."],["Chola Queen","You’ve been carrying that alone since the coast?"],["Arulvendan","Until this moment."],["Chola Queen","Sit beside me for a little while. I’ll keep watch. And when we bring her the cure, let me meet her."]],
	6:[["Inscription beneath the shrine","Two courts cut one channel. When the sky opens, turn the water into the roots. Never cut a living stem."]],
	12:[["Arulvendan","The star in its chest is opening. Those petals … each vein carries the black stain from our well."],["Chola Queen","Look at the map beneath them. The star struck here. Every spring below this peak feeds your river."],["Arulvendan","The flower draws the poison out. If I take it home, what happens to the water here?"],["Chola Queen","My grandmother’s seal. Our line swore to tend a second bed under the palace. Someone scraped that oath from the court records."],["Arulvendan","Then we’ll carry a seed. Will you come with me, even if they shut the gates?"],["Chola Queen","Give me your hand. I know a way in."],["Beneath the mountain","A second star stirs in the palace cistern."]]
}
const PROMPTS = {4:"Listen to the kiln keeper",5:"Rest with the Queen",6:"Read the hidden channel stone",12:"Examine the Guardian’s heart"}
@onready var w := get_parent()
func _ready() -> void:
	var keeper := preload("res://scripts/chola/actor.gd").new()
	keeper.kind = 2
	keeper.position = Vector2(2925,410)
	keeper.modulate = Color(0.65,1.2,1.3,0.76)
	add_child(keeper)
func focus() -> int:
	var x:float = w.hero.position.x
	if w.guardian.hp.health==0 and w.guardian.age>1.35 and w.zone==8: return 12
	if absf(x-2925)<125: return 4
	if absf(x-6000)<115: return 5
	if absf(x-2690)<100 and w.hero.position.y>365: return 6
	return -1
func read(id:int) -> void:
	w.hero.set_meta("reading",true)
	w.hero.get_node("Figure")._process(0)
	w.talk.begin(PAGES[id].duplicate(true),id)
	get_tree().set_deferred("paused",true)

func _process(_dt:float) -> void:
	if w.guardian.hp.health==0: queue_redraw()

func _draw() -> void:
	if not w.guardian or w.guardian.hp.health>0: return
	var art := preload("res://assets/mountain/detail.png")
	var p:Vector2 = w.guardian.position
	var life := smoothstep(0.35,1.38,w.guardian.age)
	var tint := Color(1.0,1.3+0.2*sin(w.elapsed*3),1.3,life)
	draw_texture_rect_region(art,Rect2(p.x-91,p.y-173,185,178),Rect2(art.get_size()*Vector2(0,0.52),art.get_size()*Vector2(0.51,0.48)),tint)
	for i in 22:
		var t := fposmod(w.elapsed*0.3+i*0.43,1.0)
		draw_circle(p+Vector2(57*sin(6*t+i),-50-145*t),2,Color(0.51,1,0.96,life*sin(PI*t)))
