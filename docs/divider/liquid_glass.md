# Divider in Liquid Glass

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/liquid_glass.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/liquid_glass.md) for a part that stands by itself.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read a receipt

Not in Liquid Glass: Liquid Glass draws the lines between rows itself, inset as iOS insets them; it has no divider to place by hand.

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It isn’t read. Where it parts two groups, give each group a heading.
- **Direction and type.** A line across is the same in both reading directions.
