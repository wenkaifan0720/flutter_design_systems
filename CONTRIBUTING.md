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
(cd packages/ui_core && flutter test --exclude-tags goldens)
(cd packages/ui_core/test_fixes && dart fix --compare-to-golden)
```

The last line runs where a package keeps `dart fix` tests (a `test_fixes` folder beside its `lib/fix_data.yaml`).
CI runs the same checks on every pull request and every push to `main`, for each package changed, and for every
package when `ui_core`, `ui_core_test` or the layout review changes. A pull request that changes a package outside
the workspace fails: add it to the members in the root `pubspec.yaml`. CI also runs:

- `dart format --output=none --set-exit-if-changed packages tool`;
- `bash tool/internal_words.sh`, which keeps project-internal names out of the core packages and the root docs;
- `ui_core_test` resolved outside the workspace at the lowest versions its ranges allow (`flutter pub downgrade`),
  then analyzed;
- `tool/raw_canary` on Flutter's beta and master, every week and whenever `ui_core` changes. After adding a Raw
  type to `ui_core`, run `bash tool/raw_canary/generate.sh` and commit its list.

Tests tagged `goldens` compare rendered pixels, which differ between platforms, so they run on macOS
(`flutter test --tags goldens` in a package); CI runs them there when started by hand. A package whose golden images
are not in the repository skips those comparisons.

## The tools

`tool/` holds the repository's own tools, which are not published: `ui_core_review`, the layout and packaging review
the design systems' tests run; `raw_canary`, ui_core's Raw types beside Flutter's; [`package_skills`](tool/package_skills),
which writes and tests the agent skill in each design system; and `skill_evals`, the sample app the
[ui_core skill](skills/ui_core_design_system) is taken from, with the evaluation tasks and the scorer for trying
the skill.

## Licence

By contributing, you agree that your contribution is licensed under the BSD 3-Clause licence in [LICENSE](LICENSE).
