#!/bin/bash
# Import iterm2/profile.json into iTerm2 as a regular profile and make it the
# default. iTerm2 ignores a dynamic profile that shares its Guid with a regular
# one, and does not keep a dynamic profile as the default across restarts, so
# a regular profile is the reliable way. Re-run after changing profile.json.
# iTerm2 must be closed: it rewrites its preferences when it quits.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PROFILE="$DIR/profile.json"
DOMAIN="com.googlecode.iterm2"

if pgrep -xq iTerm2; then
	echo "Quit iTerm2 first (Cmd+Q), then run this from Terminal.app or over SSH." >&2
	exit 1
fi

# The old setup linked profile.json as a dynamic profile; remove it so the
# two copies don't collide.
rm -f "$HOME/Library/Application Support/iTerm2/DynamicProfiles/dotfiles.json"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
defaults export "$DOMAIN" "$TMP/prefs.plist" 2>/dev/null || plutil -create xml1 "$TMP/prefs.plist"

/usr/bin/python3 - "$TMP/prefs.plist" "$PROFILE" <<'PY'
import json, plistlib, sys
prefs_path, profile_path = sys.argv[1], sys.argv[2]
with open(prefs_path, "rb") as f:
    prefs = plistlib.load(f)
profile = json.load(open(profile_path))["Profiles"][0]
guid = profile["Guid"]
bookmarks = [p for p in prefs.get("New Bookmarks", []) if p.get("Guid") != guid]
bookmarks.append(profile)
prefs["New Bookmarks"] = bookmarks
prefs["Default Bookmark Guid"] = guid
with open(prefs_path, "wb") as f:
    plistlib.dump(prefs, f)
print(f"Installed iTerm2 profile '{profile['Name']}' ({guid}) as the default.")
PY

defaults import "$DOMAIN" "$TMP/prefs.plist"
