#!/usr/bin/env bash
# Makes the commit that puts build/site/ live: the live site, the gh-pages branch, with a new docs/. It pushes nothing
# and prints the command that does. From the repository root, after site/tool/build.sh:
#
#   bash site/tool/pages.sh <commit message file> [built site, build/site by default]
#
# A build's scripts lie in folders of its own, docs/examples/<id>/ and docs/examples-wasm/<id>/. A browser keeps a page
# for ten minutes, and a tab stays open for longer, so the live build's folders stay beside the new ones: without them,
# a reader who came before the push finds empty previews. The folders of the build before the live one go. The drawing
# engine that the live build's apps load, docs/canvaskit/<id>/, stays with them; most builds share one.
# Every other address that answers today does so afterwards. The new build writes the pages and their texts, also those of
# a discontinued look; a picture, a part of a page or a code file that it no longer has stays as it is, for the tabs that
# ask for it. When a page or a text would be gone, this stops and names it.
# Outside docs/ nothing changes but <look>/, the address a package gives as its home page: a look that has none yet gets a
# page there that leads to its page in the docs.
set -euo pipefail

message=${1:-}
site=${2:-build/site}
stop() {
  echo "pages: $*" >&2
  exit 1
}
[[ -f "$message" ]] || stop "usage: bash site/tool/pages.sh <commit message file> [built site]"
[[ -f "$site/docs/index.html" ]] || stop "$site is not a built site: run site/tool/build.sh"
[[ ! -e "$site/some-looks.txt" ]] || stop "$site has previews of $(cat "$site/some-looks.txt") alone: run site/tool/build.sh without --looks"

git fetch -q origin +refs/heads/gh-pages:refs/remotes/origin/gh-pages
live=$(git rev-parse origin/gh-pages)
repository=$(git rev-parse --absolute-git-dir)
stage=$(mktemp -d)
trap 'rm -rf "${stage:?}"' EXIT
export GIT_INDEX_FILE="$stage/index"

git read-tree "$live"
git ls-files -z docs | git update-index -z --force-remove --stdin
git --git-dir="$repository" --work-tree="$site" add -f docs

for page in "$site"/docs/looks/*/; do
  look=$(basename "$page")
  [[ "$look" != material && "$look" != cupertino && -z "$(git ls-files "$look/index.html")" ]] || continue
  page=$(
    cat <<EOF | git hash-object -w --stdin
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Flutter Design Systems</title>
<meta name="robots" content="noindex">
<link rel="canonical" href="https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/$look/">
<meta http-equiv="refresh" content="0; url=../docs/looks/$look/">
<script>location.replace("../docs/looks/$look/");</script>
</head>
<body>
<p><a href="../docs/looks/$look/">Go to this look’s page</a></p>
</body>
</html>
EOF
  )
  git update-index --add --cacheinfo "100644,$page,$look/index.html"
  echo "$look/ leads to docs/looks/$look/"
done

# The folder the index.html on standard input loads its scripts from.
folder() { sed -nE 's/.*src="([0-9a-f]{12})\/.*/\1/p' | sed -n 1p; }
for app in examples examples-wasm; do
  new=$(folder <"$site/docs/$app/index.html")
  old=$(git show "$live:docs/$app/index.html" | folder)
  [[ -n "$new" && -n "$old" ]] || stop "docs/$app/index.html names no folder of scripts"
  [[ "$new" == "$old" ]] || git read-tree --prefix="docs/$app/$old/" "$live:docs/$app/$old"
  echo "docs/$app: $new is new, $old stays"
  engine=$(git show "$live:docs/$app/$old/flutter_bootstrap.js" |
    sed -nE "s/.*canvaskit\/([0-9a-f]{12})\/.*/\1/p" | sed -n 1p)
  if [[ -n "$engine" && -z "$(git ls-files "docs/canvaskit/$engine")" ]]; then
    git read-tree --prefix="docs/canvaskit/$engine/" "$live:docs/canvaskit/$engine"
    echo "docs/canvaskit: $engine stays"
  fi
done

# The live files outside the apps' folders, of those the ones the new site lacks.
lacking() {
  git ls-files >"$stage/new"
  git ls-tree -r "$live" | grep -vE '	docs/(examples|examples-wasm|canvaskit)/' |
    awk -F'\t' 'NR == FNR { have[$0]; next } !($2 in have)' "$stage/new" -
}
kept=$(lacking | awk -F'\t' '$2 ~ /^docs\/.*\// && ($2 ~ /\/parts\// || $2 !~ /\.(html|md)$/)')
if [[ -n "$kept" ]]; then
  git update-index --index-info <<<"$kept"
  echo "$(wc -l <<<"$kept" | tr -d ' ') files of the live docs stay for open tabs"
fi
gone=$(lacking | cut -f2)
[[ -z "$gone" ]] || stop "answer today and would not any more:"$'\n'"$gone"
echo "all $(git ls-tree -r --name-only "$live" | grep -cvE '^docs/(examples|examples-wasm|canvaskit)/') live addresses outside the apps stay"

tree=$(git write-tree)
bytes=$(git ls-tree -r -l "$tree" | awk '{ sum += $4 } END { printf "%.0f", sum }')
echo "the site is $((bytes / 1000000)) MB"
((bytes < 1000000000)) || stop "GitHub Pages takes a site of up to 1 GB"
commit=$(git commit-tree "$tree" -p "$live" -F "$message")
git update-ref refs/heads/gh-pages "$commit"
echo "to put it live: git push origin $commit:gh-pages"
