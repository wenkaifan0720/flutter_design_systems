# Gauge in Ledger

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/ledger.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/ledger.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/ledger.md) for a task that is running.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Check storage use

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100: fine below 60, a warning to 85, full past it.
  double used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      SizedBox(
        width: 320,
        child: LedgerGauge(
          // The disk counts as full at 85 GB of its 100.
          ratio: used / 85,
          budgetAt: 0.85,
          startLabel: const Text('0 GB'),
          endLabel: const Text('100 GB'),
          budgetLabel: const Text('Full at 85 GB'),
          semanticLabel: 'Storage',
        ),
      ),
      LedgerButton(
        const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `ratio`: What is spent as a share of the budget: 1 is all of it, and more is over it.
- `budgetAt`: Where the budget is on the bar, from 0 to 1.
- `startLabel`: The text below the start.
- `endLabel`: The text below the end.
- `budgetLabel`: The text below the line of the budget.
- `semanticLabel`: The name for a screen reader, which adds the share; null takes `LedgerLocalizations.spent`.

API: [LedgerGauge](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
