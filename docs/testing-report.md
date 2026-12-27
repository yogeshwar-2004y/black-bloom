# 0.6.1 · Apple M2 / Godot 4.8

## Functional checks

All 20 gameplay suites passed at fixed 30, 60 and 120 FPS after reruns. Each rate produced 654 checks including 60 simulated gamepad and 60 keyboard mountain checks, 2 spacing checks, 9 pose checks and 11 prompt checks. The first controller run at 30 expected Auto immediately after PlayStation. The extra generic option now has its own assertion, followed by the original Auto assertion. The controller and mountain suites passed again at all three rates. The earlier Sanctum recovery test still opened with Y and 120 HP.

Separate engine processes tested an empty archive, complete playthrough, restored completion with 34 HP, both skills and 110 max HP, moon pearl, solved sluice, fresh boss replay, checkpoint restart, fallback to the older generation and two invalid slots. The archive fixture was separate from live saves. The normal Mac app opened the chapter and created both live generations. It was left running. The full automated relaunch used engine processes, not a forced shutdown of the live app.

The earlier 49 close-contact ticks became zero in the corner reversal trace. Blocked-lip recovery reached the upper surface with a maximum sampled displacement of 9.94 units or less at 60 FPS. Both travelers reached the loft. Checks exercise traversal through the nine regions and selected reversals and obstacles. They do not exhaustively cover every configuration.

## Rendering and playback

Two graphical QA playthroughs completed 60 checks each. The Apple M2 used GL Compatibility. For each run, a 32-second wall-clock window measured frame_post_draw intervals at Waterfall Ravine before capture. Timing covers that location only.

| Run | Intervals | Mean ms | Median ms | p95 ms | p99 ms | Worst ms |
|---|---:|---:|---:|---:|---:|---:|
| First | 3557 | 9.00 | 8.39 | 11.39 | 11.84 | 1909.67 |
| Second | 2708 | 8.38 | 8.35 | 11.34 | 11.62 | 33.85 |

One long stall remains unexplained. The second sample covers about 22.7 seconds of consecutive callback intervals within its wall-clock window, so no sustained refresh-rate claim follows. The second playthrough produced 1,205 recorded samples in a silent 1280 × 720 H.264 file, 80.334 seconds at nominal 15 FPS. The video is a visual record and does not measure frame pacing.

The packaged game.pck passed 60 headless checks using an external flattened script. The standalone Mac GUI opened at the gate and reached Forgotten Pass. The final isolated export log had no errors. The previous help-cache and ObjectDB writes failed under the restricted editor home. RichTextLabel null-image errors appeared during editor error reporting before resource scanning. Giving export a writable temporary HOME under /tmp eliminated all three together. No runtime scene load errors appeared on the tested route. The previous self_list.h:56 condition was present in old standalone logs. It did not recur in the inspected 0.6.1 output. Its cause remains open.

## Audio and input

The 41 existing mix checks, ten journey loops, two mountain loops and five combined mountain mix checks passed after reruns. One concurrent heights loop check failed with nonzero signal. Both loops passed three consecutive isolated retries. The driver reported PS4 Controller and rumble capability. Simulated disconnect, reconnect, pause, keyboard switching, three prompt families, conflicting names, override persistence, toggle and haptic profiles passed. No physical controller identification, unplug or vibration sign-off.

# 0.6.0 · Mac verification

Godot 4.8 stable. Before expansion the earlier route reached the gate but had no scene change. After linking it, expedition reached Mountain with simulated controller and keyboard. Inspected the gate and two climbs graphically before expanding the terrain. Tested traversal and checkpoint recovery before adding opponents. Tested all Guardian phases before adding the conclusion.

At each fixed 30, 60 and 120 FPS the 15 earlier suites passed 511 checks (trail, combat, controller, feedback, guardian, journey, wood, crossing, travel, river_journey, watch, chola, accept, expedition, shipwreck). The final mountain and mountain_keys routes each passed 50 checks at each rate. Total 1,833 gameplay checks. Headless examples use "$GODOT" --headless --fixed-fps 60 --script tests/mountain.gd --quit-after 18000. Both routes navigate the title, pause, resume, read, climb, collect, traverse, reset and solve, force lethal damage for checkpoint recovery, win through input and finish dialogue. The boss used all four attack patterns and the hero ended with 34 HP. Existing simulated recovery opened Sanctum via Y with 120 HP. Mix suites logged 53 passes.

