# Meter: `LedgerGauge`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`LedgerProgressBar`](linear-progress.md) for a task that comes to an end.

## How it is made

`LedgerGauge(…)`

- `required double ratio`: What is spent as a share of the budget: 1 is all of it, and more is over it.
- `double? pace`: How much of the month has passed, from 0 to 1, as a line on the bar; null shows none.
- `double budgetAt = 1`: Where the budget is on the bar, from 0 to 1.
- `bool tick = true`: Whether there is a line at the budget.
- `LedgerGaugeTone tone = LedgerGaugeTone.ink`: The colour of the bar.
- `Widget? paceLabel`: The text above the line of `pace`.
- `Widget? startLabel`: The text below the start.
- `Widget? endLabel`: The text below the end.
- `Widget? budgetLabel`: The text below the line of the budget.
- `String? semanticLabel`: The name for a screen reader, which adds the share; null takes `LedgerLocalizations.spent`.

Has to be true: `ratio >= 0`.

## Its pieces

`LedgerGaugeTone`: `ink`, `accent`

`LedgerStackBar(…)`: A bar divided into shares, with a legend if they have names.

- `required List<LedgerStackPart> parts`: The shares: all with a name, or none.
- `double? total`: The whole; null is the sum of the `parts`.
- `String? freeLabel`: The name of what is left of `total`, such as "Free", which can then be picked too; null for none.
- `String Function(double)? formatValue`: Writes a value with its unit, such as "84.2 GB"; null writes only the number.
- `bool legend = true`: Whether shares with names are listed below the bar.
- `ValueChanged<int?>? onActivePartChanged`: Called with the index of the share that is picked, with the number of `parts` for what is left, or with null when none is.
- `String? semanticLabel`: The name for a screen reader; null takes `LedgerLocalizations.allocation`.

Has to be true: `total == null || total > 0`.

`LedgerStackPart(value, tone)`: One of the shares in a `LedgerStackBar`.

- `double value`: Its value; the shares divide the bar by it.
- `LedgerStackTone tone`: Its pattern; null takes the next one.

`LedgerStackPart.named(…)`: A share called `label`, for a bar with a legend; it gets the next pattern and colour. Also takes `String label`, `String? valueText`, `Color? color`.

Used with it: [`LedgerButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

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
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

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
```
