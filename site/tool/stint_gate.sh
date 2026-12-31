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
# 2. Two at a time, but never two of one folder, the suites: stint_core's, each edition's, which are one file (Liquid Glass's are several), and
#    examples/test/stint_test.dart, what is asked of all editions alike: its palettes, its words whole at large text,
#    notices in their pane, tabs the same ones as their page changes, nothing at a page's foot behind the bar, every page
#    in the middle of a wide window, and the keyboard: Tab's way through the panes and back, the shortcuts and what is
#    heard. With everything, the tests of the documentation's own examples as well. Each says how long it took, which is
#    what stint_times.txt is corrected by.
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

# This share's work: the lines of stint_times.txt, the longest first, each to the share that is through first with it. The
# suites of one folder run one after the other, and what is asked of an edition runs in examples/.
analysis=false
suites=()
looks=
for edition in $(printf '%s\n' "$@" study/*_ui); do
  if ! grep -q "^${edition#study/} " tool/stint_times.txt; then
    echo "${edition#study/} has no line in site/tool/stint_times.txt: is that its name, or is it new?" >&2
    exit 2
  fi
done
share=$(
  awk -v wanted=" $* " -v group="$group" -v total="$total" '
    function sum(times, each, i, all) {
      for (i = split(times, each, "+"); i > 0; i--) all += each[i]
      return all
    }
    /^#/ || NF == 0 { next }
    { own = $1 == "analysis" || $1 == "examples" ? "examples" : $1 ~ /^liquid_glass/ ? "liquid_glass" : "editions" }
    group != "" && group != own { next }
    # The analysis goes with any editions, what is no edition with all of them.
    wanted !~ /[^ ]/ || $1 == "analysis" || index(wanted, " " $1 " ") {
      if (total == 1 || $3 $4 !~ /[+]/) { print sum($3) + sum($4), $1, $2, sum($4); next }
      n = split($3, own_tests, "+")
      for (i = 1; i <= n; i++) print own_tests[i], $1 ":" i ":" n, "-", 0
      n = $4 == 0 ? 0 : split($4, asked, "+")
      for (i = 1; i <= n; i++) print asked[i], "asked:" i ":" n ":" $2, "-", 0
    }' tool/stint_times.txt |
    sort -k1,1nr -k2 |
    awk -v own="$index" -v total="$total" '
      function longer(a, b) { return a > b ? a : b }
      {
        folder = $2
        sub(/:.*/, "", folder)
        examples = folder ~ /^(asked|examples)$/ ? $1 : $4
        least = -1
        for (i = 0; i < total; i++) {
          time = longer(sum[i] + $1, 2 * longer(busy[i, "examples"] + examples, busy[i, folder] + $1 - examples))
          if (least < 0 || time < shortest) { least = i; shortest = time }
        }
        sum[least] += $1
        busy[least, "examples"] += examples
        if ($1 > examples) busy[least, folder] += $1 - examples
        if (least == own) print $2, $3
      }'
)
while read -r name look; do
  case "$name" in
    "") ;;
    analysis) analysis=true ;;
    *)
      suites+=("$name")
      [[ "$look" == - ]] || looks="$looks${looks:+,}$look"
      ;;
  esac
done <<<"$share"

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

# Runs one suite's tests, and says how they went once they are through: an edition's own, "asked" with what is asked of
# this share's editions alike, or "examples" with the documentation's. A piece is named so: "examples:2:6", and
# "asked:1:2:gloss" with what is asked of one edition.
suite() {
  local name=$1 log="$docs/$1.txt" folder i n look file files=() status=0
  SECONDS=0
  IFS=: read -r folder i n look <<<"$name"
  look=${look:-$looks}
  case "$folder" in
    asked)
      echo "== Tests: $name, Stint in $look" >"$log"
      files=(--dart-define="LOOKS=$look" test/stint_test.dart)
      folder=examples
      ;;
    examples)
      echo "== Tests: $name" >"$log"
      for file in examples/test/*_test.dart; do
        [[ "$file" == */stint_test.dart ]] || files+=("${file#examples/}")
      done
      ;;
    *)
      echo "== Tests: $name" >"$log"
      folder=study/$folder
      ;;
  esac
  run "$folder" "${i:-1}:${n:-1}" ${files[@]+"${files[@]}"} >>"$log" 2>&1 || status=1
  echo "== $name took $SECONDS s" >>"$log"
  cat "$log"
  ((status == 0)) || touch "$docs/$name.failed"
}
# Runs the suites of one folder, one after the other: flutter test builds their assets in one place, and a second one
# beside it would clear them away.
folder_of_suites() {
  local name
  for name in $1; do suite "$name"; done
}
export -f run suite folder_of_suites
export docs looks
if [[ -n "$looks" ]]; then suites=(asked ${suites[@]+"${suites[@]}"}); fi
failed=()
if [[ ${#suites[@]} -gt 0 ]]; then
  printf '%s\n' "${suites[@]}" |
    awk -F: '
      { folder = $1 == "asked" ? "examples" : $1 }
      !(folder in names) { order[++n] = folder }
      { names[folder] = names[folder] " " $0 }
      END { for (i = 1; i <= n; i++) print names[order[i]] }' |
    xargs -P 2 -I{} bash -c 'folder_of_suites "$1"' _ {}
fi
for name in ${suites[@]+"${suites[@]}"}; do
  if [[ -e "$docs/$name.failed" ]]; then failed+=("$name"); fi
done
if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Failed suites: ${failed[*]}"
  exit 1
fi
echo "Stint checks passed: ${suites[*]-none}"
