# Black Bloom 0.6.1B · Acceptance

**FAIL · Keep Phase 6.1 active.** Gameplay remains completable. The historical stall, intermittent runtime diagnostic, final graphical repeatability, physical controller checks and release export remain open. No approval or Phase 7 transition.

The remediation branch starts from clean e76d789fa1045abe2c894991c4663b4df5508ff0. Source commit 7989e9b was pushed on feature/phase-6-1-quality-remediation. Original BlackBloom61.app pack SHA-256 remained e86857ea34c2139637ef13a4fc40cf36c9d86dd01fdc78fb1381ec0183e0059c. Separate BlackBloom61B.app debug pack SHA-256 is 1aa71c9e63fa3d0afc8280d25b19a23813d5134e16e10713ec843780fbc873cb.

## Visual review and defects

The local evidence package contains Comparisons.html and 1280×720 screenshots of the nine regions at 1× camera zoom. Original audit frames are under before/, remediation captures under shots/. Capture timing varies. The complete comparison set comes from the first remediation candidate, with some early frames refreshed by the final run. The final change moved material binding to scene entry and kept the combat effect behind a uniform. The final build did not complete a fresh set of equivalent pictures.

| ID | Severity and location | Evidence and recommendation | Result |
|---|---|---|---|
| V01 | Moderate · Gate, Pass, Village | Changed carved stone and moss spans, replaced repeated arch silhouettes with trees and suspended orchids, cleared the loft and lifted Bite warning. Similar foliage remains and the loft silhouette could use greater contrast. | PASS WITH MINOR ISSUES |
| V02 | Minor · Ravine, Forest, Fortress | Reduced foreground duplication, opened the bridge view, varied forest canopy and pennant scale. Reused brick fragments still show under the fortress. | PASS WITH MINOR ISSUES |
| V03 | Moderate · Mountain and Sanctum | Changed seams and varied rock undersides, tint and depth independently from collisions. Repeated turquoise fissures are still recognizable. Commission additional rock profiles before final art sign-off. | PASS WITH MINOR ISSUES |
| V04 | Major · Temple | Eight-point gold star, pink petal fan and three cyan waves. Wrong turn uses × and warm ring. Correct turn lights the wheel and numbers its label. River → Star → Flower unchanged. Check Temple06, RiverLit and Pearl61. | PASS |
| V05 | Major · Guardian | Inspected Stone fist, Heel, Fault and Starfall windups. Cool local contour follows hero and sword, preserving ground and vertical warnings. No global brightening. Continuous visibility through every attack frame on the final pack requires another review. | NOT VERIFIED |
| V06 | Moderate · Ending | Existing fern and missing Guardian remnant remain a composition issue. Verify the intended staging before changing the ending. | NOT VERIFIED |

Terrain bodies, scene camera limits, player physics, attack damage, puzzle order, Queen AI and sound assets were retained. The visual changes use existing painted atlases, new code-drawn inlays and shaders. No production animation sign-off is implied.

## Rendering and interruption findings

Apple M2, OpenGL 4.1 Metal 90.5 Compatibility, Godot 4.8 stable. Monotonic microseconds join engine process, physics and post-draw samples. The CSV records focus, drawable flag, mode, visibility, pause, memory, resources, object count, measured viewport render time, pipeline monitors, game clock, position and health. Separate ps samples record elapsed time, CPU, RSS, CPU time and page-ins. FPS uses count divided by elapsed duration. Percentiles use nearest rank. The first zero interval is excluded. Gaps are retained. Cold means fresh process with no OS cache purge. Review images used fixed stepping and were excluded.

| Run | Draw intervals | FPS | P50 ms | P90 | P95 | P99 | Max ms | >8.33 | >16.67 | >100 | >1000 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Initial cold | 13534 | 118.02 | 8.315 | 12.990 | 13.227 | 13.688 | 1278.404 | 6766 | 12 | 2 | 1 |
| Initial warm | 13533 | 117.75 | 8.209 | 12.823 | 13.031 | 13.603 | 1026.557 | 6730 | 16 | 3 | 1 |
| Initial lifecycle | 10382 | 81.36 | 8.581 | 13.015 | 13.317 | 13.836 | 31442.167 | 5263 | 52 | 10 | 5 |
| Final warm | 13722 | 105.22 | 8.491 | 12.900 | 13.147 | 13.565 | 12921.212 | 6870 | 21 | 4 | 3 |
| Final warm Guardian | 2176 | 120.00 | 8.263 | 13.048 | 13.248 | 13.556 | 13.928 | 1088 | 0 | 0 | 0 |
| Final warm ravine repeats | 3469 | 115.25 | 8.832 | 12.387 | 12.503 | 12.700 | 1145.650 | 1738 | 3 | 1 | 1 |

