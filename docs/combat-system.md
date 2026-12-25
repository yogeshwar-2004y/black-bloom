# Arulvendan's sword

In scenes/player/arulvendan.tscn select CombatController. Its strikes array contains three editable combat_data.gd resources. Times below are in seconds and advance in 60 Hz physics steps.

| State | Motion | Startup | Active | Recovery | HP | Impulse (px/s) |
|---|---|---:|---:|---:|---:|---:|
| ATTACK_1 | Quick forward cut | 0.10 | 0.12 | 0.18 | 8 | 130 |
| ATTACK_2 | Rising reverse cut | 0.09 | 0.12 | 0.20 | 10 | 180 |
| ATTACK_3 | Overhead finish | 0.15 | 0.16 | 0.30 | 16 | 330 |

scripts/player/combat_controller.gd consumes non-echo press events. Neutral starts stage one on the ground. During stages one and two, a single pending press expires after 0.15 s. If valid during 0.18–0.34 s it reserves exactly one next stage. A queued swing starts after full recovery. No queue or a finished third strike returns to neutral. Tune buffer_seconds, combo_open, combo_close and move_scale (0.65) on the controller. Keep the window within both opening stages. Stage changes lock facing. Gravity and collisions continue. Walking off a ledge clears the queue.

Figure drives the prototype sword, arm and colored trails from the same elapsed time. Its hand is the blade pivot. Replace the draw functions with art using the same phase boundaries. The pose override suspends normal playback and resumes the actual locomotion state.

## Contact and damage

Terrain and player use layers 1 and 2. AttackHitbox is a layer 3 Area2D, mask 4 (bit value 8), with a 52 × 30 rectangle centered 42 px forward and 39 above the feet. The active interval includes its start and excludes its end. A synchronous shape query checks layer 4 areas only. Each swing records receiver instance IDs, excludes the player's descendants and ignores unavailable targets. A closed window disables the shape. Signals include attack_started, attack_finished and hit_connected.

For a future target attach scripts/combat/damage_receiver.gd to one monitorable Area2D on layer 4 with mask 0 and a CollisionShape2D. Set max_health and connect damage_received to a reaction handler. take_damage(amount, direction, source, impulse) clamps damage to remaining HP and returns whether it applied. Direction is a horizontal sign and source is a world position. Keep one receiver per target for single-hit accounting.

The 100 HP dummy reacts with a damped horizontal spring, flash, sparks, floating damage and health bar. Zero HP rejects further hits until R reloads the level. There is no AI or player damage.
