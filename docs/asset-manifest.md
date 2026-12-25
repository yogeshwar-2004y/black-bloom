# Temporary art

All character poses use scripts/player/figure.gd. Each clip interpolates two phase keys continuously. Dimensions are approximate drawing bounds in logical pixels. No sprite sheets or fixed frame rates are used.

| Clip | Keys | Bounds | Playback | Pivot |
|---|---:|---|---|---|
| IDLE | 2 | 90 × 96 | 2 s loop at render rate | feet, 0/0 |
| RUN | 2 | 90 × 96 | 0.52 s loop at render rate | feet, 0/0 |
| JUMP | 2 | 90 × 96 | 0.38 s once at render rate | feet, 0/0 |
| FALL | 2 | 90 × 96 | 0.6 s loop at render rate | feet, 0/0 |

scripts/utilities/forest.gd draws the sky, temple, forest and motes. scripts/managers/terrain.gd draws grass, stone and the gate. scripts/ui/menu.gd uses system serif and engine fallback fonts. All graphics are prototype work. No audio or external art is included.

## Controller-first visual prototype

- assets/environments/backgrounds/sacred_grove.png — generated painterly environment, 1672 × 941, top-left origin.
- assets/environments/tilesets/stone.png — generated moss and granite illustration, 2172 × 724, horizontal contact edge.
- assets/effects/mist.gdshader — scrolling, feathered procedural noise.
- docs/SacredGrove.png — captured gameplay. See visual-integration.md for remaining production art.

## Phase 2.2 assets

Original generated artwork for this project. The following art is integrated for playtesting, pending production cleanup. No third-party game sprites or sound samples are bundled.

| File | Use | Dimensions and count | Timing and pivot |
|---|---|---|---|
| docs/Arulvendan.png | Design, front/profile/back, sword and palette | 1536 × 1024, one | Reference only |
| assets/characters/arulvendan/stride.png | Run, walk, breathing | 1254 × 1254, 16 cells | 8/0.52 s run, 4/0.52 s walk scaled to speed, 4/2 s idle |
| assets/characters/arulvendan/air.png | Ready, jump, land, react, turn | 1254 × 1254, 16 cells | Event driven, see animation-system.md |
| assets/characters/arulvendan/strike.png | Combo and recovery | 1254 × 1254, 16 cells | 0.40, 0.41 and 0.61 s stages |
| assets/characters/arulvendan/sword.png | Leaf blade | 2172 × 724, one | Local grip at (7,9) in 54 × 18 draw rectangle |

All sheets sample four equal normalized columns and rows, 313.5 × 313.5 source units per cell. Per-pose foot and hand positions are in scripts/player/frames.gd. Some cells are references only. Captures include Trail22.png and bb-Ready22, bb-Quick22, bb-Reverse22, bb-Finish22 and bb-Settings22 PNGs.

### Audio replacement manifest

The filenames below are intended import paths relative to assets/audio. All production recordings are missing locally. Each current cue is a temporary original runtime test signal from scripts/audio/preview.gd. No external audio license is relied upon.

| WAV filename | Category | Loop |
|---|---|---|
| title.wav, forest.wav, combat.wav | Music | Forward, full length |
| grove.wav | Environmental bed | Forward, full length |
| step.wav, jump.wav, land.wav | Movement | Once |
| swing1.wav, swing2.wav, swing3.wav | Sword air | Once |
| impact.wav, straw.wav, finish.wav | Contact and target | Once |
| select.wav, confirm.wav, pause.wav, resume.wav | UI | Once |
| leaves.wav | Random foliage detail | Once |
