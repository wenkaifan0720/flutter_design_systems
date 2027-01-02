#!/bin/bash
# Builds an app that runs ui_core's Mac part for real (see main.dart), and runs it. Only on GitHub's Macs: it opens windows and menus,
# another app over them, and presses keys.
#
#   tool/mac_app/run.sh <an empty folder for the app and its log> [<the ui_core to run>]
set -euo pipefail
if [ "${GITHUB_ACTIONS:-}" != true ]; then
  echo "This opens windows and presses keys, which somebody at this Mac would get. It only runs on GitHub: start the workflow mac-app." >&2
  exit 1
fi
here=$(cd "$(dirname "$0")" && pwd)
to=$1
core=$(cd "${2:-$here/../../packages/ui_core}" && pwd)
mkdir -p "$to"
export MAC_APP_LOG="$to/log.txt"
: > "$MAC_APP_LOG"

flutter create --platforms=macos --project-name mac_app "$to/app" > /dev/null
cp "$here/main.dart" "$to/app/lib/main.dart"
cp "$here"/*.swift "$to/app/macos/Runner/"
# Without the sandbox, in which it can't write its log.
/usr/libexec/PlistBuddy -c "Set :com.apple.security.app-sandbox false" "$to/app/macos/Runner/Release.entitlements"
(cd "$to/app" && flutter pub add ui_core --path="$core" && flutter build macos --release)

app="$to/app/build/macos/Build/Products/Release/mac_app.app/Contents/MacOS/mac_app"
reports=~/Library/Logs/DiagnosticReports
touch "$to/begin"
"$app" > "$to/out.txt" 2>&1 &
pid=$!

# The menu bar is opened from outside, as people do. Where this Mac doesn't allow that, the run goes on without.
asked=0
for _ in $(seq "${MAC_APP_SECONDS:-600}"); do
  kill -0 $pid 2> /dev/null || break
  if [ $asked = 0 ] && grep -q "WANTS the menu bar" "$MAC_APP_LOG"; then
    asked=1
    {
      osascript -e 'tell application "System Events" to tell process "mac_app" to click menu bar item 2 of menu bar 1' &
      sleep 2
      osascript -e 'tell application "System Events" to key code 125'
      sleep 1
      osascript -e 'tell application "System Events" to key code 53'
    } >> "$to/menu_bar.txt" 2>&1 || true
  fi
  sleep 1
done

code=0
stood=0
if kill -0 $pid 2> /dev/null; then
  stood=1
  echo "FAULT: it stands still" >> "$MAC_APP_LOG"
  # Where it stands.
  sample $pid 3 -file "$to/stands.txt" > /dev/null 2>&1 || true
  kill -9 $pid
  code=1
fi
wait $pid || code=$?

# Ended by a signal it crashed. The report of that is written a moment later, and the first one on a new Mac much later.
if [ $stood = 0 ] && [ $code -ge 128 ]; then echo "FAULT: it crashed, by signal $((code - 128))" >> "$MAC_APP_LOG"; fi
for _ in $(seq 60); do
  [ $code -lt 128 ] && break
  find "$reports" -name 'mac_app*' -newer "$to/begin" 2> /dev/null | grep -q . && break
  sleep 1
done
find "$reports" -name 'mac_app*' -newer "$to/begin" -exec cp {} "$to/" \; 2> /dev/null || true
if ls "$to"/mac_app*.ips > /dev/null 2>&1; then code=1; echo "FAULT: it crashed, see the report" >> "$MAC_APP_LOG"; fi

cat "$MAC_APP_LOG"
echo "ended with $code"
exit $code
