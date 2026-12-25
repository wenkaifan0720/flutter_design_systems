# The packages' agent skills

Each design system carries a skill for coding agents in `packages/<package>/skills/<package>-screens/` (its name in small
letters and hyphens, as the format asks). An app gets it with `dart run skills@ get --skill frosted-ui-screens`, in the
version it has installed.

A skill has two sources:

- **The documentation.** `site/examples/lib/components` says which part a look has, what it is for, what to use instead,
  what its parameters mean and how code uses it. The constructors come from the package itself. From these the script
  writes the list of parts, a file for each part and the table of which part to use.
- **The look's own page**, `looks/<look>.md`: setting up, a page to start from, the rules that make a screen that look
  and not another, and the choices only it has. This is all that is written by hand for a look.

What every look shares stands in `template/`: the order of work, the common choices (`{switch}` becomes the look's own
switch), what never to do, the list of checks, and the test an app copies to draw its screens.

```sh
dart tool/package_skills/bin/generate.dart frosted   # write one look's skill
dart tool/package_skills/bin/generate.dart           # every look with a page
flutter test tool/package_skills                     # what CI runs
```

The test fails when a skill is older than its sources, when its code doesn't compile, and when its text names a class,
constructor, parameter, text style or colour the package doesn't have.

## A skill for another look

Copy `looks/frosted.md` to `looks/<look>.md`, named as in `site/looks.json`, and write its sections anew:

| Section | What it holds |
| --- | --- |
| head | `topic`, `description` (when an agent should take it up), `lists` (classes whose names are listed whole). `app`, `theme`, `prefix` and `fontLoader` only where they can't be told from `site/looks.json`. |
| Intro | Two sentences: what the look is made of. |
| Set up, A page | Code that compiles together. |
| Choices | Rows of the table only this look has. A row with the same need as one in `template/choices.md` replaces it. |
| Rules | At most ten, each with a way to check it. |
| Never, Check | Lines added to the shared ones. |
| Theme | How code reaches the theme. |
| App in the test | Further arguments for the app in the screens' test, if it needs any. |
| More parts | Parts worth knowing that the documentation has no page for, by group. |

In the text, write a parameter by itself (`maxWidth:`) in the same paragraph as the part that takes it, so the test
can look it up.
