#!/usr/bin/env bash
# Make the fonts Homebrew put in ~/Library/Fonts usable right away.
# On a fresh Mac, cask fonts can stay quarantined and unregistered, so iTerm2
# falls back to another font and the Powerlevel10k icons show as "?" boxes.
# Run it from a terminal on the Mac itself (not over SSH): fonts register
# per login session. Then restart iTerm2.
set -euo pipefail

FONTS="$HOME/Library/Fonts"
xattr -d com.apple.quarantine "$FONTS"/*.ttf 2>/dev/null || true

osascript -l JavaScript - "$FONTS" <<'JS'
ObjC.import("AppKit");
ObjC.import("CoreText");
function run(argv) {
  var dir = argv[0];
  var files = ObjC.deepUnwrap($.NSFileManager.defaultManager.contentsOfDirectoryAtPathError(dir, null));
  var out = files.filter(f => /\.(ttf|otf)$/i.test(f)).map(f => {
    // Scope 2 = kCTFontManagerScopePersistent: stays registered after logout.
    var ok = $.CTFontManagerRegisterFontsForURL($.NSURL.fileURLWithPath(dir + "/" + f), 2, null);
    return f + ": " + (ok ? "registered" : "already registered or failed");
  });
  var meslo = $.NSFont.fontWithNameSize("MesloLGS-NF-Regular", 13);
  out.push(meslo.isNil() ? "MesloLGS NF: NOT available" : "MesloLGS NF: available");
  return out.join("\n");
}
JS
