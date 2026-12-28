# Date range picker

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker.md) for a single day.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider.md) for a lowest and a highest number.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/cupertino.md).

## Book a date range

Both days can be typed, or chosen in the calendar. On a phone the calendar rises from the foot of the window.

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

Both days can be typed, or chosen in the calendar. On a phone the calendar rises from the foot of the window.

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

- `value`: The span; null while there is none.
- `onChanged`: Called with the span once both its ends are there; null turns the field off.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: Its name, over it.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `currentDate`: The day marked as today; the device's when null.
- `selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `namedRanges`: Ranges to choose by their names, such as “Last 7 days”.

API: [AntDateRangePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the calendar or its opener. Use the day controls to choose both endpoints, confirming the choice when the look offers a confirmation action.
- **Screen readers.** Inspect the day labels and the selected range. The booking summary prints both ends once the selection is complete.
- **Direction and type.** Try the month controls in RTL. At phone width and larger text, scroll within the example to reach the whole grid.
