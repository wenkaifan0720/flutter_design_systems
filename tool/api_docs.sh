#!/usr/bin/env bash
# Makes the API docs of packages with dartdoc, as pub.dev does, without keeping them, and fails on a warning about a
# package's own sources, such as a [name] in a doc comment that leads nowhere.
#
#   tool/api_docs.sh [--jobs <n>] <package>...
#
# The warnings on Flutter's own docs that a package re-exports (debugDisableShadows names flutter_test's
# matchesGoldenFile) come from Flutter's sources and do not count. With --jobs, <n> packages at a time: dartdoc works on one
# core, with 2 GB.
set -euo pipefail

usage() {
  echo "usage: tool/api_docs.sh [--jobs <n>] <package>..." >&2
  exit 2
}
jobs=1
if [[ "${1:-}" == --jobs ]]; then
  jobs="${2:-1}"
  shift 2
fi
[[ $# -gt 0 && "$1" != -* ]] || usage

if [[ $# -gt 1 ]]; then
  # Every package is looked at, also after a fault in another.
  printf '%s\n' "$@" | xargs -P "$jobs" -n 1 bash "$0"
  exit
fi

package="$1"
cd "$(git rev-parse --show-toplevel)"
[[ -f "packages/$package/pubspec.yaml" ]] || {
  echo "api_docs: no package $package under packages/" >&2
  exit 1
}
log="$(mktemp "${TMPDIR:-/tmp}/api_docs.XXXXXX")"
trap 'rm -f "$log"' EXIT
dart doc --dry-run "packages/$package" >"$log" 2>&1 || {
  cat "$log"
  echo "$package: dartdoc failed"
  exit 1
}
own="$(awk -v own="/packages/$package/" '
  /^ *(warning|error):/ { warning = $0; next }
  warning != "" && /^ *from / { if (index($0, own)) { print warning; print } warning = "" }' "$log")"
[[ -z "$own" ]] || {
  echo "$own"
  echo "$package: the warnings above come from its own sources"
  exit 1
}
echo "$package: $(grep '^Found ' "$log" || tail -n 1 "$log") None from its own sources."
