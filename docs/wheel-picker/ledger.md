# Wheel picker in Ledger

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ledger.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/ledger.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/ledger.md) for a time of day.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Choose a day with a wheel

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerDatePicker(
            labelText: 'Day',
            presentation: LedgerDatePickerPresentation.wheel,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 11, 30),
            currentDate: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text('November ${day.day}'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `value`: Selected date.
- `presentation`: Shows the wheel.
- `onChanged`: Receives the date after an adjustment.

API: [LedgerDatePicker](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the wheel or dial and use the arrows to move between adjacent values.
- **Screen readers.** Inspect the control’s day label and value. The text beneath it gives the selected day.
- **Direction and type.** In RTL the labels follow reading direction. Compare the current item with its neighbours at the larger text size.
