#!/usr/bin/env bash
# What the release of one design system asks of the documentation, on one machine: its edition of Stint passes its tests, and
# its pages, with their previews and Stint, stand right in a browser.
#
#   bash site/tool/look_gate.sh gloss        the name in site/looks.json
#
# The site is built with the previews of this one alone, on the packages in packages/ while one of them has a version pub.dev
# doesn't (build.sh --unreleased). Stint is tested meanwhile. On GitHub the browser is installed as well; browser_check.mjs says
# how elsewhere. What is asked of every edition alike is in stint_gate.sh.
set -euo pipefail

look=${1:?usage: bash site/tool/look_gate.sh <name in site/looks.json>}
site=$(cd "$(dirname "$0")/.." && pwd)
package=$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))[sys.argv[2]]["package"])' "$site/looks.json" "$look")
logs=$(mktemp -d)
server=
finish() {
  [[ -z "$server" ]] || kill "$server" 2>/dev/null || true
  rm -rf "${logs:?}"
}
trap finish EXIT
failed=()

# Runs a command beside what follows: begin <name> <command>. [take] waits for it, shows what it said and keeps its name if it
# failed.
begin() {
  local name=$1
  shift
  (
    SECONDS=0
    status=0
    "$@" || status=$?
    echo "== $name took $SECONDS s"
    echo "$status" >"$logs/$name.status"
  ) >"$logs/$name" 2>&1 &
}
take() {
  until [[ -s "$logs/$1.status" ]]; do sleep 1; done
  echo "::group::$1"
  cat "$logs/$1"
  echo "::endgroup::"
  if [[ "$(cat "$logs/$1.status")" != 0 ]]; then
    echo "::error::$1 of $look"
    failed+=("$1")
  fi
}

browser() {
  npm --prefix "$site/tool" install --no-audit --no-fund &&
    npx --prefix "$site/tool" playwright-core install --with-deps chromium-headless-shell
}
stint() {
  local red=0 parts=()
  cd "$site/study/$package"
  dart analyze --fatal-infos . || red=1
  # stint_test.dart asks all of it in one go, and on several cores its parts side by side are through sooner.
  if compgen -G 'test/*_checks.dart' >/dev/null; then parts=(test/*_checks.dart); fi
  flutter test --no-pub --concurrency=3 ${parts[@]+"${parts[@]}"} || red=1
  return "$red"
}
# Runs the browser checks named, each with its own options: all of them, also after a fault in one.
checks() {
  local check red=0
  for check in "$@"; do
    echo "-- $check"
    # shellcheck disable=SC2086
    node "$site/tool/${check%% *}_test.mjs" --base "$base" --looks "$look" $([[ "$check" != *' '* ]] || echo "${check#* }") || red=1
  done
  return "$red"
}

if [[ -n "${GITHUB_ACTIONS:-}" ]]; then begin browser browser; fi
begin build bash "$site/tool/build.sh" --unreleased --looks "$look"
# The build names the app it makes once it has resolved the packages, and Stint is tested on these.
until grep -q ' s: docs/' "$logs/build" || [[ -s "$logs/build.status" ]]; do sleep 1; done
begin stint stint
take build
if [[ -n "${GITHUB_ACTIONS:-}" ]]; then take browser; fi
if [[ ${#failed[@]} == 0 ]]; then
  port=$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')
  base="http://127.0.0.1:$port/docs/"
  python3 "$site/tool/serve.py" --port "$port" >/dev/null 2>&1 &
  server=$!
  disown
  until curl -sf "$base" >/dev/null; do sleep 1; done
  begin examples checks 'preview_fit --jobs 3' menu_roles
  begin pages checks 'preview_errors --pages stint' page_layout adjust_page neighbours drawing_cost
  take examples
  take pages
fi
take stint
if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Red in $look: ${failed[*]}"
  exit 1
fi
echo "$look stands right in the documentation"
