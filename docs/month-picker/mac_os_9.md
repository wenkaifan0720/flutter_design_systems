# Month picker in Mac OS 9

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/mac_os_9.md) for a single day.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/mac_os_9.md) for a first and a last month, or for days that are no whole month.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/mac_os_9.md) to switch a list between day, week and month.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a month

`unit` is a week, a month, a quarter or a year, here and in `MacOs9DateRangePicker`.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9DatePicker(
            labelText: 'Invoice month',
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
  const MacOs9App(
    home: Center(child: ChooseMonth()),
  ),
);
```

## Choose a week

`unit` is a week, a month, a quarter or a year, here and in `MacOs9DateRangePicker`.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9DatePicker(
            labelText: 'Timesheet week',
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
  const MacOs9App(
    home: Center(child: ChooseWeek()),
  ),
);
```

## Parameters

- `value`: The date, with its time where `showTime` is true; null for none.
- `onChanged`: Called with the new date, with another `unit` its first day, or with null when a part of it is cleared; null disables the field.
- `unit`: As `MacOs9Calendar.unit`.
- `firstDate`: The first date that can be chosen.
- `lastDate`: The last date that can be chosen.
- `showTime`: Whether the time is chosen too.
- `currentDate`: The day that is marked as today; null for the device's date.
- `firstWeekday`: As `MacOs9Calendar.firstWeekday`.
- `showWeekNumbers`: As `MacOs9Calendar.showWeekNumbers`.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null for every day.
- `labelText`: The label before it.
- `helperText`: What helps to fill it in, in small letters under the field.
- `errorText`: What is wrong with the date, in red under the field.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9DatePicker](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9DatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The months are one Tab stop. The arrow keys go from month to month, Page Up and Page Down by a year, and Enter chooses.
- **Screen readers.** A month is read with its year, and a week by its number and its days, each with whether it is chosen.
- **The value.** Your app gets the first day of the month or the week.
- **Direction and type.** A week begins on the first day of the reader’s language, unless you set another. In right-to-left text the months run from the right.
