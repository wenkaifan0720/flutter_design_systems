# Date range picker

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider.md) for a lowest and a highest number.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/cupertino.md).

## Book a date range

Both days can be typed, or chosen in the calendar, which opens at the bottom of the window on a phone.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  AntDateRange? stay;

  String bookingSummary(BuildContext context) {
    final range = stay;
    if (range == null) return 'Choose an arrival date';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Stay: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AntDateRangePicker(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 12),
          Text(bookingSummary(context)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

Both days can be typed, or chosen in the calendar, which opens at the bottom of the window on a phone.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class NamedRanges extends StatefulWidget {
  const NamedRanges({super.key});
  @override
  State<NamedRanges> createState() => _NamedRangesState();
}

class _NamedRangesState extends State<NamedRanges> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);
  static final ranges = [
    const RawNamedDateRange.today('Today'),
    RawNamedDateRange.lastDays(7, 'Last 7 days'),
    RawNamedDateRange.lastDays(30, 'Last 30 days'),
    const RawNamedDateRange.thisMonth('This month'),
    const RawNamedDateRange.lastMonth('Last month'),
  ];

  AntDateRange? period;

  String shown(BuildContext context) {
    final range = period;
    if (range == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AntDateRangePicker(
            labelText: 'Period',
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            value: period,
            namedRanges: ranges,
            onChanged: (next) => setState(() => period = next),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `value`: The selected dates; null for none.
- `onChanged`: Called when both dates are complete; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `currentDate`: The day marked as today; the device's date when null.
- `selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `namedRanges`: Ranges to choose by name, such as "Last 7 days", beside or above the months.

API: [AntDateRangePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
