# Wheel picker in Terminal

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/terminal.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/terminal.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/terminal.md) for a time of day.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Choose a day with a wheel

Not in Terminal: a wheel spins values past a lens, which a grid of fixed cells cannot draw: a value is typed (a time steps with the arrows) or chosen from a list

## Shared behaviour

- **Keyboard and focus.** Focus the wheel or dial and use the arrows to move between adjacent values.
- **Screen readers.** Inspect the control’s day label and value. The text beneath it gives the selected day.
- **Direction and type.** In RTL the labels follow reading direction. Compare the current item with its neighbours at the larger text size.
