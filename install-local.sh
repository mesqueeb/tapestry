#!/bin/bash
# Builds Tapestry from this checkout and installs it to /Applications, replacing and relaunching any
# running copy. Signs with the first "Apple Development" certificate in the keychain when there is
# one, so the Accessibility permission survives reinstalls. Set TAPESTRY_SIGN_IDENTITY to override.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
dest=/Applications/Tapestry.app

if [[ -z "${TAPESTRY_SIGN_IDENTITY:-}" ]]; then
    TAPESTRY_SIGN_IDENTITY="$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Development: [^"]*\)".*/\1/p' | head -1)"
fi
export TAPESTRY_SIGN_IDENTITY
"$here/build.sh"

osascript -e 'quit app id "dev.tapestry.Tapestry"' 2>/dev/null || true
for _ in {1..20}; do pgrep -x Tapestry >/dev/null || break; sleep 0.25; done
pkill -x Tapestry 2>/dev/null || true

rm -rf "$dest"
ditto "$here/build/Tapestry.app" "$dest"
open "$dest"
echo "installed $dest"
