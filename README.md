# Black Bloom · The Forgotten Kingdom · 0.6.1

Launch builds/BlackBloom61.app on the development Mac. Choose **Forgotten Kingdom** or **Continue Kingdom**. At the gate press Y, Triangle or E. Confirm with A, Cross or Enter. Select the physical controller family under Input Settings → Button labels if Auto is wrong.

[Refinement guide](docs/refinement.md) · [Silent gameplay recording](docs/refinement/ForgottenKingdom61.mp4) · [Test results](docs/testing-report.md) · [Limitations](docs/known-issues.md)

Run sh tests/package_refinement.sh with GODOT set to the Godot 4.8 executable after importing assets. This builds an unsigned local debug wrapper. Preserve older builds and quit the target app before staging another export.

## Previous version

# Black Bloom · The Forgotten Kingdom · 0.6.0

Open builds/BlackBloom06.app and choose **Forgotten Kingdom**, or cross after the keepers’ conversation in The Queen’s Journey. Use Y / Triangle / E at the seal. Build on Mac with Godot 4.8 by setting GODOT to the executable and running sh tests/package_mountain.sh after importing resources.

[Guide and screenshots](docs/forgotten-kingdom.md) · [Tests](docs/testing-report.md) · [Limitations](docs/known-issues.md)

## Earlier builds

# Black Bloom • The Queen’s Journey • 0.5.1

Open builds/BlackBloom51.app and choose **The Queen’s Journey**. Use Y / Triangle / E to begin. Advance with A or X, Cross or Square, or Enter. Reach the mountain gate together. The previous chapters remain in the menu.

[Route and screenshots](docs/queens-journey.md) · [Testing](docs/testing-report.md) · [Limitations](docs/known-issues.md)

## Previous versions

# Black Bloom • A Kingdom of Secrets • 0.5.0

Launch builds/BlackBloom50.app. Choose **Chola Kingdom** for a fresh run or **Take the Chola road** after Guardian victory. Walk east to the first sentry. Use Y / Triangle / E to talk and LT / L2 / Ctrl to sneak. Select Xbox labels in Input Settings if macOS identifies the controller as PlayStation.

[Route and screenshots](docs/chola-world-design.md) · [Controls](docs/controls.md) · [Tests](docs/testing-report.md) · [Limitations](docs/known-issues.md)

![Audience](docs/chola/bb-Audience50.png)

## Earlier builds

# Black Bloom • Phase 4 expansion • 0.4.2

Open builds/BlackBloom42.app and choose **Living Forest**. Below the first rope bridge, board the raft and press Y / Triangle / E. The original upper river crossing remains playable. The hero uses a larger visual scale across every scene.

[Travel guide](docs/travel-system.md) · [Scale comparison](docs/character-design.md) · [Test evidence](docs/testing-report.md)

![Raft journey](docs/travel/bb-Raft42.png)

The following notes describe earlier builds.

# Black Bloom • Phase 4 • 0.4.1

**Interrupted 0.4.0 run** — Open ResumeSanctum.app beside BlackBloom41.app to reconstruct both abilities and four seeds at the final lamp. Press Y to enter. Keep the two apps together. The shortcut always recreates this fixed checkpoint.

Open builds/BlackBloom41.app on the development Mac and choose **Living Forest**. Travel from Chera to the Lotus Sanctum. Collect three blue fruits for Double Jump and three amber fruits for Wall Grip. Lamp progress lasts through retries until you return to title or quit.

[Route and screenshots](docs/living-forest.md) · [Testing](docs/testing-report.md) · [Known issues](docs/known-issues.md)

![River Crossing](docs/phase4/bb-River40.png)

Earlier builds and development notes follow.

# Black Bloom • The Last Bloom

## Phase 3 • 0.3.0

Open builds/BlackBloom30.app on the development Mac and select **Dark Forest**. Approach the Stalker and tap West (Square or X) for each sword hit. Use South to jump, East to dodge and North to enter the Lotus Sanctum after the kill. Keyboard equivalents are J, Space, Shift and E. Start or Escape pauses. Retry resets the current encounter.

![Guardian](docs/phase3/bb-LiveRootSweep.png)

[AI](docs/enemy-ai.md) · [Health](docs/player-health.md) · [Dodge](docs/dodge-system.md) · [Boss guide](docs/boss-combat.md) · [Controller evidence](docs/controller-testing.md) · [Tests](docs/testing-report.md)

