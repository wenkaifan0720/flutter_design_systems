#!/usr/bin/env bash
# Releases ui_core and ui_core_test from main: checks each package, waits for CI on the commit, then publishes them in
# order (ui_core_test depends on ui_core) and pushes a tag for each, `<package>-v<version>`.
#
#   tool/release.sh            check, then publish and tag every package whose version has no tag yet
#   tool/release.sh --no-push  every check and dry run on the current commit; nothing is published, tagged or pushed
#
# A package whose version is tagged already is skipped, so releasing one package leaves the other alone. Publishing
# needs `dart pub` signed in to an uploader of both packages and `gh` signed in to this repository.
set -euo pipefail

push=1
case "${1:-}" in
  --no-push) push=0 ;;
  "") ;;
  *)
    echo "usage: tool/release.sh [--no-push]" >&2
    exit 2
    ;;
esac

root="$(git rev-parse --show-toplevel)"
packages=(ui_core ui_core_test)

fail() {
  echo "release: $*" >&2
  exit 1
}

# 1. The commit: a clean tree, and for a real release main as it is on GitHub.
[[ -z "$(git -C "$root" status --porcelain)" ]] || fail "the tree has uncommitted changes"
sha="$(git -C "$root" rev-parse HEAD)"
if [[ $push == 1 ]]; then
  [[ "$(git -C "$root" rev-parse --abbrev-ref HEAD)" == main ]] || fail "release from main"
  git -C "$root" fetch -q origin main
  [[ "$sha" == "$(git -C "$root" rev-parse origin/main)" ]] || fail "HEAD is not origin/main"
fi

# 2. Each package: its version not tagged yet, a CHANGELOG that starts with it, and a clean dry run.
release=()
for package in "${packages[@]}"; do
  dir="$root/packages/$package"
  version="$(sed -n 's/^version: *//p' "$dir/pubspec.yaml")"
  tag="$package-v$version"
  if git -C "$root" rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
    echo "$package $version is tagged already ($tag): skipped"
    continue
  fi
  [[ "$(head -n 1 "$dir/CHANGELOG.md")" == "## $version" ]] || fail "$package: CHANGELOG.md does not start with ## $version"
  echo "== $package $version: dry run"
  dart pub publish --dry-run --directory="$dir" || fail "$package: the dry run failed"
  release+=("$package $version $tag")
done
[[ ${#release[@]} -gt 0 ]] || {
  echo "release: nothing to release"
  exit 0
}

# 3. CI on the commit: the push to main's run of ci.yaml, finished and green.
if [[ $push == 0 ]]; then
  echo "== --no-push: would wait for ci.yaml on $sha, then publish:"
  printf '   %s\n' "${release[@]}"
  exit 0
fi
echo "== waiting for ci.yaml on $sha"
run=""
for _ in $(seq 1 60); do
  run="$(gh run list --workflow ci.yaml --commit "$sha" --event push --json databaseId --jq '.[0].databaseId // empty')"
  [[ -n "$run" ]] && break
  sleep 10
done
[[ -n "$run" ]] || fail "no ci.yaml run for $sha"
gh run watch "$run" --exit-status >/dev/null || fail "ci.yaml run $run did not pass"
echo "ci.yaml run $run passed"

# 4. Publish in order, tagging each as it lands.
for entry in "${release[@]}"; do
  read -r package version tag <<<"$entry"
  echo "== publishing $package $version"
  dart pub publish --force --directory="$root/packages/$package"
  git -C "$root" tag -a "$tag" -m "$package $version" "$sha"
  git -C "$root" push -q origin "refs/tags/$tag"
  echo "$package $version published and tagged $tag"
done
