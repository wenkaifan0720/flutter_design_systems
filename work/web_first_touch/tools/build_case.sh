#!/bin/bash
# build_case.sh <a|b|d>: the docs' example app of one case into served/<case>. a: Liquid Glass 1.0.1 as released. b: the layer without the fewer programs.
# d: both. Case c, the fewer programs alone, is d with the layer turned off (OFF=1 in ft.mjs, OFF=a or b in cmp.mjs), so it needs no build.
# Needs Flutter 3.47.0 as `flutter` and `dart` on the PATH. Each case is built in a worktree of its own under work/, which stays for the next time.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"; repo="$(git -C "$here" rev-parse --show-toplevel)"; case="$1"; w="$here/work/$case"; out="$here/served/$case"
base=5009efed96503a9be8cbf861feb46d36b7cd9add
flutter --version | head -1 | grep -q ' 3\.47\.' || { echo "Flutter 3.47 is needed"; exit 1; }
[ ! -e "$out" ] || { echo "there already: $out"; exit 1; }
mkdir -p "$here/work" "$here/served"
case "$case" in
  a) at="$base";;
  b|d) at="$(git -C "$repo" rev-parse HEAD)";;
  *) echo "a, b or d"; exit 1;;
esac
if [ -e "$w" ]; then git -C "$w" checkout -q --detach -f "$at"; else git -C "$repo" worktree add --detach "$w" "$at"; fi
if [ "$case" = b ]; then
  p=packages/liquid_glass_design_ui
  # The three commits about programs, but for the function that the layer's own drawings call.
  for c in cf8e4c2088 5424246b2d 51a5e1ff67; do git -C "$repo" show --format= --binary "$c" -- "$p/lib" "$p/shaders" ":!$p/lib/src/stops.dart" | git -C "$w" apply -R; done
  sed -i.bak 's/stops <= 3 /stops <= 99 /' "$w/$p/lib/src/warm_extra.dart"
fi
# On the packages of this repository, not on the published ones.
{ echo "dependency_overrides:"; for d in "$w"/packages/*/; do printf '  %s:\n    path: ../packages/%s\n' "$(basename "$d")" "$(basename "$d")"; done; } > "$w/site/pubspec_overrides.yaml"
(cd "$w" && flutter pub get > /dev/null)
(cd "$w/site" && flutter pub get > /dev/null && dart tool/generate.dart --routes examples-wasm)
(cd "$w/site/examples" && flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run --wasm --output="$out")
(cd "$w/site" && dart tool/prepare_fonts.dart "$out/assets")
echo "built $out"
