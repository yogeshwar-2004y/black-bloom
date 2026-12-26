extends Node2D
const Actor = preload("res://scripts/chola/actor.gd")
const GOLD = Color("ffcf82")
const INK = Color("101523ed")
@onready var w := get_parent().get_parent()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_dt: float) -> void:
	queue_redraw()

func line(x: float,y: float,s: String,n:=19,c:=Color("fff2d6")) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)

func _draw() -> void:
	if w.zone<0: return
	draw_rect(Rect2(24,22,580,84),INK)
	draw_rect(Rect2(24,22,3,84),GOLD)
	line(44,52,"%s    ·    %d / %d HP    ·    %s" % [w.ZONES[w.zone][1],w.hero.health.health,w.hero.health.max_health,w.quest.TRUST[w.quest.trust]],17,GOLD)
	line(44,86,w.quest.GOALS[w.quest.stage],18,Color.WHITE if w.quest.notice<=0 else GOLD)
	if w.alert or w.resting>0:
		draw_rect(Rect2(1010,22,244,44),INK)
		line(1032,51,w.status_text if w.alert else "Out of sight",18,GOLD)
	if not w.talk.pages.is_empty():
		dialogue()
		return
	var hint := Controls.label("stealth")+"   Hold to sneak   ·   Use leaves and pillars to break sight"
	if w.site>=0:
		hint = Controls.label("interact")+"   "+w.LABELS[w.site]
		if w.site==4 and w.quest.stage!=6: hint = "The upper channel"
		if w.site==5 and w.quest.stage!=8: hint = "The Queen’s seal is needed" if w.quest.stage<8 else (Controls.label("interact")+"   Take the royal road" if not w.door.visible else "The lotus seal yields")
	elif w.hero.stealth.quiet: hint = "Quiet steps"
	draw_rect(Rect2(300,648,680,46),INK)
	draw_string(ThemeDB.fallback_font,Vector2(300,678),hint,HORIZONTAL_ALIGNMENT_CENTER,680,18,GOLD)

func dialogue() -> void:
	var page: Array = w.talk.pages[w.talk.index]
	draw_rect(Rect2(70,488,1140,210),INK)
	draw_rect(Rect2(70,488,1140,2),GOLD)
	var id: int = {"Sentry":0,"Malli":4,"Physician":5,"Chola Queen":3}.get(page[0],-1)
	if id==3:
		var Q = preload("res://scripts/journey/queen.gd")
		draw_texture_rect_region(Q.SHEET,Rect2(124,510,77,170),Q.cell(4))
	elif id>=0: draw_texture_rect_region(Actor.SHEETS[0],Rect2(76,510,170,170),Actor.cell(0,id))
	line(257,523,page[0],22,GOLD)
	draw_multiline_string(ThemeDB.fallback_font,Vector2(257,556),page[1],HORIZONTAL_ALIGNMENT_LEFT,917,19)
	if page.size()>2:
		for i in 2:
			line(258,608+i*25,("›   " if i==w.talk.option else "    ")+page[2][i],18,GOLD if i==w.talk.option else Color.WHITE)
	line(257,678,Controls.dialogue_prompt()+"   Continue     ←   Previous       "+Controls.label("cancel")+"   Leave",16,GOLD)
