#!/usr/bin/env bash
# Whether pub resolves each <package> at exactly <version> from the hosted repository (PUB_HOSTED_URL, else pub.dev), as
# an app's `flutter pub get` will: a throwaway package that depends on those versions alone, resolved after each one's
# cached listing is dropped, so pub fetches the listing afresh.
#
#   tool/pub_resolves.sh [--wait <seconds>] <package> <version> [<package> <version>...]
#
#   --wait <seconds>   try again every PUB_RESOLVES_EVERY seconds (30) until the versions resolve or the seconds run out.
#
# pub.dev's listing (/api/packages/<package>) can name a version before pub's own fetch of it does: after ui_core 3.2.0
# went out, curl saw it at once, while `pub get` was served the listing without it for three minutes more.
set -euo pipefail

wait_s=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --wait)
      wait_s="$2"
      shift 2
      ;;
    -*)
      echo "usage: tool/pub_resolves.sh [--wait <seconds>] <package> <version>..." >&2
      exit 2
      ;;
    *) break ;;
  esac
done
[[ $# -gt 0 && $(($# % 2)) -eq 0 ]] || {
  echo "usage: tool/pub_resolves.sh [--wait <seconds>] <package> <version>..." >&2
  exit 2
}
every="${PUB_RESOLVES_EVERY:-30}"

hosted="${PUB_HOSTED_URL:-https://pub.dev}"
pub_cache="${PUB_CACHE:-$HOME/.pub-cache}"
host_dir="${hosted#*://}"
host_dir="${host_dir%/}"
host_dir="${host_dir//\//%47}"
host_dir="${host_dir//:/%58}"
forget_listing() { rm -f "${pub_cache:?}/hosted/${host_dir:?}/.cache/${1:?}-versions.json"; }

check="$(mktemp -d "${TMPDIR:-/tmp}/pub_resolves.XXXXXX")"
trap 'rm -rf "${check:?}"' EXIT
{
  printf 'name: pub_resolves_check\npublish_to: none\nenvironment:\n  sdk: ">=3.0.0 <4.0.0"\ndependencies:\n'
  for ((i = 1; i < $#; i += 2)); do
    j=$((i + 1))
    printf '  %s: "%s"\n' "${!i}" "${!j}"
  done
} >"$check/pubspec.yaml"
names=()
for ((i = 1; i < $#; i += 2)); do
  j=$((i + 1))
  names+=("${!i} ${!j}")
done

start=$SECONDS
while true; do
  for ((i = 1; i < $#; i += 2)); do forget_listing "${!i}"; done
  if log="$(flutter pub get --directory="$check" 2>&1)"; then
    echo "pub resolves $(IFS=,; echo "${names[*]}" | sed 's/,/, /g')"
    exit 0
  fi
  if ((SECONDS - start + every > wait_s)); then
    echo "$log" >&2
    echo "pub_resolves: pub does not resolve $(IFS=,; echo "${names[*]}" | sed 's/,/, /g') from $hosted" >&2
    exit 1
  fi
  echo "pub does not resolve $(IFS=,; echo "${names[*]}" | sed 's/,/, /g') yet; trying again in ${every} s"
  sleep "$every"
done
