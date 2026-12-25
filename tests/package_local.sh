#!/bin/sh
set -eu
: "${GODOT:?Set GODOT to the Godot executable}"
"$GODOT" --headless --log-file /tmp/blackbloom-pack.log --export-pack macOS builds/game.pck
app=builds/BlackBloomLocal.app/Contents
mkdir -p "$app/MacOS" "$app/Resources"
ditto "$(dirname "$GODOT")/../.." "$app/Resources/Godot.app"
cp builds/game.pck "$app/Resources/game.pck"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>BlackBloom</string>
<key>CFBundleName</key><string>Black Bloom</string>
<key>CFBundleIdentifier</key><string>game.blackbloom.local</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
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
