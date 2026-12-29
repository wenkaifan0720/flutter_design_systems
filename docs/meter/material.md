# Meter in Material (Flutter)

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/material.md) for one reading shown large.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Check room capacity

Material has no meter.

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
