# Wheel picker in Retro Desktop

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/retro_desktop.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/retro_desktop.md) for a time of day.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a day with a wheel

Not in Retro Desktop: A wheel picker is a phone's; the period chose from a pop-up button.

## Shared behaviour

- **Keyboard and focus.** Focus the wheel or dial and use the arrows to move between adjacent values.
- **Screen readers.** Inspect the control’s day label and value. The text beneath it gives the selected day.
- **Direction and type.** In RTL the labels follow reading direction. Compare the current item with its neighbours at the larger text size.
