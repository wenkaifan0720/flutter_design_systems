#!/usr/bin/env bash
# Releases the packages from main: ui_core, then ui_core_test, then every other package whose version pub.dev does not
# have yet. Each goes out from its stage (tool/stage.sh): the archive pub builds, without the workspace lines, checked
# to resolve and analyze on its own. A tag `<package>-v<version>` marks each.
#
#   tool/release.sh [--no-push [--jobs <n>]] [--staged <dir>] [<package>...]
#
#   --no-push   every check, and every stage (each package beside the stages of the ones before it, <n> at a time), on
#               the current commit; nothing is published, tagged or pushed.
#   --staged <dir>
#               takes each stage from <dir>, where tool/stage.sh made it from the same code within the last day, and
#               stages nothing anew. All are looked at before anything is published: one of other code, made with
#               another Flutter, older, or changed since, stops the run.
#   <package>   release only these (in the order above); by default, every published package of the workspace. One
#               whose pubspec requires a newer Flutter than the one on PATH stops the run before anything is published.
#
# A package whose version pub.dev lists already, or whose tag exists, is skipped. Before a package is staged, pub must
# resolve each package of this repository it depends on at the version this run published, three times in a row
# (tool/pub_resolves.sh --steady 3, tried every 30 seconds for up to 15 minutes): pub.dev's listing names a version
# minutes before pub is always served it, and one resolve can pass while the next is served the old listing. The stage
# then waits as long for its own fetch of the listing, which can lag pub's. A package's cached listing is dropped once
# it is published. Publishing needs `dart pub` signed in to an uploader of each package and `gh` signed in to this
# repository. The tags carry the committer's address, so a release runs only when that address is a GitHub noreply
# one (@users.noreply.github.com). With RELEASE_LOCK=<file> the run holds that lock (lockf, or flock on Linux) for its
# whole length, so other release jobs on the machine wait for it.
set -euo pipefail

if [[ -n "${RELEASE_LOCK:-}" && -z "${RELEASE_LOCK_HELD:-}" ]]; then
  export RELEASE_LOCK_HELD=1
  if command -v lockf >/dev/null; then
    exec lockf -t 10800 "$RELEASE_LOCK" "$0" "$@"
  fi
  exec flock -w 10800 "$RELEASE_LOCK" "$0" "$@"
fi

push=1
jobs=1
staged=""
only=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-push) push=0 ;;
    --jobs | --staged)
      [[ -n "${2:-}" ]] || {
        echo "release: $1 needs a value" >&2
        exit 2
      }
      if [[ "$1" == --jobs ]]; then jobs="$2"; else staged="$2"; fi
      shift
      ;;
    -*)
      echo "usage: tool/release.sh [--no-push [--jobs <n>]] [--staged <dir>] [<package>...]" >&2
      exit 2
      ;;
    *) only+=("$1") ;;
  esac
  shift
done

root="$(git rev-parse --show-toplevel)"
hosted="${PUB_HOSTED_URL:-https://pub.dev}"
out="${TMPDIR:-/tmp}/fds-release"

fail() {
  echo "release: $*" >&2
  exit 1
}

# Whether pub.dev lists version $2 of package $1: in the package's listing (/api/packages/$1), which pub get reads.
# pub.dev serves /api/packages/$1/versions/$2 before the listing has the version.
on_pub_dev() {
  local listing
  listing="$(curl -fsS -H 'Accept: application/vnd.pub.v2+json' "$hosted/api/packages/$1" 2>/dev/null)" || return 1
  grep -qF "\"version\":\"$2\"" <<<"$listing"
}

# pub keeps each package's version listing in its cache ($PUB_CACHE/hosted/<host>/.cache/<package>-versions.json) and
# can answer from it after an upload has changed it, so a resolve misses a version published minutes before. A
# listing dropped is fetched again.
pub_cache="${PUB_CACHE:-$HOME/.pub-cache}"
host_dir="${hosted#*://}"
host_dir="${host_dir%/}"
host_dir="${host_dir//\//%47}"
host_dir="${host_dir//:/%58}"
forget_listing() { rm -f "${pub_cache:?}/hosted/${host_dir:?}/.cache/${1:?}-versions.json"; }

