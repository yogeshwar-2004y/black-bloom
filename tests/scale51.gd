extends Node2D

func _ready() -> void:
	place.call_deferred()

func place() -> void:
	var w = get_parent()
	w.get_node("HUD").hide()
	w.hero.position = Vector2(310,550)
	w.queen.position = Vector2(170,550)
	w.queen.set_physics_process(false)
	w.queen.queue_redraw()
	w.foe.set_physics_process(false)
	w.foe.position = Vector2(970,550)
	for i in 3:
		var actor := preload("res://scripts/chola/actor.gd").new()
		actor.kind = i
		actor.position = Vector2(483+145*i,550)
		w.add_child(actor)
	await get_tree().create_timer(0.65).timeout
	print("Comparison ",w.hero.get_node("Figure").scale," ",w.queen.position)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/bb-Scale51.png")
	Soundscape.close_game()
