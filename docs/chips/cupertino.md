# Chips in Cupertino (Flutter)

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/cupertino.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/cupertino.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cupertino.md) for labels chosen from a long list.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Filter saved items

Cupertino has no chips.

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
