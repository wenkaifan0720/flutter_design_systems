#!/usr/bin/env bash
# Stages packages as pub.dev will serve them, and checks that each stage stands on its own.
#
#   tool/stage.sh [--out <dir>] [--coming] [--jobs <n>] <package>...
#   tool/stage.sh [--out <dir>] --made <dir> <package>...
#
# For each package (packages/<package>):
#   1. `dart pub publish --dry-run` reports 0 warnings (a hint, such as a version that is not the next one, is shown).
#   2. `dart pub publish --to-archive` writes the archive pub would upload, and it is unpacked into <dir>/<package>: the
#      stage. The dry run has validated the package, so this doesn't do it again. Its pubspec.yaml files lose `resolution: workspace`, so the package and its example resolve after a
#      download (pub get fails in a workspace member with no workspace root above it). tool/release.sh publishes the
#      stage; pub leaves the files a check adds (pubspec.lock, pubspec_overrides.yaml, .dart_tool) out of the upload.
#   3. A copy of the stage resolves from pub.dev alone, its example beside it, and `dart analyze --fatal-infos` passes.
#      A dev dependency on a package of this repository that is not published (publish_to: none, such as the layout
#      review) is left out of the copy, as pub.dev leaves it out (brutal_ui 3.0.0 has one and scores 160/160): the
#      copy is analyzed without its tests, which need the repository.
#
# A dependency on another package of this repository whose version is not on pub.dev yet (one the same release
# publishes first) fails the stage, unless --coming is given: then the copy resolves it from that package's own stage,
# through a pubspec_overrides.yaml, as it will resolve once the release has published it. The stage itself carries no
# override. With --jobs, the packages the others wait for are staged first, and then <n> at a time; every one is tried, also
# after a fault in another. <dir> defaults to $TMPDIR/fds-stage, outside the repository, so no analysis_options.yaml of the repository's
# reaches a stage. A package whose pubspec names a Flutter floor above the Flutter on PATH fails before its dry run.
#
# Beside each stage that has passed, <dir>/<package>.stage says what it was made of: the git trees of the package and of
# the packages of this repository that it names, the Flutter, the time, and a checksum over the stage's files. A package
# staged with uncommitted changes under packages/ gets none.
#
# With --made <dir> nothing is staged: the stages that an earlier run left in <dir> are copied to --out, for a release
# that was prepared the day before. One without that note, made of other code than HEAD's, with another Flutter than the
# one on PATH or more than a day ago, or whose files have changed since, fails.
#
# pub.dev counts as having a version once the package's listing (/api/packages/<package>) has it and pub resolves it
# (tool/pub_resolves.sh: pub can be served a listing without a version minutes after pub.dev's listing names it), and
# the cached listings of the repository's packages are dropped before each resolve, so a stage never resolves from a
# listing older than an upload. With STAGE_PUB_CACHE=<dir> the stage's resolves use that pub cache instead of PUB_CACHE.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
out="${TMPDIR:-/tmp}/fds-stage"
coming=0
jobs=1
made=""
names=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out)
      out="$2"
      shift 2
      ;;
    --coming)
      coming=1
      shift
      ;;
    --jobs)
      jobs="$2"
      shift 2
      ;;
    --made)
      made="$2"
      shift 2
      ;;
    -*)
      echo "usage: tool/stage.sh [--out <dir>] [--coming] [--jobs <n>] [--made <dir>] <package>..." >&2
      exit 2
      ;;
    *)
      names+=("$1")
      shift
      ;;
  esac