The Apple M2 graphical QA pack passed 50 checks with a fixed 60 FPS step, 4,443 process frames in 43.981 wall seconds including screenshot work. The final headless controller runs processed 2,251 / 4,501 / 9,002 frames in 2.723 / 2.338 / 2.903 seconds. These are accelerated simulation measurements, not sustained display rates. No frame pacing or physical 120 Hz certification.

The normal Mac wrapper launched to the title and the opening conversation. The installed pack also passed 50 headless checks using the flattened mountain test outside the pack. QA captures are in docs/mountain. The Mac reported PS4 Controller with rumble capability. No physical Phase 6 controller or vibration verification.

# Phase 5.1 • Godot 4.8 stable • Mac M2

Before modification all 36 baseline runs passed. Final matrix passed 45 runs and 1,527 logged assertions. Columns are suite, simulated FPS, exit code, PASS count and failure count. Fixed 60 Hz physics. Functional results do not measure rendering performance.

- [Baseline](expedition/baseline.txt) and [final matrix](expedition/regression.txt) cover previous movement, combat, controller, feedback, Guardian, forest routes, travel, stealth and Chola tests plus accept, expedition and shipwreck at 30, 60 and 120 FPS.
- [Detailed logs](expedition/results.txt) include 160 standalone checks from outside the project using external test drivers, earlier audio mix and Sanctum recovery checks, and the 36-check graphical route. All ten new tracks produced signal and wrapped with one music player remaining. The pack contained four new image imports and fourteen audio imports.
- C01–09 exercise simulated device labels, menu navigation, west-face isolation, confirm, cancel and responses. CP01–10 and T01–12 are covered by movement, ascent, boarding, midstream and landing observations on both scripted routes. The follow checks sample spacing and obstacle recovery at specific waypoints. They cannot establish collision-free movement in every situation.
- R01–07 use the eight exchanges and checkpoint restoration. S01–08 cover reveal, warning, hull damage, jump avoidance, shielding, escape, camera/music and a deliberate wreck. The physical controller was reported as PS4 with vibration support. Manual hardware completion and haptic feel remain unverified.
- The Mac application opened normally through the title to the royal departure and road. The separate graphical QA export supplied [screenshots](queens-journey.md) and the gameplay recording.

# Phase 5 • 0.5.0 • 26 December 2026

Godot 4.8 stable 6b1d9928d on Apple M2. The baseline Phase 4 river route passed before changes. Final headless runs at simulated 30, 60 and 120 FPS with 60 Hz physics passed 36 of 36 runs, 1,245 logged checks including repeated assertions. This is functional testing, not a performance measurement.

[Matrix](chola/regression.txt) columns are suite, FPS, exit code, pass count and failure count. Run Godot with --headless --fixed-fps 60 --script tests/watch.gd or another suite. Run sequentially because the scripts share temporary test settings.

- trail, combat, controller, feedback, guardian, journey, wood, crossing, travel and river_journey cover the earlier systems. Crossing now also chooses the Guardian victory road and checks inherited traversal (W01).
- watch covers ST01–13, G01–10, W04 and W05 using controlled positions, physics obstacles, trigger and keyboard events, sword strikes, patrol and music observations. A guard previously jammed against a step. Moving its endpoint cleared the collision.
- chola covers Q01–10, W02–03 and W06–10 through input from title to gate with no position injection. Narrative text and art were also inspected. The optional rooftop route was not exhaustively traversed.
- [Graphical run](chola/graphical-results.txt) on a separate QA pack completed 56 checks. Two earlier keyboard simulations stopped short on the return walk. The harness now logs and re-presses dropped movement keys. The final graphical run required zero re-presses. Cause unconfirmed.
- [Standalone pack](chola/package-results.txt) passed 80 checks with external flattened test scripts at 60 FPS launched from /tmp. Export listed all ten new OGG imports. The normal BlackBloom50.app launch reached the title and Tiger checkpoint. The Mac reported PS4 Controller and vibration support. Physical Xbox input and rumble remain unverified for this build.

See [gameplay captures](chola-world-design.md).

# Phase 4 expansion • 0.4.2 • 26 December 2026

Thirty final source-suite runs passed on the development Mac using Godot 4.8 stable, 60 Hz physics and simulated rendering rates. The same current actor scenes and combat controllers remain in use.

