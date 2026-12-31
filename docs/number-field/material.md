# Number field in Material (Flutter)

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/material.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/material.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/material.md) for digits that are not an amount, such as a phone number.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Choose a quantity

Material has no number field.

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.