done
[[ ${#names[@]} -gt 0 ]] || {
  echo "usage: tool/stage.sh [--out <dir>] [--coming] [--jobs <n>] [--made <dir>] <package>..." >&2
  exit 2
}
mkdir -p "$out"
out="$(cd "$out" && pwd)"
hosted="${PUB_HOSTED_URL:-https://pub.dev}"

fail() {
  echo "stage: $*" >&2
  exit 1
}

version_of() { sed -n 's/^version: *//p' "$1/pubspec.yaml"; }
# The Flutter a package's pubspec in $1 requires at least (`flutter: ">=x"`), the Flutter on PATH, and whether it meets
# the floor. The version comes from --version --machine: the plain --version can open with an upgrade banner or a wait
# for another command's startup lock.
flutter_floor() { sed -nE 's/^  flutter: *"?>=([0-9][0-9.]*).*/\1/p' "$1/pubspec.yaml"; }
flutter_have() {
  { flutter --version --machine 2>/dev/null || true; } | sed -nE 's/.*"frameworkVersion": *"([0-9][0-9.]*)".*/\1/p'
}
flutter_floor_met() {
  local floor have
  floor="$(flutter_floor "$1")"
  [[ -n "$floor" ]] || return 0
  have="$(flutter_have)"
  [[ -n "$have" ]] || fail "cannot read this Flutter's version (flutter --version --machine)"
  printf '%s\n' "$floor" "$have" | sort -V -C
}

# Whether pub.dev lists version $2 of package $1: in the package's listing (/api/packages/$1), which pub get reads.
# pub.dev serves /api/packages/$1/versions/$2 before the listing has the version, and this request can be served an
# older listing for minutes after pub's own fetch gets the new one. With STAGE_LISTING_WAIT=<seconds> (tool/release.sh
# sets it after publishing what the package depends on) the listing is fetched again every 15 s for up to that long.
on_pub_dev() {
  local listing waited=0 wait="${STAGE_LISTING_WAIT:-0}"
  while :; do
    listing="$(curl -fsS -H 'Accept: application/vnd.pub.v2+json' "$hosted/api/packages/$1" 2>/dev/null)" &&
      grep -qF "\"version\":\"$2\"" <<<"$listing" && return 0
    ((waited < wait)) || return 1
    sleep 15
    ((waited += 15))
  done
}

# Whether pub resolves version $2 of package $1 from pub.dev: a throwaway resolve on a fresh listing, tried again for up
# to five minutes (one failed fetch is not an answer: pub can be served an old listing just after a resolve passed).
pub_resolves() { bash "$root/tool/pub_resolves.sh" --wait 300 "$1" "$2" >/dev/null 2>&1; }

# Whether pub.dev has the package $1 of this repository in the version it has here, and pub resolves it. Asked once a run.
served=" "
unserved=" "
from_pub_dev() {
  local version
  version="$(version_of "$root/packages/$1")"
  case "$served" in *" $1 "*) return 0 ;; esac
  case "$unserved" in *" $1 "*) return 1 ;; esac
  if on_pub_dev "$1" "$version"; then
    if pub_resolves "$1" "$version"; then
      served+="$1 "
      return 0
    fi
    echo "stage: pub.dev lists $1 $version, but pub does not resolve it" >&2
  fi
  unserved+="$1 "
  return 1
}

# pub keeps each package's version listing in its cache ($PUB_CACHE/hosted/<host>/.cache/<package>-versions.json) and
# can answer from it after an upload has changed it, so a resolve misses a version published minutes before. A
# listing dropped is fetched again.
if [[ -n "${STAGE_PUB_CACHE:-}" ]]; then
  export PUB_CACHE="$STAGE_PUB_CACHE"
fi
pub_cache="${PUB_CACHE:-$HOME/.pub-cache}"
host_dir="${hosted#*://}"
host_dir="${host_dir%/}"
host_dir="${host_dir//\//%47}"
host_dir="${host_dir//:/%58}"
forget_listing() { rm -f "${pub_cache:?}/hosted/${host_dir:?}/.cache/${1:?}-versions.json"; }

# Drops the cached listings of this repository's packages that the pubspec.yaml files in $@ name.
forget_repo_listings() {
  local dep
  for dep in $(for d in "$@"; do deps_of "$d"; done | sort -u); do
    if in_repo "$dep"; then forget_listing "$dep"; fi
  done
}

# The names under dependencies: and dev_dependencies: in the pubspec.yaml in $1, if there is one.
deps_of() {
  [[ -f "$1/pubspec.yaml" ]] || return 0
  awk '/^[a-z_]+:/ { section = $1 } section ~ /^(dev_)?dependencies:$/ && /^  [a-z0-9_]+:/ { sub(/^  /, ""); sub(/:.*/, ""); print }' "$1/pubspec.yaml"
}

# Whether $1 names a package of this repository (packages/$1, named so in its pubspec).
in_repo() { [[ -f "$root/packages/$1/pubspec.yaml" ]] && grep -qx "name: $1" "$root/packages/$1/pubspec.yaml"; }

# Whether $1 names a package of this repository that is not published (packages/$1 or tool/$1, publish_to: none).
repo_only() {
  local spec
  for spec in "$root/packages/$1/pubspec.yaml" "$root/tool/$1/pubspec.yaml"; do
    [[ -f "$spec" ]] && grep -qx "name: $1" "$spec" && grep -q '^publish_to: none' "$spec" && return 0
  done
  return 1
}

# The names under dev_dependencies: in the pubspec.yaml in $1.
dev_deps_of() {
  awk '/^[a-z_]+:/ { section = $1 } section == "dev_dependencies:" && /^  [a-z0-9_]+:/ { sub(/^  /, ""); sub(/:.*/, ""); print }' "$1/pubspec.yaml"
}

