# Temporary art

All character poses use scripts/player/figure.gd. Each clip interpolates two phase keys continuously. Dimensions are approximate drawing bounds in logical pixels. No sprite sheets or fixed frame rates are used.

| Clip | Keys | Bounds | Playback | Pivot |
|---|---:|---|---|---|
| IDLE | 2 | 90 × 96 | 2 s loop at render rate | feet, 0/0 |
| RUN | 2 | 90 × 96 | 0.52 s loop at render rate | feet, 0/0 |
| JUMP | 2 | 90 × 96 | 0.38 s once at render rate | feet, 0/0 |
| FALL | 2 | 90 × 96 | 0.6 s loop at render rate | feet, 0/0 |

scripts/utilities/forest.gd draws the sky, temple, forest and motes. scripts/managers/terrain.gd draws grass, stone and the gate. scripts/ui/menu.gd uses system serif and engine fallback fonts. All graphics are prototype work. No audio or external art is included.
