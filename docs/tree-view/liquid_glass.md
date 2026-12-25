# Tree view in Liquid Glass

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [Breadcrumbs](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/liquid_glass.md) for the way back from one page.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/liquid_glass.md) for a single level.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/liquid_glass.md) for the main places of an app.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Browse folders

Not in Liquid Glass: Liquid Glass has no tree; a disclosure row opens one level (see Disclosure).

## Shared behaviour

- **Keyboard and focus.** Tab into the tree. Use the horizontal arrows to open or close a branch and Up or Down to move between visible rows.
- **Screen readers.** Read the folder names and their expanded states. After closing Files, its children leave the reading order.
- **Direction and type.** In RTL the arrow toward a child changes direction. Try the tree at the larger text setting and compare the indentation at each level.
