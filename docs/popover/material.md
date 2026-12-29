# Popover in Material (Flutter)

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/material.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material.md) when the app needs an answer before anything else.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Read sharing details

Material has no popover.

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
