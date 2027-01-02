# Month picker in Material 3 Expressive

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/material_expressive.md) for a single day.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material_expressive.md) for a first and a last month, or for days that are no whole month.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material_expressive.md) to switch a list between day, week and month.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Choose a month

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ChooseMonth extends StatefulWidget {
  const ChooseMonth({super.key});
  @override
  State<ChooseMonth> createState() => _ChooseMonthState();
}

class _ChooseMonthState extends State<ChooseMonth> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);

  var month = DateTime(2026, 10);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveDockedDatePicker(
            label: 'Invoice month',
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2022),
            lastDate: today,
            currentDate: today,
            value: month,
            onChanged: (next) => setState(() => month = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Your app gets ${RawWidgetsLocalizations.of(context).formatMediumDate(month)}',
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ChooseMonth()),
  ),
);
```

## Choose a week

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ChooseWeek extends StatefulWidget {
  const ChooseWeek({super.key});
  @override
  State<ChooseWeek> createState() => _ChooseWeekState();
}

class _ChooseWeekState extends State<ChooseWeek> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);

  var week = DateTime(2026, 11, 9);

  String days(BuildContext context) {
    final dates = RawWidgetsLocalizations.of(context);
    final last = DateTime(week.year, week.month, week.day + 6);
    return '${dates.formatMediumDate(week)} – ${dates.formatMediumDate(last)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveDockedDatePicker(
            label: 'Timesheet week',
            unit: RawCalendarUnit.week,
            firstDayOfWeek: DateTime.monday,
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            value: week,
            onChanged: (next) => setState(() => week = next),
          ),
          const SizedBox(height: 12),
          Text(days(context)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ChooseWeek()),
  ),
);
```

## Parameters

- `unit`: What people choose: a day, or a whole week, month, quarter or year, which `value` has as its first day.
- `value`: The chosen day, or null.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `showWeekNumbers`: Whether the number of each week is beside it, and that of a chosen week in the field; when null, only where people choose weeks.
- `onChanged`: Called with the day the user chose; null disables it.

API: [ExpressiveDockedDatePicker](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveDockedDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The months are one Tab stop. The arrow keys go from month to month, Page Up and Page Down by a year, and Enter chooses.
- **Screen readers.** A month is read with its year, and a week by its number and its days, each with whether it is chosen.
- **The value.** Your app gets the first day of the month or the week.
- **Direction and type.** A week begins on the first day of the reader’s language, unless you set another. In right-to-left text the months run from the right.
