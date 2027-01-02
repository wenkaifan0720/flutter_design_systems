# Month picker in Streamline

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/streamline.md) for a single day.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/streamline.md) for a first and a last month, or for days that are no whole month.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/streamline.md) to switch a list between day, week and month.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose a month

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineDatePicker(
            label: 'Invoice month',
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2022),
            lastDate: today,
            currentDate: today,
            value: month,
            onChanged: (next) => setState(() => month = next ?? month),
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
  const StreamlineApp(
    home: Center(child: ChooseMonth()),
  ),
);
```

## Choose a week

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineDatePicker(
            label: 'Timesheet week',
            unit: RawCalendarUnit.week,
            firstWeekday: DateTime.monday,
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            value: week,
            onChanged: (next) => setState(() => week = next ?? week),
          ),
          const SizedBox(height: 12),
          Text(days(context)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ChooseWeek()),
  ),
);
```

## Parameters

- `unit`: What is chosen: a day, or a whole week, month, quarter or year.
- `value`: The chosen day.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `onChanged`: Called with the chosen day, or with null when it is cleared; null disables the field.

API: [StreamlineDatePicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The months are one Tab stop. The arrow keys go from month to month, Page Up and Page Down by a year, and Enter chooses.
- **Screen readers.** A month is read with its year, and a week by its number and its days, each with whether it is chosen.
- **The value.** Your app gets the first day of the month or the week.
- **Direction and type.** A week begins on the first day of the reader’s language, unless you set another. In right-to-left text the months run from the right.
