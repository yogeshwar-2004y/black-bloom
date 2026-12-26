extends "res://scripts/chola/hud.gd"

func _draw() -> void:
	if w.zone<0: return
	var wide := 24*smoothstep(0,0.6,w.reveal_time)
	if not w.talk.pages.is_empty():
		draw_rect(Rect2(0,0,1280,42),INK)
		dialogue()
		return
	if wide>0:
		draw_rect(Rect2(0,0,1280,wide),INK)
		draw_rect(Rect2(0,720-wide,1280,wide),INK)
	draw_rect(Rect2(24,32,400,52),INK)
	draw_rect(Rect2(24,32,3,52),GOLD)
	line(44,65,"%s    ·    %d HP" % ["The Conch Crown" if w.beast.active else w.AREAS[w.zone][1],w.hero.health.health],19,GOLD)
	if w.beast.active: line(450,65,"Hull    %d / 3" % (4-w.ship.damage),20)
	draw_rect(Rect2(270,642,740,48),INK)
	draw_string(ThemeDB.fallback_font,Vector2(270,674),w.hint,HORIZONTAL_ALIGNMENT_CENTER,740,20,GOLD)
