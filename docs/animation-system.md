# Illustrated animation integration

Figure keeps the existing state_changed, strike and end_strike interfaces. AnimationPlayer advances normalized locomotion phase. The renderer selects an illustrated pose, mirrors it with Figure and draws the independent weapon at a per-frame grip. Physics, camera and attack data remain separate.

See the three reference sheets in assets/characters/arulvendan. Metadata in scripts/player/frames.gd uses a 600-unit square over each sheet. The four components are pivot X/Y and grip X/Y. Transform source coordinates by 1254/600 to obtain texture pixels. At 0.56 logical pixels per proof unit a cell is 84 pixels wide. The player origin is at the feet and collision remains 28 × 72. Mipmaps smooth downsampling. Do not infer pivots from the transparent canvas.

| Sheet | Cells, zero based | Motion and timing |
|---|---|---|
| stride.png | 0–7 | Eight running poses in 0.52 s at full speed, adjusted by ground speed |
| stride.png | 8–11 | Four walk and acceleration poses, below 156 px/s |
| stride.png | 12–15 | Four idle poses over two seconds with breathing and changing scarf folds |
| air.png | 0 | Sword ready for 0.46 s after attack |
| air.png | 1–4 | Startup for 45 ms, spring, ascent and apex while rising |
| air.png | 5–7 | Descent, sustained fall after 115 ms and 95 ms landing |
| air.png | 8–11 | Two hurt frames and knockback pose via react, 240 ms. Cell 11 reserved |
| air.png | 12–15 | Turn reference, cells 13–14 bridge a facing change over 90 ms |
| strike.png | 0–3, 4–7, 8–11 | Quick, reverse and finishing strikes sampled by the existing attack clock |
| strike.png | 12–15 | Recovery reference. Cells 13–15 settle from follow-through into ready |

Contact windows remain 0.10–0.22, 0.09–0.21 and 0.15–0.31 s respectively. The finishing pose now extends from the first active tick. The sword grip rotates as a separate 54 × 18 logical-pixel illustration, local pivot (7,9). The trail appears only in the active window. The rectangle is an approximation of the arc. Hits remain limited to one per receiver per swing. Hit and knockback are visual hooks for later damage integration. No enemy or player damage system was added.

For a visual replay, launch Godot with --fixed-fps 60 --script tests/gallery.gd from the project directory in a graphical session. It writes five bb-*22.png viewport captures under /tmp.
