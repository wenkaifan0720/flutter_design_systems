# Time range picker in Appliance

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/appliance.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/appliance.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/appliance.md) to put events beside each other.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Set opening hours

Not in Appliance: only Minimal has it so far; two time pickers take the start and the end.

## Shared behaviour

- **Keyboard and focus.** The hours and the minutes of both times are four Tab stops. Up and Down step them.
- **Screen readers.** The field is read with both times, the length and whether the end is on the next day.
- **The same time twice** is no range. The picker says so, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
