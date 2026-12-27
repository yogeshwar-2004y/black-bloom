# Black Bloom • Project audit | 27 December 2026

**Decision • FAIL for production acceptance.** Keep 6.1 active. This is a design review of 0992717. No game changes or new benchmark pairs. The [reference viewer](VISUAL_BEFORE_AFTER/index.html) distinguishes old captures from the 6.1B candidate. [Register](CROSS_PHASE_DEFECT_REGISTER.md) assigns fixes and tests. [Regression](REGRESSION_REPORT.md) separates current results from earlier Mac evidence.

## What the repository contains

[Inventory](INVENTORY.csv) indexes 633 tracked paths at the pinned revision by hash, including imports, documentation, media, source symbols, PNG dimensions and Ogg stream metadata. [Scene map](SCENES.csv) resolves direct scene references for 17 game scenes and one test scene. None missing. Dynamic loads require separate runtime checks. [Event index](EVENTS.csv) locates 121 matching lines, including multi-page conversations on single lines. It is a source navigation aid. [Continuity](CHAPTER_CONTINUITY_MATRIX.md) describes cause and order, [objectives](CHAPTER_OBJECTIVES.md) gives the player-facing edit, [story](BLACK_BLOOM_STORY_BIBLE.md) defines the proposed ending and [art](BLACK_BLOOM_ART_BIBLE.md) defines acceptance.

- 61 gameplay GDScripts, 8 shaders, 44 art PNGs and 76 Ogg files. All 120 have import sidecars. Inspect source cells alongside code. Hero poses come from foot and grip coordinates, enemies and companions from atlas regions and procedural motion. Counting animation files misses this work.
- 31 test GDScripts and seven shell scripts, including packaging tools. The baseline contains 85 documentation PNGs. File indexing covers archived material including the movie. Manual visual review sampled stills and traced code. It does not certify every animation frame, play the whole movie or audition every stem.
- Existing README, phase notes and [6.1B acceptance](../quality61b/Acceptance.md) describe different builds. The legacy Title frame shows New Game. The present menu creates Movement Test first, then exposes tests, settings and individual chapter starts. Use menu.gd for current behavior. The refined mountain still has open findings.

## Art direction by playable surface

| Surface and evidence | What reads at gameplay scale | What needs a benchmark |
|---|---|---|
| Title, pause, controls and audio • ui/menu, utilities/forest | A moon, canopy and temple immediately suggest a destination. Warm focus separates from cool night. | Title marks The Last Bloom before the journey. The test list undermines the opening. Test longest Continue label, remaps, disconnect, focus restoration and user mix panels. |
| 1 • ForestTrail | Painted grove, carved edges and suspended roots are a stronger opening than the old flat title. The lamp gate gives scale. | The movement sandbox has no village crisis. Compare the dark lower stone repetition with Chera tile roofs. Keep it accessible as practice. |
| 2 / 2.2 • SwordYard and shared Figure | Vermilion cloth carries direction. Separate sword grip allows a consistent weapon. | Practice overlays dominate. Inspect quick → reverse → finisher, air, land, damage and dodge on both facings. Check foot drift behind the moving blade. |
| 3 • Grove, Sanctum | Stalker crouch and heavy root mass read differently. Gold warning text and central stone ring focus the duel. | Bark, bronze and scarf meet in Root Sweep. Compare against local mountain rim and check overlap throughout a lunge. The Lotus entrance belongs to the later traversal scene. |
| 4 / 4.2 • Living | Warm village to blue water makes a distinct departure. The raft has a convincing low profile but competes with foam. | Ten profiles use six plates. Observe birds, monkey, peacock and grazing animal at state boundaries. Compare ropes, broken and stone spans, waterfall depth, vine and upper wall exit. |
| 5 • Chola | Pressed gold, tiger, red standards and lamps carry the court into the hall. Portrait draws attention to the Queen. | Compare guard against terracotta and hero behind foliage. Check roof edge, alert, suspicion, speaker and choice focus simultaneously. |
| 5.1 • Expedition | Storm light frames the Crown. Ward and sail tell which character is acting. Gate relief dwarfs the pair. | Inspect wrist exchange, pole contact, cloth at shore, moving boat shadow, wave warning and reveal camera handback. |
| 6 / 6.1 / B • Mountain | Blue shafts and amber lamps clarify the temple. Distinct wheel motifs and cool hero contour are already present. | Compare all nine views below. A bright fern replaces the focal flower in the heart shot. Candidate stills cannot certify sustained visibility or final build stability. |

## Mountain shot list

1. Mountain Gate • match the last elephant doorway to the fins and star. Preserve the paired entrance silhouette.
2. Forgotten Pass • isolate the wolf's chin from grass and make the jump lip brighter than distant masonry.
3. Abandoned Village • leave negative space below the loft. Give kiln and roof different values.
4. Waterfall Ravine • retain the opening between spans. Check lift against foam at both endpoints.
5. Ancient Temple • preserve gold rays, fan and waves, wrong × and numbered correct lights. Test desaturated and with the player standing on the left symbol.
6. Sacred Forest • deer and scarlet wolf must have different motion onset. Keep the resting pair visible beneath canopy.
7. Ruined Fortress • repeated brick ends and banners need individual breaches. Hammer silhouette has priority.
8. Cursed Mountain • check falling warning against bright fissures in motion.
9. Mountain Sanctum • inspect fist, heel, fault and star rain separately. Recover the heart as the final point of focus before dawn.

## Sound, transitions and save boundaries

Soundscape, wood/zones and journey/beast coordinate theme, zone beds, ducking and cue changes. Ogg folders contain 5 music, 3 ambience, 38 SFX, 10 Chola, 14 journey and 6 mountain files. Retain the previously reviewed mix and separate haptics. Listen at village → falls → canopy, alert → court, wave three → release and heart → dawn. Check sustained wind, masking, pause, independent mute, loop seams and duplicate players. Prior human feedback covered selected mountain recordings only.

Forest lamps and voyage checkpoints do not imply a global campaign slot. Mountain Archive supports local continuation and replay. Preserve that label. Story transitions cross scene boundaries in a different order from release numbering. Keep every direct entry usable with no preceding optional discovery.

## Stage D capture contract • pending approval

Use the same Godot 4.8 Mac, 1280 × 720 viewport, normal in-game zoom for each scene, identical camera transform, player position, facing, phase, weather seed where available and input device per pair. Log build hash, timestamp, scene, actor positions, zoom, state/frame and HUD. Capture original PNG plus short lead-in and recovery. Reject unmatched pairs. Keep normal HUD and add a clean duplicate only for edge inspection.

| Pair | Locked moment |
|---|---|
| 01 | ForestTrail, lamp gate idle plus title focus |
| 02 / 22 | SwordYard dummy, quick contact and reverse recovery |
| 03 | Sanctum, Root Sweep telegraph with overlap |
| 04 / 42 | Living, Chera threshold and raft midpoint |
| 05 | Chola fort pillar at first suspicion, then first audience |
| 51 | Expedition, third crest with ward |
| 06 / 61 / B | Temple wrong and first right, Fault windup, star impact, heart page one |

For each pair verify alpha against light and dark, planted foot, grip, collision overlay, camera bounds, telegraph clearance, import and export diagnostics, asset memory and cold/warm frame traces. Compare focused frames to 16.67 and 8.33 ms separately. Preserve focus-loss pause. Run [regressions](REGRESSION_REPORT.md) and obtain human review before the next chapter. No Stage E batch replacement.
