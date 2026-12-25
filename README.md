# Black Bloom • The Last Bloom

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
