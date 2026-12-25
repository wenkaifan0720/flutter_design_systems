#!/usr/bin/env bash
# Stint's checks: run them before building or reviewing a change to Stint.
#
#   bash site/tool/stint_gate.sh                     everything, one after the other
#   bash site/tool/stint_gate.sh edition_dir ...     the analysis and these editions' suites
#   bash site/tool/stint_gate.sh --part PART         one part of everything, as CI runs them side by side
#
# The parts: examples (the analysis and the site examples' tests), liquid_glass:I/N (the I-th of N shares of Liquid
# Glass's tests, which take as long as all the others' together) and editions:I/N (the I-th of N shares of the other
# suites). All shares of all parts together are everything.
#
# The site examples' generated libraries (examples/lib/generated/, which git ignores) are written first, as build.sh
# writes them, so the checks run on a fresh checkout too.
# 1. Strict analysis of the Stint editions and the site examples.
# 2. Every Stint test suite: stint_core and each edition, which runs the shared Today check in English and Arabic,
#    then every edition's places in Chinese and Spanish at phone and desktop width, and every edition in each
#    accent the Stint page offers, by day and night, and every edition's words whole at large text and at each line's
#    end, notices in their pane, tabs the same ones as their page changes, nothing at a page's foot behind the bar and
#    nothing running off at the sizes the docs page gives Stint (site/examples/test).
# Then build the site and run site/tool/stint_click_test.mjs (see site/study/README.md).
set -euo pipefail

site=$(cd "$(dirname "$0")/.." && pwd)
cd "$site"

analysis=true
examples=true
share=()
editions=(stint_core)
for dir in study/*_ui; do editions+=("$(basename "$dir")"); done
if [[ "${1:-}" == --part ]]; then
  part=${2:-}
  if [[ ! "$part" =~ ^(examples|(liquid_glass|editions):([1-9])/([1-9]))$ ]] ||
    [[ "${BASH_REMATCH[3]:-1}" -gt "${BASH_REMATCH[4]:-1}" ]]; then
    echo "No part '$part': examples, liquid_glass:I/N or editions:I/N" >&2
    exit 2
  fi
  index=$((${BASH_REMATCH[3]:-1} - 1))
  total=${BASH_REMATCH[4]:-1}
  all=("${editions[@]}")
  editions=()
  case "$part" in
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
  [[ "$part" == examples ]] || { analysis=false; examples=false; }
elif [[ $# -gt 0 ]]; then
  editions=("$@")
  examples=false
fi

flutter pub get
docs=$(mktemp -d)
trap 'rm -rf "${docs:?}"' EXIT
dart tool/generate.dart "$docs"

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
  echo '== Tests: every edition in Chinese and Spanish, in every accent, its words whole, its notices placed, its tabs kept, its foot clear and every page in the docs frame'
  if ! (cd examples && flutter test --no-pub test/stint_languages_test.dart test/stint_accent_test.dart test/stint_fit_test.dart test/stint_whole_words_test.dart test/stint_tabs_keep_state_test.dart test/stint_page_foot_test.dart test/stint_frame_test.dart); then failed+=(languages/accents/fit/words/tabs/foot/frame); fi
fi
if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Failed suites: ${failed[*]}"
  exit 1
fi
echo "Stint checks passed: ${#editions[@]} suites$($examples && echo " and the site examples' tests" || true)"