# The workspace's published packages: ui_core, ui_core_test, then the rest by name.
members() {
  local all
  if grep -qE '^  - packages/\*' "$root/pubspec.yaml"; then
    all="$(for d in "$root"/packages/*/; do basename "$d"; done)"
  else
    all="$(sed -nE 's#^  - packages/([^/]+)$#\1#p' "$root/pubspec.yaml")"
  fi
  local p
  for p in ui_core ui_core_test $(printf '%s\n' $all | grep -vxE 'ui_core|ui_core_test' | sort); do
    grep -qxF "$p" <<<"$all" || continue
    [[ -f "$root/packages/$p/pubspec.yaml" ]] || continue
    grep -q '^publish_to: none' "$root/packages/$p/pubspec.yaml" || echo "$p"
  done
}

# 1. The commit: a clean tree, and for a real release main as it is on GitHub.
[[ -z "$(git -C "$root" status --porcelain)" ]] || fail "the tree has uncommitted changes"
sha="$(git -C "$root" rev-parse HEAD)"
if [[ $push == 1 ]]; then
  # The tags (tag -a) carry the committer's address, and this repository is public.
  tagger="$({ git -C "$root" var GIT_COMMITTER_IDENT 2>/dev/null || true; } | sed -nE 's/.*<([^>]*)>.*/\1/p')"
  [[ "$tagger" == *@users.noreply.github.com ]] ||
    fail "the tags would carry <${tagger:-no address}>; set one: git config user.email <id>+<login>@users.noreply.github.com"
  [[ "$(git -C "$root" rev-parse --abbrev-ref HEAD)" == main ]] || fail "release from main"
  git -C "$root" fetch -q origin main
  [[ "$sha" == "$(git -C "$root" rev-parse origin/main)" ]] || fail "HEAD is not origin/main"
fi

