# Date range picker in Material (Flutter)

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/material.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/material.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/material.md) for a lowest and a highest number.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Book a date range

```dart
import 'package:material_ui/material_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  DateTimeRange? stay;

  Future<void> pick() async {
    final next = await showDateRangePicker(
      context: context,
      initialDateRange: stay,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 12),
      helpText: 'Stay',
    );
    if (next != null && mounted) setState(() => stay = next);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      OutlinedButton.icon(
        onPressed: pick,
        icon: const Icon(Icons.date_range_outlined),
        label: const Text('Choose dates'),
      ),
      const SizedBox(height: 12),
      Builder(
        builder: (context) {
          final range = stay;
          if (range == null) return const Text('Choose an arrival date');
          final dates = MaterialLocalizations.of(context);
          return Text(
            'Stay: ${dates.formatCompactDate(range.start)} – ${dates.formatCompactDate(range.end)}',
          );
        },
      ),
    ],
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: BookDates())),
  ),
);
```

## Choose a period by its name

Material’s date range picker has no ranges to choose by name.

## Parameters

- `context`: Where the picker opens.
- `initialDateRange`: The range chosen when the picker opens.
- `firstDate`: The earliest date that can be chosen.
- `lastDate`: The latest date that can be chosen.
- `currentDate`: The day marked as today.
- `initialEntryMode`: Opens on the calendar or on typed dates.
- `helpText`: The picker's heading.

API: [showDateRangePicker](https://pub.dev/documentation/material_ui/latest/material_ui/showDateRangePicker.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
