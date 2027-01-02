# Time range picker in Liquid Glass

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/liquid_glass.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/liquid_glass.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/liquid_glass.md) to put events beside each other.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Set opening hours

Not in Liquid Glass: only Minimal has it so far; two time pickers take the start and the end.

## Shared behaviour

- **Keyboard and focus.** Tab goes through the start and then the end. Up and Down step a time or go through its list.
- **Screen readers.** Both times are read, with the length and whether the end is on the next day.
- **The same time twice** is no range. The picker doesn’t offer it or says what is wrong, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
