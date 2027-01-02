# The packages' agent skills

Each design system carries a skill for coding agents in `packages/<package>/skills/<package>-screens/` (its name in small
letters and hyphens, as the format asks). An app gets it with `dart run skills@ get --skill frosted-ui-screens`, in the
version it has installed.

A skill has these sources:

- **The documentation and the package.** `site/examples/lib/components` says which part a look has, what it is for, what
  to use instead and how code uses it. The constructors come from the package itself, and what a parameter means from its
  comments, as on the documentation's pages (`lib/src/comments.dart` reads them for both). From these the script writes
  the list of parts, a file for each part and the table of which part to use.
- **The look's own page**, `looks/<look>.md`: setting up, a page to start from, the rules that make a screen that look
  and not another, and the choices only it has.
- **Its page on drawing**, `drawing/<look>.md`: how an app paints a widget of its own so that it looks as if it came with
  the package.
- **Its page on components**, `component/<look>.md`, where there is one: how an app makes a control the package doesn't
  have.
- **Its page on forms**, `form/<look>.md`, where there is one: a page whose answers are sent together. These pages are
  all that is written by hand for a look.

What a component of one's own is made with, and one whole, comes from the look's page on the documentation site: the
section "Make a component of your own" in `site/look_pages/<look>.md`. Its first paragraph goes into `SKILL.md`, and the
whole with the classes it names into a file beside the parts. A look with a page in `component/` has that in its place.

What every look shares stands in `template/`: the order of work, the common choices (`{switch}` becomes the look's own
switch), what never to do, the list of checks, when to paint at all and what every painting keeps to, and the test an app
copies to draw its screens. `template/component.md` holds what is the same in every page on components: what to try
before making one, how it behaves, and how to see whether it belongs. `template/form.md` does so for forms.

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
| head | `topic`, `description` (when an agent should take it up), `lists` (classes whose names are listed whole, each with the way code gets to one: `theme.colors.ink` lists an object's, `FrostedSpacing.s16` the class's own). `names` where the published package calls a look something else than the site does. `app`, `theme`, `prefix` and `fontLoader` only where they can't be told from `site/looks.json`. `width`, a sentence, where the content of a wide window stands elsewhere than in the middle, or is wider than 1200. `hand`, where a mouse doesn't show a hand over everything that can be pressed. `systemTypeface: true` where the look writes in the device's own typeface: the screens' test then loads Flutter's Roboto for it. `texts` where the package has texts of its own: the `class` of them, the one that an app has `extended` where that is another, the text to `change` and the words it is changed `to`; `texts: false` leaves the example out. `exportsWidgets: false` where the package doesn't bring Flutter's widgets with it: the skill's code then imports them. |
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

### `component/<look>.md`

Take the sizes and the answers from the package's own parts. Then let a small model make three components from the skill
alone, draw them in all their states, and mend the page where it went wrong.

| Section | What it holds |
| --- | --- |
| What it is made of | The surface as public classes, with the package's own sizes on a phone and a computer, its words, icons and colours. |
| How a pane is put together | What leads, what is set, what is pressed, and the room between. |
| How it answers | Under a mouse, held, focused, chosen, off, working, and what the look never does. |
| How it moves | The package's own durations and springs, by the names an app can import. |
| Which kind | How each kind that apps have is made: opens, spreads, is held, is dragged. |
| Foreign here | What gives a component away as not the look's own. |
| One, whole | One component the package doesn't have, with all its states. |

What a page needs and the package keeps to itself is a gap in the package: report it instead of working round it.

### `form/<look>.md`

Two sections: `In <name>`, which says which part holds the fields, when the button can be pressed, where an error stands
and what shows that it is being sent; and `One, whole`, a form with a field that can be wrong. Draw it new, with an
error, being sent and failed.

### Names in the text

Write a parameter by itself (`maxWidth:`) in the same paragraph as the part that takes it, so the test
can look it up.
