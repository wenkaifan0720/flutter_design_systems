#!/usr/bin/env bash
# Moves packages onto this workspace's ui_core and ui_core_test, as far as dart fix can, and reports the rest.
#
#   tool/migrate.sh [--report <dir>] <package>...
#
# For each package (a name under packages/, or a directory):
#   1. Its ui_core and ui_core_test constraints, and its example's, become ^ the workspace's versions.
#   2. tool/reexport_fix_data.dart writes the fix data for the names the package re-exports (kept), and for one run
#      over the package's own files, every library of the package (removed after the run).
#   3. dart fix --apply, then dart format, again until nothing is left to fix (a renamed call can grow past a line, and
#      the lints its new lines meet have fixes too).
#   4. dart analyze: each use of a name ui_core or ui_core_test deprecates that is still there goes into
#      <dir>/<package>.md (default build/migrate) with the file, the line, the deprecation's message and what to do,
#      then every other analyzer issue (such as use_named_constants on a value ui_core 3.1 names) and each dart fix
#      golden (test_fixes/) that no longer matches, and one summary line is printed per package.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
report="$root/build/migrate"
dirs=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --report)
      report="$2"
      shift 2
      ;;
    -*)
      echo "usage: tool/migrate.sh [--report <dir>] <package>..." >&2
      exit 2
      ;;
    *)
      if [[ -f "$1/pubspec.yaml" ]]; then dirs+=("$(cd "$1" && pwd)"); else dirs+=("$root/packages/$1"); fi
      shift
      ;;
  esac
done
[[ ${#dirs[@]} -gt 0 ]] || {
  echo "usage: tool/migrate.sh [--report <dir>] <package>..." >&2
  exit 2
}
mkdir -p "$report"

version_of() { sed -n 's/^version: *//p' "$root/packages/$1/pubspec.yaml"; }
core="$(version_of ui_core)"
checks="$(version_of ui_core_test)"

# 1. The constraints (a hosted constraint only; a path or a workspace member stays as it is).
for dir in "${dirs[@]}"; do
  [[ -f "$dir/pubspec.yaml" ]] || {
    echo "migrate: no package at $dir" >&2
    exit 1
  }
  for spec in "$dir/pubspec.yaml" "$dir/example/pubspec.yaml"; do
    [[ -f "$spec" ]] || continue
    sed -E -e "s/^  ui_core: [\"'^>=<0-9].*$/  ui_core: ^$core/" \
      -e "s/^  ui_core_test: [\"'^>=<0-9].*$/  ui_core_test: ^$checks/" "$spec" >"$spec.tmp"
    mv "$spec.tmp" "$spec"
  done
done
flutter pub get --directory="$root" >/dev/null

# What to do about a deprecated name dart fix leaves, beyond its own message.
hint() {
  case "$1" in
    button | link | tab | toggled | inMutuallyExclusiveGroup)
      echo "No dart fix: a fix cannot read the flag's value. Give role: (doc/migrating.md, the RawButton table)." ;;
    RawKeylineRegion) echo "Take the marker out: a keyline review finds regions by their widget type." ;;
    RawKeylineFace) echo "Take the marker out; pass the widget type that draws the face to ui_core_test's checks (faces:)." ;;
    knownCapHeights) echo "Declare the face's cap height in its RawTypeface." ;;
    stiffness | dampingRatio | closeStiffness | closeDampingRatio)
      echo "Fold the pair into one RawMotion.spring(...) (motion:, closeMotion:): dart fix cannot merge two arguments." ;;
    *) echo "" ;;
  esac
}

