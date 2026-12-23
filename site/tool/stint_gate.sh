#!/usr/bin/env bash
# Stint's checks: run them before building or reviewing a change to Stint.
#
#   bash site/tool/stint_gate.sh [edition_dir ...]
#
# The site examples' generated libraries (examples/lib/generated/, which git ignores) are written first, as build.sh
# writes them, so the checks run on a fresh checkout too.
# 1. Strict analysis of the Stint editions and the site examples.
# 2. Every Stint test suite: stint_core and each edition, which runs the shared Today check in English and Arabic,
#    then every edition's places in Japanese and German at phone and desktop width, and every edition in each
#    accent the Stint page offers, by day and night, and every edition's words whole, notices in their pane and
#    tabs the same ones as their page changes (site/examples/test).
# Then build the site and run site/tool/stint_click_test.mjs (see site/study/README.md).
set -euo pipefail

site=$(cd "$(dirname "$0")/.." && pwd)
cd "$site"
flutter pub get
docs=$(mktemp -d)
trap 'rm -rf "${docs:?}"' EXIT
dart tool/generate.dart "$docs"

echo '== Strict analysis'
flutter analyze --fatal-infos --no-pub study examples
dart run tool/check_material_imports.dart
echo '== Every look: the design systems and Flutter'"'"'s Material and Cupertino'
dart tool/check_site_looks.dart

if [[ $# -gt 0 ]]; then
  editions=("$@")
else
  editions=(stint_core)
  for dir in study/*_ui; do editions+=("$(basename "$dir")"); done
fi
failed=()
for edition in "${editions[@]}"; do
  echo "== Tests: $edition"
  if ! (cd "study/$edition" && flutter test --no-pub); then failed+=("$edition"); fi
done
if [[ $# -eq 0 ]]; then
  echo '== Tests: every edition in Japanese and German, in every accent, its words whole, its notices placed and its tabs kept'
  if ! (cd examples && flutter test --no-pub test/stint_languages_test.dart test/stint_accent_test.dart test/stint_fit_test.dart test/stint_tabs_keep_state_test.dart); then failed+=(languages/accents/fit/tabs); fi
fi
if [[ ${#failed[@]} -gt 0 ]]; then
  echo "Failed suites: ${failed[*]}"
  exit 1
fi
echo "Stint checks passed: ${#editions[@]} suites"
