# Gauge in Material (Flutter)

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/material.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/material.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/material.md) for a task that is running.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Check storage use

Material has no gauge.

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