for dir in "${dirs[@]}"; do
  name="$(sed -n 's/^name: *//p' "$dir/pubspec.yaml")"

  # 2. The fix data: the package's own (kept) and one for this run over its own files.
  dart "$root/tool/reexport_fix_data.dart" "$dir" >/dev/null
  dart "$root/tool/reexport_fix_data.dart" --all-libraries "$dir" >/dev/null

  # 3. dart fix, then dart format, until a pass makes no fix (three passes at most).
  fixed=0
  for _ in 1 2 3; do
    made="$(dart fix --apply "$dir" 2>&1 | sed -nE 's/^([0-9]+) fix(es)? made.*/\1/p' | tail -1)"
    dart format "$dir" >/dev/null
    [[ -n "$made" && "$made" != 0 ]] || break
    fixed=$((fixed + made))
  done
  rm -f "$dir"/lib/fix_data/migrate_*.yaml
  rmdir "$dir/lib/fix_data" 2>/dev/null || true

  # 4. What is left: the analyzer's issues, and dart fix goldens (test_fixes/) that no longer match.
  goldens=""
  if [[ -d "$dir/test_fixes" ]]; then
    goldens="$( (cd "$dir/test_fixes" && dart fix --compare-to-golden 2>&1) | sed -nE 's|^Failed when applying fixes to .*/test_fixes/||p' || true)"
  fi
  machine="$(dart analyze --format=machine "$dir" 2>&1 || true)"
  left="$(printf '%s\n' "$machine" | awk -F'|' '$3 == "DEPRECATED_MEMBER_USE" && $8 ~ /ui_core(_test)? [0-9]+\.[0-9]+\.[0-9]+/')"
  errors="$(printf '%s\n' "$machine" | grep -c '^ERROR|' || true)"
  warnings="$(printf '%s\n' "$machine" | grep -c '^WARNING|' || true)"
  others="$(printf '%s\n' "$machine" | grep '^INFO|' | grep -vc '|DEPRECATED_MEMBER_USE|' || true)"
  count="$(printf '%s' "$left" | grep -c . || true)"
  out="$report/$name.md"
  {
    echo "# $name on ui_core $core, ui_core_test $checks"
    echo
    echo "dart fix made ${fixed:-0} fixes. Left for hand edits: $count uses of deprecated names."
    echo "dart analyze: $errors errors, $warnings warnings, $others other infos."
    if [[ $count -gt 0 ]]; then
      echo
      echo "| Where | Name | Message | What to do |"
      echo "|---|---|---|---|"
      printf '%s\n' "$left" | while IFS='|' read -r _ _ _ file line _ _ message; do
        rel="${file#"$dir/"}"
        member="$(printf '%s' "$message" | sed -nE "s/^'([^']+)' is deprecated.*/\1/p")"
        why="$(printf '%s' "$message" | sed -E "s/^'[^']+' is deprecated and shouldn't be used\. //; s/\|/\\|/g")"
        code="$(sed -n "${line}p" "$file" | sed -E 's/^ +//; s/\|/\\|/g' | cut -c1-100)"
        todo="$(hint "$member")"
        if [[ -z "$todo" ]]; then
          if grep -q 'super\.' <<<"$code"; then
            todo="An override's call to its super member: rename the override and the call (dart fix renames uses, not overriding declarations)."
          elif grep -q 'super(' <<<"$code"; then
            todo="A super-constructor call: dart fix does not rewrite these."
          fi
        fi
        echo "| \`$rel:$line\` <br> \`$code\` | \`$member\` | $why | $todo |"
      done
    fi
    rest="$(printf '%s\n' "$machine" | awk -F'|' '$1 ~ /^(ERROR|WARNING|INFO)$/ && !($3 == "DEPRECATED_MEMBER_USE" && $8 ~ /ui_core(_test)? [0-9]+\.[0-9]+\.[0-9]+/)')"
    if [[ -n "$rest" ]]; then
      echo
      echo "The other analyzer issues (CI's \`dart analyze --fatal-infos\` fails on each):"
      echo
      echo "| Where | Severity, code | Message |"
      echo "|---|---|---|"
      printf '%s\n' "$rest" | while IFS='|' read -r severity _ code file line _ _ message; do
        echo "| \`${file#"$dir/"}:$line\` | $severity \`$(tr '[:upper:]' '[:lower:]' <<<"$code")\` | ${message//|/\\|} |"
      done
    fi
    if [[ -n "$goldens" ]]; then
      echo
      echo "dart fix goldens that no longer match (test_fixes/; CI's \`dart fix --compare-to-golden\` fails on each). Where"
      echo "the difference is only ui_core's newer names (dart fix now carries an old name one step further), the new"
      echo "output is the expectation: write it into the .expect file."
      echo
      printf '%s\n' "$goldens" | sed 's/^/- test_fixes\//'
    fi
  } >"$out"
  echo "$name: dart fix made ${fixed:-0} fixes; $count deprecated uses left; analyze $errors errors, $warnings warnings, $others other infos${goldens:+; $(printf '%s\n' "$goldens" | grep -c .) dart fix goldens differ}: $out"
done
