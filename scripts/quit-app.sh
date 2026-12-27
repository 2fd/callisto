#!/bin/bash
# Closes every open instance of an app as ⌘Q does, and waits until they exit. It never kills them.
#
#   scripts/quit-app.sh <bundle-id>
set -euo pipefail

[[ $# -eq 1 ]] || { sed -n '2,4p' "$0"; exit 2; }
BUNDLE_ID="$1"
TIMEOUT=30

# By bundle id and not by process name: production and nightly share the executable name.
PIDS="$(osascript -l JavaScript -e "ObjC.import('AppKit'); \$.NSRunningApplication.runningApplicationsWithBundleIdentifier('$BUNDLE_ID').js.map(app => { app.terminate; return app.processIdentifier }).join(' ')")"
[[ -n "$PIDS" ]] || exit 0

echo "Closing $BUNDLE_ID"
for pid in $PIDS; do
  while kill -0 "$pid" 2>/dev/null; do
    [[ $SECONDS -lt $TIMEOUT ]] || { echo "error: $BUNDLE_ID is still open (pid $pid), so nothing was replaced." >&2; exit 1; }
    sleep 0.2
  done
done
