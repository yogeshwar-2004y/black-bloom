# Forgotten Kingdom refinement · 0.6.1

## Baseline at d549f4a

Review of the 0.6.0 guide, testing report, issue list, Mac screenshots and scene tree confirmed one illustrated pose per enemy, the same cropped stone edge on all slabs, a stationary waterfall with an overlay, and a session dictionary for respawn. No existing chapter file schema was found. Corner reversals reproduced 49 physics ticks with less than 42 horizontal and 113 vertical units between travelers. Straight reversals alone passed. The standalone log recorded the earlier self_list condition again, without a script stack. The installed templates directory was empty and codesign reported the 0.6.0 wrapper unsigned.

## Priorities and file boundaries

1. Benchmark the wolf encounter in scenes/levels/mountain.tscn at normal zoom. Keep collision bodies, 1280 × 720, authored camera limits, zone boundaries and plate order. Change scripts/mountain/terrain.gd, vista.gd, sluice.gd and assets/mountain.
2. Drive dedicated poses from existing warden.gd state and attack clocks in icon.gd and motion.gd. Preserve damage, hit windows, input and traveler proportions.
3. Correct reversal, root navigation and waiting in scripts/journey/queen.gd and scripts/mountain/region.gd. Limit changes to the mountain contract.
4. Add a secondary route using existing traversal and memory interactions. Keep the mandatory sluice sequence unchanged.
5. Persist safe progress independently of controls.cfg and mix.cfg. Keep automated fixtures away from real player files.
6. Verify audio buses, prompt families, disconnects and override settings. Check the packaged app separately from rendering tests.

## Artwork

Temporary original generated art. shelves.png contains carved fish, moss, brick and basalt strips. relics.png contains the banyan, kiln stall, banner and bronze lamp. foliage.gdshader offsets upper vertices. dawn.gdshader grades the nine plates, animates bright water, reflects the distant landscape and adds spray, shafts and heat distortion. Replace artwork against the same top contact surfaces. The original backgrounds and character sheets are retained.

The four motion atlases use explicit crop rectangles in a 540-unit proof space, per-pose heights and lower-edge pivots. Replace poses individually, preserving weapon direction and onset. Enemy transitions blend for 65 ms. Timing still comes from the existing combat state machine. More in-between frames and manual cleanup of generated edges are needed before production sign-off.

## Playing and saving

Open Forgotten Kingdom or Continue Kingdom on the title screen. A double jump over the temple dials reaches a lamp gallery. Light the east lamp and then the west one. Read the central niche for a moon pearl and family history. Either end drops back to the original route. Nothing in the gallery is required to progress.

Every mountain run has both traversal skills. The game writes after the seal, region checkpoints, completed discoveries, sluice solution, Guardian victory and ending. The latest safe anchor is restored with snapshot health, base capacity, traversal skills, flags and rewards. Region checkpoints refill health. Partial sequences, attack timers, player position during jumps and ongoing fights are not saved. Restart Checkpoint and death use the in-memory snapshot. Continue Kingdom uses disk. After the ending, Pause offers Replay Guardian or Replay Chapter. Replay Guardian writes a fresh pre-fight checkpoint, keeping collectibles. Replay Chapter retains the old save until the new seal is opened.

The archive in user://mountain-v1.0 and .1 alternates two generations. Each contains a versioned JSON payload with a SHA-256 corruption check. Loading verifies the anchor, region, prerequisites, HP and allowed flags. A malformed generation falls back to the other, then to a fresh start. This is a corruption check, not authentication. Older chapters had no persistent mountain save to migrate. Settings are independent. A failed write shows a session-only warning.

## Companion and prompts

The Queen waits at the broken deck, uses the lower roots, climbs toward the loft, makes room at corners and pauses during conversations. The blocked lip test measures maximum displacement across a continuous jump. It does not prove every reversal sequence is overlap-free. The original traveler art remains the basis of movement. Enemy attacks retain the authored damage and windows.

Use Input Settings → Button labels for Auto, Xbox, PlayStation or Gamepad. Auto uses available vendor and name hints and falls back to cardinal directions for conflicts. The displayed question mark indicates a guess. A forced label family survives reconnects and keyboard switching.

## Verification

After importing with Godot 4.8, set GODOT to the executable and run sh tests/verify_refinement.sh. Tests use separate scratch files. Run tests/film61.gd graphically for a 32-second wall-clock sampling window followed by recorded play. The harness samples consecutive frame_post_draw callbacks before any JPEG capture. Recording samples every fourth physics tick, with possible dropped samples, and excludes audio. Avoid concurrent runs that share temporary filenames.

## Visual comparisons and recording

| Location | 0.6.0 | 0.6.1 |
|---|---|---|
| Gate | [Before](mountain/Threshold.png) | [After](refinement/Threshold.png) |
| Wolf | [Before](mountain/Pass.png) | [After](refinement/Pass.png) |
| Ravine | [Before](mountain/Bridge.png) | [After](refinement/Bridge.png) |
| Temple | [Before](mountain/Temple.png) | [After](refinement/Temple.png) |
| Guardian | [Before](mountain/WardenStarfall.png) | [After](refinement/WardenStarfall.png) |

[Moon pearl](refinement/Pearl.png) · [Silent Mac playthrough](refinement/ForgottenKingdom61.mp4)
