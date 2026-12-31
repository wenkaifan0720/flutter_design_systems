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

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. Left and Right go to the next column. In most design systems a letter or a digit goes to the next row that begins with it.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
