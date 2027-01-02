# Time range picker in Material (Flutter)

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/material.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/material.md) to put events beside each other.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Set opening hours

Material has no time range picker.

## Shared behaviour

- **Keyboard and focus.** Tab goes through the start and then the end. Up and Down step a time or go through its list.
- **Screen readers.** Both times are read, with the length and whether the end is on the next day.
- **The same time twice** is no range. The picker doesn’t offer it or says what is wrong, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
