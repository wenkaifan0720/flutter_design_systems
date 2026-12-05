# Release policy

ui_core follows [semantic versioning](https://semver.org). ui_core_test is versioned on its own under the same rules.

| Release | May change |
|---|---|
| Patch (3.1.x) | Fixes to what a part does or draws, docs and tests. No new public API. |
| Minor (3.x.0) | New API, new parts and parameters, deprecations, and a raise of the oldest Flutter supported. |
| Major (x.0.0) | Removals and breaking changes, each with what to write instead in [Migrating](migrating.md). |

- **Deprecate first.** A name or parameter that goes is first marked `@Deprecated`, saying what to use and the
  version that deprecated it, with a `dart fix` where the change can be made mechanically (`lib/fix_data.yaml`). It
  keeps working until the next major release.
- **Batch removals.** Deprecated API is removed only in a planned major release, all together, never one name at a
  time.
- **Pre-release big changes.** A release that adds a lot or changes many signatures is published first as a `-dev`
  pre-release (`3.1.0-dev.1`), which `^` constraints do not pick up, so design systems can try it before it is
  stable.
- **Flutter support.** ui_core supports the Flutter stable release named in its `environment` constraint and later
  ones (Flutter 3.47 today); CI runs on that oldest one and on the latest stable. Raising it is a minor release, noted in the changelog.
- **Changelog.** Each release has one line per change, under Added, Changed, Deprecated, Removed or Fixed.