# The pubspec.yaml in $1 without the dev dependencies named in $2 (" a b "), each with the lines under it.
drop_dev_deps() {
  awk -v drop="$2" '
    /^[a-z_]+:/ { section = $1; skip = 0 }
    section == "dev_dependencies:" && /^  [a-z0-9_]+:/ { n = $1; sub(/:$/, "", n); skip = index(drop, " " n " ") > 0 }
    !skip { print }' "$1/pubspec.yaml" >"$1/pubspec.yaml.tmp"
  mv "$1/pubspec.yaml.tmp" "$1/pubspec.yaml"
}

# The package $1 and each package of this repository that it or its example names, with their git trees at HEAD.
trees_of() {
  local dir="$root/packages/$1" p
  for p in $( (echo "$1" && deps_of "$dir" && deps_of "$dir/example") | sort -u); do
    if in_repo "$p"; then echo "tree $p $(git -C "$root" rev-parse "HEAD:packages/$p")"; fi
  done
}

# One checksum over the names and the content of all files in $1.
sum_of() {
  (cd "$1" && find . ! -type d -print0 | LC_ALL=C sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -d' ' -f1)
}

# Notes beside the stage of $1 what it was made of.
note() {
  local trees have sum
  [[ -z "$(git -C "$root" status --porcelain -- packages)" ]] || return 0
  trees="$(trees_of "$1")"
  have="$(flutter_have)"
  [[ -n "$have" ]] || fail "cannot read this Flutter's version (flutter --version --machine)"
  sum="$(sum_of "$out/$1")"
  printf '%s\nflutter %s\nmade %s\nfiles %s\n' "$trees" "$have" "$(date +%s)" "$sum" >"$out/$1.stage"
}

# Copies the stage of $1 from $made to $out, where its note says that it is this commit's and of the Flutter $have, and
# checks the copy's files.
take() {
  local name="$1" note="$made/$1.stage" age
  [[ -d "$made/$name" && -f "$note" ]] || fail "$name: $made has no stage of it with a note of what it was made of"
  [[ "$(grep '^tree ' "$note")" == "$(trees_of "$name")" ]] || fail "$name: its stage in $made was made of other code than HEAD's"
  [[ "$(sed -n 's/^flutter //p' "$note")" == "$have" ]] ||
    fail "$name: its stage in $made was made with Flutter $(sed -n 's/^flutter //p' "$note"); this one is $have"
  age=$(($(date +%s) - $(sed -n 's/^made //p' "$note")))
  ((age <= 86400)) || fail "$name: its stage in $made is more than a day old"
  rm -rf "${out:?}/${name:?}"
  cp -R "$made/$name" "$out/$name"
  [[ "$(sed -n 's/^files //p' "$note")" == "$(sum_of "$out/$name")" ]] || {
    rm -rf "${out:?}/${name:?}"
    fail "$name: the files of its stage in $made have changed since it was made"
  }
  echo "$name $(version_of "$out/$name"): the stage in $made, made $((age / 60)) minutes ago: $out/$name"
}