| Suite | 30 FPS | 60 FPS | 120 FPS |
|---|---|---|---|
| trail | Pass | Pass | Pass |
| combat | Pass | Pass | Pass |
| controller | Pass | Pass | Pass |
| feedback | Pass | Pass | Pass |
| guardian | Pass | Pass | Pass |
| journey | Pass | Pass | Pass |
| wood | Pass | Pass | Pass |
| crossing | Pass | Pass | Pass |
| travel | Pass | Pass | Pass |
| river_journey | Pass | Pass | Pass |

## Expansion evidence

BR01–06 exercise ordinary walking onto the rope deck, two seconds standing on it, jumping over the 52-unit broken opening and landing on roots. Suspension and stone decks are also checked. The visible ropes sway while the collider stays stable.

RA01–08 exercise boarding from the lower landing, Y activation, more than twelve seconds of hands-free travel, following the platform, dismount and restart. Keyboard E also activates the raft. river_journey adds a complete route from title and village across the raft, all six fruits, the Stalker, vine, golden roots and two-phase Guardian. It uses simulated controller buttons and sticks without teleporting the player or injecting damage. crossing completes the upper bridge route instead. Both routes ended with a living hero and Guardian victory at all three simulated rates.

TR01–05 exercise the ten-region profile system at representative boundaries and the existing Sanctum transition. TR06–09 inspect both active ambience gains during a fade, pause and resume, preservation of the forest playback object, interrupted-fade completion and bounded player counts. The sample gains during a transition were 0.228 and 0.181. TR10 advances the camera target and measures a maximum two-unit step after initialization. These state checks support continuity. They do not establish a subjective listening or comfort sign-off.

CS01, CS05 and CS06 check Figure scale, the foot origin, unchanged body and attack-query dimensions. CS02–04 and CS07 have rendered reference views of the actual hero, Stalker, deer, bird and Guardian at camera zoom 1. The before and after captures change only the hero multiplier. The original animation and combat suites still pass. Camera clearance in the movement and combat fixtures is now approximately 164–166 world units at the tested edges.

## Packaged application

BlackBloom42.app was exported and opened graphically on the Apple M2 Mac. Its title menu and Chera Outskirts were inspected. A standalone copy of the river_journey test passed against the shipped game.pck at simulated 60 FPS through Guardian victory. The exported travel suite passed raft and transition checks. Tests are excluded from the pack and were supplied by absolute path for those checks.

The real-time packaged mixer test passed all five score loop wraps, independent Music and SFX mute tests, pause/resume and the river mix. Its final master combo peak was 0.577 and river peak was 0.103. The export lists 46 Vorbis resources and both new traversal textures. Temporary illustrations and all audio are inside the project and pack.

## Limits and reproduction

Physical Xbox testing of this expansion is pending. Earlier reports of Xbox Y and audio quality refer to 0.4.0. The final app was left at Chera Outskirts for the player. Rumble support reported by Godot does not verify its physical feel. No new performance target, distribution-signing result or production-art approval is claimed.

The initial baseline had six settings persistence failures because the sandbox could not write the normal user settings directory. Scripted tests now use separate writable files under /tmp. Ordinary game sessions continue using their existing persistent settings. Run suites sequentially because their test settings paths are shared.

Use Godot --headless --fixed-fps 60 --script tests/travel.gd --quit-after 11000, substituting each suite and rate. Use tests/presentation.gd graphically for the reference views. Run tests/mix_check.gd without fixed-fps for real-time mixer sampling. The retained [test output](travel/test-results.txt) records the source results and packaged checks. Headless Godot can log its existing macOS system-certificate lookup warning.

Earlier reports follow.

# Phase 4 • 26 December 2026 • 0.4.1

Godot 4.8 stable on Apple M2. The Phase 3 baseline passed 18 runs. Final tests passed 24 of 24 runs with 60 Hz physics and simulated 30, 60 and 120 FPS. These rates are test inputs, not measured rendering performance.

| Suite | Evidence at all three rates |
|---|---|
| trail, combat, controller, feedback | Movement, menus, switching, reconnect simulation, keyboard, pad, prompt overrides, combo and motor requests passed |
| guardian, journey | Original Stalker, dodge, two Guardian phases and victory passed |
| wood | F01–10, W01–10, A01–12, P05–08 and P10. Focused scene checks include placement, lamp recovery, seed, wildlife paths, cue dispatch, interactions, crumble collision and boss handoff |
| crossing | A13 and P01–12. Simulated D-pad, stick and face buttons traversed from title to Guardian victory. Reached the wall branch at y −415 and exited with 14 HP. No teleports or injected damage |

