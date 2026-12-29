# Grouped list in Material (Flutter)

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/material.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/material.md) for a name above anything else.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Choose a delivery channel

Material has no grouped list.

## Shared behaviour

- **Keyboard and focus.** Each row that can be pressed is a Tab stop.
- **Screen readers.** The rows are read in order. Give the group a heading that says what they have in common.
- **Direction and type.** The rows follow the reading direction and grow with larger text.
