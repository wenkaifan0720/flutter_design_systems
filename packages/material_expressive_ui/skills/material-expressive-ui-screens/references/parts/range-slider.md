# Range slider: `ExpressiveRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`ExpressiveSlider`](slider.md) for a single value.
- [`ExpressiveDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`ExpressiveRangeSlider(…)`

- `required double start`: The lower value of the range.
- `required double end`: The higher value of the range.
- `required void Function(double, double)? onChanged`: Called with both values while they change; null disables it.
- `void Function(double, double)? onChangeEnd`: Called with both values when the user is done.
- `double min = 0`: The value at the start.
- `double max = 1`: The value at the end.
- `int steps = 0`: How many fixed values there are between `min` and `max`, without these two; 0 allows every value.
- `ExpressiveSliderSize size = ExpressiveSliderSize.extraSmall`: How thick it is.
- `String Function(double)? valueLabel`: Writes a value, for a screen reader and above its handle while it moves.
- `String? startSemanticLabel`: The name of the lower handle for a screen reader.
- `String? endSemanticLabel`: The name of the higher handle for a screen reader.
- `MouseCursor? mouseCursor`: The mouse cursor.

Has to be true: `steps >= 0`; `min <= max`; `start <= end`; `start >= min && end <= max`.

## Its pieces

`ExpressiveSliderSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  double low = 20;
  double high = 60;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpressiveRangeSlider(
          start: low,
          end: high,
          max: 100,
          steps: 19,
          startSemanticLabel: 'Minimum price',
          endSemanticLabel: 'Maximum price',
          onChanged: (start, end) => setState(() {
            low = start;
            high = end;
          }),
          valueLabel: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('From \$${low.round()} to \$${high.round()}'),
      ],
    ),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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

  var prices = (start: 20.0, end: 60.0);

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
    final t = context.expressiveTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 6),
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
                            ? t.colors.primary
                            : t.colors.secondaryContainer,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ExpressiveRangeSlider(
            start: prices.start,
            end: prices.end,
            max: 100,
            steps: 19,
            startSemanticLabel: 'Minimum price',
            endSemanticLabel: 'Maximum price',
            onChanged: (start, end) =>
                setState(() => prices = (start: start, end: end)),
            valueLabel: (price) => '\$${price.round()}',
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