The 0.4.0 desktop session displayed the gate, both skills and 120 HP. The player identified an Xbox pad and reported Y failed. Godot reported PS4 Controller. The log shows Interact reached the scene loader and the arena failed to open after a running pack was replaced. A later title load failed too. 0.4.1 uses a separate bundle and preloads the arena. A standalone copy of the crossing test run against the shipped pack at simulated 60 FPS passed through victory. ResumeSanctum.app with tests/gate.gd and a simulated PS4 device name displayed Y at (10300, −555) and entered Sanctum with 120 HP. Physical retest of the corrected gate is pending.

S01–07 and S11–12 use state, sample dispatch and playback checks. For S08 the same four cascaded one-pole low-pass filters at 100 Hz measured the old and new stereo 32 kHz source renders at −31.07 and −39.19 dBFS RMS. Full-band RMS changed from −18.67 to −18.68 dBFS. For S09 the player reported the audio was OK. Extended listening and individual speaker tests remain open. For S10 the packaged real-time mixer passed both mute directions and all five loop wraps. The combo master peak was 0.541 and the river master peak was 0.064. The export log lists 46 Vorbis resources. Headless Godot logged a system CA lookup warning. No game script errors appeared in the final runs.

Run the eight named scripts via Godot --headless --fixed-fps 60 --script tests/wood.gd, substituting the suite and rate. Use the packaged executable with --headless --script and the absolute path of tests/mix_check.gd at real time. Use the recovery launcher executable for tests/gate.gd.

# Phase 3 • 26 December 2026

Godot 4.8 stable 6b1d9928d on Apple M2. Baseline 963a991 passed all 12 prior runs before branching. Final runs used 60 Hz physics. Each cell represents a completed suite with zero failures.

| Suite in tests/ | 30 FPS | 60 FPS | 120 FPS |
|---|---|---|---|
| trail.gd | Pass | Pass | Pass |
| combat.gd | Pass | Pass | Pass |
| controller.gd | Pass | Pass | Pass |
| feedback.gd | Pass | Pass | Pass |
| guardian.gd | Pass | Pass | Pass |
| journey.gd | Pass | Pass | Pass |

Guardian covers E01–E15, P01–P10, D01–D09 and B01–B20. Fixtures reposition combatants, accelerate some HP thresholds and isolate the wave. Lunge reduced HP to 86, the first blade hit left 40 on the Stalker, and sweep, slam and distant wave left 80, 56 and 32 HP respectively. Dodging rush preserved 32. Jumping the sweep and slam preserved 100. Contact alone did no damage. Retry restored health and phase. The first rush test exposed physics ordering and the first visual pass showed a pale sprite matte. Both were corrected. The initial graphical targeted replay had additional inconsistent inputs and failed checks. Final targeted checks ran headless. The separate graphical journey passed.

Journey uses only simulated pad actions from title to victory without health edits or teleportation. It ended with 100 HP in the grove and 14 in the sanctum at each rate and in the graphical 60 FPS replay. See [physical observations](controller-testing.md). The packaged Mac app independently displayed the title and entered Dark Forest using a mouse click. Its embedded runtime loaded 30 audio resources and passed all five wrap checks, crossfade settling, pause continuity, independent muting and a yard combo peak of 0.544 linear. Run tests/mix_check.gd by absolute path as shown below with BlackBloom30.app. The offline CA lookup message persists. An early forced exit reported undrained resources. Final replay suites use mixer teardown.

[Menu](phase3/bb-Entry30.png) · [Lunge](phase3/bb-LiveLunge.png) · [Sweep](phase3/bb-LiveRootSweep.png) · [Slam](phase3/bb-LiveGroundSlam.png) · [Rush](phase3/bb-LiveThornRush.png) · [Fallen](phase3/bb-Fallen30.png) · [Victory](phase3/bb-Cleared30.png)

# Phase 2.2 refinement • 26 December 2026

Godot 4.8 stable on Apple M2, macOS. The trail, combat, controller and feedback suites each returned zero at fixed 30, 60 and 120 FPS with 60 Hz physics. All 12 runs passed. Headless runs still log the offline system certificate lookup warning. Earlier reports below describe older builds.

