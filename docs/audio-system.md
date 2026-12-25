# Soundscape • temporary audio mode

The local build runs with **temporary mix-test sounds**. Three instrumental takes, a forest ambience and a one-shot reel were generated but could not be transferred to this Mac. No generated recording was auditioned, mastered or packaged. The steady pitch beds are for identifying bus transitions. They are not a finished score.

Soundscape creates Music and SFX buses routed to Master. Defaults are 75%, 60% and 85% for Master, Music and SFX. Zero mutes the relevant bus. Audio Settings writes user://mix.cfg and the shared vibration toggle uses user://controls.cfg. A sine tween crossfades between title, exploration and yard over 1.1 s. The yard represents an encounter for this phase. Repeated scene requests do not stack players. The forest bed runs in both levels. Eight round-robin voices limit simultaneous effects, with small pitch and gain changes. Landing gain follows speed. All current effects are local to the player or interface.

## Production handoff

Use reviewed PCM WAVs under assets/audio with the exact names in asset-manifest.md. Godot imports these on the next editor scan. The loader prefers imported recordings and logs the keys using temporary previews. Check loop boundaries, mono compatibility, peak headroom, and masking of hit confirmation before approving. Cut the effects reel into individual files only after verifying each transient. Rebuild after import.

| Requested take | Brief |
|---|---|
| Title | 32 seconds at 60 BPM, intimate bamboo flute and plucked veena answer over bowed strings. Sustain the opening drone across the seam. |
| Forest | 40 seconds at 72 BPM, wary strings and low drone with room for breath and environmental detail. |
| Combat | 32 seconds at 120 BPM, short cellos, muted plucks and restrained hand percussion. Keep transients clear of sword hits. |
| Grove | 22 seconds, soft wind, foliage, distant water, insects and occasional birds. |
| Effects | 14 seconds, isolated sandal steps, movement, blade trajectories, straw and metal impacts, four UI cues and foliage. |

Future Chera village brief: warm evening strings, plucked responses, unhurried breath and domestic space. Future cave brief: sparse bowed bass, stone reflections, long silences and occasional drops. Both are uncommissioned beyond these briefs.
