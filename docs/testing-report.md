# Phase 1 verification

Godot 4.8.stable.official.6b1d9928d on macOS. Headless editor import and scene loading succeeded. Replay tests/trail.gd with simulated keyboard events at 30, 60 and 120 fixed render FPS, physics at 60 Hz. All three runs returned zero. Measurements below come from the 60 FPS run.

| Case | Expected | Observed | Result |
|---|---|---|---|
| T01 | Title opens | Title scene loaded and rendered | Pass |
| T02 | Menu responds | Controls opened, Escape returned, Exit closed app manually | Pass |
| T03 | Start safe | Grounded at 240,544 | Pass |
| T04 | D moves right | x reached 363.67 | Pass |
| T05 | Left reverses | x returned to 293.67 | Pass |
| T06 | Face movement | Figure basis changed sign | Pass |
| T07 | Stop | x velocity zero within 9 ticks | Pass |
| T08 | Ground jump | y velocity −515.83 after tap | Pass |
| T09 | Reject second jump | Velocity continued toward zero to −250 | Pass |
| T10 | Fall | y velocity became +136.67 | Pass |
| T11 | Land | Grounded at y 544 and raised ledge 479.93 | Pass |
| T12 | Drop into basin | Grounded at x 1633.59, y 639.93 | Pass |
| T13 | Solid walls | Stopped at x 753.99 and 3569.99 | Pass |
| T14 | Track smoothly | Camera reached x 1593.59, largest sampled step 7.33 px during descent | Pass |
| T15 | Four clips | IDLE, JUMP, FALL and RUN observed | Pass |
| T16 | Pause | Scene paused and overlay visible | Pass |
| T17 | Resume | Enter cleared pause | Pass |
| T18 | Both restart paths | R and button created fresh players, R restored x 240 | Pass |
| T19 | Main menu | Unpaused title restored | Pass |
| T20 | Independent desktop launch | Finder opened BlackBloomLocal.app and full trail played through | Pass, local build |

Manual checks on Apple M2 using OpenGL Compatibility included restart, run, jump against a ledge, pause, mouse return to menu and Exit. On the rebuilt bundle, started with Return, ran into the basin, jumped up all four steps and reached the lamp. The controller stopped against the steps and responded to successive grounded jumps. See Title.png and ForestTrail.png. Automated stair landings were y 575.93, 511.93, 447.93 and 383.93.

## Fixes and limitations

Fixed a test variable inference error with an explicit boolean. The first graphical run lost foreground trees near the end. Replaced automatic parallax inside CanvasLayer with explicit camera offsets and confirmed tree coverage at the gate. Copying the bare engine executable failed macOS signature validation. Preserving the complete Godot application inside the wrapper resolved launch. The template release failed for lack of macos.zip. Export-pack succeeded and the bundled pack matched the generated file byte for byte. Headless runs reported system CA lookup errors and used built-in certificates. The graphical game log showed no script errors.
