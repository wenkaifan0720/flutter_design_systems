# Side sheet in Cupertino (Flutter)

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cupertino.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cupertino.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cupertino.md) for a question that has to be answered.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Inspect a file

Cupertino has no side sheet.

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
