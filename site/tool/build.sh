#!/usr/bin/env bash
# Builds the documentation site into build/site/: the static pages and the Flutter web apps behind every preview and
# Stint, docs/examples/ and, for the looks that need WebAssembly, docs/examples-wasm/. Serve the result with
# site/tool/serve.py.
#
#   bash site/tool/build.sh [--unreleased] [--pages | --looks a,b]
#
# The looks and ui_core come from pub.dev, as on the deployed site. With --unreleased, while any package in packages/
# has a version pub.dev doesn't, every one comes from packages/ instead: what the site will show once they are out, so
# a release's previews are checked before it is published. It prints which it built on. Released packages come in their
# newest versions, whatever site/pubspec.lock still names.
#
# With --pages it writes the pages, their scripts and styles alone and keeps the apps already in build/site/: enough for
# a change of what the generator writes. A change to an example, a look or Stint needs the whole build, else a page
# shows code that its preview doesn't run.
#
# With --looks it writes every page, but compiles the previews and Stint of these design systems alone (their names in
# site/looks.json): enough for the checks of a change to them, in a third of the time. The others' previews stay empty, so
# site/tool/pages.sh doesn't take such a build.
set -euo pipefail

unreleased=false
pages_only=false
looks=
usage() {
  echo "usage: bash site/tool/build.sh [--unreleased] [--pages | --looks a,b]" >&2
  exit 2
}
while (($#)); do
  case "$1" in
    --unreleased) unreleased=true ;;
    --pages) pages_only=true ;;
    --looks)
      looks=${2:-}
      [[ -n "$looks" ]] || usage
      shift
      ;;
    *) usage ;;
  esac
  shift
done
if $pages_only && [[ -n "$looks" ]]; then usage; fi

root=$(cd "$(dirname "$0")/../.." && pwd)
dest="$root/build/site/docs"
# The builds of the example app: a look that needs WebAssembly ("wasm" in looks.json) is in the second.
builds=(examples examples-wasm)
if [[ -n "$looks" ]]; then
  holding=$(python3 - "$root/site/looks.json" "$looks" <<'EOF'
import json, sys
looks, asked = json.load(open(sys.argv[1])), sys.argv[2].split(',')
unknown = [look for look in asked if look not in looks]
if unknown:
    sys.exit('build: looks.json has no ' + ', '.join(unknown))
print(*sorted({'examples-wasm' if looks[look].get('wasm') else 'examples' for look in asked}))
EOF
  )
  read -r -a builds <<<"$holding"
fi
apps=("${builds[@]}" canvaskit)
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
some_routes=false
pages=
# The pages' generator, compiled once for every time it is called here.
generator="$root/site/.dart_tool/generate.dill"
finish() {
  if [[ -n "$pages" ]]; then wait "$pages" || true; fi
  # Every look's routes again, as flutter run and the checks want them. GitHub's checks of a few looks read none.
  if $some_routes && [[ -z "$looks" || -z "${GITHUB_ACTIONS:-}" ]]; then dart "$generator" --routes all; fi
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
if $pages_only; then
  # Those that the apps were built on.
  flutter pub get
else
  # pub get would keep what the lock file names, yesterday's versions among them. The other packages stay as they are.
  packages=()
  for package in "$root"/packages/*/; do packages+=("$(basename "$package")"); done
  flutter pub upgrade "${packages[@]}"
fi
dart compile kernel tool/generate.dart -o "$generator" >/dev/null
# Writes every page into docs/, and the example app's routes unless [--pages] says not to.
write_pages() {
  # The colours the Style and Palette chips draw and what each preset changes, read from each look's theme, and the
  # settings under Adjust, read from its list. One run compiles the looks once for all three.
  (cd examples && flutter test --no-pub --concurrency=1 tool/site_swatches.dart tool/site_presets.dart tool/site_adjust.dart \
    --dart-define=swatches="$root/build/site-swatches.json" \
    --dart-define=presets="$root/build/site-presets.json" \
    --dart-define=adjust="$root/build/site-adjust.json") &&
    dart "$generator" "$stage/docs" "$@"
}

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
# Builds docs/<build> with the routes last written.
build_app() {
  if [[ "$1" == examples-wasm ]]; then
    build_examples "$1" --wasm
  else
    build_examples "$1" --no-wasm-dry-run
    # A preview asks for some ten files of code then, not for some 450.
    dart tool/join_parts.dart "$stage/docs/$1"
  fi
  share_canvaskit "$1"
  name_after_content "$1"
}
if $pages_only; then
  write_pages
  for app in "${apps[@]}"; do cp -R "$dest/$app" "$stage/docs/$app"; done
else
  # The pages take two minutes, and neither they nor the apps wait for the other. The routes are the apps': in a whole build
  # the first has every look.
  some_routes=true
  write_pages --pages >"$stage/pages.log" 2>&1 &
  pages=$!
  for app in "${builds[@]}"; do
    routes=$app
    if [[ -z "$looks" && "$app" == examples ]]; then routes=all; fi
    dart "$generator" --routes "$routes" ${looks:+--looks "$looks"}
    build_app "$app"
  done
  written=0
  wait "$pages" || written=$?
  pages=
  cat "$stage/pages.log"
  ((written == 0)) || exit "$written"
fi
# Each page asks for the previews by the name of this build.
build=$(for app in "${builds[@]}"; do cat "$stage/docs/$app/index.html"; done | shasum -a 256 | cut -c1-12)
find "$stage/docs" -name '*.html' -exec perl -pi -e "s/ data-build=\"\"/ data-build=\"$build\"/" {} +
dart tool/check_site_looks.dart "$stage/docs"

if [[ -d "$dest" ]]; then mv "$dest" "$stage/previous"; fi
if ! mv "$stage/docs" "$dest"; then
  if [[ -d "$stage/previous" ]]; then mv "$stage/previous" "$dest"; fi
  exit 1
fi
cp "$dest/404.html" "$stage/404.html"
mv "$stage/404.html" "$root/build/site/404.html"
if [[ -n "$looks" ]]; then
  echo "$looks" >"$root/build/site/some-looks.txt"
  echo "== built the site on $built_on, with the previews of $looks alone"
elif $pages_only; then
  echo "== built the pages on $built_on; the apps are those of the build before"
else
  rm -f "$root/build/site/some-looks.txt"
  echo "== built the site on $built_on"
fi
