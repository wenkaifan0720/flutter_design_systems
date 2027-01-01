# Range slider: `CarbonRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`CarbonSlider`](slider.md) for a single value.
- [`CarbonDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`CarbonRangeSlider(…)`

- `required CarbonRangeValues values`: The two values.
- `required ValueChanged<CarbonRangeValues>? onChanged`: Called with the new values while a thumb moves; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps there are between `min` and `max`; null allows any value.
- `double minGap = 0`: How far apart the two values stay at least.
- `String? labelText`: The label above it.
- `bool showRange = true`: Whether `min` and `max` show at the ends, where there is room.
- `bool showInput = true`: Whether there is a field at each end to type the value, where there is room.
- `String? startLabel`: The name of the lower thumb for a screen reader; null uses `labelText`.
- `String? endLabel`: The name of the upper thumb for a screen reader; null uses `labelText`.
- `String Function(double)? valueText`: Writes a value with its unit, such as "20 minutes", for the ends and for a screen reader; null writes only the number.
- `ValueChanged<RawRangeValues>? onChangeStart`: Called with the values when a drag starts.
- `ValueChanged<RawRangeValues>? onChangeEnd`: Called with the values when a drag ends, such as to save them.

Has to be true: `min < max`.

## Its pieces

`RawRangeValues(start, end)`: The two ends of a range.

- `double start`: The smaller value.
- `double end`: The larger value.

Has to be true: `start <= end`.

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          valueText: (v) => '\$${v.round()}',
          onChanged: (next) => setState(() => prices = next),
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
import 'package:carbon_ui/carbon_ui.dart';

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
    final t = context.carbonTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 10),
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
                        color: inside(i)
                            ? t.colors.interactive
                            : t.colors.borderSubtle01,
                      ),
                    ),
                ],
              ),
            ),
          ),
          CarbonRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            showRange: false,
            showInput: false,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            valueText: (v) => '\$${v.round()}',
            onChanged: (next) => setState(() => prices = next),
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
