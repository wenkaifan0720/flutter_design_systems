# Meter: `ComicMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`ComicLinearProgressIndicator`](linear-progress.md) for a task that comes to an end.
- [`ComicGauge`](gauge.md) for one reading shown large.

## How it is made

`ComicMeter(…)`

- `required Widget label`: What it measures.
- `required double value`: The value.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `String? unit`: A unit after the value, such as "h".
- `Widget? valueLabel`: The value as a widget, in place of `value` with its `unit`.

Has to be true: `max > min`.

## Its pieces

`ComicShare(label, amount, …)`: A share of a `ComicShares`.

- `String label`: The label, also the name for a screen reader.
- `num amount`: The amount.
- `String? figure`: The text of the amount; when null, `ComicShares.formatValue` writes it.
- `String? note`: A quieter text below the label.
- `ComicShareFill? fill`: The colour and the pattern.

`ComicShares(…)`: A bar of shares that make a whole, such as a budget, with a legend below it.

- `required List<ComicShare> parts`: The shares, in order.
- `double? total`: The whole; the sum of `parts` when null.
- `String? freeLabel`: The name of what is left over, for the legend; null leaves it out.
- `String Function(double)? formatValue`: Writes an amount whose part has no `ComicShare.figure`; as a plain number when null.
- `ValueChanged<int?>? onActivePartChanged`: Called with the index of the picked share, or null.
- `String? semanticLabel`: The name for a screen reader; `stamp` and the texts of the scale when null.
- `String? stamp`: A short text on the first share.
- `String? scaleStart`: The text below the start of the bar.
- `String? scaleEnd`: The text below the end of the bar.
- `String? scaleNote`: The text below the middle of the bar.

Used with it: [`ComicButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicMeter(
          label: Text('Room capacity'),
          value: people.toDouble(),
          max: 8,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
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
import 'package:comic_ui/comic_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    ComicShare('Photos', 84),
    ComicShare('Videos', 62),
    ComicShare('Documents', 23),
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
            '${parts[i].label}: ${parts[i].amount} GB',
          _ => 'Free: 87 GB',
        }),
        const SizedBox(height: 12),
        ComicShares(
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