**P01 · High · PASS WITH MINOR ISSUES for the tested pause behavior.** The game now opens the existing pause menu when focus or drawing is lost and requires explicit resume. Deferred jumps, attacks and dodges are cleared. Manual pause and dialogue ownership are preserved. Triggering depends on lifecycle signals and drawable state, with no slow-frame threshold. Initial actual minimize/restore tests at the bridge and Guardian both preserved position, HP, combat clock and checkpoint. During a 31.44 s draw gap near the ending, physics callbacks continued while the game clock stayed fixed. The final warm run had three unavailable intervals in Pass, Village and Ravine. No change in game time, horizontal position or health occurred inside those windows. Three of 2,297 unavailable samples preceded the pause flag. Sample timing alone cannot certify every OS transition.

**P02 · High · NOT VERIFIED.** The old film61.log reported 1,909.666 ms among 3,557 waterfall intervals. The subsequent proof61.log maximum was 33.854 ms. The original test measures 32 seconds of alternating half-stick input after a 90-tick settle, before JPEG capture. Two independent attempts at this same stimulus failed to complete amid window and dialogue interruptions. Repeated bridge crossings in the extended paths are different tests. The final warm 1,145.65 ms ravine gap overlaps loss of drawing. There is no historic visibility trace linking these events. Re-run the original loop in an uninterrupted window with presentation, filesystem and shader tracing. Retain the historical issue.

**P03 · High · NOT VERIFIED.** Initial cold Guardian entry had a 352.99 ms gap near the x=9450 trigger, measured viewport CPU time up to 348.949 ms and no texture or resource increase across the gap. The material is now prepared at entry. The final warm Guardian maximum was 13.928 ms. The initial warm maximum was already 49.053 ms. A controlled cold comparison is still required. Final warm scene entry took 1,004.941 ms around confirm, with a draw gap of 1,003.145 ms, 124 additional resources and 219,275,166 extra texture bytes. Profile synchronous decoding and upload before changing loading behavior.

Final warm mean CPU was 34.86%, peak 75.3%, peak RSS 416.69 MiB, static memory 98.5 MiB, maximum draw calls 248, peak measured viewport render CPU 54.864 ms and zero observed page-ins. GPU and pipeline counters stayed zero. GPU time, shader compilation, physical presentation latency, per-thread background work, disk stalls, cleanup and OS suspension remain NOT VERIFIED. CPU sampling cannot rule these out.

**P04 · High · FAIL.** The core/templates/self_list.h:56 condition recurred in the initial lifecycle test and in incomplete final probes. One interrupted waterfall probe reported resources in use on exit. Retain diagnostics and obtain a debugger backtrace across focus, resize and shutdown. Do not treat exit code zero as completion. Only the final warm route recorded DONE 0 in that batch. Cold, lifecycle, review and both isolated ravine attempts have incomplete logs. Their older CSVs were excluded. The final cold log recorded a 143,523.240 ms gap at the ravine during the prolonged loss of drawing. The route reached the temple but did not record an ending. No complete percentile series is available for that attempt.

## Gameplay and repeatability

The initial candidate completed four graphical routes with 25,912 paired physics samples and zero proximity events. The final warm completion recorded 7,695 pairs with minimum separation 68.93 and zero events using |dx| < 42 and |dy| < 113. The Guardian passed three phases. Four final graphical completions remain NOT VERIFIED.

**Regression · PASS.** All 68 original invocations returned 2,089 passing assertion lines, including combat, both temple input paths, checkpoint restoration, collectible persistence, audio and replay. Ten additional interruption and temple checks passed. In separate packaged test processes Continue restored 34 HP and the previous Guardian victory after a corrupted generation 16. Completing dialogue rewrote the latest generation without altering generation 15. Only isolated archive fixtures were used. The audio files and Queen code have no diff from e76d789.

See Controller.md and Release.md. Use a separate macOS test account and isolated test slots. Run tests/verify_refinement.sh with GODOT set to the exact 4.8 executable and run tests/quality61b.gd headlessly at fixed 60. The latter exercises pause ownership, input clearing and symbol feedback. For a new development bundle run tests/package_quality.sh only at an unused destination. The evidence archive contains the external route and waterfall probes, before/after screenshots, per-run CSVs, interactive Performance.html, diagnostics and the historical logs. Never substitute fixed stepping for performance data.

**Recommendation · FAIL.** Keep the branch available for testing. Close P02–P04, repeat the final graphical and physical checks, review the remaining art and verify the real release export before approval.
