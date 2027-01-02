# Month picker

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker.md) for a single day.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker.md) for a first and a last month, or for days that are no whole month.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control.md) to switch a list between day, week and month.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/cupertino.md).

## Choose a month

Type the month, or choose it in the calendar. On a phone it is chosen on wheels.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntDatePicker(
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
  const AntApp(
    home: Center(child: ChooseMonth()),
  ),
);
```

## Choose a week

Type the month, or choose it in the calendar. On a phone it is chosen on wheels.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntDatePicker(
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
  const AntApp(
    home: Center(child: ChooseWeek()),
  ),
);
```

## Parameters

- `unit`: What is chosen: a day, or a whole week, month, quarter or year.
- `value`: The date, or any day of the chosen `unit`; null while it isn't complete.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `showWeekNumbers`: Whether the number of each week is beside it, and the field shows a chosen week by its number.
- `onChanged`: Called with the date when it is complete, and with null when a part of it is deleted; null disables it.

API: [AntDatePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The months are one Tab stop. The arrow keys go from month to month, Page Up and Page Down by a year, and Enter chooses.
- **Screen readers.** A month is read with its year, and a week by its number and its days, each with whether it is chosen.
- **The value.** Your app gets the first day of the month or the week.
- **Direction and type.** A week begins on the first day of the reader’s language, unless you set another. In right-to-left text the months run from the right.
