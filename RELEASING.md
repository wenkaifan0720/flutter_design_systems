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
   formatting, the tests, `dart fix --compare-to-golden` where the package has `test_fixes`, the API docs, and the
   stage (`tool/stage.sh`): the archive pub would upload, which must resolve from pub.dev on its own, its example
   beside it, and analyze clean.
3. Run CI by hand with `packages=all` on the branch, and merge it once both have passed. A release needs this run: some
   packages have tests tagged `sweep`, which go through every combination, such as each part on six platforms, and a
   pull request, a push and `packages=packages` leave those out. Their jobs are then named `comic_ui (1/2), short`.
   After a mend in one package, a run with its name (`packages=comic_ui`) has all of its tests again.
4. On the latest stable Flutter, [pana](https://pub.dev/packages/pana), the tool behind pub.dev's points, gives every
   package that goes out its full points: `pana --exit-code-threshold 0 <dir>/<package>` on its stage.
5. The maintainer runs `tool/release.sh` on `main`. It refuses a package unless all of its tests, those tagged `sweep`
   too, have passed on GitHub with the code it has now, in whichever run that was, also one on the branch before. It
   releases every package whose version pub.dev does not have yet: ui_core first, then ui_core_test, then the rest. For
   each it checks the version and CHANGELOG, waits until pub.dev serves what the package needs from the same run, stages
   it, publishes the stage and tags the commit `<package>-v<version>` (`ui_core-v3.1.0`). `tool/release.sh <package>...`
   releases only those; `tool/release.sh --no-push` stages every package that would go, each beside the stages of the
   ones before it, and publishes nothing. To stage many packages the day before, run
   `tool/stage.sh --coming --jobs 4 --out <dir> <package>...` on the commit, and release with
   `tool/release.sh --staged <dir>`: it publishes those stages, unless one is of other code, of another Flutter, more
   than a day old or changed since.
   The tags carry the committer's address: a release stops before it publishes anything unless that address is a
   GitHub noreply one (`git config user.email <id>+<login>@users.noreply.github.com`).
   CI makes the API docs of all packages in one job and their stages in another. When a fault found there is mended, a run
   by hand with `packages=published` has these two jobs again for every package, without their tests.

One release runs at a time: with `RELEASE_LOCK=<file>`, `tool/release.sh` holds that lock while it runs. A package
may move its constraint to a version of another package of this repository that the same release publishes before it
(the looks to a new ui_core minor); the stage checks it against that package's stage until pub.dev has it.

## Deprecations still open

Each package's CHANGELOG lists what it deprecates, in the version that deprecates it, with the replacement. The next
major of that package removes them.
