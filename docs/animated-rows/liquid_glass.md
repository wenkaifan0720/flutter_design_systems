# Animated rows in Liquid Glass

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/liquid_glass.md) when people put the rows in order themselves.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/liquid_glass.md) for rows that keep coming at the end, such as a chat.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for a list that stays as it is.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Pack a bag

Not in Liquid Glass: Liquid Glass has no animated rows.

## Shared behaviour

- **Keyboard and focus.** When the row with the focus goes, the focus moves to the row after it, or before it at the end.
- **Screen readers.** The rows are read in their new order at once. A row on its way out is no longer read.
- **Motion.** With Reduce Motion the rows are in their new places at once.
- **Direction and type.** A row takes the height its text needs, at 200% as well. Every row is built, so keep it to some hundred; use a lazy list for thousands.
