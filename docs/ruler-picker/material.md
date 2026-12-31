# Ruler picker in Material (Flutter)

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/material.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material.md) for a number people know and type.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Set your weight

Material has no ruler picker; Slider is its nearest part.

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. The arrow keys go one step, Page Up and Page Down to the next long mark, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "68 kg".
- **Direction and type.** In right-to-left text the values run from the right. The labels and the value grow with larger text.
