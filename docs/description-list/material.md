# Description list in Material (Flutter)

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/material.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/material.md) for the one figure that matters most.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Inspect a booking

Material has no description list.

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label stands at the reading start. Where there is little room, the value can move under it.
