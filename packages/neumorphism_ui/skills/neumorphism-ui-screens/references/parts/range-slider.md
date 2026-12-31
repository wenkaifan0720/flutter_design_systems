# Range slider: `NeumorphicRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`NeumorphicSlider`](slider.md) for a single value.
- [`NeumorphicDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`NeumorphicRangeSlider(…)`

- `required RawRangeValues values`: The two values.
- `required ValueChanged<RawRangeValues>? onChanged`: Called when a knob moves; null disables the slider.
- `Widget? label`: A widget in place of `labelText`.
- `String? labelText`: The label above it, with the two values beside it.
- `double min = 0`: The smallest and the largest value.
- `double max = 1`: The smallest and the largest value.
- `int? divisions`: How many steps it has; null moves freely.
- `double minGap = 0`: The smallest distance between the two values.
- `String Function(double)? valueLabel`: Writes a value, also for a screen reader; null writes the number in the user's language.

Has to be true: `(divisions ?? 1) > 0`; `minGap >= 0`.

## Its pieces

`RawRangeValues(start, end)`: The two ends of a range.

- `double start`: The smaller value.
- `double end`: The larger value.

Has to be true: `start <= end`.

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const RawRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NeumorphicRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          label: Text('Price'),
          onChanged: (next) => setState(() => prices = next),
          valueLabel: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ShowPrices extends StatefulWidget {
  const ShowPrices({super.key});
  @override
  State<ShowPrices> createState() => _ShowPricesState();
}

class _ShowPricesState extends State<ShowPrices> {
  // How many rooms there are from $0 to $5, from $5 to $10 and so on.
  static const rooms = [
    ...[1, 1, 2, 3, 5, 6, 8, 7, 8, 6],
    ...[5, 5, 4, 3, 3, 2, 1, 1, 1, 0],
  ];

  var prices = const RawRangeValues(20, 60);

  bool inside(int i) => i * 5 >= prices.start && i * 5 < prices.end;

  int get found {
    var sum = 0;
    for (final (i, count) in rooms.indexed) {
      if (inside(i)) sum += count;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.neumorphicTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: SizedBox(
              height: 64,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  for (final (i, count) in rooms.indexed)
                    Expanded(
                      child: Container(
                        height: 8.0 * count,
                        color: inside(i) ? t.colors.accentMark : t.colors.edge,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Price',
            child: NeumorphicRangeSlider(
              values: prices,
              max: 100,
              divisions: 20,
              valueLabel: (price) => '\$${price.round()}',
              onChanged: (next) => setState(() => prices = next),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$found rooms, '
            '\$${prices.start.round()} to \$${prices.end.round()}',
          ),
        ],
      ),
    );
  }
}
```
