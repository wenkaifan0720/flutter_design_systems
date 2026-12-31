# The packages' agent skills

Each design system carries a skill for coding agents in `packages/<package>/skills/<package>-screens/` (its name in small
letters and hyphens, as the format asks). An app gets it with `dart run skills@ get --skill frosted-ui-screens`, in the
version it has installed.

A skill has three sources:

- **The documentation and the package.** `site/examples/lib/components` says which part a look has, what it is for, what
  to use instead and how code uses it. The constructors come from the package itself, and what a parameter means from its
  comments, as on the documentation's pages (`lib/src/comments.dart` reads them for both). From these the script writes
  the list of parts, a file for each part and the table of which part to use.
- **The look's own page**, `looks/<look>.md`: setting up, a page to start from, the rules that make a screen that look
  and not another, and the choices only it has.
- **Its page on drawing**, `drawing/<look>.md`: how an app paints a widget of its own so that it looks as if it came with
  the package. These two pages are all that is written by hand for a look.

What every look shares stands in `template/`: the order of work, the common choices (`{switch}` becomes the look's own
switch), what never to do, the list of checks, when to paint at all and what every painting keeps to, and the test an app
copies to draw its screens.

```sh
dart tool/package_skills/bin/generate.dart frosted   # write one look's skill
dart tool/package_skills/bin/generate.dart           # every look with a page
flutter test tool/package_skills                     # what CI runs, a file for each look side by side
flutter test tool/package_skills/test/looks/frosted_test.dart   # one look
```

The test fails when a skill is older than its sources, when its code doesn't compile, and when its text names a class,
constructor, parameter, text style or colour the package doesn't have. In the commit of a release the site is still on
the packages before it; there only the code and the names are checked, and the rest with the commit that brings the
site. No test can tell that a chart's line has become thinner: whoever changes how a look paints its charts reads the
look's page on drawing again.

## A skill for another look

Copy `looks/frosted.md` to `looks/<look>.md` and `drawing/frosted.md` to `drawing/<look>.md`, named as in
`site/looks.json`, and write their sections anew. The skill's test is three lines, `test/looks/<look>_test.dart`.

### `looks/<look>.md`

| Section | What it holds |
| --- | --- |
| head | `topic`, `description` (when an agent should take it up), `lists` (classes whose names are listed whole, each with the way code gets to one: `theme.colors.ink` lists an object's, `FrostedSpacing.s16` the class's own). `names` where the published package calls a look something else than the site does. `app`, `theme`, `prefix` and `fontLoader` only where they can't be told from `site/looks.json`. `width`, a sentence, where the content of a wide window stands elsewhere than in the middle, or is wider than 1200. `systemTypeface: true` where the look writes in the device's own typeface: the screens' test then loads Flutter's Roboto for it. `texts` where the package has texts of its own: the `class` of them, the one that an app has `extended` where that is another, the text to `change` and the words it is changed `to`; `texts: false` leaves the example out. `exportsWidgets: false` where the package doesn't bring Flutter's widgets with it: the skill's code then imports them. |
| Intro | Two sentences: what the look is made of. |
| Set up, A page | Code that compiles together. |
| Choices | Rows of the table only this look has. A row with the same need as one in `template/choices.md` replaces it. |
| Rules | At most ten, each with a way to check it. |
| Never, Check | Lines added to the shared ones. |
| Theme | How code reaches the theme. |
| App in the test | Further arguments for the app in the screens' test, if it needs any. |
| More parts | Parts worth knowing that the documentation has no page for, by group. |

### `drawing/<look>.md`

Take every value from the code that paints the look's own charts, not from memory, and look at the two side by side.

| Section | What it holds |
| --- | --- |
| What it stands on | The surface under a drawing, by a part an app can import, or the bare page. |
| Colours | Role by role: the main shape, a second kind, the empty part, the chosen one, now, good, late, bad, the grid, words. Each as the expression an app writes. |
| Line, ends, corners, fill | Two or three functions that draw as the look does, for any shape, then its numbers. |
| Words | The text styles for a large figure, a label and a scale. |
| Foreign here | What the look's own drawings never do. |
| One, whole | `DayStrip`, the same widget in every look, painted with the functions above. |

The blocks of code on this page are one file, told in pieces. Where the package has a library for parts of your own
(`frosted_parts.dart`), build on it.

### Names in the text

Write a parameter by itself (`maxWidth:`) in the same paragraph as the part that takes it, so the test
can look it up.
