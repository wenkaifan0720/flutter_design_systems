# Releasing

Every package here is released from this repository's `main`, one package and one version at a time, by the
maintainer.

## Versions

Versions follow [semantic versioning](https://semver.org), as pub reads it:

- **Patch** (`3.0.1`): fixes only. No new API, no change an app has to make.
- **Minor** (`3.1.0`): new API, and deprecations. A name that changes gets its new form beside the old one; the old
  one is marked `@Deprecated` with the replacement in its message, and the package's `lib/fix_data.yaml` carries the
  rename so `dart fix --apply` migrates an app. Nothing is removed.
- **Major** (`4.0.0`): removals and other breaking changes, batched. A major is planned: its CHANGELOG entry says what
  goes and how to move ("Moving from 3.x"), and what it removes has been deprecated in an earlier minor wherever that
  is possible.

A large change goes out first as a pre-release (`3.1.0-dev.1`, `-dev.2`, …). pub prefers a stable version, so an app on
`^3.0.0` keeps the latest 3.0.x until it asks for the pre-release (`^3.1.0-dev.1`); the stable version follows once
the pre-release has been tried.

Raising the least Flutter or Dart version a package needs is said in its CHANGELOG and goes out in a minor version.
Packages are tested on their least Flutter version and on the latest stable.

## A release

1. On a branch, set the version in the package's `pubspec.yaml` and write its CHANGELOG entry: one line per change,
   under Added, Deprecated, Fixed or Removed.
2. Open a pull request. CI checks the package and every package that depends on it: analysis with infos as errors,
   formatting, the tests, `dart fix --compare-to-golden` where the package has `test_fixes`, the API docs, and
   `dart pub publish --dry-run`.
3. Merge it once CI passes. CI runs again on the push to `main`.
4. Once that run passes, the maintainer publishes from that commit and tags it `<package>-v<version>`
   (`ui_core-v3.1.0`). For ui_core and ui_core_test, `tool/release.sh` does it: it checks each version and CHANGELOG,
   dry-runs each package, waits for that CI run, then publishes ui_core before ui_core_test and pushes the tags.
   `tool/release.sh --no-push` runs the checks and dry runs alone. Another package is published with
   `dart pub publish` and tagged by hand.

One release runs at a time. A package that depends on another moves its constraint only when the version it needs is
on pub.dev.

## Deprecations still open

Each package's CHANGELOG lists what it deprecates, in the version that deprecates it, with the replacement. The next
major of that package removes them.
