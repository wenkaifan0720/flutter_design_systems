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
CI runs the same checks on every pull request, for each package changed. When `ui_core` or `ui_core_test` changes, it runs
the tests of both and of three design systems that stand for all, and analyzes every package. A push to `main` runs
nothing, as its packages have been tested before. A pull request that changes a package outside the workspace fails: add
it to the members in the root `pubspec.yaml`.

A maintainer can start CI by hand on any branch:

```sh
gh workflow run ci.yaml --ref my-branch -f packages=gloss_ui
```

Names such as `gloss_ui,clay_ui` run what those packages need to go out, and nothing of another. `untested` runs the jobs
that `ui_core` still needs, as they were red or its code has changed since; when all of them have passed, those of each
design system whose version is not out yet. Nothing runs by the clock. `tool/ci_pick.py` says at its head how it picks.

What else there is runs when its own subject has changed, or by hand by its name:

- `webkit`: how Liquid Glass has its shaders made in Safari and Chrome, on a Mac;
- `raw_names`: `tool/raw_canary` on Flutter's beta and master;
- `lowest`: `ui_core_test` resolved outside the workspace at the lowest versions its ranges allow, then analyzed;
- `newest`: `ui_core` and three design systems on Flutter's latest stable and beta;
- `site`: the whole documentation, before it goes live.

No test tells these with a new Flutter, so look at them by hand:

- Whether a screen reader in an app on a Mac, Windows or Linux reads a live region by itself. ui_core announces them there
  (`packages/ui_core/lib/src/internal/desktop_semantics.dart`), and would then say everything twice.

CI also runs these in one job, for the packages that go out, or for all with `ui_core`:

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
- `python3 tool/character_loops.py`, which finds each loop straight over the characters of a text: `flutter build web` stops at
  them in some apps, and not at `.characters.toList()`;
- `bash tool/raw_canary/generate.sh`, which writes the list of `ui_core`'s Raw types: run it after adding one, and commit
  the list.

## The tools

`tool/` holds the repository's own tools, which are not published: `ui_core_review`, the layout and packaging review
the design systems' tests run; `raw_canary`, ui_core's Raw types beside Flutter's; [`package_skills`](tool/package_skills),
which writes and tests the agent skill in each design system; and `skill_evals`, the sample app the
[ui_core skill](skills/ui_core_design_system) is taken from, with the evaluation tasks and the scorer for trying
the skill.

## Licence

By contributing, you agree that your contribution is licensed under the BSD 3-Clause licence in [LICENSE](LICENSE).
