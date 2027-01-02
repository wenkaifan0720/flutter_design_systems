# Date range picker in Cupertino (Flutter)

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/cupertino.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/cupertino.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/cupertino.md) for a lowest and a highest number.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Book a date range

Cupertino has no date range picker.

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
