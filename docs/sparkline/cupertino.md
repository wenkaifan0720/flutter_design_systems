# Sparkline in Cupertino (Flutter)

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/cupertino.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cupertino.md) for the figure itself.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Read a five-day trend

Cupertino has no sparkline.

## Shared behaviour

- **Keyboard and focus.** In most design systems it takes no focus.
- **Screen readers.** Give it a description that says what the line shows, and put the figures that matter in words beside it.
- **Direction and type.** The words beside it follow the reading direction and the text size.
