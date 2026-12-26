# The Queen’s Journey • 0.5.1

Choose **The Queen’s Journey** for direct access, or earn the Queen’s seal, open the lotus passage and interact again when the door disappears. The palace departure provides a short reprise for both entrances. The mountain gate remains closed.

| Place | What to do |
|---|---|
| Royal departure | Speak to the Queen. She has given the physician charge of the wells. |
| Royal road | Head east. Ask about the tamarind trees before the trail turns steep. |
| Wilderness | Jump up the fallen ridge, then offer a hand on the far side. |
| River | Cross the root bridge and walk to the middle of the raft. Wait for the Queen before pushing off. Talk during the crossing or stay on watch. |
| Coast | Stop to talk or walk east to board the sailboat. |
| Sea | Stay on deck and watch the surface. The hull can take two unblocked blows. |
| Conch Crown | Jump shortly before each crest or time a dodge. The Queen shields the third wave. Survive five to escape. |
| Unknown shore | Talk before climbing. The party recovers health on arrival. |
| Ascent | Jump the terraces. Fight or evade the Stalker. A quiet conversation is available on the ridge. |
| Mountain gate | Wait for the Queen, then request passage. Finish the conversation to end the chapter. |

The route is eastbound. The vessels make one trip. Death at sea restores the coast. After landing, failure restores the shore. Restart from pause begins the expedition again. Story milestones survive these automatic checkpoints within a run. They are not written to disk.

## Character and story direction

The companion is autonomous. She changes pace and follows over ledges, waits while Arulvendan jumps, boards using deck coordinates and rides the platform through physics. A brief ward intercepts a scripted wave. Injury and danger select an alert reaction. The Queen remains a ruler with a responsibility to the people affected by the water. The road, crossing, coast, shore and ridge conversations develop mutual affection. They never score the player. Optional exchanges can be missed.

![Departure](expedition/bb-Court51.png)
![Road](expedition/bb-Road51.png)
![Raft](expedition/bb-River51.png)
![Coast](expedition/bb-Coast51.png)
![The Conch Crown](expedition/bb-Crown51.png)
![Gate](expedition/bb-Gate51.png)
![Scale comparison at gameplay zoom](expedition/bb-Scale51.png)

## Production handoff

The four original generated atlases in assets/journey are temporary. Queen has eight cropped poses including a four-frame stride, gesture, rest, leap and ward. The same atlas supplies the audience and portrait. Her canvas is about 151 px with transparent margins. The approved hero remains at 1.70 visual scale. Landing, windup and slash adjust the drawn bounds and sword grip together without touching the physics body. The scale scene is tests/scale51.tscn.

Replace shared Queen reaction poses with separate expressions, turn, run, climb and recovery sequences. Refine her braid, cloth and ornament motion. Add independent fin and jaw animation, richer shore fauna, boat reflections, weather transitions and physically distinct debris. The camera uses short eased framing changes, letterboxing, dialogue locks and encounter shake. These are in-game sequences with text rather than fully choreographed cinematics. The wilderness and mountain use authored steps. Mandatory exchanges use progression boundaries. More bespoke obstacle interactions and traversal variants remain desirable.

The local recording builds/QueensJourney51.mp4 is a silent 1280 × 720 capture of the graphical test with simulated input. It samples rendered frames, so timing may differ from real-time play.
