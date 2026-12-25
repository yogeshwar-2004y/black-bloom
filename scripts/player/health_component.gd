extends "res://scripts/combat/damage_receiver.gd"

@export var immunity := 0.95
var invulnerable := 0.0
var stun := 0.0
var dead := false
@onready var hero := get_parent()

func _physics_process(delta: float) -> void:
	invulnerable = maxf(0,invulnerable-delta)
	stun = maxf(0,stun-delta)
	if not dead:
		hero.get_node("Figure").modulate.a = 0.54 if invulnerable>0 and int(invulnerable*14)%2 else 1.0

func take_damage(amount: int, direction: float, source: Vector2, impulse: float) -> bool:
	if invulnerable>0 or hero.dodge.safe or dead or amount<=0:
		return false
	invulnerable = immunity
	stun = 0.18
	hero.combat.cancel()
	hero.dodge.remaining = 0
	hero.dodge.buffered = 0
	hero.velocity.x = direction*impulse
	hero.get_node("Figure").react(true)
	Haptics.pulse("hurt")
	Soundscape.play("wound")
	var hit := super.take_damage(amount,direction,source,impulse)
	dead = health==0
	if dead:
		hero.combat.set_process_unhandled_input(false)
		hero.set_process_unhandled_input(false)
		hero.dodge.set_process_unhandled_input(false)
		var art := hero.get_node("Figure")
		art.modulate = Color.WHITE
		art.set_process(false)
		var fall := create_tween().set_parallel()
		fall.tween_property(art,"rotation",art.rotation+signf(art.transform.x.x)*1.47,0.52)
		fall.tween_property(art,"position:y",-15.0,0.46)
		fall.tween_property(art,"modulate:a",0.32,0.8)
	return hit
