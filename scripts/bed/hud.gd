extends "res://scripts/chola/hud.gd"
const GOALS = ["Cross the broken road to the lotus arch","Find the chain beneath the garden",
	"Leap across the raised stones and secure the pin","Meet the Queen by the roots",
	"Trace the channels on both levels","Return to the garden wheel on the left",
	"Examine the outflow beside the roots","The channel runs clear"]
func _draw() -> void:
	if w.talk.pages:
		dialogue()
		return
	var place := "The return road" if w.step==0 else ("Beneath the garden" if w.step<3 else "The other bed")
	draw_rect(Rect2(30,30,510,79),INK)
	draw_rect(Rect2(30,30,3,79),GOLD)
	line(49,59,place+"    ·    "+str(w.hero.health.health)+" HP",18,GOLD)
	line(49,89,GOALS[w.step],18)
	if w.hint:
		draw_rect(Rect2(275,640,730,49),INK)
		draw_string(ThemeDB.fallback_font,Vector2(275,672),w.hint,HORIZONTAL_ALIGNMENT_CENTER,730,19,GOLD)
