# Contributing

Issues are welcome. For a bug, give the smallest code that shows it, what you expected, the package's version, the
Flutter version (`flutter --version`) and the platform. For an idea, say what the app needs it for.

## Pull requests

Every package is written in this repository. A pull request is reviewed here, and merged once its checks pass; it goes
out in the package's next release (see [RELEASING.md](RELEASING.md)). Keep a pull request to one change, with a test
that fails without it. A change to a public API follows the release policy: a new name sits beside the old one, which
is deprecated with its replacement and fix data, and is removed only in a planned major.

## Running the checks

The repository is one pub workspace. From its root, for a package such as `ui_core`:

```sh
flutter pub get
dart analyze --fatal-infos packages/ui_core
dart format --output=none --set-exit-if-changed packages/ui_core
(cd packages/ui_core && flutter test)
(cd packages/ui_core/test_fixes && dart fix --compare-to-golden)
```

The last line runs where a package keeps `dart fix` tests (a `test_fixes` folder beside its `lib/fix_data.yaml`).
CI runs the same checks on every pull request, for each package changed, and for every package when `ui_core`,
`ui_core_test` or the layout review changes. A push to `main` has only the checks that stand under "CI also runs" below,
as its packages have been tested before. A pull request that changes a package outside the workspace fails: add it to
the members in the root `pubspec.yaml`.

A maintainer can start CI by hand on any branch:

```sh
gh workflow run ci.yaml --ref my-branch -f packages=untested
```

`untested` runs what has not passed yet with the code it has now, and what was red the last time. The summary of the run
names what it leaves out. Names such as `gloss_ui,clay_ui` run those packages alone. `all` runs everything: once for a
version of `ui_core`, on the commit that closes it. What is red there is mended and runs again by its name; the release
takes the other packages as tested as long as their own folders stay the same. `newest` runs every design system's shared
checks on Flutter's latest stable, and those of three on its beta: it tells what a new Flutter breaks, and counts for
nothing else. Nothing runs by the clock. `tool/ci_pick.py` says at its head how each of them picks.

No test tells these with a new Flutter, so look at them by hand:

- Whether a screen reader in an app on a Mac, Windows or Linux reads a live region by itself. ui_core announces them there
  (`packages/ui_core/lib/src/internal/desktop_semantics.dart`), and would then say everything twice.

CI also runs:

- `dart format --output=none --set-exit-if-changed packages tool`;
- `bash tool/internal_words.sh`, which keeps project-internal names out of the core packages and the root docs, and
  has light and dark mode called that wherever somebody reads of them, and other words of our own replaced in the
  READMEs and on the design systems' pages;
- `dart tool/doc_examples.dart`, which compiles every example in the packages' doc comments, READMEs and guides, and
  looks up the members their sentences name (`dart tool/doc_examples.dart packages/ui_core` for one package);
- `dart tool/comments.dart`, which counts what the doc comments have too much of, such as contrast numbers, words that
  only this repository uses and comments of more than eight lines, and holds the packages in `tool/comments_done.txt` to
  none (`--list packages/gloss_ui` lists them);
- `dart tool/readmes.dart`, which keeps every README in one short form of at most 450 words, and its opening and its
  table of components the same as on the documentation site (`--write` writes those two);
- `dart tool/public_api.dart`, which compares each package's public API with its last version on pub.dev and names each
  place that can break an app, such as a name that is gone or a parameter that has to be given now
  (`dart tool/public_api.dart gloss_ui` for one package). An intended break needs a new major version in the package's
  `pubspec.yaml`;
- `bash tool/readme_counts.sh`, which holds the README's numbers against `packages/`: the looks and ui_core's version;
- `python3 tool/shaders.py`, which finds each function in a shader that returns before its end and each loop it leaves
  early: Direct3D's compiler on Windows takes seconds over those, or ends the app;
- `ui_core_test` resolved outside the workspace at the lowest versions its ranges allow (`flutter pub downgrade`),
  then analyzed;
- `tool/raw_canary` on Flutter's beta and master, whenever `ui_core` runs. After adding a Raw
  type to `ui_core`, run `bash tool/raw_canary/generate.sh` and commit its list.

## The tools

`tool/` holds the repository's own tools, which are not published: `ui_core_review`, the layout and packaging review
the design systems' tests run; `raw_canary`, ui_core's Raw types beside Flutter's; [`package_skills`](tool/package_skills),
which writes and tests the agent skill in each design system; and `skill_evals`, the sample app the
[ui_core skill](skills/ui_core_design_system) is taken from, with the evaluation tasks and the scorer for trying
the skill.

## Licence

By contributing, you agree that your contribution is licensed under the BSD 3-Clause licence in [LICENSE](LICENSE).
