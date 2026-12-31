#!/usr/bin/env bash
# Builds the documentation site into build/site/: the static pages and the Flutter web apps behind every preview and
# Stint, docs/examples/ and, for the looks that need WebAssembly, docs/examples-wasm/. Serve the result with
# site/tool/serve.py.
#
#   bash site/tool/build.sh [--unreleased] [--pages]
#
# The looks and ui_core come from pub.dev, as on the deployed site. With --unreleased, while any package in packages/
# has a version pub.dev doesn't, every one comes from packages/ instead: what the site will show once they are out, so
# a release's previews are checked before it is published. It prints which it built on.
#
# With --pages it writes the pages, their scripts and styles alone and keeps the apps already in build/site/: enough for
# a change of what the generator writes. A change to an example, a look or Stint needs the whole build, else a page
# shows code that its preview doesn't run.
set -euo pipefail

unreleased=false
pages_only=false
for option in "$@"; do
  case "$option" in
    --unreleased) unreleased=true ;;
    --pages) pages_only=true ;;
    *)
      echo "usage: bash site/tool/build.sh [--unreleased] [--pages]" >&2
      exit 2
      ;;
  esac
done

root=$(cd "$(dirname "$0")/../.." && pwd)
dest="$root/build/site/docs"
apps=(examples examples-wasm canvaskit)
if $pages_only; then
  for app in "${apps[@]}"; do
    if [[ ! -d "$dest/$app" ]]; then
      echo "build: build/site/docs/$app/ is missing: --pages needs the apps of a whole build" >&2
      exit 1
    fi
  done
fi
cd "$root/site"
mkdir -p "$root/build/site"
stage=$(mktemp -d "$root/build/.component-docs.XXXXXX")
overrides="$root/site/pubspec_overrides.yaml"
wrote_overrides=false
only_wasm_routes=false
finish() {
  # Every look's routes again, as flutter run and the checks want them.
  if $only_wasm_routes; then dart "$root/site/tool/generate.dart" --routes all; fi
  if $wrote_overrides; then
    rm -f "${overrides:?}"
    # The lock file as it was: git ignores it, so a fresh checkout has none.
    if [[ -e "$stage/pubspec.lock" ]]; then
      cp "$stage/pubspec.lock" "$root/site/pubspec.lock"
    else
      rm -f "${root:?}/site/pubspec.lock"
    fi
  fi
  rm -rf "${stage:?}"
}
trap finish EXIT

built_on="the released packages"
if $unreleased; then
  waiting=$(bash tool/unreleased.sh)
  if [[ -n "$waiting" ]]; then
    wrote_overrides=true
    if [[ -e pubspec.lock ]]; then cp pubspec.lock "$stage/pubspec.lock"; fi
    built_on="the packages in packages/ (not on pub.dev: $waiting)"
  fi
fi
echo "== the site on $built_on"
flutter pub get
# The colours the Style and Palette chips draw and what each preset changes, read from each look's theme, and the settings
# under Adjust, read from its list. One run compiles the looks once for all three.
(cd examples && flutter test --no-pub --concurrency=1 tool/site_swatches.dart tool/site_presets.dart tool/site_adjust.dart \
  --dart-define=swatches="$root/build/site-swatches.json" \
  --dart-define=presets="$root/build/site-presets.json" \
  --dart-define=adjust="$root/build/site-adjust.json")
dart tool/generate.dart "$stage/docs"
# Every design system and Flutter's Material and Cupertino, or no build.
dart tool/check_site_looks.dart "$stage/docs"

