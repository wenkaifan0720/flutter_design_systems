# Month picker in Fluent

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/fluent2.md) for a single day.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/fluent2.md) for a first and a last month, or for days that are no whole month.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/fluent2.md) to switch a list between day, week and month.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose a month

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2DatePicker(
            semanticLabel: 'Invoice month',
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2022),
            lastDate: today,
            today: today,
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
  const Fluent2App(
    home: Center(child: ChooseMonth()),
  ),
);
```

## Choose a week

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2DatePicker(
            semanticLabel: 'Timesheet week',
            unit: RawCalendarUnit.week,
            firstDayOfWeek: DateTime.monday,
            firstDate: DateTime(2025),
            lastDate: today,
            today: today,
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
  const Fluent2App(
    home: Center(child: ChooseWeek()),
  ),
);
```

## Parameters

- `unit`: What the user picks: a day, or a whole week, month, quarter or year.
- `value`: The picked day; null shows the hint.
- `firstDate`: The first day that can be picked; no limit when null.
- `lastDate`: The last day that can be picked; no limit when null.
- `firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; the one of the app's language when null.
- `showWeekNumbers`: Whether the number of each week stands beside it, as in `Fluent2Calendar.showWeekNumbers`.
- `onChanged`: Called with the picked day, or the first day of the picked week, month, quarter or year; null disables it.

API: [Fluent2DatePicker](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2DatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The months are one Tab stop. The arrow keys go from month to month, Page Up and Page Down by a year, and Enter chooses.
- **Screen readers.** A month is read with its year, and a week by its number and its days, each with whether it is chosen.
- **The value.** Your app gets the first day of the month or the week.
- **Direction and type.** A week begins on the first day of the reader’s language, unless you set another. In right-to-left text the months run from the right.
