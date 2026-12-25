# Button group in Material (Flutter)

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/material.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/material.md) for one main action and its variants.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Adjust zoom

Material has no button group.

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
