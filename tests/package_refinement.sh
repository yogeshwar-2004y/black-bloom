#!/bin/sh
set -eu
: "${GODOT:?Set GODOT to the Godot executable}"
mkdir -p builds
if [ -d builds/BlackBloom61.app ]; then
	echo "Preserve the existing bundle. Move it aside after quitting before rebuilding." >&2
	exit 1
fi
# Isolate editor cache, help and ObjectDB data from the player's Library.
cache=$(mktemp -d "/tmp/blackbloom-export.XXXXXX")
trap 'rm -rf "$cache"' EXIT
export HOME="$cache"
mkdir -p "$HOME/Library/Caches/Godot" "$HOME/Library/Application Support/BlackBloom"
"$GODOT" --headless --log-file /tmp/blackbloom-pack61.log --export-pack macOS builds/bloom61.pck
app=builds/BlackBloom61.app/Contents
mkdir -p "$app/MacOS" "$app/Resources"
ditto "$(dirname "$GODOT")/../.." "$app/Resources/Godot.app"
cp builds/bloom61.pck "$app/Resources/game.new"
mv "$app/Resources/game.new" "$app/Resources/game.pck"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>BlackBloom</string>
<key>CFBundleName</key><string>Black Bloom</string>
<key>CFBundleIdentifier</key><string>game.blackbloom.phase61</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.6.1</string>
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
