# The Other Bed • playable review

Worktree BlackBloomCampaign on feature/unified-campaign at 975f70e4495a4dc959d1b0f3905e74c602c167ed. No commit or push. Earlier campaign documents and QA remain the pre-Chapter 6 record. See [DESIGN.md](DESIGN.md) for the proposal and rationale.

## Play

Resume at dawn and walk to the open heart. Use Interact (E or controller north) at the stone palm. Confirm the five lines to begin. Use jump twice to cover the broken road. On the right, follow the lotus, enlist the Queen, jump across the two lifted ledges and lock the pin. Let her rejoin you before inspecting the roots. Open the outlet above the right ledge, then return left to release the garden reserve. Watch the veins and examine the outflow together. The last checkpoint stays in this room.

## Review by stage

| Stage | Files relative to the project | Behaviour |
|---|---|---|
| Dawn and custody | scripts/mountain/region.gd, scripts/mountain/hud.gd, scripts/campaign/campaign.gd | The existing heart and flag 12 remain intact. A subsequent stone palm dialogue adopts the natural release and dry cup from the proposed story bible. Its final line commits a single intact seed in Arulvendan’s care. The sprout visually indicates viability. |
| Return and descent | scenes/levels/other_bed.tscn, scripts/bed/region.gd, scripts/bed/terrain.gd, scripts/ui/menu.gd | Short playable return with compressed geography, companion counterweight, jumping, lock, reunion, ordered valves, pause and recovery. |
| Presentation | scripts/bed/vista.gd, scripts/bed/hud.gd, assets/bed/palm.png, vault.png and roots.png | Three new generated painted illustrations, moving particles and flow effects, reused animation and scenery, restored water ambience. |
| Tests | tests/other_bed.gd, tests/verify_other_bed.sh | Isolated copies of the earlier dawn record, minimal legacy fixture, real input traversal, forced fall and death, cancelled interactions, checkpoints and rollback. |

## Save contract

Campaign schema 1 with place bed and an integer bed milestone. The untouched embedded mountain archive must contain the completed heart. Earlier slots need no new field. Custody follows from entry, with no inventory quantity. The existing v1 files receive no new flags. Older builds cannot resume the new location. Use separate backups before downgrading. Checkpoint HP, max HP and skills derive from the preserved dawn record. Interrupted conversations restart. Positions and bridge geometry reconstruct from safe anchors.

| bed | State |
|---|---|
| 0 | On the return road with the seed |
| 1 | Through the lotus arch |
| 2 | Queen holding the counterweight |
| 3 | Crossing locked |
| 4 | Bed inspected |
| 5 | Outlet open |
| 6 | Water released, observation replayable |
| 7 | Decision made, still in Chola |

## Verification

Godot 4.8 stable 6b1d9928d with isolated saves. Set GODOT to the executable. Run sh tests/verify_other_bed.sh, sh tests/verify_campaign.sh and sh tests/verify_refinement.sh with a fresh BB_TEST_ARCHIVE prefix for the latter.

- [Chapter 6](qa/chapter6.txt) passed 62 checks per fixed 30, 60 and 120 FPS. All eight saved milestones reload. The minimal legacy fixture has no optional mountain memories.
- [Campaign](qa/campaign.txt) passed 356 checks including shared-slot traversal through dawn. [Regression](qa/regression.txt) passed 2,089 checks across 68 runs. The Chapter 6 route begins from a copy of the recorded dawn save. These are separate suites.
- [Graphical run](qa/render.log) passed 48 checks including eight 1280 × 720 captures in a disposable project copy on Apple M2, OpenGL compatibility via Metal. Keyboard and synthetic pad inputs drove the game. The later bridge cleanup and expanded checkpoint checks were verified headlessly. No manual hardware controller, haptics, full manual playthrough or sustained performance claim.
- The first reunion test sampled too early. The game now checks distance before inspection, and the test checks early rejection and subsequent reunion. The expanded 120 FPS run exhausted the original 6,000 frame allowance, causing forced shutdown warnings. The full suite passed with a 12,000 frame cap. Final logs contain no error or warning lines.

[Stone palm](qa/Palm.png) • [Coast](qa/Pass.png) • [Lotus passage](qa/Lotus.png) • [Counterweight](qa/Chain.png) • [Crossing](qa/Crossing.png) • [Filtration](qa/Filtration.png) • [Decision](qa/Decision.png) • [Restored bed](qa/Channel.png)

## Limits and decisions

The dry channel containing surviving roots is an interpretation of the shared springs and the second bed. It lets the pair restore filtration while preserving the single seed for Chera. The identity behind the erasure and the second star remain unresolved. There is no planting, cure, journey home or Chapter 7 scene.

This short traversal and puzzle chapter has no new enemy encounter. The coast and arch use existing scenery. The palm is a still cut-in with dialogue, the Queen uses an existing assistance pose and the channel uses painted water with procedural streaks and a timed reveal. These are first-pass treatments. For production replace the still with a seed-to-cup performance, author the Queen’s chain grip and release, align machinery animation with collision throughout the lift and refine the dry-to-wet transition with separate water and root layers. No production art sign-off.
