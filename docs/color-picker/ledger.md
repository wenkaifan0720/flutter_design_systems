# Color picker in Ledger

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/ledger.md) for a few set colours.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Choose a colour

Not in Ledger: Colour is ink in a ledger: one green, one vermilion and three inks, and a category is told by its glyph and its name.

## Shared behaviour

- **Keyboard and focus.** Each control is a Tab stop. The arrow keys move it by a step, with Shift by ten.
- **Screen readers.** Each control is read with its name and its value.
- **Direction and type.** The hexadecimal code is written from left to right in every language.
