#!/bin/sh
# Local Godot development wrapper. This does not install export templates.
set -eu
: "${GODOT:?Set GODOT to the Godot 4.8 executable}"
case "$("$GODOT" --version)" in
  4.8.stable.*) ;;
  *) echo "Expected Godot 4.8 stable" >&2; exit 1 ;;
esac
dest=builds/BlackBloom61B.app
if test -e "$dest"; then
  echo "The 61B bundle already exists. Preserve it before creating another." >&2
  exit 1
fi
mkdir -p builds
stage=$(mktemp -d builds/.quality.XXXXXX)
trap 'rm -rf "$stage"' EXIT
export HOME="$PWD/$stage/home"
mkdir -p "$HOME/Library/Caches/Godot" "$HOME/Library/Application Support/BlackBloom"
app="$stage/BlackBloom61B.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
"$GODOT" --headless --import --log-file "$HOME/import.log"
"$GODOT" --headless --export-pack macOS "$app/Resources/game.pck" --log-file "$HOME/pack.log"
if grep -E 'ERROR:|SCRIPT ERROR' "$HOME/import.log" "$HOME/pack.log"; then exit 1; fi
ditto "$(dirname "$GODOT")/../.." "$app/Resources/Godot.app"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>BlackBloom</string>
<key>CFBundleName</key><string>Black Bloom</string>
<key>CFBundleIdentifier</key><string>game.blackbloom.phase61b</string>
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
mv "$stage/BlackBloom61B.app" "$dest"
