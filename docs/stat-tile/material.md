# Stat tile in Material (Flutter)

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material.md) for a small number beside a name.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Read the week's figures

Material has no stat tile.

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