staged=" "
stage() {
  local name="$1" dir="$root/packages/$1"
  case "$staged" in *" $name "*) return 0 ;; esac
  in_repo "$name" || fail "no package $name under packages/"
  ! grep -q '^publish_to: none' "$dir/pubspec.yaml" || fail "$name is not published (publish_to: none)"
  flutter_floor_met "$dir" ||
    fail "$name needs Flutter $(flutter_floor "$dir") or later; this Flutter is $(flutter_have)"
  local version
  version="$(version_of "$dir")"

  # 1. The dry run.
  local dry
  forget_repo_listings "$dir" "$dir/example"
  dry="$(dart pub publish --dry-run --directory="$dir" 2>&1)" || {
    echo "$dry"
    fail "$name: the dry run failed"
  }
  [[ "$dry" == *"Package has 0 warnings."* || "$dry" == *"Package has 0 warnings and "* ]] || {
    echo "$dry"
    fail "$name: the dry run has warnings"
  }
  local hints
  hints="$(printf '%s\n' "$dry" | awk '/^Package validation found the following hint/ { on = 1; next } on && /^\* / { sub(/^\* /, ""); printf "%s%s", sep, $0; sep = " " }')"

  # 2. The archive, unpacked, without the workspace lines.
  local archive="$out/$name-$version.tar.gz" stage="$out/$name" log
  rm -rf "${stage:?}" "${archive:?}" "${stage:?}.stage"
  log="$(dart pub publish --to-archive="$archive" --skip-validation --directory="$dir" 2>&1)" || {
    echo "$log"
    fail "$name: no archive"
  }
  mkdir -p "$stage"
  tar -xzf "$archive" -C "$stage"
  local spec
  while IFS= read -r spec; do
    sed '/^resolution: workspace$/d' "$spec" >"$spec.tmp"
    mv "$spec.tmp" "$spec"
  done < <(find "$stage" -name pubspec.yaml)
  local files
  files="$(tar -tzf "$archive" | grep -cv '/$')"

  # 3. A copy resolves from pub.dev alone (and from the stages of what this release publishes first, with --coming).
  local check="$out/.check/$name" overrides="" note="" tests="" local_only=" " dep v
  for dep in $(dev_deps_of "$stage"); do
    ! repo_only "$dep" || local_only+="$dep "
  done
  for dep in $( (deps_of "$stage" && deps_of "$stage/example") | sort -u); do
    [[ "$dep" != "$name" ]] && in_repo "$dep" || continue
    [[ "$local_only" != *" $dep "* ]] || continue
    v="$(version_of "$root/packages/$dep")"
    ! from_pub_dev "$dep" || continue
    [[ $coming == 1 ]] || fail "$name depends on $dep, whose version $v pub does not resolve from pub.dev yet: publish $dep first, or stage with --coming"
    stage "$dep"
    overrides+="  $dep:"$'\n'"    path: $out/$dep"$'\n'
    note+=" $dep $v"
  done
  rm -rf "${check:?}"
  mkdir -p "$out/.check"
  cp -R "$stage" "$check"
  if [[ "$local_only" != " " ]]; then
    drop_dev_deps "$check" "$local_only"
    rm -rf "${check:?}/test"
    tests=" (its tests need the repository's${local_only% })"
  fi
  if [[ -n "$overrides" ]]; then
    printf 'dependency_overrides:\n%s' "$overrides" >"$check/pubspec_overrides.yaml"
    [[ ! -d "$check/example" ]] || cp "$check/pubspec_overrides.yaml" "$check/example/pubspec_overrides.yaml"
  fi
  forget_repo_listings "$check" "$check/example"
  flutter pub get --directory="$check" >"$out/.check/$name.pub.log" 2>&1 || {
    cat "$out/.check/$name.pub.log"
    fail "$name: the stage does not resolve from pub.dev"
  }
  if [[ -f "$check/example/pubspec.yaml" ]]; then
    flutter pub get --directory="$check/example" >"$out/.check/$name.example.pub.log" 2>&1 || {
      cat "$out/.check/$name.example.pub.log"
      fail "$name: the stage's example does not resolve"
    }
  fi
  dart analyze --fatal-infos "$check" >"$out/.check/$name.analyze.log" 2>&1 || {
    cat "$out/.check/$name.analyze.log"
    fail "$name: the stage does not analyze clean"
  }
  rm -rf "${check:?}"
  note "$name"
  staged+="$name "
  echo "$name $version: $files files, 0 warnings, resolves alone${note:+ (beside the stages of$note)}, analyzes clean${tests}${hints:+; pub hints: $hints}: $stage"
}

if [[ -n "$made" ]]; then
  made="$(cd "$made" && pwd)" || fail "no folder $made"
  [[ "$made" != "$out" ]] || fail "--made and --out are the same folder"
  have="$(flutter_have)"
  [[ -n "$have" ]] || fail "cannot read this Flutter's version (flutter --version --machine)"
  for name in "${names[@]}"; do
    take "$name"
  done
  exit 0
fi

if ((jobs == 1)); then
  for name in "${names[@]}"; do
    stage "$name"
  done
  exit 0
fi

# The packages the others wait for, one after another.
if [[ $coming == 1 ]]; then
  for name in "${names[@]}"; do
    dir="$root/packages/$name"
    for dep in $( (deps_of "$dir" && deps_of "$dir/example") | sort -u); do
      [[ "$dep" != "$name" ]] && in_repo "$dep" && ! repo_only "$dep" || continue
      from_pub_dev "$dep" || stage "$dep"
    done
  done
fi

# The rest, dealt out to <jobs> rows. Each stage is a shell of its own that ends at its first fault. (It is waited for, as a
# shell inside `||` would go on after a fault.)
rest=()
for name in "${names[@]}"; do
  case "$staged" in *" $name "*) ;; *) rest+=("$name") ;; esac
done
mkdir -p "$out/.check"
rows=()
for ((row = 0; row < jobs; row++)); do
  (
    failed=0
    for ((i = row; i < ${#rest[@]}; i += jobs)); do
      log="$out/.check/${rest[i]}.log"
      (stage "${rest[i]}") >"$log" 2>&1 &
      wait "$!" || failed=1
      cat "$log"
    done
    exit "$failed"
  ) &
  rows+=("$!")
done
failed=0
for row in "${rows[@]}"; do
  wait "$row" || failed=1
done
exit "$failed"
