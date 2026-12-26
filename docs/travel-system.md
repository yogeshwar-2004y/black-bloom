# Phase 4 travel expansion • 0.4.2

Open builds/BlackBloom42.app and choose **Living Forest**. This continues the current Phase 4 forest. The previous encounter tests remain available.

## Play the crossings

The upper river route crosses a rope bridge, fallen log, stones and a broken bridge. The suspended bridge above the log leads to an optional seed. The carved stone bridge sits before the upper shrine branches. The living root bridge is beside the vine in the grotto.

For the raft route, drop onto the lower wooden landing below the first rope bridge. Walk right onto the raft, then press Interact. Xbox uses Y, PlayStation uses Triangle and keyboard uses E with the standard layout. The crossing takes twelve seconds. Standing still is sufficient. Jump to leave at the far bank. Interact can send it back. Falling or Restart Level returns the raft to its first landing and preserves the existing session fruit progress.

| Component | Location | Collision and presentation |
|---|---|---|
| Rope bridge | x 1250–1530 | Stable deck with separate visual rope sway |
| Suspension bridge | x 1735–1870 | Raised root landings on both ends |
| Broken bridge | x 2354–2557 | 52-unit opening with matching two collision pieces |
| Stone bridge | x 3630–3840 | Carved arch with a level deck |
| Root bridge | x 7500–7810 | Stable living roots with adjoining root landings |
| Raft | x 1410–2470 | 192-unit deck, authored eased route, 1.4-unit bob |

The hero follows AnimatableBody2D platform velocity. No player teleport or parenting carries the rider. Footsteps on timber use a quieter twig cue. Footfalls briefly flex the visible deck highlights. A cooldown limits creaks. Ripples, wakes, short splash particles and an elliptical water shadow accompany the raft.

## Environment profiles

scripts/wood/zones.gd defines ten named profiles. Each includes a background index, light tint, mist opacity, ambience key, music state and gain, transition time and camera reveal offset. The river uses water ambience. The shrine and canopy use wind. Open forest uses the original forest bed. Background plates, lighting and camera look-ahead blend over 3.5–4 seconds. Ambience uses two players and a three-second crossfade. The shared forest score continues across exploration boundaries. Returning from combat uses a four-second music fade.

The existing positional waterfalls, animal voices, master limiter and high-pass filter remain. Mixer buses keep the user's volume settings. Pause freezes zone fades. A new zone can interrupt a fade. The old ambience player stops once the fade settles.

## Visual handoff

assets/wood/travel.png and raft.png are original temporary illustrated assets generated with the built-in image tool. [The exact prompts](travel/asset-prompts.md) are recorded. The independent raft texture avoids unrelated atlas fragments. Source crop coordinates and deck offsets are calibrated in bridge.gd. Replace the illustration while retaining each walking line and the broken opening.

Further production work includes rope joints, richer river reflections, terrain supports that blend into individual trees, and more painted variants for long banks. Current bridge sway uses drawn rope and deck accents over illustrated sprites. The collision deck deliberately stays level. No production-art sign-off is claimed.

![Raft](travel/bb-Raft42.png)
![Rope bridge](travel/bb-Rope42.png)
![Broken bridge](travel/bb-Broken42.png)
![Suspension bridge](travel/bb-Suspension42.png)
![Stone bridge](travel/bb-Stone42.png)
![Root bridge](travel/bb-Root42.png)
