# Black Bloom 6.1B · macOS export gate

**FAIL.** The installed engine was 4.8.stable.official.6b1d9928d. The Mac export_templates directory was empty. The development wrapper contains the editor runtime and a separate game.pck. Its outer bundle is unsigned. Do not distribute it as a release.

The macOS preset uses all resources excluding tests, docs, builds and .test-user. Its configured target is BlackBloom61Release.app, bundle game.blackbloom.trail, version 0.6.1. The signing preset alone supplies no proof of signing.

1. In the matching editor open Editor → Manage Export Templates. Install the exact 4.8.stable macOS templates using the manager or its official TPZ installation option. Check the installed template version against the editor. See [Godot export instructions](https://docs.godotengine.org/en/latest/tutorials/export/exporting_projects.html).
2. Use a clean import. Keep the existing debug bundles. Choose a new, unused release output and run the following with GODOT set to the verified engine binary.

```sh
"$GODOT" --headless --import
test ! -e builds/BlackBloom61BRelease.app &&
  "$GODOT" --headless --export-release macOS builds/BlackBloom61BRelease.app
```

3. Verify launch from Finder under a clean account, no debug diagnostics, title-to-mountain resources, both temple paths, all Guardian phases and chapter ending. Save, quit normally, relaunch and Continue. Check shutdown logs and audio resource cleanup.
4. Verify signature identity, entitlements, Gatekeeper assessment and notarization independently before distribution. Release runtime, release save persistence and signing remain NOT VERIFIED.
