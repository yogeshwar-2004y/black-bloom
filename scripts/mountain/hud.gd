extends "res://scripts/chola/hud.gd"
func _draw() -> void:
	if w.zone<0: return
	if w.save_error: line(44,109,"Save failed · Session only",18,Color.ORANGE)
	draw_rect(Rect2(26,32,395,50),INK)
	line(44,64,"%s   ·   %d HP" % [w.ZONES[w.zone][1],w.hero.health.health],19,GOLD)
	if not w.talk.pages.is_empty():
		if w.talk.milestone==13: draw_texture_rect(preload("res://assets/bed/palm.png"),Rect2(0,-40,1280,720),false)
		dialogue()
		return
	if w.hint!="":
		draw_rect(Rect2(245,642,790,48),INK)
		draw_string(ThemeDB.fallback_font,Vector2(245,673),w.hint,HORIZONTAL_ALIGNMENT_CENTER,790,19,GOLD)
	var g = w.guardian
	if g and g.state not in [g.IDLE,g.DEATH]:
		draw_rect(Rect2(454,32,788,64),INK)
		line(469,61,"Ancient Mountain Guardian    /    "+g.TITLES[g.phase-1],20,GOLD)
		draw_rect(Rect2(470,74,752.0*g.hp.health/g.hp.max_health,7),Color("e07158"))
