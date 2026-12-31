#!/usr/bin/env bash
# Stint's checks: run them before building or reviewing a change to Stint.
#
#   bash site/tool/stint_gate.sh                     everything, one after the other
#   bash site/tool/stint_gate.sh edition_dir ...     the analysis and these editions' suites
#   bash site/tool/stint_gate.sh --part PART         one part of everything, as CI runs them side by side
#
# --unreleased, before any of these: while a package in packages/ has a version pub.dev doesn't, every one comes from
# packages/, as build.sh has it. CI runs it so: a release's commit is checked before it is published.
#
# The parts: examples:I/N (the I-th of N shares of the site examples' tests; the first has the analysis too),
# liquid_glass:I/N (the same of Liquid Glass's tests, which take as long as all the others' together) and editions:I/N
# (of the other suites). All shares of all parts together are everything.
#
# The site examples' generated libraries (examples/lib/generated/, which git ignores) are written first, as build.sh
# writes them, so the checks run on a fresh checkout too.
# 1. Strict analysis of the Stint editions and the site examples.
# 2. Every Stint test suite: stint_core and each edition, which runs the shared Today check in English and Arabic,
#    then every edition's places in Chinese and Spanish at phone and desktop width, and every edition in each
#    accent the Stint page offers, light and dark, and every edition's words whole at large text and at each line's
#    end, notices in their pane, tabs the same ones as their page changes, nothing at a page's foot behind the bar,
#    nothing running off at the sizes the docs page gives Stint, every page in the middle of a wide window, and the
#    keyboard: Tab's way through the panes and back, the shortcuts and what is heard (all of site/examples/test).
# Then build the site and run site/tool/stint_page_test.mjs (see site/study/README.md).
set -euo pipefail

site=$(cd "$(dirname "$0")/.." && pwd)
cd "$site"

unreleased=false
if [[ "${1:-}" == --unreleased ]]; then
  unreleased=true
  shift
fi
analysis=true
examples=true
share=()
examples_share=()
editions=(stint_core)
for dir in study/*_ui; do editions+=("$(basename "$dir")"); done
if [[ "${1:-}" == --part ]]; then
  part=${2:-}
  if [[ ! "$part" =~ ^(examples|liquid_glass|editions):([1-9])/([1-9])$ ]] ||
    [[ "${BASH_REMATCH[2]}" -gt "${BASH_REMATCH[3]}" ]]; then
    echo "No part '$part': examples:I/N, liquid_glass:I/N or editions:I/N" >&2
    exit 2
  fi
  index=$((BASH_REMATCH[2] - 1))
  total=${BASH_REMATCH[3]}
  all=("${editions[@]}")
  editions=()
  case "$part" in
    examples:*)
      examples_share=(--total-shards "$total" --shard-index "$index")
      ((index == 0)) || analysis=false
      ;;
    liquid_glass:*)
      editions=(liquid_glass_design_ui)
      share=(--total-shards "$total" --shard-index "$index")
      ;;
    editions:*)
      place=0
      for edition in "${all[@]}"; do
        [[ "$edition" == liquid_glass_design_ui ]] && continue
        if ((place % total == index)); then editions+=("$edition"); fi
        place=$((place + 1))
      done
      ;;
  esac
  [[ "$part" == examples:* ]] || { analysis=false; examples=false; }
elif [[ $# -gt 0 ]]; then
  editions=("$@")
  examples=false
fi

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

# An empty list is written so that the Mac's own bash (3.2) takes it too.
failed=()
for edition in ${editions[@]+"${editions[@]}"}; do
  echo "== Tests: $edition"
  if ! (cd "study/$edition" && flutter test --no-pub ${share[@]+"${share[@]}"}); then failed+=("$edition"); fi
done
if $examples; then
  echo '== Tests: the site examples, every edition in every language and accent, its words, its panes and its keyboard'
  if ! (cd examples && flutter test --no-pub ${examples_share[@]+"${examples_share[@]}"}); then failed+=(examples); fi
fi
if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Failed suites: ${failed[*]}"
  exit 1
fi
echo "Stint checks passed: ${#editions[@]} suites$($examples && echo " and the site examples' tests" || true)"
