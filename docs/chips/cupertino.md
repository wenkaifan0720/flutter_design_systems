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

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its words and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
