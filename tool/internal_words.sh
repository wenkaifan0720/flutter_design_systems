#!/usr/bin/env bash
# Keeps names from this repository's private working history out of what the core packages publish and out of the
# root docs: each hit is rewritten as a plain description. CHANGELOG history and tests are excepted. Run from anywhere:
#   bash tool/internal_words.sh
set -euo pipefail
# A checkout other than this one may be given: bash tool/internal_words.sh <root>.
cd "${1:-$(dirname "$0")/..}"

# Words for every file below, matched as whole words with explicit boundaries (BSD and GNU grep read \b
# differently). "Stint", the demo site's study app, is named in the root README, so only the packages leave it out.
b='(^|[^[:alnum:]_])'
e='([^[:alnum:]_]|$)'
common="${b}(drip|lanes?|READY|[Bb]riefs?|core_release|[Cc]atalog(ue)?s?)${e}|change the source|design kit"
# Identifiers kept for compatibility until their next major.
allowed="DesignPalette\\.briefs|get briefs|\\[briefs\\]|briefs = |'briefs'"

packages=()
for p in packages/ui_core packages/ui_core_test; do
  for f in lib example README.md pubspec.yaml; do
    if [ -e "$p/$f" ]; then packages+=("$p/$f"); fi
  done
done

hits=$(
  {
    git grep -n -I -E "$common|${b}Stint${e}" -- "${packages[@]}" ':!**/CHANGELOG.md' || true
    git grep -n -I -E "$common" -- README.md CONTRIBUTING.md RELEASING.md || true
  } | grep -vE "$allowed" || true
)
if [ -n "$hits" ]; then
  echo "Names from the private working history, to rewrite in plain words:"
  echo "$hits"
  exit 1
fi
echo "No internal names."

# Light and dark mode go by those names, not by day and by night, wherever somebody reads or copies them: the READMEs,
# the agent skills, the presets and the docs' list of design systems. Real days are fine ("hours by day").
days=$(
  git grep -n -I -E "[Bb]y (day|night)([^[:alnum:]]|$)" -- README.md 'packages/*/README.md' 'packages/*/skills/*' \
    'tool/package_skills/looks/*' 'packages/*/example/lib/presets/*' 'site/study/*/lib/design/presets/*' \
    site/looks.json 'site/look_pages/*' 'site/examples/lib/components/*/content.md' |
    grep -vE '([Hh]ours|[Ee]ntries|[Dd]ay) by day' || true
)
if [ -n "$days" ]; then
  echo "Day and night, to be called light and dark mode:"
  echo "$days"
  exit 1
fi
echo "Light and dark by their names."

# A README and a design system's page on the documentation site speak to somebody who has never read this repository. Our
# own words are replaced there: a glyph is an icon, a foot the bottom or the footer, a part a component, and a look a
# design system. Code is left out.
own=$(
  perl -ne '
    $code = 0 if $. == 1;
    if (/^\s*`{3}/) { $code = !$code }
    elsif (!$code) {
      my $text = $_;
      $text =~ s/`[^`]*`//g;
      $text =~ s/\]\([^)]*\)/]/g;
      print "$ARGV:$.: $_" if $text =~ /\b(glyphs?|foot|parts|(?:each|every|one|this|its|whole) part(?! of)|(?:the|this|its|each|every) looks?)\b/i;
    }
    close ARGV if eof;
  ' README.md packages/*/README.md site/look_pages/*.md site/look_pages/*/*.md
)
if [ -n "$own" ]; then
  echo "Our own words, to be replaced by an icon, the bottom, a component or a design system:"
  echo "$own"
  exit 1
fi
echo "READMEs and pages in plain words."
