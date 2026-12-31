# Meter in Ledger

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/ledger.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/ledger.md) for one reading shown large.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Check room capacity

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});
  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerGauge(
          ratio: people / 8,
          semanticLabel: 'Room capacity',
          startLabel: Text('0'),
          endLabel: Text('8'),
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        LedgerButton(
          Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    LedgerStackPart.named('Photos', 84),
    LedgerStackPart.named('Videos', 62),
    LedgerStackPart.named('Documents', 23),
  ];

  int? picked;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(switch (picked) {
          null => '169 of 256 GB used',
          final i when i < parts.length =>
            '${parts[i].label}: ${parts[i].value.round()} GB',
          _ => 'Free: 87 GB',
        }),
        const SizedBox(height: 12),
        LedgerStackBar(
          parts: parts,
          semanticLabel: 'Storage',
          total: 256,
          freeLabel: 'Free',
          formatValue: (size) => '${size.round()} GB',
          onActivePartChanged: (i) => setState(() => picked = i),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `ratio`: What is spent as a share of the budget: 1 is all of it, and more is over it.
- `startLabel`: The text below the start.
- `endLabel`: The text below the end.
- `semanticLabel`: The name for a screen reader, which adds the share; null takes `LedgerLocalizations.spent`.

API: [LedgerGauge](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerGauge-class.html)

## Parameters of LedgerStackBar

- `parts`: The shares: all with a name, or none.
- `total`: The whole; null is the sum of the `parts`.
- `freeLabel`: The name of what is left of `total`, such as "Free", which can then be picked too; null for none.
- `formatValue`: Writes a value with its unit, such as "84.2 GB"; null writes only the number.
- `onActivePartChanged`: Called with the index of the share that is picked, with the number of `parts` for what is left, or with null when none is.

API: [LedgerStackBar](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerStackBar-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
