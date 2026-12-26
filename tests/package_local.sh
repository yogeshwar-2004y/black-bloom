#!/bin/sh
set -eu
: "${GODOT:?Set GODOT to the Godot executable}"
mkdir -p builds
"$GODOT" --headless --log-file /tmp/blackbloom-pack.log --export-pack macOS builds/bloom42.pck
app=builds/BlackBloom42.app/Contents
mkdir -p "$app/MacOS" "$app/Resources"
ditto "$(dirname "$GODOT")/../.." "$app/Resources/Godot.app"
cp builds/bloom42.pck "$app/Resources/game.new"
mv "$app/Resources/game.new" "$app/Resources/game.pck"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>BlackBloom</string>
<key>CFBundleName</key><string>Black Bloom</string>
<key>CFBundleIdentifier</key><string>game.blackbloom.phase42</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.4.2</string>
<key>CFBundleVersion</key><string>1</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
cat > "$app/MacOS/BlackBloom" <<'LAUNCH'
#!/bin/sh
cd "$(dirname "$0")" || exit 1
exec ../Resources/Godot.app/Contents/MacOS/Godot --main-pack ../Resources/game.pck "$@"
LAUNCH
chmod +x "$app/MacOS/BlackBloom"

# Local recovery shortcut for the interrupted all-seed playthrough.
gate=builds/ResumeSanctum42.app/Contents
mkdir -p "$gate/MacOS"
sed 's/game.blackbloom.phase42/game.blackbloom.recover42/; s/Black Bloom/Resume Sanctum/' "$app/Info.plist" > "$gate/Info.plist"
cat > "$gate/MacOS/BlackBloom" <<'LAUNCH'
#!/bin/sh
cd "$(dirname "$0")" || exit 1
exec ../../../BlackBloom42.app/Contents/MacOS/BlackBloom "$@" -- --recover-sanctum
LAUNCH
chmod +x "$gate/MacOS/BlackBloom"
