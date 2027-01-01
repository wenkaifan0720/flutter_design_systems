#!/usr/bin/env bash
# Has the site take every package from packages/ while any of them has a version pub.dev doesn't: writes
# site/pubspec_overrides.yaml and prints the packages pub.dev waits for. Once all are out it writes and prints nothing.
#
#   waiting=$(bash site/tool/unreleased.sh)
#
# So a release's commit is checked before it is published. Who calls it removes the overrides again.
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
overrides="$root/site/pubspec_overrides.yaml"
if [[ -e "$overrides" ]]; then
  echo "site/pubspec_overrides.yaml is there, and --unreleased writes its own" >&2
  exit 1
fi
listings=$(mktemp -d)
trap 'rm -rf "${listings:?}"' EXIT
# All at once: one after the other they took up to 20 seconds.
for dir in "$root"/packages/*/; do
  package=$(basename "$dir")
  # Asked again after a connection that broke or hung, too: one of many jobs meets one now and then.
  curl -sS --retry 5 --retry-all-errors --connect-timeout 10 --max-time 30 -o "$listings/$package" -w '%{http_code}' \
    -H 'Accept: application/vnd.pub.v2+json' "https://pub.dev/api/packages/$package" >"$listings/$package.status" &
done
wait
waiting=""
for dir in "$root"/packages/*/; do
  package=$(basename "$dir")
  version=$(sed -nE 's/^version: *//p' "$dir/pubspec.yaml")
  status=$(cat "$listings/$package.status")
  case "$status" in
    200) grep -qF "\"version\":\"$version\"" "$listings/$package" || waiting="$waiting, $package $version" ;;
    404) waiting="$waiting, $package $version" ;;
    *)
      echo "pub.dev answered $status for $package" >&2
      exit 1
      ;;
  esac
done
[[ -n "$waiting" ]] || exit 0
{
  echo "dependency_overrides:"
  for dir in "$root"/packages/*/; do
    printf '  %s:\n    path: ../packages/%s\n' "$(basename "$dir")" "$(basename "$dir")"
  done
} >"$overrides"
echo "${waiting#, }"
