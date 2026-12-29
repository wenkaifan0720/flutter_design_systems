# Side sheet in Material (Flutter)

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material.md) for a question that has to be answered.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Inspect a file

Material has no side sheet.

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
