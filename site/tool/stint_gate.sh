#!/usr/bin/env bash
# Stint's checks: run them before building or reviewing a change to Stint.
#
#   bash site/tool/stint_gate.sh                          everything
#   bash site/tool/stint_gate.sh edition_dir ...          the analysis and all that is asked of these editions
#   bash site/tool/stint_gate.sh --part I/N [edition ...]  the I-th of N shares of that, as CI runs them side by side
#   bash site/tool/stint_gate.sh --part GROUP:I/N         the same of a group: examples (the analysis and the
#                                                         documentation's examples), liquid_glass, editions (the others)
#
# --unreleased, before any of these: while a package in packages/ has a version pub.dev doesn't, every one comes from
# packages/, as build.sh has it. CI runs it so: a release's commit is checked before it is published.
#
# What there is to do, and how long it takes, is in stint_times.txt: the shares take about as long as each other.
#
# The site examples' generated libraries (examples/lib/generated/, which git ignores) are written first, as build.sh
# writes them, so the checks run on a fresh checkout too.
# 1. Strict analysis of the Stint editions and the site examples.
# 2. Two at a time, the suites: stint_core's, each edition's, which are one file (Liquid Glass's are several), and
#    examples/test/stint_test.dart, what is asked of all editions alike: its palettes, its words whole at large text,
#    notices in their pane, tabs the same ones as their page changes, nothing at a page's foot behind the bar, every page
#    in the middle of a wide window, and the keyboard: Tab's way through the panes and back, the shortcuts and what is
#    heard. With everything, the tests of the documentation's own examples as well.
# Then build the site and run site/tool/stint_page_test.mjs (see site/study/README.md).
set -euo pipefail

site=$(cd "$(dirname "$0")/.." && pwd)
cd "$site"

unreleased=false
if [[ "${1:-}" == --unreleased ]]; then
  unreleased=true
  shift
fi
index=0
total=1
group=
if [[ "${1:-}" == --part ]]; then
  if [[ ! "${2:-}" =~ ^((examples|liquid_glass|editions):)?([1-9][0-9]?)/([1-9][0-9]?)$ ]] ||
    [[ "${BASH_REMATCH[3]}" -gt "${BASH_REMATCH[4]}" ]]; then
    echo "No part '${2:-}': I/N, the I-th of N shares, or examples:I/N, liquid_glass:I/N or editions:I/N" >&2
    exit 2
  fi
  group=${BASH_REMATCH[2]}
  index=$((BASH_REMATCH[3] - 1))
  total=${BASH_REMATCH[4]}
  shift 2
fi