- Synthetic keyboard and pad coverage includes analog and D-pad navigation, prompt switching, disconnect and reconnect, restart, jump, buffered attacks, held input, pause and resume, vibration events, volume persistence and crossfades. Dodge remains outside this phase.
- At 60 FPS the four outward wall strikes left 116–118 world units from the foot origin to the screen edge. Both camera zooms, grounded strike transforms and body and attack dimensions passed. An initial test teleported into a raised platform. The corrected fixture drops onto each surface from above.
- [Paired captures](character-design.md) from tests/gallery.gd show the same fixed pose at both scales for idle, running, jumping and all three hits. Reviewed ground contact, hand and blade placement, trail direction and HUD clearance. Run the gallery with a graphical display at fixed 60 FPS. It writes PNGs under /tmp.
- Finder launched BlackBloom22Refined.app and displayed the title with PlayStation prompts. The desktop log detected PS4 Controller and reported rumble support. The user previously confirmed movement, menus, jump, combat and vibration while reporting similar-feeling hits. The current physical feel, disconnect cycle and other controllers remain unverified.
- The packaged executable loaded all 18 imported OGG resources. The external test below used the bundle's game pack with the headless real-time mixer. Each theme played alone after its fade. Seeking 300 ms before each end showed playback crossing zero without a detected 5 ms silent gap. Forest pause and resume retained the playback instance. Ambience and independent Music and SFX muting passed.
- In one default-level three-hit capture, target HP reached 66 and Master peaked at 0.603 linear (about −4.4 dBFS). SFX and Music captures before bus gain peaked at 0.743 and 0.376. These are sample measurements with randomized effects. Listening quality and hardware latency still need human review.

Run from the project root without fixed FPS for the real-time check.

```sh
builds/BlackBloom22Refined.app/Contents/MacOS/BlackBloom --headless --verbose --script "$PWD/tests/mix_check.gd"
```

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

## Phase 2 • Godot 4.8 stable on macOS

Headless editor scan and arena launch succeeded. Ran tests/combat.gd and tests/trail.gd at fixed 30, 60 and 120 render FPS with 60 Hz physics. All six final processes returned zero. The environment's pre-existing CA lookup warning persisted. No gameplay errors were logged. The following observations are from the 60 FPS run and the local application.

| Cases | Expected and observed | Result |
|---|---|---|
| C01–02 | J began stage 1 and changed the blade angle | Pass |
| C03–05 | Disabled on startup, enabled at 0.117 s, disabled at 0.267 s | Pass |
| C06–08 | Right hit left 92 HP, distant strike left HP unchanged | Pass |
| C09–10 | Left hit displaced target left. Holding J produced one stage and one hit | Pass |
| C11–13 | Recorded stages 1, 2, 3 in order despite extra presses | Pass |
| C14–15 | Late tap expired, buffered tap queued at window opening, very early tap expired | Pass |
| C16 | Full chain left 66 HP from 100 | Pass |
| C17–18 | Flash and 8 damage, right displacement 2.11 px at sample, finisher peak 5.91 px | Pass |
| C19–21 | Mouse restarted attack after recovery. Movement reached 280 px/s and jump had negative vertical velocity | Pass |
| C22 | Walking off the trail ledge cleared controller and pose. Airborne press ignored | Pass |
| C23–25 | Title opened yard, R reset to 100, returning to title freed controller | Pass |
| C26 | 45 consecutive swing starts, health stopped at zero, no stuck state or physics errors. No obvious stalls in interactive play | Pass |

R01–R10 all passed. The original trail test retained all assertions, with one extra Down and Up to cross the new menu entry. Title and trail loaded, both directions and braking worked, jump reached −515.83 px/s at sample, landings included the basin at y 639.93 and all four stairs. Wall stops were x 753.99 and 3569.99. Camera maximum sampled step was 7.33 px. Four movement clips, pause, resume, both restart paths and return passed.

Manual verification used Finder to open BlackBloomCombat.app independently. Selected Combat Test, observed 100 HP, a two-hit sequence leaving 82 HP, the depleted display, reset and a full sequence leaving 66 HP. Strike1.png, Strike2.png and Strike3.png show contacts. Fixed FPS runs test deterministic behavior, not hardware throughput.

