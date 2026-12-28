# Unified campaign verification

Branch `feature/unified-campaign` • HEAD `975f70e4495a4dc959d1b0f3905e74c602c167ed` • uncommitted

## Recovery

The isolated BlackBloomCampaign checkout retained the autoload, title scene, mountain archive codec, campaign manager, title and departure implementation, developer title fixture and both design documents. The region handoffs were absent. They were added in this worktree. The original BlackBloom checkout remains on the Stage E prototype branch with its historical evidence and local edits in place.

The recovered [campaign audit and diagram](CAMPAIGN.md) and [continuity plan](CONTINUITY.md) are unchanged. Their SHA-256 digests remain a133dd399fc955b9a1b9b1afac89b0dd790da257c9eca274242296b2e7ed91ea and 8097a8b209571d2ec5004ca557229e91154bbc87d996588fcbc782e8f2ef218c respectively. See [files](FILES.txt) for the inventory.

## What the player can do

PLAY GAME starts at the well in the first free slot. With a valid save it offers Resume and New Game. Multiple saves lead to a slot choice. SAVE THE GAME lists locations and checkpoint time, loads progress and lets the player start in a free slot. Unreadable files count as occupied. New Game requires confirmation to replace a used slot. Cancel has initial focus. The pause menu confirms a checkpoint update. Automatic saves rotate within the active journey. Time is recorded at checkpoints. A resume reconstructs safe positions and restarts unfinished short exchanges from their first line.

| Saved place | Scene under scenes/ | Next required action |
|---|---|---|
| well | main/departure.tscn | Finish the Chera departure |
| forest | levels/phase_4_living_forest.tscn | Defeat the Stalker, complete wind and root abilities and use the gate |
| sanctum | levels/phase_3_boss_arena.tscn | Defeat the Guardian |
| road | main/departure.tscn | Follow the stained water toward Chola |
| court | levels/chola.tscn | Present the sample, earn trust and open the lotus passage |
| voyage | levels/expedition.tscn | Complete departure, wood, crossing, shore and gate events with the Queen |
| mountain | levels/mountain.tscn | Defeat the Warden and finish examining the heart |

The Queen now says “Go east in my name” so the physician can retain her seal as established on departure. The opening and road exchanges use illustrated text screens. The former developer launcher remains in tests/fixtures and is excluded from the player export.

## Evidence

Godot 4.8 stable 6b1d9928d, 60 Hz physics. All save fixtures were isolated from player data.

| Automated check | Result |
|---|---|
| [Existing regression](qa/regression.txt) | 2,089 passing assertions in 68 runs, including regional gameplay, input, archive relaunch and audio |
| [Default test paths after adding campaign mode](qa/recheck.txt) | 810 repeated passes across five suites at 30, 60 and 120 fixed FPS, excluded from totals |
| [Campaign and interruption](qa/campaign.txt) | 50 campaign and 10 interruption and sluice checks at each of 30, 60 and 120 fixed FPS |
| [Shared slot traversal](qa/campaign.txt) | 176 passes at fixed 60 FPS in four Godot processes starting from the real title, including deliberate lethal damage, Queen crossing, the heart and a final dawn reload |

The targeted suite uses controlled positions and state to test failure paths, optional dialogue omission and checkpoints. The traversal uses synthetic gamepad input for the route and combat. It resumes the same slot at Chola, expedition and mountain entry. [Two consecutive save records](qa/dawn.txt) separately preserve Warden victory at generation 55 and completed dawn at 56. Both checksum layers were verified. The legacy v1 fixture restored 34 of 110 HP, optional flags, Queen placement and dawn. Writing the separate imported journey left the source hash unchanged. Interrupting the newest regular generation recovered its predecessor. Legacy time starts at import. No personal save was used.

Run `sh tests/verify_campaign.sh` with GODOT set to the executable. For the original suite set BB_TEST_ARCHIVE to a unique temporary file prefix and run `sh tests/verify_refinement.sh`. The first regression attempted to enter a developer level via Play and failed on Departure. Its second combat setup now loads the test level directly. An early standalone sluice test used archive mode without a valid story prefix and warned on write. The interruption probe now runs in its usual isolated mode with persistence disabled. Separate campaign and archive runs cover real disk writes. A forced early engine shutdown also emitted resource cleanup warnings. The final recorded suites and normal graphical exit have no error or warning lines.

## Graphical review and limits

[Render log](qa/render.log) records six original 1280 × 720 viewport captures in a temporary macOS export with a QA autoload, Apple M2, OpenGL compatibility via Metal. Automated keyboard events drove the screens. Visual inspection of the stills found readable prompts, clear focus and no clipped controls in these states.

[Title](qa/Title.png) • [Empty slots](qa/Empty.png) • [Chera](qa/Chera.png) • [Resume](qa/Resume.png) • [Replacement](qa/Replace.png) • [Saved journeys](qa/Saves.png)

No physical pad was detected. Live controller feel, haptics, manual end-to-end graphical play, animation smoothness and sustained Mac performance remain unverified. Fixed simulation rates do not measure frame pacing. The opening uses existing scenery. Bespoke village staging remains an art decision.

Dawn is the last playable event. The dark veins filter contamination while the organism remains rooted. Chapter 6 still needs the palace bed, the return passage and an approved seed source. Chapter 7 still needs planting at Chera, gradual recovery and the closing well scene. The final ending cannot yet be tested.