# This share's work: the lines of stint_times.txt, the longest first, each to the share with the least so far.
analysis=false
examples=
suites=()
looks=
for edition in $(printf '%s\n' "$@" study/*_ui); do
  if ! grep -q "^${edition#study/} " tool/stint_times.txt; then
    echo "${edition#study/} has no line in site/tool/stint_times.txt: is that its name, or is it new?" >&2
    exit 2
  fi
done
share=$(
  awk -v wanted=" $* " -v group="$group" '
    /^#/ || NF == 0 { next }
    { own = $1 == "analysis" || $1 == "examples" ? "examples" : $1 ~ /^liquid_glass/ ? "liquid_glass" : "editions" }
    group != "" && group != own { next }
    # The analysis goes with any editions, what is no edition with all of them.
    wanted !~ /[^ ]/ || $1 == "analysis" || index(wanted, " " $1 " ") {
      if ($5 < 2) { print $3 + $4, $1, $2; next }
      # In several pieces, and what is asked of all with the first.
      print int($3 / $5) + $4, $1 ":1:" $5, $2
      for (i = 2; i <= $5; i++) print int($3 / $5), $1 ":" i ":" $5, "-"
    }' tool/stint_times.txt |
    sort -k1,1nr -k2 |
    awk -v own="$index" -v total="$total" '
      {
        least = 0
        for (i = 1; i < total; i++) if (sum[i] < sum[least]) least = i
        sum[least] += $1
        if (least == own) print $2, $3
      }'
)
while read -r name look; do
  case "$name" in
    "") ;;
    analysis) analysis=true ;;
    # All of it, or its pieces: "1:5 3:5".
    examples) examples=1:1 ;;
    examples:*) examples="$examples${examples:+ }${name#*:}" ;;
    *)
      suites+=("$name")
      [[ "$look" == - ]] || looks="$looks${looks:+,}$look"
      ;;
  esac
done <<<"$share"
# With every piece of the examples here, all of them at once.
read -r -a pieces <<<"$examples"
if [[ ${#pieces[@]} -gt 0 && ${#pieces[@]} == "${pieces[0]#*:}" ]]; then examples=1:1; fi

docs=$(mktemp -d)
wrote_overrides=false
finish() {
  if $wrote_overrides; then
    rm -f "${site:?}/pubspec_overrides.yaml"
    # The lock file as it was: git ignores it, so a fresh checkout has none.
    if [[ -e "$docs/pubspec.lock" ]]; then mv "$docs/pubspec.lock" pubspec.lock; else rm -f "${site:?}/pubspec.lock"; fi
  fi
  rm -rf "${docs:?}"
}
trap finish EXIT
if $unreleased; then
  waiting=$(bash tool/unreleased.sh)
  if [[ -n "$waiting" ]]; then
    wrote_overrides=true
    if [[ -e pubspec.lock ]]; then cp pubspec.lock "$docs/pubspec.lock"; fi
    echo "== On the packages in packages/ (not on pub.dev: $waiting)"
  fi
fi
flutter pub get
dart tool/generate.dart "$docs/pages"

if $analysis; then
  echo '== Strict analysis'
  flutter analyze --fatal-infos --no-pub study examples
  dart run tool/check_material_imports.dart
  echo '== Every look: the design systems and Flutter'"'"'s Material and Cupertino'
  dart tool/check_site_looks.dart
fi

# The tests of a folder, or a piece of them: 2:3 is the second of three.
run() {
  local dir=$1 piece=$2 shard=()
  shift 2
  [[ "$piece" == 1:1 ]] || shard=(--shard-index $((${piece%:*} - 1)) --total-shards "${piece#*:}")
  (cd "$dir" && flutter test --no-pub --concurrency=2 ${shard[@]+"${shard[@]}"} "$@")
}

# Runs one suite's tests, and says how they went once they are through.
suite() {
  local name=$1 log="$docs/$1.txt" file files=() piece status=0
  if [[ "$name" == examples ]]; then
    echo "== Tests: examples${examples:+ $examples}${looks:+, Stint in $looks}" >"$log"
    if [[ -n "$looks" ]]; then
      run examples 1:1 --dart-define="LOOKS=$looks" test/stint_test.dart >>"$log" 2>&1 || status=1
    fi
    for file in examples/test/*_test.dart; do
      [[ "$file" == */stint_test.dart ]] || files+=("${file#examples/}")
    done
    for piece in $examples; do run examples "$piece" "${files[@]}" >>"$log" 2>&1 || status=1; done
  else
    piece=${name#*:}
    [[ "$name" == *:* ]] || piece=1:1
    echo "== Tests: $name" >"$log"
    run "study/${name%%:*}" "$piece" >>"$log" 2>&1 || status=1
  fi
  cat "$log"
  ((status == 0)) || touch "$docs/$name.failed"
}
export -f run suite
export docs looks examples
if [[ -n "$looks$examples" ]]; then suites=(examples ${suites[@]+"${suites[@]}"}); fi
failed=()
if [[ ${#suites[@]} -gt 0 ]]; then printf '%s\n' "${suites[@]}" | xargs -P 2 -I{} bash -c 'suite "$1"' _ {}; fi
for name in ${suites[@]+"${suites[@]}"}; do
  if [[ -e "$docs/$name.failed" ]]; then failed+=("$name"); fi
done
if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Failed suites: ${failed[*]}"
  exit 1
fi
echo "Stint checks passed: ${suites[*]-none}"
