#!/usr/bin/env bash
# Stint's checks: run them before building or reviewing a change to Stint.
#
#   bash site/tool/stint_gate.sh                          everything
#   bash site/tool/stint_gate.sh edition_dir ...          these editions alone: their analysis, with stint_core's and that of
#                                                         the site examples, and all that is asked of them
#   bash site/tool/stint_gate.sh --part I/N [edition ...]  the I-th of N shares of that, to run side by side
#   bash site/tool/stint_gate.sh --part GROUP:I/N         the same of a group: examples (the analysis and the
#                                                         documentation's examples), liquid_glass, editions (the others)
#
# --unreleased, before any of these: while a package in packages/ has a version pub.dev doesn't, every one comes from
# packages/, as build.sh has it. CI runs it so, with the group examples, before the documentation goes live; for a release it
# runs the edition's own tests (look_gate.sh).
#
# What there is to do, and how long it takes, is in stint_times.txt: the shares take about as long as each other.
#
# The site examples' generated libraries (examples/lib/generated/, which git ignores) are written first, as build.sh
# writes them, so the checks run on a fresh checkout too.
# Then three suites at a time, but never two of one folder:
# - the strict analysis of the Stint editions and the site examples;
# - stint_core's tests, and each edition's, which are one file (Liquid Glass's are several);
# - examples/test/stint_test.dart, what is asked of all editions alike: its palettes, its words whole at large text,
#   notices in their pane, tabs the same ones as their page changes, nothing at a page's foot behind the bar, every page
#   in the middle of a wide window, and the keyboard: Tab's way through the panes and back, the shortcuts and what is
#   heard;
# - with everything, the tests of the documentation's own examples as well.
# Each says how long it took, which is what stint_times.txt is corrected by.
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

# This share's work: the suites of stint_times.txt, the longest first, each to the share that is through first with it. The
# suites of one folder run one after the other. What is asked of all editions alike compiles every one of them, however few
# it asks: as few shares as can do it in their time ask it, each of several editions.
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
    wanted !~ /[^ ]/ || $1 ~ /^(analysis|asked)$/ || index(wanted, " " $1 " ") {
      n = total == 1 ? 1 : split($3, own_tests, "+")
      if (n == 1) print sum($3), $1
      else for (i = 1; i <= n; i++) print own_tests[i], $1 ":" i ":" n
      n = total == 1 ? 1 : split($4, asked, "+")
      if (n > 1) for (i = 1; i <= n; i++) print asked[i], "asked:" i ":" n ":" $2
      else if ($4 != 0) print sum($4), "asked", $2
    }' tool/stint_times.txt |
    sort -k1,1nr -k2 |
    awk -v total="$total" '
      # The line "asked" itself is the time until the first edition is asked.
      $2 == "asked" && $3 == "" { start = $1; next }
      { all += $1 }
      $2 ~ /^examples/ { pieces++ }
      $2 != "asked" { print; next }
      { asked += time[++n] = $1; look[n] = $3 }
      END {
        # A share with a piece of "examples", which is of the same folder, has no room for them.
        for (shares = 1; shares < total - pieces && shares < n; shares++)
          if (start + asked / shares <= (all + start * shares) / total / 3) break
        for (i = 1; i <= n; i++) {
          least = 1
          for (s = 2; s <= shares; s++) if (sum[s] < sum[least]) least = s
          sum[least] += time[i]
          looks[least] = looks[least] (looks[least] == "" ? "" : ",") look[i]
        }
        for (s = 1; s <= shares && n > 0; s++) print start + sum[s], "asked", looks[s]
      }' |
    sort -k1,1nr -k2 |
    awk -v own="$index" -v total="$total" '
      function longer(a, b) { return a > b ? a : b }
      {
        folder = $2
        sub(/:.*/, "", folder)
        if (folder == "asked") folder = "examples"
        least = -1
        for (i = 0; i < total; i++) {
          # Of two that are through at the same time, the one with less beside it.
          time = longer(sum[i] + $1, 3 * (busy[i, folder] + $1)) + sum[i] / 1000
          if (least < 0 || time < shortest) { least = i; shortest = time }
        }
        sum[least] += $1
        busy[least, folder] += $1
        if (least == own) print $2, $3
      }'
)
while read -r name look; do
  case "$name" in
    "") ;;
    asked) looks="$looks${looks:+,}$look" ;;
    *) suites+=("$name") ;;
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
dart tool/generate.dart --routes all

# Strict analysis, of all editions or of those named, which no other one reads, and whether the site shows every design system
# and Flutter's Material and Cupertino.
analyse() {
  flutter analyze --fatal-infos --no-pub $analysed examples &&
    dart run tool/check_material_imports.dart &&
    dart tool/check_site_looks.dart
}

analysed=study
if [[ $# -gt 0 && " $* " != *" stint_core "* ]]; then analysed="study/stint_core $(printf 'study/%s ' "$@")"; fi

# The tests of a folder, or a piece of them: 2:3 is the second of three.
run() {
  local dir=$1 piece=$2 shard=()
  shift 2
  [[ "$piece" == 1:1 ]] || shard=(--shard-index $((${piece%:*} - 1)) --total-shards "${piece#*:}")
  (cd "$dir" && flutter test --no-pub --concurrency=2 ${shard[@]+"${shard[@]}"} "$@")
}

# Runs one suite, and says how it went once it is through: "analysis", an edition's own tests, "asked" with what is asked
# of this share's editions alike, or "examples" with the documentation's. A piece is named so: "examples:2:6", and
# "asked:1:2:gloss" with what is asked of one edition.
suite() {
  local name=$1 log="$docs/$1.txt" folder i n look file files=() status=0
  SECONDS=0
  IFS=: read -r folder i n look <<<"$name"
  look=${look:-$looks}
  case "$folder" in
    analysis)
      echo '== Strict analysis' >"$log"
      ;;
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
  if [[ "$folder" == analysis ]]; then
    analyse >>"$log" 2>&1 || status=1
  else
    run "$folder" "${i:-1}:${n:-1}" ${files[@]+"${files[@]}"} >>"$log" 2>&1 || status=1
  fi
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
export -f analyse run suite folder_of_suites
export docs looks analysed
if [[ -n "$looks" ]]; then suites=(asked ${suites[@]+"${suites[@]}"}); fi
failed=()
if [[ ${#suites[@]} -gt 0 ]]; then
  printf '%s\n' "${suites[@]}" |
    awk -F: '
      { folder = $1 == "asked" ? "examples" : $1 }
      !(folder in names) { order[++n] = folder }
      { names[folder] = names[folder] " " $0 }
      END { for (i = 1; i <= n; i++) print names[order[i]] }' |
    xargs -P 3 -I{} bash -c 'folder_of_suites "$1"' _ {}
fi
for name in ${suites[@]+"${suites[@]}"}; do
  if [[ -e "$docs/$name.failed" ]]; then failed+=("$name"); fi
done
if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Failed suites: ${failed[*]}"
  exit 1
fi
echo "Stint checks passed: ${suites[*]-none}"