Two test assumptions were corrected. The spring was already returning when a velocity assertion sampled it, so the test now measures maximum displacement across contact. A press two ticks after starting was inside buffer range. A one-tick press verified expiry while the later valid press still queued. The normal macOS export failed due to missing macos.zip. The local bundled game pack matched combat.pck byte for byte.

## Controller-first regression • 0.2.1

All nine final Godot 4.8 headless runs returned zero at fixed 30, 60 and 120 FPS with 60 Hz physics. Each controller run executed 31 checks. The original combat and trail scripts also passed at every rate. The existing headless CA lookup warning persisted. No gameplay script errors or leak warnings remained.

| Checks | Observed result | Method |
|---|---|---|
| P01–P06 | Connection handler selected a device, PS and Xbox prompt sets matched, D-pad and stick navigated, confirm opened settings | Synthetic |
| P07–P12 | Swapped bindings, changed dead zone, reloaded saved preference, toggled vibration, restored defaults and backed out | Synthetic |
| P13–P19 | Entered yard, held attack left 92 HP, combo left 58 HP, drift rejected, analog speed 149.33, D-pad speed −280, jump rose | Synthetic |
| P20–P27 | Pause and resume without jumping, fresh dummy on restart, keyboard and pad switching, disconnect pause, reconnect and return to title | Synthetic events and direct connection callbacks |
| P28–P31 | Held direction delayed then repeated, swapped South attacked and West jumped | Synthetic |
| Desktop | Godot logged PS4 Controller. PlayStation labels and visible focus appeared. Verified illustrated forest and stone surfaces in a separate preview. | macOS runtime inspection |
| Physical controller | User confirmed movement, menu operation, jumping and combat on the detected controller | User report |

Hardware reconnect, physical rumble, Xbox and generic hardware remain unverified. Dodge awaits implementation. Retest actual controller families where available, including hot-plug during a swing, reconnect while paused, reset, drift and vibration. Simulated input cannot establish motor response, latency or physical comfort. The final pack was refreshed after correcting the initial footer. The keyboard-only headless runs cannot detect a real controller.

Fixed an unused Button allocation reported as a leak, duplicate Restart wording and the initial back label. The new input branch retains the existing movement and combat tests. No distribution release was built.

## Phase 2.2 • macOS Apple M2, Godot 4.8 stable

Ran tests/trail.gd, tests/combat.gd, tests/controller.gd and tests/feedback.gd with --headless --fixed-fps 30, 60 and 120 at 60 Hz physics. All 12 final runs returned zero and reached their last assertion. The headless CA lookup diagnostic persisted. No script failures. Scene tests use temporary mix cues.

| Scope | Evidence | Result |
|---|---|---|
| Movement and combat | Trail T01–T19 and combat C01–C26 including airtime, walls, complete 34 HP combo, direction and reset | Pass |
| Controller | P01–P31 including analog, D-pad, hold suppression, navigation, switching and disconnect callbacks | Pass with synthetic events |
| Character | V01–V08 verified idle, three attack stages, walk, run, rise, fall and both reaction hooks | Pass |
| Haptics | H01–H08 verified no miss pulse, light/reverse/finish order, strong channel 0.08/0.40/0.72 at default intensity, no connected test device, disable, landing and cancellation on pause or disconnect | Pass for software behavior |
| Audio | A01–A12 verified title playback, settings, master adjustment, independent mute and persistence, overlapping transition, settled yard and forest loops, movement, impact, UI and bounded voices | Pass for routing and temporary cues only |
| Visual review | Desktop trail and packaged gallery captures show illustrated hero, independent sword, 92/82/66 HP and Audio Settings | Pass for prototype |
| Physical PS4 Controller | Runtime detected PS4 Controller and reported vibration supported. User felt vibration but reported similar strikes. Changed pulse lengths and added finishing aftershock | Initial feedback confirmed, revised feel pending |
| Music, effects and other hardware | Generated recordings could not be saved locally. No Xbox or generic hardware tested | Pending |

The first finishing strike capture showed the sword overhead after damage. Moved the raised pose into startup, recaptured the active lunge and verified the displayed 66 HP. Redirected the ascent blade away from the face and enabled mipmaps. Fast forced --quit-after exits showed WAV playback references during shutdown. Added a mixer drain on normal close and in test teardown. The title Exit check and all final suites closed cleanly. The local desktop app was opened and the final pack compared byte for byte. The final shutdown change was tested headlessly.
