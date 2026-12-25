# Stat tile in Cupertino (Flutter)

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cupertino.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/cupertino.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cupertino.md) for a small number beside a name.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Read the week's figures

Cupertino has no stat tile.

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