# 2. What goes: each package whose version is new, untagged, and heads its CHANGELOG. (Lists are matched from a
# here-string: under pipefail, `list | grep -q` fails when grep stops reading at its first match.)
published_members="$(members)"
# The Flutter this run has, from --version --machine (the plain --version can open with an upgrade banner or a wait for
# another command's startup lock).
have="$({ flutter --version --machine 2>/dev/null || true; } | sed -nE 's/.*"frameworkVersion": *"([0-9][0-9.]*)".*/\1/p')"
[[ -n "$have" ]] || fail "cannot read this Flutter's version (flutter --version --machine)"
named="$(printf '%s\n' "${only[@]+"${only[@]}"}")"
release=()
for package in $published_members; do
  if [[ ${#only[@]} -gt 0 ]] && ! grep -qxF "$package" <<<"$named"; then
    continue
  fi
  dir="$root/packages/$package"
  version="$(sed -n 's/^version: *//p' "$dir/pubspec.yaml")"
  if git -C "$root" rev-parse -q --verify "refs/tags/$package-v$version" >/dev/null || on_pub_dev "$package" "$version"; then
    echo "$package $version is out already: skipped"
    continue
  fi
  [[ "$(head -n 1 "$dir/CHANGELOG.md")" == "## $version" ]] || fail "$package: CHANGELOG.md does not start with ## $version"
  # A package whose Flutter floor is above this run's Flutter stops the run here, before anything is published.
  floor="$(sed -nE 's/^  flutter: *"?>=([0-9][0-9.]*).*/\1/p' "$dir/pubspec.yaml")"
  if [[ -n "$floor" ]] && ! printf '%s\n' "$floor" "$have" | sort -V -C; then
    fail "$package needs Flutter $floor or later and this run has $have"
  fi
  release+=("$package")
done
for package in "${only[@]+"${only[@]}"}"; do
  grep -qxF "$package" <<<"$published_members" || fail "$package is not a published package of the workspace"
done
[[ ${#release[@]} -gt 0 ]] || {
  echo "release: nothing to release"
  exit 0
}
echo "== to release, in order: ${release[*]}"

# 3. The stages made before, all of them before anything is published. --no-push without them: stage each, beside the
# stages of the ones before it; publish nothing.
if [[ -n "$staged" ]]; then
  bash "$root/tool/stage.sh" --made "$staged" --out "$out" "${release[@]}"
fi
if [[ $push == 0 ]]; then
  [[ -n "$staged" ]] || bash "$root/tool/stage.sh" --coming --jobs "$jobs" --out "$out" "${release[@]}"
  echo "== --no-push: would wait for ci.yaml on $sha, then publish and tag each, in that order"
  exit 0
fi

# 4. CI: each package that goes out has passed its tests, and the check of its API docs and its archive, in a run of this
# version of ui_core, and its own folder is the same since (tool/ci_pick.py --untested). The version's one run of everything
# has all of it; what was red there has run again by its name. The push to main tests none.
echo "== waiting for ci.yaml: every package that goes out, with the code of $sha"
waiting=""
for minute in $(seq 1 180); do
  waiting="$(GITHUB_TOKEN="$(gh auth token)" python3 "$root/tool/ci_pick.py" --untested "${release[@]}")" ||
    fail "cannot read the runs of ci.yaml"
  [[ -n "$waiting" ]] || break
  going="$(gh run list --workflow ci.yaml --commit "$sha" --json status --jq 'map(select(.status != "completed")) | length')"
  # A push takes some minutes to show as a run.
  [[ "$going" != 0 || $minute -le 10 ]] || fail "no run of ci.yaml has passed all tests of these with their code of now; start one by hand with their names:" $waiting
  sleep 60
done
[[ -z "$waiting" ]] || fail "ci.yaml has not passed these within three hours:" $waiting
echo "ci.yaml has passed all of them"

# The published packages of this repository that packages/$1's pubspec.yaml, or its example's, names: those that this run
# has published, and with "all" as $2 the others too.
deps_of() {
  local spec dep
  for spec in "$root/packages/$1/pubspec.yaml" "$root/packages/$1/example/pubspec.yaml"; do
    [[ -f "$spec" ]] || continue
    awk '/^[a-z_]+:/ { section = $1 } section ~ /^(dev_)?dependencies:$/ && /^  [a-z0-9_]+:/ { sub(/^  /, ""); sub(/:.*/, ""); print }' "$spec"
  done | sort -u | while read -r dep; do
    [[ "$dep" != "$1" ]] || continue
    if grep -qxF "$dep" <<<"$(printf '%s\n' "${published[@]+"${published[@]}"}")" ||
      { [[ "${2:-}" == all ]] && grep -qxF "$dep" <<<"$published_members"; }; then
      echo "$dep"
    fi
  done
}

# 5. Each in order: wait until pub resolves what it needs from this run, stage it, publish the stage, tag it.
published=()
resolved=""
for package in "${release[@]}"; do
  needs=()
  for dep in $(deps_of "$package" ${staged:+all}); do
    needs+=("$dep" "$(sed -n 's/^version: *//p' "$root/packages/$dep/pubspec.yaml")")
  done
  if [[ ${#needs[@]} -gt 0 ]]; then
    # With stages made before, the packages after the first need the same as it did: one resolve more is enough for each.
    steady=3
    [[ -z "$staged" || "${needs[*]}" != "$resolved" ]] || steady=1
    bash "$root/tool/pub_resolves.sh" --wait 900 --steady "$steady" "${needs[@]}" || fail "pub does not resolve what $package depends on yet"
    resolved="${needs[*]}"
  fi
  [[ -n "$staged" ]] || STAGE_LISTING_WAIT=900 bash "$root/tool/stage.sh" --out "$out" "$package"
  version="$(sed -n 's/^version: *//p' "$root/packages/$package/pubspec.yaml")"
  echo "== publishing $package $version"
  dart pub publish --force --directory="$out/$package"
  forget_listing "$package"
  git -C "$root" tag -a "$package-v$version" -m "$package $version" "$sha"
  git -C "$root" push -q origin "refs/tags/$package-v$version"
  echo "$package $version published and tagged $package-v$version"
  published+=("$package")
done
