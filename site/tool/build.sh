#!/usr/bin/env bash
# Builds the documentation site into build/site/: the static pages and the Flutter web apps behind every preview and
# Stint, docs/examples/ and, for the looks that need WebAssembly, docs/examples-wasm/. Serve the result with
# site/tool/serve.py.
#
#   bash site/tool/build.sh [--unreleased]
#
# The looks and ui_core come from pub.dev, as on the deployed site. With --unreleased, while any package in packages/
# has a version pub.dev doesn't, every one comes from packages/ instead: what the site will show once they are out, so
# a release's previews are checked before it is published. It prints which it built on.
set -euo pipefail

unreleased=false
case "${1:-}" in
  '') ;;
  --unreleased) unreleased=true ;;
  *)
    echo "usage: bash site/tool/build.sh [--unreleased]" >&2
    exit 2
    ;;
esac

root=$(cd "$(dirname "$0")/../.." && pwd)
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
  if [[ -e "$overrides" ]]; then
    echo "build: site/pubspec_overrides.yaml is there, and --unreleased writes its own" >&2
    exit 1
  fi
  waiting=""
  for dir in "$root"/packages/*/; do
    package=$(basename "$dir")
    version=$(sed -nE 's/^version: *//p' "$dir/pubspec.yaml")
    status=$(curl -sS --retry 3 -o "$stage/listing.json" -w '%{http_code}' \
      -H 'Accept: application/vnd.pub.v2+json' "https://pub.dev/api/packages/$package")
    case "$status" in
      200) grep -qF "\"version\":\"$version\"" "$stage/listing.json" || waiting="$waiting, $package $version" ;;
      404) waiting="$waiting, $package $version" ;;
      *)
        echo "build: pub.dev answered $status for $package" >&2
        exit 1
        ;;
    esac
  done
  if [[ -n "$waiting" ]]; then
    if [[ -e pubspec.lock ]]; then cp pubspec.lock "$stage/pubspec.lock"; fi
    wrote_overrides=true
    {
      echo "dependency_overrides:"
      for dir in "$root"/packages/*/; do
        printf '  %s:\n    path: ../packages/%s\n' "$(basename "$dir")" "$(basename "$dir")"
      done
    } >"$overrides"
    built_on="the packages in packages/ (not on pub.dev: ${waiting#, })"
  fi
fi
echo "== the site on $built_on"
flutter pub get
# The colours the Style and Palette chips draw, read from each look's theme.
(cd examples && flutter test --no-pub tool/site_swatches.dart \
  --dart-define=out="$root/build/site-swatches.json")
dart tool/generate.dart "$stage/docs"
# Every design system and Flutter's Material and Cupertino, or no build.
dart tool/check_site_looks.dart "$stage/docs"

# Compiles the example app, as the routes last written, into docs/<build>.
build_examples() {
  local out="$stage/docs/$1"
  shift
  (cd examples && flutter build web --release --no-pub --no-web-resources-cdn --output="$out" "$@")
  dart tool/prepare_fonts.dart "$out/assets"
}
# Puts what docs/<build> loads into a folder named after its content. A browser keeps the files of an earlier build for a
# while, and WebAssembly doesn't start with some files of one build and some of another.
# Only index.html keeps its place, and the worker that takes an old build's cache out of a browser.
name_after_content() {
  local out="$stage/docs/$1" id entry
  id=$(cd "$out" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-12)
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
build_examples examples --no-wasm-dry-run
name_after_content examples
# The looks that need WebAssembly ("wasm" in looks.json), in a build of their own.
only_wasm_routes=true
dart tool/generate.dart --routes examples-wasm
build_examples examples-wasm --wasm
name_after_content examples-wasm
# Each page asks for the previews by the name of this build.
build=$(cat "$stage"/docs/examples{,-wasm}/index.html | shasum -a 256 | cut -c1-12)
find "$stage/docs" -name '*.html' -exec perl -pi -e "s/ data-build=\"\"/ data-build=\"$build\"/" {} +
dart tool/check_site_looks.dart "$stage/docs"

dest="$root/build/site/docs"
if [[ -d "$dest" ]]; then mv "$dest" "$stage/previous"; fi
if ! mv "$stage/docs" "$dest"; then
  if [[ -d "$stage/previous" ]]; then mv "$stage/previous" "$dest"; fi
  exit 1
fi
cp "$dest/404.html" "$stage/404.html"
mv "$stage/404.html" "$root/build/site/404.html"
echo "== built the site on $built_on"