# Compiles the example app, as the routes last written, into docs/<build>.
build_examples() {
  local out="$stage/docs/$1"
  shift
  # Without the switch Flutter also compiles every JavaScript build to WebAssembly, only to say whether it could: minutes
  # and some 10 GB of memory.
  (cd examples && flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run --output="$out" "$@")
  # Flutter's own note of this build, another after each: with it, the same app would get a folder of another name.
  rm -f "$out/.last_build_id"
  dart tool/prepare_fonts.dart "$out/assets"
}
# A name for the content of folder $1.
content_id() {
  (cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-12)
}
# CanvasKit, Flutter's drawing engine, is the same in every app that one Flutter built: docs/<build> loads it from
# docs/canvaskit/<name of its content>/, and the site has it once. What our settings never load stays out: the symbols
# for reading a crash, and two trial versions of the engine.
share_canvaskit() {
  local out="$stage/docs/$1" own="here + 'canvaskit/'" id
  rm -rf "$out/canvaskit/webparagraph"
  rm -f "$out"/canvaskit/wimp.* "$out"/canvaskit/*.symbols "$out"/canvaskit/chromium/*.symbols
  id=$(content_id "$out/canvaskit")
  if [[ "$(grep -cF "$own" "$out/flutter_bootstrap.js")" != 1 ]]; then
    echo "build: site/examples/web/flutter_bootstrap.js doesn't say $own once" >&2
    exit 1
  fi
  OWN="$own" SHARED="new URL('../../canvaskit/$id/', here).href" \
    perl -pi -e 's/\Q$ENV{OWN}\E/$ENV{SHARED}/' "$out/flutter_bootstrap.js"
  mkdir -p "$stage/docs/canvaskit"
  if [[ -d "$stage/docs/canvaskit/$id" ]]; then
    rm -rf "$out/canvaskit"
  else
    mv "$out/canvaskit" "$stage/docs/canvaskit/$id"
  fi
}
# Puts what docs/<build> loads into a folder named after its content. A browser keeps the files of an earlier build for a
# while, and WebAssembly doesn't start with some files of one build and some of another.
# Only index.html keeps its place, and the worker that takes an old build's cache out of a browser.
name_after_content() {
  local out="$stage/docs/$1" id entry
  id=$(content_id "$out")
  mkdir "$stage/$id"
  for entry in "$out"/*; do
    case "$(basename "$entry")" in
      index.html | flutter_service_worker.js) ;;
      *) mv "$entry" "$stage/$id/" ;;
    esac
  done
  mv "$stage/$id" "$out/$id"
  sed "s#src=\"#src=\"$id/#" "$out/index.html" >"$stage/index.html"
  mv "$stage/index.html" "$out/index.html"
}
if $pages_only; then
  for app in "${apps[@]}"; do cp -R "$dest/$app" "$stage/docs/$app"; done
else
  build_examples examples --no-wasm-dry-run
  # A preview asks for some ten files of code then, not for some 450.
  dart tool/join_parts.dart "$stage/docs/examples"
  share_canvaskit examples
  name_after_content examples
  # The looks that need WebAssembly ("wasm" in looks.json), in a build of their own.
  only_wasm_routes=true
  dart tool/generate.dart --routes examples-wasm
  build_examples examples-wasm --wasm
  share_canvaskit examples-wasm
  name_after_content examples-wasm
fi
# Each page asks for the previews by the name of this build.
build=$(cat "$stage"/docs/examples{,-wasm}/index.html | shasum -a 256 | cut -c1-12)
find "$stage/docs" -name '*.html' -exec perl -pi -e "s/ data-build=\"\"/ data-build=\"$build\"/" {} +
dart tool/check_site_looks.dart "$stage/docs"

if [[ -d "$dest" ]]; then mv "$dest" "$stage/previous"; fi
if ! mv "$stage/docs" "$dest"; then
  if [[ -d "$stage/previous" ]]; then mv "$stage/previous" "$dest"; fi
  exit 1
fi
cp "$dest/404.html" "$stage/404.html"
mv "$stage/404.html" "$root/build/site/404.html"
if $pages_only; then
  echo "== built the pages on $built_on; the apps are those of the build before"
else
  echo "== built the site on $built_on"
fi