Use Godot 4.8 stable. Set GODOT to the local binary and run sh tests/package_local.sh to rebuild this development bundle. Earlier versions below describe their original builds and scripts. Include AGENTS.md in future development prompts.

## Phase 2.2 • 0.2.2

Launch **builds/BlackBloom22Refined.app** on the development Mac. Movement Test plays the 90-second forest arrangement. Combat Test plays the faster yard variation. The title plays a quieter theme. All three are original temporary compositions. Audio Settings on the title and pause menus offers independent Master, Music, SFX and Ambience levels. Existing settings carry forward.

Arulvendan's artwork is 18% larger with unchanged physics and weapon damage. Compare [before](docs/refinement/bb-ForestBefore.png) and [after](docs/refinement/bb-ForestAfter.png) at 1× zoom.

![Finisher](docs/refinement/bb-FinishAfter.png)

[Character](docs/character-design.md) · [Animation](docs/animation-system.md) · [Haptics](docs/controller-haptics.md) · [Audio](docs/audio-system.md) · [Tests](docs/testing-report.md)

Use the verification loop below and the packaged mix check in the testing report. The current package script produces BlackBloom22Refined.app. With templates installed use builds/BlackBloom22Release.app for the release path. Follow AGENTS.md in every future phase.

## Previous milestones

## Controller-first build • 0.2.1

Launch builds/BlackBloomInput.app. Choose Movement Test, Combat Test or Input Settings. Pause also offers Input Settings. See [controls](docs/controls.md) for the layout. Earlier releases below are historical.

![Sacred Grove movement test](docs/SacredGrove.png)

Apply [the permanent project requirements](AGENTS.md) to every future development prompt. See [art direction](docs/visual-integration.md) and [verification](docs/testing-report.md).

From the project root use Godot 4.8 stable with the Compatibility renderer.

```sh
export GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --editor --quit
for rate in 30 60 120; do
  for suite in controller combat trail feedback guardian journey; do
    "$GODOT" --headless --fixed-fps "$rate" --script "tests/$suite.gd" || exit 1
  done
done
sh tests/package_local.sh
```

With matching export templates installed, run `"$GODOT" --headless --export-release macOS builds/BlackBloomInputRelease.app` for a release build.

## Phase 2 • Sword combat • 0.2.0

Launch builds/BlackBloomCombat.app or import project.godot in Godot 4.8 stable and press F5. Select Combat Test. Tap J or left click three times, roughly 0.3 seconds apart. The dummy should show 66 HP. R resets the yard. Movement Test opens the original forest trail.

![Finishing strike](docs/Strike3.png)

See docs/combat-system.md and docs/testing-report.md. The verification commands below still apply. Add `"$GODOT" --headless --fixed-fps 60 --script tests/combat.gd`. The current packager builds BlackBloomCombat.app and preserves BlackBloomLocal.app. Use the following commands for a release after installing the Godot 4.8 stable templates.

```sh
cd /Users/yogeshwarsakthi/Downloads/bb/BlackBloom
GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --export-release macOS builds/BlackBloomCombatRelease.app
open builds/BlackBloomCombatRelease.app
```

## Phase 1 archive • original build and setup

Phase 1, version 0.1.0. Guide Arulvendan from the Chera village forest to the hanging lamp. Cross the first ledge, drop into the basin and jump up four steps. The lamp marks the end of this movement prototype. There is no combat or progression.

![Trail](docs/ForestTrail.png)

## Play

Open builds/BlackBloomLocal.app on the development Mac. See builds/README.md for packaging details. Alternatively import project.godot in Godot 4.8 stable (standard edition, Compatibility renderer) and press F5. No plugins required.

Move with A/D or arrows, jump with Space, pause with Esc and restart with R. E is reserved. See docs/controls.md.

## Verify and export

Set GODOT to the absolute Godot executable path. Run from the repository root.

```sh
export GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --editor --quit
"$GODOT" --headless --fixed-fps 60 --script tests/trail.gd
sh tests/package_local.sh
```

For a smaller release, install the matching 4.8.stable export templates through Godot's Manage Export Templates dialog. Run the following from the project root and smoke test the new application separately.

```sh
"$GODOT" --headless --export-release macOS builds/BlackBloom.app
open builds/BlackBloom.app
```

See docs/testing-report.md for evidence and docs/known-issues.md for limitations. Generated binaries stay local. To publish source to an empty repository, run `git remote add origin <repository-url>` then `git push -u origin main`.
