# Range slider: `TermRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`TermSlider`](slider.md) for a single value.
- [`TermDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`TermRangeSlider(…)`

- `required RawRangeValues values`: The range.
- `required ValueChanged<RawRangeValues>? onChanged`: Called with the new range; null disables it.
- `double min = 0`: The least value.
- `double max = 1`: The greatest value.
- `int? divisions`: How many steps there are; null for any value.
- `double minGap = 0`: The least distance between the two values.
- `String? startLabel`: The name of the lower thumb for a screen reader.
- `String? endLabel`: The name of the upper thumb for a screen reader.
- `String Function(double)? semanticFormatterCallback`: Writes a value for a screen reader.

## Its pieces

`RawRangeValues(start, end)`: The two ends of a range.

- `double start`: The smaller value.
- `double end`: The larger value.

Has to be true: `start <= end`.

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          onChanged: (next) => setState(() => prices = next),
          semanticFormatterCallback: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('\$${prices.start.round()} – \$${prices.end.round()}'),
      ],
    ),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ShowPrices extends StatefulWidget {
  const ShowPrices({super.key});
  @override
  State<ShowPrices> createState() => _ShowPricesState();
}

class _ShowPricesState extends State<ShowPrices> {
  // How many rooms there are at $0, $5, $10 and so on.
  static const rooms = [
    ...[0, 1, 1, 2, 3, 5, 6, 8, 7, 8, 6],
    ...[5, 5, 4, 3, 3, 2, 1, 1, 1, 0],
  ];

  var prices = const RawRangeValues(20, 60);

  bool inside(int i) => i * 5 >= prices.start && i * 5 <= prices.end;

  int get found {
    var sum = 0;
    for (final (i, count) in rooms.indexed) {
      if (inside(i)) sum += count;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final t = TermTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Large text on a phone: bars and slider get smaller together.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        for (final (i, count) in rooms.indexed)
                          TextSpan(
                            text: ' ▁▂▃▄▅▆▇█'[count],
                            style: TextStyle(
                              color: inside(i) ? t.accent : t.rule,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // A cell more at each end: a handle stands under its own bar.
                SizedBox(
                  width: context.termGrid.cols(rooms.length + 2),
                  child: TermRangeSlider(
                    values: prices,
                    max: 100,
                    divisions: 20,
                    startLabel: 'Minimum price',
                    endLabel: 'Maximum price',
                    onChanged: (next) => setState(() => prices = next),
                    semanticFormatterCallback: (price) => '\$${price.round()}',
                  ),
                ),
              ],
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
