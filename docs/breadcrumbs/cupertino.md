# Breadcrumbs in Cupertino (Flutter)

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cupertino.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cupertino.md) for the steps of a task.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Go up to a parent folder

Cupertino has no breadcrumbs.

## Shared behaviour

- **Keyboard and focus.** Tab to an ancestor and activate it. Once at Files, use Open Drafts to return.
- **Screen readers.** Read the path in order, then inspect which crumbs are links and which identify the current location.
- **Direction and type.** Compare the order and separators in RTL. At 200% text, try both the full trail and its shorter parent view.
